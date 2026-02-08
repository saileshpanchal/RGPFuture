// ============================================================================
// Hommlet Spell Narration
// FILE: hommlet_spells_v1.ink
// ============================================================================
// Provides narrative text for spell casting, effects, successes, failures,
// critical successes, misfires, and ongoing effects.
//
// The game engine loads this as a Story and diverts to knots based on
// spell events. Variables are set before each divert.
//
// AUTHORS: Add new spell descriptions, customize effects, etc.
// WorldBuilder imports the compiled .ink.json and validates spell IDs.
//
// Usage from game engine:
//   story.variablesState["caster_name"] = "Jaroo"
//   story.variablesState["target_name"] = "Goblin"
//   story.variablesState["spell_school"] = "evocation"
//   story.ChoosePathString("cast_magic_missile")
// ============================================================================
INCLUDE hommlet_world_v1.ink

// File identifier for WorldBuilder validation
VAR INK_FILE_ID = "hommlet_spells_v1"

// === SPELL CONTEXT ===
// Set by game engine before each narration call.
VAR caster_name = "caster"
VAR target_name = "target"
VAR spell_school = "evocation"
VAR spell_level = 1
VAR caster_level = 1
VAR is_critical_success = false          // Target rolled natural 1 on save
VAR is_critical_failure = false          // Caster rolled natural 1 on attack
VAR is_concentration = false
VAR damage_dealt = 0
VAR healing_done = 0
VAR save_dc = 15
VAR targets_affected = 1

-> start

=== start ===
-> END


// ============================================================================
// EVOCATION SPELLS
// ============================================================================

=== cast_magic_missile ===
{caster_name} extends a finger. Three darts of pure force streak from the fingertip, unerring and swift. # type:stage_direction # action:casting
~ playSound("spell_force")
-> magic_missile_impact

=== magic_missile_impact ===
{is_critical_success:
    The missiles strike with uncanny precision, finding gaps in {target_name}'s defences. The force of impact staggers them. # type:narration # effect:force_critical
- else:
    The glowing darts slam into {target_name}, each impact a hammer-blow of arcane force. # type:narration # effect:force_impact
}
-> DONE

=== cast_burning_hands ===
{caster_name} spreads their fingers wide. A cone of roaring fire erupts from their palms. # type:stage_direction # action:casting
~ playSound("fire_burst")

The flames wash outward in a fifteen-foot arc, scorching everything in their path. # type:narration # effect:fire_cone
-> DONE

=== cast_fireball ===
{caster_name} traces a tiny bead of fire between their fingers. It streaks toward {target_name}, trailing sparks. # type:stage_direction # action:casting
~ playSound("fireball_launch")

{is_critical_success:
    The explosion is catastrophic — a perfect sphere of flame that consumes everything. Those caught at the centre have no chance. # type:narration # effect:fire_explosion
- else:
    The bead detonates. A sphere of fire blooms outward, devouring air and armour alike. # type:narration # effect:fire_explosion # audio:explosion
}
-> DONE

=== fireball_save_success ===
{target_name} throws themselves flat, escaping the worst of the blast. Singed but not broken. # type:narration
-> DONE

=== fireball_save_failure ===
{target_name} disappears in the inferno. When the flames clear, they are still standing — barely — smoke rising from blackened armour. # type:narration
-> DONE

=== cast_lightning_bolt ===
{caster_name}'s hands crackle with gathering charge. A blinding arc of lightning tears from their fingertips. # type:stage_direction # action:casting
~ playSound("lightning_crack")

The bolt sears through the air in a straight line, leaving the smell of ozone and burning in its wake. # type:narration # effect:lightning # audio:thunder
-> DONE

=== lightning_bolt_save_success ===
{target_name} hurls themselves aside as the bolt screams past, close enough to feel the heat. # type:narration
-> DONE

=== lightning_bolt_save_failure ===
The full fury of the lightning courses through {target_name}. Muscles seize. Armour glows red. # type:narration
-> DONE

