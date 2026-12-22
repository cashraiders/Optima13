nonisolated enum TofuRecipeBook {
    static let plans: [CounterFormula] = [
        CounterFormula(SesameTofuSheet.prepareSesameTofu),
        CounterFormula(MisoTofuSheet.prepareMisoTofu),
        CounterFormula(ShisoTofuSheet.prepareShisoTofu),
        CounterFormula(GardenTofuSheet.prepareGardenTofu),
        CounterFormula(GingerTofuSheet.prepareGingerTofu),
        CounterFormula(MangoTofuSheet.prepareMangoTofu),
        CounterFormula(PepperTofuSheet.preparePepperTofu),
        CounterFormula(TamariTofuSheet.prepareTamariTofu),
        CounterFormula(TofuRedCabbageSheet.prepareTofuRedCabbage),
    ]
}

private nonisolated enum SesameTofuSheet {
    static func prepareSesameTofu(_ rolls: Int) -> RollCard {
        let filling = measureSesameTofuFilling(rolls)
        return RollCard(id: "sesame-tofu", title: "Sesame Tofu", subtitle: "Crisp cucumber and sesame complement firm tofu.", category: "Inside-out",
                 minutes: timeSesameTofuBatch(rolls), pieces: countSesameTofuPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutSesameTofuIngredients(rolls, filling), rollNote: shapeSesameTofu(rolls), serveNote: plateSesameTofu(rolls), artKey: "tofu")
    }

    private static func measureSesameTofuFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tofu, .sesame, .cucumber]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutSesameTofuIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the tofu and cut even batons, measure the toasted sesame, and cut the cucumber into narrow batons.", fillings: filling, rolls: rolls)
    }

    private static func shapeSesameTofu(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place tofu and cucumber on the nori. Tuck the filling in, then shape the cylinder with light pressure. Coat the rice lightly with sesame.", rolls: rolls)
    }

    private static func plateSesameTofu(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Turn the sesame-speckled edge toward the guest."
    }

    private static func timeSesameTofuBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countSesameTofuPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum MisoTofuSheet {
    static func prepareMisoTofu(_ rolls: Int) -> RollCard {
        let filling = measureMisoTofuFilling(rolls)
        return RollCard(id: "miso-tofu", title: "Miso Tofu", subtitle: "White miso and scallion season a thick tofu baton.", category: "Maki",
                 minutes: timeMisoTofuBatch(rolls), pieces: countMisoTofuPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutMisoTofuIngredients(rolls, filling), rollNote: shapeMisoTofu(rolls), serveNote: plateMisoTofu(rolls), artKey: "tofu")
    }

    private static func measureMisoTofuFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tofu, .miso, .scallion]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutMisoTofuIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the tofu and cut even batons, stir the miso smooth, and split the scallion lengthwise.", fillings: filling, rolls: rolls)
    }

    private static func shapeMisoTofu(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay tofu, miso, and scallion across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateMisoTofu(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Keep the miso line inside the cut edge."
    }

    private static func timeMisoTofuBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countMisoTofuPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum ShisoTofuSheet {
    static func prepareShisoTofu(_ rolls: Int) -> RollCard {
        let filling = measureShisoTofuFilling(rolls)
        return RollCard(id: "shiso-tofu", title: "Shiso Tofu", subtitle: "A tart ume stripe sits between tofu and shiso.", category: "Slim maki",
                 minutes: timeShisoTofuBatch(rolls), pieces: countShisoTofuPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutShisoTofuIngredients(rolls, filling), rollNote: shapeShisoTofu(rolls), serveNote: plateShisoTofu(rolls), artKey: "tofu")
    }

    private static func measureShisoTofuFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tofu, .shiso, .plum]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutShisoTofuIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the tofu and cut even batons, pat the shiso leaves dry and remove the stems, and stir the ume paste until spreadable.", fillings: filling, rolls: rolls)
    }

    private static func shapeShisoTofu(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep tofu, shiso, and ume paste in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateShisoTofu(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Nestle the slim cuts together, plum side up."
    }

    private static func timeShisoTofuBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countShisoTofuPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum GardenTofuSheet {
    static func prepareGardenTofu(_ rolls: Int) -> RollCard {
        let filling = measureGardenTofuFilling(rolls)
        return RollCard(id: "garden-tofu", title: "Garden Tofu", subtitle: "A square tofu core with green and orange stripes.", category: "Square maki",
                 minutes: timeGardenTofuBatch(rolls), pieces: countGardenTofuPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutGardenTofuIngredients(rolls, filling), rollNote: shapeGardenTofu(rolls), serveNote: plateGardenTofu(rolls), artKey: "tofu")
    }

    private static func measureGardenTofuFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tofu, .carrot, .spinach]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutGardenTofuIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the tofu and cut even batons, cut the carrot into fine matchsticks, and squeeze the blanched spinach and gather into a narrow bundle.", fillings: filling, rolls: rolls)
    }

    private static func shapeGardenTofu(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread rice on the nori, leaving the far edge bare. Lay tofu, carrot, and spinach across the center and roll shut. Press four flat sides through the mat.", rolls: rolls)
    }

    private static func plateGardenTofu(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Arrange with the flat sides level on the plate."
    }

    private static func timeGardenTofuBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 3)
    }

    private static func countGardenTofuPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum GingerTofuSheet {
    static func prepareGingerTofu(_ rolls: Int) -> RollCard {
        let filling = measureGingerTofuFilling(rolls)
        return RollCard(id: "ginger-tofu", title: "Ginger Tofu", subtitle: "Pickled ginger provides a bright finish for tofu.", category: "Maki",
                 minutes: timeGingerTofuBatch(rolls), pieces: countGingerTofuPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutGingerTofuIngredients(rolls, filling), rollNote: shapeGingerTofu(rolls), serveNote: plateGingerTofu(rolls), artKey: "tofu")
    }

    private static func measureGingerTofuFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tofu, .ginger, .cucumber]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutGingerTofuIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the tofu and cut even batons, drain the ginger and slice into ribbons, and cut the cucumber into narrow batons.", fillings: filling, rolls: rolls)
    }

    private static func shapeGingerTofu(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay tofu, ginger, and cucumber across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateGingerTofu(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Alternate the ginger and cucumber side toward the front."
    }

    private static func timeGingerTofuBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countGingerTofuPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum MangoTofuSheet {
    static func prepareMangoTofu(_ rolls: Int) -> RollCard {
        let filling = measureMangoTofuFilling(rolls)
        return RollCard(id: "mango-tofu", title: "Mango Tofu", subtitle: "Juicy mango and mint contrast the firm tofu.", category: "Inside-out",
                 minutes: timeMangoTofuBatch(rolls), pieces: countMangoTofuPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutMangoTofuIngredients(rolls, filling), rollNote: shapeMangoTofu(rolls), serveNote: plateMangoTofu(rolls), artKey: "tofu")
    }

    private static func measureMangoTofuFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tofu, .mango, .mint]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutMangoTofuIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the tofu and cut even batons, cut the mango into slender batons, and tear the mint leaves lengthwise.", fillings: filling, rolls: rolls)
    }

    private static func shapeMangoTofu(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place tofu, mango, and mint on the nori. Tuck the filling in, then shape the cylinder with light pressure.", rolls: rolls)
    }

    private static func plateMangoTofu(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Lift each piece from beneath to preserve the fruit."
    }

    private static func timeMangoTofuBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countMangoTofuPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum PepperTofuSheet {
    static func preparePepperTofu(_ rolls: Int) -> RollCard {
        let filling = measurePepperTofuFilling(rolls)
        return RollCard(id: "pepper-tofu", title: "Pepper Tofu", subtitle: "Roasted pepper and basil lend sweetness to tofu.", category: "Maki",
                 minutes: timePepperTofuBatch(rolls), pieces: countPepperTofuPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutPepperTofuIngredients(rolls, filling), rollNote: shapePepperTofu(rolls), serveNote: platePepperTofu(rolls), artKey: "tofu")
    }

    private static func measurePepperTofuFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tofu, .pepper, .basil]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutPepperTofuIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the tofu and cut even batons, blot and slice the roasted pepper, and tear the basil leaves along the midrib.", fillings: filling, rolls: rolls)
    }

    private static func shapePepperTofu(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay tofu, pepper, and basil across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func platePepperTofu(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Leave room between the cuts so the basil stays tucked in."
    }

    private static func timePepperTofuBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countPepperTofuPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum TamariTofuSheet {
    static func prepareTamariTofu(_ rolls: Int) -> RollCard {
        let filling = measureTamariTofuFilling(rolls)
        return RollCard(id: "tamari-tofu", title: "Tamari Tofu", subtitle: "Tamari-seasoned tofu paired with a slender asparagus spear.", category: "Slim maki",
                 minutes: timeTamariTofuBatch(rolls), pieces: countTamariTofuPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutTamariTofuIngredients(rolls, filling), rollNote: shapeTamariTofu(rolls), serveNote: plateTamariTofu(rolls), artKey: "tofu")
    }

    private static func measureTamariTofuFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tofu, .tamari, .asparagus]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutTamariTofuIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the tofu and cut even batons, measure the tamari, and trim the blanched asparagus to length.", fillings: filling, rolls: rolls)
    }

    private static func shapeTamariTofu(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep tofu, tamari, and asparagus in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateTamariTofu(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Keep the asparagus tips for the two end pieces."
    }

    private static func timeTamariTofuBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countTamariTofuPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum TofuRedCabbageSheet {
    static func prepareTofuRedCabbage(_ rolls: Int) -> RollCard {
        let filling = measureTofuRedCabbageFilling(rolls)
        return RollCard(id: "tofu-red-cabbage", title: "Tofu Red Cabbage", subtitle: "Shredded cabbage and ginger give tofu bite and color.", category: "Square maki",
                 minutes: timeTofuRedCabbageBatch(rolls), pieces: countTofuRedCabbagePieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutTofuRedCabbageIngredients(rolls, filling), rollNote: shapeTofuRedCabbage(rolls), serveNote: plateTofuRedCabbage(rolls), artKey: "tofu")
    }

    private static func measureTofuRedCabbageFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tofu, .cabbage, .ginger]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutTofuRedCabbageIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the tofu and cut even batons, shred the cabbage finely, and drain the ginger and slice into ribbons.", fillings: filling, rolls: rolls)
    }

    private static func shapeTofuRedCabbage(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread rice on the nori, leaving the far edge bare. Lay tofu, cabbage, and ginger across the center and roll shut. Press four flat sides through the mat.", rolls: rolls)
    }

    private static func plateTofuRedCabbage(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Place the purple seam at the top of each squared slice."
    }

    private static func timeTofuRedCabbageBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 3)
    }

    private static func countTofuRedCabbagePieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}
