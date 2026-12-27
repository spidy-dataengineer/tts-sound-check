import XCTest
final class T: XCTestCase {
  func buttons() -> XCUIElementQuery {
    let s = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari"); s.activate()
    XCTAssert(s.webViews.buttons["en"].waitForExistence(timeout: 60)); return s.webViews.buttons
  }
  func testFour() { let web = buttons(); for l in ["en", "zh", "ko", "zh"] { web[l].tap(); sleep(5) } }
  func testAgain() {
    let web = buttons(); for l in ["en", "en"] { web[l].tap(); sleep(6) }
    for k in 0..<12 { web[["en", "zh", "ko"][k % 3]].tap(); usleep(700_000); web[["zh", "ko", "en"][k % 3]].tap(); sleep(5) }
  }
}
