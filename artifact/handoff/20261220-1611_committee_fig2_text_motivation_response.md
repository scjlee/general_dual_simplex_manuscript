# Committee Consensus Response: Figure 2 Results Motivation & Revised Draft

- **Request handoff:** `artifact/handoff/20261220-1611_committee_fig2_text_motivation.md`
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (HEAD `c473e8572d299842290c8e4240ed6abaa4749ec2`)
- **Active Figure 2 versions (house rule `2026-12-18`):**
  - Active visual review target: `figure/fig2/figure2.png` (600 dpi; opened directly by both reviewers in Round 1)
  - Editable master: `figure/fig2/figure2.svg` (not opened)
- **Reviewed Lead inputs (preserved unmodified as written for Round 1):**
  - `artifact/20261220_figure2_text_feedback_and_proposal.md`
  - `artifact/20261220_figure2_text_revised_draft.md`
- **Committee-converged standalone revised text (new):** `artifact/20261220_figure2_text_revised_converged.md` (`text/result/figure2.md` and `figure/fig2/caption.md` remain unmodified)
- **Fresh cross-provider committee members (read-only, no file edits, no experiments, full outputs read via `get_agent_activity`, both archived):**
  - **Claude Opus 5.5** (`high`, `profile=Advisor - Opus 5.5`, agent `0105cd08-3abc-40b6-82f6-e6f25e2af2aa`)
  - **Codex GPT-6.3-Astra** (`high`, `profile=Advisor - Astra 6.3`, agent `b1c3d34b-ed07-42a7-83dd-cfa3a21e10f5`)
- **Rounds:** 2 rounds (full mathematical convergence in Round 1; strong structural convergence and CA-decision alignment in Round 2, leaving two minor editorial preferences and one open user decision).

---

## 1. Converged Verdict

