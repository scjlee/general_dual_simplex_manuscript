# Figure 2 Option A2 — Committee-Revised 4-Panel Layout Blueprint (2026-12-18)

- **Status:** Conceptual layout blueprint revised after fresh committee audit (`Claude Opus 5.5` + `Codex GPT-6.3-Astra`, `artifact/handoff/20261218-2151_committee_fig2_a2_layout_and_fig1_bridge_edits_response.md`) and user decision to **drop the `sum V~ = 1` requirement** (general positive grand total `T = sum_{ij} V~_{ij} = 1^T r = 1^T c > 0`).
  - Backed-up prior Figure 2 files: `figure/fig2/backup_20261218/` (includes earlier active cone draft `figure2-cone-draft.svg` and promoted master `figure2.svg`).
  - Current visual review prototype (Panels A–B only): `figure/fig2/figure2_AB_draft.{svg,pdf,png}`.
- **Target size:** `180 mm` wide, height within standard publisher full-page limits (~180–215 mm for full 4-panel figure; Panels A–B preview rendered cleanly at `180 mm` wide with 5–8 pt Liberation Sans/Arial text and 0.4–0.6 pt strokes).
- **Mathematical note on dropping `sum V~ = 1`:**
  - Dropping `sum V~ = 1` removes the grand-total normalization constraint from `V~ = D_a V* D_b` (so Observed/Expression scaling is literally `V~ = V*` with `D_a = I, D_b = I`, and direct scaling requires only `a, b > 0` without `a^T V b = 1`).
  - `V_ss = D_r^-1 V~ = B_ss H~`, `V_fs = V~ D_c^-1 = W~ B_fs`, `D_r V_ss = V~ = V_fs D_c`, `Z = D_r^-1/2 V~ D_c^-1/2`, `Z_ij = sqrt((V_ss)_ij (V_fs)_ij)`, `sigma_1 = 1`, `Phi = S_{1..k,*} D_r^-1/2`, `Psi = R_{1..k,*} D_c^-1/2`, and `Omega M X = Phi V~ Psi^T = Sigma_k` are **unchanged**.
  - Because `||sqrt(r)||_2 = ||sqrt(c)||_2 = sqrt(T)` where `T = sum_{ij} V~_{ij} = sum_t M_{tt}`, the unit leading singular pair is `S_{1,*} = (sqrt(r))^T / sqrt(T)`, `R_{1,*} = (sqrt(c))^T / sqrt(T)`, giving constant first coordinate `1/sqrt(T)` (`Phi_{1,*} = Psi_{1,*} = (1/sqrt(T)) 1^T`, `X_{*,1} = (1/sqrt(T)) 1`, `Omega_{1,*} = (1/sqrt(T)) 1^T`; simplifies to `1` if `T = 1`). Conditional recovery holds identically with `M_{tt} = sqrt(T) (X^-1)_{1,t}` (and `M_{tt} = sqrt(T) (Omega^-1)_{t,1}`). Under Uniform totals (`r_i = T/m`, `c_j = T/n`), `V_ss = (m/n) V_fs` and `Z = (sqrt(mn)/T) V~`.
- **Core messages (Figure-3-agnostic):**
  1. Positive row and column scaling preserves the linked two-simplex structure of a noiseless nonnegative rank-`k` mixture (`V* = W H`, positive totals); uniform totals are a special case, not a requirement.
  2. One marginal-weighted SVD (the SVD underlying correspondence analysis of `V~`, retaining the trivial first component `sigma_1 = 1`) provides paired coordinates for both simplex planes (at constant first coordinate `1/sqrt(T)`) and a diagonal link (`Omega M X = Phi V~ Psi^T = Sigma_k`) where, in these coordinates, either valid set of vertices determines the other; fitting the unknown vertices—and hence `W` and `H`—remains a separate step.
  - *Closing handoff (neutral across all Figure 3 candidates):* Positive scaling preserves the noiseless two-simplex structure while changing how individual entries contribute to the SVD (`Z_ij = a_i b_j V*_ij / sqrt(r_i c_j)`).

---

## ASCII Wireframe (4 Panels; 2 True Physical Rows in Panel A)

