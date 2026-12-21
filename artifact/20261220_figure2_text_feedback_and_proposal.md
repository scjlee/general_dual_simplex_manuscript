# Critical Feedback and Motivation Proposal for `text/result/figure2.md`

- **Target reviewed:** `text/result/figure2.md` (HEAD `c473e8572d299842290c8e4240ed6abaa4749ec2`)
- **Companion sources inspected:** `figure/fig2/figure2.png` (opened directly), `figure/fig2/caption.md`, `figure/fig2/README.md`, `text/result/figure1.md`, `text/method/method.md`, `README.md`, `artifact/20261215_dual_simplex_duality_and_figure2.md`, `artifact/20261215_lab_presentation_ca_geometry_summary.md`, `artifact/handoff/20261220-0707_committee_fig2_results_response.md`
- **Companion standalone revised text:** `artifact/20261220_figure2_text_revised_draft.md` (`text/result/figure2.md` was left unmodified)

---

## 1. Critical Feedback on `text/result/figure2.md`

Overall, the current draft is mathematically sound and aligns well with the five panels of `figure/fig2/figure2.png`, but its central methodological transition (lines 13–36) reads like a compressed "notice that" textbook proof. It states *what* formulas work without explaining *why* a reader should construct them or *what problem* each algebraic step solves.

### Primary drawbacks

1. **Unmotivated entrywise geometric mean (lines 13–21).**
   - Lines 10–11 note that uniform scaling makes $V_{\mathrm{ss}} = (m/n)V_{\mathrm{fs}}$, so one SVD serves both profile matrices with constant leading singular vectors. Lines 13–15 note that unequal sums break proportionality, leaving $D_r V_{\mathrm{ss}} = \widetilde V = V_{\mathrm{fs}} D_c$. Line 16 then jumps straight to: *"We combine the two normalizations symmetrically by taking their entrywise geometric mean $Z_{ij} = \sqrt{(V_{\mathrm{ss}})_{ij}(V_{\mathrm{fs}})_{ij}} = \widetilde V_{ij}/\sqrt{r_i c_j}$."*
   - **What is missing:**
     - **Why not simpler alternatives?** A reader immediately wonders why we do not take two separate SVDs of $V_{\mathrm{ss}}$ and $V_{\mathrm{fs}}$, run an ordinary SVD directly on $\widetilde V$, or take the ordinary arithmetic average $\tfrac12(V_{\mathrm{ss}} + V_{\mathrm{fs}})$.
     - **Why the geometric mean specifically?** "Symmetrically" does not distinguish the geometric mean from the arithmetic or harmonic mean. The real mathematical reason is structural: an additive average generally breaks the rank-$k$ product structure (raising rank up to $2k$), whereas a multiplicative (positive diagonal) rescaling $D_u \widetilde V D_v$ preserves rank $k$. Even stronger, splitting the row and column normalizations with exact $-1/2$ powers is not an arbitrary symmetric guess—it is the **unique** positive diagonal rescaling (up to scalar factors) whose paired SVD projections recover constant first rows in both spaces.

2. **Undefined term "marginal" before "marginal-weighted SVD" (line 24; also in `figure/fig2/caption.md`).**
   - Throughout `text/result/figure1.md` and `text/result/figure2.md` lines 4–23, $\mathbf r$ and $\mathbf c$ are called *"row and column sums."* Line 24 suddenly introduces *"marginal-weighted SVD"* (repeated on line 62 and inside Panel B of `figure/fig2/figure2.png`) without ever defining the row and column sums as **row and column marginals**.
   - The same omission occurs in `figure/fig2/caption.md`: Panel A defines $\mathbf r$ and $\mathbf c$ as *"row sums"* and *"column sums,"* while Panel B's graphic is titled *"Marginal-weighted SVD"* with no bridge in the caption.

