#!/usr/bin/env python3
"""The Homebrew cask smoke lived in tap.yml, which called a missing macos-runner action.

That caller was removed rather than retargeted. This check keeps it gone.
The cask postflight still cannot carry a token in an env hash (brew style).
"""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def fail(message: str) -> None:
    print(message, file=sys.stderr)
    raise SystemExit(1)


def main() -> None:
    if (ROOT / ".github/workflows/tap.yml").exists():
        fail("tap.yml is back; the shared macos-runner caller was removed")
    cask = (ROOT / "scripts/cask.sh").read_text(encoding="utf-8")
    postflight = cask.split("postflight_steps", 1)[-1].split("uninstall_postflight", 1)[0]
    if "\n    env:" in postflight or "\n      env:" in postflight:
        fail("the cask postflight cannot carry the token; brew style allows only a literal env hash")
    print("cask-smoke: ok")


if __name__ == "__main__":
    main()
