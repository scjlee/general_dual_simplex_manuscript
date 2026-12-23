# Committee response: Figure 2 story

Brief: `artifact/handoff/20261223-1930_committee_fig2_story.md`. Version reviewed: `out/20261223_story_committee/figure2.png`. Reviewers: gpt-6.3-astra (high) and gemini-4-neon (xhigh), fresh context, images opened before any text. One round. Lead's condensed record, not verbatim.

**Verdict (both): minor change. A, B, C ready; D, E minor change.**

**Cold read.** Both told the intended story: uniform sums can give noise too much weight (from Fig. 1F and the 2A callout), the sums are a choice, one SVD serves both simplices, and the link holds while the shapes change. Both expected Figure 3 to compare choices on the Figure 1 noise benchmarks. Panel C had the lowest confidence (medium; medium-high), with D medium for Neon.

**Agreed**

- D: "Arbitrary" is misleading for a designed example. Astra: "Component-weighted sums (10× where 3 dominates)". Neon: "Custom feasible sums (10× on comp. 3)".
- E: "target sums (r, c)" is wrong for Landa, whose sums follow from the multipliers. Both: "scaling scheme".
- Leave Landa out of D. The script, CSV files and caption description of D are consistent.

**One reviewer only**

- Neon: row and column strips used different log scales. E's "undo scaling" does not belong to Panel C alone. D's title should not suggest that the plots show the link; proposed "Different sums reshape both simplices together". Astra found the title defensible.
- Astra (optional): in A, replace "Chosen to achieve a desired property" with "For example, to limit noise amplification".

**Strongest objections.** The clearest example uses component information that deconvolution is meant to recover (Astra). On noiseless data Uniform and Expression look alike, so the reshaping rests on a contrived example (Neon).

**Applied by the Lead:** one shared strip scale; E input back to "scaling choice"; "Obtain Ṽ, r, c"; last step "Panels C and A". **Open for the user:** name of the third example, D title, A wording.
