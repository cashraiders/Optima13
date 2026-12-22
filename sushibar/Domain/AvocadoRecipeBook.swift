nonisolated enum AvocadoRecipeBook {
    static let plans: [CounterFormula] = [
        CounterFormula(AvocadoShisoSheet.prepareAvocadoShiso),
        CounterFormula(LemonMintAvocadoSheet.prepareLemonMintAvocado),
        CounterFormula(AvocadoAsparagusSheet.prepareAvocadoAsparagus),
        CounterFormula(AvocadoDaikonSheet.prepareAvocadoDaikon),
        CounterFormula(AvocadoPepperSheet.prepareAvocadoPepper),
        CounterFormula(AvocadoMangoSheet.prepareAvocadoMango),
        CounterFormula(AvocadoEdamameSheet.prepareAvocadoEdamame),
        CounterFormula(AvocadoUmeSheet.prepareAvocadoUme),
        CounterFormula(AvocadoSweetCornSheet.prepareAvocadoSweetCorn),
    ]
}

private nonisolated enum AvocadoShisoSheet {
    static func prepareAvocadoShiso(_ rolls: Int) -> RollCard {
        let filling = measureAvocadoShisoFilling(rolls)
        return RollCard(id: "avocado-shiso", title: "Avocado Shiso", subtitle: "Rich avocado in a shiso and sesame wrap.", category: "Inside-out",
                 minutes: timeAvocadoShisoBatch(rolls), pieces: countAvocadoShisoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutAvocadoShisoIngredients(rolls, filling), rollNote: shapeAvocadoShiso(rolls), serveNote: plateAvocadoShiso(rolls), artKey: "avocado")
    }

    private static func measureAvocadoShisoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.avocado, .shiso, .sesame]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutAvocadoShisoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the avocado lengthwise, pat the shiso leaves dry and remove the stems, and measure the toasted sesame.", fillings: filling, rolls: rolls)
    }

    private static func shapeAvocadoShiso(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place avocado and shiso on the nori. Tuck the filling in, then shape the cylinder with light pressure. Coat the rice lightly with sesame.", rolls: rolls)
    }

    private static func plateAvocadoShiso(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Wipe the blade between slices to keep the avocado tidy."
    }

    private static func timeAvocadoShisoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countAvocadoShisoPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum LemonMintAvocadoSheet {
    static func prepareLemonMintAvocado(_ rolls: Int) -> RollCard {
        let filling = measureLemonMintAvocadoFilling(rolls)
        return RollCard(id: "lemon-mint-avocado", title: "Lemon Mint Avocado", subtitle: "Lemon zest and mint lift soft avocado.", category: "Slim maki",
                 minutes: timeLemonMintAvocadoBatch(rolls), pieces: countLemonMintAvocadoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutLemonMintAvocadoIngredients(rolls, filling), rollNote: shapeLemonMintAvocado(rolls), serveNote: plateLemonMintAvocado(rolls), artKey: "avocado")
    }

    private static func measureLemonMintAvocadoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.avocado, .lemon, .mint]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutLemonMintAvocadoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the avocado lengthwise, finely grate the lemon zest, and tear the mint leaves lengthwise.", fillings: filling, rolls: rolls)
    }

    private static func shapeLemonMintAvocado(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep avocado, lemon zest, and mint in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateLemonMintAvocado(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Fan the narrow slices without pressing on the fruit."
    }

    private static func timeLemonMintAvocadoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countLemonMintAvocadoPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum AvocadoAsparagusSheet {
    static func prepareAvocadoAsparagus(_ rolls: Int) -> RollCard {
        let filling = measureAvocadoAsparagusFilling(rolls)
        return RollCard(id: "avocado-asparagus", title: "Avocado Asparagus", subtitle: "The asparagus spear gives the avocado roll structure.", category: "Maki",
                 minutes: timeAvocadoAsparagusBatch(rolls), pieces: countAvocadoAsparagusPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutAvocadoAsparagusIngredients(rolls, filling), rollNote: shapeAvocadoAsparagus(rolls), serveNote: plateAvocadoAsparagus(rolls), artKey: "avocado")
    }

    private static func measureAvocadoAsparagusFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.avocado, .asparagus, .chive]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutAvocadoAsparagusIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the avocado lengthwise, trim the blanched asparagus to length, and trim the chives to the width of the roll.", fillings: filling, rolls: rolls)
    }

    private static func shapeAvocadoAsparagus(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay avocado, asparagus, and chives across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateAvocadoAsparagus(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Put the two tip pieces at opposite ends of the plate."
    }

    private static func timeAvocadoAsparagusBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countAvocadoAsparagusPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum AvocadoDaikonSheet {
    static func prepareAvocadoDaikon(_ rolls: Int) -> RollCard {
        let filling = measureAvocadoDaikonFilling(rolls)
        return RollCard(id: "avocado-daikon", title: "Avocado Daikon", subtitle: "Pickled daikon cuts through rich avocado.", category: "Inside-out",
                 minutes: timeAvocadoDaikonBatch(rolls), pieces: countAvocadoDaikonPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutAvocadoDaikonIngredients(rolls, filling), rollNote: shapeAvocadoDaikon(rolls), serveNote: plateAvocadoDaikon(rolls), artKey: "avocado")
    }

    private static func measureAvocadoDaikonFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.avocado, .daikon, .sesame]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutAvocadoDaikonIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the avocado lengthwise, blot the pickled daikon and cut matchsticks, and measure the toasted sesame.", fillings: filling, rolls: rolls)
    }

    private static func shapeAvocadoDaikon(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place avocado and daikon on the nori. Tuck the filling in, then shape the cylinder with light pressure. Coat the rice lightly with sesame.", rolls: rolls)
    }

    private static func plateAvocadoDaikon(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Turn the pale radish stripe toward the diner."
    }

    private static func timeAvocadoDaikonBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countAvocadoDaikonPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum AvocadoPepperSheet {
    static func prepareAvocadoPepper(_ rolls: Int) -> RollCard {
        let filling = measureAvocadoPepperFilling(rolls)
        return RollCard(id: "avocado-pepper", title: "Avocado Pepper", subtitle: "Roasted red pepper and basil offset creamy avocado.", category: "Square maki",
                 minutes: timeAvocadoPepperBatch(rolls), pieces: countAvocadoPepperPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutAvocadoPepperIngredients(rolls, filling), rollNote: shapeAvocadoPepper(rolls), serveNote: plateAvocadoPepper(rolls), artKey: "avocado")
    }

    private static func measureAvocadoPepperFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.avocado, .pepper, .basil]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutAvocadoPepperIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the avocado lengthwise, blot and slice the roasted pepper, and tear the basil leaves along the midrib.", fillings: filling, rolls: rolls)
    }

    private static func shapeAvocadoPepper(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread rice on the nori, leaving the far edge bare. Lay avocado, pepper, and basil across the center and roll shut. Press four flat sides through the mat.", rolls: rolls)
    }

    private static func plateAvocadoPepper(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Align the colored stripes along the squared edge."
    }

    private static func timeAvocadoPepperBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 3)
    }

    private static func countAvocadoPepperPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum AvocadoMangoSheet {
    static func prepareAvocadoMango(_ rolls: Int) -> RollCard {
        let filling = measureAvocadoMangoFilling(rolls)
        return RollCard(id: "avocado-mango", title: "Avocado Mango", subtitle: "Mango and cucumber create sweet and crisp layers.", category: "Maki",
                 minutes: timeAvocadoMangoBatch(rolls), pieces: countAvocadoMangoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutAvocadoMangoIngredients(rolls, filling), rollNote: shapeAvocadoMango(rolls), serveNote: plateAvocadoMango(rolls), artKey: "avocado")
    }

    private static func measureAvocadoMangoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.avocado, .mango, .cucumber]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutAvocadoMangoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the avocado lengthwise, cut the mango into slender batons, and cut the cucumber into narrow batons.", fillings: filling, rolls: rolls)
    }

    private static func shapeAvocadoMango(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay avocado, mango, and cucumber across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateAvocadoMango(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Lift the soft fruit edge with a thin spatula for plating."
    }

    private static func timeAvocadoMangoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countAvocadoMangoPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum AvocadoEdamameSheet {
    static func prepareAvocadoEdamame(_ rolls: Int) -> RollCard {
        let filling = measureAvocadoEdamameFilling(rolls)
        return RollCard(id: "avocado-edamame", title: "Avocado Edamame", subtitle: "A coarse edamame mash and wasabi season avocado.", category: "Slim maki",
                 minutes: timeAvocadoEdamameBatch(rolls), pieces: countAvocadoEdamamePieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutAvocadoEdamameIngredients(rolls, filling), rollNote: shapeAvocadoEdamame(rolls), serveNote: plateAvocadoEdamame(rolls), artKey: "avocado")
    }

    private static func measureAvocadoEdamameFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.avocado, .edamame, .wasabi]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutAvocadoEdamameIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the avocado lengthwise, coarsely mash the cooked edamame, and measure a small dab of wasabi.", fillings: filling, rolls: rolls)
    }

    private static func shapeAvocadoEdamame(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep avocado, edamame, and wasabi in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateAvocadoEdamame(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Support the centers from below while moving the slices."
    }

    private static func timeAvocadoEdamameBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countAvocadoEdamamePieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum AvocadoUmeSheet {
    static func prepareAvocadoUme(_ rolls: Int) -> RollCard {
        let filling = measureAvocadoUmeFilling(rolls)
        return RollCard(id: "avocado-ume", title: "Avocado Ume", subtitle: "Fragrant shiso separates avocado from tart ume paste.", category: "Maki",
                 minutes: timeAvocadoUmeBatch(rolls), pieces: countAvocadoUmePieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutAvocadoUmeIngredients(rolls, filling), rollNote: shapeAvocadoUme(rolls), serveNote: plateAvocadoUme(rolls), artKey: "avocado")
    }

    private static func measureAvocadoUmeFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.avocado, .plum, .shiso]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutAvocadoUmeIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the avocado lengthwise, stir the ume paste until spreadable, and pat the shiso leaves dry and remove the stems.", fillings: filling, rolls: rolls)
    }

    private static func shapeAvocadoUme(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay avocado, ume paste, and shiso across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateAvocadoUme(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Show the plum line against the green avocado."
    }

    private static func timeAvocadoUmeBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countAvocadoUmePieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum AvocadoSweetCornSheet {
    static func prepareAvocadoSweetCorn(_ rolls: Int) -> RollCard {
        let filling = measureAvocadoSweetCornFilling(rolls)
        return RollCard(id: "avocado-sweet-corn", title: "Avocado Sweet Corn", subtitle: "Fresh basil and sweet corn add texture to soft avocado.", category: "Maki",
                 minutes: timeAvocadoSweetCornBatch(rolls), pieces: countAvocadoSweetCornPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutAvocadoSweetCornIngredients(rolls, filling), rollNote: shapeAvocadoSweetCorn(rolls), serveNote: plateAvocadoSweetCorn(rolls), artKey: "avocado")
    }

    private static func measureAvocadoSweetCornFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.avocado, .corn, .basil]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutAvocadoSweetCornIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the avocado lengthwise, drain and pat the corn dry, and tear the basil leaves along the midrib.", fillings: filling, rolls: rolls)
    }

    private static func shapeAvocadoSweetCorn(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay avocado, corn, and basil across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateAvocadoSweetCorn(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Lift the slices from below so the corn stays in the cut edges."
    }

    private static func timeAvocadoSweetCornBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countAvocadoSweetCornPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}
