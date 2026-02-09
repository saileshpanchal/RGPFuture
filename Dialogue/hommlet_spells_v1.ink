// ============================================================================
// Hommlet Spell Narration
// FILE: hommlet_spells_v1.ink
// ============================================================================
//
// PURPOSE:
//   Narrative text for ALL spell-related events: casting, hits, misses,
//   saves, critical successes, misfires, concentration, and counterspelling.
//
// SCOPE:
//   - Spell casting (verbal, somatic, material components)
//   - Spell attacks (hits and misses)
//   - Saving throw outcomes (success/failure)
//   - Critical success (natural 1 on save)
//   - Critical failure / misfires (natural 1 on attack)
//   - Concentration mechanics
//   - Counterspelling
//   - Spell resistance and immunity
//
// OUT OF SCOPE (see hommlet_combat_v1.ink):
//   - Physical weapon attacks
//   - Non-magical damage
//
// ============================================================================
//
// AUTHOR GUIDE:
//
// 1. ADDING A NEW SPELL
//    Create a knot named cast_<spell_id>:
//
//      === cast_your_spell ===
//      {caster_name} performs the casting. # type:stage_direction # action:casting
//      ~ playSound("spell_sound_id")
//      The spell effect description. # type:narration # effect:effect_id
//      -> DONE
//
//    Then add hit/miss/save knots as needed:
//      === your_spell_hit ===
//      === your_spell_miss ===
//      === your_spell_save_success ===
//      === your_spell_save_failure ===
//
// 2. SPELL KNOT NAMING CONVENTION
//      cast_<spell_id>           - Casting animation/description
//      <spell_id>_hit            - Attack roll succeeded
//      <spell_id>_miss           - Attack roll failed
//      <spell_id>_save_success   - Target saved
//      <spell_id>_save_failure   - Target failed save
//      <spell_id>_critical       - Critical success (nat 1 on save)
//
// 3. REUSING DAMAGE SEVERITY
//    After damage spells, divert to damage_severity for wound context:
//      -> damage_severity
//
// 4. REQUIRED TAGS
//    Every line must have a # type: tag:
//      # type:narration       - Third-person spell effect
//      # type:stage_direction - Casting gesture/movement
//      # type:atmosphere      - Environmental change from spell
//      # type:internal        - Caster/target thoughts
//
// 5. RECOMMENDED TAGS
//      # action:casting       - Triggers casting animation
//      # effect:<effect_id>   - Triggers particle effect
//      # audio:<sound_id>     - Plays sound via playSound()
//
// 6. SCHOOLS OF MAGIC
//    Organize spells by school for easier navigation:
//      - Evocation (damage spells)
//      - Necromancy (life drain, undead)
//      - Abjuration (protection, dispel)
//      - Conjuration (summoning, creation)
//      - Enchantment (mind control, charm)
//      - Illusion (deception, invisibility)
//      - Divination (detection, knowledge)
//      - Transmutation (transformation, buffs)
//
// ============================================================================
//
// GAME ENGINE USAGE:
//
//   // Set context before diverting
//   story.variablesState["caster_name"] = "Jaroo"
//   story.variablesState["target_name"] = "Goblin"
//   story.variablesState["spell_name"] = "fireball"
//   story.variablesState["spell_school"] = "evocation"
//   story.variablesState["is_critical_success"] = false
//   story.variablesState["target_hp_percent"] = 30
//
//   // Divert to spell knot
//   story.ChoosePathString("cast_fireball")
//
//   // Or for outcomes
//   story.ChoosePathString("fireball_save_failure")
//
// ============================================================================
INCLUDE hommlet_world_v1.ink

// File identifier for WorldBuilder validation
VAR INK_FILE_ID = "hommlet_spells_v1"

// === SPELL CONTEXT ===
// Set by game engine before each narration call. Do NOT modify in Ink.
VAR caster_name = "caster"
VAR target_name = "target"
VAR spell_name = ""
VAR spell_school = "evocation"
VAR spell_level = 1
VAR caster_level = 1
VAR is_critical_success = false        // Target rolled natural 1 on save
VAR is_critical_failure = false        // Caster rolled natural 1 on attack
VAR is_concentration = false
VAR damage_dealt = 0
VAR healing_done = 0
VAR save_dc = 15
VAR targets_affected = 1
VAR target_hp_percent = 100            // For damage_severity after spell damage

-> _spells_entry

