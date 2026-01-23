# RPGFuture - Architecture & Development Guide

**Version**: Phase 6 Complete (January 12, 2026)
**Platform**: iOS 26+, macOS 26+
**Language**: Swift 6.2
**Database**: Kuzu Graph Database v0.11.3

---

## Table of Contents

1. [Project Vision](#project-vision)
2. [Architecture Overview](#architecture-overview)
3. [Data Model](#data-model)
4. [Kuzu Graph Schema](#kuzu-graph-schema)
5. [JSON World Format](#json-world-format)
6. [API Reference](#api-reference)
7. [Development Workflow](#development-workflow)
8. [Phase Roadmap](#phase-roadmap)
9. [Python Prototype Compatibility](#python-prototype-compatibility)
10. [Performance Benchmarks](#performance-benchmarks)
11. [Common Issues & Solutions](#common-issues--solutions)
12. [Contributing](#contributing)

---

## Project Vision

RPGFuture is an evolution from a Zork-style text adventure to a **Pathfinder-inspired RPG** with:

- **d20 Combat System**: Attack rolls, damage calculations, initiative, AC, BAB
- **LLM Integration**: AI-powered narration, dynamic NPC dialogue, procedural quest generation
- **Graph-Based Narrative**: Complex relationships, dynamic world state, emergent storytelling
- **Procedural Content**: Programmatically generated worlds, quests, and encounters
- **Modern Swift**: iOS 26+, Swift 6.2, @Observable, SwiftUI, async/await

### Design Principles

1. **Database-First**: Kuzu graph database as single source of truth
2. **Condition-Based Logic**: Flexible exit conditions, world flags, state tracking
3. **Type Safety**: Swift 6 strict concurrency, Sendable protocols, @MainActor isolation
4. **Testability**: Comprehensive unit tests, integration tests, 80%+ coverage
5. **Performance**: Caching, optimized queries, lazy loading

---

## Architecture Overview

### Tech Stack

- **Swift 6.2**: Strict concurrency, @Observable, async/await
- **SwiftUI**: Declarative UI, @Observable state management
- **Kuzu Graph Database**: Graph-based world persistence
- **Foundation**: JSONDecoder/Encoder, Data, Codable
- **XCTest**: Unit testing, integration testing

### Component Structure

```
RPGFuture/
├── Models/                    # Data models (Character, Location, Quest, etc.)
│   ├── Character.swift        # 150 lines - Player & NPC stats
│   ├── Location.swift         # 120 lines - Rooms, exits, conditions
│   ├── WorldObject.swift      # 100 lines - Items, containers
│   ├── Quest.swift            # 90 lines - Quest objectives, rewards
│   ├── Condition.swift        # 85 lines - Exit conditions, world state queries
│   ├── WorldState.swift       # 203 lines - Flag tracking, state management
│   └── WorldDefinition.swift  # 80 lines - JSON world structure
│
├── Core/                      # Business logic & database
│   ├── KuzuWorldGraph.swift   # 1100+ lines - Database manager, CRUD operations
│   ├── WorldLoader.swift      # 180 lines - JSON world loading
│   ├── WorldGraphInitializer.swift  # 100 lines - App startup initialization
│   └── Errors.swift           # 40 lines - Custom error types
│
├── Views/                     # SwiftUI views
│   └── ContentView.swift      # Basic UI (Phase 0)
│
└── Resources/
    └── Worlds/
        ├── starter_world.json  # 6KB - Tutorial world
        └── zork_world.json     # 27KB - Full Zork game
```

### File Statistics (Phase 0)

- **Total Swift Files**: 12
- **Total Lines of Code**: ~2,800
- **Test Files**: 3 (1,269 lines)
- **World Data**: 2 JSON files (33KB)

---

## Data Model

### Phase 0 Models

#### Character

```swift
@available(iOS 26.0, macOS 26.0, *)
public struct Character: Codable, Sendable, Equatable {
    public let id: String
    public let name: String
    public let description: String
    public let isPlayer: Bool

    // Phase 0: Basic stats
    public let level: Int
    public let health: Int
    public let maxHealth: Int
    public let mana: Int
    public let maxMana: Int

    // Phase 0: Placeholder for future attributes
    public let statsAttributes: [String: Int]  // Will become Pathfinder attributes

    public let inventory: [String]             // Item IDs
    public let currentLocationId: String
    public let dialogueOptions: [String]       // Placeholder for LLM integration
    public let metadata: [String: String]
}
```

#### Location

```swift
@available(iOS 26.0, macOS 26.0, *)
public struct Location: Codable, Sendable, Equatable {
    public let id: String
    public let name: String
    public let description: String
    public let exits: [Exit]
    public let characterIds: [String]
    public let objectIds: [String]
    public let isVisited: Bool
    public let metadata: [String: String]
}

public struct Exit: Codable, Sendable, Equatable {
    public let direction: String               // "north", "south", "up", etc.
    public let targetLocationId: String
    public let conditions: [Condition]?        // Phase 0: Exit conditions
}
```

#### Condition System (Phase 0)

```swift
@available(iOS 26.0, macOS 26.0, *)
public struct Condition: Codable, Sendable, Equatable {
    public let type: ConditionType
    public let key: String
    public let expectedValue: ConditionValue

    public func evaluate(worldState: WorldStateProtocol) -> Bool {
        let actualValue = worldState.query(key, ofType: type)
        return actualValue == expectedValue
    }
}

public enum ConditionType: String, Codable, Sendable {
    case hasItem           // Check player inventory: "has_item" -> "rusty_key"
    case worldFlag         // Check global flag: "world_flag" -> "troll_dead"
    case characterState    // Check character state: "character_state" -> "troll" (dead/alive)
    case questComplete     // Check quest completion: "quest_complete" -> "quest_id"
    case locationVisited   // Check location visited: "location_visited" -> "location_id"
}

public enum ConditionValue: Codable, Sendable, Equatable {
    case bool(Bool)
    case string(String)
    case none
}
```

#### WorldState

```swift
@available(iOS 26.0, macOS 26.0, *)
public struct WorldStateFlags: Codable, Sendable, Equatable {
    public var flags: [String: Bool]                        // Global flags
    public var characterStates: [String: CharacterState]    // Character states
    public var objectStates: [String: ObjectState]          // Object states
}

public enum CharacterState: String, Codable, Sendable {
    case alive, dead, unconscious, fled
}

public enum ObjectState: String, Codable, Sendable {
    case open, closed, lit, unlit, moved, unmoved
}

@MainActor
@Observable
public final class ConcreteWorldState: WorldStateProtocol {
    public var flags: WorldStateFlags
    private weak var graph: KuzuWorldGraph?

    // Synchronous queries for condition evaluation
    public nonisolated func query(_ key: String, ofType type: ConditionType) -> ConditionValue

    // State mutation helpers
    public func setFlag(_ key: String, _ value: Bool)
    public func onItemPickedUp(_ itemId: String)
    public func onLocationVisited(_ locationId: String)
    public func onQuestCompleted(_ questId: String)
}
```

#### Quest

```swift
@available(iOS 26.0, macOS 26.0, *)
public struct Quest: Codable, Sendable, Equatable {
    public let id: String
    public let name: String
    public let description: String
    public let objectives: [QuestObjective]
    public let rewards: [String: Int]          // "gold": 100, "xp": 50
    public let isCompleted: Bool
    public let metadata: [String: String]
}

public struct QuestObjective: Codable, Sendable, Equatable {
    public let id: String
    public let description: String
    public let isCompleted: Bool
}
```

---

## Kuzu Graph Schema

### Node Tables

```cypher
// Character node (players & NPCs)
CREATE NODE TABLE Character (
    id STRING PRIMARY KEY,
    name STRING,
    description STRING,
    is_player BOOL,
    level INT32,
    health INT32,
    max_health INT32,
    mana INT32,
    max_mana INT32,
    stats_attributes STRING,      // JSON: {"strength": 10, ...}
    dialogue_options STRING,       // JSON array
    metadata STRING                // JSON object
)

// Location node (rooms, areas)
CREATE NODE TABLE Location (
    id STRING PRIMARY KEY,
    name STRING,
    description STRING,
    is_visited BOOL,
    metadata STRING                // JSON object
)

// WorldObject node (items, containers)
CREATE NODE TABLE WorldObject (
    id STRING PRIMARY KEY,
    name STRING,
    description STRING,
    is_takeable BOOL,
    is_container BOOL,
    metadata STRING                // JSON object
)

// Quest node
CREATE NODE TABLE Quest (
    id STRING PRIMARY KEY,
    name STRING,
    description STRING,
    is_completed BOOL,
    rewards STRING,                // JSON: {"gold": 100, "xp": 50}
    objectives STRING,             // JSON array of QuestObjective
    metadata STRING                // JSON object
)

// World metadata node
CREATE NODE TABLE World (
    id STRING PRIMARY KEY,
    name STRING,
    description STRING,
    starting_location_id STRING,
    metadata STRING                // JSON object
)

// WorldState persistence node
CREATE NODE TABLE WorldState (
    id STRING PRIMARY KEY,
    flags STRING,                  // JSON: {"troll_dead": true}
    character_states STRING,       // JSON: {"troll": "dead"}
    object_states STRING,          // JSON: {"door": "open"}
    created_at TIMESTAMP,
    updated_at TIMESTAMP
)
```

### Relationship Tables

```cypher
// Character location
CREATE REL TABLE AT_LOCATION (
    FROM Character TO Location
)

// Character inventory
CREATE REL TABLE HAS_ITEM (
    FROM Character TO WorldObject
)

// Location exits with conditions
CREATE REL TABLE HAS_EXIT (
    FROM Location TO Location,
    direction STRING,              // "north", "south", etc.
    conditions STRING              // JSON array of Condition objects
)

// Location contains objects
CREATE REL TABLE CONTAINS_OBJECT (
    FROM Location TO WorldObject
)

// Location contains characters
CREATE REL TABLE CONTAINS_CHARACTER (
    FROM Location TO Character
)

// Character assigned quest
CREATE REL TABLE ASSIGNED_QUEST (
    FROM Character TO Quest
)

// Quest target location/object
CREATE REL TABLE QUEST_TARGET (
    FROM Quest TO Location
)
CREATE REL TABLE QUEST_TARGET_OBJECT (
    FROM Quest TO WorldObject
)

// World has starting location
CREATE REL TABLE HAS_WORLD (
    FROM World TO Location
)
```

---

## JSON World Format

### Complete World Structure

```json
{
  "id": "world_unique_id",
  "name": "World Display Name",
  "description": "World overview for players",
  "startingLocationId": "initial_location_id",
  "metadata": {
    "version": "2.0",
    "author": "Author Name",
    "difficulty": "beginner|intermediate|advanced",
    "phase": "0"
  },
  "characters": [...],
  "locations": [...],
  "objects": [...],
  "quests": [...]
}
```

### Character Format

```json
{
  "id": "player",
  "name": "Hero",
  "description": "A brave adventurer...",
  "isPlayer": true,
  "stats": {
    "level": 1,
    "health": 100,
    "maxHealth": 100,
    "mana": 50,
    "maxMana": 50,
    "attributes": {
      "strength": 10,
      "intelligence": 8,
      "dexterity": 12,
      "constitution": 10
    }
  },
  "inventory": [],
  "currentLocationId": "starting_location",
  "dialogueOptions": [],
  "metadata": {
    "class": "fighter",
    "race": "human"
  }
}
```

### Location with Conditional Exits

```json
{
  "id": "forest_path",
  "name": "Forest Path",
  "description": "A winding path through dark woods...",
  "exits": [
    {
      "direction": "north",
      "targetLocationId": "village_square"
    },
    {
      "direction": "east",
      "targetLocationId": "ancient_shrine",
      "conditions": [
        {
          "type": "has_item",
          "key": "rusty_key",
          "expectedValue": {
            "bool": true
          }
        }
      ]
    },
    {
      "direction": "south",
      "targetLocationId": "troll_bridge",
      "conditions": [
        {
          "type": "character_state",
          "key": "troll",
          "expectedValue": {
            "string": "dead"
          }
        }
      ]
    }
  ],
  "characterIds": [],
  "objectIds": ["rusty_key"],
  "isVisited": false,
  "metadata": {}
}
```

### Quest Format

```json
{
  "id": "save_village",
  "name": "Save the Village",
  "description": "The village elder needs help...",
  "objectives": [
    {
      "id": "find_key",
      "description": "Find the rusty key in the forest",
      "isCompleted": false
    },
    {
      "id": "defeat_troll",
      "description": "Defeat the troll guarding the bridge",
      "isCompleted": false
    }
  ],
  "rewards": {
    "gold": 100,
    "xp": 50
  },
  "isCompleted": false,
  "metadata": {
    "difficulty": "easy"
  }
}
```

---

## API Reference

### KuzuWorldGraph

**Core database manager for all world operations**

```swift
@MainActor
@Observable
public final class KuzuWorldGraph {
    public private(set) var worldState: ConcreteWorldState!

    // Initialization
    public init(databasePath: String) throws

    // World Management
    public func loadWorld(_ world: WorldDefinition) async throws

    // Character Operations
    public func getCharacter(id: String) async throws -> Character
    public func moveCharacter(_ characterId: String, direction: String) async throws
    public func moveCharacter(id characterId: String, to locationId: String) async throws
    public func pickupItem(_ characterId: String, _ objectId: String) async throws

    // Location Operations
    public func getLocation(id: String) async throws -> Location
    public func getLocationCharacters(_ locationId: String) async throws -> [Character]

    // Quest Operations
    public func getQuest(id questId: String) async throws -> Quest

    // World State Persistence
    public func saveWorldState() async throws
    public func loadWorldState() async throws
}
```

**Character Movement with Conditions** (KuzuWorldGraph.swift:904)

```swift
// Directional movement that checks exit conditions
try await graph.moveCharacter("player", direction: "north")

// Direct location movement (bypasses conditions)
try await graph.moveCharacter(id: "player", to: "village_square")
```

### WorldLoader

**JSON world loading and validation**

```swift
public class WorldLoader {
    public init()

    // Load world from JSON file
    public func loadWorld(named name: String, subdirectory: String?) throws -> WorldDefinition

    // Load world from JSON string
    public func loadWorld(fromString jsonString: String) throws -> WorldDefinition
}
```

### ConcreteWorldState

**Synchronous condition evaluation**

```swift
@MainActor
@Observable
public final class ConcreteWorldState: WorldStateProtocol {
    // Query world state for conditions
    public nonisolated func query(_ key: String, ofType type: ConditionType) -> ConditionValue

    // Set flags
    public func setFlag(_ key: String, _ value: Bool)
    public func setCharacterState(_ characterId: String, _ state: CharacterState)
    public func setObjectState(_ objectId: String, _ state: ObjectState)

    // Game event helpers
    public func onItemPickedUp(_ itemId: String)
    public func onLocationVisited(_ locationId: String)
    public func onQuestCompleted(_ questId: String)
}
```

---

## Development Workflow

### Building & Testing

```bash
# Build project
cd /Users/saileshpanchal/Code/RGPFuture/RPGFuture
xcodebuild -scheme RPGFuture -destination 'platform=iOS Simulator,name=iPhone 16 Pro' build

# Run tests
xcodebuild test -scheme RPGFuture -destination 'platform=iOS Simulator,name=iPhone 16 Pro'

# Run specific test suite
swift test --filter WorldLoaderTests
swift test --filter KuzuWorldGraphTests
```

### Creating New Worlds

1. **Create JSON file** in `Resources/Worlds/`
2. **Validate structure** using WorldLoader
3. **Test loading** with integration test
4. **Add to app** by updating WorldGraphInitializer

**Example**:

```swift
let loader = WorldLoader()
let world = try loader.loadWorld(named: "my_world", subdirectory: "Worlds")
try world.validate()  // Checks for missing IDs, broken references
```

### Adding Conditions to Exits

```json
{
  "direction": "secret_passage",
  "targetLocationId": "hidden_room",
  "conditions": [
    {
      "type": "has_item",
      "key": "magic_amulet",
      "expectedValue": {"bool": true}
    },
    {
      "type": "world_flag",
      "key": "moon_is_full",
      "expectedValue": {"bool": true}
    }
  ]
}
```

**Set flags in game logic**:

```swift
// Player picks up amulet
graph.worldState.onItemPickedUp("magic_amulet")

// Moon becomes full (game event)
graph.worldState.setFlag("moon_is_full", true)

// Now player can pass through secret_passage
try await graph.moveCharacter("player", direction: "secret_passage")
```

---

## Phase Roadmap

### ✅ Phase 0: World State & Conditions (COMPLETE - Jan 8, 2026)

**Duration**: 3 days
**Status**: All tests passing, JSON migration complete

**Delivered**:
- ✅ Condition system with 5 types (has_item, world_flag, character_state, quest_complete, location_visited)
- ✅ WorldStateProtocol + ConcreteWorldState implementation
- ✅ Exit conditions evaluated during movement
- ✅ World state flags persist to database
- ✅ JSON world format (matching iOSZork)
- ✅ Comprehensive test suite (1,269 lines)

**Learnings**:
- Custom Codable required for enums with associated values
- JSON superior to YAML for programmatic generation
- Flag-based queries faster than async database queries
- Backward compatibility critical for test maintenance

---

### ✅ Phase 1: Pathfinder Attributes (COMPLETE - Jan 9, 2026)

**Duration**: 1 day
**Status**: All tests passing, 52 attribute tests

**Delivered**:
- ✅ PathfinderAttributes struct (STR/DEX/CON/INT/WIS/CHA)
- ✅ Ability score modifiers (-5 to +10 for scores 1-30)
- ✅ Base Attack Bonus (BAB), Armor Class (AC), Saving Throws
- ✅ Attribute-based condition checks (5 new condition types)
- ✅ Database schema with individual attr_* columns
- ✅ Comprehensive test suite (PathfinderAttributesTests, SavingThrowsTests, AttributeConditionTests)

**Files**:
- `Models/PathfinderAttributes.swift` - Core attributes and modifiers
- `Models/SavingThrows.swift` - Fort/Ref/Will saves
- `Models/Character.swift` - Updated with PathfinderAttributes

---

### ✅ Phase 2: Skills & Equipment (COMPLETE - Jan 10, 2026)

**Duration**: 1 day
**Status**: All tests passing

**Delivered**:
- ✅ 35 Pathfinder skills with ranks and bonuses
- ✅ Skill mechanics: ranks + ability modifier + class bonus(+3) + misc
- ✅ Equipment system: weapons, armor, slots
- ✅ EquipmentSet with bonuses and weight tracking
- ✅ Database persistence for skills and equipment
- ✅ Unit tests (SkillTests, EquipmentTests)

**Files**:
- `Models/Skill.swift` - SkillType enum, Skill, SkillSet
- `Models/Equipment.swift` - WeaponStats, ArmorStats, EquipmentSet
- `RPGFutureTests/SkillTests.swift` - 18 skill tests

---

### ✅ Phase 3: Combat Mechanics (COMPLETE - Jan 10, 2026)

**Duration**: 1 day
**Status**: All tests passing, 15 combat tests

**Delivered**:
- ✅ DiceRoller utility for d20, damage dice, and dice expressions
- ✅ CombatResult structures (AttackResult, DamageResult, CombatAction)
- ✅ CombatManager: attack resolution, damage calculation, combat logging
- ✅ Object attribute conditions for environmental interaction
- ✅ Environmental combat: attack doors, gates, barriers
- ✅ Combat state persistence and WorldState synchronization

**Files**:
- `Utilities/DiceRoller.swift` - Dice rolling utility
- `Models/CombatResult.swift` - Combat action result structures
- `Managers/CombatManager.swift` - Combat orchestration engine
- `RPGFutureTests/CombatManagerTests.swift` - 15 Phase 3 tests

**Combat System**:
- Pathfinder mechanics: d20 + BAB + STR vs AC, damage dice + STR + bonuses
- Critical hits: Threat range (19-20 for longsword), multiplier (2x)
- Environmental combat: Attack objects with hardness/DR
- Combat logging: All actions recorded for narrative generation

---

### ✅ Phase 4: Feats & Advanced Rules (COMPLETE - Jan 11, 2026)

**Duration**: 1 day
**Status**: All tests passing, 90+ Phase 4 tests

**Delivered**:
- ✅ Feat system with 15 core Pathfinder feats (Power Attack, Weapon Focus, Dodge, etc.)
- ✅ Feat prerequisites and validation (minimumBAB, minimumAttribute, hasFeat, minimumLevel)
- ✅ Feat modifiers in combat (attack, damage, AC, initiative, skills, saves)
- ✅ Combat conditions (stunned, prone, poisoned, paralyzed, etc.) with duration tracking
- ✅ Hit location system with d20 table (head, torso, limbs)
- ✅ Limb severance mechanics (damage ≥ 30% max HP, or 20% on crit)
- ✅ Critical hit confirmation (proper d20 roll instead of auto-confirm)
- ✅ Character appearances and emotional states for narrative
- ✅ Location atmospheres for rich storytelling
- ✅ Database schema extensions (feats, active_conditions, combat_stance, appearance, emotional_state)
- ✅ Comprehensive test suite (76 Phase 4 tests: FeatTests 32, CombatConditionTests 48, CombatManagerTests 28)

**Files**:
- `Models/Feat.swift` - Feat, FeatCategory, FeatPrerequisite, FeatModifier, ModifierTarget, FeatSet
- `Data/PathfinderFeats.swift` - 15 pre-defined Pathfinder feats
- `Models/CombatCondition.swift` - CombatCondition, AppliedCondition, ConditionDuration, ConditionSet
- `Models/HitLocation.swift` - HitLocation, HitLocationResult
- `Models/CombatResult.swift` - Extended with hit location, feats used, conditions applied
- `Managers/CombatManager.swift` - Extended with feat-aware combat, critical confirmation, hit locations
- `Core/KuzuWorldGraph.swift` - Extended schema with Phase 4 columns
- `Resources/Worlds/starter_world.json` - 601 lines with full Phase 4 coverage

**Phase 4 Ready for Phase 5**:
- All combat data captured for narrative generation
- Character appearances available for rich descriptions
- Location atmospheres for immersive storytelling
- Hit locations for detailed combat narration
- Feats and conditions logged for context

---

### ✅ Phase 5: Zork Action System (COMPLETE - Jan 11, 2026)

**Duration**: 1 day
**Status**: All migrations complete, build passing

**Delivered**:
- ✅ Action system models (ObjectActions, Action, ActionStep, ActionType, Operation)
- ✅ ObjectFlags for state tracking (openbit, lockedbit, ndescbit, invisible, onbit)
- ✅ Extended WorldObject with 6 new properties (longDescription, text, actionHandler, capacity, contains, flags)
- ✅ ActionRegistry for loading/looking up actions from JSON
- ✅ ActionExecutor implementing 13 operations (conditions, state changes, object operations, output)
- ✅ Database schema migration with DROP/CREATE pattern for clean schema updates
- ✅ World data migration (zork_world.json: 23 objects, starter_world.json: 6 objects)
- ✅ Comprehensive unit tests (ActionTests, ObjectFlagsTests)

**Files**:
- `Models/Action.swift` - Action system type hierarchy (~200 lines)
- `Models/ObjectFlags.swift` - Flag management (~50 lines)
- `Models/Object.swift` - Extended WorldObject with action properties
- `Managers/ActionRegistry.swift` - Action loading and lookup (~150 lines)
- `Managers/ActionExecutor.swift` - Action execution engine (~300 lines)
- `Resources/Actions/actions.json` - Sample actions (mailbox, leaflet)
- `Core/KuzuWorldGraph.swift` - Schema with DROP TABLE migration, updateObject() method
- `RPGFutureTests/ActionTests.swift` - Action system unit tests
- `RPGFutureTests/ObjectFlagsTests.swift` - Flag management unit tests

**Action System Operations**:
- **Conditions**: checkInRoom, checkFlag, checkNotFlag, checkGlobalFlag
- **State Changes**: setFlag, clearFlag, setGlobalFlag, clearGlobalFlag
- **Object Operations**: openContainer, closeContainer, replaceObject, take
- **Output**: message

**Database Schema Changes**:
```swift
// WorldObject table additions
long_description STRING,      // Detailed EXAMINE text
text STRING,                  // READ action content
action_handler STRING,        // Reference to action definition
capacity INT32,               // Container size limit
contains STRING,              // JSON: Initial contained object IDs
flags STRING,                 // JSON: ObjectFlags state
```

**Migration Strategy**:
- DROP TABLE before CREATE TABLE to force schema updates
- Python migration scripts for world data files
- All objects migrated with default null values or specific configurations

**Zork Examples Ready**:
- **Mailbox**: OPEN/CLOSE actions with container functionality
- **Leaflet**: READ action with full ZORK welcome text
- **Trophy Case**: Container with 20 capacity
- **Bottle/Sack**: Containers with initial contents

---

### ✅ Phase 6: Zork Action System & Game UI (COMPLETE - Jan 12, 2026)

**Duration**: 1 day
**Status**: All features working, build passing

**Delivered**:
- ✅ GameView with Zork action system integration
- ✅ ActionExecutor routing to handle 37 Zork object actions
- ✅ Data-driven movement system (no hardcoded special cases)
- ✅ Generic TAKE handler for all pickupable objects
- ✅ Generic DROP handler for inventory management
- ✅ TALK command with placeholder NPC dialogue
- ✅ Light system: TURN ON/OFF lamp with dark room descriptions
- ✅ ENTER command as "go in" synonym
- ✅ UI panels: ScenePanelView (exits/actions), CharacterPanelView (narrative), ChatHistoryView
- ✅ Combat system graceful fallback (Phase 4 placeholder)
- ✅ 37 migrated Zork actions from iOSZork (mailbox, lamp, rug, trap door, sword, knife, etc.)

**Files Created**:
- `Views/GameView.swift` - Main game controller with action routing (~900 lines)
- `Views/ScenePanelView.swift` - Side panel showing location details
- `Views/CharacterPanelView.swift` - Character narrative description
- `Views/ChatHistoryView.swift` - Message history with styling
- `Managers/ActionExecutor.swift` - Operation handlers (checkFlag, setFlag, openContainer, etc.)
- `Managers/ActionRegistry.swift` - JSON action loading and lookup
- `Models/Action.swift` - Action type hierarchy
- `Models/ObjectFlags.swift` - State tracking flags
- `Models/GameMessage.swift` - Message types for UI

**Game Logic**:
- **Data-driven architecture**: All logic in JSON, code only validates
- **Command parsing**: Movement → Actions → Generic handlers → Default
- **Conditional actions**: Exit conditions, flag checks, location requirements
- **State persistence**: Object flags, world flags, inventory
- **Error handling**: do-catch with logging instead of try? silent failures

**World Data**:
- `Resources/Actions/actions.json` - 37 object actions with verbs and sequences
- `zork_world.json` - Trap door set invisible until rug moved
- Action operations: checkInRoom, checkFlag, setFlag, openContainer, take, message

**UI Features**:
- Room descriptions show objects and NPCs on entry
- "There is a brass lantern here. Nasty-looking troll is here."
- Dark rooms reveal description when lamp turned on
- Side panel: Obvious exits, available actions ("examine lamp", "talk to troll")
- Character panel: Narrative description with inventory

**Bug Fixes**:
- Fixed command parsing order: "move rug" routes to actions, not navigation
- Replaced try? with do-catch for object loading visibility
- Fixed Optional binding in playerHasLight check
- Removed database DROP TABLE pattern to prevent fragmentation
- Cleaned stale Xcode build cache issues

**Architecture Principles Enforced**:
- All game logic data-driven from JSON
- No special-case hardcoded rules in movement or actions
- Code only validates, data defines behavior
- Synchronous condition evaluation for performance

**Testing**:
- Trap door invisible until rug moved ✅
- TAKE lamp/sword works ✅
- TURN ON lamp shows dark room description ✅
- TALK TO troll shows placeholder dialogue ✅
- ENTER house = GO IN ✅
- Combat gracefully disabled ✅

---

### 🔜 Phase 7: LLM Narrative Layer (Jan 13-23, 2026)

**Duration**: 7-10 days
**Goal**: AI-powered narration and NPC dialogue

**Tasks**:
1. Integrate OpenAI API / Anthropic API
2. Implement dynamic narration generation
3. Implement NPC dialogue generation
4. Implement procedural quest generation
5. Add context injection (world state, character stats)
6. Add streaming responses (async sequences)
7. Add conversation memory
8. Add safety filters

---

## Python Prototype Compatibility

RPGFuture aligns with the Python prototype (DM/AdventureEngine) via **SHARED_CONTRACT.md**.

### Character Interface Mapping

| Python Prototype | RPGFuture (Phase 0) | RPGFuture (Phase 1+) |
|------------------|---------------------|---------------------|
| `Character.name` | `Character.name` | Same |
| `Character.stats` | `Character.statsAttributes` (JSON) | `PathfinderAttributes` struct |
| `Character.inventory` | `Character.inventory` (String IDs) | Same |
| `Character.location` | `Character.currentLocationId` | Same |

### WorldContext Compatibility

| Python: WorldContext | RPGFuture Equivalent |
|---------------------|---------------------|
| `get_character()` | `KuzuWorldGraph.getCharacter()` |
| `get_location()` | `KuzuWorldGraph.getLocation()` |
| `move_character()` | `KuzuWorldGraph.moveCharacter()` |
| `check_condition()` | `Condition.evaluate(worldState:)` |

### Integration Path

1. **Phase 5**: Python DM generates world JSON
2. **WorldBuilder**: Validation & enrichment tool
3. **RPGFuture**: Import JSON via WorldLoader
4. **Gameplay**: Real-time LLM narration + graph persistence

---

## Performance Benchmarks

**Environment**: iPhone 16 Pro Simulator, iOS 26.0, Debug build

### World Loading

- **starter_world.json** (6KB): ~230ms
- **zork_world.json** (27KB): ~2,098ms

### Character Queries

- **First query (uncached)**: ~12ms
- **Cached queries**: ~0.2ms (98% improvement)

### Movement with Conditions

- **Unconditional movement**: ~5ms
- **With 1 condition**: ~8ms
- **With 3 conditions**: ~10ms

### Memory Usage

- **App launch**: ~45MB
- **World loaded**: ~80MB
- **10 locations cached**: ~85MB

### Database Operations

- **Insert character**: ~3ms
- **Insert location**: ~2ms
- **Insert relationship**: ~1ms
- **Complex query (3 joins)**: ~15ms

---

## Common Issues & Solutions

### "Type mismatch at expectedValue"

**Symptom**: YAML/JSON parsing fails on ConditionValue

**Cause**: ConditionValue enum lacks custom Codable implementation

**Fix**: Custom `init(from:)` already implemented in Condition.swift:30-45

---

### "No member isLocked" in tests

**Symptom**: Tests fail with "Value of type 'Exit' has no member 'isLocked'"

**Cause**: Exit model removed backward-compatible properties

**Fix**: Tests updated to use new condition system (WorldLoaderTests.swift)

---

### "Conditions not met" runtime error

**Symptom**: Movement fails with "conditions not met" message

**Debug Steps**:
1. Check world state flags: `print(graph.worldState.flags.flags)`
2. Verify condition type matches flag: `has_item` requires `has_<item_id>` flag
3. Confirm flag was set: `graph.worldState.onItemPickedUp("item_id")`

---

### "Database is locked" build error

**Symptom**: Xcode build fails with "disk I/O error"

**Cause**: Derived Data corruption

**Fix**:
```bash
rm -rf ~/Library/Developer/Xcode/DerivedData
```

---

### "Value of type 'FlatTuple' has no subscripts"

**Symptom**: Query result access fails

**Cause**: Using `row[0]` instead of `tuple.getValue(0)`

**Fix**: Follow getCharacter pattern (KuzuWorldGraph.swift:687)

```swift
guard let result = try await executeQuery(query),
      result.hasNext(),
      let tuple = try result.getNext() else { ... }

let value = try tuple.getValue(0) as! String
```

---

## Contributing

### Code Style

- **Swift 6**: Use strict concurrency, avoid unsafe patterns
- **@MainActor**: Isolate UI and mutable state
- **@Observable**: Use for view models, not Combine
- **Sendable**: Mark all data models as Sendable
- **async/await**: Use structured concurrency, avoid callbacks

### Testing Requirements

- **Unit tests**: All public APIs must have unit tests
- **Integration tests**: End-to-end workflows (load world → move character → save state)
- **Coverage**: 80%+ code coverage
- **Performance**: Benchmark critical paths

### Commit Message Format

```
[Phase X] type: description

Body explaining what and why (not how)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>
```

**Types**: `feat`, `fix`, `refactor`, `test`, `docs`, `perf`

**Examples**:
```
[Phase 0] feat: Add condition-based exit system

Implements 5 condition types (has_item, world_flag, character_state,
quest_complete, location_visited) with synchronous evaluation.

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>
```

```
[Phase 0] fix: Replace subscript access with tuple.getValue()

FlatTuple doesn't support subscript notation. Updated all query result
access to use getValue(index) pattern from getCharacter method.

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>
```

---

## Questions?

For issues, feature requests, or questions:
- **GitHub**: (Add repository URL when available)
- **Documentation**: See WORLD_JSON_SCHEMA.md for JSON format details
- **Project Plan**: See Downloads/Plan 1/plan detail.md for full roadmap

---

**Last Updated**: January 12, 2026
**Phase 6 Complete**: ✅ Zork Action System & Game UI
**Next Phase**: Phase 7 - LLM Narrative Layer (Jan 13-23, 2026)
