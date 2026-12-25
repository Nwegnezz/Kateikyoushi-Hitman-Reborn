# Reborn Fan Reboot — Roblox Combat Alpha

This repository now targets Roblox Studio. The first build is a local, single-player 2.5D side-view combat prototype using original placeholder characters and geometry.

## Open and play (no Rojo required)

1. Download Reborn_Fan_Reboot_Combat_Alpha_01.rbxlx from this repository.
2. Open Roblox Studio.
3. Choose File → Open from File... and select the downloaded .rbxlx.
4. Press Play (F5) in Studio.
5. Test the combat loop using the controls below.

## Controls

| Action | Keyboard | On-screen |
|---|---|---|
| Move | A / D or arrows | Direction pad |
| Change depth lane | W / S or up/down arrows | Up / Down |
| Normal attack / tap combo | J | ATTACK |
| Active skills 1–3 | K / L / O | SKILL 1–3 |
| Dodge / Perfect Dodge | R | DODGE |
| Ultimate | U | ULTIMATE |
| Contextual Pair Combo | P | PAIR |
| Cycle target lock | T | LOCK |
| Healing potion | H | POTION |
| Switch character | 1 / 2 / 3 | SWITCH 1–3 |

## Alpha 0.1 features

- 2.5D arena and side-view camera.
- Three original placeholder party members with separate HP and KO states.
- Tap combo with progressive stages and a finisher.
- Action Switch with unique entry damage, chain continuation, animation-cancel direction, and shared 4-second cooldown.
- Three character-specific active skills with independent cooldowns.
- Character-specific Ultimate with full-energy requirement and area damage.
- Inactive companions perform simple Tactical AI attacks.
- Dodge, perfect-dodge window, stamina, healing skills, and starter potions.
- Auto target and manual target cycling.
- Enemy stagger, break gauge, launch, elemental bonus, weak points, and boss phases.
- Normal and Challenge damage tuning.

## Important implementation boundary

Alpha 0.1 is a **client-side local playtest prototype**. Its combat state runs in a LocalScript so the owner can try the loop immediately in Studio. It is not ready for public multiplayer, competitive PvP, persistent progression, or exploit-resistant release. Before those features, combat authority, validation, cooldowns, health, and rewards must move to server-side scripts with validated RemoteEvents.

## Source

- default.project.json — Rojo project mapping.
- src/StarterPlayer/StarterPlayerScripts/RebornCombat.client.lua — playable prototype source.
- docs/COMBAT-REQUIREMENTS.md — requirements carried into this Roblox prototype.

## IP and asset policy

This prototype uses only generic shapes, colors, and placeholder names created for this project. Do not import original-game code, extracted assets, music, artwork, or copyrighted character assets unless the relevant rights holder has granted permission. Non-commercial fan status does not automatically grant permission.
