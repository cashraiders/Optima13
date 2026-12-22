import SwiftUI

struct TicketComposerScreen: View {
    @EnvironmentObject private var ledger: NoriLedger
    @Environment(\.dismiss) private var dismiss
    var initialRecipeID: String? = nil
    @State private var selectedID: String?
    @State private var quantity = 1
    @State private var destination = ""
    @State private var problem: String?
    @FocusState private var editingLabel: Bool

    private var selectedCard: RollCard? {
        let selection = selectedID ?? initialRecipeID
        return ledger.menuRecipes.first { $0.id == selection } ?? ledger.menuRecipes.first
    }

    var body: some View {
        DeskPage {
            DeskHeading(eyebrow: ledger.activeStation.name, title: "New ticket")
            if let card = selectedCard {
                DeskSectionLine(title: "From the service menu")
                NavigationLink {
                    TicketRecipePicker(selectedID: card.id) { id in
                        selectedID = id
                        problem = nil
                    }
                } label: {
                    HStack(spacing: CounterSpace.s14) {
                        DeskRollThumbnail(kind: card.artKey, size: 78)
                        VStack(alignment: .leading, spacing: CounterSpace.s5) {
                            DeskCaption(text: card.category)
                            Text(card.title)
                                .font(.headline)
                                .foregroundStyle(CounterPalette.ink)
                        }
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.caption.weight(.bold)).foregroundStyle(CounterPalette.orange)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Choose recipe, " + card.title)
                DeskRule()
                DeskPanel {
                    Stepper(value: $quantity, in: 1...24) {
                        VStack(alignment: .leading, spacing: CounterSpace.s4) {
                            DeskCaption(text: "Batch size")
                            Text(quantity == 1 ? "1 roll" : "\(quantity) rolls")
                                .font(.title3.weight(.semibold))
                        }
                    }
                    DeskRule()
                    Label("\(card.pieces * quantity) pieces on the pass", systemImage: "square.grid.3x3")
                        .font(.subheadline)
                        .foregroundStyle(CounterPalette.muted)
                }
                VStack(alignment: .leading, spacing: CounterSpace.s9) {
                    DeskCaption(text: "Seat, table or pickup name · optional")
                    TextField("Counter", text: $destination, prompt: Text("Counter").foregroundStyle(CounterPalette.muted))
                        .textFieldStyle(.plain)
                        .padding(CounterSpace.s14)
                        .background(CounterPalette.surface, in: RoundedRectangle(cornerRadius: CounterRadius.r10))
                        .overlay { RoundedRectangle(cornerRadius: CounterRadius.r10).strokeBorder(CounterPalette.line) }
                        .focused($editingLabel)
                        .submitLabel(.done)
                        .onChange(of: destination) { _, value in
                            if value.count > 48 { destination = String(value.prefix(48)) }
                            problem = nil
                        }
                        .accessibilityIdentifier("ticket.destination")
                }
                if let problem { DeskMessage(text: problem) }
                Button {
                    editingLabel = false
                    let name = destination.trimmingCharacters(in: .whitespacesAndNewlines)
                    if let issue = ledger.addTicket(recipeID: card.id, quantity: quantity, label: name) {
                        problem = issue
                    } else {
                        dismiss()
                    }
                } label: {
                    DeskPrimaryLabel(title: "Add to queue", symbol: "arrow.right")
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ticket.create")
            } else {
                DeskEmptyState(symbol: "menucard", title: "Build your service menu", detail: "Choose a recipe from the book and add it to this station’s menu before writing a ticket.")
                NavigationLink {
                    RecipeDeskScreen()
                } label: {
                    DeskPrimaryLabel(title: "Open recipe book", symbol: "arrow.right")
                }
                .buttonStyle(.plain)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
        }
    }
}

private struct TicketRecipePicker: View {
    @EnvironmentObject private var ledger: NoriLedger
    @Environment(\.dismiss) private var dismiss
    var selectedID: String
    var select: (String) -> Void
    @State private var query = ""

    var body: some View {
        DeskPage {
            DeskHeading(eyebrow: "Service menu", title: "Choose a roll")
            DeskSearch(prompt: "Find a menu recipe", text: $query)
            let cards = ledger.menuRecipes.filter { query.isEmpty || $0.title.localizedCaseInsensitiveContains(query) }
            if cards.isEmpty {
                DeskEmptyState(symbol: "magnifyingglass", title: "No matching rolls", detail: "Try a shorter name or clear the search.")
            }
            LazyVStack(spacing: CounterSpace.s0) {
                ForEach(cards) { card in
                    Button {
                        select(card.id)
                        dismiss()
                    } label: {
                        HStack(spacing: CounterSpace.s14) {
                            DeskRollThumbnail(kind: card.artKey, size: 48)
                            Text(card.title).font(.headline)
                            Spacer()
                            if selectedID == card.id {
                                Image(systemName: "checkmark").foregroundStyle(CounterPalette.teal)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, CounterSpace.s10)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    DeskRule()
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct TicketWorkbenchScreen: View {
    @EnvironmentObject private var ledger: NoriLedger
    @Environment(\.dismiss) private var dismiss
    @Environment(\.counterPreferences) private var defaults
    var ticketID: String
    @State private var completedPhase: String?
    @State private var problem: String?

    private var ticket: CounterTicket? {
        ledger.ticket(id: ticketID)
    }

    var body: some View {
        DeskPage {
            if let ticket {
                let plan = ledger.plannedBatch(for: ticket)
                let card = plan.card
                let stage = ticket.stage
                DeskHeading(eyebrow: "Ticket #\(ticket.number)  /  \(ticket.label)", title: card.title)
                HStack(spacing: CounterSpace.s12) {
                    DeskRollThumbnail(kind: card.artKey, size: 74)
                    VStack(alignment: .leading, spacing: CounterSpace.s8) {
                        Text(ticket.quantity == 1 ? "1 roll · \(card.pieces) pieces" : "\(ticket.quantity) rolls · \(card.pieces) pieces")
                            .font(.headline)
                        Label(ledger.activeStation.name, systemImage: "storefront")
                            .font(.subheadline).foregroundStyle(CounterPalette.muted)
                        if stage != .served {
                            let estimate = plan.estimate
                            let adjustment = estimate.difference.formatted(.number.sign(strategy: .always()))
                            let suffix = estimate.difference == 0 ? "" : " (\(adjustment) min with setup)"
                            Label("\(estimate.minutes) min estimate" + suffix, systemImage: "timer")
                                .font(.counterLabel(12)).foregroundStyle(CounterPalette.teal)
                            if ticket.quantity > CounterBenchPlanner.boardCapacity {
                                Text("Stage up to \(estimate.boardCapacity) rolls across the available boards.")
                                    .font(.caption).foregroundStyle(CounterPalette.muted)
                            }
                        }
                    }
                }
                if stage != .served {
                    let phaseID = ticket.id + stage.rawValue
                    TicketStepStrip(stage: stage)
                    if stage != .queued {
                        MakiWorkSurface(ticket: ticket, card: card) { isReady in
                            completedPhase = isReady ? phaseID : nil
                        }
                        .id(phaseID)
                    }
                    DeskPanel {
                        DeskCaption(text: stepHeading(stage), color: CounterPalette.orange)
                        Text(stepBody(stage, card: card))
                            .font(.body)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let problem {
                        DeskMessage(text: problem)
                        NavigationLink {
                            PantryDeskScreen()
                        } label: {
                            DeskTextButton(title: "Check pantry stock", symbol: "shippingbox")
                        }
                        .buttonStyle(.plain)
                    }
                    Button {
                        problem = ledger.advance(ticketID: ticket.id)
                        if problem == nil, stage != .queued {
                            MakiBenchNotebook(defaults: defaults).erase(ticketID: ticket.id)
                        }
                    } label: {
                        DeskPrimaryLabel(title: stepAction(stage), symbol: stage == .plating ? "checkmark" : "arrow.right")
                    }
                    .buttonStyle(.plain)
                    .disabled(stage != .queued && completedPhase != phaseID)
                    .accessibilityIdentifier("ticket.advance")
                } else {
                    DeskPanel {
                        Label("Served", systemImage: "checkmark.seal.fill")
                            .font(.headline).foregroundStyle(CounterPalette.teal)
                        Text("This ticket is filed in the station’s service history.")
                            .font(.subheadline).foregroundStyle(CounterPalette.muted)
                    }
                    Button { dismiss() } label: {
                        DeskPrimaryLabel(title: "Done", symbol: "checkmark")
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("Back to station")
                }
                DeskSectionLine(title: "Ingredients for this ticket")
                RollIngredientsList(portions: card.ingredients)
            } else {
                DeskEmptyState(symbol: "ticket", title: "Ticket unavailable", detail: "The active station has changed. Return to the station to choose a current ticket.")
                Button("Return to station") { dismiss() }
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .navigationTitle("Ticket workbench")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func stepHeading(_ stage: CounterStage) -> String {
        switch stage {
        case .queued: "Before you begin"
        case .slicing: "01   /   Slice"
        case .rolling: "02   /   Roll"
        case .plating: "03   /   Plate"
        case .served: "Service complete"
        }
    }

    private func stepBody(_ stage: CounterStage, card: RollCard) -> String {
        switch stage {
        case .queued: "Set out the ingredients listed below. Starting this ticket deducts its portions from the pantry."
        case .slicing: card.sliceNote
        case .rolling: card.rollNote
        case .plating: card.serveNote
        case .served: "This ticket has been served."
        }
    }

    private func stepAction(_ stage: CounterStage) -> String {
        switch stage {
        case .queued: "Start slicing"
        case .slicing: "Finish slicing"
        case .rolling: "Finish rolling"
        case .plating: "Mark as served"
        case .served: "Done"
        }
    }
}

private struct TicketStepStrip: View {
    var stage: CounterStage
    private let steps: [CounterStage] = [.slicing, .rolling, .plating]

    var body: some View {
        HStack(spacing: CounterSpace.s6) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                let current = steps.firstIndex(of: stage) ?? -1
                VStack(alignment: .leading, spacing: CounterSpace.s6) {
                    Capsule()
                        .fill(index <= current ? CounterPalette.teal : CounterPalette.line)
                        .frame(height: 4)
                    DeskCaption(text: ["Slice", "Roll", "Plate"][index],
                                color: index == current ? CounterPalette.teal : CounterPalette.muted)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Current step, " + stage.title)
    }
}
