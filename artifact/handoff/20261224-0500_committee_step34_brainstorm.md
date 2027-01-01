# Committee brainstorm: the step from Figure 3 to Figure 4

Images are in `out/20261224_step34_committee/`: `figure1.png` to `figure4.png`, and the crops `figure2_panelD.png`, `figure3_panelsDE.png`, `figure4_panelsAB.png`. Open the four figures in order first. Then read the end of `text/result/figure3.md` and `text/result/figure4_draft.md` (a reference draft; the author writes the final text).

## The problem

Fresh readers call the story mostly linear. The weakest step is 3→4: after simulated expression data, a table of household chores appears. Readers understand the link only afterwards, from "Expression sums" in Figure 4 or the subtitle "Reproduce classical correspondence analysis" in Figure 2D.

The paper ends with Figure 5 (real data, not made yet).

## Fixed

- Order: problem (1), solution (2), simulations (3), correspondence analysis or CA (4), real data (5). No reordering, no new figure, no change of dataset.
- Figure 4 stays short, with its four panels. Its purpose is to acknowledge CA. Message: CA draws the map; GDS finds its corners.
- No claim that Expression sums are best for counts, or that CA explains why Expression and Landa coincide. They nearly coincide in Figure 3 because the simulated components are balanced.
- Declined earlier: a note on approximate fit in 4D; a heading in Figure 3 saying that Expression and Landa give similar errors; many words in Figure 1A.

## Facts you can use

- Expression sums keep the row and column sums of the data. With them, `Z` is the matrix that CA decomposes plus the independent part `√r √cᵀ`, and CA and GDS coordinates are identical (algebra).
- The table: 13 house tasks by who does them, N = 1,744 counts. It is an example in Kroonenberg & Lombardo (1999), *Multivariate Behavioral Research* 34, 367–396, and is distributed with the R packages ade4 and factoextra. The survey behind it is probably that of Thiessen, Rohlinger & Blasius (1994), in *Correspondence Analysis in the Social Sciences*; this link is not confirmed.

## Tasks

1. **Diagnose in two sentences.** What does a reader need at the moment of the step: a reason for CA, a reason for the table, or both?
2. **Give five to seven distinct ideas** for smoothing the step. Cover different places: the end of Figure 3, the start of Figure 4, Figure 2D, the figure title or legend, and the Results text. Include at least one visual idea (a mark, a small picture, a repeated element) and at least one that only removes or moves something. For each: exact wording or marks, where it goes, what it costs, and what could go wrong.
3. **Polish 4A's text.** Now: title "Textbook example: house tasks of couples"; line 1 "Counts of who does each task, N = 1,744; Kroonenberg & Lombardo (1999)"; line 2 "Expression sums (Fig. 3) use the weighting of correspondence analysis (CA)". Line 2 is the author's main concern. Give three alternatives for line 2 and, if needed, the title. At most 80 characters per line and plain English. Say whether line 2 belongs in 4A at all, or above the whole figure, in 4B or in 4C.
4. **Write the bridge in the text:** the last sentence of the Figure 3 section and the first sentence of the Figure 4 section, as a pair.
5. **Choose.** Your best combination of at most three changes, ranked, and the one idea you would reject even though it looks attractive.

Be concrete and do not invent results. Under 800 words.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
