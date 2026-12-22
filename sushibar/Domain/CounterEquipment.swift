import Foundation

/// Ticket planning estimates are separate from recipe yield, inventory, and kitchen date labels.
nonisolated struct CounterPrepEstimate {
    let minutes: Int
    let standardMinutes: Int
    let boardCapacity: Int
    var difference: Int { minutes - standardMinutes }
}

/// The standard timing on every recipe assumes the starter mat, paddle and one six-roll board.
/// Extra boards stage two groups side by side. They reduce changeovers without changing the cut size.
nonisolated enum CounterEquipment: String, CaseIterable {
    case mat = "Bamboo mat"
    case paddle = "Rice paddle"
    case boards = "Prep boards"
    case trays = "Serving trays"
    case rail = "Chilled rail"
    case tickets = "Ticket rail"

    static let options = allCases.map(\.rawValue)

    static func effect(of name: String) -> String {
        guard let tool = Self(rawValue: name) else { return "" }
        switch tool {
        case .mat: return "A ready mat avoids one minute of setup per ticket."
        case .paddle: return "A rice paddle avoids one minute of spreading per six-roll group."
        case .boards: return "Stage up to twelve rolls across two boards and skip every other board change."
        case .trays: return "Stage four rolls together at the pass to save a minute per full group."
        case .rail: return "Keep fillings within reach and save a minute on recipes with three or more fillings."
        case .tickets: return "Keep multi-roll orders together and save a minute at handoff."
        }
    }

    static func estimate(standard: RollCard, rolls: Int, equipment: Set<String>) -> CounterPrepEstimate {
        let board = CounterBenchPlanner.boardCapacity
        let capacity = equipment.contains(boards.rawValue) ? board * 2 : board
        let followingRolls = max(0, rolls - 1)
        let standardChanges = followingRolls / board
        let actualChanges = followingRolls / capacity
        var minutes = standard.minutes - (standardChanges - actualChanges)
        if !equipment.contains(mat.rawValue) { minutes += 1 }
        if !equipment.contains(paddle.rawValue) { minutes += 1 + standardChanges }
        if equipment.contains(trays.rawValue) { minutes -= rolls / 4 }
        if equipment.contains(rail.rawValue) && standard.ingredients.count >= 5 { minutes -= 1 }
        if equipment.contains(tickets.rawValue) && rolls > 1 { minutes -= 1 }
        return CounterPrepEstimate(minutes: max(1, minutes), standardMinutes: standard.minutes, boardCapacity: capacity)
    }
}
