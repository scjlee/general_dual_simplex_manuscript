## Positive diagonal scaling preserves the link between feature and sample simplices

After uniform Sinkhorn scaling, noise in low-expression features accounted for most of the observed variance under clipped normal, Poisson and negative binomial noise at SNR 10 (Fig. 1F).
Could we vary the row and column sums while keeping the feature and sample simplices linked?
We returned to the noiseless model $V=WH$ with $m$ features, $n$ samples, $k$ non-negative components, rank $k$ and positive row and column sums.

When the pattern of zeros permits it, uniform Sinkhorn scaling in DualSimplex #ref:Kleverov& gives a matrix $\widetilde V$ with total $T=\sum_{ij}\widetilde V_{ij}$, equal row sums $T/m$ and equal column sums $T/n$.
Dividing each row by its sum gives feature profiles in sample space ($V_{\mathrm{ss}}$).
Dividing each column by its sum gives sample profiles in feature space ($V_{\mathrm{fs}}$).
Both matrices are then proportional to $\widetilde V$, with $V_{\mathrm{ss}}=(m/n)V_{\mathrm{fs}}$ (Fig. 2A).
One ordinary SVD of $\widetilde V$ therefore provides paired bases for both profile spaces, and its constant leading singular vectors isolate the unit-sum constraint in the first coordinate, leaving $k-1$ coordinates to locate each profile within its simplex.

Allowing unequal row and column sums generally breaks this proportionality.
Expression, for example, rescales $V$ by a single constant and so preserves its original relative sums (Fig. 2A).
More generally, for positive row and column multipliers $\mathbf a$ and $\mathbf b$, let $\widetilde V=D_a V D_b$, where $D_x$ places $\mathbf x$ on the diagonal.
We call the positive row sums $\mathbf r=\widetilde V\mathbf 1$ and column sums $\mathbf c=\widetilde V^T\mathbf 1$ the row and column marginals of $\widetilde V$.
The two profile matrices remain linked through the same scaled matrix, $D_r V_{\mathrm{ss}}=\widetilde V=V_{\mathrm{fs}}D_c$, but the leading singular vectors of $\widetilde V$ are no longer both constant.

To obtain one decomposition that treats both normalizations symmetrically and restores a constant first coordinate in both spaces, we divide this relation on the left by $D_r^{1/2}$ and on the right by $D_c^{1/2}$,

$$
Z=D_r^{-1/2}\widetilde V D_c^{-1/2}
=D_r^{1/2}V_{\mathrm{ss}}D_c^{-1/2}
=D_r^{-1/2}V_{\mathrm{fs}}D_c^{1/2}.
$$

Each entry, $Z_{ij}=\widetilde V_{ij}/\sqrt{r_i c_j}=\sqrt{(V_{\mathrm{ss}})_{ij}(V_{\mathrm{fs}})_{ij}}$, is therefore the entrywise geometric mean of the two normalized values.
Because $Z$ only rescales the rows and columns of $\widetilde V$ by positive factors, it preserves rank $k$ and the non-negative factorization.
Under uniform sums, $Z$ is proportional to $\widetilde V$.
For any positive sums, $Z\sqrt{\mathbf c}=\sqrt{\mathbf r}$ and $Z^T\sqrt{\mathbf r}=\sqrt{\mathbf c}$, so $\sqrt{\mathbf r}$ and $\sqrt{\mathbf c}$ are proportional to a leading singular pair of $Z$, and dividing them entrywise by the same square roots makes them constant again.

We therefore use one compact SVD of $Z$ to obtain both projections (Fig. 2B),

$$
Z=S^T\Sigma R,
\qquad \Phi=S D_r^{-1/2},\quad \Psi=R D_c^{-1/2}.
$$

The rows of $S$ and $R$ are the left and right singular vectors for the $k$ nonzero singular values in $\Sigma$.
In $Z=D_r^{1/2}V_{\mathrm{ss}}D_c^{-1/2}$, the two marginal factors play complementary roles for feature profiles: $D_c^{-1/2}$ rescales the sample axes identically for every profile and thus enters the projection $\Psi$, whereas $D_r^{1/2}$ sets how strongly each feature profile counts during fitting and is omitted when projecting individual profiles.
In the sample view, $Z=D_r^{-1/2}V_{\mathrm{fs}}D_c^{1/2}$, the roles of the row and column marginals swap.
The feature and sample coordinates are therefore $V_{\mathrm{ss}}\Psi^T$ and $\Phi V_{\mathrm{fs}}$.

We call this a marginal-weighted SVD because, when perturbed data are approximated at rank $k$, the squared reconstruction error of each profile on the rescaled axes is weighted by its marginal ($r_i$ for features and $c_j$ for samples).
Uniform scaling thus gives all feature profiles equal weight regardless of expression (Fig. 1), whereas unequal row sums let their profile weights differ.
In the noiseless model, the rank-$k$ SVD is exact for any positive scaling, so changing the marginals alters the coordinates rather than the quality of the fit.

Choosing $\sqrt{\mathbf r/T}$ and $\sqrt{\mathbf c/T}$ as the leading singular pair (with singular value $\sigma_1=1$) cancels the marginal factors in the first rows of $\Phi$ and $\Psi$, making both rows constant with entries $1/\sqrt T$.
The first projection direction is thus perpendicular to the unit-sum plane (Fig. 2C).
Every profile has first coordinate $1/\sqrt T$, leaving $k-1$ coordinates to locate it within its simplex.

To see why the simplices remain linked, write $\widetilde V=(D_a W)(H D_b)$.
Normalizing the columns of $D_a W$ and the rows of $H D_b$ to sum to one gives $\widetilde W$ and $\widetilde H$.
Each component's mass is the product of its column and row sums before normalization.
Collecting these masses in a diagonal matrix $M$ gives $\widetilde V=\widetilde W M\widetilde H$.
Normalizing the rows of $\widetilde V$ expresses each feature profile as a convex combination of rows of $\widetilde H$, and normalizing the columns expresses each sample profile as a convex combination of columns of $\widetilde W$.
Because $\Phi\widetilde V\Psi^T=SZR^T=\Sigma$, the projected vertices $X=\widetilde H\Psi^T$ and $\Omega=\Phi\widetilde W$ satisfy the diagonal link (Fig. 2C)

$$
\Omega M X=\Phi\widetilde V\Psi^T=\Sigma.
$$

Because $\Sigma$ is nonsingular, $X$ is invertible; for a fixed noiseless projection, knowing the feature vertices therefore determines the sample vertices and component masses.
The columns of $\Sigma X^{-1}=\Omega M$ are the sample vertices multiplied by their respective masses.
Their first coordinates give those masses divided by $\sqrt T$.
Vertex positions, masses and nontrivial singular values can change with scaling, but the link holds for every positive diagonal scaling.

Because $Z_{ij}=(a_i b_j/\sqrt{r_i c_j})V_{ij}$, scaling sets the multiplier applied to each entry $V_{ij}$ before the SVD, and we can vary these multipliers by prescribing feasible positive row and column sums.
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
