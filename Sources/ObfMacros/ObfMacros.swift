//
//  ObfMacros.swift
//  ObfMacros
//
//  Created by Osama Almanasra on 08/07/2026.
//
//  https://www.linkedin.com/in/osamamanasra
//

/// Expands to an `Obf.x([...], [...])` call: the XOR-encoded bytes of
/// `string` plus a fresh random key generated for this call site alone,
/// computed entirely at compile time. The plaintext argument
/// never reaches code generation — only the encoded bytes do, so it never
/// appears in the compiled binary.
///
/// `string` must be a literal (no interpolation, no runtime value) — the
/// encoding happens in the compiler plugin process, before your code runs.
///
///     static var refreshtoken: String { #obf("auth/refreshToken") }
///
/// No configuration needed: every `#obf` call site gets its own random key,
/// so there is no shared project key to set, leak or forget.
@freestanding(expression)
public macro obf(_ string: String) -> String = #externalMacro(module: "ObfMacrosPlugin", type: "ObfMacro")
