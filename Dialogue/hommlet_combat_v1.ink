// ============================================================================
// Hommlet Combat Narration (Physical Combat Only)
// FILE: hommlet_combat_v1.ink
// ============================================================================
//
// PURPOSE:
//   Narrative text for PHYSICAL combat: melee attacks, ranged attacks, damage,
//   wounds, critical hits, death, and combat flow (initiative, victory, defeat).
//
// SCOPE:
//   - Melee weapons (swords, axes, maces, etc.)
//   - Ranged weapons (bows, crossbows, thrown)
//   - Physical damage types (slashing, piercing, bludgeoning)
//   - Hit locations and wound descriptions
//   - Combat flow moments (start, round, victory, defeat, flee)
//
// OUT OF SCOPE (see hommlet_spells_v1.ink):
//   - Spell casting narration
//   - Spell hits/misses
//   - Spell saves
//   - Magical damage types
//
// ============================================================================
//
// AUTHOR GUIDE:
//
// 1. ADDING A NEW WEAPON
//    Add a case to the relevant knot (melee_hit, melee_miss, melee_critical,
//    ranged_hit, ranged_miss, ranged_critical):
//
//      {weapon_name:
//      - "your_weapon_id":
//          Your custom narration here. # type:narration
//      }
//
// 2. ADDING A DAMAGE TYPE
//    Add a case to damage_type switches in melee_hit, melee_miss, melee_critical:
//
//      {damage_type:
//      - "your_damage_type":
//          Your custom narration. # type:narration
//      }
//
// 3. ADDING A HIT LOCATION
//    Add a case to wound_description:
//
//      {hit_location:
//      - "your_location":
//          Your wound description. # type:examine
//      }
//
// 4. REQUIRED TAGS
//    Every line must have a # type: tag. Common values:
//      # type:narration       - Third-person action description
//      # type:stage_direction - Character movement/gesture
//      # type:atmosphere      - Environmental/sensory detail
//      # type:examine         - Detailed inspection text
//      # type:internal        - Player character thoughts
//
// 5. OPTIONAL TAGS
//      # effect:critical_hit  - Trigger visual effect
//      # audio:sound_id       - Play sound effect
//      # mood:desperate       - Emotional context
//
// ============================================================================
//
// GAME ENGINE USAGE:
//
//   // Set context before diverting
//   story.variablesState["attacker_name"] = "Troll"
//   story.variablesState["target_name"] = "Player"
//   story.variablesState["weapon_name"] = "greatclub"
//   story.variablesState["damage_type"] = "bludgeoning"
//   story.variablesState["hit_location"] = "torso"
//   story.variablesState["is_critical"] = false
//   story.variablesState["target_hp_percent"] = 45
//   story.variablesState["attacker_is_player"] = false
//
//   // Divert to appropriate knot
//   story.ChoosePathString("melee_hit")
//
// ============================================================================
INCLUDE hommlet_world_v1.ink

// File identifier for WorldBuilder validation
VAR INK_FILE_ID = "hommlet_combat_v1"

// === COMBAT CONTEXT ===
// Set by game engine before each narration call. Do NOT modify in Ink.
VAR attacker_name = "attacker"
VAR target_name = "target"
VAR weapon_name = "weapon"
VAR damage_type = "slashing"           // slashing, piercing, bludgeoning
VAR damage_amount = 0
VAR is_critical = false
VAR hit_location = "torso"             // head, torso, left_arm, right_arm, left_leg, right_leg
VAR target_hp_percent = 100            // 0-100, after damage applied
VAR attacker_is_player = true

-> _combat_entry

=== _combat_entry ===
// Default entry — game engine should divert to specific knots directly (melee_hit, ranged_hit, etc.)
-> END


// ============================================================================
// MELEE ATTACKS
// ============================================================================
// Knots: melee_hit, melee_miss, melee_critical
// Variables used: weapon_name, damage_type, target_name, hit_location, is_critical

=== melee_hit ===
{is_critical:
    -> melee_critical
}

{damage_type:
- "slashing":
    {weapon_name == "longsword":
        The blade bites deep, cutting a line across {target_name}'s {hit_location}. # type:narration
    - else:
        The {weapon_name} slashes across {target_name}'s {hit_location}. # type:narration
    }
- "piercing":
    The {weapon_name} finds its mark, punching into {target_name}'s {hit_location}. # type:narration
- "bludgeoning":
    The {weapon_name} connects with a heavy crack against {target_name}'s {hit_location}. # type:narration
- else:
    The {weapon_name} strikes {target_name}. # type:narration
}

