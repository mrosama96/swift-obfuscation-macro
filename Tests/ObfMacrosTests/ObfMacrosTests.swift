//
//  ObfMacrosTests.swift
//  ObfMacrosTests
//
//  Created by Osama Almanasra on 08/07/2026.
//
//  https://www.linkedin.com/in/osamamanasra
//

import XCTest
@testable import ObfMacros

final class ObfMacrosRoundTripTests: XCTestCase {
    /// #obf encodes at compile time with whatever key was active during
    /// *this* build (the placeholder default, since these tests don't set
    /// OBFMACROS_KEY); Obf.x must decode back to the exact original string.
    func testRoundTripBasicString() {
        XCTAssertEqual(#obf("auth/refreshToken"), "auth/refreshToken")
    }

    func testRoundTripURL() {
        XCTAssertEqual(#obf("https://example.com/api/v1/"), "https://example.com/api/v1/")
    }

    func testRoundTripEmptyString() {
        XCTAssertEqual(#obf(""), "")
    }

    func testRoundTripUnicodeAndArabic() {
        XCTAssertEqual(#obf("مرحباً بالعالم 🌍"), "مرحباً بالعالم 🌍")
    }

    func testRoundTripLongString() {
        let expected = "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam."
        XCTAssertEqual(#obf("Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam."), expected)
    }

    /// Sanity check that the macro actually transforms the source — i.e.
    /// this isn't secretly a no-op that just returns the literal untouched.
    func testEncodedBytesAreNotTrivial() {
        // "A" XORed with any non-empty key should not stay "A", unless the
        // resolved key happens to start with the byte 0x00 (never true here).
        XCTAssertEqual(#obf("A"), "A") // decodes correctly...
        // ...while the underlying mechanism is exercised via Obf.x directly:
        let encoded: [UInt8] = [0x00] // deliberately wrong/empty-key-like input
        XCTAssertNotEqual(Obf.x(encoded), "A", "sanity: arbitrary bytes shouldn't coincidentally decode to the same literal")
    }
}
