class Beachcomber < Formula
  desc "Daemon that caches shell environment state for instant prompt rendering"
  homepage "https://github.com/NavistAu/beachcomber"
  version "0.11.0"
  license "MIT"

  if Hardware::CPU.arm?
    url "https://github.com/NavistAu/beachcomber/releases/download/v0.11.0/beachcomber-v0.11.0-aarch64-apple-darwin.tar.gz"
    sha256 "7bf9682327c85b556e186748f7edbbbd4d3b2e66c89d84cd09741f60e51235cf"
  else
    url "https://github.com/NavistAu/beachcomber/releases/download/v0.11.0/beachcomber-v0.11.0-x86_64-apple-darwin.tar.gz"
    sha256 "3492dd778d139b90cf881b0d715eb38484fd9b106008da82a5c5710df94540ae"
  end

  def install
    bin.install "comb"
    lib.install "libbeachcomber.dylib"
  end

  test do
    assert_match "beachcomber", shell_output("#{bin}/comb --version")
  end
end
