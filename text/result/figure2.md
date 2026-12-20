## Positive diagonal scaling preserves the link between feature and sample simplices

Under several noise models, low-expression features accounted for much of the noise variance after uniform Sinkhorn scaling (Fig. 1).
Could we change the row and column sums while keeping the feature and sample simplices linked?
We first considered a noiseless matrix $V=WH$ of rank $k$ with $k$ nonnegative components, $m$ features, $n$ samples and positive row and column sums.

Uniform Sinkhorn scaling in DualSimplex #ref:Kleverov& gives a matrix $\widetilde V$ with total $T$, row sums $T/m$ and column sums $T/n$.
Row normalization describes each feature by its profile across samples ($V_{\mathrm{ss}}$, sample space).
Column normalization describes each sample by its profile across features ($V_{\mathrm{fs}}$, feature space).
Both profile matrices are then proportional to $\widetilde V$, with $V_{\mathrm{ss}}=(m/n)V_{\mathrm{fs}}$ (Fig. 2A).
A single SVD of $\widetilde V$ therefore serves both profile matrices, and we can choose constant leading singular vectors.

Preserving the original relative sums (Expression) generally breaks this proportionality.
For positive row multipliers $a_i$ and column multipliers $b_j$, write $\widetilde V=D_a V D_b$, where $D_x$ places the entries of $\mathbf x$ on the diagonal.
The row sums $\mathbf r$ and column sums $\mathbf c$ link the two profile matrices through $D_r V_{\mathrm{ss}}=\widetilde V=V_{\mathrm{fs}}D_c$.
We combine the two normalizations symmetrically by taking their entrywise geometric mean

$$
Z_{ij}=\sqrt{(V_{\mathrm{ss}})_{ij}(V_{\mathrm{fs}})_{ij}}
=\frac{\widetilde V_{ij}}{\sqrt{r_i c_j}}.
$$

Under uniform sums, $Z$ is proportional to $\widetilde V$.
More generally, a single marginal-weighted SVD $Z=S^T\Sigma R$ gives both projections (Fig. 2B).
The rows of $S$ and $R$ are the left and right singular vectors for the $k$ nonzero singular values in $\Sigma$.
The projection matrices $\Psi=R D_c^{-1/2}$ and $\Phi=S D_r^{-1/2}$ give feature coordinates $V_{\mathrm{ss}}\Psi^T$ and sample coordinates $\Phi V_{\mathrm{fs}}$.

Choosing $\sqrt{\mathbf r/T}$ and $\sqrt{\mathbf c/T}$ as the leading singular vectors makes every entry in the first row of each projection matrix equal to $1/\sqrt T$.
The first projection direction is therefore perpendicular to the plane of unit-sum profiles (Fig. 2C).
Every profile has first coordinate $1/\sqrt T$, leaving $k-1$ coordinates to locate it within its simplex.

Positive diagonal scaling preserves the factorization because $\widetilde V=(D_a W)(H D_b)$.
Normalizing the columns of $D_a W$ and the rows of $H D_b$ to sum to one gives $\widetilde W$ and $\widetilde H$.
The product of each pair of sums gives the mass of that component. Placing these masses on the diagonal of $M$ gives $\widetilde V=\widetilde W M\widetilde H$.
Each feature profile is a convex combination of rows of $\widetilde H$, and each sample profile is a convex combination of columns of $\widetilde W$.
Their projected vertices $X=\widetilde H\Psi^T$ and $\Omega=\Phi\widetilde W$ satisfy the same diagonal link for every positive scaling (Fig. 2C),

$$
\Omega M X=\Phi\widetilde V\Psi^T=\Sigma.
$$

Scaling therefore lets us vary the weight $a_i b_j/\sqrt{r_i c_j}$ applied to each $V_{ij}$ in the SVD while retaining the link.
We can choose these weights indirectly by prescribing positive row and column sums.
Targets are feasible if a nonnegative matrix with exactly the same nonzero positions as $V$ has those sums.
For feasible targets, the Sinkhorn–Knopp algorithm alternately rescales rows and columns and converges to the unique scaled matrix #ref:Idel&.

In one noiseless rank-three example, both simplices remained recognizable as triangles in coordinates 2 and 3 with uniform, expression-based and randomly prescribed feasible sums (Fig. 2D).
The dashed outlines join known pure observations.
Vertex positions, component masses and singular values can change with scaling.

For perturbed data $V_{\mathrm{obs}}$, Generalized DualSimplex (GDS) takes a target rank $k$ and a scaling choice (Fig. 2E).
After empty rows and columns are removed, the remaining matrix must have connected support for the projection step.
GDS scales the data and uses the leading $k$ singular vectors on each side of the marginal-weighted SVD to estimate the two subspaces.
It then fits linked vertices, reconstructs the scaled factors using the relations in Fig. 2C and reverses the scaling.
This leaves a free scale for each component.
For deconvolution, GDS fits these scales by least squares to bring the sum of the estimated mixing proportions in each sample close to one.
The resulting approximation $V_{\mathrm{obs}}\approx\widehat W\widehat H$ lets us compare how scaling affects recovery of component expression profiles and sample mixing proportions under noise.
