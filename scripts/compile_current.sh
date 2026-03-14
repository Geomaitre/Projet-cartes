#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
EXPECTED_ROOT="/Users/alexandrejudet/Documents/Projet cartes LaTeX"

if [[ "$ROOT_DIR" != "$EXPECTED_ROOT" ]]; then
  echo "[ERREUR] Mauvais projet."
  echo "  attendu : $EXPECTED_ROOT"
  echo "  courant : $ROOT_DIR"
  exit 1
fi

if [[ ! -f "$ROOT_DIR/main.tex" ]]; then
  echo "[ERREUR] main.tex introuvable dans $ROOT_DIR"
  exit 1
fi

echo "[OK] Compilation du projet: $ROOT_DIR"
cd "$ROOT_DIR"
"$ROOT_DIR/.tools/tectonic" --keep-logs --keep-intermediates main.tex
