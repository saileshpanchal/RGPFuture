// ============================================================================
// Hommlet Equipment Narration
// FILE: hommlet_equipment_v1.ink
// ============================================================================
//
// PURPOSE:
//   Narrative descriptions for weapons, armor, gear, and consumables.
//   Called when players examine, equip, or use items.
//
// SCOPE:
//   - Weapon examination and equipping
//   - Armor examination and equipping
//   - Consumable use (potions, alchemical items, torches)
//   - Gear examination (tools, rope, kits)
//   - Magical item reveals (based on item_magical flag)
//   - Condition-based descriptions (pristine, worn, damaged)
//
// OUT OF SCOPE:
//   - Combat narration (see hommlet_combat_v1.ink)
//   - Spell effects (see hommlet_spells_v1.ink)
//
// ============================================================================
//
// AUTHOR GUIDE:
//
// 1. ADDING A NEW ITEM
//    Create knots following this pattern:
//
//      === examine_<item_id> ===
//      Base description of the item. # type:examine # object:<item_id>
//      {item_magical:
//          Magical variant description. # type:examine
//      }
//      {item_condition == "damaged":
//          Condition-specific detail. # type:examine
//      }
//      -> DONE
//
//      === equip_<item_id> ===
//      Action of equipping/readying. # type:stage_direction
//      {item_magical:
//          Magical feedback when equipped. # type:narration
//      }
//      -> DONE
//
//      === use_<item_id> ===
//      Action of using consumable. # type:stage_direction
//      Effect description. # type:narration # effect:<effect_id>
//      -> DONE
//
// 2. KNOT NAMING CONVENTIONS
//      examine_<item_id>    - Detailed inspection text
//      equip_<item_id>      - Drawing/donning action
//      use_<item_id>        - Consuming/activating item
//      unequip_<item_id>    - Sheathing/removing action (optional)
//
// 3. CONTEXT VARIABLES (set by game engine)
//      item_owner     - Who owns the item ("player", NPC id)
//      item_condition - "pristine", "good", "worn", "damaged", "broken"
//      item_magical   - true/false
//      item_bonus     - Enhancement bonus (0, +1, +2, etc.)
//
// 4. REQUIRED TAGS
//    Every line must have a # type: tag:
//      # type:examine         - Detailed inspection text
//      # type:stage_direction - Action being performed
//      # type:narration       - Effect or result description
//      # type:atmosphere      - Environmental change (light, sound)
//
// 5. RECOMMENDED TAGS
//      # object:<item_id>     - Links to WorldObject for UI
//      # effect:<effect_id>   - Triggers particle effect
//      # audio:<sound_id>     - Plays sound effect
//      # light:bright         - Light level change
//
// 6. MAGICAL ITEM PATTERNS
//    Use item_magical and item_bonus for scaling descriptions:
//
//      {item_magical:
//          Base magical description. # type:examine
//          {item_bonus >= 2:
//              Powerful enchantment detail. # type:examine
//          }
//          {item_bonus >= 3:
//              Legendary item description. # type:examine
//          }
//      }
//
// 7. CONDITION PATTERNS
//    Add flavor based on item wear:
//
//      {item_condition == "pristine":
//          Fresh/new description. # type:examine
//      }
//      {item_condition == "worn":
//          Well-used description. # type:examine
//      }
//      {item_condition == "damaged":
//          Needs repair description. # type:examine
//      }
//      {item_condition == "broken":
//          Unusable description. # type:examine
//      }
//
// ============================================================================
//
// GAME ENGINE USAGE:
//
//   // Set context before diverting
//   story.variablesState["item_owner"] = "player"
//   story.variablesState["item_condition"] = "worn"
//   story.variablesState["item_magical"] = true
//   story.variablesState["item_bonus"] = 1
//
//   // Divert to appropriate knot
//   story.ChoosePathString("examine_longsword")
//   story.ChoosePathString("equip_chain_mail")
//   story.ChoosePathString("use_healing_potion")
//
// ============================================================================
INCLUDE hommlet_world_v1.ink

// File identifier for WorldBuilder validation
VAR INK_FILE_ID = "hommlet_equipment_v1"

// === ITEM CONTEXT ===
// Set by game engine before diverting to a knot. Do NOT modify in Ink.
VAR item_owner = "player"
VAR item_condition = "good"            // pristine, good, worn, damaged, broken
VAR item_magical = false
VAR item_bonus = 0                     // Enhancement bonus (+1, +2, etc.)

-> _equipment_entry

=== _equipment_entry ===
// Default entry — game engine should divert to specific knots directly (examine_longsword, etc.)
-> END


