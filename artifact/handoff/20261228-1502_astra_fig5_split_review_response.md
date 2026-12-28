# Review of the Figure 5 split and the SOX2 column (gpt-6.3-astra, 2026-12-28)

Read-only review by the Paseo profile "Advisor - Astra 6.3" of the uncommitted changes on `4b0fb55c67c9c3f03ef29b0f057ef80a00fa684a`. Condensed by the Lead.

**Result:** no error in numbers or corner mapping. SOX2 and the NRF2 corner: 0.282 in TCGA (FDR 2.2e-9), 0.319 in CPTAC (FDR 0.0099).

| Finding | Severity | Response |
|---|---|---|
| Subtitle of F hides that SOX2 missed the rule | medium | "Chosen to match B; SOX2 added"; both values in the caption |
| "Could not be tested in CPTAC" is too broad | medium | fixed: all tumors are recorded as HPV-negative; no comparable leukocyte and purity estimates |
| Old panel letters in decision entry, README and script comments | low | fixed |
| README: "only number below 0.3" is imprecise | low | fixed |
| X5 README calls the clipped color scale a score range | low | fixed |
| Supplementary Fig. X (all readouts) does not exist yet for this fit | low | open |
| X5A: epithelial label is ambiguous | low | label moved, with a line to its cluster |

**Opened by the reviewer:** `figure5.png`, `figure5S.png` (reduced). **Not checked:** fits, correlations, FDR, percentiles and embeddings were not recomputed; the final PDFs were not opened.
