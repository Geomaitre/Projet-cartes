# QA Checklist - Cartes LaTeX

## Visual checks per card

- Title line does not touch frame.
- "Voir ..." (if present) stays on one line and has breathing space above/below.
- Body text is not glued to title area.
- Body text does not collide with footer area.
- No overlap with:
  - calculator icon
  - clock icon and `x min`
  - prerequisites text
  - correction badge
- Inserted images are not truncated unexpectedly.
- Statement/correction conventions are respected.

## Color checks

- Required pedagogical colors are preserved (especially in corrections).
- Green explanatory callouts are present where source cards include them.

## Crop checks

- Prefer user crops from `Images/Calcul littéral`.
- Keep source labels and symbols fully visible.
- Avoid including unrelated neighboring text/borders.

## Stability checks

- If command output is large, narrow the file/line range.
- Retry once on abort, then split the command.
- Compile often to keep small validated checkpoints.

