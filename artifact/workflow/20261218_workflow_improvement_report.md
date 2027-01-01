# Workflow Analysis and Improvement Proposal (2026-12-08 to 2026-12-18)

**Date:** 2026-12-18  
**Status:** Final (Committee-Reviewed: Claude Opus 5.5 high + Codex GPT-6.3-Astra high; 2 rounds, converged)  
**Scope:** Active Paseo chat histories across `general_dual_simplex_manuscript` (`HEAD` `3621cae4e6a611c7bb368d9f1c52640e9ca18b76`) and sibling package `general_dual_simplex` (`HEAD` `adc58ef59e44e4179b69f9d824b82913eb16ac2a`) from `2026-12-08T00:00:00Z` through `2026-12-18T04:33:25Z`.  
**Constraints observed:** Analysis only. No experiments run; no existing repository files, skills, scripts, or Paseo settings modified.

---

## Executive Summary

Across the past 10 days, the project's working pattern shifted substantially from the two-provider Claude-lead / Codex-reviewer framing in `AGENTS.md`:

- **Actual provider split:** Antigravity (`gemini-4-neon` and `gemini-4-hydrogen`) led **19 of 29 (66%)** active manuscript sessions (scientific discussion, literature surveys, Figure 2 design, lab presentation, and prose drafting); Codex (`gpt-6.2-sol`) led **9 of 29 (31%)** (data-driven figure pipelines, SVG edits, and renumbering); Claude (`claude-opus-5-5`) led **1 of 29 (3%)**, while **Opus 5.5 + Codex Astra (6.2/6.3)** supplied **58 of 65 (89%)** manuscript child review/committee agents.
- **Demonstrated friction concentrates in five areas:**
  1. **Uninstalled bundled `paseo` skill and outdated `Advisor - Codex` profile:** Paseo ships a bundled `paseo` skill documenting `provider/model` syntax and workspace inheritance, but only `paseo-committee` is installed in the agents' skill directories. Meanwhile `Advisor - Codex` still points to `gpt-6.2-sol`, leading to 22 Astra overrides (14 of 16 Astra 6.3 children mislabeled as `Advisor - Codex` without override markers) and 5 of 7 delegating Codex sessions failing their first `create_agent` call.
  2. **Unrecorded figure promotion:** Committed records (`figure/fig2/README.md`, `caption_notes_cone_draft.md`, commit `c7101d0`) still identify `figure2.svg` as the main master while the user treated `figure2-cone-draft` as the active review target, causing ambiguous initial selection in `604cca99`.
  3. **Uncommitted research prose and notes:** Before this report, the working tree held **39 `git status --short` entries** (**70 untracked files + 1 modified file** via `-uall`), including the sole manuscript prose file (`text/result/figure1.md`), `figure/fig1/caption.md`, `artifact/20261206_method.md`, and 14 literature/discussion notes.
  4. **Repeated prompt boilerplate and uneven multimodal review inputs:** Across 29 manuscript sessions, the user repeatedly re-typed committee model names, no-experiment rules, target journals, and figure-deliverable requests; Codex and Claude reviewers also inspected visual attachments differently in observed sessions.
  5. **Repeated manual Inkscape export and bounds checks:** Twelve sessions ran `inkscape --query-all` and 9 ran Pillow thumbnail checks via ad-hoc inline commands.

Applying the repository's `"DO NOT over-engineer"` guideline (`README.md:86`, written for code and extended here to workflow tooling), the committee converged on **5 P0 actions and 2 P1 additions** instead of broad script/directory proliferation, and **explicitly deferred** upgrading `GeneralDualSimplex` in manuscript `renv` (`0.38.0` -> `0.48.0`) due to a silent `(a, b) <-> (r, c)` meaning swap risk.

---

## 1. Evidence Base, Counting Method, and Limits

### Data Sources and Inclusion Criteria

- **Session enumeration:** Queried all 9 manuscript workspaces (`totalCount = 181`, `hasMore = false` per workspace) and `general_dual_simplex` workspaces using Paseo MCP `list_workspaces`, `list_agents(..., includeArchived = true, includeBackground = true, limit = 100)`, `get_agent_status`, and `get_agent_activity`.
- **Active-window filter:** Because Paseo updates `updatedAt` upon delayed closing/archiving, sessions were included only when **`createdAt >= 2026-12-08T00:00:00Z` OR `lastUserMessageAt >= 2026-12-08T00:00:00Z`**.
- **Included sessions:**
  - **Manuscript (`general_dual_simplex_manuscript`):** **29** active top-level sessions (**182** user turns; **65** child agents spawned in window). Two Dec 18 meta-sessions (`b7d3e5c4`, a history-access probe, and `6385e448`, this session) are excluded from workflow totals.
  - **Sibling package (`general_dual_simplex`):** **3** active top-level sessions (**21** user turns; **4** child agents): `cf973659` (Dec 10–14, noise/SNR theory), `7dbe871a` (Dec 11, `k`-decoupling Q&A), `b7119f0c` (Dec 14–16, `0.48.0` release).
