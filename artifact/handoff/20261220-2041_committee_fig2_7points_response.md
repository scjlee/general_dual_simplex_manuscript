# Committee Consensus Response (2 Rounds): User's 7 Points & Updated `text/result/figure2.md`

- **Request handoff:** `artifact/handoff/20261220-2041_committee_fig2_7points_round1.md`
- **Lead evaluation audited:** `artifact/20261220_figure2_user_7points_evaluation.md`
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (working-tree `text/result/figure2.md` edited atop HEAD `c473e8572d299842290c8e4240ed6abaa4749ec2`)
- **Active Figure 2 versions (house rule `2026-12-18`):**
  - Active visual review target: `figure/fig2/figure2.png` (600 dpi; opened directly by both reviewers in Round 1)
  - Editable master: `figure/fig2/figure2.svg` (not opened)
- **Fresh cross-provider committee members (read-only, no file edits, no experiments, full Round 1 & Round 2 outputs read via `get_agent_activity`, both archived):**
  - **Claude Opus 5.5** (`high`, `profile=Advisor - Opus 5.5`, agent `a05c8fab-dde0-4e4c-8cd9-e2ef898b783e`)
  - **Codex GPT-6.3-Astra** (`high`, `profile=Advisor - Astra 6.3`, agent `cdefeb58-362a-458e-8b9e-5b8b06f03ae5`)
- **Rounds:** 2 rounds (max 2 cap honored; full mathematical and narrative convergence achieved).

---

## 1. Converged Resolutions of the User's 7 Points

1. **Opening (`[l3]`):** Start directly from notation (`Let V = WH be a non-negative matrix of rank k...`) and introduce DualSimplex's Uniform scaling.
2. **Smooth prose $\leftrightarrow$ math transitions (`[l6]` and throughout):** Lead with plain-English takeaways before formulas (`Because all row sums are equal... This makes all three matrices proportional...`, and plain-English openings before $\Phi\widetilde V\Psi^T = \Sigma$ and the leading-pair check).
3. **Declarative bridge (`[l11]`):** Removed the rhetorical question; bridged directly from the Fig. 1B,E observation (`Uniform scaling shifted most of the observed variance into low-expression features under three of the four tested models, the same models in which recovery was poor (Fig. 1B,E)`) to allowing unequal row and column sums. Both reviewers converged on dropping Fig. 1F from this citation (no noise decomposition needed here).
4. **Motivating *how* we arrive at `Z` (`[l17]`):** Combined Astra's entry-by-entry multiplicative geometric-mean construction (`Z_{ij} = \sqrt{(V_{\mathrm{ss}})_{ij}(V_{\mathrm{fs}})_{ij}}`) with Opus's mutual-mapping payoff (`just as a uniformly scaled matrix maps constant vectors to constant vectors, Z maps \sqrt{\mathbf c} to \sqrt{\mathbf r} and Z^T maps \sqrt{\mathbf r} back to \sqrt{\mathbf c}`), addressing the shared Round 1 catch that symmetry and rank preservation alone do not select the half-power.
5. **No em dashes (`[l39]` and `[l68]`):** Removed all em dashes throughout `text/result/figure2.md` (preserving only the en dash in `Sinkhorn–Knopp`).
6. **Compressed coupling paragraph (`[l60–62]`):** Replaced the abrupt $\Sigma X^{-1} = \Omega M$ inversion block with one plain-English sentence linking the shared constant first coordinate $1/\sqrt T$ to conditional determination of $\Omega$ and $M$ for a given SVD of $Z$ and total $T$ (Methods), keeping `"can change"` before flowing straight into `"Scaling is therefore a tunable choice..."`.
7. **Theory scope without noise/perturbation/real-data wording (`[l72–79]` plus `l10`, `l66`, `l70`):** Removed all occurrences of `"noise"`, `"noiseless"`, `"perturbed"`, `"residual"`, `"depth-corrected"`, and `"In practice"`. Both reviewers converged on explaining marginal weighting purely within factorizable $V = WH$ via the exact weighted-distance identity verified for arbitrary $T > 0$:
   $$\sum_{\ell=2}^k \sigma_\ell^2 = \sum_i r_i \sum_j \frac{((V_{\mathrm{ss}})_{ij} - c_j/T)^2}{c_j} = \sum_j c_j \sum_i \frac{((V_{\mathrm{fs}})_{ij} - r_i/T)^2}{r_i}.$$
   Kept `V_{\mathrm{obs}}` (observed input matrix), `corners (vertices)`, `\widehat W, \widehat H`, and least-squares component scaling (`bring the column sums of \widehat H close to one`) to stay aligned with Panel E of `figure/fig2/figure2.png` and `R/dso-optimization-post-processing.R`.

## 2. Round 2 Corrections Applied Before Polishing

- **Fixed line 74 blocker (both):** Changed *"the squared nontrivial singular values of $Z$ equal the sum..."* to *"the sum of the squared nontrivial singular values of $Z$ equals the total squared distance..."*.
- **Fixed line 10 blocker (both):** Replaced Round 1 C2 (*"upweighted low-expression features, which coincided with poor recovery"*) with the exact Fig. 1B,E observation (*"shifted most of the observed variance into low-expression features under three of the four tested models, the same models in which recovery was poor (Fig. 1B,E)"*), dropping Fig. 1F.
- **Fixed line 73 tautology (Opus):** Replaced *"the compact SVD reproduces $Z$ exactly"* with *"$Z$ has rank $k$ under every positive diagonal scaling, so $k$ singular vectors on each side reproduce it exactly"*.
- **Qualified common total $T$ (Astra):** Added *"For a common total $T$"* before comparing Uniform ($T/m$) vs. Expression profile weights.
- **Separated feasible sums from entry multipliers (Astra):** Decoupled prescribing feasible sums from the entry multiplier $a_i b_j / \sqrt{r_i c_j}$ (accounting for disconnected support).
- **Tightened wording (both):** Explicitly wrote `$Z$ maps $\sqrt{\mathbf c}$ to $\sqrt{\mathbf r}$ and $Z^T$ maps $\sqrt{\mathbf r}$ back to $\sqrt{\mathbf c}$` with `"just as"` instead of `"whereas"`; refined `D_r^{1/2}` (`weighting its squared contribution to $Z$ by $r_i$`); dropped `"As in any matrix factorization,"`; removed `"evenly / half of each"` redundancy.

## 3. Open Dependencies Noted for Methods & Caption (Not Blockers)

- Empty stubs in `text/method/method.md` still need the coupling derivation ($\Sigma X^{-1} = \Omega M$), weighted-distance identity, least-squares scale fit (with package version/commit), feasibility/Sinkhorn conditions, and connected-support condition (`R/dso-projection.R:127–130`).
- `figure/fig2/caption.md` still uses `"noiseless"` (A, D), `"perturbed V_obs"` (E), and `"corners"` (E) vs. `"vertices"` — flagged for user decision.
- Panel D archive identity remains unverified (`figure/fig2/figure2_sources.md`).
