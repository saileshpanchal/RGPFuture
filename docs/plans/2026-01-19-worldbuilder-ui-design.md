# WorldBuilder UI Design

**Date**: January 19, 2026
**Status**: Approved
**Author**: Sailesh Panchal + Claude

---

## Overview

WorldBuilder is a macOS companion app for RPGFuture that enables solo creators to visually design game worlds with AI-assisted content enrichment. This document defines the hybrid UI approach combining graph-centric navigation with structured editing and context-aware AI assistance.

### Design Goals

1. **Graph-centric workflow** - World map is the primary workspace
2. **Hidden complexity** - JSON contract enforced but never shown to user
3. **AI as enrichment** - Fill gaps and expand content, not primary creator
4. **Efficient iteration** - Fluid switching between narrative and mechanics
5. **Strict validation** - Only valid worlds export to RPGFuture

### Target User

Solo creator doing everything: narrative design, mechanical editing, and world building. Needs efficient workflows without context-switching overhead.

---

## Overall Layout

Three-panel layout with collapsible regions:

```
┌─────────────────────────────────────────────────────────────────────┐
│  Toolbar: [+ Location] [+ Character] [+ Object] [Validate] [Export] │
├────────────┬────────────────────────────────────┬───────────────────┤
│            │                                    │                   │
│  SIDEBAR   │       GRAPH EDITOR                 │   AI ASSISTANT    │
│  (240px)   │       (flexible)                   │   (280px)         │
│            │                                    │                   │
│  - Search  │   ┌───┐     ┌───┐                  │ Context: "Forest" │
│  - World   │   │ A │────▶│ B │                  │                   │
│    └ Locs  │   └───┘     └───┘                  │ [Expand desc]     │
│    └ Chars │      │        │                    │ [Add atmosphere]  │
│    └ Objs  │      ▼        ▼                    │ [Generate exits]  │
│    └ Quests│   ┌───┐     ┌───┐                  │ [Create NPC]      │
│            │   │ C │     │ D │                  │                   │
│            │   └───┘     └───┘                  │ ────────────────  │
│            │                                    │ Recent actions    │
├────────────┴────────────────────────────────────┴───────────────────┤
│                    INSPECTOR (collapsible, 300px height)            │
│  [Basic] [Stats] [Contents] [Conditions] [Metadata]                 │
│  ─────────────────────────────────────────────────────────────────  │
│  Name: [Forest Clearing    ]  Description: [A sun-dappled...]       │
└─────────────────────────────────────────────────────────────────────┘
```

### Panel Behaviors

| Panel | Default | Collapse | Shortcut |
|-------|---------|----------|----------|
| Sidebar | 240px | 40px (icons only) | ⌘\ |
| AI Assistant | 280px | Hidden | ⌘⌥A |
| Inspector | 300px | Hidden | Escape |
| Graph Editor | Flexible | Always visible | - |

---

## Graph Editor

The graph editor is the primary workspace displaying locations as nodes and exits as directed edges.

### Node Display

```
┌─────────────────────┐
│ 🌙  Dark Cave       │  ← Icon indicates: dark, danger, visited
│ ─────────────────── │
│ 👤 2  📦 3  🚪 2    │  ← Character count, object count, exit count
└─────────────────────┘
```

### Interactions

| Action | Result |
|--------|--------|
| Single-click node | Select, show inspector |
| Double-click node | Full-screen inspector modal |
| Drag node | Reposition (auto-saves to metadata) |
| Right-click node | Context menu: Delete, Duplicate, Connect, AI actions |
| Drag from node edge | Create new connection |
| Click edge | Select exit, show conditions in inspector |
| Double-click empty space | Create new location at position |

### Canvas Controls

| Control | Action |
|---------|--------|
| Scroll/pinch | Zoom (0.25x to 4x) |
| Two-finger drag | Pan canvas |
| ⌘0 | Reset zoom, center on starting location |
| ⌘F | Focus sidebar search |

### Visual Indicators