=== _spells_entry ===
// Default entry — game engine should divert to specific knots directly (cast_fireball, etc.)
-> END


// ============================================================================
// SHARED: DAMAGE SEVERITY (reused after damaging spells)
// ============================================================================
// Divert here after spell damage to add wound context.
// Variables used: target_hp_percent, target_name

=== damage_severity ===
{target_hp_percent:
- 0:
    -> spell_kill
- else:
    {target_hp_percent <= 10:
        {target_name} staggers, barely standing. # type:narration # mood:desperate
    - else:
        {target_hp_percent <= 25:
            {target_name} reels from the magical onslaught. They are badly wounded. # type:narration # mood:grave
        - else:
            {target_hp_percent <= 50:
                The spell leaves its mark. {target_name} is hurt but fighting. # type:narration
            }
        }
    }
}
-> DONE

=== spell_kill ===
{target_name} collapses, overwhelmed by arcane power. # type:narration # effect:enemy_death
~ playSound("enemy_death")
-> DONE


// ============================================================================
// EVOCATION: Fire Spells
// ============================================================================

=== cast_fire_bolt ===
{caster_name} hurls a mote of fire from their palm. # type:stage_direction # action:casting
~ playSound("fire_cast")
-> DONE

=== fire_bolt_hit ===
{is_critical_success:
    The bolt strikes true, igniting cloth and searing flesh. {target_name} screams. # type:narration # effect:fire_critical
- else:
    The flame streaks into {target_name}, scorching where it strikes. # type:narration # effect:fire_bolt
}
-> damage_severity

=== fire_bolt_miss ===
The mote of fire sails wide, sputtering out against stone. # type:narration
-> DONE

=== cast_burning_hands ===
{caster_name} spreads their fingers wide. A cone of roaring fire erupts from their palms. # type:stage_direction # action:casting
~ playSound("fire_burst")
The flames wash outward in a fifteen-foot arc, scorching everything in their path. # type:narration # effect:fire_cone
-> DONE

=== burning_hands_save_success ===
{target_name} shields their face, escaping the worst of the flames. # type:narration
-> DONE

=== burning_hands_save_failure ===
Fire washes over {target_name} in a roaring wave. # type:narration # effect:fire_burst
-> damage_severity

=== cast_scorching_ray ===
{caster_name} points with two fingers. Rays of searing fire lance from each fingertip. # type:stage_direction # action:casting
~ playSound("fire_beam")
-> DONE

=== scorching_ray_hit ===
{is_critical_success:
    Both rays find their mark perfectly — one to the chest, one to the head. {target_name} staggers, wreathed in flame. # type:narration # effect:fire_critical
- else:
    The fiery beam sears into {target_name}, trailing smoke. # type:narration # effect:fire_beam
}
-> damage_severity

=== scorching_ray_miss ===
The ray sizzles past {target_name}, scorching the ground behind them. # type:narration
-> DONE

=== cast_fireball ===
{caster_name} traces a tiny bead of fire between their fingers. It streaks toward the target, trailing sparks. # type:stage_direction # action:casting
~ playSound("fireball_launch")
-> DONE

=== fireball_detonate ===
{is_critical_success:
    The explosion is catastrophic — a perfect sphere of flame that consumes everything. Those caught at the centre have no chance. # type:narration # effect:fire_explosion
- else:
    The bead detonates. A sphere of fire blooms outward, devouring air and armour alike. # type:narration # effect:fire_explosion # audio:explosion
}
-> DONE

=== fireball_save_success ===
{target_name} throws themselves clear of the worst of the blast. Singed but not broken. # type:narration
-> DONE

=== fireball_save_failure ===
The full fury of the explosion washes over {target_name}. # type:narration
-> damage_severity


// ============================================================================
// EVOCATION: Lightning/Force Spells
// ============================================================================

=== cast_magic_missile ===
{caster_name} extends a finger. Three darts of pure force streak from the fingertip, unerring and swift. # type:stage_direction # action:casting
~ playSound("spell_force")
-> DONE

=== magic_missile_hit ===
// Magic missile always hits — no miss knot needed
Glowing darts streak from {caster_name}'s fingertips, unerringly striking {target_name}. # type:narration # effect:force_impact
-> damage_severity

=== cast_shocking_grasp ===
Lightning crackles around {caster_name}'s hand as they reach for {target_name}. # type:stage_direction # action:casting
~ playSound("lightning_touch")
-> DONE

