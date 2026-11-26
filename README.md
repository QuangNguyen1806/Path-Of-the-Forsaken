# Path of the Forsaken

A single-player forest campaign for Godot 4. You are an exile on a road that keeps its own accounts. Three acts, a campfire between fights, and a dragon at the last gate.

## Play

Open the project in Godot 4.6 and run `scenes/main_menu/MainMenu.tscn`.

From the menu:

- **Start Game** picks your modifiers, then begins a run.
- **Perk Shop** spends Forsaken Coins earned from earlier runs.
- **Info** is the in-game codex.

A run is fifteen stops: five in the Wilds, five in the haunted wood, five at the last gate. Most stops offer three route cards. A boss stop offers only that boss. After the third act, the Ashen Dragon blocks the road. Defeat it to win.

## Combat

The bottom bar is the whole turn.

| Key | Action |
| --- | --- |
| 1 | Fight, or Strike once the attack menu is open |
| 2 | Items, or Stab in the attack menu |
| 3 | Focus, or Double Trouble in the attack menu |
| 4 | Block, or Devastating Strike in the attack menu |

Strike is free. Other skills spend stamina and go on cooldown. Block spends the turn to reduce the next hit. Focus recovers stamina. Potions are used from the Items menu.

You start as a Knight. Double Trouble unlocks at level 3. Devastating Strike unlocks at level 5. The King of the Forest, in Act III, can turn you into a Commander and replace those later skills with summons.

## The road

Route cards are shops, bargains, skill checks, and fights. STR and CON checks remember what you have already seen. Choices leave flags. The cursed ring, the exile you fed, the weeping knight, and the messages you carved all come back in later acts.

Camp opens after a fight unless you took the Ironclad Oath. You heal a little on arrival, spend stat points, craft, and equip gear. Before you leave, pick one night action:

- **Rest** heals about 15% of max HP, then a short dream. High CON makes the night kinder. Low CON can leave you short a stamina point next fight.
- **Scavenge** turns up crafting materials.
- **Keep Watch** pays 12 gold and raises your block chance for the next fight.

## Boss souls

Each act boss drops one soul. A soul crafts into exactly one item, so the choice is the reward.

| Soul | Crafts into |
| --- | --- |
| Bandit Soul | Ravager Cutlass, Bandit War Hood, or Highway Boots |
| Haunted Soul | Gravebound Greaves, Wraithguard Cuirass, or Mourning Sigil |
| Strange Soul | Duelist's Proof, Arbiter Visor, or Silent Verdict Accessory |

Equipment slots are helmet, chest, leggings, boots, weapon, and accessory.

## Between runs

Death and victory both pay Forsaken Coins. Challenge modifiers raise the payout. Ease modifiers lower it. Coins buy permanent perks: more health, camp healing, a one-time revive, and similar starts. The road also keeps a short echo of the last run and shows it the next time you sit by a fire.

## Project layout

- `scenes/` menus, combat, camp, route, shop, victory, and death
- `scripts/` combat, events, inventory, and the encounter manager
- `resources/` items, skills, enemies, and art

Autoloads keep the run alive across scenes: `EncounterManager`, `RunInventory`, `RunConfig`, `RunStats`, `MetaProgression`, `MusicManager`, and `SfxManager`. Meta progress is saved to `user://meta_save.json`.
