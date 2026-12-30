class Ffsop < Formula
  desc "Read-only, hardened macOS 1Password CLI (~30x faster than op) routed through inkan"
  homepage "https://github.com/NavistAuLabs/ffsop"
  url "https://github.com/NavistAuLabs/ffsop/releases/download/v0.1.0/ffsop-v0.1.0-src.tar.gz"
  version "0.1.0"
  sha256 "c10be92732768575727ed4cafe4a791bbfee6ffd3103e28d6a329cb9e7575dfb"
  license "MIT"

  depends_on :macos
  depends_on "go" => :build

  def install
    system "make"
    bin.install "ffsop"
  end

  test do
    assert_match "ffsop", shell_output("#{bin}/ffsop --help 2>&1", 2)
  end
end
