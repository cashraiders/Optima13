import SwiftUI
import Combine

private struct PassChartBridge: UIViewControllerRepresentable {
    let report: PassReportSnapshot
    let measure: PassMeasure
    @Binding var selected: Int

    func makeUIViewController(context: Context) -> PassChartController { PassChartController() }
    func updateUIViewController(_ controller: PassChartController, context: Context) {
        controller.onSelection = { selected = $0 }
        controller.chart.display(report, measure: measure, selected: selected)
    }
    static func dismantleUIViewController(_ controller: PassChartController, coordinator: ()) { controller.detach() }
}

struct CounterServiceReportScreen: View {
    @EnvironmentObject private var ledger: NoriLedger
    @State private var report = PassReportSnapshot(days: [])
    @State private var selected = 6
    @State private var measure = PassMeasure.tickets
    @State private var day = Calendar.current.startOfDay(for: .now)
    @Environment(\.scenePhase) private var scene

    var body: some View {
        DeskPage {
            DeskHeading(eyebrow: ledger.activeStation.name, title: "Shift report",
                        detail: "Completed tickets from the last seven calendar days.")
            HStack(spacing: CounterSpace.s12) {
                metricCard("\(report.totalTickets)", label: "Tickets served")
                metricCard("\(report.totalRolls)", label: "Rolls served")
            }
            Picker("Chart measure", selection: $measure) {
                ForEach(PassMeasure.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            if report.days.indices.contains(selected) {
                let bucket = report.days[selected]
                DeskSectionLine(title: measure == .turnaround ? "Average time to serve" : "Daily " + measure.rawValue.lowercased())
                PassChartBridge(report: report, measure: measure, selected: $selected)
                    .frame(height: 154)
                HStack(alignment: .firstTextBaseline) {
                    Text(bucket.start.formatted(.dateTime.locale(Locale(identifier: "en_US")).weekday(.wide).month(.abbreviated).day()))
                        .font(.headline)
                    Spacer()
                    Text(measure.gauge.label(for: bucket))
                        .font(.system(.subheadline, design: .monospaced, weight: .semibold))
                        .foregroundStyle(CounterPalette.teal)
                }
                if report.totalTickets == 0 {
                    Text("Serve a ticket at this station to record its roll count and time from order to service.")
                        .font(.subheadline).foregroundStyle(CounterPalette.muted)
                } else if measure == .turnaround {
                    Text("Minutes from opening a ticket to marking it served, averaged for each service date.")
                        .font(.subheadline).foregroundStyle(CounterPalette.muted)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: scene) { _, phase in
            if phase == .active { day = Calendar.current.startOfDay(for: .now) }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            day = Calendar.current.startOfDay(for: .now)
        }
        .task(id: PassReportRequest(station: ledger.selectedStationID, revision: ledger.revision, day: day)) {
            let tickets = await ledger.serviceHistory()
            guard !Task.isCancelled else { return }
            let now = Date()
            let calendar = Calendar.current
            let snapshot = await Task.detached(priority: .userInitiated) {
                let stamps = tickets.compactMap { ticket -> PassServiceStamp? in
                    guard let date = ticket.servedAt, ticket.stage == .served else { return nil }
                    return PassServiceStamp(opened: ticket.createdAt, served: date, rolls: ticket.quantity)
                }
                return PassReportEngine.summarize(stamps, through: now, calendar: calendar)
            }.value
            guard !Task.isCancelled else { return }
            report = snapshot
        }
    }

    private func metricCard(_ value: String, label: String) -> some View {
        DeskPanel {
            Text(value).font(.system(.title, design: .monospaced, weight: .semibold))
                .foregroundStyle(CounterPalette.orange)
            DeskCaption(text: label)
        }
    }
}

private struct PassReportRequest: Equatable {
    let station: String
    let revision: UInt64
    let day: Date
}
