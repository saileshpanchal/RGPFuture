// ============================================================================
// FILE: hommlet_calmert_dialogue_v1.ink
// METADATA: npc=calmert, location=church_of_st_cuthbert, class=cleric, level=3
// ============================================================================
INCLUDE hommlet_world_v1.ink

// File identifier for WorldBuilder validation
VAR INK_FILE_ID = "hommlet_calmert_dialogue_v1"

// === NPC-SPECIFIC STATE ===
VAR met_before = false
VAR trust_level = 0
VAR donated = false
VAR has_holy_water = false

-> calmert_start

// === LOCATION: CHURCH OF ST. CUTHBERT ===

=== church_description ===
A sturdy stone church, plain but well-kept. The walls are thick, the windows narrow — built for worship and defence alike. # type:environment # location:church_of_st_cuthbert
Wooden pews face a raised altar bearing the cudgel-and-starburst of St. Cuthbert, carved in dark oak. Candles burn in iron sconces along the nave. # type:environment
{temple_destroyed:
    The church feels lighter today. Someone has placed fresh wildflowers on the altar. # type:atmosphere
- else:
    Incense hangs in the still air, not quite masking the scent of old stone and tallow. A low hymn echoes from somewhere deeper in the building. # type:atmosphere
}
~ playSound("ambient_church")
-> DONE

=== examine_altar ===
The altar is a single block of grey stone, unadorned except for the holy symbol and a cloth of plain white linen. # type:examine # object:church_altar
A collection box sits at its base — banded iron, bolted to the floor. # type:examine
{donated:
    You can hear your coins among the rest when the box is shaken. Somehow that's satisfying. # type:internal
}
-> DONE

=== examine_holy_symbol ===
The cudgel-and-starburst of St. Cuthbert, patron of common sense, forthrightness, and discipline. # type:examine # object:holy_symbol
The carving is simple but deep — made to last centuries, not to impress visitors. # type:examine
-> DONE

=== examine_vestry_door ===
A heavy oak door behind the altar, iron-banded and firmly shut. # type:examine # object:vestry_door
This leads to the Canon's quarters. Calmert stands near it like a sentry. # type:examine
-> DONE

// === STORY START ===

=== calmert_start ===

{met_before:
    The church is as you left it — candlelight, stone, silence. # type:environment
    Calmert is arranging hymnals at the end of a pew. He straightens when he sees you. # type:stage_direction
    -> greeting_returning
- else:
    ~ met_before = true
    -> church_description ->
    A young acolyte in neat vestments steps forward from beside the altar. His hands are clasped, his posture practised. # type:stage_direction
    -> greeting
}

=== greeting ===
Welcome. If you seek St. Cuthbert's favour, you will give to his work. # speaker:calmert # mood:expectant

Calmert glances meaningfully toward the collection box. # type:stage_direction

+ [We donate]
    {can_afford(10):
        -> thanks
    - else:
        -> cant_donate
    }