=== cast_scorching_ray ===
{caster_name} points with two fingers. Rays of searing fire lance from each fingertip. # type:stage_direction # action:casting
~ playSound("fire_beam")

{is_critical_success:
    Both rays find their mark perfectly — one to the chest, one to the head. {target_name} staggers, wreathed in flame. # type:narration # effect:fire_critical
- else:
    The fiery beams streak toward {target_name}, trailing smoke. # type:narration # effect:fire_beam
}
-> DONE

=== scorching_ray_miss ===
The ray sizzles past {target_name}, scorching the ground behind them. # type:narration
-> DONE

=== cast_fire_bolt ===
{caster_name} hurls a mote of fire from their palm. # type:stage_direction # action:casting
~ playSound("fire_cast")

{is_critical_success:
    The bolt strikes true, igniting cloth and searing flesh. {target_name} screams. # type:narration # effect:fire_critical
- else:
    The flame streaks toward {target_name}. # type:narration # effect:fire_bolt
}
-> DONE

=== fire_bolt_miss ===
The mote of fire sails wide, sputtering out against stone. # type:narration
-> DONE

=== cast_ray_of_frost ===
{caster_name} extends a hand. A frigid ray, pale as winter, shoots from their palm. # type:stage_direction # action:casting
~ playSound("frost_cast")

{is_critical_success:
    Ice spreads from the point of impact, cracking and crawling across {target_name}'s armour. They slow, frost riming their joints. # type:narration # effect:frost_critical
- else:
    The ray strikes {target_name}. Cold bites deep, numbing where it touches. # type:narration # effect:frost_ray
}
-> DONE

=== ray_of_frost_miss ===
The frigid ray passes wide, leaving a trail of frost in the air. # type:narration
-> DONE

=== cast_shocking_grasp ===
Lightning crackles around {caster_name}'s hand as they reach for {target_name}. # type:stage_direction # action:casting
~ playSound("lightning_touch")

{is_critical_success:
    The touch lands perfectly. Current surges through {target_name}, locking muscles and searing nerves. They cannot break away. # type:narration # effect:lightning_critical
- else:
    {caster_name}'s hand connects. Lightning discharges with a sharp crack. # type:narration # effect:lightning_touch
}
-> DONE

=== shocking_grasp_miss ===
{caster_name}'s crackling hand grasps empty air. The charge dissipates harmlessly. # type:narration
-> DONE


// ============================================================================
// NECROMANCY SPELLS
// ============================================================================

=== cast_chill_touch ===
{caster_name}'s hand turns pale as death. A ghostly claw extends from their fingertips. # type:stage_direction # action:casting
~ playSound("necrotic_cast")

The spectral hand passes through {target_name}'s defences, clutching at their life force. # type:narration # effect:necrotic_touch

{target_name} feels cold spread through their chest — a cold that has nothing to do with temperature. # type:internal
-> DONE

=== chill_touch_miss ===
The ghostly hand passes through where {target_name} was a moment before, then fades. # type:narration
-> DONE

=== cast_inflict_wounds ===
{caster_name} presses a hand against {target_name}. Dark energy pulses from the palm. # type:stage_direction # action:casting
~ playSound("necrotic_burst")

{is_critical_success:
    The necrotic energy courses through {target_name} like poison in the blood. Flesh withers. Veins darken. # type:narration # effect:necrotic_critical
- else:
    Pain blooms from the touch — deep, bone-level agony as the spell drains vitality. # type:narration # effect:necrotic_pulse
}
-> DONE

=== inflict_wounds_miss ===
{caster_name}'s dark-wreathed hand fails to connect. The spell's energy disperses. # type:narration
-> DONE


// ============================================================================
// ABJURATION SPELLS
// ============================================================================

=== cast_shield ===
{caster_name} throws up a hand. A disc of shimmering force springs into existence between them and the attack. # type:stage_direction # action:casting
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

