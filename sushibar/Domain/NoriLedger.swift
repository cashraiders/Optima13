import Foundation
import Combine

/// Main-actor shift model. Each published state has already been accepted by its repository.
@MainActor
final class NoriLedger: ObservableObject {
    static let equipmentOptions = CounterEquipment.options
    @Published private var book: CounterBook
    private let repository: any CounterBookRepository
    /// Session-local generation invalidates background reports and protects asynchronous import commits.
    private(set) var revision: UInt64 = 0
    private static let pageSize = CounterKitchenBackup.pageSize
    private var archiveCache: (stationID: String, tickets: [CounterTicket])?

    convenience init(defaults: UserDefaults = .standard) {
        self.init(repository: DefaultsCounterBookRepository(defaults: defaults))
    }

    init(repository: any CounterBookRepository) {
        self.repository = repository
        if let data = repository.readBook(),
           let saved = try? JSONDecoder().decode(CounterBook.self, from: data),
           saved.stations.contains(where: { $0.id == saved.selectedStationID }) {
            book = Self.migrateServings(in: saved, repository: repository)
        } else {
            book = StationOpeningFactory.openingBook()
            if let data = try? JSONEncoder().encode(book) {
                repository.saveBook(data)
            }
        }
    }

    var activeStation: CounterStation { book.stations[currentIndex] }
    var selectedStationID: String { book.selectedStationID }
    var stations: [CounterStation] { book.stations }
    var activeMenuIDs: Set<String> { activeStation.menuIDs }
    var pantry: [CounterBin] { activeStation.bins }
    var allIngredients: [RollPortion] { Self.ingredientList }
    var openTickets: [CounterTicket] { activeStation.tickets }
    var servedCount: Int {
        let station = activeStation
        return (station.sealedPages ?? 0) * Self.pageSize + (station.recentServings?.count ?? 0)
    }
    /// Decode page data away from the SwiftUI view update. A station switch,
    /// new service or restore invalidates the snapshot before it enters the cache.
    func serviceHistory() async -> [CounterTicket] {
        let station = activeStation
        if let archiveCache, archiveCache.stationID == station.id { return archiveCache.tickets }
        let captured = revision
        let source = archiveSnapshot(for: station)
        let history = await Task.detached(priority: .userInitiated) { source.newestFirst() }.value
        guard captured == revision, !Task.isCancelled else { return [] }
        archiveCache = (station.id, history)
        return history
    }

    private func archiveSnapshot(for station: CounterStation) -> CounterArchiveSnapshot {
        let pages = (0..<(station.sealedPages ?? 0)).reversed().compactMap { page in
            repository.readArchive(station: station.id, page: page, generation: book.archiveGeneration)
        }
        return CounterArchiveSnapshot(recent: station.recentServings ?? [], pages: pages)
    }

    func ticket(id: String) -> CounterTicket? {
        if let active = openTickets.first(where: { $0.id == id }) { return active }
        if let recent = activeStation.recentServings?.first(where: { $0.id == id }) { return recent }
        // A newly served ticket can seal the page while its workbench is still open.
        if archiveCache?.stationID != selectedStationID {
            archiveCache = (selectedStationID, archiveSnapshot(for: activeStation).newestFirst())
        }
        return archiveCache?.tickets.first { $0.id == id }
    }
    var catalog: [RollCard] {
        book.custom.isEmpty ? Self.catalogOrder : Self.catalogOrder + book.custom
    }
    var menuRecipes: [RollCard] {
        let ids = activeMenuIDs
        return catalog.filter { ids.contains($0.id) }
    }

    private var currentIndex: Int { book.stations.firstIndex { $0.id == book.selectedStationID } ?? 0 }
    private static let ingredientList = NoriIngredient.allCases.map { $0.portion(1) }
    private static let catalogOrder: [RollCard] = {
        StationOpeningFactory.seedPriority.compactMap { CounterFormulas.index[$0] } + CounterFormulas.ordered.filter { !StationOpeningFactory.startingMenu.contains($0.id) }
    }()

    func recipe(id: String) -> RollCard? {
        CounterFormulas.index[id] ?? book.custom.first { $0.id == id }
    }

    func recipe(for ticket: CounterTicket) -> RollCard {
        recipe(id: ticket.recipeID) ?? archivedCard(for: ticket)
    }

