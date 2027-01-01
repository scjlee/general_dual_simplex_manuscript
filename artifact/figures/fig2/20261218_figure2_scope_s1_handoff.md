# Session Handoff: Figure 2 Scope S1 Redesign, Non-Unit-Total Math & Backup (2026-12-18)

## Context

This session (Lead: Antigravity / Gemini 4 Neon, repository `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`, HEAD `3a434f8eba7fca2a5d2e31ce939b04efd6a75ea5`, workspace `wks_abf130d2b9ce4603`) took over from `artifact/20261218_figure2_bridge_redesign_handoff.md`, ran **three independent fresh read-only committees** (`Claude Opus 5.5` high + `Codex GPT-6.3-Astra` high; all six advisors read via `get_agent_activity` and archived; zero experiments run), backed up all prior Figure 2 files into `figure/fig2/backup_20261218/` (committed in `3a434f8`), built and visually verified an initial 180 × 128 mm Panels 2A–2B draft (committed in `3a434f8`), and then rebuilt `figure/fig2/figure2_AB_draft.{svg,pdf,png}` (currently uncommitted on top of `3a434f8`) into the user-approved lean **Scope S1** design (`180 × 99 mm`, flat 2D triangles, Kleverov-style 2-equation centerpiece, no unit-total constraint).

## Verified Conclusions

