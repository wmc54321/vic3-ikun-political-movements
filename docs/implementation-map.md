# Implementation Map

## Launcher metadata

- `mod/ikun_political_movement_sound.mod`: repository launcher descriptor with `path="mod/ikun_political_movement_sound"`.
- `mod/ikun_political_movement_sound/descriptor.mod`: in-mod legacy descriptor.
- `mod/ikun_political_movement_sound/.metadata/metadata.json`: current launcher metadata.

All three metadata files use mod version `0.1.0` and supported game version `1.13.*`.
The synchronized public name is
`IKUN「你干嘛～哎哟～」政治运动造反音效`.

Public distribution:

- Steam Workshop:
  https://steamcommunity.com/sharedfiles/filedetails/?id=3766978348
- GitHub Releases:
  https://github.com/wmc54321/vic3-ikun-political-movements/releases

## Runtime payload

The only runtime payload is:

`mod/ikun_political_movement_sound/sound/banks/Interface.bank`

Vanilla triggers the affected sound from `game/gui/map_markers.gui` when a political movement becomes insurrectionary:

```text
trigger_when = "[PoliticalMovement.IsInsurrectionary]"
soundeffect = "event:/SFX/DLC/1.3_ip1/UI/item_revolutionary_movt"
```

The rebuilt bank preserves the vanilla event metadata and changes only the samples used by this event:

- `item_revolutionary_movement_base.wav`: full-volume IKUN sound, approximately 3.7 seconds.
- `item_revolutionary_movement_angry_crowd_01.wav`: -12 dB, 70 ms delay, 1.04x speed.
- `item_revolutionary_movement_angry_crowd_02.wav`: -14 dB, 150 ms delay, 1.08x speed.
- `item_revolutionary_movement_angry_crowd_teens_01.wav`: -16 dB, 230 ms delay, 1.12x speed.
- `item_revolutionary_movement_angry_crowd_teens_02.wav`: -18 dB, 320 ms delay, 1.16x speed.

The stagger and progressive attenuation keep one revolt intelligible while allowing several simultaneous event instances to build a denser, less phase-aligned overlap. `tools/generate_audio_layers.py` is the durable source for these four derived samples.

No GUI, event, localization, or gameplay script is overridden.

## Compatibility boundary

The mod replaces the complete `Interface.bank`. It therefore conflicts with any other mod replacing the same bank, and it must be rebuilt when Victoria 3 changes the vanilla bank.

Compatibility is intentionally fail-closed: after every Victoria 3 update,
presume this bank incompatible until it has been rebuilt from that exact game
version, validated, and tested in game.
