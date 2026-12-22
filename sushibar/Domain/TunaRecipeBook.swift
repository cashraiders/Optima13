nonisolated enum TunaRecipeBook {
    static let plans: [CounterFormula] = [
        CounterFormula(TunaScallionSheet.prepareTunaScallion),
        CounterFormula(TunaAvocadoSheet.prepareTunaAvocado),
        CounterFormula(LemonTunaSheet.prepareLemonTuna),
        CounterFormula(GingerTunaSheet.prepareGingerTuna),
        CounterFormula(UmeTunaSheet.prepareUmeTuna),
        CounterFormula(SweetCornTunaSheet.prepareSweetCornTuna),
        CounterFormula(TunaPepperSheet.prepareTunaPepper),
        CounterFormula(WasabiTunaSheet.prepareWasabiTuna),
        CounterFormula(TunaNoriGardenSheet.prepareTunaNoriGarden),
    ]
}

private nonisolated enum TunaScallionSheet {
    static func prepareTunaScallion(_ rolls: Int) -> RollCard {
        let filling = measureTunaScallionFilling(rolls)
        return RollCard(id: "tuna-scallion", title: "Tuna Scallion", subtitle: "Cooked tuna, scallion and a light mayo binding.", category: "Slim maki",
                 minutes: timeTunaScallionBatch(rolls), pieces: countTunaScallionPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutTunaScallionIngredients(rolls, filling), rollNote: shapeTunaScallion(rolls), serveNote: plateTunaScallion(rolls), artKey: "tuna")
    }

    private static func measureTunaScallionFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tuna, .scallion, .mayonnaise]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutTunaScallionIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Drain the cooked tuna and break up the flakes, split the scallion lengthwise, and measure the mayonnaise.", fillings: filling, rolls: rolls)
    }

    private static func shapeTunaScallion(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep tuna, scallion, and mayonnaise in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateTunaScallion(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Keep the rounds upright and the scallion seam visible."
    }

    private static func timeTunaScallionBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countTunaScallionPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum TunaAvocadoSheet {
    static func prepareTunaAvocado(_ rolls: Int) -> RollCard {
        let filling = measureTunaAvocadoFilling(rolls)
        return RollCard(id: "tuna-avocado", title: "Tuna Avocado", subtitle: "Tuna and avocado sit inside a sesame rice jacket.", category: "Inside-out",
                 minutes: timeTunaAvocadoBatch(rolls), pieces: countTunaAvocadoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutTunaAvocadoIngredients(rolls, filling), rollNote: shapeTunaAvocado(rolls), serveNote: plateTunaAvocado(rolls), artKey: "tuna")
    }

    private static func measureTunaAvocadoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tuna, .avocado, .sesame]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutTunaAvocadoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Drain the cooked tuna and break up the flakes, slice the avocado lengthwise, and measure the toasted sesame.", fillings: filling, rolls: rolls)
    }

    private static func shapeTunaAvocado(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place tuna and avocado on the nori. Tuck the filling in, then shape the cylinder with light pressure. Coat the rice lightly with sesame.", rolls: rolls)
    }

    private static func plateTunaAvocado(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Keep the avocado pockets intact when lifting the slices."
    }

    private static func timeTunaAvocadoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countTunaAvocadoPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum LemonTunaSheet {
    static func prepareLemonTuna(_ rolls: Int) -> RollCard {
        let filling = measureLemonTunaFilling(rolls)
        return RollCard(id: "lemon-tuna", title: "Lemon Tuna", subtitle: "Fine lemon zest brightens the cooked tuna.", category: "Maki",
                 minutes: timeLemonTunaBatch(rolls), pieces: countLemonTunaPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutLemonTunaIngredients(rolls, filling), rollNote: shapeLemonTuna(rolls), serveNote: plateLemonTuna(rolls), artKey: "tuna")
    }

    private static func measureLemonTunaFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tuna, .lemon, .chive]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutLemonTunaIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Drain the cooked tuna and break up the flakes, finely grate the lemon zest, and trim the chives to the width of the roll.", fillings: filling, rolls: rolls)
    }

    private static func shapeLemonTuna(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay tuna, lemon zest, and chives across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateLemonTuna(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Use a clean blade to keep the pale filling clearly defined."
    }

    private static func timeLemonTunaBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countLemonTunaPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum GingerTunaSheet {
    static func prepareGingerTuna(_ rolls: Int) -> RollCard {
        let filling = measureGingerTunaFilling(rolls)
        return RollCard(id: "ginger-tuna", title: "Ginger Tuna", subtitle: "Cucumber gives ginger-spiked tuna a long crisp line.", category: "Maki",
                 minutes: timeGingerTunaBatch(rolls), pieces: countGingerTunaPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutGingerTunaIngredients(rolls, filling), rollNote: shapeGingerTuna(rolls), serveNote: plateGingerTuna(rolls), artKey: "tuna")
    }

    private static func measureGingerTunaFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tuna, .ginger, .cucumber]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutGingerTunaIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Drain the cooked tuna and break up the flakes, drain the ginger and slice into ribbons, and cut the cucumber into narrow batons.", fillings: filling, rolls: rolls)
    }

    private static func shapeGingerTuna(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay tuna, ginger, and cucumber across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateGingerTuna(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Stagger the rounds to reveal the cucumber edge."
    }

    private static func timeGingerTunaBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countGingerTunaPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum UmeTunaSheet {
    static func prepareUmeTuna(_ rolls: Int) -> RollCard {
        let filling = measureUmeTunaFilling(rolls)
        return RollCard(id: "ume-tuna", title: "Ume Tuna", subtitle: "Tart ume paste and shiso bring a bright finish to tuna.", category: "Slim maki",
                 minutes: timeUmeTunaBatch(rolls), pieces: countUmeTunaPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutUmeTunaIngredients(rolls, filling), rollNote: shapeUmeTuna(rolls), serveNote: plateUmeTuna(rolls), artKey: "tuna")
    }

    private static func measureUmeTunaFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tuna, .plum, .shiso]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutUmeTunaIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Drain the cooked tuna and break up the flakes, stir the ume paste until spreadable, and pat the shiso leaves dry and remove the stems.", fillings: filling, rolls: rolls)
    }

    private static func shapeUmeTuna(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep tuna, ume paste, and shiso in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateUmeTuna(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Set the plum-colored edge toward the front."
    }

    private static func timeUmeTunaBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countUmeTunaPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum SweetCornTunaSheet {
    static func prepareSweetCornTuna(_ rolls: Int) -> RollCard {
        let filling = measureSweetCornTunaFilling(rolls)
        return RollCard(id: "sweet-corn-tuna", title: "Sweet Corn Tuna", subtitle: "Sweet corn and a creamy tuna filling in nori.", category: "Maki",
                 minutes: timeSweetCornTunaBatch(rolls), pieces: countSweetCornTunaPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutSweetCornTunaIngredients(rolls, filling), rollNote: shapeSweetCornTuna(rolls), serveNote: plateSweetCornTuna(rolls), artKey: "tuna")
    }

    private static func measureSweetCornTunaFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tuna, .corn, .mayonnaise]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutSweetCornTunaIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Drain the cooked tuna and break up the flakes, drain and pat the corn dry, and measure the mayonnaise.", fillings: filling, rolls: rolls)
    }

    private static func shapeSweetCornTuna(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay tuna, corn, and mayonnaise across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateSweetCornTuna(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Support the ends with the blade while plating."
    }

    private static func timeSweetCornTunaBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countSweetCornTunaPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum TunaPepperSheet {
    static func prepareTunaPepper(_ rolls: Int) -> RollCard {
        let filling = measureTunaPepperFilling(rolls)
        return RollCard(id: "tuna-pepper", title: "Tuna Pepper", subtitle: "Basil and roasted pepper surround the flaky tuna.", category: "Square maki",
                 minutes: timeTunaPepperBatch(rolls), pieces: countTunaPepperPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutTunaPepperIngredients(rolls, filling), rollNote: shapeTunaPepper(rolls), serveNote: plateTunaPepper(rolls), artKey: "tuna")
    }

    private static func measureTunaPepperFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tuna, .pepper, .basil]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutTunaPepperIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Drain the cooked tuna and break up the flakes, blot and slice the roasted pepper, and tear the basil leaves along the midrib.", fillings: filling, rolls: rolls)
    }

    private static func shapeTunaPepper(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread rice on the nori, leaving the far edge bare. Lay tuna, pepper, and basil across the center and roll shut. Press four flat sides through the mat.", rolls: rolls)
    }

    private static func plateTunaPepper(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Line up the pepper faces across the plate."
    }

    private static func timeTunaPepperBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 3)
    }

    private static func countTunaPepperPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum WasabiTunaSheet {
    static func prepareWasabiTuna(_ rolls: Int) -> RollCard {
        let filling = measureWasabiTunaFilling(rolls)
        return RollCard(id: "wasabi-tuna", title: "Wasabi Tuna", subtitle: "A wasabi seam and daikon sharpen the tuna filling.", category: "Inside-out",
                 minutes: timeWasabiTunaBatch(rolls), pieces: countWasabiTunaPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutWasabiTunaIngredients(rolls, filling), rollNote: shapeWasabiTuna(rolls), serveNote: plateWasabiTuna(rolls), artKey: "tuna")
    }

    private static func measureWasabiTunaFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tuna, .wasabi, .daikon]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutWasabiTunaIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Drain the cooked tuna and break up the flakes, measure a small dab of wasabi, and blot the pickled daikon and cut matchsticks.", fillings: filling, rolls: rolls)
    }

    private static func shapeWasabiTuna(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place tuna, wasabi, and daikon on the nori. Tuck the filling in, then shape the cylinder with light pressure.", rolls: rolls)
    }

    private static func plateWasabiTuna(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Cut straight through the daikon to keep the center level."
    }

    private static func timeWasabiTunaBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countWasabiTunaPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum TunaNoriGardenSheet {
    static func prepareTunaNoriGarden(_ rolls: Int) -> RollCard {
        let filling = measureTunaNoriGardenFilling(rolls)
        return RollCard(id: "tuna-nori-garden", title: "Tuna Nori Garden", subtitle: "Dressed seaweed seasons the tuna while cucumber keeps its crunch.", category: "Square maki",
                 minutes: timeTunaNoriGardenBatch(rolls), pieces: countTunaNoriGardenPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutTunaNoriGardenIngredients(rolls, filling), rollNote: shapeTunaNoriGarden(rolls), serveNote: plateTunaNoriGarden(rolls), artKey: "tuna")
    }

    private static func measureTunaNoriGardenFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.tuna, .hijiki, .cucumber]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutTunaNoriGardenIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Drain the cooked tuna and break up the flakes, drain the prepared seaweed salad well, and cut the cucumber into narrow batons.", fillings: filling, rolls: rolls)
    }

    private static func shapeTunaNoriGarden(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread rice on the nori, leaving the far edge bare. Lay tuna, seaweed, and cucumber across the center and roll shut. Press four flat sides through the mat.", rolls: rolls)
    }

    private static func plateTunaNoriGarden(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Stand the flat pieces on edge to show the dark seaweed ribbon."
    }

    private static func timeTunaNoriGardenBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 3)
    }

    private static func countTunaNoriGardenPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}
