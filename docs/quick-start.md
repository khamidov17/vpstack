# Quick start

vpstack gives AI coding agents the domain knowledge and tooling to run VoicePrivacy 2026 (VP2026) voice-anonymization experiments: baselines, attacker scoring, reproducibility checks and an experiment log.

## Install

```bash
git clone https://github.com/khamidov17/vpstack.git ~/.claude/skills/vpstack
chmod +x ~/.claude/skills/vpstack/bin/*
```

Restart Claude Code, open a voice-anonymization project and type `/vp-hypothesis`. For Codex and Cursor see the README.

ML dependencies are installed on demand: each skill probes `vpstack-deps check <feature>` and asks before running `pip install --user`.

## First skill use

Open a project that mentions `VP2026`, `voice-anonymization` or `speechbrain`, then run:

```
/vp-baseline-compare
```

vpstack detects the project, asks once whether to enable itself there, runs the B1 baseline with `vpstack-b1` and builds a delta table against your system. In unrelated projects it stays silent. Opt out explicitly with `mkdir -p .vpstack && touch .vpstack/disabled`.

## Skills

See the table in the [README](../README.md#skills).

## State

Everything is stored under `~/.vpstack/`: `config.json`, `analytics/timeline.jsonl` and `projects/{slug}/` (hypotheses, plans, experiments, learnings). Browse it with `vpstack-brain` or plain `cat`.

## Updating

When a skill preamble prints `UPGRADE_AVAILABLE <installed> <latest>`, run `vpstack-upgrade` (a fast-forward `git pull` of the checkout). Turn the check off with `vpstack-config set version_check false`.

## Uninstall

```bash
rm -rf ~/.claude/skills/vpstack
```

Your `~/.vpstack/` history is preserved; delete it manually if you want it gone.
