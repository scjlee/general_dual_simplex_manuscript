## Expression scaling recapitulate classical correspondence analysis.

The similar performance of Expression scaling and Landa scaling (Poisson bi-whitening) prompted us to examine the statistical interpretation of empirical marginal weighting.
We found that marginal-weighted SVD under Expression scaling recapitulates the classical correspondence analysis (CA), a method developed to characterize associations between the rows and columns of a contingency table.
CA measures deviations from the frequencies expected under independence, divided by the square root of these expected frequencies (standardized residuals).
Under Expression scaling, the first singular component of the marginal-weighted matrix represents this independence background, while the remaining singular components coincide with CA's standardized coordinates.
For count data, the standardized residuals are the Pearson residuals divided by $\sqrt n$, where $n$ is the total count, so we call them standardized Pearson residuals. This provides a connection to Poisson noise normalization.
This relation provides a geometric interpretation of nonnegative matrix factorization.
Whereas CA describes associations through the relative positions of observed row and column profiles, GDS seeks coupled simplex vertices whose convex combinations explain these profiles