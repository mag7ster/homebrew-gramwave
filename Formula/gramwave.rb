class Gramwave < Formula
  desc "Read-only Telegram music player"
  homepage "https://github.com/mag7ster/gramwave"
  version "0.4.6"
  license "MIT"

  on_linux do
    on_intel do
      url "https://github.com/mag7ster/gramwave/releases/download/v0.4.6/gramwave-linux-x86_64.tar.gz"
      sha256 "355ee7bce21f6dc2e33c95e410f3b743f75d3839a580157fc1d6741cdd7f8b61"
    end
    on_arm do
      url "https://github.com/mag7ster/gramwave/releases/download/v0.4.6/gramwave-linux-arm64.tar.gz"
      sha256 "ecf7ee598ef515fab2fa0acefc13ee887f3fb67d216dd6ac8678c2b831dbfc5b"
    end
    depends_on "alsa-lib"
    depends_on "glib"
    depends_on "mag7ster/gramwave/gramwave-tdlib"
    depends_on "openssl@3"
    depends_on "pipewire"
    depends_on "wayland"
  end

  on_macos do
    url "https://github.com/mag7ster/gramwave/releases/download/v0.4.6/gramwave-macos-arm64.tar.gz"
    sha256 "8721344febc9c06ec88cc17113e4029c6b964f829b2e5bc829a522e1d0afbedf"
    depends_on arch: :arm64
    depends_on macos: :sequoia
    depends_on "openssl@3"
  end

  def install
    if OS.mac?
      libexec.install "Gramwave.app"
      bin.write_exec_script libexec/"Gramwave.app/Contents/MacOS/gramwave"
    else
      (libexec/"bin").install "bin/gramwave"
      (libexec/"lib").install_symlink Formula["mag7ster/gramwave/gramwave-tdlib"].opt_lib/"libtdjson.so.1.8.61"
      (libexec/"lib").install_symlink Formula["alsa-lib"].opt_lib/"libasound.so.2"
      bin.install_symlink libexec/"bin/gramwave"
      share.install Dir["share/*"]
    end
  end

  test do
    assert_path_exists HOMEBREW_PREFIX/"lib/alsa-lib/libasound_module_pcm_pipewire.so" if OS.linux?
    assert_equal "gramwave #{version}", shell_output("#{bin}/gramwave --version").strip
  end
end