=== shocking_grasp_hit ===
{is_critical_success:
    The touch lands perfectly. Current surges through {target_name}, locking muscles and searing nerves. # type:narration # effect:lightning_critical
- else:
    {caster_name}'s hand connects. Lightning discharges with a sharp crack. # type:narration # effect:lightning_touch
}
-> damage_severity

=== shocking_grasp_miss ===
{caster_name}'s crackling hand grasps empty air. The charge dissipates harmlessly. # type:narration
-> DONE

=== cast_lightning_bolt ===
{caster_name}'s hands crackle with gathering charge. A blinding arc of lightning tears from their fingertips. # type:stage_direction # action:casting
~ playSound("lightning_crack")
The bolt sears through the air in a straight line, leaving the smell of ozone and burning. # type:narration # effect:lightning # audio:thunder
-> DONE

=== lightning_bolt_save_success ===
{target_name} dives aside as the lightning crackles past. # type:narration
-> DONE

=== lightning_bolt_save_failure ===
The full force of the lightning courses through {target_name}. Muscles seize. Armour glows red. # type:narration
-> damage_severity

=== cast_ray_of_frost ===
{caster_name} extends a hand. A frigid ray, pale as winter, shoots from their palm. # type:stage_direction # action:casting
~ playSound("frost_cast")
-> DONE

=== ray_of_frost_hit ===
{is_critical_success:
    Ice spreads from the point of impact, cracking and crawling across {target_name}'s armour. They slow, frost riming their joints. # type:narration # effect:frost_critical
- else:
    The ray strikes {target_name}. Cold bites deep, numbing where it touches. # type:narration # effect:frost_ray
}
-> damage_severity

=== ray_of_frost_miss ===
The frigid ray passes wide, leaving a trail of frost in the air. # type:narration
-> DONE


// ============================================================================
// NECROMANCY
// ============================================================================

=== cast_chill_touch ===
{caster_name}'s hand turns pale as death. A ghostly claw extends from their fingertips. # type:stage_direction # action:casting
~ playSound("necrotic_cast")
-> DONE

=== chill_touch_hit ===
The spectral hand passes through {target_name}'s defences, clutching at their life force. # type:narration # effect:necrotic_touch
{target_name} feels cold spread through their chest — a cold that has nothing to do with temperature. # type:internal
-> damage_severity

=== chill_touch_miss ===
The ghostly hand passes through where {target_name} was a moment before, then fades. # type:narration
-> DONE

=== cast_inflict_wounds ===
{caster_name} presses a hand against {target_name}. Dark energy pulses from the palm. # type:stage_direction # action:casting
~ playSound("necrotic_burst")
-> DONE

=== inflict_wounds_hit ===
{is_critical_success:
    The necrotic energy courses through {target_name} like poison in the blood. Flesh withers. Veins darken. # type:narration # effect:necrotic_critical
- else:
    Pain blooms from the touch — deep, bone-level agony as the spell drains vitality. # type:narration # effect:necrotic_pulse
}
-> damage_severity

=== inflict_wounds_miss ===
{caster_name}'s dark-wreathed hand fails to connect. The spell's energy disperses. # type:narration
-> DONE


// ============================================================================
// ABJURATION
// ============================================================================

=== cast_shield ===
{caster_name} throws up a hand. A disc of shimmering force springs into existence. # type:stage_direction # action:casting
~ playSound("shield_activate")
The attack deflects harmlessly off the magical barrier. # type:narration # effect:shield_block
-> DONE

=== cast_mage_armor ===
{caster_name} traces symbols in the air. They shimmer briefly, then fade — but the protection remains. # type:stage_direction # action:casting
~ playSound("buff_apply")
An invisible force settles around {target_name} like a second skin. # type:narration # effect:buff_applied
-> DONE

=== cast_protection_from_evil ===
{caster_name} traces a circle in the air, speaking words of warding. # type:stage_direction # action:casting
~ playSound("holy_ward")
A faint golden glow outlines {target_name} for a moment, then fades to invisibility. # type:narration # effect:protection_ward
-> DONE

=== cast_dispel_magic ===
{caster_name} sweeps a hand through the air, speaking a word of unmaking. # type:stage_direction # action:casting
~ playSound("dispel_wave")
{is_critical_success:
    The enchantments unravel completely — every spell, every ward, stripped away. # type:narration # effect:dispel_critical
- else:
    Magical energies shatter and dissipate as the counterspell takes hold. # type:narration # effect:dispel_wave
}
-> DONE


