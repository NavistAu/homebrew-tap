class Beachcomber < Formula
  desc "Daemon that caches shell environment state for instant prompt rendering"
  homepage "https://github.com/NavistAu/beachcomber"
  version "0.14.0"
  license "MIT"

  if Hardware::CPU.arm?
    url "https://github.com/NavistAu/beachcomber/releases/download/v0.14.0/beachcomber-v0.14.0-aarch64-apple-darwin.tar.gz"
    sha256 "04ee3b33b7ba289e1eb2092218afe594e2118c0a9312fcfaa2baf5f4fa35b429"
  else
    url "https://github.com/NavistAu/beachcomber/releases/download/v0.14.0/beachcomber-v0.14.0-x86_64-apple-darwin.tar.gz"
    sha256 "54d47a8b5df444f21367f13ae6b96056ca4bcffaa56c0e63c260726cdae492ce"
  end

  def install
    bin.install "comb"
    lib.install "libbeachcomber.dylib"
  end

  test do
    assert_match "beachcomber", shell_output("#{bin}/comb --version")
  end
end
