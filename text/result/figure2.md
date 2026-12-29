## Positive diagonal scaling preserves the link between feature and sample simplices

Uniform Sinkhorn scaling gives every feature the same row sum and every sample the same column sum, regardless of their original expression (Fig. 2A, top).
It therefore tends to upweight low-expression features and samples and downweight high-expression ones.
When low-expression features are mostly noise, this noise can then dominate the observed variance.
At SNR $10$, it did so under clipped normal, Poisson and NB noise, but not under multiplicative noise (Fig. 1F).
Recovery also deteriorated more under these three noise models as SNR fell (Fig. 1B).
An intuitive alternative is to choose row and column marginals (the row and column sums of the scaled matrix) that reflect how much each feature and sample should contribute.
The same Sinkhorn–Knopp algorithm can scale the data to any feasible pair of positive row and column marginals<sup>ref:Idel</sup> (Fig. 2B; Methods).
A pair is feasible if a non-negative matrix with the same zero pattern as the data has those marginals.
The simplest example keeps the original relative marginals, which only requires dividing the data by their grand total (Empirical scaling; Fig. 2A, middle).
We can also derive the marginals from a scaling designed for a specific goal, such as Landa's Poisson bi-whitening<sup>ref:Landa-2022</sup>, which is designed to balance noise variance across features and samples (see next section).

Uniform marginals, however, have a useful property that other marginals generally lose: they make the row- and column-normalized matrices proportional, so one SVD of the scaled matrix provides coordinates for both simplices.
For a factorizable non-negative matrix $V=WH$ of rank $k$ with $m$ features, $n$ samples and $k$ non-negative components, DualSimplex<sup>ref:Kleverov</sup> finds positive row and column scalings $D_a$ and $D_b$ that give a uniformly scaled matrix $\widetilde V=D_a V D_b$, provided that uniform marginals are feasible.
Under this Uniform scaling, every row of $\widetilde V$ sums to $T/m$ and every column to $T/n$, where $T=\sum_{ij}\widetilde V_{ij}$.
Dividing each row of $\widetilde V$ by its sum gives feature profiles in sample space ($V_{\mathrm{ss}}$), and dividing each column by its sum gives sample profiles in feature space ($V_{\mathrm{fs}}$).
With uniform marginals, either normalization multiplies the entire matrix by a constant, so all three matrices are proportional ($\widetilde V=\frac T m V_{\mathrm{ss}}=\frac T n V_{\mathrm{fs}}$, and hence $V_{\mathrm{ss}}=\frac m n V_{\mathrm{fs}}$).
They therefore share the same singular vectors, and the SVD of $\widetilde V$ provides paired bases for both.
As Kleverov et al. showed, the leading singular vectors can be chosen constant, so every profile has the same first coordinate and the remaining $k-1$ coordinates describe its simplex plane.

Other row and column marginals generally break this scalar proportionality.
For any feasible positive marginals $\mathbf r=\widetilde V\mathbf 1$ and $\mathbf c=\widetilde V^T\mathbf 1$, the row and column profiles remain connected to $\widetilde V$ through $\widetilde V=D_r V_{\mathrm{ss}}=V_{\mathrm{fs}}D_c$, where $D_x$ is the diagonal matrix with $\mathbf x$ on its diagonal.
Without uniform marginals, however, the three matrices generally no longer share singular vectors, and the leading singular vectors of $\widetilde V$ are also no longer both constant.

To construct a common representation without uniform marginals, we considered how the two normalizations act on each entry $\widetilde V_{ij}$.
Row normalization divides it by $r_i$, whereas column normalization divides it by $c_j$.
Because both operations are multiplicative, we combined the two normalized values symmetrically by taking their geometric mean,

$$
Z_{ij}
=\frac{\widetilde V_{ij}}{\sqrt{r_i c_j}}=\sqrt{(V_{\mathrm{ss}})_{ij}(V_{\mathrm{fs}})_{ij}} \qquad Z=D_r^{-1/2}\widetilde V D_c^{-1/2}.
$$

This positive scaling preserves rank $k$ and a non-negative factorization with $k$ components.
Under uniform marginals, $Z$ reduces to a scalar multiple of $\widetilde V$ used in the original DualSimplex pipeline.

For $Z$ and its transpose, the square roots of the marginals satisfy,

$$
Z\sqrt{\mathbf c}=\sqrt{\mathbf r},
\qquad Z^T\sqrt{\mathbf r}=\sqrt{\mathbf c},
$$

so the unit vectors $\sqrt{\mathbf r/T}$ and $\sqrt{\mathbf c/T}$ form a singular pair of $Z$ with singular value 1.
Because $Z^TZ$ is non-negative and has the positive eigenvector $\sqrt{\mathbf c/T}$ with eigenvalue 1, the Perron–Frobenius theorem<sup>ref:Meyer-2000-ch8</sup> implies that no singular value of $Z$ exceeds 1, and we place this pair first.
A single SVD of $Z$ then gives both projection bases (Fig. 2B):

