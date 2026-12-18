# Fresh Committee Consensus Response: Figure 2 Scope Reduction & Kleverov-Style 1–2 Equation Centerpiece

- **Request file:** `artifact/handoff/20261218-2306_committee_fig2_scope_reduction_and_kleverov_box.md`
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (HEAD `a6dcc13bebaa6a67914721f44a662cc48323fdeb`)
- **Fresh committee members (read-only, no experiments, no file edits, final activity read via `get_agent_activity` and both archived):**
  - **Claude Opus 5.5** (`high`, `profile=Advisor - Opus 5.5`, agent `30a5ee27-a3b8-4aa3-915d-0f1badb7bc57`)
  - **Codex GPT-6.3-Astra** (`high`, `profile=Advisor - Astra 6.3`, agent `9cd1350f-abdb-4b46-b633-821f84d8c64f`)
- **Rounds:** 2 rounds (full mathematical consensus; all scope and unit-total divergences resolved; one light visual option left for the user on optional small tilted-plane sketches).

---

## 1. Converged Verdict

- **Endorse the user's single-message pivot:** One headline focused on **plural simplex planes** + **arbitrary positive scaling** (no uniform totals required), keeping vertex coupling **in the figure as Equation 2, NOT in the headline**.
  - Recommended headline: *"For any positive scaling, one marginal-weighted SVD identifies both simplex planes"* (or *"One marginal-weighted SVD identifies both simplex planes without requiring uniform totals"*), paired with subline *"noiseless nonnegative rank-$k$ mixture; the corners remain to be fitted."*
- **Endorse Scope S1 (ultra-lean 2-panel figure, ~99 mm flat / ~115 mm with optional tilted-plane sketches):**
  - **Remove Panel 2A's bottom convex-combination row** and move $D_r V_{\text{ss}} = \widetilde{V} = V_{\text{fs}} D_c$ into the upper center box (retaining the convex-combination explanation as one crisp sentence in the caption: *"Each normalized feature is a weighted average of the $k$ rows of $\widetilde{H}$; each normalized sample is a weighted average of the $k$ columns of $\widetilde{W}$"*).
  - **Demote proposed Panel 2C** (Uniform vs. Expression scatterplots) to Supplement (keep the entry multiplier $a_i b_j / \sqrt{r_i c_j}$ as one sentence in Results text leading into Figure 3).
  - **Demote proposed Panel 2D** (GDS workflow) to Methods or the opening panel of Figure 3 (only fall back to S2 with a thin workflow bar if Figure 3 will not introduce the estimator).
- **Reject the Lead's Kleverov-mirror equation as the centerpiece; adopt a clean 2-equation centerpiece:**
  1. $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2} \overset{\text{SVD}}{=} S_k^T \Sigma_k R_k$ (with $S_k = S_{1..k,\ast}$, $R_k = R_{1..k,\ast}$, and projection maps $\Psi = R_k D_c^{-1/2}$, $\Phi = S_k D_r^{-1/2}$ defined on the left/right arrows beside the plots).
  2. $\Omega M X = \Sigma_k$ (or $\Omega M X = \Phi \widetilde{V} \Psi^T = \Sigma_k$ — Opus adopted Astra's middle term while Astra conceded to Opus's shorter $\Omega M X = \Sigma_k$, putting $\Phi \widetilde{V} \Psi^T$ in Methods; either is mathematically exact and clean!).
