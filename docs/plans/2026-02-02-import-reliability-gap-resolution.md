# Import Reliability & Gap Resolution Design

**Date**: February 2, 2026
**Status**: Approved
**Scope**: WorldBuilder import pipeline — chunking reliability + unresolved exit handling

---

## Problem

The WorldBuilder import pipeline loses locations during multi-chunk LLM extraction. The skeleton pass bundles locations, characters, quests, and factions into mixed chunks. When a chunk fails or the LLM omits entities, locations are silently dropped. Exits that reference these missing locations become unresolved and are deleted.

Additionally, user-created markdown will always have references to locations that aren't fully defined. The app needs a way to handle dangling exit references gracefully.

### Observed Failure (Frozen Sick import)

- Source markdown: 15 locations defined
- Imported: 12 locations
- Lost: Palebank Village Docks, Jolly Dwarf Inn Upper Floor, Croaker Cave
- Root cause: skeleton pass chunked 15 locations + 13 characters + 5 quests + 4 factions across 3 chunks; chunk 2 or 3 silently failed

---

## Design

### Part 1: Split Skeleton Into Focused Entity Passes

Replace the single `ExtractionPass.skeleton` with four focused passes:

```
Pass 1: .locations    → Locations only (exits, descriptions, atmosphere)
Pass 2: .characters   → Character stubs only (name, role, location, description)
Pass 3: .quests       → Quests only (objectives, rewards, giver)
Pass 4: .factions     → Factions only (members, relationships, goals)
```

**Rationale**: Each pass handles one entity type, so chunks contain uniform data. The LLM produces cleaner JSON when focused on a single schema. Failures are isolated — a failed character chunk doesn't lose locations.

**Cross-reference context**: Each pass receives a summary of entities extracted in prior passes:

| Pass | Context Injected |
|------|------------------|
| locations | None (first pass) |
| characters | Known location names |
| quests | Known location names + character names |
| factions | Known location names + character names + quest names |

This enables the LLM to match quest givers to character names, faction HQs to location names, etc. The existing `accumulatedContext()` method already builds this string.

**Total passes**: 8 (locations, characters, quests, factions, characterDepth, dialogues, rumors, actionsAndHazards). The first four replace the single skeleton pass. Per-call payload is smaller, so total tokens are similar.

### Changes to `MarkdownToJsonConverter.swift`

```swift
enum ExtractionPass: Int, CaseIterable, Sendable {
    case locations = 1
    case characters = 2
    case quests = 3
    case factions = 4
    case characterDepth = 5
    case dialogues = 6
    case rumors = 7
    case actionsAndHazards = 8
}
```

Each new pass gets:
- A `label` for UI progress display
- An `entityTypes` array for section filtering
- A focused prompt template in `buildPrompt(for:)`

The `sectionsForPass()` method in `MarkdownParser` routes:
- `# Locations` sections → `.locations` pass
- `# Characters` sections → `.characters` pass
- `# Quests` sections → `.quests` pass
- `# Factions` sections → `.factions` pass

### Per-Chunk Retry

Add retry logic inside the chunk loop (currently only pass-level retry exists):

```swift
for (i, chunkText) in chunks.enumerated() {
    var attempts = 0
    let maxAttempts = 2
    while attempts < maxAttempts {
        do {
            let partial = try await runSinglePassCall(...)
            // merge...
            break
        } catch {
            attempts += 1
            if attempts == maxAttempts {
                logger.warning("Chunk \(i+1) failed after \(maxAttempts) attempts")
            }
        }
    }
}
```

---

### Part 2: Auto-Stub Unresolved Exit Targets

During import, instead of dropping exits with unresolved targets, create stub locations.

**In `SchemaImporter.importLocations()`**:

```swift
// For each unresolved exit target:
let targetId = resolver.resolveReference(name: exit.target, entityType: .location)
    ?? resolver.generateId(from: exit.target, entityType: .location)

if !knownLocationIds.contains(targetId) {
    let stub = LocationData(id: targetId, name: exit.target)
    stub.description = "Undescribed area connected to \(imp.name)."
    stub.metadata["stub"] = "true"
    stub.exits = [ExitData(direction: reverseDirection(exit.direction), targetLocationId: sourceId)]
    stubLocations.append(stub)
    knownLocationIds.insert(targetId)
    warnings.append("Auto-created stub location '\(exit.target)' (referenced by \(imp.name))")
}
```

