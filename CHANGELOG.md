# Changelog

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
