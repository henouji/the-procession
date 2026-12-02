class_name HeroDef
extends Resource
## Static definition of one musician: identity, health and the solo action it
## performs on its beat. Instances are .tres files in res://data/heroes/.
## Implements design/game-brief.md Features item 2 (story-002-the-line).

## What a musician does when its column plays.
## GUARD adds [member power] ward; STRIKE hits the front enemy for [member power];
## MEND heals the most wounded living musician by [member power];
## DRAIN hits every enemy for [member power];
## PLUCK hits the weakest enemy (lowest HP) for [member power];
## ECHO makes the next column perform its solos twice (never across a rest or a bar);
## HYMN heals the front ground musician by [member power].
## Append new actions at the end: .tres files store the number.
enum Action { GUARD, STRIKE, MEND, DRAIN, PLUCK, ECHO, HYMN }

## Stable identifier, e.g. "drummer".
@export var id: String = ""
## Name shown to the player.
@export var display_name: String = ""
## Solo action performed on this musician's beat.
@export var action: Action = Action.GUARD
## Strength of the action (ward, damage or healing amount).
@export var power: int = 0
## Hit points at full health.
@export var max_hp: int = 1
## Pitch of this musician's note in Hz.
@export var freq: float = 440.0
## Note glyph shapes (art bible section 4: shape is the primary cue, hue second).
## CRESCENT and STAR are the art bible's 6th and 7th glyphs.
enum GlyphShape { CIRCLE, TRIANGLE, DIAMOND, CROSS, HEART, CRESCENT, STAR }

## Shape of this musician's note, in the line and in chord popups.
@export var shape: GlyphShape = GlyphShape.CIRCLE
## Note hue: the musician's halo, popup glyph and chord band end colour.
@export var color: Color = Color.WHITE
