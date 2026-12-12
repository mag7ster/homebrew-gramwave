# Gramwave Homebrew tap

Install Gramwave on Linux x86_64 or ARM64, or on Apple Silicon with macOS 15+.

```sh
brew tap mag7ster/gramwave
brew trust --tap mag7ster/gramwave
brew install mag7ster/gramwave/gramwave
gramwave
```

Gramwave releases provide the application archives. This tap pins their URLs
and checksums and installs their runtime dependencies. Linux uses the tap's
separately released TDLib 1.8.61. Gramwave releases reuse that package.

## Verify upstream release archives

Download the archive for your OS and architecture and compare its SHA-256 with
`SHA256SUMS`. On Linux, install the tap's TDLib formula and system runtime
dependencies, then test the archive without installing Gramwave:

```sh
stage=$(mktemp -d)
tar -xzf gramwave-linux-x86_64.tar.gz -C "$stage"
mkdir "$stage/lib"
ln -s "$(brew --prefix gramwave-tdlib)/lib/libtdjson.so.1.8.61" "$stage/lib/"
ldd "$stage/bin/gramwave"
"$stage/bin/gramwave" --version
"$stage/bin/gramwave" --demo
```

Use `gramwave-linux-arm64.tar.gz` on ARM64. For a rehearsal use
`gh run download RUN_ID -R mag7ster/gramwave -n desktop-linux-x86_64`
(or `desktop-linux-arm64`). On macOS open the extracted `Gramwave.app`.

To test a public release through Homebrew after the formula update:

```sh
brew update
brew install mag7ster/gramwave/gramwave
brew test mag7ster/gramwave/gramwave
gramwave --demo
```

Use `brew upgrade mag7ster/gramwave/gramwave` for an existing installation.
The tap can stage a formula update for a public release using the downloaded
archives and checksum manifest:

```sh
export TAG=vX.Y.Z
export GRAMWAVE_ARCHIVES="$(mktemp -d)"
gh release download "$TAG" -R mag7ster/gramwave \
  -p 'gramwave-*.tar.gz' -p SHA256SUMS -D "$GRAMWAVE_ARCHIVES"
ansible-playbook -i localhost, packaging/stage-gramwave.yml
```

Run the tap's **Homebrew packaging** workflow with `gramwave-tag` set to that tag to
check all supported platforms before committing a formula update.

## Release order

In Gramwave, bump the Cargo version and push the matching tag after the change
lands on main. The release workflow checks and uploads all platform assets.
Use its existing promotion step to make the tested release stable. Update this
tap using the public archives and checksums from that release.

When replacing TDLib, verify both Linux archives with the tap's TDLib workflow.
Publish them under a new TDLib release tag and update the formula revision if
the library version stays the same. Keep previously published assets available
for existing installations.
