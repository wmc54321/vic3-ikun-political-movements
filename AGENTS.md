# AGENTS.md

Read `docs/agent-handoff.md` first.

Short version:

- The loadable Victoria 3 mod lives in `mod/ikun_political_movement_sound`.
- Keep `README.md` player-facing and put technical details in `docs/implementation-map.md`.
- Treat `sound/banks/Interface.bank` as a generated binary. Rebuild it from the matching game version and use `tools/generate_audio_layers.py` for its four IKUN auxiliary layers rather than editing it by hand.
- Run `tools/validate_release.ps1` before packaging.
- After a Victoria 3 update, follow the autonomous rebuild runbook in
  `docs/agent-handoff.md`; treat the old bank as incompatible by default.
