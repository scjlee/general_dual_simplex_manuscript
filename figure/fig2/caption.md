**Figure 2 | Positive diagonal scaling preserves the link between feature and sample simplices.**

**A**, For noiseless nonnegative $V=WH$ of rank $k$, both scalings satisfy $D_r V_{ss}=\widetilde V=V_{fs}D_c$, where $D_r,D_c$ contain positive row and column sums on their diagonals. Uniform sums make the two profile matrices proportional. Illustrative tile colours reflect each matrix’s maximum. Row and column bars use separate scales shared across cases.

**B**, One compact singular value decomposition (SVD) gives both projections. $\Sigma$ contains the $k$ singular values. We choose the leading singular vectors proportional to $\sqrt r$ and $\sqrt c$.

**C**, The schematic shows uniform sums. Arrows $\psi_i,\phi_i$ represent transposed rows of $\Psi,\Phi$. With unequal sums, orthogonality is weighted, the green directions can leave the planes and the normals can miss the mean profiles. For any scaling, each unit-sum profile has first projected coordinate $1/\sqrt T$, where $T=\sum_{ij}\widetilde V_{ij}$. Open circles mark transposed rows of $\widetilde H$ and columns of $\widetilde W$ in $\widetilde V=\widetilde W M\widetilde H$. Their projections $X=\widetilde H\Psi^T$ and $\Omega=\Phi\widetilde W$ are linked through diagonal component masses $M$.

**D**, Coordinates 2 and 3 of $V_{ss}\Psi^T$ and $\Phi V_{fs}$ show one illustrative noiseless rank-three simulation at $T=1$. Expression divides $V$ by its total. Sinkhorn–Knopp realizes feasible prescribed sums, either uniform or drawn independently from Uniform(0.1, 1.1) and normalized separately (seed 1000). Dashed lines join known pure observations. Axis limits match within each space and signs follow Expression. Both simplices remain recognizable in this draw. Vertex positions, masses and singular values can change.

**E**, For perturbed data $V_{\mathrm{obs}}$, estimate subspaces, fit linked corners and reverse the scaling to estimate both factors. The matrices are illustrative.
