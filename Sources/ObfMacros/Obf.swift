//
//  Obf.swift
//  ObfMacros
//
//  Created by Osama Almanasra on 08/07/2026.
//
//  https://www.linkedin.com/in/osamamanasra
//

import Foundation

/// Runtime counterpart to the `#obf` macro. `ObfMacrosPlugin.ObfMacro`
/// encodes a plaintext string into this exact byte layout at compile time;
/// `Obf.x` decodes it back at runtime, using `_obfKey()` to resolve the same
/// project key `#obf` used. Both macros resolve the key identically (see
/// `ObfKeyResolver` in the plugin), so they always agree even though
/// encoding happens at build time and decoding happens later, inside the
/// shipped app.
public enum Obf {
    public static func x(_ encrypted: [UInt8]) -> String {
        let key = #_obfKey()
        let bytes = encrypted.enumerated().map { i, byte in byte ^ key[i % key.count] }
        return String(bytes: bytes, encoding: .utf8) ?? ""
    }
}
