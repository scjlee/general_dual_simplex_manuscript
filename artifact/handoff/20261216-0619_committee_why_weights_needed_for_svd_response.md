# Committee Consensus Response: Why Are Weights Still Needed for a Clear SVD in CA?

- **Brief:** `artifact/handoff/20261216-0619_committee_why_weights_needed_for_svd.md`
- **Members (read-only, no experiments/code/edits, converged unanimously in Round 1, both archived):**
  - Claude Opus 5.5 (`high`, profile `Advisor - Claude`, agent `5e3c8bf4-feda-47cb-80e1-96817480f7a9`)
  - Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with `codex/gpt-6.3-astra`, agent `a2313923-7233-4ac7-9124-eafe43857eef`)

---

## 1. Unanimous Core Diagnosis ("The Arrow Was Already Weighted; the Dots Weren't")

Both reviewers independently pinpointed the exact same conceptual disconnect behind the user's sticking point on `fig3_stretched.png`:

- `fig3` draws **equal-sized dots** while labeling the arrow `√c = Σ r_i u_i` as **"center of mass"**.
- Visually, it looks like `√c` is already the center of those equal dots, so the job appears finished.
- In reality, **the weights `r_i` are already hidden inside `√c`, but missing from the dots — and ordinary SVD never sees the arrow `√c`; it sees only the dots (counting each row once).**
- Therefore, without weights, stretching aligns the plane normal with the **weighted** center (`Σ r_i u_i = √c`), while unweighted SVD tries to balance around the **unweighted** center (`(1/m) Σ u_i`) — the two steps disagree about where the center is!
- **One-line anchor (unanimous):**
  - *"The arrow was already weighted; the dots weren't."* (Opus)
  - *"Stretching puts the weighted center directly above the origin. Weighting lets SVD see that same center."* (Astra)

---

## 2. Three Reinforcing Ways to See It

### A. Visual picture ("Flat ceiling at height 1 + stick pinned at `(0, 0)`")
Tilt your head so `fig3`'s stretched plane is a horizontal ceiling at height `y = 1` above `(0, 0)`, with `√c` pointing straight UP `(0, 1)`. Take the 2-row toy (`Task A = [90, 10]` = 100 responses, `Task B = [1, 9]` = 10 responses):

| Item | Sideways position `x` | Weight |
|:--|--:|--:|
| Task A | `−0.19` | `100` responses |
| Task B | `+1.92` | `10` responses |
| **Center counting responses (`√c`)** | **`0`** (straight above origin) | `110` |
| **Center counting dots (`ū`)** | **`+0.87`** (`41°` right of `√c`) | — |

- Ordinary SVD pins a stick at `(0, 0)` and rotates it to pass as close as possible to the dots (1 vote per row). Because the two equal dots sit lopsided to the right (`−0.19` and `+1.92`), **Axis 1 tilts `58°` right** toward Task B, and Axis 2 (orthogonal to Axis 1) cuts diagonally across the ceiling instead of lying parallel to it.
- Restoring weights (`100` beads at `−0.19`, `10` beads at `+1.92`) cancels the sideways pull (`r_A x_A + r_B x_B = 0` identically), locking Axis 1 straight UP onto `√c` (`σ_1 = 1 ≥ σ_2`, proved by Jensen / Cauchy–Schwarz on nonnegative entries; unique up to sign when the bipartite support is connected) and making all remaining SVD axes **parallel to the ceiling**.

### B. 2-line algebraic proof (round-trip test — no covariance expansion)
A singular vector `√c` must survive a round trip through the matrix and its transpose:

- **Without weights (`U = V_ss D_c^{-1/2}`):**
  - Forward trip (`fig3`): `U √c = 1` (every dot has height 1).
  - Return trip: `U^T 1 = Σ u_i` = **unweighted sum of dots ≠ `√c`** → fails! (Equivalently, `(U^T U) √c = Σ u_i (u_i · √c) = Σ u_i`.)
- **With weights (`Z = D_r^{1/2} U`):**
  - Forward trip: `Z √c = √r`.
  - Return trip: `Z^T √r = U^T r = Σ r_i u_i = √c` → succeeds!
- **One-liner (Astra):** *"The picture (`fig3`) establishes one half of the SVD (`U √c = 1`). The weights establish the other half (`U^T r = √c`)."*

### C. Two-sided duality ("Your row weight IS the other triangle's stretch" — Opus)
Rewrite the unweighted matrix `U = V_ss D_c^{-1/2}` from the **column (sample)** side:

`V_ss D_c^{-1/2} = (D_r^{-1} V_fs) D_c^{1/2}`

Without `D_r^{1/2}`, the column view is stretched by **`1/r` instead of `1/√r`** — the exact "overshot" case (center = `1`, normal = `r`, misaligned)! Multiplying by `√r_i` turns `1/r` into `1/√r`, fixing the column triangle's `90°` alignment at the exact same moment it restores the row weights.

- **One-liner (Opus):** *"The row weight in one picture is part of the square-root stretch in the other. Skip it, and the other triangle is misaligned."*

---

## 3. Corrections & Guardrails Raised by the Committee

- **Noiseless subspace vs. clean axes:** Without noise, unweighted SVD of `U` still spans the right `k`-D linear subspace; what breaks is separating `√c` cleanly into Component 1 so dropping Component 1 leaves a flat map.
- **Unweighted centered PCA:** Subtracting the unweighted mean *does* keep axes parallel to the ceiling, but drops `√c` as the origin, gives equal weight to every row, and breaks the coupled one-SVD link to the sample triangle.
- **Why tilt can be small on `housetasks`:** Not because row totals are uniform (they span `50`–`162`, `3.24×`), and a `1,000×` RNA-seq range alone does not automatically guarantee large tilt; tilt depends on `√c − ū = Σ (r_i − 1/m) u_i` (correlation between mass and position).
- **Nonnegativity bound:** Jensen/Cauchy–Schwarz gives `‖Z v‖² ≤ 1` (`σ_2 ≤ 1`); strict `σ_2 < 1` (uniqueness of `√c` up to sign) holds iff the bipartite support graph is connected.
- **Parallel vs. inside ceiling:** Singular vectors pass through the origin, so say Components `2..k` are *parallel to* the ceiling (translated to `√c` when plotted).

---

## 4. Slide & Spoken Recommendations

- **Slide tweaks (optional):** On `fig3`, clarify `"center of mass"` verbally (or in subtitle) as counting *each response once*; on `fig4`, title *"Give SVD the same weights that defined `√c`"*.
- **20-second spoken version:**
  > *"Stretching lined up the plane normal with the center of mass `√c`. But that center counts every **response**, so big tasks pull harder. Ordinary SVD doesn't know that — it sees one dot per task and balances around a different center, tilting Axis 1 off the normal. Weighting tells SVD to count responses too, and from the other side of the table, that exact `√r_i` factor is what gives the column triangle its `1/√r_i` stretch. Then one SVD puts the normal in Component 1 and lays both triangles flat."*
- **Open design note (Opus):** If the talk ever switched to centered SVD of `Z − √r √c^T`, the Axis-1 tilt disappears and Section 2C (two-sided alignment + count weighting) becomes the primary reason for `r_i`.
