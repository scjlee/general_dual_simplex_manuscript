# Claude review of the Expression reference in Figure 2S

## Verdict: approve, with one minor finding about the bins

I did not edit any repository files. My scratch check scripts are in `/tmp/rev2S/`. Extraction finished at 04:45 and its built-in match check passed (log lines 48–77). I loaded only the small `input_data.rds` files, after the extraction had finished.

## What I verified

- **Run grid:** 840 Homoskedastic and QVF runs, and 420 Expression runs. The script printed "Expression and Homoskedastic match on the run grid and raw feature statistics" and a seed count of 20.
- **Provenance:** all four `figure/fig2S/panel*/package_commit.txt` files list both archives, each with version 0.47.0 and its SHA-256 checksum. The difference between the package checkout (43ce1b…) and the build commit (337174…) was already there and is documented.
- **Expression matches Figure 3 exactly in every unbinned value:**
  - A totals differ by at most 3e-14.
  - B totals differ by 0.
  - C σ₄/σ₃ ratios differ by 0 (220 rows).
  - C NB spectra differ by 0 (180 rows).
  - D differs by 0 (1,680 rows).
- **Raw from Homoskedastic:** the Raw ratios and spectra equal Figure 3's Raw values, which come from the Expression runs, with a difference of 0. This supports the README statement.
- **README claim holds:** Homoskedastic equals Before in standardized A (difference 7e-14) and in the B bins (6e-13). A totals are 100 for every noise model and scaling.
- **Figure 3 code path:** its logic is unchanged. The new noise restriction on Raw applies only with `--supplement`, and Before still comes from Uniform.

## Findings

1. **Minor, and also present in Figure 3: bin membership depends on row order** (`figure/fig3/extract_data.R:106`, with the archive order set at line 29).
   - `dplyr::ntile(rank, 3)` pools every run and breaks ties by row order.
   - When the number of ranks is not divisible by 3, each boundary rank is split between two bins. This is the same problem recorded for Figure 1 in `artifact/decisions.md` (2026-11-16). The 2,153 features come from `artifact/20261130_figure2_math_check.md:260`; I did not count them in the archive.
   - Prediction: the Homoskedastic and QVF archive is read first, so their copies of rank 718 go to bin 1, and the Expression copies go to bin 2.
   - The data are consistent with this. Against Figure 3, Expression in Figure 2S loses share in bin 1 and gains in bin 2: −0.033 and +0.029 percentage points for Poisson in standardized A. Before gains 0.002–0.003 points in bin 1. In B, single-seed Expression points differ by up to 0.35 points (Gamma, signal, bin 1).
   - Consequence: within Figure 2S, the Expression and Before bars in the same bin do not contain exactly the same features. The same Expression bars also differ slightly between Figures 3 and 2S. This is probably not visible at plot scale.
   - Fix (the user should decide): use Figure 1's fixed rule, `ceiling(rank / ceiling(max(rank) / 3))`, in both figures. That changes Figure 3 data, so it needs review. Otherwise, say in the caption that bins are formed from pooled ranks and that boundary ranks can split.

2. **Nit: the provenance files omit the run mode and the check result** (`extract_data.R:173-183`). `package_commit.txt` does not record `--supplement` or that the 1e-12 match check passed. The log in `/tmp` will not last. Suggestion: add one line recording both.

3. **Nit: wording of "matching runs."** The code does not pick out matching runs. It takes all Expression runs and stops if they differ from Homoskedastic (line 96). That is a stronger guard, and it holds here. The handoff and decision wording could say "all 420 Expression runs, checked to match."

## Open question

Should Figures 3 and 2S switch to Figure 1's fixed rank boundaries, so that each bin holds the same features under every scaling?
