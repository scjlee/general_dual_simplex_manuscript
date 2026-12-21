# Cross-Provider Review Handoff: Updated `figure/fig2/caption.md` and Populated `text/method/method.md`

- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (working tree edited atop HEAD `c473e8572d299842290c8e4240ed6abaa4749ec2`)
- **Workspace ID:** `wks_abf130d2b9ce4603`
- **Active Figure 2 versions (house rule `2026-12-18`):**
  - Active visual review target: `figure/fig2/figure2.png` (600 dpi)
  - Editable master: `figure/fig2/figure2.svg`

## Files Edited & Under Review

1. `figure/fig2/caption.md` (290 `wc -w` tokens; NRJ limit `< 300` words for ~185 mm height):
   - Removed `"noiseless"` (Panels A, D) and `"perturbed"` (Panel E) to align with the user's Point 7 decision in `text/result/figure2.md`.
   - Defined `D_a, D_b` and `"marginals"` in Panel A; clarified `"marginal-weighted mean profiles"` in Panel C; updated Panel D to `"one illustrative, exactly factorizable rank-three example $V=WH$"` and `"nontrivial singular values"`; aligned Panel E with `"observed $V_{\mathrm{obs}}$"`, `"corners (vertices)"`, and `"\widehat W, \widehat H"`.
2. `text/method/method.md` (`## Generalized DualSimplex (GDS) method` and its four subsections: `Prescribed marginal scaling`, `Subspace estimation`, `Vertex identification`, `Reverse scaling`; consolidated the duplicate unfinished GDS / `Special marginals` stub that previously sat at lines 53–79, while leaving `Simulation`, `Noise perturbation`, `Signal-to-noise ratio`, `Analyses of variance share`, and `Evaluation metrics` untouched):
   - Populated all five `(Methods)` targets referenced from `text/result/figure2.md`: Sinkhorn feasibility & convergence, connected-support uniqueness + Cauchy–Schwarz leading-pair proof, inverse-square-root uniqueness proof, weighted squared-distance identity (both exact $V = WH$ and fixed-marginal approximation) + 1-sentence correspondence-analysis mathematical link, $\Omega M X = \Sigma$ + conditional vertex/mass determination ($\Sigma X^{-1} = \Omega M$) + factor reconstruction ($\widetilde W = D_r \Phi^T \Omega$, $\widetilde H = X \Psi D_c$), solver summaries, and QR least-squares component-scale fitting.
   - Cited `GeneralDualSimplex` 0.49.0 (`../general_dual_simplex`, commit `69f2b577787720e0595f7cd17d2318c22e84a67e`) and `DualSimplex` v1.2 (`renv.lock` commit `089c982f8ea41e60365675c8e8013d095c3e5eaf`).

## Review Tasks

Please verify BOTH files carefully against `text/result/figure2.md`, `figure/fig2/figure2.png`, `README.md`, `renv.lock`, and `../general_dual_simplex` (read-only):

1. **`figure/fig2/caption.md`:**
   - Open `figure/fig2/figure2.png` directly and verify every panel description, symbol, and claim matches the artwork and `text/result/figure2.md`.
   - Confirm word count is strictly under 300 words and zero `"noiseless"` / `"perturbed"` wording remains.
2. **`text/method/method.md` (GDS section & subsections):**
   - Re-derive every mathematical equation and proof (`Sinkhorn–Knopp` update, Cauchy–Schwarz $\sigma_1 = 1$, uniqueness of $D_r^{-1/2}\widetilde V D_c^{-1/2}$, weighted squared-distance identity for arbitrary $T > 0$, $\Omega M X = \Sigma$, $\Omega M = \Sigma X^{-1}$, $\widetilde W = D_r \Phi^T \Omega$, $\widetilde H = X \Psi D_c$, and QR least-squares $\mathbf g$).
   - Verify EVERY implementation claim (function names, defaults, tolerances, stopping criteria, solver objectives, edge-case warnings/errors, commit hashes, package versions) directly against `../general_dual_simplex/R/` (`dso-scaling.R`, `dso-projection.R`, `dso-optimization.R`, `dso-optimization-qp.R`, `dso-optimization-coordinate-descent.R`, `dso-optimization-post-processing.R`) and `renv.lock`.
   - Confirm every `(Methods)` pointer in `text/result/figure2.md` is now genuinely backed in `text/method/method.md` with no gaps or contradictions with `README.md` or `## Mathematical setup`.
3. **Verdict:** State **PASS (no blockers)** or list any **Must-fix blockers** (with exact line numbers and surgical corrections) separately from optional polish.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
