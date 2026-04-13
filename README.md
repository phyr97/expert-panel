# expert-panel

Claude Code plugin that turns an open question into a defensible recommendation by running a structured multi-agent panel (proposers + devil's advocate + synthesizer).

Status: v0.1.0 (in development).

## Quickstart

```bash
claude --plugin-dir /path/to/expert-panel
```

In a Claude Code session:
```
/ideate "should we use Redis or Memcached for session storage?"
```

## Documentation

Full design at `../moindev/ai-ideation/DESIGN.md` (research-backed architecture).

## License

MIT
