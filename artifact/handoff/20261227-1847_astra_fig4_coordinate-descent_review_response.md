# Response: Figure 4E refitted with coordinate descent

Reviewer: gpt-6.3-astra (medium, agent `479c8f0f`), 2026-12-27. Brief: `20261227-1847_astra_fig4_coordinate-descent_review.md`. Summary by the Lead (Claude Opus 5.6), not verbatim.

Refit: correct (orientation, corner order, shares, link check). Raising the update limit is justified; it does not prove a global optimum. Panel E matches `data/corners.csv`.

Corrected after the review, not reviewed again

- Wife's share for corner 2 is -0.06, not -0.07 (rounded twice). Tidying (-0.01) is also outside.
- The start check covered task corners only. It now covers both maps and the loss: 49 of 50 starts agree.
- The Rmd compares with the stored CSV files, not with the SVG. Now stated.

Open: "responses" in the note of Panel A is not verified; the reviewer prefers "counts" until the original publication is checked. For the author.

Symmetric map: the reviewer agrees that "does not correctly match related components" is too strong. Holidays and Jointly are mutual nearest neighbours and point in nearly the same direction. The asymmetric map brings them together only with performers in standard coordinates (0.12; 1.14 with tasks in standard coordinates). GDS adds jointly fitted, paired corners.