A faint golden glow outlines {target_name} for a moment, then fades to invisibility. The protection remains. # type:narration # effect:protection_ward
-> DONE

=== cast_dispel_magic ===
{caster_name} sweeps a hand through the air, speaking a word of unmaking. # type:stage_direction # action:casting
~ playSound("dispel_wave")

{is_critical_success:
    The enchantments unravel completely — every spell, every ward, every protection stripped away in an instant. # type:narration # effect:dispel_critical
- else:
    Magical energies shatter and dissipate as the counterspell takes hold. # type:narration # effect:dispel_wave
}
-> DONE


// ============================================================================
// CONJURATION SPELLS
// ============================================================================

=== cast_grease ===
{caster_name} flicks a bit of pork rind and speaks a word. # type:stage_direction # action:casting

The ground beneath {target_name} erupts with slick, magical grease. The footing becomes treacherous. # type:narration # effect:grease_pool
~ playSound("splash_wet")
-> DONE

=== grease_save_success ===
{target_name} catches themselves, arms windmilling, but stays upright on the slick surface. # type:narration
-> DONE

=== grease_save_failure ===
{target_name}'s feet shoot out from under them. They crash to the ground in the slippery mess. # type:narration
-> DONE

=== cast_web ===
{caster_name} spreads their fingers. Thick, sticky strands of webbing shoot forth, filling the area. # type:stage_direction # action:casting
~ playSound("web_cast")

The webs cling to walls, floor, and anything caught between them. # type:narration # effect:web_fill
-> DONE

=== web_save_failure ===
{target_name} struggles against the webbing, but each movement only tangles them further. They are caught. # type:narration
-> DONE

=== cast_stinking_cloud ===
{caster_name} produces a rotten egg and crushes it. A billowing cloud of nauseating yellow vapour spreads outward. # type:stage_direction # action:casting
~ playSound("poison_cloud")

The stench is overwhelming — eyes water, stomachs churn, throats close. # type:atmosphere # effect:poison_cloud
-> DONE


// ============================================================================
// ENCHANTMENT SPELLS
// ============================================================================

=== cast_sleep ===
{caster_name} makes a casting gesture and whispers words of drowsiness. A fine mist of rose petals and sand drifts toward {target_name}. # type:stage_direction # action:casting
~ playSound("enchant_sleep")

{is_critical_success:
    The spell takes hold instantly. {target_name}'s eyes flutter closed before they can resist. They crumple. # type:narration # effect:sleep_critical
- else:
    Drowsiness washes over {target_name}. Their eyelids grow heavy... # type:narration # effect:sleep_wave
}
-> DONE

=== sleep_save_success ===
{target_name} shakes off the drowsiness with an effort of will. They remain standing. # type:narration
-> DONE

=== cast_hold_person ===
{caster_name} clenches a fist. An invisible force locks around {target_name}'s limbs. # type:stage_direction # action:casting
~ playSound("paralysis_grip")

{is_critical_success:
    {target_name} freezes mid-motion, locked in place like a statue. Not a muscle will obey them. # type:narration # effect:paralysis_critical
- else:
    {target_name}'s movements slow, then stop. They stand frozen, eyes darting in panic. # type:narration # effect:paralysis
}
-> DONE

=== hold_person_save_success ===
{target_name} strains against the invisible bonds — and breaks free. The paralysis shatters. # type:narration
-> DONE

=== cast_charm_person ===
{caster_name}'s voice takes on a honeyed quality. Their eyes meet {target_name}'s with unnatural intensity. # type:stage_direction # action:casting
~ playSound("enchant_charm")

{is_critical_success:
    {target_name}'s expression softens immediately. They regard {caster_name} as they would a trusted friend. # type:narration # effect:charm_critical
- else:
    Something shifts in {target_name}'s demeanour. The hostility fades, replaced by... friendliness? # type:narration # effect:charm_applied
}
-> DONE

=== charm_person_save_success ===
{target_name}'s eyes narrow with suspicion. They felt the enchantment and threw it off. # type:narration
They know what {caster_name} tried to do. # type:internal
-> DONE

