# Committee Review Request: Figure 2 Main Messages, User Claims, Lead Critique, and Option A2 4-Panel Alignment

- **Date:** 2026-12-18 (local)
- **Recipients:** Committee — `Advisor - Opus 5.5` (Claude Opus 5.5, high) and `Advisor - Astra 6.3` (Codex GPT-6.3-Astra, high)
- **Role:** Reviewer (read-only committee; at most 2 rounds per `AGENTS.md`: Round 1 independent review, Round 2 single reconciliation if material disagreements arise, preserving minority dissent if unresolved)
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (HEAD `edd2468`)
- **Workspace ID:** `wks_abf130d2b9ce4603`
- **Figure 2 versions (explicit status per house rule 2026-12-18):**
  - Active review target: `figure/fig2/figure2-cone-draft.svg` / `.png` (`3621cae`, 5-panel cone-to-simplex draft)
  - Earlier promoted editable master on disk: `figure/fig2/figure2.svg` / `.png` (`434e4b6`, 4-panel master)
  - Candidate redesign under discussion here: **Option A2** 4-panel blueprint in `artifact/20261218_figure2_redesign_drafts.md` and `artifact/handoff/20261218-0346_committee_figure2_redesign_drafts_response.md` (summarized in `artifact/20261218_figure2_bridge_redesign_handoff.md`)

---

## 1. User's Verbatim Request & Claims

> Read "artifact/20261218_figure2_bridge_redesign_handoff.md" and take over the lead role.
>
> I prefer option A2. What would be the main messages to show in figure 2? For me, they are:
>   1) proportional scaling is not required for linked dual simplex. Or linked dual simplex exist naturally in non-negative data.
>   2) Marginal weighted SVD find the single pair of factorization.
> My wording might not be accurate.
>
> The new 4 panel proposal seems to best present the 2 result.
>
> Please review my claims and provide critical feedback. Then start a committee to review both my claim and your feedback. No experiment.

---

## 2. Lead's Critical Feedback (to Be Audited Alongside the User's Claims)

Lead: Antigravity (Gemini 4 Neon). Below is the Lead's complete critique of the user's claims and Option A2 alignment. Please scrutinize **both** the user's claims **and** every point of the Lead's critique below (push back hard if the Lead overstates, errs mathematically, misses a better biological/geometric framing, or adds unnecessary complexity).

### A. Critique of User Claim 1
*"1) proportional scaling is not required for linked dual simplex. Or linked dual simplex exist naturally in non-negative data."*

1. **Terminology slip — "proportional scaling":** Calling Kleverov et al.'s requirement "proportional scaling" risks inverting the meaning: "proportional scaling" sounds like scaling proportionally to expression or by a scalar constant ($\widetilde{V} = V/T$). What original DualSimplex imposes is **uniform Sinkhorn scaling** (equal row and column totals, $r_i = 1/m, c_j = 1/n$), which is what makes the row- and column-normalized views **proportional** to each other ($V_{\text{ss}} = \frac{m}{n} V_{\text{fs}}$). Recommend saying *"uniform scaling (which forces proportionality between row- and column-normalized views)"*.
2. **Missing model assumptions in "exist naturally in non-negative data":** Arbitrary nonnegative data matrices (including noisy observed data $V = V^* + \varepsilon$, or rank-$k$ matrices with nonnegative rank $> k$) do **not** have an exact $k$-corner linked dual simplex. The exact structure requires a **noiseless nonnegative rank-$k$ factorization** $V^* = WH$ ($W, H \ge 0$, inner dimension $k$, exact ordinary rank $\operatorname{rank}(V^*) = k$, positive row and column totals). Real/noisy data approximate this geometry.
3. **Priority/novelty distinction vs. Kleverov et al. (2026):** As previously verified from primary text (`artifact/20261215_dual_simplex_duality_and_figure2.md:19-22`), Kleverov et al. already note that the input data inherently encode two simplices (row-normalized features and column-normalized samples), then invoke uniform Sinkhorn scaling in their Dual Simplex Theorem so one ordinary SVD and one algebraic link apply. Saying only *"exists naturally"* blurs the background premise with our contribution.
4. **Understatement of the actual mathematical freedom (crucial for Fig. 1 → Fig. 2 → Fig. 3/4):** Saying *"uniform scaling is not required; it exists naturally"* sounds like *"just drop Sinkhorn and use raw $V^*/T$"* (Expression scaling). That would contradict Figure 1 (where Uniform scaling excels under multiplicative noise) and leave arbitrary $(D_a, D_b)$ / Sinkhorn $(\mathbf{r}, \mathbf{c})$ in Panel D unmotivated. The stronger, true, and narratively needed statement is: **linked dual-simplex geometry does not require uniform totals—it exists directly in unscaled $V^*/T$ AND is preserved under *any* positive row and column scaling $\widetilde{V} = D_a V^* D_b$ (equivalently, any feasible positive target totals $(\mathbf{r}, \mathbf{c})$), with scaling-specific $(\widetilde{W}, M, \widetilde{H}, \Omega, X, \Sigma_k)$ still obeying $\Omega M X = \Sigma_k$.**