// ============================================================================
// CONJURATION
// ============================================================================

=== cast_grease ===
{caster_name} flicks a bit of pork rind and speaks a word. # type:stage_direction # action:casting
~ playSound("splash_wet")
The ground erupts with slick, magical grease. The footing becomes treacherous. # type:narration # effect:grease_pool
-> DONE

=== grease_save_success ===
{target_name} catches themselves, arms windmilling, but stays upright. # type:narration
-> DONE

=== grease_save_failure ===
{target_name}'s feet shoot out from under them. They crash to the ground. # type:narration
-> DONE

=== cast_web ===
{caster_name} spreads their fingers. Thick, sticky strands of webbing shoot forth. # type:stage_direction # action:casting
~ playSound("web_cast")
The webs cling to walls, floor, and anything caught between them. # type:narration # effect:web_fill
-> DONE

=== web_save_success ===
{target_name} tears free of the grasping webs, leaving shredded strands behind. # type:narration
-> DONE

=== web_save_failure ===
The webs wrap tight around {target_name}. Each movement tangles them further. # type:narration
-> DONE

=== cast_stinking_cloud ===
{caster_name} produces a rotten egg and crushes it. Yellow vapour billows outward. # type:stage_direction # action:casting
~ playSound("poison_cloud")
The stench is overwhelming — eyes water, stomachs churn, throats close. # type:atmosphere # effect:poison_cloud
-> DONE


// ============================================================================
// ENCHANTMENT
// ============================================================================

=== cast_sleep ===
{caster_name} makes a casting gesture. A mist of rose petals and sand drifts toward {target_name}. # type:stage_direction # action:casting
~ playSound("enchant_sleep")
-> DONE

=== sleep_effect ===
{is_critical_success:
    The spell takes hold instantly. {target_name}'s eyes flutter closed. They crumple. # type:narration # effect:sleep_critical
- else:
    Drowsiness washes over {target_name}. Their eyelids grow heavy... # type:narration # effect:sleep_wave
}
-> DONE

=== sleep_save_success ===
{target_name} shakes off the drowsiness with an effort of will. # type:narration
-> DONE

=== cast_hold_person ===
{caster_name} clenches a fist. An invisible force locks around {target_name}'s limbs. # type:stage_direction # action:casting
~ playSound("paralysis_grip")
-> DONE

=== hold_person_effect ===
{is_critical_success:
    {target_name} freezes mid-motion, locked in place like a statue. # type:narration # effect:paralysis_critical
- else:
    {target_name}'s movements slow, then stop. They stand frozen, eyes darting. # type:narration # effect:paralysis
}
-> DONE

=== hold_person_save_success ===
{target_name} strains against the invisible bonds — and breaks free. # type:narration
-> DONE

=== cast_charm_person ===
{caster_name}'s voice takes on a honeyed quality. Their eyes meet {target_name}'s. # type:stage_direction # action:casting
~ playSound("enchant_charm")
-> DONE

=== charm_person_effect ===
{is_critical_success:
    {target_name}'s expression softens. They regard {caster_name} as a trusted friend. # type:narration # effect:charm_critical
- else:
    The hostility fades from {target_name}'s face, replaced by... friendliness? # type:narration # effect:charm_applied
}
-> DONE

=== charm_person_save_success ===
{target_name}'s eyes narrow with suspicion. They felt the enchantment and threw it off. # type:narration
-> DONE

=== cast_command ===
{caster_name} speaks a single word with divine authority. # type:stage_direction # action:casting
~ playSound("divine_command")
-> DONE

=== command_flee ===
The word carries weight beyond sound. {target_name}'s legs move before their mind can object. They run. # type:narration # effect:command_flee
-> DONE

=== command_halt ===
{target_name} freezes in place, compelled by power beyond their will. # type:narration # effect:command_halt
-> DONE


// ============================================================================
// ILLUSION
// ============================================================================

=== cast_minor_illusion ===
{caster_name} gestures. A phantom image appears — convincing to the eye, without substance. # type:stage_direction # action:casting
~ playSound("illusion_shimmer")
-> DONE

=== cast_invisibility ===
{caster_name} touches {target_name}. Light bends around them, and they fade from sight. # type:stage_direction # action:casting
~ playSound("invisibility_fade")
Where {target_name} stood, there is nothing but empty air. # type:narration # effect:invisibility
-> DONE

