**Figure 2 | Generalized DualSimplex links feature and sample simplices for any feasible row and column marginals.**

**A**, For factorizable non-negative $V=WH$ of rank $k$ ($m$ features, $n$ samples), the marginals $\mathbf r$ and $\mathbf c$ are the row and column sums chosen for $\widetilde V$. Positive marginals are feasible if a non-negative matrix with the same zero pattern as $V$ has them. Uniform marginals can let low-expression noise dominate observed variance (Fig. 1F). The matrix is illustrative. Filled bars show the chosen marginals and dashed outlines the empirical ones, each with total 1; variances are of the rows and columns of $V$.

**B**, Superscript (1) marks the cumulative multipliers after round 1. Empirical scaling simply divides $V$ by its total. $D_x=\mathrm{diag}(\mathbf x)$; square roots are entrywise. $\Sigma$ contains the $k$ nonzero singular values; the first singular vectors are proportional to $\sqrt{\mathbf r}$ and $\sqrt{\mathbf c}$.

**C**, Schematic. Sample and feature axes are divided by $\sqrt{c_j}$ and $\sqrt{r_i}$. Arrows $\boldsymbol\psi_i,\boldsymbol\phi_i$ represent the orthonormal rows of $R,S$, and $\boldsymbol\psi_1,\boldsymbol\phi_1$ meet the simplex planes at the weighted mean profiles. Scaling $V=WH$ gives $\widetilde V=\widetilde W D\widetilde H$, where the $k\times k$ diagonal matrix $D$ holds component totals, and the columns of $\widetilde W$ and rows of $\widetilde H$ sum to 1 and are the vertices (open circles). Their projections are $\Omega=\Phi\widetilde W$ and $X=\widetilde H\Psi^T$.

**D**, One illustrative, exactly factorizable rank-three $V$ (2,153 features, 503 samples) under three pairs of marginals. The arbitrary example has equal column marginals and 10-fold larger row marginals for the 50 markers of component 3. Plots show coordinates 2 and 3 of $V_{\mathrm{ss}}\Psi^T$ and $\Phi V_{\mathrm{fs}}$; coordinate 1 is constant. Each scaling has its own $\Phi$ and $\Psi$, so coordinates are not comparable between scalings. Numbered circles are vertices. Axis signs follow Empirical; sample axis ranges differ.

**E**, GDS applies these steps to observed $V_{\mathrm{obs}}$. Matrices are illustrative.
