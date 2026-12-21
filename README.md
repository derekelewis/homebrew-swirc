# homebrew-swirc

Homebrew tap for [swirc](https://github.com/derekelewis/swirc), a minimalistic, modern,
Swift-based ircII-style IRC client with few third-party dependencies.

```sh
brew install derekelewis/swirc/swirc
```

On macOS this builds swirc from source, which takes about a minute. swirc runs on macOS 26 or
later, and building it needs Swift 6.4: Xcode 27 or its Command Line Tools, which need macOS
26.6 or later.

On Linux it installs the statically linked binary attached to the swirc release, which runs on
any distribution, on x86_64 or arm64.

To build the latest `main` instead of the latest release (on Linux this also installs
Homebrew's Swift toolchain):

```sh
brew install --HEAD derekelewis/swirc/swirc
```

## Releasing a new swirc version

1. In swirc, bump `swircVersion` in `Sources/SwircCore/Client/Client.swift` and merge to
   `main`.
2. Publish a GitHub release on swirc with a matching tag, such as `v0.2.0`
   (`gh release create v0.2.0 --repo derekelewis/swirc --target main --generate-notes`).
   swirc's Linux release workflow attaches the Linux binaries about 10 minutes later.
3. The [Bump swirc](.github/workflows/bump.yml) workflow here moves the formula to the new
   release once the Linux binaries are attached, within a day. Run it from the Actions tab
   to do it sooner.

If step 1 is missed, swirc's Linux release workflow stops on its version check, and
`brew test swirc` fails because `swirc --version` doesn't match the formula.

## License

GPL-3.0-or-later, like swirc. See [LICENSE](LICENSE).