=== invisibility_ends ===
{target_name} flickers back into visibility, the enchantment broken. # type:narration # effect:visibility_return
-> DONE

=== cast_mirror_image ===
{caster_name} splits into multiple versions of themselves, moving in perfect synchrony. # type:stage_direction # action:casting
~ playSound("illusion_multiply")
-> DONE

=== mirror_image_destroyed ===
One of {caster_name}'s images pops like a soap bubble as the attack passes through. # type:narration # effect:illusion_pop
-> DONE


// ============================================================================
// DIVINATION
// ============================================================================

=== cast_detect_magic ===
{caster_name}'s eyes glow faintly as they open their senses to the weave of magic. # type:stage_direction # action:casting
~ playSound("divination_sense")
Magical auras become visible — faint halos of colour surrounding enchanted things. # type:narration # effect:detect_magic
-> DONE

=== cast_identify ===
{caster_name} runs their fingers over the object, muttering words of analysis. # type:stage_direction # action:casting
~ playSound("divination_reveal")
The item's properties become clear, as if reading a label only they can see. # type:narration
-> DONE


// ============================================================================
// TRANSMUTATION
// ============================================================================

=== cast_enlarge_person ===
{caster_name} speaks words of growth. {target_name} begins to expand. # type:stage_direction # action:casting
~ playSound("transmute_grow")
{target_name} now stands half again their normal size, looming over companions. # type:narration # effect:enlarge
-> DONE

=== cast_reduce_person ===
{caster_name} speaks words of diminishment. {target_name} begins to shrink. # type:stage_direction # action:casting
~ playSound("transmute_shrink")
{target_name} is now half their normal size. # type:narration # effect:reduce
-> DONE

=== cast_haste ===
{caster_name} speaks words of acceleration. The air around {target_name} shimmers. # type:stage_direction # action:casting
~ playSound("transmute_speed")
{target_name} moves faster now — to them, the world has slowed. # type:narration # effect:haste_applied
-> DONE

=== cast_slow ===
{caster_name} makes a dragging gesture. Time thickens around {target_name}. # type:stage_direction # action:casting
~ playSound("transmute_slow")
{target_name}'s movements become sluggish, as if wading through honey. # type:narration # effect:slow_applied
-> DONE


// ============================================================================
// HEALING (Divine/Nature)
// ============================================================================

=== cast_cure_light_wounds ===
{caster_name} places a hand on {target_name}. Warm light gathers beneath the palm. # type:stage_direction # action:casting
~ playSound("heal_minor")
{is_badly_wounded():
    The warmth spreads through torn muscle and broken skin, knitting flesh. # type:narration # effect:healing
- else:
    Minor aches fade. The healing is gentle but certain. # type:narration # effect:healing_minor
}
-> DONE

=== cast_cure_moderate_wounds ===
{caster_name} presses both hands against {target_name}'s wounds. Radiant energy flows. # type:stage_direction # action:casting
~ playSound("heal_moderate")
Wounds close. Bones set. {target_name} gasps as vitality rushes back. # type:narration # effect:healing
-> DONE

=== cast_cure_serious_wounds ===
{caster_name} channels divine power. Brilliant light envelops {target_name}. # type:stage_direction # action:casting
~ playSound("heal_major")
Even grievous wounds seal shut. Colour returns to {target_name}'s face. # type:narration # effect:healing_major
-> DONE

=== cast_cure_wounds ===
// Generic cure wounds (for when level isn't specified)
{caster_name} places a hand on {target_name}. Warm light flows into the wound. # type:stage_direction # action:casting # effect:healing
~ playSound("heal_minor")
-> DONE

=== cast_heal ===
{caster_name} invokes the full power of their faith. Light blazes from every point of contact. # type:stage_direction # action:casting
~ playSound("heal_supreme")
Every wound, every malady, purged in an instant. {target_name} is restored completely. # type:narration # effect:healing_supreme
-> DONE


// ============================================================================
// NATURE/DRUID
// ============================================================================

=== cast_entangle ===
{caster_name} stamps their staff against the ground. Grass and roots answer the call. # type:stage_direction # action:casting
~ playSound("nature_growth")
Vegetation erupts — vines, roots, thorny creepers — grasping at everything. # type:narration # effect:entangle_burst
-> DONE

