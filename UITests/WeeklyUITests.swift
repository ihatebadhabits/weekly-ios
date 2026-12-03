import XCTest

final class WeeklyUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = true
        app = XCUIApplication()
        app.launchEnvironment["UITEST"] = "1"
        app.launch()
    }

    func testWalkThroughScreens() {
        shot("01-today")

        tapTab("Неделя")
        shot("02-week")

        tapTab("Расписание")
        shot("03-routines")

        tapTab("Списки")
        shot("04-lists")

        tapTab("Ещё")
        shot("05-more")

        if app.buttons["История"].waitForExistence(timeout: 3) {
            app.buttons["История"].tap()
            _ = app.navigationBars["История"].waitForExistence(timeout: 5)
            Thread.sleep(forTimeInterval: 0.6)
            shot("06-history")
            back()
            Thread.sleep(forTimeInterval: 0.5)
        }

        if app.buttons["Настройки"].waitForExistence(timeout: 3) {
            app.buttons["Настройки"].tap()
            _ = app.navigationBars["Настройки"].waitForExistence(timeout: 5)
            Thread.sleep(forTimeInterval: 0.6)
            shot("07-settings")
            back()
        }
    }

    func testAddAndCompleteTask() {
        // «+» в шапке «Сегодня»
        let plus = app.navigationBars.buttons.element(boundBy: app.navigationBars.buttons.count - 1)
        XCTAssertTrue(plus.waitForExistence(timeout: 5), "Кнопка добавления не найдена")
        plus.tap()

        let field = app.alerts.textFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 3), "Поле ввода не появилось")
        field.typeText("Проверка из CI")
        app.alerts.buttons["Добавить"].tap()

        let task = app.staticTexts["Проверка из CI"]
        XCTAssertTrue(task.waitForExistence(timeout: 3), "Задача не появилась в списке")
        shot("08-task-added")

        task.tap()
        shot("09-task-done")
    }

    // MARK: - Helpers

    private func tapTab(_ name: String) {
        let button = app.tabBars.buttons[name]
        if button.waitForExistence(timeout: 5) {
            button.tap()
        }
        // дать SwiftUI перерисовать содержимое вкладки
        Thread.sleep(forTimeInterval: 1.2)
    }

    private func back() {
        let first = app.navigationBars.buttons.element(boundBy: 0)
        if first.exists { first.tap() }
    }

    private func shot(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