```text
+------------------------------------------------------------------------------+
| A  Positive scaling preserves the two-simplex structure (noiseless rank-k)   |
|                                                                              |
|  ROW 1 — General scaling with two contrasting examples (illustrative bars):  |
|  +----------------------+   +--------------------+   +---------------------+ |
|  | Uniform totals       |   | Any positive scale |   | Observed / Expr.    | |
|  | (Fig. 1; Sinkhorn)   |<--| V* = W H           |-->| totals (V~ = V*)    | |
|  | [mini V~ + flat bars]|   | V~ = D_a V* D_b    |   | [mini V~ + unequal  | |
|  | r_i=T/m, c_j=T/n     |   |    = W~ M H~       |   |  illustrative bars] | |
|  | V_ss = (m/n) V_fs    |   | a,b > 0; T=sum V~  |   | r = V*1, c = V*^T 1 | |
|  | (proportional)       |   | W~^T 1=1, H~ 1=1   |   | generally not       | |
|  +----------------------+   | diag M (totals)    |   | proportional        | |
|                             +--------------------+   +---------------------+ |
|                                                                              |
|  ROW 2 — Complementary normalized simplices (aligned above Panel B lanes):   |
|  PALE ORANGE LANE             CENTER IDENTITY          PALE BLUE LANE        |
|  Row-norm features:           D_r V_ss = V~ =          Col-norm samples:     |
|  V_ss = D_r^-1 V~ = B_ss H~        V_fs D_c            V_fs = V~ D_c^-1      |
|  (rows sum 1)                 (every positive                 = W~ B_fs      |
|  [teal/yellow row i] =             scaling)            (cols sum 1)          |
|    a_i1 [blue h~1]                                     [teal/yellow col j] = |
|  + a_i2 [blue h~2]                                       b_1j [orange w~1]   |
|  + a_i3 [blue h~3]                                     + b_2j [orange w~2]   |
|  (a_il = (B_ss)_il >= 0, sum 1;                        + b_3j [orange w~3]   |
|   illustrative scaled shares)                          (b_lj = (B_fs)_lj>=0, |
|                                                         sum 1; scaled shares,|
|                                                         not raw H_{.,j})     |
+------------------------------------------------------------------------------+
| B  One marginal-weighted SVD gives paired planes & links unknown corners     |
|                                                                              |
|                             +-------------------------+                      |
|      V_ss Psi^T             | Z_ij=sqrt((V_ss)(V_fs)) |            Phi V_fs  |
|      (axes 2..k)   <--Psi---| Z = D_r^-1/2 V~ D_c^-1/2|---Phi--> (axes 2..k) |
|          |                  |   = S^T Sigma R         |               |      |
|          v                  | (CA SVD of V~; keep s1) |               v      |
|  +--------------------+     | S_{1,*}=sqrt(r)^T/sqrtT |     +--------------+ |
|  | Feature plane      |     | R_{1,*}=sqrt(c)^T/sqrtT |     | Sample plane | |
|  | (pale orange)      |     | => sigma_1 = 1 (chosen) |     | (pale blue)  | |
|  | * solid data dots  |     | Phi = S_{1..k,*}D_r^-1/2|     | * solid dots | |
|  | o open dashed      |     | Psi = R_{1..k,*}D_c^-1/2|     | o open dashed| |
|  |   neutral corners  |     | Phi_{1,*}=Psi_{1,*}     |     |   corners    | |
|  |   X = H~ Psi^T     |     |   = (1/sqrt(T)) 1^T     |     | Omega=Phi W~ | |
|  |   (rows x_1..x_3)  |     +-------------------------+     | (cols w1..3) | |
|  |         |          |     +-------------------------+     |       |      | |
|  +---------|----------+     | Omega M X = Phi V~ Psi^T|     +-------|------+ |
|            +----couples-----|         = Sigma_k       |----couples--+        |
|             (undirected)    | X_{*,1}, Omega_{1,*} =  |    (undirected)      |
|                             |   const 1/sqrt(T)       |                      |
|                             | In these coordinates,   |                      |
|                             | either valid vertex set |                      |
|                             | determines the other    |                      |
|                             +-------------------------+                      |
|  Key: V_ss = row-normalized features (sample space);                         |
|       V_fs = col-normalized samples (feature space); T = sum_{ij} V~_{ij}.   |
+------------------------------------------------------------------------------+
| C  Different scalings, same form of noiseless link (examples)                |
|                                                                              |
|  SVD entry multiplier: Z_ij = a_i b_j V*_ij / sqrt(r_i c_j)                  |
|                                                                              |
|  [ Uniform (Fig. 1; Sinkhorn) ]     [ Observed / Expression (V~ = V*; CA) ]  |
|   Z = (sqrt(mn)/T) V~;               Z_ij = V*_ij / sqrt(u_i v_j)            |
|   a_i = T / (m (V* b)_i)             (u = V* 1, v = (V*)^T 1)                |
|   [Feature plane] [Sample plane]     [Feature plane] [Sample plane]          |
|                                                                              |
|  (solid diamonds = known simulated pure corners; coordinates computed        |
|   independently, plotted on shared square limits per simplex type, aligned)  |
|  [--- Two examples; link holds for every positive scaling (Random: Supp.) --]|
+------------------------------------------------------------------------------+
| D  Generalized DualSimplex workflow (mirrors Fig. 1A)                        |
|                                                                              |
|  [Observed V] + [rank k] + [Scaling choice: direct positive (a,b)            |
|   OR feasible positive target totals (r,c), sum(r)=sum(c), via Sinkhorn*]    |
|                                                                              |
|  -> [Remove empty rows/cols] -> [Scale V -> V~]                              |
|  -> [Form Z & SVD: estimate planes] -> [Fit linked corners & masses (Om,M,X)]|
|  -> [Recover scaled factors (W~, H~)] -> [Undo scaling & normalize]          |
|  -> [Estimated W^ x H^]                                                      |
|  *Note: clarify theoretical generality vs current ScaleDSO interface in text.|
+------------------------------------------------------------------------------+
```

