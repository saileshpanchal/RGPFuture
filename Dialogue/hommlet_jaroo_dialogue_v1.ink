// ============================================================================
// FILE: hommlet_jaroo_dialogue_v1.ink
// METADATA: npc=jaroo_ashstaff, location=the_grove, class=druid, level=7
// ============================================================================
INCLUDE hommlet_world_v1.ink

// File identifier for WorldBuilder validation
VAR INK_FILE_ID = "hommlet_jaroo_dialogue_v1"

// === NPC-SPECIFIC STATE ===
VAR met_before = false
VAR trust_level = 0
VAR donated = false

-> jaroo_start

// === LOCATION: THE GROVE ===
// Environment and object descriptions live alongside the dialogue.
// The game engine routes these to the right UI panel via # type: tags.

=== the_grove_description ===
Ancient oaks tower overhead, their branches woven into a living cathedral of green and shadow. # type:environment # location:the_grove
A circle of moss-covered standing stones marks the heart of the grove. At their centre, a low cairn of river stones serves as an altar. # type:environment
{moathouse_explored:
    The grove feels quieter now, watchful — as if the trees themselves sense what stirs in the east. # type:atmosphere
- else:
    Birdsong fills the canopy. The air smells of damp earth and wood smoke. # type:atmosphere
}
~ playSound("ambient_forest")
-> DONE

=== examine_standing_stones ===
The stones are worn smooth by centuries of wind and rain. # type:examine # object:standing_stones
Faint carvings spiral across the nearest — spirals and branching lines that might be roots, or rivers, or something older. # type:examine
{trust_level >= 1:
    Jaroo has told you these stones predate the village by a thousand years. # type:internal
}
-> DONE

=== examine_offering_cairn ===
A low cairn of river stones, carefully stacked. # type:examine # object:offering_cairn
Small offerings rest on top — dried herbs, a clay cup, a few tarnished coppers. # type:examine
{donated:
    Your own coins glint among them. # type:examine
}
-> DONE

// === STORY START ===

=== jaroo_start ===

{met_before:
    The grove is unchanged — the oaks, the stones, the quiet. # type:environment
    The druid stands by the cairn. He nods in recognition. # type:stage_direction
    -> greeting
- else:
    ~ met_before = true
    -> the_grove_description ->
    A figure in weathered robes emerges from behind the standing stones. His oak staff is gnarled and pale, like driftwood. # type:stage_direction
    -> greeting
}

=== greeting ===
Welcome to the Grove. # speaker:jaroo # mood:calm

{not donated:
    Jaroo gestures toward the cairn. # type:stage_direction
    Offerings are made there — and if you do not keep the Old Faith, a few gold pieces for the needy of Hommlet. # speaker:jaroo
}

+ [Make offering (10 gold)]
    {can_afford(10):
        -> offering_accepted
    - else:
        -> too_poor
    }
+ [Why do you demand payment?] -> explanation
+ [We seek aid against evil] -> aid_request
+ [Examine the standing stones] -> examine_standing_stones_then_return
+ [Leave quietly] -> farewell

=== examine_standing_stones_then_return ===
-> examine_standing_stones ->
Jaroo watches you study the stones, his expression unreadable. # type:narration
-> greeting

=== offering_accepted ===
~ takeGold(10)
~ trust_level = trust_level + 1
~ donated = true
~ modifyRelationship("jaroo", "trust", 10)

You place the coins on the cairn. They clink softly against the stone. # type:stage_direction

Your generosity is noted. # speaker:jaroo # mood:pleased

The Grove shelters this village as surely as walls do.

-> helpful_menu

=== too_poor ===
You reach for your coin purse... but find it wanting. # type:internal

Jaroo's eyes narrow slightly, but his tone stays even. # type:narration

Come back when you can contribute. # speaker:jaroo

-> farewell

=== explanation ===
The Grove shelters this village as surely as walls do. # speaker:jaroo # mood:patient

Strangers pass, hunger remains. Give what you can, and speak your purpose plainly.

