class_name HarmonyPair
extends Resource
## One chord: an unordered pair of musicians and the effect it fires when the
## second of them plays next to the first. Instances are .tres files in
## res://data/harmonies/. Implements design/game-brief.md Features item 3
## (story-003-harmony-table).

## Id of one musician of the pair (a HeroDef.id), e.g. "drummer".
@export var hero_a: String = ""
## Id of the other musician. Order against [member hero_a] does not matter.
@export var hero_b: String = ""
## Name shown in the popup, e.g. "DIRGE".
@export var display_name: String = ""
## Damage dealt when the chord fires; 0 for none.
@export var damage: int = 0
## True: [member damage] hits every enemy; false: only the front enemy.
@export var damage_to_all: bool = false
## Ward added to the line; 0 for none.
@export var ward: int = 0
## Healing given to every living musician; 0 for none.
@export var heal_all: int = 0
## Beats every enemy's next attack is delayed by; 0 for none.
@export var stall_beats: int = 0
