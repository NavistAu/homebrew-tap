#!/usr/bin/env python3
"""Sync Homebrew formulas from public GitHub Releases (zero-secret pull model).

Reads each tracked repo's latest GitHub Release and its SHA256SUMS asset,
validates every version tag and checksum, and writes Formula/<name>.rb when
a newer release is available.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
FORMULA_DIR = ROOT / "Formula"

TAG_RE = re.compile(r"^v[0-9]+\.[0-9]+\.[0-9]+(?:[-.][0-9A-Za-z.]+)?$")
SHA256_RE = re.compile(r"^[0-9a-f]{64}$")
VERSION_LINE_RE = re.compile(r'^\s*version\s+"([^"]+)"\s*$', re.MULTILINE)


def github_get(url: str, accept: str = "application/vnd.github+json") -> bytes:
    headers = {
        "User-Agent": "NavistAu-homebrew-tap-sync",
        "Accept": accept,
    }
    token = os.environ.get("GITHUB_TOKEN")
    if token:
        headers["Authorization"] = f"Bearer {token}"
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req, timeout=30) as resp:
        return resp.read()


def parse_sha256sums(text: str) -> dict[str, str]:
    sums: dict[str, str] = {}
    for raw in text.splitlines():
        line = raw.strip()
        if not line:
            continue
        parts = line.split()
        if len(parts) < 2:
            continue
        digest, name = parts[0].lower(), parts[-1].lstrip("*")
        if not SHA256_RE.match(digest):
            continue
        sums[Path(name).name] = digest
    return sums


def render_shuhi(version: str, tag: str, sums: dict[str, str]) -> str:
    mac_arm = sums[f"shuhi-{tag}-aarch64-apple-darwin.tar.gz"]
    mac_x86 = sums[f"shuhi-{tag}-x86_64-apple-darwin.tar.gz"]
    lin_arm = sums[f"shuhi-{tag}-aarch64-unknown-linux-gnu.tar.gz"]
    lin_x86 = sums[f"shuhi-{tag}-x86_64-unknown-linux-gnu.tar.gz"]
    return f"""class Shuhi < Formula
  desc "Least-privilege secret injector, trust review TUI, and leak auditor for AI agents"
  homepage "https://github.com/NavistAu/shuhi"
  version "{version}"
  license "MIT"

  depends_on "bash"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/NavistAu/shuhi/releases/download/{tag}/shuhi-{tag}-aarch64-apple-darwin.tar.gz"
      sha256 "{mac_arm}"
    else
      url "https://github.com/NavistAu/shuhi/releases/download/{tag}/shuhi-{tag}-x86_64-apple-darwin.tar.gz"
      sha256 "{mac_x86}"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/NavistAu/shuhi/releases/download/{tag}/shuhi-{tag}-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "{lin_arm}"
    else
      url "https://github.com/NavistAu/shuhi/releases/download/{tag}/shuhi-{tag}-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "{lin_x86}"
    end
  end

  def install
    bin.install "shuhi"
  end

  test do
    assert_match "shuhi", shell_output("#{{bin}}/shuhi --version")
  end
end
"""


def render_inkan(version: str, tag: str, sums: dict[str, str]) -> str:
    src_sha = sums[f"inkan-{tag}-src.tar.gz"]
    return f"""class Inkan < Formula
  desc "Purpose-built macOS Touch ID approval UI for AI agents"
  homepage "https://github.com/NavistAu/inkan"
  url "https://github.com/NavistAu/inkan/releases/download/{tag}/inkan-{tag}-src.tar.gz"
  version "{version}"
  sha256 "{src_sha}"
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
    assert_match "inkan", shell_output("#{{bin}}/inkan --help 2>&1", 2)
  end
end
"""


def render_daihitsu(version: str, tag: str, sums: dict[str, str]) -> str:
    mac_arm = sums[f"daihitsu-{tag}-darwin-arm64.tar.gz"]
    lin_amd = sums[f"daihitsu-{tag}-linux-amd64.tar.gz"]
    return f"""class Daihitsu < Formula
  desc "USB HID hardware keyboard dongle CLI (hitsu) for isolated consoles"
  homepage "https://github.com/NavistAuLabs/daihitsu"
  version "{version}"
  license :cannot_represent

  depends_on "libusb"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/NavistAuLabs/daihitsu/releases/download/{tag}/daihitsu-{tag}-darwin-arm64.tar.gz"
    sha256 "{mac_arm}"
  end

  on_linux do
    depends_on arch: :x86_64
    url "https://github.com/NavistAuLabs/daihitsu/releases/download/{tag}/daihitsu-{tag}-linux-amd64.tar.gz"
    sha256 "{lin_amd}"
  end

  def install
    bin.install "hitsu"
  end

  test do
    assert_match "hitsu", shell_output("#{{bin}}/hitsu --help 2>&1", 2)
  end