// ============================================================================
// WEAPONS — EXAMINE
// ============================================================================
// Knots: examine_<weapon_id>
// Variables used: item_magical, item_bonus, item_condition

=== examine_longsword ===
{item_magical:
    The blade catches the light with an unnatural sheen, faint runes glowing along the fuller. # type:examine # object:longsword
    {item_bonus >= 2:
        The runes pulse with a steady rhythm, like a heartbeat. This is no common enchantment. # type:examine
    }
    {item_bonus >= 3:
        Power radiates from the steel. This blade has a name, even if you don't know it yet. # type:examine
    }
- else:
    A well-balanced blade of tempered steel, honed to a keen edge. The crossguard is simple but sturdy. # type:examine # object:longsword
}
{item_condition == "pristine":
    The edge is mirror-bright, untested. # type:examine
}
{item_condition == "damaged":
    Notches mark the edge where it has met harder steel. It needs a whetstone. # type:examine
}
{item_condition == "broken":
    The blade is cracked near the hilt. One more blow and it will shatter. # type:examine
}
-> DONE

=== examine_dagger ===
A short blade, double-edged, with a leather-wrapped grip darkened by use. # type:examine # object:dagger
Light enough to throw, sharp enough to matter. # type:examine
{item_magical:
    The blade never seems to dull, and the leather stays dry no matter the weather. # type:examine
}
{item_condition == "pristine":
    The steel gleams — this blade has seen little use. # type:examine
}
{item_condition == "damaged":
    The tip is chipped. It will still cut, but thrusts may fail. # type:examine
}
-> DONE

=== examine_shortsword ===
A blade about two feet long, light and quick. The guard curves toward the point. # type:examine # object:shortsword
{item_magical:
    The edge gleams with a faint blue light in darkness. # type:examine
- else:
    A soldier's weapon — practical, unpretentious, deadly. # type:examine
}
-> DONE

=== examine_greatsword ===
A massive blade, nearly as tall as a man. The ricasso is wrapped in leather for half-swording. # type:examine # object:greatsword
{item_magical:
    The air hums faintly when you draw it. # type:examine
    {item_bonus >= 2:
        The blade leaves afterimages when swung. # type:examine
    }
- else:
    It weighs heavy in the hand. This is a weapon for ending fights, not starting them. # type:examine
}
-> DONE

=== examine_battleaxe ===
A single-headed axe with a broad, curved blade and a thick oak haft. # type:examine # object:battleaxe
The balance favours the head — every swing carries momentum. # type:examine
{item_magical:
    Dwarven runes are etched into the blade, still sharp after centuries. # type:examine
}
{item_condition == "worn":
    The haft is darkened by sweat and old blood. # type:examine
}
-> DONE

=== examine_warhammer ===
A heavy hammer with a blunt striking face and a short spike opposite. # type:examine # object:warhammer
Made to crush armour and shatter bone. # type:examine
{item_magical:
    Thunder rumbles distantly when you heft it. # type:examine
}
-> DONE

=== examine_mace ===
A flanged metal head on a sturdy wooden shaft. # type:examine # object:mace
Simple, brutal, effective against armour. # type:examine
{item_magical:
    The flanges glow with holy light when undead are near. # type:examine
}
-> DONE

=== examine_quarterstaff ===
A length of smooth hardwood, about six feet long, worn to a polish by countless hands. # type:examine # object:quarterstaff
Simple. Reliable. In trained hands, devastating. # type:examine
{item_magical:
    Faint patterns shimmer beneath the surface, visible only in moonlight. # type:examine
}
-> DONE

=== examine_longbow ===
A tall bow of yew, strung with waxed linen. The grip is worn smooth. # type:examine # object:longbow
{item_magical:
    The string hums with a note just below hearing when you draw it. # type:examine
    {item_bonus >= 2:
        Arrows loosed from this bow fly straighter than physics should allow. # type:examine
    }
- else:
    Drawing it takes real strength. This is no toy. # type:examine
}
-> DONE

=== examine_shortbow ===
A compact bow, easy to carry and quick to draw. # type:examine # object:shortbow
Less power than a longbow, but faster in close quarters. # type:examine
{item_magical:
    The wood is warm to the touch, even in cold weather. # type:examine
}
-> DONE

=== examine_crossbow ===
A mechanical bow mounted on a wooden stock, with a trigger mechanism. # type:examine # object:crossbow
Point and shoot. Easier than a bow, but slower to reload. # type:examine
{item_magical:
    The mechanism cocks itself with a whispered word. # type:examine
}
-> DONE

=== examine_morningstar ===
A spiked metal ball fixed to a wooden shaft. The spikes are dark with old stains. # type:examine # object:morningstar
It was not designed for mercy. # type:examine
-> DONE

