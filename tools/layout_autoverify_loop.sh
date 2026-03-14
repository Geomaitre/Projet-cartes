#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-$PWD}"
MAX_ITERS="${MAX_ITERS:-6}"
OUT_DIR="${OUT_DIR:-/tmp/layout-autoverify}"
mkdir -p "$OUT_DIR"

iter=1
while [ "$iter" -le "$MAX_ITERS" ]; do
  echo "[verify] iteration ${iter}/${MAX_ITERS}"

  (cd "$ROOT" && ./.tools/tectonic --keep-logs --keep-intermediates main.tex >/tmp/layout-tectonic.log 2>&1 || true)

  LOG="$ROOT/main.log"
  if [ ! -f "$LOG" ]; then
    echo "[verify] missing main.log"
    exit 2
  fi

  over_v=$(rg -n "Overfull \\\\vbox" "$LOG" | wc -l | tr -d ' ')
  over_h=$(rg -n "Overfull \\\\hbox" "$LOG" | wc -l | tr -d ' ')

  echo "[verify] overfull_vbox=${over_v} overfull_hbox=${over_h}"

  pages=$(pdfinfo "$ROOT/main.pdf" | awk -F: '/Pages/{gsub(/ /,"",$2); print $2}')
  if [ -n "${pages:-}" ]; then
    for p in $(seq 1 "$pages"); do
      pdftoppm -f "$p" -singlefile -png "$ROOT/main.pdf" "$OUT_DIR/page-${p}-iter-${iter}" >/dev/null 2>&1 || true
    done
  fi

  if [ "$over_v" -eq 0 ] && [ "$over_h" -eq 0 ]; then
    echo "[verify] PASS: no overfull boxes"
    exit 0
  fi

  iter=$((iter+1))
done

echo "[verify] FAIL after ${MAX_ITERS} iterations"
exit 1
