nonisolated enum SweetpotatoRecipeBook {
    static let plans: [CounterFormula] = [
        CounterFormula(RoastedSweetPotatoSheet.prepareRoastedSweetPotato),
        CounterFormula(MisoSweetPotatoSheet.prepareMisoSweetPotato),
        CounterFormula(SweetPotatoGingerSheet.prepareSweetPotatoGinger),
        CounterFormula(SweetPotatoAvocadoSheet.prepareSweetPotatoAvocado),
        CounterFormula(SweetPotatoShisoSheet.prepareSweetPotatoShiso),
        CounterFormula(SweetPotatoPepperSheet.prepareSweetPotatoPepper),
        CounterFormula(SweetPotatoSpinachSheet.prepareSweetPotatoSpinach),
        CounterFormula(SweetPotatoUmeSheet.prepareSweetPotatoUme),
        CounterFormula(SweetPotatoEdamameSheet.prepareSweetPotatoEdamame),
    ]
}

private nonisolated enum RoastedSweetPotatoSheet {
    static func prepareRoastedSweetPotato(_ rolls: Int) -> RollCard {
        let filling = measureRoastedSweetPotatoFilling(rolls)
        return RollCard(id: "roasted-sweet-potato", title: "Roasted Sweet Potato", subtitle: "Roasted sweet potato with a toasted sesame exterior.", category: "Inside-out",
                 minutes: timeRoastedSweetPotatoBatch(rolls), pieces: countRoastedSweetPotatoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutRoastedSweetPotatoIngredients(rolls, filling), rollNote: shapeRoastedSweetPotato(rolls), serveNote: plateRoastedSweetPotato(rolls), artKey: "sweetpotato")
    }

    private static func measureRoastedSweetPotatoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.sweetPotato, .sesame]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutRoastedSweetPotatoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the roasted sweet potato into straight batons and measure the toasted sesame.", fillings: filling, rolls: rolls)
    }

    private static func shapeRoastedSweetPotato(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place sweet potato on the nori. Tuck the filling in, then shape the cylinder with light pressure. Coat the rice lightly with sesame.", rolls: rolls)
    }

    private static func plateRoastedSweetPotato(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Turn the orange cross-section upward."
    }

    private static func timeRoastedSweetPotatoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 4)
    }

    private static func countRoastedSweetPotatoPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum MisoSweetPotatoSheet {
    static func prepareMisoSweetPotato(_ rolls: Int) -> RollCard {
        let filling = measureMisoSweetPotatoFilling(rolls)
        return RollCard(id: "miso-sweet-potato", title: "Miso Sweet Potato", subtitle: "Miso deepens the sweetness of roasted potato.", category: "Maki",
                 minutes: timeMisoSweetPotatoBatch(rolls), pieces: countMisoSweetPotatoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutMisoSweetPotatoIngredients(rolls, filling), rollNote: shapeMisoSweetPotato(rolls), serveNote: plateMisoSweetPotato(rolls), artKey: "sweetpotato")
    }

    private static func measureMisoSweetPotatoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.sweetPotato, .miso, .scallion]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutMisoSweetPotatoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the roasted sweet potato into straight batons, stir the miso smooth, and split the scallion lengthwise.", fillings: filling, rolls: rolls)
    }

    private static func shapeMisoSweetPotato(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay sweet potato, miso, and scallion across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateMisoSweetPotato(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Wipe the knife before the next cut to preserve the miso stripe."
    }

    private static func timeMisoSweetPotatoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countMisoSweetPotatoPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum SweetPotatoGingerSheet {
    static func prepareSweetPotatoGinger(_ rolls: Int) -> RollCard {
        let filling = measureSweetPotatoGingerFilling(rolls)
        return RollCard(id: "sweet-potato-ginger", title: "Sweet Potato Ginger", subtitle: "Two tangy pickles cut through the soft sweet potato.", category: "Slim maki",
                 minutes: timeSweetPotatoGingerBatch(rolls), pieces: countSweetPotatoGingerPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutSweetPotatoGingerIngredients(rolls, filling), rollNote: shapeSweetPotatoGinger(rolls), serveNote: plateSweetPotatoGinger(rolls), artKey: "sweetpotato")
    }

    private static func measureSweetPotatoGingerFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.sweetPotato, .ginger, .daikon]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutSweetPotatoGingerIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the roasted sweet potato into straight batons, drain the ginger and slice into ribbons, and blot the pickled daikon and cut matchsticks.", fillings: filling, rolls: rolls)
    }

    private static func shapeSweetPotatoGinger(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep sweet potato, ginger, and daikon in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateSweetPotatoGinger(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Stand the narrow cuts upright and tuck the ends behind."
    }

    private static func timeSweetPotatoGingerBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countSweetPotatoGingerPieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum SweetPotatoAvocadoSheet {
    static func prepareSweetPotatoAvocado(_ rolls: Int) -> RollCard {
        let filling = measureSweetPotatoAvocadoFilling(rolls)
        return RollCard(id: "sweet-potato-avocado", title: "Sweet Potato Avocado", subtitle: "A crisp cucumber line holds the two soft fillings apart.", category: "Maki",
                 minutes: timeSweetPotatoAvocadoBatch(rolls), pieces: countSweetPotatoAvocadoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutSweetPotatoAvocadoIngredients(rolls, filling), rollNote: shapeSweetPotatoAvocado(rolls), serveNote: plateSweetPotatoAvocado(rolls), artKey: "sweetpotato")
    }

    private static func measureSweetPotatoAvocadoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.sweetPotato, .avocado, .cucumber]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutSweetPotatoAvocadoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the roasted sweet potato into straight batons, slice the avocado lengthwise, and cut the cucumber into narrow batons.", fillings: filling, rolls: rolls)
    }

    private static func shapeSweetPotatoAvocado(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay sweet potato, avocado, and cucumber across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateSweetPotatoAvocado(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Keep the cucumber seam visible between the two colors."
    }

    private static func timeSweetPotatoAvocadoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countSweetPotatoAvocadoPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum SweetPotatoShisoSheet {
    static func prepareSweetPotatoShiso(_ rolls: Int) -> RollCard {
        let filling = measureSweetPotatoShisoFilling(rolls)
        return RollCard(id: "sweet-potato-shiso", title: "Sweet Potato Shiso", subtitle: "Shiso gives the roasted sweet potato a fragrant edge.", category: "Inside-out",
                 minutes: timeSweetPotatoShisoBatch(rolls), pieces: countSweetPotatoShisoPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutSweetPotatoShisoIngredients(rolls, filling), rollNote: shapeSweetPotatoShiso(rolls), serveNote: plateSweetPotatoShiso(rolls), artKey: "sweetpotato")
    }

    private static func measureSweetPotatoShisoFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.sweetPotato, .shiso, .sesame]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutSweetPotatoShisoIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the roasted sweet potato into straight batons, pat the shiso leaves dry and remove the stems, and measure the toasted sesame.", fillings: filling, rolls: rolls)
    }

    private static func shapeSweetPotatoShiso(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Cover the nori evenly with rice and turn it rice-side down on a covered mat. Place sweet potato and shiso on the nori. Tuck the filling in, then shape the cylinder with light pressure. Coat the rice lightly with sesame.", rolls: rolls)
    }

    private static func plateSweetPotatoShiso(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Plate with the shiso border toward the front."
    }

    private static func timeSweetPotatoShisoBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 4)
    }

    private static func countSweetPotatoShisoPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum SweetPotatoPepperSheet {
    static func prepareSweetPotatoPepper(_ rolls: Int) -> RollCard {
        let filling = measureSweetPotatoPepperFilling(rolls)
        return RollCard(id: "sweet-potato-pepper", title: "Sweet Potato Pepper", subtitle: "A squared roll with a roasted pepper stripe.", category: "Square maki",
                 minutes: timeSweetPotatoPepperBatch(rolls), pieces: countSweetPotatoPepperPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutSweetPotatoPepperIngredients(rolls, filling), rollNote: shapeSweetPotatoPepper(rolls), serveNote: plateSweetPotatoPepper(rolls), artKey: "sweetpotato")
    }

    private static func measureSweetPotatoPepperFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.sweetPotato, .pepper, .chive]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutSweetPotatoPepperIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the roasted sweet potato into straight batons, blot and slice the roasted pepper, and trim the chives to the width of the roll.", fillings: filling, rolls: rolls)
    }

    private static func shapeSweetPotatoPepper(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread rice on the nori, leaving the far edge bare. Lay sweet potato, pepper, and chives across the center and roll shut. Press four flat sides through the mat.", rolls: rolls)
    }

    private static func plateSweetPotatoPepper(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Set the flat sides against the plate rim."
    }

    private static func timeSweetPotatoPepperBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 8, additionalRoll: 3)
    }

    private static func countSweetPotatoPepperPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum SweetPotatoSpinachSheet {
    static func prepareSweetPotatoSpinach(_ rolls: Int) -> RollCard {
        let filling = measureSweetPotatoSpinachFilling(rolls)
        return RollCard(id: "sweet-potato-spinach", title: "Sweet Potato Spinach", subtitle: "Spinach and mellow garlic balance the sweet potato.", category: "Maki",
                 minutes: timeSweetPotatoSpinachBatch(rolls), pieces: countSweetPotatoSpinachPieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutSweetPotatoSpinachIngredients(rolls, filling), rollNote: shapeSweetPotatoSpinach(rolls), serveNote: plateSweetPotatoSpinach(rolls), artKey: "sweetpotato")
    }

    private static func measureSweetPotatoSpinachFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.sweetPotato, .spinach, .garlic]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutSweetPotatoSpinachIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the roasted sweet potato into straight batons, squeeze the blanched spinach and gather into a narrow bundle, and mash the roasted garlic.", fillings: filling, rolls: rolls)
    }

    private static func shapeSweetPotatoSpinach(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay sweet potato, spinach, and garlic across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateSweetPotatoSpinach(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Arrange the spinach layer above the orange center."
    }

    private static func timeSweetPotatoSpinachBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countSweetPotatoSpinachPieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}

