# Review: Repository Structure Audit & Git-Hygiene Improvement Plan

Repo: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
Workspace ID: `wks_0dd1e98f5e36e7d3`
Snapshot: `2026-12-26 15:15Z`, `HEAD` `652e424e9c6acebfe66903237a25860f07e512ee` (`main`, 167 commits).

Please review the updated repository audit and proposed structural plan below. Independently verify the key numbers, dependencies, and assumptions against the repository (including `.gitignore`, `README.md`, `AGENTS.md`, `book.yaml`, `figure/figures.md`, `todo.md`, `artifact/20261218_workflow_improvement_report.md`, and sibling `../general_dual_simplex_experiment/.gitignore` as read-only reference).

---

## 1. Updated Audit Report (2026-12-26 15:15Z Re-Scan)

### A. Untracked & unignored exposure (`143.83 MiB`, 298 files — up from `109.29 MiB` / 270 files at `02:32Z`)

Continued Figure 5 work between `02:32Z` and `07:33Z` added **+34.54 MiB** of untracked files inside `artifact/`, dominated by self-contained knitted HTML reports:

- `artifact/20261224_fig5_tcga_hnsc/`: `98.61 MiB` (`209` files; up from `92.54 MiB` / `188` files).
- `artifact/20261225_fig5_dream/`: `36.52 MiB` (`43` files; up from `8.09 MiB` / `41` files; one new report `261226_DREAM-benchmark_distance-filter.html` is `28.39 MiB`).
- Breakdown of those two Figure 5 folders (`135.13 MiB`, `252` files):
  - `19` `.html` files = `116.21 MiB` (86.0%)
  - `26` `.png` files = `10.87 MiB` (8.0%)
  - `137` `.csv` files = `7.32 MiB` (`13` CSVs `> 100 KiB` = `5.85 MiB`; `124` CSVs `<= 100 KiB` = `1.47 MiB`)
  - Sources & plans (`19` `.Rmd` `0.51 MiB`, `47` `.R` `0.13 MiB`, `2` `.txt` `0.06 MiB`, `2` `.md` `0.03 MiB`) = `0.73 MiB` (0.5%)
- `figure/fig1/figure1_alt1A.{svg,pdf,png}`: `7.26 MiB` (`3` files — pre-2026-12-24 main Fig 1, already in Git at `HEAD` `652e424`).
- Legitimate untracked manuscript/record work (`1.45 MiB`, 43 files): `figure/fig4/` (`1.26 MiB`, 10 files), `artifact/handoff/` (`0.10 MiB`, 25 files), `artifact/20261223_expression_landa_unbalanced.{R,csv,md}` (`0.04 MiB`), three Fig 5 summary `.md` notes (`0.04 MiB`), `text/result/figure4_draft.md` and `text/result/figure5_TCGA_draft.md` (`0.01 MiB`).

### B. Tracked working tree (`63.77 MiB`, 502 files; `59.81 MiB` in 72 files `> 100 KiB`)

- **Root compiled manuscript PDFs (`7.07 MiB` tracked; `18.13 MiB` on disk in `.git` across 6 commits):** `GDS_paper.pdf` (`4.03 MiB`, output of `book.yaml`) and obsolete `combined.pdf` (`3.04 MiB`).
- **In-tree backup folder & superseded Figure 2 drafts (`~16.6 MiB` tracked):**
  - `figure/fig2/backup_20261218/` (`14 MiB`, 45 files; preserved in commit `3a434f8` and `backup/figure2-*`). **Live code dependency:** `figure/fig2/panelD/project_arbitrary.R` reads `figure/fig2/backup_20261218/panelC/`.
  - Superseded `figure/fig2/figure2_{AB_draft,AB_proposed,A_simple,B_simple,C_simple}.*` (`~2.6 MiB`, 14 files; noted superseded in `figure/fig2/figure2_sources.md`).
