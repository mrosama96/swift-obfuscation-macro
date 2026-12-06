//
//  ObfMacrosPlugin.swift
//  ObfMacrosPlugin
//
//  Created by Osama Almanasra on 08/07/2026.
//
//  https://www.linkedin.com/in/osamamanasra
//

import Foundation
import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxMacros

enum ObfMacroError: Error, CustomStringConvertible {
    case requiresStaticStringLiteral

    var description: String {
        "#obf(_:) requires a static string literal — no interpolation, no runtime value"
    }
}

/// Encodes one string literal with its own fresh random key.
///
/// Every `#obf` call site gets an independent key, generated at build time by the
/// system CSPRNG and as long as the string itself (so the key never repeats inside
/// one string). There is no project-wide key: nothing to configure, nothing that
/// must reach the compiler plugin (which Xcode runs sandboxed, without the
/// caller's environment or working directory), and no well-known default key
/// that would decode every string of every app using this package.
enum ObfEncoder {
    static func encode(_ plaintext: String) -> (data: [UInt8], key: [UInt8]) {
        var rng = SystemRandomNumberGenerator()
        return encode(plaintext, using: &rng)
    }

    static func encode<R: RandomNumberGenerator>(_ plaintext: String, using rng: inout R) -> (data: [UInt8], key: [UInt8]) {
        let bytes = Array(plaintext.utf8)
        let key = (0..<bytes.count).map { _ in UInt8.random(in: 0...UInt8.max, using: &rng) }
        let data = zip(bytes, key).map { $0 ^ $1 }
        return (data, key)
    }

    static func byteArrayLiteral(_ bytes: [UInt8]) -> String {
        "[" + bytes.map { "0x" + String($0, radix: 16, uppercase: true) }.joined(separator: ", ") + "]"
    }
}

/// Compiler-plugin side of `#obf`. Reads the string literal out of the
/// syntax tree, XOR-encodes it with a fresh per-string key (see `ObfEncoder`),
/// and emits `Obf.x([data], [key])` in its place.
/// The original plaintext exists only inside the compiler process — it is
/// never emitted into the generated code or the compiled binary.
public struct ObfMacro: ExpressionMacro {
    public static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) throws -> ExprSyntax {
        guard
            let argument = node.argumentList.first?.expression,
            let stringLiteral = argument.as(StringLiteralExprSyntax.self),
            stringLiteral.segments.count == 1,
            case .stringSegment(let segment) = stringLiteral.segments.first!
        else {
            throw ObfMacroError.requiresStaticStringLiteral
        }

        let encoded = ObfEncoder.encode(segment.content.text)
        return "Obf.x(\(raw: ObfEncoder.byteArrayLiteral(encoded.data)), \(raw: ObfEncoder.byteArrayLiteral(encoded.key)))"
    }
}

@main
struct ObfMacrosPluginEntry: CompilerPlugin {
    let providingMacros: [Macro.Type] = [ObfMacro.self]
}
