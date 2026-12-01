# Private Mobile Hub

A mobile-first Roblox UI shell for your own Roblox Studio experience or authorized project.

## Included
- RayVinzUI-based menu shell (tabs and empty sections)
- Separate draggable floating launcher
- Editable launcher image ID, label, size and initial position
- Panel background transparency slider
- Empty Player / Movement / Visuals / Teleport categories ready for your own tools

## Quick start
1. Review `THIRD_PARTY.md` and the upstream library's current terms.
2. Run `src/main.lua` in an environment that supports the upstream loader.
3. Replace `FLOAT_ICON` in `src/main.lua` with your Roblox image asset ID.
4. Adjust `FLOAT_TEXT`, `FLOAT_SIZE` and `FLOAT_POSITION` as desired.

This repository does not include gameplay automation, player targeting, anti-cheat bypasses, or other game-cheating features.

## Important
The UI library is loaded from its upstream URL at runtime; it is not vendored into this repository. The upstream project may change or become unavailable. For Roblox Studio production use, port the interface to native ScreenGui/LocalScripts and use only APIs supported by your own experience.
