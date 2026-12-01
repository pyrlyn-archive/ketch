#!/bin/sh
# Copyright (c) 2026 Ivan Tugay
# SPDX-License-Identifier: GPL-3.0-or-later
# Licensed under GPL-3.0 or later; see https://www.gnu.org/licenses/gpl-3.0.html

# The macOS app's releases share this repository with the CLI's, and the
# CLI's installers follow /releases/latest. This holds both sides apart.
# The former release-apple-desktop.yml and sync-docs.yml callers were removed
# because they referenced reusable workflows that no longer exist in pyrlyn/ci.
set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

fail() {
    echo "desktop-release: $*" >&2
    exit 1
}
need() {
    grep -q -- "$2" "$1" || fail "$(basename "$1") is missing $3"
}

[ ! -f .github/workflows/release-apple-desktop.yml ] \
    || fail "release-apple-desktop.yml is back; the shared caller was removed"
[ ! -f .github/workflows/sync-docs.yml ] \
    || fail "sync-docs.yml is back; the shared caller was removed"
[ ! -f .github/workflows/bump.yml ] \
    || fail "bump.yml is back; the shared caller was removed"

need desktop/cliff.toml 'tag_pattern = "^desktop-v\[0-9\]' 'the anchored desktop-v tag pattern'
need cliff.toml 'tag_pattern = "^v\[0-9\]' 'an anchored tag_pattern (git-cliff matches anywhere in the name)'
need release-plz.toml 'git_tag_name = "v{{ version }}"' 'the v-only tag release-plz anchors'
need scripts/release.sh 'refs/tags/v$current' 'the exact v tag lookup'
need tests/crate-version.sh "git tag --list 'v\[0-9\]\*'" 'the v-only tag listing'
if out="$(bash scripts/tap-release-version.sh desktop-v1.0.0 2>&1)"; then
    fail "tap-release-version.sh took desktop-v1.0.0 as a CLI version: $out"
fi
# The CLI's installers resolve /releases/latest, which make_latest=false keeps
# on the CLI.
need install.sh 'releases/latest' '/releases/latest'
need install.ps1 'releases/latest' '/releases/latest'
need crates/ketch-core/src/source/github.rs '"/releases/latest"' '/releases/latest'
if [ -f .github/workflows/release.yml ] && grep -q 'desktop' .github/workflows/release.yml; then
    fail "a CLI release workflow mentions the desktop app"
fi

echo "desktop-release: ok"