- **Excluded delayed-archive sessions** (last user turn before Dec 8; `updatedAt >= Dec 8` solely from closing/archiving): manuscript `ca15f8d3` (Oct 29–30), `eb207478` (Dec 2–3), `8f1b204b` (Dec 4), `724abfc7` (Dec 6–7), `072dfb8c` (Dec 7); package `67820312`, `cfc59b8e`, `d09fdb9f`, `dee222e7`.

### Counting Method and Visibility Limits

- **Transcript parsing:** Full `get_agent_activity` timelines were retrieved for all 32 active top-level sessions plus sampled committee children (`9380af7f`, `b7525ff9`, `05ae0fb9`, `4a766841`). Prompt-pattern counts were computed by regex over parsed multi-line `[User]` blocks across all 29 manuscript sessions (e.g., `\bcommit\b` counts any mention of committing, including status questions as well as commands). Model and thinking-level tallies reflect Paseo's `get_agent_status` snapshot (recorded/final settings rather than tracking mid-session switches).
- **Timeline limits:** `get_agent_activity` returns a curated timeline — shell commands are truncated (~200 chars), stdout/stderr and file diffs are omitted, and pasted images appear only if saved/read from disk. Absent events in the timeline do not prove an action never happened.
- **Unchecked channels:** Local Antigravity `ConversationService` (`ListConversations`) was unavailable from the terminal sandbox (as noted in `b7d3e5c4`), and unrelated `/Vault` personal sessions were excluded by scope.

---

## 2. Empirical Interaction Patterns (2026-12-08 to 2026-12-18)

### 2.1 Quantitative Breakdown

| Metric | Manuscript (`general_dual_simplex_manuscript`) | Package (`general_dual_simplex`) |
|---|---|---|
| Active top-level sessions | 29 | 3 |
| Total `[User]` turns | 182 | 21 |
| Child agents spawned in window | 65 (22 committee pairs = 44; 20 single reviews; 1 implementer) | 4 (3 Neon reviews; 1 Sol implementer) |
| Git commits in exact UTC window | 26 | 4 (`54ce644`, `a2074f6`, `f4ed808`, `adc58ef`) |

**Top-level manuscript sessions by provider/model (29 total):**

- `antigravity/gemini-4-neon` (mostly `xhigh`): **18** (62%) — scientific discussion, literature surveys, Figure 2 design, lab WIP presentation, prose drafting, committee orchestration.
- `codex/gpt-6.2-sol` (`high`/`xhigh`): **9** (31%) — data-driven figure updates, SVG layout edits, SNR/Mul relabeling, Figure 2S, `fig3 -> fig4` renumbering.
- `antigravity/gemini-4-hydrogen` (`xhigh`): **1** (3%) — classical CA dataset exploration (`03101b4a`).
- `claude/claude-opus-5-5` (`high`): **1** (3%) — novelty & Figure 2/3 brainstorming (`9b96e580`).

**Top-level manuscript sessions by Paseo workspace:**

- `Discussion`: **11** (`9b96e580`, `9f9a1877`, `03101b4a`, `3e64e4e9`, `d4922e15`, `5daa292b`, `9809d321`, `615aec7f`, `d65b70b6`, `08892560`, `afbf3c49`)
- `Figure 2`: **7** (`91eba8ad`, `4dc55362`, `743d5f0c`, `11f5455d`, `06cc724b`, `ebcfe378`, `604cca99`)
- `Figure 1`: **4** (`5ebdfb97`, `48d2ee95`, `ca54c02d`, `46c64061`)
- `Figure 4` (formerly `Figure 3`): **4** (`f697be80`, `09980fbd`, `a6f77e21`, `01d98664`)
- `Literature Review`: **2** (`d8aa6a85`, `9cef78fc`)
- `Figure 3` (new reserved slot): **1** (`0bccb318`)

**Manuscript child agents by provider/model (65 total):**

- `claude/claude-opus-5-5` (`high`): **36** (55%) — 22 committee seats + 14 single reviews.
- `codex/gpt-6.3-astra` (`high`): **16** (25%) — 16 committee seats (Dec 15–18), all via override of `Advisor - Codex`.
- `codex/gpt-6.2-astra` (`high`): **6** (9%) — 6 committee seats (Dec 9–10), all via override of `Advisor - Codex`.
- `codex/gpt-6.2-sol` (`high`): **6** (9%) — 6 single reviews.
- `antigravity/gemini-4-hydrogen`: **1** (2%) — 1 delegated implementer (`5cf1f36a` in `d4922e15`).

