# Review: DREAM benchmark pilot for Figure 5

Repo: `general_dual_simplex_manuscript`. Read `README.md` (notation), then `artifact/20261225_fig5_dream.md` (the report), `artifact/20261225_fig5_dream/00_plan.md`, the scripts `01`–`15` and `fun.R`, and the CSV tables in that folder. You may open Figures 1–4 (`figure/fig*/figure*.png`) and `out/20261225_fig5_dream/pilot.png`. Source paper text: `~/data/kleverov2026/pmc.txt`; the authors' code: `~/data/kleverov2026/paper_repo/figures/6_2_dream_challenge_reference_free.Rmd`.

Questions, most important first:

1. Does any number in the report disagree with its CSV? Recompute the key ones from the tables (read-only one-liners are fine).
2. Is any claim stronger than its evidence? In particular "rare genes only", "abundant genes only", "need no gene filter" on counts, the explanation by spread-out noise, and the link to the count and multiplicative noise of Figure 3.
3. Is there an error or a built-in bias in the code: subspace score and its size-factor correction, corner matching, chance level, gene sets, counts scaling, signal/noise split?
4. Which result would a sceptical reviewer attack first, and what is the smallest extra analysis that would answer it?
5. Does this fit as Figure 5 after Figures 1–4, and is it better than the TCGA option (`artifact/20261224_fig5_tcga_hnsc.md`)? Give one recommended message in one sentence.

Keep the answer under 700 words. List findings by severity with file and line or table row.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
