# RPGFuture World JSON Schema Definition

**Version**: 2.0  
**Phase**: 0 (World State & Conditions System)  
**Last Updated**: January 8, 2026

## Purpose

This document defines the authoritative JSON schema for RPGFuture world definitions. It ensures consistency between:
- Swift model definitions (`Models/*.swift`)
- JSON world files (`Resources/Worlds/*.json`)
- Kuzu graph database schema (`KuzuWorldGraph.swift`)
- Future expansion (Phases 1-5)

---

## Core Principles

1. **Type Safety**: All fields map directly to Swift Codable structs
2. **Extensibility**: `metadata` dictionaries allow custom properties without schema changes
3. **Validation**: WorldDefinition validates all ID references
4. **Graph-Ready**: Structure maps naturally to Kuzu nodes and relationships
5. **Future-Proof**: Reserved fields for Phase 1-5 features

---

## Root Structure

```json
{
  "id": "string (required, unique)",
  "name": "string (required)",
  "description": "string (required)",
  "startingLocationId": "string (required, must reference valid location)",
  "metadata": {
    "version": "string (semantic version)",
    "author": "string",
    "difficulty": "string (beginner|intermediate|advanced)",
    "phase": "string (0-5)"
  },
  "characters": [],
  "locations": [],
  "objects": [],
  "quests": []
}
```

---

## Character Schema

**Swift Model**: `Character` in `Models/Character.swift`  
**Kuzu Node**: `Character`

```json
{
  "id": "string (required, unique)",
  "name": "string (required)",
  "description": "string (required)",
  "isPlayer": "boolean (required)",
  "stats": {
    "level": "integer (required, >= 1)",
    "health": "integer (required, >= 0, <= maxHealth)",
    "maxHealth": "integer (required, > 0)",
    "mana": "integer (required, >= 0, <= maxMana)",
    "maxMana": "integer (required, >= 0)",
    "attributes": {
      "strength": "integer (Phase 0: flexible keys, Phase 1: typed Attributes struct)",
      "intelligence": "integer",
      "dexterity": "integer",
      "constitution": "integer",
      "wisdom": "integer (Phase 1)",
      "charisma": "integer (Phase 1)"
    }
  },
  "inventory": ["string (object IDs)"],
  "currentLocationId": "string (required, must reference valid location)",
  "dialogueOptions": [
    {
      "id": "string (required, unique within character)",
      "text": "string (required)",
      "conditions": ["Condition (optional)"],
      "nextNodeIds": ["string (dialogue graph)"]
    }
  ],
  "metadata": {
    "class": "string (Phase 0: free-form, Phase 1: typed Archetype)",
    "backstory": "string",
    "role": "string (quest_giver, merchant, etc.)"
  }
}
```

**Kuzu Relationships**:
- `AT_LOCATION` → Location
- `HAS_ITEM` → WorldObject
- `ASSIGNED_QUEST` → Quest

---

## Location Schema

**Swift Model**: `Location` in `Models/Location.swift`  
**Kuzu Node**: `Location`

```json
{
  "id": "string (required, unique)",
  "name": "string (required)",
  "description": "string (required)",
  "exits": [
    {
      "direction": "string (required: north|south|east|west|up|down|northeast|northwest|southeast|southwest)",
      "targetLocationId": "string (required, must reference valid location)",
      "isLocked": "boolean (optional, Phase 0B: backward compatibility)",
      "requiredItemId": "string (optional, Phase 0B: backward compatibility)",
      "conditions": [
        {
          "type": "string (required: has_item|world_flag|character_state|quest_complete|location_visited)",
          "key": "string (required: entity ID or flag name)",
          "expectedValue": {
            "bool": "boolean (use for has_item, world_flag, quest_complete, location_visited)",
            "string": "string (use for character_state: alive|dead|unconscious|fled)"
          }
        }
      ]
    }
  ],
  "characterIds": ["string (IDs of characters present)"],
  "objectIds": ["string (IDs of objects present)"],
  "isVisited": "boolean (required)",
  "metadata": {
    "region": "string (village, forest, dungeon, etc.)",
    "atmosphere": "string (peaceful, mysterious, dangerous, sacred)",
    "danger_level": "string (low, medium, high)",
    "light": "string (Phase 0: free-form, Phase 1: typed enum)",
    "dark": "string (true/false for darkness system)",
    "lore": "string (background information)"
  }
}
```

**Kuzu Relationships**:
- `HAS_EXIT` → Location (with direction, conditions stored as JSON)
- `CONTAINS_CHARACTER` ← Character
- `CONTAINS_OBJECT` ← WorldObject

---

## WorldObject Schema

**Swift Model**: `WorldObject` in `Models/Object.swift`  
**Kuzu Node**: `WorldObject`

