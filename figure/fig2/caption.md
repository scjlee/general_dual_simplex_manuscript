**Figure 2 | Positive diagonal scaling preserves the link between feature and sample simplices.**

**A**, For noiseless nonnegative $V=WH$ of rank $k$, both scalings satisfy $D_r V_{\mathrm{ss}}=\widetilde V=V_{\mathrm{fs}}D_c$. The diagonal matrices $D_r,D_c$ contain positive row sums $\mathbf r$ and column sums $\mathbf c$, respectively. Uniform sums make the profile matrices proportional. Expression preserves relative sums by rescaling the entire matrix by one constant. Illustrative tile colours scale to each matrix’s maximum. Row and column bars have separate scales shared across cases.

**B**, One compact singular value decomposition (SVD) gives both projections. $\Sigma$ contains the $k$ singular values. We choose positive leading singular vectors proportional to $\sqrt{\mathbf r}$ and $\sqrt{\mathbf c}$.

**C**, In this schematic, arrows $\boldsymbol\psi_i,\boldsymbol\phi_i$ represent transposed rows of $\Psi,\Phi$ for uniform sums. With unequal sums, orthogonality is weighted, green directions can leave the planes and normals can miss the mean profiles. Under any positive scaling, every unit-sum profile projects to first coordinate $1/\sqrt T$, where $T=\sum_{ij}\widetilde V_{ij}$. Open circles mark transposed rows of $\widetilde H$ and columns of $\widetilde W$ in $\widetilde V=\widetilde W M\widetilde H$. Their projections $X=\widetilde H\Psi^T$ and $\Omega=\Phi\widetilde W$ are linked through diagonal component masses $M$.

**D**, Coordinates 2 and 3 of $V_{\mathrm{ss}}\Psi^T$ and $\Phi V_{\mathrm{fs}}$ show one illustrative noiseless rank-three simulation (2,153 features, 503 samples, $T=1$). Sinkhorn–Knopp realizes feasible prescribed sums, here uniform or sampled independently from Uniform(0.1, 1.1) and normalized separately (seed 1000). Dashed lines join known pure observations. Limits match within each space and signs follow Expression. Both simplices remain recognizable in this draw. Vertices, masses and singular values can change.

**E**, For perturbed $V_{\mathrm{obs}}$, estimate subspaces, fit linked corners and reverse scaling. The matrices illustrate the input and estimated factors.