    static func equipmentEffect(_ name: String) -> String { CounterEquipment.effect(of: name) }

    /// Assemble just once for both the work surface and its timing label.
    /// The published recipe retains its standard bench time.
    func plannedBatch(for ticket: CounterTicket) -> (card: RollCard, estimate: CounterPrepEstimate) {
        var batch = standardBatch(for: ticket)
        let estimate = CounterEquipment.estimate(standard: batch, rolls: ticket.quantity, equipment: activeStation.equipment)
        batch.minutes = estimate.minutes
        return (batch, estimate)
    }

    private func standardBatch(for ticket: CounterTicket) -> RollCard {
        if let formula = CounterFormulas.plans[ticket.recipeID] { return formula.assemble(ticket.quantity) }
        let source = recipe(for: ticket)
        let fillings = source.ingredients.compactMap { NoriIngredient(rawValue: $0.id) }
        return HouseRollBuilder(id: source.id, title: source.title)
            .noted(source.subtitle)
            .filled(with: fillings)
            .assemble(rolls: ticket.quantity)
    }

    private func archivedCard(for ticket: CounterTicket) -> RollCard {
        RollCard(id: ticket.recipeID, title: "Archived recipe", subtitle: "This ticket references a recipe from an earlier menu.",
                 category: "Archived", minutes: 0, pieces: 0, ingredients: [], sliceNote: "", rollNote: "", serveNote: "", artKey: "cucumber")
    }

    @discardableResult
    func addTicket(recipeID: String, quantity: Int, label: String) -> String? {
        guard activeMenuIDs.contains(recipeID), recipe(id: recipeID) != nil else { return "Add this recipe to the station menu first." }
        guard (1...24).contains(quantity) else { return "Choose between 1 and 24 rolls." }
        let label = label.trimmingCharacters(in: .whitespacesAndNewlines)
        guard label.count <= 48 else { return "Keep the ticket label to 48 characters." }
        guard book.nextTicketNumber < Int.max else { return "This kitchen has used its available ticket numbers." }
        let ticket = CounterTicket(id: UUID().uuidString, number: book.nextTicketNumber,
                                   label: label.isEmpty ? "Counter" : label, recipeID: recipeID,
                                   quantity: quantity, stage: .queued, createdAt: Date())
        let index = currentIndex
        changeBook {
            $0.stations[index].tickets.append(ticket)
            $0.nextTicketNumber += 1
        }
        return nil
    }

    @discardableResult
    func advance(ticketID: String) -> String? {
        let station = activeStation
        guard let index = station.tickets.firstIndex(where: { $0.id == ticketID }) else {
            return self.ticket(id: ticketID)?.stage == .served ? "This ticket has already been served." : "This ticket is unavailable at the current station."
        }
        let ticket = station.tickets[index]
        guard let next = ticket.stage.next else { return "This ticket has already been served." }
        if next == .served { return closeTicket(ticket, at: index) }
        var allocation: CounterStockIssuePlan?
        if ticket.stage == .queued {
            guard let card = recipe(id: ticket.recipeID) else { return "This archived recipe is unavailable for new prep." }
            do { allocation = try CounterStockIssuePlan.allocate(card: card, rolls: ticket.quantity, bins: station.bins, now: Date()) }
            catch { return error.localizedDescription }
        }
        changeStation {
            if let allocation {
                $0.bins = allocation.remaining
                $0.stockHistory?.consume(ingredientIDs: allocation.consumedIngredients)
            }
            $0.tickets[index].stage = next
        }
        return nil
    }

    private func closeTicket(_ ticket: CounterTicket, at index: Int) -> String? {
        var completed = ticket
        completed.stage = .served
        completed.servedAt = Date()
        let station = activeStation
        var recent = station.recentServings ?? []
        recent.append(completed)
        var pages = station.sealedPages ?? 0
        if recent.count == Self.pageSize {
            guard Self.storePage(recent, stationID: station.id, index: pages, generation: book.archiveGeneration, repository: repository) else {
                return "The ticket could not be filed. Try serving it again."
            }
            pages += 1
            recent.removeAll()
        }
        if archiveCache?.stationID == station.id { archiveCache?.tickets.insert(completed, at: 0) }
        changeStation {
            $0.tickets.remove(at: index)
            $0.recentServings = recent
            $0.sealedPages = pages
        }
        return nil
    }

