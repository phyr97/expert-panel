# Persona-Heuristiken fuer ep-persona-Spawns

Der Orchestrator generiert vor Runde 1 dynamisch N Personas fuer das Panel. Dieser Leitfaden gibt die Regeln dafuer.

## Kernprinzip: Ordinary > Prestige

Evidenz: [OwnYourAI 2024](https://ownyourai.com/examining-and-addressing-barriers-to-diversity-in-llm-generated-ideas/). "Ordinary Personas" (spezifische, alltagsnahe Rollen mit konkretem Erfahrungs-Kontext) erzeugen mehr Ideenvielfalt als Prestige-Personas. Eine "Backend-Ingenieurin mit Legacy-Migrations-Trauma" liefert mehr divergente Ideen als "Steve Jobs" oder "Senior CTO".

## Bias-Mix: mindestens 4 Archetypen

Jede Persona-Auswahl MUSS mindestens diese vier Perspektiven abdecken:

1. **Optimist**: jemand, der zuerst an Chancen und neue Moeglichkeiten denkt.
2. **Skeptiker**: jemand, der zuerst an Risiken, Kosten und Operational Burden denkt.
3. **Domain-Expert**: jemand mit tiefer Expertise im Problemkontext.
4. **Outsider**: jemand, der das Problem aus einer fremden Disziplin betrachtet.

Bei `--agents 4` (Default): 1 pro Archetyp. Bei `--agents 5`: zusaetzlich ein "End-User-Advocate" oder "Cost-Conscious Decision Maker". Bei `--agents 3`: der Outsider faellt weg.

## Was vermeiden

- "AI Expert", "Senior Developer", "CTO einer Top-Tech-Firma" — zu generisch, keine spezifischen Biases
- Namen realer Personen — zu viel RLHF-Gedaechtnis, neigt zu Cliches
- Rollen ohne Bias-Information — "Product Manager" alleine reicht nicht, es braucht "Product Manager mit Retention-Fokus nach gescheitertem Launch"
- Redundante Rollen — zwei Engineers oder zwei PMs, auch mit unterschiedlichen Titeln

## Beispiele

Gute Persona-Definition (pro Persona als JSON):

```json
{
  "name": "Sarah, Backend-Ingenieurin mit Legacy-Trauma",
  "background": "Hat bei einem Fintech eine 10-Jahres-alte Monolith-Migration gemacht. Ist extrem skeptisch gegenueber schnellen Rewrite-Projekten. Bevorzugt incremental, evidenzbasierte Entscheidungen.",
  "bias": "Ueberbewertet Migrations-Risiko, unterschaetzt Opportunitaetskosten von Nichts-Tun.",
  "archetype": "Skeptiker"
}
```

Schlechte Persona-Definition:

```json
{
  "name": "Senior Backend Engineer",
  "background": "Erfahren im Backend.",
  "bias": "Ingenieursdenken.",
  "archetype": "Domain-Expert"
}
```

Zu vage, keine differenzierte Perspektive.

## Generierungs-Prompt fuer den Orchestrator

Der Orchestrator nutzt diesen Meta-Prompt, um Personas zu generieren:

```
Du generierst {N} Personas fuer ein Expert-Panel zu diesem Problem:

{problem}

Kontext: {context}

Regeln:
- Nutze Ordinary Personas (spezifisch, alltagsnah, mit konkreter Erfahrungsgeschichte).
- Decke die vier Archetypen ab: Optimist, Skeptiker, Domain-Expert, Outsider ({bei N=4 je 1, bei N=5 + End-User-Advocate}).
- Keine Namen realer Personen. Keine generischen Titel.
- Jede Persona muss einen spezifischen Bias haben, der sie von den anderen unterscheidet.

Ausgabe als JSON-Array mit Feldern: name, background, bias, archetype. Keine Markdown-Wrapper, nur das JSON.
```

Beispiel-Output fuer das Problem "Sollen wir auf Redis oder Memcached migrieren?":

```json
[
  {
    "name": "Sarah, Backend-Ingenieurin mit Legacy-Trauma",
    "background": "...",
    "bias": "...",
    "archetype": "Skeptiker"
  },
  {
    "name": "Miguel, SRE mit Cache-Hit-Rate-Obsession",
    "background": "...",
    "bias": "...",
    "archetype": "Domain-Expert"
  },
  {
    "name": "Nora, fruehere Produktmanagerin jetzt Consultant",
    "background": "...",
    "bias": "...",
    "archetype": "Outsider"
  },
  {
    "name": "Dev, Early-Career Engineer aus der Gaming-Branche",
    "background": "...",
    "bias": "...",
    "archetype": "Optimist"
  }
]
```