3. **Unmotivated marginal-weighted SVD and projection matrices $\Phi, \Psi$ (lines 24–36).**
   - Line 24 declares *"For any positive scaling, one marginal-weighted SVD gives both projections (Fig. 2B)"* and drops three formulas at once ($Z = D_r^{-1/2}\widetilde V D_c^{-1/2} = S^T \Sigma R$, $\Phi = S D_r^{-1/2}$, $\Psi = R D_c^{-1/2}$).
   - **Four unanswered reader questions:**
     1. **Why is the SVD of $Z$ a "marginal-weighted" SVD?** Written only as $D_r^{-1/2}\widetilde V D_c^{-1/2}$, $Z$ looks like an unweighted SVD of a rescaled matrix. Without rewriting it in profile form—$Z = D_r^{1/2}(V_{\mathrm{ss}} D_c^{-1/2}) = (D_r^{-1/2} V_{\mathrm{fs}}) D_c^{1/2}$—the reader cannot see that the SVD weights feature profiles by row marginals $r_i$ (and sample profiles by column marginals $c_j$) while rescaling opposite axes by inverse square-root marginals.
     2. **What is the geometric/statistical meaning of those two square-root factors?** Without explaining point-mass weighting ($r_i, c_j$) and inverse-marginal axis rescaling ($c_j^{-1/2}, r_i^{-1/2}$; the $\chi^2$ metric of correspondence analysis that aligns the marginal-weighted centroid perpendicular to the rescaled unit-sum plane), the $-1/2$ exponents feel plucked from thin air.
     3. **Where do $\Phi = S D_r^{-1/2}$ and $\Psi = R D_c^{-1/2}$ come from?** Line 28 defines them abruptly and line 32 asserts $V_{\mathrm{ss}}\Psi^T$ and $\Phi V_{\mathrm{fs}}$. Showing that projecting unweighted unit-sum profiles applies only the axis rescaling—$(V_{\mathrm{ss}} D_c^{-1/2})R^T = V_{\mathrm{ss}}\Psi^T$ and $S(D_r^{-1/2}V_{\mathrm{fs}}) = \Phi V_{\mathrm{fs}}$—makes $\Phi$ and $\Psi$ self-evident instead of mysterious.
     4. **Why is $(\sqrt{\mathbf r/T}, \sqrt{\mathbf c/T})$ a leading singular pair (line 34)?** Line 34 says *"Choosing $\sqrt{\mathbf r/T}$ and $\sqrt{\mathbf c/T}$ as the leading singular pair..."* without showing in half a sentence *why* they are a singular pair ($Z\sqrt{\mathbf c/T} = \sqrt{\mathbf r/T}$ and $Z^T\sqrt{\mathbf r/T} = \sqrt{\mathbf c/T}$, giving $\sigma_1 = 1$).

### Secondary drawbacks (worth polishing alongside the main fix)

4. **Paragraph 2 (lines 7–11) under-specifies what uniform sums bought DualSimplex.**
   - Line 11 states *"One SVD of $\widetilde V$ therefore serves both profile matrices, with constant vectors as the leading singular pair,"* but does not say *why* constant leading singular vectors matter (they separate the unit-sum normalization constraint as a single constant first coordinate, leaving $k-1$ coordinates inside each flat simplex). Stating both benefits explicitly in Paragraph 2 sets up the exact design criteria that unequal sums break and that $Z$ must restore.

5. **Scope transition in lines 13–14.**
   - Line 13 refers specifically to Expression sums (without stating that Expression rescales $V$ by a single constant), and line 14 jumps immediately to arbitrary positive multipliers $\mathbf a, \mathbf b$ without a transition phrase (*"More generally..."*).

6. **Missing link to classical correspondence analysis (CA).**
   - The marginal-weighted SVD of $Z$ is the generalized SVD underlying correspondence analysis applied to $\widetilde V$, retaining the leading trivial component so that both normalization constraints stay explicit. Naming this connection briefly (with a standard reference, e.g., Greenacre; bibliography key to verify) anchors the math in an established framework rather than presenting it as an ad hoc trick.

7. **Minor leaps and notation timing elsewhere in the text.**
   - **Line 7 vs. line 34:** $T$ is used on line 7 (*"total $T$"*) and only formally defined as $T = \sum_{ij}\widetilde V_{ij}$ on line 34; defining $T = \sum_{ij}\widetilde V_{ij}$ at first use (line 7) is cleaner.
   - **Line 35 vs. `figure/fig2/caption.md`:** Line 35 states *"The first projection direction is thus perpendicular to the unit-sum plane (Fig. 2C)."* This is true for the first row $\boldsymbol\psi_1 = \mathbf 1/\sqrt T$ (and $\boldsymbol\phi_1 = \mathbf 1/\sqrt T$), whereas under unequal marginals the remaining directions $\boldsymbol\psi_2,\dots,\boldsymbol\psi_k$ are marginal-orthogonal ($\Psi D_c \Psi^T = I_k$), not Euclidean-orthogonal (as `caption.md` notes). Any geometric explanation of right-angle alignment must distinguish Euclidean orthogonality in the *rescaled* space ($S, R$) from weighted orthogonality in the *original* profile space ($\Phi, \Psi$).
   - **Line 42:** Asserting *"Each feature profile is a convex combination of rows of $\widetilde H$..."* skips one half-line showing why (dividing row $i$ of $\widetilde V = \widetilde W M \widetilde H$ by $r_i$ writes $(V_{\mathrm{ss}})_{i,\ast}$ as a nonnegative weighted average of the rows of $\widetilde H$, and analogously for columns of $V_{\mathrm{fs}}$ and $\widetilde W$).
   - **Line 54:** Explicitly noting $Z_{ij} = (a_i b_j / \sqrt{r_i c_j}) V_{ij}$ from $\widetilde V_{ij} = a_i b_j V_{ij}$ makes the origin of the entry weight immediate.

