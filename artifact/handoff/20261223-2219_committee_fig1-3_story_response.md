# Committee response: do Figures 1–3 tell one story?

Brief: `artifact/handoff/20261223-2213_committee_fig1-3_story.md`. Reviewers: gpt-6.3-astra (high, `55963702-4821-41bb-8dc5-61c3431c5b1e`) and gemini-4-neon (xhigh, `c87c2937-5f5f-4a2a-a48b-fd1ef6128016`), fresh context, both archived. They opened the three images and six crops before the brief, captions and text. One round. Lead's condensed record (Claude Opus 5.6), not verbatim.

They saw Figure 1 with "Uniform" labels. The user had "Uniformly scaled" and "Scaled" restored afterwards.

**Verdicts.** Figure 1: minor (both). Figure 2: ready (Astra), minor (Neon). Figure 3: minor (both).

**Cold read.** Both told the intended story: uniform scaling fails, the sums can be chosen, other choices repair recovery on the same benchmark. Both noticed that Expression and Landa coincide. Neither predicted correspondence analysis for Figure 4: both expected real data and scaling choice.

**Agreed**

- 1A: add the pipeline as text steps in the existing box (scale, SVD subspaces, simplex vertices). A drawn pipeline costs too much space; leaving it to the text loses readers at 1C.
- 2D: keep the marker example. Landa would look like a copy of Expression and weaken "any feasible sums".
- 2A: name Landa under "Any feasible choice of sums".
- 3A: "Standardized matrix (Z)" should read "Marginal-weighted matrix (Z)", as in 2B. 3B should say Z and SNR 10, and 1E–F SNR 10.
- 3D: W before H, as in 1B–C and 3E.
- 3C: Landa hides Expression in the scree plots.

**One reviewer only**

- Astra: a heading over 3D–E, "Expression and Landa give similar errors" (must fix).
- Neon: tags in the 1A box pointing to later panels, (E–F), (C–D), (B). It also asked for a dashed Landa line in 3C; the line is already dashed, but the dashes are hard to see at page size.

**Strongest objections.** The reader may take the contribution to be a better normalization for noisy counts, because Figure 1 hides the workflow being generalized and Figure 3 ends on a performance comparison (Astra). Figure 3 tests no custom sums, so the general machinery looks larger than its payoff (Neon).
