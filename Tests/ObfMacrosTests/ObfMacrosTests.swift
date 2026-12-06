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
@testable import ObfMacrosPlugin

final class ObfMacrosRoundTripTests: XCTestCase {
    /// #obf encodes at compile time with a random per-call-site key;
    /// Obf.x must decode back to the exact original string.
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

    func testDecoderRejectsMismatchedKey() {
        XCTAssertEqual(Obf.x([0x41], []), "")
        XCTAssertEqual(Obf.x([], []), "")
    }
}

final class ObfEncoderTests: XCTestCase {
    func testEncodeRoundTrips() {
        let (data, key) = ObfEncoder.encode("https://example.com")
        XCTAssertEqual(Obf.x(data, key), "https://example.com")
    }

    func testKeyMatchesDataLength() {
        let (data, key) = ObfEncoder.encode("مرحباً 🌍")
        XCTAssertEqual(data.count, Array("مرحباً 🌍".utf8).count)
        XCTAssertEqual(key.count, data.count)
    }

    /// Each call site gets a fresh key, so the same plaintext never
    /// produces the same bytes twice — and the data is not the plaintext.
    func testEncodingsDifferAndHidePlaintext() {
        let text = "the same plaintext, encoded twice over"
        let first = ObfEncoder.encode(text)
        let second = ObfEncoder.encode(text)
        XCTAssertNotEqual(first.key, second.key)
        XCTAssertNotEqual(first.data, second.data)
        XCTAssertNotEqual(first.data, Array(text.utf8))
    }

    func testEmptyString() {
        let (data, key) = ObfEncoder.encode("")
        XCTAssertTrue(data.isEmpty)
        XCTAssertTrue(key.isEmpty)
    }
}