=== examine_rapier ===
A slender blade with an elegant swept hilt. The point is needle-sharp. # type:examine # object:rapier
It feels alive in the hand — made for speed, not brute force. # type:examine
{item_magical:
    The blade deflects attacks on its own, twitching in your grip. # type:examine
}
-> DONE

=== examine_flail ===
A spiked ball on a chain, attached to a wooden handle. # type:examine # object:flail
The chain makes it unpredictable — for the target and sometimes for the wielder. # type:examine
-> DONE

=== examine_spear ===
A wooden shaft tipped with a leaf-shaped iron head. # type:examine # object:spear
Reach is its advantage. Keep them at bay. # type:examine
{item_magical:
    The spearhead glows red when enemies approach. # type:examine
}
-> DONE


// ============================================================================
// WEAPONS — EQUIP
// ============================================================================
// Knots: equip_<weapon_id>
// Variables used: item_magical

=== equip_longsword ===
You draw the longsword. The blade rings faintly as it clears the scabbard. # type:stage_direction
{item_magical:
    The runes along the fuller glow brighter in your grip. # type:narration
}
-> DONE

=== equip_dagger ===
You slide the dagger free. It sits in your hand like it belongs there. # type:stage_direction
-> DONE

=== equip_shortsword ===
You draw the shortsword in one smooth motion. # type:stage_direction
-> DONE

=== equip_greatsword ===
You grip the hilt with both hands and draw. The weight settles across your shoulders. # type:stage_direction
{item_magical:
    Power thrums through the blade and into your arms. # type:narration
}
-> DONE

=== equip_battleaxe ===
You heft the battleaxe. Its weight feels right. # type:stage_direction
-> DONE

=== equip_warhammer ===
You raise the warhammer. Your shoulder braces for the swing. # type:stage_direction
{item_magical:
    Static crackles along the hammerhead. # type:narration
}
-> DONE

=== equip_quarterstaff ===
You spin the quarterstaff once, settling into a ready stance. # type:stage_direction
-> DONE

=== equip_longbow ===
You string the bow and test the draw. It pulls clean and even. # type:stage_direction
-> DONE

=== equip_shortbow ===
You nock an arrow and raise the bow. Ready. # type:stage_direction
-> DONE

=== equip_crossbow ===
You cock the crossbow and seat a bolt. The mechanism clicks into place. # type:stage_direction
~ playSound("crossbow_cock")
-> DONE

=== equip_spear ===
You level the spear, point forward. Keep them at distance. # type:stage_direction
-> DONE


// ============================================================================
// ARMOR — EXAMINE
// ============================================================================
// Knots: examine_<armor_id>
// Variables used: item_magical, item_condition

=== examine_leather_armor ===
Supple leather, worked and oiled, shaped to move with the body. # type:examine # object:leather_armor
{item_magical:
    The leather is impossibly supple yet turns blades like steel. # type:examine
}
{item_condition == "worn":
    Scuffs and scratches mark old fights, but the leather holds. # type:examine
}
{item_condition == "pristine":
    Fresh from the tanner. It still smells of new leather. # type:examine
}
It smells of tannin and road dust. # type:examine
-> DONE

=== examine_studded_leather ===
Leather armor reinforced with metal studs along vital areas. # type:examine # object:studded_leather
More protection than plain leather, with only a little more weight. # type:examine
{item_magical:
    The studs gleam like stars, even in dim light. # type:examine
}
-> DONE

=== examine_chain_shirt ===
A lighter version of chain mail — rings woven over a padded undergarment, covering the torso. # type:examine # object:chain_shirt
It jingles faintly when you move. Stealth is not its strength. # type:examine
{item_magical:
    The rings are silent when you move, as if the sound is swallowed. # type:examine
}
-> DONE

=== examine_chain_mail ===
Interlocking steel rings, thousands of them, woven into a shirt that falls past the waist. # type:examine # object:chain_mail
{item_magical:
    The links gleam with an inner light. Not a single ring is broken or deformed. # type:examine
    {item_bonus >= 2:
        The mail weighs almost nothing, as if made of moonlight. # type:examine
    }
- else:
    The weight is considerable. You can feel every ring. # type:examine
}
-> DONE

=== examine_scale_mail ===
Overlapping metal scales sewn to a leather backing. # type:examine # object:scale_mail
It glitters like a fish when you move. Heavy, but protective. # type:examine
{item_magical:
    The scales shift on their own to intercept blows. # type:examine
}
-> DONE

