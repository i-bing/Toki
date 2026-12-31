#!/usr/bin/env python3
"""Render GitHub Release notes (English top, Chinese bottom) for a given Toki version from CHANGELOG.md."""

import os
import re
import sys


def build_release_notes(version: str, prev_tag: str = "", changelog_path: str = "CHANGELOG.md") -> str:
    ver = version.lstrip("vV")
    en_notes = ""
    zh_notes = ""

    if os.path.exists(changelog_path):
        with open(changelog_path, "r", encoding="utf-8") as fh:
            text = fh.read()
        pattern = rf"^## \[v?{re.escape(ver)}\][^\n]*\n(.*?)(?=^## \[|\Z)"
        match = re.search(pattern, text, flags=re.M | re.S)
        if match:
            raw_section = match.group(1).strip()
            raw_section = re.sub(r"\n---\s*\Z", "", raw_section).strip()
            if "<!-- zh -->" in raw_section:
                parts = raw_section.split("<!-- zh -->", 1)
                en_notes = parts[0].strip()
                zh_notes = parts[1].strip()
            else:
                en_notes = raw_section

    en_install = f"""### Installation

```bash
brew install --cask i-bing/tap/toki   # or: brew upgrade --cask toki
```
Or download `Toki-v{ver}-macos-arm64.dmg` below and drag `Toki.app` into `Applications` (if macOS Gatekeeper prompts on first launch, run `xattr -cr /Applications/Toki.app` once)."""

    zh_install = f"""### 安装与升级

```bash
brew install --cask i-bing/tap/toki   # 升级已有版本：brew upgrade --cask toki
```
或下载下方 `Toki-v{ver}-macos-arm64.dmg` 将 `Toki.app` 拖入 `Applications`（首次打开若遇拦截提示，终端执行一次 `xattr -cr /Applications/Toki.app` 即可）。"""

    blocks = []
    if en_notes:
        blocks.append(en_notes)
    blocks.append(en_install)
    blocks.append("---")
    if zh_notes:
        blocks.append(zh_notes)
    blocks.append(zh_install)

    if prev_tag:
        blocks.append(f"**Full Changelog**: https://github.com/i-bing/Toki/compare/{prev_tag}...v{ver}")

    return "\n\n".join(blocks) + "\n"


def main() -> None:
    if len(sys.argv) < 2:
        sys.exit("Usage: extract_release_notes.py <version> [prev_tag]")
    version = sys.argv[1]
    prev_tag = sys.argv[2] if len(sys.argv) >= 3 else ""
    sys.stdout.write(build_release_notes(version, prev_tag))


if __name__ == "__main__":
    main()