    // A retry can overwrite an unreferenced page if the app stops before committing the new count.
    private static func storePage(_ tickets: [CounterTicket], stationID: String, index: Int, generation: String?, repository: any CounterBookRepository) -> Bool {
        guard let data = try? JSONEncoder().encode(tickets) else { return false }
        repository.saveArchive(data, station: stationID, page: index, generation: generation)
        return true
    }

    /// Migrate the original mixed ticket array without changing ticket identifiers or the order of service.
    private static func migrateServings(in saved: CounterBook, repository: any CounterBookRepository) -> CounterBook {
        var migrated = saved
        var changed = false
        for index in migrated.stations.indices {
            let station = migrated.stations[index]
            // A damaged count must never feed a negative range or an unbounded allocation.
            // Recount the contiguous pages without discarding the rest of the live kitchen.
            let maximum = min(max(saved.nextTicketNumber, 0), CounterKitchenBackup.maxBytes) / pageSize
            if let recorded = station.sealedPages, !(0...maximum).contains(recorded) {
                var recovered = 0
                while recovered < maximum,
                      repository.readArchive(station: station.id, page: recovered, generation: saved.archiveGeneration) != nil {
                    recovered += 1
                }
                migrated.stations[index].sealedPages = recovered
                changed = true
            }
            let old = station.tickets.filter { $0.stage == .served }
            guard !old.isEmpty else { continue }
            var recent = station.recentServings ?? []
            recent += old.sorted { ($0.servedAt ?? $0.createdAt) < ($1.servedAt ?? $1.createdAt) }
            var pages = migrated.stations[index].sealedPages ?? 0
            var start = 0
            while start + pageSize <= recent.count {
                let batch = Array(recent[start..<(start + pageSize)])
                guard storePage(batch, stationID: station.id, index: pages, generation: saved.archiveGeneration, repository: repository) else { return saved }
                pages += 1
                start += pageSize
            }
            migrated.stations[index].tickets.removeAll { $0.stage == .served }
            migrated.stations[index].recentServings = Array(recent.dropFirst(start))
            migrated.stations[index].sealedPages = pages
            changed = true
        }
        if changed, let data = try? JSONEncoder().encode(migrated) { repository.saveBook(data) }
        return migrated
    }

    @discardableResult
    func updateBin(id: String, portions: Int, bestBy: Date) -> String? {
        guard let index = pantry.firstIndex(where: { $0.id == id }) else { return "Choose an ingredient at this station." }
        guard (0...999).contains(portions) else { return "Enter between 0 and 999 portions." }
        guard (Date.distantPast...Date.distantFuture).contains(bestBy) else { return "Choose a valid date for this bin." }
        let before = pantry[index]
        let after = CounterBin(id: id, name: before.name, portions: portions, bestBy: bestBy)
        guard before != after else { return nil }
        let command = CounterStockCommand(before: before, after: after)
        changeStation {
            $0.bins[index] = after
            var history = $0.stockHistory ?? CounterStockHistory()
            history.record(command)
            $0.stockHistory = history
        }
        return nil
    }

    var canUndoStock: Bool { activeStation.stockHistory?.undo.isEmpty == false }
    var canRedoStock: Bool { activeStation.stockHistory?.redo.isEmpty == false }

    @discardableResult
    func undoStock() -> String? { replayStock(reversing: true) }

    @discardableResult
    func redoStock() -> String? { replayStock(reversing: false) }

    private func replayStock(reversing: Bool) -> String? {
        var bins = pantry
        guard var history = activeStation.stockHistory, history.move(reversing: reversing, bins: &bins) else {
            return "No matching stock edit is available at this station."
        }
        changeStation {
            $0.bins = bins
            $0.stockHistory = history
        }
        return nil
    }

