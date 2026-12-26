import XCTest

final class StudioFlowTests: XCTestCase {
    @MainActor private func capture(_ name: String) {
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    @MainActor private func skipIntro(_ app: XCUIApplication) {
        let skip = app.buttons["Skip"]
        XCTAssertTrue(skip.waitForExistence(timeout: 10))
        skip.tap()
        let guest = app.buttons["Continue as guest"]
        XCTAssertTrue(guest.waitForExistence(timeout: 6))
        guest.tap()
    }

    @MainActor func testAppearance() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-spectrumUITesting"]
        app.launch()
        skipIntro(app)
        func tap(_ element: XCUIElement) {
            XCTAssertTrue(element.waitForExistence(timeout: 8), element.description)
            element.tap()
        }
        tap(app.tabBars.buttons["Profile"])
        let choices = app.segmentedControls.firstMatch.buttons
        tap(choices["Dark"])
        XCTAssertTrue(choices["Dark"].isSelected)
        capture("ProfileDark")
        tap(app.buttons["Settings"])
        tap(app.buttons["settings.theme"])
        tap(app.buttons["Light"])
        capture("SettingsLight")
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(choices["Light"].isSelected)
        capture("ProfileLight")
        tap(choices["System"])
        XCTAssertTrue(choices["System"].isSelected)
        capture("ProfileSystem")
    }

    @MainActor func testAccountFlow() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-spectrumUITesting", "-appearanceMode", "light"]
        app.launch()
        func tap(_ element: XCUIElement) {
            XCTAssertTrue(element.waitForExistence(timeout: 8), element.description)
            element.tap()
        }
        func fill(_ field: XCUIElement, _ value: String) {
            tap(field)
            field.typeText(value)
        }
        let address = "studio-\(UUID().uuidString.prefix(8))@example.com"
        let password = UUID().uuidString.lowercased().replacingOccurrences(of: "-", with: "").prefix(10)
            .description
        let skip = app.buttons["Skip"]
        XCTAssertTrue(skip.waitForExistence(timeout: 15))
        skip.tap()
        XCTAssertTrue(app.buttons["account.switch"].waitForExistence(timeout: 6))
        capture("Login")
        tap(app.buttons["account.switch"])
        XCTAssertTrue(app.textFields["Name"].waitForExistence(timeout: 5))
        capture("Signup")
        fill(app.textFields["Name"], "Alex")
        fill(app.textFields["Email"], address)
        tap(app.buttons["Show password"])
        fill(app.textFields["Password"], password)
        tap(app.buttons["Hide password"])
        tap(app.buttons["account.submit"])
        tap(app.tabBars.buttons["Profile"])
        XCTAssertTrue(app.staticTexts["Alex"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Replay onboarding"].exists)
        app.swipeUp()
        tap(app.buttons["account.leave"])
        fill(app.textFields["Email"], address)
        tap(app.buttons["Show password"])
        fill(app.textFields["Password"], password)
        tap(app.buttons["Hide password"])
        tap(app.buttons["account.submit"])
        XCTAssertTrue(app.buttons["createPalette"].waitForExistence(timeout: 8))
    }

    @MainActor func testProfileArtwork() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-spectrumUITesting", "-appearanceMode", "light"]
        func openProfile() {
            app.launch()
            skipIntro(app)
            let profile = app.tabBars.buttons["Profile"]
            XCTAssertTrue(profile.waitForExistence(timeout: 6))
            profile.tap()
        }
        func tap(_ id: String) {
            let button = app.buttons[id]
            XCTAssertTrue(button.waitForExistence(timeout: 5))
            button.tap()
        }
        openProfile()
        XCTAssertFalse(app.switches["Show onboarding on launch"].exists)
        tap("profile.background")
        tap("cover.Ocean")
        capture("Background")
        tap("Save")
        tap("profile.avatar")
        tap("avatar.🦊")
        capture("Avatar")
        tap("Save")
        app.terminate()
        openProfile()
        XCTAssertTrue(app.buttons["profile.avatar"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.buttons["profile.avatar"].value as? String, "🦊")
        XCTAssertEqual(app.buttons["profile.background"].value as? String, "Ocean")
        capture("CustomProfile")
        tap("profile.avatar")
        tap("avatar.initials")
        tap("Save")
        tap("profile.background")
        tap("cover.Spectrum")
        tap("Save")
    }

    @MainActor func testOnboardingAfterRelaunch() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-spectrumUITesting", "-hasCompletedOnboarding", "YES", "-appearanceMode", "light"]
        app.launch()
        let skip = app.buttons["Skip"]
        XCTAssertTrue(skip.waitForExistence(timeout: 10))
        capture("Onboarding")
        skip.tap()
        let guest = app.buttons["Continue as guest"]
        XCTAssertTrue(guest.waitForExistence(timeout: 6))
        guest.tap()
        let profile = app.tabBars.buttons["Profile"]
        XCTAssertTrue(profile.waitForExistence(timeout: 6))
        profile.tap()
        let edit = app.buttons["Edit profile"]
        XCTAssertTrue(edit.waitForExistence(timeout: 5))
        capture("Profile")
        XCUIDevice.shared.press(.home)
        app.activate()
        XCTAssertTrue(edit.waitForExistence(timeout: 5))
        app.terminate()
        app.launch()
        XCTAssertTrue(skip.waitForExistence(timeout: 10))
        skip.tap()
        XCTAssertTrue(guest.waitForExistence(timeout: 6))
        guest.tap()
        XCTAssertTrue(app.buttons["createPalette"].waitForExistence(timeout: 6))
    }