| Indicator | Meaning |
|-----------|---------|
| Dashed border | Validation warnings |
| Red border | Validation errors |
| Glow/highlight | Currently selected |
| Dimmed | Filtered out by search |
| ★ on node | Starting location |

### Minimap

Bottom-right corner shows full world overview. Click to navigate.

---

## Sidebar Navigation

Hierarchical access to all entities with search and quick filters.

### Structure

```
┌──────────────────────────┐
│ 🔍 Search...             │
├──────────────────────────┤
│ 📖 World: Zork Classic   │
│ ├─ 📍 Locations (23)     │
│ │  ├─ West of House ★    │
│ │  ├─ Forest Path        │
│ │  ├─ ⚠️ Troll Room      │
│ │  └─ ... (show all)     │
│ ├─ 👤 Characters (5)     │
│ │  ├─ 🎮 Player          │
│ │  ├─ Troll              │
│ │  └─ Thief              │
│ ├─ 📦 Objects (37)       │
│ │  ├─ 💡 Brass Lantern   │
│ │  ├─ 📦 Mailbox         │
│ │  └─ Leaflet            │
│ ├─ 📜 Quests (3)         │
│ └─ 🧩 Puzzles (2)        │
├──────────────────────────┤
│ ⚡ Quick Filters         │
│ [Orphaned] [Errors] [New]│
└──────────────────────────┘
```

### Visual Style

Retro, minimal aesthetic focused on text. Dark background, simple tree lines, emoji icons as indicators.

### Icon Legend

| Icon | Meaning |
|------|---------|
| ★ | Starting location |
| ⚠️ | Has validation warning |
| 🎮 | Player character |
| 💡 | Light source |
| 📦 | Container |

### Quick Filters

| Filter | Shows |
|--------|-------|
| Orphaned | Entities not connected (characters without location, unreachable areas) |
| Errors | Entities with validation errors |
| New | Created this session |

### Behaviors

- Click entity → Select, graph pans to show it, inspector opens
- Drag entity → Drop on location to move character/object there
- Right-click → Context menu: Rename, Duplicate, Delete, Show in Graph
- Search → Filters name and description, grouped by type

---

## Inspector Panel

Tabbed interface for focused editing. Appears at bottom when entity selected.

### Layout

```
┌─────────────────────────────────────────────────────────────────────────┐
│ 📍 Forest Clearing                                    [×] [↑ Expand]    │
├─────────────────────────────────────────────────────────────────────────┤
│ [Basic] [Contents] [Exits] [Conditions] [Metadata]                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  Name        [Forest Clearing                              ]            │
│                                                                         │
│  Description ┌─────────────────────────────────────────────┐            │
│              │ A sun-dappled clearing in the dense         │ [✨ Expand]│
│              │ forest. Birds sing overhead.                │            │
│              └─────────────────────────────────────────────┘            │
│                                                                         │
│  Atmosphere  [peaceful, nature        ]    □ Dark    □ Visited          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Tabs by Entity Type

| Entity | Tabs |
|--------|------|
| Location | Basic, Contents, Exits, Conditions, Metadata |
| Character | Basic, Stats, Inventory, Dialogue, Metadata |
| Object | Basic, Flags, Actions, Contains, Metadata |
| Quest | Basic, Objectives, Rewards, Prerequisites, Metadata |
| Puzzle | Basic, Solutions, Hints, Metadata |

### Inline AI Buttons

Context-aware AI actions appear next to enrichable fields:

- Description → [✨ Expand] [✨ Rewrite]
- Dialogue → [✨ Generate options]
- Hints → [✨ Add hint]

### Behaviors

| Action | Result |
|--------|--------|
| [↑ Expand] | Inspector becomes modal overlay |
| [×] | Close inspector, deselect entity |
| ⌘1-5 | Jump to tab by number |
| Drag top edge | Resize height (persists) |

### Future: Entity References

Support `@EntityName` and `#attribute` in text fields for natural writing. AI resolves references in later phase.

---

## AI Assistant Panel

Context-aware AI actions based on current selection.

### Layout

