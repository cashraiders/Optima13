import Foundation

/// A scaled ingredient line. The stable identifier joins the printable measure
/// to the station's bin even when the displayed unit changes with batch size.
nonisolated struct RollPortion: Codable, Hashable, Identifiable, Sendable {
    let id: String
    let name: String
    let amount: String
}

/// Complete work instructions for a batch. Library cards describe one roll.
/// The service ledger scales the card and adjusts its duration for the active station.
nonisolated struct RollCard: Codable, Hashable, Identifiable, Sendable {
    let id: String
    let title: String
    let subtitle: String
    let category: String
    var minutes: Int
    let pieces: Int
    let ingredients: [RollPortion]
    let sliceNote: String
    let rollNote: String
    let serveNote: String
    let artKey: String
}

/// Persisted progression of one ticket. Only the transition out of the queue
/// deducts ingredients, so replaying the preparation board never charges stock twice.
nonisolated enum CounterStage: String, Codable, Hashable, CaseIterable, Sendable {
    case queued, slicing, rolling, plating, served

    var title: String {
        switch self {
        case .queued: "Queued"
        case .slicing: "Slicing"
        case .rolling: "Rolling"
        case .plating: "Plating"
        case .served: "Served"
        }
    }

    var next: Self? {
        switch self {
        case .queued: .slicing
        case .slicing: .rolling
        case .rolling: .plating
        case .plating: .served
        case .served: nil
        }
    }
}

/// An order belongs to one station. Its display number follows the kitchen-wide
/// sequence, while its immutable identifier binds saved gestures to the order.
nonisolated struct CounterTicket: Codable, Hashable, Identifiable, Sendable {
    let id: String
    let number: Int
    let label: String
    let recipeID: String
    let quantity: Int
    var stage: CounterStage
    let createdAt: Date
    var servedAt: Date?
}

/// Inventory labels shown by the pantry filters and the station's date watch.
nonisolated enum BinCondition: String, CaseIterable {
    case ready, useToday, expired, empty

    var title: String {
        switch self {
        case .ready: "Ready"
        case .useToday: "Use today"
        case .expired: "Past date"
        case .empty: "Empty"
        }
    }
}

/// A single dated batch of one ingredient, counted in complete roll portions.
nonisolated struct CounterBin: Codable, Hashable, Identifiable, Sendable {
    let id: String
    let name: String
    var portions: Int
    var bestBy: Date

    var status: BinCondition {
        condition(on: Date())
    }

    /// Compares the local calendar date on the label, ignoring the hour of entry.
    /// An empty bin takes priority so it does not appear as usable today.
    func condition(on today: Date, calendar: Calendar = .current) -> BinCondition {
        guard portions > 0 else { return .empty }
        switch calendar.compare(bestBy, to: today, toGranularity: .day) {
        case .orderedAscending: return .expired
        case .orderedSame: return .useToday
        case .orderedDescending: return .ready
        }
    }
}

/// Per-location working set. Sealed pages contain 64 historical tickets each.
/// Older manifests lack the optional archive and command fields.
nonisolated struct CounterStation: Codable, Hashable, Identifiable, Sendable {
    let id: String
    var name: String
    var equipment: Set<String>
    var bins: [CounterBin]
    var menuIDs: Set<String>
    var tickets: [CounterTicket]
    var recentServings: [CounterTicket]?
    var sealedPages: Int?
    var stockHistory: CounterStockHistory?
}

/// Atomic manifest shared by all stations. Recipes are shared across locations,
/// while menu membership, equipment, bins and the ticket queue belong to each station.
nonisolated struct CounterBook: Codable, Sendable {
    var stations: [CounterStation]
    var selectedStationID: String
    var custom: [RollCard]
    var nextTicketNumber: Int
    var archiveGeneration: String?
}

/// Stable pantry vocabulary used by the recipe sheets and backup validator.
/// A portion is one roll's measured share of an ingredient.
nonisolated enum NoriIngredient: String, CaseIterable {
    case rice, nori, salmon, avocado, cucumber, sesame, shrimp, ginger, mushroom, miso
    case tuna, crab, tofu, egg, sweetPotato, daikon, carrot, scallion, shiso, chive
    case lemon, pepper, asparagus, spinach, mango, furikake, hijiki, edamame, plum, mint
    case wasabi, cabbage, pineapple, basil, corn, garlic, katsuobushi, tamari, mayonnaise

    private var measure: (name: String, amount: Int, unit: String) {
        switch self {
        case .rice: ("Seasoned rice", 90, "g")
        case .nori: ("Nori", 1, "sheet")
        case .salmon: ("Cooked salmon", 35, "g")
        case .avocado: ("Avocado", 25, "g")
        case .cucumber: ("Cucumber", 20, "g")
        case .sesame: ("Toasted sesame", 1, "tsp")
        case .shrimp: ("Cooked shrimp", 35, "g")
        case .ginger: ("Pickled ginger", 6, "g")
        case .mushroom: ("Cooked shiitake", 30, "g")
        case .miso: ("White miso", 1, "tsp")
        case .tuna: ("Cooked tuna", 35, "g")
        case .crab: ("Cooked crab", 35, "g")
        case .tofu: ("Firm tofu", 35, "g")
        case .egg: ("Cooked omelet", 35, "g")
        case .sweetPotato: ("Roasted sweet potato", 35, "g")
        case .daikon: ("Pickled daikon", 20, "g")
        case .carrot: ("Carrot", 15, "g")
        case .scallion: ("Scallion", 5, "g")
        case .shiso: ("Shiso", 2, "leaves")
        case .chive: ("Chives", 3, "g")
        case .lemon: ("Lemon zest", 1, "pinch")
        case .pepper: ("Roasted pepper", 20, "g")
        case .asparagus: ("Blanched asparagus", 20, "g")
        case .spinach: ("Blanched spinach", 20, "g")
        case .mango: ("Mango", 20, "g")
        case .furikake: ("Furikake", 1, "tsp")
        case .hijiki: ("Prepared seaweed salad", 15, "g")
        case .edamame: ("Cooked edamame", 20, "g")
        case .plum: ("Ume paste", 1, "tsp")
        case .mint: ("Mint", 3, "leaves")
        case .wasabi: ("Wasabi", 1, "pinch")
        case .cabbage: ("Red cabbage", 15, "g")
        case .pineapple: ("Pineapple", 20, "g")
        case .basil: ("Basil", 2, "leaves")
        case .corn: ("Cooked sweet corn", 15, "g")
        case .garlic: ("Roasted garlic", 1, "clove")
        case .katsuobushi: ("Bonito flakes", 1, "pinch")
        case .tamari: ("Tamari", 1, "tsp")
        case .mayonnaise: ("Mayonnaise", 1, "tsp")
        }
    }

    func portion(_ rollCount: Int) -> RollPortion {
        let measure = self.measure
        let quantity = measure.amount * rollCount
        let plural: [String: String] = ["sheet": "sheets", "pinch": "pinches", "clove": "cloves"]
        let unit = quantity > 1 ? plural[measure.unit, default: measure.unit] : measure.unit
        return RollPortion(id: rawValue, name: measure.name, amount: "\(quantity) \(unit)")
    }
}
