# Response: committee review of Figure 4A (two rounds)

Reviewers: gpt-6.3-astra (medium, agent `8caf7544`) and gemini-4-neon (xhigh, agent `86f8a01a`), 2026-12-27. Briefs: `20261227-0454_committee_fig4A_review.md`, `20261227-0506_committee_fig4A_round2.md`. Summary by the Lead (Claude Opus 5.6), not verbatim. Version 1 and tests: `out/20261227_fig4A_committee/`.

| | Astra | Neon |
|---|---|---|
| Round 1 | minor | major |
| Round 2 | minor, text only | minor, text only; artwork ready |

Round 1

- **Panel B, wrong split for abundant genes** (Neon from the code, the Lead from shuffled samples, Astra doubted the adjustment). Sample depth counted as explained, and the factor (n - 1) / (n - 13) was not calibrated for abundant genes. Fixed: comparison with regression on shuffled proportions. Explained part of abundant genes under Expression 20% to 15% of the variance; bar heights unchanged.
- **Caption:** first component is not constant under Expression and Landa; start chosen by solver loss; matching and rescaling in the error; limits added. Fixed.
- **Headings and headline** softened or balanced. Fixed.
- **Astra: 0 in panel C need not be chance.** Tested: mean score with shuffled samples between -0.02 and 0.02 in all 168 plotted cases. Statement kept, worded more precisely.

Round 2

- Both: the new split is correct and correctly described; no new numerical error in the figure.
- Text edits in caption and README applied. Not reviewed again: these edits and `calibration_filters.R`.

Not adopted: other order of gene sets in D; arrow in the axis title of C.

Strongest objections. Neon: the half of the message on abundant genes is weak for the deconvolution, and filtered Uniform is as good or better, so the figure shows sensitivity to filtering and no practical advantage of GDS. Astra: a score matched to the truth, with rescaled proportions, can look good despite large errors in absolute proportions.
