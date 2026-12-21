# Committee Review Response & Applied Update: Polished `text/result/figure2.md`

- **Request handoff:** `artifact/handoff/20261220-1823_committee_fig2_polished_review.md`
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (working-tree `text/result/figure2.md` edited atop HEAD `c473e8572d299842290c8e4240ed6abaa4749ec2`)
- **Active Figure 2 versions (house rule `2026-12-18`):**
  - Active visual review target: `figure/fig2/figure2.png` (600 dpi; opened directly by both reviewers)
  - Editable master: `figure/fig2/figure2.svg` (not opened)
- **Fresh cross-provider committee members (read-only, no file edits, no experiments, full outputs read via `get_agent_activity`, both archived):**
  - **Claude Opus 5.5** (`high`, `profile=Advisor - Opus 5.5`, agent `ec27421d-407c-44a0-88ac-4e05ca0d1e96`)
  - **Codex GPT-6.3-Astra** (`high`, `profile=Advisor - Astra 6.3`, agent `4fbc230b-9950-4de6-b873-0e3689d855ab`)
- **Outcome:** Both reviewers endorsed the uninterrupted geometric narrative order, verified every displayed equation and inline identity, confirmed all four user constraints were met, and converged on all must-fix items. One round of committee-driven updates was applied directly to `text/result/figure2.md`.

---

## 1. Must-Fix Items Caught by Committee and Applied

1. **False invariance claim + weighting ambiguity (old line 62; both reviewers):** Replaced *"for any positive marginals, so changing them alters only the coordinates"* (which contradicted the prior paragraph noting that masses and nontrivial singular values can change, and ignored target feasibility) with an exact split: for factorizable $V = WH$, the rank-$k$ SVD reproduces $Z$ without error under every positive diagonal scaling; on perturbed $V_{\mathrm{obs}}$, scaling distributes the rank-$k$ squared reconstruction error on the rescaled axes as a sum over feature profiles weighted by $r_i$, or equivalently over sample profiles weighted by $c_j$.
2. **Model vs. algorithm input distinction (old lines 3–4; Astra):** Changed *"DualSimplex starts from a rank-$k$ non-negative factorization $V = WH$"* to *"To understand the uniform scaling used by DualSimplex #ref:Kleverov&, consider a non-negative matrix $V = WH$ of rank $k$, with $m$ features, $n$ samples and $k$ non-negative components. DualSimplex multiplies rows and columns by positive multipliers..."* so readers do not think DualSimplex requires known factors or exact factorizable input.
3. **Double meaning of `"weights"` & premature `"common plane"` (old line 36; Opus + Astra):** Removed `"weights"` for $D_r^{1/2}$ (reserving `"weight"` strictly for squared-error weights $r_i, c_j$), removed premature `"common plane"`, and split the sentence into three crisp statements distinguishing axis rescaling ($D_c^{-1/2}$) from individual profile scaling ($D_r^{1/2}$).
4. **Citation mismatch on equal profile weights (old line 63; both reviewers):** Removed the `(Fig. 1E,F)` citation from the algebraic equal-weight sentence (Fig. 1E,F shows variance shares; equal profile weights follow algebraically from $r_i = T/m$), retaining `(Fig. 1E,F)` in Paragraph 1 where variance shares are reported.
5. **Undefined `"feasible"` & non-sequitur `"Because"` clause (old line 64; Opus + Astra):** Defined `"feasible sums"` in one plain phrase (*"positive row and column sums that are attainable by rescaling rows and columns"*) without reintroducing zero-pattern technicalities, kept the entry multiplier $a_i b_j / \sqrt{r_i c_j}$ cleanly separate from Sinkhorn–Knopp convergence, and split into two sentences.

## 2. Recommended Polish Applied

- **Opening & Paragraph 2:** Named `(Uniform scaling; Fig. 2A, top)` and capitalized `Uniform scaling` consistently; split old line 7 and wrote *"We can choose constant vectors as the leading singular pair"*; added *"In our simulations"* to the Fig. 1E,F sentence; tightened the bridge question and removed the dangling modifier in Paragraph 2.
- **Matrix & geometry precision:** Replaced *"divide this relation on the left by $D_r^{1/2}$"* with *"multiply this relation on the left by $D_r^{-1/2}$ and on the right by $D_c^{-1/2}$"*; dropped redundant `"entrywise"` in *"Each entry ... is therefore the geometric mean"*; introduced `"which we call the marginal-weighted SVD (Fig. 2B)"` as a name; clarified component masses as *"product of its column sum in $D_a W$ and its row sum in $H D_b$"*; specified *"for a given decomposition of $Z$ and total $T$"* and *"for every positive diagonal scaling of $V$"*.
- **Panel D & workflow:** Replaced *"Invariance"* with *"Scaling is therefore a tunable choice rather than a fixed requirement"*; wrote *"simulated as $V = WH$ without added noise"* for Panel D (transparent without using `"noiseless"`); split the GDS workflow into two sentences after subspace estimation; specified *"For deconvolution, GDS fits component scales by least squares..."*.

## 3. Follow-Up Items Outside `text/result/figure2.md` (Not Edited Here)

- **`figure/fig2/caption.md`:** Both reviewers noted that Panels A and D in the caption still use the word `"noiseless"` (and Panel A does not yet define `"marginals"` or $D_a, D_b$; current caption is 280/300 words).
- **`text/method/method.md`:** Both reviewers noted that the `(Methods)` pointers in `text/result/figure2.md` point to currently empty *"Prescribed marginal scaling"* and *"Subspace estimation"* headings; those sections must be populated before submission, including the connected-support requirement (`../general_dual_simplex/R/dso-projection.R:127`) now removed from Results.

## 4. Evidence and Limits

- **Visuals opened:** Both reviewers directly opened `figure/fig2/figure2.png` (Astra also opened `figure/fig1/figure1.png`; Opus viewed `figure/fig2/figure2.png` downscaled to 1904 × 1956 from 4252 × 4370). Neither opened `figure/fig2/figure2.svg` or `figure/fig2/figure2.pdf`.
- **Sources checked:** Working-tree `text/result/figure2.md`, `figure/fig2/caption.md`, `figure/fig2/figure2_sources.md`, `text/result/figure1.md`, `text/method/method.md`, `README.md`, `artifact/20261219_figure2_simple_panels_notation_handoff.md`, `artifact/20261217_figure1_verified_numbers.md`, and `../general_dual_simplex` 0.49.0 (`69f2b577787720e0595f7cd17d2318c22e84a67e`: `R/dso-scaling.R`, `R/dso-projection.R`, `R/dso-optimization-post-processing.R`).
- **Limits:** Primary papers (Kleverov et al., Idel) were not re-inspected; Panel D's original simulation archive remains unverified per `figure/fig2/figure2_sources.md`; Opus disclosed reduced independence because earlier Opus 5.5 instances contributed to prior drafts of the middle paragraphs; no experiments were run and no commit was created.