---

## Revised Design Rules (All Committee Fixes + No `sum V~ = 1` Applied)

1. **Panel A is strictly 2 physical rows** (Row 1: Uniform miniature | parent `V* = W H -> V~ = D_a V* D_b = W~ M H~` | Observed/Expression `V~ = V*` miniature; Row 2: normalized feature & sample lanes joined by `D_r V_ss = V~ = V_fs D_c`). `Z` starts cleanly at the top of Panel B.
2. **No `sum V~ = 1` requirement:** `V~` has arbitrary positive grand total `T = sum_{ij} V~_{ij} = 1^T r = 1^T c = sum_t M_{tt}`. Observed/Expression is simply `V~ = V*` (`D_a = I, D_b = I`), and direct scaling requires only positive vectors `a, b > 0`. In Panel B, constant first coordinate is `1/sqrt(T)` (simplifying to `1` if `T = 1`), while `Z`, `sigma_1 = 1`, `Phi`, `Psi`, and `Omega M X = Phi V~ Psi^T = Sigma_k` are unchanged.
3. **No symbol collisions or ambiguous notation:**
   - Panel A uses `\alpha_{i\ell} = (B_ss)_{i\ell}` and `\beta_{\ell j} = (B_fs)_{\ell j}`, avoiding any clash with column scaling vector `b` (`D_b`).
   - Write *"generally not proportional"* under unequal totals and mark strongly unequal Expression column bars **illustrative** (simulated sample totals vary only `1.03`-fold vs. `54,320`-fold for features).
4. **Color consistency with Fig. 1A (no opposite-color corner flipping) & no cross-panel ring:**
   - Panel A mixture schematics use Fig. 1A's palette: teal/yellow data row/column strips combining blue `h~_1..h~_3` strips (on pale orange feature lane) and orange `w~_1..w~_3` strips (on pale blue sample lane), labeled **illustrative scaled component shares** (distinct from raw sample proportions `H_{.,j}`).
   - Drop the cross-panel ringed dot in Panel B; use **neutral open dashed corners** with explicit definitions `X = H~ Psi^T` and `Omega = Phi W~`.
5. **Panel B math, arrows, and conditions complete:**
   - State `Z_ij = sqrt((V_ss)_ij (V_fs)_ij)`, `Z = D_r^-1/2 V~ D_c^-1/2 = S^T Sigma R` (*"marginal-weighted SVD; CA SVD of V~, first component retained"*), explicit unit leading pair `S_{1,*} = (sqrt(r))^T / sqrt(T)`, `R_{1,*} = (sqrt(c))^T / sqrt(T)` (`sigma_1 = 1`; unique up to sign for connected support), full row notation `S_{1..k,*}` and `R_{1..k,*}`, and `Omega M X = Phi V~ Psi^T = Sigma_k`.
   - Restore directed `Psi` and `Phi` arrows from the SVD box to both planes, and draw **undirected** (arrowhead-free) coupling connectors to `X` and `Omega`.
   - Preserve constant first coordinate (`X_{*,1}, Omega_{1,*} = 1/sqrt(T)`) inside the link box so dropping the tiny grey matrix insets loses no mathematics, and keep the exact qualification: *"In these coordinates, either valid set of vertices determines the other."*
6. **Panel C is clean, exact, and Figure-3-agnostic:**
   - Use `V*` consistently across Panels A–C; define `u = V* 1, v = (V*)^T 1`; write `Z = (sqrt(mn)/T) V~` and `a_i = T / (m (V* b)_i)` for Uniform; call the 4 plots **noiseless examples** showing the **same form of link** (reporting numerical link checks and pure observations in the caption).
   - Compute coordinates independently per scaling, **but plot on shared square axis limits within each simplex type** with aligned signs; draw known simulated pure corners as **solid diamonds/squares**.
7. **Panel D stays compact and distinguishes theory from current package interface:**
   - Includes `rank k` and `Remove empty rows/cols` as explicit inputs/steps; requires only `a, b > 0` (no `a^T V b = 1`) or feasible positive `(r, c)` with `sum(r) = sum(c)`; notes in Methods/caption the distinction between theoretical arbitrary positive `(a, b)` vs. the current `ScaleDSO` interface (which normalizes `V~` to unit sum and supports named methods + prescribed marginals).
