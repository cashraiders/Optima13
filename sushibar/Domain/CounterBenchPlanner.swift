import Foundation

/// Plans work for one mat and a six-roll cutting board. Setup is paid once per order.
/// After six rolls an additional minute is budgeted to clear the board for the next group.
nonisolated enum CounterBenchPlanner {
    static let boardCapacity = 6

    static func benchMinutes(rolls: Int, firstRoll: Int, additionalRoll: Int) -> Int {
        let followingRolls = max(0, rolls - 1)
        return firstRoll + followingRolls * additionalRoll + followingRolls / boardCapacity
    }

    static func wrapper(for rolls: Int) -> [RollPortion] {
        [NoriIngredient.rice.portion(rolls), NoriIngredient.nori.portion(rolls)]
    }

    /// Keep a one-roll card compact. A batch cut list also states the full quantity to pull from each bin.
    static func cuttingPlan(_ instruction: String, fillings: [RollPortion], rolls: Int) -> String {
        guard rolls > 1 else { return instruction }
        let measures = fillings.map { "\($0.amount) \($0.name.lowercased())" }.joined(separator: ", ")
        return "\(instruction) For this batch, set out \(measures)."
    }

    static func wrappingPlan(_ instruction: String, rolls: Int) -> String {
        guard rolls > boardCapacity else { return instruction }
        let fullBoards = rolls / boardCapacity
        let lastBoard = rolls % boardCapacity
        let boards = fullBoards == 1 ? "one group" : "\(fullBoards) groups"
        let staging = lastBoard == 0 ? "Work in \(boards) of \(boardCapacity)." : "Work in \(boards) of \(boardCapacity), then finish the last \(lastBoard)."
        return "\(instruction) \(staging)"
    }

    /// One plate holds one cut roll. A larger ticket is grouped into board-sized runs on the pass.
    static func plateCount(rolls: Int, piecesPerRoll: Int) -> String {
        guard rolls > 1 else { return "Cut the roll into \(piecesPerRoll) pieces." }
        let total = rolls * piecesPerRoll
        let loads = (rolls + boardCapacity - 1) / boardCapacity
        let count = "Cut each roll into \(piecesPerRoll) pieces. Plate \(rolls) rolls (\(total) pieces)"
        return loads == 1 ? count + "." : count + " in \(loads) board loads."
    }
}

/// Validates the complete ingredient list before releasing any portions to a bench.
/// A failed allocation returns the named short or dated bin while leaving live stock intact.
nonisolated struct CounterBenchIssue: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

nonisolated struct CounterStockIssuePlan {
    let remaining: [CounterBin]
    let consumedIngredients: Set<String>

    static func allocate(card: RollCard, rolls: Int, bins: [CounterBin], now: Date) throws -> Self {
        guard (1...24).contains(rolls) else { throw CounterBenchIssue(message: "Choose between 1 and 24 rolls.") }
        var updated = bins
        var consumed: Set<String> = []
        for ingredient in card.ingredients {
            guard let index = updated.firstIndex(where: { $0.id == ingredient.id }) else {
                throw CounterBenchIssue(message: "Receive \(ingredient.name.lowercased()) in Pantry to start this ticket.")
            }
            let bin = updated[index]
            guard bin.portions >= rolls else {
                throw CounterBenchIssue(message: "\(ingredient.name) needs \(rolls) \(rolls == 1 ? "portion" : "portions") for this ticket. Pantry has \(bin.portions).")
            }
            guard bin.condition(on: now) != .expired else {
                throw CounterBenchIssue(message: "\(ingredient.name) is past its recorded date. Receive a fresh batch in Pantry.")
            }
            updated[index].portions -= rolls
            consumed.insert(ingredient.id)
        }
        return Self(remaining: updated, consumedIngredients: consumed)
    }
}
