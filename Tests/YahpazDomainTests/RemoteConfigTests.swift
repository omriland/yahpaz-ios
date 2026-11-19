import XCTest
@testable import YahpazDomain

final class RemoteConfigTests: XCTestCase {
    private func decode(_ json: String) throws -> [RemoteConfigRow] {
        try JSONDecoder().decode([RemoteConfigRow].self, from: Data(json.utf8))
    }

    func testDecodesSupabaseRowsOfEachKind() throws {
        let rows = try decode("""
        [
          {"kind": "text", "key": "האירועים שלי", "value": "האירועים"},
          {"kind": "color", "key": "field.accent", "value": "#204A80"},
          {"kind": "flag", "key": "tab.map", "value": false}
        ]
        """)
        let config = RemoteConfigSnapshot(rows: rows)
        XCTAssertEqual(config.text("האירועים שלי"), "האירועים")
        XCTAssertEqual(config.color("field.accent", default: 0x1D4E89), 0x204A80)
        XCTAssertFalse(config.isOn("tab.map"))
    }

    func testMissingKeysFallBackToBuiltIns() {
        let config = RemoteConfigSnapshot.empty
        XCTAssertEqual(config.text("שמירה"), "שמירה")
        XCTAssertEqual(config.color("field.accent", default: 0x1D4E89), 0x1D4E89)
        XCTAssertTrue(config.isOn("feature.plateScan"))
    }

    func testWrongTypesAndBadColorsAreDropped() throws {
        let rows = try decode("""
        [
          {"kind": "color", "key": "field.accent", "value": "blue"},
          {"kind": "color", "key": "field.page", "value": "#FFF"},
          {"kind": "flag", "key": "tab.map", "value": "false"},
          {"kind": "text", "key": "שמירה", "value": ""},
          {"kind": "text", "key": "מחיקה", "value": 3},
          {"kind": "banner", "key": "x", "value": "y"}
        ]
        """)
        let config = RemoteConfigSnapshot(rows: rows)
        XCTAssertEqual(config, RemoteConfigSnapshot.empty)
    }

    func testParseHexColor() {
        XCTAssertEqual(parseHexColor("#1D4E89"), 0x1D4E89)
        XCTAssertEqual(parseHexColor(" 1d4e89 "), 0x1D4E89)
        XCTAssertNil(parseHexColor("#1D4E8"))
        XCTAssertNil(parseHexColor("#1D4E89FF"))
        XCTAssertNil(parseHexColor("#GGGGGG"))
    }

    func testNavFlagsHideOnlySwitchedOffTabs() {
        let entries = [
            MobileNavEntry(view: "mine", label: "האירועים שלי"),
            MobileNavEntry(view: "map", label: "מפה"),
        ]
        let config = RemoteConfigSnapshot(texts: [:], colors: [:], flags: ["tab.map": false])
        XCTAssertEqual(applyNavFlags(entries, config: config).map(\.view), ["mine"])
    }

    func testSnapshotRoundTripsThroughCache() throws {
        let rows = [RemoteConfigRow(kind: "flag", key: "tab.map", value: .bool(false))]
        let data = try JSONEncoder().encode(rows)
        XCTAssertEqual(try JSONDecoder().decode([RemoteConfigRow].self, from: data), rows)
    }
}