**Dated quota snapshot (`2026-12-18T04:20–04:30Z`, informational only — not evidence of review fatigue):** Gemini weekly usage ~51%; Claude Pro 5-hour 18% / weekly 13%; Codex Plus 5-hour 10% / weekly 5%.

### 2.2 Five Recurring Workflow Archetypes

1. **Socratic theory & intuition building -> committee audit -> markdown summary** (`d4922e15`, `9809d321`, `d65b70b6`, `0bccb318`, `cf973659`). Multi-turn dialogues (up to 21 turns in `0bccb318`), often with pasted sketches, ending in `"Summarize our discussion into a .md file"` to seed a fresh chat.
2. **External visual draft upload -> Lead critique -> Opus + Astra committee -> external revision** (`91eba8ad`, `4dc55362`, `743d5f0c`, `11f5455d`, `5daa292b`, `615aec7f`, `604cca99`). Fifteen sessions read files from `~/.paseo/uploads/` (94 accumulated uploads). On Dec 10, the user revised `261209_figure2_draft.pdf` externally and opened three fresh sessions (`4dc55362`, `743d5f0c`, `11f5455d`) with the same 7-line prompt for clean context.
3. **Data-driven figure build/polish -> single Claude review -> visual QA -> commit** (`5ebdfb97`, `f697be80`, `09980fbd`, `48d2ee95`, `06cc724b`, `ca54c02d`, `a6f77e21`, `ebcfe378`). Led by Codex `gpt-6.2-sol`: backup branch -> R/Python + Inkscape SVG -> 600 dpi PNG + `--query-all` -> single Opus review -> 2–6 layout turns -> commit.
4. **Literature survey & manuscript prose verification** (`d8aa6a85`, `9cef78fc`, `46c64061`, `0bccb318`). Web/PDF synthesis -> `.md` + `.bib` or `text/result/*.md` -> numerical verification against `.rds` or primary PDFs -> independent review.
5. **Cross-repo package API updates** (`b7119f0c` releasing `GeneralDualSimplex 0.48.0` with `(a, b) <-> (r, c)` swap and `snr` parameter; `cf973659` aligning SNR definitions).

### 2.3 Demonstrated Friction Points vs. Precautionary Risks

#### Demonstrated Friction Points (Observed in Past 10 Days)

