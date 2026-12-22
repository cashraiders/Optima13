nonisolated struct CounterFormula {
    let assemble: (Int) -> RollCard

    init(_ assemble: @escaping (Int) -> RollCard) {
        self.assemble = assemble
    }
}

nonisolated enum CounterFormulas {
    private static let sections: [[CounterFormula]] = [
        SalmonRecipeBook.plans,
        CucumberRecipeBook.plans,
        ShrimpRecipeBook.plans,
        MushroomRecipeBook.plans,
        TunaRecipeBook.plans,
        CrabRecipeBook.plans,
        TofuRecipeBook.plans,
        EggRecipeBook.plans,
        AvocadoRecipeBook.plans,
        SweetpotatoRecipeBook.plans,
        PickleRecipeBook.plans
    ]

    private static let recipes = sections.flatMap { $0 }.map { ($0.assemble(1), $0) }
    static let index = Dictionary(uniqueKeysWithValues: recipes.map { ($0.0.id, $0.0) })
    static let ordered = recipes.map { $0.0 }
    static let plans = Dictionary(uniqueKeysWithValues: recipes.map { ($0.0.id, $0.1) })
}
