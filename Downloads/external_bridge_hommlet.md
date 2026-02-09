---
type: external-bridge
world: Village of Hommlet
rules_config: rules_config_hommlet
version: 1.0
---

# External Functions: Village of Hommlet

## Effects (modify game state)

These functions are declared as EXTERNAL in Ink files and bound to
DialogueEffectExecutor handlers in the RPGFuture engine.

- takeGold(amount) — Deduct gold from player inventory
- giveGold(amount) — Add gold to player inventory
- takeItem(itemId) — Remove item from player inventory
- giveItem(itemId, quantity) — Add item to player inventory
- modifyRelationship(npcId, metric, delta) — Change NPC relationship value
- setFlag(flagName) — Set a world flag to true
- clearFlag(flagName) — Clear a world flag (set to false)
- heal(amount) — Restore player HP
- damage(amount) — Inflict HP damage on player
- castSpell(spellId, targetType) — Resolve spell per rules-config
- startQuest(questId) — Begin tracking a quest
- completeObjective(questId, objectiveId) — Mark quest objective done
- failQuest(questId) — Mark quest as failed
- learnRumor(rumorId) — Add rumor to player's knowledge
- joinParty(characterId) — Add NPC to player's party
- leaveParty(characterId) — Remove NPC from player's party
- teleport(locationId) — Move player to location
- playSound(soundId) — Play a sound effect
- playMusic(trackId) — Start background music
- stopMusic() — Stop background music

## Queries (read game state)

These functions return values that Ink can use in conditionals and
variable assignments.

- hasItem(itemId) → bool — Check if player has item
- getItemCount(itemId) → int — Count of item in inventory
- isQuestActive(questId) → bool — Check if quest is in progress
- isQuestComplete(questId) → bool — Check if quest is finished
- isQuestFailed(questId) → bool — Check if quest failed
- isLocationVisited(locationId) → bool — Check if player visited location
- getRelationship(npcId, metric) → int — Get NPC relationship value
- getCharacterState(characterId) → string — Get NPC state (alive/dead/etc.)
- checkSkill(skillName, dc) → int — Roll skill check per rules-config
- rollDice(expression) → int — Roll dice expression (e.g., "2d6+3")
- getPlayerGold() → int — Get player's current gold
- getPlayerLevel() → int — Get player's current level
- getPlayerClass() → string — Get player's character class
- isInParty(characterId) → bool — Check if NPC is in party
- getPartySize() → int — Count of party members
- getTimeOfDay() → string — Get current time period (dawn/day/dusk/night)
- getWeather() → string — Get current weather condition
- getFlag(flagName) → bool — Check world flag state

## Utility Functions (pure Ink helpers)

These are defined in hommlet_world_v1.ink as pure Ink functions.
They are NOT EXTERNAL — they run inside the Ink runtime.

- can_afford(cost) → bool — Check if player gold >= cost
- is_wounded() → bool — Check if player HP < 50% max
- is_badly_wounded() → bool — Check if player HP < 25% max
- is_high_level() → bool — Check if player level >= 5
- is_charismatic() → bool — Check if CHA modifier >= 2
- is_strong() → bool — Check if STR modifier >= 2
- is_wise() → bool — Check if WIS modifier >= 2
- is_intelligent() → bool — Check if INT modifier >= 2

## World-Specific Extensions

Custom externals unique to Village of Hommlet v1:
- none (standard engine functions are sufficient)

## Function Count Summary
- Effects: 19
- Queries: 17
- Utilities: 8
- Extensions: 0
- Total: 44