### B. Critique of User Claim 2
*"2) Marginal weighted SVD find the single pair of factorization."*

The Lead flags this claim as containing **major mathematical inaccuracies** and **three distinct possible interpretations** that must be separated:

1. **Fatal inaccuracy if read literally — SVD does NOT find the nonnegative factorization $(W, H)$ (or vertices $\Omega, X$):**
   - Marginal-weighted SVD of $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2} = S^T \Sigma R$ finds **only** the paired low-dimensional coordinate bases / $(k-1)$-D affine simplex planes ($\Phi = S_{1..k,\ast}D_r^{-1/2}$, $\Psi = R_{1..k,\ast}D_c^{-1/2}$, placing normalized data clouds $V_{\text{ss}}\Psi^T$ and $\Phi V_{\text{fs}}$ at constant first coordinate `1` on axes $2..k$) plus the diagonal coupling constraint $\Omega M X = \Sigma_k$.
   - It does **not** find the unknown vertices $(\Omega, X)$ or nonnegative factors $(W, H)$. Keeping plane estimation (SVD) strictly separate from vertex fitting (optimization of $\Omega, X$) is foundational to the manuscript (it directly mirrors Fig. 1C oracle projection error vs. Fig. 1B end-to-end deconvolution error, and Panel B's solid data plane vs. open dashed corners).
2. **Disentangling "the single pair of factorization" (three distinct meanings):**
   - **Meaning (i) — "One single SVD (instead of two) yields paired simplex-plane coordinates and a diagonal vertex link":** *True with a critical precision guardrail (M1 from prior committee):* Do not claim ordinary SVD of $\widetilde{V}$ fails to span the two rank-$k$ linear subspaces or lacks a diagonal link. Rather, for a fixed $\widetilde{V}$ with unequal totals, marginal-weighted SVD of $Z$ is the **single** decomposition that delivers **both** (a) constant first coordinate `1` ($\Phi_{1,\ast} = \Psi_{1,\ast} = \mathbf{1}^T$, via chosen leading singular pair $\sqrt{\mathbf{r}}, \sqrt{\mathbf{c}}$ with $\sigma_1 = 1$, placing both simplex planes on axes $2..k$) **and** (b) a diagonal vertex link ($\Omega M X = \Sigma_k$) simultaneously—reducing to Kleverov et al.'s ordinary SVD ($Z = \sqrt{mn}\,\widetilde{V}$) when totals are uniform.
     - *Lead mathematical note for committee to verify:* For a fixed unit-sum $\widetilde{V}$ with positive marginals $(\mathbf{r}, \mathbf{c})$, among all positive diagonal weightings $Z_{\text{alt}} = D_1 \widetilde{V} D_2$ entering an SVD, requiring $(\mathbf{s}_1, \sigma_1, \mathbf{r}_1)$ to be a singular triplet with $\mathbf{s}_1^T D_1 = \mathbf{1}^T$ and $\mathbf{r}_1^T D_2 = \mathbf{1}^T$ uniquely forces $D_1 = D_r^{-1/2}$, $D_2 = D_c^{-1/2}$, $\sigma_1 = 1$, and $Z_{\text{alt}} = Z$ (though non-diagonal transforms or changing $\widetilde{V}$ are not ruled out).
   - **Meaning (ii) — "SVD finds the unique (single) nonnegative factorization $(W, H)$":** *False on two levels.* First, SVD does not find $(\Omega, X)$ at all. Second, $\Omega M X = \Sigma_k$ alone leaves $k(k-1)$ continuous degrees of freedom (any invertible $X$ with $X_{\ast,1}=\mathbf{1}$ containing the origin in its interior, i.e. $(X^{-1})_{1,t} > 0$, yields a paired $M_{tt} = (X^{-1})_{1,t}$ and $\Omega = \Sigma_k X^{-1} M^{-1}$ with $\Omega_{1,\ast}=\mathbf{1}^T$); and even adding full nonnegativity ($\widetilde{W} = D_r\Phi^T\Omega \ge 0$, $\widetilde{H} = X\Psi D_c \ge 0$, equivalently enclosing all feature points in the $X$-simplex and all sample points in the $\Omega$-simplex) does **not** guarantee a unique factorization $(W, H)$ without NMF identifiability conditions (e.g., pure features/samples or sufficiently scattered conditions).
   - **Meaning (iii) — "One-to-one vertex pairing (fixing $X$ fixes $M$ and $\Omega$) / same underlying $(W, H)$ across scalings":** *True when stated precisely.* Within fixed SVD coordinates and vertex ordering, choosing one valid vertex matrix $X$ uniquely fixes $M$ ($M_{tt} = (X^{-1})_{1,t}$) and $\Omega = \Sigma_k X^{-1} M^{-1}$; and across different positive scalings $(D_a, D_b)$, although $(\widetilde{W}, M, \widetilde{H}, \Omega, X, \Sigma_k)$ all change, undoing $(D_a, D_b)$ maps back to the same underlying $(W, H)$ up to standard NMF identifiability.

### C. Missing Bridge / Message 3 Check
The Lead argues that stopping Figure 2 at Messages 1 and 2 alone leaves a narrative gap with Figures 1 and 3/4 (and leaves Panels C–D under-motivated):
- **Implied Message 3 (operational consequence linking Fig. 2 to Fig. 1E–F and Figs. 3–4):** Because the noiseless dual-simplex link holds for *every* positive scaling, scaling $(D_a, D_b)$ (or feasible $(\mathbf{r}, \mathbf{c})$) becomes a **free design parameter** in the generalized DualSimplex workflow (Panel D) that changes effective observation weights in the SVD ($Z_{ij} = a_i b_j V_{ij}/\sqrt{r_i c_j}$; Panel C), enabling noise-adapted scaling in later figures.
- *Question for committee:* Should Figure 2's main messages be framed as **2 core messages** (folding scaling freedom / SVD weighting into Message 1 or keeping it as a brief forward handoff) or **3 co-equal messages**?

### D. Critique of User Claim 3 — Does the Option A2 4-Panel Proposal Best Present These Results?
The Lead's assessment: **Largely YES, with 4 concrete alignment checks/trade-offs to address:**
1. **Option A2 Panel A trade-off (no 3D cones):** Option A2 excels at visual continuity with Fig. 1A and cleanly shows Uniform (flat bars, $V_{\text{ss}} = \frac{m}{n}V_{\text{fs}}$) vs. Unequal totals (unequal bars, $D_r V_{\text{ss}} = \widetilde{V} = V_{\text{fs}} D_c$). However, dropping 3D cones means Panel A states simplex membership algebraically ($V_{\text{ss}} = B_{\text{ss}}\widetilde{H}$, $V_{\text{fs}} = \widetilde{W}B_{\text{fs}}$) and relies on Panel B's highlighted interior point (3 **scaled** component shares) to build geometric intuition (with cones deferred to Supplement/Methods).
2. **Panel A's right branch should show BOTH "natural/raw" and "arbitrary positive scaling":** To honor the user's "exists naturally without Sinkhorn" intuition *and* general scaling freedom, Panel A's Unequal-totals branch should clearly encompass raw grand-total scaling ($D_a=I, D_b=I/T$) as well as arbitrary positive $(D_a, D_b)$ (or feasible $(\mathbf{r}, \mathbf{c})$).
3. **Panel B density & anti-misconception strength:** Panel B strongly reinforces corrected Message 2 by visually separating solid known data plane (from SVD of $Z$) from open dashed unknown corners $(\Omega, X)$ coupled by $\Omega M X = \Sigma_k$. Risk to watch: Option A2 adds a highlighted interior point + 3 scaled shares on top of already dense Panel B annotations (careful layout needed, and keep shares explicitly labeled as *scaled* component shares, not raw $H_{\cdot j}$).
4. **Panel C (Uniform vs. Expression only) trade-off for "any positive scaling":** Moving Random marginals to Supplement makes Panel C cleaner and bridges Fig. 1 (Uniform) to natural/unscaled CA (Expression), while showing split-free SVD weights $Z_{ij} = a_i b_j V_{ij}/\sqrt{r_i c_j}$. Trade-off: visually demonstrating that the link holds for an *arbitrary* positive scaling (not only Uniform and Expression) then rests on Panels A–B's algebra, Panel D's dual entry routes, and the Supplement's Random example. (And Panel D is essential to show how SVD plane estimation feeds into corner fitting, factor recovery, and undoing scaling—mirroring Fig. 1A.)

---

## 3. Questions for the Committee

Please inspect `README.md` (lines 90–115), `artifact/20261218_figure2_bridge_redesign_handoff.md`, `artifact/20261218_figure2_redesign_drafts.md`, `artifact/handoff/20261218-0346_committee_figure2_redesign_drafts_response.md`, and (if helpful) `figure/fig1/figure1.png`, `figure/fig2/figure2-cone-draft.png`, `figure/fig2/figure2.png`, `text/result/figure1.md`. Then provide:

1. **Verdict on the User's Claims 1 and 2:** Which parts are sound, which parts are inaccurate or risky, and what are the clearest, publication-grade (e.g., *Nature Methods* / *Genome Biology*) wordings of Figure 2's main messages?
2. **Critical Audit of the Lead's Feedback:** Where is the Lead right, where did the Lead err or overreach mathematically (specifically check the Lead's uniqueness proof for positive diagonal $D_1 \widetilde{V} D_2$, the $k(k-1)$-DOF / $\widetilde{W} = D_r\Phi^T\Omega$ / $\widetilde{H} = X\Psi D_c$ / origin-in-interior derivation, and the critique of "natural" vs. "arbitrary positive scaling"), and where did the Lead miss a cleaner framing?
3. **2 Messages vs. 3 Messages:** Should Figure 2's headline messages be structured as **2 core messages** (and if so, how should Panels C and D map onto them?) or **3 messages** (explicitly naming scaling-as-weighting-freedom / workflow)?
4. **Audit of Option A2 4-Panel Alignment:** Does the converged Option A2 4-panel blueprint best present those messages, or are there concrete panel-level adjustments needed (including whether Random marginals in Panel C is missed when demonstrating "any positive scaling", and whether Option A2's lack of cones creates any gap for Message 1)?

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
