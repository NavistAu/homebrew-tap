class Beachcomber < Formula
  desc "Daemon that caches shell environment state for instant prompt rendering"
  homepage "https://github.com/NavistAu/beachcomber"
  version "0.15.0"
  license "MIT"

  if Hardware::CPU.arm?
    url "https://github.com/NavistAu/beachcomber/releases/download/v0.15.0/beachcomber-v0.15.0-aarch64-apple-darwin.tar.gz"
    sha256 "460ba090ea9216dacbc8c98c294f90f1b975d1198dfbdc060360cdd32bc7367b"
  else
    url "https://github.com/NavistAu/beachcomber/releases/download/v0.15.0/beachcomber-v0.15.0-x86_64-apple-darwin.tar.gz"
    sha256 "08c6f9ca1f4a5174307d542ef948db80ec82fe4e417236af32d790f955343d76"
  end

  def install
    bin.install "comb"
    bin.install "comb-ditty"
    lib.install "libbeachcomber.dylib"
  end

  test do
    assert_match "beachcomber", shell_output("#{bin}/comb --version")
    assert_match "comb-ditty", shell_output("#{bin}/comb-ditty --version")
  end
end
