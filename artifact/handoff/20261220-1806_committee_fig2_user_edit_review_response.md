# Committee Consensus Response: User-Edited `text/result/figure2.md`

- **Request handoff:** `artifact/handoff/20261220-1806_committee_fig2_user_edit_review.md`
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (working-tree `text/result/figure2.md` edited atop HEAD `c473e8572d299842290c8e4240ed6abaa4749ec2`)
- **Active Figure 2 versions (house rule `2026-12-18`):**
  - Active visual review target: `figure/fig2/figure2.png` (600 dpi; opened directly by both reviewers)
  - Editable master: `figure/fig2/figure2.svg` (not opened)
- **Reviewed Lead feedback (preserved unmodified as reviewed):** `artifact/20261220_figure2_user_edit_feedback.md`
- **Fresh cross-provider committee members (read-only, no file edits, no experiments, full outputs read via `get_agent_activity`, both archived):**
  - **Claude Opus 5.5** (`high`, `profile=Advisor - Opus 5.5`, agent `1249d115-cfb3-481c-a390-1874f6b84b93`)
  - **Codex GPT-6.3-Astra** (`high`, `profile=Advisor - Astra 6.3`, agent `f6eb974c-29b0-477d-a9cd-97d603ec05d6`)
- **Rounds:** 1 round — full convergence on the narrative verdict, all must-fix bugs, Option 3 for $D_a, D_b$ placement, and two corrections to the Lead's feedback; no Round 2 needed.

---

## 1. Converged Verdict