- **External / reference PDFs (`4.99 MiB` tracked):** `figure/fig1/reference/artwork-guide.pdf` (`2.38 MiB`, copyrighted NRJ guide, byte-identical SHA-256 `64c1cfc2…` to ignored `data/NRJs-guide-to-preparing-final-artwork.pdf` and `/data/NRJs-guide-to-preparing-final-artwork.pdf`), `figure/fig1/reference/261207_figure1_outline_long.pdf` (`2.33 MiB`), and `figure/fig3/reference/261207_figure3_outline_long.pdf` (`0.28 MiB`).
- **Derived figure exports & intermediate panel SVGs:** tracked `figure/**/*.png` (`16.01 MiB`, 29 files), `figure/**/*.pdf` (`5.44 MiB` excluding the 3 reference PDFs), and `figure/**/generated/*.svg` (`~5.1 MiB`). Across `main` history, `.png` and `.pdf` alone contribute `>140 MiB` on disk in `.git`.
- **Figure 1E size outliers:** `figure/fig1/panelE/input_data.rds` (`4.07 MiB`, 430,592 rows; `46.79 MiB` across 8 versions in `.git`, vs. `1–40 KiB` for all other 13 `.rds` files) and `figure/fig1/panelE/generated/rank.svg` (`3.12 MiB`, 21,532 `<circle>` nodes embedded in `figure/fig1/figure1.svg`, `4.54 MiB` / 25,561 circles). One working-tree edit currently produces a `22,620`-line diff in `figure1.svg` and `21,544`-line diff in `panelE/generated/rank.svg`.
- **Presentation figures:** `figure/extra/` (`~2.8 MiB`, mostly 12 PNGs for lab slides).

### C. `.git/` bloat, path coupling, and local storage

- **`.git/` is `469 MiB`** (`468.14 MiB` across `3,170` loose objects, **`0` packfiles**). `main` holds `454.89 MiB` of the `459.25 MiB` total blob disk size; the 7 `backup/*` branches add only `~4.4 MiB`. Uncompressed `main` blobs are `99%` figure/report/data artifacts (`403 MiB` `.svg`, `194 MiB` `.png`, `110 MiB` `.pdf`, `90 MiB` `.rds`, `52 MiB` `.html`, `31 MiB` `.csv`) vs. `~9 MiB` for all code/prose/notes/configs combined.
- **Hardcoded path coupling in Figure 5:** `95` files reference `artifact/20261224_fig5_tcga_hnsc` or `artifact/20261225_fig5_dream` (`59` in TCGA dir, `23` in DREAM dir, `8` in `artifact/handoff/`, `3` summary `.md` files, `1` in `text/result/figure5_TCGA_draft.md`, `1` in `todo.md`).
- **Three external data paths:** Figure 5 scripts read from `~/data/`, Figures 1–3 read from `/data/` and repo `data/`; `README.md` documents only `data/` and `/data/`. Also, two scratch R scripts (`explore.R`, `odd_one.R`) were written inside ignored `out/261226_CPTAC-HNSC_k12/`.
- **Already gitignored (local disk only):** `out/` (`5.1 GiB`), `data/` (`1.8 GiB`), `renv/library/` (`13 MiB`).

---

## 2. Proposed Structural Plan

1. **Immediate low-risk hygiene (safe even while Figure 5 exploration continues):**
   - Expand `.gitignore` (modeled on `../general_dual_simplex_experiment/.gitignore`) to ignore: `*.html`, `*_files/`, `*_cache/`, `.knit.md`, `*.utf8.md`, `/GDS_paper.pdf`, `/combined.pdf`, LaTeX build files (`*.aux`, `*.log`, `*.toc`, `*.fls`, `*.fdb_latexmk`, `*.synctex.gz`), R local files (`.Renviron`, `*.Rproj`, `.Ruserdata`, `.Rapp.history`), `/reference/*` (`!/reference/README.md`), `figure/**/generated/`, and analysis diagnostic PNGs / `out/` subdirs.
   - Immediately blocks the `116.21 MiB` of HTML reports (and future renders) without breaking any active Figure 5 paths.

2. **Exploratory analysis home (two options to weigh):**
   - **Option A (Dedicated `analysis/` in this repo):** Keep `artifact/` strictly for lightweight text notes, `.bib`, `decisions.md`, and `handoff/`. Place exploratory code (`.R`, `.Rmd`, `00_plan.md`) in `analysis/<topic>/`, write intermediate tables/PNGs/RDS caches to `out/<topic>/` (or gitignored `analysis/<topic>/out/`), and export rendered HTML reports to `/exports/general_dual_simplex_manuscript/` (Box sync, matching `../general_dual_simplex_experiment`). Either migrate `artifact/20261224_fig5_*` once Fig 5 pauses (updating hardcoded paths) or keep those two folders in place with `.gitignore` rules for `artifact/*/*.html` and `artifact/*/*.png` and start `analysis/` for new work.
   - **Option B (Separate experiments repo / unfreeze or create one):** Move heavy exploratory analyses (`fig5_tcga_hnsc`, `fig5_dream`, future simulations in `todo.md`) out of the manuscript repo entirely, leaving only curated figure-extraction scripts and final summaries in this repo.

