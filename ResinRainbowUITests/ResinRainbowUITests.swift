import XCTest
final class ResinRainbowUITests:XCTestCase {
    func testStudioFlow() throws {
        let app=XCUIApplication();app.launch()
        if app.buttons["introContinue"].waitForExistence(timeout:8){app.buttons["introContinue"].tap();app.buttons["introContinue"].tap()}
        XCTAssertTrue(app.buttons["newPalette"].waitForExistence(timeout:5));app.buttons["newPalette"].tap()
        app.buttons["savePalette"].tap();XCTAssertTrue(app.staticTexts.containing(NSPredicate(format:"label CONTAINS %@", "1–50")).firstMatch.exists)
        let name=app.textFields["paletteName"];name.tap();name.typeText("Test Prism");app.buttons["savePalette"].tap()
        let palette=app.buttons["palette_Test Prism"];if !palette.isHittable{app.swipeUp()};XCTAssertTrue(palette.waitForExistence(timeout:5));palette.tap()
        let addButton=app.buttons["addSwatch"];if !addButton.isHittable{app.swipeUp()};addButton.tap()
        let sw=app.textFields["swatchName"];sw.tap();sw.typeText("Coral");app.buttons["saveSwatch"].tap()
        XCTAssertTrue(app.buttons["swatch_Coral"].waitForExistence(timeout:5))
        app.terminate();app.launch();XCTAssertTrue(app.buttons["newPalette"].waitForExistence(timeout:5))
        if !app.buttons["blendLink"].isHittable{app.swipeDown()};app.buttons["blendLink"].tap()
        XCTAssertTrue(app.staticTexts["Blend lab"].waitForExistence(timeout:4));XCTAssertTrue(app.otherElements["blendResult"].exists || app.staticTexts["#808080"].exists || app.descendants(matching:.any)["blendResult"].exists)
        let shot=XCTAttachment(screenshot:app.screenshot());shot.name="Blend lab";shot.lifetime = .keepAlways;add(shot)
    }

    func testContrastVisual() throws {
        let app=XCUIApplication();app.launch()
        if app.buttons["introContinue"].waitForExistence(timeout:3){app.buttons["introContinue"].tap();app.buttons["introContinue"].tap()}
        let link=app.buttons["contrastLink"];XCTAssertTrue(link.waitForExistence(timeout:5));if !link.isHittable {app.swipeUp()};link.tap()
        let ratio=app.staticTexts["contrastRatio"];XCTAssertTrue(ratio.waitForExistence(timeout:5));XCTAssertEqual(ratio.label,"21.00 : 1")
        let fg=app.textFields["Foreground HEX"];fg.tap()
        if let current=fg.value as? String {fg.typeText(String(repeating:XCUIKeyboardKey.delete.rawValue,count:current.count))}
        fg.typeText("#777777");app.buttons["Done typing"].tap()
        XCTAssertEqual(ratio.label,"4.48 : 1")
        app.swipeUp()
        let shot=XCTAttachment(screenshot:app.screenshot());shot.name="Corrected contrast status";shot.lifetime = .keepAlways;add(shot)
    }
}