=== cast_command ===
{caster_name} speaks a single word with divine authority: # type:stage_direction # action:casting
~ playSound("divine_command")
-> DONE

=== command_flee ===
"FLEE!" # speaker:{caster_name} # mood:commanding

The word carries weight beyond sound. {target_name}'s legs move before their mind can object. They run. # type:narration # effect:command_flee
-> DONE

=== command_halt ===
"HALT!" # speaker:{caster_name} # mood:commanding

{target_name} freezes in place, compelled by power beyond their will to resist. # type:narration # effect:command_halt
-> DONE


// ============================================================================
// ILLUSION SPELLS
// ============================================================================

=== cast_minor_illusion ===
{caster_name} gestures, and a phantom image appears — convincing to the eye, but without substance. # type:stage_direction # action:casting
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
{caster_name} splits into multiple versions of themselves. The duplicates move in perfect synchrony, making it impossible to tell which is real. # type:stage_direction # action:casting
~ playSound("illusion_multiply")
-> DONE

=== mirror_image_destroyed ===
One of {caster_name}'s images pops like a soap bubble as the attack passes through it. # type:narration # effect:illusion_pop
-> DONE


// ============================================================================
// DIVINATION SPELLS
// ============================================================================

=== cast_detect_magic ===
{caster_name}'s eyes glow faintly as they open their senses to the weave of magic. # type:stage_direction # action:casting
~ playSound("divination_sense")

Magical auras become visible — faint halos of colour surrounding enchanted objects and creatures. # type:narration # effect:detect_magic
-> DONE

=== cast_identify ===
{caster_name} runs their fingers over the object, muttering words of analysis. Knowledge flows into their mind. # type:stage_direction # action:casting
~ playSound("divination_reveal")

The item's properties become clear, as if reading a label only they can see. # type:narration
-> DONE


// ============================================================================
// TRANSMUTATION SPELLS
// ============================================================================

=== cast_enlarge_person ===
{caster_name} speaks words of growth. {target_name} begins to expand — muscles swelling, height increasing. # type:stage_direction # action:casting
~ playSound("transmute_grow")

{target_name} now stands half again their normal size, looming over those around them. # type:narration # effect:enlarge
-> DONE

=== cast_reduce_person ===
{caster_name} speaks words of diminishment. {target_name} begins to shrink. # type:stage_direction # action:casting
~ playSound("transmute_shrink")

{target_name} is now half their normal size, looking up at companions who moments ago were equals. # type:narration # effect:reduce
-> DONE

=== cast_haste ===
{caster_name} speaks words of acceleration. The air around {target_name} shimmers and blurs. # type:stage_direction # action:casting
~ playSound("transmute_speed")

{target_name} moves faster now — to them, the world has slowed. To others, they are a blur. # type:narration # effect:haste_applied
-> DONE

=== cast_slow ===
{caster_name} makes a dragging gesture. Time thickens around {target_name}. # type:stage_direction # action:casting
~ playSound("transmute_slow")

{target_name}'s movements become sluggish, as if wading through honey. Each action takes an age. # type:narration # effect:slow_applied
-> DONE


// ============================================================================
// HEALING SPELLS
// ============================================================================

=== cast_cure_light_wounds ===
{caster_name} places a hand on {target_name}. Warm light gathers beneath the palm. # type:stage_direction # action:casting
~ playSound("heal_minor")

{is_badly_wounded():
    The warmth spreads through torn muscle and broken skin, knitting flesh together. {target_name} breathes easier. # type:narration # effect:healing
- else:
    Minor aches fade. The healing is gentle but certain. # type:narration # effect:healing_minor
}
-> DONE

=== cast_cure_moderate_wounds ===
{caster_name} presses both hands against {target_name}'s wounds. Radiant energy flows from their palms. # type:stage_direction # action:casting
~ playSound("heal_moderate")