- **Core Figure 2 message & scope (Scope S1 — unanimously endorsed by committee `20261218-2306`):**
  - Reduce main Figure 2 to **one headline message** focused on **plural simplex planes** + **arbitrary positive scaling** (*"For any positive scaling, one marginal-weighted SVD identifies both simplex planes"*; subline: noiseless nonnegative rank-$k$ mixture, corners remain to be fitted), keeping vertex coupling inside the figure as Equation 2 rather than overloading the headline.
  - **2-panel lean layout:** Panel A is a single clean row (`Uniform totals` and `Original totals (Expression, Ṽ = V*)` flanking `Any positive scaling` with `Ṽ = D_a V* D_b = W̃ M H̃` and `D_r V_ss = Ṽ = V_fs D_c`; Panel A's bottom convex-combination strip row was removed, with the convex-combination explanation moving to one caption sentence). Panel B has enlarged **flat 2D** Feature and Sample simplex planes (`47.5 × 47.0 mm`, `Axis 2` / `Axis 3`, `noiseless features/samples`, `corners (unknown in practice)`) flanking a double-bordered Kleverov-inspired 2-equation centerpiece (`Z = D_r^{-1/2} Ṽ D_c^{-1/2} =(SVD)= S_k^T Σ_k R_k` and `Ω M X = Φ Ṽ Ψ^T = Σ_k`), with `Ψ = R_k D_c^{-1/2}` and `Φ = S_k D_r^{-1/2}` on directed projection arrows and undirected coupling connectors (`links X`, `links Ω`).
  - **Downstream panels demoted:** Proposed Panel 2C (Uniform vs. Expression noiseless scatterplots) moves to Supplement (keep entry multiplier $a_i b_j / \sqrt{r_i c_j}$ as one sentence in Results text); proposed Panel 2D (GDS workflow) moves to Methods or the opening panel of Figure 3.
- **No unit-total constraint (`∑_{ij} Ṽ_{ij} = T > 0` arbitrary — user choice, math verified by committee `20261218-2306` & numerically to `≤ 2.6e-16` on `T = 56,209.80`):**
  - Neither `∑ Ṽ = 1` nor `T` / `1/√T` appears in the Figure 2 artwork; `V_ss`, `V_fs`, `D_r V_ss = Ṽ = V_fs D_c`, `Z`, `σ₁ = 1`, `Φ`, `Ψ`, and `Ω M X = Φ Ṽ Ψ^T = Σ_k` hold identically for any positive `T`, and Expression scaling is literally `Ṽ = V*` (`D_a = I, D_b = I`).
  - In Methods/caption (respecting Astra's dimension fix for $m \neq n$): $\Phi_{1i} = \Psi_{1j} = T^{-1/2}$ for all $i, j$ (never write $\Phi_{1,\ast} = \Psi_{1,\ast}$), $X_{\ast,1} = T^{-1/2}\mathbf{1}_k$, $\Omega_{1,\ast} = T^{-1/2}\mathbf{1}_k^T$, $\sum_t M_{tt} = T$, conditional recovery $M_{tt} = \sqrt{T}(X^{-1})_{1,t} = \sqrt{T}(\Omega^{-1})_{t,1}$, and Uniform $Z = (\sqrt{mn}/T)\widetilde{V}$. Because $\Phi, \Psi, \Omega, X$ scale as $T^{-1/2}$, any future multi-scaling Supplement comparison using shared axis limits must normalize scalings to a common $T$ (e.g., $T = 1$, matching `ScaleDSO`'s internal `a = 1/sum(Y)`).
- **Keeping rank-$k$ model vs. dropping `_k` subscripts (discussed in final turn, not yet applied to SVG):**
  - The **noiseless nonnegative rank-$k$ mixture assumption** (`V* = W H`) cannot be dropped (without it, full-rank/noisy tables have no low-dimensional mixture simplices or `Ω M X = Σ`).
  - The **`_k` subscripts** (`S_k, Σ_k, R_k`) and the `S_k = S_{1..k,*}, R_k = R_{1..k,*}` line *can* be dropped from the artwork (`Z =(SVD)= S^T Σ R`, `Ψ = R D_c^{-1/2}`, `Φ = S D_r^{-1/2}`, `Ω M X = Φ Ṽ Ψ^T = Σ`), matching Kleverov's Panel d (`out/kleverov_2026_panel_d.png`), under either full SVD (zeros beyond `k`, rectangular `Ω`/`X` in Methods) or compact SVD (all `k` nonzero components, square invertible `Ω, M, X, Σ`).
- **Additional committee-verified mathematical & manuscript catches:**
  - **Scaling ↔ separable-weight SVD equivalence theorem (`20261218-1638` §2C):** For connected $V \ge 0$, varying positive scaling spans all positive row-and-column-weighted SVDs of $V$ up to overall scale (for Methods + one Results sentence).
  - **Uniqueness guardrail (`20261218-1638` §2B):** Make no uniqueness claim for $Z$ in Figure 2 or main text (rank deficiency admits an $((m-k)+(n-k))$-D family preserving constant first coordinate on the mixture planes and diagonal link). Proposed `2026-12-18` house rule pending user approval.
  - **Novelty guardrail (`20261218-2306`):** Neither arbitrary-marginal CA (Choulakian §4) nor Kleverov's uniform diagonal link (Eqs. 8, 10) is novel alone, and van der Ark & van der Heijden (1998) remains unread; keep `"to our knowledge"` for the combined general-scaling coupling.
  - **Updated `text/result/figure1.md` & `text/method/method.md` fixes logged in `todo.md` (`20261218-2151`):** Fix causal overclaims/proportionality regression at lines 5–7 and 71, prefix `"Uniform Sinkhorn scaling"`, restore 16-run Normal exclusion (line 50), build planned covariance supplement (line 59; current `figure/fig2S/` is stale and to be renumbered), fix mean-preserving clipped Normal shift (`method.md:29–31`) and NB squared depth factor (`method.md:35–37`), and reconcile Fig. 1 vs. Fig. 4 binning/ordering if Candidate 3 becomes Figure 3.
  - **Figure 3 candidate ranking (`20261218-2151`):** Candidate 3 (current Fig. 4 controlled simulations) → Candidate 1 (CA + categorical data) → Candidate 2 (real biological data, e.g., TCGA HNSC).

## Active Files

- **Rebuilt Scope S1 prototype (uncommitted on top of `3a434f8`; `180 × 99 mm`, `inkscape --query-all` clean, 600 dpi PNG visually inspected):**
  - `figure/fig2/figure2_AB_draft.svg`, `figure/fig2/figure2_AB_draft.pdf`, `figure/fig2/figure2_AB_draft.png`
  - `figure/fig2/make_fig2_AB_draft.py`, `figure/fig2/fig2_AB_data.json`, `figure/fig2/package_commit.txt`, `figure/fig2/README.md`
- **Blueprint & task tracker (uncommitted updates on top of `3a434f8`):** `artifact/20261218_figure2_option_a2_layout.md`, `todo.md`.
- **Backup & reference visuals:** `figure/fig2/backup_20261218/` (committed in `3a434f8`; holds prior `figure2.svg`, `figure2-cone-draft.svg`, `panelC/`, scripts, notes), `out/kleverov_2026_panel_d.png` (ignored `out/`, user-uploaded Kleverov Panel d screenshot).
- **Committee review records from this session (all committed in `3a434f8` or `fcf5ccf`):**
  - `artifact/handoff/20261218-1638_committee_fig2_messages_and_a2_review{_response,}.md`
  - `artifact/handoff/20261218-2151_committee_fig2_a2_layout_and_fig1_bridge_edits{_response,}.md`
  - `artifact/handoff/20261218-2306_committee_fig2_scope_reduction_and_kleverov_box{_response,}.md`
- **Pre-existing unrelated dirty/untracked files (untouched):** `figure/fig1/caption.md`, `text/method/method.md`, `figure/fig1/panelD/standalone/*`, `figure/extra/backup_weighted_center/`.

## Open Decisions

1. **Drop `_k` subscripts in `figure2_AB_draft.*`?** Whether to remove `S_k, Σ_k, R_k` and the `S_k = S_{1..k,*}, R_k = R_{1..k,*}` line from Panel B (keeping `"noiseless nonnegative rank-k"` in the header/caption), and whether to describe plain `S, Σ, R` as **full SVD** (zero singular values past `k`) or **compact SVD** (all `k` nonzero components).
2. **`README.md` notation sync for no unit total:** Update `README.md:61–85` from unit total (`∑ Ṽ = 1`, `Φ_{1,*} = 1^T`) to general positive `T` (`Φ_{1i} = Ψ_{1j} = T^{-1/2}`, `M` summing to `T`), or keep `T = 1` in `README.md` with an explicit note.
3. **Figure 3 direction (still undecided):** Candidate 3 (current Fig. 4 simulations — committee's #1 pick), Candidate 1 (CA + classical categorical data), or Candidate 2 (real biological data like TCGA HNSC).
4. **Proposed `2026-12-18` uniqueness house rule (`AGENTS.md`):** Pending user approval (*"Before claiming uniqueness, name the object (weighting, conditional vertex reconstruction or nonnegative factorization), the allowed transformations, and the domain on which the constraints hold."*).

## Next Step

Confirm Open Decision 1 (drop `_k` subscripts + full vs. compact SVD wording) and inspect `figure/fig2/figure2_AB_draft.png`. If approved (or after that quick polish), run a fresh cross-provider review on the final S1 Figure 2 + updated `README.md` / `text/result/figure2.md` before committing and promoting over `figure/fig2/figure2.svg` (and recording in `artifact/decisions.md`), then execute the `text/result/figure1.md` and `text/method/method.md` edits tracked in `todo.md`.
