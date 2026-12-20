## Positive diagonal scaling preserves the link between feature and sample simplices

The noise patterns in Fig. 1 prompted us to ask whether DualSimplex requires uniform row and column sums.
We first returned to the noiseless model $V=WH$, with $m$ features, $n$ samples, $k$ nonnegative components and rank $k$.
We assumed positive row and column sums.
For a scaled matrix $\widetilde V=D_a V D_b$ with positive diagonal scaling factors, let $\mathbf r$ and $\mathbf c$ denote its row and column sums and $T$ its total.
Dividing each row by its sum gives a profile for each feature across samples ($V_{\mathrm{ss}}$).
Dividing each column by its sum gives a profile for each sample across features ($V_{\mathrm{fs}}$).

Uniform Sinkhorn scaling in DualSimplex #ref:Kleverov& gives each row sum $T/m$ and each column sum $T/n$.
The two profile matrices are then proportional, $V_{\mathrm{ss}}=(m/n)V_{\mathrm{fs}}$, so a single SVD of $\widetilde V$ supplies both sets of singular vectors (Fig. 2A).
Preserving the original relative sums (Expression) generally breaks this proportionality.
Yet both normalizations recover the same matrix when reversed, $D_r V_{\mathrm{ss}}=\widetilde V=V_{\mathrm{fs}}D_c$.
Taking the entrywise geometric mean of the profiles divides each entry symmetrically between the two normalizations,

$$
Z_{ij}=\sqrt{(V_{\mathrm{ss}})_{ij}(V_{\mathrm{fs}})_{ij}}
=\frac{\widetilde V_{ij}}{\sqrt{r_i c_j}}.
$$

Under uniform sums, $Z$ is a scalar multiple of $\widetilde V$.
For either scaling, we use one marginal-weighted SVD, $Z=S^T\Sigma R$, with $k$ singular values in $\Sigma$ (Fig. 2B).
It gives feature coordinates $V_{\mathrm{ss}}\Psi^T$ and sample coordinates $\Phi V_{\mathrm{fs}}$, where $\Psi=R D_c^{-1/2}$ and $\Phi=S D_r^{-1/2}$.

Choosing $\sqrt{\mathbf r/T}$ and $\sqrt{\mathbf c/T}$ as the leading left and right singular vectors makes every entry in the first row of each projection matrix equal to $1/\sqrt T$.
The first projection direction is therefore perpendicular to the corresponding unit-sum plane (Fig. 2C).
Every profile has first coordinate $1/\sqrt T$, leaving $k-1$ coordinates to locate it within its simplex.

To see how the two simplices are linked, write $\widetilde V=\widetilde W M\widetilde H$ with unit-sum columns of $\widetilde W$, unit-sum rows of $\widetilde H$ and diagonal component masses $M$.
Each feature profile is a convex combination of rows of $\widetilde H$, and each sample profile is a convex combination of columns of $\widetilde W$.
The projected vertices $X=\widetilde H\Psi^T$ and $\Omega=\Phi\widetilde W$ thus satisfy

$$
\Omega M X=\Phi\widetilde V\Psi^T=\Sigma.
$$

This link holds for every positive diagonal scaling, although vertex positions, component masses and singular values can change.
Scaling therefore lets us vary the weight $a_i b_j/\sqrt{r_i c_j}$ applied to each $V_{ij}$ in the SVD while retaining the link.

We can choose these weights indirectly by prescribing feasible row and column sums.
Targets are feasible if a nonnegative matrix with the same zero pattern as $V$ has those sums.
The Sinkhorn–Knopp algorithm then alternately rescales rows and columns to obtain the unique scaled matrix #ref:Idel&.
In one noiseless rank-three example, both triangles remained recognizable under Uniform, Expression and randomly prescribed feasible sums (Fig. 2D).
The dashed outlines connect known pure observations.

For perturbed data $V_{\mathrm{obs}}$, Generalized DualSimplex (GDS) takes a target rank $k$ and a scaling choice (Fig. 2E).
After removing empty rows and columns, GDS scales the data and uses the leading $k$ singular vectors on each side of the marginal-weighted SVD to estimate the two subspaces.
It then fits the linked vertices, reconstructs the scaled factors and reverses the scaling to estimate component expression profiles $\widehat W$ and sample mixing proportions $\widehat H$.
This separates the question of which scalings preserve the noiseless geometry from how accurately each scaling recovers the factors under noise.
