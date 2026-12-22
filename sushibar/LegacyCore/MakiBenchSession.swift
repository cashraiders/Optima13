import Foundation
import Combine

/// A plating station lays out individual pieces for one roll and complete roll sets for a larger batch.
enum MakiBenchPhase: String, Codable {
    case slicing, rolling, plating
}

struct MakiBenchPlan: Equatable {
    let ticketID: String
    let phase: MakiBenchPhase
    let targets: [String]
    let groupsWholeRolls: Bool

    static func prepare(ticket: CounterTicket, batch: RollCard) -> Self? {
        switch ticket.stage {
        case .slicing:
            let fillings = batch.ingredients.filter { $0.id != "rice" && $0.id != "nori" }
            let labels = fillings.isEmpty ? ["Nori sheet"] : fillings.map(\.name)
            return Self(ticketID: ticket.id, phase: .slicing, targets: labels, groupsWholeRolls: false)
        case .rolling:
            return Self(ticketID: ticket.id, phase: .rolling, targets: ["Seal the roll"], groupsWholeRolls: false)
        case .plating:
            let grouped = ticket.quantity > 1
            let count = max(1, grouped ? ticket.quantity : batch.pieces)
            let labels = (1...count).map { grouped ? "Roll set \($0)" : "Piece \($0)" }
            return Self(ticketID: ticket.id, phase: .plating, targets: labels, groupsWholeRolls: grouped)
        case .queued, .served:
            return nil
        }
    }

    var instruction: String {
        switch phase {
        case .slicing: "Tap each filling or draw across the board to slice it."
        case .rolling: "Drag the bamboo mat from the left grip to the seam."
        case .plating: groupsWholeRolls ? "Tap each tray to plate a complete roll set." : "Tap each place on the platter to add a cut piece."
        }
    }

    func actionName(at index: Int?) -> String {
        guard let index, targets.indices.contains(index) else { return "Station step complete" }
        switch phase {
        case .slicing: return "Slice " + targets[index].lowercased()
        case .rolling: return "Roll the mat"
        case .plating: return "Plate " + targets[index].lowercased()
        }
    }
}

private struct MakiBenchMark: Codable {
    let ticketID: String
    let phase: MakiBenchPhase
    let targets: [String]
    let finished: Set<Int>
}

/// Stores in-progress handwork independently of pantry reservation and ticket advancement.
struct MakiBenchNotebook {
    static let key = "nori.counter.prep.progress.v1"
    let defaults: UserDefaults

    func recover(_ plan: MakiBenchPlan) -> Set<Int> {
        guard let data = defaults.dictionary(forKey: Self.key)?[plan.ticketID] as? Data,
              let stored = try? JSONDecoder().decode(MakiBenchMark.self, from: data),
              stored.ticketID == plan.ticketID, stored.phase == plan.phase, stored.targets == plan.targets else { return [] }
        return stored.finished.intersection(plan.targets.indices)
    }

    func record(_ completed: Set<Int>, for plan: MakiBenchPlan) {
        guard !completed.isEmpty else {
            erase(ticketID: plan.ticketID)
            return
        }
        let mark = MakiBenchMark(ticketID: plan.ticketID, phase: plan.phase, targets: plan.targets, finished: completed)
        guard let data = try? JSONEncoder().encode(mark) else { return }
        var entries = defaults.dictionary(forKey: Self.key) ?? [:]
        entries[plan.ticketID] = data
        defaults.set(entries, forKey: Self.key)
    }

    func erase(ticketID: String) {
        var entries = defaults.dictionary(forKey: Self.key) ?? [:]
        guard entries.removeValue(forKey: ticketID) != nil else { return }
        if entries.isEmpty { defaults.removeObject(forKey: Self.key) }
        else { defaults.set(entries, forKey: Self.key) }
    }

}

@MainActor
final class MakiBenchSession: ObservableObject {
    let plan: MakiBenchPlan
    private let notebook: MakiBenchNotebook
    @Published private(set) var finished: Set<Int>

    init(plan: MakiBenchPlan, defaults: UserDefaults = .standard) {
        self.plan = plan
        self.notebook = MakiBenchNotebook(defaults: defaults)
        self.finished = notebook.recover(plan)
    }

    var isReady: Bool { finished.count == plan.targets.count }
    var nextTarget: Int? { plan.targets.indices.first { !finished.contains($0) } }

    func complete(_ index: Int) {
        guard plan.targets.indices.contains(index), !finished.contains(index) else { return }
        var result = finished
        result.insert(index)
        notebook.record(result, for: plan)
        finished = result
    }

    func performNext() {
        if let nextTarget { complete(nextTarget) }
    }

    func replay() {
        guard !finished.isEmpty else { return }
        notebook.record([], for: plan)
        finished = []
    }
}