```
┌─────────────────────────────┐
│ ✨ AI Assistant       [−][×]│
├─────────────────────────────┤
│ Context: 📍 Forest Clearing │
├─────────────────────────────┤
│                             │
│  Suggested Actions          │
│  ─────────────────────────  │
│  [Expand description    ]   │
│  [Add atmosphere details]   │
│  [Generate 2-3 exits    ]   │
│  [Create NPC for here   ]   │
│  [Add discoverable object]  │
│                             │
├─────────────────────────────┤
│  Quick Prompt               │
│  ─────────────────────────  │
│  ┌───────────────────────┐  │
│  │ Make this location    │  │
│  │ feel more ominous...  │  │
│  └───────────────────────┘  │
│           [Send ⏎]          │
│                             │
├─────────────────────────────┤
│  Recent                     │
│  ─────────────────────────  │
│  ✓ Expanded "Dark Cave"     │
│  ✓ Generated troll dialogue │
│  ○ Creating quest... ███░░  │
│                             │
├─────────────────────────────┤
│  ◉ AFM  ○ Ollama  ○ Claude  │
└─────────────────────────────┘
```

### Context-Aware Actions

| Selected | Actions Shown |
|----------|---------------|
| Location | Expand desc, Add atmosphere, Generate exits, Create NPC, Add object |
| Character | Expand backstory, Generate dialogue, Suggest inventory, Set personality |
| Object | Write examine text, Add action verbs, Create puzzle use |
| Quest | Generate objectives, Write reward text, Suggest prerequisites |
| Nothing | Import from story, Generate starting area, World overview |

### Behaviors

- Click action → Execute immediately, result in inspector
- Quick prompt → Freeform request about current context
- Recent list → Last 10 AI actions, click to see result
- Progress → Streaming generation shown in real-time
- Undo → ⌘Z restores previous value

### AI Backend Priority

```
1. Try preferred backend (top of settings list)
2. If unavailable → try next
3. If all fail → show error with diagnostics
4. Remember last working backend for session
```

---

## Import & Story Analysis

AI-powered import of existing stories and worlds.

### Import Options

| Source | Description |
|--------|-------------|
| RPGFuture JSON | Direct import, validates against schema |
| Story Text (.txt, .md) | AI extracts locations, characters, objects |
| Zork/Inform Source | Parse classic text adventure format |

### Story Analysis Workflow

1. **Drop story text** → AI identifies entities
2. **Review extraction** → Approve/edit/skip each entity
3. **Confirm** → Creates world with extracted entities
4. **Refine** → User adds mechanics via graph editor

### Extraction Review

```
┌─────────────────────────────────────────────────────┐
│  AI found 12 locations, 5 characters, 18 objects    │
│                                                     │
│  📍 Locations          [✓] Accept  [Edit]  [Skip]   │
│  ├─ The Old Mill       ✓                            │
│  ├─ River Crossing     ✓                            │
│  └─ Abandoned Chapel   ✓                            │
│                                                     │
│  👤 Characters         [✓] Accept  [Edit]  [Skip]   │
│  ├─ Elena (protagonist) ✓                           │
│  └─ The Ferryman       ✓                            │
└─────────────────────────────────────────────────────┘
```

### Export

- Validates world first, blocks if errors exist
- Outputs clean JSON matching RPGFuture schema
- Option to export subset (selected locations only)
- Rejects any JSON not matching contract

---

## Validation System

Ensures world is playable and matches RPGSchemas contract.

### Validation Triggers

- Automatically on save (configurable)
- On demand: toolbar button or ⌘⇧V
- Required before export (gates export)

### Validation Panel

