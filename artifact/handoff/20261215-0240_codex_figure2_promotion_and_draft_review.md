# Review handoff: Figure 2 promotion and committee comparison draft

- **Recipient:** Reviewer (`Advisor - Codex`, `codex/gpt-6.2-sol`, `high` thinking, read-only)
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_f1fc0452fbbda285`
- **Date (UTC):** 2026-12-15 02:40

## Scope (read-only audit before commit)

We are preparing to commit two Figure 2 updates:

1. **Promoted main Figure 2** (promoting the previously reviewed `figure2-proposed` at commit `7fb56d6` + `panelC_proposed/`):
   - `figure/fig2/figure2.{svg,png,pdf}`
   - `figure/fig2/panelC/` (`coordinates.csv`, `marginals.csv`, `package_commit.txt`, `project.R`)
   - `figure/fig2/make_fig2.py`
   - `figure/fig2/caption_notes.md`
2. **Separate committee comparison draft** (new Panel 2A link line, new Panel 2A/2B caption formulas, and new mathematically coupled Panel 2B schematic triangles built surgically by `out/figure2-committee-draft/update_draft.py`):
   - `figure/fig2/figure2-proposed.{svg,png,pdf}`
   - `figure/fig2/caption_notes_proposed.md`
   - `out/figure2-committee-draft/update_draft.py`

*(Also ignore unrelated pre-existing uncommitted changes in `AGENTS.md`, `README.md`, `artifact/decisions.md` — those are out of scope and will not be staged.)*

## What to verify

1. **Promotion parity (Task 1):** Confirm `figure/fig2/panelC/{coordinates.csv,marginals.csv,package_commit.txt}` match `figure/fig2/panelC_proposed/`, `panelC/project.R` has clean updated paths, `caption_notes.md` matches the promoted caption and provenance, and `figure/fig2/figure2.png` preserves commit `7fb56d6`'s hand-edited split Panel 2A title.
2. **Comparison draft mathematics & SVG fidelity (Task 2):**
   - Independently verify from `out/figure2-committee-draft/update_draft.py` and the actual vertex coordinates stored inside `figure/fig2/figure2-proposed.svg` that the plotted Panel 2B triangles (under the shared isotropic `11.0 mm/unit` mapping from `cx_rel, cy_rel` with SVG y inverted) genuinely satisfy:
     - `Ω M X = Σ_3` with `M = diag(0.40, 0.35, 0.25)` and `Σ_3 = diag(1, 0.76, 0.40)`,
     - `X Σ_3⁻¹ Ω = M⁻¹` (specifically `x_{1,2} ω_{2,s} / σ_2 + x_{1,3} ω_{3,s} / σ_3 = -1` for `s = 2, 3`, matching the orange highlight on `x₁` and edge `ω₂–ω₃`),
     - interior dots sit strictly inside both triangles using `figure/fig2/input_data.json` barycentric weights.
   - Check every mathematical statement, symbol, index, and provenance claim in `figure/fig2/caption_notes_proposed.md` (and `figure/fig2/caption_notes.md`) against `README.md` (canonical `(r, c)` / `(a, b)` notation).
   - Inspect both rendered PNGs (`figure/fig2/figure2.png` and `figure/fig2/figure2-proposed.png`) to confirm visual integrity and check whether any text/element overlap or misrepresentation exists.

## Return

Verdict (`Pass`, `Minor revisions`, or `Major revisions`), findings with file and line numbers, and any open questions. Read-only: do NOT edit, create, or delete any files.
