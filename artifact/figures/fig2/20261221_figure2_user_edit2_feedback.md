# Lead Critical Feedback on User Edit of `text/result/figure2.md` (HEAD `8e78c53`)

- **Target reviewed:** `text/result/figure2.md` at HEAD `8e78c53` (`user edit of figure2.md`, 84 lines, 998 `wc -w` tokens)
- **Active Figure 2 versions (house rule `2026-12-18`):**
  - Active visual review target: `figure/fig2/figure2.png` (600 dpi; opened directly earlier in this session)
  - Editable master: `figure/fig2/figure2.svg`
- **Companion files checked:** `figure/fig2/caption.md`, `text/result/figure1.md`, `text/method/method.md`, `README.md`, `artifact/20261219_figure2_simple_panels_notation_handoff.md`

---

## 1. What Improved in This Edit

1. **Tighter pacing (998 `wc -w` tokens vs. 1,356 before):** Trimming redundancy makes the section read much closer to *Nature Methods* / *Genome Biology* density.
2. **Immediate Fig. 2A alignment at line 3:** Introducing $D_a, D_b$ and $\widetilde V = D_a V D_b$ in the opening sentence matches the first arrow of `figure/fig2/figure2.png` Panel A directly (though $\mathbf a, \mathbf b$ should be defined cleanly there too).
3. **Explicit Perron–Frobenius anchor (line 45):** Naming the Perron–Frobenius theorem gives quantitative readers an immediate landmark (once the rectangular-matrix / uniqueness wording and citation are fixed).

---

## 2. Must-Fix Mathematical, Logical, and Evidence Bugs

1. **Severe formula error in $\widetilde H$ (line 60):**
   - Current: $\widetilde H = (D_a W) D^{-1}_{(H D_b)\mathbf 1}$.
   - **Two bugs:** It copies $D_a W$ instead of $H D_b$, and puts the inverse diagonal matrix on the right instead of the left (incompatible dimensions $k \times n$ times $k \times k$).
   - **Correct formula:** $\widetilde H = D^{-1}_{(H D_b)\mathbf 1} (H D_b)$ (or define $\mathbf w = (D_a W)^T\mathbf 1$ and $\mathbf h = (H D_b)\mathbf 1$ as in `README.md` so $\widetilde W = (D_a W) D_w^{-1}$, $\widetilde H = D_h^{-1}(H D_b)$, and $M = D_w D_h$, which is also much cleaner to read).

