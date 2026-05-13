# Cost Estimator: Heuristik fuer --estimate und --max-tokens

Der Orchestrator schaetzt vor einem Lauf, wieviele Tokens der Run grob verbrauchen wird, und kann zwischen Agent-Calls einen Hard-Cap erzwingen.

## Grundlage: Tokens pro Agent-Call

Grobe Werte, in Tokens pro Call (Input + Output kombiniert):

| Agent-Typ | Modell | Typisch | Worst Case |
|---|---|---|---|
| ep-persona (Runde 1) | sonnet | 4k | 8k |
| ep-persona (Runde 2) | sonnet | 6k (mehr Kontext) | 12k |
| ep-abstracter | opus | 5k | 10k |
| ep-critic (default) | opus | 12k | 25k |
| ep-critic (--verify mit Tools) | opus | 20k | 50k |
| ep-synthesizer (default) | opus | 15k | 30k |
| ep-synthesizer (--elo, 4 proposals) | opus | 15k × 6 Paare = 90k | 180k |
| ep-synthesizer (--elo, 5 proposals) | opus | 15k × 10 Paare = 150k | 300k |
| ep-evolver | opus | 12k | 25k |
| ep-planner | sonnet | 4k | 8k |
| LLM-as-Judge Diversity | sonnet | 2k | 4k |
| Persona-Generation (Meta) | sonnet | 2k | 4k |

## Estimate-Formel

Fuer einen Lauf mit Flags:

```
tokens = personas_gen
       + (step_back ? abstracter : 0)
       + agents × persona_r1
       + (rounds >= 2 ? judge : 0)                       # diversity check, always-on for adaptive break
       + (monitor_diversity AND retry_triggered ? agents × persona_r1 : 0)
       + (rounds >= 2 AND NOT r2_skipped ? agents × persona_r2 : 0)
       + critic_default × (verify ? 2 : 1)
       + synthesizer_default × (elo ? C(agents,2) : 1)
       + (evolve ? evolver + resynth : 0)
       + (plan ? planner : 0)
```

Adaptive Break (default ON): when the diversity score >= 8 after R1, R2 is skipped entirely. Saves `agents × persona_r2` tokens (~20-30k). Override with `--no-adaptive-break`.

Wo:
- `personas_gen` = 3k
- `abstracter` = 6k
- `persona_per_call` = 5k (Mittelwert Runde1+Runde2)
- `judge` = 3k
- `critic_default` = 15k
- `synthesizer_default` = 20k
- `evolver + resynth` = 15k + 15k = 30k
- `planner` = 5k
- `C(agents,2)` = n*(n-1)/2 (4 → 6, 5 → 10)

## Tabelle fuer Modi (Default agents=4, rounds=2)

| Modus | Flags | Formel | Tokens |
|---|---|---|---|
| quick | agents=3, rounds=1 | 3 + 3×1×5 + 15 + 20 = 53k | ~55k |
| standard (default) | - | 3 + 4×2×5 + 15 + 20 = 78k | ~80k |
| standard + step-back | --step-back | 78 + 6 = 84k | ~90k |
| standard + verify | --verify | 78 + 15 = 93k | ~95k |
| thorough | step-back + verify + monitor-diversity | 78 + 6 + 15 + 3 = 102k + Retry-Option | ~130k |
| max (4 agents) | thorough + elo + evolve | 102 + (120-20) + 30 = 232k | ~250k |
| max (5 agents) | thorough + elo + evolve | ... | ~360k |

## Implementierung in SKILL.md

Der Orchestrator enthaelt eine Estimate-Funktion, die aus den Flags die erwarteten Tokens errechnet und bei `--estimate` ausgibt:

```
Estimated agent calls and tokens for this run:
- Persona generation: 1 call, ~3k tokens
- Round 1 proposers: 4 calls, ~20k tokens
- Round 2 proposers: 4 calls, ~20k tokens
- Critic: 1 call, ~15k tokens
- Synthesizer: 1 call, ~20k tokens
Total: 11 agent calls, ~78k tokens (+/- 30%)

Actual usage will depend on prompt complexity. Proceed? (yes/no)
```

## Max-Tokens-Check zwischen Calls

Der Orchestrator fuehrt ein einfaches Accumulated-Token-Budget. Nach jedem Agent-Call wird der Return-File eingelesen, die Groesse gemessen (ca. 4 Zeichen = 1 Token als grobe Schaetzung), und zum laufenden Total addiert. Falls Total > `--max-tokens`: Abbruch mit Teilergebnis-Report.

Hinweis: das ist eine Ausgabetoken-Schaetzung. Input-Tokens der Prompts werden separat geschaetzt aus der Prompt-Laenge.

## Grenzen

- Keine Echtzeit-Token-Messung; nur Schaetzung
- Tool-Calls im Critic (WebSearch, WebFetch) sind unvorhersagbar
- Elo-Modus ist sehr variabel je nach Anzahl Proposals nach Dedup
- Retry-Mechanismen (Monitor-Diversity) verdoppeln im Worst Case
