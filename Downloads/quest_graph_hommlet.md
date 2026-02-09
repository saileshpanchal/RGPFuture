---
type: quest-module
world: Village of Hommlet
requires: world-skeleton, rules-config, equipment-catalog, character-catalog
version: 1.0
author: RPGFuture WorldBuilder
---

# Quest Graph: Village of Hommlet

This quest catalog defines 3 quests with dependency edges forming a directed
graph. Quest 1 and Quest 2 both feed into Quest 3.

---

# Quest: Investigate the Traders

## Overview
- description: Brother Calmert at the Church of St. Cuthbert has noticed
  suspicious activity at the Trading Post — late-night meetings, coded messages,
  and strangers passing through. He asks the player to investigate discreetly.
- type: side
- giver: Calmert
- giver_location: Church of St. Cuthbert
- level_range: 1-2
- reward_summary: 50 gp and Church faction reputation

## Prerequisites
- quests: none
- flags: calmert_trust_high (requires building trust with Calmert first)
- items: none

## Objectives
1. [required] Speak with Calmert about his suspicions
2. [required] Observe the Trading Post at night (Perception DC 12)
3. [optional] Search the Storeroom for evidence (Search DC 15)
4. [required] Report findings to Calmert

## Rewards
- gold: 50
- xp: 150
- items: Scroll of Detect Evil
- reputation: Church of St. Cuthbert +0.3
- flags: traders_investigated = true, suspicious_traders_info = true

## Arc Beat
- beat: call_to_adventure
- emotional_trend: rise
- difficulty_band: 0.75

---

# Quest: The Moathouse Mystery

## Overview
- description: Rumors of bandits in the old moathouse have the villagers worried.
  Ostler the Innkeeper asks the player to investigate the ruins east of town and
  deal with any threats they find.
- type: main
- giver: Ostler the Innkeeper
- giver_location: Inn of the Welcome Wench
- level_range: 1-3
- reward_summary: 100 gp and a magical longsword

## Prerequisites
- quests: none
- flags: none
- items: none

## Objectives
1. [required] Speak with Ostler about the bandit rumors
2. [required] Travel to the Old Moathouse via South Road
3. [required] Investigate the moathouse ruins
4. [required] Defeat or capture the Bandit Leader
5. [optional] Rescue the Captured Merchant
6. [required] Return to Ostler with findings

## Rewards
- gold: 100
- xp: 250
- items: Longsword +1
- reputation: Villagers of Hommlet +0.2
- flags: moathouse_cleared = true, moathouse_explored = true

## Arc Beat
- beat: threshold
- emotional_trend: tension
- difficulty_band: 1.0

---

# Quest: Temple Approach

## Overview
- description: Evidence from the moathouse and the trader investigation reveals
  a connection to the Temple of Elemental Evil. The village elders, now aware of
  the threat, ask the player to scout the Temple approach and assess the danger.
- type: main
- giver: Burne
- giver_location: Tower of Burne and Rufus
- level_range: 2-3
- reward_summary: 200 gp, Tower faction support, access to Burne's spell services

## Prerequisites
- quests: The Moathouse Mystery
- flags: moathouse_explored, suspicious_traders_info
- items: none

## Objectives
1. [required] Report moathouse and trader findings to Burne
2. [required] Receive Burne's briefing on the Temple history
3. [required] Scout the road to the Temple ruins
4. [optional] Map the Temple exterior defenses
5. [required] Return to Burne with intelligence

## Rewards
- gold: 200
- xp: 400
- items: Wand of Magic Missiles (3 charges)
- reputation: Tower of Burne and Rufus +0.4
- flags: temple_discovered = true, temple_approach_complete = true

## Arc Beat
- beat: midpoint_reveal
- emotional_trend: tension
- difficulty_band: 1.25

---

# Quest Dependencies

Explicit edges between quests forming a dependency graph:

- from: Investigate the Traders
  to: Temple Approach
  unlock_reason: info
  description: Information about suspicious traders reveals Temple agents in village

- from: The Moathouse Mystery
  to: Temple Approach
  unlock_reason: location
  description: Moathouse exploration reveals documents pointing to the Temple

## Dependency Graph

```
[Investigate the Traders] --info--> [Temple Approach]
                                          ^
[The Moathouse Mystery] ---location------/
```

## Graph Statistics
- Total quests: 3
- Entry quests (no prerequisites): 2 (Traders, Moathouse)
- Terminal quests (nothing depends on them): 1 (Temple Approach)
- Maximum depth: 2
- Convergence point: Temple Approach (requires both predecessors)
