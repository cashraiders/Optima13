nonisolated enum PickleRecipeBook {
    static let plans: [CounterFormula] = [
        CounterFormula(DaikonCrunchSheet.prepareDaikonCrunch),
        CounterFormula(UmeShisoSheet.prepareUmeShiso),
        CounterFormula(GingerAvocadoSheet.prepareGingerAvocado),
        CounterFormula(PickledGardenSheet.preparePickledGarden),
        CounterFormula(SeaweedDaikonSheet.prepareSeaweedDaikon),
        CounterFormula(MangoGingerSheet.prepareMangoGinger),
        CounterFormula(PlumEdamameSheet.preparePlumEdamame),
        CounterFormula(PineappleDaikonSheet.preparePineappleDaikon),
        CounterFormula(PlumPineappleSheet.preparePlumPineapple),
    ]
}

private nonisolated enum DaikonCrunchSheet {
    static func prepareDaikonCrunch(_ rolls: Int) -> RollCard {
        let filling = measureDaikonCrunchFilling(rolls)
        return RollCard(id: "daikon-crunch", title: "Daikon Crunch", subtitle: "Two crunchy roots with a toasted sesame finish.", category: "Maki",
                 minutes: timeDaikonCrunchBatch(rolls), pieces: countDaikonCrunchPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutDaikonCrunchIngredients(rolls, filling), rollNote: shapeDaikonCrunch(rolls), serveNote: plateDaikonCrunch(rolls), artKey: "pickle")
    }

    private static func measureDaikonCrunchFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.daikon, .carrot, .sesame]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutDaikonCrunchIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the pickled daikon and cut matchsticks, cut the carrot into fine matchsticks, and measure the toasted sesame.", fillings: filling, rolls: rolls)
    }

    private static func shapeDaikonCrunch(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay daikon, carrot, and sesame across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateDaikonCrunch(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Align the orange and pale stripes through the row."
    }

    private static func timeDaikonCrunchBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countDaikonCrunchPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum UmeShisoSheet {
    static func prepareUmeShiso(_ rolls: Int) -> RollCard {
        let filling = measureUmeShisoFilling(rolls)
        return RollCard(id: "ume-shiso", title: "Ume Shiso", subtitle: "Tart plum, aromatic shiso and a crisp cucumber center.", category: "Slim maki",
                 minutes: timeUmeShisoBatch(rolls), pieces: countUmeShisoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutUmeShisoIngredients(rolls, filling), rollNote: shapeUmeShiso(rolls), serveNote: plateUmeShiso(rolls), artKey: "pickle")
    }

    private static func measureUmeShisoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.plum, .shiso, .cucumber]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutUmeShisoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Stir the ume paste until spreadable, pat the shiso leaves dry and remove the stems, and cut the cucumber into narrow batons.", fillings: filling, rolls: rolls)
    }

    private static func shapeUmeShiso(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep ume paste, shiso, and cucumber in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateUmeShiso(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Keep the ume seam facing up as the pieces go to the pass."
    }

    private static func timeUmeShisoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countUmeShisoPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum GingerAvocadoSheet {
    static func prepareGingerAvocado(_ rolls: Int) -> RollCard {
        let filling = measureGingerAvocadoFilling(rolls)
        return RollCard(id: "ginger-avocado", title: "Ginger Avocado", subtitle: "Pickled ginger offsets the softness of avocado.", category: "Inside-out",
                 minutes: timeGingerAvocadoBatch(rolls), pieces: countGingerAvocadoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutGingerAvocadoIngredients(rolls, filling), rollNote: shapeGingerAvocado(rolls), serveNote: plateGingerAvocado(rolls), artKey: "pickle")
    }

    private static func measureGingerAvocadoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.ginger, .avocado, .sesame]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutGingerAvocadoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Drain the ginger and slice into ribbons, slice the avocado lengthwise, and measure the toasted sesame.", fillings: filling, rolls: rolls)
    }

    private static func shapeGingerAvocado(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place ginger and avocado on the nori. Tuck the filling in, then shape the cylinder with light pressure. Coat the rice lightly with sesame.", rolls: rolls)
    }

    private static func plateGingerAvocado(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Space the cuts to reveal the pink and green core."
    }

    private static func timeGingerAvocadoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countGingerAvocadoPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum PickledGardenSheet {
    static func preparePickledGarden(_ rolls: Int) -> RollCard {
        let filling = measurePickledGardenFilling(rolls)
        return RollCard(id: "pickled-garden", title: "Pickled Garden", subtitle: "A bright square of ginger, cabbage and pickled radish.", category: "Square maki",
                 minutes: timePickledGardenBatch(rolls), pieces: countPickledGardenPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutPickledGardenIngredients(rolls, filling), rollNote: shapePickledGarden(rolls), serveNote: platePickledGarden(rolls), artKey: "pickle")
    }

    private static func measurePickledGardenFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.daikon, .ginger, .cabbage]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutPickledGardenIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the pickled daikon and cut matchsticks, drain the ginger and slice into ribbons, and shred the cabbage finely.", fillings: filling, rolls: rolls)
    }

    private static func shapePickledGarden(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread rice on the nori, leaving the far edge bare. Lay daikon, ginger, and cabbage across the center and roll shut. Press four flat sides through the mat.", rolls: rolls)
    }

    private static func platePickledGarden(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Match the flat faces in two compact rows."
    }

    private static func timePickledGardenBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 3)
    }

    private static func countPickledGardenPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum SeaweedDaikonSheet {
    static func prepareSeaweedDaikon(_ rolls: Int) -> RollCard {
        let filling = measureSeaweedDaikonFilling(rolls)
        return RollCard(id: "seaweed-daikon", title: "Seaweed Daikon", subtitle: "Dressed seaweed softens the crunch of pickled daikon.", category: "Maki",
                 minutes: timeSeaweedDaikonBatch(rolls), pieces: countSeaweedDaikonPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutSeaweedDaikonIngredients(rolls, filling), rollNote: shapeSeaweedDaikon(rolls), serveNote: plateSeaweedDaikon(rolls), artKey: "pickle")
    }

    private static func measureSeaweedDaikonFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.daikon, .hijiki, .sesame]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutSeaweedDaikonIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the pickled daikon and cut matchsticks, drain the prepared seaweed salad well, and measure the toasted sesame.", fillings: filling, rolls: rolls)
    }

    private static func shapeSeaweedDaikon(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay daikon, seaweed, and sesame across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateSeaweedDaikon(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Use the end pieces to frame the darker seaweed center."
    }

    private static func timeSeaweedDaikonBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countSeaweedDaikonPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum MangoGingerSheet {
    static func prepareMangoGinger(_ rolls: Int) -> RollCard {
        let filling = measureMangoGingerFilling(rolls)
        return RollCard(id: "mango-ginger", title: "Mango Ginger", subtitle: "Mango and ginger pair with a fresh cucumber baton.", category: "Inside-out",
                 minutes: timeMangoGingerBatch(rolls), pieces: countMangoGingerPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutMangoGingerIngredients(rolls, filling), rollNote: shapeMangoGinger(rolls), serveNote: plateMangoGinger(rolls), artKey: "pickle")
    }

    private static func measureMangoGingerFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.mango, .ginger, .cucumber]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutMangoGingerIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the mango into slender batons, drain the ginger and slice into ribbons, and cut the cucumber into narrow batons.", fillings: filling, rolls: rolls)
    }

    private static func shapeMangoGinger(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place mango, ginger, and cucumber on the nori. Tuck the filling in, then shape the cylinder with light pressure.", rolls: rolls)
    }

    private static func plateMangoGinger(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Set the mango faces upward so the cut edges stay clean."
    }

    private static func timeMangoGingerBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countMangoGingerPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum PlumEdamameSheet {
    static func preparePlumEdamame(_ rolls: Int) -> RollCard {
        let filling = measurePlumEdamameFilling(rolls)
        return RollCard(id: "plum-edamame", title: "Plum Edamame", subtitle: "Crushed edamame sits between a shiso leaf and tart ume.", category: "Slim maki",
                 minutes: timePlumEdamameBatch(rolls), pieces: countPlumEdamamePieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutPlumEdamameIngredients(rolls, filling), rollNote: shapePlumEdamame(rolls), serveNote: platePlumEdamame(rolls), artKey: "pickle")
    }

    private static func measurePlumEdamameFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.plum, .edamame, .shiso]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutPlumEdamameIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Stir the ume paste until spreadable, coarsely mash the cooked edamame, and pat the shiso leaves dry and remove the stems.", fillings: filling, rolls: rolls)
    }

    private static func shapePlumEdamame(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep ume paste, edamame, and shiso in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func platePlumEdamame(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Keep the ume ribbon visible on the two end pieces."
    }

    private static func timePlumEdamameBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countPlumEdamamePieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum PineappleDaikonSheet {
    static func preparePineappleDaikon(_ rolls: Int) -> RollCard {
        let filling = measurePineappleDaikonFilling(rolls)
        return RollCard(id: "pineapple-daikon", title: "Pineapple Daikon", subtitle: "A bright pineapple center with pickled daikon and mint.", category: "Maki",
                 minutes: timePineappleDaikonBatch(rolls), pieces: countPineappleDaikonPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutPineappleDaikonIngredients(rolls, filling), rollNote: shapePineappleDaikon(rolls), serveNote: platePineappleDaikon(rolls), artKey: "pickle")
    }

    private static func measurePineappleDaikonFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.pineapple, .daikon, .mint]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutPineappleDaikonIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Blot the pineapple and cut thin sticks, blot the pickled daikon and cut matchsticks, and tear the mint leaves lengthwise.", fillings: filling, rolls: rolls)
    }

    private static func shapePineappleDaikon(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay pineapple, daikon, and mint across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func platePineappleDaikon(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Turn the yellow and white stripes toward the guest."
    }

    private static func timePineappleDaikonBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countPineappleDaikonPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum PlumPineappleSheet {
    static func preparePlumPineapple(_ rolls: Int) -> RollCard {
        let filling = measurePlumPineappleFilling(rolls)
        return RollCard(id: "plum-pineapple", title: "Plum Pineapple", subtitle: "Tart ume and aromatic shiso frame a sweet pineapple baton.", category: "Slim maki",
                 minutes: timePlumPineappleBatch(rolls), pieces: countPlumPineapplePieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutPlumPineappleIngredients(rolls, filling), rollNote: shapePlumPineapple(rolls), serveNote: platePlumPineapple(rolls), artKey: "pickle")
    }

    private static func measurePlumPineappleFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.plum, .pineapple, .shiso]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutPlumPineappleIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Stir the ume paste until spreadable, blot the pineapple and cut thin sticks, and pat the shiso leaves dry and remove the stems.", fillings: filling, rolls: rolls)
    }

    private static func shapePlumPineapple(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep ume paste, pineapple, and shiso in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func platePlumPineapple(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Point the shiso seam outward and the pineapple faces upward."
    }

    private static func timePlumPineappleBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countPlumPineapplePieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}
