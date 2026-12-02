# Reference

## Bash binaries

The skills call these directly. You can also use them standalone:

| Binary | Purpose |
|---|---|
| `vpstack-b1` | McAdams B1 anonymization on any WAV directory. CPU only, ~5min for dev set |
| `vpstack-b2` | Neural B2 wrapper. `--backend external` (drives your VP2026 B2 recipe), `--backend pool-selection` (ECAPA farthest-neighbor target speakers), `--backend speechbrain-vc` (experimental) |
| `vpstack-score` | ASV attacker — wraps SpeechBrain ECAPA or your own external attacker |
| `vpstack-wer` | ASR Word-Error-Rate scoring via OpenAI Whisper, against a TSV reference manifest |
| `vpstack-utmos` | Naturalness PMOS scoring via UTMOS22 (sarulab-speech / SpeechMOS) |
| `vpstack-eval` | Full VP2026 scorecard orchestrator — calls score/wer/utmos and writes the official submission CSV layout (`exp/asv_anon*/`, `exp/asr/`, `exp/ser/`, `exp/results_summary/track1/`) |
| `vpstack-lock` | Generate/verify `checkpoints.lock` for hash-pinned reproducibility |
| `vpstack-brain` | Experiment store CLI: `list`, `top`, `show`, `diff`, `query`, `stats`, `learnings`, `timeline`, `projects`. `--slug <name>` for cross-project queries |
| `vpstack-deps` | Per-feature ML dependency manager: `check`, `install`, `list`, `packages` for `b1` / `score` / `wer` / `utmos` / `b2-pool`. Skills probe before invoking a binary so the user gets a clean install prompt instead of `DEPS_MISSING` JSON |
| `vpstack-slug` | Project slug (basename + USER-scoped hash) — matches storage paths |
| `vpstack-skill-init` | Skill preamble logic — activation gate, learnings load, routing injection |
| `vpstack-detect` | Detects voice-anonymization projects |
| `vpstack-config` | User config (`~/.vpstack/config.json`) — telemetry mode, etc. |
| `vpstack-telemetry-log` | Opt-in telemetry (off / anonymous / community) |
| `vpstack-learnings-log` | Append a research learning to `~/.vpstack/projects/{slug}/learnings.jsonl` |
| `vpstack-learnings-search` | Query learnings by text, type, source |
| `vpstack-timeline-log` | Append a skill-run event to `~/.vpstack/analytics/timeline.jsonl` |

Run any of them with `--help` for usage.

## Storage layout

State lives at `~/.vpstack/`:

```
~/.vpstack/
├── config.json                              user config (telemetry mode, etc.)
├── analytics/
│   └── timeline.jsonl                       every skill run, ever (audit trail)
└── projects/
    └── {repo}-{user-hash}/
        ├── domain_config.yaml               from /vp-talk Mode E
        ├── learnings.jsonl                  research insights, persistent across sessions
        ├── session-state.md                 from /vp-context-save (resume target)
        ├── deferred-gates.jsonl             from /vp-plan-eng-review (re-checked at /vp-ship)
        ├── hypotheses/{id}.md               from /vp-hypothesis
        ├── research-plans/{id}.md           from /vp-talk Mode R
        ├── engineering-plans/{id}.md        from /vp-talk Mode E
        ├── spikes/{id}.md                   from /vp-spike
        └── experiments/{exp_id}/summary.json    canonical experiment log
```

Browse it with `vpstack-brain` or directly via `cat`. No database. No proprietary format.
