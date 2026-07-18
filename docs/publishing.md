# Publishing Guide

This is the repeatable Steam Workshop and GitHub release checklist. It contains
no credentials or machine-specific paths.

## Release gate

1. Read `docs/agent-handoff.md`, especially the post-update rebuild runbook.
2. Confirm `.env.local` points to the installed game's `game` directory and
   the local Fmod Bank Tools directory.
3. Rebuild `Interface.bank` from the exact supported Victoria 3 version.
4. Run `tools/validate_release.ps1`.
5. Test with a playset containing only this mod:
   - start a new game;
   - trigger one insurrectionary political movement;
   - trigger several movements close together and confirm audible overlap;
   - return to the menu, reload a save, and confirm ordinary UI sounds work.
6. Check a fresh `error.log` for this mod or FMOD/bank errors.
7. Confirm the version, supported game version, public name, compatibility
   warning, `CHANGELOG.md`, and both thumbnails are current.

## GitHub release

Run:

```powershell
tools\build_release.ps1
```

The script first validates the repository, removes every obsolete release zip,
and creates only:

`release/ikun_political_movement_sound-v<version>.zip`

Commit the intended sources, create an annotated tag matching the metadata
version (for example `v0.1.0`), push the branch and tag, then attach the
generated zip to the GitHub Release. The generated source archives are
development snapshots; recommend the packaged zip for manual installation.

## Steam Workshop

Published item:

- URL: https://steamcommunity.com/sharedfiles/filedetails/?id=3766978348
- Published item ID: `3766978348`

Publish the local mod whose content root is
`mod/ikun_political_movement_sound`; never upload the repository root.

- Use `mod/ikun_political_movement_sound/thumbnail.png` as the cover.
- Paste `docs/workshop-description.md`; it is maintained as ready-to-paste
  Steam BBCode with the public GitHub and Workshop links already filled in.
- Select the Sound tag.
- Initially use restricted visibility and test subscribe/update behavior.
- Test after removing or disabling the development copy to prove the
  subscription contains the correct payload.
- Accept the Steam Workshop Legal Agreement and make the item public.

The public item ID and URL may be documented, but launcher-managed upload
metadata belongs outside version control. Never commit credentials, absolute
paths, Steam session data, or `.env.local`.

## Updating an existing release

Update the existing Workshop item rather than creating a duplicate. Increment
the semantic version consistently in:

- `mod/ikun_political_movement_sound.mod`
- `mod/ikun_political_movement_sound/descriptor.mod`
- `mod/ikun_political_movement_sound/.metadata/metadata.json`

Then update `CHANGELOG.md`, supported-version wording in public copy, rebuild
from the matching vanilla bank, validate, clean-playset test, and generate the
new archive.

> A Victoria 3 update is presumed incompatible until a bank rebuilt from that
> exact game version passes validation and in-game testing.
