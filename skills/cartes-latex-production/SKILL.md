---
name: cartes-latex-production
description: Use this skill for the "Projet cartes LaTeX" to edit cards from local JPEG references, enforce spacing/colors/non-overlap rules, reuse prepared crops from Images/Calcul littéral, compile with tectonic, generate page previews, and self-correct with a robust retry flow when tool commands are aborted.
metadata:
  short-description: Workflow cartes LaTeX
---

# Cartes LaTeX Production

## When To Use

Use this skill when working on `/Users/alexandrejudet/Documents/Projet cartes LaTeX` for:

- card-by-card layout fixes
- spacing/typography/color fidelity against local captures
- replacement of embedded figures with local cropped images
- overlap prevention between content and footer icons/badges
- iterative compile + visual QA loops

## Required Workflow

1. Load only relevant snippets from `main.tex` and `cartes/*.tex`.
2. For difficult figures, prefer user-provided crops in `Images/Calcul littéral`.
3. Copy chosen images to `assets/crops/figures/` with simple ASCII filenames.
4. Edit via `apply_patch` (no broad rewrites unless requested).
5. Compile with:
   - `./.tools/tectonic --keep-logs --keep-intermediates main.tex`
6. Render previews with:
   - `scripts/render_previews.sh main.pdf /tmp/cards-previews`
7. Compare previews against local references in `Planches/` and user captures.
8. Self-correct until:
   - no text/image overlap
   - spacing is consistent
   - required colored annotations/bonus boxes are present
   - statement/correction conventions are respected

## QA Gates (Must Pass)

- Vertical spacing:
  - top area (title + optional "Voir")
  - body content area
  - footer reserve area
- No overlap:
  - text with calculator icon
  - text with clock + minutes
  - text with correction badge
- Color fidelity:
  - colored algebra terms
  - green bonus/explanation boxes on corrections when present in source
- Figure fidelity:
  - no accidental truncation (left/right/top/bottom)
  - keep intended labels visible (`x`, circled numbers, etc.)

## Anti-Disconnection / Abort Strategy

When terminal commands are frequently aborted:

1. Keep commands short and focused.
2. Limit output (`sed -n`, `rg -n`, targeted paths).
3. Retry the same command once.
4. If still aborted, switch to a smaller equivalent command.
5. Avoid chaining many operations in one command when unstable.
6. Keep checkpoints:
   - compile after each meaningful patch
   - do not stack large unverified edits

## References

For quick verification rules and common pitfalls, read:

- `references/qa-checklist.md`