```
┌─────────────────────────────────────────────────────────────────────────┐
│ ⚠️ Validation: 2 errors, 5 warnings                    [Fix All] [×]   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  🔴 ERRORS (must fix before export)                                     │
│  ───────────────────────────────────────────────────────────────────    │
│  📍 Troll Room → exit "down" references missing location "cellar"       │
│                                                         [Go to] [Fix]   │
│  📍 (none) → No starting location defined                               │
│                                                         [Set start]     │
│                                                                         │
│  🟡 WARNINGS (recommended)                                              │
│  ───────────────────────────────────────────────────────────────────    │
│  📍 Dark Cave → No description                          [Go to] [✨ Gen]│
│  👤 Troll → Has no dialogue options                     [Go to] [✨ Gen]│
│  📦 Rusty Key → Not placed in any location (orphaned)   [Go to] [Delete]│
└─────────────────────────────────────────────────────────────────────────┘
```

### Validation Rules

| Category | Checks |
|----------|--------|
| Structure | Starting location exists, exit targets exist, no circular-only paths |
| Completeness | Descriptions not empty, characters have locations, objects placed |
| Schema | Required fields present, types match contract, IDs unique |
| Playability | Starting area reachable, key items accessible |
| Conditions | Condition keys reference valid entities |

### Quick Fixes

| Button | Action |
|--------|--------|
| [Fix] | Open inspector at problem field |
| [✨ Gen] | AI generates missing content |
| [Delete] | Remove orphaned entity |
| [Set start] | Mark location as starting point |
| [Fix All] | AI resolves all warnings (with confirmation) |

---

## Keyboard Shortcuts

### Global

| Shortcut | Action |
|----------|--------|
| ⌘N | New world |
| ⌘O | Open world |
| ⌘S | Save |
| ⌘⇧E | Export to RPGFuture |
| ⌘⇧I | Import |
| ⌘⇧V | Validate |
| ⌘, | Settings |
| ⌘K | Command palette |

### Navigation

| Shortcut | Action |
|----------|--------|
| ⌘F | Focus sidebar search |
| ⌘0 | Reset graph zoom |
| ⌘1-5 | Switch inspector tab |
| ⌘[ / ⌘] | Selection history back/forward |
| Escape | Deselect, close inspector |

### Creation

| Shortcut | Action |
|----------|--------|
| ⌘⇧L | New location |
| ⌘⇧C | New character |
| ⌘⇧O | New object |
| ⌘⇧Q | New quest |
| ⌘D | Duplicate selected |
| ⌫ | Delete selected |

### AI Assistant

| Shortcut | Action |
|----------|--------|
| ⌘⌥A | Toggle AI panel |
| ⌘⌥G | Generate (top suggested action) |
| ⌘⌥E | Expand description |
| ⌘Return | Send quick prompt |

### Graph Editor

| Shortcut | Action |
|----------|--------|
| Space+drag | Pan canvas |
| ⌘+ / ⌘- | Zoom in/out |
| ⌘A | Select all visible |
| ⌘⇧A | Auto-layout selected |

### Command Palette (⌘K)

Quick access to all commands by typing:

```
┌─────────────────────────────────────────┐
│ > validate                              │
├─────────────────────────────────────────┤
│   Validate World           ⌘⇧V         │
│   Export to RPGFuture      ⌘⇧E         │
│   Generate missing descriptions        │
│   Find orphaned entities               │
└─────────────────────────────────────────┘
```

---

## Settings

### Categories

| Category | Options |
|----------|---------|
| General | Auto-save (on/off, interval), Recent files limit, Default template |
| AI Backends | Priority order, API keys, endpoints, model selection |
| Editor | Grid snapping, Minimap visible, Node spacing, Theme |
| Validation | Validate on save, Show warnings, Strict mode |
| Shortcuts | Customizable bindings, Reset to defaults |

### AI Backend Configuration

```
┌─────────────────────────────────────────────────┐
│  Priority Order (drag to reorder):              │
│  ┌───────────────────────────────────────────┐  │
│  │  1. ◉ Apple Foundation Models  [Test] ✓   │  │
│  │  2. ○ Ollama (local)           [Test] ✓   │  │
│  │  3. ○ Anthropic Claude         [Test] ✓   │  │
│  └───────────────────────────────────────────┘  │
│                                                 │
│  Ollama: [http://localhost:11434]               │
│  Model:  [llama3.2:latest              ▾]       │
│                                                 │
│  Anthropic API Key: [sk-ant-•••••••••]          │
│  Model: [claude-sonnet-4-20250514  ▾]           │
└─────────────────────────────────────────────────┘
```

