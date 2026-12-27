import XCTest
final class T: XCTestCase {
  func shot(_ n: String) { let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot()); a.name = n; a.lifetime = .keepAlways; add(a) }
  func testTap() {
    let s = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari"); s.activate()
    XCTAssert(s.webViews.buttons["en"].waitForExistence(timeout: 60))
    let web = s.webViews.buttons
    for l in ["en", "zh", "ko", "zh", "en"] { web[l].tap(); sleep(6) }
    for (a, c) in [("en", "zh"), ("en", "en"), ("ko", "en")] { web[a].tap(); usleep(900_000); web[c].tap(); sleep(7) } // a second tap while it reads
    shot("end")
  }
}
