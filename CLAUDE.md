# expert-panel plugin

This plugin provides the `/ideate` command, running a structured multi-agent ideation panel.

## Agent types

All agent files are in `agents/`. The orchestrator spawns them via the Agent tool with `subagent_type: "ep-<role>"`.

- `ep-persona`: proposer with dynamic persona (injected via spawn prompt)
- `ep-critic`: devil's advocate using Steelman-Solitaire (or CoVe with `--verify`)
- `ep-synthesizer`: produces recommendation + alternatives + trade-offs
- `ep-abstracter`: optional, step-back problem reframing
- `ep-evolver`: optional, mutates top proposals
- `ep-planner`: optional, rough implementation plan after synthesis

## Key design principles (research-backed)

- Parallel > Collective: each persona gets its own agent spawn, never combined into one prompt (Chen et al. 2025)
- Ordinary > Prestige personas (OwnYourAI research)
- Anti-sycophancy clause in every system prompt (HN community practice)
- Synthesizer has anti-compromise instruction (MindStudio / Google Co-Scientist)

## Working directory

Per-run files go to `/tmp/expert-panel/<run-id>/`. Persistent reports go to `~/.claude/ideate/`.

## References

Detailed design at the plugin design doc; research context in the `ai-ideation/` folder of the user's moindev project.
