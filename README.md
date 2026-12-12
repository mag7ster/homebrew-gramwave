# Gramwave Homebrew tap

Install [Gramwave](https://github.com/mag7ster/gramwave) on Linux or macOS.

```sh
brew trust --tap mag7ster/gramwave
brew tap mag7ster/gramwave
brew install mag7ster/gramwave/gramwave
```

Current release assets and compatible architectures are listed on
[Gramwave Releases](https://github.com/mag7ster/gramwave/releases).
Bottles include Gramwave's Telegram API credentials. Sign in by QR or phone.
Run `gramwave` to open the player. The Apple Silicon bottle targets macOS 15
or later and installs the app bundle inside the formula.

For a source build on x86_64 without a compatible bottle, set
`HOMEBREW_GRAMWAVE_TELEGRAM_CONFIG` to the absolute path of your own credentials
file. [Gramwave build instructions](https://github.com/mag7ster/gramwave#build-and-run)

## Check the bottle

Run this from an up-to-date `main` checkout of
[Gramwave](https://github.com/mag7ster/gramwave).

```sh
gh workflow run release.yml --ref main -f commit="$(git rev-parse HEAD)"
gh run list --workflow release.yml --limit 5
```

Use `target=macos` or `target=windows` for a single-platform rehearsal.
Use `target=homebrew-formula` to check the prepared tap snapshot before building
bottles. Use `tap_commit` to rehearse a specific tap SHA. A rehearsal of the
tap's current version has a temporary Homebrew package version such as
`0.4.3.1`. The app in that bottle still reports `0.4.3`.

The Homebrew jobs share one prepared tap snapshot. Linux pours the bottles in fresh containers, and
the macOS runner reinstalls its own bottle. Rehearsals use a test Telegram
API pair. Download the bottle for your machine from the run and install it
locally with `brew install ./<bottle-file>.tar.gz`. If the Linux artifacts
include a matching `gramwave-tdlib` bottle, install that bottle first. Use a
GitHub pre-release bottle to test sign-in and audio playback with the real API
pair.

## Publish a release

Update the Gramwave version in `Cargo.toml` and `Cargo.lock`. Once the release
commit is on `main`, push its matching `vX.Y.Z` tag. GitHub Actions verifies the
source and publishes the packages and checksums as a GitHub pre-release. The
Homebrew tap continues to serve the previous stable version.

Test the pre-release packages, including sign-in and audio playback. Then run
Release on the same tag with the successful pre-release run ID. Find the ID at
the end of the run's URL. Promotion reuses the saved packages, marks the GitHub
release as stable and updates the Homebrew tap.

```sh
gh workflow run release.yml -R mag7ster/gramwave --ref vX.Y.Z -f promote_run=RUN_ID
```

Promote before the run artifact expires. If the packages need to change, use a
new patch version and tag.

### One-time setup

In the Gramwave repository, configure the `release-build` and
`release-publish` GitHub environments to accept tags matching `v*`.
Set `TELEGRAM_CONFIG` in `release-build` from a private file with the app's API
ID on line one and API hash on line two. The published binary embeds the pair.

Create a fine-grained GitHub token for this tap repository only, with
`Contents: Read and write`. Set it as `HOMEBREW_TAP_TOKEN` in `release-publish`.

```sh
gh secret set TELEGRAM_CONFIG -R mag7ster/gramwave --env release-build < /path/to/telegram.conf
gh secret set HOMEBREW_TAP_TOKEN -R mag7ster/gramwave --env release-publish
```

### Recover a failed publication

Use **Re-run failed jobs** on the failed pre-release or promotion run to reuse
the verified packages. A repeat publication uploads any missing draft assets
and checks the hashes of files already uploaded. Promotion checks the public
downloads before updating the tap. If a formula changed after the build
started, resolve the change before retrying.

## Reuse TDLib builds

Linux Homebrew releases reuse the existing `gramwave-tdlib` bottles for both
architectures. To rebuild TDLib deliberately, update its tap formula,
bump the formula revision if the upstream version is unchanged, and remove
the old bottle block. The next Gramwave release builds new TDLib bottles.
The macOS formula downloads a pinned prebuilt TDLib archive.

Windows CI and packaging share the installed static TDLib libraries through
GitHub Actions' cache. The **Windows TDLib cache** workflow warms the cache
for release tags when the recipe changes on Gramwave's `main` and refreshes
access twice a week. If Actions evicts an entry, the next cold run rebuilds
TDLib for that Windows architecture.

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

Run the tap's **Gramwave Homebrew installation** workflow against that tag to
check all supported platforms before committing a formula update.
