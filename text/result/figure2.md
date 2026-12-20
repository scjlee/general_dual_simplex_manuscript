## Positive diagonal scaling preserves the link between feature and sample simplices

After uniform Sinkhorn scaling, noise in low-expression features accounted for most of the observed variance under clipped normal, Poisson and negative binomial noise at SNR 10 (Fig. 1F).
Could we vary the row and column sums while keeping the feature and sample simplices linked?
We returned to the noiseless model $V=WH$ with $m$ features, $n$ samples, $k$ non-negative components, rank $k$ and positive row and column sums.

Uniform Sinkhorn scaling in DualSimplex #ref:Kleverov& gives a matrix $\widetilde V$ with total $T$, row sums $T/m$ and column sums $T/n$.
Dividing each row by its sum gives feature profiles in sample space ($V_{\mathrm{ss}}$).
Dividing each column by its sum gives sample profiles in feature space ($V_{\mathrm{fs}}$).
Both matrices are then proportional to $\widetilde V$, with $V_{\mathrm{ss}}=(m/n)V_{\mathrm{fs}}$ (Fig. 2A).
One SVD of $\widetilde V$ therefore serves both profile matrices, with constant vectors as the leading singular pair.

Preserving the original relative sums (Expression) generally breaks this proportionality.
For positive row and column multipliers $\mathbf a$ and $\mathbf b$, let $\widetilde V=D_a V D_b$, where $D_x$ places $\mathbf x$ on the diagonal.
The row sums $\mathbf r$ and column sums $\mathbf c$ relate the profiles through $D_r V_{\mathrm{ss}}=\widetilde V=V_{\mathrm{fs}}D_c$.
We combine the two normalizations symmetrically by taking their entrywise geometric mean

$$
Z_{ij}=\sqrt{(V_{\mathrm{ss}})_{ij}(V_{\mathrm{fs}})_{ij}}
=\frac{\widetilde V_{ij}}{\sqrt{r_i c_j}}.
$$

Under uniform sums, $Z$ is proportional to $\widetilde V$.
For any positive scaling, one marginal-weighted SVD gives both projections (Fig. 2B),

$$
Z=D_r^{-1/2}\widetilde V D_c^{-1/2}=S^T\Sigma R,
\qquad \Phi=S D_r^{-1/2},\quad \Psi=R D_c^{-1/2}.
$$

The rows of $S$ and $R$ are the left and right singular vectors for the $k$ nonzero singular values in $\Sigma$.
The projection matrices give feature coordinates $V_{\mathrm{ss}}\Psi^T$ and sample coordinates $\Phi V_{\mathrm{fs}}$.

Choosing $\sqrt{\mathbf r/T}$ and $\sqrt{\mathbf c/T}$ as the leading singular pair makes the first row of each projection matrix constant, with entries $1/\sqrt T$, where $T=\sum_{ij}\widetilde V_{ij}$.
The first projection direction is thus perpendicular to the unit-sum plane (Fig. 2C).
Every profile has first coordinate $1/\sqrt T$, leaving $k-1$ coordinates to locate it within its simplex.

To see why the simplices remain linked, write $\widetilde V=(D_a W)(H D_b)$.
Normalizing the columns of $D_a W$ and the rows of $H D_b$ to sum to one gives $\widetilde W$ and $\widetilde H$.
Each component's mass is the product of its column and row sums before normalization.
Collecting these masses in a diagonal matrix $M$ gives $\widetilde V=\widetilde W M\widetilde H$.
Each feature profile is a convex combination of rows of $\widetilde H$, and each sample profile is a convex combination of columns of $\widetilde W$.
The projected vertices $X=\widetilde H\Psi^T$ and $\Omega=\Phi\widetilde W$ satisfy the diagonal link (Fig. 2C)

$$
\Omega M X=\Phi\widetilde V\Psi^T=\Sigma.
$$

For a fixed noiseless projection, knowing the feature vertices therefore determines the sample vertices and component masses.
The columns of $\Sigma X^{-1}=\Omega M$ are the sample vertices multiplied by their respective masses.
Their first coordinates give those masses divided by $\sqrt T$.
Vertex positions, masses and singular values can change with scaling, but the link holds for every positive diagonal scaling.

We can thus vary the weight $a_i b_j/\sqrt{r_i c_j}$ applied to each $V_{ij}$ in the SVD by prescribing feasible positive row and column sums.
Targets are feasible if a non-negative matrix with exactly the same nonzero positions as $V$ has those sums.
Alternating row and column rescaling by the Sinkhorn–Knopp algorithm then converges to the unique scaled matrix #ref:Idel&.
In one noiseless rank-three example, both triangles remained recognizable in coordinates 2 and 3 under Uniform, Expression and randomly drawn feasible sums (Fig. 2D).

For perturbed data $V_{\mathrm{obs}}$, Generalized DualSimplex (GDS) takes a target rank $k$ and a scaling choice (Fig. 2E).
After removing empty rows and columns, we connect each feature to each sample in which it has a nonzero entry.
The projection step requires this graph to be connected so that the leading singular pair is unique up to sign.
GDS scales the data and estimates both subspaces from the leading $k$ singular vectors on each side of the marginal-weighted SVD.
It then fits linked vertices, reconstructs the scaled factors using the relations in Fig. 2C and reverses the scaling.

The product $\widehat W\widehat H\approx V_{\mathrm{obs}}$ leaves the scale of each component undetermined.
For depth-corrected data, we assume a factorization $V=WH$ in which each column of $H$ contains mixing proportions that sum to one.
GDS fits component scales by least squares to bring the column sums of $\widehat H$ close to one.
We can then compare recovery of component expression profiles and sample mixing proportions across scaling choices under noise.