private nonisolated enum SweetPotatoUmeSheet {
    static func prepareSweetPotatoUme(_ rolls: Int) -> RollCard {
        let filling = measureSweetPotatoUmeFilling(rolls)
        return RollCard(id: "sweet-potato-ume", title: "Sweet Potato Ume", subtitle: "Ume and mint brighten the roast potato.", category: "Slim maki",
                 minutes: timeSweetPotatoUmeBatch(rolls), pieces: countSweetPotatoUmePieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutSweetPotatoUmeIngredients(rolls, filling), rollNote: shapeSweetPotatoUme(rolls), serveNote: plateSweetPotatoUme(rolls), artKey: "sweetpotato")
    }

    private static func measureSweetPotatoUmeFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.sweetPotato, .plum, .mint]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutSweetPotatoUmeIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the roasted sweet potato into straight batons, stir the ume paste until spreadable, and tear the mint leaves lengthwise.", fillings: filling, rolls: rolls)
    }

    private static func shapeSweetPotatoUme(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread a thin rice layer on the rough side of the nori. Keep sweet potato, ume paste, and mint in one narrow line. Tuck the near edge around the filling and roll into a slim cylinder. Trim any overlapping nori before sealing.", rolls: rolls)
    }

    private static func plateSweetPotatoUme(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 6)) Make straight cuts to leave the ume line intact."
    }

    private static func timeSweetPotatoUmeBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 6, additionalRoll: 3)
    }

    private static func countSweetPotatoUmePieces(_ rolls: Int) -> Int {
        6 * rolls
    }
}

