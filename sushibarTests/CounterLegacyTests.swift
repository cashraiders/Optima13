import XCTest
import SwiftUI
import UIKit
@testable import sushibar

@MainActor
final class CounterLegacyTests: XCTestCase {
    private func isolatedPreferences() -> UserDefaults {
        let suite = "nori.tests.bench." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        addTeardownBlock { defaults.removePersistentDomain(forName: suite) }
        return defaults
    }

    private func samplePlan(_ stage: CounterStage, rolls: Int = 1, defaults: UserDefaults) throws -> MakiBenchPlan {
        let ledger = NoriLedger(defaults: defaults)
        var ticket = try XCTUnwrap(ledger.openTickets.first)
        if rolls > 1 {
            XCTAssertNil(ledger.addTicket(recipeID: ticket.recipeID, quantity: rolls, label: "Pass"))
            ticket = try XCTUnwrap(ledger.openTickets.last)
        }
        ticket.stage = stage
        return try XCTUnwrap(MakiBenchPlan.prepare(ticket: ticket, batch: ledger.plannedBatch(for: ticket).card))
    }

    func testOpeningTicketMapsToFillingsAndInventoryRemainsOwnedByLedger() throws {
        let defaults = isolatedPreferences()
        let ledger = NoriLedger(defaults: defaults)
        let opening = try XCTUnwrap(ledger.openTickets.first)
        let portionCount = ledger.pantry.first { $0.id == "salmon" }?.portions
        XCTAssertNil(MakiBenchPlan.prepare(ticket: opening, batch: ledger.plannedBatch(for: opening).card))
        XCTAssertNil(ledger.advance(ticketID: opening.id))
        let slicing = try XCTUnwrap(ledger.ticket(id: opening.id))
        let plan = try XCTUnwrap(MakiBenchPlan.prepare(ticket: slicing, batch: ledger.plannedBatch(for: slicing).card))
        XCTAssertEqual(plan.targets, ["Cooked salmon", "Avocado"])
        let session = MakiBenchSession(plan: plan, defaults: defaults)
        session.performNext()
        session.performNext()
        XCTAssertTrue(session.isReady)
        session.replay()
        XCTAssertFalse(session.isReady)
        XCTAssertEqual(ledger.pantry.first { $0.id == "salmon" }?.portions, (portionCount ?? 0) - 1)
        XCTAssertEqual(ledger.ticket(id: opening.id)?.stage, .slicing)
    }

    func testSessionUsesEachTargetOnceAndRecoversOutOfOrderWork() throws {
        let defaults = isolatedPreferences()
        let plan = try samplePlan(.slicing, defaults: defaults)
        let bench = MakiBenchSession(plan: plan, defaults: defaults)
        bench.complete(-1)
        bench.complete(500)
        XCTAssertTrue(bench.finished.isEmpty)
        bench.complete(1)
        bench.complete(1)
        let restored = MakiBenchSession(plan: plan, defaults: defaults)
        XCTAssertEqual(restored.finished, [1])
        XCTAssertEqual(restored.nextTarget, 0)
        restored.performNext()
        XCTAssertTrue(restored.isReady)
        let nextPlan = try samplePlan(.rolling, defaults: defaults)
        XCTAssertTrue(MakiBenchSession(plan: nextPlan, defaults: defaults).finished.isEmpty)
        restored.replay()
        XCTAssertTrue(MakiBenchSession(plan: plan, defaults: defaults).finished.isEmpty)
    }

    func testServingDropsOnlyTheFinishedTicketMark() throws {
        let defaults = isolatedPreferences()
        let plan = try samplePlan(.plating, defaults: defaults)
        let other = MakiBenchPlan(ticketID: "Second ticket", phase: .rolling, targets: ["Seal"], groupsWholeRolls: false)
        let notebook = MakiBenchNotebook(defaults: defaults)
        notebook.record([0, 3], for: plan)
        notebook.record([0], for: other)
        notebook.erase(ticketID: plan.ticketID)
        XCTAssertTrue(notebook.recover(plan).isEmpty)
        XCTAssertEqual(notebook.recover(other), [0])
        notebook.erase(ticketID: other.ticketID)
        XCTAssertNil(defaults.object(forKey: MakiBenchNotebook.key))
    }

    func testBatchPlatingGroupsPiecesPerRoll() throws {
        let defaults = isolatedPreferences()
        let individual = try samplePlan(.plating, defaults: defaults)
        XCTAssertEqual(individual.targets.count, 8)
        XCTAssertFalse(individual.groupsWholeRolls)
        let large = try samplePlan(.plating, rolls: 24, defaults: defaults)
        XCTAssertEqual(large.targets.count, 24)
        XCTAssertEqual(large.targets.last, "Roll set 24")
        XCTAssertTrue(large.groupsWholeRolls)
    }

