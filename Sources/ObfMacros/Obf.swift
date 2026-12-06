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
/// encodes a plaintext string at compile time into two byte arrays — the
/// encoded data and a random key of the same length, unique to that call
/// site — and `Obf.x` XORs them back together at runtime.
public enum Obf {
    /// Decodes a string produced by `#obf`. `key` is the per-string key the
    /// macro generated for this call site; it has the same length as `data`.
    /// Not meant to be called directly — use `#obf("...")`.
    public static func x(_ data: [UInt8], _ key: [UInt8]) -> String {
        guard !data.isEmpty, data.count == key.count else { return "" }
        let bytes = zip(data, key).map { $0 ^ $1 }
        return String(decoding: bytes, as: UTF8.self)
    }
}
