# Committee Consensus Response: User's 4-Slide CA Geometry Schematic (`261215_housetask_geometry.pdf`)

- **Brief:** `artifact/handoff/20261216-0024_committee_housetask_schematic_review.md`
- **Draft inspected:** `/home/paseo/.paseo/uploads/upload_10a3c5d1-6d65-4c5b-bc88-754284be23d6/261215_housetask_geometry.pdf` (rendered to `out/slides_261216/housetask_geometry_draft/page-{1..4}.png`)
- **Members (read-only, no experiments/code/edits, converged in 2 rounds, both archived):**
  - Claude Opus 5.5 (`high`, profile `Advisor - Claude`, agent `5193ea86-d83a-48a0-9445-dc200e231e66`)
  - Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with user override `codex/gpt-6.3-astra`, agent `6415fbab-6347-4304-bc23-1895cff3031e`)

---

## 1. Unanimous Verdict

**Keep the 4-frame progressive sequence and the fixed oblique 3/4 viewpoint.** The step-by-step animation (`Ṽ` cone → `V_ss` flat triangle → stretched aligned triangle → weighted dots for `Z`) is pedagogically strong and stays uncluttered for a mixed biologist + bioinformatician audience.

Both reviewers converged in Round 2 on a single hand-editable revision pass (no script or exact re-plotting required unless the user asks later), correcting geometric consistency, dot/depth/count defects, and the distinction between plotted dot positions and the SVD input matrix `Z`.

---

## 2. Independent Committee Catches & Corrections to the Lead

Both committee members independently caught major points the Lead missed, and corrected five overstatements in the Lead's initial brief:

### Missed by the Lead (verified and adopted)
1. **Page 1 has 14 dots (Pages 2–4 have 13):** Delete one dot on Page 1.
2. **Non-radial motion from Page 1 → Page 2:** Dividing row `i` by `r_i` must move each task strictly along a ray from `(0, 0, 0)`. Several Page 1 dots currently sit off the rays of all Page 2 dots. Fix: set Page 2 dot positions first, then pull each dot straight toward `(0, 0, 0)` along its ray for Page 1.
3. **Barycentric invariant from Page 2 → Page 3 (Astra):** Linear stretching moves the vertices and points together, so every task — and the weighted center (`c → √c`) — keeps the **exact same barycentric coordinates** inside the stretched triangle as on the unit triangle.
4. **Crucial mathematical guardrail on the perpendicular foot (Astra + Opus):** The Page 2 perpendicular foot (`1/3`, triangle centroid) does **not** map to `√c` under the stretch (`D_c^{-1/2}` sends `1/3` to the centroid of the stretched triangle). Instead, the perpendicular foot is *recomputed* for the tilted plane and now lands on `√c`! Spoken cue: *"The weighted center keeps its place inside the triangle; stretching tilts the triangle so the foot of the normal moves onto it."*
5. **Page 2 normal arrow misses the triangle's projected centroid:** Under parallel projection, the `(1, 1, 1)` normal foot must land at the projected centroid of the unit triangle (currently drawn ~37 px high on the 2200-px PNG).
6. **Stretch lengths on Pages 3–4 are ~15% short overall (Opus):** Drawn stretch ratios are nearly proportional to real 3-col `housetasks` (`1.58, 1.71, 1.98`), just ~15% shorter overall (`~1.36, 1.44, 1.67`). Shrinking the Page 1–2 unit triangle to ~85% fixes the overall scale while keeping the Page 3 canvas size unchanged.
7. **Inconsistent dot depth layering (Opus):** On Page 1, `Repairs` is drawn in front of the pink triangle while other dots sit behind it; on Page 2, `Holidays` sits behind the pink fill while the rest sit on top. Fix: all Page 1 dots behind a faint reference triangle; all Pages 2–4 dots cleanly on top.
8. **Missing 3-performer / `Alternating` disclaimer (Astra):** Explicitly state in the footnote that `Alternating` is omitted and shares are recomputed from the remaining 1,490 responses so viewers do not confuse these marginals with the 4-column table on Slide 13.
9. **Heavy black dashed axes compete with the data (Astra):** Lighten axes to thin gray dashed lines (and thin the purple axis segments slightly).
10. **Weighting is already active on Pages 2–3 (Astra + Opus):** Call `c` **"weighted center"** (not "center of mass" before any mass is shown), so viewers do not misread it as the unweighted average of equal-sized dots or think Page 4 is what first creates the alignment.

