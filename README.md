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
2. In swirc, tag `main` with a matching signed tag, such as `v0.2.0`, push it, and publish a
   GitHub release from it:

   ```sh
   git fetch origin
   git tag -s v0.2.0 -m "swirc 0.2.0" origin/main
   git push origin v0.2.0
   gh release create v0.2.0 --repo derekelewis/swirc --verify-tag --generate-notes
   ```

   swirc's Linux release workflow attaches the Linux binaries, with a build attestation for
   each, about 10 minutes later.
3. Once the Linux binaries are attached, swirc's Linux release workflow starts the
   [Bump swirc](.github/workflows/bump.yml) workflow here, which moves the formula to the new
   release a minute or so later. It first checks that the tag is signed with the key in
   [.github/allowed_signers](.github/allowed_signers) and that swirc's workflow built each
   Linux tarball. If the formula doesn't move, check the "Bump Homebrew tap" job of that
   release's run in swirc. It uses swirc's `HOMEBREW_TAP_TOKEN` secret, a fine-grained token
   that expires; the job's comment in `linux-release.yml` says how to make a new one. You can
   also run Bump swirc from the Actions tab here.

If step 1 is missed, swirc's Linux release workflow stops on its version check, and
`brew test swirc` fails because `swirc --version` doesn't match the formula. If the tag isn't
signed with that key, the bump fails and the formula stays on the previous release.

## License

GPL-3.0-or-later, like swirc. See [LICENSE](LICENSE).
