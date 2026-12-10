# Figure 2 caption notes

**Fig. 2 | Positive row and column scaling preserves linked dual simplices.**
**A**, For the noiseless factorization, row and column normalization of Ṽ
give points in the feature simplex (in sample space) and the sample
simplex (in feature space), respectively. **B**,
Correspondence analysis estimates the simplex subspaces by decomposing the
marginal-weighted matrix Z. The first coordinate in each projection is 1.
The two vertex matrices satisfy ΩMX = Σₖ, where Σₖ is diagonal with the
leading k singular values of Z. A and B use illustrative points and vertices.
**C**, Sinkhorn–Knopp finds diagonal scaling matrices D_a and D_b for the
prescribed row and column marginals r and c. The plots illustrate the three
choices using the same noiseless simulation. The random marginals use seed 1
with Uniform(0.1, 1.1) draws for rows then columns, and each vector sums to one. Orange and blue
circles mark projected pure cases at the feature and sample simplex vertices.
Axes share limits within each simplex type, and signs are oriented to match
the expression projection. **D**, The workflow scales the data to the
prescribed marginals, estimates the subspaces after marginal standardization,
finds a solution and reverses the scaling. Matrix colours are illustrative.
Dₓ denotes the diagonal matrix with diagonal x.

## Panel C evidence

Source: `/data/k3_simulation_balanced-population.rds`, the noiseless K=3,
SEED=1 expression-marginal archive record at level 0. The archive does not
record its generating commit. Its SHA-256 is
`eea9198b1edd53ddbb947f3bd37aa5671a054843b1e96a4974c4b90ddc67f772`.
The reader and Sinkhorn–Knopp build
(GeneralDualSimplex 0.47.0, commit
`337174d007a9205e0fc6368ead65c7e265eae340`) is recorded in
`figure/fig2/panelC/package_commit.txt`.

`figure/fig2/panelC/project.R` computes the C projections and plots the
archived pure features and samples as vertices. The random targets are
generated with one R `set.seed(1)` call, row draws followed by column draws
from `runif(min = 0.1, max = 1.1)`, and each vector is divided by its sum.
Uniform and random targets use Sinkhorn–Knopp. Expression targets follow
from dividing V by its grand total.