**Stub properties**:
- `metadata["stub"] = "true"` — flag for UI identification
- Placeholder description referencing the connected location
- Back-exit to the source location with reversed direction
- No atmosphere, no dark flag, no long description

**Direction reversal table**:

| Source Direction | Reverse |
|-----------------|---------|
| north | south |
| south | north |
| east | west |
| west | east |
| up | down |
| down | up |
| in | out |
| out | in |

---

### Part 3: Validation Panel Gap Resolution UI

After import, stub locations appear in the ValidationPanel with fix options.

**Display per stub**:

```
⚠️ Palebank Village Docks (auto-created stub)
   Connected from: Palebank Village Streets → down
   [Edit Manually]  [AI Generate]  [Delete]
```

**Actions**:

| Button | Behavior |
|--------|----------|
| Edit Manually | Opens location in InspectorPanel (existing flow) |
| AI Generate | Sends focused prompt to LLM, replaces stub fields |
| Delete | Removes stub location + the exit that referenced it |

**Batch action**: "Generate All Stubs" button runs AI Generate for every stub in sequence.

### AI Generate Prompt

```
Generate a location for an RPG world.

WORLD: {world.name}
LOCATION NAME: {stub.name}
CONNECTED TO: {connectedLocation.name} (direction: {reverseDirection})
  — "{connectedLocation.description}"

Output JSON:
{
  "description": "...",
  "long_description": "...",
  "atmosphere": ["...", "..."],
  "dark": false
}
```

The response replaces stub placeholder fields. The `metadata["stub"]` flag is removed. Existing exits are preserved.

---

## Implementation Plan

### Task 1: Split ExtractionPass enum
- Add `.locations`, `.characters`, `.quests`, `.factions` cases
- Remove `.skeleton` case
- Update `label`, `entityTypes` for each
- Update `sectionsForPass()` in MarkdownParser

### Task 2: Add focused prompt templates
- Location-only prompt in `buildPrompt()`
- Character-stub-only prompt
- Quest-only prompt with character context
- Faction-only prompt with character + location context

### Task 3: Per-chunk retry
- Add retry loop (2 attempts) inside chunk iteration
- Log attempt count on failure

### Task 4: Auto-stub in SchemaImporter
- Replace exit `return nil` with stub creation
- Add `reverseDirection()` helper
- Track `knownLocationIds` set during import
- Return stub locations in `ImportResult`

### Task 5: ValidationPanel stub UI
- Query locations with `metadata["stub"] == "true"`
- Show stub section with Edit/Generate/Delete buttons
- Wire Edit to InspectorPanel navigation
- Wire Delete to remove location + referencing exits

### Task 6: AI Generate for stubs
- Build context prompt from connected locations
- Call AIServiceManager.generate()
- Parse response and update LocationData fields
- Remove stub flag
- "Generate All Stubs" batch button

---

## Files Modified

| File | Changes |
|------|---------|
| `MarkdownToJsonConverter.swift` | Split ExtractionPass, new prompt templates, chunk retry |
| `MarkdownParser.swift` | Update `sectionsForPass()` routing |
| `SchemaImporter.swift` | Auto-stub creation, reverseDirection helper |
| `ValidationPanel.swift` | Stub location section with fix buttons |
| `ImportReviewView.swift` | Updated entity counts (8 passes) |

## Files Created

None — all changes fit in existing files.

---

## Risk Assessment

| Risk | Mitigation |
|------|-----------|
| More LLM calls (8 vs 5) | Per-call payload smaller; total tokens similar |
| Stub locations clutter world | Clear `⚠️ stub` visual marker; batch delete option |
| AI Generate produces poor results | User can always Edit Manually instead |
| Direction reversal wrong for custom directions | Fallback: no back-exit for unrecognized directions |
