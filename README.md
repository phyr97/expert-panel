# expert-panel

A Claude Code plugin that turns any open decision or ideation question into a defensible recommendation by running a structured multi-agent panel: dynamic personas + devil's advocate + synthesizer.

## Why

A single-shot LLM answer is a single-perspective answer. The research (Chen et al. 2025, MindStudio, Google Co-Scientist, MAD, etc.) shows that multi-perspective panels with heterogeneous proposers, a critic, and an explicit synthesizer produce measurably better ideation and decision support, especially when the problem is unclear or has competing constraints.

## Installation

### Local development

```bash
claude --plugin-dir /Users/mats/projects/private/plugins/expert-panel
```

Use `/reload-plugins` inside a session after edits.

### Recommended: permissions

Claude Code has known issues with bypass-permissions for subagents ([#29110](https://github.com/anthropics/claude-code/issues/29110), [#24073](https://github.com/anthropics/claude-code/issues/24073)). Add to `~/.claude/settings.json`:

```json
{
  "permissions": {
    "allow": ["WebSearch", "WebFetch", "Read", "Grep"]
  }
}
```

This ensures the critic can verify factual claims when `--verify` is active.

## Usage

### Basic

```
/ideate "should we use Redis or Memcached as session store"
```

Runs the default `standard` mode: 4 proposers, 2 rounds, critic, synthesizer.

### Modes (presets)

| Mode | Activates | Relative cost |
|---|---|---|
| `--mode quick` | 3 proposers, 1 round | ~0.7x |
| `--mode standard` (default) | 4 proposers, 2 rounds | 1.0x |
| `--mode thorough` | + step-back, verify, monitor-diversity | ~1.6x |
| `--mode max` | + elo, evolve | ~3-4x |

### Individual levers

| Flag | Effect | Evidence |
|---|---|---|
| `--step-back` | Abstraction pre-phase before Round 1 | Zheng et al. arXiv 2310.06117 |
| `--interactive` | Pause after Round 1 for user direction | Review arXiv 2503.00946 |
| `--verify` | Critic uses CoVe for factual verification | Dhuliawala et al. ACL 2024 |
| `--monitor-diversity` | LLM-as-judge diversity check, auto-retry | Moon et al. 2025 |
| `--elo` | Pairwise Elo tournament synthesis | Google Co-Scientist |
| `--evolve` | Mutate top-2 proposals with cross-pollination | Google Co-Scientist |
| `--plan` | Add rough implementation plan after synthesis | (scope extension) |
| `--debate` | Teams mode instead of subagents (experimental) | Anthropic Teams docs |

### Configuration

| Flag | Default | Range | Effect |
|---|---|---|---|
| `--rounds N` | 2 | 1-3 | Max rounds of proposer iteration |
| `--agents N` | 4 | 3-5 | Number of proposer personas |
| `--max-tokens N` | none | any | Best-effort token cap |
| `--estimate` | off | flag | Dry-run with token breakdown |

## Output

### Terminal

A concise summary: top recommendation, 2-3 alternatives with their conditions, top 3 risks, plus the path to the full report.

### Markdown report

`~/.claude/ideate/YYYY-MM-DD-HHmm-<slug>.md` contains the full synthesis, persona-generation rationale, aggregated arguments, critique highlights, and optional plan/evolution/elo sections.

### Metrics

`~/.claude/ideate/metrics.jsonl` appends one JSON line per run with mode, flags, personas, duration, token estimate. Useful for long-term analysis and tuning.

## Architecture

Single Skill (`skills/expert-panel/SKILL.md`) orchestrating subagents from `agents/`:

- `ep-persona`: proposer (spawned once per persona per round)
- `ep-critic`: devil's advocate (steelman or CoVe)
- `ep-synthesizer`: recommendation + alternatives (one-shot or Elo)
- `ep-abstracter`: optional, step-back pre-phase
- `ep-evolver`: optional, mutate top proposals
- `ep-planner`: optional, rough plan

References in `skills/expert-panel/references/` contain persona heuristics, prompt templates, output format, and cost estimator.

Design doc: see `/Users/mats/projects/private/moindev/ai-ideation/DESIGN.md`.

## Limitations

1. Model heterogeneity limited to sonnet/opus within Claude. No Cross-Vendor in V1 (GPT/Gemini).
2. No temperature control per subagent. Diversity enforced via prompt (Verbalized Sampling).
3. Teams mode is experimental; falls back to subagents without `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`.
4. Cost estimator is best-effort; no live token counting available from the skill.
5. Diversity monitoring uses LLM-as-judge, not embeddings (embedding services not bundled).

## License

MIT. See LICENSE.
