# Changelog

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
