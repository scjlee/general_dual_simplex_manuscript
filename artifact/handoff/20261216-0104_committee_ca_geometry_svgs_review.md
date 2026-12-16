# Committee Review: Rendered CA Geometry Schematics (`fig0`–`fig4`), Generators, and Slide Text

- **Recipients:** Committee — Claude Opus 5.5 (`high`, profile `Advisor - Claude`) and Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with user model override `codex/gpt-6.3-astra`).
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_f1fc0452fbbda285`
- **Role:** Read-only committee audit. Do NOT run any experiments, scripts, or computations. Do NOT edit, create, or delete any files. Do NOT write code.

---

## 1. Context & User Requirements Implemented

Following the prior committee consensus (`artifact/handoff/20261216-0024_committee_housetask_schematic_review_response.md`), the user requested editable SVGs + 600-dpi PNGs (no PDFs) under `figure/extra/ca_geometry/` with four specific user refinements:

1. **Schematic only (no slide titles, right-side boxes, legends, or footnotes inside the SVGs/PNGs):** All slide text was saved separately in `figure/extra/ca_geometry/slide_text.md` for editing in LibreOffice.
2. **No white hollow circles at ray endpoints** (user felt they looked like data points) → replaced with small green arrowheads on the two dashed projection rays in `fig1_cone`.
3. **Color association:** Purple (`#7b2d8e`) for the simplex plane and plane normal ray; green (`#237338`) for the task data points and weighted-center ray; merged purple + green dashed ray and split diamond for `√c` on `fig3`–`fig4`.
4. **No perpendicular (`90°`) marker on any figure** (user found it confusing in oblique 3D) AND **add `fig0` without projection rays** so the user can use `fig0` as the starter slide and `fig1` as the transition.

---

## 2. Files to Inspect (Read-Only)

Please visually inspect **all 5 rendered 600-dpi PNGs**:
- `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/extra/ca_geometry/fig0_cone.png`
- `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/extra/ca_geometry/fig1_cone.png`
- `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/extra/ca_geometry/fig2_simplex.png`
- `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/extra/ca_geometry/fig3_stretched.png`
- `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/extra/ca_geometry/fig4_weighted.png`

And audit the source files (read-only; do NOT execute scripts):
- `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/extra/ca_geometry/make_fig1_cone.py`
- `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/extra/ca_geometry/make_figs_2_3_4.py`
- `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/extra/ca_geometry/input_data.json`
- `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/extra/ca_geometry/slide_text.md`
- `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/extra/ca_geometry/package_commit.txt`
- Optional quick check of generated SVG structure (`fig0_cone.svg` .. `fig4_weighted.svg`) against `AGENTS.md` SVG conventions (mm `viewBox`, Inkscape layers, readable IDs, real Liberation Sans/Arial text, explicit `x`/`y` on `<text>` and `sodipodi:role="line"` tspans).

---

## 3. Audit Checklist & Questions

Please check and report concisely on:

1. **Mathematics & 3D Geometry:**
   - Is `OrthoCamera` in `make_fig1_cone.py` genuinely orthonormal (`right`, `up`, `view` mutually orthogonal unit vectors), and does the depth sorting / back-vs-front layering match the camera's viewing direction?
   - Are the 3D positions, coordinate labels (`(W, H, J)` order vs `Husband` up / `Jointly` middle / `Wife` lower-right), radial scaling (`6.8×` on `Ṽ`), barycentric consistency (`fig2 → fig3`), normal/center endpoints (`(1/3, 1/3, 1/3)`, `c`, `√c`), and dot-area encoding (`r_i` on `fig4`, radius ratio `1.800×` / area ratio `3.24×`) all mathematically sound?
   - Are there any mathematical errors or imprecise statements in `slide_text.md`?
2. **Visual Quality, Continuity, & Pedagogy Across All 5 PNGs:**
   - Do `fig0 → fig1 → fig2 → fig3 → fig4` read cleanly as a locked 5-slide click-through sequence?
   - Any overlapping labels, awkward leader lines, hard-to-distinguish dots/diamonds/rays, depth-order glitches, subscript rendering bugs (`c_H, c_J, c_W`), or readability issues at seminar-room projection scale?
   - Check the color & symbol choices (purple normal diamond + green weighted-center diamond → split purple/green diamond; `fig0 → fig1` transition; ghost triangle on `fig3` only).
3. **SVG & Repository Hygiene:**
   - Do the SVGs and `figure/extra/ca_geometry/` files satisfy `AGENTS.md` conventions (editability in Inkscape, `mm` `viewBox`, layers, IDs, `sodipodi:role="line"` tspans, `package_commit.txt`, no leftover dead code/unused helpers)?
4. **Verdict & Prioritized Findings:**
   - **Verdict:** Approve as-is / Approve with minor polish / Needs fixes.
   - **Must-fix items** (with file & line or figure & element).
   - **Optional polish** (only high-value suggestions; avoid over-cluttering).

This is analysis only. Do NOT edit, create, or delete any files. Do NOT write code.
