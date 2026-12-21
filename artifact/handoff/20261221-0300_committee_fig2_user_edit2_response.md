# Committee Consensus Response: User's Latest Edit of `text/result/figure2.md` (HEAD `8e78c53`)

- **Request handoff:** `artifact/handoff/20261221-0300_committee_fig2_user_edit2.md`
- **Lead feedback audited:** `artifact/20261221_figure2_user_edit2_feedback.md`
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (HEAD `8e78c537355d37d129fbf23118dbe07c7931fe5b`, 998 `wc -w` tokens; parent `c7ce66484724f2355ff73b43b3dc524bd9c218e4`, 1,408 `wc -w` tokens)
- **Active Figure 2 versions (house rule `2026-12-18`):**
  - Active visual review target: `figure/fig2/figure2.png` (600 dpi; opened directly by both reviewers)
  - Editable master: `figure/fig2/figure2.svg` (not opened)
- **Fresh cross-provider committee members (read-only, no file edits, no experiments, full outputs read via `get_agent_activity`, both archived):**
  - **Claude Opus 5.5** (`high`, `profile=Advisor - Opus 5.5`, agent `f93a1427-399e-48f3-b96e-125be254185f`)
  - **Codex GPT-6.3-Astra** (`high`, `profile=Advisor - Astra 6.3`, agent `75aaddda-ccaa-4960-b079-91c33ca8473a`)
- **Rounds:** 1 round — full convergence on verdict, all must-fix blockers, and surgical target length (~1,070 words); no Round 2 needed.

---

## 1. Converged Verdict

**Keep the user's tighter ~1,000-word structure, but fix the mathematical, scope, and missing-link errors before approving.** Both reviewers praised the brisker pacing, direct opening, geometric-mean step (lines 17–32), and moving the full weighted-distance derivation and component-scale paragraph to Methods. All required surgical repairs add only ~75 words (~1,074 `wc -w` tokens total) without re-bloating the text.

---

## 2. Unanimous Must-Fix Blockers (HEAD `8e78c53`)

1. **Line 60 — Wrong formula for $\widetilde H$:** Printed as $\widetilde H = (D_a W) D^{-1}_{(H D_b)\mathbf 1}$ (wrong factor $D_a W$ and wrong multiplication side, yielding an $m \times k$ matrix instead of $k \times n$). Correct form is $\widetilde H = D^{-1}_{(H D_b)\mathbf 1}(H D_b)$. Both reviewers recommend stating this normalization in plain words in Results (avoiding nested subscripts and avoiding Lead's proposed $\mathbf w, \mathbf h$ clash with Fig. 2C's vertex labels $\tilde{\mathbf w}_j, \tilde{\mathbf h}_j$; the full formulas already sit in `text/method/method.md:88`).
2. **Lines 9–10 & 12 — Missing SNR 10 scope and overclaimed `"prevent such variance redistibution"`:**
   - Fig. 1E shows the variance shift at **SNR 10 only**, and `text/result/figure1.md:54` explicitly notes that variance redistribution alone need not harm recovery.
   - Saying unequal sums `"can prevent such variance redistibution"` is imprecise/false for $Z$ entering the SVD: Expression preserves relative variance shares in $\widetilde V$ (global constant), but in $Z_{ij} = \widetilde V_{ij}/\sqrt{r_i c_j}$ squared feature contributions scale as $r_i$ (between raw $V$'s $r_i^2$ and Uniform's equal weights), reducing rather than preventing upweighting. Replace with *"lets us give low-expression features less weight than Uniform scaling does"* (or *"lets us vary feature weights"*).
