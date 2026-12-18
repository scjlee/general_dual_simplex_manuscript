# Committee Consensus Response: Full WIP Presentation Slide Deck (`261216_group-meeting_GDS.pdf`, 36 Pages)

- **Brief:** `artifact/handoff/20261216-0434_committee_wip_slide_deck_review.md`
- **Slides visually inspected:** `out/slides_261216_v2/slide-01.png` .. `slide-36.png` (PDF pages 1–36, slide numbers 1, 3–7, 9–38), plus `figure/fig3/figure3.png`, `figure/fig3/README.md`, `figure/extra/ca_geometry/slide_text.md`, and `artifact/handoff/20261216-0415_claude_panel3E_snr100_1_review_response.md`.
- **Members (read-only, no experiments/code/edits, converged in 1 round, both archived):**
  - Claude Opus 5.5 (`high`, profile `Advisor - Claude`, agent `148ace0b-b966-4dd5-a93b-d0b1e4cc6597`)
  - Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with `codex/gpt-6.3-astra`, agent `1a077421-d791-4f8d-a152-e92e5e17a22a`)

---

## 1. Unanimous Consensus Verdict

The talk tells a **strong, complete story** suitable for a 25–30 min lab WIP presentation (+ 30 min Q&A) after one focused fix pass. Both committee members independently confirmed the Lead's core findings and converged on the **three highest-impact fixes**:

