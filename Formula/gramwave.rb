class Gramwave < Formula
  desc "Read-only Telegram music player"
  homepage "https://github.com/mag7ster/gramwave"
  version "0.4.7"
  license "MIT"

  on_linux do
    on_intel do
      url "https://github.com/mag7ster/gramwave/releases/download/v0.4.7/gramwave-linux-x86_64.tar.gz"
      sha256 "99002619574d2c0bf231723f295861e7ee46679274ef2e1951d0d31d6543dec6"
    end
    on_arm do
      url "https://github.com/mag7ster/gramwave/releases/download/v0.4.7/gramwave-linux-arm64.tar.gz"
      sha256 "1aed56ddf69b85f7ffb748651602e2ad56452d1e001c936cbe1a576c4eddf456"
    end
    depends_on "alsa-lib"
    depends_on "glib"
    depends_on "mag7ster/gramwave/gramwave-tdlib"
    depends_on "openssl@3"
    depends_on "pipewire"
    depends_on "wayland"
  end

  on_macos do
    url "https://github.com/mag7ster/gramwave/releases/download/v0.4.7/gramwave-macos-arm64.tar.gz"
    sha256 "2433c9ded9f0d66b20c9e81446809ebe6f0c7d5e14a7143fa3999cedcd952a37"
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
