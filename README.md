# Reborn Fan Reboot — Original-Style Combat Alpha 0.2

## Direction
Single-player Roblox action RPG prototype. Developed in Roblox Studio on PC; designed to be playtested in a private Roblox Experience on PC and mobile devices from the first test.

## Open locally in Roblox Studio
1. Download `Reborn_Fan_Reboot_Original_Alpha_02.rbxlx`.
2. Open Roblox Studio.
3. Select **File → Open from File...** and choose the downloaded place.
4. Press **Play (F5)**.

## Publish a private test experience
1. In Studio, select **File → Publish to Roblox**.
2. Create a new experience or publish to an existing private test experience.
3. Keep the experience private. New experiences are private to the creator by default unless you explicitly release or grant access.
4. Open the private experience from Roblox Player on PC and mobile. Configure access through Creator Dashboard for any additional testers.

## PC controls
| Action | Input |
|---|---|
| Move / depth | WASD |
| Normal attack | Left Mouse Button (tap or hold) |
| Skill 1 / 2 / 3 | Q / E / R |
| Dash | Left Shift |
| Jump | Space (native Roblox character control) |
| Ultimate | F |
| Switch character 1 / 2 / 3 | 1 / 2 / 3 |
| Recovery item | H |

## Mobile controls
- Roblox built-in virtual thumbstick controls movement.
- Roblox built-in Jump button controls jumping.
- The in-game action cluster provides Attack, three Skills, Dash, Ultimate, Items and the three character portraits.
- The Roblox `player.Character` is the actual visible and controllable active fighter. It is not hidden and there is no separate fighter display model or invisible movement proxy.
- Character switching changes the appearance of the same active Humanoid Character and welds placeholder hair/armor details directly to its body parts, so movement, jumping, physics and animation belong to the same character.
- The current placeholder phase changes outfit/colors on the player's actual rig; distinct custom Humanoid rigs for each named fighter are a later visual upgrade, not a detached follower model.
- The front depth boundary is an invisible collision barrier so it cannot cover the fight camera. Switch/Stamina indicators sit on a translucent dark panel for contrast.
- Device layout uses `UserInputService.TouchEnabled`; it does not depend on `Enum.PreferredInput`, which is unavailable in some Studio runtime builds.

## Alpha 0.2 gameplay
- Immediate entry into combat; no main menu.
- Bounded 2.5D side-view arena.
- Zone 1: two enemy waves.
- Zone 2: two enemy waves.
- Boss Room: one boss with three health-based phases.
- Normal / Challenge difficulty can be switched using the small control in the Objective HUD.
- After each zone is cleared, an arrow points to the exit gate; move to the gate to enter the next area.
- Exactly one custom team fighter model appears in the arena. Reserve members are represented by HUD portraits only until switched in.
- Unique Switch Attack and shared 4-second cooldown.
- Tap attack combo; holding attack repeats at the normal attack cadence.
- Mana is per character: 100 maximum, regenerates 5/sec while active, +3 for each successful normal attack hit.
- Skill Mana costs: 25 / 30 / 40. Skill cooldowns are independent.
- Stamina is shared: 100 maximum, regenerates 15/sec, Dash costs 25.
- Dash can trigger Perfect Dodge when timed in the final enemy telegraph window.
- Jump uses Roblox native character jump and avoids sweep attacks.
- Ultimate energy increases from normal attacks, skill use and taking damage.
- Auto-target nearest enemy.
- Separate HP for each team member. KO automatically switches to the next living member; all three KO causes Game Over.
- Recovery item and character healing skills.
- Alpha enemy mechanics: Stagger, Knockback, Launch, and Boss Phase only. No Break Gauge, Weak Point or Elemental Weakness.

## Technical boundary
This is a client-side single-player prototype for owner playtesting. It is not ready for public multiplayer, PvP, persistent progression or exploit-resistant release. Before public multiplayer release, combat authority, hit validation, health, cooldowns and rewards must move to server-side scripts and RemoteEvents validated by the server.

## IP and assets
This prototype uses generic original placeholder character designs, names, geometry and effects only. It does not include extracted assets, code, artwork, music, character models or other proprietary resources from the retired game. A fan project, even without monetization, does not automatically receive permission to use the Reborn IP.