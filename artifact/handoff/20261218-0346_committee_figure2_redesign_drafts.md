# Committee Review: Figure 2 Redesign Drafts & Narrative Bridge to Figure 1

- **Recipients:** Independent parallel reviews from:
  - **Claude Opus 5.5** (`high`, `profile=Advisor - Claude`)
  - **Codex GPT-6.3-Astra** (`high`, `profile=Advisor - Codex` with user model override `codex/gpt-6.3-astra`)
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_abf130d2b9ce4603`
- **Primary proposal under review:** `artifact/20261218_figure2_redesign_drafts.md` (three distinct 4-panel Figure 2 redesign drafts + shared Fig. 1 → Fig. 2 narrative bridge text)
- **Reference materials to inspect directly (read-only):**
  - `figure/fig1/figure1.png` (visually inspect PNG)
  - `text/result/figure1.md` and `figure/fig1/caption.md`
  - `figure/fig2/figure2-cone-draft.png` (baseline cone draft being redesigned; visually inspect PNG)
  - `README.md` (lines 90–115, canonical notation) and `AGENTS.md`

---

## Strict Boundaries

1. **No experiments and no checking saved numerical objects:** Do NOT run R or Python scripts and do NOT inspect `.rds`, `.csv`, `.json`, or `/data/*` files.
2. **Independent Round 1 judgment:** Evaluate the proposal critically on its scientific, mathematical, narrative, and visual merits. Do not rubber-stamp any draft—push back hard on weak design bets, hidden mathematical slips, overcrowding, or unnecessary compromises.
3. **Full freedom to hybridize or propose a better alternative:** If a hybrid of the three drafts—or a different 4th architecture—creates a stronger bridge to Figure 1, specify it concretely.

---

## Review Tasks

1. **Mathematical & Logical Audit of `artifact/20261218_figure2_redesign_drafts.md`:**
   - Check EVERY equation, label, arrow, and claim in §0 (bridge text) and §§2–4 (Drafts 1, 2, 3) for subtle mathematical errors, notation mismatches with `README.md`, or unsupported claims!
   - Pay special attention to:
     - Uniform flat-shell geometry in Draft 2 Panel A (is it literally true that under uniform totals all rows lie on ONE flat hyperplane at depth `1/m`, and does Draft 2 Panel A's single-side cone lose anything essential about dual symmetry?).
     - Effective SVD weight formulas in §0 and Drafts 2–3 Panel C (`Z = D_{a/√r} V D_{b/√c}`, Uniform `1/(√m (Vb)_i)`, Expression `1/√(T r_i)` — check exactness of `T` and constants when `Ṽ = V / T` vs. `D_a = I, D_b = I/T`!).
     - The dual-route parameterization (`Direct (D_a, D_b)` vs. `Feasible (r, c)` via Sinkhorn–Knopp) and whether `Ṽ = D_a V* D_b / T` in Draft 1 Panel C creates a hidden clash with `README.md`'s definition `Ṽ = D_a V D_b` with `sum(Ṽ) = 1`!
     - Any residual tension in `text/result/figure1.md` edits or `text/result/figure2.md` opening/closing prose.

2. **Critical Evaluation & Ranking of Drafts 1, 2, and 3 (plus Hybrid/Alternative Options):**
   - Evaluate each draft on: (a) **Bridge strength from Figure 1**, (b) **Mathematical & geometric clarity for a computational-biology readership** (specifically: do 3D cones genuinely earn their place in main Figure 2, or is Draft 3's no-cone approach actually stronger?), (c) **Visual feasibility & hierarchy at 180 mm width**, and (d) **Forward readiness for reserved Figure 3 and Figure 4**.
   - Rank Draft 1, Draft 2, Draft 3 (and any specific hybrid you recommend—e.g., Draft 2 Panel A + Draft 3 Panel C, or Draft 3 Panel A + refined Panel B/C—or a better Panel-level redesign).

3. **Concrete Refinements:**
   - Give specific panel-by-panel fixes for your top recommended draft (or hybrid) and any line-level edits needed for §0's bridge text before anything is drawn or edited in the manuscript.

This is analysis only. Do NOT edit, create, or delete any files. Do NOT write code.
