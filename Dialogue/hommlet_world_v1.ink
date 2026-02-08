// ============================================================================
// Hommlet World Preamble
// FILE: hommlet_world_v1.ink
// ============================================================================
// INCLUDE this file at the top of every NPC dialogue file for the Hommlet world.
// It defines the game API contract — the only ways dialogue can interact
// with the game world. Authors work within these confines.
//
// USAGE:
//   INCLUDE hommlet_world_v1.ink
//
// WorldBuilder validates that:
//   1. This file was exported for the world being imported into
//   2. The INCLUDE filename in compiled .ink.json matches this file
//   3. The WORLD_PREAMBLE_ID matches the world's exported preamble
//
// VERSION HISTORY:
//   hommlet_world_v1 (2026-02-08): Initial release
//     - Player state VARs (name, level, gold, hp, class)
//     - Pathfinder ability modifiers
//     - Hommlet-specific world flags (temple_destroyed, moathouse_explored, etc.)
//     - Query EXTERNALs (hasItem, checkSkill, getRelationship, etc.)
//     - Effect EXTERNALs (takeGold, heal, modifyRelationship, etc.)
//     - Utility functions (can_afford, is_wounded, etc.)
//
// Architecture:
//   - Each NPC .ink file is compiled as a separate Ink Story
//   - The game engine sets VARs before starting the conversation
//   - EXTERNAL functions are bound to RPGFuture's DialogueEffectExecutor
//   - Tags (# speaker:name # mood:calm) drive presentation
//
// Mapping to RPGFuture:
//   EXTERNALs  → DialogueEffectExecutor effects
//   VARs       → WorldState queries + Character queries
//   Tags       → UI presentation hints
// ============================================================================

// Preamble identifier - WorldBuilder checks this matches the world export
VAR WORLD_PREAMBLE_ID = "hommlet_world_v1"


// === PLAYER STATE ===
// Set by game engine before conversation starts. Do NOT set these in dialogue.
VAR player_name = "Adventurer"
VAR player_level = 1
VAR player_gold = 0
VAR player_hp = 100
VAR player_max_hp = 100
VAR player_class = "fighter"

// === PLAYER ATTRIBUTES (Pathfinder) ===
// Ability score modifiers, not raw scores. Set by game engine.
VAR player_str_mod = 0
VAR player_dex_mod = 0
VAR player_con_mod = 0
VAR player_int_mod = 0
VAR player_wis_mod = 0
VAR player_cha_mod = 0

// === WORLD STATE ===
// Global flags the game engine sets before conversation. Query these freely.
VAR temple_destroyed = false
VAR moathouse_explored = false
VAR nulb_visited = false
VAR party_size = 1


// === EXTERNAL FUNCTIONS: QUERIES ===
// These read game state. They return values for use in conditionals.

EXTERNAL hasItem(itemId)
EXTERNAL isQuestActive(questId)
EXTERNAL isQuestComplete(questId)
EXTERNAL isLocationVisited(locationId)
EXTERNAL getRelationship(npcId, metric)
EXTERNAL getCharacterState(characterId)
EXTERNAL checkSkill(skillName, dc)

// === EXTERNAL FUNCTIONS: EFFECTS ===
// These modify game state. Call with ~ to suppress return value.

EXTERNAL setFlag(flagName, value)
EXTERNAL giveItem(itemId, quantity)
EXTERNAL takeItem(itemId, quantity)
EXTERNAL takeGold(amount)
EXTERNAL giveGold(amount)
EXTERNAL modifyRelationship(npcId, metric, delta)
EXTERNAL castSpell(spellId, targetType)
EXTERNAL heal(amount)
EXTERNAL damage(amount)
EXTERNAL startQuest(questId)
EXTERNAL completeObjective(questId, objectiveId)
EXTERNAL learnRumor(rumorId)
EXTERNAL joinParty(characterId)
EXTERNAL leaveParty(characterId)
EXTERNAL teleport(locationId)
EXTERNAL playSound(soundId)


// === TEST FALLBACKS ===
// These run when testing in Inky (no game engine bound).
// Functions that return values provide sensible test defaults.
// Functions that perform effects just return silently.

// --- Query fallbacks ---

=== function hasItem(itemId)
~ return true

=== function isQuestActive(questId)
~ return false

=== function isQuestComplete(questId)
~ return false

=== function isLocationVisited(locationId)
~ return false

=== function getRelationship(npcId, metric)
// Returns 0-100 scale. 50 = neutral.
~ return 50

=== function getCharacterState(characterId)
// Returns: 0=alive, 1=dead, 2=unconscious, 3=fled
~ return 0

=== function checkSkill(skillName, dc)
// Returns true if skill check passes
~ return true

// --- Effect fallbacks ---

=== function setFlag(flagName, value)
~ return

=== function giveItem(itemId, quantity)
~ return

=== function takeItem(itemId, quantity)
~ return

=== function takeGold(amount)
~ return

=== function giveGold(amount)
~ return

=== function modifyRelationship(npcId, metric, delta)
~ return

=== function castSpell(spellId, targetType)
~ return

=== function heal(amount)
~ return

=== function damage(amount)
~ return

=== function startQuest(questId)
~ return

=== function completeObjective(questId, objectiveId)
~ return

=== function learnRumor(rumorId)
~ return

=== function joinParty(characterId)
~ return

=== function leaveParty(characterId)
~ return

=== function teleport(locationId)
~ return

