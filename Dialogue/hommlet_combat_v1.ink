// ============================================================================
// Hommlet Combat Narration
// FILE: hommlet_combat_v1.ink
// ============================================================================
// Provides narrative text for combat events: attacks, damage, wounds, deaths,
// critical hits, misses, and spell effects.
//
// The game engine loads this as a Story and diverts to knots based on
// combat events. Variables are set before each divert.
//
// AUTHORS: Add new weapon/attack descriptions, combat flourishes, etc.
// WorldBuilder imports the compiled .ink.json and validates entity references.
//
// Usage from game engine:
//   story.variablesState["attacker_name"] = "Jaroo"
//   story.variablesState["damage_type"] = "slashing"
//   story.variablesState["damage_amount"] = 12
//   story.ChoosePathString("melee_hit")
// ============================================================================
INCLUDE hommlet_world_v1.ink

// File identifier for WorldBuilder validation
VAR INK_FILE_ID = "hommlet_combat_v1"

// === COMBAT CONTEXT ===
// Set by game engine before each narration call.
VAR attacker_name = "attacker"
VAR target_name = "target"
VAR weapon_name = "weapon"
VAR damage_type = "slashing"
VAR damage_amount = 0
VAR is_critical = false
VAR hit_location = "torso"       // head, torso, left_arm, right_arm, left_leg, right_leg
VAR target_hp_percent = 100      // 0-100, after damage applied
VAR attacker_is_player = true
VAR spell_name = ""

-> start

=== start ===
-> END


// ============================================================================
// MELEE ATTACKS
// ============================================================================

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
- else:
    The projectile finds a gap in {target_name}'s defences, striking true. # type:narration
}

-> damage_severity


// ============================================================================
// DAMAGE SEVERITY (called after hit narration)
// ============================================================================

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
// SPELL COMBAT NARRATION
// ============================================================================
// These provide narration for spells used in combat. They complement the
// hit_description/miss_description/cast_description in world_spells.md.
// The game engine can use EITHER the template strings OR these Ink knots.

=== spell_hit ===
{spell_name:
- "magic_missile":
    Glowing darts streak from {attacker_name}'s fingertips, unerringly striking {target_name}. # type:narration # effect:force_impact
- "burning_hands":
    Fire erupts from {attacker_name}'s outstretched hands, washing over {target_name} in a roaring wave. # type:narration # effect:fire_burst
- "guiding_bolt":
    A bolt of divine light sears through the air and strikes {target_name}. Glowing motes cling to them, marking them. # type:narration # effect:radiant_burst
- "cure_wounds":
    {attacker_name} places a hand on {target_name}. Warm light flows into the wound. # type:narration # effect:healing
- "fireball":
    A bead of fire streaks from {attacker_name}'s finger and detonates. The blast engulfs {target_name}. # type:narration # effect:fire_explosion # audio:explosion
- "lightning_bolt":
    A blinding arc of lightning tears from {attacker_name}, searing through {target_name}. # type:narration # effect:lightning # audio:thunder
- "sacred_flame":
    Divine fire descends from above, engulfing {target_name} in radiant light. # type:narration # effect:radiant_burst
- "entangle":
    Thorny vines erupt from the ground, wrapping around {target_name}'s legs. # type:narration # effect:nature_burst
- "call_lightning":
    A bolt crashes down from the storm cloud, striking {target_name} where they stand. # type:narration # effect:lightning # audio:thunder
- else:
    {attacker_name}'s spell strikes {target_name}. # type:narration
}

-> damage_severity

=== spell_miss ===
{spell_name:
- "fire_bolt":
    A bolt of fire sizzles past {target_name}, scorching the ground behind them. # type:narration
- "ray_of_frost":
    The frigid ray passes wide, leaving a trail of frost in the air. # type:narration
- "scorching_ray":
    One of {attacker_name}'s fiery rays sails past {target_name}, trailing smoke. # type:narration
- "guiding_bolt":
    The bolt of light flashes past {target_name}, illuminating the battlefield briefly. # type:narration
- else:
    {attacker_name}'s spell goes wide. # type:narration
}
-> DONE

=== spell_save_success ===
{spell_name:
- "fireball":
    {target_name} throws themselves clear of the worst of the blast. # type:narration
- "lightning_bolt":
    {target_name} dives aside as the lightning crackles past. # type:narration
- "hold_person":
    {target_name} shakes off the paralysis through sheer will. # type:narration
- "entangle":
    {target_name} tears free of the grasping vines. # type:narration
- else:
    {target_name} resists the worst of the effect. # type:narration
}
-> DONE

=== spell_save_failure ===
{spell_name:
- "fireball":
    The full fury of the explosion washes over {target_name}. # type:narration
- "lightning_bolt":
    The full force of the lightning courses through {target_name}. # type:narration
- "hold_person":
    {target_name} stands frozen, eyes darting in panic. # type:narration
- "entangle":
    The vegetation wraps tight around {target_name}, binding them fast. # type:narration
- else:
    The spell takes full effect on {target_name}. # type:narration
}
-> DONE


// ============================================================================
// SPELL CASTING AMBIENT (non-combat)
// ============================================================================

=== spell_cast_ambient ===
{spell_name:
- "cure_wounds":
    Warm light gathers around {attacker_name}'s hands, then flows gently into {target_name}. # type:stage_direction # effect:healing
- "bless":
    {attacker_name} speaks words of blessing. A faint golden nimbus settles over the party. # type:stage_direction # effect:buff_applied
- "guidance":
    {attacker_name} touches {target_name}'s brow. A moment of clarity passes between them. # type:stage_direction
- "light":
    {attacker_name} touches the object, and it begins to glow with a steady, warm radiance. # type:stage_direction # light:bright
- "goodberry":
    {attacker_name} cups their hands. Ten small, faintly glowing berries appear. # type:stage_direction
- "mage_armor":
    Symbols shimmer in the air around {target_name}, then fade. An invisible shield remains. # type:stage_direction # effect:buff_applied
- "barkskin":
    {target_name}'s skin takes on a rough, bark-like texture. # type:stage_direction # effect:buff_applied
- else:
    {attacker_name} casts {spell_name}. # type:stage_direction
}
-> DONE


// ============================================================================
// WOUND DESCRIPTIONS BY HIT LOCATION
// ============================================================================
// Called when the game engine wants a detailed wound description
// (e.g. for character status panel, post-combat summary)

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
    - else: A wound to the left arm. # type:examine
    }
- "right_arm":
    {damage_type:
    - "slashing": A cut along the upper arm. Blood runs to the wrist. # type:examine
    - "bludgeoning": A deep bruise on the shoulder. Movement is painful. # type:examine
    - else: A wound to the right arm. # type:examine
    }
- "left_leg":
    A wound to the left leg. Movement is slowed. # type:examine
- "right_leg":
    A wound to the right leg. Each step draws a wince. # type:examine
- else:
    A wound. # type:examine
}
-> DONE


// ============================================================================
// COMBAT FLOW MOMENTS
// ============================================================================

=== combat_start ===
Steel clears leather. Stances widen. The air sharpens. # type:atmosphere # audio:combat_start
-> DONE

=== combat_round_start ===
// Called at top of each combat round. Game sets current_round VAR.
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
