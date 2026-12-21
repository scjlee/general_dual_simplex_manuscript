## Positive diagonal scaling preserves the link between feature and sample simplices

After uniform Sinkhorn scaling, noise in low-expression features accounted for most of the observed variance under clipped normal, Poisson and negative binomial noise at SNR 10 (Fig. 1F).
Could we vary the row and column sums while keeping the feature and sample simplices linked?
We returned to the noiseless model $V=WH$ with $m$ features, $n$ samples, $k$ non-negative components, rank $k$ and positive row and column sums.

Uniform Sinkhorn scaling in DualSimplex #ref:Kleverov& gives a matrix $\widetilde V$ with total $T=\sum_{ij}\widetilde V_{ij}$, equal row sums $T/m$ and equal column sums $T/n$.
Dividing each row by its sum gives feature profiles in sample space ($V_{\mathrm{ss}}$).
Dividing each column by its sum gives sample profiles in feature space ($V_{\mathrm{fs}}$).
Because all row sums are equal and all column sums are equal, the two profile matrices are proportional, with $V_{\mathrm{ss}}=(m/n)V_{\mathrm{fs}}$ (Fig. 2A).
One ordinary SVD of $\widetilde V$ therefore accomplishes two tasks at once: it yields a single shared basis linking both profile spaces, and its constant leading singular vectors isolate the sum-to-one constraint as a constant first coordinate, leaving $k-1$ coordinates to locate each profile inside its simplex.

Allowing unequal row and column sums—for example, rescaling $V$ by a single constant to preserve its original relative sums (Expression)—generally breaks this proportionality (Fig. 2A).
More generally, for positive row and column multipliers $\mathbf a$ and $\mathbf b$, let $\widetilde V=D_a V D_b$, where $D_x$ places $\mathbf x$ on the diagonal.
We refer to the positive row sums $\mathbf r=\widetilde V\mathbf 1$ and column sums $\mathbf c=\widetilde V^T\mathbf 1$ as the row and column marginals of $\widetilde V$.
They relate the two normalized profile matrices through $D_r V_{\mathrm{ss}}=\widetilde V=V_{\mathrm{fs}}D_c$.
When $\mathbf r$ and $\mathbf c$ vary, separate ordinary SVDs of $V_{\mathrm{ss}}$ and $V_{\mathrm{fs}}$ no longer share one coupled decomposition, while an ordinary SVD directly on $\widetilde V$ no longer has constant leading singular vectors to isolate the unit-sum plane as coordinate 1.
To reconcile $V_{\mathrm{ss}}$ and $V_{\mathrm{fs}}$ in one matrix, we cannot average them additively, because adding two differently rescaled matrices generally breaks the rank-$k$ factorization (increasing rank up to $2k$).
Preserving rank $k$ instead requires a multiplicative combination—a positive diagonal rescaling $D_u\widetilde V D_v$.
Because $V_{\mathrm{ss}}=D_r^{-1}\widetilde V$ divides only by the row marginals and $V_{\mathrm{fs}}=\widetilde V D_c^{-1}$ divides only by the column marginals, splitting both normalizations evenly yields their entrywise geometric mean,

$$
Z_{ij}=\sqrt{(V_{\mathrm{ss}})_{ij}(V_{\mathrm{fs}})_{ij}}
=\frac{\widetilde V_{ij}}{\sqrt{r_i c_j}}.
$$

Under uniform marginals, $Z$ reduces to $\widetilde V$ up to a scalar factor.
More importantly, this square-root choice is not merely symmetric: among all positive diagonal rescalings $D_u\widetilde V D_v$ with paired SVD projections ($\Phi=S D_u$, $\Psi=R D_v$), dividing by $\sqrt{r_i}$ and $\sqrt{c_j}$ is the unique choice (up to scalar factors) that recovers constant first rows in both projection matrices, restoring the constant first coordinate on both sides while preserving one shared decomposition (Methods).

Writing $Z$ directly in terms of either profile matrix reveals why its SVD is a marginal-weighted SVD (Fig. 2B),

$$
Z=D_r^{-1/2}\widetilde V D_c^{-1/2}
=D_r^{1/2}\bigl(V_{\mathrm{ss}} D_c^{-1/2}\bigr)
=\bigl(D_r^{-1/2} V_{\mathrm{fs}}\bigr)D_c^{1/2}
=S^T\Sigma R.
$$

