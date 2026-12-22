import XCTest

@MainActor
final class BoardInteractions: XCTestCase {
    let app = XCUIApplication()

    func testRealTouchesThroughThePass() throws {
        continueAfterFailure = false
        app.launchEnvironment["NORI_XCTEST_SUITE"] = UUID().uuidString
        app.launch()
        let opening = app.buttons["introduction.open"]
        XCTAssertTrue(opening.waitForExistence(timeout: 12))
        opening.tap()
        let hero = app.buttons["station.leadTicket"]
        XCTAssertTrue(hero.waitForExistence(timeout: 5))
        hero.tap()
        let advance = app.buttons["ticket.advance"]
        advance.tap()
        let board = app.descendants(matching: .any)["prep.surface"].firstMatch
        XCTAssertTrue(board.waitForExistence(timeout: 4))
        func exposeBoard() {
            if board.frame.minY < 56 { app.swipeDown() }
            if board.frame.midY > app.frame.height - 65 { app.swipeUp() }
        }
        func point(_ x: CGFloat, _ y: CGFloat) -> XCUICoordinate {
            board.coordinate(withNormalizedOffset: .init(dx: x, dy: y))
        }
        exposeBoard()
        XCTAssertFalse(advance.isEnabled)
        point(0.24, 0.51).press(forDuration: 0.08, thenDragTo: point(0.81, 0.51))
        XCTAssertEqual(board.value as? String, "2 of 2 complete")
        advance.tap()
        exposeBoard()
        XCTAssertEqual(board.value as? String, "0 of 1 complete")
        point(0.15, 0.50).press(forDuration: 0.08, thenDragTo: point(0.91, 0.50))
        XCTAssertEqual(board.value as? String, "1 of 1 complete")
        advance.tap()
        exposeBoard()
        for row in [0.31, 0.69] {
            for column in [0.24, 0.41, 0.59, 0.76] {
                point(column, row).tap()
            }
        }
        XCTAssertEqual(board.value as? String, "8 of 8 complete")
        app.buttons["prep.replay"].tap()
        XCTAssertEqual(board.value as? String, "0 of 8 complete")
        for _ in 0..<8 { app.buttons["prep.action"].tap() }
        advance.tap()
        XCTAssertTrue(app.buttons["Back to station"].exists)
        app.buttons["Back to station"].tap()
        app.tabBars.buttons["Settings"].firstMatch.tap()
        app.buttons["settings.report"].tap()
        let chart = app.descendants(matching: .any)["report.chart"].firstMatch
        XCTAssertTrue(chart.waitForExistence(timeout: 3))
        XCTAssertTrue((chart.value as? String ?? "").contains("1 ticket"))
        XCTAssertTrue(chart.isHittable)
        chart.coordinate(withNormalizedOffset: .init(dx: 0.36, dy: 0.5)).tap()
        XCTAssertTrue(app.staticTexts["0 tickets"].waitForExistence(timeout: 4), app.debugDescription)
        XCTAssertTrue((chart.value as? String ?? "").contains("0 tickets"), chart.debugDescription)
    }
}
