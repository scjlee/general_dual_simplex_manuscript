## Positive diagonal scaling preserves the link between feature and sample simplices

For a factorizable non-negative matrix $V=WH$ of rank $k$ with $m$ features, $n$ samples and $k$ non-negative components, DualSimplex <sup>ref:Kleverov</sup> finds positive row and column scalings $D_a$ and $D_b$ which give a uniformly scaled matrix $\widetilde V=D_a V D_b$.
Under this uniform sum scaling, every row of $\widetilde V$ sums to $T/m$ and every column to $T/n$, where $T=\sum_{ij}\widetilde V_{ij}$ (Fig. 2A, top).
Dividing each row of $\widetilde V$ by its sum gives feature profiles in sample space ($V_{\mathrm{ss}}$), and dividing each column by its sum gives sample profiles in feature space ($V_{\mathrm{fs}}$).
With uniform sums, either normalization multiplies the entire matrix by a constant, making all three matrices are therefore proportional to each other by a scalar factor ($\widetilde V=(T/m)V_{\mathrm{ss}}=(T/n)V_{\mathrm{fs}}$).
The scalar proportion makes them share the same singular vectors, so a single ordinary SVD of $\widetilde V$ provides paired bases for both profile spaces.
Kleverov also showed we can choose constant vectors as the leading singular pair, which isolates the unit-sum constraint in the first coordinate and leaves the ($k-1$)-dimensional simplex planes.
However, our simulation experiments in Fig. 1E showed Uniform scaling redistributed most of the observed variance to low-expression features under three of the four tested noise models.
They were also the models under which recovery was poor in the SNR sweep (Fig. 1B).

Allowing unequal row and column sums can prevent such variance redistibution but generally breaks the scalar proportionality between $V_{\mathrm{ss}}$ and $V_{\mathrm{fs}}$.
For example, expression scaling multiplies $V$ by a single constant, preserving its relative row and column sums (Fig. 2A, bottom).
Under this expression scaling, row and column profiles are still connected to the scaled matrix $\widetilde V$ by diagonal scalings by $\widetilde V=D_r V_{\mathrm{ss}}=V_{\mathrm{fs}}D_c$ with $\mathbf r$ denotes row marginal $\mathbf r=\widetilde V\mathbf 1$, $\mathbf c$ denotes column marginal $\mathbf c=\widetilde V^T\mathbf 1$, and $D_x$ denotes diagonal matrix with $\mathbf x$ on its diagonal.
Without uniform marginals, however, the three matrices generally no longer share singular vectors, and the leading singular vectors of $\widetilde V$ are also no longer both constant.

To construct a common representation without uniform marginals, let's consider how the two normalizations act on each entry $\widetilde V_{ij}$.
Row normalization divides it by $r_i$, whereas column normalization divides it by $c_j$.
Because both operations are multiplicative, we use the geometric mean to combine the two normalized values symmetrically, which is

$$
Z_{ij}=\sqrt{(V_{\mathrm{ss}})_{ij}(V_{\mathrm{fs}})_{ij}}
=\frac{\widetilde V_{ij}}{\sqrt{r_i c_j}}.
$$

It is the same as multiplying each expression in $\widetilde V=D_r V_{\mathrm{ss}}=V_{\mathrm{fs}}D_c$ on the left by $D_r^{-1/2}$ and on the right by $D_c^{-1/2}$ to obtain

$$
Z=D_r^{-1/2}\widetilde V D_c^{-1/2}
=D_r^{1/2}V_{\mathrm{ss}}D_c^{-1/2}
=D_r^{-1/2}V_{\mathrm{fs}}D_c^{1/2}.
$$

These positive scaling preserve rank $k$ and a non-negative factorization with $k$ components.
Under uniform marginals, $Z$ reduces to a scalar multiple of $\widetilde V$ used in the original DualSimplex pipeline.
Under Uniform scaling, $\widetilde V$ and its transpose map constant vectors to constant vectors.
For $Z$ and its transpose, the square roots of the marginals play the corresponding role,

$$
Z\sqrt{\mathbf c}=\sqrt{\mathbf r},
\qquad Z^T\sqrt{\mathbf r}=\sqrt{\mathbf c},
$$

which indcate $\sqrt{\mathbf c}$ and $\sqrt{\mathbf r}$ are the singular vectors of $Z$.
Infact, Perron–Frobenius theorem guarantees $\sqrt{\mathbf c}$ and $\sqrt{\mathbf r}$ will always be the first singular vectors pair<sup>Meyer-2000-textbook</sup>.
We can therefore use a single SVD of $Z$ to obtain both projections (Fig. 2B).
We call this the marginal-weighted SVD and write

$$
Z=S^T\Sigma R,
\qquad \Phi=S D_r^{-1/2},\quad \Psi=R D_c^{-1/2}.
$$

