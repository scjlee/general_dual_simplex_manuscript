# Fresh Opus Final Verification Response: `text/result/figure2.md`

- **Request handoff:** `artifact/handoff/20261220-2056_opus_fig2_final_verification.md`
- **Reviewer:** Fresh **Claude Opus 5.5** (`high`, `profile=Advisor - Opus 5.5`, agent `b1bbf582-23bc-4a25-ac3f-38395a3cfc62`; read-only, full output read via `get_agent_activity`, archived)
- **Visuals opened:** `figure/fig2/figure2.png` (active review target; editable master `figure/fig2/figure2.svg` not opened) and `figure/fig1/figure1.png` (Panels B and E).
- **Verdict:** **PASS, no blockers.** All equations, qualifiers, artwork/evidence alignments, 7 user constraints, and the CA policy passed with zero regressions introduced by Astra's wording polish. `text/result/figure2.md` was left exactly as verified.

## Verified Items
- **Mathematics:** Re-derived every displayed equation and inline identity by hand (uniform proportionality and constant leading pair with $\sigma = T/\sqrt{mn}$; strict `"no longer both constant"`; geometric mean and three forms of $Z$; rank $k$ and non-negative $k$-term factorization; $Z\sqrt{\mathbf c} = \sqrt{\mathbf r}$ and transpose; unit-norm positive leading pair $\sigma_1 = 1$; first rows $T^{-1/2}\mathbf 1^T$ normal to the unit-sum plane; $M = D_w D_h$, convex combinations, $\Phi\widetilde V\Psi^T = \Sigma$; conditional determination via $\Omega M = \Sigma X^{-1}$ and $M_{jj} = \sqrt T(\Sigma X^{-1})_{1j}$; exact weighted squared-distance sum identity $\sum_{\ell \ge 2}\sigma_\ell^2 = \sum_i r_i\sum_j((V_{\mathrm{ss}})_{ij} - c_j/T)^2/c_j$ for any $T > 0$; common-total-$T$ Uniform vs. Expression weight inequality; $Z_{ij} = a_i b_j V_{ij}/\sqrt{r_i c_j}$ and exact scalability; QR least-squares component scaling verified against `../general_dual_simplex/R/dso-optimization-post-processing.R:78–85`, v0.49.0, commit `69f2b577787720e0595f7cd17d2318c22e84a67e`).
- **Evidence & artwork:** Every symbol and label in Fig. 2A–E matches `figure/fig2/figure2.png`; Fig. 1E (~98%, 90%, 85% vs. ~38%) and Fig. 1B sweep claims match `figure/fig1/figure1.png` and `text/result/figure1.md:52,55`; Panel D's `"illustrative, exactly factorizable"` matches `project.R` at `3a434f8eba7fca2a5d2e31ce939b04efd6a75ea5` (`NOISE=none`) while appropriately covering the unverified archive SHA-256 (`figure/fig2/figure2_sources.md`).
- **Constraints:** All 7 user points pass (direct notation opening, smooth prose–math transitions, declarative bridge, clear geometric-mean + mutual-mapping motivation for $Z$, zero em dashes, compressed coupling sentence, zero noise/noiseless/perturbation/residual/depth/real-data wording while preserving $V_{\mathrm{obs}}, \widehat W, \widehat H$) and CA remains uncredited (`"we use"`).

## Optional Non-Blocking Wording Nits (Left to User)
1. **Line 63:** `"weighting its squared contribution to Z by r_i"` $\to$ `"so its contribution to the sum of squares of Z is weighted by r_i"`.
2. **Line 104:** `"The resulting scaling multiplies"` $\to$ `"Together with marginal weighting, the resulting scaling multiplies"` (since elsewhere `"scaling"` means $D_a V D_b$ only).
3. **Line 16:** `"unequal row and column sums"` could be read as row sums $\neq$ column sums (already true under Uniform when $m \neq n$); `"non-uniform row and column sums"` avoids that ambiguity.

## Follow-Ups Outside `text/result/figure2.md`
- **Methods (`text/method/method.md`):** Populate empty subsections targeted by the five `(Methods)` pointers (lines 88, 97, 105, 111, 116): coupling derivation, weighted-distance identity, Sinkhorn feasibility and connected-support conditions, least-squares scale fit with pinned package version/commit, plus CA credit (here or in the planned CA figure).
- **Caption (`figure/fig2/caption.md`):** Still uses `"noiseless"` (A, D), `"perturbed V_obs"` (E), and `"corners"` (E) vs. `"vertices"`; user to decide whether Point 7 applies to the caption as well.
- **Limits:** `figure/fig2/figure2.svg`, PDF exports, `/data/` Panel D archive, and Idel primary text were not opened; no pre-polish file snapshot existed so regression checks compared against the Round 2 committee response; no experiments were run.
