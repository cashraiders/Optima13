import SwiftUI

/// The host owns the ticket transition. Replaying a technique never deducts pantry stock a second time.
struct MakiWorkSurface: View {
    let ticket: CounterTicket
    let card: RollCard
    let onCompletionChanged: (Bool) -> Void
    @Environment(\.counterPreferences) private var defaults

    var body: some View {
        if let plan = MakiBenchPlan.prepare(ticket: ticket, batch: card) {
            MakiBenchConsole(plan: plan, defaults: defaults, onCompletionChanged: onCompletionChanged)
                .id(plan.ticketID + plan.phase.rawValue)
        }
    }
}

private struct MakiBenchConsole: View {
    @StateObject private var session: MakiBenchSession
    let onCompletionChanged: (Bool) -> Void

    init(plan: MakiBenchPlan, defaults: UserDefaults, onCompletionChanged: @escaping (Bool) -> Void) {
        _session = StateObject(wrappedValue: MakiBenchSession(plan: plan, defaults: defaults))
        self.onCompletionChanged = onCompletionChanged
    }

    var body: some View {
        VStack(alignment: .leading, spacing: CounterSpace.s10) {
            HStack(alignment: .firstTextBaseline) {
                DeskCaption(text: "Prep surface", color: CounterPalette.teal)
                Spacer()
                Text("\(session.finished.count) / \(session.plan.targets.count)")
                    .font(.system(.caption, design: .monospaced, weight: .bold))
                    .foregroundStyle(CounterPalette.ink)
                    .accessibilityLabel("\(session.finished.count) of \(session.plan.targets.count) complete")
            }
            MakiBoardBridge(session: session)
                .aspectRatio(320 / 146.0, contentMode: .fit)
                .frame(maxWidth: .infinity)
                .overlay {
                    RoundedRectangle(cornerRadius: CounterRadius.r14)
                        .strokeBorder(CounterPalette.line)
                        .allowsHitTesting(false)
                }
            Text(session.isReady ? "Prep is complete. Confirm the ticket step below." : session.plan.instruction)
                .font(.subheadline)
                .foregroundStyle(CounterPalette.muted)
            if !session.isReady {
                Button { session.performNext() } label: {
                    DeskTextButton(title: session.plan.actionName(at: session.nextTarget), symbol: "hand.tap")
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("prep.action")
            }
            if !session.finished.isEmpty {
                Button { session.replay() } label: {
                    Label("Replay this step", systemImage: "arrow.counterclockwise")
                        .font(.subheadline.weight(.medium))
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .foregroundStyle(CounterPalette.teal)
                .accessibilityIdentifier("prep.replay")
            }
        }
        .onChange(of: session.isReady, initial: true) { _, ready in onCompletionChanged(ready) }
    }
}

struct MakiBoardBridge: UIViewControllerRepresentable {
    let session: MakiBenchSession
    func makeUIViewController(context: Context) -> MakiBenchCanvasController {
        MakiBenchCanvasController(session: session)
    }
    func updateUIViewController(_ controller: MakiBenchCanvasController, context: Context) {
        controller.bind(session)
    }
    static func dismantleUIViewController(_ controller: MakiBenchCanvasController, coordinator: ()) {
        controller.detach()
    }
}
