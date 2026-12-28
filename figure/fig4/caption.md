**Figure 4 | With Expression marginals, GDS adds corners to the map of correspondence analysis.**

**A**, Counts of who does 13 household tasks (1,744 in total). The row and column marginals are the row and column sums divided by the total ($n$). They are the Expression marginals of GDS, the scaling followed from here on, and are called masses in correspondence analysis (CA).

**B**, Counts expected if tasks and performers were independent (left), and departures from this expectation, measured as Pearson residuals (right). CA analyzes standardized Pearson residuals, defined here as Pearson residuals divided by $\sqrt n$.

**C**, The marginal-weighted matrix $Z$ of GDS (Fig. 2B) holds both parts, in its own weighting: the first component is the expectation under independence, the others are the association that CA analyzes. $\mathbf r$ and $\mathbf c$ are the row and column marginals; $S_{i\cdot}$ and $R_{i\cdot}$ are the $i$-th rows of $S$ and $R$ (singular vectors). The equation is exact if $k$ is the rank of $Z$ (4 for this table) and an approximation for the $k=3$ used in D and E.

**D**, Positions of tasks and performers. CA and GDS with Expression marginals give the same coordinates, so one set of points is shown. Axis labels give the share of the association (inertia). The axis not shown holds 11%, mostly for Alternating and Official, whose positions should not be read as mixtures.

**E**, The same maps with the three corners fitted by GDS (open circles). Equal numbers mark the same component in both maps. Points inside a triangle are approximate mixtures of its corners, except Alternating and Official (see D). Points can lie outside, as Repairs and Wife do, because the fit is approximate.

<!--
Lead's draft, 2026-12-27; Figure 4 had no caption before.
Sources: figure/fig4/README.md, extract_data.R and data/. Inertia 48.7, 39.9 and 11.4%. Repairs: share -0.11 for corner 1; Laundry and Holidays (-0.03) and Tidying (-0.01) are slightly outside. Wife: share -0.06 for corner 2; Husband: -0.05 for corner 1. Solver: coordinate descent.
To check before submission: the counts, and what one response means, in the original publication (figure/fig4/README.md).
-->
