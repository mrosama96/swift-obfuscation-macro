# ObfMacros

A tiny Swift macro that keeps sensitive string literals — API paths, domains,
tokens, anything you don't want showing up in `strings YourApp` — readable in
your source, while shipping them XOR-encoded in the compiled binary.

Obfuscating a string by hand means pre-computing the encoded bytes yourself
and pasting them in — unreadable, and a pain to maintain:

```swift
let domain = Obf.x([0x25, 0x1B, 0x31, 0x23, 0x16, 0x59, 0x5A, 0x5D, 0x38],
                   [0x4D, 0x6F, 0x45, 0x53, 0x65, 0x63, 0x75, 0x72, 0x59])
```

With `#obf`, you just write the plaintext. The compiler does the encoding
for you, on every build:

```swift
import ObfMacros

let domain = #obf("https://api.example.com")
```

At runtime, `#obf("...")` behaves exactly like the string literal it wraps —
it's still just a `String`. The transformation happens once, at compile time;
the plaintext argument itself never reaches the compiled binary.

## What this is — and isn't

This is **obfuscation, not encryption**. The XOR key ships inside your app's
binary (it has to — the app needs it to decode the string at runtime). Anyone
willing to reverse-engineer your binary can recover it. What this *does* stop
is the trivial case: someone runs `strings YourApp` or greps a decompiled
IPA and reads your API domains, endpoint paths, or embedded secrets in clear
text. That's a real, common attack path this closes. It does not replace
proper secret management — a value that's a genuine secret (an OAuth client
secret, an API key) is better off not shipping in the client at all.

## Install

Add it via Swift Package Manager:

```
https://github.com/mrosama96/swift-obfuscation-macro.git
```

Then `import ObfMacros` wherever you use `#obf(...)`.

### First Build

The first time you build, Xcode will show:

> Macro "ObfMacrosPlugin" from package "ObfMacros" must be enabled before it
> can be used.
>
> Macros with malicious code can harm your Mac or compromise your privacy.
> Be sure you trust the source of macros before you enable them.

Click **Trust & Enable**. This is Xcode's standard, mandatory one-time
prompt for *any* Swift macro pulled in via Swift Package Manager — it isn't
specific to this package, and it isn't optional. Every macro-based SPM
package (including Apple's own) triggers it. If you skip it, the build fails
with the same message every time until you enable it.

## Usage

```swift
import ObfMacros

struct API {
    static let baseURL = #obf("https://api.example.com/v1/")
    static let path    = #obf("/users/me")
}
```

`#obf(_:)` requires a **static string literal** — no interpolation, no
variables. That's intentional: the encoding happens inside the compiler, on
the literal text, before your code even generates. It has no runtime cost
beyond a cheap byte-XOR when the value is first read.

## Keys

There is nothing to configure. Every `#obf(...)` call site gets its **own
random key**, generated fresh by the compiler plugin when the macro expands.
There is no shared project key, so there is nothing to set, leak, or forget
— and no common default that every consumer of this package would share.

Because the keys are random, the encoded bytes change from build to build;
that's expected.

## How it works

`#obf("text")` expands, at compile time, into
`Obf.x([0x.., ...], [0x.., ...])` — the XOR-encoded bytes of `"text"` and the
random key used for that one call site. The plaintext argument is consumed
entirely inside the compiler plugin process; it is never written into the
generated code, so it never reaches the compiled binary. `Obf.x` (in
`Obf.swift`) XORs the two arrays back together at runtime.

## Requirements

- Swift 5.9+ (macro support)
- iOS 13+ / macOS 13+

## License

MIT — see [LICENSE](LICENSE).

## LinkedIn Developer
https://www.linkedin.com/in/osamamanasra
