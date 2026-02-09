---
type: rules-config
world: Village of Hommlet
version: 1.0
---

# Rules Configuration: Village of Hommlet

## Scale Model
- scale_type: linear
- scale_base: 1
- scale_axes: all linear (Pathfinder 1e standard)

## Granularity
- detail: full
- time: round-based (6 seconds)

## Attributes
- system: pathfinder_1e
- attributes: strength, dexterity, constitution, intelligence, wisdom, charisma
- modifier_formula: floor((score - 10) / 2)

## Resolution
- resolver_type: dice(d20)
- attack: d20 + BAB + ability_mod vs AC
- skill_check: d20 + ranks + ability_mod + misc vs DC
- save: d20 + base_save + ability_mod vs DC
- modifier_scaling: +1 = +5% success probability on d20

## Effect Model
- damage: linear (weapon dice + ability_mod + bonuses)
- healing: linear (spell dice + caster_level)
- domains: physical, mental, social, mystical

## Challenge Tags

| Tag | Resolution Function | Description |
|-----|---------------------|-------------|
| combat | applyStandardAttackCheck | d20 + BAB + STR/DEX vs AC |
| social | applySkillCheck(diplomacy/bluff/intimidate) | d20 + skill ranks + CHA mod vs DC |
| stealth | applySkillCheck(stealth) vs applySkillCheck(perception) | Opposed d20 checks |
| investigation | applySkillCheck(perception/search/knowledge) | d20 + skill + INT/WIS vs DC |
| puzzle | evaluatePuzzleConditions | Flag/item/state checks, no dice roll |
| magic | applySpellResolution | Caster level check, save DCs = 10 + spell_level + ability_mod |
| trap | applySkillCheck(perception) then applySkillCheck(disable_device) | Two-phase detection + disarm |

## Difficulty Class Guidelines
- Easy: DC 10
- Moderate: DC 15
- Hard: DC 20
- Very Hard: DC 25
- Nearly Impossible: DC 30

## Level Range
- Starting level: 1
- Expected cap for this module: 3
- Encounter CR range: 1/4 to 4
