# Committee response: story of Figures 1–5, figures first (2026-12-29)

Briefs: `20261229-2012_committee_fig1-5_story.md` and `20261229-2025_committee_fig1-5_story_round2.md`. Reviewers: GPT-6.3-Astra (medium, agent `eda470d1`) and Gemini 4 Neon (xhigh, agent `ad99d7fb`), fresh, independent; second round on two disagreements. Both opened all five figures before captions 3–5; neither opened captions 1–2, the text or the supplement. Lead's summary; nothing has been changed yet.

| | Astra | Neon |
|---|---|---|
| 1→2 | smooth | smooth |
| 2→3 | small jump (Landa) | small jump (Landa) |
| 3→4 | small jump | break; round 2: one sentence in the text is enough |
| 4→5 | small jump (UMAP) | small jump (k = 12, step to CPTAC) |
| Confidence, Figures 1–5 | high, high, medium, medium, medium | the same |
| Verdict, Figures 1–5 | ready, ready, minor, minor, minor | ready, minor, minor, minor, minor |

Both

- 5B, 5F: the figure does not say that the readouts shared by TCGA and CPTAC were selected for agreement; only the caption does. Must fix for both.
- 3: Landa is not explained in the figure. Must fix for Neon, optional for Astra.
- 4D: "=" up to k, although k = 3 is an approximation; the caption solves it. Must fix for Astra, optional for Neon.
- 4E: the title is not visible in the panel. Round 2, both: keep the panel, use Driving and Repairs as the example, change the title. Astra: caption only, "Task–performer distance does not measure association". Neon: also percentages at the labels, "Task–performer distance can mislead".
- 2C: `D` is not defined in the figure (optional).

One reviewer

- Astra: 5A should say that corners are fitted in GDS coordinates and only displayed by UMAP (must fix; the caption says so). Round 2: title of 4A "Correspondence analysis (CA) uses the Empirical marginals of Figure 3".
- Neon: 5A, normal tissue has nearly the blue of Immune (must fix). Round 2: leave 4A; text before Figure 4: "To see what Empirical marginals (Fig. 3) decompose, we recall classical correspondence analysis (CA) on a textbook table (Fig. 4A–B) before connecting it to GDS (Fig. 4C–F)."
- 4C is the easiest panel to shorten (Astra). 4E could go (Neon, withdrawn in round 2).

Checked by the Lead

- Driving–Husband 0.422 (54% Husband), Repairs–Husband 0.452 (97%): valid (`figure/fig4/data/`).
- Blue of normal tissue against Immune in 5A: valid. Selection for agreement: stated only in caption 5.
- Neon's request to explain in the caption why Technical is highest in malignant cells: not adopted, the reason has not been tested.
- The Uniform comparison on tumors that both miss is in the text and Supplementary Table 1, which they did not see. There, Uniform follows more single measurements than Empirical (6 against 1 of 15), so it does not answer the objection in favor of Empirical.

Strongest objections. Astra: after the simulations the criterion changes to biological plausibility; do the paired corners recover more than CA with ordinary marker analysis, given readouts selected for agreement? Neon: general marginals are the main claim, but the only other choice tested, Landa, equals Empirical here, and Empirical needs no Sinkhorn scaling (4C) and is not compared with Uniform on real data.
