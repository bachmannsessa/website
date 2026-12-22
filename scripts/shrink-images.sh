#!/usr/bin/env bash
# Shrink photos before adding them to assets/images/.
#
#   scripts/shrink-images.sh foto1.jpg foto2.jpg ...      # files
#   scripts/shrink-images.sh assets/images/allgemein      # all images in a folder (recursive)
#
# - long side max. 2400 px (smaller images stay as they are)
# - turns the photo upright (phone rotation info) and removes metadata (incl. GPS position)
# - JPEG quality 85
# Files are changed in place, so keep the originals elsewhere if you need them.
# Requires ImageMagick 7 (`magick`).
set -euo pipefail

MAX=${MAX:-2400}
QUALITY=${QUALITY:-85}

[ $# -gt 0 ] || { sed -n '2,11p' "$0"; exit 1; }
command -v magick >/dev/null || { echo "ImageMagick (magick) not found" >&2; exit 1; }

shrink() {
  local f=$1 before after
  before=$(du -h "$f" | cut -f1)
  magick -quiet "$f" -auto-orient -resize "${MAX}x${MAX}>" -strip -quality "$QUALITY" "$f"
  after=$(du -h "$f" | cut -f1)
  printf '%-60s %6s -> %6s  (%s)\n' "$f" "$before" "$after" "$(magick identify -format '%wx%h' "$f")"
}

for arg in "$@"; do
  if [ -d "$arg" ]; then
    while IFS= read -r -d '' f; do shrink "$f"; done \
      < <(find "$arg" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) -print0)
  else
    shrink "$arg"
  fi
done