end
"""


def render_ffsop(version: str, tag: str, sums: dict[str, str]) -> str:
    src_sha = sums[f"ffsop-{tag}-src.tar.gz"]
    return f"""class Ffsop < Formula
  desc "Read-only, hardened macOS 1Password CLI (~30x faster than op) routed through inkan"
  homepage "https://github.com/NavistAuLabs/ffsop"
  url "https://github.com/NavistAuLabs/ffsop/releases/download/{tag}/ffsop-{tag}-src.tar.gz"
  version "{version}"
  sha256 "{src_sha}"
  license "MIT"

  depends_on :macos
  depends_on "go" => :build

  def install
    system "make"
    bin.install "ffsop"
  end

  test do
    assert_match "ffsop", shell_output("#{{bin}}/ffsop --help 2>&1", 2)
  end
end
"""


FORMULAS: dict[str, dict[str, Any]] = {
    "shuhi": {
        "repo": "NavistAu/shuhi",
        "assets": lambda tag: [
            f"shuhi-{tag}-aarch64-apple-darwin.tar.gz",
            f"shuhi-{tag}-x86_64-apple-darwin.tar.gz",
            f"shuhi-{tag}-aarch64-unknown-linux-gnu.tar.gz",
            f"shuhi-{tag}-x86_64-unknown-linux-gnu.tar.gz",
        ],
        "render": render_shuhi,
    },
    "inkan": {
        "repo": "NavistAu/inkan",
        "assets": lambda tag: [f"inkan-{tag}-src.tar.gz"],
        "render": render_inkan,
    },
    "daihitsu": {
        "repo": "NavistAuLabs/daihitsu",
        "assets": lambda tag: [
            f"daihitsu-{tag}-darwin-arm64.tar.gz",
            f"daihitsu-{tag}-linux-amd64.tar.gz",
        ],
        "render": render_daihitsu,
    },
    "ffsop": {
        "repo": "NavistAuLabs/ffsop",
        "assets": lambda tag: [f"ffsop-{tag}-src.tar.gz"],
        "render": render_ffsop,
    },
}


def current_version(formula_path: Path) -> str | None:
    if not formula_path.exists():
        return None
    m = VERSION_LINE_RE.search(formula_path.read_text(encoding="utf-8"))
    return m.group(1) if m else None


def sync_one(name: str, cfg: dict[str, Any], dry_run: bool) -> bool:
    repo = cfg["repo"]
    api_url = f"https://api.github.com/repos/{repo}/releases/latest"
    try:
        release = json.loads(github_get(api_url).decode("utf-8"))
    except urllib.error.HTTPError as e:
        if e.code == 404:
            print(f"skip {name}: no public release yet on {repo}")
            return False
        raise

    tag = release.get("tag_name", "")
    if not TAG_RE.match(tag):
        raise ValueError(f"{name}: unexpected tag_name {tag!r} from {repo}")
    version = tag[1:]

    formula_path = FORMULA_DIR / f"{name}.rb"
    existing = current_version(formula_path)
    if existing == version:
        print(f"up-to-date {name}: {version}")
        return False

    assets = {a["name"]: a["browser_download_url"] for a in release.get("assets", [])}
    if "SHA256SUMS" not in assets:
        print(f"skip {name} {tag}: release has no SHA256SUMS asset yet")
        return False

    required = cfg["assets"](tag)
    missing_assets = [a for a in required if a not in assets]
    if missing_assets:
        print(f"skip {name} {tag}: missing release assets {missing_assets}")
        return False

    sums_text = github_get(assets["SHA256SUMS"], accept="application/octet-stream").decode("utf-8")
    sums = parse_sha256sums(sums_text)
    missing_sums = [a for a in required if a not in sums]
    if missing_sums:
        raise ValueError(f"{name} {tag}: SHA256SUMS missing entries for {missing_sums}")

    rendered = cfg["render"](version, tag, sums)
    if dry_run:
        print(f"would update {name}: {existing or 'none'} -> {version}")
        return True

    formula_path.write_text(rendered, encoding="utf-8")
    print(f"updated {name}: {existing or 'none'} -> {version}")
    return True


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--formula", default="", help="Sync only this formula name")
    ap.add_argument("--dry-run", action="store_true", help="Do not write Formula files")
    args = ap.parse_args()

    targets = [args.formula] if args.formula else list(FORMULAS.keys())
    for name in targets:
        if name not in FORMULAS:
            print(f"unknown formula: {name}", file=sys.stderr)
            return 2

    changed = False
    for name in targets:
        changed |= sync_one(name, FORMULAS[name], args.dry_run)

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