In the feature view ($D_r^{1/2}V_{\mathrm{ss}}D_c^{-1/2}$), multiplying each row by $\sqrt{r_i}$ weights its squared reconstruction error by its row marginal $r_i$, giving features with larger marginals proportionally more influence rather than treating all profiles equally.
Simultaneously, dividing each sample axis by $\sqrt{c_j}$ balances unequal sample marginals (the $\chi^2$ metric of correspondence analysis #ref:Greenacre&); geometrically, this inverse-square-root stretch is the unique coordinate rescaling that aligns the marginal-weighted profile center ($\mathbf c/T$) perpendicular to the rescaled unit-sum plane, restoring the right-angle separation between coordinate 1 and the $(k-1)$-dimensional simplex plane.
In the sample view ($D_r^{-1/2}V_{\mathrm{fs}}D_c^{1/2}$), the same marginal factors swap roles—$D_c^{1/2}$ weights sample profiles by $c_j$ while $D_r^{-1/2}$ rescales the feature axes.
One compact SVD of $Z$ (the generalized SVD of correspondence analysis, retaining the leading component) therefore minimizes the same marginal-weighted squared error across both profile clouds at once.

Here the rows of $S$ and $R$ are the left and right singular vectors for the $k$ nonzero singular values in $\Sigma$.
Because the point-mass factors ($D_r^{1/2}$ and $D_c^{1/2}$) weight profiles during fitting but would pull them off their unit-sum planes, projecting unit-sum profiles applies only the coordinate rescaling followed by the singular vectors: $(V_{\mathrm{ss}}D_c^{-1/2})R^T=V_{\mathrm{ss}}\Psi^T$ for features and $S(D_r^{-1/2}V_{\mathrm{fs}})=\Phi V_{\mathrm{fs}}$ for samples, giving the paired projection matrices (Fig. 2B)

$$
\Phi=S D_r^{-1/2},\qquad \Psi=R D_c^{-1/2}.
$$

Because $\widetilde V\mathbf 1=\mathbf r$ and $\widetilde V^T\mathbf 1=\mathbf c$, the positive unit vectors $\sqrt{\mathbf r/T}$ and $\sqrt{\mathbf c/T}$ satisfy $Z\sqrt{\mathbf c/T}=\sqrt{\mathbf r/T}$ and $Z^T\sqrt{\mathbf r/T}=\sqrt{\mathbf c/T}$, forming a leading singular pair of the non-negative matrix $Z$ with singular value $\sigma_1=1$.
Choosing this pair as the first rows of $S$ and $R$ cancels the marginal factors in $\Phi$ and $\Psi$, making the first row of each projection matrix constant with entries $1/\sqrt T$.
That first projection direction is perpendicular to the unit-sum plane (Fig. 2C), so every profile has first coordinate $1/\sqrt T$, leaving $k-1$ coordinates to locate it within its simplex (while the remaining axes are orthogonal under the marginal-weighted inner product, $\Phi D_r\Phi^T=I_k$ and $\Psi D_c\Psi^T=I_k$).

To see why the simplices remain linked, write $\widetilde V=(D_a W)(H D_b)$.
Normalizing the columns of $D_a W$ and the rows of $H D_b$ to sum to one gives $\widetilde W$ and $\widetilde H$.
Each component's mass is the product of its column and row sums before normalization.
Collecting these masses in a diagonal matrix $M$ gives $\widetilde V=\widetilde W M\widetilde H$.
Normalizing rows of $\widetilde V$ then expresses each feature profile as a convex combination of rows of $\widetilde H$, and normalizing columns expresses each sample profile as a convex combination of columns of $\widetilde W$.
Because $\Phi\widetilde V\Psi^T=SZR^T=\Sigma$, the projected vertices $X=\widetilde H\Psi^T$ and $\Omega=\Phi\widetilde W$ satisfy the diagonal link (Fig. 2C)

$$
\Omega M X=\Phi\widetilde V\Psi^T=\Sigma.
$$

For a fixed noiseless projection, knowing the feature vertices therefore determines the sample vertices and component masses.
The columns of $\Sigma X^{-1}=\Omega M$ are the sample vertices multiplied by their respective masses.
Their first coordinates give those masses divided by $\sqrt T$.
Vertex positions, masses and singular values can change with scaling, but the link holds for every positive diagonal scaling.

Since $Z_{ij}=(a_i b_j/\sqrt{r_i c_j})V_{ij}$, we can thus vary the weight applied to each entry $V_{ij}$ in the SVD by prescribing feasible positive marginals (row and column sums).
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