3. **Line 14 — Overly narrow scope:** *"Under this expression scaling"* restricts $\widetilde V = D_r V_{\mathrm{ss}} = V_{\mathrm{fs}} D_c$, which holds under **any** positive scaling (required by lines 26–32 and stated in caption A).
4. **Lines 44–45 — Leading singular pair, Perron–Frobenius vs. Methods, and unverified Meyer citation:**
   - $\sqrt{\mathbf c}$ and $\sqrt{\mathbf r}$ have norm $\sqrt T$, not 1; $\sqrt{\mathbf r/T}$ and $\sqrt{\mathbf c/T}$ form **a** leading singular pair with $\sigma_1 = 1$ (unique up to sign only under connected support).
   - `text/method/method.md:47–56` proves $\sigma_1 = 1$ by **Cauchy–Schwarz**, not Perron–Frobenius, and `Meyer-2000-textbook` is absent from all repository `.bib` files and unverified against the primary text. Either drop the Perron–Frobenius / Meyer reference and point to `(Methods)` (Astra's preference), or verify Meyer and add Perron–Frobenius to Methods (Opus).
5. **Lines 47, 54–56, 75 — Missing projected coordinates, missing $1/\sqrt T$, and undefined `"marginal-weighted"` / `"profile weights"`:**
   - Cutting the projection paragraph left `"marginal-weighted SVD"` (l47) and `"profile weights"` (l75) unexplained, dropped $V_{\mathrm{ss}}\Psi^T$ and $\Phi V_{\mathrm{fs}}$ (assumed by Fig. 2C, caption D, and l79 `"coordinates 2 and 3"`), never stated that the positive leading pair is placed first in $S$ and $R$, omitted the shared first coordinate $1/\sqrt T$, and called the first rows of $\Phi, \Psi$ `"leading bases"` instead of **"first projection directions"** (`artifact/20261219_figure2_simple_panels_notation_handoff.md:29`). Restoring 2–3 tight sentences repairs all of these cleanly.
6. **Line 58 — Vector vs. diagonal matrix confusion:** $\mathbf a$ and $\mathbf b$ are vectors with positive entries, not matrices with positive diagonals.
7. **Line 76 — Scaling vs. marginal standardization:** Clarify that scaling *and marginal weighting together* multiply each $V_{ij}$ by $a_i b_j / \sqrt{r_i c_j}$ to obtain $Z_{ij}$.
8. **Lines 78–79 — Panel D provenance:** *"we generate exactly factorizable rank-three data"* drops *"illustrative"* and masks that Panel D is a single archived example with unknown generating commit and mismatched archive SHA-256 (`figure/fig2/figure2_sources.md`). Use *"In one illustrative, exactly factorizable rank-three example..."*.

---

## 3. Recommended Items, Cleanup & Corrections to Lead's Feedback

- **After line 69 (recommended 1-sentence link meaning):** Both favor one concise sentence stating what $\Omega M X = \Sigma$ determines (*"For a given SVD and total $T$, the shared first coordinate lets the feature vertices $X$ determine the sample vertices $\Omega$ and masses $M$, and vice versa (Methods)"*); Opus notes the user intentionally cut this earlier, so it is the user's call.
- **Line 84 & `text/method/method.md:110–114` cleanup (Opus catch, verified):** The user moved the component-scale paragraph into `text/method/method.md:110–114`, so keeping it out of Results is sensible (add a brief 5-word note at line 84: *"reverses the scaling and sets the component scales to obtain estimates $\widehat W$ and $\widehat H$ (Methods)"*), and clean up the pasted block in `text/method/method.md:110–114` (which still says `"(Methods)"`, `"We next compare..."`, and duplicates lines 108 and 119–125).
- **Opening feasibility (line 3):** Astra recommends adding *"with positive row and column sums"* and *"when feasible"* (flagging the user's prior choice to keep zero-pattern feasibility in `text/method/method.md:5`).
- **Citation syntax & polish:** Working-tree `text/result/figure1.md:5` already uses `<sup>ref:Kleverov</sup>` alongside older syntax, so standardize citation syntax manuscript-wide; fix typos (`redistibution` l12, `indcate` l44, `Infact` l45, `constent` l56), `"Kleverov et al."` (l8), `"consider"` not `"let's consider"` (l17), broken grammar in l6/l14/l34/l72, and capitalize `Uniform` and `Expression` consistently.
- **Corrections to Lead's feedback:** Both reviewers noted Lead missed the SNR 10 scope at l9, the narrow l14 scope, and the Perron–Frobenius vs. Cauchy–Schwarz mismatch with Methods; Opus also caught the $\mathbf w, \mathbf h$ clash with Fig. 2C vertex labels, the moved paragraph at `text/method/method.md:110–114`, and that working-tree `figure1.md:5` already uses `<sup>`; Astra noted parent `c7ce664` had 1,408 `wc -w` tokens (1,356 was the earlier uncommitted polished version) and clarified that Expression preserves relative variance shares in $\widetilde V$ before $Z$ changes them.

---

## 4. Evidence and Limits

- **Visuals opened:** Both reviewers directly opened `figure/fig2/figure2.png` (active review target; editable master `figure/fig2/figure2.svg` and PDF not opened; Figure 1 PNG not opened).
- **Sources checked:** `text/result/figure2.md` at `8e78c53` and `c7ce664`, `artifact/20261221_figure2_user_edit2_feedback.md`, `figure/fig2/caption.md`, `figure/fig2/figure2_sources.md`, archived Panel D `project.R` / `package_commit.txt` (`3a434f8`), `text/result/figure1.md`, `text/method/method.md`, `README.md`, `todo.md`, and `artifact/20261219_figure2_simple_panels_notation_handoff.md`.
- **Unverified / unavailable:** Primary texts of Kleverov et al. and Meyer (2000) were not inspected (`Meyer-2000-textbook` is not in any repo `.bib`); Panel D archive SHA-256 remains unverified; no files were modified and no experiments were run.