=== entangle_save_success ===
{target_name} tears free of the grasping plants, leaving shredded leaves behind. # type:narration
-> DONE

=== entangle_save_failure ===
The vines wrap tight around {target_name}'s legs, thorns digging in. They cannot move. # type:narration
-> DONE

=== cast_call_lightning ===
{caster_name} raises their staff to the sky. Storm clouds gather with unnatural speed. # type:stage_direction # action:casting
~ playSound("thunder_gather")
The air grows heavy with static. {caster_name} points — and the sky answers. # type:atmosphere
-> DONE

=== call_lightning_strike ===
A bolt crashes down from the storm cloud, striking {target_name} where they stand. # type:narration # effect:lightning # audio:thunder
-> damage_severity

=== cast_barkskin ===
{caster_name} touches {target_name}'s arm. The skin roughens, taking on the texture of oak. # type:stage_direction # action:casting
~ playSound("nature_protection")
{target_name}'s hide is now thick and woody. Blades will find it harder to cut. # type:narration # effect:barkskin_applied
-> DONE

=== cast_goodberry ===
{caster_name} cups their hands. Ten small berries appear, glowing faintly with life. # type:stage_direction # action:casting
~ playSound("nature_create")
Each berry holds a day's sustenance — and a touch of healing magic. # type:narration
-> DONE

=== cast_flame_blade ===
{caster_name} extends their hand. A blade of pure flame materialises, crackling and hungry. # type:stage_direction # action:casting
~ playSound("fire_blade_ignite")
The weapon sheds wavering light, leaving trails of fire in the air. # type:narration # effect:flame_blade # light:bright
-> DONE

=== cast_produce_flame ===
{caster_name} opens their palm. A small flame blooms there, casting warm light. # type:stage_direction # action:casting
~ playSound("fire_small")
The flame can be hurled or held. It is both weapon and torch. # type:narration # light:bright
-> DONE


// ============================================================================
// DIVINE COMBAT
// ============================================================================

=== cast_guiding_bolt ===
{caster_name} raises a hand. A bolt of radiant energy forms and streaks forth. # type:stage_direction # action:casting
~ playSound("radiant_launch")
-> DONE

=== guiding_bolt_hit ===
{is_critical_success:
    The divine bolt strikes squarely. Radiant light explodes. Glowing motes mark {target_name} for death. # type:narration # effect:radiant_critical
- else:
    A bolt of divine light sears through the air and strikes {target_name}. Glowing motes cling to them. # type:narration # effect:radiant_burst
}
-> damage_severity

=== guiding_bolt_miss ===
The bolt of radiant light flashes past {target_name}, illuminating the battlefield briefly. # type:narration
-> DONE

=== cast_sacred_flame ===
{caster_name} calls upon their deity. Divine fire descends from above. # type:stage_direction # action:casting
~ playSound("divine_fire")
-> DONE

=== sacred_flame_effect ===
{is_critical_success:
    The sacred flame engulfs {target_name}. They burn with holy fire no armour can deflect. # type:narration # effect:radiant_critical
- else:
    Divine fire descends from above, engulfing {target_name} in radiant light. # type:narration # effect:radiant_burst
}
-> damage_severity

=== sacred_flame_save_success ===
{target_name} twists aside. The sacred fire scorches the ground where they stood. # type:narration
-> DONE

=== cast_spiritual_weapon ===
{caster_name} speaks a prayer. A spectral weapon — their faith made manifest — appears. # type:stage_direction # action:casting
~ playSound("divine_summon")
The ghostly armament hovers, awaiting command. # type:narration # effect:spiritual_weapon
-> DONE

=== cast_bless ===
{caster_name} speaks words of blessing. A faint golden nimbus settles over the party. # type:stage_direction # action:casting # effect:buff_applied
~ playSound("buff_apply")
-> DONE

=== cast_guidance ===
{caster_name} touches {target_name}'s brow. A moment of clarity passes between them. # type:stage_direction # action:casting
~ playSound("buff_apply")
-> DONE

=== cast_light ===
{caster_name} touches the object. It begins to glow with steady, warm radiance. # type:stage_direction # action:casting # light:bright
~ playSound("buff_apply")
-> DONE


// ============================================================================
// SPELL MISHAPS (Critical Failures - caster rolled natural 1)
// ============================================================================
// Called when caster rolls natural 1 on spell attack.
// Variables used: spell_school, caster_name