$$
Z=S^T\Sigma R,
\qquad \Phi=S D_r^{-1/2},\quad \Psi=R D_c^{-1/2}.
$$

The rows of $S$ and $R$ are the left and right singular vectors corresponding to the $k$ nonzero singular values in $\Sigma$.
Substituting $\Phi$ and $\Psi$ gives

$$
\widetilde V=D_r\Phi^T\Sigma\Psi D_c,
\qquad \Phi D_r\Phi^T=\Psi D_c\Psi^T=I_k.
$$

We call this decomposition the marginal-weighted SVD because the marginals $\mathbf r$ and $\mathbf c$ weight the inner products in which the rows of $\Phi$ and $\Psi$ are orthonormal.

Projection onto either basis can be seen as two steps.
For feature profiles, $V_{\mathrm{ss}}\Psi^T=(V_{\mathrm{ss}}D_c^{-1/2})R^T$ first divides each sample axis by $\sqrt{c_j}$ and then projects the rescaled simplex onto the orthonormal rows of $R$.
For sample profiles, $\Phi V_{\mathrm{fs}}=S(D_r^{-1/2}V_{\mathrm{fs}})$ divides each feature axis by $\sqrt{r_i}$ and projects onto the rows of $S$.
In these rescaled axes, the first direction is perpendicular to the simplex plane, and the other $k-1$ directions span the plane around the weighted mean profile (Fig. 2C).
In the original axes, the first rows of $\Phi$ and $\Psi$ are constant, with every entry equal to $1/\sqrt T$, and are perpendicular to the sum-to-one planes, as in the original DualSimplex pipeline.
Every profile therefore has first coordinate $1/\sqrt T$, and the other $k-1$ coordinates locate it within the simplex plane.

Both Uniform and Empirical scaling are special cases of positive diagonal scaling, $\widetilde V=D_a V D_b$, where $\mathbf a$ and $\mathbf b$ contain positive row and column multipliers (Fig. 2A,B).
To see how this scaling preserves the link between the simplices, we can write $\widetilde V=(D_a W)(H D_b)$.
Normalizing the columns of $D_a W$ and the rows of $H D_b$ to sum-to-one gives $\widetilde W$ and $\widetilde H$.
For each component, the product of its column sum in $D_a W$ and its row sum in $H D_b$ is its total in $\widetilde V$, and collecting these component totals in a diagonal matrix $D$ gives $\widetilde V=\widetilde W D\widetilde H$.
Row normalization of $\widetilde V$ expresses each feature profile as a convex combination of rows of $\widetilde H$.
Column normalization expresses each sample profile as a convex combination of columns of $\widetilde W$.
The projections $\Phi$ and $\Psi$ diagonalize $\widetilde V$, giving $\Phi\widetilde V\Psi^T=SZR^T=\Sigma$.
The projected feature vertices $X=\widetilde H\Psi^T$ and sample vertices $\Omega=\Phi\widetilde W$ therefore satisfy a diagonal link similar to the original DualSimplex approach (Fig. 2C):

$$
\Omega D X=\Phi\widetilde V\Psi^T=\Sigma.
$$

For a given SVD and total $T$, the shared first coordinate $1/\sqrt T$ lets the feature vertices $X$ determine the sample vertices $\Omega$ and component totals $D$, and vice versa.
The diagonal link also provides an objective for fitting both sets of vertices jointly, as in the original DualSimplex approach<sup>ref:Kleverov</sup> (Methods).
Though vertex positions, component totals and nontrivial singular values can change with scaling, the link holds for every feasible choice of row and column marginals.
These marginals therefore become tunable parameters.

For a feasible pair of target marginals, the Sinkhorn–Knopp algorithm alternately rescales rows and columns and converges to the unique scaled matrix $\widetilde V=D_a V D_b$ with those marginals<sup>ref:Idel</sup> (Fig. 2B; Methods).
The same marginals set the axis multipliers $1/\sqrt{r_i}$ and $1/\sqrt{c_j}$, so scaling and marginal weighting together multiply each entry $V_{ij}$ by $a_i b_j/\sqrt{r_i c_j}$ to obtain $Z_{ij}$.
In one illustrative, exactly factorizable rank-$3$ $V$, both simplices remained recognizable in coordinates 2 and 3 under Uniform scaling, Empirical scaling and an arbitrary choice with equal column marginals and row marginals 10 times as large for the markers of component 3 as for all other features (Fig. 2D).

Generalized DualSimplex (GDS) uses these relations to analyze an observed input matrix $V_{\mathrm{obs}}$, given a target rank $k$ and a scaling choice (Fig. 2E).
GDS first scales the input, then estimates both subspaces from the leading $k$ singular vectors of $Z$.
It then fits linked simplex vertices and reconstructs the scaled factors using the relations in Fig. 2C.
Finally, it reverses the scaling and sets the component scales to obtain estimates $\widehat W$ and $\widehat H$ (Methods).

