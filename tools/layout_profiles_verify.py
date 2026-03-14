#!/usr/bin/env python3
from __future__ import annotations
import argparse
import re
import subprocess
from pathlib import Path

PROFILE_STRUCT_TOKENS = [r"\begin{tabular}", r"\includegraphics", r"\begin{tcolorbox}", r"\CardSplit"]


def classify_card_block(block: str) -> str:
    if any(tok in block for tok in PROFILE_STRUCT_TOKENS):
        return "structure"
    qcount = len(re.findall(r"\\textbf\s*\{\d+\.", block))
    lcount = block.count('\\\\')
    if qcount > 5 or lcount > 18:
        return "dense"
    return "standard"


def extract_card_blocks(main_tex: str) -> list[str]:
    chunks = re.split(r"\\tcbitem", main_tex)
    blocks: list[str] = []
    for c in chunks[1:]:
        if re.search(r"\\Card(?:Manual|ManualColor|Color)?\{", c):
            blocks.append(c)
    return blocks


def parse_overfull(log_text: str):
    over_v = re.findall(r"Overfull \\vbox .* line (\d+)", log_text)
    over_h = re.findall(r"Overfull \\hbox .* lines (\d+)--\d+", log_text)
    over_v_unique = sorted({int(x) for x in over_v})
    over_h_unique = sorted({int(x) for x in over_h})
    return over_v_unique, over_h_unique


def capture_pages(root: Path, out_dir: Path):
    out_dir.mkdir(parents=True, exist_ok=True)
    pdf = root / "main.pdf"
    info = subprocess.check_output(["pdfinfo", str(pdf)], text=True)
    m = re.search(r"Pages:\s*(\d+)", info)
    if not m:
        return
    pages = int(m.group(1))
    for p in range(1, pages + 1):
        base = out_dir / f"page-{p}"
        subprocess.run(["pdftoppm", "-f", str(p), "-singlefile", "-png", str(pdf), str(base)], check=False)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=".")
    ap.add_argument("--compile", action="store_true")
    ap.add_argument("--capture-dir", default="/tmp/layout-profiles-verify")
    args = ap.parse_args()

    root = Path(args.root).resolve()
    main_tex_path = root / "main.tex"
    log_path = root / "main.log"

    if args.compile:
        subprocess.run([str(root / ".tools/tectonic"), "--keep-logs", "--keep-intermediates", "main.tex"], cwd=root, check=False)

    main_tex = main_tex_path.read_text(encoding="utf-8")
    log_text = log_path.read_text(encoding="utf-8") if log_path.exists() else ""

    blocks = extract_card_blocks(main_tex)
    profile_counts = {"standard": 0, "dense": 0, "structure": 0}
    for b in blocks:
        profile_counts[classify_card_block(b)] += 1

    over_v, over_h = parse_overfull(log_text)

    lines = main_tex.splitlines()
    title_over_h = 0
    for ln in over_h:
        if 1 <= ln <= len(lines):
            src = lines[ln - 1]
            if "\\CardTitle" in src:
                title_over_h += 1

    print("== Layout Profiles Verify ==")
    print(f"cards_total={len(blocks)} standard={profile_counts['standard']} dense={profile_counts['dense']} structure={profile_counts['structure']}")
    print(f"overfull_vbox={len(over_v)} overfull_hbox={len(over_h)} title_overfull_hbox={title_over_h}")

    capture_pages(root, Path(args.capture_dir))
    print(f"captures={args.capture_dir}")

    # Conditions globales de validation
    if len(over_v) == 0 and len(over_h) == 0 and title_over_h == 0:
        print("result=PASS")
        return 0

    print("result=FAIL")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
