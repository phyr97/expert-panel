# Changelog

## v0.1.4 (2026-05-13)

### Features
- **Schema v2 for `run-meta.json`.** Adds `schema_version`, `started_at_unix`, `ended_at_unix`, `wall_clock_seconds`, `quality_rating` (1-5), `accepted` (`yes` / `modified` / `no` / `pending`), `rating_note`, plus run-time fields `diversity_score_r1` and `r2_skipped`. Older entries in `metrics.jsonl` remain valid but lack these fields; downstream tooling should treat missing fields as `null`. The file is overwritten on every update, never appended to.
- **Post-run rating.** After the terminal summary, the skill now asks two questions via `AskUserQuestion`: usefulness (1-5) and what happened to the recommendation (yes / modified / no / pending). Result lands in `run-meta.json` and gets picked up by the Stop hook. Lets the metrics file capture outcome data — the missing piece for "is the recommendation actually useful, not just generated".
- **Adaptive Break R2 (default on).** When `rounds >= 2`, the diversity check now always runs (~3k tokens, was previously only on `--monitor-diversity`). If the score is >= 8, Round 2 is skipped entirely — Liang et al. EMNLP 2024 show that further debate often homogenizes already-diverse R1 outputs. Saves ~20-30k tokens on convergent problems. Override with `--no-adaptive-break`. The `--monitor-diversity` flag now controls only the R1-retry on low scores (< 6), not the diversity check itself.

### Notes
- The Adaptive Break change makes the diversity-judge a fixed cost of `standard`-mode at 2 rounds (~+3k tokens), but most runs will recover that and more from the saved R2.
- `cost-estimator.md` updated with the new formula.
- `output-format.md` Metadata block updated with the new fields.

## v0.1.3 (2026-05-13)

### Fixes
- `scripts/append-metrics.sh` is now idempotent. Previously the Stop hook re-appended the latest `run-meta.json` on every session-end event, even sessions that never invoked `/ideate`. Result: `metrics.jsonl` had 1251 lines for only 3 unique runs. Fix: skip if `run_id` matches the last line in `metrics.jsonl`.
- Verbalized Sampling in `ep-persona` was implemented as "generate N internally, output the most divergent" — that is Best-of-N selection with a divergence preference, NOT Verbalized Sampling. Best-of-N still collapses to a mode. The Round 1 persona prompt and `agents/ep-persona.md` now require explicit verbalization of the candidate set with probabilities and weighted-random sampling, per arXiv 2510.01171 (reported ~1.6-2.1× diversity gain in creative tasks). The sampling result is rendered as a `## Sampling` block at the top of the output file so the orchestrator can verify the mechanism ran. Round 2 is unchanged (reactive, not divergent).

## v0.1.2 (2026-05-13)

### Fixes
- `/expert-panel:ideate` is executable again. v0.1.1 split the workflow across `commands/ideate.md` (stub) and `skills/expert-panel/SKILL.md` (workflow body). The stub used an undocumented `$plugin:skill` delegation syntax that triggered a Skill-tool call, but the skill had `disable-model-invocation: true`, which blocks ALL Skill-tool invocations (verified against superpowers/5.1.0 RELEASE-NOTES). End result: `/ideate` aborted immediately on every call.

### Refactor
- Consolidated to the standard plugin pattern: skill IS the slash command (matches elixir-phoenix and superpowers conventions). Removed `commands/ideate.md` stub. Renamed `skills/expert-panel/` to `skills/ideate/` with `name: ideate` so it dispatches as `/expert-panel:ideate` (no breaking change for users). `disable-model-invocation: true` is back — safe now because user-typed slash invocation bypasses the Skill tool, while model-driven Skill-tool calls remain blocked.

### Notes
- The `description` is now informative (so the model can suggest `/expert-panel:ideate`) rather than defensive ("do not auto-activate") — defensive role is now played by the flag.

## v0.1.1 (2026-04-17)

### Fixes
- All agents can now write their output files (Write tool was missing from every agent's tools list; ep-planner had empty tools)
- Removed inline-bash env-var check from commands/ideate.md that tripped Claude Code permission checks

## v0.1.0 (2026-04-13)

Initial release.

### Features
- `/ideate` command with structured multi-agent panel
- 4 mode presets (quick, standard, thorough, max)
- 8 individual quality levers (step-back, interactive, verify, monitor-diversity, elo, evolve, plan, debate)
- Default subagent mode + experimental teams-mode fallback
- Metrics capture to ~/.claude/ideate/metrics.jsonl
- --estimate and --max-tokens cost controls
- Persistent reports at ~/.claude/ideate/*.md

### Known limitations
- Model heterogeneity limited to Claude family
- Cost estimator is best-effort (no live token counting)
- Teams mode is experimental, depends on Claude Code env var

### Not yet smoke-tested
- MVP end-to-end run (Task 15 in implementation plan)
- Metrics capture during a real run (Task 18)
- --estimate dry-run (Task 19)
- --max-tokens cap (Task 20)
- Each optional lever (Tasks 21-28)
- Each mode preset (Task 29)
- Combined final smoke tests (Task 31)

Run smoke tests via: `claude --plugin-dir /Users/mats/projects/private/plugins/expert-panel` followed by `/ideate` invocations per the implementation plan.