### Storage

- Settings: UserDefaults
- API keys: Keychain (secure)
- Per-world preferences: Document metadata

---

## Onboarding

First-launch experience with guided mappings for users from different tools.

### Welcome Screen

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    Welcome to WorldBuilder                              │
│            Create worlds for RPGFuture text adventures                  │
├─────────────────────────────────────────────────────────────────────────┤
│   I'm coming from...                                                    │
│                                                                         │
│   ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐        │
│   │  🎲 Roll20 /    │  │  📝 Twine /     │  │  ⌨️ Inform /    │        │
│   │  Foundry VTT    │  │  Ink / Yarn     │  │  TADS / Zork    │        │
│   └─────────────────┘  └─────────────────┘  └─────────────────┘        │
│                                                                         │
│   ┌─────────────────┐  ┌─────────────────┐                             │
│   │  📖 Writing     │  │  🆕 Start       │                             │
│   │  fiction/prose  │  │  fresh          │                             │
│   └─────────────────┘  └─────────────────┘                             │
└─────────────────────────────────────────────────────────────────────────┘
```

### Concept Mappings

| Background | WorldBuilder Mapping |
|------------|----------------------|
| Roll20/Foundry | Maps → Locations, Tokens → Characters, Handouts → Objects, Macros → Actions |
| Twine/Ink | Passages → Locations, Links → Exits, Variables → World flags, Choices → Conditions |
| Inform/TADS | Rooms → Locations, Things → Objects, Actors → Characters |
| Fiction writer | Scenes → Locations, Cast → Characters, Props → Objects, Plot → Quests |

### Contextual Tooltips

```
┌──────────────────────────────────────────┐
│ 💡 Exits with Conditions                 │
│ ──────────────────────────────────────── │
│ Like Twine's (if:) or Inform's "when"    │
│                                          │
│ Player can only go this direction if     │
│ the condition is met.                    │
│                                          │
│              [Got it]  [Show me example] │
└──────────────────────────────────────────┘
```

### Sample Worlds

| File | Purpose |
|------|---------|
| tutorial_world.json | 5 locations, walks through all features |
| zork_mini.json | Classic Zork opening (familiar reference) |
| blank_template.json | Empty with good defaults |

---

## Architecture

### View Hierarchy

```
WorldBuilderApp
├── DocumentGroup (WorldDocument)
│   └── MainView
│       ├── Sidebar
│       │   ├── SearchField
│       │   ├── EntityTreeView
│       │   └── QuickFiltersView
│       │
│       ├── GraphEditorView
│       │   ├── GraphCanvasView
│       │   │   ├── GraphNodeView
│       │   │   └── EdgeView
│       │   └── MinimapView
│       │
│       ├── AIAssistantPanel
│       │   ├── ContextHeader
│       │   ├── SuggestedActionsView
│       │   ├── QuickPromptField
│       │   └── RecentActionsView
│       │
│       ├── InspectorPanel
│       │   ├── InspectorTabBar
│       │   └── [EntityInspectorView]
│       │
│       └── ValidationPanel
│
├── Settings
└── ImportSheet / ExportSheet
```

### Data Flow

```
┌─────────────┐      ┌──────────────┐      ┌─────────────────┐
│ WorldData   │◄────▶│  Inspector   │◄────▶│  AI Service     │
│ (@Observable)│      │  Views       │      │  Manager        │
└──────┬──────┘      └──────────────┘      └────────┬────────┘
       │                                            │
       │  Binding                                   │ async
       ▼                                            ▼
┌─────────────┐      ┌──────────────┐      ┌─────────────────┐
│ Graph       │      │  Sidebar     │      │ AFM / Ollama /  │
│ Editor      │      │  Tree        │      │ Anthropic       │
└─────────────┘      └──────────────┘      └─────────────────┘
       │                    │
       └────────┬───────────┘
                ▼
         ┌─────────────┐
         │ Selection   │
         │ State       │
         └─────────────┘
