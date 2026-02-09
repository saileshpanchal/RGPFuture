---
type: world-skeleton
world: Village of Hommlet
version: 1.0
author: RPGFuture WorldBuilder
difficulty: beginner
tags: [pathfinder, classic, village, adventure]
starting_location: Inn of the Welcome Wench
import_order: 1 (skeleton → rules → equipment → spells → characters → quests → puzzles → arc → bridge → ink)
---

# World Skeleton: Village of Hommlet

A quiet farming village on the frontier, Hommlet has recently been troubled by
rumors of evil stirring in the nearby ruins. The village is small but prosperous,
with a mix of longtime residents and newer settlers drawn by cheap land.

## Locations

### Inn of the Welcome Wench
- description: A well-kept two-story inn, the social hub of Hommlet. Warm light
  spills from its windows and the smell of roasting meat drifts from the kitchen.
- long_description: The Welcome Wench is the finest building in Hommlet. Oak beams
  support a second floor of guest rooms. The common room is spacious with a large
  fireplace. Ostler Gundigoot runs the establishment with practiced efficiency.
- type: building
- atmosphere: warm, welcoming, busy, safe
- dark: no
- exits:
  - outside → Village Square

### Village Square
- description: An open area at the heart of Hommlet, where the main roads meet.
  A notice board stands near a stone well.
- type: outdoor
- atmosphere: open, rural, peaceful
- dark: no
- exits:
  - inn → Inn of the Welcome Wench
  - north → Church of St. Cuthbert
  - east → Trading Post
  - south → Village Green
  - west → Farmlands

### Church of St. Cuthbert
- description: A solid stone church with a bell tower, serving as both house of
  worship and community meeting hall. The church is well-maintained and fortified.
- type: building
- atmosphere: reverent, protected, solemn
- dark: no
- exits:
  - south → Village Square

### Trading Post
- description: A sturdy wooden building where merchants sell goods. Shelves line
  the walls with supplies for village life and adventuring needs.
- type: building
- atmosphere: commercial, cluttered, practical
- dark: no
- exits:
  - west → Village Square
  - back → Storeroom

### Storeroom
- description: A windowless room behind the trading post, stacked with crates and
  barrels of unsold merchandise.
- type: indoor
- atmosphere: dusty, cramped, dim
- dark: yes
- exits:
  - front → Trading Post

### Village Green
- description: A grassy common where villagers gather for festivals and markets.
  Children play while farmers rest in the shade of old elm trees.
- type: outdoor
- atmosphere: peaceful, pastoral, open
- dark: no
- exits:
  - north → Village Square
  - east → Druid's Grove
  - south → South Road

### Druid's Grove
- description: A sacred grove of ancient oaks east of the village, tended by the
  local druid. Mistletoe hangs from branches and a small spring bubbles nearby.
- type: outdoor
- atmosphere: mystical, natural, serene, ancient
- dark: no
- exits:
  - west → Village Green

### Farmlands
- description: Rolling fields of wheat and barley stretch west of the village.
  Farmhouses dot the landscape, and scarecrows stand sentinel over the crops.
- type: outdoor
- atmosphere: open, rural, exposed, quiet
- dark: no
- exits:
  - east → Village Square

### South Road
- description: A packed-earth road leading south from the village toward the old
  moathouse ruins. Few travelers use this road nowadays.
- type: outdoor
- atmosphere: exposed, quiet, uneasy
- dark: no
- exits:
  - north → Village Green

### Tower of Burne and Rufus
- description: A stone tower under construction on the village outskirts, home to
  the wizard Burne and the warrior Rufus. Guards patrol the grounds.
- type: building
- atmosphere: imposing, guarded, arcane, orderly
- dark: no
- exits:
  - outside → Village Square

## Currency System
- primary: gold pieces (gp)
- secondary: silver pieces (sp), copper pieces (cp)
- exchange: 1 gp = 10 sp = 100 cp
- economy: rural village, modest prices
- average_meal: 3 sp
- average_room: 5 sp per night
- average_ale: 1 sp

## World Flags (Initial State)
- moathouse_explored: false
- temple_discovered: false
- traders_investigated: false
- village_trust: neutral