=== spell_misfire ===
{spell_school:
- "evocation": -> spell_misfire_evocation
- "necromancy": -> spell_misfire_necromancy
- "enchantment": -> spell_misfire_enchantment
- "conjuration": -> spell_misfire_conjuration
- "illusion": -> spell_misfire_illusion
- "transmutation": -> spell_misfire_transmutation
- else: -> spell_misfire_generic
}

=== spell_misfire_evocation ===
The spell erupts prematurely. Raw magical energy discharges wildly. # type:narration # effect:spell_backfire
~ playSound("spell_fizzle")
{caster_name} staggers, singed by their own magic. # type:stage_direction
-> DONE

=== spell_misfire_necromancy ===
The necrotic energy twists back upon the caster. # type:narration # effect:spell_backfire
~ playSound("necrotic_feedback")
{caster_name}'s hand withers momentarily. They feel the chill of the grave. # type:stage_direction
-> DONE

=== spell_misfire_enchantment ===
The enchantment rebounds. {caster_name}'s own mind clouds for a moment. # type:narration # effect:spell_backfire
~ playSound("enchant_feedback")
They shake their head, clearing the fog. The spell is wasted. # type:stage_direction
-> DONE

=== spell_misfire_conjuration ===
The summoned energy arrives — but not where intended. # type:narration # effect:spell_backfire
~ playSound("conjure_wild")
The magical effect manifests somewhere random and useless. # type:narration
-> DONE

=== spell_misfire_illusion ===
The illusion flickers into being — malformed, obviously false. # type:narration
~ playSound("illusion_fail")
It dissipates before it can convince anyone. # type:narration # effect:illusion_pop
-> DONE

=== spell_misfire_transmutation ===
The transformation energy twists in on itself. # type:narration # effect:spell_backfire
~ playSound("transmute_fail")
{caster_name} feels their own form waver, then stabilise. The spell fails. # type:stage_direction
-> DONE

=== spell_misfire_generic ===
The spell fizzles. Magical energy dissipates harmlessly. # type:narration
~ playSound("spell_fizzle")
-> DONE

=== spell_misfire_divine ===
The prayer goes unanswered. Perhaps the deity is displeased. # type:narration
~ playSound("silence")
{caster_name} feels a cold absence where divine power should have been. # type:internal
-> DONE


// ============================================================================
// CONCENTRATION
// ============================================================================

=== concentration_start ===
{caster_name}'s eyes narrow in concentration. The spell persists as long as they focus. # type:narration # effect:concentrating
-> DONE

=== concentration_maintained ===
Despite the blow, {caster_name} holds their focus. The spell persists. # type:narration
-> DONE

=== concentration_broken ===
{caster_name}'s focus shatters. The spell they were maintaining unravels. # type:narration
~ playSound("spell_fizzle")
-> DONE


// ============================================================================
// COUNTERSPELLING
// ============================================================================

=== counterspell_success ===
{caster_name} hurls a counter-weave at the forming spell. The magic unravels. # type:stage_direction # action:casting
~ playSound("counterspell_success")
The enemy's spell sputters and dies mid-casting. # type:narration
-> DONE

=== counterspell_failure ===
{caster_name} attempts to counter the spell, but the opposing magic is too powerful. # type:stage_direction
~ playSound("spell_fizzle")
The enemy's spell completes despite the interference. # type:narration
-> DONE


// ============================================================================
// SPELL RESISTANCE / IMMUNITY
// ============================================================================

=== spell_resisted ===
The spell strikes {target_name} — and dissipates harmlessly against their magic resistance. # type:narration
-> DONE

=== spell_immunity ===
The spell washes over {target_name} without effect. They are immune. # type:narration
-> DONE

=== save_natural_20 ===
{target_name} shrugs off the spell entirely, seemingly untouched. # type:narration
-> DONE

=== save_natural_1 ===
{target_name} is caught completely off-guard. The spell strikes with devastating effect. # type:narration # effect:critical
-> DONE


// ============================================================================
// AREA OF EFFECT
// ============================================================================

=== aoe_multiple_targets ===
{targets_affected} creatures are caught in the spell's effect. # type:narration
-> DONE

=== aoe_environment_effect ===
The area is transformed by magic. What was solid ground is now treacherous. # type:environment
-> DONE

=== aoe_lingering_effect ===
The spell persists, filling the area with magical energy. # type:atmosphere
-> DONE

