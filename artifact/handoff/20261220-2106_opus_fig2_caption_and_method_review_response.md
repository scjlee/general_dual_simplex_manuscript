# Cross-Provider Review Response: `figure/fig2/caption.md` and `text/method/method.md`

- **Request handoff:** `artifact/handoff/20261220-2106_opus_fig2_caption_and_method_review.md`
- **Reviewer:** Fresh **Claude Opus 5.5** (`high`, `profile=Advisor - Opus 5.5`, agent `7a0c7f93-308b-41b1-a635-21144f8e54dd`; read-only, full Round 1 & follow-up outputs read via `get_agent_activity`, archived)
- **Visuals opened:** `figure/fig2/figure2.png` (active review target; viewed downscaled 1904 × 1956 from 4252 × 4370; editable master `figure/fig2/figure2.svg` and PDF not opened).
- **Verdict:** **PASS** on `figure/fig2/caption.md` (Round 1) and **PASS** on `text/method/method.md` after applying all four code-provenance fixes and removing the two em dashes on line 9.

## Caption Verification (`figure/fig2/caption.md`)
- **Length:** 290 `wc -w` tokens (268 plain words outside 28 math spans), within the NRJ `< 300`-word limit for ~185 mm height.
- **Terminology:** Zero `"noiseless"` or `"perturbed"` occurrences; defines `D_a, D_b`, `"marginals"`, `"marginal-weighted mean profiles"`, `"illustrative, exactly factorizable"`, `"nontrivial singular values"`, and `"corners (vertices)"`.
- **Visual & archive match:** Verified Panels A–E directly against `figure/fig2/figure2.png`, `make_fig2_simple.py:28–39,96`, and archived Panel D `project.R` / `marginals.csv` (`3a434f8eba7fca2a5d2e31ce939b04efd6a75ea5`).

## Methods Verification & Applied Fixes (`text/method/method.md`)
- **Mathematics verified by hand:** Global rescaling by $T$, Sinkhorn–Knopp update & uniqueness, Cauchy–Schwarz $\sigma_1 = 1$ & connected-support simplicity, inverse-square-root uniqueness ($u_i \propto r_i^{-1/2}, v_j \propto c_j^{-1/2}$), weighted squared-distance identity (both exact $V = WH$ and fixed-marginal approximation) + correspondence analysis equivalence, factor normalization, $\Omega M X = \Sigma$, $\Omega M = \Sigma X^{-1}$, $\widetilde W = D_r \Phi^T \Omega$, $\widetilde H = X \Psi D_c$, and QR least-squares $\mathbf g$. All five `(Methods)` pointers in `text/result/figure2.md` are now backed.
- **Four code-provenance fixes applied & verified against `GeneralDualSimplex` 0.49.0 (`69f2b577787720e0595f7cd17d2318c22e84a67e`) and cached `DualSimplex` v1.2 (`089c982f8ea41e60365675c8e8013d095c3e5eaf`):**
  1. Clarified `CreateDSO` removes all-zero rows/columns only for Seurat input (`R/dso-object.R:192–208`), whereas matrix input must be filtered beforehand (e.g., `FilterDSO`).
  2. Qualified `DualSimplex` v1.2 equivalence as holding at convergence (`efficient_sinkhorn` / `src/sinkhorn.cpp:277–318` stops after at most 20 iterations by default).
  3. Clarified `FindProjection` assumes connected support as a documented precondition (`R/dso-projection.R:127–130, 229–256`, not runtime-checked; disconnected support can yield non-finite $\Phi, \Psi$) and noted $k < \min(m, n)$ for default `irlba`.
  4. Distinguished link-penalizing solvers (`"qp"`, minimizing $\|\Sigma' - \Omega' M X'\|_F^2$ on the $(k-1)\times(k-1)$ block plus centering penalties under simplex-constrained masses and factor positivity; `"coordinate_descent"`, minimizing $\|\Sigma - \Omega M X\|_F^2$ plus hinge penalties) from exact-link solvers (`"positivity"`, `"alignment"`), citing all solver files (`R/dso-optimization-{qp,positivity,alignment,coordinate-descent}.R`, `src/*.cpp`).
- **Additional polish applied:** Replaced `s_1, r_1` with `S_{1,\ast}^T, R_{1,\ast}^T` (avoiding clash with row marginals $\mathbf r$), added `"with consistent singular-vector choices"` (line 9, matching `README.md:76`), removed the two em dashes on line 9, and added `#ref:Greenacre&` (line 84; confirm exact bibliography key before submission).

## Limits & Remaining Follow-Ups Outside This Scope
- Alignment solver exactness relied on `dso-optimization-post-processing.R:11–13` documentation rather than tracing its C++ engine; Panel D's original simulation archive SHA-256 remains mismatched per `figure/fig2/figure2_sources.md` (Panel D was generated with v0.47.0 build `337174d...`).
- Unchanged sections in `text/method/method.md` (`Noise perturbation`, `Signal-to-noise ratio`, empty `Analyses of variance share`, and empty `Evaluation metrics`) remain tracked in `todo.md`.