```json
{
  "id": "string (required, unique)",
  "name": "string (required)",
  "description": "string (required)",
  "type": "string (required: weapon|armor|consumable|key|quest_item|miscellaneous)",
  "isPickupable": "boolean (required)",
  "effects": {
    "health": "string (Phase 0: string for JSON compatibility, Phase 2: typed Equipment struct)",
    "mana": "string",
    "damage": "string (Phase 2: DiceRoll)",
    "armor": "string (Phase 2: armor bonus)",
    "strength": "string",
    "light": "string (1 = provides light)"
  },
  "metadata": {
    "rarity": "string (common, uncommon, rare, epic, legendary)",
    "value": "string (gold value)",
    "weight": "string (Phase 2: encumbrance)",
    "unlocks": "string (location ID for keys)",
    "lore": "string"
  }
}
```

**Kuzu Relationships**:
- `HAS_ITEM` ← Character (via inventory)
- `CONTAINS_OBJECT` ← Location (at location)
- `QUEST_TARGET` ← Quest (for collect objectives)

**Phase 2 Expansion**:
- Equipment node type with typed properties (armorBonus, weaponDamage, maxDexBonus)
- WEARING/WIELDING relationships to Character

---

## Quest Schema

**Swift Model**: `Quest` in `Models/Quest.swift`  
**Kuzu Node**: `Quest`

```json
{
  "id": "string (required, unique)",
  "name": "string (required)",
  "description": "string (required)",
  "objectives": [
    {
      "id": "string (required, unique within quest)",
      "description": "string (required)",
      "type": "string (required: kill_npc|collect_item|visit_location|talk_to_npc)",
      "targetId": "string (required: character/object/location ID)",
      "requiredCount": "integer (required, >= 1)",
      "currentCount": "integer (required, >= 0, <= requiredCount)"
    }
  ],
  "rewards": {
    "experience": "string (Phase 0: string, Phase 4: integer)",
    "gold": "string",
    "items": ["string (object IDs, Phase 2)"]
  },
  "isCompleted": "boolean (required)",
  "metadata": {
    "questGiver": "string (character ID)",
    "difficulty": "string (easy, medium, hard)",
    "questChain": "string (Phase 5: procedural quest chains)"
  }
}
```

**Kuzu Relationships**:
- `ASSIGNED_QUEST` ← Character (character has quest)
- `QUEST_TARGET` → WorldObject/Character/Location (depends on objective type)

---

## Condition Schema (Phase 0)

**Swift Model**: `Condition` in `Models/Condition.swift`  
**Used In**: Exit conditions, dialogue conditions

```json
{
  "type": "string (required: has_item|world_flag|character_state|quest_complete|location_visited)",
  "key": "string (required: entity ID or flag name)",
  "expectedValue": {
    "bool": "boolean (use for has_item, world_flag, quest_complete, location_visited)",
    "string": "string (use for character_state: alive|dead|unconscious|fled)"
  }
}
```

**Condition Types**:

| Type | Key | ExpectedValue | Evaluates To |
|------|-----|---------------|--------------|
| `has_item` | Object ID | `{bool: true}` | Player has item in inventory |
| `world_flag` | Flag name | `{bool: true/false}` | Global boolean flag state |
| `character_state` | Character ID | `{string: "alive"}` | Character state matches |
| `quest_complete` | Quest ID | `{bool: true}` | Quest is completed |
| `location_visited` | Location ID | `{bool: true}` | Location has been visited |

**Storage**: Conditions stored as JSON in Kuzu `HAS_EXIT` relationship properties.

---

## Metadata Dictionary Pattern

All entities support `metadata: {string: string}` for extensibility without schema changes.

**Current Uses** (Phase 0):
- Custom properties for world flavor
- Tags and categorization
- Future feature flags

**Phase 1-5 Migration Path**:
1. Introduce typed property in Swift model
2. Keep metadata key for backward compatibility
3. Deprecate metadata key in Phase+1
4. Remove metadata key in Phase+2

**Example**:
```swift
// Phase 0: metadata["class"] = "fighter"
// Phase 1: Add `archetype: Archetype` property
// Phase 2: Deprecate metadata["class"]
// Phase 3: Remove metadata["class"]
```

---

## Type Conversions (Phase 0 → Phase 1+)

| Current (Phase 0) | Future Type | Migration |
|-------------------|-------------|-----------|
| `effects: {string: string}` | `effects: {string: Int}` | Parse integers in Phase 1 |
| `rewards: {string: string}` | `rewards: {string: Int}` | Parse integers in Phase 1 |
| `attributes: {string: Int}` | `attributes: Attributes` | Typed struct Phase 1 |
| `metadata["class"]` | `archetype: Archetype` | Enum Phase 1 |
| `metadata["light"]` | `lightLevel: LightLevel` | Enum Phase 1 |

---

## Validation Rules

The `WorldDefinition.validate()` method enforces:

1. **ID Uniqueness**: All entity IDs unique within type
2. **Reference Integrity**:
   - `startingLocationId` exists in locations
   - `currentLocationId` exists for all characters
   - Exit `targetLocationId` exists
   - Condition `key` references valid entity (for typed conditions)
   - `characterIds` in locations reference valid characters
   - `objectIds` in locations reference valid objects
   - Quest `targetId` references valid entity
