# Codex Review Response: Figure 2 promotion and committee comparison draft

- **Reviewer:** `Advisor - Codex` (`codex/gpt-6.2-sol`, `high` thinking, agent `5db7040a-e37b-4c43-aed5-eddae1a32ed0`, archived)
- **Date (UTC):** 2026-12-15 02:43

---

**Verdict: Minor revisions.** The Figure 2 promotion preserves the reviewed artwork and seed-1000 data. The committee draft’s Panel 2B triangles satisfy the intended coupling to SVG precision, and both sets of exports render cleanly. The revisions concern generator defaults and caption precision.

### Verified

- **Promotion parity.** All artwork layers match commit `7fb56d6e15c654bb95d7efa0c651630712e16ff4`, including the split Panel 2A title (`figure/fig2/figure2.svg:124`). The three Panel C data and provenance files match `panelC_proposed/` byte for byte. The R output path and Python input path point to `panelC/` (`panelC/project.R:105`, `make_fig2.py:404`). A fresh in-memory build reproduced the Panel C paths and dots. The promoted caption preserves the reviewed text, and the archive hash and historical CSV differences match its provenance (`caption_notes.md:13–15`). I checked the scaling diagnostics against the prior seed-1000 review record.
- **Committee draft mathematics.** The updater centers the rows of `X` with masses `(0.40, 0.35, 0.25)` and sets `Ω = Σ₃ X⁻¹ M⁻¹`. This gives both matrix identities in exact arithmetic. From the actual SVG paths, using 11 mm per unit and reversing SVG y, the maximum residuals are below `2.14e−5` for `Ω M X = Σ₃` and `1.19e−4` for `X Σ₃⁻¹ Ω = M⁻¹`, consistent with rounding to `0.001 mm`. The two highlighted edge expressions evaluate to `−1.000012` and `−0.999970`. All 300 feature dots and 200 sample dots match the JSON barycentric weights to SVG precision and lie strictly inside their triangles (`update_draft.py:48–83,100–107,132–139,189–232`, `figure2-proposed.svg:633,936,976–977`).
- **Captions and rendering.** The normalization, projection, vertex indexing and corner-to-edge formulas agree with `README.md:94–114`. Dividing the row-normalized entries by the corresponding column-normalized entries wherever they are positive gives `cⱼ/rᵢ`, which becomes `m/n` under uniform totals, as stated in Kleverov et al.’s theorem. I opened both PNGs and found no clipping or unintended overlap. Both PNGs matched fresh 600 dpi renders pixel for pixel, and both PDFs matched fresh SVG-derived PDF renders at 300 dpi. [Kleverov et al., Dual Simplex Theorem](https://pmc.ncbi.nlm.nih.gov/articles/PMC12888666/#Sec6)

### Findings

1. **Protect both SVG masters from accidental regeneration.** `figure/fig2/make_fig2.py:326–327,571–574` defaults to overwriting the promoted SVG and would replace the split title. The older `figure/fig2/make_fig2_proposed.py:567–570` similarly defaults to overwriting the committee draft with the older geometry. Require an explicit proof output path in both scripts.
2. **Clarify the promoted Panel B schematic.** Its congruent triangles yield a nonzero off-diagonal term at the unique masses that center them, while the adjacent equation requires zero (`figure/fig2/figure2.svg:3733,5793`). The caption already calls the geometry illustrative. A short clarification at `caption_notes.md:7` would make clear that the equation describes the theoretical vertices. The committee draft depicts a coupled pair.
3. **State the singular-vector convention in both captions.** The first projected coordinate equals `+1` with the positive pair chosen in `README.md:94`. The current wording jumps from sign ambiguity to `+1` (`caption_notes.md:7`, `caption_notes_proposed.md:9`).

**Open question.** Should the committee updater remain local as specified in the handoff? `caption_notes_proposed.md:18` cites it, but `.gitignore:2` excludes `out/`, so a fresh checkout will lack the cited script unless it is included explicitly.

No files were changed.
