# Committee Review Handoff: Polished `text/result/figure2.md`

- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (working tree `text/result/figure2.md` edited atop HEAD `c473e8572d299842290c8e4240ed6abaa4749ec2`, 1,134 `wc -w` tokens)
- **Workspace ID:** `wks_abf130d2b9ce4603`
- **Active Figure 2 versions (house rule `2026-12-18`):**
  - Active visual review target: `figure/fig2/figure2.png` (600 dpi)
  - Editable master: `figure/fig2/figure2.svg`
- **Target journals:** *Nature Methods*, *Nature Communications*, *Genome Biology* (plain, active English favoring geometric and statistical intuition over avoidable jargon)

## User Instructions Being Verified

The user asked the Lead to edit and polish `text/result/figure2.md` with four explicit constraints:
1. Keep the user's new narrative arc (opening with DualSimplex's scalar proportionality and the Fig. 1E,F failure mode; deferring $D_a, D_b$ until after the $Z, \Phi, \Psi$ motivation; removing technical zero-pattern edge cases from the opening).
2. Keep the geometric argument uninterrupted (finish the constant first coordinate / Fig. 2C geometry and linked-simplices $\Omega M X = \Sigma$ argument before presenting the perturbed-data marginal-weighted squared-error interpretation).
3. Remove zero/connectivity edge cases from the GDS workflow paragraph.
4. Avoid `"noiseless"` wording that could make readers think the method does not work on real noisy data (aligning with the 2026-12-19 decision to write $V = WH$ for factorizable data and $V_{\mathrm{obs}}$ for perturbed data, without making false claims that Panel D or exact identities include noise).

The user asked the committee to review this edit so the Lead can apply one round of committee-driven updates.

## Files to Inspect

1. `text/result/figure2.md` — newly edited and polished working-tree draft (main review target).
2. `figure/fig2/figure2.png` — active visual review target (open directly to verify visual–text alignment).
3. `figure/fig2/caption.md`, `text/result/figure1.md`, `text/method/method.md`, `README.md`, and `artifact/20261219_figure2_simple_panels_notation_handoff.md` (recorded user decisions: no CA credit in Figure 2; informal main text).

## Review Tasks

Please perform a focused, surgical review of `text/result/figure2.md` for a single polish-and-fix update pass:

1. **Mathematical accuracy & honesty without `"noiseless"` wording:**
   - Verify every mathematical identity, assumption, and implication in `text/result/figure2.md` (especially avoiding overclaiming what unequal sums break, distinguishing exact factorizable $V = WH$ from perturbed $V_{\mathrm{obs}}$ accurately without using `"noiseless"`, checking that Panel D is honestly described as an illustrative example from $V = WH$, and ensuring no premature claims about noisy recovery accuracy).
2. **Narrative flow & uninterrupted geometry:**
   - Check whether keeping the geometric argument uninterrupted (`Z` → `Φ, Ψ` → constant first coordinate `1/√T` → `Ṽ = D_a V D_b` & `Ω M X = Σ` → marginal-weighted squared-error interpretation & prescribed marginals → GDS workflow) flows smoothly, and flag any remaining forward references (such as introducing `"marginal-weighted SVD"` in the SVD paragraph before the squared-error explanation, or `(Methods)` pointers to currently empty Methods headings).
3. **Compliance with user constraints & journal style:**
   - Confirm zero/connectivity edge cases are cleanly removed without leaving logical holes, CA remains uncredited (`"we use"`), terminology is consistent (`"weight"` vs. `"entry multiplier"`, `"marginals"`, `"Expression"`, `"Uniform"`), and prose reads crisply for *Nature Methods* / *Nature Communications* / *Genome Biology*.
4. **Actionable edit list:**
   - Give a concise, line-numbered list separating **Must fix** (mathematical/logical/factual blockers) from **Recommended polish** (tighter wording), with exact replacement sentences where helpful.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
