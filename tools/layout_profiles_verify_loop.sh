#!/usr/bin/env bash
set -euo pipefail
ROOT="${1:-$PWD}"
MAX_ITERS="${MAX_ITERS:-5}"
OUT_BASE="${OUT_BASE:-/tmp/layout-profiles-loop}"

iter=1
while [ "$iter" -le "$MAX_ITERS" ]; do
  out_dir="${OUT_BASE}/iter-${iter}"
  echo "[profiles-loop] iteration ${iter}/${MAX_ITERS}"
  if python3 "$ROOT/tools/layout_profiles_verify.py" --root "$ROOT" --compile --capture-dir "$out_dir"; then
    echo "[profiles-loop] PASS"
    exit 0
  fi
  iter=$((iter+1))
done

echo "[profiles-loop] FAIL after ${MAX_ITERS} iterations"
exit 1
