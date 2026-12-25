# Combat requirements carried into Roblox

## Confirmed decisions

- Platform target: Roblox Experience; initial owner playtest in Roblox Studio on PC.
- Arena: 2.5D movement plane and side-view camera.
- Normal attack: tap combo.
- Combo progression: simple initial strings with higher stages and finishers.
- Defense: dodge and perfect dodge.
- Stamina: selected for Dodge and Block, but Block itself was not selected; Alpha 0.1 implements Dodge stamina only.
- Skills: Normal Attack + 3 Active Skills + Ultimate per character.
- Active skill cooldowns: independent per skill.
- Ultimate: unique per character, area damage, full-energy requirement, and intended combo chaining.
- Pair Combination: contextual availability based on combat state.
- Switching: unique switch attack, chain combo, and animation-cancel direction.
- Targeting: hybrid auto target and manual lock-on.
- Enemy mechanics: stagger, break gauge, launch, knockback direction, weak points, elemental weakness, and boss phases.
- HP: separate per character.
- KO: KO member unavailable until encounter ends.
- Healing: items and character healing skills.
- Difficulty: Normal and Challenge.
- Party: 3 switchable characters; inactive members use Tactical AI.
- AI command: preset plus individual settings.
- AI Ultimate: Auto/Manual per member.
- Switch rule: Free Switch with shared team cooldown.
- Shared switch cooldown: 4 seconds.
- Switch attacks: individual entry attacks and pair-specific combinations.

## Alpha 0.1 scope notes

- Original placeholder shapes, colors, and names only.
- Local single-player Studio prototype; not server-authoritative multiplayer.
- No Block action because Block was not selected in the defensive-mechanics question.
- Combat numbers are tuning placeholders, not final balance.
- Pair Combo is manually triggered after a contextual-ready condition in this first pass.
