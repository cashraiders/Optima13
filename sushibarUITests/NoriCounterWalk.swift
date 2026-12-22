import XCTest

/// Each test starts a new kitchen without modifying the operator's usual suite.
/// The same suite is reused on relaunch inside a test to verify persistence.
@MainActor
final class NoriCounterWalk: XCTestCase {
    let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
        app.launchEnvironment["NORI_XCTEST_SUITE"] = UUID().uuidString
        app.launch()
        tap(app.buttons["introduction.open"])
        XCTAssertTrue(app.buttons["station.leadTicket"].waitForExistence(timeout: 6))
    }

    private func tap(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        if !element.exists { XCTAssertTrue(element.waitForExistence(timeout: 5), element.description, file: file, line: line) }
        if !element.isHittable {
            let ready = XCTNSPredicateExpectation(predicate: NSPredicate(format: "hittable == true"), object: element)
            _ = XCTWaiter.wait(for: [ready], timeout: 1.5)
        }
        for _ in 0..<4 {
            if element.isHittable { break }
            if element.frame.midY < app.frame.midY { app.swipeDown() } else { app.swipeUp() }
        }
        XCTAssertTrue(element.isHittable, element.description, file: file, line: line)
        element.tap()
    }

    private func tab(_ name: String) {
        tap(app.tabBars.buttons[name].firstMatch)
    }

    private func capture(_ name: String) {
        // Wait for native navigation and symbol transitions to finish.
        RunLoop.current.run(until: Date().addingTimeInterval(0.55))
        let image = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        image.name = name
        image.lifetime = .keepAlways
        add(image)
    }

    private func returnToRoot() {
        tap(app.navigationBars.buttons.firstMatch)
    }

    func testSettingsControlsAndReviewRequest() {
        tab("Settings")
        for identifier in ["settings.stations", "settings.planner", "settings.handbook", "settings.about", "settings.rate"] {
            XCTAssertTrue(app.buttons[identifier].exists, identifier)
        }
        app.swipeUp()
        for identifier in ["settings.privacy", "settings.contact"] {
            let link = app.descendants(matching: .any)[identifier].firstMatch
            XCTAssertTrue(link.isHittable, app.debugDescription)
        }
        tap(app.buttons["settings.rate"])
        let rate = app.buttons["settings.rate"]
        XCTAssertTrue(rate.label.contains("Review requested") || app.alerts.firstMatch.exists, app.debugDescription)
    }

    func testScrollRecipeBookAndFindIngredient() {
        tab("Menu")
        tap(app.buttons["Recipe book"])
        XCTAssertTrue(app.staticTexts["98 RECIPES"].waitForExistence(timeout: 3))
        let options = XCTMeasureOptions()
        options.iterationCount = 3
        measure(metrics: [XCTMemoryMetric(application: app)], options: options) {
            app.swipeUp()
            app.swipeDown()
        }
        let search = app.textFields.firstMatch
        tap(search)
        search.typeText("mushroom\n")
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'mushroom'")).firstMatch.exists)
        tap(app.buttons["Clear search"])
        XCTAssertTrue(app.staticTexts["98 RECIPES"].exists)
    }

    func testPrepareAndServeOrder() {
        capture("01-Service-board")
        tap(app.buttons["station.leadTicket"])
        tap(app.buttons["ticket.advance"])
        XCTAssertFalse(app.buttons["ticket.advance"].isEnabled)
        tap(app.buttons["prep.action"])
        capture("02-Slice")
        tap(app.buttons["prep.replay"])
        XCTAssertFalse(app.buttons["ticket.advance"].isEnabled)
        tap(app.buttons["prep.action"])
        tap(app.buttons["prep.action"])
        XCTAssertTrue(app.buttons["ticket.advance"].isEnabled)
        tap(app.buttons["ticket.advance"])
        tap(app.buttons["prep.action"])
        tap(app.buttons["ticket.advance"])
        for _ in 0..<4 { tap(app.buttons["prep.action"]) }
        capture("03-Plate")
        for _ in 0..<4 { tap(app.buttons["prep.action"]) }
        tap(app.buttons["ticket.advance"])
        tap(app.buttons["Back to station"])
        tap(app.buttons["station.metric.Served"])
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label CONTAINS 'Salmon Avocado'")).firstMatch.exists)
        returnToRoot()
        tap(app.buttons["station.report"])
        XCTAssertTrue(app.staticTexts["Tickets served".uppercased()].waitForExistence(timeout: 4))
        tap(app.buttons["Rolls"])
        capture("04-Report")
    }

    func testWriteOrderEditStockAndRelaunch() {
        tap(app.buttons["station.newTicket"])
        let label = app.textFields["ticket.destination"]
        tap(label)
        label.typeText("Dock 08\n")
        tap(app.buttons["ticket.create"])
        tab("Pantry")
        capture("05-Pantry")
        tap(app.buttons["pantry.bin.salmon"])
        tap(app.buttons["Increment"])
        tap(app.buttons["pantry.save"])
        let salmon = app.buttons["pantry.bin.salmon"]
        XCTAssertTrue(salmon.label.contains("13 portions"))
        tap(app.buttons["pantry.undo"])
        XCTAssertTrue(salmon.label.contains("12 portions"))
        tap(app.buttons["pantry.redo"])
        XCTAssertTrue(salmon.label.contains("13 portions"))
        tab("Menu")
        capture("06-Menu")
        tap(app.buttons["recipe.salmon-avocado"])
        XCTAssertTrue(app.switches["recipe.menu"].exists)
        app.terminate()
        app.launch()
        tap(app.buttons["station.archive"])
        XCTAssertFalse(app.buttons["introduction.open"].exists)
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Dock 08'")).firstMatch.exists)
    }

    func testSettingsPlannerAndReset() {
        tab("Settings")
        tap(app.buttons["settings.planner"])
        XCTAssertTrue(app.staticTexts["ON-DEVICE ESTIMATE"].exists)
        capture("07-Batch-planner")
        XCTAssertTrue(app.buttons["planner.check"].exists)
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'sushi.betterecohabits.app'")).firstMatch.exists)
        returnToRoot()
        tap(app.buttons["settings.about"])
        XCTAssertTrue(app.staticTexts["Your shift stays on this device"].exists)
        returnToRoot()
        tap(app.buttons["settings.backups"])
        tap(app.buttons["backup.reset"])
        tap(app.alerts.buttons["Cancel"])
        tap(app.buttons["backup.reset"])
        tap(app.alerts.buttons["Reset kitchen"])
        tap(app.buttons["introduction.open"])
        XCTAssertTrue(app.buttons["station.leadTicket"].exists)
    }

    func testPocketEditionAndPlannerInputs() {
        tab("Settings")
        tap(app.buttons["settings.handbook"])
        tap(app.buttons["Source"])
        XCTAssertFalse(app.textFields.firstMatch.exists)
        let site = app.descendants(matching: .any)["handbook.site"].firstMatch
        XCTAssertTrue(site.waitForExistence(timeout: 4))
        XCTAssertTrue(site.label.contains("sushi.betterecohabits.app"))
        tap(app.buttons["handbook.offline"])
        XCTAssertTrue(app.staticTexts["POCKET EDITION"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["12 TECHNIQUES"].waitForExistence(timeout: 4))
        tap(app.buttons["Board"])
        let cucumber = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Square cucumber batons'")).firstMatch
        tap(cucumber)
        XCTAssertTrue(app.staticTexts["Give the filling a straight edge that runs the length of the roll."].exists)
        tap(cucumber)
        tap(app.buttons["Pass"])
        XCTAssertFalse(cucumber.exists)
        returnToRoot()
        tap(app.buttons["settings.planner"])
        XCTAssertTrue(app.buttons["Enable online batch checks"].exists)
        XCTAssertFalse(app.buttons["planner.check"].exists)
        tap(app.buttons["Temaki"])
        tap(app.buttons.matching(identifier: "Increment").firstMatch)
        let output = app.descendants(matching: .any)
        let yield = output.matching(NSPredicate(format: "label CONTAINS '13 pieces'")).firstMatch
        XCTAssertTrue(yield.waitForExistence(timeout: 3), app.debugDescription)
        XCTAssertTrue(output.matching(NSPredicate(format: "label CONTAINS '715 g'")).firstMatch.exists)
    }

    func testChooseAnotherRecipeForLargerTicket() {
        tap(app.buttons["station.newTicket"])
        tap(app.buttons["Choose recipe, Salmon Avocado"])
        let search = app.textFields["Find a menu recipe"]
        tap(search)
        search.typeText("zzz\n")
        XCTAssertTrue(app.staticTexts["No matching rolls"].waitForExistence(timeout: 3))
        tap(app.buttons["Clear search"])
        tap(app.buttons["Cucumber Sesame"])
        XCTAssertTrue(app.buttons["Choose recipe, Cucumber Sesame"].waitForExistence(timeout: 4))
        tap(app.buttons["Increment"])
        XCTAssertTrue(app.staticTexts["12 pieces on the pass"].exists)
        tap(app.buttons["ticket.create"])
        tap(app.buttons["station.archive"])
        let ticket = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Cucumber Sesame' AND label CONTAINS '2 rolls'")).firstMatch
        XCTAssertTrue(ticket.waitForExistence(timeout: 4), app.debugDescription)
    }

    func testCustomMenuAndSeparateStation() {
        tab("Settings")
        tap(app.buttons["settings.stations"])
        tap(app.buttons["station.add"])
        let location = app.textFields.firstMatch
        tap(location)
        location.typeText("Pier 2\n")
        tap(app.buttons["station.save"])
        tab("Menu")
        tap(app.buttons["menu.create"])
        let name = app.textFields["Name your roll"]
        tap(name)
        name.typeText("Pier green\n")
        let avocado = app.buttons["Avocado"].firstMatch
        tap(avocado)
        let selected = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == 'Selected'"), object: avocado)
        wait(for: [selected], timeout: 4)
        tap(app.buttons["recipe.save"])
        tap(app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Pier green'")).firstMatch)
        XCTAssertTrue(app.switches["recipe.menu"].exists)
        tab("Station")
        XCTAssertTrue(app.staticTexts["A clear rail"].exists)
        tap(app.buttons["station.newTicket"])
        tap(app.buttons["ticket.create"])
        tap(app.buttons["station.leadTicket"])
        tap(app.buttons["ticket.advance"])
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label CONTAINS 'Check pantry stock'")).firstMatch.exists)
    }
}