3. **Constraint Validation**:
   - `health <= maxHealth`
   - `mana <= maxMana`
   - `currentCount <= requiredCount`
   - No circular location references

---

## Kuzu Schema Alignment

### Node Tables (6)

```cypher
Character {
  id (PK), name, description, is_player,
  level, health, max_health, mana, max_mana,
  stats_attributes (JSON), dialogue_options (JSON),
  metadata (JSON), created_at, updated_at
}

Location {
  id (PK), name, description, is_visited,
  metadata (JSON), created_at, updated_at
}

WorldObject {
  id (PK), name, description, object_type,
  is_pickupable, effects (JSON), metadata (JSON),
  created_at, updated_at
}

Quest {
  id (PK), name, description, is_completed,
  rewards (JSON), objectives (JSON), metadata (JSON),
  created_at, updated_at
}

World {
  id (PK), name, description, starting_location_id,
  metadata (JSON), created_at, updated_at
}

WorldState {
  id (PK), flags (JSON), character_states (JSON),
  object_states (JSON), created_at, updated_at
}
```

### Relationship Tables (8)

```cypher
AT_LOCATION (Character → Location)
  entered_at

HAS_ITEM (Character → WorldObject)
  acquired_at, quantity

HAS_EXIT (Location → Location)
  direction, conditions (JSON)

CONTAINS_OBJECT (Location → WorldObject)
  placed_at

CONTAINS_CHARACTER (Location → Character)
  since

ASSIGNED_QUEST (Character → Quest)
  assigned_at, progress (JSON)

QUEST_TARGET (Quest → WorldObject)
  objective_id, objective_type, required_count, current_count

HAS_WORLD (World → Location) [singleton]
```

---

## Phase Roadmap

### Phase 0 (Current) ✅
- [x] Condition system (5 types)
- [x] WorldState flags
- [x] Exit conditions
- [x] JSON format

### Phase 1: Pathfinder Attributes (Next)
- [ ] `Attributes` struct (STR/DEX/CON/INT/WIS/CHA)
- [ ] `Archetype` enum (fighter, wizard, rogue, etc.)
- [ ] Attribute modifiers (+1 per 2 points above 10)

### Phase 2: Skills, Feats, Equipment
- [ ] `Skills` array with ranks
- [ ] `Feats` array with prerequisites
- [ ] `Equipment` node type (armor bonus, weapon damage, max DEX)
- [ ] WEARING/WIELDING relationships

### Phase 3: Extended Schema
- [ ] `Faction` node type
- [ ] MEMBER_OF relationship
- [ ] RELATIONSHIP (Character ↔ Character) with type/strength

### Phase 4: Combat System
- [ ] d20 attack/damage rolls
- [ ] AC calculation
- [ ] Saving throws
- [ ] Initiative

### Phase 5: LLM Integration
- [ ] Procedural narration
- [ ] Dynamic NPC dialogue
- [ ] Quest generation

---

## JSON Schema Validation (Optional)

For external tools, a JSON Schema v7 definition can be generated:

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "$id": "https://rpgfuture.example.com/world-schema-v2.0.json",
  "title": "RPGFuture World Definition",
  "type": "object",
  "required": ["id", "name", "description", "startingLocationId", "metadata", "characters", "locations", "objects", "quests"],
  "properties": {
    "id": {"type": "string", "minLength": 1},
    "name": {"type": "string", "minLength": 1},
    "description": {"type": "string"},
    "startingLocationId": {"type": "string", "minLength": 1},
    "metadata": {
      "type": "object",
      "additionalProperties": {"type": "string"}
    },
    "characters": {"type": "array", "items": {"$ref": "#/definitions/Character"}},
    "locations": {"type": "array", "items": {"$ref": "#/definitions/Location"}},
    "objects": {"type": "array", "items": {"$ref": "#/definitions/WorldObject"}},
    "quests": {"type": "array", "items": {"$ref": "#/definitions/Quest"}}
  }
}
```

---

## Examples

See:
- `/Users/saileshpanchal/Code/RGPFuture/RPGFuture/RPGFuture/Resources/Worlds/starter_world.json`
- `/Users/saileshpanchal/Code/RGPFuture/RPGFuture/RPGFuture/Resources/Worlds/zork_world.json`
- `/Users/saileshpanchal/Code/iOSZork/ZorkEngine/ZorkFuture/ZorkFuture/Resources/world.json` (reference implementation)

---

## Change Log

| Version | Date | Changes |
|---------|------|---------|
| 2.0 | 2026-01-08 | Phase 0 complete: Conditions, JSON format, WorldState |
| 1.0 | 2026-01-05 | Initial YAML format, basic models |

---

**Maintainer**: Sailesh Panchal  
**Reference**: `/Users/saileshpanchal/Code/RGPFuture/CLAUDE.md`