| Topic | Converged Assessment |
|---|---|
| **User's new narrative arc** | **Keep it—stronger than the committed version.** Leading with DualSimplex's proportional property ($\widetilde V = (T/m)V_{\mathrm{ss}} = (T/n)V_{\mathrm{fs}}$) and immediately contrasting it with the Fig. 1F variance-dominance failure gives readers a clear motivation before relaxing uniform sums. Deferring $D_a, D_b$ is mathematically clean because $Z, \Phi, \Psi$ depend only on $(\mathbf r, \mathbf c)$. |
| **Dropping zero-pattern qualifier (line 3)** | **Endorsed by both reviewers.** Working-tree `text/method/method.md:5` already states the zero-pattern feasibility condition, matching the 2026-12-19 informal main-text decision (`artifact/decisions.md`). |
| **Placement of $\widetilde V = D_a V D_b$** | **Both independently converged on Option 3:** describe positive row/column rescaling in plain words in Paragraph 1–2 (bridging Fig. 2A's first arrow without early symbol clutter), introduce the symbols $\mathbf a, \mathbf b$ and $\widetilde V = D_a V D_b$ at **line 44** (start of *"To see why the simplices remain linked..."*) with a pointer to Fig. 2A, and optionally define $D_a, D_b$ briefly in `figure/fig2/caption.md` Panel A (staying under the 300-word limit). |
| **Audit of Lead's feedback** | **Core structural catches confirmed; two Lead mistakes caught independently by both reviewers:** (1) **Reject Lead's line 9 replacement** (*"one ordinary SVD of $\widetilde V$ no longer serves both profile matrices"* is mathematically false in the noiseless model—one SVD of $\widetilde V$ still spans both subspaces and gives a diagonal link; unequal sums specifically break proportionality/shared singular vectors and the constant leading pair); (2) **Lead's middle line numbers were off by ~3 lines** (actual lines are **32–40** for `"marginal"` uses, **38** for `"any positive scaling"`, and **44** for `To see why the simplices remain linked`). |

---

## 2. Prioritized Revisions (Verified Against Actual Line Numbers of `text/result/figure2.md`)

### Must-fix structural & mathematical repairs

1. **Add a bridge and mark both noiseless $\leftrightarrow$ noisy switches (lines 3–9):**
   - Line 6 cites Fig. 1F without naming perturbed data ($V_{\mathrm{obs}}$), and line 8 jumps back to noiseless proportionality without a bridge question or an explicit return to $V = WH$.
   - Fix Fig. 1F wording: say *"total observed variance"* (avoiding implying scaling created the original noise dominance within low-expression features), cite **Fig. 1E,F** (upweighting is in 1E; noise share in 1F), and add a 1-sentence bridge question linking the Fig. 1F noise/weighting issue to allowing unequal row and column sums while preserving linked simplices.
2. **Define `"marginals"` at line 9 and delete line 61:**
   - `"marginal"` is used at **lines 32, 33, 36, 38, and 40** before line 61 defines it (and line 61 duplicates $\mathbf r = \widetilde V\mathbf 1, \mathbf c = \widetilde V^T\mathbf 1$ from line 9). Define row and column sums as **marginals** at line 9 and remove line 61.
3. **Move $\widetilde V = D_a V D_b$ to line 44 (Option 3) and fix line 38:**
   - **Lines 44–45** use $D_a, D_b$ before line 60 defines them, and **line 58** concludes for *"every positive diagonal scaling"* before line 60. Introduce $\widetilde V = D_a V D_b$ at **line 44** (with a brief plain-English mention of positive row/column rescaling in Paragraphs 1–2 and a callback to Fig. 2A at line 44). Change *"any positive scaling"* at **line 38** to *"any positive marginals"*.
4. **State non-negative factors and $k$ components (line 3):**
   - *"non-negative data $V = WH$"* does not state $W, H \ge 0$ or $k$ components, which the convex combinations at line 48 rely on.
5. **Narrow lines 5 and 9 accurately (do NOT use the Lead's line 9 replacement):**
   - Proportionality gives **shared singular vectors** (for $\widetilde V, V_{\mathrm{ss}}, V_{\mathrm{fs}}$) and a **constant leading singular pair**—do not claim unequal sums break simultaneous subspace estimation by one SVD (`todo.md:19`).
6. **Fix line 62 logical link and `"weight"` clash:**
   - *"Thus"* at line 62 no longer follows once line 61 is removed, and *"weight $a_i b_j / \sqrt{r_i c_j}$"* clashes with lines 36–37 (where *"weight"* means the profile squared-error weight $r_i, c_j$). Distinguish **entry multiplier** $a_i b_j / \sqrt{r_i c_j}$ from profile weights $r_i, c_j$ (or frame line 62 directly around prescribing profile weights/marginals).
7. **Repair unpolished grammar (lines 3, 5, 6, 8, 9):**
   - Fix `"a ... data"` (line 3), `"leaving k-1 dimensional simplex planes"` (line 5), `"made noise in them dominated"` (line 6), subjectless `"Without equal row and column sums generally breaks..."` (line 8), and split the 62-word sentence at line 9 (making `"row sums"`/`"column sums"` plural and capitalizing `"Expression"`).

### Recommended mathematical & clarity improvements (flagged by committee)

- **Line 20:** *"preserves rank $k$ and admits a non-negative factorization with $k$ components"* (rescaling changes the factors themselves; Astra).
- **Line 22:** Note briefly that non-negativity of $Z$ and positivity of $\sqrt{\mathbf r}, \sqrt{\mathbf c}$ make this a *leading* singular pair with singular value 1 (Astra).
- **Line 24:** *"one compact SVD of $Z$"* (matching line 31 and Panel B caption).
- **Line 4:** Optionally add *", so $V_{\mathrm{ss}} = (m/n)V_{\mathrm{fs}}$"* to match Fig. 2A top verbatim (Opus recommends; Astra treats as optional).
- **Line 55 & 58:** Optionally note *"Because $\Sigma$ is nonsingular, $X$ is invertible"* (line 55) and *"nontrivial singular values"* (line 58) (Astra must-fix / Opus optional).
- **Trim threefold repetition of the constant first coordinate** across lines 5, 22, and 40–42 (both).
- **Caption (`figure/fig2/caption.md`):** Define marginals in Panel A (and optionally $D_a, D_b$ if within the 300-word limit; currently 280 `wc -w` tokens).

---

## 3. Complementary Editorial Choices for the User (No Material Disagreement)

1. **Placement of the noisy marginal-weighted SVD paragraph (lines 36–38) relative to the `1/√T` geometry paragraph (lines 40–42):**
   - **Astra:** Move lines 40–42 (constant first coordinate `1/√T`, Fig. 2C) immediately after line 34 so the noiseless geometric argument runs uninterrupted, and place the noisy weighted-error interpretation (lines 36–38) cleanly afterward right before prescribed marginals.
   - **Opus:** Keep lines 36–38 right beside lines 32–34 (putting line 36 before line 32 so *"counts during fitting"* is defined before it is used) and add one neutral sentence connecting Expression weighting back to Fig. 1F (*"Under Expression scaling, each feature's weight is proportional to its original total, so low-expression features count less than under uniform scaling."*).
2. **Remaining edge-case details (line 63 matching-zeros criterion; lines 68–69 graph connectivity):**
   - **Opus:** Notes these are the same class of technical edge case removed from line 3 and could also move to Methods once the empty *"Prescribed marginal scaling"* and *"Subspace estimation"* headings in `text/method/method.md` are filled in.
   - **Astra:** Favors keeping the brief connectedness sentence in the GDS workflow paragraph (lines 68–69) as written.
3. **Correspondence analysis (CA) credit:** Both reviewers preserved the 2026-12-19 decision to keep CA uncredited in Figure 2 Results and defer it to its dedicated figure/text (or Methods).

---

## 4. Evidence and Limits

- **Visual materials opened:** Both reviewers opened `figure/fig2/figure2.png` directly (Astra also opened `figure/fig1/figure1.png`; Opus viewed `figure/fig2/figure2.png` downscaled to 1904 × 1956 from 4252 × 4370). Neither opened the editable master `figure/fig2/figure2.svg` or `figure/fig2/figure2.pdf`.
- **Sources inspected:** Working-tree `text/result/figure2.md` (and `git diff` vs. `c473e8572d299842290c8e4240ed6abaa4749ec2`), `artifact/20261220_figure2_user_edit_feedback.md`, `figure/fig2/caption.md`, `figure/fig2/figure2_sources.md`, `text/result/figure1.md`, `text/method/method.md`, `README.md`, `todo.md`, `artifact/decisions.md`, `artifact/20261219_figure2_simple_panels_notation_handoff.md`, `artifact/20261217_figure1_verified_numbers.md`, and `../general_dual_simplex` 0.49.0 (`69f2b577787720e0595f7cd17d2318c22e84a67e`, `R/dso-projection.R`, `R/dso-optimization-post-processing.R`).
- **Limits / disclosure:** Opus noted that much of lines 11–58 originated from an earlier converged draft that another Claude Opus 5.5 instance helped write (reduced independence on that middle block); `text/method/method.md` still has empty *"Prescribed marginal scaling"* and *"Subspace estimation"* headings; primary texts of Kleverov et al. and Idel were not re-checked in this round; no tracked files were edited and no experiments were run.