Wounds close. Bones set. {target_name} gasps as vitality rushes back. # type:narration # effect:healing
-> DONE

=== cast_cure_serious_wounds ===
{caster_name} channels divine power through their hands. Brilliant light envelops {target_name}. # type:stage_direction # action:casting
~ playSound("heal_major")

Even grievous wounds seal shut. Colour returns to {target_name}'s face. They were near death — now they stand. # type:narration # effect:healing_major
-> DONE

=== cast_heal ===
{caster_name} invokes the full power of their faith. Light blazes from every point of contact. # type:stage_direction # action:casting
~ playSound("heal_supreme")

Every wound, every malady, every poison purged in an instant. {target_name} is restored — completely. # type:narration # effect:healing_supreme
-> DONE


// ============================================================================
// NATURE/DRUID SPELLS
// ============================================================================

=== cast_entangle ===
{caster_name} stamps their staff against the ground. Grass and roots answer the call. # type:stage_direction # action:casting
~ playSound("nature_growth")

Vegetation erupts from the earth — vines, roots, thorny creepers — grasping at everything in the area. # type:narration # effect:entangle_burst
-> DONE

=== entangle_save_success ===
{target_name} tears free of the grasping plants, leaving shredded leaves in their wake. # type:narration
-> DONE

=== entangle_save_failure ===
The vines wrap tight around {target_name}'s legs, thorns digging into cloth and skin. They cannot move. # type:narration
-> DONE

=== cast_call_lightning ===
{caster_name} raises their staff to the sky. Storm clouds gather overhead with unnatural speed. # type:stage_direction # action:casting
~ playSound("thunder_gather")

The air grows heavy with static. {caster_name}'s hair rises. They point — and the sky answers. # type:atmosphere

A bolt of lightning crashes down, striking {target_name} where they stand. # type:narration # effect:lightning # audio:thunder
-> DONE

=== cast_barkskin ===
{caster_name} touches {target_name}'s arm. The skin roughens, taking on the texture and hardness of oak bark. # type:stage_direction # action:casting
~ playSound("nature_protection")

{target_name}'s hide is now thick and woody. Blades will find it harder to cut. # type:narration # effect:barkskin_applied
-> DONE

=== cast_goodberry ===
{caster_name} cups their hands together. When they open them, ten small berries rest in their palms, glowing faintly with life. # type:stage_direction # action:casting
~ playSound("nature_create")

Each berry holds a day's sustenance — and a touch of healing magic. # type:narration
-> DONE

=== cast_flame_blade ===
{caster_name} extends their hand. A blade of pure flame materialises in their grip, crackling and hungry. # type:stage_direction # action:casting
~ playSound("fire_blade_ignite")

The weapon sheds wavering light. It leaves trails of fire in the air when it moves. # type:narration # effect:flame_blade # light:bright
-> DONE

=== cast_produce_flame ===
{caster_name} opens their palm. A small flame blooms there, casting warm light but generating no heat against their skin. # type:stage_direction # action:casting
~ playSound("fire_small")

The flame can be hurled or held. It is both weapon and torch. # type:narration # light:bright
-> DONE


// ============================================================================
// DIVINE COMBAT SPELLS
// ============================================================================

=== cast_guiding_bolt ===
{caster_name} raises a hand toward {target_name}. A bolt of radiant energy forms and streaks forth. # type:stage_direction # action:casting
~ playSound("radiant_launch")

{is_critical_success:
    The divine bolt strikes {target_name} squarely. Radiant light explodes outward. Glowing motes cling to them, marking them for death. # type:narration # effect:radiant_critical
- else:
    The bolt of light sears through the air and strikes {target_name}. Glowing particles linger on them, making them easier to hit. # type:narration # effect:radiant_burst
}
-> DONE

=== guiding_bolt_miss ===
The bolt of radiant light flashes past {target_name}, illuminating the battlefield briefly before fading. # type:narration
-> DONE