+ [We need holy water] -> holy_water
+ [We need to speak to Canon Terjon] -> terjon_gate
+ [Examine the altar] -> examine_altar_then_return
+ [We'll be going] -> end

=== examine_altar_then_return ===
-> examine_altar ->
Calmert watches approvingly as you study the altar. # type:narration
-> greeting

=== greeting_returning ===
How may the church serve you today? # speaker:calmert # mood:polite

+ {not donated} [We would like to donate]
    {can_afford(10):
        -> thanks
    - else:
        -> cant_donate
    }
+ {not has_holy_water} [We need holy water] -> holy_water
+ [We need to speak to Canon Terjon] -> terjon_gate
+ [Any news of trouble?] -> rumours
+ [Examine the holy symbol] -> examine_symbol_then_return
+ [We'll be going] -> end

=== examine_symbol_then_return ===
-> examine_holy_symbol ->
St. Cuthbert rewards the faithful. # speaker:calmert # mood:pious
-> greeting_returning

=== cant_donate ===
You check your purse, but find it lacking. # type:internal

Calmert frowns slightly. # type:stage_direction

St. Cuthbert understands poverty. Return when you are able. # speaker:calmert # mood:disappointed

-> end

=== thanks ===
~ takeGold(10)
~ donated = true
~ trust_level = trust_level + 1
~ modifyRelationship("calmert", "trust", 5)

You drop the coins into the iron box. They ring against the others inside. # type:stage_direction
~ playSound("coins_drop")

Good. Much must be built to defend the righteous. # speaker:calmert # mood:pleased

+ [What is being built?] -> castle_hint
+ [Any local troubles?] -> rumours
+ [We need holy water] -> holy_water_after_donation
+ [Thank you] -> end

=== holy_water ===
A donation is fitting. # speaker:calmert # mood:pointed

Calmert positions himself between you and the vestry shelves. # type:stage_direction

{donated:
    -> holy_water_after_donation
}

+ [Here — we donate first (10 gold)]
    {can_afford(10):
        ~ takeGold(10)
        ~ donated = true
        ~ trust_level = trust_level + 1
        ~ modifyRelationship("calmert", "trust", 5)
        You drop the coins into the collection box. # type:stage_direction
        -> provide
    - else:
        -> cant_donate
    }
+ [No, just the holy water] -> refuse
+ [Never mind] -> end

=== holy_water_after_donation ===
Calmert's posture relaxes. He turns toward a shelf behind the altar. # type:stage_direction

Since you have given to the church, I can provide this. # speaker:calmert # mood:approving

-> provide

=== provide ===
~ giveItem("holy_water", 1)
~ has_holy_water = true

Calmert returns with a small crystal vial, stoppered with wax and stamped with the cudgel seal. # type:stage_direction

Take it — and do not squander it. # speaker:calmert # mood:solemn

The vial is cool to the touch. A faint light pulses within the water. # type:examine # object:holy_water

+ [Thank you]
    {donated:
        -> thanks
    - else:
        -> end
    }
+ [We must go] -> end

=== terjon_gate ===
Calmert steps in front of the vestry door. # type:stage_direction

The Canon is... occupied. State your business. # speaker:calmert # mood:guarded

+ [It concerns the Temple] -> allow
+ [It is personal] -> refuse_audience

=== allow ===
~ setFlag("audience_terjon_possible", true)

Calmert's eyes widen slightly. He glances at the vestry door, then back to you. # type:stage_direction

Very well. I will see if he will receive you. # speaker:calmert # mood:cooperative

Calmert disappears through the heavy door. You hear muffled voices — one young and deferential, one older and sharp. # type:narration
~ playSound("door_open_close")

After a long moment, Calmert returns. # type:stage_direction

The Canon will see you. But be brief — and respectful. # speaker:calmert

+ [We wait] -> end
+ [Thank you] -> end

=== refuse_audience ===
Calmert's expression hardens. # type:stage_direction

Then you do not need the Canon. # speaker:calmert # mood:dismissive

+ [It actually does concern the Temple] -> allow
+ [Fine] -> end

=== castle_hint ===
A fortress, to make this region safe. # speaker:calmert # mood:proud

Calmert gestures vaguely eastward, toward the edge of town. # type:stage_direction

Burne and Rufus direct the construction. The church provides what blessings it can.

+ [Who are Burne and Rufus?] -> burne_rufus_info
+ [Any local troubles?] -> rumours
+ [Understood] -> end

=== burne_rufus_info ===
Burne is a wizard of no small power. Rufus, his companion, a fighter. Together they have taken it upon themselves to protect Hommlet. # speaker:calmert # mood:respectful

~ learnRumor("burne_rufus_protectors")

They are building a keep to the east of town. Speak with them if you seek martial or arcane counsel.

+ [We will seek them out] -> end
+ [Any other troubles?] -> rumours

=== rumours ===
The candlelight flickers. A draught from somewhere. # type:atmosphere

{trust_level < 1:
    Calmert hesitates, choosing his words carefully. He glances toward the vestry door as if checking whether Terjon might overhear. # type:narration
}

Sin hides in shadow and in swagger. Be wary of those who preach one thing and do another. # speaker:calmert # mood:warning

~ learnRumor("calmert_sin_warning")

+ [Can you be more specific?] -> rumour_detail
+ [We will be wary] -> end

=== rumour_detail ===
{trust_level >= 1:
    Calmert lowers his voice to barely a whisper. He leans across the pew. # type:stage_direction
    There are... newcomers. Traders who arrived perhaps a year ago. Their wealth seems to exceed their wares. # speaker:calmert # mood:cautious
    ~ learnRumor("suspicious_traders")
    He straightens abruptly, composure restored. # type:stage_direction
    That is all I will say. The Canon may know more.
    + [We'll speak with the Canon] -> terjon_gate
    + [Thank you for the warning] -> end
- else:
    I have said what I can. Prove yourselves friends of the church, and perhaps more can be shared. # speaker:calmert # mood:guarded
    + [How do we prove ourselves?] -> prove_faith
    + [Understood] -> end
}

=== prove_faith ===
Donate to the church. Aid the needy. And do not consort with those who serve darkness. # speaker:calmert # mood:pious

Calmert's gaze is steady — young, but certain. # type:narration

St. Cuthbert judges by deeds, not words.

+ [We will donate]
    {can_afford(10):
        -> thanks
    - else:
        -> cant_donate
    }
+ [We understand] -> end

=== refuse ===
Calmert clasps his hands tighter. # type:stage_direction

The church provides for those who provide for the church. # speaker:calmert # mood:dismissive

+ [Fine] -> end

=== end ===
{trust_level > 0:
    Calmert bows his head and touches two fingers to his brow — the blessing of St. Cuthbert. # type:stage_direction
    St. Cuthbert's blessings upon you. # speaker:calmert # gesture:blessing
    The candles seem to burn a shade brighter as you pass through the nave. # type:atmosphere
- else:
    Calmert folds his hands, watching you leave. His expression gives nothing away. # type:stage_direction
    The heavy door thuds shut behind you. The hymn resumes within. # type:atmosphere
}

-> END
