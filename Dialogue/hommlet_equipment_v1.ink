// ============================================================================
// Hommlet Equipment Narration
// FILE: hommlet_equipment_v1.ink
// ============================================================================
// Provides narrative descriptions for weapons, armor, and items.
// The game engine loads this as a Story and diverts to the appropriate knot
// when a player examines, equips, or uses an item.
//
// AUTHORS: Add new item descriptions, magical item reveals, etc.
// WorldBuilder imports the compiled .ink.json and validates item IDs exist.
//
// Usage from game engine:
//   story.ChoosePathString("examine_longsword")
//   story.ChoosePathString("equip_chain_mail")
//   story.ChoosePathString("use_healing_potion")
// ============================================================================
INCLUDE hommlet_world_v1.ink

// File identifier for WorldBuilder validation
VAR INK_FILE_ID = "hommlet_equipment_v1"

// === ITEM CONTEXT ===
// Set by game engine before diverting to a knot.
VAR item_owner = "player"
VAR item_condition = "good"       // pristine, good, worn, damaged, broken
VAR item_magical = false
VAR item_bonus = 0

-> start

=== start ===
// Default entry — game engine should divert to specific knots directly.
// This exists only so the file compiles with a valid entry point.
-> END


// ============================================================================
// WEAPONS — EXAMINE
// ============================================================================

=== examine_longsword ===
{item_magical:
    The blade catches the light with an unnatural sheen, faint runes glowing along the fuller. # type:examine # object:longsword
    {item_bonus >= 2:
        The runes pulse with a steady rhythm, like a heartbeat. This is no common enchantment. # type:examine
    }
- else:
    A well-balanced blade of tempered steel, honed to a keen edge. The crossguard is simple but sturdy. # type:examine # object:longsword
}
{item_condition == "damaged":
    Notches mark the edge where it has met harder steel. It needs a whetstone. # type:examine
}
-> DONE

=== examine_dagger ===
A short blade, double-edged, with a leather-wrapped grip darkened by use. # type:examine # object:dagger
Light enough to throw, sharp enough to matter. # type:examine
{item_condition == "pristine":
    The steel gleams — this blade has seen little use. # type:examine
}
-> DONE

=== examine_greatsword ===
A massive blade, nearly as tall as a man. The ricasso is wrapped in leather for half-swording. # type:examine # object:greatsword
{item_magical:
    The air hums faintly when you draw it. # type:examine
- else:
    It weighs heavy in the hand. This is a weapon for ending fights, not starting them. # type:examine
}
-> DONE

=== examine_battleaxe ===
A single-headed axe with a broad, curved blade and a thick oak haft. # type:examine # object:battleaxe
The balance favours the head — every swing carries momentum. # type:examine
-> DONE

=== examine_quarterstaff ===
A length of smooth hardwood, about six feet long, worn to a polish by countless hands. # type:examine # object:quarterstaff
Simple. Reliable. In trained hands, devastating. # type:examine
-> DONE

=== examine_longbow ===
A tall bow of yew, strung with waxed linen. The grip is worn smooth. # type:examine # object:longbow
{item_magical:
    The string hums with a note just below hearing when you draw it. # type:examine
- else:
    Drawing it takes real strength. This is no toy. # type:examine
}
-> DONE

=== examine_morningstar ===
A spiked metal ball fixed to a wooden shaft. The spikes are dark with old stains. # type:examine # object:morningstar
It was not designed for mercy. # type:examine
-> DONE

=== examine_rapier ===
A slender blade with an elegant swept hilt. The point is needle-sharp. # type:examine # object:rapier
It feels alive in the hand — made for speed, not brute force. # type:examine
-> DONE

// ============================================================================
// WEAPONS — EQUIP (shown when drawing/readying a weapon)
// ============================================================================

=== equip_longsword ===
You draw the longsword. The blade rings faintly as it clears the scabbard. # type:stage_direction
{item_magical:
    The runes along the fuller glow brighter in your grip. # type:narration
}
-> DONE

=== equip_dagger ===
You slide the dagger free. It sits in your hand like it belongs there. # type:stage_direction
-> DONE

