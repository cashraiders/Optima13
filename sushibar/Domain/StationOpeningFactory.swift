import Foundation

/// A new location starts empty. Only the first-run kitchen receives sample bills
/// and dated stock. Both use the same menu order and ingredient identifiers.
enum StationOpeningFactory {
    static let startingMenu: Set<String> = ["salmon-avocado", "cucumber-sesame", "ginger-shrimp", "miso-mushroom"]
    static let seedPriority = ["salmon-avocado", "cucumber-sesame", "ginger-shrimp", "miso-mushroom"]

    static func emptyCounter(named name: String) -> CounterStation {
        CounterStation(id: UUID().uuidString, name: name, equipment: [], bins: openingBins(stocked: false),
                       menuIDs: startingMenu, tickets: [])
    }

    private static func openingBins(stocked: Bool) -> [CounterBin] {
        let today = Date()
        let stock: [NoriIngredient: (Int, Int)] = [
            .salmon: (12, 1), .avocado: (10, 0), .rice: (32, 0), .nori: (36, 5), .cucumber: (16, 2),
            .shrimp: (8, 1), .ginger: (14, 3), .sesame: (20, 6), .mushroom: (10, 1), .miso: (12, 4), .scallion: (8, 1)
        ]
        let top: [NoriIngredient] = [.salmon, .avocado, .rice, .nori, .cucumber, .shrimp, .ginger, .sesame, .mushroom, .miso, .scallion]
        let rest = NoriIngredient.allCases.filter { !top.contains($0) }.sorted { $0.portion(1).name < $1.portion(1).name }
        return (top + rest).map { ingredient in
            let (portions, days) = stocked ? stock[ingredient, default: (0, 0)] : (0, 0)
            let date = Calendar.current.date(byAdding: .day, value: days, to: today) ?? today
            return CounterBin(id: ingredient.rawValue, name: ingredient.portion(1).name, portions: portions, bestBy: date)
        }
    }

    static func openingBook() -> CounterBook {
        let stamp = Date()
        let labels = ["Table 04", "Counter 02", "Takeaway"]
        let tickets = seedPriority.prefix(3).enumerated().map { index, id in
            CounterTicket(id: UUID().uuidString, number: 101 + index, label: labels[index], recipeID: id,
                          quantity: 1, stage: .queued, createdAt: stamp.addingTimeInterval(Double(index - 2) * 60))
        }
        let station = CounterStation(id: "main-counter", name: "Main Counter", equipment: ["Bamboo mat", "Rice paddle"],
                                     bins: openingBins(stocked: true), menuIDs: startingMenu, tickets: tickets)
        return CounterBook(stations: [station], selectedStationID: station.id, custom: [], nextTicketNumber: 104)
    }
}
