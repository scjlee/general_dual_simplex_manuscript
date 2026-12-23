# Review response: Figure 3 data refresh

Reviewer: gpt-6.3-astra (high), fresh context. Brief: `artifact/handoff/20261223-2100_astra_fig3_refresh_review.md`, extended by message to cover the noise-model order, the "Unscaled" labels and the text numbers. Lead's condensed record, not verbatim.

**Verdict: accept with changes.** The reviewer checked the archive checksum, matched all 1,680 Uniform values in panels D and E to Figure 1C and 1B (difference 0), compared old and new inputs, opened the old and new `figure3.png` and `figure1.png`, and passed the plot code and every changed number. It did not rerun the extraction or rendering.

Applied after the review (not re-reviewed; the values were recomputed from the saved inputs):

- `text/result/figure3.md:23`: median σ₄/σ₃ under clipped normal noise at SNR 10 is 0.892 for Uniform (printed 0.992) and 0.138 for Expression (printed 0.137). This error predates the refresh.
- `text/result/figure3.md:16`: 60.8% and 66.5% are the shares of high-expression signal, not of the whole bin; Landa under Poisson is 60.9%.
- `figure/fig3/README.md`, `artifact/decisions.md`, `todo.md`: clarifications.

Open: Figure 1E–F and Figure 3A–B use different expression bins and numbers of Normal runs (`todo.md`); `figure/fig2S/` is not refreshed.
