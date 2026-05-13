# Output-Format: Terminal-Kurzform und Markdown-Report

## Terminal-Ausgabe (Kurzform)

Was der Nutzer direkt im Terminal sieht nach einem Lauf. Moeglichst kurz, entscheidbar.

```
## Empfehlung

{1-3 Saetze: was zu tun ist und der Hauptgrund}

## Alternativen

1. {Alternative 1} — gewinnt wenn {Bedingung}
2. {Alternative 2} — gewinnt wenn {Bedingung}
3. {Alternative 3} — gewinnt wenn {Bedingung} (optional)

## Top-Risiken

1. {Risiko 1}
2. {Risiko 2}
3. {Risiko 3}

Vollstaendiger Report: ~/.claude/ideate/{run-id}.md
Metriken: ~/.claude/ideate/metrics.jsonl (letzter Eintrag)
```

## Markdown-Report (Vollstaendig)

Wird nach `~/.claude/ideate/{run-id}.md` geschrieben. Struktur:

```markdown
# Ideate Report: {problem_slug}

**Datum:** {YYYY-MM-DD HH:MM}
**Problem:** {problem_full}
**Flags:** {flags_used}
**Modus:** {mode}
**Dauer:** {duration_seconds}s

## Personas

{fuer jede Persona: Name, Hintergrund, Bias, Archetyp als Liste}

## Empfehlung

{wie in Terminal-Kurzform, aber ausfuehrlicher}

## Warum diese

{detaillierte Begruendung mit Verweisen auf Persona-Argumente und Kritik}

## Alternativen

{pro Alternative: Name, wann sie die bessere Wahl waere, konkrete Bedingungen}

## Risiken

{Top-3 Risiken mit Mitigations-Vorschlaegen falls im Panel erwaehnt}

## Kritik-Highlights

{aggregierte Schwachstellen aus ep-critic, sortiert nach Haeufigkeit bzw. Schwere}

## Persona-Kernargumente (aggregiert)

{pro Persona: 2-3 Hauptaussagen aus beiden Runden, NICHT roh sondern
komprimiert vom Synthesizer}

## Offene Fragen

{nur wenn Synthesizer sie benannt hat}

## Optional: Grober Plan

{nur wenn --plan aktiv war}

## Optional: Mutierte Varianten (Evolution)

{nur wenn --evolve aktiv war}

## Optional: Elo-Rangliste

{nur wenn --elo aktiv war}

## Metadata

- Personas-Count: N
- Runden: 2 (oder wie konfiguriert)
- Agent-Calls gesamt: N
- Token-Estimate: ~X
- Retry-Count bei Monitor-Diversity: N (wenn aktiv)
- Diversity-Score R1: N/10 (wenn rounds >= 2)
- R2 ausgelassen durch Adaptive Break: Ja/Nein (Begruendung wenn Ja)
- Wall-Clock: Xs (started_at_unix → ended_at_unix)
- Quality-Rating: N/5 (vom User nach dem Lauf)
- Empfehlung akzeptiert: yes/modified/no/pending
```

## Run-ID Konvention

Format: `YYYY-MM-DD-HHmm-{slug}`
- Datum und Zeit aus `date +%Y-%m-%d-%H%M` in der Bash-Umgebung
- Slug: erste 3-5 Woerter des Problems, lowercase, Leerzeichen durch `-`, nicht-alphanumerische Zeichen entfernen, max 40 Zeichen

Beispiel: Problem "Sollen wir auf Redis oder Memcached migrieren?" → Run-ID `2026-04-13-1532-sollen-wir-auf-redis`

## Working Directory

`/tmp/expert-panel/{run-id}/` mit Unterdateien:
- `round-1-{i}.md` fuer i in 1..N
- `round-2-{i}.md` fuer i in 1..N (wenn --rounds >= 2)
- `critique.md`
- `synthesis.md`
- `abstract.md` (wenn --step-back)
- `diversity-judge.md` (wenn --monitor-diversity)
- `evolve.md` (wenn --evolve)
- `plan.md` (wenn --plan)
- `personas.json` (die generierten Persona-Definitionen)
- `run-meta.json` (Flags, Runden, Zeiten, fuer metrics)
