# Round 2 (last): reconcile the Figure 5 sums comparison

Both of you agree: claim 8 (Expression as main choice) is not supported as a ranking; gland is not specific to Uniform; give Expression and Uniform equal weight; Landa stays small. The Lead accepts this. The open points are below.

## New evidence (Lead, stored fits only, nothing refitted)

Script `out/20261226_committee/check.R`, output `out/20261226_committee/check.log`.

1. **Gene set for split scoring (Neon).** With one gene set for all sums and k (13,932 genes), one value changes: Uniform k = 12 gland corner, 4 to 3 of 5 splits. No Expression or Landa value changes.
2. **Solver failure in the halves (Neon).** Halves whose best of 2 starts lost a corner, of 10: Expression 2 and 2 (k = 12, 13), Uniform 0 and 0, Landa 1 and 4. The 2 starts of a half agree in 3 and 1 (Expression), 4 and 10 (Uniform), 7 and 4 (Landa) of 10 halves.
3. **Hidden stable match (Astra).** For the corners called specific (Expression 6 and 11, NR5A1), no other stable corner of the other sums has r >= 0.5.
4. **Paired bootstrap over tumours, Uniform minus Expression (k = 12; 13):** leukocytes +0.18 [0.12, 0.23]; +0.21 [0.17, 0.26]. TCR +0.07 [0.03, 0.11]; +0.08 [0.04, 0.12]. HPV +0.04 [0.00, 0.09]; +0.03 [-0.02, 0.07]. NRF2 -0.11 [-0.17, -0.06]; -0.12 [-0.17, -0.06]. NR5A1 corner minus the best Expression corner: hypomethylated +0.27 and +0.25, NSD1 +0.19 and +0.21, all intervals above 0.
5. **HPV per patient (6 against 13).** AUC Expression 0.95 and 0.91, Uniform 0.78 and 0.74; exact p for Uniform 0.029 and 0.053. Difference 0.17 [0.00, 0.40] and 0.17 [-0.08, 0.49].
6. **Dropout (Neon).** Median detection of the HPV markers is lower for Expression (0.011, 0.009) than for Uniform (0.018, 0.018).
7. **CPTAC weights (Neon).** With weights 1/mean instead of 1/sqrt(mean), NRF2 is unchanged (0.80 to 0.82, rank 1 for all). The NR5A1 corner has NSD1 AUC 0.80, but the best Expression corner then reaches 0.78 (0.62 to 0.63 before). Negative shares: 17 to 29% of values.
8. **Plan times (Astra).** The session log shows each plan written in the same command that started its fits, 15 to 60 s before them. The times typed into the plan were wrong and will be corrected.

## Proposed next analysis

Expression and Uniform only, k = 12 and 13. One gene set per k: a gene is removed if the 99.9% filter of either sums flags it at that k. Same splits. 8 starts on all tumours and 4 per half: 48 fits per condition, 192 in total. The filter still uses all tumours. Uniform at k = 14 is optional (48 more).

## Questions (answer in under 400 words)

1. Does the evidence change any of your verdicts? Name the claim. If you think one of the checks above is wrong or insufficient, say why.
2. Do you accept the proposed analysis as the only "must" with new fits before the figure is drawn? If not, give the smallest change that would make you accept it. Is Uniform at k = 14 a must or optional?
3. Which result of it would make you change the message "the choice of sums shifts which programmes are resolved"?

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
