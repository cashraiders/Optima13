import UIKit
import SwiftUI
import Combine

@MainActor
protocol MakiBenchTouchDelegate: AnyObject {
    func didPrepareTarget(_ index: Int)
    func didRequestNextTarget()
}

/// The same hit rectangles drive drawing and touch recognition at every device width.
@MainActor
final class MakiBenchCanvas: UIView {
    weak var touchDelegate: MakiBenchTouchDelegate?
    private(set) var plan: MakiBenchPlan?
    private(set) var finished: Set<Int> = []
    private var dragFraction: CGFloat = 0
    private var rollGrip = false
    private var lastPoint: CGPoint?
    private let board = CGRect(x: 0, y: 0, width: 320, height: 146)
    private var targets: [CGRect] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor(CounterPalette.surface)
        isOpaque = true
        layer.cornerRadius = CounterRadius.r14
        layer.cornerCurve = .continuous
        clipsToBounds = true
        contentMode = .redraw
        isAccessibilityElement = true
        accessibilityIdentifier = "prep.surface"
        accessibilityTraits = [.button]
        let tap = UITapGestureRecognizer(target: self, action: #selector(pressBoard(_:)))
        let pan = UIPanGestureRecognizer(target: self, action: #selector(drawStroke(_:)))
        addGestureRecognizer(tap)
        addGestureRecognizer(pan)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("MakiBenchCanvas uses programmatic construction") }

    func display(plan: MakiBenchPlan, finished: Set<Int>) {
        if self.plan != plan {
            self.plan = plan
            targets = regions(for: plan)
            dragFraction = 0
        }
        self.finished = finished
        accessibilityLabel = plan.instruction
        accessibilityHint = "Double-tap to prepare the next item."
        accessibilityValue = "\(finished.count) of \(plan.targets.count) complete"
        setNeedsDisplay()
    }

    override func accessibilityActivate() -> Bool {
        guard let plan, finished.count < plan.targets.count else { return false }
        touchDelegate?.didRequestNextTarget()
        return true
    }

    private func regions(for plan: MakiBenchPlan) -> [CGRect] {
        let n = plan.targets.count
        switch plan.phase {
        case .slicing:
            let pitch = 282 / CGFloat(n)
            return (0..<n).map { i in CGRect(x: 19 + CGFloat(i) * pitch, y: 15, width: pitch, height: 116) }
        case .rolling:
            return [CGRect(x: 20, y: 17, width: 280, height: 112)]
        case .plating:
            let columns = min(n, n > 12 ? 8 : n > 8 ? 6 : 4)
            let rows = Int(ceil(Double(n) / Double(columns)))
            let pitch = min(55, 274 / CGFloat(columns), 111 / CGFloat(rows))
            return (0..<n).map { i in
                let row = i / columns
                let count = min(columns, n - row * columns)
                let x = (320 - CGFloat(count) * pitch) / 2 + CGFloat(i % columns) * pitch
                let y = (146 - CGFloat(rows) * pitch) / 2 + CGFloat(row) * pitch
                return CGRect(x: x, y: y, width: pitch, height: pitch)
            }
        }
    }

    private func boardPoint(_ source: CGPoint) -> CGPoint {
        CGPoint(x: source.x * board.width / max(bounds.width, 1),
                y: source.y * board.height / max(bounds.height, 1))
    }

    @objc private func pressBoard(_ gesture: UITapGestureRecognizer) {
        guard plan?.phase != .rolling else { return }
        select(at: boardPoint(gesture.location(in: self)))
    }

    private func select(at point: CGPoint) {
        guard let index = targets.firstIndex(where: { $0.contains(point) }), !finished.contains(index) else { return }
        touchDelegate?.didPrepareTarget(index)
    }

    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let gesture = gestureRecognizer as? UIPanGestureRecognizer else { return true }
        guard plan?.phase != .plating else { return false }
        let velocity = gesture.velocity(in: self)
        return abs(velocity.x) > abs(velocity.y)
    }

