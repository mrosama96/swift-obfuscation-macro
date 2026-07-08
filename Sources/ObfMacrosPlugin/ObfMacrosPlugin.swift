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

/// Resolves the XOR key used by both macros below, in order:
///   1. The `OBFMACROS_KEY` environment variable.
///   2. A `.obfmacros-key` file in the current working directory (the
///      package/project root for a normal `swift build`/Xcode build).
///   3. A generic placeholder — deliberately obvious so it's clear at a
///      glance (e.g. via `strings` on your own binary) that you haven't set
///      your own key yet.
///
/// This same function backs both `#obf(_:)` (called throughout your app) and
/// `_obfKey()` (called once, inside `Obf.x`). Because both macros resolve the
/// key the *same way* during the *same build*, they always agree — even
/// though encoding happens at compile time and decoding happens later, at
/// runtime, inside the shipped app.
enum ObfKeyResolver {
    static let placeholder = "CHANGE-ME-OBFMACROS-KEY"

    static func resolveBytes() -> [UInt8] {
        if let envKey = ProcessInfo.processInfo.environment["OBFMACROS_KEY"], !envKey.isEmpty {
            return Array(envKey.utf8)
        }
        let keyFile = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent(".obfmacros-key")
        if let contents = try? String(contentsOf: keyFile, encoding: .utf8) {
            let trimmed = contents.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                return Array(trimmed.utf8)
            }
        }
        return Array(placeholder.utf8)
    }

    static func byteArrayLiteral(_ bytes: [UInt8]) -> String {
        "[" + bytes.map { "0x" + String($0, radix: 16, uppercase: true) }.joined(separator: ", ") + "]"
    }
}

/// Compiler-plugin side of `#obf`. Reads the string literal out of the
/// syntax tree, XOR-encodes it with the resolved project key (see
/// `ObfKeyResolver`), and emits `Obf.x([0x.., 0x.., ...])` in its place.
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

        let plaintext = segment.content.text
        let key = ObfKeyResolver.resolveBytes()
        let bytes = Array(plaintext.utf8).enumerated().map { i, byte in
            byte ^ key[i % key.count]
        }

        return "Obf.x(\(raw: ObfKeyResolver.byteArrayLiteral(bytes)))"
    }
}

/// Internal macro used only inside `Obf.x` itself. Expands to the resolved
/// project key as a `[UInt8]` literal, computed the exact same way `#obf`
/// resolves it — so whatever `#obf` encoded with, `Obf.x` decodes with.
/// Not meant to be called directly from your own code.
public struct ObfKeyMacro: ExpressionMacro {
    public static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) throws -> ExprSyntax {
        let key = ObfKeyResolver.resolveBytes()
        return "\(raw: ObfKeyResolver.byteArrayLiteral(key))"
    }
}

@main
struct ObfMacrosPluginEntry: CompilerPlugin {
    let providingMacros: [Macro.Type] = [ObfMacro.self, ObfKeyMacro.self]
}