    /// Freeze all station manifests and their immutable page data on the main actor, then encode off the UI thread.
    func exportBackup() async throws -> Data {
        let snapshot = book
        var pages: [String: [Data]] = [:]
        for station in snapshot.stations {
            for index in 0..<(station.sealedPages ?? 0) {
                guard let data = repository.readArchive(station: station.id, page: index, generation: snapshot.archiveGeneration) else {
                    throw CounterBackupIssue.missingPage
                }
                pages[station.id, default: []].append(data)
            }
        }
        return try await Task.detached(priority: .userInitiated) { [snapshot, pages] in
            try CounterKitchenBackup.pack(book: snapshot, pages: pages)
        }.value
    }

    /// Replace the kitchen only after every ticket, bin, recipe, command and archive page passes validation.
    func importBackup(_ data: Data) async throws {
        let startedAt = revision
        let volume = try await Task.detached(priority: .userInitiated) { try CounterKitchenBackup.unpack(data) }.value
        try Task.checkCancellation()
        guard revision == startedAt else { throw CounterBackupIssue.changed }
        for (station, pages) in volume.pages {
            for (index, page) in pages.enumerated() {
                repository.saveArchive(page, station: station, page: index, generation: volume.generation)
            }
        }
        repository.saveBook(volume.manifest)
        archiveCache = nil
        revision &+= 1
        book = volume.book
        repository.discardArchives(except: volume.generation)
    }

    /// Replace the local kitchen with a starter counter and erase all archived generations and command stacks.
    func resetCounter() {
        let fresh = StationOpeningFactory.openingBook()
        guard let data = try? JSONEncoder().encode(fresh) else { return }
        repository.saveBook(data)
        archiveCache = nil
        revision &+= 1
        book = fresh
        repository.discardArchives(except: nil)
    }

    @discardableResult
    func addStation(name: String) -> String? {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard (1...40).contains(name.count) else { return "Give your station a name of 1–40 characters." }
        guard !stations.contains(where: { $0.name.localizedCaseInsensitiveCompare(name) == .orderedSame }) else {
            return "A station with this name already exists."
        }
        let station = StationOpeningFactory.emptyCounter(named: name)
        changeBook {
            $0.stations.append(station)
            $0.selectedStationID = station.id
        }
        return nil
    }

    func selectStation(id: String) {
        guard id != selectedStationID, stations.contains(where: { $0.id == id }) else { return }
        changeBook { $0.selectedStationID = id }
    }

    func toggleEquipment(_ name: String) {
        guard Self.equipmentOptions.contains(name) else { return }
        changeStation {
            if $0.equipment.contains(name) { $0.equipment.remove(name) } else { $0.equipment.insert(name) }
        }
    }

    func toggleMenu(recipeID: String) {
        guard recipe(id: recipeID) != nil else { return }
        changeStation {
            if $0.menuIDs.contains(recipeID) { $0.menuIDs.remove(recipeID) } else { $0.menuIDs.insert(recipeID) }
        }
    }

    @discardableResult
    func addRecipe(title: String, subtitle: String, ingredientIDs: [String]) -> String? {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let subtitle = subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard (1...56).contains(title.count) else { return "Name your roll using 1–56 characters." }
        guard subtitle.count <= 240 else { return "Keep the recipe note to 240 characters." }
        guard !catalog.contains(where: { $0.title.localizedCaseInsensitiveCompare(title) == .orderedSame }) else {
            return "A recipe with this name already exists."
        }
        let extras = ingredientIDs.filter { $0 != "rice" && $0 != "nori" }
        let choices = extras.compactMap(NoriIngredient.init(rawValue:))
        guard (1...5).contains(extras.count), choices.count == extras.count, Set(extras).count == extras.count else {
            return "Choose 1–5 different fillings. Rice and nori are included."
        }
        let card = HouseRollBuilder(id: UUID().uuidString, title: title)
            .noted(subtitle)
            .filled(with: choices)
            .assemble(rolls: 1)
        let index = currentIndex
        changeBook {
            $0.custom.append(card)
            $0.stations[index].menuIDs.insert(card.id)
        }
        return nil
    }

    private func changeStation(_ apply: (inout CounterStation) -> Void) {
        let index = currentIndex
        changeBook { apply(&$0.stations[index]) }
    }

    private func changeBook(_ apply: (inout CounterBook) -> Void) {
        var updated = book
        apply(&updated)
        guard let data = try? JSONEncoder().encode(updated) else { return }
        repository.saveBook(data)
        revision &+= 1
        book = updated
    }
}
