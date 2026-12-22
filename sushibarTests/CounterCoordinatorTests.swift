import XCTest
import SwiftUI
@testable import sushibar

/// Exercise the same graph as a launch, using process-isolated preferences.
@MainActor
final class CounterCoordinatorTests: XCTestCase {
    private func kitchen() throws -> CounterKitchenContainer {
        let suite = "NoriCoordinator." + UUID().uuidString
        let preferences = try XCTUnwrap(UserDefaults(suiteName: suite))
        addTeardownBlock { UserDefaults(suiteName: suite)?.removePersistentDomain(forName: suite) }
        return CounterKitchenContainer(defaults: preferences)
    }

    func testServiceRoutesSurviveTabSwitchButNotWorkspaceReplacement() throws {
        let router = try kitchen().coordinator
        router.openArchive(served: true)
        router.openTicket("sealed")
        router.switchDesk(.menu)
        XCTAssertEqual(router.stationPath, [.archive(served: true), .ticket("sealed")])
        XCTAssertEqual(router.tab, .menu)
        let previous = router.workspaceID
        router.reloadWorkspace()
        XCTAssertTrue(router.stationPath.isEmpty)
        XCTAssertNotEqual(previous, router.workspaceID)
        XCTAssertEqual(router.tab, .station)
        router.composeTicket()
        router.configureStation()
        XCTAssertEqual(router.stationPath, [.composer, .stations])
    }

    func testTourAndServiceDataPersistInTheSameDomain() throws {
        let first = try kitchen()
        XCTAssertFalse(first.toured)
        first.finishIntroduction()
        XCTAssertNil(first.ledger.addStation(name: "Bay counter"))
        let second = CounterKitchenContainer(defaults: first.defaults)
        XCTAssertTrue(second.toured)
        XCTAssertEqual(second.ledger.activeStation.name, "Bay counter")
        XCTAssertTrue(second.ledger.pantry.allSatisfy { $0.portions == 0 })
    }

    func testResetRestoresTourAndClearsPrepBetweenSheets() throws {
        let root = try kitchen()
        root.finishIntroduction()
        root.coordinator.switchDesk(.settings)
        root.defaults.set(Data([1, 2]), forKey: MakiBenchNotebook.key)
        root.defaults.set("kept", forKey: "outside.kitchen")
        XCTAssertNil(root.ledger.addStation(name: "West"))
        root.resetWorkspace()
        XCTAssertFalse(root.toured)
        XCTAssertNil(root.defaults.data(forKey: MakiBenchNotebook.key))
        XCTAssertEqual(root.defaults.string(forKey: "outside.kitchen"), "kept")
        XCTAssertEqual(root.ledger.stations.count, 1)
        XCTAssertEqual(root.ledger.openTickets.count, 3)
        XCTAssertEqual(root.coordinator.tab, .station)
    }

    func testRejectedImportPreservesRoutesAndWorkInProgress() async throws {
        let root = try kitchen()
        let currentID = try XCTUnwrap(root.ledger.openTickets.first?.id)
        root.coordinator.openTicket(currentID)
        root.defaults.set(Data([1]), forKey: MakiBenchNotebook.key)
        let original = root.coordinator.workspaceID
        do {
            try await root.restoreWorkspace(from: Data("{}".utf8))
            XCTFail("An incomplete backup was accepted")
        } catch { XCTAssertTrue(error is CounterBackupIssue) }
        XCTAssertEqual(root.defaults.data(forKey: MakiBenchNotebook.key), Data([1]))
        XCTAssertEqual(root.coordinator.workspaceID, original)
        XCTAssertEqual(root.coordinator.stationPath, [.ticket(currentID)])
    }

    func testFileRoundTripAndRestorationResetNavigation() async throws {
        let root = try kitchen()
        root.finishIntroduction()
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json")
        defer { try? FileManager.default.removeItem(at: url) }
        let backup = try await root.ledger.exportBackup()
        try backup.write(to: url, options: .atomic)
        let restored = try CounterBackupDocument.load(url)
        XCTAssertEqual(restored, backup)
        XCTAssertNil(root.ledger.addStation(name: "East"))
        root.coordinator.switchDesk(.settings)
        try await root.restoreWorkspace(from: restored)
        XCTAssertEqual(root.ledger.activeStation.name, "Main Counter")
        XCTAssertEqual(root.coordinator.tab, .station)
        XCTAssertTrue(root.toured)
    }

    func testCompositionHasNoRetainedNavigationCycle() throws {
        weak var coordinator: CounterCoordinator?
        weak var ledger: NoriLedger?
        weak var shelf: NoriHandbookShelfModel?
        do {
            let root = try kitchen()
            coordinator = root.coordinator
            ledger = root.ledger
            shelf = root.handbook
            root.coordinator.openTicket("counter")
            root.handbook.setForeground(true)
            root.handbook.setForeground(false)
        }
        XCTAssertNil(coordinator)
        XCTAssertNil(ledger)
        XCTAssertNil(shelf)
    }
}
