#!/usr/bin/env bash
set -euo pipefail

arch=$1
test "$(uname -m)" = "$arch"
test "$(getconf GNU_LIBC_VERSION)" = 'glibc 2.39'
if [[ ${2:-build} == verify ]]; then
  cp -R /source /tmp/tap
  git config --global --add safe.directory /tmp/tap/.git
  archive=gramwave-tdlib-1.8.61-linux-$arch.tar.gz
  cd /dist
  sha256sum --check "$archive.sha256"
  checksum=$(sha256sum "$archive" | cut -d ' ' -f 1)
  sed -e 's|@BASE@|file:///dist|g' -e "s|@X64@|$checksum|g" -e "s|@ARM@|$checksum|g" \
    /source/scripts/gramwave-tdlib-binary.rb > /tmp/tap/Formula/gramwave-tdlib.rb
  git -C /tmp/tap -c user.name=CI -c user.email=ci@example.com commit -am "Verify the binary formula"
  brew tap mag7ster/gramwave file:///tmp/tap
  brew trust --tap mag7ster/gramwave
  brew install mag7ster/gramwave/gramwave-tdlib
  brew linkage --test mag7ster/gramwave/gramwave-tdlib
  brew test mag7ster/gramwave/gramwave-tdlib
  exit
fi
cp -R /source /tmp/tap
git config --global --add safe.directory /tmp/tap/.git
cp /source/scripts/gramwave-tdlib-source.rb /tmp/tap/Formula/gramwave-tdlib.rb
git -C /tmp/tap add Formula/gramwave-tdlib.rb
git -C /tmp/tap diff --cached --quiet || \
  git -C /tmp/tap -c user.name=CI -c user.email=ci@example.com commit -m "Use the TDLib source recipe"
brew tap mag7ster/gramwave file:///tmp/tap
brew trust --tap mag7ster/gramwave
formula=mag7ster/gramwave/gramwave-tdlib
brew install --build-from-source "$formula"
brew test "$formula"
prefix=$(brew --prefix "$formula")
stage=$(mktemp -d)
mkdir "$stage/lib"
cp -P "$prefix"/lib/libtdjson.so* "$stage/lib/"
test -f "$stage/lib/libtdjson.so.1.8.61"
ldd "$stage/lib/libtdjson.so.1.8.61" | tee "$stage/linkage"
if grep -q 'not found' "$stage/linkage"; then exit 1; fi
cd /dist
archive=gramwave-tdlib-1.8.61-linux-$arch.tar.gz
tar -C "$stage/lib" -czf "$archive" .
sha256sum "$archive" > "$archive.sha256"