    @MainActor func testTools() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-spectrumUITesting", "-appearanceMode", "dark"]
        app.launch()
        skipIntro(app)
        for (name, heading) in [
            ("Contrast", "Contrast"), ("Harmonies", "Harmonies"), ("Gradients", "Gradients"),
            ("From photo", "Photo palette"),
        ] {
            let button = app.buttons[name]
            XCTAssertTrue(button.waitForExistence(timeout: 8))
            button.tap()
            XCTAssertTrue(app.navigationBars[heading].waitForExistence(timeout: 5))
            capture(heading)
            if name == "From photo" {
                app.buttons["Try this landscape"].tap()
                XCTAssertTrue(app.buttons["Customize and save"].waitForExistence(timeout: 6))
                capture("Extraction")
            }
            app.navigationBars.buttons.firstMatch.tap()
        }
    }

    @MainActor func testCreateInspectAndExport() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-spectrumUITesting"]
        app.launch()
        skipIntro(app)
        func tap(_ element: XCUIElement) {
            XCTAssertTrue(element.waitForExistence(timeout: 10), element.description)
            element.tap()
        }
        tap(app.buttons["createPalette"])
        tap(app.buttons["Add"])
        XCTAssertTrue(app.sliders.firstMatch.waitForExistence(timeout: 5))
        capture("Mixer")
        app.sliders.firstMatch.adjust(toNormalizedSliderPosition: 0.1)
        tap(app.buttons["Use color"])
        let field = app.textFields["Palette name"]
        tap(field)
        field.typeText("Coral")
        tap(app.buttons["Save"])
        tap(app.tabBars.buttons["Library"])
        tap(app.buttons["palette.Coral"])
        capture("Detail")
        tap(app.buttons["Export"])
        XCTAssertTrue(app.buttons["Save .css file"].waitForExistence(timeout: 5))
        capture("Export")
        tap(app.buttons["formatPicker"])
        tap(app.buttons["PNG"])
        let save = app.buttons["Save .png file"]
        XCTAssertTrue(save.waitForExistence(timeout: 6))
        capture("PNG")
        tap(save)
        XCTAssertTrue(app.buttons["Cancel"].firstMatch.waitForExistence(timeout: 8))
        app.buttons["Cancel"].firstMatch.tap()
    }
}
