## Positive diagonal scaling preserves the link between feature and sample simplices

Under three tested noise models, the Uniform Sinkhron-Knopp scaling upweighted low-expresison features causing their noise dominated observed variance after scaing (Fig. 1E).
Such variance redistribution coinside with the poor projeciton and deconvolution performance (Fig. 1B, 1C).
Instead of enforcing uniform row- and column-sums, we can target row- and column-sums which reflect the importance their relative importance.
For example, if the scaled matrix has the same relative row and column sums, it should keep the original property as the original data.


## 

For a factorizable non-negative matrix $V=WH$ of rank $k$ with $m$ features, $n$ samples and $k$ non-negative components, DualSimplex<sup>ref:Kleverov</sup> finds positive row and column scalings $D_a$ and $D_b$ that give a uniformly scaled matrix $\widetilde V=D_a V D_b$.
Under this Uniform scaling, every row of $\widetilde V$ sums to $T/m$ and every column to $T/n$, where $T=\sum_{ij}\widetilde V_{ij}$ (Fig. 2A, top).
Dividing each row of $\widetilde V$ by its sum gives feature profiles in sample space ($V_{\mathrm{ss}}$), and dividing each column by its sum gives sample profiles in feature space ($V_{\mathrm{fs}}$).
With uniform sums, either normalization multiplies the entire matrix by a constant, so all three matrices are proportional ($\widetilde V=\frac T m V_{\mathrm{ss}}=\frac T n V_{\mathrm{fs}}$, and hence $V_{\mathrm{ss}}=\frac m n V_{\mathrm{fs}}$).
This scalar proportionality makes them share the same singular vectors, so a single SVD of $\widetilde V$ provides paired bases for both profile simplices.
Kleverov et al. also showed we can choose constant vectors as the leading singular vector pair that makes the projected first coordinates constants and isolates the ($k-1$)-dimensional simplex planes.
However, Uniform scaling redistributes most of the observed variance to low-expression features under three of the four tested noise models (Fig. 1E).
Recovery also degraded most under these three models in the SNR sweep (Fig. 1B).

Allowing non-uniform row and column sums could prevent such variance redistribution, but generally breaks the scalar proportionality between $V_{\mathrm{ss}}$ and $V_{\mathrm{fs}}$.
For example, Expression scaling multiplies $V$ by a single scalar, preserving its relative row and column sums (Fig. 2A, bottom).
For any row and column sums, the row and column profiles remain connected to $\widetilde V$ through $\widetilde V=D_r V_{\mathrm{ss}}=V_{\mathrm{fs}}D_c$, where $\mathbf r=\widetilde V\mathbf 1$ and $\mathbf c=\widetilde V^T\mathbf 1$ are the row and column marginals and $D_x$ is the diagonal matrix with $\mathbf x$ on its diagonal.
Without uniform marginals, however, the three matrices generally no longer share singular vectors, and the leading singular vectors of $\widetilde V$ are also no longer both constant.

To construct a common representation without uniform marginals, we considered how the two normalizations act on each entry $\widetilde V_{ij}$.
Row normalization divides it by $r_i$, whereas column normalization divides it by $c_j$.
Because both operations are multiplicative, we might use the geometric mean to combine the two normalized values symmetrically,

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

so the unit vectors $\sqrt{\mathbf r/T}$ and $\sqrt{\mathbf c/T}$ form a singular pair of $Z$.
Because $Z$ is non-negative and both vectors are positive, this pair is guaranteed to be the leading singular pair of $Z$ by Perron–Frobenius theorem<sup>ref:Meyer-2000-ch8</sup>.
We can therefore use SVD of $Z$ to find both projection bases (Fig. 2B).
We call this the marginal-weighted SVD because $\sqrt{r_i}$ weights the contribution of feature $i$ and $\sqrt{c_j}$ weights sample $j$ of $\widetilde V$, and we write

$$
Z=S^T\Sigma R,
\qquad \Phi=S D_r^{-1/2},\quad \Psi=R D_c^{-1/2}.
$$

