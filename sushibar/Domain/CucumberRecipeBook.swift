nonisolated enum CucumberRecipeBook {
    static let plans: [CounterFormula] = [
        CounterFormula(CucumberSesameSheet.prepareCucumberSesame),
        CounterFormula(GreenShisoSheet.prepareGreenShiso),
        CounterFormula(CucumberMintSheet.prepareCucumberMint),
        CounterFormula(GardenStripeSheet.prepareGardenStripe),
        CounterFormula(CucumberGingerSheet.prepareCucumberGinger),
        CounterFormula(CucumberWasabiSheet.prepareCucumberWasabi),
        CounterFormula(CucumberDaikonSheet.prepareCucumberDaikon),
        CounterFormula(BasilCucumberSheet.prepareBasilCucumber),
    ]
}

private nonisolated enum CucumberSesameSheet {
    static func prepareCucumberSesame(_ rolls: Int) -> RollCard {
        let filling = measureCucumberSesameFilling(rolls)
        return RollCard(id: "cucumber-sesame", title: "Cucumber Sesame", subtitle: "Cool cucumber and toasted sesame in a small nori roll.", category: "Slim maki",
                 minutes: timeCucumberSesameBatch(rolls), pieces: countCucumberSesamePieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutCucumberSesameIngredients(rolls, filling), rollNote: shapeCucumberSesame(rolls), serveNote: plateCucumberSesame(rolls), artKey: "cucumber")
    }

    private static func measureCucumberSesameFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.cucumber, .sesame]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutCucumberSesameIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the cucumber into narrow batons and measure the toasted sesame.", fillings: filling, rolls: rolls)
    }

    private static func shapeCucumberSesame(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep cucumber and sesame in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateCucumberSesame(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Stand the pieces upright to show their crisp green cores."
    }

    private static func timeCucumberSesameBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 5, additionalRoll: 3)
    }

    private static func countCucumberSesamePieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum GreenShisoSheet {
    static func prepareGreenShiso(_ rolls: Int) -> RollCard {
        let filling = measureGreenShisoFilling(rolls)
        return RollCard(id: "green-shiso", title: "Green Shiso", subtitle: "A shiso leaf wraps cucumber with a little tart ume.", category: "Slim maki",
                 minutes: timeGreenShisoBatch(rolls), pieces: countGreenShisoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutGreenShisoIngredients(rolls, filling), rollNote: shapeGreenShiso(rolls), serveNote: plateGreenShiso(rolls), artKey: "cucumber")
    }

    private static func measureGreenShisoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.cucumber, .shiso, .plum]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutGreenShisoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the cucumber into narrow batons, pat the shiso leaves dry and remove the stems, and stir the ume paste until spreadable.", fillings: filling, rolls: rolls)
    }

    private static func shapeGreenShiso(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep cucumber, shiso, and ume paste in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateGreenShiso(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Place the ends cut-side up so the leaf is visible."
    }

    private static func timeGreenShisoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countGreenShisoPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum CucumberMintSheet {
    static func prepareCucumberMint(_ rolls: Int) -> RollCard {
        let filling = measureCucumberMintFilling(rolls)
        return RollCard(id: "cucumber-mint", title: "Cucumber Mint", subtitle: "Fresh mint sits between crunchy cucumber and soft avocado.", category: "Maki",
                 minutes: timeCucumberMintBatch(rolls), pieces: countCucumberMintPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutCucumberMintIngredients(rolls, filling), rollNote: shapeCucumberMint(rolls), serveNote: plateCucumberMint(rolls), artKey: "cucumber")
    }

    private static func measureCucumberMintFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.cucumber, .mint, .avocado]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutCucumberMintIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the cucumber into narrow batons, tear the mint leaves lengthwise, and slice the avocado lengthwise.", fillings: filling, rolls: rolls)
    }

    private static func shapeCucumberMint(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay cucumber, mint, and avocado across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateCucumberMint(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Space the pieces slightly to protect the soft center."
    }

    private static func timeCucumberMintBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countCucumberMintPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum GardenStripeSheet {
    static func prepareGardenStripe(_ rolls: Int) -> RollCard {
        let filling = measureGardenStripeFilling(rolls)
        return RollCard(id: "garden-stripe", title: "Garden Stripe", subtitle: "Three finely cut vegetables make a striped cross-section.", category: "Square maki",
                 minutes: timeGardenStripeBatch(rolls), pieces: countGardenStripePieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutGardenStripeIngredients(rolls, filling), rollNote: shapeGardenStripe(rolls), serveNote: plateGardenStripe(rolls), artKey: "cucumber")
    }

    private static func measureGardenStripeFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.cucumber, .carrot, .cabbage]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutGardenStripeIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the cucumber into narrow batons, cut the carrot into fine matchsticks, and shred the cabbage finely.", fillings: filling, rolls: rolls)
    }

    private static func shapeGardenStripe(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread rice on the nori, leaving the far edge bare. Lay cucumber, carrot, and cabbage across the center and roll shut. Press four flat sides through the mat.", rolls: rolls)
    }

    private static func plateGardenStripe(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Turn the vegetable stripes in the same direction."
    }

    private static func timeGardenStripeBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 3)
    }

    private static func countGardenStripePieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum CucumberGingerSheet {
    static func prepareCucumberGinger(_ rolls: Int) -> RollCard {
        let filling = measureCucumberGingerFilling(rolls)
        return RollCard(id: "cucumber-ginger", title: "Cucumber Ginger", subtitle: "Pickled ginger runs through a seed-flecked rice roll.", category: "Inside-out",
                 minutes: timeCucumberGingerBatch(rolls), pieces: countCucumberGingerPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutCucumberGingerIngredients(rolls, filling), rollNote: shapeCucumberGinger(rolls), serveNote: plateCucumberGinger(rolls), artKey: "cucumber")
    }

    private static func measureCucumberGingerFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.cucumber, .ginger, .sesame]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutCucumberGingerIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the cucumber into narrow batons, drain the ginger and slice into ribbons, and measure the toasted sesame.", fillings: filling, rolls: rolls)
    }

    private static func shapeCucumberGinger(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place cucumber and ginger on the nori. Tuck the filling in, then shape the cylinder with light pressure. Coat the rice lightly with sesame.", rolls: rolls)
    }

    private static func plateCucumberGinger(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Plate the ginger side upward on each piece."
    }

    private static func timeCucumberGingerBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countCucumberGingerPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum CucumberWasabiSheet {
    static func prepareCucumberWasabi(_ rolls: Int) -> RollCard {
        let filling = measureCucumberWasabiFilling(rolls)
        return RollCard(id: "cucumber-wasabi", title: "Cucumber Wasabi", subtitle: "A slim roll with a delicate wasabi seam.", category: "Slim maki",
                 minutes: timeCucumberWasabiBatch(rolls), pieces: countCucumberWasabiPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutCucumberWasabiIngredients(rolls, filling), rollNote: shapeCucumberWasabi(rolls), serveNote: plateCucumberWasabi(rolls), artKey: "cucumber")
    }

    private static func measureCucumberWasabiFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.cucumber, .wasabi, .chive]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutCucumberWasabiIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the cucumber into narrow batons, measure a small dab of wasabi, and trim the chives to the width of the roll.", fillings: filling, rolls: rolls)
    }

    private static func shapeCucumberWasabi(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep cucumber, wasabi, and chives in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateCucumberWasabi(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Keep the narrow pieces close together for the pass."
    }

    private static func timeCucumberWasabiBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countCucumberWasabiPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum CucumberDaikonSheet {
    static func prepareCucumberDaikon(_ rolls: Int) -> RollCard {
        let filling = measureCucumberDaikonFilling(rolls)
        return RollCard(id: "cucumber-daikon", title: "Cucumber Daikon", subtitle: "Pickled radish and fresh cucumber bring two kinds of crunch.", category: "Maki",
                 minutes: timeCucumberDaikonBatch(rolls), pieces: countCucumberDaikonPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutCucumberDaikonIngredients(rolls, filling), rollNote: shapeCucumberDaikon(rolls), serveNote: plateCucumberDaikon(rolls), artKey: "cucumber")
    }

    private static func measureCucumberDaikonFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.cucumber, .daikon]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutCucumberDaikonIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the cucumber into narrow batons and blot the pickled daikon and cut matchsticks.", fillings: filling, rolls: rolls)
    }

    private static func shapeCucumberDaikon(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay cucumber and daikon across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateCucumberDaikon(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Stagger the white and green centers along the plate."
    }

    private static func timeCucumberDaikonBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countCucumberDaikonPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum BasilCucumberSheet {
    static func prepareBasilCucumber(_ rolls: Int) -> RollCard {
        let filling = measureBasilCucumberFilling(rolls)
        return RollCard(id: "basil-cucumber", title: "Basil Cucumber", subtitle: "Basil and lemon brighten a crisp cucumber center.", category: "Slim maki",
                 minutes: timeBasilCucumberBatch(rolls), pieces: countBasilCucumberPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutBasilCucumberIngredients(rolls, filling), rollNote: shapeBasilCucumber(rolls), serveNote: plateBasilCucumber(rolls), artKey: "cucumber")
    }

    private static func measureBasilCucumberFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.cucumber, .basil, .lemon]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutBasilCucumberIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the cucumber into narrow batons, tear the basil leaves along the midrib, and finely grate the lemon zest.", fillings: filling, rolls: rolls)
    }

    private static func shapeBasilCucumber(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep cucumber, basil, and lemon zest in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateBasilCucumber(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Align the open ends so the whole herb leaf shows."
    }

    private static func timeBasilCucumberBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countBasilCucumberPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}
