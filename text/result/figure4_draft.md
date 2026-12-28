<!-- Lead's draft for reference, 2026-12-24. The author's text is figure4.md. Not independently reviewed. -->

## Expression scaling recovers the map of correspondence analysis, and GDS adds its corners.

Expression and Landa gave nearly the same results in our simulations (Fig. 3), where the components are balanced.
We follow Expression because its row and column marginals are also the masses of correspondence analysis (CA), a classical method for studying associations between the rows and columns of a contingency table <sup>ref:Benzecri-1973,Greenacre-1984</sup>.
To show the connection, we analyzed a textbook table of how couples share 13 household tasks (1,744 counts in total), each done by the wife, by the husband, alternately or jointly (Fig. 4A) <sup>ref:housetasks</sup>.

CA first asks what the counts would be if tasks and performers were independent, given only the row and column marginals, that is, their shares of the total count (Fig. 4B, left).
It then measures how far each observed count departs from this expectation, divided by the square root of the expected count (Pearson residual; Fig. 4B, right).
For example, repairs were done by the husband far more often than expected (160 observed, 36 expected).
If rows and columns were independent and the counts followed a Poisson distribution, this divisor would be the standard deviation of each count.

Under Expression scaling, the marginal-weighted SVD separates the same two parts (Fig. 4C):

$$
Z = S^T\Sigma R = \sqrt{\mathbf r}\,\sqrt{\mathbf c}^{\,T} + \sum_{i=2}^{k}\sigma_i\,S_{i\cdot}^T R_{i\cdot},
$$

where $\mathbf r$ and $\mathbf c$ are the row and column marginals, $S_{i\cdot}$ and $R_{i\cdot}$ are the $i$-th rows of $S$ and $R$, and $k$ is the rank of $Z$.
The first term is the independent part.
CA removes it, whereas GDS keeps it as the constant first coordinate of both simplices.
The sum holds the association: it equals the Pearson residuals divided by $\sqrt n$, where $n$ is the total count; these are the standardized residuals that CA analyzes, which we call standardized Pearson residuals.
Its components are those of CA, so coordinates 2 to $k$ of GDS are the principal coordinates of CA, and the two methods place every task and performer at the same position (Fig. 4C).
This table has rank 4; we kept the first three components, which hold 89% of the association (inertia).

CA describes associations through these positions.
GDS further asks whether all positions can be explained as mixtures of a few components, and fits their corners in both maps together (Fig. 4D).
With three components, the corners lay close to the wife, the husband and jointly in the performer map, and to laundry, repairs and holidays in the task map.
Most other tasks fell between these corners; tidying, for example, lay about halfway between laundry and holidays.
Positions of tasks relative to performers depend on the scaling chosen for the CA map, whereas GDS pairs the corners of both sets (Supplementary Fig. X4).
Such mixtures have been studied with latent budget analysis <sup>ref:deLeeuw-1991,vanderHeijden-1999</sup>; GDS links the corners of the row and column maps and extends the same geometry to other row and column marginals (Fig. 2).
Expression scaling therefore places GDS on the established map of CA, and GDS adds the corners.
Because of this link, we used Expression marginals for the tumor data that follow; it does not show that they are the best choice for every dataset.

<!--
Facts and limits to keep in mind

- Numbers: figure/fig4/data/*.csv, made by figure/fig4/extract_data.R (GeneralDualSimplex 0.49.0, 69f2b577787720e0595f7cd17d2318c22e84a67e).
- "Balanced" rests on a pilot without independent review (artifact/20261223_expression_landa_unbalanced.md).
- In 4C, the sum to k equals Z only if k is the rank of Z. With k = 3 on this table it is an approximation (the fourth component holds 11.4% of the inertia).
- The agreement of CA and GDS coordinates (4C, axes of 4D; 2e-15) follows from the algebra and needs Expression marginals. Call it an illustration, not a validation.
- The maps show 88.6% of the inertia (48.7% + 39.9%). The hidden third axis (11.4%) holds 89% of the squared distance of Alternating from the average, and 88% of that of Official. Avoid interpreting either as a mixture.
- The fit is approximate: Repairs lies outside the triangle (share -0.11 for corner 1).
- Solver: coordinate descent, as in Figures 1, 3 and 5. 49 of 50 random starts gave the same corners when run until the solver stopped (figure/fig4/README.md). Wife and Husband lie slightly outside the performer triangle.
- Don't use this table to show that Expression and Landa are alike: they differ visibly here. Their near-match in Figure 3 comes from balanced components.
- Don't say that CA proves Expression is best for counts. The Poisson reading holds only under independence.
- To check: the counts and what one "response" means in the primary source; the latent budget analysis citations.
-->