+ [Very well, I'll donate]
    {can_afford(10):
        -> offering_accepted
    - else:
        -> too_poor
    }
+ [No, I refuse] -> refuse_donation
+ [Fair enough] -> farewell

=== refuse_donation ===
Jaroo's eyes narrow, but his tone stays even. # type:narration

Then do not expect my time — nor my magic. # speaker:jaroo # mood:stern

~ modifyRelationship("jaroo", "trust", -10)

+ [Wait, I reconsider]
    {can_afford(10):
        -> offering_accepted
    - else:
        -> too_poor
    }
+ [Fine, I'm leaving] -> farewell

=== aid_request ===
Be direct. What have you seen, and what do you intend to do? # speaker:jaroo # mood:serious

+ [We plan to explore the moathouse] -> moathouse_response
+ [We hunt Temple agents] -> temple_response
+ [Just gathering information] -> information_response

=== moathouse_response ===
{donated or trust_level > 0:
    A wise choice. The moathouse was once an outpost of the Temple. # speaker:jaroo
    ~ learnRumor("moathouse_temple_connection")
    Jaroo points eastward through the trees. # type:stage_direction
    Follow the overgrown track into the hills. It lies a league away. # speaker:jaroo
    -> helpful_menu
- else:
    I do not give counsel freely to those who give nothing. # speaker:jaroo
    -> greeting
}

=== temple_response ===
{donated or trust_level > 0:
    The wind dies. Even the birds fall silent. # type:atmosphere
    Then your cause is just. # speaker:jaroo # mood:grave
    ~ learnRumor("temple_evil_stirs")
    ~ setFlag("jaroo_supports_party", true)
    The Temple's evil is not dead — only wounded. If it stirs again, we must stamp it out early. # speaker:jaroo
    Eastward lies Nulb — a sink of rot near the river. Watch yourself there.
    -> helpful_menu
- else:
    Those are bold words. Show me your commitment first. # speaker:jaroo
    -> greeting
}

=== information_response ===
A careful approach. # speaker:jaroo # mood:neutral

{donated:
    Since you have given freely, I will speak freely.
    -> helpful_menu
- else:
    But I do not share knowledge with empty-handed strangers.
    -> greeting
}

=== helpful_menu ===
{trust_level >= 1:
    You have earned my trust. What do you need? # speaker:jaroo
- else:
    Speak your need. # speaker:jaroo
}

+ [Can you heal our wounds?] -> spell_aid
+ [Tell us what you know of evil in Hommlet] -> rumours
+ [Will you join our expedition?] -> wont_join
+ [Who else should we speak with?] -> pointers
+ [Examine the cairn] -> examine_cairn_then_return
+ [Thank you, we'll be going] -> farewell

=== examine_cairn_then_return ===
-> examine_offering_cairn ->
-> helpful_menu

=== spell_aid ===
{trust_level < 1:
    I reserve my magic for those who have proven themselves. # speaker:jaroo
    -> helpful_menu
}

If you have given freely, I will give freely. Hold still. # speaker:jaroo # action:casting

Jaroo places his palm against your shoulder. His lips move in a low chant. # type:stage_direction
~ playSound("spell_chant")

~ castSpell("cure_light_wounds", "player")
~ heal(10)

Warmth spreads through your body. The ache in your limbs fades. # type:narration # effect:healing

+ [Thank you!] -> helpful_menu
+ [We must go now] -> farewell

=== rumours ===
Jaroo lowers his voice. # type:stage_direction

Evil wears a friendly face. # speaker:jaroo # mood:warning

~ learnRumor("evil_hidden_faces")

Listen more than you speak in Hommlet, and watch who grows rich too quickly.

+ [Who should we suspect?] -> suspicions
+ [Thank you for the warning] -> helpful_menu

=== suspicions ===
I name no names — not without proof. # speaker:jaroo # mood:cautious

But between the coin of Burne and Rufus, and the law of the church, little stays hidden long.

Watch. Listen. And trust your instincts.

-> helpful_menu

=== pointers ===
Burne and Rufus keep order by steel and coin. The church keeps order by law and sermons. # speaker:jaroo

Between them, you may learn what is hidden in Hommlet's shadows.

+ [We'll seek them out] -> helpful_menu
+ [Thank you] -> farewell

=== wont_join ===
I will not accompany you. The Grove requires my presence. # speaker:jaroo # mood:firm

Jaroo rests his hand on the nearest standing stone. # type:stage_direction

But I can watch, from a distance, if I must. The woods have eyes.

+ [What do you watch for?] -> temple_watch
+ [Understood] -> helpful_menu

=== temple_watch ===
A cold gust pushes through the oaks, scattering leaves. # type:atmosphere

Signs that the Temple's evil is not dead — only wounded. # speaker:jaroo # mood:grave

If it stirs again, we must stamp it out early, before it takes root.

-> helpful_menu

=== farewell ===
{trust_level > 0:
    Jaroo raises his staff in a slow arc. # type:stage_direction
    May the Old Faith watch over you. # speaker:jaroo # gesture:blessing
    ~ setFlag("jaroo_blessed_party", true)
    You feel a faint warmth, like a hand on your shoulder, that fades as you leave the grove. # type:internal
- else:
    Jaroo turns back toward the cairn and the oaks, dismissing you with silence. # type:stage_direction
    The birdsong resumes as the druid's attention returns to the grove. # type:atmosphere
}

-> END