    @objc private func drawStroke(_ gesture: UIPanGestureRecognizer) {
        let point = boardPoint(gesture.location(in: self))
        if gesture.state == .cancelled || gesture.state == .failed {
            rollGrip = false
            lastPoint = nil
            dragFraction = 0
            setNeedsDisplay()
            return
        }
        if gesture.state == .began {
            // Recover the touch-down point; UIKit reports .began after the pan threshold.
            let delta = gesture.translation(in: self)
            let location = gesture.location(in: self)
            lastPoint = boardPoint(CGPoint(x: location.x - delta.x, y: location.y - delta.y))
            rollGrip = lastPoint.map { $0.x <= 100 && (12...134).contains($0.y) } ?? false
        }
        switch plan?.phase {
        case .rolling where rollGrip:
            guard !finished.contains(0) else { return }
            dragFraction = min(1, max(0, (point.x - 56) / 211))
            if gesture.state == .ended {
                if dragFraction >= 0.90 { touchDelegate?.didPrepareTarget(0) }
                dragFraction = 0
                rollGrip = false
            }
            setNeedsDisplay()
        case .slicing:
            let previous = lastPoint ?? point
            let distance = hypot(point.x - previous.x, point.y - previous.y)
            let parts = max(1, Int(ceil(distance / 8)))
            for step in 0...parts {
                let t = CGFloat(step) / CGFloat(parts)
                select(at: CGPoint(x: previous.x + (point.x - previous.x) * t, y: previous.y + (point.y - previous.y) * t))
            }
        default: break
        }
        lastPoint = gesture.state == .ended ? nil : point
    }

    override func draw(_ rect: CGRect) {
        guard let c = UIGraphicsGetCurrentContext(), let plan else { return }
        c.saveGState()
        defer { c.restoreGState() }
        c.scaleBy(x: bounds.width / board.width, y: bounds.height / board.height)
        let ink = UIColor(CounterPalette.surface)
        ink.setFill()
        c.fill(board)
        c.setStrokeColor(UIColor(CounterPalette.line).withAlphaComponent(0.55).cgColor)
        c.setLineWidth(0.5)
        for x in stride(from: 0, through: 320, by: 16) { c.move(to: CGPoint(x: x, y: 0)); c.addLine(to: CGPoint(x: x, y: 146)) }
        for y in stride(from: 0, through: 146, by: 16) { c.move(to: CGPoint(x: 0, y: y)); c.addLine(to: CGPoint(x: 320, y: y)) }
        c.strokePath()
        switch plan.phase {
        case .slicing: drawFillets(plan)
        case .rolling: drawMat()
        case .plating: drawPlatter()
        }
    }

    private func capsule(_ r: CGRect, _ radius: CGFloat, _ color: Color) {
        UIColor(color).setFill()
        UIBezierPath(roundedRect: r, cornerRadius: radius).fill()
    }

    private func drawFillets(_ plan: MakiBenchPlan) {
        for (i, r) in targets.enumerated() {
            let vegetable = ["avocado", "cucumber", "chive", "spinach", "asparagus", "shiso", "edamame"]
                .contains(where: { plan.targets[i].localizedCaseInsensitiveContains($0) })
            let color = vegetable ? CounterPalette.teal : CounterPalette.orange
            let width = min(r.width - 11, 92)
            let food = CGRect(x: r.midX - width / 2, y: 24, width: width, height: 75)
            let pieces = finished.contains(i) ? 4 : 1
            for piece in 0..<pieces {
                let h = food.height / CGFloat(pieces)
                let shape = CGRect(x: food.minX + (pieces == 1 ? 0 : CGFloat(piece % 2) * 2),
                                   y: food.minY + CGFloat(piece) * h, width: width, height: h - (pieces > 1 ? 3 : 0))
                capsule(shape, min(CounterRadius.r10, shape.height / 3), color)
                let glint = UIBezierPath()
                if pieces == 1 {
                    for j in 1...4 {
                        let y = shape.minY + CGFloat(j) * 14
                        glint.move(to: CGPoint(x: shape.minX + 5, y: y + 6))
                        glint.addQuadCurve(to: CGPoint(x: shape.maxX - 5, y: y - 4),
                                           controlPoint: CGPoint(x: shape.midX, y: y - 7))
                    }
                } else {
                    glint.move(to: CGPoint(x: shape.minX + 6, y: shape.midY + 2))
                    glint.addLine(to: CGPoint(x: shape.maxX - 6, y: shape.midY - 2))
                }
                UIColor(CounterPalette.ink).withAlphaComponent(0.65).setStroke()
                glint.lineWidth = 2
                glint.stroke()
            }
            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = .center
            paragraph.lineBreakMode = .byTruncatingTail
            let name = plan.targets[i].replacingOccurrences(of: "Cooked ", with: "").uppercased()
            (name as NSString).draw(in: CGRect(x: r.minX, y: 110, width: r.width, height: 16), withAttributes: [
                .font: UIFont.monospacedSystemFont(ofSize: 9, weight: .semibold),
                .foregroundColor: UIColor(CounterPalette.ink), .paragraphStyle: paragraph
            ])
        }
    }

