class Shuhi < Formula
  desc "Least-privilege secret injector, trust review TUI, and leak auditor for AI agents"
  homepage "https://github.com/NavistAu/shuhi"
  version "0.1.0"
  license "MIT"

  depends_on "bash"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/NavistAu/shuhi/releases/download/v0.1.0/shuhi-v0.1.0-aarch64-apple-darwin.tar.gz"
      sha256 "4e591dc9c241f1b93881e6b178b9616a7d40a9335cc251ab6d416694cb0af60b"
    else
      url "https://github.com/NavistAu/shuhi/releases/download/v0.1.0/shuhi-v0.1.0-x86_64-apple-darwin.tar.gz"
      sha256 "9945b7657fa017120cbfaf26bd0891be1c14cc0e55c0a1019c3cebc9aec0ba4c"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/NavistAu/shuhi/releases/download/v0.1.0/shuhi-v0.1.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "ad42a55fe712551d6bb4d7a3f28705df16c9dbb318e4f2d0bafe563209703dc2"
    else
      url "https://github.com/NavistAu/shuhi/releases/download/v0.1.0/shuhi-v0.1.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "52262b46a036bdb41d01bc82c97f4502af32aff3f85c7f37f12dfef2288b2bd3"
    end
  end

  def install
    bin.install "shuhi"
  end

  test do
    assert_match "shuhi", shell_output("#{bin}/shuhi --version")
  end
end
