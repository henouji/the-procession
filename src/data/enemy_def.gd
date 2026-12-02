class_name EnemyDef
extends Resource
## Static definition of one enemy type. Instances are .tres files in res://data/enemies/.
## Per-fight scaling (HP and damage multipliers) is applied by the fight, not stored here.
## Implements design/game-brief.md Features item 4 (story-004-fights).

## Stable identifier, e.g. "wisp"; fights list enemies by id.
@export var id: String = ""
## Name shown to the player.
@export var display_name: String = ""
## Hit points at fight 1 strength (before the fight's HP multiplier).
@export var max_hp: int = 1
## Damage of one attack at fight 1 strength (before the fight's damage multiplier).
@export var damage: int = 1
## Beats between this enemy's attacks (the bar is 4 beats).
@export var period: int = 4
## Silhouette width in pixels.
@export var width: float = 60.0
## Silhouette height in pixels.
@export var height: float = 50.0
