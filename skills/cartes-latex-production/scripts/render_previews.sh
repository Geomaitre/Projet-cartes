#!/usr/bin/env bash
set -euo pipefail

PDF_PATH="${1:-main.pdf}"
OUT_DIR="${2:-/tmp/cards-previews}"

mkdir -p "$OUT_DIR"

if [[ ! -f "$PDF_PATH" ]]; then
  echo "PDF not found: $PDF_PATH" >&2
  exit 1
fi

rm -f "$OUT_DIR"/page-*.png "$OUT_DIR"/page*.png 2>/dev/null || true

if command -v pdftoppm >/dev/null 2>&1; then
  pdftoppm -png -rx 180 -ry 180 "$PDF_PATH" "$OUT_DIR/page"
elif command -v magick >/dev/null 2>&1; then
  magick -density 180 "$PDF_PATH" "$OUT_DIR/page-%03d.png"
else
  echo "Missing tool: install poppler (pdftoppm) or imagemagick (magick)." >&2
  exit 1
fi

echo "Preview images written to: $OUT_DIR"
ls -1 "$OUT_DIR" | sed -n '1,40p'