- **Unit-total convention (UNANIMOUS after Astra conceded to Opus in Round 2):**
  - **Show NEITHER $\sum \widetilde{V}_{ij} = 1$ NOR $T$ / $1/\sqrt{T}$ in the Figure 2 artwork!** Both displayed equations hold for any $T > 0$, and global rescaling leaves $Z$, $V_{\text{ss}}$, and $V_{\text{fs}}$ invariant.
  - **Keep unit total ($\sum \widetilde{V}_{ij} = 1$) as a harmless plotting/notation convention in the caption, Methods, and `README.md`** (matching `ScaleDSO`'s `a = 1/sum(Y)` in `../general_dual_simplex/R/dso-scaling.R:209–213,594–599`, commit `69f2b577787720e0595f7cd17d2318c22e84a67e`). Why? Because scaling $\widetilde{V} \mapsto s\widetilde{V}$ scales $\Phi, \Psi, \Omega, X$ by $s^{-1/2}$ (`237×` smaller at `T ≈ 56,210`), making shared-limit comparisons across scalings depend on arbitrary units.
  - Recommended caption sentence: *"The result holds for any positive row and column scaling; because overall scale leaves $V_{\text{ss}}$, $V_{\text{fs}}$, and $Z$ unchanged, coordinates are shown at unit total for comparability across scalings."*

---

## 2. Audit of Lead's Critique & Non-Unit-$T$ Formulas

### A. Verified exact by both advisors
- All non-unit-$T$ formulas (`1/√T` constant first coordinate, $\sum_t M_{tt} = T$, $M_{tt} = \sqrt{T}(X^{-1})_{1,t} = \sqrt{T}(\Omega^{-1})_{t,1}$, Uniform $Z = (\sqrt{mn}/T)\widetilde{V}$ and $V_{\text{ss}} = (m/n)V_{\text{fs}}$).
- Kleverov-mirror algebra ($V_{\text{ss}}^T = (D_c^{1/2} R^T)\Sigma(S D_r^{-1/2})$, $V_{\text{fs}} = (D_r^{1/2} S^T)\Sigma(R D_c^{-1/2})$, reducing to Kleverov's $\Sigma_{\text{ss}} = (m/n)\Sigma_{\text{fs}}$ under uniform totals), though **rejected as centerpiece** because it hides $\Psi$ on the feature side and with full $\Sigma$ holds for noisy tables without carrying the rank-$k$ theorem content.

### B. Unanimous corrections to the Lead's critique and `figure/fig2/figure2_AB_draft.png`
1. **Novelty framing overstated:** Neither arbitrary-marginal CA (Choulakian §4; literature note Topic 7) nor Kleverov's uniform diagonal link (Eqs. 8, 10) is novel alone, and van der Ark & van der Heijden (1998) remains unread. Do not overload the headline with novelty; credit CA and Kleverov in the text and keep `"to our knowledge"` for the combined general-scaling dual-simplex coupling.
2. **Causal overclaim in handoff:** Remove *"uniform totals caused low-expression noise amplification"* (Fig. 1 compares noise models under one scaling, not across scalings).
3. **Wording inaccuracies:** Do not say *"SVD links corners"* (the mixture induces the link in SVD coordinates); do not call $D_c^{1/2} R^T$ and $S D_r^{-1/2}$ *"biorthogonal"* (they are weighted-orthonormal in their metrics, and biorthogonal to $\Psi$ and $\Phi$).
4. **High-priority bugs caught in `figure/fig2/figure2_AB_draft.png` / `make_fig2_AB_draft.py`:**
   - **Dimension mismatch (Astra caught, Opus conceded):** `Φ_{1,*} = Ψ_{1,*} = (1/√T) 1^T` equates length-$m$ and length-$n$ vectors when $m \neq n$ (fix: $\Phi_{1i} = \Psi_{1j} = T^{-1/2}$ or separate $\mathbf{1}_m^T, \mathbf{1}_n^T$—and omit from artwork entirely).
   - **Contradictory label `"Observed / Expression (Ṽ = V*)"`:** Mixes noisy `V` and noiseless `V*`; replace with **"Original relative totals (Expression)"** (consistent with unit-total convention).
   - **Hardcoded right-hand bars (`make_fig2_AB_draft.py:597–598`) & reused Uniform icon (`:576`):** Compute marginal bars directly from the depicted matrix, and use a non-uniform general-scaling matrix for the center `Ṽ` icon.
   - **Synthetic plot labels:** Replace `"observed features/samples"` with **"noiseless features/samples"** (and *"component corners (unknown in practice)"*), replace `ψ_2, ψ_3 / φ_2, φ_3` axis labels with **"Axis 2" / "Axis 3"** (projection formulas above plots), and note `⇒ σ₁ = 1` skips the nonnegativity maximality proof (move proof to Methods).
   - **Simplify center box:** Collapse the two dense grey boxes (10 lines of algebra) into the clean 2-equation centerpiece so the two enlarged 2D simplex planes visually dominate.

---

## 3. Single Remaining Design Option for the User (Tilted-Plane Insets)

Interesting Round 2 role swap (with zero mathematical dissent):
- **Opus 5.5** withdrew its Round 1 condition requiring tilted ambient-space planes (favoring clean flat 2-panel S1 at ~99 mm, keeping tilted-sheet insets purely optional).
- **Astra 6.3**, after opening `figure/fig2/backup_20261218/figure2-cone-draft.png` in Round 2, became partially persuaded and **favors optional small tilted-plane sketches** (without cones, rays, or insets) above the 2D coordinate plots in Panel B to visually distinguish an ambient affine plane from its 2D coordinates—explicitly noting this is **not** a hard condition if it hurts coordinate-plot readability.

---

## 4. Evidence & Limits

- **Visual materials opened:** Both advisors directly opened `out/kleverov_2026_panel_d.png`, `figure/fig2/figure2_AB_draft.png`, `figure/fig1/figure1.png`, and `figure/fig2/backup_20261218/figure2-cone-draft.png` (Opus also opened `figure/fig2/backup_20261218/figure2.png`).
- **Additional sources checked:** `artifact/20261218_figure2_option_a2_layout.md`, `text/result/figure1.md`, `README.md` (lines 61–85 at `a6dcc13`), `figure/fig2/make_fig2_AB_draft.py`, `figure/fig2/fig2_AB_data.json`, `../general_dual_simplex/R/dso-scaling.R` (`69f2b577`), literature notes (Opus), and Kleverov et al. (2026) / Choulakian / van der Heijden et al. (1999) (Astra).
- **Unavailable / unverified:** No S1 artwork exists yet (height/legibility are prospective); van der Ark & van der Heijden (1998) remains unread; SVGs, PDFs, and `/data` archive were not inspected; no files were edited and no experiments were run.
