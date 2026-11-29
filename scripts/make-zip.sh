#!/usr/bin/env bash
# Builds dist/ches27-185-artifact.zip: this repo plus the polyring and ppprt
# submodules at their pinned commits, with full git history. Fits the 20 MB
# upload limit by leaving ppprt/audits (upstream gnark's audit PDFs) out of
# ppprt's checkout; they stay in its history.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NAME=ches27-185-artifact
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

git clone -q --single-branch --recurse-submodules "$ROOT" "$STAGE/$NAME"
git -C "$STAGE/$NAME" remote set-url origin https://github.com/mistcash/ches27-185-artifact
git -C "$STAGE/$NAME/ppprt" sparse-checkout set --no-cone '/*' '!/audits/'

mkdir -p "$ROOT/dist"
rm -f "$ROOT/dist/$NAME.zip"
(cd "$STAGE" && zip -qr "$ROOT/dist/$NAME.zip" "$NAME")
du -h "$ROOT/dist/$NAME.zip"
size=$(wc -c <"$ROOT/dist/$NAME.zip")
if [ "$size" -gt 20000000 ]; then echo "zip is $size bytes, over the 20 MB upload limit" >&2; exit 1; fi
