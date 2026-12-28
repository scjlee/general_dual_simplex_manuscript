# Review of the Figure 5 Results draft and Supplementary Figure X (gpt-6.3-astra, 2026-12-28)

Read-only review by the Paseo profile "Advisor - Astra 6.3" of the uncommitted changes on `8f20327f283e5f7ed7764adf350ab6f377733b1e`. Condensed by the Lead.

**Result:** no wrong number, rounding or corner name; no error in the code.

| Finding | Severity | Response |
|---|---|---|
| Proliferation genes were chosen after the match; correlations do not explain the match | major | text shortened, limit added; ERBB2 note kept in the comment |
| Caption X: "C4 has none" is wrong, C4 has an assigned corner (r = 0.05) | moderate | fixed |
| Six against one: say that bootstrap intervals exclude zero | moderate | fixed |
| Replace the sentence that the failure of Uniform scaling was not apparent here | moderate | kept: the user approved it on 2026-12-27 |
| Say that the C1 to C6 proportions are compared in the same CPTAC tumors | moderate | fixed |
| Figure 5 caption: 108 of 109 CPTAC tumors have an HPV call | moderate | fixed |
| Caption X: sample sizes, filter of the CPTAC fit, negative R2, "Hypomethylated" | moderate | fixed |
| Starts: say what agrees, and that stability in other patients was not tested | minor | fixed |
| Solver: initial steps, two stages | minor | fixed |
| Single-cell AUC is per sample; paired means for normal tissue | minor | fixed |
| Supplementary Table 1: define "counterpart" | minor | fixed |
| Keep full precision in the data of Figure X | minor | fixed |

**Opened by the reviewer:** `figure5.png`, `figure5S2.png`. **Not checked:** nothing was recomputed; PDFs not opened; gene functions not checked against the literature.