=== function playSound(soundId)
~ return


// === UTILITY FUNCTIONS ===
// Pure Ink helpers for common dialogue patterns.

=== function can_afford(cost)
~ return player_gold >= cost

=== function is_wounded()
~ return player_hp < player_max_hp

=== function is_badly_wounded()
~ return player_hp < (player_max_hp / 2)

=== function is_high_level()
~ return player_level >= 5

=== function is_charismatic()
~ return player_cha_mod >= 2


// ============================================================================
// TAG REFERENCE (for dialogue authors)
// ============================================================================
//
// Every line of Ink output is plain text. Tags tell the game engine HOW to
// render it. The game reads tags and routes content to the right UI panel.
//
// ---- CONTENT TYPE TAGS ----
// These control WHERE the text appears in RPGFuture's UI.
//
// # type:dialogue         — NPC speech (default if # speaker: is present)
//                           → ChatHistoryView, shown as NPC speech bubble
//
// # type:narration        — Third-person narrator text
//                           → ChatHistoryView, shown as italic/narrative style
//                           Example: "The druid's eyes close as he communes
//                                     with the ancient spirits."
//
// # type:stage_direction  — Action/movement description (think screenplay)
//                           → ChatHistoryView, shown as [bracketed] or italic
//                           Example: "Jaroo raises his oak staff and turns
//                                     toward the standing stones."
//
// # type:environment      — Location/atmosphere description
//                           → ScenePanelView (room description area)
//                           Example: "Ancient oaks tower overhead, their
//                                     branches forming a living cathedral."
//
// # type:examine          — Detailed object/feature inspection
//                           → Detail panel or ChatHistoryView
//                           Example: "The stones are worn smooth by centuries.
//                                     Faint carvings are visible on the nearest."
//
// # type:atmosphere       — Sensory/ambient detail (sound, smell, light)
//                           → ScenePanelView (atmosphere section)
//                           Example: "The air smells of damp earth and
//                                     wood smoke. Birdsong echoes above."
//
// # type:internal         — Player character's thoughts/reactions
//                           → ChatHistoryView, shown in distinct style
//                           Example: "Something about this place feels
//                                     older than the village itself."
//
// ---- SPEAKER & MOOD TAGS ----
// These describe WHO is speaking and HOW.
//
// # speaker:npc_id        — Who is speaking (required on NPC dialogue lines)
// # mood:calm             — Emotional state driving voice/expression
//
// Mood values (maps to RPGFuture's DialoguePhraseSelector):
//   calm, pleased, stern, grave, serious, warning, cautious, patient,
//   expectant, pious, dismissive, guarded, impatient, neutral, firm,
//   knowing, pragmatic, businesslike, blunt, appraising, cooperative
//
// ---- ACTION & EFFECT TAGS ----
// These trigger game-side visuals, audio, and animations.
//
// # action:casting        — Character performs an action (animate character)
// # gesture:blessing      — Visual gesture (short animation)
// # effect:healing        — Trigger a particle/visual effect
// # audio:spell_chant     — Play a sound effect
// # audio:ambient_wind    — Set ambient audio
//
// ---- LOCATION & OBJECT TAGS ----
// These tie content to RPGFuture's world model.
//
// # location:the_grove    — Associates text with a Location ID
// # object:standing_stones — Associates text with a WorldObject ID
// # exit:north:village    — Describes an available exit
// # light:dim             — Light level (bright, dim, dark, magical)
// # time:dusk             — Time of day context
//
// ============================================================================


// ============================================================================
// AUTHORING PATTERNS
// ============================================================================
//
// Below are reusable patterns for common content types. Authors can call
// these knots from their dialogue files, or use them as templates.
//
// PATTERN 1: Location description with conditional detail
// --------------------------------------------------------
//   ==="" location_the_grove ===
//   Ancient oaks tower overhead. # type:environment # location:the_grove
//   A circle of standing stones marks the heart of the grove. # type:environment
//   {moathouse_explored:
//       The grove feels quieter now, as if the forest itself is listening. # type:atmosphere
//   }
//   -> DONE
//
// PATTERN 2: NPC entrance with stage direction
// --------------------------------------------------------
//   === start ===
//   The grove is silent but for birdsong. # type:atmosphere
//   {not met_before:
//       A figure in weathered robes emerges from behind the oaks. # type:stage_direction
//   - else:
//       The druid is where you left him, tending the cairn. # type:narration
//   }
//   -> greeting
//
// PATTERN 3: Object examination
// --------------------------------------------------------
//   === examine_cairn ===
//   A low cairn of river stones, carefully stacked. # type:examine # object:offering_cairn
//   Small offerings rest on top — dried herbs, a clay cup, a few coppers. # type:examine
//   {donated:
//       Your own offering sits among them. # type:examine
//   }
//   -> DONE
//
// PATTERN 4: Atmospheric shift during dialogue
// --------------------------------------------------------
//   === temple_response ===
//   The wind dies. Even the birds fall silent. # type:atmosphere
//   Then your cause is just. # speaker:jaroo # mood:grave
//
// PATTERN 5: Environment reacting to game state
// --------------------------------------------------------
//   === post_combat_grove ===
//   {getCharacterState("troll") == 1:
//       The grove feels lighter now, as though a shadow has passed. # type:atmosphere
//   - else:
//       An unease hangs in the air. Something prowls nearby. # type:atmosphere # mood:tense
//   }
//   -> DONE
//
// ============================================================================
