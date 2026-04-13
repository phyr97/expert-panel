---
description: Run a structured expert panel to turn an open question into a defensible recommendation with explicit trade-offs.
argument-hint: [--mode quick|standard|thorough|max] [--step-back] [--interactive] [--verify] [--monitor-diversity] [--elo] [--evolve] [--plan] [--debate] [--rounds N] [--agents N] [--estimate] [--max-tokens N] "<problem>"
---

Load and follow the $expert-panel:expert-panel skill.

## Context

- Arguments: $ARGUMENTS
- Working directory: !`pwd`
- Plugin root: ${CLAUDE_PLUGIN_ROOT}
- Current date: !`date +%Y-%m-%d`
- Teams available: !`if [ "$CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS" = "1" ]; then echo yes; else echo no; fi`
