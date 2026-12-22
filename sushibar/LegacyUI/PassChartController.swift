import UIKit
import SwiftUI

@MainActor
protocol PassDaySelectionDelegate: AnyObject {
    func selectServiceDay(at index: Int)
}

/// Seven hit columns correspond to seven local service dates even when all the bars are zero.
@MainActor
final class PassChartCanvas: UIView {
    weak var selectionDelegate: PassDaySelectionDelegate?
    private var days: [PassDayBucket] = []
    private var measure: PassMeasure = .tickets
    private var selected = 0

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor(CounterPalette.surface)
        isOpaque = true
        layer.cornerRadius = CounterRadius.r14
        layer.cornerCurve = .continuous
        clipsToBounds = true
        contentMode = .redraw
        accessibilityIdentifier = "report.chart"
        isAccessibilityElement = true
        accessibilityTraits = [.adjustable]
        accessibilityLabel = "Seven-day service chart"
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(pickDay(_:))))
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("PassChartCanvas uses programmatic construction") }

    func display(_ report: PassReportSnapshot, measure: PassMeasure, selected: Int) {
        guard days != report.days || self.measure != measure || self.selected != selected else { return }
        days = report.days
        self.measure = measure
        self.selected = selected
        if days.indices.contains(selected) {
            let item = days[selected]
            let name = item.start.formatted(.dateTime.locale(Locale(identifier: "en_US")).weekday(.wide).month(.abbreviated).day())
            accessibilityValue = "\(name), \(measure.gauge.label(for: item))"
        }
        setNeedsDisplay()
    }

    private var plot: CGRect {
        bounds.inset(by: UIEdgeInsets(top: CounterSpace.s18, left: CounterSpace.s14,
                                      bottom: CounterSpace.s28, right: CounterSpace.s14))
    }

    @objc private func pickDay(_ tap: UITapGestureRecognizer) {
        let point = tap.location(in: self)
        guard !days.isEmpty, plot.width > 0 else { return }
        let index = Int(floor((point.x - plot.minX) / (plot.width / CGFloat(days.count))))
        guard days.indices.contains(index) else { return }
        selectionDelegate?.selectServiceDay(at: index)
    }

    override func accessibilityIncrement() {
        if selected + 1 < days.count { selectionDelegate?.selectServiceDay(at: selected + 1) }
    }

    override func accessibilityDecrement() {
        if selected > 0 { selectionDelegate?.selectServiceDay(at: selected - 1) }
    }

    override func draw(_ rect: CGRect) {
        guard !days.isEmpty, let context = UIGraphicsGetCurrentContext(), plot.width > 0, plot.height > 0 else { return }
        let plot = self.plot
        let gauge = measure.gauge
        let peak = max(1, days.map { gauge.amount(in: $0) }.max() ?? 1)
        let pitch = plot.width / CGFloat(days.count)
        context.setStrokeColor(UIColor(CounterPalette.line).cgColor)
        context.setLineWidth(0.7)
        context.setLineDash(phase: 0, lengths: [3, 5])
        for gridline in 0...3 {
            let y = plot.maxY - plot.height * CGFloat(gridline) / 3
            context.move(to: CGPoint(x: plot.minX, y: y))
            context.addLine(to: CGPoint(x: plot.maxX, y: y))
        }
        context.strokePath()
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.monospacedSystemFont(ofSize: 10, weight: .semibold),
            .foregroundColor: UIColor(CounterPalette.muted)
        ]
        for (i, bucket) in days.enumerated() {
            let value = gauge.amount(in: bucket)
            let height = max(2, plot.height * value / peak)
            let width = min(pitch * 0.59, 33)
            let x = plot.minX + pitch * (CGFloat(i) + 0.5)
            let bar = CGRect(x: x - width / 2, y: plot.maxY - height, width: width, height: height)
            let color = i == selected ? CounterPalette.orange : value > 0 ? CounterPalette.teal : CounterPalette.line
            UIColor(color).setFill()
            UIBezierPath(roundedRect: bar, cornerRadius: min(CounterRadius.r4, height / 2)).fill()
            let day = (bucket.start.formatted(.dateTime.locale(Locale(identifier: "en_US")).weekday(.narrow)) as NSString)
            let textSize = day.size(withAttributes: attributes)
            day.draw(at: CGPoint(x: x - textSize.width / 2, y: plot.maxY + CounterSpace.s6), withAttributes: attributes)
            if i == selected {
                let underline = CGRect(x: x - 5, y: plot.maxY + CounterSpace.s21, width: 10, height: 2)
                UIBezierPath(roundedRect: underline, cornerRadius: CounterRadius.r1).fill()
            }
        }
    }
}

@MainActor
final class PassChartController: UIViewController, PassDaySelectionDelegate {
    let chart = PassChartCanvas()
    var onSelection: ((Int) -> Void)?

    override func loadView() { view = chart }
    override func viewDidLoad() {
        super.viewDidLoad()
        chart.selectionDelegate = self
    }

    func selectServiceDay(at index: Int) { onSelection?(index) }
    func detach() {
        chart.selectionDelegate = nil
        onSelection = nil
    }
}
