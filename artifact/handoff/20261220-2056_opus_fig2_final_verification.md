# Fresh Opus Final Verification Handoff: Polished `text/result/figure2.md`

- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (working-tree `text/result/figure2.md` after 2-round committee update + fresh Astra wording polish, atop HEAD `c473e8572d299842290c8e4240ed6abaa4749ec2`)
- **Workspace ID:** `wks_abf130d2b9ce4603`
- **Active Figure 2 versions (house rule `2026-12-18`):**
  - Active visual review target: `figure/fig2/figure2.png` (600 dpi)
  - Editable master: `figure/fig2/figure2.svg`
- **Target journals:** *Nature Methods*, *Nature Communications*, *Genome Biology*

## Verification Scope

You are a **brand-new fresh final verification reviewer** (`Advisor - Opus 5.5`). Please rigorously verify the newly polished `text/result/figure2.md` across all five checks:

1. **Mathematical accuracy:** Re-verify every displayed equation, inline formula, qualifier, and logical implication (especially the geometric mean + mutual mapping, `Z = D_r^{1/2} V_ss D_c^{-1/2}`, Astra's flag on *"weighting its squared contribution to $Z$ by $r_i$"*, the `1/\sqrt T` leading singular pair, `\Omega M X = \Sigma` and conditional determination of `\Omega, M`, the exact weighted squared-distance sum identity for `\sum_{\ell=2}^k \sigma_\ell^2`, the common-total-$T$ Uniform vs. Expression weight comparison, feasible sums & Sinkhorn–Knopp uniqueness, and least-squares component scale fitting).
2. **Evidence & figure alignment:** Open `figure/fig2/figure2.png` directly (and inspect `figure/fig2/caption.md`, `text/result/figure1.md`, and `README.md`) to verify every panel citation (Fig. 1B,E; Fig. 2A–E) and symbol matches the artwork and recorded evidence accurately.
3. **Compliance with all 7 user constraints:**
   - (1) Direct opening from notation (`V = WH`) introducing DualSimplex.
   - (2) Smooth spoken-language ↔ math transitions throughout.
   - (3) Natural declarative bridge from Paragraph 1 to Paragraph 2 (no rhetorical question).
   - (4) Clear motivation for *how* we arrive at `Z` (geometric mean + mutual mapping).
   - (5) Zero em dashes (`—`).
   - (6) Compressed coupling transition flowing smoothly into `"Scaling is therefore a tunable choice."`.
   - (7) Theory presented via factorizable `V = WH` with NO direct discussion of noise, noiseless, perturbation, residuals, depth-correction, or real data (while staying aligned with Panel E's `V_{\mathrm{obs}}` and `\widehat W, \widehat H`), plus CA uncredited (`"we use"`).
4. **Did text polishing introduce any regression or ambiguity?** Check whether any wording edit altered a mathematical meaning, weakened a necessary qualifier, or created any awkward flow.
5. **Clear Verdict:** State **PASS (no blockers)** or list any remaining **Must-fix blockers** with exact line numbers and surgical replacements, separating them clearly from non-blocking Methods/caption follow-ups.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
