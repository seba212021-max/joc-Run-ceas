import XCTest
@testable import ProbaKit

final class ContorCadreTests: XCTestCase {
    func testSaizeciDeCadre() {
        var c = ContorCadre()
        for i in 0...120 { c.cadru(la: Double(i) / 60) }
        XCTAssertEqual(c.fps, 60, accuracy: 0.5)
        XCTAssertEqual(c.total, 121)
        XCTAssertEqual(c.celMaiLungMs, 16.67, accuracy: 0.1)
    }

    func testCadruPierdut() {
        var c = ContorCadre()
        c.cadru(la: 0); c.cadru(la: 0.016); c.cadru(la: 0.066)
        XCTAssertEqual(c.celMaiLungMs, 50, accuracy: 0.01)
    }
}
