# Committee: story of Figures 1–5 after revision, and new evidence

Repository: /workspace/dual_simplex_functional/general_dual_simplex_manuscript (Paseo workspace wks_78c4ffde252bf51a). Material: `out/20261227_story15_round2/` (`figureN.png` whole pages at 600 dpi, `_top` and `_bottom` halves, `captions/`, `text/`, `supplementary_table1.md`).

Read as a new reader of a computational biology methods journal. The manuscript is a draft: Methods are not written, and supplementary figures have no numbers yet.

## Step 1. Figures only

Open Figures 1 to 5 in order. Until Step 1 is answered, open no caption, text, README, decision log, earlier review or Git history.

1. The story in at most five sentences.
2. For each figure, its message in one sentence and your confidence (high, medium, low).
3. For each step 1→2, 2→3, 3→4, 4→5: smooth, small jump or break, and the marks that carry it or what is missing.
4. Only the places where you had to stop or guess.

## Step 2. Captions

Open all five captions. The captions of Figures 3 and 4 are new; that of Figure 5 was revised. Check them against the images and the sources below: wrong statements, missing definitions, more than 300 words, claims that are too strong. State which Step 1 problems they solve.

- Figure 3: `figure/fig3/README.md`, `render_plots.R`, `text/text3.md`.
- Figure 4: `figure/fig4/README.md`, `extract_data.R`, `data/`, `text/text4.md`.
- Figure 5: `text/text5.md`, `figure/fig5/README.md`, `figure/fig5/data/`.

## Step 3. New evidence: Expression against Uniform sums

`supplementary_table1.md`, and the four sentences in the first paragraph of `text/text5.md` that cite it. Code, output and tables: `artifact/20261224_fig5_tcga_hnsc/47_sums_comparison.R`, `sums_comparison.log`, `sums_measurements.csv`, `sums_tests.csv`, `sums_corners.csv`; earlier reports on the same fits: `261226_TCGA-HNSC_common-genes.Rmd`, `261226_TCGA-HNSC_common-genes-splits.Rmd`.

5. Is the code correct, and do the table and the sentences match its output?
6. Is the comparison fair (choice of the best corner, bootstrap, k, genes, tests in other data)? Is anything reported in favor of one choice that the evidence does not carry?
7. Given Figures 1–3, does this result weaken the story, and does the text deal with it honestly and clearly? If not, propose sentences.

## Step 4. Verdict

8. For each figure: ready, minor change or major change, for the story.
9. "Must fix" (errors, unsupported or misleading statements) separate from "optional", each with exact wording. Do not repeat settled choices as must-fix: Expression sums and k = 12 in the main figure, no new fits, selected measurements in 5B and 5E, colors scaled per row in 5C.
10. The strongest remaining objection of a critical reviewer.

At most 1,000 words. Be critical and do not invent problems.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
