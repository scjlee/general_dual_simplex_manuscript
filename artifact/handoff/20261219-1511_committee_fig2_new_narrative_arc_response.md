# Committee Consensus Response: New 6-Step Figure 2 Narrative Arc & Bridge to Figure 1

- **Request file:** `artifact/handoff/20261219-1511_committee_fig2_new_narrative_arc.md`
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (HEAD `ee44730d15199aebe89148efae9a285578ee4542`)
- **Read-only package reference:** `../general_dual_simplex` (version 0.49.0, HEAD `69f2b577787720e0595f7cd17d2318c22e84a67e`)
- **Coexisting Figure 2 versions (house rule `2026-12-18`):**
  - Active visual review export: `figure/fig2/figure2_AB_draft.png`
  - Active editable master: `figure/fig2/figure2_AB_draft.svg` (180 × 95 mm in working tree; `figure/fig2/README.md` still states 99 mm)
  - Earlier backed-up versions (reference only, commit `3a434f8`): `figure/fig2/backup_20261218/figure2.png`, `figure/fig2/backup_20261218/figure2-cone-draft.png`
- **Fresh committee members (read-only, no file edits, no experiments, final activity read via `get_agent_activity` and both archived):**
  - **Claude Opus 5.5** (`high`, `profile=Advisor - Opus 5.5`, agent `2855a044-5a17-4a19-b511-0a6436bdc580`)
  - **Codex GPT-6.3-Astra** (`high`, `profile=Advisor - Astra 6.3`, agent `b6e2fd3e-5ed9-45de-8679-10421edce056`)
- **Rounds:** 2 rounds (strong Round 1 agreement; full Round 2 convergence on Modified L1 three-panel architecture, Step 5 unified-sums + operational framing, `"row and column sums"` terminology, and `S_k, R_k, Σ_k` convention, leaving two light user choices).

---

## 1. Converged Verdict

| Scope | Converged Verdict |
|---|---|
| **New 6-step Figure 2 narrative arc** | **Endorse.** Stronger for Results than the top-down `"Any positive scaling"` opening because it starts from where the reader stands after Figure 1. Merge Steps 3–4 visually/logically as one main result + short corollary, and add two missing links: geometric mean (Step 2 $\to$ 3) and SVD entry weighting (Step 4 $\to$ 5). |
| **Bridge from Figure 1** | **Adopt with clean division of labor.** Keep `text/result/figure1.md:5–7` procedural (overriding the earlier `todo.md` item to explain proportionality in Fig. 1); end `figure1.md:71` by asking whether uniform row and column sums are required; open `figure2.md` by announcing the noiseless rank-$k$ model $V^* = WH$ and explaining why uniform sums make $V_{\text{ss}}$ and $V_{\text{fs}}$ proportional. |
| **Audit of Lead's feedback** | **Core bridge and Step 4 $\to$ 5 diagnosis right; four Lead points corrected/rejected** (repeated causal overclaim in Fig. 1 bridge, false feasibility example from the 4 excluded Normal runs, mathematically false "over-narrowing" objection to Step 5, and overstated noiseless ordinary-SVD breakage). |
| **Figure 2 visual architecture** | **Converged on 3-panel Modified L1 (~120–125 mm)** combining paired normalized tile comparisons + geometric-mean bridge (Panel A), preserved hand-edited flat triangles with `Ṽ = D_a V* D_b = W̃ M H̃` (Panel B), and a compact ~24 mm GDS pipeline bar adapted from archived Panel D (Panel C) — conditional on user confirming reversal of the Dec 18 Scope S1 workflow demotion and verifying 5–7 pt legibility once drawn. |

---

## 2. Four Unanimous Corrections to the Lead's Feedback