---

## 2. Proposed Motivation for Both Sections (with Mathematical Verification)

### Motivation 1: Why the entrywise geometric mean $Z_{ij} = \sqrt{(V_{\mathrm{ss}})_{ij}(V_{\mathrm{fs}})_{ij}}$?

Build the motivation in three short, logical steps from the exact problem left open by Panel A:

1. **State the exact design goal established by DualSimplex:** Under uniform sums, one ordinary SVD of $\widetilde V$ achieved two things simultaneously: (a) one shared decomposition coupling both profile spaces, and (b) constant leading singular vectors isolating the unit-sum constraint as a single constant coordinate.
2. **Rule out the naive alternatives under unequal marginals:**
   - Separate SVDs of $V_{\mathrm{ss}}$ and $V_{\mathrm{fs}}$ break the single shared link (and treat all rows or columns equally regardless of marginal mass).
   - An ordinary SVD directly on $\widetilde V$ preserves rank $k$ and links left and right subspaces, but its leading singular vectors are no longer constant, so the unit-sum plane is no longer isolated as a single constant coordinate.
   - An additive average $\tfrac12(V_{\mathrm{ss}} + V_{\mathrm{fs}})$ generally breaks the rank-$k$ product structure (raising rank up to $2k$).
3. **Derive the geometric mean as the rank-preserving, uniquely forced multiplicative compromise:**
   - To preserve rank $k$, any shared matrix must rescale $\widetilde V$ diagonally: $Z = D_u \widetilde V D_v$ ($u_i, v_j > 0$), giving paired projections $\Phi = S D_u$ and $\Psi = R D_v$ that automatically satisfy $\Phi \widetilde V \Psi^T = S Z R^T = \Sigma$.
   - Since $V_{\mathrm{ss}} = D_r^{-1}\widetilde V$ normalizes only rows and $V_{\mathrm{fs}} = \widetilde V D_c^{-1}$ normalizes only columns, splitting both normalizations evenly yields the entrywise geometric mean:
     $$Z_{ij} = \sqrt{(V_{\mathrm{ss}})_{ij}(V_{\mathrm{fs}})_{ij}} = \frac{\widetilde V_{ij}}{\sqrt{r_i c_j}}.$$
   - **Uniqueness justification (proof summary for Methods, 1 sentence in Results):** Requiring the first rows of $\Phi = S D_u$ and $\Psi = R D_v$ to be constant ($\Phi_{1,\ast} \propto \mathbf 1^T$, $\Psi_{1,\ast} \propto \mathbf 1^T$) means $S_{1,\ast}^T \propto \mathbf u^{-1}$ and $R_{1,\ast}^T \propto \mathbf v^{-1}$. Requiring this positive pair to be a singular vector pair of $Z = D_u \widetilde V D_v$ gives $D_u \mathbf r \propto \mathbf u^{-1}$ and $D_v \mathbf c \propto \mathbf v^{-1}$, which **uniquely** forces $u_i \propto r_i^{-1/2}$ and $v_j \propto c_j^{-1/2}$ (up to positive scalar factors; setting both constants to $1$ gives $\sigma_1 = 1$ and the exact geometric mean). Note: by Cauchy–Schwarz on $Z_{ij} = \widetilde V_{ij}/\sqrt{r_i c_j}$, $\sigma_{\max}(Z) = 1$, so $(\sqrt{\mathbf r/T}, \sqrt{\mathbf c/T})$ is always a leading singular pair (unique up to sign when the nonzero-entry graph is connected).

### Motivation 2: Why marginal-weighted SVD and $\Phi = S D_r^{-1/2}$, $\Psi = R D_c^{-1/2}$?

