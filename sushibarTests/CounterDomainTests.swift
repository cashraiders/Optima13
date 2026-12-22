import Foundation
import XCTest
@testable import sushibar

/// Every scenario starts with an isolated UserDefaults suite, including re-launch tests.
final class CounterDomainTests: XCTestCase {
    @MainActor private func kitchen() -> (NoriLedger, UserDefaults) {
        let name = "nori.counter.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        addTeardownBlock { UserDefaults(suiteName: name)?.removePersistentDomain(forName: name) }
        return (NoriLedger(repository: DefaultsCounterBookRepository(defaults: defaults)), defaults)
    }

    private func parsed(_ data: Data) throws -> CounterKitchenBackup {
        try JSONDecoder().decode(CounterKitchenBackup.self, from: data)
    }

    @MainActor private func fill(_ ledger: NoriLedger, id: String, portions: Int) {
        XCTAssertNil(ledger.updateBin(id: id, portions: portions, bestBy: Date().addingTimeInterval(86_400)))
    }

    @MainActor private func serve(_ ledger: NoriLedger, id: String) {
        for _ in 0..<4 { XCTAssertNil(ledger.advance(ticketID: id)) }
        XCTAssertEqual(ledger.ticket(id: id)?.stage, .served)
    }

    @MainActor func testEveryRecipeScalesIngredientMeasuresPiecesAndTime() throws {
        let (ledger, _) = kitchen()
        XCTAssertEqual(ledger.catalog.count, 98)
        for card in ledger.catalog {
            let single = try XCTUnwrap(CounterFormulas.plans[card.id])
            XCTAssertEqual(single.assemble(1), card)
            let batch = single.assemble(17)
            XCTAssertEqual(batch.pieces, card.pieces * 17, card.title)
            XCTAssertEqual(batch.ingredients, try card.ingredients.map { try XCTUnwrap(NoriIngredient(rawValue: $0.id)).portion(17) })
            XCTAssertGreaterThan(batch.minutes, card.minutes)
            XCTAssertTrue(batch.sliceNote.contains(batch.ingredients[2].amount), card.title)
            XCTAssertTrue(batch.rollNote.contains("groups of 6"), card.title)
            XCTAssertTrue(batch.serveNote.contains("\(batch.pieces)"), card.title)
        }
    }

    func testBoardTurnoverAffectsEstimatedTimeAndPlatePlan() {
        XCTAssertEqual(CounterBenchPlanner.benchMinutes(rolls: 6, firstRoll: 6, additionalRoll: 3), 21)
        XCTAssertEqual(CounterBenchPlanner.benchMinutes(rolls: 7, firstRoll: 6, additionalRoll: 3), 25)
        XCTAssertTrue(CounterBenchPlanner.plateCount(rolls: 13, piecesPerRoll: 8).contains("3 board loads"))
    }

