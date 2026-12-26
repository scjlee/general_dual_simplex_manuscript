# Review Response: Repository Structure Audit & Git-Hygiene Improvement Plan

Reviewer: **Advisor - Astra 6.3** (`codex/gpt-6.3-astra`, `high`, agent `52e408b4-3dcd-4878-b186-d950b9477a2f`)
Date: `2026-12-26`
Brief: `artifact/handoff/20261226-1520_astra_repo_structure_review.md`

---

**Approve Option A for new analyses, retain active figure exports, and use ordinary `git gc`. Reject the cleanup plan as written.** I found two material data-loss risks and several stale assumptions.

## 1. Audit accuracy and blind spots — critical

Independent inspection at manuscript commit `652e424e9c6acebfe66903237a25860f07e512ee`, including the current uncommitted working tree:

| Measurement | Independently verified |
|---|---:|
| Tracked files | 502 / 63.77 MiB |
| Modified tracked / staged | 39 / 0 |
| Untracked, unignored | 299 / 143.84 MiB |
| Figure 5 HTML | 19 / 116.21 MiB |
| Figure 5 small CSVs | 124 / 1.47 MiB |
| Generated panel SVGs | **32 / 6.84 MiB** |
| Loose Git objects | 3,170 / 468.14 MiB |
| Packfiles | 0 |

Sources are `git status`, `git ls-files`, `du -bc`, `git count-objects -vH` and `git rev-list --disk-usage`. The additional untracked file is this handoff. Generated SVGs exceed the audit estimate.

**Do not remove `figure1_alt1A.*`.** All three file hashes differ from their corresponding `HEAD` files. None occurs among blobs reachable from local refs. For example, `figure/fig1/figure1_alt1A.svg:910` says “W (profiles)” where `HEAD:figure/fig1/figure1.svg:910` says “W”. The alternative remains documented at `figure/fig1/README.md:8–9`. `AGENTS.md:34` prohibits moving or deleting others’ untracked files.

**Figure 5 evidence is already disappearing from Git's view.** `text/result/figure5_TCGA_draft.md:43–49,59` cites untracked HTML and ignored logs. Beyond the two CPTAC scripts identified, `out/20261226_fig5_claim/` contains `match.R`, `fc.R`, `tcell.R` and `tcell_sc.R`. Preserve relevant scripts and claim-supporting results before cleanup.

Other corrections:

- `todo.md:23–25,82–84` is stale. Standalone Figure 1D files are tracked. `renv.lock:315–318` already records 0.49.0 at HEAD, committed in `adeb3e06716eac5a5a698c84ac681346213cb0fe`. The installed version matches, and sibling checkout `69f2b577787720e0595f7cd17d2318c22e84a67e` has clean `R/` and `src/`.
- `book.yaml:2–9` excludes both new drafts. `figure/figures.md:17–24,40–42` has an outdated Figure 2 caption, includes 2S and omits Figure 4.
- Figure 2 backup matches commit `3a434f8eba7fca2a5d2e31ce939b04efd6a75ea5`. Preserve both CSVs **and provenance** (`panelD/project_arbitrary.R:7–9`, `figure2_sources.md:5–15`). Reconcile `todo.md:39–49` before removing drafts.

## 2. Figure 5 boundary — high priority

Choose **A, prospectively**. Leave existing folders intact. Start new work under `analysis/<topic>/`, with disposable outputs under `out/<topic>/`. The sibling pilot is frozen (`README.md:10`, `AGENTS.md:9`).

I reproduced 95 folder-name references excluding this handoff. All 19 Rmds also contain absolute workspace paths. `artifact/20261224_fig5_tcga_hnsc/261226_TCGA-HNSC_common-genes-splits.Rmd:23–42,175` depends on other reports’ caches, split assignments and `common_overview.csv`.

Track curated, reproducible aggregate CSVs regardless of size. Exclude sample-level exports pending redistribution review. Even `dropped_tumours.csv` contains barcodes, while `sample_meta.csv` contains clinical attributes. Document how to regenerate required excluded inputs.

The proposed `/exports/general_dual_simplex_manuscript/` directory does not currently exist. Verify storage and access before relying on it.

## 3. Figure policy — high priority

**Keep active SVG, PDF and PNG trios tracked at review milestones.** The four tracked active PDFs total only 3.33 MiB. `AGENTS.md:19–23,30` requires delivery and review, without mandating Git tracking. Existing README links and `figure/figures.md:5,17,28,40` justify retaining exports.

Keep generated SVGs for now. Figure 1 regeneration reads an external simulation archive and rewrites panel data and provenance (`figure1_components.Rmd:73–77,481–485`). Its assembler consumes generated SVGs (`assemble_layout.py:216–241`). Figure 3 and 2S have the same assembly dependency (`figure/fig3/assemble.py:123–141`).

**Defer Figure 1E optimization.** Points represent rank means, with extrema ribbons and a quantile cutoff (`figure1_components.Rmd:277–338`). Subsampling changes displayed evidence. Rasterization needs artwork review (`README.md:47`) and independent review under `AGENTS.md:29`.

## 4. Execution order

1. Inventory ownership, preserve unique work and secure cited evidence.
2. Add narrowly scoped report/cache ignores and R/LaTeX housekeeping. Avoid blanket figure, CSV and log exclusions. [Git ignores do not affect tracked files](https://git-scm.com/docs/gitignore).
3. Review and commit coherent groups by name, coordinating the shared index.
4. With approval, retire compiled manuscript PDFs, ensure `out/` exists before building, and update reference links. All three guide copies have matching SHA-256.
5. Migrate Figure 2 dependencies and verify recoverability before separately approved deletion. Preserve historical handoffs (`AGENTS.md:27,34–35`).

Skip new export automation, repository splitting and wholesale migration.

## 5. Git maintenance

Run ordinary `git gc` during an idle period after preservation. Aggressive packing increases CPU, memory pressure and runtime with uncertain additional savings. GC can expire reflogs and prune unreachable objects. Avoid immediate pruning. [Git GC documentation](https://git-scm.com/docs/git-gc/2.43.0).

Reachable commit IDs remain unchanged. Local packing neither pushes nor reduces remote storage. Keep history intact.

**Evidence limits:** No visual materials were opened. I inspected SVG source text, hashes, scripts and Git metadata. Remote size, Box synchronization, redistribution permissions and historical untracked growth remain unverified. No files changed, builds run or experiments performed.
