class Beachcomber < Formula
  desc "Daemon that caches shell environment state for instant prompt rendering"
  homepage "https://github.com/NavistAu/beachcomber"
  version "0.13.0"
  license "MIT"

  if Hardware::CPU.arm?
    url "https://github.com/NavistAu/beachcomber/releases/download/v0.13.0/beachcomber-v0.13.0-aarch64-apple-darwin.tar.gz"
    sha256 "3599da5ea0ad8271cbb8aadd64f99d55481f7a1b87d5812ccb64b15e91af66a3"
  else
    url "https://github.com/NavistAu/beachcomber/releases/download/v0.13.0/beachcomber-v0.13.0-x86_64-apple-darwin.tar.gz"
    sha256 "7cac4d9c43ace93ad3d2fdeed74fcd59e597caea1e9fe319e42de47fb1461a94"
  end

  def install
    bin.install "comb"
    lib.install "libbeachcomber.dylib"
  end

  test do
    assert_match "beachcomber", shell_output("#{bin}/comb --version")
  end
end
