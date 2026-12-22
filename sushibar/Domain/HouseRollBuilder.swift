import Foundation

/// Builds a menu card and its measured ticket batches from the same ingredients.
/// A restored custom card already contains the wrapper. Normalize it here so
/// repeated scaling can never double the rice or nori.
nonisolated struct HouseRollBuilder {
    let id: String
    let title: String
    private var note = ""
    private var extras: [NoriIngredient] = []

    init(id: String, title: String) {
        self.id = id
        self.title = title
    }

    func noted(_ subtitle: String) -> Self {
        var card = self
        card.note = subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        return card
    }

    func filled(with selected: [NoriIngredient]) -> Self {
        var card = self
        card.extras = selected.filter { $0 != .rice && $0 != .nori }
        return card
    }

    func assemble(rolls: Int) -> RollCard {
        let measures = extras.map { $0.portion(rolls) }
        let names = measures.map { $0.name.lowercased() }.joined(separator: ", ")
        let pictured: Set<NoriIngredient> = [.salmon, .shrimp, .mushroom, .egg, .tuna, .crab, .tofu, .avocado, .cucumber, .sweetPotato]
        let art = extras.first(where: pictured.contains)?.rawValue ?? "cucumber"
        let cutting = "Measure \(names). Cut firm fillings into narrow strips and drain any excess liquid."
        let wrapping = "Cover each nori sheet with seasoned rice, leaving a bare edge. Line the fillings across the lower third, then tuck the mat and roll seam down."
        return RollCard(
            id: id, title: title, subtitle: note.isEmpty ? "House roll with \(names)." : note,
            category: "House recipe",
            minutes: CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 4 + extras.count, additionalRoll: 3),
            pieces: 8 * rolls, ingredients: CounterBenchPlanner.wrapper(for: rolls) + measures,
            sliceNote: CounterBenchPlanner.cuttingPlan(cutting, fillings: measures, rolls: rolls),
            rollNote: CounterBenchPlanner.wrappingPlan(wrapping, rolls: rolls),
            serveNote: CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8) + " Arrange the pieces with the filling visible.",
            artKey: art.lowercased()
        )
    }
}