-> damage_severity

=== melee_miss ===
{damage_type:
- "slashing":
    The {weapon_name} cuts through empty air as {target_name} pulls back. # type:narration
- "piercing":
    The {weapon_name} thrusts wide, missing {target_name} by inches. # type:narration
- "bludgeoning":
    The {weapon_name} swings past {target_name}, its momentum wasted. # type:narration
- else:
    {attacker_name} swings at {target_name} and misses. # type:narration
}
-> DONE

=== melee_critical ===
~ playSound("critical_hit")
A devastating blow. # type:narration # effect:critical_hit

{damage_type:
- "slashing":
    The {weapon_name} cleaves into {target_name}'s {hit_location} with terrible force. # type:narration
- "piercing":
    The {weapon_name} drives deep into {target_name}'s {hit_location}, finding something vital. # type:narration
- "bludgeoning":
    The {weapon_name} crashes into {target_name}'s {hit_location} with bone-breaking force. # type:narration
- else:
    The blow lands with sickening precision. # type:narration
}

-> damage_severity


// ============================================================================
// RANGED ATTACKS
// ============================================================================
// Knots: ranged_hit, ranged_miss, ranged_critical
// Variables used: weapon_name, target_name, hit_location, is_critical

=== ranged_hit ===
{is_critical:
    -> ranged_critical
}

{weapon_name:
- "longbow":
    The arrow strikes {target_name}'s {hit_location} and buries itself to the fletching. # type:narration
- "shortbow":
    The arrow punches into {target_name}'s {hit_location}. # type:narration
- "light_crossbow":
    The bolt slams into {target_name}'s {hit_location} with mechanical precision. # type:narration
- "heavy_crossbow":
    The heavy bolt hammers into {target_name}, staggering them. # type:narration
- "throwing_axe":
    The axe tumbles through the air and bites into {target_name}'s {hit_location}. # type:narration
- "javelin":
    The javelin punches through {target_name}'s guard, embedding in their {hit_location}. # type:narration
- "dagger":
    The thrown dagger spins once and sinks into {target_name}'s {hit_location}. # type:narration
- "sling":
    The sling stone cracks against {target_name}'s {hit_location}. # type:narration
- else:
    The projectile strikes {target_name}. # type:narration
}

-> damage_severity

=== ranged_miss ===
{weapon_name:
- "longbow":
    The arrow whistles past {target_name} and clatters against stone behind them. # type:narration
- "shortbow":
    The arrow flies wide, burying itself in the ground. # type:narration
- "light_crossbow":
    The bolt zips past {target_name}'s head with a sharp whisper. # type:narration
- "heavy_crossbow":
    The heavy bolt thuds into the wall behind {target_name}. # type:narration
- "throwing_axe":
    The axe spins past {target_name} and clatters to the floor. # type:narration
- "javelin":
    The javelin sails wide and skitters across the ground. # type:narration
- "sling":
    The sling stone whizzes past harmlessly. # type:narration
- else:
    The shot goes wide. # type:narration
}
-> DONE

=== ranged_critical ===
~ playSound("critical_hit")
A perfect shot. # type:narration # effect:critical_hit

{weapon_name:
- "longbow":
    The arrow takes {target_name} in the {hit_location} with devastating accuracy. The force nearly spins them around. # type:narration
- "shortbow":
    The arrow finds a gap in armour, sinking deep into {target_name}'s {hit_location}. # type:narration
- "heavy_crossbow":
    The heavy bolt punches clean through {target_name}'s defence. # type:narration
- else:
    The projectile finds a gap in {target_name}'s defences, striking true. # type:narration
}

-> damage_severity


// ============================================================================
// DAMAGE SEVERITY
// ============================================================================
// Called after hit narration. Adds context based on how wounded the target is.
// Variables used: target_hp_percent, target_name

=== damage_severity ===
{target_hp_percent:
- 0:
    -> target_death
- else:
    {target_hp_percent <= 10:
        {target_name} staggers, barely standing. Blood runs freely. # type:narration # mood:desperate
    - else:
        {target_hp_percent <= 25:
            {target_name} reels from the blow. They are badly wounded. # type:narration # mood:grave
        - else:
            {target_hp_percent <= 50:
                {target_name} absorbs the hit with a grunt, but the wound tells. # type:narration
            - else:
                // Above 50% — no extra severity text
            }
        }
    }
}
-> DONE


