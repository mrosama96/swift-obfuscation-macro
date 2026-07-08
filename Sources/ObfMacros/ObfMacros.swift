//
//  ObfMacros.swift
//  ObfMacros
//
//  Created by Osama Almanasra on 08/07/2026.
//
//  https://www.linkedin.com/in/osamamanasra
//

/// Expands to an `Obf.x([...])` call whose byte array is the XOR-encoded form
/// of `string`, computed entirely at compile time. The plaintext argument
/// never reaches code generation — only the encoded bytes do, so it never
/// appears in the compiled binary.
///
/// `string` must be a literal (no interpolation, no runtime value) — the
/// encoding happens in the compiler plugin process, before your code runs.
///
///     static var refreshtoken: String { #obf("auth/refreshToken") }
///
/// By default this uses a generic placeholder key. Set your own before
/// shipping — see the README for the `OBFMACROS_KEY` environment variable
/// and `.obfmacros-key` file options.
@freestanding(expression)
public macro obf(_ string: String) -> String = #externalMacro(module: "ObfMacrosPlugin", type: "ObfMacro")

/// Internal — expands to the resolved project key as `[UInt8]`. Used only by
/// `Obf.x`; not meant to be called from your own code.
@freestanding(expression)
public macro _obfKey() -> [UInt8] = #externalMacro(module: "ObfMacrosPlugin", type: "ObfKeyMacro")
