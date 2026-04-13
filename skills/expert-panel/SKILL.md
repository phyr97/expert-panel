---
name: expert-panel
description: Use when user asks an open-ended decision or ideation question ("should we X vs Y?", "ideas for Z", "help me think through T"). Invokes /ideate to run a structured panel with dynamic personas, critic, and synthesizer. Do NOT auto-activate; suggest /ideate only when the topic clearly calls for multi-perspective ideation.
version: 0.1.0
disable-model-invocation: true
allowed-tools: Read, Write, Edit, Bash, Glob, Grep, AskUserQuestion, Agent
---

# Expert Panel Orchestrator

**Stub version.** Full orchestrator pipeline is implemented in Phase E.

For now: parse `$ARGUMENTS`, acknowledge the problem, print a stub message.

## Stub behavior

1. Read `$ARGUMENTS` for flags and problem text.
2. Print a short message confirming the invocation:
   ```
   expert-panel: received problem "<problem>".
   Flags: <flags>
   Pipeline not yet implemented (Phase E).
   ```

This stub will be replaced in Task 14.
