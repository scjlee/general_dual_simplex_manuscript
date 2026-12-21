# Committee Review Handoff (Round 1 of max 2): User's 7 Points & Lead Evaluation on `text/result/figure2.md`

- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (working-tree `text/result/figure2.md`, 79 lines, edited atop HEAD `c473e8572d299842290c8e4240ed6abaa4749ec2`)
- **Workspace ID:** `wks_abf130d2b9ce4603`
- **Active Figure 2 versions (house rule `2026-12-18`):**
  - Active visual review target: `figure/fig2/figure2.png` (600 dpi)
  - Editable master: `figure/fig2/figure2.svg`
- **Target journals:** *Nature Methods*, *Nature Communications*, *Genome Biology* (plain, active English favoring geometric and statistical intuition over avoidable jargon)

## User's 7 Feedback Points (verbatim)

1. `[line 3]` opening is not natural. Prefer directly starting from notation and introducing DualSimplex.
2. Transitions between spoken language and math are not smooth. For example `[l6]`: *"This makes all three matrices proportional by scalar factors."*
3. `[l11]` Dislikes `"Could we use unequal row..."`. Reads like asking random problems; Paragraph 1 already states the challenge and serves as the transition to the solution. Polish the bridge.
4. `[l17]` Directly states our solution. Needs motivation about *"how"* we can arrive at this solution. User considers this paragraph the weakest part of the current draft.
5. `[l39]` Dislikes em dashes. (Note: em dashes also appear at `[l68]`.)
6. `[l60]` This paragraph (`lines 60–62`) interrupts the *"Any diagonal scaling → tunable choice"* flow, lacks clear context, and makes the reader guess what it says.
7. `[l72–l79]` Figure 2 implicitly presents the theory in the noiseless setting through *"factorizable $V$"*. User does not want to directly talk about noise, perturbation, or real data here, planning to bring them up with experiment results in following figures and Discussion.

## Files to Inspect

1. `text/result/figure2.md` — current working-tree draft (79 lines).
2. `artifact/20261220_figure2_user_7points_evaluation.md` — Lead's point-by-point evaluation of the user's 7 points (including Candidates 4A vs. 4B for `[l17]` and Constraints A–C for Point 7).
3. `figure/fig2/figure2.png` — active visual review target (open directly, especially checking Panel E's `V_obs` and `Ŵ × Ĥ` labels relative to Point 7).
4. `figure/fig2/caption.md`, `text/result/figure1.md`, `README.md`, and `artifact/20261219_figure2_simple_panels_notation_handoff.md` (recorded user decisions: no CA credit in Figure 2; informal main text; $V = WH$ vs. $V_{\mathrm{obs}}$).

## Committee Tasks (Round 1)

Please review BOTH the user's 7 points AND the Lead's evaluation:

1. **Audit each of the 7 points and the Lead's evaluation:** Where do you agree, disagree, or see subtle mathematical/narrative traps?
2. **Focus on `[l17]` (Point 4 — motivating *how* we arrive at `Z`):** Compare Candidate 4A (even multiplicative split of row and column normalizations), Candidate 4B (deducing `-1/2` from restoring constant first rows), or a better alternative. Propose concrete wording for lines 17–28 that truly motivates *how* we arrive at `Z` without feeling like a "notice that" leap or turning into a textbook proof.
3. **Focus on `[l60–62]` (Point 6):** Confirm whether compressing lines 60–61 into one plain-English coupling sentence (moving `Σ X^{-1} = Ω M` and first-coordinate mass extraction to Methods) preserves mathematical rigor while fixing the flow into *"Scaling is therefore a tunable choice..."*.
4. **Focus on Point 7 (`[l72–l79]` plus `l9`, `l66`, `l70`):** How do we strictly respect the user's wish not to directly discuss noise, perturbation, or real data in Figure 2 Results **without** (a) breaking alignment with `V_obs` and `Ŵ × Ĥ` printed in `figure/fig2/figure2.png` Panel E, (b) re-introducing the mathematical flaw on exact rank-`k` reconstruction error at line 66, (c) misrepresenting Fig. 1E,F at line 9, or (d) hiding that Panel D is an exact `V = WH` example? Provide concrete suggested replacement wording for lines 64–79 (and lines 3–16).

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
