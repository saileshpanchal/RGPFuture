---
type: puzzle-catalog
world: Village of Hommlet
requires: world-skeleton, rules-config
version: 1.0
---

# Puzzle: Moathouse Gate

## Overview
- category: lock_mechanism
- difficulty: 3
- location: Old Moathouse
- arc_beat: threshold
- description: A heavy rusted iron gate blocks the passage deeper into the
  moathouse. A large padlock secures it, resistant to brute force.

## Dependencies
- requires_item: none (first puzzle in chain)
- requires_flag: none

## Solutions

### Use Brass Key
- type: item_use
- challenge_tag: puzzle
- steps:
  1. Obtain brass key from Bandit Leader (combat or pickpocket)
  2. Use brass key on padlock
  3. Gate swings open
- rewards: access to Moathouse Dungeon
- flags_set: moathouse_gate_open = true

### Force the Lock
- type: skill_check
- challenge_tag: investigation
- steps:
  1. Examine the padlock (Perception DC 12)
  2. Pick the lock (Disable Device DC 18)
- rewards: access to Moathouse Dungeon, 25 xp
- flags_set: moathouse_gate_open = true

### Break the Gate
- type: combat
- challenge_tag: combat
- steps:
  1. Attack the gate (Hardness 8, HP 30)
  2. Gate breaks after enough damage
- rewards: access to Moathouse Dungeon
- flags_set: moathouse_gate_open = true, moathouse_gate_destroyed = true

## Hints
1. "The padlock looks sturdy, but all locks have a key somewhere."
2. "That bandit leader seemed to carry something on his belt..."
3. "The brass key from the bandit leader fits this padlock."

---

# Puzzle: Hidden Passage

## Overview
- category: environment
- difficulty: 5
- location: Moathouse Dungeon
- arc_beat: tests
- description: A section of the dungeon wall looks slightly different from
  the rest — newer mortar between older stones. Something is hidden behind it.

## Dependencies
- requires_puzzle: Moathouse Gate — provides state (access to dungeon)
- requires_flag: moathouse_gate_open

## Solutions

### Detect and Open
- type: skill_check
- challenge_tag: investigation
- steps:
  1. Notice the wall anomaly (Perception DC 15)
  2. Search for a trigger mechanism (Search DC 18)
  3. Press the loose stone to reveal passage
- rewards: access to secret chamber, 50 xp
- flags_set: hidden_passage_found = true

### Brute Force
- type: environment
- challenge_tag: combat
- steps:
  1. Notice the wall anomaly (Perception DC 15)
  2. Break through the wall (Hardness 5, HP 20)
- rewards: access to secret chamber, noisy (alerts enemies)
- flags_set: hidden_passage_found = true, passage_forced = true

## Hints
1. "These dungeon walls aren't all the same age."
2. "Look for mortar that's a different color — newer work amid ancient stone."
3. "Press the loose stone near the floor on the east wall."

---

# Puzzle Dependencies

- from: Moathouse Gate
  to: Hidden Passage
  provides: state
  description: Opening the gate provides access to the dungeon where the hidden passage is located

## Dependency Graph

```
[Moathouse Gate] --state--> [Hidden Passage]
```

## Graph Statistics
- Total puzzles: 2
- Maximum depth: 2
- Entry puzzles (no dependencies): 1 (Moathouse Gate)
- Terminal puzzles (nothing depends on them): 1 (Hidden Passage)
