import Foundation

nonisolated enum CounterBackupIssue: LocalizedError {
    case tooLarge, unreadable, edition, invalid(String), missingPage, changed

    var errorDescription: String? {
        switch self {
        case .tooLarge: "Kitchen backup files must fit within 64 MB."
        case .unreadable: "Choose a JSON backup exported from Nori Counter."
        case .edition: "This kitchen backup uses an unsupported format or version."
        case let .invalid(part): "The backup contains an invalid \(part). Your kitchen was kept as it was."
        case .missingPage: "A page of served tickets could not be read."
        case .changed: "The kitchen changed while the backup was being checked. Import it again to replace the current kitchen."
        }
    }
}

/// Portable JSON contains the manifest, stock commands and every full archive page.
/// Page namespaces belong to the receiving device and are never trusted from a file.
nonisolated struct CounterKitchenBackup: Codable, Sendable {
    static let maxBytes = 64 * 1024 * 1024
    static let pageSize = 64
    var format = "nori-counter-kitchen"
    var version = 1
    var book: CounterBook
    var pages: [String: [[CounterTicket]]]

    static func pack(book: CounterBook, pages: [String: [Data]]) throws -> Data {
        var manifest = book
        manifest.archiveGeneration = nil
        let decoder = JSONDecoder()
        let records = try pages.mapValues { try $0.map { try decoder.decode([CounterTicket].self, from: $0) } }
        let backup = Self(book: manifest, pages: records)
        try backup.validate()
        let data = try JSONEncoder().encode(backup)
        guard data.count <= maxBytes else { throw CounterBackupIssue.tooLarge }
        return data
    }

    /// Check all relationships before encoding pages into a fresh generation for a single manifest swap.
    static func unpack(_ data: Data) throws -> CounterRestoreVolume {
        guard data.count <= maxBytes else { throw CounterBackupIssue.tooLarge }
        guard var backup = try? JSONDecoder().decode(Self.self, from: data) else { throw CounterBackupIssue.unreadable }
        try backup.validate()
        let generation = UUID().uuidString
        backup.book.archiveGeneration = generation
        let encoder = JSONEncoder()
        let pages = try backup.pages.mapValues { try $0.map { try encoder.encode($0) } }
        return try CounterRestoreVolume(book: backup.book, manifest: encoder.encode(backup.book), pages: pages, generation: generation)
    }

    func validate() throws {
        guard version == 1, format == "nori-counter-kitchen" else { throw CounterBackupIssue.edition }
        var recipeIDs = Set(CounterFormulas.index.keys)
        var names = Set(CounterFormulas.ordered.map { $0.title.lowercased() })
        for card in book.custom {
            try validateCard(card)
            guard recipeIDs.insert(card.id).inserted, names.insert(card.title.lowercased()).inserted else { throw CounterBackupIssue.invalid("duplicate recipe") }
        }
        let stationIDs = Set(book.stations.map(\.id))
        guard !stationIDs.isEmpty, stationIDs.count == book.stations.count, stationIDs.contains(book.selectedStationID),
              Set(pages.keys).isSubset(of: stationIDs), book.nextTicketNumber > 0, book.nextTicketNumber < Int.max else { throw CounterBackupIssue.invalid("station manifest") }
        var ticketIDs: Set<String> = []
        var numbers: Set<Int> = []
        var stationNames: Set<String> = []
        for station in book.stations {
            guard validID(station.id), validText(station.name, limit: 40), stationNames.insert(station.name.lowercased()).inserted,
                  station.menuIDs.isSubset(of: recipeIDs), station.equipment.isSubset(of: Set(CounterEquipment.options)) else { throw CounterBackupIssue.invalid("station setup") }
            try validatePantry(station)
            let archive = pages[station.id] ?? []
            let tail = station.recentServings ?? []
            guard archive.count == (station.sealedPages ?? 0), tail.count < Self.pageSize else { throw CounterBackupIssue.invalid("archive length") }
            func inspect(_ ticket: CounterTicket, served: Bool) throws {
                guard validID(ticket.id), recipeIDs.contains(ticket.recipeID), (1...24).contains(ticket.quantity),
                      (ticket.stage == .served) == served, served || ticket.servedAt == nil,
                      validDate(ticket.createdAt), ticket.servedAt.map(validDate) != false,
                      validText(ticket.label, limit: 48), ticket.number > 0, ticket.number < book.nextTicketNumber,
                      numbers.insert(ticket.number).inserted, ticketIDs.insert(ticket.id).inserted else { throw CounterBackupIssue.invalid("ticket record") }
            }
            for ticket in station.tickets { try inspect(ticket, served: false) }
            for ticket in tail { try inspect(ticket, served: true) }
            for page in archive {
                guard page.count == Self.pageSize else { throw CounterBackupIssue.invalid("archive page") }
                for ticket in page { try inspect(ticket, served: true) }
            }
        }
    }

    private func validID(_ value: String) -> Bool {
        (1...128).contains(value.utf8.count) && value.utf8.allSatisfy {
            (48...57).contains($0) || (65...90).contains($0) || (97...122).contains($0) || $0 == 45 || $0 == 95
        }
    }

    private func validText(_ string: String, limit: Int) -> Bool {
        !string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && string.count <= limit
    }

    private func validDate(_ date: Date) -> Bool { (Date.distantPast...Date.distantFuture).contains(date) }

    private func validateCard(_ card: RollCard) throws {
        let ids = card.ingredients.map(\.id)
        guard validID(card.id), validText(card.title, limit: 56), validText(card.subtitle, limit: 240),
              (3...7).contains(ids.count), Array(ids.prefix(2)) == ["rice", "nori"], Set(ids).count == ids.count,
              card.ingredients.allSatisfy({ NoriIngredient(rawValue: $0.id)?.portion(1) == $0 }),
              card.pieces == 8, card.minutes == 2 + ids.count, card.category == "House recipe",
              [card.sliceNote, card.rollNote, card.serveNote].allSatisfy({ validText($0, limit: 1024) }),
              CounterFormulas.ordered.contains(where: { $0.artKey == card.artKey }) else { throw CounterBackupIssue.invalid("house recipe") }
    }

    private func validBin(_ bin: CounterBin) -> Bool {
        NoriIngredient(rawValue: bin.id)?.portion(1).name == bin.name && (0...999).contains(bin.portions) && validDate(bin.bestBy)
    }

    private func validatePantry(_ station: CounterStation) throws {
        guard station.bins.count == NoriIngredient.allCases.count,
              Set(station.bins.map(\.id)) == Set(NoriIngredient.allCases.map(\.rawValue)),
              station.bins.allSatisfy(validBin) else { throw CounterBackupIssue.invalid("pantry bin") }
        guard let history = station.stockHistory else { return }
        guard history.undo.count + history.redo.count <= CounterStockHistory.limit else { throw CounterBackupIssue.invalid("stock history length") }
        for reversing in [true, false] {
            var bins = station.bins
            for command in (reversing ? history.undo : history.redo).reversed() {
                guard command.before.id == command.after.id, command.before != command.after,
                      validBin(command.before), validBin(command.after), command.apply(to: &bins, reversing: reversing) else {
                    throw CounterBackupIssue.invalid("stock history transition")
                }
            }
        }
    }
}

/// Prepared in the background. The main actor only writes encoded pages and swaps the active manifest.
nonisolated struct CounterRestoreVolume: Sendable {
    let book: CounterBook
    let manifest: Data
    let pages: [String: [Data]]
    let generation: String
}

