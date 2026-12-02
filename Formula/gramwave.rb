class Gramwave < Formula
  desc "Read-only Telegram music player"
  homepage "https://github.com/mag7ster/gramwave"
  url "https://github.com/mag7ster/gramwave/archive/refs/tags/v0.4.2.tar.gz"
  sha256 "df862b35a08ce212d2502567b19d53d1a0281cac997d988a012813c9cce3849a"
  license "MIT"

  bottle do
    root_url "https://github.com/mag7ster/gramwave/releases/download/v0.4.2"
    sha256 cellar: :any, x86_64_linux: "b20a3098ecbdc70cf3bc1c8dd73fb0149a8710c79fbc83bdabadaa734e2d51e2"
  end





  depends_on "cmake" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "alsa-lib"
    depends_on "glib"
    depends_on "mag7ster/gramwave/gramwave-tdlib"
    depends_on "wayland"
  end

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sequoia
    depends_on "librsvg" => :build
    depends_on "openssl@3"

    resource "tdlib-arm64" do
      url "https://github.com/FedericoBruzzone/tdlib-rs/releases/download/v1.4.0/tdlib-1.8.61-macos-aarch64.zip"
      sha256 "6600d1fbc6ebf7a3df669b9ae84d48265a28f3c7456a2b64cfd0327aceb88620"
    end
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    features = %w[audio webm-emoji telegram release-branding]
    if OS.mac?
      contents = libexec/"Gramwave.app/Contents"
      frameworks = contents/"Frameworks"
      resource("tdlib-arm64").stage do
        frameworks.install "lib/libtdjson.1.8.61.dylib"
      end
      dylib = frameworks/"libtdjson.1.8.61.dylib"
      %w[libssl.3.dylib libcrypto.3.dylib].each do |name|
        replacement = Formula["openssl@3"].opt_lib/name
        original = "/opt/homebrew/opt/openssl@3/lib/#{name}"
        next if replacement.to_s == original

        system "install_name_tool", "-change", original, replacement, dylib
      end
      (buildpath/"tdlib/lib").install_symlink dylib => "libtdjson.1.8.61.dylib"
      (buildpath/"tdlib/lib").install_symlink dylib => "libtdjson.dylib"
      ENV["GRAMWAVE_TDLIB_DIR"] = buildpath/"tdlib"
    else
      features << "vulkan"
      ENV["GRAMWAVE_TDLIB_DIR"] = dep("gramwave-tdlib").opt_prefix
    end
    config = ENV["HOMEBREW_GRAMWAVE_TELEGRAM_CONFIG"]
    if config.to_s.empty?
      odie "Set HOMEBREW_GRAMWAVE_TELEGRAM_CONFIG to your Telegram credentials file. " \
           "See https://github.com/mag7ster/gramwave#build-and-run"
    end

    ENV["GRAMWAVE_TELEGRAM_CONFIG"] = config
    staging = buildpath/"cargo-install"
    system "cargo", "install", "--no-default-features", *std_cargo_args(root: staging, features:)
    if OS.mac?
      install_macos_app(staging, contents)
    else
      bin.install staging/"bin/gramwave-dev" => "gramwave"
      (share/"applications").install "assets/gramwave.desktop"
      (share/"icons/hicolor/scalable/apps").install "assets/gramwave.svg"
    end
  end

  def install_macos_app(staging, contents)
    executable = contents/"MacOS/gramwave"
    executable.dirname.install staging/"bin/gramwave-dev" => executable.basename
    system "install_name_tool", "-delete_rpath", buildpath/"tdlib/lib", executable
    (contents/"Info.plist").write <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
      <plist version="1.0">
      <dict>
        <key>CFBundleExecutable</key><string>gramwave</string>
        <key>CFBundleIdentifier</key><string>org.gramwave.App</string>
        <key>CFBundleIconFile</key><string>gramwave.icns</string>
        <key>CFBundleName</key><string>Gramwave</string>
        <key>CFBundlePackageType</key><string>APPL</string>
        <key>CFBundleShortVersionString</key><string>#{version}</string>
        <key>CFBundleVersion</key><string>#{version}</string>
        <key>LSMinimumSystemVersion</key><string>15.0</string>
        <key>NSHighResolutionCapable</key><true/>
      </dict>
      </plist>
    XML
    iconset = buildpath/"gramwave.iconset"
    iconset.mkpath
    [16, 32, 128, 256, 512].each do |size|
      [[1, ""], [2, "@2x"]].each do |scale, suffix|
        pixels = (size * scale).to_s
        system "rsvg-convert", "-w", pixels, "-h", pixels, "-o", iconset/"icon_#{size}x#{size}#{suffix}.png",
               buildpath/"assets/gramwave.svg"
      end
    end
    (contents/"Resources").mkpath
    system "iconutil", "-c", "icns", "-o", contents/"Resources/gramwave.icns", iconset
    system "codesign", "--force", "--sign", "-", contents/"Frameworks/libtdjson.1.8.61.dylib"
    system "codesign", "--force", "--sign", "-", contents.parent
    (bin/"gramwave").write_exec_script executable
  end

  test do
    assert_equal "gramwave #{version}", shell_output("#{bin}/gramwave --version").strip
  end
end