### Corrections to the Lead's brief
- **Page 2 `c` direction:** A 2D ray matches many 3D points, so the drawn green arrow does not *prove* a `Husband`-largest contradiction — the real defect is the missing endpoint on the triangle (though the visual ambiguity is genuinely misleading).
- **Page 2 `Repairs` leader:** Already points toward the upper-right dot nearest `Husband`, not the second dot down (it is just placed slightly too far from the corner).
- **Page 4 dot diameter range:** Real 3-col `housetasks` mass ratio is `162/50 = 3.24` in area → **~1.8× diameter**, NOT 2–3× diameter (which implies 4–9× area and contradicts `area ∝ r_i`).
- **Large mixed-task examples:** `Main meal` is 93% `Wife` (not interior); use **`Insurance`** (138 counts) and **`Tidying`** (111) as the large mixed-task examples, while keeping the three corner tasks (`Laundry` 162, `Repairs` 162, `Holidays` 159) largest.
- **3D `90°` visibility:** An oblique 3D projection distorts angles, so a `90°` square is a symbolic annotation by construction (not verifiable by eye in screen space).

---

## 3. Summary of Round 1 → Round 2 Convergence

| Topic | Round 1 Divergence | Converged Consensus (Round 2) |
|:--|:--|:--|
| **Schematic vs. exact plot** | Opus leaned toward plotting real `data.json` dots; Astra kept a hand-edited schematic. | **Keep it a hand-editable schematic** with the frame (corners & centers) drawn to true proportions, dots placed approximately by eye using the barycentric rule, and optional exact-coordinate plotting only if requested later. |
| **Axis layout** | Both picked Option 1 (`Husband` up, `Jointly` middle, `Wife` lower-right). | **Confirmed unanimously.** Under true `c`, swapping widens the centroid-to-`c` screen gap from ~10 px (<1 dot) to ~40–47 px — making the tilt real with no exaggeration needed. *(Note: also move the 5-dot `Wife–Jointly` cluster onto the new `Jointly` side; if keeping `Jointly` vertical instead, exaggerate `c` and note "tilt exaggerated".)* |
| **Page 2 normal arrow** | Astra terminated at the `1/3` centroid; Opus extended past it. | **Terminate at the `1/3` centroid** with a `90°` square and label `"plane normal, direction (1, 1, 1)"`. Two marked points on Page 2 (`1/3` and `c`) become one marked point (`√c`) on Page 3. |
| **Notation (`U` vs. `V_ss`/`Z`)** | Astra introduced `U = V_ss D_c^{-1/2}`; Opus avoided `U`. | **Do not introduce `U`** (not in `README.md`, clashes with SVD left singular vectors). Chain `Ṽ` → `V_ss = D_r^{-1} Ṽ` → `V_ss D_c^{-1/2}` → `Z = D_r^{1/2}(V_ss D_c^{-1/2}) = D_r^{-1/2} Ṽ D_c^{-1/2}`. |
| **2D `90°` slide placement** | Opus put it right after Page 3; Astra put it in backup/companion. | **Backup slide by default** so the 4-frame animation is never interrupted. Promote into main deck (after Page 4, or after Page 3 if preferred) only if rehearsal shows viewers miss `90°` and the deck stays ≤25 slides. |
| **Page 1 guide rays** | Astra suggested 2 well-separated landmarks; Opus suggested 3 corner landmarks. | **2–3 faint dashed rays** (Opus's Round 2 refinement: **2 mixed/interior tasks like `Insurance` and `Tidying`** with optional hollow target circles stay cleanly off the solid axes, unlike corner tasks whose rays hug the axes; 3 landmarks also works if kept clear of the axes). |

---

## 4. Converged Prioritized Revision Plan (Hand-Edit Pass)

### Must-Fix
1. **Swap axes to `Husband` (up), `Jointly` (middle), `Wife` (lower-right)** and shrink the Page 1–2 unit triangle to ~85% so true stretch ratios (`Wife` 1.58×, `Jointly` 1.71×, `Husband` 1.98×) fit cleanly without exaggeration. Move the 5-task `Wife–Jointly` cluster (`Tidying`, `Dishes`, `Shopping`, `Finances`, `Insurance`) to stay on the `Jointly` side. *(Approximate hand-read coordinates on the 2200-px canvas, origin `(498, 848)`: Pages 1–2 corners `H (498, 521)`, `J (819, 797)`, `W (812, 953)`, normal foot `(710, 757)`, weighted center `(734, 789)`; Pages 3–4 corners `H (498, 201)`, `J (1047, 761)`, `W (993, 1013)`, aligned normal & center `(885, 719)` — verify in your drawing tool.)*
2. **Page 1 fixes:** Fix matrix name (`Row probability matrix` → **`Joint probability matrix`**) and typo (`in side` → `inside`); **remove both arrows**; **delete the 14th dot**; pull the remaining 13 Page 2 dots strictly along their rays toward `(0, 0, 0)` behind a faint reference triangle outline.
3. **Pages 2–3 geometry & markers:**
   - **Page 2:** End the purple normal arrow at the triangle's projected centroid (`1/3`) with a symbolic `90°` square (`"plane normal, direction (1, 1, 1)"`); end the green arrow **on the triangle** at a distinct marked dot (`"weighted center c"`).
   - **Page 3:** Move every dot and `c` using the **same barycentric coordinates** relative to the stretched corners; terminate the merged arrow **on the stretched triangle** at that single marked dot (`"plane normal = weighted center = √c"`) with a `90°` square.
   - Fix depth layering: all Pages 2–4 dots cleanly on top of the pink triangle.
4. **Page 4 positions vs. `Z` and true dot areas:** State explicitly that dot **positions stay fixed** (`V_ss D_c^{-1/2}`), **dot area ∝ row mass `r_i`** (max/min diameter ratio **~1.8×**, keeping large mixed dots like `Insurance` and `Tidying` readable alongside `Laundry`, `Repairs`, `Holidays`), and SVD encodes weights via `Z = D_r^{1/2}(V_ss D_c^{-1/2}) = D_r^{-1/2} Ṽ D_c^{-1/2}`.
5. **Grammar & disclaimer:** Change `lay` → **`lie`** (Pages 2–3), add missing space in `Z = D_r^{-1/2}...`, and add a shared footnote noting schematic positions + `Alternating` omitted (1,490 responses; Page 1 distances not to scale).

### Helpful Polish
- Add one-line "why" titles on all 4 pages (table below).
- Add a faint unfilled gray dashed **ghost of the old unit triangle on Page 3 only** (no old arrows).
- Add **2 faint dashed radial rays** on Page 1 (best through interior tasks like `Insurance` & `Tidying` so rays don't collide with the axes).
- Lighten heavy black dashed axes to thin gray dashed lines; draw interior/obscured axis segments behind the pink triangle fill.
- Use performer subscripts `c_W, c_H, c_J` (keeping coordinate order `(W, H, J)`) and clean square-root radicals; add a short Page 3 callout `"Husband has the fewest responses, so it stretches most"`.

### Skip / Simplify
- Do not add an oblique-angle arc on Page 2, simultaneous old + new arrows on Page 3, a 2D inset inside Page 3, or a full squared-error derivation on Page 4.

---

## 5. Recommended Slide Titles & Box Text

*(Two compatible tones converged closely — plain-English titles + concise canonical `README.md` formulas with no extra `U` symbol.)*

| Page | Suggested Title | Suggested Box Text |
|:--|:--|:--|
| **1** | **Raw proportions: tasks sit at different depths in a cone** *(or: Each task has a total and a mix of performers)* | Joint probability matrix `Ṽ` (entries sum to 1): all points lie inside a cone below the triangle. |
| **2** | **Divide by row totals: every task lands on one flat triangle** | Row profiles `V_ss = D_r^{-1} Ṽ` (each row sums to 1): all points lie on the simplex. |
| **3** | **Stretch rarer categories more: normal meets weighted center** | Stretched profiles `V_ss D_c^{-1/2}`: all points still lie on a flat triangle; the normal from the origin now hits the weighted center `√c`. |
| **4** | **Weight each task by its total (one vote per response)** | Positions stay fixed (`V_ss D_c^{-1/2}`); dot area ∝ row mass `r_i`. For SVD, multiply each stretched profile by `√r_i`: `Z = D_r^{1/2}(V_ss D_c^{-1/2}) = D_r^{-1/2} Ṽ D_c^{-1/2}`. |

**Shared footnote:** *"Schematic (3-column housetasks); task positions approximate. `Alternating` omitted; shares recomputed from the remaining 1,490 responses."* (On Page 1, add *"Distances from origin not to scale."*; if keeping `Jointly` vertical instead of swapping axes, add *"Tilt exaggerated."*)