| ID | Finding | Verified Evidence (Observation Separate from Inference) |
|---|---|---|
| **F1** | **Uninstalled bundled `paseo` skill, `create_agent` syntax failures & mislabeled Astra reviews** | Paseo ships bundled skills at `/opt/paseo-tools/npm/lib/node_modules/@getpaseo/cli/node_modules/@getpaseo/server/dist/server/skills/` (`paseo`, `paseo-advisor`, `paseo-committee`, `paseo-handoff`, `paseo-help`, `paseo-plugin`). The local `paseo-committee/SKILL.md` copies across `~/.gemini/config/skills/`, `~/.claude/skills/`, and `~/.agents/skills/` are byte-identical (identical SHA-256) to the bundled copy, but the bundled `paseo/SKILL.md` (which documents `provider/model` at line 117, no `profile` parameter at line 115, copying `systemPrompt` at line 120, and omitting `workspaceId` at line 85) is **not installed** in any provider skill directory. **Observed failures:** 5 of 7 Codex sessions that delegated reviewers (5/9 overall; `01d98664` and `ebcfe378` did not delegate) initially used an incompatible call (`5ebdfb97`, `06cc724b`, `ca54c02d`, `a6f77e21` split `provider` and `model`; `09980fbd` passed `labels` as an array `["profile=Advisor - Claude"]` matching `AGENTS.md:101`'s literal `label profile=<name>`). **Hypothesis:** missing installation of the bundled `paseo` skill contributes to these errors (verify with one Codex launch after install). Separately, `Advisor - Codex` points to `gpt-6.2-sol`, so all 22 Astra launches (16 on `6.3`, 6 on `6.2`) overrode the profile — conflicting with `AGENTS.md:100–101` ("copy the profile settings unchanged") — and **14 of 16 Astra 6.3 child agents** carry `"profile": "Advisor - Codex"` with no override marker, misreporting which model reviewed. In package session `b7119f0c`, the absence of an Antigravity advisor profile coincided with a permission-prompt stall; the user canceled the reviewer and created `Advisor - Antigravity` and `Implementer - Codex`. |
| **F2** | **Cross-workspace child placement (observed; harm not shown)** | Five manuscript child reviewers sit in a different workspace than their parent: `08892560` (`Discussion`) placed 2 Panel 3E reviewers in `Figure 4` (formerly `Figure 3`, matching their subject), and `a6f77e21` (`Figure 4`) placed 3 Figure 2S reviewers in `Figure 1` (confounded by the Dec 17 workspace rename). `paseo/SKILL.md:85–87` specifies omitting `workspaceId` on the same host to inherit the caller workspace (cross-workspace children remain subagents). Separately, both `Tool` (`wks_fac28d65ea0e3234`, inactive since Oct 29) and `Tooling` (`wks_0dd1e98f5e36e7d3`) exist in the manuscript project. |
| **F3** | **Repetitive user prompt boilerplate** | Across 29 manuscript sessions (182 `[User]` turns): `"committee"` appeared in 23 turns (12 sessions), explicit `"Opus"`/`"Astra"` in 14 turns (12 sessions), no-experiment / no-edit / no-figure constraints in 13 turns (10 sessions), `"commit"` in 31 turns (12 sessions), target journals / biologist audience / jargon constraints in 8 turns (7 sessions), `"summarize ... .md"` in 4 turns (4 sessions), and backup requests in 3 turns (3 sessions). |
| **F4** | **Committee round variance & uneven visual inspection across providers** | `paseo-committee/SKILL.md:15` references the uninstalled `paseo` skill, bans file edits/code writing without banning experiments, and instructs unlimited convergence ("Keep going until they converge"). Across 22 manuscript committees, 12 used `send_agent_prompt` for reconciliation (including 3-round exchanges in `4dc55362`, `743d5f0c`, `5daa292b`) and 10 stopped after Round 1. In observed multimodal reviews, Claude Opus opened PDF/PNGs directly (`05ae0fb9` in `46c64061`; `9380af7f` in `604cca99`), whereas Codex Astra shelled out to `pdftotext` + `pdftoppm \| base64` (`4a766841`) or logged zero image reads (`b7525ff9` in `604cca99`). Whether Codex lacked a viewing tool or simply was not instructed to inspect PNGs is not established from the curated timeline alone. |
| **F5** | **Outdated `AGENTS.md` provider framing & workflow friction** | `AGENTS.md:3,13–21` permits flexible role assignment (so `ebcfe378` legitimately declared Reviewer role with assigned edits), but its examples ("Rules for Claude and Codex"; "Lead (usually Claude) ... Reviewer (usually Codex)") omit Antigravity and make `"the other provider"` (`AGENTS.md:103`) ambiguous when Antigravity leads. Startup checks were redirected to `>/dev/null` on repeat turns in `5ebdfb97` (L189, L196). Long silent execution turns coincided with user interruptions (`9809d321` `"What are you doing now? I takes so much time."`, `615aec7f` `"? are you stuck?"`), and lack of an analysis-first default coincided with `"Don't create any figures yet"` (`604cca99`) and `"Where is the svg and png?"` (`5ebdfb97`). Snapshot of `/sys/fs/cgroup/pids.current`: `144 / 2048` at session start (`237 / 2048` during committee execution); checked in 22/23 spawning sessions with no threshold stated. |
| **F6** | **Primary-source drift in literature review** | In `d8aa6a85`, Cohen & Rothblum (1993) was labeled an explicit tri-factorization from secondary summaries until the user uploaded full PDFs for Cohen & Rothblum (1993) and Rajkó (2006), yielding the `2026-12-08` house rule (`AGENTS.md:147–149`). |
| **F7** | **Repeated Inkscape/Pillow verification commands** | Across 29 manuscript sessions, 11 ran `inkscape --export-dpi=600`, 12 ran `inkscape --query-all`, and 9 ran Pillow thumbnail checks. Because shell commands are truncated in `get_agent_activity`, exact script duplication across sessions is inferred rather than verbatim-verified, though the repeated workflow step itself is directly observed. |
| **F8** | **Unrecorded Figure 2 promotion & ambiguous active target** | `figure/fig2/` holds three SVG variants (`figure2.svg`, `figure2-proposed.svg`, `figure2-cone-draft.svg`) plus older `panelA/`, `panelB/` (queued for user-approved deletion in `todo.md:31–33`) and `panelE/` (retaining empirical data/provenance). Every committed record (`figure/fig2/README.md:7`, last updated Dec 10; `figure/fig2/caption_notes_cone_draft.md:3`; commit `c7101d0`) still labels `figure2.svg` as the promoted master and the cone version as a comparison draft, and `artifact/decisions.md` has no entry for the cone draft. In `604cca99`, the agent read both Figure 2 PNGs before the user clarified `"The current main figure 2 is the one with cone design"`, after which both committee reviews targeted the cone draft (`artifact/handoff/20261218-0328_committee_fig1_fig2_narrative_bridge_response.md:6`). Separately, `figure/fig2/make_fig2.py` intentionally reads `figure/fig1/figure1.svg` (`figure/fig2/README.md:11`, compatibility preserved in `artifact/decisions.md:1665–1673`); `5ebdfb97`'s attempted cross-figure edit was reverted after `"only work on figure 1"`. `figure/fig2S/` has no separate R/Python imports — it runs `figure/fig4/` scripts with `--supplement` (`figure/fig2S/README.md:59–72`). |
| **F9** | **Uncommitted prose/artifacts, `decisions.md` gaps & repo size** | Pre-report working tree: `git status --short` = **39 entries** (1 modified `figure/fig1/caption.md`, 38 untracked); `git status --short -uall` = **71 entries** (**70 untracked files** + 1 modified, including **33** untracked files inside `figure/extra/backup_weighted_center/` whose Git recoverability has not been verified file-by-file, plus `text/result/figure1.md`, `artifact/20261206_method.md`, 14 `artifact/` notes/bibs, 16 committee handoff files, and 6 standalone `fig1d` files). In `artifact/decisions.md`, `"SNR"` appears in the Dec 14 Figure 2S entry and `"Multiplicative"` appears on Dec 9/10/14/17, while entries are missing for the **cone draft**, **center-of-mass shift**, and standalone entries for the **Fig 1 scree promotion** (`f314175`) and **nominal SNR relabeling** (`8361332`). Repo clutter: `artifact/` has 54 pre-report top-level files; `artifact/handoff/` has **122** files (76 from Dec 8–18; 32 committee files); `out/` is **899 MB** (130 entries); `todo.md` was last updated Nov 30. |

#### Precautionary Safeguards Surfaced by Committee (Structural Risks, Not Yet Observed Failures)

- **P-Risk 1 — Shared local working tree across all 9 Paseo workspaces:** All 9 manuscript workspaces use `isolation: local` on one checkout and one Git index. Concurrent editing or committing sessions can collide even when staging by name. *(Note: identical timestamps on `c7101d0` and `ff0f5c8` came from sequential commits in one turn of `11f5455d`, not a collision.)*
- **P-Risk 2 — Master SVG overwrite risk:** `figure/fig2/make_fig2_cone_draft.py:1097–1107` overwrites `figure2-cone-draft.svg` by default and writes `cone_draft_data.json` even when passed an alternate SVG path. Promotion must define how hand edits survive regeneration (`AGENTS.md:67–68`).
- **P-Risk 3 — Silent `(a, b) <-> (r, c)` swap risk in `GeneralDualSimplex 0.48.0`:** Manuscript `renv.lock` and installed library are `0.38.0`, simulation archives record `0.47.0` (`337174d007a9205e0fc6368ead65c7e265eae340`), and sibling source is `0.48.0` (`adc58ef59e44e4179b69f9d824b82913eb16ac2a`). Comparing `../general_dual_simplex/R/dso-scaling.R` between `0.47.0` (`337174d`, lines 19–31: `r,c` weights, `a,b` marginals) and `0.48.0` (`adc58ef`, lines 20–33: reversed), `../general_dual_simplex/README.md:110–113` and `../general_dual_simplex/.ai/decisions.md` (`2026-12-14` and `2026-12-15` entries at `adc58ef`) explicitly warn that **existing saved objects must be rebuilt**. Because `figure/fig1/simulation_helpers.R:3–14` passes archived named fields directly into installed constructors (used by Figures 2 and 4), a global `renv` upgrade could silently misinterpret archived inputs without raising an error.
- **P-Risk 4 — Text–figure synchronization at promotion:** Results prose (`text/result/figure1.md`), captions, panel labels, and verified numbers need joint verification at each figure promotion/renumbering.

---

## 3. Converged Improvement Plan (Lean Core)

All changes to Paseo profiles, user skill directories, `AGENTS.md`, system tool listings (`README.md`), or tracked/untracked repository files require user authorization before execution.

### P0 — Immediate, High-ROI Changes (5 Items)

1. **Update Paseo profiles and add cross-repo-safe `systemPrompt` (Paseo settings; requires user approval):**
   - Point `Advisor - Codex` to `codex/gpt-6.3-astra` (`high`, `auto-review`) — or add a dedicated `Advisor - Codex (Astra)` profile — while keeping `Implementer - Codex` on `gpt-6.2-sol`. This eliminates ongoing Astra overrides, fixes model-label misreporting, and removes the conflict with `AGENTS.md:100–101`.
   - Put only **cross-repo-safe** defaults in Advisor profile `systemPrompt`: *"Read-only analysis. Do not edit, create, or delete files. State which visual materials you actually opened and identify any unavailable evidence."*
   - **Keep `"do not run experiments"` OUT of global profile `systemPrompt`:** the same Advisor profiles review package commits (`../general_dual_simplex/CLAUDE.md:51`), where reviewers may need to run tests. Place the manuscript no-experiments rule in `AGENTS.md`'s prompt suffix instead.
   - **Verify before relying on `systemPrompt`:** test with one launch each across Antigravity, Claude, and Codex that `settings.systemPrompt` is honored by Paseo.
   - Clarify each profile's `notes` by task type (Advisor = read-only review/committee; Implementer = scoped code/figure edits).

2. **Install Paseo's bundled `paseo` skill into all three skill directories (user config; requires user approval):**
   - Copy or symlink `/opt/paseo-tools/npm/lib/node_modules/@getpaseo/cli/node_modules/@getpaseo/server/dist/server/skills/paseo` (and optionally `paseo-handoff` / `paseo-advisor`) into `~/.gemini/config/skills/`, `~/.claude/skills/`, and `~/.agents/skills/` — matching how `paseo-committee` is already installed.
   - **Leave bundled `paseo-committee/SKILL.md` unmodified** (avoids silent overwrite on Paseo updates). Put manuscript-specific committee exceptions in `AGENTS.md`.
   - Test with one Codex reviewer launch afterward to verify whether installing `paseo` resolves F1.

3. **Targeted `AGENTS.md` refresh (~10–12 concise lines; keep single source of truth):**
   - **Provider-neutral roles (`## Roles`, `## Agents`):** Change header to cover Antigravity, Claude, and Codex; define `"the other provider"` as any provider other than the lead's.
   - **One-line launch guardrail + model attribution (`## Agents`):** State "`provider` = `<provider>/<model>`; `labels` is a JSON object `{\"profile\": \"<name>\"}`; omit `workspaceId` on the same host unless deliberate cross-workspace placement is useful." Record the actual reviewing model name (e.g., `Opus 5.5`, `GPT-6.3-Astra`, `GPT-6.2-Sol`) in consequential review records and commit messages.
   - **Manuscript review/committee suffix & reconciliation cap (`## Agents`):** Require the prompt suffix: *"Analysis only. Do not edit files, write code, or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence."* Explicitly state the manuscript exception to bundled `paseo-committee`'s unlimited convergence loop: *"Reconcile material disagreements once (at most 2 rounds total), then report unresolved differences and minority dissent directly to the user."* Retain mandatory final `get_agent_activity` before every `archive_agent` (`AGENTS.md:111–112`) and keep `pids.current` unchanged unless the user opts to drop it.
   - **Standing manuscript defaults (4 compact bullets):** Target journals (*Nature Methods*, *Nature Communications*, *Genome Biology* — prefer intuition over avoidable math jargon); analysis-first default during discussions (no unrequested experiments, renders, or file edits); return SVG + PDF + 600 dpi PNG paths together after figure edits; emit a one-line status update before multi-figure renders or long tool chains; use a 5-heading summary outline (`Context`, `Verified Conclusions`, `Active Files`, `Open Decisions`, `Next Step`) when asked to summarize a chat to `.md`.
   - **Tiered startup & shared-checkout precaution:** Full startup (`decision-log.py -r 5`, `git log --oneline -20`) for edits, prose, or design decisions; read referenced files only for quick Q&A; never redirect startup checks to `>/dev/null`. Add one line noting that all local workspaces share one Git checkout/index (avoid concurrent committing sessions, or use worktrees for parallel figure work).
   - **Proposed dated house rule (`## House rules`):**
     > `2026-12-18: When several versions of a figure coexist, name the user-selected review target and the editable master separately before reviewing or regenerating.`

4. **Preserve uncommitted research prose and inventory the working tree (highest data-loss risk):**
   - In one dedicated pass with user authorization, inventory all 71 pre-report modified/untracked files by ownership and review coverage, commit coherent groups (`text/result/figure1.md` + `figure/fig1/caption.md`, verified `artifact/` literature notes and bibs, `artifact/20261206_method.md`, and relevant committee responses), and verify file-by-file Git recoverability before touching `figure/extra/backup_weighted_center/` or `figure/fig1/panelD/standalone/`.

5. **Record active figure promotions using existing mechanisms (no new status file):**
   - When the user picks a new main figure (e.g., Figure 2 cone draft vs. Option A1/A2), record the decision in `artifact/decisions.md` and state the active review target and editable master on line 1 of `figure/<figN>/README.md`.
   - Backfill missing `decisions.md` entries (cone draft, center-of-mass wording, Fig 1 scree promotion `f314175`, nominal SNR relabeling `8361332`), refresh stale `todo.md` (asking before deleting `panelA/`/`panelB/`), and check text–figure sync (`caption.md`, `text/result/*.md`, panel references) at promotion.

### P1 — Targeted Low-Overhead Additions (2 Items)

6. **`script/verify-svg.py` (narrowed scope):**
   - One small script running Inkscape 600 dpi PNG and PDF exports, `inkscape --query-all` **text-inside-canvas** verification, and canvas `mm` / `cm` / `in` reporting — preserving mandatory direct visual inspection of the 600 dpi PNG. Skip automatic text-to-box overlap heuristics unless an explicit box-ID convention is established.
7. **One-line PDF extraction command in `AGENTS.md` (requires user approval to add Poppler to `README.md`):**
   - Document `pdftoppm -r 150 -png <pdf> out/<name>/page` (plus `pdftotext -layout` when needed) so a lead extracts uploaded PDFs/slides once into `out/<name>/` and supplies identical text/PNG paths to both Claude and Codex reviewers.

### P2 — Optional, Deferred, or User-Choice Items

- **`script/prep-pdf.py`:** Write only if the one-line `pdftoppm` command in `AGENTS.md` is still repeatedly wrapped by hand.
- **Optional handoff-retention revision (requires user decision to amend `AGENTS.md:90–96`):** Keep the current rule until revised; if the user wants less `artifact/handoff/` growth, amend `AGENTS.md` to save one shared brief + one synthesis (recording dissent) only when cited by a commit/`decisions.md` or touching claims/formulas/figure data, leaving routine advisory checks in Paseo history.
- **Opportunistic shared-helper extraction:** Keep `figure/fig2/make_fig2.py`'s `figure1.svg` link untouched (avoid duplicate drifting geometry); move genuinely shared R/layout helpers (`simulation_helpers.R`, `assemble_layout.py`) only when another substantive edit touches those figures.
- **Optional repo/Paseo housekeeping (ask user):** Archive duplicate `Tool` workspace (`wks_fac28d65ea0e3234`); separate `presentation/` from `figure/extra/`; decide whether to rename `figure/fig2S/` to match Figure 4; inspect `du -sh out/*` before manual cleanup of old Oct/Nov scratch folders (899 MB); propose updating `../general_dual_simplex/CLAUDE.md` to match the new `Advisor - Antigravity` and `Implementer - Codex` profiles (read-only proposal for sibling repo).
- **Explicitly deferred — `GeneralDualSimplex` `renv` upgrade (`0.38.0 -> 0.48.0`):** Do **not** upgrade globally as routine housekeeping. Treat migration as a separate, user-authorized reproducibility task per figure when its data are next regenerated, with before/after numerical diff and cross-provider review.

### Considered and Rejected (Per `README.md:86` Simplicity Principle)

| Draft Idea | Reason Rejected by Committee |
|---|---|
| `figure/STATUS.md` | Duplicates figure READMEs and `decisions.md`; goes stale identically if promotion decisions go unrecorded. |
| `script/repo-status.py` | Duplicates two existing startup commands (`decision-log.py`, `git log`/`git status`). |
| `script/check-bib.py` | Only 2 literature sessions in 10 days; adds unlisted Pandoc dependency for low frequency. |
| `script/clean-out.py` | `out/` is git-ignored; `du -sh out/*` plus explicit user approval suffices. |
| `manuscript-figure` & `session-handoff` skills | Duplicate `AGENTS.md` Figures rules and bundled `paseo-handoff`; a 5-heading outline in `AGENTS.md` is simpler. |
| Wholesale `artifact/` subdirectories | Conflicts with `"Never rename old files"` and risks breaking historical links in `decisions.md`. |
| `backup/*` branches -> git tags | No demonstrated pain from existing backup branches. |
| Arbitrary 75% `pids.current` threshold | Origin of the cgroup check is unrecorded; keep existing rule unless user drops it. |
| Restricting committees via quota rule | Agent counts alone do not measure review value; `AGENTS.md` already requires only one fresh cross-provider reviewer (committees are optional/user-requested). |

---

## 4. Committee Review and Convergence Summary

**Committee members:** Claude Opus 5.5 (`high`, `bc04de74`, `Advisor - Claude`) and Codex GPT-6.3-Astra (`high`, `dbbfb38f`, `Advisor - Codex` with user-requested override). Both ran strictly read-only with no edits and no experiments, and were archived after reading final `get_agent_activity` outputs.

### Key Independent Catches in Round 1

- **Opus 5.5** discovered Paseo's uninstalled bundled skills (`paseo`, `paseo-handoff`, `paseo-advisor`, `paseo-help`) at `/opt/paseo-tools/.../dist/server/skills/`, identified the 14/16 mislabeled Astra 6.3 child agents, flagged `profile.systemPrompt` as a high-leverage configuration surface, refined the `decisions.md` gap list, and elevated uncommitted prose preservation to P0.
- **Astra 6.3** identified the silent `(a, b) <-> (r, c)` meaning-swap risk blocking an unverified `renv` `0.48.0` upgrade (verifying `R/dso-scaling.R` at `337174d` vs `adc58ef` and `figure/fig1/simulation_helpers.R:3–14`), corrected the package commit count (4, not 2), refined the Codex launch count (`5/7` delegating sessions), verified `git status --short -uall` (71 pre-report entries; 33 in `backup_weighted_center/`), caught `make_fig2_cone_draft.py:1097–1107`'s overwrite behavior, and proposed the `2026-12-18` multi-version figure house rule.
- **Both independently** recommended cutting ~30 proposed items down to ~6 lean P0/P1 changes, dropping `STATUS.md`, narrowing `verify-svg.py`, fixing causal wording per the `2026-10-29` house rule, removing the false `"zero new dependencies"` claim (Poppler/Pandoc unlisted in `README.md`), and flagging the shared local working tree across all 9 Paseo workspaces.

### Round 2 Convergence on Four Divergent Points

1. **Bundled `paseo` skill + `systemPrompt` vs. patching `paseo-committee`:** Converged. Astra verified the bundled `paseo/SKILL.md` and withdrew patching `paseo-committee`. Both endorsed installing bundled `paseo`, leaving `paseo-committee` untouched, keeping mandatory `get_agent_activity` before archiving, and adopting Astra's visual-disclosure + single-reconciliation + minority-dissent wording. Opus added a key refinement adopted here: keep `"no experiments"` in manuscript `AGENTS.md` (not global Advisor `systemPrompt`) so sibling package reviewers can still run tests, and verify provider `systemPrompt` support before relying on it.
2. **`prep-pdf.py` (Cut vs. P2):** Converged. Use a one-line `pdftoppm` command in `AGENTS.md` now (once Poppler is approved in `README.md`); defer `prep-pdf.py` to P2 only if hand-wrapped extraction recurs.
3. **Handoff retention & committee scope:** Converged. Keep `AGENTS.md:90–96` unchanged until explicitly revised by the user (offer the claim/data/cited-only revision as an option). Opus withdrew quota-based committee restrictions; both note `AGENTS.md` requires only one fresh cross-provider reviewer while committees remain user-requested/hard-planning tools, leaving committee second-member marginal value as an open empirical question.
4. **Workspace placement (F2) & Fig 1/2 coupling:** Converged. Report the 5 cross-workspace placements neutrally without alleging error; keep `make_fig2.py`'s `figure1.svg` link intact and treat shared R/layout helper extraction as strictly opportunistic P2.

---

## 5. Decisions Needed From You Before Applying Anything

1. **Paseo config (external to repo):** Approve (a) updating `Advisor - Codex` to `codex/gpt-6.3-astra` (or adding a separate Astra profile), (b) installing Paseo's bundled `paseo` skill into `~/.gemini/config/skills/`, `~/.claude/skills/`, and `~/.agents/skills/`, and (c) adding cross-repo-safe read-only + visual-disclosure text to Advisor profile `systemPrompt` (after a 1-launch test per provider)?
2. **Uncommitted working tree (P0):** Ready to run a dedicated inventory-and-commit pass for `text/result/figure1.md`, `figure/fig1/caption.md`, `artifact/20261206_method.md`, and the 14 untracked `artifact/` literature/discussion notes?
3. **`AGENTS.md` + `README.md` updates:** Approve the ~10–12 line `AGENTS.md` refresh (including the `2026-12-18` multi-version figure house rule) and listing Poppler (`pdftoppm`/`pdftotext`) as an approved system tool in `README.md`?
4. **Handoff policy (`AGENTS.md:90–96`):** Keep saving every delegated task in `artifact/handoff/`, or revise so durable handoffs (one shared brief + one synthesis preserving dissent) are saved only for claim/formula/figure-data reviews and committed decisions?
5. **Optional follow-ups:** Should we build the narrowed `script/verify-svg.py` (P1), archive the duplicate `Tool` workspace, and inspect the 22 past committees to measure how often the second member caught a material issue the first missed?
