nonisolated enum EggRecipeBook {
    static let plans: [CounterFormula] = [
        CounterFormula(TamagoyakiChiveSheet.prepareTamagoyakiChive),
        CounterFormula(OmeletAvocadoSheet.prepareOmeletAvocado),
        CounterFormula(OmeletShiitakeSheet.prepareOmeletShiitake),
        CounterFormula(OmeletGingerSheet.prepareOmeletGinger),
        CounterFormula(OmeletSpinachSheet.prepareOmeletSpinach),
        CounterFormula(OmeletShisoSheet.prepareOmeletShiso),
        CounterFormula(OmeletCornSheet.prepareOmeletCorn),
        CounterFormula(OmeletPepperSheet.prepareOmeletPepper),
        CounterFormula(OmeletBonitoSheet.prepareOmeletBonito),
    ]
}

private nonisolated enum TamagoyakiChiveSheet {
    static func prepareTamagoyakiChive(_ rolls: Int) -> RollCard {
        let filling = measureTamagoyakiChiveFilling(rolls)
        return RollCard(id: "tamagoyaki-chive", title: "Tamagoyaki Chive", subtitle: "A sweet omelet strip with a slender chive seam.", category: "Slim maki",
                 minutes: timeTamagoyakiChiveBatch(rolls), pieces: countTamagoyakiChivePieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutTamagoyakiChiveIngredients(rolls, filling), rollNote: shapeTamagoyakiChive(rolls), serveNote: plateTamagoyakiChive(rolls), artKey: "egg")
    }

    private static func measureTamagoyakiChiveFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.egg, .chive]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutTamagoyakiChiveIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the cooked omelet into long strips and trim the chives to the width of the roll.", fillings: filling, rolls: rolls)
    }

    private static func shapeTamagoyakiChive(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep omelet and chives in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateTamagoyakiChive(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Arrange with the folds of omelet visible."
    }

    private static func timeTamagoyakiChiveBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 5, additionalRoll: 3)
    }

    private static func countTamagoyakiChivePieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum OmeletAvocadoSheet {
    static func prepareOmeletAvocado(_ rolls: Int) -> RollCard {
        let filling = measureOmeletAvocadoFilling(rolls)
        return RollCard(id: "omelet-avocado", title: "Omelet Avocado", subtitle: "Layered omelet and soft avocado under toasted sesame.", category: "Inside-out",
                 minutes: timeOmeletAvocadoBatch(rolls), pieces: countOmeletAvocadoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutOmeletAvocadoIngredients(rolls, filling), rollNote: shapeOmeletAvocado(rolls), serveNote: plateOmeletAvocado(rolls), artKey: "egg")
    }

    private static func measureOmeletAvocadoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.egg, .avocado, .sesame]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutOmeletAvocadoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the cooked omelet into long strips, slice the avocado lengthwise, and measure the toasted sesame.", fillings: filling, rolls: rolls)
    }

    private static func shapeOmeletAvocado(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place omelet and avocado on the nori. Tuck the filling in, then shape the cylinder with light pressure. Coat the rice lightly with sesame.", rolls: rolls)
    }

    private static func plateOmeletAvocado(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Show the omelet layers on the front row."
    }

    private static func timeOmeletAvocadoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countOmeletAvocadoPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum OmeletShiitakeSheet {
    static func prepareOmeletShiitake(_ rolls: Int) -> RollCard {
        let filling = measureOmeletShiitakeFilling(rolls)
        return RollCard(id: "omelet-shiitake", title: "Omelet Shiitake", subtitle: "Shiitake brings a savory note to the tender omelet.", category: "Maki",
                 minutes: timeOmeletShiitakeBatch(rolls), pieces: countOmeletShiitakePieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutOmeletShiitakeIngredients(rolls, filling), rollNote: shapeOmeletShiitake(rolls), serveNote: plateOmeletShiitake(rolls), artKey: "egg")
    }

    private static func measureOmeletShiitakeFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.egg, .mushroom, .scallion]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutOmeletShiitakeIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the cooked omelet into long strips, blot the cooked shiitake and slice thinly, and split the scallion lengthwise.", fillings: filling, rolls: rolls)
    }

    private static func shapeOmeletShiitake(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay omelet, shiitake, and scallion across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateOmeletShiitake(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Place one dark mushroom edge against each golden center."
    }

    private static func timeOmeletShiitakeBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countOmeletShiitakePieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum OmeletGingerSheet {
    static func prepareOmeletGinger(_ rolls: Int) -> RollCard {
        let filling = measureOmeletGingerFilling(rolls)
        return RollCard(id: "omelet-ginger", title: "Omelet Ginger", subtitle: "Pickled ginger keeps this egg and cucumber roll bright.", category: "Maki",
                 minutes: timeOmeletGingerBatch(rolls), pieces: countOmeletGingerPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutOmeletGingerIngredients(rolls, filling), rollNote: shapeOmeletGinger(rolls), serveNote: plateOmeletGinger(rolls), artKey: "egg")
    }

    private static func measureOmeletGingerFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.egg, .ginger, .cucumber]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutOmeletGingerIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the cooked omelet into long strips, drain the ginger and slice into ribbons, and cut the cucumber into narrow batons.", fillings: filling, rolls: rolls)
    }

    private static func shapeOmeletGinger(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay omelet, ginger, and cucumber across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateOmeletGinger(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Stack the pieces loosely to protect the omelet layers."
    }

    private static func timeOmeletGingerBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countOmeletGingerPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum OmeletSpinachSheet {
    static func prepareOmeletSpinach(_ rolls: Int) -> RollCard {
        let filling = measureOmeletSpinachFilling(rolls)
        return RollCard(id: "omelet-spinach", title: "Omelet Spinach", subtitle: "Bands of omelet, spinach and carrot form a squared roll.", category: "Square maki",
                 minutes: timeOmeletSpinachBatch(rolls), pieces: countOmeletSpinachPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutOmeletSpinachIngredients(rolls, filling), rollNote: shapeOmeletSpinach(rolls), serveNote: plateOmeletSpinach(rolls), artKey: "egg")
    }

    private static func measureOmeletSpinachFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.egg, .spinach, .carrot]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutOmeletSpinachIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the cooked omelet into long strips, squeeze the blanched spinach and gather into a narrow bundle, and cut the carrot into fine matchsticks.", fillings: filling, rolls: rolls)
    }

    private static func shapeOmeletSpinach(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread rice on the nori, leaving the far edge bare. Lay omelet, spinach, and carrot across the center and roll shut. Press four flat sides through the mat.", rolls: rolls)
    }

    private static func plateOmeletSpinach(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Line up the colored bands across two rows."
    }

    private static func timeOmeletSpinachBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 3)
    }

    private static func countOmeletSpinachPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum OmeletShisoSheet {
    static func prepareOmeletShiso(_ rolls: Int) -> RollCard {
        let filling = measureOmeletShisoFilling(rolls)
        return RollCard(id: "omelet-shiso", title: "Omelet Shiso", subtitle: "Tart plum and shiso contrast the subtle sweetness of egg.", category: "Slim maki",
                 minutes: timeOmeletShisoBatch(rolls), pieces: countOmeletShisoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutOmeletShisoIngredients(rolls, filling), rollNote: shapeOmeletShiso(rolls), serveNote: plateOmeletShiso(rolls), artKey: "egg")
    }

    private static func measureOmeletShisoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.egg, .shiso, .plum]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutOmeletShisoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the cooked omelet into long strips, pat the shiso leaves dry and remove the stems, and stir the ume paste until spreadable.", fillings: filling, rolls: rolls)
    }

    private static func shapeOmeletShiso(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep omelet, shiso, and ume paste in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateOmeletShiso(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Turn the dark shiso border outward as you plate."
    }

    private static func timeOmeletShisoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countOmeletShisoPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum OmeletCornSheet {
    static func prepareOmeletCorn(_ rolls: Int) -> RollCard {
        let filling = measureOmeletCornFilling(rolls)
        return RollCard(id: "omelet-corn", title: "Omelet Corn", subtitle: "Sweet corn sits beside the omelet in a creamy filling.", category: "Maki",
                 minutes: timeOmeletCornBatch(rolls), pieces: countOmeletCornPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutOmeletCornIngredients(rolls, filling), rollNote: shapeOmeletCorn(rolls), serveNote: plateOmeletCorn(rolls), artKey: "egg")
    }

    private static func measureOmeletCornFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.egg, .corn, .mayonnaise]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutOmeletCornIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the cooked omelet into long strips, drain and pat the corn dry, and measure the mayonnaise.", fillings: filling, rolls: rolls)
    }

    private static func shapeOmeletCorn(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay omelet, corn, and mayonnaise across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateOmeletCorn(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Lay the end pieces flat so the corn stays inside."
    }

    private static func timeOmeletCornBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countOmeletCornPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum OmeletPepperSheet {
    static func prepareOmeletPepper(_ rolls: Int) -> RollCard {
        let filling = measureOmeletPepperFilling(rolls)
        return RollCard(id: "omelet-pepper", title: "Omelet Pepper", subtitle: "Roasted pepper brings a sweet red stripe to the omelet.", category: "Inside-out",
                 minutes: timeOmeletPepperBatch(rolls), pieces: countOmeletPepperPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutOmeletPepperIngredients(rolls, filling), rollNote: shapeOmeletPepper(rolls), serveNote: plateOmeletPepper(rolls), artKey: "egg")
    }

    private static func measureOmeletPepperFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.egg, .pepper, .chive]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutOmeletPepperIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the cooked omelet into long strips, blot and slice the roasted pepper, and trim the chives to the width of the roll.", fillings: filling, rolls: rolls)
    }

    private static func shapeOmeletPepper(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place omelet, pepper, and chives on the nori. Tuck the filling in, then shape the cylinder with light pressure.", rolls: rolls)
    }

    private static func plateOmeletPepper(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Face the red and yellow cross-sections upward."
    }

    private static func timeOmeletPepperBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countOmeletPepperPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum OmeletBonitoSheet {
    static func prepareOmeletBonito(_ rolls: Int) -> RollCard {
        let filling = measureOmeletBonitoFilling(rolls)
        return RollCard(id: "omelet-bonito", title: "Omelet Bonito", subtitle: "Bonito flakes and a scallion thread deepen the omelet filling.", category: "Slim maki",
                 minutes: timeOmeletBonitoBatch(rolls), pieces: countOmeletBonitoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutOmeletBonitoIngredients(rolls, filling), rollNote: shapeOmeletBonito(rolls), serveNote: plateOmeletBonito(rolls), artKey: "egg")
    }

    private static func measureOmeletBonitoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.egg, .katsuobushi, .scallion]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutOmeletBonitoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Slice the cooked omelet into long strips, loosen the bonito flakes in a dry bowl, and split the scallion lengthwise.", fillings: filling, rolls: rolls)
    }

    private static func shapeOmeletBonito(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep omelet, bonito flakes, and scallion in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateOmeletBonito(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Turn the layers of omelet upward and line up the scallion threads."
    }

    private static func timeOmeletBonitoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countOmeletBonitoPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}
