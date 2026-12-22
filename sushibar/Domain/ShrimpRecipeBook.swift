nonisolated enum ShrimpRecipeBook {
    static let plans: [CounterFormula] = [
        CounterFormula(GingerShrimpSheet.prepareGingerShrimp),
        CounterFormula(MangoShrimpSheet.prepareMangoShrimp),
        CounterFormula(ShrimpChiveSheet.prepareShrimpChive),
        CounterFormula(FurikakeShrimpSheet.prepareFurikakeShrimp),
        CounterFormula(ShrimpShisoSheet.prepareShrimpShiso),
        CounterFormula(ShrimpAsparagusSheet.prepareShrimpAsparagus),
        CounterFormula(ShrimpAvocadoSheet.prepareShrimpAvocado),
        CounterFormula(RoastedPepperShrimpSheet.prepareRoastedPepperShrimp),
        CounterFormula(PineappleShrimpSheet.preparePineappleShrimp),
    ]
}

private nonisolated enum GingerShrimpSheet {
    static func prepareGingerShrimp(_ rolls: Int) -> RollCard {
        let filling = measureGingerShrimpFilling(rolls)
        return RollCard(id: "ginger-shrimp", title: "Ginger Shrimp", subtitle: "Cooked shrimp, crisp cucumber and ribbons of ginger.", category: "Maki",
                 minutes: timeGingerShrimpBatch(rolls), pieces: countGingerShrimpPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutGingerShrimpIngredients(rolls, filling), rollNote: shapeGingerShrimp(rolls), serveNote: plateGingerShrimp(rolls), artKey: "shrimp")
    }

    private static func measureGingerShrimpFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.shrimp, .ginger, .cucumber]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutGingerShrimpIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Split the cooked shrimp lengthwise, drain the ginger and slice into ribbons, and cut the cucumber into narrow batons.", fillings: filling, rolls: rolls)
    }

    private static func shapeGingerShrimp(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay shrimp, ginger, and cucumber across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateGingerShrimp(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Arrange cut-side up with a pink shrimp arc in each piece."
    }

    private static func timeGingerShrimpBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countGingerShrimpPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum MangoShrimpSheet {
    static func prepareMangoShrimp(_ rolls: Int) -> RollCard {
        let filling = measureMangoShrimpFilling(rolls)
        return RollCard(id: "mango-shrimp", title: "Mango Shrimp", subtitle: "Sweet mango softens the firm bite of shrimp.", category: "Inside-out",
                 minutes: timeMangoShrimpBatch(rolls), pieces: countMangoShrimpPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutMangoShrimpIngredients(rolls, filling), rollNote: shapeMangoShrimp(rolls), serveNote: plateMangoShrimp(rolls), artKey: "shrimp")
    }

    private static func measureMangoShrimpFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.shrimp, .mango]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutMangoShrimpIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Split the cooked shrimp lengthwise and cut the mango into slender batons.", fillings: filling, rolls: rolls)
    }

    private static func shapeMangoShrimp(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place shrimp and mango on the nori. Tuck the filling in, then shape the cylinder with light pressure.", rolls: rolls)
    }

    private static func plateMangoShrimp(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Turn the mango stripe forward and leave space between cuts."
    }

    private static func timeMangoShrimpBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 4)
    }

    private static func countMangoShrimpPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum ShrimpChiveSheet {
    static func prepareShrimpChive(_ rolls: Int) -> RollCard {
        let filling = measureShrimpChiveFilling(rolls)
        return RollCard(id: "shrimp-chive", title: "Shrimp Chive", subtitle: "Chives and a light mayo ribbon bind the shrimp.", category: "Slim maki",
                 minutes: timeShrimpChiveBatch(rolls), pieces: countShrimpChivePieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutShrimpChiveIngredients(rolls, filling), rollNote: shapeShrimpChive(rolls), serveNote: plateShrimpChive(rolls), artKey: "shrimp")
    }

    private static func measureShrimpChiveFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.shrimp, .chive, .mayonnaise]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutShrimpChiveIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Split the cooked shrimp lengthwise, trim the chives to the width of the roll, and measure the mayonnaise.", fillings: filling, rolls: rolls)
    }

    private static func shapeShrimpChive(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep shrimp, chives, and mayonnaise in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateShrimpChive(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Keep the small rounds together so the chives stay tucked."
    }

    private static func timeShrimpChiveBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countShrimpChivePieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum FurikakeShrimpSheet {
    static func prepareFurikakeShrimp(_ rolls: Int) -> RollCard {
        let filling = measureFurikakeShrimpFilling(rolls)
        return RollCard(id: "furikake-shrimp", title: "Furikake Shrimp", subtitle: "Cooked shrimp with crisp cucumber and a savory furikake coat.", category: "Inside-out",
                 minutes: timeFurikakeShrimpBatch(rolls), pieces: countFurikakeShrimpPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutFurikakeShrimpIngredients(rolls, filling), rollNote: shapeFurikakeShrimp(rolls), serveNote: plateFurikakeShrimp(rolls), artKey: "shrimp")
    }

    private static func measureFurikakeShrimpFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.shrimp, .cucumber, .furikake]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutFurikakeShrimpIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Split the cooked shrimp lengthwise, cut the cucumber into narrow batons, and set aside the furikake for the coat.", fillings: filling, rolls: rolls)
    }

    private static func shapeFurikakeShrimp(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place shrimp and cucumber on the nori. Tuck the filling in, then shape the cylinder with light pressure. Coat the rice lightly with furikake.", rolls: rolls)
    }

    private static func plateFurikakeShrimp(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Leave the furikake coat facing up when arranging the pieces."
    }

    private static func timeFurikakeShrimpBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countFurikakeShrimpPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum ShrimpShisoSheet {
    static func prepareShrimpShiso(_ rolls: Int) -> RollCard {
        let filling = measureShrimpShisoFilling(rolls)
        return RollCard(id: "shrimp-shiso", title: "Shrimp Shiso", subtitle: "Shiso and lemon zest give shrimp a fragrant center.", category: "Maki",
                 minutes: timeShrimpShisoBatch(rolls), pieces: countShrimpShisoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutShrimpShisoIngredients(rolls, filling), rollNote: shapeShrimpShiso(rolls), serveNote: plateShrimpShiso(rolls), artKey: "shrimp")
    }

    private static func measureShrimpShisoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.shrimp, .shiso, .lemon]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutShrimpShisoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Split the cooked shrimp lengthwise, pat the shiso leaves dry and remove the stems, and finely grate the lemon zest.", fillings: filling, rolls: rolls)
    }

    private static func shapeShrimpShiso(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay shrimp, shiso, and lemon zest across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateShrimpShiso(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Show the dark leaf edge alongside the shrimp."
    }

    private static func timeShrimpShisoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countShrimpShisoPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum ShrimpAsparagusSheet {
    static func prepareShrimpAsparagus(_ rolls: Int) -> RollCard {
        let filling = measureShrimpAsparagusFilling(rolls)
        return RollCard(id: "shrimp-asparagus", title: "Shrimp Asparagus", subtitle: "Sweet shrimp and asparagus in a firm square cut.", category: "Square maki",
                 minutes: timeShrimpAsparagusBatch(rolls), pieces: countShrimpAsparagusPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutShrimpAsparagusIngredients(rolls, filling), rollNote: shapeShrimpAsparagus(rolls), serveNote: plateShrimpAsparagus(rolls), artKey: "shrimp")
    }

    private static func measureShrimpAsparagusFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.shrimp, .asparagus, .sesame]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutShrimpAsparagusIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Split the cooked shrimp lengthwise, trim the blanched asparagus to length, and measure the toasted sesame.", fillings: filling, rolls: rolls)
    }

    private static func shapeShrimpAsparagus(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread rice on the nori, leaving the far edge bare. Lay shrimp, asparagus, and sesame across the center and roll shut. Press four flat sides through the mat.", rolls: rolls)
    }

    private static func plateShrimpAsparagus(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Arrange two parallel rows to show the square profile."
    }

    private static func timeShrimpAsparagusBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 3)
    }

    private static func countShrimpAsparagusPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum ShrimpAvocadoSheet {
    static func prepareShrimpAvocado(_ rolls: Int) -> RollCard {
        let filling = measureShrimpAvocadoFilling(rolls)
        return RollCard(id: "shrimp-avocado", title: "Shrimp Avocado", subtitle: "Soft avocado cushions shrimp and scallion.", category: "Inside-out",
                 minutes: timeShrimpAvocadoBatch(rolls), pieces: countShrimpAvocadoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutShrimpAvocadoIngredients(rolls, filling), rollNote: shapeShrimpAvocado(rolls), serveNote: plateShrimpAvocado(rolls), artKey: "shrimp")
    }

    private static func measureShrimpAvocadoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.shrimp, .avocado, .scallion]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutShrimpAvocadoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Split the cooked shrimp lengthwise, slice the avocado lengthwise, and split the scallion lengthwise.", fillings: filling, rolls: rolls)
    }

    private static func shapeShrimpAvocado(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place shrimp, avocado, and scallion on the nori. Tuck the filling in, then shape the cylinder with light pressure.", rolls: rolls)
    }

    private static func plateShrimpAvocado(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Set the avocado side down as the pieces reach the plate."
    }

    private static func timeShrimpAvocadoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countShrimpAvocadoPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum RoastedPepperShrimpSheet {
    static func prepareRoastedPepperShrimp(_ rolls: Int) -> RollCard {
        let filling = measureRoastedPepperShrimpFilling(rolls)
        return RollCard(id: "roasted-pepper-shrimp", title: "Roasted Pepper Shrimp", subtitle: "Roasted pepper and soft garlic lend a sweet finish.", category: "Maki",
                 minutes: timeRoastedPepperShrimpBatch(rolls), pieces: countRoastedPepperShrimpPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutRoastedPepperShrimpIngredients(rolls, filling), rollNote: shapeRoastedPepperShrimp(rolls), serveNote: plateRoastedPepperShrimp(rolls), artKey: "shrimp")
    }

    private static func measureRoastedPepperShrimpFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.shrimp, .pepper, .garlic]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutRoastedPepperShrimpIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Split the cooked shrimp lengthwise, blot and slice the roasted pepper, and mash the roasted garlic.", fillings: filling, rolls: rolls)
    }

    private static func shapeRoastedPepperShrimp(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay shrimp, pepper, and garlic across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateRoastedPepperShrimp(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Turn the red pepper face toward the diner."
    }

    private static func timeRoastedPepperShrimpBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countRoastedPepperShrimpPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum PineappleShrimpSheet {
    static func preparePineappleShrimp(_ rolls: Int) -> RollCard {
        let filling = measurePineappleShrimpFilling(rolls)
        return RollCard(id: "pineapple-shrimp", title: "Pineapple Shrimp", subtitle: "A narrow pineapple strip and torn mint lighten cooked shrimp.", category: "Maki",
                 minutes: timePineappleShrimpBatch(rolls), pieces: countPineappleShrimpPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutPineappleShrimpIngredients(rolls, filling), rollNote: shapePineappleShrimp(rolls), serveNote: platePineappleShrimp(rolls), artKey: "shrimp")
    }

    private static func measurePineappleShrimpFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.shrimp, .pineapple, .mint]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutPineappleShrimpIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Split the cooked shrimp lengthwise, blot the pineapple and cut thin sticks, and tear the mint leaves lengthwise.", fillings: filling, rolls: rolls)
    }

    private static func shapePineappleShrimp(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay shrimp, pineapple, and mint across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func platePineappleShrimp(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Position the shrimp curves above the yellow pineapple stripe."
    }

    private static func timePineappleShrimpBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countPineappleShrimpPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}