The rows of $S$ and $R$ are the left and right singular vectors corresponding to the $k$ nonzero singular values in $\Sigma$.
For feature profiles, the expression $Z=D_r^{1/2}V_{\mathrm{ss}}D_c^{-1/2}$ distinguishes two roles for the marginals.
The factor $D_c^{-1/2}$ rescales the sample axes in the same way for every feature and enters the projection $\Psi$.
The factor $D_r^{1/2}$ multiplies feature profile $i$ by $\sqrt{r_i}$, weighting its squared contribution to $Z$ by $r_i$.
We omit this factor when computing profile coordinates.
For sample profiles, the roles of the marginals reverse, as seen from $Z=D_r^{-1/2}V_{\mathrm{fs}}D_c^{1/2}$.
The resulting coordinates are $V_{\mathrm{ss}}\Psi^T$ for features and $\Phi V_{\mathrm{fs}}$ for samples.

The two identities relating the square roots of the marginals, together with the non-negativity of $Z$, imply that the positive unit vectors $\sqrt{\mathbf r/T}$ and $\sqrt{\mathbf c/T}$ form a leading singular pair of $Z$ with singular value $\sigma_1=1$.
We choose these vectors as the first rows of $S$ and $R$.
The marginal factors then cancel in the first rows of $\Phi$ and $\Psi$, leaving every entry equal to $1/\sqrt T$.
In each space, the first projection direction is perpendicular to the unit-sum plane (Fig. 2C).
Every profile thus has first coordinate $1/\sqrt T$, and the remaining $k-1$ coordinates locate it within its simplex.

Both Uniform and Expression scaling are instances of positive diagonal scaling, $\widetilde V=D_a V D_b$, where $\mathbf a$ and $\mathbf b$ contain positive row and column multipliers (Fig. 2A).
To see how this scaling preserves the link between the simplices, we write $\widetilde V=(D_a W)(H D_b)$.
We normalize the columns of $D_a W$ and the rows of $H D_b$ to sum to one, obtaining $\widetilde W$ and $\widetilde H$.
For each component, we multiply its column sum in $D_a W$ by its row sum in $H D_b$ to obtain its mass.
Collecting these masses in a diagonal matrix $M$ gives $\widetilde V=\widetilde W M\widetilde H$.
Row normalization of $\widetilde V$ expresses each feature profile as a convex combination of rows of $\widetilde H$.
Column normalization expresses each sample profile as a convex combination of columns of $\widetilde W$.
The projections diagonalize $\widetilde V$, giving $\Phi\widetilde V\Psi^T=SZR^T=\Sigma$.
The projected feature vertices $X=\widetilde H\Psi^T$ and sample vertices $\Omega=\Phi\widetilde W$ therefore satisfy the diagonal link (Fig. 2C),

$$
\Omega M X=\Phi\widetilde V\Psi^T=\Sigma.
$$

Because all vertices share the first coordinate $1/\sqrt T$, the link determines the sample vertices $\Omega$ and component masses $M$ from the feature vertices $X$ for a given SVD of $Z$ and total $T$ (Methods).
Vertex positions, masses and nontrivial singular values can change with scaling, but the link holds for every positive diagonal scaling of $V$.

Scaling is therefore a tunable choice.
For factorizable $V=WH$, $Z$ has rank $k$ under every positive diagonal scaling.
The SVD therefore reconstructs $Z$ exactly using $k$ singular vectors on each side.
The marginals control how strongly each profile contributes to the decomposition.
On the rescaled sample axes, we measure each feature profile's squared distance from the marginal-weighted mean profile.
Weighting each squared distance by $r_i$ and summing over features gives the sum of the squared nontrivial singular values of $Z$.
Equivalently, we obtain the same total from the squared distances of sample profiles from their marginal-weighted mean on the rescaled feature axes, with weights $c_j$ (Methods).

For a common total $T$, Uniform scaling gives every feature profile the same weight $T/m$.
Expression scaling weights each feature in proportion to its total in $V$.
Features with below-average totals therefore receive less weight under Expression scaling than under Uniform scaling.
More generally, we can prescribe any positive row and column sums attainable by diagonal scaling.
These feasible sums set the profile weights directly.
The resulting scaling multiplies each entry $V_{ij}$ by $a_i b_j/\sqrt{r_i c_j}$ to obtain $Z_{ij}$.
The Sinkhorn–Knopp algorithm alternately rescales rows and columns and converges to the unique scaled matrix with those sums #ref:Idel& (Methods).
In an illustrative, exactly factorizable rank-three example $V=WH$, both triangles remained recognizable in coordinates 2 and 3 under Uniform and Expression scaling and with randomly drawn feasible sums (Fig. 2D).

Generalized DualSimplex (GDS) uses these relations to analyze an observed input matrix $V_{\mathrm{obs}}$, given a target rank $k$ and a scaling choice (Fig. 2E).
GDS first scales the input, then estimates both subspaces from the leading $k$ singular vectors on each side of the marginal-weighted SVD.
It fits linked simplex corners (vertices) and reconstructs the scaled factors using the relations in Fig. 2C.
Finally, it reverses the scaling to obtain estimates $\widehat W$ and $\widehat H$ (Methods).

The product $\widehat W\widehat H$ does not determine the scale of individual components.
Multiplying a column of $\widehat W$ by a positive constant and dividing the corresponding row of $\widehat H$ by the same constant leaves the product unchanged.
For deconvolution, we assume that each column of $H$ contains mixing proportions that sum to one.
GDS then fits component scales by least squares to bring the column sums of $\widehat H$ close to one (Methods).
We next compare how well different scaling choices recover component expression profiles and sample mixing proportions.
