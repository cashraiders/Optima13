import SwiftUI

/// A prep estimate from one board through the staffed mats to the pass.
struct NoriBatchPlannerScreen: View {
    @EnvironmentObject private var shelf: NoriHandbookShelfModel
    @State private var comparison: NoriVerifiedBatch?
    @State private var issue: String?
    @State private var request: UUID?
    @State private var running = false
    @State private var sourceSheet = false

    private var input: NoriBatchInput { shelf.batchInput }
    private var plan: NoriBatchPlan? { comparison?.plan ?? (try? NoriBatchCadence.calculate(input)) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CounterSpace.s20) {
                Text("Batch planner").font(.largeTitle.bold()).accessibilityAddTraits(.isHeader)
                Text("Estimate a batch through one cutting board, staffed rolling mats and a single plating pass.")
                    .foregroundStyle(CounterPalette.muted)
                VStack(alignment: .leading, spacing: CounterSpace.s14) {
                    Picker("Roll style", selection: field(\.style)) {
                        ForEach(NoriWrapStyle.allCases, id: \.self) { style in Text(style.title).tag(style) }
                    }.pickerStyle(.segmented)
                    Stepper("Rolls · \(input.rolls)", value: field(\.rolls), in: 1...48)
                    Stepper("Staffed mats · \(input.mats)", value: field(\.mats), in: 1...4)
                }
                .padding(CounterSpace.s16)
                .background(CounterPalette.surface, in: RoundedRectangle(cornerRadius: CounterRadius.r14))
                if let plan {
                    VStack(alignment: .leading, spacing: CounterSpace.s10) {
                        Text(comparison?.source.uppercased() ?? "ON-DEVICE ESTIMATE")
                            .font(.system(.caption, design: .monospaced, weight: .semibold)).foregroundStyle(CounterPalette.orange)
                        Text("Batch ready in \(clock(plan.readySeconds))")
                            .font(.system(.title2, design: .monospaced, weight: .bold)).monospacedDigit()
                        Divider().overlay(CounterPalette.line)
                        measure("First plate", clock(plan.firstPlateSeconds))
                        measure("Board finishes", clock(plan.boardDoneSeconds))
                        measure("Last roll wrapped", clock(plan.matsDoneSeconds))
                        Divider().overlay(CounterPalette.line)
                        measure("Cooked rice", "\(plan.riceGrams) g")
                        measure("Nori", plan.noriHalfSheets % 2 == 0 ? "\(plan.noriHalfSheets / 2) sheets" : "\(plan.noriHalfSheets) half sheets")
                        measure("Yield", "\(plan.pieces) pieces")
                    }
                    .padding(CounterSpace.s16)
                    .background(CounterPalette.surface, in: RoundedRectangle(cornerRadius: CounterRadius.r14))
                }
                if let issue { Text(issue).font(.footnote).foregroundStyle(CounterPalette.muted) }
                if shelf.usesOnlineService {
                    Text("Check the roll style, roll count and mat count with \(NoriServiceSite.origin.host() ?? "Nori Counter").")
                        .font(.footnote).foregroundStyle(CounterPalette.muted)
                    Button(running ? "Checking…" : "Check server plan") {
                        running = true
                        request = UUID()
                    }.buttonStyle(.borderedProminent).tint(CounterPalette.orange).foregroundStyle(CounterPalette.paper)
                        .disabled(running).accessibilityIdentifier("planner.check")
                } else {
                    Button("Enable online batch checks") { sourceSheet = true }
                        .buttonStyle(.bordered).tint(CounterPalette.orange)
                }
            }
            .padding(CounterSpace.s20).frame(maxWidth: 700, alignment: .leading).frame(maxWidth: .infinity)
        }
        .background { KitchenPaper() }.foregroundStyle(CounterPalette.ink)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $sourceSheet) { NoriHandbookSourcePanel(shelf: shelf) }
        .task(id: request) {
            guard let request else { return }
            let checkedInput = input
            defer { if self.request == request { running = false } }
            do {
                let checked = try await shelf.compareBatch(checkedInput)
                try Task.checkCancellation()
                guard checkedInput == input else { return }
                comparison = checked
                issue = nil
            } catch {
                if !Task.isCancelled {
                    comparison = nil
                    issue = "The server could not verify this batch. The on-device estimate is available above."
                }
            }
        }
        .onChange(of: input) { _, _ in resetComparison() }
        .onChange(of: shelf.usesOnlineService) { _, _ in resetComparison() }
    }

    private func field<T>(_ key: WritableKeyPath<NoriBatchInput, T>) -> Binding<T> {
        Binding(get: { input[keyPath: key] }, set: { value in
            var next = input
            next[keyPath: key] = value
            shelf.storeWorksheet(next)
        })
    }

    private func resetComparison() { request = nil; running = false; comparison = nil; issue = nil }

    private func clock(_ seconds: Int) -> String {
        "\(seconds / 60)m \(seconds % 60)s"
    }

    private func measure(_ label: String, _ amount: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: CounterSpace.s10) {
            Text(label).foregroundStyle(CounterPalette.muted)
            Spacer()
            Text(amount).font(.system(.body, design: .monospaced).weight(.medium))
        }.accessibilityElement(children: .combine)
    }
}