=== equip_greatsword ===
You grip the hilt with both hands and draw. The weight settles across your shoulders. # type:stage_direction
-> DONE

=== equip_longbow ===
You string the bow and test the draw. It pulls clean and even. # type:stage_direction
-> DONE

// ============================================================================
// ARMOR — EXAMINE
// ============================================================================

=== examine_leather_armor ===
Supple leather, worked and oiled, shaped to move with the body. # type:examine # object:leather_armor
{item_condition == "worn":
    Scuffs and scratches mark old fights, but the leather holds. # type:examine
}
It smells of tannin and road dust. # type:examine
-> DONE

=== examine_chain_mail ===
Interlocking steel rings, thousands of them, woven into a shirt that falls past the waist. # type:examine # object:chain_mail
{item_magical:
    The links gleam with an inner light. Not a single ring is broken or deformed. # type:examine
- else:
    The weight is considerable. You can feel every ring. # type:examine
}
-> DONE

=== examine_chain_shirt ===
A lighter version of chain mail — rings woven over a padded undergarment, covering the torso. # type:examine # object:chain_shirt
It jingles faintly when you move. Stealth is not its strength. # type:examine
-> DONE

=== examine_full_plate ===
Articulated steel plates covering the entire body, fitted and riveted. # type:examine # object:full_plate
A masterwork of the armourer's craft. Each joint moves cleanly, each plate overlaps the next. # type:examine
{item_magical:
    The steel has a mirror sheen that no polish could achieve. # type:examine
}
-> DONE

=== examine_heavy_shield ===
A broad shield of layered oak, banded with iron and embossed with a simple device. # type:examine # object:heavy_shield
Heavy enough to turn a blade. Heavy enough to feel by the end of the day. # type:examine
-> DONE

// ============================================================================
// ARMOR — EQUIP
// ============================================================================

=== equip_chain_mail ===
You pull the chain mail over your head. The rings settle across your shoulders with a familiar weight. # type:stage_direction
-> DONE

=== equip_leather_armor ===
You lace the leather armour tight. It fits like a second skin. # type:stage_direction
-> DONE

=== equip_full_plate ===
Strapping on the plate armour takes time. Buckle by buckle, the steel encases you. # type:stage_direction
When the last piece locks into place, you feel armoured. Truly armoured. # type:narration
-> DONE

// ============================================================================
// CONSUMABLES — USE
// ============================================================================

=== use_healing_potion ===
You uncork the vial. The liquid inside is warm and red, with a faint glow. # type:stage_direction
~ heal(0) // actual amount set by game engine based on potion type

{is_badly_wounded():
    The warmth spreads fast — knitting torn muscle, sealing split skin. The relief is immediate. # type:narration # effect:healing
- else:
    A pleasant warmth settles through your body. Minor aches fade. # type:narration # effect:healing
}
-> DONE

=== use_holy_water ===
You hurl the crystal vial. It shatters on impact. # type:stage_direction # audio:glass_shatter
The water flares with white light where it strikes. # type:narration # effect:radiant_burst
-> DONE

=== use_alchemists_fire ===
You lob the flask. It breaks open with a whoosh of flame. # type:stage_direction # audio:fire_ignite
Fire clings and spreads, hungry and chemical-bright. # type:narration # effect:fire_burst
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

// ============================================================================
// GEAR — EXAMINE
// ============================================================================

=== examine_thieves_tools ===
A leather roll containing slim picks, a tension wrench, a rake, and two probes. # type:examine # object:thieves_tools
Well-oiled and cared for. Whoever owned these last knew their trade. # type:examine
-> DONE

=== examine_rope ===
Fifty feet of hempen rope, coiled and tied. # type:examine # object:rope
Rough on the hands but strong enough to hold your weight — and then some. # type:examine
-> DONE

=== examine_healers_kit ===
A leather pouch containing clean bandages, a bone needle and gut thread, dried moss, and a small jar of salve. # type:examine # object:healers_kit
Practical. No magic here — just knowledge and clean hands. # type:examine
-> DONE