=== cast_sacred_flame ===
{caster_name} calls upon their deity. Divine fire descends from above like judgment. # type:stage_direction # action:casting
~ playSound("divine_fire")

{is_critical_success:
    The sacred flame engulfs {target_name} completely. They burn with holy fire that no armour can deflect. # type:narration # effect:radiant_critical
- else:
    Radiant fire washes over {target_name}, searing where it touches. # type:narration # effect:radiant_burst
}
-> DONE

=== sacred_flame_save_success ===
{target_name} twists aside. The sacred fire scorches the ground where they stood. # type:narration
-> DONE

=== cast_spiritual_weapon ===
{caster_name} speaks a prayer. A spectral weapon — the symbol of their faith made manifest — appears in the air beside them. # type:stage_direction # action:casting
~ playSound("divine_summon")

The ghostly armament hovers, awaiting command. It strikes with the force of faith itself. # type:narration # effect:spiritual_weapon
-> DONE


// ============================================================================
// SPELL MISHAPS (Critical Failures)
// ============================================================================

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

It dissipates before it can convince anyone of anything. # type:narration # effect:illusion_pop
-> DONE

=== spell_misfire_transmutation ===
The transformation energy twists in on itself. # type:narration # effect:spell_backfire
~ playSound("transmute_fail")

{caster_name} feels their own form waver, then stabilise. The spell fails, leaving them disoriented. # type:stage_direction
-> DONE

=== spell_misfire_divine ===
The prayer goes unanswered. Perhaps the deity is displeased, or perhaps the channel was impure. # type:narration
~ playSound("silence")

{caster_name} feels a cold absence where divine power should have been. # type:internal
-> DONE


// ============================================================================
// CONCENTRATION EFFECTS
// ============================================================================

=== concentration_broken ===
{caster_name}'s focus shatters. The spell they were maintaining unravels. # type:narration
~ playSound("spell_fizzle")
-> DONE

=== concentration_maintained ===
Despite the blow, {caster_name} holds their focus. The spell persists. # type:narration
-> DONE

=== concentration_start ===
{caster_name}'s eyes narrow in concentration. The spell will last as long as they maintain focus. # type:narration # effect:concentrating
-> DONE


// ============================================================================
// AREA OF EFFECT DESCRIPTIONS
// ============================================================================

=== aoe_multiple_targets ===
{targets_affected} creatures are caught in the spell's effect. # type:narration
-> DONE

=== aoe_environment_effect ===
The area is transformed by the magic. What was solid ground is now treacherous terrain. # type:environment
-> DONE

=== aoe_lingering_effect ===
The spell's effect persists, filling the area with magical energy. Those who enter will feel its power. # type:atmosphere
-> DONE


// ============================================================================
// SPELL RESISTANCE / SAVING THROW OUTCOMES
// ============================================================================

=== spell_resisted_magic_resistance ===
The spell strikes {target_name} — and dissipates harmlessly against their innate magic resistance. # type:narration
{target_name} is protected by power beyond mortal magic. # type:internal
-> DONE

=== spell_immunity ===
The spell washes over {target_name} without effect. They are immune to this form of magic. # type:narration
-> DONE

=== save_natural_20 ===
{target_name} shrugs off the spell entirely, seemingly untouched by magic that should have felled them. # type:narration
-> DONE

=== save_natural_1 ===
{target_name} is caught completely off-guard. The spell strikes with devastating effectiveness. # type:narration # effect:critical
-> DONE


// ============================================================================
// COUNTERSPELLING
// ============================================================================

=== counterspell_success ===
{caster_name} hurls a counter-weave at the forming spell. The magic unravels before it can take effect. # type:stage_direction # action:casting
~ playSound("counterspell_success")

The enemy's spell sputters and dies mid-casting. # type:narration
-> DONE

=== counterspell_failure ===
{caster_name} attempts to counter the spell, but the opposing magic is too powerful. # type:stage_direction
~ playSound("spell_fizzle")

The enemy's spell completes despite the interference. # type:narration
-> DONE