The rows of $S$ and $R$ are the left and right singular vectors corresponding to the $k$ nonzero singular values in $\Sigma$, with the positive leading pair placed first.
The projection bases $\Phi$ and $\Psi$ can be each see as a two step procedure. For example, projecting feature profiles ($V_{ss} \Psi$), first  rescales the sample axes by $D_c^{-1/2}$ and place the axis-scaled simplex into $R$.
Multiplying $S$ by $D_r^{-1/2}$ and $R$ by $D_c^{-1/2}$ makes every entry in the first rows of $\Phi$ and $\Psi$ equal to $1/\sqrt T$.
These first projection directions are perpendicular to the sum-to-one planes, as the constant singular vectors were in the original DualSimplex pipeline (Fig. 2C).
Every profile therefore has first coordinate $1/\sqrt T$, and the other $k-1$ coordinates contain the simplex plane.

Both Uniform and Expression scaling are special cases of positive diagonal scaling, $\widetilde V=D_a V D_b$, where $\mathbf a$ and $\mathbf b$ contain positive row and column multipliers (Fig. 2A).
To see how this scaling preserves the link between the simplices, we cajn write $\widetilde V=(D_a W)(H D_b)$.
Normalizing the columns of $D_a W$ and the rows of $H D_b$ to sum-to-one gives $\widetilde W$ and $\widetilde H$.
For each component, the product of its column sum in $D_a W$ and its row sum in $H D_b$ is its mass, and collecting these masses in a diagonal matrix $M$ gives $\widetilde V=\widetilde W M\widetilde H$.
Row normalization of $\widetilde V$ expresses each feature profile as a convex combination of rows of $\widetilde H$.
Column normalization expresses each sample profile as a convex combination of columns of $\widetilde W$.
The projections $\Phi$ and $\Psi$ diagonalize $\widetilde V$, giving $\Phi\widetilde V\Psi^T=SZR^T=\Sigma$.
The projected feature vertices $X=\widetilde H\Psi^T$ and sample vertices $\Omega=\Phi\widetilde W$ therefore satisfy a diagonal link similar to the original DualSimplex approach (Fig. 2C):

$$
\Omega M X=\Phi\widetilde V\Psi^T=\Sigma.
$$

For a given SVD and total $T$, the shared first coordinate $1/\sqrt T$ lets the feature vertices $X$ determine the sample vertices $\Omega$ and masses $M$, and vice versa.
This property can be used in the coordinate-descent optimizer<sup>ref:Kleverov</sup> from the origianl DualSimplex approach (Method).
Though vertex positions, masses and nontrivial singular values can change with scaling, the link holds for every positive diagonal scaling of $V$.
Target marginals therefore become tunable parameters.

In general, we can prescribe any feasible positive row and column sums by diagonal scaling.
These feasible sums set the axis weights $\sqrt{r_i}$ and $\sqrt{c_j}$ in the marginal-weighted SVD directly.
The Sinkhorn–Knopp algorithm alternately rescales rows and columns and gives scalings $D_a$ and $D_b$ to the unique scaled matrix with those sums<sup>ref:Idel</sup> after convergence (Methods).
Together, scaling and marginal weighting multiply each entry $V_{ij}$ by $a_i b_j/\sqrt{r_i c_j}$ to obtain $Z_{ij}$.
In one illustrative, exactly factorizable rank-$3$ $V$, both simplex triangles remained recognizable in coordinates 2 and 3 under Uniform scaling, Expression scaling and one set of randomly drawn feasible sums (Fig. 2D).

Generalized DualSimplex (GDS) uses these relations to analyze an observed input matrix $V_{\mathrm{obs}}$, given a target rank $k$ and a scaling choice (Fig. 2E).
GDS first scales the input, then estimates both subspaces from the leading $k$ singular vectors of the marginal-weighted SVD.
It fits linked simplex corners (vertices) and reconstructs the scaled factors using the relations in Fig. 2C.
Finally, it reverses the scaling and sets the component scales to obtain estimates $\widehat W$ and $\widehat H$ (Methods).

