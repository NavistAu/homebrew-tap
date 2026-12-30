class Daihitsu < Formula
  desc "USB HID hardware keyboard dongle CLI (hitsu) for isolated consoles"
  homepage "https://github.com/NavistAuLabs/daihitsu"
  version "0.1.0"
  license :cannot_represent

  depends_on "libusb"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/NavistAuLabs/daihitsu/releases/download/v0.1.0/daihitsu-v0.1.0-darwin-arm64.tar.gz"
    sha256 "56162fbff1ae0b8949b21d831ea6eb783ea02a1456e6a20d31fe2f25df0c88b4"
  end

  on_linux do
    depends_on arch: :x86_64
    url "https://github.com/NavistAuLabs/daihitsu/releases/download/v0.1.0/daihitsu-v0.1.0-linux-amd64.tar.gz"
    sha256 "5eb57fc9907dad5d9640ee514473c5874cf9ef567c1dd43325d1108060b40aa6"
  end

  def install
    bin.install "hitsu"
  end

  test do
    assert_match "hitsu", shell_output("#{bin}/hitsu --help 2>&1", 2)
  end
end
