**Figure 4 | With Empirical marginals, GDS adds corners to the map of correspondence analysis.**

**A**, Counts of who does 13 household tasks ($N$ = 1,744). Dividing them by $N$ gives the correspondence matrix of correspondence analysis (CA). Its row and column sums are the masses $\mathbf r$ and $\mathbf c$ (bars; count sums in parentheses).

**B**, Counts expected if tasks and performers were independent (left), and departures from them, as Pearson residuals (right). CA analyzes standardized Pearson residuals, here Pearson residuals divided by $\sqrt N$.

**C**, The masses are the Empirical marginals of GDS. Scaling $V$ to them only divides every count by $N$, so $\tilde V$ is the correspondence matrix.

**D**, In the marginal-weighted matrix $Z$ (Fig. 2B), the first component is independence and the others are the association. $S$, $R$ and $\Sigma$ hold the singular vectors and values; $\mathrm{diag}(\sqrt{\mathbf r})$ is the diagonal matrix of square roots. The equation is exact if $k$ is the rank of $Z$ (4 here) and approximate for $k=3$, as in F.

**E**, Tasks and performers in the principal coordinates of CA, which are GDS coordinates 2 and 3 (up to sign). The axes hold 49% and 40% of the association (inertia). Task–performer distances have no direct meaning: Holidays and Jointly (ellipse) lie apart, although 96% of Holidays counts are Jointly.

**F**, The same points with three fitted GDS corners per map (open circles). Equal numbers mark the same component; dashed lines between maps only show this pairing. Holidays and Jointly lie next to the two corners of component 3. Points inside a triangle are mixtures of its corners in this plane, which represents Alternating and Official poorly: they lie mostly along the axis not shown (11%). Points such as Repairs and Wife lie outside because the fit is approximate.

<!--
Lead's draft, 2026-12-29, for the six-panel figure.
Sources: figure/fig4/README.md, extract_data.R and data/. Inertia 48.7, 39.9 and 11.4%. Holidays: 153 of 160 counts are Jointly; distance to corner 3: Holidays 0.058, Jointly 0.009 (Repairs to corner 2: 0.26, so it is not the example in E). Repairs: share -0.11 for corner 1; Laundry and Holidays (-0.03) and Tidying (-0.01) are slightly outside. Wife: share -0.06 for corner 2; Husband: -0.05 for corner 1. Hidden axis: 89% of the squared distance of Alternating from the average, 88% of that of Official. Solver: coordinate descent.
To check before submission: the counts, and what one count means, in the original publication (figure/fig4/README.md).
-->