// ============================================================================
// DEATH / DEFEAT
// ============================================================================
// Called when target_hp_percent reaches 0.
// Variables used: attacker_is_player, is_critical, target_name

=== target_death ===
{attacker_is_player:
    {is_critical:
        {target_name} crumples. The killing blow was swift and merciless. # type:narration # effect:enemy_death
    - else:
        {target_name} sinks to their knees, then falls. The fight leaves them. # type:narration # effect:enemy_death
    }
    ~ playSound("enemy_death")
- else:
    // Enemy kills player's ally or player
    {target_name} falls. # type:narration # effect:ally_death
    ~ playSound("ally_death")
}
-> DONE


// ============================================================================
// WOUND DESCRIPTIONS BY HIT LOCATION
// ============================================================================
// Called for character status panel or post-combat summary.
// Variables used: hit_location, damage_type

=== wound_description ===
{hit_location:
- "head":
    {damage_type:
    - "slashing": A gash across the scalp, bleeding heavily. # type:examine
    - "bludgeoning": A bruise swelling above the temple. # type:examine
    - "piercing": A puncture wound near the jaw. # type:examine
    - else: A wound to the head. # type:examine
    }
- "torso":
    {damage_type:
    - "slashing": A long cut across the ribs, seeping red. # type:examine
    - "bludgeoning": Cracked ribs — breathing hurts. # type:examine
    - "piercing": A deep puncture below the collarbone. # type:examine
    - else: A wound to the torso. # type:examine
    }
- "left_arm":
    {damage_type:
    - "slashing": A slash across the forearm. Grip weakened. # type:examine
    - "bludgeoning": The elbow is swollen and stiff. # type:examine
    - "piercing": A puncture through the bicep. # type:examine
    - else: A wound to the left arm. # type:examine
    }
- "right_arm":
    {damage_type:
    - "slashing": A cut along the upper arm. Blood runs to the wrist. # type:examine
    - "bludgeoning": A deep bruise on the shoulder. Movement is painful. # type:examine
    - "piercing": A stab wound through the forearm. # type:examine
    - else: A wound to the right arm. # type:examine
    }
- "left_leg":
    {damage_type:
    - "slashing": A gash across the thigh. Movement is slowed. # type:examine
    - "bludgeoning": The knee is swollen. Each step is agony. # type:examine
    - "piercing": An arrow shaft protrudes from the calf. # type:examine
    - else: A wound to the left leg. Movement is slowed. # type:examine
    }
- "right_leg":
    {damage_type:
    - "slashing": A deep cut above the ankle. Blood pools in the boot. # type:examine
    - "bludgeoning": The shin is cracked. Walking draws a wince. # type:examine
    - "piercing": A puncture through the thigh muscle. # type:examine
    - else: A wound to the right leg. Each step draws a wince. # type:examine
    }
- else:
    A wound. # type:examine
}
-> DONE


// ============================================================================
// COMBAT FLOW MOMENTS
// ============================================================================
// Called at key points during combat. These set atmosphere and pacing.

=== combat_start ===
Steel clears leather. Stances widen. The air sharpens. # type:atmosphere # audio:combat_start
-> DONE

=== combat_round_start ===
// Called at the top of each combat round. Game may set current_round VAR.
// Override this knot to add round-specific narration.
-> DONE

=== combat_victory ===
The last enemy falls. Silence rushes in to fill the space where violence was. # type:atmosphere
~ playSound("combat_victory")

{is_badly_wounded():
    You are alive. Barely. Blood soaks through your gear. # type:internal
- else:
    {is_wounded():
        You catch your breath. Wounds ache, but you're standing. # type:internal
    - else:
        You lower your weapon. Not a scratch. # type:internal
    }
}
-> DONE

=== combat_defeat ===
Darkness closes in. The ground is cold. # type:narration
~ playSound("combat_defeat")
-> DONE

=== combat_flee ===
You turn and run. Survival over pride. # type:narration
The sounds of pursuit fade behind you — or they don't. # type:atmosphere
-> DONE

=== initiative_rolled ===
Eyes lock. A heartbeat of stillness — then everything moves at once. # type:atmosphere
-> DONE

