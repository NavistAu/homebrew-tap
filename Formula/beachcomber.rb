class Beachcomber < Formula
  desc "Daemon that caches shell environment state for instant prompt rendering"
  homepage "https://github.com/NavistAu/beachcomber"
  version "0.12.1"
  license "MIT"

  if Hardware::CPU.arm?
    url "https://github.com/NavistAu/beachcomber/releases/download/v0.12.1/beachcomber-v0.12.1-aarch64-apple-darwin.tar.gz"
    sha256 "7cea9987d3877006a90031131ccffbece8c3a9572e5e8af9b5bb62369c4bbc30"
  else
    url "https://github.com/NavistAu/beachcomber/releases/download/v0.12.1/beachcomber-v0.12.1-x86_64-apple-darwin.tar.gz"
    sha256 "55b68e3e570106dae3c1fcb653a84e09eeee1220587932edb2c0877f5a04b309"
  end

  def install
    bin.install "comb"
    lib.install "libbeachcomber.dylib"
  end

  test do
    assert_match "beachcomber", shell_output("#{bin}/comb --version")
  end
end
