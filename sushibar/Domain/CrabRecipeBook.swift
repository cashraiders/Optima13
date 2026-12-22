nonisolated enum CrabRecipeBook {
    static let plans: [CounterFormula] = [
        CounterFormula(CrabAvocadoSheet.prepareCrabAvocado),
        CounterFormula(CrabLemonSheet.prepareCrabLemon),
        CounterFormula(CrabMangoSheet.prepareCrabMango),
        CounterFormula(CrabShisoSheet.prepareCrabShiso),
        CounterFormula(CrabSesameSheet.prepareCrabSesame),
        CounterFormula(CrabDaikonSheet.prepareCrabDaikon),
        CounterFormula(CrabCucumberSheet.prepareCrabCucumber),
        CounterFormula(CrabSweetPepperSheet.prepareCrabSweetPepper),
        CounterFormula(CrabSweetCornSheet.prepareCrabSweetCorn),
    ]
}

private nonisolated enum CrabAvocadoSheet {
    static func prepareCrabAvocado(_ rolls: Int) -> RollCard {
        let filling = measureCrabAvocadoFilling(rolls)
        return RollCard(id: "crab-avocado", title: "Crab Avocado", subtitle: "Sweet crab and avocado meet a crisp cucumber stripe.", category: "Inside-out",
                 minutes: timeCrabAvocadoBatch(rolls), pieces: countCrabAvocadoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutCrabAvocadoIngredients(rolls, filling), rollNote: shapeCrabAvocado(rolls), serveNote: plateCrabAvocado(rolls), artKey: "crab")
    }

    private static func measureCrabAvocadoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.crab, .avocado, .cucumber]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutCrabAvocadoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Check the crab for shell and separate the meat, slice the avocado lengthwise, and cut the cucumber into narrow batons.", fillings: filling, rolls: rolls)
    }

    private static func shapeCrabAvocado(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place crab, avocado, and cucumber on the nori. Tuck the filling in, then shape the cylinder with light pressure.", rolls: rolls)
    }

    private static func plateCrabAvocado(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Place the coral and green faces toward the guest."
    }

    private static func timeCrabAvocadoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countCrabAvocadoPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum CrabLemonSheet {
    static func prepareCrabLemon(_ rolls: Int) -> RollCard {
        let filling = measureCrabLemonFilling(rolls)
        return RollCard(id: "crab-lemon", title: "Crab Lemon", subtitle: "Delicate crab with chive and fragrant zest.", category: "Slim maki",
                 minutes: timeCrabLemonBatch(rolls), pieces: countCrabLemonPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutCrabLemonIngredients(rolls, filling), rollNote: shapeCrabLemon(rolls), serveNote: plateCrabLemon(rolls), artKey: "crab")
    }

    private static func measureCrabLemonFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.crab, .lemon, .chive]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutCrabLemonIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Check the crab for shell and separate the meat, finely grate the lemon zest, and trim the chives to the width of the roll.", fillings: filling, rolls: rolls)
    }

    private static func shapeCrabLemon(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep crab, lemon zest, and chives in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateCrabLemon(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Place the small pieces close together on the plate."
    }

    private static func timeCrabLemonBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countCrabLemonPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum CrabMangoSheet {
    static func prepareCrabMango(_ rolls: Int) -> RollCard {
        let filling = measureCrabMangoFilling(rolls)
        return RollCard(id: "crab-mango", title: "Crab Mango", subtitle: "Mango and mint bring a fresh finish to sweet crab.", category: "Maki",
                 minutes: timeCrabMangoBatch(rolls), pieces: countCrabMangoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutCrabMangoIngredients(rolls, filling), rollNote: shapeCrabMango(rolls), serveNote: plateCrabMango(rolls), artKey: "crab")
    }

    private static func measureCrabMangoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.crab, .mango, .mint]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutCrabMangoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Check the crab for shell and separate the meat, cut the mango into slender batons, and tear the mint leaves lengthwise.", fillings: filling, rolls: rolls)
    }

    private static func shapeCrabMango(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay crab, mango, and mint across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateCrabMango(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Face the mango stripe upward on the end pieces."
    }

    private static func timeCrabMangoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countCrabMangoPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum CrabShisoSheet {
    static func prepareCrabShiso(_ rolls: Int) -> RollCard {
        let filling = measureCrabShisoFilling(rolls)
        return RollCard(id: "crab-shiso", title: "Crab Shiso", subtitle: "A curled shiso leaf holds crab and pickled ginger.", category: "Maki",
                 minutes: timeCrabShisoBatch(rolls), pieces: countCrabShisoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutCrabShisoIngredients(rolls, filling), rollNote: shapeCrabShiso(rolls), serveNote: plateCrabShiso(rolls), artKey: "crab")
    }

    private static func measureCrabShisoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.crab, .shiso, .ginger]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutCrabShisoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Check the crab for shell and separate the meat, pat the shiso leaves dry and remove the stems, and drain the ginger and slice into ribbons.", fillings: filling, rolls: rolls)
    }

    private static func shapeCrabShiso(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay crab, shiso, and ginger across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateCrabShiso(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Tilt the pieces to show the leaf around the crab."
    }

    private static func timeCrabShisoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countCrabShisoPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum CrabSesameSheet {
    static func prepareCrabSesame(_ rolls: Int) -> RollCard {
        let filling = measureCrabSesameFilling(rolls)
        return RollCard(id: "crab-sesame", title: "Crab Sesame", subtitle: "Sesame-coated rice surrounds crab and tender asparagus.", category: "Inside-out",
                 minutes: timeCrabSesameBatch(rolls), pieces: countCrabSesamePieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutCrabSesameIngredients(rolls, filling), rollNote: shapeCrabSesame(rolls), serveNote: plateCrabSesame(rolls), artKey: "crab")
    }

    private static func measureCrabSesameFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.crab, .sesame, .asparagus]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutCrabSesameIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Check the crab for shell and separate the meat, measure the toasted sesame, and trim the blanched asparagus to length.", fillings: filling, rolls: rolls)
    }

    private static func shapeCrabSesame(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place crab and asparagus on the nori. Tuck the filling in, then shape the cylinder with light pressure. Coat the rice lightly with sesame.", rolls: rolls)
    }

    private static func plateCrabSesame(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Line up the asparagus cores before sending the plate."
    }

    private static func timeCrabSesameBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countCrabSesamePieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum CrabDaikonSheet {
    static func prepareCrabDaikon(_ rolls: Int) -> RollCard {
        let filling = measureCrabDaikonFilling(rolls)
        return RollCard(id: "crab-daikon", title: "Crab Daikon", subtitle: "Pickled daikon adds a bright crunch to cooked crab.", category: "Square maki",
                 minutes: timeCrabDaikonBatch(rolls), pieces: countCrabDaikonPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutCrabDaikonIngredients(rolls, filling), rollNote: shapeCrabDaikon(rolls), serveNote: plateCrabDaikon(rolls), artKey: "crab")
    }

    private static func measureCrabDaikonFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.crab, .daikon, .scallion]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutCrabDaikonIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Check the crab for shell and separate the meat, blot the pickled daikon and cut matchsticks, and split the scallion lengthwise.", fillings: filling, rolls: rolls)
    }

    private static func shapeCrabDaikon(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread rice on the nori, leaving the far edge bare. Lay crab, daikon, and scallion across the center and roll shut. Press four flat sides through the mat.", rolls: rolls)
    }

    private static func plateCrabDaikon(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Keep the flat sides together as you plate in pairs."
    }

    private static func timeCrabDaikonBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 3)
    }

    private static func countCrabDaikonPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum CrabCucumberSheet {
    static func prepareCrabCucumber(_ rolls: Int) -> RollCard {
        let filling = measureCrabCucumberFilling(rolls)
        return RollCard(id: "crab-cucumber", title: "Crab Cucumber", subtitle: "A little mayonnaise binds crab against cucumber.", category: "Slim maki",
                 minutes: timeCrabCucumberBatch(rolls), pieces: countCrabCucumberPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutCrabCucumberIngredients(rolls, filling), rollNote: shapeCrabCucumber(rolls), serveNote: plateCrabCucumber(rolls), artKey: "crab")
    }

    private static func measureCrabCucumberFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.crab, .cucumber, .mayonnaise]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutCrabCucumberIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Check the crab for shell and separate the meat, cut the cucumber into narrow batons, and measure the mayonnaise.", fillings: filling, rolls: rolls)
    }

    private static func shapeCrabCucumber(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep crab, cucumber, and mayonnaise in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateCrabCucumber(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Cut slowly to keep the cucumber centered."
    }

    private static func timeCrabCucumberBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countCrabCucumberPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum CrabSweetPepperSheet {
    static func prepareCrabSweetPepper(_ rolls: Int) -> RollCard {
        let filling = measureCrabSweetPepperFilling(rolls)
        return RollCard(id: "crab-sweet-pepper", title: "Crab Sweet Pepper", subtitle: "Roasted red pepper and garlic give sweet crab more depth.", category: "Maki",
                 minutes: timeCrabSweetPepperBatch(rolls), pieces: countCrabSweetPepperPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutCrabSweetPepperIngredients(rolls, filling), rollNote: shapeCrabSweetPepper(rolls), serveNote: plateCrabSweetPepper(rolls), artKey: "crab")
    }

    private static func measureCrabSweetPepperFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.crab, .pepper, .garlic]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutCrabSweetPepperIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Check the crab for shell and separate the meat, blot and slice the roasted pepper, and mash the roasted garlic.", fillings: filling, rolls: rolls)
    }

    private static func shapeCrabSweetPepper(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay crab, pepper, and garlic across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateCrabSweetPepper(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Show a thin red stripe on each cut face."
    }

    private static func timeCrabSweetPepperBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countCrabSweetPepperPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum CrabSweetCornSheet {
    static func prepareCrabSweetCorn(_ rolls: Int) -> RollCard {
        let filling = measureCrabSweetCornFilling(rolls)
        return RollCard(id: "crab-sweet-corn", title: "Crab Sweet Corn", subtitle: "Sweet corn and fresh chive run through delicate crab meat.", category: "Maki",
                 minutes: timeCrabSweetCornBatch(rolls), pieces: countCrabSweetCornPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutCrabSweetCornIngredients(rolls, filling), rollNote: shapeCrabSweetCorn(rolls), serveNote: plateCrabSweetCorn(rolls), artKey: "crab")
    }

    private static func measureCrabSweetCornFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.crab, .corn, .chive]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutCrabSweetCornIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Check the crab for shell and separate the meat, drain and pat the corn dry, and trim the chives to the width of the roll.", fillings: filling, rolls: rolls)
    }

    private static func shapeCrabSweetCorn(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay crab, corn, and chives across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateCrabSweetCorn(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Press the end pieces gently against the next slice to hold the corn."
    }

    private static func timeCrabSweetCornBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countCrabSweetCornPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}
