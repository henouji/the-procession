# The Procession

A side-scrolling dark-fantasy roguelike auto-battler and musical party builder.
Arrange a marching band of doomed musician-heroes: who stands next to whom
decides the music and the fight.

**Status:** in development. A three-fight run is playable. The baton tap and the
Web and Windows builds are not done yet.

## How it plays

- **Fight:** the line plays itself on a 4-beat bar at 120 BPM, one column per
  beat. Neighbouring musicians who share a chord fire it, with a light band and
  a popup naming the pair.
- **Reward:** after winning the first and second fights, pick 1 of 2 heroes.
- **Reorder:** drag or click musicians to rearrange the four columns. Each column
  can hold one extra hero stacked on top.
- **Win** by clearing all three fights. **Lose** if the whole band falls. A fallen
  musician leaves a silent rest in the song.

### Musicians

| Musician | What it does |
|---|---|
| Drummer | Adds ward to the line |
| Horn | Strikes the front enemy |
| Bell | Mends the most wounded musician |
| Viol | Drains every enemy |
| Lute | Plucks the weakest enemy |
| Flute | Makes the next column solo twice |
| Cantor | Heals the front ground musician |

### Chords

| Chord | Neighbours | Effect |
|---|---|---|
| Thunder | Drummer + Horn | Heavy damage to the front enemy |
| Dirge | Drummer + Viol | Damage to every enemy |
| Requiem Ward | Bell + Drummer | Ward, plus a heal for every living musician |
| Anthem | Cantor + Horn | Damage to the front enemy, plus ward |
| Lullaby | Cantor + Lute | Delays every enemy's next attack |

## Run it

Requires Godot 4.7.2. From the project root:

```
godot --path . --windowed --resolution 1280x720 res://src/ui/run_demo.tscn
```

The project has no main scene set yet, so the scene path is required. In VS Code,
use the **The Procession (run)** launch configuration.

## Roadmap

| Story | Status |
|---|---|
| Beat clock, the line, chords | Done |
| Fights, reorder, hero reward | Done |
| Baton tap | Next |
| Web and Windows export | Planned |
| Crescendo and Chord Book | Planned |
| Flutist chord | Planned |

Details are in [the epic](production/epics/the-procession/EPIC.md).

## Layout

| Folder | Contents |
|---|---|
| `src/` | Game code (GDScript) |
| `data/` | Heroes, enemies, chords and tuning values ([notes](data/config-notes.md)) |
| `design/` | [Game brief](design/game-brief.md) and art bible |
| `production/` | Stories and QA evidence |
| `prototypes/` | The throwaway concept prototype |

## Credits

Built with the
[Claude Code Game Studios](https://github.com/Donchitos/Claude-Code-Game-Studios)
template by Donchitos. The template's MIT license is in [LICENSE](LICENSE).
