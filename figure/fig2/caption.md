**Figure 2 | Generalized DualSimplex links feature and sample simplices for any feasible row and column sums.**

**A**, For factorizable non-negative $V=WH$ of rank $k$, Sinkhorn–Knopp rescales rows and columns to give $\widetilde V$ with chosen positive row sums $\mathbf r$ and column sums $\mathbf c$. Positive sums are feasible if a non-negative matrix with the same zero pattern as $V$ has them. At SNR 10, low-expression noise dominated observed variance after uniform scaling in three of four noise models; signal dominated under multiplicative noise (Fig. 1F). Expression divides $V$ by its grand total. Bars are illustrative; dashed outlines show the original sums rescaled to the same total.

**B**, $D_r,D_c$ are diagonal matrices of $\mathbf r,\mathbf c$ (marginals). $\Sigma$ contains the $k$ nonzero singular values; the first singular vectors are proportional to $\sqrt{\mathbf r}$ and $\sqrt{\mathbf c}$.

**C**, Schematic. Sample and feature axes are divided by $\sqrt{c_j}$ and $\sqrt{r_i}$. Here, arrows $\boldsymbol\psi_i,\boldsymbol\phi_i$ represent the orthonormal rows of $R,S$, and $\boldsymbol\psi_1,\boldsymbol\phi_1$ meet the simplex planes at the weighted mean profiles. Scaling $V=WH$ gives $\widetilde V=\widetilde W M\widetilde H$, where the columns of $\widetilde W$ and rows of $\widetilde H$ sum to 1 and are the vertices (open circles). Their projections are $\Omega=\Phi\widetilde W$ and $X=\widetilde H\Psi^T$.

**D**, One illustrative, exactly factorizable rank-three $V$ (2,153 features, 503 samples) under three pairs of sums, each with total 1. The arbitrary example has equal column sums and 10-fold larger row sums for the 50 markers of component 3. Plots show coordinates 2 and 3 of $V_{\mathrm{ss}}\Psi^T$ and $\Phi V_{\mathrm{fs}}$; coordinate 1 is constant. Each scaling has its own $\Phi$ and $\Psi$, so coordinates are not comparable between scalings. Numbered circles are vertices. Axis signs follow Expression; sample axis ranges differ.

**E**, GDS applies these steps to observed $V_{\mathrm{obs}}$. Matrices are illustrative.
