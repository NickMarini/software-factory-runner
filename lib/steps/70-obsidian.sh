#!/bin/bash
# Obsidian: a free app for reading and writing the project's notes (the notes/ folder). Optional.
#   70-obsidian.sh <slug>
set -eu
. "$(cd "$(dirname "$0")/.." && pwd)/common.sh"
SLUG="$1"; . "$SF_PROJECTS/$SLUG.env"
if [ -d "/Applications/Obsidian.app" ]; then ok "Obsidian (already installed)"
else brew install --cask obsidian >/dev/null && ok "Obsidian installed"; fi
open -a Obsidian "$WORKSPACE/notes" 2>/dev/null || true
echo "In Obsidian: 'Open folder as vault' and choose $WORKSPACE/notes (start at Home)."
