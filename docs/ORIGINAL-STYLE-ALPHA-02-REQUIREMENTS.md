# Reborn Original-Style PC / Mobile Combat Alpha 0.2

## Locked requirements
- Single-player only.
- Developed on PC in Roblox Studio.
- Private Experience testing on PC and mobile from the first test.
- Immediate combat entry; no Main Menu in Alpha.
- 2.5D Side View with bounded left/right and depth movement.
- Zone 1: two waves; Zone 2: two waves; Boss Room: one multi-phase boss.
- After clearing the final wave of a zone, show an arrow to the next zone; the player moves to the gate to proceed.
- Only the active team character has a visible fighter model. Reserve characters are HUD portraits only until switched in.
- Inactive team members do not appear in the arena and do not attack independently.
- Switching displays the incoming fighter and executes a character-specific switch attack.
- Shared team switch cooldown: 4 seconds.
- No Pair Combination in Alpha 0.2.
- Normal attack: tap for a single attack step; hold to repeat at the normal attack cadence.
- Progressive 4-step combo with stage progression.
- Three Active Skills and one Ultimate per character.
- Skill Mana costs: 25 / 30 / 40; independent skill cooldowns.
- Mana max 100; active-character regeneration 5/sec; +3 per successful normal attack hit.
- Dash costs 25 Stamina; Stamina max 100; regeneration 15/sec.
- Jump uses Roblox native character jump input.
- Perfect Dodge is triggered by Dash in the final telegraph window.
- Ultimate requires a full gauge; gauge increases from attacks, skills and received damage.
- Auto-target nearest enemy.
- Difficulty modes: Normal and Challenge, selected from a compact Objective HUD control.
- HUD: current character HP, Mana, Ultimate, three skill icons/cooldowns, party portraits/HP, switch cooldown, objective, enemy/boss HP.
- PC HUD shows input labels and no virtual joystick.
- Mobile uses Roblox native movement thumbstick and Jump plus in-game action touch buttons.
- KO triggers automatic switch to the next living team member; all three KO causes Game Over.
- Recovery item and character healing skill remain included.
- Alpha enemy mechanics: Stagger, Knockback, Launch, Boss Phases.
- Break Gauge, Weak Point and Elemental Weakness are deferred.

## Explicit prototype assumptions
- Mana is per character; only the active character regenerates over time and gains normal-attack Mana.
- Stamina is shared by the player/team.
- Cooldowns and combat numbers are tuning values for playtesting.
- Generic placeholder characters and assets are used until authorized IP assets or commissioned original assets are available.

- Front depth boundary is invisible but remains a collision boundary; it must not occlude the side-view camera.
- Default Roblox PlayerList is disabled so it does not overlap the custom enemy/boss HP HUD.
- Switch and Stamina status use a translucent dark backing panel for legibility.
- Input device layout uses TouchEnabled rather than Enum.PreferredInput for broader Studio runtime compatibility.

## Alpha 0.2 technical boundary
- Local client-side combat simulation for solo playtesting only.
- The player's actual `player.Character` is the active visible and controllable fighter. It is not hidden and no detached display model or invisible movement proxy exists.
- Character switching changes the appearance on that same Humanoid Character; placeholder hair and armor pieces are welded directly to body parts so they follow the rig's animation and physics.
- During this placeholder phase, character identity is represented by color/look changes on the player's actual rig. Distinct custom Humanoid rigs per fighter are deferred until original, properly rigged character assets are available.
- Roblox's native Humanoid controls preserve PC movement and mobile thumbstick/Jump.
- No multiplayer/PvP authority, server validation, persistent progression or monetization.