1. **Fix the mathematical error on s.30 (`p.28`)** — rows of `Z = D_r^{1/2} V_ss D_c^{-1/2}` do *not* lie on the simplex (`u_i · √c = 1`, so `z_i · √c = √r_i < 1`).
2. **Bridge the s.33 → s.34 gap** — add 1–2 concise slides/builds explaining (a) SVD laying the plane flat (`dim1` = shared center dropped; `dim2–3` = s.24's `Dim 1–2`) and (b) ambient known sample/performer corners vs. hidden latent cell-type corners coupled by push–pull tension (keeping `Ω M X = Σ_k` off the main slides for biologists).
3. **Scope the simulation conclusions strictly to NB noise (`s.16–18, s.36–38`)** — under multiplicative noise, Uniform Sinkhorn has lower `H` error in 20/20 seeds at every SNR (`artifact/handoff/20261216-0415_claude_panel3E_snr100_1_review_response.md`); and variance redistribution alone is not harmful without noise (Pure signal has near-zero error).

---

## 2. Where the Committee Corrected or Extended the Lead

### Major catches added by both Opus 5.5 and Astra 6.3 independently
- **s.37–38 NB-only scope:** Do not state CA's error reduction generally — title s.37 *"CA Reduces Deconvolution Error under NB Noise"* (or *"in This NB Benchmark"*), and note at NB SNR 100 that `W` medians are nearly tied (4% apart).
- **s.36 overstatement:** *"Clean Simplex Planes"* is slightly too strong (CA still has stray background dots); use *"CA Keeps the Simplex Recognizable under NB Noise"* / *"CA Reveals Clearer Triangular Structure under NB Noise"*.
- **s.16–18 mechanism:** Uniform Sinkhorn also shifts observed variance toward low-expression genes *without* noise (Figure 3A), yet Pure signal error is near zero. The harm is that low-expression genes carry mostly **noise** under NB (Figure 3B). Never say CA "preserves" variance (it also shifts variance, just much less).
- **s.12 mismatched heatmaps:** The two converged Sinkhorn heatmaps (`row-norm. V_ss` and `col-norm. V_fs`) show visibly different row/column stripe patterns even though the arrow says `const. multiplication` — reuse one heatmap pattern for both.
- **s.26 & s.32 understated by Lead (must fix, not optional):**
  - **s.26 (`p.24`):** Axes carry unit coordinates, so the 6.8× radial rescaling reads as literal probability depth unless footnoted (`Repairs`/`Laundry` sit ~74% out, not 80%; exact footnote already in `figure/extra/ca_geometry/slide_text.md`).
  - **s.32 (`p.30`):** Slide presents both 3D panels under one `Z` identity, yet left is `13 × 3` (`N = 1,490`, no `Alternating`) and right is `3 × 4` (`N = 454`, `Laundry/Finances/Repairs`). Add explicit subtable footnotes (*"Two illustrative 3D slices; full `Z` is 13 × 4"*).
- **s.34 (`p.32`) points outside vertices:** `Laundry` is also slightly outside; do not assert the 11.4% 3rd dimension alone explains every exterior point (soft penalties or convergence are also candidates). Call it an *"approximate 3-component fit"*, draw the fitted triangle edges, and confirm/label the grey paths.

### Additional catches from Opus 5.5
- **s.34 (`p.32`):** `"DualSimplex"` first appears here without being introduced on s.12 beside Kleverov & Aladyeva.
- **s.35 (`p.33`):** Banner *"Can CA Help Us Find Hidden Structure?"* asks what s.34 just answered — replace with *"Does CA Help on Noisy RNA-seq?"* to bridge to s.36.
- **s.33 (`p.31`):** Banner *"CA Find Simplex Planes via Standardized Data"* credits the wrong step — normalization creates each plane; `Z` **links** them (*"One Matrix Z Links Both Simplex Planes"*).
- **s.11 vs s.26:** `Ṽ` changes meaning (row-normalized data on s.11 vs. joint probability matrix on s.26).
- **s.36 (`p.34`):** Green and blue corners swap left/right between `Pure Data` and `CA` (arbitrary SVD axis sign — flip `dim2` in both CA panels or add a note).
- **s.24 & s.34:** Aspect ratios are slightly uneven (~13% vertical stretch on s.24 left); use equal coordinate scales (`coord_fixed(1)`).
- **s.5 (`p.4`):** `.3` and `.1` share the same yellow shade, and `s2` is all pale while `s5` is all dark (columns don't visually sum to 1).
- **s.13 (`p.11`):** Slide number `13` is partially covered at top-left by the heatmap image.

### Additional catches from Astra 6.3
- **s.9 (`p.7`):** *"No simplex data structure"* conflicts with s.4–5's opening model if `H` columns already sum to 1 (noiseless columns of `V* = WH` already lie in the convex hull of `W`). Clarify: *"The two simplex views are not generally both available without normalization"* (and note s.4–5 is the noiseless model `V* = WH`).
- **s.9–11 vs s.12 left/right flip:** Sample points (features' space) and gene points (samples' space) swap left/right sides on s.12 — label `"Gene points"` and `"Sample points"` consistently.
- **s.13 (`p.11`):** `+ Neg. Binom. → ε = V` implies adding an independent nonnegative matrix; replace with *"Generate observations under negative binomial noise → V"*.
- **s.15 (`p.13`):** Zoom inset changes apparent aspect ratio, and different axis scales across panels can exaggerate visual collapse; keep equal coordinate units and label the zoom clearly.
- **s.19–23:** Replace *"baseline workload shares"* with *"share of recorded responses by performer category"* and *"PCA for Count Data"* with *"a PCA-like method for contingency tables"*.
- **s.37 (`p.35`):** Explicitly explain `RMSE` (lower = better), `SNR = signal variance / target noise variance`, and the `×10⁻⁴` scale on `W`.

### Minor nuances (no conflict)
- **s.27 text appearing before dots move & s.32–33 `←` vs `=`:** Opus considered Lead's critique slightly overstated (normal click-through build behavior); Astra agreed `←` works as a derivation cue while noting `=` and delaying `"lie on the simplex"` to s.28 are cleaner. Both placed these in Tier 2/3 polish.
- **s.38 whitespace / closing:** Opus recommended a short `"Next steps"` block (Generalized DualSimplex target totals, matching scaling to noise type, real bulk RNA-seq); Astra recommended one concrete lab-discussion question on real bulk RNA-seq / rare cell types and mentioning generalized marginals verbally. Both agree on keeping s.38 concise and discussion-oriented.

---

## 3. Prioritized Consensus Plan

### Tier 1 — Must fix before presenting
1. **s.30 (`p.28`) box:** Separate weighted dot positions on the stretched simplex from `Z`: *"Positions unchanged; dot area = task total (`r_i`). For SVD, each row is multiplied by `√r_i` (`Z = D_r^{1/2} V_ss D_c^{-1/2}`)."*
2. **s.36–38 (`p.34–36`) scope & provenance:** Narrow claims to **NB noise**; label s.36 columns `Noiseless (Sinkhorn)` / `Noisy (Sinkhorn)` / `Noisy (CA)` (confirming column 1 & outlined true-corner dots) and flip CA `dim2` or note axis-sign arbitrariness; state s.37 is a **20-seed NB benchmark**, define `SNR` and `RMSE` (lower = better), note `W ×10⁻⁴`; rewrite s.38 bullets to match NB evidence.
3. **s.26 & s.32 (`p.24, 30`) footnotes:** Add the `6.8×` radial scaling footnote on s.26 and *"Two illustrative 3D slices (`N = 1,490` and `N = 454`); full `Z` is 13 × 4"* on s.32 (reusing `figure/extra/ca_geometry/slide_text.md`).
4. **s.12 (`p.10`):** Fix `col-norm. V_fs`, reuse one matching heatmap pattern on both sides of `const. multiplication`, add the name **DualSimplex** and **Uniform Sinkhorn scaling**, remove stray `|`.
5. **s.6–7 (`p.5–6`):** Clarify complete deconvolution estimates *both* `W` and `H`; replace binary/6-col `H` on s.7 with mixed 5-col `H` (`Proportion Matrix: H`); distinguish noiseless `V* = WH` from observed `V`.
6. **s.34–35 (`p.32–33`):** `CS Space` → `CA Space`; fix clipped `Husband` and unreadable overlaps; draw fitted triangle edges, label grey optimization paths, frame as approximate 3-component fit; change s.35 banner to *"Does CA Help on Noisy RNA-seq?"*.
7. **s.9, 13, 18, 33 accuracy fixes:** Clarify s.9 *"No simplex data structure"* vs. s.4–5; fix s.13 `V* → NB → V` arrow; clarify s.18 that low-expression genes carry high relative noise under NB; fix s.33 banner to *"One Matrix Z Links Both Simplex Planes"*.
8. **Glaring typos & clipping:** `RNK-seq` → `RNA-seq` (s.13–15), `12 task` → `13 tasks` on s.19 (pluralize `tasks`, `performers`, `genes`, `samples`, add `3 cell types`), remove `?` in `9.2% ?`, `Breakfeast` → `Breakfast`, `Main_meal` → `Main meal`, `in side` → `inside`, `lay` → `lie`, verb agreement (`Redistributes`, `Pushes`, `Preserves`, `Reduces`, `finds`), clipped slide number `36` (`6` on p.34) and overlapped `13` (p.11).

### Tier 2 — High-impact upgrades
1. **Insert 1–2 concise bridge slides/builds between s.33 and s.34:**
   - *Part A — SVD lays the plane flat:* `dim1` = shared baseline center (dropped when plotting); `dim2, dim3` = greatest weighted spread inside the flat plane (= `Dim 1` & `Dim 2` on s.24). A 3-cell-type mixture has only 2 independent proportions → a 2D flat sheet inside high-D sample/gene space.
   - *Part B — Known vs. hidden corners:* Outer corners = measured categories/samples; inner corners = unknown cell types. Spoken line: *"CA tells us where mixtures vary; deconvolution asks what they are mixtures of. Too small here, and genes fall out; too big here, and the linked triangle shrinks so samples fall out there."* Keep `Ω M X = Σ_k` in backup.
2. **s.18 (`p.16`):** Pair with the NB Signal-vs-Noise bar from `figure/fig3/figure3.png` Panel B (Before / Uniform / Expression = CA) to close the "why it hurts" mechanism.
3. **Define symbols as they appear:** Tag `Ṽ` (s.20), `r` (s.21), `c` (s.22), `D_r, D_c` (s.27); drop tilde on `V_ss, V_fs`; mask or clarify `Ṽ` on s.11.
4. **Replace solid black overlay banners (s.18, 25, 33, 35):** Move to clean whitespace, dim the full background behind a card, or use clean divider slides.
5. **s.38 (`p.36`):** Add 1–2 concise **"Next Steps / Open Question"** bullets (real bulk RNA-seq & rare cell types; Generalized DualSimplex choosing target marginals `(r, c)` for different noise models).
6. **Pacing (~27 min target):** 6 min (s.1–12) + 4 min (s.13–18) + 9 min (s.19–33) + 4 min (bridge + s.34–35) + 4 min (s.36–38). If short on time, trim s.9–12 or move s.34 (`housetasks` optimization) to backup.

### Tier 3 — Polish & Q&A backup slides
- **Visual polish:** `×` for `X`, nudge s.5 arrow off `s3`, fix s.5 `Prop Mtx` color consistency, remove stray italics on s.6 and crop dots on s.13, label `"Gene points"`/`"Sample points"` consistently across s.9–12, move s.24 `Wife =` box off `0` tick, enforce equal aspect ratio (`coord_fixed(1)`) on s.15/s.24/s.34, add `90°` square on s.29 and dot-size legend on s.30, refine s.19–22 wording (*"recorded responses"*, *"PCA-like method for contingency tables"*).
- **Recommended Q&A backup slides (for 30-min discussion):**
  1. **Full Figure 3E** (*"Does CA always win?"* → No: under multiplicative noise, Uniform Sinkhorn has lower `H` error in 20/20 seeds; also Figure 3D vs 3E for Sinkhorn's ~0.5 `H` error at SNR 1).
  2. **Figure 3B** (Signal vs. Noise variance decomposition across noise models).
  3. **Figure 3C scree plot** (*"How do you pick `k`?"* → sharp drop after rank 3 for CA under NB, washed out for Uniform).
  4. **Technical math backup:** Why `√r_i` enters `Z` (SVD squares entries), coupled identity `Ω M X = Σ_k` + identifiability limits (compatibility + nonnegativity alone don't guarantee uniqueness without near-pure features/samples), and undoing scaling.
  5. **Verbal prep for most likely biologist question:** *"Why not just filter out low-expression genes?"* → Explicitly state that low-expression filtering is not benchmarked here (unless the presenter has a separate result). Also prepare for *"Does `H` measure cell fractions or RNA shares?"* and *"How are zero-total genes/samples handled?"*
