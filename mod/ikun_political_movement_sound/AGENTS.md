# AGENTS.md

This directory is the actual loadable Victoria 3 mod.

Before editing, read:

- `../../docs/agent-handoff.md`
- `../../docs/implementation-map.md`

`sound/banks/Interface.bank` is generated. Rebuild it from the matching vanilla bank, generate the four auxiliary layers with `../../tools/generate_audio_layers.py`, and validate it instead of modifying the binary manually.