1. **Causal overclaim repeated in Lead's bridge (`B.1`, `C.3` — REJECT):**
   - Lead drafted *"degrade subspace estimation under additive/count noise (while helping under multiplicative noise)"* and *"uniform scaling actually improved accuracy under multiplicative noise in Fig. 1 while degrading it under additive/count noise."*
   - **Correction:** Figure 1 evaluates recovery and projection RMSE (Panels B–C) under **uniform scaling only**. Only Panels D–F compare before vs. after scaling (singular-value ratios and SNR-10 variance shares), not recovery accuracy; Uniform vs. Expression comparisons come from later figures (`figure/fig4/`), not Figure 1.
   - **Supported wording:** At SNR 10, uniform Sinkhorn scaling raised the noise share of total variance under Normal, Poisson, and NB noise and lowered it under multiplicative noise (9.1% to 5.5%; `text/result/figure1.md:60–68`).
2. **False feasibility example (`D.1` — REJECT):**
   - Lead claimed the 4 excluded Normal runs in Fig. 1E–F *"broke uniform scaling."*
   - **Correction:** In `artifact/20261217_figure1_verified_numbers.md` §5 and `figure/fig1/figure1_components.Rmd:244–265`, each run had one feature clipped to zero across all samples, which was filtered out leaving `scaled_var = NA`; a sum without `na.rm = TRUE` then dropped those 4 runs from E–F while all 20 runs stayed in B–D. An all-zero row breaks marginal-weighted SVD under any scaling and is not a Sinkhorn target-feasibility failure.
3. **Step 5 does not over-narrow the mathematical family (`D.1` — CORRECTED & RECONCILED):**
   - **Mathematical uniqueness (Opus proposed, Astra independently proved for general/disconnected support via $\sum_{ij}(Q_{ij}-P_{ij})\log(Q_{ij}/P_{ij})=0 \implies P=Q$, citing Idel Thms. 4.1 & 4.3):** For a fixed nonnegative $V$, every positive scaling yields feasible achieved sums $(\mathbf{r}, \mathbf{c})$, and every feasible $(\mathbf{r}, \mathbf{c})$ determines a **unique** positively diagonally scaled matrix $\widetilde{V}$ (even when disconnected; multipliers retain one reciprocal scalar freedom per connected component).
   - **Operational alignment (`R/dso-scaling.R:209–265, 307–336`, commit `69f2b577`):** `ScaleDSO` exposes no direct user `(a, b)` argument; `uniform` and `prescribed` run `sinkhorn_prescribed`, `expression` (and QVF fallback) use `targets = NULL` with global normalization, and `homoskedastic`/`Landa`/`QVF` construct multipliers via spectral/variance rules and record triplet-derived targets in `params$targets` while storing achieved sums in `r` and `c`. Also `FindProjection` (`R/dso-projection.R:128–132, 229–254`) documents a connected-support requirement without an explicit runtime guard.
   - **Reconciled Results wording:** Every positive scaling is characterized by its resulting row and column sums, and any feasible pair of sums determines a unique scaled matrix; operationally, we can keep the original relative sums, prescribe feasible target sums via Sinkhorn–Knopp, or set multipliers by a data/noise-based rule (which then determines the sums).
4. **"What actually breaks" in ordinary SVD is overstated and too heavy for Results (`C.1`):**
   - Core algebra verified: compact ordinary SVD of noiseless $V^*$ already spans both $k$-D subspaces and gives a diagonal link $(U^T \widetilde{W}) M (\widetilde{H} Q) = \Lambda$, whereas marginal-weighted SVD adds constant first coordinates ($\Phi_{1i} = \Psi_{1j} = T^{-1/2}$, exact even under noise) alongside the diagonal link $\Omega M X = \Sigma_k$.
   - Qualifications: in noiseless data, a non-orthogonal $k \times k$ basis change reproduces the marginal-weighted coordinates (Opus), ordinary SVD is itself the homoskedastic special case (Opus), and hyperplane normals are *generally misaligned* with axis 1 rather than tilted across *all* axes (Astra). Keep Results concise (one sentence on what uniform sums supply vs. what marginal-weighted SVD provides; under noise, weighting changes the estimated rank-$k$ subspace) and move basis-change/rotation details to Methods.
   - Smaller precision catches: before projection, $V_{\text{ss}}$ depends only on $\mathbf{b}$ and $V_{\text{fs}}$ only on $\mathbf{a}$ (Opus); explicitly assume **ordinary rank $k$** plus a $k$-component nonnegative factorization (Astra); announce the **return to noisy observed $V$** at Step 6 (Opus); recovering specific $(W, H)$ depends on the chosen factorization and component normalization (both).

