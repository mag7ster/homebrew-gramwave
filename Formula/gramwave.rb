class Gramwave < Formula
  desc "Read-only Telegram music player for Linux"
  homepage "https://github.com/mag7ster/gramwave"
  url "https://github.com/mag7ster/gramwave/archive/refs/tags/v0.4.2.tar.gz"
  sha256 "df862b35a08ce212d2502567b19d53d1a0281cac997d988a012813c9cce3849a"
  license "MIT"

  bottle do
    root_url "https://github.com/mag7ster/gramwave/releases/download/v0.4.2"
    sha256 cellar: :any, x86_64_linux: "b20a3098ecbdc70cf3bc1c8dd73fb0149a8710c79fbc83bdabadaa734e2d51e2"
  end





  depends_on :linux
  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "alsa-lib"
  depends_on "glib"
  depends_on "mag7ster/gramwave/gramwave-tdlib"
  depends_on "wayland"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["GRAMWAVE_TDLIB_DIR"] = dep("gramwave-tdlib").opt_prefix
    config = ENV["HOMEBREW_GRAMWAVE_TELEGRAM_CONFIG"]
    if config.to_s.empty?
      odie "Set HOMEBREW_GRAMWAVE_TELEGRAM_CONFIG to your Telegram credentials file. " \
           "See https://github.com/mag7ster/gramwave#build-and-run"
    end

    ENV["GRAMWAVE_TELEGRAM_CONFIG"] = config
    staging = buildpath/"cargo-install"
    features = %w[audio webm-emoji telegram vulkan release-branding]
    system "cargo", "install", "--no-default-features", *std_cargo_args(root: staging, features:)
    bin.install staging/"bin/gramwave-dev" => "gramwave"
    (share/"applications").install "assets/gramwave.desktop"
    (share/"icons/hicolor/scalable/apps").install "assets/gramwave.svg"
  end

  test do
    assert_equal "gramwave #{version}", shell_output("#{bin}/gramwave --version").strip
  end
end