3. **Tracked cleanup (requires user approval per `AGENTS.md`):**
   - Point `book.yaml` `output-file:` to `out/GDS_paper.pdf`; remove tracked `GDS_paper.pdf` and obsolete `combined.pdf`.
   - Remove `figure/fig1/reference/artwork-guide.pdf` (update `README.md`/`AGENTS.md` to reference `data/NRJs-guide-to-preparing-final-artwork.pdf` or ignored `reference/`); move the two `261207_*_outline_long.pdf` sketches to ignored `reference/`.
   - Migrate the two CSV inputs read by `figure/fig2/panelD/project_arbitrary.R` out of `figure/fig2/backup_20261218/panelC/` into `figure/fig2/panelD/`, then delete tracked `figure/fig2/backup_20261218/`, superseded `figure/fig2/figure2_{AB_draft,AB_proposed,*_simple}.*`, and move untracked `figure/fig1/figure1_alt1A.*` to `out/` (or delete, since it is at `HEAD`).

4. **Derived figure renders (`PDF` / `PNG`) & Figure 1E optimization:**
   - **Option 4A:** Ignore all `figure/**/*.pdf` and `figure/**/*.png`; add a small export script (`script/export-figures.sh`) to rebuild them before `pandoc -d book.yaml` or submission.
   - **Option 4B (currently favored by Lead):** Ignore `figure/**/*.pdf` and `figure/**/generated/*.svg`, but keep active `figureN.png` tracked (updated at review milestones, so `figure/figures.md` and phone/GitHub previews keep working).
   - **Next Fig 1 edit:** Trim `figure/fig1/panelE/input_data.rds` to plotted data only and subsample/rasterize only the 21,532-circle scatter layer in `panelE` while keeping axes/text vector.

5. **`.git/` maintenance (no history rewrite):**
   - Run non-destructive `git gc --aggressive` to pack the 3,170 loose objects without altering commit SHAs cited in `artifact/decisions.md` and `figure/*/README.md`.
   - Avoid `git filter-repo` now; create a clean submission export at journal submission if needed.

---

## 3. Review Questions for Astra

Please critique both the audit and the proposed plan, ordered by severity:

1. **Accuracy & blind spots:** Did our audit miss any git-unsuitable files, hidden dependencies, broken links, or workflow breakages (e.g., `book.yaml` / `figure/figures.md`, `AGENTS.md` rules requiring SVG+PDF+PNG deliverables or `"never rename old files"`, active `todo.md` items, `renv.lock`, or `figure/fig1/figure1_components.Rmd` / `render_plots.R` / `assemble_layout.py` expectations around `generated/*.svg`)?
2. **Figure 5 & repo boundary (Option A vs. Option B, and migration timing):** Given that Figure 5 exploration is active and 95 files reference `artifact/20261224_fig5_*`, what is the cleanest, least-overengineered way to separate exploratory R/Rmd/CSV/HTML work from `artifact/` without breaking ongoing work or provenance? Should small summary CSVs (`<=100 KiB`, 124 files = `1.47 MiB`) be tracked or ignored?
3. **Derived figure files (`Option 4A` vs. `Option 4B` vs. keeping PDFs):** Does ignoring `figure/**/generated/*.svg` or `figure/**/*.pdf` conflict with `AGENTS.md` (which asks to return SVG, PDF, and 600 dpi PNG paths together), hand-edited SVG masters, or cross-provider visual reviews? What policy gives the best Git hygiene with the least workflow friction?
4. **Over-engineering / sequencing check:** Applying `README.md`'s simplicity principle, what should be cut or simplified, and what exact phased execution order minimizes risk given the 39 currently modified tracked files in the working tree?
5. **`.git/` packing & history:** Is `git gc --aggressive` safe and sufficient (including any push/remote impact), or are there caveats (e.g., `gc --aggressive` memory/CPU on 469 MiB of loose objects, or remote `origin` size)?

Keep the review concise (under ~800 words), concrete, and cite exact file paths/lines.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
