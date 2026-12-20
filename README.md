# homebrew-swirc

Homebrew tap for [swirc](https://github.com/derekelewis/swirc), a terminal IRC client
written in Swift.

```sh
brew install derekelewis/swirc/swirc
```

That taps this repository and builds swirc from source, which takes a few minutes. swirc
needs macOS 27 or later, with the macOS 27 Command Line Tools or Xcode 27 (Swift 6.4).

To build the latest `main` instead of the latest release:

```sh
brew install --HEAD derekelewis/swirc/swirc
```

## Releasing a new swirc version

1. In swirc, bump the version in `Sources/swirc/Swirc.swift` (`version:`) and
   `Sources/SwircCore/Client/Client.swift` (`swircVersion`), and merge to `main`.
2. Publish a GitHub release on swirc with a tag such as `v0.2.0`
   (`gh release create v0.2.0 --repo derekelewis/swirc --generate-notes`).
3. The [Bump swirc](.github/workflows/bump.yml) workflow here updates the formula's URL and
   sha256 within a day. Run it from the Actions tab to do it right away.

`brew test swirc` checks that `swirc --version` matches the formula version, so a missed
step 1 shows up there.

## License

GPL-3.0-or-later, like swirc. See [LICENSE](LICENSE).