1. **Define "marginals" first:** Introduce the row sums $\mathbf r = \widetilde V\mathbf 1$ and column sums $\mathbf c = \widetilde V^T\mathbf 1$ explicitly as the **row and column marginals** of $\widetilde V$ right when unequal sums are introduced (before either $Z$ or "marginal-weighted SVD" appears).
2. **Reveal the dual profile factorization of $Z$:**
   $$Z = D_r^{-1/2}\widetilde V D_c^{-1/2} = D_r^{1/2}\bigl(V_{\mathrm{ss}} D_c^{-1/2}\bigr) = \bigl(D_r^{-1/2} V_{\mathrm{fs}}\bigr) D_c^{1/2} = S^T\Sigma R.$$
   This single line turns the formula from an algebraic trick into transparent geometry and statistics:
   - **Point-mass weighting ($D_r^{1/2}$ on rows of $V_{\mathrm{ss}}$; $D_c^{1/2}$ on columns of $V_{\mathrm{fs}}$):** Because SVD minimizes squared error, multiplying row $i$ of the rescaled feature profiles by $\sqrt{r_i}$ weights that profile's squared error by its marginal $r_i$ (and analogously $c_j$ for sample profiles), giving larger-marginal profiles proportionally more influence instead of equal influence. (Kept strictly neutral—making no premature claim that higher-marginal weighting always improves noisy deconvolution, since Uniform outperformed Expression under multiplicative noise.)
   - **Inverse-marginal axis rescaling ($D_c^{-1/2}$ on columns of $V_{\mathrm{ss}}$; $D_r^{-1/2}$ on rows of $V_{\mathrm{fs}}$):** Dividing coordinate axes by the square root of the opposite marginal defines the $\chi^2$ metric of correspondence analysis. Geometrically, in the feature profile space the marginal-weighted centroid is $\mathbf c/T$ (which meets the unit-sum plane $\mathbf 1^T\mathbf v = 1$ obliquely unless $\mathbf c$ is uniform); rescaling sample coordinates by $D_c^{-1/2}$ maps the plane to $\mathbf u^T \sqrt{\mathbf c} = 1$ and moves the weighted centroid to $\sqrt{\mathbf c}/T$, uniquely aligning centroid and plane normal at a right angle.
   - **One SVD fits both clouds simultaneously:** Because $r_i^{-1/2} = r_i^{1/2} r_i^{-1}$, the same marginal factors that weight feature profiles and rescale sample axes simultaneously rescale feature axes and weight sample profiles. Minimizing $\|Z - \widehat Z\|_F^2$ therefore solves the same marginal-weighted squared-error approximation in both spaces:
     $$\|Z - \widehat Z\|_F^2 = \sum_{i,j}\frac{r_i}{c_j}\bigl((V_{\mathrm{ss}})_{ij} - (\widehat V_{\mathrm{ss}})_{ij}\bigr)^2 = \sum_{i,j}\frac{c_j}{r_i}\bigl((V_{\mathrm{fs}})_{ij} - (\widehat V_{\mathrm{fs}})_{ij}\bigr)^2.$$
     This is the generalized SVD of classical correspondence analysis applied to $\widetilde V$, retaining the trivial leading component so both unit-sum constraints stay explicit.
3. **Make $\Phi$ and $\Psi$ fall out directly from projection:**
   - The point-mass factors ($D_r^{1/2}$ on rows, $D_c^{1/2}$ on columns) weight profiles during subspace fitting, but multiplying a profile by $\sqrt{r_i}$ or $\sqrt{c_j}$ would pull it radially off its unit-sum plane.
   - Projecting an unweighted unit-sum profile therefore applies only the axis rescaling followed by the singular vectors: $(V_{\mathrm{ss}} D_c^{-1/2}) R^T = V_{\mathrm{ss}}\Psi^T$ and $S(D_r^{-1/2} V_{\mathrm{fs}}) = \Phi V_{\mathrm{fs}}$, immediately motivating $\Phi = S D_r^{-1/2}$ and $\Psi = R D_c^{-1/2}$ (which are marginal-orthonormal: $\Phi D_r \Phi^T = I_k$ and $\Psi D_c \Psi^T = I_k$).