    func testUIKitRendererRebindsAndReleasesItsSubscription() throws {
        let defaults = isolatedPreferences()
        let session = MakiBenchSession(plan: try samplePlan(.slicing, defaults: defaults), defaults: defaults)
        let next = MakiBenchSession(plan: try samplePlan(.rolling, defaults: defaults), defaults: defaults)
        weak var retainedController: MakiBenchCanvasController?
        let board: MakiBenchCanvas = autoreleasepool {
            let controller = MakiBenchCanvasController(session: session)
            retainedController = controller
            controller.loadViewIfNeeded()
            let canvas = controller.canvas
            XCTAssertTrue(canvas.accessibilityActivate())
            XCTAssertEqual(canvas.finished, [0])
            controller.bind(next)
            XCTAssertEqual(canvas.plan?.phase, .rolling)
            session.performNext()
            XCTAssertTrue(canvas.finished.isEmpty)
            XCTAssertTrue(canvas.accessibilityActivate())
            XCTAssertTrue(next.isReady)
            XCTAssertFalse(canvas.accessibilityActivate())
            controller.detach()
            return canvas
        }
        XCTAssertNil(retainedController)
        XCTAssertNil(board.touchDelegate)
        next.replay()
        XCTAssertEqual(board.finished, [0])
    }

    func testCoreGraphicsVisualChangesWhenPieceIsPlated() throws {
        let defaults = isolatedPreferences()
        let plan = try samplePlan(.plating, defaults: defaults)
        let canvas = MakiBenchCanvas(frame: CGRect(x: 0, y: 0, width: 320, height: 146))
        let renderer = UIGraphicsImageRenderer(bounds: canvas.bounds)
        canvas.display(plan: plan, finished: [])
        let empty = renderer.image { _ in canvas.draw(canvas.bounds) }
        canvas.display(plan: plan, finished: [0])
        let first = renderer.image { _ in canvas.draw(canvas.bounds) }
        XCTAssertNotEqual(empty.pngData(), first.pngData())
    }

    func testReportUsesLocalCalendarDaysAndRejectsFutureAndOldServings() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "America/Los_Angeles"))
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2025, month: 3, day: 11, hour: 12)))
        let start = try XCTUnwrap(calendar.date(from: DateComponents(year: 2025, month: 3, day: 5)))
        let stamps = [
            PassServiceStamp(opened: start.addingTimeInterval(-240), served: start, rolls: 2),
            PassServiceStamp(opened: now.addingTimeInterval(-600), served: now, rolls: 3),
            PassServiceStamp(opened: now.addingTimeInterval(30), served: now, rolls: 1),
            PassServiceStamp(opened: now, served: now.addingTimeInterval(1), rolls: 99),
            PassServiceStamp(opened: start.addingTimeInterval(-100), served: start.addingTimeInterval(-1), rolls: 99)
        ]
        let report = PassReportEngine.summarize(stamps, through: now, calendar: calendar)
        XCTAssertEqual(report.days.count, 7)
        XCTAssertEqual(report.days.first?.start, start)
        XCTAssertEqual(report.totalTickets, 3)
        XCTAssertEqual(report.totalRolls, 6)
        let last = try XCTUnwrap(report.days.last)
        XCTAssertEqual(PassMeasure.tickets.gauge.amount(in: last), 2)
        XCTAssertEqual(PassMeasure.rolls.gauge.amount(in: last), 4)
        XCTAssertEqual(PassMeasure.turnaround.gauge.amount(in: last), 10)
        XCTAssertEqual(last.timedTickets, 1)
        XCTAssertTrue(zip(report.days.dropFirst(), report.days).contains { $0.start.timeIntervalSince($1.start) == 23 * 3600 })
    }

    func testReportForEmptyStationAndAccessibleSelectionBoundaries() throws {
        let report = PassReportEngine.summarize([], through: Date(), calendar: .current)
        XCTAssertEqual(report.totalTickets, 0)
        XCTAssertEqual(report.days.count, 7)
        var picked: [Int] = []
        let controller = PassChartController()
        controller.loadViewIfNeeded()
        controller.onSelection = { picked.append($0) }
        controller.chart.display(report, measure: .rolls, selected: 0)
        controller.chart.accessibilityDecrement()
        controller.chart.accessibilityIncrement()
        XCTAssertEqual(picked, [1])
        controller.chart.display(report, measure: .turnaround, selected: 6)
        controller.chart.accessibilityIncrement()
        XCTAssertEqual(picked, [1])
        controller.detach()
        controller.chart.accessibilityDecrement()
        XCTAssertEqual(picked, [1])
        XCTAssertNil(controller.chart.selectionDelegate)
    }
}
