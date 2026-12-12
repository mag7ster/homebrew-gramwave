class GramwaveTdlib < Formula
  desc "Telegram Database Library for Gramwave"
  homepage "https://core.telegram.org/tdlib"
  version "1.8.61"
  revision 4
  license "BSL-1.0"

  depends_on :linux
  depends_on "openssl@3"
  depends_on "zlib-ng-compat"
  keg_only "Gramwave requires this TDLib version"

  on_linux do
    on_intel do
      url "@BASE@/gramwave-tdlib-1.8.61-linux-x86_64.tar.gz"
      sha256 "@X64@"
    end
    on_arm do
      url "@BASE@/gramwave-tdlib-1.8.61-linux-aarch64.tar.gz"
      sha256 "@ARM@"
    end
  end

  def install
    lib.install Dir["lib/libtdjson.so*"]
    assert_path_exists lib/"libtdjson.so.#{version}"
  end

  test do
    require "fiddle"
    require "json"
    tdlib = Fiddle.dlopen((lib/"libtdjson.so.#{version}").to_s)
    execute = Fiddle::Function.new(tdlib["td_execute"], [Fiddle::TYPE_VOIDP], Fiddle::TYPE_VOIDP)
    assert_equal version.to_s, JSON.parse(execute.call('{"@type":"getOption","name":"version"}').to_s)["value"]
  end
end
