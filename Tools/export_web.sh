#!/usr/bin/env bash
# Exports the Web build and one resource pack per act into one folder, ready to upload together.
# Usage: Tools/export_web.sh <output folder>   (e.g. release/web/v5)
# GODOT overrides the editor path.
set -euo pipefail

GODOT="${GODOT:-/home/jonas/Documents/Godot_v4.7.1-stable_linux.x86_64}"
OUTPUT="${1:?Pass the output folder, e.g. release/web/v5}"

cd "$(dirname "$0")/.."
mkdir -p "$OUTPUT"
OUTPUT="$(cd "$OUTPUT" && pwd)"

"$GODOT" --headless --path . --export-release "Web" "$OUTPUT/index.html"
"$GODOT" --headless --path . --script res://Tools/build_act_packs.gd -- "$OUTPUT"