```

### Key State Objects

| Object | Purpose |
|--------|---------|
| WorldDocument | FileDocument, owns WorldData, save/load |
| WorldData | @Observable, all entities, validation |
| AppState | Global settings, AI config, UI prefs |
| SelectionState | Current selection, nav history |
| AIServiceManager | Backend switching, fallback |

### File Structure

```
WorldBuilder/
├── WorldBuilderApp.swift
├── WorldDocument.swift
├── AppState.swift
├── SelectionState.swift
│
├── Views/
│   ├── MainView.swift
│   ├── Sidebar/
│   │   ├── SidebarView.swift
│   │   ├── EntityTreeView.swift
│   │   └── QuickFiltersView.swift
│   ├── GraphEditor/
│   │   ├── GraphEditorView.swift
│   │   ├── GraphNodeView.swift
│   │   ├── EdgeView.swift
│   │   └── MinimapView.swift
│   ├── Inspector/
│   │   ├── InspectorPanel.swift
│   │   ├── LocationInspectorView.swift
│   │   ├── CharacterInspectorView.swift
│   │   ├── ObjectInspectorView.swift
│   │   ├── QuestInspectorView.swift
│   │   └── PuzzleInspectorView.swift
│   ├── AIAssistant/
│   │   ├── AIAssistantPanel.swift
│   │   ├── SuggestedActionsView.swift
│   │   └── QuickPromptView.swift
│   ├── Validation/
│   │   └── ValidationPanel.swift
│   └── Onboarding/
│       ├── WelcomeView.swift
│       └── GuidedMappingView.swift
│
├── Services/
│   ├── AIServiceManager.swift
│   ├── AIServiceProtocol.swift
│   ├── AFMService.swift
│   ├── OllamaService.swift
│   ├── AnthropicService.swift
│   ├── StoryAnalyzer.swift
│   ├── WorldValidator.swift
│   ├── WorldImporter.swift
│   └── WorldExporter.swift
│
└── Resources/
    └── SampleWorlds/
        ├── tutorial_world.json
        └── zork_mini.json
```

---

## Future Considerations

### Entity References (Phase 2+)

Support `@EntityName` and `#attribute` syntax in text fields:
- User writes naturally: "The @Troll guards the #dark passage"
- AI resolves references to proper entity IDs
- Enables fluid narrative writing with structured output

### Collaborative Editing (Phase 3+)

- CloudKit sync for multi-device
- Real-time collaboration (later)

---

## Implementation Notes

### Existing Code to Update

| File | Changes |
|------|---------|
| GraphEditorView.swift | Add node indicators, context menu, visual states |
| AIAssistantView.swift | Refactor to panel, add context-awareness |
| LocationInspectorView.swift | Add tabs, inline AI buttons |
| AppState.swift | Add SelectionState, Ollama config |

### New Files Required

| File | Purpose |
|------|---------|
| MainView.swift | Three-panel layout orchestration |
| SelectionState.swift | Shared selection, history |
| AIServiceManager.swift | Multi-backend orchestration |
| OllamaService.swift | Local LLM support |
| WorldValidator.swift | Schema + playability checks |
| StoryAnalyzer.swift | Prose → entity extraction |
| ValidationPanel.swift | Error/warning display |
| WelcomeView.swift | Onboarding flow |

---

## Appendix: Visual Style Guide

### Color Palette

- Background: Dark (#1E1E1E)
- Panel backgrounds: Slightly lighter (#252525)
- Text: Light gray (#E0E0E0)
- Accent: Subtle teal for AI elements
- Errors: Red (#FF6B6B)
- Warnings: Amber (#FFB86C)
- Success: Green (#50FA7B)

### Typography

- Primary: System monospace for retro feel
- Headers: System default, semibold
- Tree/list items: Regular weight, emoji icons

### Iconography

- Minimal emoji-based indicators
- SF Symbols for actions
- No heavy iconography - text-focused