---

## 3. Step-by-Step Improvements to the User's 6-Step Outline

1. **Step 1 (DualSimplex baseline):** Say **"uniform Sinkhorn scaling"** / **"uniform row and column sums"**; credit Kleverov et al. (2026); state why uniform sums help (row- and column-normalized views $V_{\text{ss}}, V_{\text{fs}}$ become proportional, $V_{\text{ss}} = (m/n)V_{\text{fs}}$, so one ordinary SVD provides coordinates for both simplex planes); explicitly announce the shift to the noiseless model $V^* = WH$ (ordinary rank $k$, $k$ nonnegative components, positive row and column sums).
2. **Step 2 (Failure of proportionality):** Replace *"without Sinkhorn scaling"* with **"when row and column sums are allowed to vary"** (avoiding collision with Step 5's Sinkhorn–Knopp); keep *"generally"* (connected support forces uniform sums; disconnected support allows exceptions with common $\kappa$); clarify that the proportionality shortcut fails, not the underlying two-simplex structure.
3. **Missing Bridge 2 $\to$ 3 (Unanimous Committee Addition):** Explain **why square-root weights appear**: $V_{\text{ss}} = D_r^{-1}\widetilde{V}$ and $V_{\text{fs}} = \widetilde{V} D_c^{-1}$ share the same scaled matrix; taking their **entrywise geometric mean** $Z_{ij} = \sqrt{(V_{\text{ss}})_{ij}(V_{\text{fs}})_{ij}} = \widetilde{V}_{ij}/\sqrt{r_i c_j}$ splits the row and column division evenly, reduces to the proportional matrix up to scale when sums are uniform, and yields paired projections when sums differ.
4. **Step 3 (Marginal-weighted SVD):** State *"one marginal-weighted SVD provides paired coordinates for both simplex planes and links their corners diagonally"* ($\Omega M X = \Phi \widetilde{V} \Psi^T = \Sigma_k$, constant first coordinate $T^{-1/2}$, axes $2..k$ give both $(k-1)$-D affine planes; vertex fitting remains separate). **Credit correspondence analysis (CA) immediately here** (*"the SVD underlying correspondence analysis of the scaled table, retaining the trivial first component to represent both normalization constraints"*).
5. **Step 4 (Positive scaling generality):** Change *"Provide this method survive"* $\to$ **"Show that every positive row and column scaling preserves the linked dual-simplex structure"** (short proof: $D_a V^* D_b = (D_a W)(H D_b) = \widetilde{W} M \widetilde{H}$, making each normalized feature/sample a convex combination of rows of $\widetilde{H}$ / columns of $\widetilde{W}$). Merge with Step 3 as one result + corollary; clarify that coordinates, singular values, subspaces, and simplex shapes *can* change (global rescaling leaves $Z$ unchanged).
6. **Missing Bridge 4 $\to$ 5 (Unanimous):** Scaling shifts from a requirement to a tunable weighting choice because each entry enters the SVD with multiplier $a_i b_j / \sqrt{r_i c_j}$. **Strategic evidence caution:** offer scaling as a choice without promising payoff from custom targets yet (in earlier archived comparisons at `ab694f465d800b744468457443a97028b454a892`, Expression without Sinkhorn beat Uniform 240/240 on Normal/Poisson/NB, Uniform beat Expression 80/80 on Mul, and Landa performed near Expression; archive has since changed on disk per `todo.md`).
7. **Step 5 (Target sums & Sinkhorn–Knopp):** Use the reconciled wording above (mathematical bijection with feasible sums + operational options: original relative sums, prescribed feasible sums via Sinkhorn–Knopp, or data/noise-based scaling rules). Define **feasibility** in text/Methods (positive sums with equal totals compatible with the zero pattern of $V$; Idel Thm. 4.1 / Rothblum & Schneider 1989) and cite Choulakian (2022) §4 for prescribed-marginal CA; reserve *"to our knowledge"* for the combined general-scaling dual-simplex deconvolution estimator (van der Ark & van der Heijden 1998 remains unread).
8. **Step 6 (GDS pipeline):** Fix typo `GSD` $\to$ **GDS**; announce return to **noisy observed $V$** (approximate rank-$k$ fit); include rank $k$, empty row/column removal (noting connected-support assumption in Methods), scaling choice, marginal-weighted SVD, linked vertex fitting (separate step; QP penalizes link residual in package), factor reconstruction + reverse scaling + normalization to $(\widehat{W}, \widehat{H})$; end with a neutral forward bridge motivating evaluation of scaling choices under noise (adjusted if Fig. 3 is not simulations).

---

## 4. Converged Bridge to Figure 1 & Terminology

- **Override `todo.md`'s earlier instruction** to explain proportionality and constant singular vectors inside `text/result/figure1.md:5–7`; keep `figure1.md:5–7` procedural (define `"uniform Sinkhorn scaling"`, keep `"subspaces"`, note reversing scaling + uniform-marginal implementation provenance) and place the proportionality explanation in Figure 2 Step 1.
- **Standardize terminology:** Use **"row and column sums"** consistently across Figures 1 and 2 (matching Fig. 1A; introduce `"marginals"` parenthetically when defining $\mathbf{r}, \mathbf{c}$; keep `"total"` for grand total $T$ and `"total variance"`). Introduce $V_{\text{ss}}$ and $V_{\text{fs}}$ as *"row-normalized"* and *"column-normalized"* profiles to avoid the *feature simplex* $\leftrightarrow$ *sample space* confusion.
- **Closing of `text/result/figure1.md:71`:** Both advisors converged on framing the question cleanly without causal overclaim (with an inconsequential Round 2 swap between a 1-part question *"whether the dual-simplex framework requires uniform row and column sums"* and a 2-part question adding *"and if not, can alternative scalings improve recovery under different noise models?"* — either works cleanly).

---

## 5. Converged Visual Architecture (Modified L1, 3 Panels, ~120–125 mm)

| Panel | Beats | Converged Content |
|---|---|---|
| **A** | Steps 1–2 (+ 2 $\to$ 3 bridge) | Left-to-right: **Uniform sums** (flat bars + paired row/col-normalized tiles with matching pattern, `V_ss = (m/n) V_fs`) $\to$ **Original sums** (unequal bars + paired tiles with differing patterns, *"generally not proportional"*) $\to$ shared normalization `D_r V_ss = Ṽ = V_fs D_c` + geometric-mean bridge `Z_ij = √((V_ss)_ij (V_fs)_ij)` (either as a right-hand box in A per Opus, or immediately above Panel B's SVD equation per Astra). Color each normalized tile relative to its own max (compensating for `m/n` so proportional views look identical; state in caption). |
| **B** | Steps 3–4 | Keep the hand-edited flat 2D simplex planes and 2-equation centerpiece (`For any positive scaling, one marginal-weighted SVD identifies both simplex planes`), adding a thin top strip for `Ṽ = D_a V* D_b = W̃ M H̃`. |
| **C** | Steps 5–6 | Thin single-row **GDS workflow** (~24 mm, adapted from `figure/fig2/backup_20261218/figure2.png` Panel D): `V`, `k` $\to$ choose scaling (e.g., original or target sums `(r, c)`) $\to$ marginal-weighted SVD $\to$ fit linked corners `(Ω, X)` $\to$ recover & reverse scaling $\to$ `Ŵ × Ĥ`, highlighting the 2 steps generalized from DualSimplex. |

### Immediate Bugs Caught in Working-Tree Draft (`figure/fig2/figure2_AB_draft.svg`)
- Panel A prints unfinished **`M = diag()`** (`figure2_AB_draft.svg:1063`).
- `figure/fig2/README.md` states height `99 mm`, whereas the working-tree SVG is `95 mm`.
- **Subscripts (`S_k, R_k, Σ_k`):** Both advisors converged on **restoring `S_k, R_k, Σ_k`** in Panel B to match `README.md`'s full-SVD convention (the committed `7a8e0c3` SVG and generator have `_k`, while the uncommitted SVG dropped them; fallback if uncluttered look is preferred: explicitly state in the caption that `S, R, Σ` denote the compact rank-$k$ SVD factors).
- Also fix Panel A title to state `"noiseless"`, note in caption that A and B use independent illustrative synthetic matrices and open circles are component corners to be estimated, bring panel letters/headings/equation within the NRJ 5–7 pt limit, and commit hand edits before modifying the generator.

---

## 6. Open Decisions for the User

1. **Panel C placement (reversing Dec 18 Scope S1):** Add thin Panel C (GDS pipeline) to Figure 2 (~120–125 mm total, committee's converged Modified L1), or keep Figure 2 at 2 panels and place the workflow in Figure 3A / Methods?
2. **Panel B subscripts:** Restore `S_k, R_k, Σ_k` directly in `figure/fig2/figure2_AB_draft.svg` (committee preference), or keep unsubscripted `S, R, Σ` with an explicit compact-SVD definition in the caption?
3. **Figure 1 closing question (`text/result/figure1.md:71`):** Single question pointing strictly at Figure 2 (*"does the dual-simplex framework require uniform row and column sums?"*), or two-part question spanning Figures 2 and 3/4 (*"...and if not, can alternative scalings improve recovery under different noise models?"*)?
4. **Confirm overriding `todo.md`:** Move the proportionality explanation out of `text/result/figure1.md:5–7` into Figure 2 Step 1, and standardize on `"row and column sums"` across Figures 1 and 2.

---

## 7. Evidence and Limits

- **Visual materials opened directly by both advisors:** `figure/fig1/figure1.png`, active `figure/fig2/figure2_AB_draft.png` (master `figure/fig2/figure2_AB_draft.svg`), `out/kleverov_2026_panel_d.png`, and `figure/fig2/backup_20261218/figure2.png` (Astra also opened `figure/fig2/backup_20261218/figure2-cone-draft.png`).
- **Sources inspected:** `README.md`, `todo.md`, `text/result/figure1.md`, `text/method/method.md`, `figure/fig1/caption.md`, `figure/fig1/README.md`, `figure/fig1/figure1_components.Rmd`, `figure/fig2/README.md`, `figure/fig2/make_fig2_AB_draft.py`, `figure/fig2/fig2_AB_data.json`, `artifact/20261217_figure1_verified_numbers.md`, `artifact/20261209_novelty_and_figure2_3_redesign.md`, `artifact/decisions.md` (relevant entries), prior committee responses (`20261218-{1638,2151,2306}`), `../general_dual_simplex/R/dso-scaling.R`, `R/dso-projection.R`, and `R/dso-optimization-post-processing.R` (`69f2b577`). Astra also checked primary papers (Kleverov et al. 2026 PMC12888666, Greenacre, Choulakian 2022, Idel 2016).
- **Unavailable / unverified:** `text/result/figure2.md` does not exist yet; the revised 3-panel layout has not been drawn (height ~120–125 mm and 5–7 pt legibility are estimates); simulation archives on disk were not re-opened or recomputed (archive checksum mismatch tracked in `todo.md`); van der Ark & van der Heijden (1998) remains unread; no tracked files were modified and no experiments were run.
