# Review Response: Proposed Figure 2 (Seed-1000 Panel C & Layout Polish, Codex)

Reviewer: Codex (`codex/gpt-6.2-sol`, high, `profile=Advisor - Codex`, archived agent `888ae656-ccf2-47e7-9994-4989077ddb89`).
Handoff: `artifact/handoff/20261210-1942_codex_figure2_seed1000_review.md`.

## Verdict

**Approve with minor revisions.** The seed-1000 data reproduce byte for byte, all five requested updates are present, and protected active Figure 2 files match HEAD.

## Verified

- Archive SHA-256 matches `package_commit.txt`; `panelC_proposed/coordinates.csv` and `marginals.csv` reproduced byte for byte with GeneralDualSimplex 0.47.0 (`337174d007a9205e0fc6368ead65c7e265eae340`).
- All 7,968 SVG dots and 18 triangle corners match the CSV at SVG precision; `figure2-proposed.png` matches a fresh 600 dpi SVG render pixel for pixel.
- `A_factorization_box` and `B_header_box` both span `43.5–136.5 mm`, fonts are within `5–8 pt`, `ψ₃`/`φ₃` clear plane borders by `~1.82 mm`, Panel D uses `1.55 mm` cells in a `25.5 mm` Estimate frame without factor text labels, and Inkscape reports zero text overlap or overflow.

## Minor revisions (all applied)

1. Rounded upper bounds up in `caption_notes_proposed.md:16` (`σ₄ ≤ 4.26e-16`, Uniform relative marginal error `≤ 2.16e-12`, Random `≤ 3.30e-13`).
2. Qualified Uniform and Expression agreement with `figure/fig2/panelC/coordinates.csv` as numerical precision (`2.03e-15` and `1.06e-15`) in `caption_notes_proposed.md:15`.
3. Updated `make_fig2_proposed.py:10` docstring to reference `figure/fig2/panelC_proposed/coordinates.csv`.
