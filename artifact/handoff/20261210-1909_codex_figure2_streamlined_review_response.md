# Review Response: Streamlined Proposed Figure 2 Revision (Codex)

Reviewer: Codex (`codex/gpt-6.2-sol`, high, `profile=Advisor - Codex`, archived agent `f529e451-347f-4405-adb0-34dfb2c4dd07`).
Handoff: `artifact/handoff/20261210-1909_codex_figure2_streamlined_review.md`.

## Verdict

**Approve with minor revisions.** All three user visual requests met (monochrome vertices, centered Panel B crossing axes inside both triangles with clear spacing, tracked dots removed). Equations agree with `README.md:94–114`, Panel C matches the saved CSV within SVG rounding, Inkscape bounds pass, and active `figure/fig2/figure2.*` and `panelC/` are untouched.

## Minor findings (all applied)

1. **Clarify what scaling preserves** (`figure_heading`, `A_fact_l1`, `caption_notes_proposed.md`): reworded headline so it does not imply planes stay fixed in original coordinates, added "nonnegative" to `A_fact_l1`, and noted nonnegative factors `W, H` of inner dimension `k` in the caption.
2. **Extend schematic label in Panel B** (`caption_notes_proposed.md`): extended caption note to cover illustrative schematic point clouds, corners, and axes (`k = 3`).
3. **Bold column-vector corner labels** (`A_sample_vertex_*`, `B_sample_vertex_*`, `B_Omega_col_label_*`, `caption_notes_proposed.md`): bolded column vectors **w̃₁..w̃₃** and **ω₁..ω₃** per `README.md:92`, keeping row labels `h̃₁..h̃₃` and `x₁..x₃` regular weight.

## Open question for the user

- Keep the full detailed caption in `caption_notes_proposed.md` as research notes while drafting a shorter publication caption matching the streamlined four-panel layout?
