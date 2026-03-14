#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="$ROOT_DIR/cartes/cartes-config.tex"
BUILD_CMD=("$ROOT_DIR/.tools/tectonic" --keep-logs --keep-intermediates main.tex)

# Units are tenths of a point: 120 -> 12.0pt
MIN_TENTH="${1:-88}"
MAX_TENTH="${2:-120}"

if [[ ! -f "$CONFIG_FILE" ]]; then
  echo "Config file not found: $CONFIG_FILE" >&2
  exit 1
fi

set_body_font() {
  local size_tenth="$1"
  local size lead
  size="$(awk "BEGIN{printf \"%.1f\", ${size_tenth}/10}")"
  lead="$(awk "BEGIN{printf \"%.1f\", (${size_tenth}/10)*1.14}")"

  perl -0777 -i -pe '
    s/\\newcommand\{\\CardBodyFontStatement\}\{\\fontsize\{[0-9.]+\}\{[0-9.]+\}\\selectfont\}/\\newcommand{\\CardBodyFontStatement}{\\fontsize{'"$size"'}{'"$lead"'}\\selectfont}/g;
    s/\\newcommand\{\\CardBodyFontCorrection\}\{\\fontsize\{[0-9.]+\}\{[0-9.]+\}\\selectfont\}/\\newcommand{\\CardBodyFontCorrection}{\\fontsize{'"$size"'}{'"$lead"'}\\selectfont}/g;
  ' "$CONFIG_FILE"
}

fits_without_overfull() {
  local candidate="$1"
  set_body_font "$candidate"
  (
    cd "$ROOT_DIR"
    "${BUILD_CMD[@]}" >/tmp/layout_font_loop.log 2>&1
  ) || return 2

  # Strict acceptance: no overfull boxes at all.
  if rg -q 'Overfull \\[hv]box' "$ROOT_DIR/main.log"; then
    return 1
  fi
  return 0
}

if (( MIN_TENTH > MAX_TENTH )); then
  echo "Invalid range: min > max" >&2
  exit 1
fi

if ! fits_without_overfull "$MIN_TENTH"; then
  echo "Even minimum size $MIN_TENTH/10 pt overflows. Manual fixes needed." >&2
  exit 3
fi

if fits_without_overfull "$MAX_TENTH"; then
  BEST="$MAX_TENTH"
else
  lo="$MIN_TENTH"
  hi="$MAX_TENTH"
  while (( lo < hi )); do
    mid=$(((lo + hi + 1) / 2))
    if fits_without_overfull "$mid"; then
      lo="$mid"
    else
      hi=$((mid - 1))
    fi
  done
  BEST="$lo"
fi

set_body_font "$BEST"
(
  cd "$ROOT_DIR"
  "${BUILD_CMD[@]}" >/tmp/layout_font_loop_final.log 2>&1
)

BEST_SIZE="$(awk "BEGIN{printf \"%.1f\", ${BEST}/10}")"
echo "Best safe body size: ${BEST_SIZE}pt (statement/correction), no Overfull boxes."