private nonisolated enum SweetPotatoEdamameSheet {
    static func prepareSweetPotatoEdamame(_ rolls: Int) -> RollCard {
        let filling = measureSweetPotatoEdamameFilling(rolls)
        return RollCard(id: "sweet-potato-edamame", title: "Sweet Potato Edamame", subtitle: "A soft mash of edamame and white miso wraps roasted sweet potato.", category: "Maki",
                 minutes: timeSweetPotatoEdamameBatch(rolls), pieces: countSweetPotatoEdamamePieces(rolls), ingredients: CounterBenchPlanner.wrapper(for: rolls) + filling,
                 sliceNote: cutSweetPotatoEdamameIngredients(rolls, filling), rollNote: shapeSweetPotatoEdamame(rolls), serveNote: plateSweetPotatoEdamame(rolls), artKey: "sweetpotato")
    }

    private static func measureSweetPotatoEdamameFilling(_ rolls: Int) -> [RollPortion] {
        let filling: [NoriIngredient] = [.sweetPotato, .edamame, .miso]
        return filling.map { $0.portion(rolls) }
    }

    private static func cutSweetPotatoEdamameIngredients(_ rolls: Int, _ filling: [RollPortion]) -> String {
        CounterBenchPlanner.cuttingPlan("Cut the roasted sweet potato into straight batons, coarsely mash the cooked edamame, and stir the miso smooth.", fillings: filling, rolls: rolls)
    }

    private static func shapeSweetPotatoEdamame(_ rolls: Int) -> String {
        CounterBenchPlanner.wrappingPlan("Spread the rice on the rough side of the nori, leaving a narrow bare edge. Lay sweet potato, edamame, and miso across the lower third. Lift the mat, tuck once and finish seam down.", rolls: rolls)
    }

    private static func plateSweetPotatoEdamame(_ rolls: Int) -> String {
        "\(CounterBenchPlanner.plateCount(rolls: rolls, piecesPerRoll: 8)) Set the pieces upright to show the orange core and green mash."
    }

    private static func timeSweetPotatoEdamameBatch(_ rolls: Int) -> Int {
        CounterBenchPlanner.benchMinutes(rolls: rolls, firstRoll: 7, additionalRoll: 3)
    }

    private static func countSweetPotatoEdamamePieces(_ rolls: Int) -> Int {
        8 * rolls
    }
}
