# Review response: revised text for Figure 2

Reviewer: gpt-6.3-astra (high), fresh context. Brief: `artifact/handoff/20261223-2006_astra_fig2_text_review.md`. Lead's condensed record, not verbatim.

**Verdict: accept with changes.** No error found in the displayed equations; the reviewer derived each by hand. It opened `figure2.png` and `figure1.png` and ran no code. The edits below were made after the review and were not re-reviewed.

Applied:

- Overclaim: the noise-dominance result is limited to SNR 10 (Fig. 1F) and separated from the SNR sweep (Fig. 1B).
- Overclaim: Landa's sums are derived from its scaling, not prescribed as targets; only Landa 2022 is cited here.
- Error: the vertex link supplies a joint fitting objective; the original optimizer does not eliminate one vertex set algebraically.
- Feasibility defined at first use.
- Clearer wording: the useful property of uniform sums, constant leading vectors, geometric mean, Perron–Frobenius applied to `ZᵀZ`, directions spanning the plane, and the marker comparison in 2D.

Not applied (optional): "relative contribution" in place of "upweight/downweight" (Figure 1's text uses the same terms); shortening the tunable-parameter and Sinkhorn–Knopp sentences.

Open, outside this change: `text/method/method.md` has empty "Vertex identification" and "Reverse scaling" subsections and does not derive the sums induced by Landa's multipliers.