    private func drawMat() {
        let mat = CGRect(x: 22, y: 15, width: 276, height: 116)
        capsule(mat, CounterRadius.r9, CounterPalette.herb)
        for i in 0..<33 {
            capsule(CGRect(x: 27 + CGFloat(i) * 8.3, y: 20, width: 5.3, height: 106), CounterRadius.matSlat, CounterPalette.teal.opacity(0.35))
        }
        let sheet = CGRect(x: 60, y: 30, width: 205, height: 86)
        capsule(sheet, CounterRadius.r7, CounterPalette.paper)
        capsule(sheet.insetBy(dx: 5, dy: 5), CounterRadius.r6, CounterPalette.ink)
        for i in 0..<8 {
            capsule(CGRect(x: 73 + CGFloat(i) * 22, y: 52 + CGFloat(i % 2) * 2, width: 24, height: 10), CounterRadius.r4, CounterPalette.orange)
            capsule(CGRect(x: 71 + CGFloat(i) * 22, y: 68, width: 23, height: 7), CounterRadius.r3, CounterPalette.teal)
        }
        let portion = finished.contains(0) ? 1 : dragFraction
        let edge = 50 + 217 * portion
        if portion > 0 {
            capsule(CGRect(x: 45, y: 26, width: edge - 40, height: 93), CounterRadius.r6, CounterPalette.herb)
            for x in stride(from: CGFloat(52), to: edge, by: 8) {
                capsule(CGRect(x: x, y: 28, width: 2, height: 88), CounterRadius.r1, CounterPalette.teal.opacity(0.55))
            }
        }
        capsule(CGRect(x: edge - 10, y: 17, width: 20, height: 111), CounterRadius.r9, CounterPalette.bright)
        for y in [59, 66, 73, 80] {
            capsule(CGRect(x: edge - 5, y: CGFloat(y), width: 10, height: 2), CounterRadius.r1, CounterPalette.paper.opacity(0.7))
        }
    }

    private func drawPlatter() {
        capsule(CGRect(x: 10, y: 8, width: 300, height: 130), CounterRadius.r20, CounterPalette.line)
        capsule(CGRect(x: 13, y: 11, width: 294, height: 124), CounterRadius.r18, CounterPalette.paper)
        for (i, r) in targets.enumerated() {
            let inset = r.width * 0.12
            let piece = r.insetBy(dx: inset, dy: inset)
            let radius = piece.width * CounterRadius.platedRoll
            if finished.contains(i) {
                capsule(piece, radius, CounterPalette.teal)
                let rice = piece.insetBy(dx: 2, dy: 2)
                capsule(rice, radius * CounterRadius.platedRice, CounterPalette.ink)
                let core = rice.insetBy(dx: rice.width * 0.25, dy: rice.height * 0.24)
                capsule(core, core.width * CounterRadius.platedCore, CounterPalette.orange)
                capsule(CGRect(x: core.midX, y: core.minY, width: core.width / 2, height: core.height / 2), CounterRadius.r2, CounterPalette.herb)
            } else {
                let line = UIBezierPath(roundedRect: piece, cornerRadius: radius)
                line.setLineDash([3, 3], count: 2, phase: 0)
                UIColor(CounterPalette.muted).setStroke()
                line.stroke()
                let cross = UIBezierPath()
                cross.move(to: CGPoint(x: r.midX - 3, y: r.midY)); cross.addLine(to: CGPoint(x: r.midX + 3, y: r.midY))
                cross.move(to: CGPoint(x: r.midX, y: r.midY - 3)); cross.addLine(to: CGPoint(x: r.midX, y: r.midY + 3))
                cross.stroke()
            }
        }
    }
}

@MainActor
final class MakiBenchCanvasController: UIViewController, MakiBenchTouchDelegate {
    private(set) var session: MakiBenchSession
    let canvas = MakiBenchCanvas()
    private var observations: AnyCancellable?

    init(session: MakiBenchSession) {
        self.session = session
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("Inject a prep session") }

    override func loadView() { view = canvas }

    override func viewDidLoad() {
        super.viewDidLoad()
        canvas.touchDelegate = self
        observeSession()
    }

    func bind(_ replacement: MakiBenchSession) {
        guard replacement !== session else { return }
        session = replacement
        if isViewLoaded { observeSession() }
    }

    private func observeSession() {
        observations = session.$finished.sink { [weak self] marks in
            guard let self else { return }
            canvas.display(plan: session.plan, finished: marks)
        }
    }

    func didPrepareTarget(_ index: Int) { session.complete(index) }
    func didRequestNextTarget() { session.performNext() }

    func detach() {
        observations?.cancel()
        observations = nil
        canvas.touchDelegate = nil
    }
}
