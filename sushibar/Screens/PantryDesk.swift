import SwiftUI

private enum PantryWindow: String, CaseIterable {
    case all = "All stock"
    case dates = "Check dates"
    case empty = "Empty"
}

struct PantryDeskScreen: View {
    @EnvironmentObject private var ledger: NoriLedger
    @State private var window: PantryWindow
    @State private var editing: CounterBin?
    @State private var query = ""
    @State private var stockIssue: String?

    init(checkDatesFirst: Bool = false) {
        _window = State(initialValue: checkDatesFirst ? .dates : .all)
    }

    private var datedBins: [CounterBin] {
        ledger.pantry.filter { $0.status == .expired || $0.status == .useToday }
    }

    private var needsStock: Int {
        ledger.pantry.filter { $0.portions == 0 }.count
    }

    private var visibleBins: [CounterBin] {
        let bins: [CounterBin]
        switch window {
        case .all: bins = ledger.pantry
        case .dates: bins = datedBins
        case .empty: bins = ledger.pantry.filter { $0.portions == 0 }
        }
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return bins.filter { needle.isEmpty || $0.name.localizedCaseInsensitiveContains(needle) }
    }

    var body: some View {
        DeskPage {
            let bins = visibleBins
            DeskHeading(eyebrow: ledger.activeStation.name, title: "Pantry")
            VStack(alignment: .leading, spacing: CounterSpace.s15) {
                HStack {
                    DeskCaption(text: "Stock check", color: CounterPalette.teal)
                    Spacer()
                    Image(systemName: "shippingbox")
                        .foregroundStyle(CounterPalette.ink)
                        .accessibilityHidden(true)
                }
                HStack(spacing: CounterSpace.s0) {
                    pantryMetric(count: ledger.pantry.count, text: "Stock bins", filter: .all)
                    Rectangle().fill(CounterPalette.line).frame(width: 1, height: 43)
                    pantryMetric(count: datedBins.count, text: "Check dates", filter: .dates)
                    Rectangle().fill(CounterPalette.line).frame(width: 1, height: 43)
                    pantryMetric(count: needsStock, text: "Empty", filter: .empty)
                }
            }
            .padding(CounterSpace.s18)
            .background(CounterPalette.raised, in: RoundedRectangle(cornerRadius: CounterRadius.r16))
            if ledger.canUndoStock || ledger.canRedoStock {
                HStack {
                    Button { stockIssue = ledger.undoStock() } label: {
                        Label("Undo edit", systemImage: "arrow.uturn.backward")
                    }
                    .disabled(!ledger.canUndoStock)
                    .accessibilityIdentifier("pantry.undo")
                    Spacer()
                    Button { stockIssue = ledger.redoStock() } label: {
                        Label("Redo edit", systemImage: "arrow.uturn.forward")
                    }
                    .disabled(!ledger.canRedoStock)
                    .accessibilityIdentifier("pantry.redo")
                }
                .font(.subheadline.weight(.semibold))
                .buttonStyle(.bordered)
            }
            if let stockIssue { DeskMessage(text: stockIssue) }
            DeskSearch(prompt: "Find an ingredient", text: $query)
            Picker("Show pantry bins", selection: $window) {
                ForEach(PantryWindow.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            DeskSectionLine(title: "Ingredient bins", detail: "\(bins.count)")
            if bins.isEmpty {
                DeskEmptyState(symbol: window == .all ? "magnifyingglass" : "checkmark.circle",
                               title: query.isEmpty ? "All clear here" : "No matching bins",
                               detail: query.isEmpty ? "There are no bins in this group at the current station." : "Try searching by a shorter ingredient name.")
            } else {
                LazyVStack(spacing: CounterSpace.s0) {
                    ForEach(bins) { bin in
                        Button { editing = bin } label: { PantryBinRow(bin: bin) }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("pantry.bin." + bin.id)
                        DeskRule()
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $editing) { bin in
            NavigationStack { BatchLabelEditor(bin: bin) }
                .presentationDragIndicator(.visible)
        }
    }

    private func pantryMetric(count: Int, text: String, filter: PantryWindow) -> some View {
        Button {
            window = filter
            query = ""
        } label: {
            VStack(alignment: .leading, spacing: CounterSpace.s3) {
                Text(String(format: "%02d", count))
                    .font(.system(.title, design: .monospaced, weight: .medium))
                Text(text).font(.caption)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, filter == .all ? CounterSpace.s0 : CounterSpace.s12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(CounterPalette.ink)
        .accessibilityLabel("\(count) \(text). Show bins")
    }
}

private struct PantryBinRow: View {
    let bin: CounterBin

    var body: some View {
        HStack(spacing: CounterSpace.s13) {
            Image(systemName: binGlyph(bin.id))
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(CounterPalette.teal)
                .frame(width: 44, height: 44)
                .background(CounterPalette.teal.opacity(0.08), in: RoundedRectangle(cornerRadius: CounterRadius.r12))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: CounterSpace.s4) {
                Text(bin.name).font(.body.weight(.semibold))
                Text("\(bin.portions) portions · \(bin.bestBy.formatted(.dateTime.locale(Locale(identifier: "en_US")).month(.abbreviated).day()))")
                    .font(.caption).foregroundStyle(CounterPalette.muted)
            }
            Spacer(minLength: CounterSpace.s4)
            Text(bin.status.title)
                .font(.system(.caption2, design: .monospaced, weight: .semibold))
                .foregroundStyle(bin.status == .ready ? CounterPalette.teal : CounterPalette.orange)
            Image(systemName: "chevron.right")
                .font(.caption2.weight(.bold)).foregroundStyle(CounterPalette.muted)
                .accessibilityHidden(true)
        }
        .padding(.vertical, CounterSpace.s11)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func binGlyph(_ id: String) -> String {
        switch id {
        case "salmon", "tuna", "shrimp", "crab": "fish"
        case "rice", "sesame": "circle.grid.3x3"
        case "egg": "oval"
        case "nori": "square.3.layers.3d"
        case "tofu": "cube"
        case "carrot", "daikon", "sweetPotato": "carrot"
        default: "leaf"
        }
    }
}

private struct BatchLabelEditor: View {
    let bin: CounterBin
    @EnvironmentObject private var ledger: NoriLedger
    @Environment(\.dismiss) private var dismiss
    @State private var portions: String
    @State private var bestBy: Date
    @State private var problem: String?
    @FocusState private var typing: Bool

    init(bin: CounterBin) {
        self.bin = bin
        _portions = State(initialValue: String(bin.portions))
        _bestBy = State(initialValue: bin.bestBy)
    }

    var body: some View {
        DeskPage {
            DeskHeading(eyebrow: "Pantry   /   Bin label", title: bin.name)
            DeskPanel {
                DeskCaption(text: "Portions on hand")
                HStack(spacing: CounterSpace.s12) {
                    TextField("0", text: $portions, prompt: Text("0").foregroundStyle(CounterPalette.muted))
                        .font(.system(.largeTitle, design: .monospaced, weight: .medium))
                        .keyboardType(.numberPad)
                        .focused($typing)
                        .accessibilityLabel("Portions on hand")
                        .accessibilityIdentifier("pantry.portions")
                    Stepper("Change portions", value: Binding(get: {
                        min(999, max(0, Int(portions) ?? 0))
                    }, set: { value in
                        portions = String(value)
                        problem = nil
                    }), in: 0...999)
                    .labelsHidden()
                }
                Text("One portion supplies one roll. Enter the total available in this bin.")
                    .font(.subheadline).foregroundStyle(CounterPalette.muted)
            }
            DeskPanel {
                DatePicker("Best-by date", selection: $bestBy, displayedComponents: .date)
                    .font(.headline)
                    .datePickerStyle(.compact)
                Text("Copy the date from your kitchen’s batch label. The station checks it before starting a ticket.")
                    .font(.subheadline).foregroundStyle(CounterPalette.muted)
            }
            if let problem { DeskMessage(text: problem) }
            Button {
                typing = false
                guard let amount = Int(portions), (0...999).contains(amount) else {
                    problem = "Enter a whole number from 0 to 999."
                    return
                }
                if let issue = ledger.updateBin(id: bin.id, portions: amount, bestBy: bestBy) {
                    problem = issue
                } else {
                    dismiss()
                }
            } label: {
                DeskPrimaryLabel(title: "Save bin label", symbol: "checkmark")
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("pantry.save")
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
        }
    }

}