2. **Missing projection step and lost motivation for "marginal-weighted SVD" & "profile weights" (lines 47–56 and line 75):**
   - Cutting the paragraph explaining $Z = D_r^{1/2} V_{\mathrm{ss}} D_c^{-1/2}$ removed **three essential links**:
     1. **Coordinate definitions vanished:** The text never defines projected feature coordinates $V_{\mathrm{ss}}\Psi^T$ or sample coordinates $\Phi V_{\mathrm{fs}}$ (which both line 65's $X = \widetilde H\Psi^T, \Omega = \Phi\widetilde W$ and `figure/fig2/caption.md` Panel D assume), nor explains why every profile has first coordinate $1/\sqrt T$.
     2. **"Marginal-weighted SVD" (line 47) is unmotivated again:** Nothing explains why the SVD of $Z$ is weighted by the marginals (or why $D_r^{1/2}$ is omitted from projections while $D_c^{-1/2}$ enters $\Psi$).
     3. **Orphaned `"profile weights"` (line 75):** Line 75 asserts *"These feasible sums set the profile weights directly"* even though the draft never defined what a profile weight is or how $r_i, c_j$ weight profiles! Even 2–3 tight sentences restoring the $D_r^{1/2}$ vs. $D_c^{-1/2}$ distinction and $V_{\mathrm{ss}}\Psi^T, \Phi V_{\mathrm{fs}}$ would repair all three gaps at minimal word cost.

3. **Perron–Frobenius overstatement & singular-vector precision (lines 44–45):**
   - **Line 44:** $\sqrt{\mathbf c}$ and $\sqrt{\mathbf r}$ have norm $\sqrt T$, not unit norm, so they are *proportional* to a singular-vector pair (left $\sqrt{\mathbf r/T}$, right $\sqrt{\mathbf c/T}$ with $\sigma_1 = 1$).
   - **Line 45:** *"Perron–Frobenius theorem guarantees $\sqrt{\mathbf r/T}$ and $\sqrt{\mathbf c/T}$ will always be the first singular vectors pair"* overstates uniqueness and skips rectangularity: Perron–Frobenius applies to a square non-negative matrix (here the bipartite block matrix $\begin{pmatrix}0 & Z \\ Z^T & 0\end{pmatrix}$ or $Z^T Z, Z Z^T$), and guarantees $\sigma_1 = 1$ is the largest singular value so $(\sqrt{\mathbf r/T}, \sqrt{\mathbf c/T})$ is **a** leading singular pair (unique up to simultaneous sign flip only when support is connected; if disconnected, $\sigma_1 = 1$ is repeated). Also `<sup>Meyer-2000-textbook</sup>` is not yet in any repository `.bib` file and the primary text has not been checked here.

4. **Untested causal/efficacy claim at line 12:**
   - Current: *"Allowing unequal row and column sums can prevent such variance redistibution..."*
   - Figure 2 does not test variance redistribution across scalings (that belongs to later simulation figures), and even Expression scaling redistributes variance in $Z_{ij} = V_{ij}/\sqrt{r_i c_j}$ relative to raw $V$. Replace with a neutral statement (e.g., *"Allowing non-uniform row and column sums lets us vary how features are weighted, but generally breaks the scalar proportionality..."*).

5. **Vector vs. diagonal matrix confusion (line 58) & redundant re-introduction:**
   - Current: *"where both $\mathbf a$ and $\mathbf b$ have positive diagonal"* — $\mathbf a, \mathbf b$ are vectors with positive entries; $D_a, D_b$ are the diagonal matrices. Also line 3 already introduced $D_a, D_b$ and $\widetilde V = D_a V D_b$.

6. **"Leading bases" terminology slip (lines 54, 56):**
   - Calling the first rows of $\Phi, \Psi$ *"leading bases"* conflicts with the 2026-12-19 handoff (`artifact/20261219_figure2_simple_panels_notation_handoff.md:29`): the vectors that reconstruct profiles ($\mathbf c^T/\sqrt T$, $\mathbf r/\sqrt T$) are generally *not* perpendicular to the unit-sum plane; the **first projection directions** (first rows of $\Phi, \Psi$, equal to $T^{-1/2}\mathbf 1^T$) are perpendicular to the unit-sum plane (and hence to the $(k-1)$-dimensional simplex plane inside it).

7. **Missing meaning of $\Omega M X = \Sigma$ (lines 68–71) and abrupt ending / dropped component-scale step (lines 81–84):**
   - Cutting the 1-sentence coupling explanation leaves $\Omega M X = \Sigma$ stated without explaining *what* it buys operationally (given the SVD and $T$, knowing $X$ determines $\Omega$ and $M$ because every vertex shares first coordinate $1/\sqrt T$).
   - Cutting the final paragraph removed both the component-scale ambiguity / least-squares proportion normalization step (still in `text/method/method.md`) and any closing transition sentence to the next Results section. Confirm whether omitting component scaling from Results is intentional; a 1-sentence forward transition at the end still helps.

8. **Panel D wording & provenance (line 78):**
   - *"we generate exactly factorizable rank-three data and scale it"* drops *"illustrative"* (important per `figure/fig2/figure2_sources.md` archive caveats) and uses present tense *"generate"* alongside past tense *"remained"* (line 79).

9. **Noise-wording reversal check (line 9):**
   - Line 9 re-introduced *"tested noise models"* (whereas the previous prompt asked to avoid noise wording in Figure 2). If intentional as a clear backward citation to Fig. 1E, that is fine and clearer than *"tested models"*, just flagging the shift explicitly.

---

## 3. Typos, Grammar, Citation Syntax & Consistency Issues

- **Citation format drift:** Lines 3, 45, 77 use `<sup>ref:Kleverov</sup>`, `<sup>Meyer-2000-textbook</sup>`, `<sup>ref:Idel</sup>`, whereas `text/result/figure1.md` and `text/method/method.md` use `#ref:Kleverov&` / `#ref:Idel&`. Standardize across the manuscript.
- **Author citation (line 8):** *"Kleverov also showed"* → *"Kleverov et al. also showed"*.
- **Typos:** `redistibution` (line 12), `indcate` (line 44), `Infact` (line 45), `constent` (line 56).
- **Grammar & tone:**
  - Line 6: `"making all three matrices are therefore proportional to each other by a scalar factor"` (broken syntax + redundancy).
  - Line 14: `"by diagonal scalings by ... with r denotes ... c denotes ..."` (broken grammar; also `"row/column marginals"` should be clear vectors).
  - Line 17: `"let's consider"` (informal contraction → `"consider"`).
  - Line 34: `"These positive scaling preserve"` → `"This positive rescaling preserves"` (or `"These positive multipliers preserve"`).
  - Line 45: missing `"the"` before `"Perron–Frobenius theorem"`; `"first singular vectors pair"` → `"leading singular vector pair"`.
  - Line 72: `"Scaling therefore become tunable parameters"` → `"Scaling therefore becomes a tunable choice"` (or `"Row and column marginals therefore become tunable parameters"`).
  - Line 76: `"The resulting scaling multiplies..."` conflates diagonal scaling $D_a V D_b$ with marginal standardization in $Z$.
  - Capitalization inconsistency: `uniform sum scaling` (l4) / `Uniform scaling` (l9, l36, l79) / `uniform scaling` (l58) and `expression scaling` (l13, l14, l58) / `Expression scaling` (l79).
