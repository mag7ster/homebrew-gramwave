class GramwaveTdlib < Formula
  desc "Telegram Database Library for Gramwave"
  homepage "https://core.telegram.org/tdlib"
  version "1.8.61"
  revision 5
  license "BSL-1.0"

  depends_on :linux
  depends_on "openssl@3"
  depends_on "zlib-ng-compat"
  keg_only "Gramwave requires this TDLib version"

  on_linux do
    on_intel do
      url "https://github.com/mag7ster/homebrew-gramwave/releases/download/tdlib-1.8.61-r4/gramwave-tdlib-1.8.61-linux-x86_64.tar.gz"
      sha256 "8800d4021aad2ea6d92b632866afe4cd0b896d718b1763e5bd8d788ec150ecc6"
    end
    on_arm do
      url "https://github.com/mag7ster/homebrew-gramwave/releases/download/tdlib-1.8.61-r4/gramwave-tdlib-1.8.61-linux-aarch64.tar.gz"
      sha256 "e078ec1044f65acc06ec2e18d780c7a69abc4a18cddb9fb7be665d8fa1b095bc"
    end
  end

  def install
    pkgshare.install "TDLib-LICENSE.txt"
    soname = "libtdjson.so.#{version}"
    lib.install soname
    lib.install_symlink soname => "libtdjson.so"
    odie "TDLib shared library is missing" unless (lib/"libtdjson.so.#{version}").file?
  end

  test do
    require "fiddle"
    require "json"
    tdlib = Fiddle.dlopen((lib/"libtdjson.so.#{version}").to_s)
    execute = Fiddle::Function.new(tdlib["td_execute"], [Fiddle::TYPE_VOIDP], Fiddle::TYPE_VOIDP)
    assert_equal version.to_s, JSON.parse(execute.call('{"@type":"getOption","name":"version"}').to_s)["value"]
  end
end
