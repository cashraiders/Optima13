nonisolated enum MushroomRecipeBook {
    static let plans: [CounterFormula] = [
        CounterFormula(MisoMushroomSheet.prepareMisoMushroom),
        CounterFormula(SesameShiitakeSheet.prepareSesameShiitake),
        CounterFormula(ShiitakeShisoSheet.prepareShiitakeShiso),
        CounterFormula(ForestGardenSheet.prepareForestGarden),
        CounterFormula(ShiitakeGingerSheet.prepareShiitakeGinger),
        CounterFormula(ShiitakeGarlicSheet.prepareShiitakeGarlic),
        CounterFormula(ShiitakeSweetCornSheet.prepareShiitakeSweetCorn),
        CounterFormula(ShiitakePepperSheet.prepareShiitakePepper),
        CounterFormula(ShiitakeAsparagusSheet.prepareShiitakeAsparagus),
    ]
}

private nonisolated enum MisoMushroomSheet {
    static func prepareMisoMushroom(_ rolls: Int) -> RollCard {
        let filling = measureMisoMushroomFilling(rolls)
        return RollCard(id: "miso-mushroom", title: "Miso Mushroom", subtitle: "Shiitake, white miso and scallion make a deeply savory roll.", category: "Maki",
                 minutes: timeMisoMushroomBatch(rolls), pieces: countMisoMushroomPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutMisoMushroomIngredients(rolls, filling), rollNote: shapeMisoMushroom(rolls), serveNote: plateMisoMushroom(rolls), artKey: "mushroom")
    }

    private static func measureMisoMushroomFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.mushroom, .miso, .scallion]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutMisoMushroomIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the cooked shiitake and slice thinly, stir the miso smooth, and split the scallion lengthwise.", fillings: filling, rolls: rolls)
    }

    private static func shapeMisoMushroom(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay shiitake, miso, and scallion across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateMisoMushroom(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Wipe the knife before each cut to keep the rice clean."
    }

    private static func timeMisoMushroomBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countMisoMushroomPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum SesameShiitakeSheet {
    static func prepareSesameShiitake(_ rolls: Int) -> RollCard {
        let filling = measureSesameShiitakeFilling(rolls)
        return RollCard(id: "sesame-shiitake", title: "Sesame Shiitake", subtitle: "Sesame frames shiitake and a folded spinach core.", category: "Inside-out",
                 minutes: timeSesameShiitakeBatch(rolls), pieces: countSesameShiitakePieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutSesameShiitakeIngredients(rolls, filling), rollNote: shapeSesameShiitake(rolls), serveNote: plateSesameShiitake(rolls), artKey: "mushroom")
    }

    private static func measureSesameShiitakeFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.mushroom, .sesame, .spinach]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutSesameShiitakeIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the cooked shiitake and slice thinly, measure the toasted sesame, and squeeze the blanched spinach and gather into a narrow bundle.", fillings: filling, rolls: rolls)
    }

    private static func shapeSesameShiitake(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place shiitake and spinach on the nori. Tuck the filling in, then shape the cylinder with light pressure. Coat the rice lightly with sesame.", rolls: rolls)
    }

    private static func plateSesameShiitake(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Leave the sesame on the outside as you set down each piece."
    }

    private static func timeSesameShiitakeBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countSesameShiitakePieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum ShiitakeShisoSheet {
    static func prepareShiitakeShiso(_ rolls: Int) -> RollCard {
        let filling = measureShiitakeShisoFilling(rolls)
        return RollCard(id: "shiitake-shiso", title: "Shiitake Shiso", subtitle: "Soft mushrooms in an aromatic shiso wrap.", category: "Slim maki",
                 minutes: timeShiitakeShisoBatch(rolls), pieces: countShiitakeShisoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutShiitakeShisoIngredients(rolls, filling), rollNote: shapeShiitakeShiso(rolls), serveNote: plateShiitakeShiso(rolls), artKey: "mushroom")
    }

    private static func measureShiitakeShisoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.mushroom, .shiso]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutShiitakeShisoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the cooked shiitake and slice thinly and pat the shiso leaves dry and remove the stems.", fillings: filling, rolls: rolls)
    }

    private static func shapeShiitakeShiso(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep shiitake and shiso in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateShiitakeShiso(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Keep the leaf edge visible on the front two pieces."
    }

    private static func timeShiitakeShisoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 5, additionalRoll: 3)
    }

    private static func countShiitakeShisoPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum ForestGardenSheet {
    static func prepareForestGarden(_ rolls: Int) -> RollCard {
        let filling = measureForestGardenFilling(rolls)
        return RollCard(id: "forest-garden", title: "Forest Garden", subtitle: "Carrot and asparagus give shiitake a structured center.", category: "Square maki",
                 minutes: timeForestGardenBatch(rolls), pieces: countForestGardenPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutForestGardenIngredients(rolls, filling), rollNote: shapeForestGarden(rolls), serveNote: plateForestGarden(rolls), artKey: "mushroom")
    }

    private static func measureForestGardenFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.mushroom, .carrot, .asparagus]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutForestGardenIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the cooked shiitake and slice thinly, cut the carrot into fine matchsticks, and trim the blanched asparagus to length.", fillings: filling, rolls: rolls)
    }

    private static func shapeForestGarden(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread rice on the nori, leaving the far edge bare. Lay shiitake, carrot, and asparagus across the center and roll shut. Press four flat sides through the mat.", rolls: rolls)
    }

    private static func plateForestGarden(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Use the flat sides to build a neat two-row plate."
    }

    private static func timeForestGardenBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 3)
    }

    private static func countForestGardenPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum ShiitakeGingerSheet {
    static func prepareShiitakeGinger(_ rolls: Int) -> RollCard {
        let filling = measureShiitakeGingerFilling(rolls)
        return RollCard(id: "shiitake-ginger", title: "Shiitake Ginger", subtitle: "Two pickles sharpen the earthiness of shiitake.", category: "Maki",
                 minutes: timeShiitakeGingerBatch(rolls), pieces: countShiitakeGingerPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutShiitakeGingerIngredients(rolls, filling), rollNote: shapeShiitakeGinger(rolls), serveNote: plateShiitakeGinger(rolls), artKey: "mushroom")
    }

    private static func measureShiitakeGingerFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.mushroom, .ginger, .daikon]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutShiitakeGingerIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the cooked shiitake and slice thinly, drain the ginger and slice into ribbons, and blot the pickled daikon and cut matchsticks.", fillings: filling, rolls: rolls)
    }

    private static func shapeShiitakeGinger(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay shiitake, ginger, and daikon across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateShiitakeGinger(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Put the pale daikon stripe beside the dark mushroom."
    }

    private static func timeShiitakeGingerBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countShiitakeGingerPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum ShiitakeGarlicSheet {
    static func prepareShiitakeGarlic(_ rolls: Int) -> RollCard {
        let filling = measureShiitakeGarlicFilling(rolls)
        return RollCard(id: "shiitake-garlic", title: "Shiitake Garlic", subtitle: "Sweet roasted garlic echoes the shiitake.", category: "Slim maki",
                 minutes: timeShiitakeGarlicBatch(rolls), pieces: countShiitakeGarlicPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutShiitakeGarlicIngredients(rolls, filling), rollNote: shapeShiitakeGarlic(rolls), serveNote: plateShiitakeGarlic(rolls), artKey: "mushroom")
    }

    private static func measureShiitakeGarlicFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.mushroom, .garlic, .chive]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutShiitakeGarlicIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the cooked shiitake and slice thinly, mash the roasted garlic, and trim the chives to the width of the roll.", fillings: filling, rolls: rolls)
    }

    private static func shapeShiitakeGarlic(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep shiitake, garlic, and chives in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateShiitakeGarlic(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Use a clean cut to bring out the chive seam."
    }

    private static func timeShiitakeGarlicBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countShiitakeGarlicPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum ShiitakeSweetCornSheet {
    static func prepareShiitakeSweetCorn(_ rolls: Int) -> RollCard {
        let filling = measureShiitakeSweetCornFilling(rolls)
        return RollCard(id: "shiitake-sweet-corn", title: "Shiitake Sweet Corn", subtitle: "Soft corn kernels break up a savory mushroom filling.", category: "Maki",
                 minutes: timeShiitakeSweetCornBatch(rolls), pieces: countShiitakeSweetCornPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutShiitakeSweetCornIngredients(rolls, filling), rollNote: shapeShiitakeSweetCorn(rolls), serveNote: plateShiitakeSweetCorn(rolls), artKey: "mushroom")
    }

    private static func measureShiitakeSweetCornFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.mushroom, .corn, .miso]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutShiitakeSweetCornIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the cooked shiitake and slice thinly, drain and pat the corn dry, and stir the miso smooth.", fillings: filling, rolls: rolls)
    }

    private static func shapeShiitakeSweetCorn(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay shiitake, corn, and miso across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateShiitakeSweetCorn(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Set the seam against the plate to hold the corn in place."
    }

    private static func timeShiitakeSweetCornBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countShiitakeSweetCornPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum ShiitakePepperSheet {
    static func prepareShiitakePepper(_ rolls: Int) -> RollCard {
        let filling = measureShiitakePepperFilling(rolls)
        return RollCard(id: "shiitake-pepper", title: "Shiitake Pepper", subtitle: "Roasted peppers and a little tamari season the shiitake.", category: "Inside-out",
                 minutes: timeShiitakePepperBatch(rolls), pieces: countShiitakePepperPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutShiitakePepperIngredients(rolls, filling), rollNote: shapeShiitakePepper(rolls), serveNote: plateShiitakePepper(rolls), artKey: "mushroom")
    }

    private static func measureShiitakePepperFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.mushroom, .pepper, .tamari]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutShiitakePepperIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the cooked shiitake and slice thinly, blot and slice the roasted pepper, and measure the tamari.", fillings: filling, rolls: rolls)
    }

    private static func shapeShiitakePepper(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place shiitake, pepper, and tamari on the nori. Tuck the filling in, then shape the cylinder with light pressure.", rolls: rolls)
    }

    private static func plateShiitakePepper(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Serve in pairs with the red pepper side up."
    }

    private static func timeShiitakePepperBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countShiitakePepperPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum ShiitakeAsparagusSheet {
    static func prepareShiitakeAsparagus(_ rolls: Int) -> RollCard {
        let filling = measureShiitakeAsparagusFilling(rolls)
        return RollCard(id: "shiitake-asparagus", title: "Shiitake Asparagus", subtitle: "Asparagus gives roasted garlic and shiitake a crisp backbone.", category: "Maki",
                 minutes: timeShiitakeAsparagusBatch(rolls), pieces: countShiitakeAsparagusPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutShiitakeAsparagusIngredients(rolls, filling), rollNote: shapeShiitakeAsparagus(rolls), serveNote: plateShiitakeAsparagus(rolls), artKey: "mushroom")
    }

    private static func measureShiitakeAsparagusFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.mushroom, .asparagus, .garlic]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutShiitakeAsparagusIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the cooked shiitake and slice thinly, trim the blanched asparagus to length, and mash the roasted garlic.", fillings: filling, rolls: rolls)
    }

    private static func shapeShiitakeAsparagus(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay shiitake, asparagus, and garlic across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateShiitakeAsparagus(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Keep the asparagus tips together at the front of the plate."
    }

    private static func timeShiitakeAsparagusBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countShiitakeAsparagusPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}
