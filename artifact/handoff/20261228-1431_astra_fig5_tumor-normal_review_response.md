# Review of the Figure 5 update (gpt-6.3-astra, 2026-12-28)

Read-only review by the Paseo profile "Advisor - Astra 6.3" of the uncommitted changes on `4b0fb55c67c9c3f03ef29b0f057ef80a00fa684a`. Condensed by the Lead.

**Result:** no blocking error in numbers or corner mapping.

| Finding | Severity | Response |
|---|---|---|
| Caption applied the rule for printed numbers to the plate column | medium | fixed |
| "Not biology" is too strong for RIN, depth and plate | medium | fixed: "named for its association with" |
| C2 diamond hidden between C3 and C4 in the gene map | medium | smaller diamonds, C2 drawn last |
| Rebuild steps could export an old master | medium | README fixed |
| README: contents of `A_tumors.csv` and `D_tumors.csv`, old comparison with draft 13 | low | fixed |
| "7 of 8 starts agree" needs a definition; start 7 was still falling | low | fixed |
| C6 protein symbols overlap in E (0.57 and 0.56) | low | unchanged: the overlap shows that the values are nearly equal |
| "Tumors only" is imprecise for the single-cell samples in D | low | fixed |
| Convert plate to a factor explicitly | suggestion | applied |

**Checked by the reviewer:** corner names, colors, groups, marker genes, score maps, printed numbers, separation of tumors and normal tissues, plate model, sample matching and signs in the code, `figure5.png`.

**Not checked:** the fits, regressions, UMAPs, FDR and CPTAC deconvolution were not recomputed; the PDF was not opened; the reproduction of the former figure data was not verified.