=== examine_breastplate ===
A fitted steel plate covering the chest and back, with leather straps at the sides. # type:examine # object:breastplate
Good protection without the encumbrance of full plate. # type:examine
{item_magical:
    The steel is warm to the touch and never rusts. # type:examine
}
-> DONE

=== examine_half_plate ===
Steel plates covering the torso and thighs, with chain protecting the joints. # type:examine # object:half_plate
A compromise between mobility and protection. # type:examine
-> DONE

=== examine_full_plate ===
Articulated steel plates covering the entire body, fitted and riveted. # type:examine # object:full_plate
A masterwork of the armourer's craft. Each joint moves cleanly, each plate overlaps the next. # type:examine
{item_magical:
    The steel has a mirror sheen that no polish could achieve. # type:examine
    {item_bonus >= 2:
        The armour seems to anticipate attacks, shifting to present its strongest face. # type:examine
    }
}
{item_condition == "damaged":
    Dents and scratches mar the surface. Some plates are loose. # type:examine
}
-> DONE

=== examine_shield ===
A round shield of wood and iron, sized for one arm. # type:examine # object:shield
Light enough to maneuver, sturdy enough to block. # type:examine
{item_magical:
    The shield's surface ripples like water when struck. # type:examine
}
-> DONE

=== examine_heavy_shield ===
A broad shield of layered oak, banded with iron and embossed with a simple device. # type:examine # object:heavy_shield
Heavy enough to turn a blade. Heavy enough to feel by the end of the day. # type:examine
{item_magical:
    The device glows when danger approaches. # type:examine
}
-> DONE

=== examine_tower_shield ===
A massive shield, tall as a man, designed to provide total cover. # type:examine # object:tower_shield
You can't fight behind it so much as hide behind it. # type:examine
-> DONE


// ============================================================================
// ARMOR — EQUIP
// ============================================================================
// Knots: equip_<armor_id>

=== equip_leather_armor ===
You lace the leather armour tight. It fits like a second skin. # type:stage_direction
-> DONE

=== equip_chain_shirt ===
You pull the chain shirt over your padded undergarment. The rings settle into place. # type:stage_direction
-> DONE

=== equip_chain_mail ===
You pull the chain mail over your head. The rings settle across your shoulders with a familiar weight. # type:stage_direction
-> DONE

=== equip_breastplate ===
You buckle the breastplate into place. Steel encases your torso. # type:stage_direction
-> DONE

=== equip_full_plate ===
Strapping on the plate armour takes time. Buckle by buckle, the steel encases you. # type:stage_direction
When the last piece locks into place, you feel armoured. Truly armoured. # type:narration
-> DONE

=== equip_shield ===
You slide your arm through the shield straps and grip the handle. # type:stage_direction
-> DONE

=== equip_heavy_shield ===
You heft the heavy shield onto your arm. The weight is reassuring. # type:stage_direction
-> DONE


// ============================================================================
// CONSUMABLES — USE
// ============================================================================
// Knots: use_<item_id>
// Called when player uses a consumable item.

=== use_healing_potion ===
You uncork the vial. The liquid inside is warm and red, with a faint glow. # type:stage_direction
~ heal(0) // Actual amount set by game engine based on potion type

{is_badly_wounded():
    The warmth spreads fast — knitting torn muscle, sealing split skin. The relief is immediate. # type:narration # effect:healing
- else:
    A pleasant warmth settles through your body. Minor aches fade. # type:narration # effect:healing
}
-> DONE

=== use_potion_of_strength ===
You drink the thick, rust-colored potion. It tastes like blood and iron. # type:stage_direction
Power surges through your muscles. You feel like you could lift a horse. # type:narration # effect:buff_applied
-> DONE

=== use_potion_of_invisibility ===
You drink the clear, tasteless liquid. # type:stage_direction
Your hands fade from view. Then your arms. Then everything. # type:narration # effect:invisibility
-> DONE

=== use_antidote ===
You drink the bitter concoction. It burns going down. # type:stage_direction
The poison's grip loosens. Your vision clears. # type:narration # effect:cure_poison
-> DONE

=== use_holy_water ===
You hurl the crystal vial. It shatters on impact. # type:stage_direction # audio:glass_shatter
The water flares with white light where it strikes. # type:narration # effect:radiant_burst
-> DONE

=== use_alchemists_fire ===
You lob the flask. It breaks open with a whoosh of flame. # type:stage_direction # audio:fire_ignite
Fire clings and spreads, hungry and chemical-bright. # type:narration # effect:fire_burst
-> DONE

=== use_acid_flask ===
You throw the flask. Glass shatters and acid splashes across the target. # type:stage_direction # audio:glass_shatter
The acid hisses and smokes where it lands. # type:narration # effect:acid_burn
-> DONE

