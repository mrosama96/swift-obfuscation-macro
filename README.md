# ObfMacros

A tiny Swift macro that keeps sensitive string literals — API paths, domains,
tokens, anything you don't want showing up in `strings YourApp` — readable in
your source, while shipping them XOR-encoded in the compiled binary.

```swift
import ObfMacros

// Before: plaintext lives in the binary as-is.
static let domain = "https://api.example.com"

// After: same readable source. The compiler encodes it; the plaintext
// never reaches the compiled binary.
static let domain = #obf("https://api.example.com")
```

At runtime, `#obf("...")` behaves exactly like the string literal it wraps —
it's still just a `String`. The transformation happens once, at compile time.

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

## Setting your own key

By default, every consumer of this package that hasn't configured anything
gets the same placeholder key. **Set your own before shipping** — otherwise
your obfuscation isn't doing much (see [Security model](#what-this-is--and-isnt)).

Pick whichever fits your workflow:

**Option A — environment variable** (works for `swift build`/`swift test`,
and for Xcode builds if you propagate it via an `.xcconfig`):

```bash
export OBFMACROS_KEY="something-only-your-project-uses"
swift build
```

**Option B — a key file.** Drop a plain text file named `.obfmacros-key` in
your project's root directory, containing just your key:

```
echo "something-only-your-project-uses" > .obfmacros-key
```

This is checked if the environment variable isn't set. It's fine to commit
this file to your (private) repo — per the security model above, the key
isn't a secret an attacker can't eventually reach; it just needs to not be
*this package's own public default*.

**If you set neither**, `#obf` falls back to an obvious placeholder
(`CHANGE-ME-OBFMACROS-KEY`) — deliberately conspicuous, so it's easy to
notice (e.g. via `strings` on your own build) if you forgot to configure a
real key.

Both `#obf(...)` call sites and the internal runtime decoder resolve the key
the same way, so they always agree — even though encoding happens once, at
build time, and decoding happens later, inside the shipped app, on a
completely different machine.

> **Changed your key?** Do a clean build (`swift package clean`, or ⇧⌘K in
> Xcode) afterwards. Swift's incremental build cache doesn't know your key
> file/env var is a build input, so a normal incremental build may not
> re-expand macros that don't otherwise look "changed."

## How it works

`#obf("text")` expands, at compile time, into `Obf.x([0x.., 0x.., ...])` —
the XOR-encoded bytes of `"text"`. The plaintext argument is consumed
entirely inside the compiler plugin process; it is never written into the
generated code, so it never reaches the compiled binary. `Obf.x` (in
`Obf.swift`) decodes it back at runtime using the same key, resolved via an
internal macro (`_obfKey()`) at the point `Obf.swift` itself compiles for
your project.

## Requirements

- Swift 5.9+ (macro support)
- iOS 13+ / macOS 13+

## License

MIT — see [LICENSE](LICENSE).

## LinkedIn Developer
https://www.linkedin.com/in/osamamanasra
