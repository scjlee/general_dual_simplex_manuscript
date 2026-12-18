# Verified Numbers and Implementation Checks for Figure 1

## Provenance

- **Manuscript repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`, commit `3621cae4e6a611c7bb368d9f1c52640e9ca18b76`
- **Plotted panel inputs inspected:**
  - `figure/fig1/panelB/input_data.rds` (`W`, `H` deconvolution RMSE)
  - `figure/fig1/panelC/input_data.rds` (`W`, `H` oracle subspace projection RMSE)
  - `figure/fig1/panelD/input_data.rds` (`ratio`, `spectrum`) and `figure/fig1/panelD/standalone/spectra.rds`
  - `figure/fig1/panelE/input_data.rds` (`rank`, `bins`)
  - `figure/fig1/panelF/input_data.rds` (`by-bin`, `total`)
- **Simulation archive inspected:** `/data/k3_simulation_balanced-population.rds` (SHA-256 `eea9198b1edd53ddbb947f3bd37aa5671a054843b1e96a4974c4b90ddc67f772`; archived `GeneralDualSimplex` version `0.47.0`, generating commit unknown; `MARGINAL == "uniform"`, 420 runs = 21 conditions × 20 seeds).
- **Package code inspected (read-only):**
  - `../general_dual_simplex/R/benchmark.R` at HEAD `adc58ef59e44e4179b69f9d824b82913eb16ac2a`
  - `../general_dual_simplex/R/simulation.R` at `43ce1b89a9ae1005db2f5f5bd376feecb0ec0e89` (the checkout recorded in `figure/fig1/panel*/package_commit.txt`)
  - `../general_dual_simplex/.ai/261106_k3_balanced-population_DualSimplex.Rmd`

---

## 1. Quoted Mul RMSEs in Draft P2 (`panelB/input_data.rds`)

Both values quoted in `result_figure1.pdf` P2 for multiplicative noise (`Gamma` in archive, labeled `Mul` in Figure 1) at nominal SNR = 1 (`10⁰`, `NOISE_LEVEL == "1"`) **match the saved means** when rounded from unrounded values:

| Factor | Draft quote | Exact mean (SD) | Median (IQR) | Min–Max |
|---|---:|---:|---:|---:|
| `W` | `1.51 × 10⁻⁵` | `1.5140 × 10⁻⁵` (`1.015 × 10⁻⁶`) | `1.4930 × 10⁻⁵` (`1.443–1.567 × 10⁻⁵`) | `1.358–1.737 × 10⁻⁵` |
| `H` | `8.78 × 10⁻³` | `8.7790 × 10⁻³` (`7.941 × 10⁻⁴`) | `8.7041 × 10⁻³` (`8.169–9.191 × 10⁻³`) | `7.608–10.738 × 10⁻³` |

For comparison against failure plateaus at nominal SNR = `10⁰` (Panel B):
- `Normal`: `W` median `2.17 × 10⁻⁴` (mean `2.17 × 10⁻⁴`), `H` median `0.474` (mean `0.447`)
- `Poisson`: `W` median `2.13 × 10⁻⁴` (mean `2.12 × 10⁻⁴`), `H` median `0.479` (mean `0.433`)
- `NB`: `W` median `2.06 × 10⁻⁴` (mean `2.08 × 10⁻⁴`), `H` median `0.484` (mean `0.460`)
- Noiseless (`∅`): `W` median `7.35 × 10⁻⁹` (mean `1.14 × 10⁻⁸`), `H` median `6.56 × 10⁻⁶` (mean `8.29 × 10⁻⁶`)
- `Normal` at SNR = `10⁴`: `W` median `1.25 × 10⁻⁵` (mean `2.92 × 10⁻⁵`, range `2.69 × 10⁻⁶–2.05 × 10⁻⁴`), `H` median `2.63 × 10⁻²` (mean `6.09 × 10⁻²`, range `1.50 × 10⁻²–2.96 × 10⁻¹`)

---

## 2. Is Panel 1C (`oracle_rmse`) a Mathematical Lower Bound on Panel 1B (`rmse`)?

**No for Panel 1B's processed `rmse`; yes for `unclip_rmse`.**

- **Code (`R/benchmark.R`, lines 39–45, 73–91):**
  - `oracle_rmse` orthogonally projects true `W` (normalized to column shares) onto `W_space` and true `H` onto `H_space`, without clipping or renormalization.
  - `unclip_rmse` evaluates unclipped estimates (`W_unclip` column-normalized without clipping, `H_unclip` unclipped and unnormalized), which lie strictly in `W_space` and `H_space`. Hence `unclip_rmse² = oracle_rmse² + mean_sq_dist(unclipped, oracle)` holds exactly.
  - **Panel 1B plots processed `rmse`**, which applies `pmax(..., 0)` (flooring negative entries to zero) and `column_shares(...)` (renormalizing columns to sum to 1), moving `W_hat` and `H_hat` **outside** the linear subspaces.
- **Empirical check across all 420 uniform-marginal runs:**
  - `unclip_rmse < oracle_rmse`: **0 / 420 for `W`** (`min diff = +3.39 × 10⁻¹⁰`), **0 / 420 for `H`** (`min diff = +2.03 × 10⁻⁶`).
  - `rmse < oracle_rmse`: **0 / 420 for `W`**, **2 / 420 for `H`**:
    - `Poisson`, SNR `10⁴`, seed 17: `rmse = 9.0426 × 10⁻⁴` < `oracle_rmse = 9.1876 × 10⁻⁴` (`diff = -1.45 × 10⁻⁵`, ratio `0.984`)
    - `Mul` (`Gamma`), SNR `10⁴`, seed 18: `rmse = 6.1699 × 10⁻⁵` < `oracle_rmse = 6.1763 × 10⁻⁵` (`diff = -6.40 × 10⁻⁸`, ratio `0.999`)
- **Large gaps between Panel 1B and Panel 1C (paired medians):**
  - `Normal` SNR `10⁴`: `W` median `1.25 × 10⁻⁵` vs. oracle `1.49 × 10⁻⁷` (median paired ratio **83×**); `H` median `0.0263` vs. `0.0160` (**1.56×**).
  - `Normal` SNR `10³`: `W` median `8.19 × 10⁻⁵` vs. oracle `8.15 × 10⁻⁷` (**63×**); `H` median `0.255` vs. `0.162` (**1.59×**).
  - `Normal` SNR `10²`: `W` median `1.97 × 10⁻⁴` vs. oracle `3.56 × 10⁻⁵` (**5.55×**); `H` median `0.464` vs. `0.257` (**1.79×**).
  - `Poisson` SNR `10¹`: `W` median `1.11 × 10⁻⁴` vs. oracle `1.72 × 10⁻⁵` (**6.00×**); `H` median `0.283` vs. `0.177` (**1.63×**).
  - `NB` SNR `10¹`: `W` median `2.06 × 10⁻⁵` vs. oracle `4.80 × 10⁻⁶` (**3.93×**); `H` median `0.0449` vs. `0.0276` (**1.55×**).
  - `H` oracle projection plateaus tightly at median `0.257–0.259` (mean `0.256–0.260`, SD `0.005–0.007`) for `Normal` (`10²–10⁰`), `Poisson` (`10⁰`), and `NB` (`10⁰`).

---

## 3. Panel 1D Spectral Ratios (`panelD/input_data.rds`)

Median (IQR) of fourth-to-third singular-value ratio `σ₄ / σ₃` before vs. after uniform scaling (n = 20 per condition):

| Model | SNR | Before: median (IQR) | After: median (IQR) |
|---|---|---:|---:|
| `∅` | `∞` | `4.62 × 10⁻¹⁵` (`4.08–4.96 × 10⁻¹⁵`) | `2.23 × 10⁻¹⁵` (`2.05–2.50 × 10⁻¹⁵`) |
| `Normal` | `10⁴` | `0.000995` (`0.00094–0.00109`) | **`0.610`** (`0.501–0.725`) |
| `Normal` | `10³` | `0.00316` (`0.00298–0.00345`) | **`0.936`** (`0.860–0.964`) |
| `Normal` | `10²` | `0.0101` (`0.00948–0.0110`) | **`0.898`** (`0.813–0.951`) |
| `Normal` | `10¹` | `0.0324` (`0.0305–0.0355`) | **`0.892`** (`0.794–0.919`) |
| `Normal` | `10⁰` | `0.106` (`0.100–0.115`) | **`0.984`** (`0.939–0.996`) |
| `Poisson` | `10⁴` | `0.00153` (`0.00146–0.00162`) | `0.0325` (`0.0290–0.0412`) |
| `Poisson` | `10³` | `0.00484` (`0.00465–0.00506`) | `0.104` (`0.0876–0.129`) |
| `Poisson` | `10²` | `0.0154` (`0.0146–0.0160`) | `0.341` (`0.286–0.403`) |
| `Poisson` | `10¹` | `0.0480` (`0.0460–0.0516`) | **`0.934`** (`0.799–0.955`) |
| `Poisson` | `10⁰` | `0.152` (`0.146–0.160`) | **`0.893`** (`0.728–0.995`) |
| `NB` | `10⁴` | `0.00218` (`0.00202–0.00239`) | `0.0229` (`0.0204–0.0287`) |
| `NB` | `10³` | `0.00682` (`0.00644–0.00738`) | `0.0716` (`0.0637–0.0901`) |
| `NB` | `10²` | `0.0220` (`0.0208–0.0238`) | `0.224` (`0.200–0.288`) |
| `NB` | `10¹` | `0.0681` (`0.0644–0.0748`) | **`0.708`** (`0.620–0.937`) |
| `NB` | `10⁰` | `0.214` (`0.205–0.232`) | **`0.879`** (`0.759–0.929`) |
| `Mul` | `10⁴` | `0.00267` (`0.00246–0.00297`) | **`0.000723`** (`0.000712–0.000735`) |
| `Mul` | `10³` | `0.00843` (`0.00799–0.00958`) | **`0.00228`** (`0.00225–0.00233`) |
| `Mul` | `10²` | `0.0265` (`0.0249–0.0291`) | **`0.00726`** (`0.00711–0.00734`) |
| `Mul` | `10¹` | `0.0851` (`0.0790–0.0903`) | **`0.0229`** (`0.0225–0.0233`) |
| `Mul` | `10⁰` | `0.263` (`0.246–0.301`) | **`0.0723`** (`0.0710–0.0733`) |

Key verified feature: Under `Mul`, uniform scaling reduces `σ₄ / σ₃` by **~3.6–3.7× across every single SNR level** (e.g., median `0.263` → `0.0723` at `10⁰`, `0.0851` → `0.0229` at `10¹`).

---

## 4. Panels 1E and 1F Variance Shares at SNR `10¹` (`panelE/input_data.rds`, `panelF/input_data.rds`)

### Panel 1E (mean % observed variance by expression bin; 718 high, 718 mid, 717 low features)

| Model | Stage | High (%) | Mid (%) | Low (%) |
|---|---|---:|---:|---:|
| `∅` | Before | 97.23 | 2.71 | 0.06 |
| `Normal` (n=16) | Before | 92.08 | 6.42 | 1.50 |
| `Poisson` | Before | 96.18 | 3.63 | 0.19 |
| `NB` | Before | 96.73 | 3.14 | 0.12 |
| `Mul` | Before | 97.34 | 2.61 | 0.05 |
| `∅` | After | 25.44 | 36.11 | 38.45 |
| `Normal` (n=16) | After | 0.38 | 2.03 | **97.58** |
| `Poisson` | After | 3.20 | 6.48 | **90.32** |
| `NB` | After | 5.49 | 9.54 | **84.97** |
| `Mul` | After | 25.85 | 35.98 | 38.17 |

- Rank-plot cutoff (99.9th percentile of noiseless shares): `2.28527%` (rounds to `2.29%`).
- Low-expression feature means exceeding cutoff after scaling: `Normal` 3 features (max `4.70%`), `Poisson` 4 features (max `9.40%`), `NB` 3 features (max `8.33%`), `∅` 0 (max `0.19%`), `Mul` 0 (max `0.18%`).
- Bin construction verified on Normal seed 1: `rank` equals decreasing **noisy observed** row total rank (`Spearman r = 1` vs. noisy row sums; `r = 0.99991` vs. noiseless row sums, max rank shift = 41), divided into fixed thirds (`718 / 718 / 717`) held constant across Before and After within each run.

### Panel 1F (mean % observed variance split into Signal vs. Noise at SNR `10¹`)

**Total across bins (1F right) and omitted covariance (`100 − [Signal + Noise]`):**

| Model | Stage | Signal (%) | Noise (%) | Mean (Signal + Noise) (%) | Mean omitted cov (%) |
|---|---|---:|---:|---:|---:|
| `Normal` (n=16) | Before | 90.66 | 9.33 | 99.99 | +0.01 |
| `Poisson` | Before | 90.77 | 9.21 | 99.97 | +0.03 |
| `NB` | Before | 90.87 | 9.18 | 100.05 | −0.05 |
| `Mul` | Before | 90.82 | 9.13 | 99.95 | +0.05 |
| `Normal` (n=16) | After | 1.35 | **98.84** | 100.18 | −0.18 |
| `Poisson` | After | 10.74 | **89.43** | 100.17 | −0.17 |
| `NB` | After | 19.28 | **80.82** | 100.09 | −0.09 |
| `Mul` | After | **94.56** | **5.46** | 100.02 | −0.02 |

**By expression bin (1F left, replicate means, % observed variance):**

| Model | Stage | High Sig / Noise | Mid Sig / Noise | Low Sig / Noise |
|---|---|---:|---:|---:|
| `Normal` (n=16) | Before | 88.09 / 3.98 | 2.52 / 3.90 | 0.05 / 1.45 |
| `Poisson` | Before | 88.26 / 7.89 | 2.45 / 1.18 | 0.05 / 0.14 |
| `NB` | Before | 88.34 / 8.45 | 2.48 / 0.66 | 0.05 / 0.07 |
| `Mul` | Before | 88.30 / 8.99 | 2.47 / 0.14 | 0.05 / 0.003 |
| `Normal` (n=16) | After | 0.33 / 0.06 | 0.47 / 1.56 | 0.54 / **97.22** |
| `Poisson` | After | 2.72 / 0.48 | 3.87 / 2.61 | 4.15 / **86.34** |
| `NB` | After | 4.88 / 0.61 | 7.00 / 2.55 | 7.40 / **77.66** |
| `Mul` | After | 24.03 / 1.81 | 34.18 / 1.82 | 36.35 / 1.83 |

*(Notice: Before scaling, `Low` bin Noise already exceeds `Low` bin Signal for Normal `1.45% vs. 0.05%`, Poisson `0.14% vs. 0.05%`, and NB `0.07% vs. 0.05%`, whereas for Mul `Low` bin Noise is `0.0028% vs. 0.051%` Signal—confirming Opus 5.5's within-feature SNR diagnosis!)*

---

## 5. Why Four `Normal` Seeds (2, 16, 19, 20) Are Excluded in Panels E–F

- In `Normal` at nominal SNR `10¹`, seeds 2 (`background1016`), 16 (`background854`), 19 (`background1283`), and 20 (`marker3.39`) each had **one lowest-expression feature (rank 2,153) where all 503 entries clipped to zero** (`var = 0`), leaving `2,152` active features (`nrow(active) = 2152` vs. `2153` in `row_meta`).
- Because that removed feature has `scaled_var = NA`, `figure1_components.Rmd` (line 244, `sum(scaled_var)` without `na.rm = TRUE`) sets `scaled_var_sum = NA` for the run and excludes those 4 seeds from both Before and After in E and F.
- **No severity bias:** Comparing the 4 excluded seeds vs. the 16 retained seeds at `Normal` SNR `10¹` shows virtually identical medians in Panels B–D:
  - Panel B `W`: `2.05 × 10⁻⁴` (excl 4) vs. `2.02 × 10⁻⁴` (ret 16)
  - Panel B `H`: `0.483` (excl 4) vs. `0.485` (ret 16)
  - Panel C `W`: `8.10 × 10⁻⁵` (excl 4) vs. `9.18 × 10⁻⁵` (ret 16)
  - Panel C `H`: `0.261` (excl 4) vs. `0.258` (ret 16)
  - Panel D `σ₄ / σ₃` After: `0.905` (excl 4) vs. `0.872` (ret 16)

---

## 6. Simulation Dimensions and Noise Model Implementation Notes

- **Dimensions (noiseless seed 1):** `2,153` features × `503` samples. Feature row totals span `6.50` to `352,968` (**54,320-fold** range), while sample column totals span `76,205` to `78,378` (**1.03-fold** range).
- **Noise implementations (`R/simulation.R` at `43ce1b89a9ae1005db2f5f5bd376feecb0ec0e89`):**
  - `Mul` (`Gamma` in archive) uses `ApplyGammaNoise`: `Observed = mu * rgamma(shape = 1/dispersion, rate = 1/dispersion)` (mean `mu`, variance `dispersion * mu²`, no depth/scale shift needed).
  - `Normal` uses `ApplyNormalNoise(zero_mean = TRUE)` by default, shifting the pre-clipping location so `E[Observed | mu] = mu` holds exactly after clipping at zero (so small `mu` gets a strongly negative centre before clipping, explaining why a very low-expression row can clip completely to zero across all 503 samples).
