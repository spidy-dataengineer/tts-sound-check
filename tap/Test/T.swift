import XCTest
final class T: XCTestCase {
  func testTap() {
    let s = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari"); s.activate()
    let v = (try? String(contentsOfFile: "/tmp/variant", encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines)) ?? "new"
    let web = s.webViews.buttons
    func open(_ q: String) { s.open(URL(string: "http://127.0.0.1:8000/\(v).html?\(q)")!); XCTAssert(web["en"].waitForExistence(timeout: 60)); sleep(3) }
    for q in ["quiet", "speak", "touch"] { open(q); for l in ["en", "zh", "ko", "zh"] { web[l].tap(); sleep(5) } }
    open("again"); web["en"].tap(); sleep(6); web["en"].tap(); sleep(6)
    for k in 0..<12 { web[["en", "zh", "ko"][k % 3]].tap(); usleep(700_000); web[["zh", "ko", "en"][k % 3]].tap(); sleep(5) }
  }
}
