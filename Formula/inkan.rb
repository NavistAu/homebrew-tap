class Inkan < Formula
  desc "Purpose-built macOS Touch ID approval UI for AI agents"
  homepage "https://github.com/NavistAu/inkan"
  url "https://github.com/NavistAu/inkan/releases/download/v0.1.0/inkan-v0.1.0-src.tar.gz"
  version "0.1.0"
  sha256 "ace5194877cee085dd8f7be6ae7887d64e62d734c7a52e54a66d15de62f33f50"
  license :cannot_represent

  depends_on :macos
  depends_on "go" => :build

  def install
    system "make"
    system "make", "op"
    prefix.install "build/Inkan.app"
    bin.install_symlink prefix/"Inkan.app/Contents/MacOS/inkan"
    bin.install "build/inkan-op"
    bin.install "build/inkan-op-sdk"
  end

  test do
    assert_match "inkan", shell_output("#{bin}/inkan --help 2>&1", 2)
  end
end