4. **Show why $(\sqrt{\mathbf r/T}, \sqrt{\mathbf c/T})$ is the leading singular pair:**
   - Because $\widetilde V\mathbf 1 = \mathbf r$ and $\widetilde V^T\mathbf 1 = \mathbf c$, $Z\sqrt{\mathbf c/T} = \sqrt{\mathbf r/T}$ and $Z^T\sqrt{\mathbf r/T} = \sqrt{\mathbf c/T}$, so this positive unit pair is a leading singular pair of $Z$ with $\sigma_1 = 1$. In $\Phi$ and $\Psi$, dividing by $\sqrt{\mathbf r}$ and $\sqrt{\mathbf c}$ cancels the marginals to give constant first rows $1/\sqrt T$, ensuring every unit-sum profile has first coordinate $1/\sqrt T$.

---

## 3. Narrative Structure Options for Committee Evaluation

Three ways to organize this motivation in a *Nature Methods* / *Nature Communications* / *Genome Biology* Results section:

| Option | Narrative flow | Pros | Risks |
|---|---|---|---|
| **A. Dual-bridge (implemented in `artifact/20261220_figure2_text_revised_draft.md`)** | Follow Fig. 2A→2B: (1) motivate $Z_{ij} = \sqrt{(V_{\mathrm{ss}})_{ij}(V_{\mathrm{fs}})_{ij}}$ from preserving rank $k$ + unique constant-coordinate diagonal rescaling; (2) rewrite $Z = D_r^{1/2}(V_{\mathrm{ss}} D_c^{-1/2}) = (D_r^{-1/2} V_{\mathrm{fs}}) D_c^{1/2}$ to motivate marginal-weighted SVD, CA connection, and $\Phi, \Psi$. | Directly matches both Panel A ($V_{\mathrm{ss}}, V_{\mathrm{fs}}$) and Panel B (marginal-weighted SVD); explains every symbol cleanly without hand-waving (1,276 `wc -w` tokens vs. 1,329 in `figure1.md`). | Substantially longer in the middle paragraphs than the original 765-token draft; risk of feeling repetitive because the $-1/2$ factor is justified from two angles unless roles stay crisply separated. |
| **B. Weighted-SVD-first (CA-first)** | Start from wanting a single marginal-weighted SVD of both profile clouds (mass weighting + $\chi^2$ axis rescaling), derive $Z = D_r^{1/2}(V_{\mathrm{ss}} D_c^{-1/2}) = (D_r^{-1/2} V_{\mathrm{fs}}) D_c^{1/2}$, and note afterward that $Z_{ij} = \sqrt{(V_{\mathrm{ss}})_{ij}(V_{\mathrm{fs}})_{ij}}$ is equivalently the entrywise geometric mean. | Single unified derivation from statistical/geometric first principles; zero risk of explaining $-1/2$ twice. | De-emphasizes the geometric-mean bridge directly following Panel A's $V_{\mathrm{ss}}$ vs. $V_{\mathrm{fs}}$ comparison; may feel more like a CA textbook introduction than a direct generalization of DualSimplex. |
| **C. Lean Results + Methods split** | Keep Option A's structure in Results, but trim the uniqueness statement and right-angle centroid-normal explanation to one-line pointers to Methods (target ~950–1,050 `wc -w` tokens). | Fastest read for biology-oriented readers while still removing every "notice that" leap. | Might leave quantitatively minded readers still asking *why* $-1/2$ specifically rather than another exponent unless they flip to Methods. |

### Specific questions for the committee
1. **Accuracy & mathematical precision:** Are all mathematical claims in `artifact/20261220_figure2_text_feedback_and_proposal.md` and `artifact/20261220_figure2_text_revised_draft.md` strictly accurate (rank of additive average, uniqueness of $D_r^{-1/2}\widetilde V D_c^{-1/2}$, marginal-weighted SVD / $\chi^2$ right-angle geometry, weighted vs. Euclidean orthogonality relative to Fig. 2C, and $T > 0$ scaling)?
2. **Pedagogical flow & option choice:** Does `artifact/20261220_figure2_text_revised_draft.md` (Option A) solve the "notice that" problem cleanly for target journals (*Nature Methods* / *Nature Communications* / *Genome Biology*), or would Option B, Option C, or a hybrid work better?
3. **Figure/caption alignment:** Does the revised text remain fully consistent with `figure/fig2/figure2.png` and `figure/fig2/caption.md`, and should `figure/fig2/caption.md` also define "marginals" in Panel A/B?
4. **Citations & scope:** Should classical correspondence analysis be cited right here (and with which canonical citation key), and are there any remaining "notice that" gaps or unnecessary technical details in the draft?