=== use_antitoxin ===
You drink the bitter liquid. It tastes like chalk and vinegar. # type:stage_direction
Your stomach turns, but after a moment, a steadying clarity settles in. # type:narration
-> DONE

=== use_torch ===
You strike flint to steel. The oil-soaked cloth catches and flares. # type:stage_direction # audio:torch_light
Warm light pushes back the darkness in a twenty-foot circle. # type:atmosphere # light:bright
-> DONE

=== use_lantern ===
You open the lantern's shutter. Steady light spills out, warm and even. # type:stage_direction
~ playSound("lantern_creak")
The shadows pull back. # type:atmosphere # light:bright
-> DONE

=== use_oil_flask ===
You splash the oil across the ground. It spreads in a dark, slick pool. # type:stage_direction
One spark and this becomes an inferno. # type:narration
-> DONE

=== use_caltrops ===
You scatter the caltrops across the floor. They land point-up, waiting. # type:stage_direction
Anyone running through here will regret it. # type:narration
-> DONE


// ============================================================================
// GEAR — EXAMINE
// ============================================================================
// Knots: examine_<gear_id>
// Non-weapon, non-armor equipment.

=== examine_thieves_tools ===
A leather roll containing slim picks, a tension wrench, a rake, and two probes. # type:examine # object:thieves_tools
Well-oiled and cared for. Whoever owned these last knew their trade. # type:examine
{item_magical:
    The picks seem to find the right position on their own. # type:examine
}
-> DONE

=== examine_rope ===
Fifty feet of hempen rope, coiled and tied. # type:examine # object:rope
Rough on the hands but strong enough to hold your weight — and then some. # type:examine
{item_magical:
    The rope knots and unknots itself on command. # type:examine
}
-> DONE

=== examine_silk_rope ===
Fifty feet of fine silk rope, supple and strong. # type:examine # object:silk_rope
Lighter than hemp and just as strong. Easier on the hands, too. # type:examine
-> DONE

=== examine_grappling_hook ===
A three-pronged iron hook with a ring for attaching rope. # type:examine # object:grappling_hook
Throw it high, hope it catches. # type:examine
-> DONE

=== examine_healers_kit ===
A leather pouch containing clean bandages, a bone needle and gut thread, dried moss, and a small jar of salve. # type:examine # object:healers_kit
Practical. No magic here — just knowledge and clean hands. # type:examine
-> DONE

=== examine_climbers_kit ===
Pitons, a small hammer, leather straps, and thick gloves. # type:examine # object:climbers_kit
Everything you need to go where you're not supposed to. # type:examine
-> DONE

=== examine_tent ===
A canvas tent, oiled against rain, with poles and stakes. # type:examine # object:tent
Shelter from the elements. Privacy from prying eyes. # type:examine
-> DONE

=== examine_bedroll ===
A rolled blanket and thin pad, tied with leather straps. # type:examine # object:bedroll
Not comfortable, but better than bare ground. # type:examine
-> DONE

=== examine_rations ===
Dried meat, hard biscuits, and a pouch of dried fruit. # type:examine # object:rations
It won't taste good, but it will keep you alive. # type:examine
-> DONE

=== examine_waterskin ===
A leather bladder for carrying water, with a wooden stopper. # type:examine # object:waterskin
{item_condition == "worn":
    It leaks a little. Time for a new one soon. # type:examine
- else:
    Well-sealed and full. # type:examine
}
-> DONE

=== examine_backpack ===
A sturdy canvas pack with leather straps. # type:examine # object:backpack
Room for everything you need. Weight for everything you carry. # type:examine
-> DONE

=== examine_belt_pouch ===
A small leather pouch that hangs from your belt. # type:examine # object:belt_pouch
Good for coins, components, or small treasures. # type:examine
-> DONE

=== examine_spellbook ===
A leather-bound tome filled with cramped handwriting and arcane diagrams. # type:examine # object:spellbook
{item_magical:
    The pages turn themselves to the spell you're thinking of. # type:examine
- else:
    Hours of study are contained in these pages. Guard it well. # type:examine
}
-> DONE

=== examine_holy_symbol ===
A symbol of your faith, crafted in silver and worn on a chain. # type:examine # object:holy_symbol
{item_magical:
    It glows softly in the presence of evil. # type:examine
- else:
    A focus for divine power. Without it, some prayers go unanswered. # type:examine
}
-> DONE

=== examine_component_pouch ===
A small pouch filled with the esoteric materials required for spellcasting. # type:examine # object:component_pouch
Bat guano, sulfur, feathers, gems — the strange currency of magic. # type:examine
-> DONE

