// ============================================================================
// FILE: hommlet_burne_dialogue_v1.ink
// METADATA: npc=burne, location=inn_of_the_welcome_wench, class=magic_user, level=8
// ============================================================================
INCLUDE hommlet_world_v1.ink

// File identifier for WorldBuilder validation
VAR INK_FILE_ID = "hommlet_burne_dialogue_v1"

// === NPC-SPECIFIC STATE ===
VAR met_before = false
VAR trust_level = 0
VAR purchased_spell = false

-> burne_start

// === LOCATION: INN OF THE WELCOME WENCH (PRIVATE CORNER) ===

=== inn_corner_description ===
A dim corner booth at the back of the Welcome Wench, partly screened by a heavy curtain. # type:environment # location:inn_of_the_welcome_wench
A half-empty wine bottle and a leather-bound journal sit on the scarred oak table. The journal's clasp is silver, engraved with arcane symbols. # type:environment
{temple_destroyed:
    The inn is louder tonight — laughter, toasts, relief. Burne doesn't join in. # type:atmosphere
- else:
    The common room buzzes with low conversation. No one sits within three tables of Burne. # type:atmosphere
}
~ playSound("ambient_tavern")
-> DONE

=== examine_journal ===
The journal's leather cover is cracked with use. The silver clasp hums faintly when you lean close. # type:examine # object:burne_journal
You can't read the title — it's written in a script that shifts when you look at it directly. # type:examine
{purchased_spell:
    You recall Burne flipping through it with practised ease when selecting your spell. # type:internal
}
-> DONE

=== examine_wine ===
A bottle of Veluna red, half-drunk. The glass beside it is untouched — Burne drinks from the bottle. # type:examine # object:wine_bottle
A second glass sits across the table, also untouched. Waiting for Rufus, perhaps. # type:examine
-> DONE

// === STORY START ===

=== burne_start ===

{met_before:
    The same corner, the same bottle. Burne is where you left him. # type:environment
    He glances up from his journal, unsurprised. # type:stage_direction
    -> greeting_returning
- else:
    ~ met_before = true
    -> inn_corner_description ->
    A sharp-eyed man sits alone in the booth. His robes are plain, but his hands are steady and his gaze misses nothing. # type:stage_direction
    -> greeting
}

=== greeting ===
Burne closes his journal with a snap. # type:stage_direction

If you want my aid, you'll pay for it — and you'll use it well. # speaker:burne # mood:direct

+ [We need spells for a spellbook] -> spell_scribing
+ [We seek counsel about the Temple] -> counsel
+ [Will you join our expedition?] -> wont_join
+ [Examine the journal] -> examine_journal_then_return
+ [We'll be going] -> end

=== examine_journal_then_return ===
-> examine_journal ->
Burne's hand moves to cover the clasp. # type:stage_direction
That's not for browsing. # speaker:burne # mood:sharp
-> greeting_returning

=== greeting_returning ===
What is it this time? # speaker:burne # mood:impatient

+ [We need spells for a spellbook] -> spell_scribing
+ [We seek counsel about the Temple] -> counsel
+ [Will you join our expedition?] -> wont_join
+ [We'll be going] -> end

=== spell_scribing ===
Burne takes a slow drink from the bottle. # type:stage_direction

One thousand gold per spell level. And only from the list I choose to offer. # speaker:burne # mood:businesslike

+ [Show us the list] -> list_spells
+ [That's too dear] -> too_expensive
+ [Never mind] -> end

=== list_spells ===
Burne flips open the journal to a marked page and turns it toward you. Rows of formulae, tightly written. # type:stage_direction

First through third only. If you can't afford it, you shouldn't be meddling with what lies east. # speaker:burne # mood:stern

+ [We will pay (1000 gold)]
    {can_afford(1000):
        -> accept_payment
    - else:
        -> cant_afford
    }
+ [We will return later] -> end

=== accept_payment ===
~ takeGold(1000)
~ purchased_spell = true
~ modifyRelationship("burne", "respect", 10)

You count out the gold. Burne sweeps the coins into a pouch without counting them — he already knows the sum is right. # type:stage_direction

Good. Bring ink, time, and silence. # speaker:burne # mood:satisfied

+ [Understood] -> counsel_offer
+ [We must go] -> end

=== counsel_offer ===
Burne leans back, swirling the wine bottle. Something in his expression loosens — barely. # type:narration

Since you've shown good coin, I'll share a word of advice — free of charge. # speaker:burne

+ [We're listening] -> counsel
+ [No need, we'll be going] -> end

=== too_expensive ===
Then sharpen your sword instead. # speaker:burne # mood:dismissive

He returns to his journal. # type:stage_direction

+ [Perhaps we can discuss something else] -> greeting_returning
+ [We'll be going] -> end

=== cant_afford ===
You reach for your coin purse, but the sum falls short. # type:internal

Burne shakes his head. # type:stage_direction

Come back when you have the gold. # speaker:burne # mood:dismissive

+ [We'll return] -> end

=== counsel ===
Burne lowers his voice. The tavern noise covers the conversation. # type:atmosphere

Hommlet looks soft. It isn't. Something has been sniffing around it — and I don't like surprises. # speaker:burne # mood:guarded

+ [Who is sniffing?] -> agents_hint
+ [Where should we base ourselves?] -> basing
+ [Any final advice?] -> advice
+ [Thank you] -> end

=== agents_hint ===
Burne's eyes sweep the common room — checking who's listening. # type:stage_direction

If there are agents here, they'll hide behind trade, piety, or hospitality. Look for patterns. Look for money. # speaker:burne # mood:knowing

~ learnRumor("agents_hidden_in_hommlet")

+ [We'll keep our eyes open] -> counsel
+ [Thank you] -> end

=== basing ===
Hommlet is safer. Nulb is closer. # speaker:burne # mood:pragmatic

Burne traces a rough map on the table with his finger — the road, the river, the ruins. # type:stage_direction

If you base in Nulb, expect betrayal. If you base here, expect the road to bite you.

~ learnRumor("nulb_dangerous_base")

+ [We'll decide] -> counsel
+ [Thank you] -> end

=== advice ===
Burne sets down the bottle. His gaze is level, unblinking. # type:stage_direction

Don't boast. Don't trust easy smiles. And if you learn the Temple's true strength, tell me — immediately. # speaker:burne # mood:serious

~ setFlag("burne_wants_intel", true)
~ learnRumor("burne_intel_request")
~ modifyRelationship("burne", "trust", 10)

+ [Agreed] -> end
+ [Why should we report to you?] -> why_report

=== why_report ===
Burne stands. For a moment, you feel the air crackle — static along your skin, the faint smell of ozone. # type:stage_direction # effect:arcane_presence

Because Rufus and I are the only thing standing between this village and what comes out of the east. # speaker:burne # mood:blunt

He sits again. The charge fades. # type:stage_direction

If the Temple rises again and we aren't ready, Hommlet burns. So yes — tell me.

+ [Agreed] -> end
+ [We'll consider it] -> end

=== wont_join ===
Burne doesn't even look up from his wine. # type:stage_direction

I protect Hommlet. I don't die in holes for other people's glory. # speaker:burne # mood:firm

+ [Fair enough] -> counsel
+ [We understand] -> end

=== end ===
{trust_level > 0 or purchased_spell:
    Burne nods curtly. # type:stage_direction
    Don't get killed out there. # speaker:burne
    He reopens his journal before you've turned away. # type:narration
- else:
    Burne returns to his bottle and his journal, already half elsewhere in thought. # type:stage_direction
    The curtain sways shut behind you as you leave the booth. # type:atmosphere
}

-> END
