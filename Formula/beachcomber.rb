class Beachcomber < Formula
  desc "Daemon that caches shell environment state for instant prompt rendering"
  homepage "https://github.com/NavistAu/beachcomber"
  version "0.12.0"
  license "MIT"

  if Hardware::CPU.arm?
    url "https://github.com/NavistAu/beachcomber/releases/download/v0.12.0/beachcomber-v0.12.0-aarch64-apple-darwin.tar.gz"
    sha256 "b4b1f37bac0c54eac8ba2f0210872456349fbb7164ddbe7d30a0095445097442"
  else
    url "https://github.com/NavistAu/beachcomber/releases/download/v0.12.0/beachcomber-v0.12.0-x86_64-apple-darwin.tar.gz"
    sha256 "7f0e4e564a1a0e1810c44f703994dc8fb6e9e2e7064cad4aa96aa46b79570983"
  end

  def install
    bin.install "comb"
    lib.install "libbeachcomber.dylib"
  end

  test do
    assert_match "beachcomber", shell_output("#{bin}/comb --version")
  end
end