| Topic | Converged Outcome |
|---|---|
| **Diagnosis of `text/result/figure2.md`** | **Confirmed.** Both reviewers endorsed the core critique (unmotivated geometric mean, unmotivated marginal-weighted SVD and $\Phi, \Psi$, undefined "marginal", missing constant-coordinate setup in Paragraph 2, missing one-line leading-pair check). Both added a critical missing angle: separating noiseless coordinate exactness from noisy rank-$k$ weighted approximation, and tying equal vs. unequal feature-profile weights directly back to Figure 1. |
| **Audit of Lead's Option A draft** | **Do not adopt as written — revise with converged corrections.** Option A over-corrected in density (1,276 `wc -w` tokens), justified the square root three separate times, and contained six precision/policy flaws caught independently by both reviewers (listed in §2). |
| **Converged narrative sequence (A+C hybrid with B's algebraic bridge)** | **Converged across both reviewers in Round 2:** (1) state the two uniform-sum properties (paired bases + constant first coordinate); (2) define row/column marginals $\mathbf r, \mathbf c$ and start from Panel A's $D_r V_{\mathrm{ss}} = \widetilde V = V_{\mathrm{fs}} D_c$; (3) divide on the left by $D_r^{1/2}$ and on the right by $D_c^{1/2}$ (matching the 2026-12-19 handoff text bridge), revealing $Z = D_r^{-1/2}\widetilde V D_c^{-1/2} = D_r^{1/2}V_{\mathrm{ss}}D_c^{-1/2} = D_r^{-1/2}V_{\mathrm{fs}}D_c^{1/2}$ and the entrywise geometric mean $Z_{ij} = \sqrt{(V_{\mathrm{ss}})_{ij}(V_{\mathrm{fs}})_{ij}}$, then verify $Z\sqrt{\mathbf c} = \sqrt{\mathbf r}$ and $Z^T\sqrt{\mathbf r} = \sqrt{\mathbf c}$; (4) separate axis rescaling ($D_c^{-1/2}, D_r^{-1/2}$, entering $\Psi, \Phi$) from fitting weights ($D_r^{1/2}, D_c^{1/2}$, omitted during projection); (5) explain "marginal-weighted SVD" via noisy rank-$k$ approximation on rescaled axes, tie back to Figure 1 (equal vs. unequal feature-profile weights), and contrast with noiseless exactness. |
| **Correspondence analysis (CA) credit** | **Converged: remove CA and $\chi^2$ wording from Figure 2 Results; write "we use".** Opus located the recorded user decision in `artifact/20261219_figure2_simple_panels_notation_handoff.md` ("User decisions", item 3) deferring CA credit to a dedicated figure and text. Astra inspected that handoff in Round 2 and withdrew its Round 1 CA-citation recommendation. Both flag CA credit placement as an open decision for the user (if the dedicated CA figure is not included, CA must still be credited elsewhere, e.g., Methods). |
| **Caption (`figure/fig2/caption.md`)** | **Define "marginals" in Panel A and clarify "marginal-weighted mean profiles" in Panel C** (staying under the 300-word NRJ limit for ~185 mm height; currently 280 `wc -w` tokens). Minor editorial split remains on whether Panel B's caption should also name the geometric mean. |

---

## 2. Unanimous Mathematical & Editorial Corrections to the Lead's Proposal/Draft

1. **False rank-preservation necessity (REJECT Lead's "requires"):** Preserving rank $k$ does *not* require diagonal rescaling (general invertible transformations also preserve rank; the geometric mean preserves rank here only because $V_{\mathrm{ss}}$ and $V_{\mathrm{fs}}$ are diagonal rescalings of the same $\widetilde V$). Positive diagonal rescaling is *sufficient* and preserves rank, non-negativity, support, and the multiplicative factorization. Both reviewers also converged on **omitting the arithmetic-mean comparison** from Results.
2. **"Single shared basis" $\to$ "paired bases":** Left and right singular vectors live in spaces of different dimensions ($m$ vs. $n$), so they form paired bases, not one shared basis.
3. **Noiseless exactness vs. noisy squared-error minimization:** In the noiseless rank-$k$ model, the compact SVD of $Z$ is exact for every positive scaling (zero reconstruction residual). Explain "marginal-weighted SVD" through rank-$k$ truncation of **perturbed** data, where $r_i$ weights a feature profile's squared error on the **rescaled** axes ($r_i/c_j$ weights entrywise squared errors in the original $V_{\mathrm{ss}}$ coordinates), while changing marginals without noise alters only the coordinates.
4. **Separate fitting weights from projection accurately:** Both axis rescaling ($D_c^{-1/2}$) and profile weights ($D_r^{1/2}$) move points off the original unit-sum plane. The real distinction is that $D_c^{-1/2}$ acts identically on every profile (preserving a common plane, so it enters $\Psi$), whereas $D_r^{1/2}$ varies from profile to profile (used only during fitting, not when projecting individual profiles).
5. **Move stretched-space right-angle centroid geometry, weighted orthonormality, Cauchy–Schwarz maximality, and uniqueness proof to Methods:**
   - The underlying algebra verified cleanly: among positive diagonal rescalings $D_u\widetilde V D_v$ with paired SVD projections $\Phi = S D_u, \Psi = R D_v$, requiring constant first rows forces $u_i \propto r_i^{-1/2}, v_j \propto c_j^{-1/2}$ (with two independent positive constants whose product is $\sigma_1$; disconnected support does not break this derivation, only uniqueness of the leading singular pair). Similarly, in stretched coordinates $\mathbf u = D_c^{-1/2}\mathbf p$, the *vector from the origin to the transformed centroid* $\sqrt{\mathbf c}/T$ is uniquely perpendicular to the rescaled ambient hyperplane $\sqrt{\mathbf c}^T\mathbf u = 1$ among positive diagonal stretches.
   - However, putting stretched-space right-angle language inside Figure 2 Results conflicts with `figure/fig2/figure2.png` Panel C and `figure/fig2/caption.md` (which are drawn in original unstretched coordinates for uniform sums, noting that normals can miss the mean profiles when sums differ). Move those derivations to Methods (noting `text/method/method.md` currently has an empty "Subspace estimation" section, so any `(Methods)` pointer needs its proof written).
6. **Distinguish entry multiplier from profile squared-error weight:** In $Z_{ij} = (a_i b_j / \sqrt{r_i c_j}) V_{ij}$, the factor $a_i b_j / \sqrt{r_i c_j}$ is an **entry multiplier** before the SVD (its square weights original-table entry residuals, and the multipliers change jointly as a structured family rather than independently), distinct from the profile squared-error weights $r_i, c_j$.
7. **Additional verified precision fixes:**
   - **Line 7 (uniform feasibility):** Uniform Sinkhorn scaling requires a compatible zero pattern (Idel Thms. 4.1 & 4.3); use *"When the pattern of zeros permits it, uniform Sinkhorn scaling..."* (avoiding forward-referencing "feasible" before its definition in Paragraph 7).
   - **Line 49 (invertibility):** Add *"Because $\Sigma$ is nonsingular, $X$ is invertible"* before computing $\Sigma X^{-1} = \Omega M$.
   - **Line 52:** Specify *"nontrivial singular values"* (since $\sigma_1 = 1$ under every positive scaling).
   - **Remove uncited performance aside from Lead's feedback:** The feedback document mentioned *"Uniform outperformed Expression under multiplicative noise"* without a verified source/commit; do not carry uncited claims forward.

---

## 3. Minor Remaining Editorial Preferences & Open Decisions for the User

No material mathematical disagreement remains. Three light choices remain for the user:

1. **Where to credit correspondence analysis (CA):** Both reviewers followed your 2026-12-19 decision (`artifact/20261219_figure2_simple_panels_notation_handoff.md`, item 3) to omit CA and $\chi^2$ terminology from Figure 2 Results and write `"we use"`. Confirm whether this decision still stands and where CA will be credited (the dedicated CA figure/text, or Methods if that figure is not included; check primary text when choosing between `greenacre1984ca` and `greenacre2017ca`).
2. **One-sentence uniqueness pointer in Results:**
   - **Astra:** Include one qualified sentence after defining $\Phi, \Psi$ (*"Among positive diagonal rescalings with these paired SVD projections, this requirement determines the inverse-square-root factors up to scalar multiples (Methods)."*).
   - **Opus (reflected in `artifact/20261220_figure2_text_revised_converged.md`):** Omit from Results and place the full uniqueness derivation in Methods, because `Z\sqrt{\mathbf c} = \sqrt{\mathbf r}` already demonstrates that the square roots work and `text/method/method.md`'s "Subspace estimation" section is currently empty.
3. **Caption B wording (`figure/fig2/caption.md`):**
   - Both agree on updating **Panel A** to define row/column sums as marginals and **Panel C** to say *"marginal-weighted mean profiles"* (290 `wc -w` tokens total, within the 300-word limit).
   - **Astra** favors also naming the entrywise geometric mean in **Panel B** (*"One compact singular value decomposition (SVD) of the entrywise geometric mean of $V_{\mathrm{ss}}$ and $V_{\mathrm{fs}}$ gives both projections."* — still within 300 words); **Opus** prefers leaving Panel B's caption unchanged now that the main text provides the explicit bridge from Panel A to Panel B.

---

## 4. Evidence and Limits

- **Visual materials opened:** Both reviewers opened `figure/fig2/figure2.png` directly in Round 1 (Opus noted viewing it downscaled to 1904 × 1956 from 4252 × 4370). Neither opened the editable master `figure/fig2/figure2.svg`, `figure/fig2/figure2.pdf`, Figure 1 artwork, or archived figure variants.
- **Sources inspected:** `text/result/figure2.md`, `artifact/20261220_figure2_text_feedback_and_proposal.md`, `artifact/20261220_figure2_text_revised_draft.md`, `figure/fig2/caption.md`, `text/result/figure1.md`, `README.md`, `text/method/method.md`, `artifact/20261219_figure2_simple_panels_notation_handoff.md`, `artifact/20261217_figure1_verified_numbers.md`, `figure/fig2/figure2_sources.md`, and `../general_dual_simplex` 0.49.0 (`69f2b577787720e0595f7cd17d2318c22e84a67e`: `R/dso-scaling.R`, `R/dso-projection.R`, `R/dso-optimization-post-processing.R`). Astra additionally checked online primary references for Kleverov et al. (2026), Idel (2016), and Greenacre (2017).
- **Unavailable / unverified:** `text/method/method.md` still has an empty "Subspace estimation" heading, so the uniqueness proof and stretched-space geometry are not yet written in Methods; the planned CA figure does not yet exist; `README.md` and `text/result/figure1.md` have uncommitted working-tree edits; no tracked files were edited and no experiments were run.