    func testFreshnessUsesStationCalendarDays() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Tokyo"))
        let label = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 8, day: 2, hour: 10)))
        var bin = CounterBin(id: "rice", name: "Seasoned rice", portions: 1, bestBy: label)
        XCTAssertEqual(bin.condition(on: label.addingTimeInterval(-86_400), calendar: calendar), .ready)
        XCTAssertEqual(bin.condition(on: label.addingTimeInterval(13 * 3600), calendar: calendar), .useToday)
        XCTAssertEqual(bin.condition(on: label.addingTimeInterval(14 * 3600), calendar: calendar), .expired)
        bin.portions = 0
        XCTAssertEqual(bin.condition(on: label, calendar: calendar), .empty)
    }

    @MainActor func testStockoutAndExpiryLeaveTicketAndEveryBinUntouched() throws {
        let (ledger, _) = kitchen()
        let ticket = try XCTUnwrap(ledger.openTickets.first)
        fill(ledger, id: "avocado", portions: 0)
        let short = ledger.pantry
        XCTAssertNotNil(ledger.advance(ticketID: ticket.id))
        XCTAssertEqual(short, ledger.pantry)
        XCTAssertNil(ledger.updateBin(id: "avocado", portions: 21, bestBy: Date().addingTimeInterval(-172_800)))
        let dated = ledger.pantry
        XCTAssertNotNil(ledger.advance(ticketID: ticket.id))
        XCTAssertEqual(dated, ledger.pantry)
        XCTAssertEqual(ledger.ticket(id: ticket.id)?.stage, .queued)
    }

    @MainActor func testEquipmentChangesOnlyTicketTimeAndStagingCapacity() throws {
        let (ledger, defaults) = kitchen()
        XCTAssertNil(ledger.addTicket(recipeID: "ginger-shrimp", quantity: 13, label: "Dinner"))
        let ticket = try XCTUnwrap(ledger.openTickets.last)
        let stock = ledger.pantry
        let base = try XCTUnwrap(CounterFormulas.plans[ticket.recipeID]).assemble(ticket.quantity)
        XCTAssertEqual(ledger.plannedBatch(for: ticket).card, base)
        XCTAssertEqual(ledger.plannedBatch(for: ticket).estimate.boardCapacity, 6)
        ledger.toggleEquipment("Prep boards")
        XCTAssertEqual(ledger.plannedBatch(for: ticket).estimate.difference, -1)
        XCTAssertEqual(ledger.plannedBatch(for: ticket).estimate.boardCapacity, 12)
        ledger.toggleEquipment("Serving trays")
        ledger.toggleEquipment("Chilled rail")
        ledger.toggleEquipment("Ticket rail")
        XCTAssertEqual(ledger.plannedBatch(for: ticket).estimate.difference, -6)
        var expected = base
        expected.minutes -= 6
        XCTAssertEqual(NoriLedger(defaults: defaults).plannedBatch(for: ticket).card, expected)
        XCTAssertEqual(ledger.pantry, stock)
        for name in NoriLedger.equipmentOptions { XCTAssertFalse(NoriLedger.equipmentEffect(name).isEmpty) }
    }

    @MainActor func testMissingStarterToolsUseTheStandardBoardGroupCount() throws {
        let (ledger, _) = kitchen()
        XCTAssertNil(ledger.addTicket(recipeID: "salmon-avocado", quantity: 7, label: "East"))
        let ticket = try XCTUnwrap(ledger.openTickets.last)
        ledger.toggleEquipment("Bamboo mat")
        ledger.toggleEquipment("Rice paddle")
        XCTAssertEqual(ledger.plannedBatch(for: ticket).estimate.difference, 3)
        ledger.toggleEquipment("Chilled rail")
        XCTAssertEqual(ledger.plannedBatch(for: ticket).estimate.difference, 3)
        XCTAssertEqual(ledger.plannedBatch(for: ticket).card.minutes, ledger.plannedBatch(for: ticket).estimate.minutes)
    }

    @MainActor func testQuantityIsConsumedOnceForEntireTicket() async throws {
        let (ledger, _) = kitchen()
        XCTAssertNil(ledger.addTicket(recipeID: "salmon-avocado", quantity: 3, label: "  Window  "))
        let ticket = try XCTUnwrap(ledger.openTickets.last)
        let before = ledger.pantry
        serve(ledger, id: ticket.id)
        for bin in before {
            let required = ledger.recipe(for: ticket).ingredients.contains { $0.id == bin.id }
            XCTAssertEqual(ledger.pantry.first { $0.id == bin.id }?.portions, bin.portions - (required ? 3 : 0))
        }
        let history = await ledger.serviceHistory()
        XCTAssertEqual(history.first?.label, "Window")
        XCTAssertNotNil(ledger.advance(ticketID: ticket.id))
    }

    @MainActor func testCommandRestoresExactPortionsAndLabelDateAfterRelaunch() throws {
        let (ledger, defaults) = kitchen()
        let before = try XCTUnwrap(ledger.pantry.first { $0.id == "avocado" })
        fill(ledger, id: before.id, portions: 0)
        let after = try XCTUnwrap(ledger.pantry.first { $0.id == before.id })
        let reopened = NoriLedger(defaults: defaults)
        XCTAssertTrue(reopened.canUndoStock)
        XCTAssertNil(reopened.undoStock())
        XCTAssertEqual(reopened.pantry.first { $0.id == before.id }, before)
        let reopenedAgain = NoriLedger(defaults: defaults)
        XCTAssertNil(reopenedAgain.redoStock())
        XCTAssertEqual(reopenedAgain.pantry.first { $0.id == before.id }, after)
    }

    @MainActor func testRecipeConsumptionInvalidatesConflictingEditsOnly() throws {
        let (ledger, _) = kitchen()
        fill(ledger, id: "corn", portions: 9)
        fill(ledger, id: "avocado", portions: 11)
        XCTAssertNil(ledger.advance(ticketID: try XCTUnwrap(ledger.openTickets.first).id))
        XCTAssertNil(ledger.undoStock())
        XCTAssertEqual(ledger.pantry.first { $0.id == "corn" }?.portions, 0)
        XCTAssertEqual(ledger.pantry.first { $0.id == "avocado" }?.portions, 10)
        XCTAssertFalse(ledger.canUndoStock)
    }

    @MainActor func testConsumptionDiscardsConflictingRedoWithoutTouchingOtherBins() throws {
        let (ledger, _) = kitchen()
        fill(ledger, id: "avocado", portions: 40)
        XCTAssertNil(ledger.undoStock())
        XCTAssertTrue(ledger.canRedoStock)
        XCTAssertNil(ledger.advance(ticketID: try XCTUnwrap(ledger.openTickets.first).id))
        XCTAssertFalse(ledger.canRedoStock)
    }

    @MainActor func testFreshEditBranchesHistoryAndFailedEditPreservesIt() {
        let (ledger, _) = kitchen()
        fill(ledger, id: "rice", portions: 18)
        XCTAssertNil(ledger.undoStock())
        XCTAssertNotNil(ledger.updateBin(id: "rice", portions: 1000, bestBy: Date()))
        XCTAssertTrue(ledger.canRedoStock)
        fill(ledger, id: "nori", portions: 18)
        XCTAssertFalse(ledger.canRedoStock)
    }

    @MainActor func testNoOpDoesNotCreateStockCommand() throws {
        let (ledger, _) = kitchen()
        let bin = try XCTUnwrap(ledger.pantry.first)
        XCTAssertNil(ledger.updateBin(id: bin.id, portions: bin.portions, bestBy: bin.bestBy))
        XCTAssertFalse(ledger.canUndoStock)
    }

    @MainActor func testUndoStackIsBoundedAndIsolatedByStation() {
        let (ledger, _) = kitchen()
        for number in 1...40 { fill(ledger, id: "corn", portions: number) }
        XCTAssertNil(ledger.addStation(name: "West"))
        XCTAssertFalse(ledger.canUndoStock)
        ledger.selectStation(id: "main-counter")
        for _ in 0..<32 { XCTAssertNil(ledger.undoStock()) }
        XCTAssertFalse(ledger.canUndoStock)
        XCTAssertEqual(ledger.pantry.first { $0.id == "corn" }?.portions, 8)
    }

    @MainActor func testHouseRecipeBuildsMeasuredBaseAndRejectsDuplicateFillings() throws {
        let (ledger, _) = kitchen()
        XCTAssertNotNil(ledger.addRecipe(title: "Double ginger", subtitle: "", ingredientIDs: ["ginger", "ginger"]))
        XCTAssertNil(ledger.addRecipe(title: "Bench roll", subtitle: "", ingredientIDs: ["shrimp", "lemon"]))
        let card = try XCTUnwrap(ledger.menuRecipes.first { $0.title == "Bench roll" })
        XCTAssertEqual(card.ingredients.map(\.id), ["rice", "nori", "shrimp", "lemon"])
        XCTAssertNil(ledger.addTicket(recipeID: card.id, quantity: 2, label: ""))
        let batch = ledger.plannedBatch(for: try XCTUnwrap(ledger.openTickets.last)).card
        XCTAssertEqual(batch.pieces, 16)
        XCTAssertEqual(batch.ingredients[2].amount, "70 g")
    }

    @MainActor func testAllStationsBackupRestoresHouseRecipesMenusUndoAndArchivePages() async throws {
        let (source, _) = kitchen()
        for id in ["rice", "nori", "salmon", "avocado"] { fill(source, id: id, portions: 80) }
        for number in 0..<65 {
            XCTAssertNil(source.addTicket(recipeID: "salmon-avocado", quantity: 1, label: "Seat \(number)"))
            serve(source, id: try XCTUnwrap(source.openTickets.last).id)
        }
        let first = await source.serviceHistory()
        XCTAssertNil(source.addStation(name: "East"))
        let east = source.selectedStationID
        source.toggleEquipment("Chilled rail")
        XCTAssertNil(source.addRecipe(title: "East house", subtitle: "", ingredientIDs: ["tofu"]))
        fill(source, id: "tofu", portions: 11)
        fill(source, id: "nori", portions: 19)
        XCTAssertNil(source.undoStock())
        let data = try await source.exportBackup()
        let (destination, defaults) = kitchen()
        try await destination.importBackup(data)
        let restored = NoriLedger(defaults: defaults)
        XCTAssertEqual(restored.selectedStationID, east)
        XCTAssertTrue(restored.activeStation.equipment.contains("Chilled rail"))
        XCTAssertTrue(restored.menuRecipes.contains { $0.title == "East house" })
        XCTAssertTrue(restored.canUndoStock)
        XCTAssertNil(restored.redoStock())
        XCTAssertEqual(restored.pantry.first { $0.id == "nori" }?.portions, 19)
        restored.selectStation(id: "main-counter")
        XCTAssertEqual(restored.servedCount, 65)
        let recovered = await restored.serviceHistory()
        XCTAssertEqual(recovered, first)
    }

    @MainActor func testResetReplacesKitchenPreservesUnrelatedDefaults() async throws {
        let (ledger, defaults) = kitchen()
        defaults.set("outside", forKey: "unrelated.preference")
        defaults.set(Data([1]), forKey: "nori.counter.archive.orphan.0")
        defaults.set(Data([2]), forKey: "nori.counter.volume.orphan.0")
        XCTAssertNil(ledger.addStation(name: "Night"))
        fill(ledger, id: "miso", portions: 21)
        ledger.resetCounter()
        let restored = NoriLedger(defaults: defaults)
        XCTAssertEqual(restored.stations.count, 1)
        XCTAssertEqual(restored.openTickets.count, 3)
        XCTAssertFalse(restored.canUndoStock)
        XCTAssertNil(defaults.object(forKey: "nori.counter.archive.orphan.0"))
        XCTAssertNil(defaults.object(forKey: "nori.counter.volume.orphan.0"))
        XCTAssertEqual(defaults.string(forKey: "unrelated.preference"), "outside")
    }

    @MainActor func testUnsafeBackupVariantsCannotAlterLiveBook() async throws {
        let (ledger, _) = kitchen()
        fill(ledger, id: "nori", portions: 11)
        let original = try parsed(await ledger.exportBackup())
        let edits: [(inout CounterKitchenBackup) -> Void] = [
            { $0.version += 1 }, { $0.format = "another-app" }, { $0.book.selectedStationID = "missing" },
            { let station = $0.book.stations[0]; $0.book.stations.append(station) }, { $0.book.stations[0].menuIDs.insert("missing-roll") },
            { $0.book.stations[0].bins[0].portions = -1 }, { $0.book.stations[0].bins.removeLast() },
            { $0.book.stations[0].sealedPages = Int.max }, { $0.pages["unknown-kitchen"] = [] },
            { $0.book.nextTicketNumber = 101 }, { let ticket = $0.book.stations[0].tickets[0]; $0.book.stations[0].tickets.append(ticket) },
            { $0.book.stations[0].equipment.insert("unknown-equipment") },
            { backup in
                let bins = backup.book.stations[0].bins
                backup.book.stations[0].stockHistory?.undo[0] = CounterStockCommand(before: bins[0], after: bins[1])
            }
        ]
        for edit in edits {
            var corrupt = original
            edit(&corrupt)
            do { try await ledger.importBackup(JSONEncoder().encode(corrupt)); XCTFail("Invalid backup accepted") } catch { }
            XCTAssertEqual(ledger.openTickets, original.book.stations[0].tickets)
            XCTAssertEqual(ledger.stations, original.book.stations)
        }
        do { try await ledger.importBackup(Data("broken".utf8)); XCTFail("Invalid JSON accepted") } catch { }
    }

    @MainActor func testMalformedHouseRecipeIsRejectedBeforeReplacingTheDestination() async throws {
        let (source, _) = kitchen()
        XCTAssertNil(source.addRecipe(title: "Night roll", subtitle: "", ingredientIDs: ["mushroom"]))
        let data = try await source.exportBackup()
        var raw = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        var manifest = try XCTUnwrap(raw["book"] as? [String: Any])
        var recipes = try XCTUnwrap(manifest["custom"] as? [[String: Any]])
        var ingredients = try XCTUnwrap(recipes[0]["ingredients"] as? [[String: Any]])
        ingredients[0]["amount"] = "450 g"
        recipes[0]["ingredients"] = ingredients
        manifest["custom"] = recipes
        raw["book"] = manifest
        let (destination, _) = kitchen()
        do {
            try await destination.importBackup(JSONSerialization.data(withJSONObject: raw))
            XCTFail("A recipe with a mismatched pantry measure was imported")
        } catch { }
        XCTAssertEqual(destination.catalog.count, 98)
        XCTAssertEqual(destination.revision, 0)
    }

    @MainActor func testExportSurfacesMissingPageInsteadOfProducingIncompleteBackup() async throws {
        let (source, defaults) = kitchen()
        let repository = DefaultsCounterBookRepository(defaults: defaults)
        var manifest = try parsed(await source.exportBackup()).book
        manifest.stations[0].sealedPages = 1
        repository.saveBook(try JSONEncoder().encode(manifest))
        let reopened = NoriLedger(repository: repository)
        do {
            _ = try await reopened.exportBackup()
            XCTFail("A backup was written with a missing archive page")
        } catch CounterBackupIssue.missingPage { }
        XCTAssertEqual(reopened.openTickets, source.openTickets)
    }

    @MainActor func testPublishedRevisionTracksCommittedChangesIncludingSameSizeRestore() async throws {
        let (ledger, _) = kitchen()
        let initial = ledger.revision
        XCTAssertNotNil(ledger.updateBin(id: "unknown", portions: 1, bestBy: Date()))
        XCTAssertEqual(ledger.revision, initial)
        let backup = try await ledger.exportBackup()
        fill(ledger, id: "corn", portions: 19)
        XCTAssertGreaterThan(ledger.revision, initial)
        let changed = ledger.revision
        try await ledger.importBackup(backup)
        XCTAssertGreaterThan(ledger.revision, changed)
        let restored = ledger.revision
        ledger.resetCounter()
        XCTAssertGreaterThan(ledger.revision, restored)
    }

    @MainActor func testDamagedPageCountsRecoverOnlyTheAvailablePages() async throws {
        let (source, defaults) = kitchen()
        let storage = DefaultsCounterBookRepository(defaults: defaults)
        var book = try parsed(await source.exportBackup()).book
        let station = book.selectedStationID
        let stamp = Date()
        let page = (1...64).map {
            CounterTicket(id: String($0), number: $0, label: "Pass", recipeID: "salmon-avocado",
                          quantity: 1, stage: .served, createdAt: stamp, servedAt: stamp)
        }
        storage.saveArchive(try JSONEncoder().encode(page), station: station, page: 0, generation: nil)
        for value in [Int.min, Int.max] {
            book.stations[0].sealedPages = value
            storage.saveBook(try JSONEncoder().encode(book))
            let ledger = NoriLedger(repository: storage)
            XCTAssertEqual(ledger.servedCount, 64)
            let history = await ledger.serviceHistory()
            XCTAssertEqual(history, Array(page.reversed()))
            XCTAssertEqual(ledger.ticket(id: "1"), page.first)
            XCTAssertEqual(ledger.openTickets, source.openTickets)
            XCTAssertEqual(NoriLedger(repository: storage).servedCount, 64)
        }
    }

    @MainActor func testLegacyMixedTicketManifestMigratesOnce() async throws {
        let (ledger, defaults) = kitchen()
        let repository = DefaultsCounterBookRepository(defaults: defaults)
        let original = try parsed(await ledger.exportBackup())
        var book = original.book
        let ticket = book.stations[0].tickets.removeFirst()
        var originalHistory: [CounterTicket] = []
        for number in 0..<70 {
            let past = Date(timeIntervalSinceReferenceDate: Double(number))
            originalHistory.append(CounterTicket(id: "old-\(number)", number: book.nextTicketNumber + number,
                label: "Counter", recipeID: ticket.recipeID, quantity: 1, stage: .served, createdAt: past, servedAt: past))
        }
        book.nextTicketNumber += 70
        book.stations[0].tickets.append(contentsOf: originalHistory.reversed())
        repository.saveBook(try JSONEncoder().encode(book))
        let migrated = NoriLedger(repository: repository)
        let history = await migrated.serviceHistory()
        XCTAssertEqual(history, Array(originalHistory.reversed()))
        XCTAssertEqual(migrated.openTickets.count, 2)
        XCTAssertNotNil(repository.readArchive(station: "main-counter", page: 0, generation: nil))
        XCTAssertEqual(NoriLedger(repository: repository).servedCount, 70)
    }
}
