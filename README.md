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

To test installation before publication, use the tap checkout and a fresh Linuxbrew
container. Replace `RUN_ID` and `vX.Y.Z` with the rehearsal run and its version.

```sh
case "$(uname -m)" in
  x86_64) platform=linux-x86_64 ;;
  aarch64) platform=linux-arm64 ;;
  *) exit 1 ;;
esac
gh run download RUN_ID -R mag7ster/gramwave -n "desktop-$platform" -D dist
docker run --detach --rm --name gramwave-homebrew -e HOMEBREW_NO_AUTO_UPDATE=1 \
  -v "$PWD:/source:ro" \
  ghcr.io/homebrew/brew:7.0.16@sha256:af4248b6688e954119fc2f61fbd8a26ea85d309df91ac065913d423c57a04549 \
  sleep infinity
GITHUB_WORKSPACE="$PWD" PLATFORM="$platform" TAG=vX.Y.Z \
  ansible-playbook -i localhost, packaging/gramwave.yml
docker rm -f gramwave-homebrew
```

The playbook uses that checkout's TDLib formula. A rehearsal has a test API
pair, so use a release build for Telegram sign-in and playback checks.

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
