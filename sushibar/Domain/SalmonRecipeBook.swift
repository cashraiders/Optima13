nonisolated enum SalmonRecipeBook {
    static let plans: [CounterFormula] = [
        CounterFormula(SalmonAvocadoSheet.prepareSalmonAvocado),
        CounterFormula(SpringSalmonSheet.prepareSpringSalmon),
        CounterFormula(LemonShisoSalmonSheet.prepareLemonShisoSalmon),
        CounterFormula(SesameSalmonSheet.prepareSesameSalmon),
        CounterFormula(SalmonScallionSheet.prepareSalmonScallion),
        CounterFormula(MisoSalmonSheet.prepareMisoSalmon),
        CounterFormula(SalmonPepperPressSheet.prepareSalmonPepperPress),
        CounterFormula(GingerSalmonSheet.prepareGingerSalmon),
        CounterFormula(SalmonBonitoSheet.prepareSalmonBonito),
    ]
}

private nonisolated enum SalmonAvocadoSheet {
    static func prepareSalmonAvocado(_ rolls: Int) -> RollCard {
        let filling = measureSalmonAvocadoFilling(rolls)
        return RollCard(id: "salmon-avocado", title: "Salmon Avocado", subtitle: "Cooked salmon and avocado wrapped in nori, with the rice on the outside.", category: "Uramaki",
                 minutes: timeSalmonAvocadoBatch(rolls), pieces: countSalmonAvocadoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutSalmonAvocadoIngredients(rolls, filling), rollNote: shapeSalmonAvocado(rolls), serveNote: plateSalmonAvocado(rolls), artKey: "salmon")
    }

    private static func measureSalmonAvocadoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.salmon, .avocado]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutSalmonAvocadoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Separate the cooked salmon into long flakes and slice the avocado lengthwise.", fillings: filling, rolls: rolls)
    }

    private static func shapeSalmonAvocado(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("On a covered mat, spread seasoned rice evenly over the nori. Turn it rice-side down. Lay the salmon and avocado across the lower third of the nori. Tuck with the mat and roll seam down.", rolls: rolls)
    }

    private static func plateSalmonAvocado(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Alternate the facing direction so the green and coral layers show."
    }

    private static func timeSalmonAvocadoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countSalmonAvocadoPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum SpringSalmonSheet {
    static func prepareSpringSalmon(_ rolls: Int) -> RollCard {
        let filling = measureSpringSalmonFilling(rolls)
        return RollCard(id: "spring-salmon", title: "Spring Salmon", subtitle: "Asparagus gives the center a clean snap.", category: "Slim maki",
                 minutes: timeSpringSalmonBatch(rolls), pieces: countSpringSalmonPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutSpringSalmonIngredients(rolls, filling), rollNote: shapeSpringSalmon(rolls), serveNote: plateSpringSalmon(rolls), artKey: "salmon")
    }

    private static func measureSpringSalmonFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.salmon, .asparagus, .chive]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutSpringSalmonIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Separate the cooked salmon into long flakes, trim the blanched asparagus to length, and trim the chives to the width of the roll.", fillings: filling, rolls: rolls)
    }

    private static func shapeSpringSalmon(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep salmon, asparagus, and chives in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateSpringSalmon(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Set the end pieces upright to show the asparagus tips."
    }

    private static func timeSpringSalmonBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countSpringSalmonPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum LemonShisoSalmonSheet {
    static func prepareLemonShisoSalmon(_ rolls: Int) -> RollCard {
        let filling = measureLemonShisoSalmonFilling(rolls)
        return RollCard(id: "lemon-shiso-salmon", title: "Lemon Shiso Salmon", subtitle: "Citrus zest and shiso lift the salmon.", category: "Inside-out",
                 minutes: timeLemonShisoSalmonBatch(rolls), pieces: countLemonShisoSalmonPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutLemonShisoSalmonIngredients(rolls, filling), rollNote: shapeLemonShisoSalmon(rolls), serveNote: plateLemonShisoSalmon(rolls), artKey: "salmon")
    }

    private static func measureLemonShisoSalmonFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.salmon, .shiso, .lemon]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutLemonShisoSalmonIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Separate the cooked salmon into long flakes, pat the shiso leaves dry and remove the stems, and finely grate the lemon zest.", fillings: filling, rolls: rolls)
    }

    private static func shapeLemonShisoSalmon(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place salmon, shiso, and lemon zest on the nori. Tuck the filling in, then shape the cylinder with light pressure.", rolls: rolls)
    }

    private static func plateLemonShisoSalmon(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Turn the shiso stripe toward the front of the plate."
    }

    private static func timeLemonShisoSalmonBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countLemonShisoSalmonPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum SesameSalmonSheet {
    static func prepareSesameSalmon(_ rolls: Int) -> RollCard {
        let filling = measureSesameSalmonFilling(rolls)
        return RollCard(id: "sesame-salmon", title: "Sesame Salmon", subtitle: "Toasted seed and cucumber against tender salmon.", category: "Inside-out",
                 minutes: timeSesameSalmonBatch(rolls), pieces: countSesameSalmonPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutSesameSalmonIngredients(rolls, filling), rollNote: shapeSesameSalmon(rolls), serveNote: plateSesameSalmon(rolls), artKey: "salmon")
    }

    private static func measureSesameSalmonFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.salmon, .sesame, .cucumber]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutSesameSalmonIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Separate the cooked salmon into long flakes, measure the toasted sesame, and cut the cucumber into narrow batons.", fillings: filling, rolls: rolls)
    }

    private static func shapeSesameSalmon(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place salmon and cucumber on the nori. Tuck the filling in, then shape the cylinder with light pressure. Coat the rice lightly with sesame.", rolls: rolls)
    }

    private static func plateSesameSalmon(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Keep the seed-speckled exterior facing up."
    }

    private static func timeSesameSalmonBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countSesameSalmonPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum SalmonScallionSheet {
    static func prepareSalmonScallion(_ rolls: Int) -> RollCard {
        let filling = measureSalmonScallionFilling(rolls)
        return RollCard(id: "salmon-scallion", title: "Salmon Scallion", subtitle: "A narrow roll with a bright onion edge.", category: "Slim maki",
                 minutes: timeSalmonScallionBatch(rolls), pieces: countSalmonScallionPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutSalmonScallionIngredients(rolls, filling), rollNote: shapeSalmonScallion(rolls), serveNote: plateSalmonScallion(rolls), artKey: "salmon")
    }

    private static func measureSalmonScallionFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.salmon, .scallion]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutSalmonScallionIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Separate the cooked salmon into long flakes and split the scallion lengthwise.", fillings: filling, rolls: rolls)
    }

    private static func shapeSalmonScallion(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep salmon and scallion in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateSalmonScallion(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Line the pieces up in pairs, keeping the scallion visible."
    }

    private static func timeSalmonScallionBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 5, additionalRoll: 3)
    }

    private static func countSalmonScallionPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum MisoSalmonSheet {
    static func prepareMisoSalmon(_ rolls: Int) -> RollCard {
        let filling = measureMisoSalmonFilling(rolls)
        return RollCard(id: "miso-salmon", title: "Miso Salmon", subtitle: "Sweet white miso threads through salmon and spinach.", category: "Maki",
                 minutes: timeMisoSalmonBatch(rolls), pieces: countMisoSalmonPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutMisoSalmonIngredients(rolls, filling), rollNote: shapeMisoSalmon(rolls), serveNote: plateMisoSalmon(rolls), artKey: "salmon")
    }

    private static func measureMisoSalmonFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.salmon, .miso, .spinach]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutMisoSalmonIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Separate the cooked salmon into long flakes, stir the miso smooth, and squeeze the blanched spinach and gather into a narrow bundle.", fillings: filling, rolls: rolls)
    }

    private static func shapeMisoSalmon(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay salmon, miso, and spinach across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateMisoSalmon(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Wipe the blade between cuts to keep the miso off the rice."
    }

    private static func timeMisoSalmonBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countMisoSalmonPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum SalmonPepperPressSheet {
    static func prepareSalmonPepperPress(_ rolls: Int) -> RollCard {
        let filling = measureSalmonPepperPressFilling(rolls)
        return RollCard(id: "salmon-pepper-press", title: "Salmon Pepper Press", subtitle: "Sweet red pepper gives this squared roll a second stripe.", category: "Square maki",
                 minutes: timeSalmonPepperPressBatch(rolls), pieces: countSalmonPepperPressPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutSalmonPepperPressIngredients(rolls, filling), rollNote: shapeSalmonPepperPress(rolls), serveNote: plateSalmonPepperPress(rolls), artKey: "salmon")
    }

    private static func measureSalmonPepperPressFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.salmon, .pepper]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutSalmonPepperPressIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Separate the cooked salmon into long flakes and blot and slice the roasted pepper.", fillings: filling, rolls: rolls)
    }

    private static func shapeSalmonPepperPress(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread rice on the nori, leaving the far edge bare. Lay salmon and pepper across the center and roll shut. Press four flat sides through the mat.", rolls: rolls)
    }

    private static func plateSalmonPepperPress(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Align the flat sides along the edge of the plate."
    }

    private static func timeSalmonPepperPressBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countSalmonPepperPressPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum GingerSalmonSheet {
    static func prepareGingerSalmon(_ rolls: Int) -> RollCard {
        let filling = measureGingerSalmonFilling(rolls)
        return RollCard(id: "ginger-salmon", title: "Ginger Salmon", subtitle: "Pickled ginger cuts through the rich salmon.", category: "Maki",
                 minutes: timeGingerSalmonBatch(rolls), pieces: countGingerSalmonPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutGingerSalmonIngredients(rolls, filling), rollNote: shapeGingerSalmon(rolls), serveNote: plateGingerSalmon(rolls), artKey: "salmon")
    }

    private static func measureGingerSalmonFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.salmon, .ginger, .carrot]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutGingerSalmonIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Separate the cooked salmon into long flakes, drain the ginger and slice into ribbons, and cut the carrot into fine matchsticks.", fillings: filling, rolls: rolls)
    }

    private static func shapeGingerSalmon(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay salmon, ginger, and carrot across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateGingerSalmon(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Fan the cuts to reveal the fine carrot and ginger."
    }

    private static func timeGingerSalmonBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countGingerSalmonPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum SalmonBonitoSheet {
    static func prepareSalmonBonito(_ rolls: Int) -> RollCard {
        let filling = measureSalmonBonitoFilling(rolls)
        return RollCard(id: "salmon-bonito", title: "Salmon Bonito", subtitle: "Bonito flakes and scallion deepen the flavor of cooked salmon.", category: "Maki",
                 minutes: timeSalmonBonitoBatch(rolls), pieces: countSalmonBonitoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutSalmonBonitoIngredients(rolls, filling), rollNote: shapeSalmonBonito(rolls), serveNote: plateSalmonBonito(rolls), artKey: "salmon")
    }

    private static func measureSalmonBonitoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.salmon, .katsuobushi, .scallion]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutSalmonBonitoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Separate the cooked salmon into long flakes, loosen the bonito flakes in a dry bowl, and split the scallion lengthwise.", fillings: filling, rolls: rolls)
    }

    private static func shapeSalmonBonito(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay salmon, bonito flakes, and scallion across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateSalmonBonito(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Cut with the seam underneath and show the salmon flakes on each face."
    }

    private static func timeSalmonBonitoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countSalmonBonitoPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}
