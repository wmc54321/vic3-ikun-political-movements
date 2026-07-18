# Agent Handoff

This is the first file a new agent or session should read.

## Project shape

- Repository root: public documentation and development support.
- Loadable mod root: `mod/ikun_political_movement_sound`.
- Launcher descriptor: `mod/ikun_political_movement_sound.mod`.
- Current implementation map: `docs/implementation-map.md`.
- Source audio retained for rebuilding: `source_audio/ikun.ogg` and its 48 kHz stereo PCM conversion `source_audio/ikun.wav`.
- Generated release archives: `release/` (ignored by git).
- Publishing copy and checklist: `docs/workshop-description.md` and
  `docs/publishing.md`.
- Steam Workshop item:
  `https://steamcommunity.com/sharedfiles/filedetails/?id=3766978348`
  (published item ID `3766978348`).
- Machine-local paths: `.env.local` copied from `.env.example` (ignored).

## Generated binary

`mod/ikun_political_movement_sound/sound/banks/Interface.bank` is generated from the Victoria 3 1.13 `Interface.bank`.

Do not hand-edit it. A rebuild must:

1. Extract the matching vanilla `Interface.bank`.
2. Replace `item_revolutionary_movement_base.wav` with `source_audio/ikun.wav`.
3. Run `tools/generate_audio_layers.py` against the extracted sample directory. It fills the four `item_revolutionary_movement_angry_crowd*.wav` slots with quieter, staggered, lightly speed-shifted variants.
4. Rebuild the bank while preserving the original FMOD event metadata.
5. Run `tools/validate_release.ps1`.

Layer-generation example:

```powershell
python tools\generate_audio_layers.py `
  --source source_audio\ikun.wav `
  --target-dir <extracted Interface sample directory>
```

Current auxiliary-layer settings:

| Sample | Gain | Delay | Speed |
| --- | ---: | ---: | ---: |
| `angry_crowd_01` | -12 dB | 70 ms | 1.04x |
| `angry_crowd_02` | -14 dB | 150 ms | 1.08x |
| `angry_crowd_teens_01` | -16 dB | 230 ms | 1.12x |
| `angry_crowd_teens_02` | -18 dB | 320 ms | 1.16x |

The current 1.13 bank contains 966 samples. A Victoria 3 update may change this
count or the event layout.

## Post-update autonomous rebuild runbook

Do not research the trigger or rediscover the sample names. Follow this
procedure directly:

1. Load `VICTORIA3_GAME_ROOT` and `FMOD_BANK_TOOLS_ROOT` from `.env.local`.
2. Copy `<VICTORIA3_GAME_ROOT>/sound/banks/Interface.bank` into a fresh,
   disposable extraction directory under `work/`.
3. Use Fmod Bank Tools **Extract** on that untouched bank.
4. Locate the extracted event samples by these exact suffixes:
   - `item_revolutionary_movement_base.wav`
   - `item_revolutionary_movement_angry_crowd_01.wav`
   - `item_revolutionary_movement_angry_crowd_02.wav`
   - `item_revolutionary_movement_angry_crowd_teens_01.wav`
   - `item_revolutionary_movement_angry_crowd_teens_02.wav`
5. Replace the base file with `source_audio/ikun.wav`.
6. Run `tools/generate_audio_layers.py --source source_audio/ikun.wav
   --target-dir <extracted sample directory>`.
7. Use Fmod Bank Tools **Rebuild**, preserving the vanilla event metadata and
   GUID. Copy the rebuilt `Interface.bank` to
   `mod/ikun_political_movement_sound/sound/banks/Interface.bank`.
8. Update the expected sample count in `tools/validate_release.ps1` if and only
   if the newly extracted untouched vanilla bank has a different count.
9. Update all three `supported_version` fields and every public compatibility
   statement. Do not claim compatibility before in-game testing.
10. Run validation, perform the single/multiple-revolt clean-playset test from
    `docs/publishing.md`, and rebuild the release archive.

The GUI trigger remains
`event:/SFX/DLC/1.3_ip1/UI/item_revolutionary_movt`. Only investigate again if
the rebuilt bank no longer contains the named samples or the trigger path is
absent from the current game GUI.

## Release flow

```powershell
tools\validate_release.ps1
tools\build_release.ps1
```

The build script creates `release/ikun_political_movement_sound-v<version>.zip`.
