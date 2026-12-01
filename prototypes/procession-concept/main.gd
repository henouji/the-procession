# PROTOTYPE - NOT FOR PRODUCTION
# Question: Is arranging musician-heroes so neighbours harmonize fun, and can players read which chord fired and why?
# Date: 2026-12-02
# v4: 4 columns = 4 beats; a column holds a ground musician and an optional stacked one.
#     A column plays as one voice: both play on its beat, and either can chord with the next column.
extends Node2D

# ============================ TUNING ============================
const BEAT_SEC := 0.5            # 120 BPM; one column plays per beat
const BAR_BEATS := 4             # fixed bar; fallen columns leave silent rests at its end
const COUNT_IN_BEATS := 2        # silent beats before a fight starts
const SHIELD_CAP := 20
const MIX_RATE := 22050
const MASTER_DB := -5.0          # two voices plus chords on one beat can clip; pull the mix down
const CHORD_HOLD := 0.5          # chord light band holds at full strength this long (one beat), then fades
const CHORD_FADE := 0.6

# Solo actions (every time the musician plays)
const GUARD_SHIELD := 4          # Drummer: +shield for the whole band
const HORN_DMG := 6              # Hornist: hit the front enemy
const BELL_HEAL := 4             # Bell-ringer: heal the most wounded musician
const VIOL_DMG_ALL := 2          # Violist: hit every enemy
const LUTE_DMG := 5              # Lutenist: hit the weakest enemy
# Flutist: Echo - the next column performs its solos twice

# Musician data. Columns are drawn left (back) to right (front, faces enemies)
# and play left to right, one column per beat. Notes: A minor pentatonic.
const MUSICIANS := {
	"drum": {"name": "Drummer", "glyph": "D", "act": "Guard", "color": Color(0.95, 0.33, 0.25), "freq": 110.0, "hp": 30},
	"horn": {"name": "Hornist", "glyph": "H", "act": "Strike", "color": Color(0.98, 0.78, 0.2), "freq": 329.63, "hp": 18},
	"bell": {"name": "Bell-ringer", "glyph": "B", "act": "Mend", "color": Color(0.3, 0.85, 0.95), "freq": 880.0, "hp": 16},
	"viol": {"name": "Violist", "glyph": "V", "act": "Lament", "color": Color(0.72, 0.45, 0.98), "freq": 261.63, "hp": 18},
	"lute": {"name": "Lutenist", "glyph": "L", "act": "Pluck", "color": Color(0.45, 0.88, 0.35), "freq": 293.66, "hp": 16},
	"flute": {"name": "Flutist", "glyph": "F", "act": "Echo", "color": Color(0.4, 0.55, 1.0), "freq": 783.99, "hp": 14},
	"cantor": {"name": "Cantor", "glyph": "C", "act": "Hymn", "color": Color(0.95, 0.45, 0.72), "freq": 196.0, "hp": 16},
}

# Harmony table: unordered pair key (ids sorted, joined by "+").
# Fires for a stacked pair in one column, and for any pair across two neighbouring columns.
# Never shown to the player as a rule: they learn it from sound, light and the popup naming the pair.
const CHORDS := {
	"drum+horn": {"name": "THUNDER", "dmg_front": 14},
	"bell+drum": {"name": "REQUIEM WARD", "shield": 7, "heal_all": 1},
	"drum+viol": {"name": "DIRGE", "dmg_all": 5},
	"lute+viol": {"name": "KEEN", "dmg_weakest": 12},
	"bell+flute": {"name": "VIGIL", "heal_all": 4},
	"cantor+horn": {"name": "ANTHEM", "dmg_front": 6, "shield": 4},
	"cantor+lute": {"name": "LULLABY", "stall": 1},
}
const CANTOR_HEAL := 2           # Cantor: Hymn heals the front ground musician

const ENEMY_TYPES := {
	"wisp": {"name": "Wisp", "hp": 30, "dmg": 2, "period": 4, "w": 56.0, "h": 46.0},
	"brute": {"name": "Brute", "hp": 160, "dmg": 16, "period": 4, "w": 150.0, "h": 110.0},
}
const FIGHTS := [
	["wisp", "wisp", "wisp"],
	["brute"],
	["brute", "wisp", "wisp"],
]
# enemies grow with the band: fight 1 faces 4 musicians, fight 2 five, fight 3 six
const FIGHT_HP_MULT := [1.0, 1.35, 1.6]
const FIGHT_DMG_MULT := [1.0, 1.15, 1.25]
const FIGHT_NAMES := ["A swarm of Wisps", "The Brute", "The Brute and its Wisps"]
# back -> front. "" = no one stacked. Only one chord at the start (Viol -> Drum: DIRGE).
const START_BOTTOM := ["bell", "horn", "viol", "drum"]
const START_TOP := ["", "", "", ""]
# Chord heroes: the reward for winning a fight. Two are offered, the player keeps one.
const HERO_POOL := ["lute", "flute", "cantor"]
const OFFER_SIZE := 2

# Layout
const FRONT_X := 600.0
const SLOT_SPACING := 130.0
const GROUND_Y := 520.0
const TOP_RISE := 200.0          # the stacked row stands this much higher on screen
const FIG_W := 54.0
const FIG_H := 130.0
const ENEMY_X0 := 800.0

# ============================ STATE ============================
var state := "reorder"           # reorder | fight | fight_end | victory | lost
var fight_index := 0
var line: Array = []             # ground musicians, one per column, back -> front
var tops: Array = []             # stacked musician per column, or null
var fallen: Array = []           # names of the dead
var enemies: Array = []
var shield := 0
var step := 0
var beat_timer := 0.0
var end_timer := 0.0
var selected := Vector2i(-1, -1) # (column, row) where row 0 = ground, 1 = stacked
var swaps_total := 0
var chord_counts := {}
var effects: Array = []          # floating texts
var bands: Array = []            # chord light bands
var shake := 0.0
var echo_next := false           # set by the Flutist: the next column acts twice
var offer: Array = []            # chord heroes offered after a win
var recruited: Array = []        # chord heroes already in the band this run
var quiet := false               # silences the console log during --simall

var sounds := {}
var players: Array = []
var font: Font

# Debug / self-check flags (command line after `--`)
var sim_mode := false
var autoplay := false
var shot_path := ""
var shot_time := 0.0
var run_time := 0.0


func _ready() -> void:
	font = ThemeDB.fallback_font
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a == "--sim" or a == "--simall":
			sim_mode = true
		elif a == "--autoplay":
			autoplay = true
		elif a.begins_with("--shot="):
			shot_path = a.substr(7)
		elif a.begins_with("--shot-time="):
			shot_time = float(a.substr(12))
	if sim_mode:
		if "--simall" in args:
			run_sim_all()
		else:
			run_sim(args)
		get_tree().quit()
		return
	AudioServer.set_bus_volume_db(0, MASTER_DB)
	build_sounds()
	for i in 16:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	restart()


func restart() -> void:
	state = "reorder"
	fight_index = 0
	set_band(START_BOTTOM, START_TOP)
	offer.clear()
	recruited.clear()
	enemies.clear()
	effects.clear()
	bands.clear()
	selected = Vector2i(-1, -1)
	swaps_total = 0
	chord_counts.clear()
	print("--- NEW RUN ---")


func set_band(bottom: Array, top: Array) -> void:
	line.clear()
	tops.clear()
	fallen.clear()
	for i in bottom.size():
		line.append(new_musician(bottom[i]))
		tops.append(new_musician(top[i]) if top[i] != "" else null)


func new_musician(id: String) -> Dictionary:
	var d: Dictionary = MUSICIANS[id]
	return {"id": id, "hp": d.hp, "max": d.hp, "flash": 0.0, "hurt": 0.0}


func members(col: int) -> Array:
	# the musicians who play on this column's beat: ground first, then stacked
	var out := [line[col]]
	if tops[col] != null:
		out.append(tops[col])
	return out


func all_musicians() -> Array:
	var out := []
	for i in line.size():
		out.append_array(members(i))
	return out


func start_fight() -> void:
	enemies.clear()
	var i := 0
	for t in FIGHTS[fight_index]:
		var d: Dictionary = ENEMY_TYPES[t]
		var hp := int(round(d.hp * FIGHT_HP_MULT[fight_index]))
		var dmg := int(round(d.dmg * FIGHT_DMG_MULT[fight_index]))
		# stagger attacks so a swarm does not hit all at once
		enemies.append({"type": t, "hp": hp, "max": hp, "dmg": dmg, "cd": d.period + (i % d.period), "lunge": 0.0, "hurt": 0.0})
		i += 1
	shield = 0
	step = 0
	echo_next = false
	beat_timer = BEAT_SEC * COUNT_IN_BEATS
	state = "fight"
	chord_counts.clear()
	say("Fight %d (%s) columns back->front: %s" % [fight_index + 1, FIGHT_NAMES[fight_index], ids_of_line()])


func ids_of_line() -> String:
	# "bell/lute, horn, viol/flute, drum" - ground/stacked
	var a := []
	for i in line.size():
		var s: String = line[i].id
		if tops[i] != null:
			s += "/" + tops[i].id
		a.append(s)
	return ", ".join(a)


# ============================ BEAT LOGIC ============================
func tick() -> void:
	if line.is_empty():
		return
	var slot := step
	step = (step + 1) % BAR_BEATS
	# the bar is always BAR_BEATS long: a fallen column's beat is a silent rest
	if slot == 0 or slot >= line.size():
		echo_next = false   # Echo never carries across a rest or into the next bar
	if slot < line.size():
		var mem := members(slot)
		var reps := 2 if echo_next else 1
		echo_next = false
		if reps == 2 and not sim_mode:
			effects.append({"text": "x2", "pos": column_top(slot) + Vector2(30, -FIG_H - 34), "col": MUSICIANS.flute.color, "t": 0.0, "life": 0.8, "size": 20})
		for m in mem:
			m.flash = 1.0
			play_sound(m.id)
			for r in reps:
				do_solo(m)
		for m in mem:
			if m.id == "flute":
				echo_next = true
		# a stacked pair harmonizes with itself
		if mem.size() == 2:
			try_chord(mem[0], mem[1])
		# the column, as one voice, harmonizes with the column before it
		if slot > 0:
			for a in members(slot - 1):
				for b in mem:
					try_chord(a, b)
	# enemies act on the same beat, after the band
	for e in enemies:
		if e.hp <= 0:
			continue
		e.cd -= 1
		if e.cd <= 0:
			e.cd = ENEMY_TYPES[e.type].period
			enemy_attack(e)
	cleanup()


func pair_key(a: String, b: String) -> String:
	return "%s+%s" % [a, b] if a < b else "%s+%s" % [b, a]


func try_chord(a: Dictionary, b: Dictionary) -> void:
	if a.hp <= 0 or b.hp <= 0:
		return
	var key := pair_key(a.id, b.id)
	if CHORDS.has(key):
		fire_chord(key, a, b)


func do_solo(m: Dictionary) -> void:
	match m.id:
		"drum":
			add_shield(GUARD_SHIELD)
		"horn":
			hit_front(HORN_DMG, Color.WHITE)
		"bell":
			var target = most_wounded()
			if target != null:
				heal(target, BELL_HEAL)
		"viol":
			for e in enemies:
				hit_enemy(e, VIOL_DMG_ALL, Color.WHITE)
		"lute":
			var w = weakest_enemy()
			if w != null:
				hit_enemy(w, LUTE_DMG, Color.WHITE)
		"flute":
			pass   # Echo is handled in tick()
		"cantor":
			heal(line[line.size() - 1], CANTOR_HEAL)


func fire_chord(key: String, a: Dictionary, b: Dictionary) -> void:
	var c: Dictionary = CHORDS[key]
	var col: Color = MUSICIANS[a.id].color.lerp(MUSICIANS[b.id].color, 0.5)
	chord_counts[c.name] = chord_counts.get(c.name, 0) + 1
	play_chord(key)
	# both musicians flash and bob together, so the pair reads as one
	a.flash = 1.0
	b.flash = 1.0
	if not sim_mode:
		bands.append({"a": a, "b": b, "col": col, "t": 0.0})
		# popup names the pair that made it: "D + V  DIRGE", glyphs in their own colours.
		# Several chords on one beat stack upward instead of overlapping.
		var pa: Vector2 = pos_of(a)
		var pb: Vector2 = pos_of(b)
		var stacked := 0
		for fx in effects:
			if fx.has("parts") and fx.t < 0.05:
				stacked += 1
		var mid := Vector2((pa.x + pb.x) * 0.5, min(pa.y, pb.y) - FIG_H - 56 - 34 * stacked)
		var parts := [
			[MUSICIANS[a.id].glyph, MUSICIANS[a.id].color],
			[" + ", Color(0.75, 0.75, 0.78)],
			[MUSICIANS[b.id].glyph, MUSICIANS[b.id].color],
			["   " + c.name, col],
		]
		effects.append({"text": c.name, "parts": parts, "pos": mid, "col": col, "t": 0.0, "life": 1.6, "size": 28, "rise": 14.0})
	if c.has("dmg_front"):
		hit_front(c.dmg_front, col)
		shake = 0.25
	if c.has("dmg_all"):
		for e in enemies:
			hit_enemy(e, c.dmg_all, col)
	if c.has("dmg_weakest"):
		var w = weakest_enemy()
		if w != null:
			hit_enemy(w, c.dmg_weakest, col)
	if c.has("shield"):
		add_shield(c.shield)
	if c.has("heal_all"):
		for mm in all_musicians():
			heal(mm, c.heal_all)
	if c.has("stall"):
		# every enemy's next attack comes later
		for e in enemies:
			if e.hp > 0:
				e.cd += c.stall
				if not sim_mode:
					effects.append({"text": "stalled", "pos": enemy_pos(enemies.find(e)) + Vector2(0, -ENEMY_TYPES[e.type].h - 44), "col": col, "t": 0.0, "life": 0.9, "size": 16})


func add_shield(n: int) -> void:
	shield = min(SHIELD_CAP, shield + n)


func heal(m: Dictionary, n: int) -> void:
	if m.hp <= 0:
		return
	var before: int = m.hp
	m.hp = min(m.max, m.hp + n)
	if m.hp > before and not sim_mode:
		effects.append({"text": "+%d" % (m.hp - before), "pos": pos_of(m) + Vector2(-22, -FIG_H - 10), "col": Color(0.6, 1.0, 0.7), "t": 0.0, "life": 0.8, "size": 18})


func most_wounded():
	var best = null
	var best_ratio := 1.0
	for m in all_musicians():
		var r: float = float(m.hp) / float(m.max)
		if r < best_ratio:
			best_ratio = r
			best = m
	return best


func front_enemy():
	for e in enemies:
		if e.hp > 0:
			return e
	return null


func weakest_enemy():
	var best = null
	for e in enemies:
		if e.hp > 0 and (best == null or e.hp < best.hp):
			best = e
	return best


func hit_front(n: int, col: Color) -> void:
	var e = front_enemy()
	if e != null:
		hit_enemy(e, n, col)


func hit_enemy(e: Dictionary, n: int, col: Color) -> void:
	if e.hp <= 0:
		return
	e.hp -= n
	e.hurt = 1.0
	if not sim_mode:
		effects.append({"text": "-%d" % n, "pos": enemy_pos(enemies.find(e)) + Vector2(randf_range(-14, 14), -ENEMY_TYPES[e.type].h - 20), "col": col, "t": 0.0, "life": 0.8, "size": 20})


func enemy_attack(e: Dictionary) -> void:
	if line.is_empty():
		return
	# the ground musician of the front column takes the hit; a stacked one is sheltered
	var target: Dictionary = line[line.size() - 1]
	var dmg: int = e.dmg
	var absorbed: int = min(shield, dmg)
	shield -= absorbed
	dmg -= absorbed
	e.lunge = 1.0
	if sim_mode:
		target.hp -= dmg
		return
	play_sound("hit")
	if dmg > 0:
		target.hp -= dmg
		target.hurt = 1.0
		effects.append({"text": "-%d" % dmg, "pos": slot_pos(line.size() - 1) + Vector2(0, -FIG_H - 10), "col": Color(1, 0.4, 0.4), "t": 0.0, "life": 0.8, "size": 20})
	elif absorbed > 0:
		effects.append({"text": "warded", "pos": slot_pos(line.size() - 1) + Vector2(70, -FIG_H + 30), "col": Color(0.7, 0.8, 1.0), "t": 0.0, "life": 0.6, "size": 16})


func cleanup() -> void:
	# stacked musicians who fall simply vanish from their column
	for i in tops.size():
		if tops[i] != null and tops[i].hp <= 0:
			fall(tops[i])
			tops[i] = null
	# a fallen ground musician is replaced by the one stacked above; an empty column closes up
	var i := 0
	while i < line.size():
		var m: Dictionary = line[i]
		if m.hp <= 0:
			fall(m)
			if tops[i] != null:
				line[i] = tops[i]
				tops[i] = null
				say("    %s steps down" % MUSICIANS[line[i].id].name)
				i += 1
			else:
				line.remove_at(i)
				tops.remove_at(i)
				if i < step:
					step -= 1
		else:
			i += 1
	var j := 0
	while j < enemies.size():
		if enemies[j].hp <= 0:
			enemies.remove_at(j)
		else:
			j += 1
	if state != "fight":
		return
	if line.is_empty():
		state = "lost"
		say("  LOST in fight %d. Chords this fight: %s" % [fight_index + 1, chord_counts])
	elif enemies.is_empty():
		state = "fight_end"
		end_timer = 1.6
		say("  WON fight %d. Chords this fight: %s. Survivors: %s" % [fight_index + 1, chord_counts, ids_of_line()])


func fall(m: Dictionary) -> void:
	fallen.append(MUSICIANS[m.id].name)
	say("  %s has fallen" % MUSICIANS[m.id].name)


func after_fight() -> void:
	if fight_index >= FIGHTS.size() - 1:
		state = "victory"
		print("VICTORY. Swaps made this run: %d. Fallen: %s" % [swaps_total, fallen])
		return
	fight_index += 1
	for m in all_musicians():
		m.hp = m.max      # survivors recover between fights; the dead stay dead
	shield = 0
	selected = Vector2i(-1, -1)
	# the spoils: two chord heroes not yet in the band; the player keeps one
	var pool := []
	for id in HERO_POOL:
		if not recruited.has(id):
			pool.append(id)
	pool.shuffle()
	offer = pool.slice(0, OFFER_SIZE)
	state = "reward" if not offer.is_empty() else "reorder"


func recruit(id: String) -> void:
	recruited.append(id)
	offer.clear()
	var m := new_musician(id)
	if line.size() < BAR_BEATS:
		# a fallen column left a rest beat: the new hero fills it at the back
		line.insert(0, m)
		tops.insert(0, null)
	else:
		# otherwise they join the first empty stack spot, back to front
		var placed := false
		for i in tops.size():
			if tops[i] == null:
				tops[i] = m
				placed = true
				break
		if not placed:
			line.insert(0, m)
			tops.insert(0, null)
	print("  recruited %s -> %s" % [id, ids_of_line()])
	state = "reorder"


# ============================ FRAME LOOP ============================
func _process(delta: float) -> void:
	run_time += delta
	if state == "fight":
		beat_timer -= delta
		while beat_timer <= 0.0 and state == "fight":
			beat_timer += BEAT_SEC
			tick()
	elif state == "fight_end":
		end_timer -= delta
		if end_timer <= 0.0:
			after_fight()
	elif state == "reorder" and autoplay and run_time > 1.0:
		start_fight()
	elif state == "reward" and autoplay:
		end_timer -= delta
		if end_timer <= -1.5:
			recruit(offer[0])

	for m in all_musicians():
		m.flash = max(0.0, m.flash - delta * 3.0)
		m.hurt = max(0.0, m.hurt - delta * 4.0)
	for e in enemies:
		e.lunge = max(0.0, e.lunge - delta * 4.0)
		e.hurt = max(0.0, e.hurt - delta * 5.0)
	for fx in effects:
		fx.t += delta
	effects = effects.filter(func(fx): return fx.t < fx.life)
	for bd in bands:
		bd.t += delta
	bands = bands.filter(func(bd): return bd.t < CHORD_HOLD + CHORD_FADE)
	shake = max(0.0, shake - delta)

	if shot_path != "" and run_time >= shot_time:
		get_viewport().get_texture().get_image().save_png(shot_path)
		print("screenshot saved: ", shot_path)
		shot_path = ""
		get_tree().quit()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			restart()
		elif event.keycode == KEY_SPACE and state == "reorder":
			start_fight()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if state == "reward":
			for k in offer.size():
				if offer_rect(k).has_point(event.position):
					recruit(offer[k])
					return
			return
		if state != "reorder":
			return
		if march_rect().has_point(event.position):
			start_fight()
			return
		for i in line.size():
			for row in 2:
				var r := slot_rect(i) if row == 0 else top_rect(i)
				if r.has_point(event.position):
					click_position(Vector2i(i, row))
					return
		selected = Vector2i(-1, -1)


func get_at(p: Vector2i):
	return line[p.x] if p.y == 0 else tops[p.x]


func set_at(p: Vector2i, m) -> void:
	if p.y == 0:
		line[p.x] = m
	else:
		tops[p.x] = m


func click_position(p: Vector2i) -> void:
	if selected.x == -1:
		if get_at(p) != null:
			selected = p
		return
	if selected == p:
		selected = Vector2i(-1, -1)
		return
	var a = get_at(selected)
	var b = get_at(p)
	# a ground spot can never be left empty: only a stacked musician can move into an empty stack spot
	if b == null and selected.y == 0:
		selected = Vector2i(-1, -1)
		return
	set_at(selected, b)
	set_at(p, a)
	swaps_total += 1
	print("  swap -> %s" % ids_of_line())
	selected = Vector2i(-1, -1)


# ============================ LAYOUT ============================
func slot_pos(i: int) -> Vector2:
	# bottom-centre of the ground musician in column i (0 = back)
	var n := line.size()
	return Vector2(FRONT_X - (n - 1 - i) * SLOT_SPACING, GROUND_Y)


func top_pos(i: int) -> Vector2:
	return slot_pos(i) + Vector2(0, -TOP_RISE)


func column_top(i: int) -> Vector2:
	return top_pos(i) if tops[i] != null else slot_pos(i)


func pos_of(m: Dictionary) -> Vector2:
	var i := line.find(m)
	if i != -1:
		return slot_pos(i)
	i = tops.find(m)
	if i != -1:
		return top_pos(i)
	return Vector2(-1000, -1000)


func slot_rect(i: int) -> Rect2:
	var p := slot_pos(i)
	return Rect2(p.x - FIG_W, p.y - FIG_H - 20, FIG_W * 2, FIG_H + 60)


func top_rect(i: int) -> Rect2:
	var p := top_pos(i)
	return Rect2(p.x - FIG_W, p.y - FIG_H - 20, FIG_W * 2, FIG_H + 60)


func enemy_pos(i: int) -> Vector2:
	var x := ENEMY_X0
	for k in i:
		x += ENEMY_TYPES[enemies[k].type].w + 26
	return Vector2(x + ENEMY_TYPES[enemies[i].type].w * 0.5, GROUND_Y)


func offer_rect(k: int) -> Rect2:
	var w := 220.0
	var gap := 60.0
	var x0 := 640.0 - (OFFER_SIZE * w + (OFFER_SIZE - 1) * gap) * 0.5
	return Rect2(x0 + k * (w + gap), 150, w, 300)


func march_rect() -> Rect2:
	return Rect2(540, 640, 200, 52)


# ============================ DRAW ============================
func _draw() -> void:
	var off := Vector2(randf_range(-6, 6), randf_range(-4, 4)) * (shake / 0.25) if shake > 0 else Vector2.ZERO
	draw_set_transform(off)
	# ground and fog
	draw_rect(Rect2(0, GROUND_Y, 1280, 200), Color(0.09, 0.09, 0.1))
	draw_line(Vector2(0, GROUND_Y), Vector2(1280, GROUND_Y), Color(0.2, 0.2, 0.22), 2)

	# empty stack spots, only while arranging
	if state == "reorder":
		for i in line.size():
			if tops[i] == null:
				var r := top_rect(i).grow(-14)
				draw_rect(r, Color(1, 1, 1, 0.03))
				draw_rect(r, Color(1, 1, 1, 0.6 if selected.y == 1 else 0.12), false, 1)

	# chord bands (under figures)
	for bd in bands:
		var pa := pos_of(bd.a)
		var pb := pos_of(bd.b)
		if pa.x < -500 or pb.x < -500:
			continue
		pa += Vector2(0, -FIG_H * 0.55)
		pb += Vector2(0, -FIG_H * 0.55)
		var a: float = 1.0 if bd.t < CHORD_HOLD else 1.0 - (bd.t - CHORD_HOLD) / CHORD_FADE
		for w in [44.0, 26.0, 12.0]:
			var c: Color = bd.col
			c.a = a * (0.25 if w > 30 else (0.5 if w > 20 else 0.95))
			draw_line(pa, pb, c, w)
		var ring: Color = bd.col
		ring.a = a
		draw_arc(pa, 30 + bd.t * 40, 0, TAU, 32, ring, 3)
		draw_arc(pb, 30 + bd.t * 40, 0, TAU, 32, ring, 3)

	# shield
	if shield > 0 and not line.is_empty():
		var fp := slot_pos(line.size() - 1)
		var sh := Color(0.75, 0.85, 1.0, 0.18 + 0.02 * shield)
		draw_rect(Rect2(fp.x + FIG_W * 0.5 + 16, GROUND_Y - FIG_H - 10, 10, FIG_H + 10), sh)
		draw_string(font, Vector2(fp.x + FIG_W * 0.5 + 6, GROUND_Y - FIG_H - 20), "ward %d" % shield, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.75, 0.85, 1.0))

	# musicians
	for i in line.size():
		draw_musician(line[i], slot_pos(i), selected == Vector2i(i, 0))
		if tops[i] != null:
			draw_musician(tops[i], top_pos(i), selected == Vector2i(i, 1))
		# sequencer playhead: which column plays next
		if state == "fight" and i == step:
			var hp := column_top(i) + Vector2(0, -FIG_H - 30)
			draw_colored_polygon(PackedVector2Array([hp + Vector2(-7, -10), hp + Vector2(7, -10), hp + Vector2(0, 0)]), Color(1, 1, 1, 0.5))

	# enemies
	for i in enemies.size():
		draw_enemy(i)

	# floating texts
	for fx in effects:
		var k: float = fx.t / fx.life
		var c: Color = fx.col
		c.a = 1.0 - k * k
		var p: Vector2 = fx.pos + Vector2(0, -fx.get("rise", 40.0) * k)
		if fx.has("parts"):
			# chord popup: hold fully visible for most of its life, then fade
			var alpha: float = 1.0 if k < 0.6 else 1.0 - (k - 0.6) / 0.4
			var total := 0.0
			for part in fx.parts:
				total += font.get_string_size(part[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fx.size).x
			var x: float = p.x - total * 0.5
			for part in fx.parts:
				var pc: Color = part[1]
				pc.a = alpha
				draw_string(font, Vector2(x, p.y), part[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fx.size, pc)
				x += font.get_string_size(part[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fx.size).x
			continue
		var tw := font.get_string_size(fx.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fx.size).x
		draw_string(font, p - Vector2(tw * 0.5, 0), fx.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fx.size, c)

	draw_set_transform(Vector2.ZERO)
	draw_hud()


func draw_musician(m: Dictionary, base: Vector2, is_selected: bool) -> void:
	var d: Dictionary = MUSICIANS[m.id]
	var p := base + Vector2(0, -14.0 * m.flash)
	var body_col := Color(0.18, 0.18, 0.2).lerp(Color(0.8, 0.2, 0.2), m.hurt * 0.6)
	if state == "reorder" and is_selected:
		var sr := Rect2(base.x - FIG_W, base.y - FIG_H - 20, FIG_W * 2, FIG_H + 60)
		draw_rect(sr, Color(1, 1, 1, 0.08))
		draw_rect(sr, Color(1, 1, 1, 0.6), false, 2)
	# body: tall hunched mourner
	draw_colored_polygon(PackedVector2Array([
		p + Vector2(-FIG_W * 0.5, 0), p + Vector2(FIG_W * 0.5, 0),
		p + Vector2(FIG_W * 0.35, -FIG_H * 0.8), p + Vector2(FIG_W * 0.05, -FIG_H),
		p + Vector2(-FIG_W * 0.35, -FIG_H * 0.85)]), body_col)
	# instrument: the only colour on the figure
	var ip := p + Vector2(0, -FIG_H * 0.55)
	var col: Color = d.color
	var r: float = 20.0 + 8.0 * m.flash
	if m.flash > 0:
		var glow := col
		glow.a = 0.35 * m.flash
		draw_circle(ip, r + 18, glow)
	draw_circle(ip, r, col.darkened(0.45 - 0.45 * m.flash))
	var g: String = d.glyph
	var gw := font.get_string_size(g, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	draw_string(font, ip + Vector2(-gw * 0.5, 9), g, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
	# hp bar
	var bp := base + Vector2(-FIG_W * 0.6, 10)
	draw_rect(Rect2(bp, Vector2(FIG_W * 1.2, 6)), Color(0.15, 0.15, 0.15))
	draw_rect(Rect2(bp, Vector2(FIG_W * 1.2 * max(0.0, float(m.hp)) / float(m.max), 6)), Color(0.75, 0.75, 0.75))
	# name + solo action
	var label := "%s  ·  %s" % [d.name, d.act]
	var lw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	draw_string(font, base + Vector2(-lw * 0.5, 34), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.62, 0.62, 0.65))


func draw_enemy(i: int) -> void:
	var e: Dictionary = enemies[i]
	var d: Dictionary = ENEMY_TYPES[e.type]
	var p := enemy_pos(i) + Vector2(-40.0 * e.lunge, 0)
	var w: float = d.w
	var h: float = d.h
	var col := Color(0.14, 0.12, 0.12).lerp(Color(0.9, 0.9, 0.9), e.hurt * 0.5)
	var pts := PackedVector2Array()
	var n := 9
	pts.append(p + Vector2(-w * 0.5, 0))
	for k in n + 1:
		var x := -w * 0.5 + w * float(k) / n
		var y := -h * (0.6 + 0.4 * (0.5 + 0.5 * sin(k * 2.3))) if k % 2 == 0 else -h * 0.55
		pts.append(p + Vector2(x, y))
	pts.append(p + Vector2(w * 0.5, 0))
	draw_colored_polygon(pts, col)
	draw_polyline(pts, Color(0.35, 0.3, 0.3), 2)
	# eyes
	draw_circle(p + Vector2(-w * 0.18, -h * 0.4), 4, Color(0.6, 0.6, 0.6))
	draw_circle(p + Vector2(-w * 0.05, -h * 0.4), 4, Color(0.6, 0.6, 0.6))
	# hp
	var bp := p + Vector2(-w * 0.5, 12)
	draw_rect(Rect2(bp, Vector2(w, 6)), Color(0.15, 0.15, 0.15))
	draw_rect(Rect2(bp, Vector2(w * max(0.0, float(e.hp)) / float(e.max), 6)), Color(0.6, 0.25, 0.25))


func draw_hud() -> void:
	var title := "Fight %d / %d  -  %s" % [fight_index + 1, FIGHTS.size(), FIGHT_NAMES[fight_index]]
	draw_string(font, Vector2(40, 50), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.8, 0.8, 0.82))
	if not fallen.is_empty():
		draw_string(font, Vector2(40, 80), "Fallen: " + ", ".join(fallen), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.55, 0.45, 0.45))
	match state:
		"reorder":
			draw_string(font, Vector2(40, 112), "Click two musicians to swap them, or move a raised one to an empty spot.  Each column plays on one beat, back to front.", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.65, 0.65, 0.68))
			draw_string(font, Vector2(40, 134), "The front musician on the ground takes the hits.", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.65, 0.65, 0.68))
			var r := march_rect()
			draw_rect(r, Color(0.9, 0.9, 0.9, 0.1))
			draw_rect(r, Color(0.9, 0.9, 0.9, 0.7), false, 2)
			draw_string(font, r.position + Vector2(0, 34), "MARCH  (space)", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 20, Color.WHITE)
			# preview the coming enemies faintly
			var x := ENEMY_X0
			for t in FIGHTS[fight_index]:
				var d: Dictionary = ENEMY_TYPES[t]
				draw_rect(Rect2(x, GROUND_Y - d.h * 0.7, d.w, d.h * 0.7), Color(0.12, 0.1, 0.1, 0.6))
				x += d.w + 26
		"fight_end":
			centre_text("The way is clear.", 300, 32, Color(0.85, 0.85, 0.85))
		"reward":
			draw_rect(Rect2(0, 0, 1280, 720), Color(0.03, 0.03, 0.04, 0.82))
			centre_text("A chord hero joins the procession.  Choose one.", 110, 26, Color(0.85, 0.85, 0.88))
			for k in offer.size():
				var r := offer_rect(k)
				draw_rect(r, Color(1, 1, 1, 0.04))
				draw_rect(r, Color(1, 1, 1, 0.35), false, 2)
				draw_musician(new_musician(offer[k]), Vector2(r.position.x + r.size.x * 0.5, r.position.y + 220), false)
			centre_text("They join the first empty spot above the line; rearrange them after.", 500, 16, Color(0.55, 0.55, 0.58))
		"victory":
			centre_text("The procession passes.", 280, 40, Color(0.95, 0.95, 0.95))
			centre_text("R to march again", 330, 20, Color(0.6, 0.6, 0.6))
		"lost":
			centre_text("The band falls silent.", 280, 40, Color(0.8, 0.5, 0.5))
			centre_text("R to march again", 330, 20, Color(0.6, 0.6, 0.6))


func centre_text(t: String, y: float, size: int, col: Color) -> void:
	draw_string(font, Vector2(0, y), t, HORIZONTAL_ALIGNMENT_CENTER, 1280, size, col)


# ============================ AUDIO ============================
func build_sounds() -> void:
	for id in MUSICIANS:
		sounds[id] = make_wav(synth(id, MUSICIANS[id].freq, 0.7, 0.4))
	for key in CHORDS:
		var parts: PackedStringArray = key.split("+")
		var a := synth(parts[0], MUSICIANS[parts[0]].freq, 1.0, 0.33)
		var b := synth(parts[1], MUSICIANS[parts[1]].freq, 1.0, 0.33)
		var hi: float = max(MUSICIANS[parts[0]].freq, MUSICIANS[parts[1]].freq)
		var s := synth("bell", hi * 2.0, 1.0, 0.12)
		for i in a.size():
			a[i] += b[i] + s[i]
		sounds["chord:" + key] = make_wav(a)
	sounds["hit"] = make_wav(synth("hit", 70.0, 0.3, 0.5))


func synth(voice: String, freq: float, dur: float, gain: float) -> PackedFloat32Array:
	var n := int(dur * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var phase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		var s := 0.0
		match voice:
			"drum":
				var f := freq * (1.0 + 1.2 * exp(-t * 25.0))
				phase += TAU * f / MIX_RATE
				s = sin(phase) * exp(-t * 7.0) + rng.randf_range(-1, 1) * 0.25 * exp(-t * 35.0)
			"horn":
				phase += TAU * freq / MIX_RATE
				for k in range(1, 7):
					s += sin(phase * k) / k
				s *= 0.6 * min(1.0, t / 0.03) * exp(-t * 3.0)
			"bell":
				phase += TAU * freq / MIX_RATE
				s = (sin(phase) + 0.45 * sin(phase * 2.76) + 0.2 * sin(phase * 5.4)) * exp(-t * 4.0) * min(1.0, t / 0.003)
			"viol":
				phase += TAU * freq * (1.0 + 0.006 * sin(TAU * 5.5 * t)) / MIX_RATE
				for k in [1, 3, 5, 7]:
					s += sin(phase * k) / float(k * k) * (1 if k % 4 == 1 else -1)
				s *= 1.2 * min(1.0, t / 0.08) * exp(-t * 2.5)
			"lute":
				# plucked string: bright attack, upper harmonics die first
				phase += TAU * freq / MIX_RATE
				for k in range(1, 6):
					s += sin(phase * k) / k * exp(-t * (3.0 + 4.0 * k))
				s *= 1.3 * min(1.0, t / 0.002)
			"flute":
				# breathy sine with a soft attack and a little vibrato
				phase += TAU * freq * (1.0 + 0.004 * sin(TAU * 5.0 * t)) / MIX_RATE
				lp += (rng.randf_range(-1, 1) - lp) * 0.2
				s = (sin(phase) + 0.15 * sin(phase * 2.0) + lp * 0.12) * min(1.0, t / 0.06) * exp(-t * 2.8)
			"cantor":
				# low sung voice: harmonics shaped by an "oh" vowel, slow swell, vibrato
				phase += TAU * freq * (1.0 + 0.008 * sin(TAU * 5.2 * t)) / MIX_RATE
				var amps := [1.0, 0.9, 0.55, 0.35, 0.5, 0.25, 0.12]
				for k in amps.size():
					s += sin(phase * (k + 1)) * amps[k] / (k + 1)
				s *= 0.9 * min(1.0, t / 0.1) * exp(-t * 2.2)
			"hit":
				lp += (rng.randf_range(-1, 1) - lp) * 0.08
				phase += TAU * freq / MIX_RATE
				s = (lp * 2.5 + sin(phase) * 0.6) * exp(-t * 12.0)
		var tail: float = clamp((dur - t) / 0.02, 0.0, 1.0)
		out[i] = s * gain * tail
	return out


func make_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clamp(samples[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = MIX_RATE
	w.stereo = false
	w.data = bytes
	return w


func play_sound(key: String) -> void:
	if sim_mode or not sounds.has(key):
		return
	for p in players:
		if not p.playing:
			p.stream = sounds[key]
			p.play()
			return


func play_chord(key: String) -> void:
	play_sound("chord:" + key)


# ============================ SIM (tuning aid) ============================
# godot --headless --path . -- --sim --bottom=bell,horn,viol,drum --top=lute,,flute,
# Runs all three fights instantly with one arrangement and prints the outcome.
func run_sim(args: PackedStringArray) -> void:
	var bottom: Array = START_BOTTOM.duplicate()
	var top: Array = START_TOP.duplicate()
	for a in args:
		if a.begins_with("--bottom="):
			bottom = Array(a.substr(9).split(","))
		elif a.begins_with("--top="):
			top = Array(a.substr(6).split(","))
	set_band(bottom, top)
	for f in FIGHTS.size():
		fight_index = f
		start_fight()
		var beats := 0
		while state == "fight" and beats < 2000:
			tick()
			beats += 1
		print("  -> %s after %d beats (%.1fs). HP: %s" % [state, beats, beats * BEAT_SEC, hp_summary()])
		if state == "lost":
			return
		for m in all_musicians():
			m.hp = m.max
	print("SIM VICTORY")


func hp_summary() -> String:
	var a := []
	for m in all_musicians():
		a.append("%s %d/%d" % [m.id, m.hp, m.max])
	return ", ".join(a)


func say(s: String) -> void:
	if not quiet:
		print(s)


# godot --headless --path . -- --simall
# The run branches on hero picks, so each fight is judged on its own: every arrangement of every band
# the player could have at that fight (base 4 + heroes picked so far), starting at full health.
func run_sim_all() -> void:
	quiet = true
	var base: Array = START_BOTTOM.duplicate()
	for f in FIGHTS.size():
		var bands_here := hero_combos(f)    # fight f: f heroes recruited
		var total := 0
		var wins := 0
		var chords_hist := {}
		var name_wins := {}
		var vertical_wins := 0
		var per_band := []
		for heroes in bands_here:
			var band: Array = base + heroes
			var bw := 0
			var bt := 0
			for arr in arrangements(band):
				var bottom: Array = arr[0]
				var top: Array = arr[1]
				var names := static_chords(bottom, top)
				var won := sim_fight(bottom, top, f)
				total += 1
				bt += 1
				var n := names.size()
				if not chords_hist.has(n):
					chords_hist[n] = [0, 0]
				chords_hist[n][0] += 1
				if won:
					wins += 1
					bw += 1
					chords_hist[n][1] += 1
					var seen := {}
					for nm in names:
						if not seen.has(nm):
							name_wins[nm] = name_wins.get(nm, 0) + 1
							seen[nm] = true
					if has_vertical_chord(bottom, top):
						vertical_wins += 1
			per_band.append("%s: %d%%" % ["+".join(heroes) if not heroes.is_empty() else "base 4", 100 * bw / max(1, bt)])
		print("FIGHT %d (%s): %d arrangements, %d win (%d%%)   by heroes: %s" % [f + 1, FIGHT_NAMES[f], total, wins, 100 * wins / max(1, total), ", ".join(per_band)])
		var ks := chords_hist.keys()
		ks.sort()
		var line_s := []
		for k in ks:
			line_s.append("%d:%d%%" % [k, 100 * chords_hist[k][1] / max(1, chords_hist[k][0])])
		print("   win rate by chords per bar  " + "  ".join(line_s))
		var uses := []
		for k in name_wins:
			uses.append("%s %d%%" % [k, 100 * name_wins[k] / max(1, wins)])
		print("   winners using each chord    " + ", ".join(uses))
		if f > 0:
			print("   winners with a stacked chord %d%%" % [100 * vertical_wins / max(1, wins)])
	print("start arrangement wins fight 1: %s" % sim_fight(START_BOTTOM, START_TOP, 0))


func hero_combos(n: int) -> Array:
	# every set of n heroes from the pool (order does not matter)
	var out := []
	if n == 0:
		return [[]]
	if n == 1:
		for h in HERO_POOL:
			out.append([h])
		return out
	for i in HERO_POOL.size():
		for j in range(i + 1, HERO_POOL.size()):
			out.append([HERO_POOL[i], HERO_POOL[j]])
	return out


func arrangements(band: Array) -> Array:
	# all placements: 4 on the ground (ordered), the rest stacked over distinct columns
	var out := []
	var perms: Array = []
	permute(band, 0, perms)
	var extra := band.size() - BAR_BEATS
	var stack_sets := [[]]
	if extra == 1:
		stack_sets = [[0], [1], [2], [3]]
	elif extra == 2:
		stack_sets = []
		for i in 4:
			for j in range(i + 1, 4):
				stack_sets.append([i, j])
	for perm in perms:
		for ss in stack_sets:
			var top := ["", "", "", ""]
			for k in ss.size():
				top[ss[k]] = perm[BAR_BEATS + k]
			out.append([perm.slice(0, BAR_BEATS), top])
	return out


func sim_fight(bottom: Array, top: Array, f: int) -> bool:
	set_band(bottom, top)
	fight_index = f
	start_fight()
	var beats := 0
	while state == "fight" and beats < 3000:
		tick()
		beats += 1
	return state == "fight_end"


func describe(bottom: Array, top: Array) -> String:
	var a := []
	for i in bottom.size():
		a.append(bottom[i] + ("/" + top[i] if top[i] != "" else ""))
	return ", ".join(a)


func permute(arr: Array, k: int, out: Array) -> void:
	if k == arr.size():
		out.append(arr.duplicate())
		return
	for i in range(k, arr.size()):
		var a: Array = arr.duplicate()
		var tmp = a[k]
		a[k] = a[i]
		a[i] = tmp
		permute(a, k + 1, out)


func column_ids(bottom: Array, top: Array, i: int) -> Array:
	return [bottom[i]] if top[i] == "" else [bottom[i], top[i]]


func static_chords(bottom: Array, top: Array) -> Array:
	var names := []
	for i in bottom.size():
		var col := column_ids(bottom, top, i)
		if col.size() == 2 and CHORDS.has(pair_key(col[0], col[1])):
			names.append(CHORDS[pair_key(col[0], col[1])].name)
		if i > 0:
			for a in column_ids(bottom, top, i - 1):
				for b in col:
					if CHORDS.has(pair_key(a, b)):
						names.append(CHORDS[pair_key(a, b)].name)
	return names


func has_vertical_chord(bottom: Array, top: Array) -> bool:
	for i in bottom.size():
		if top[i] != "" and CHORDS.has(pair_key(bottom[i], top[i])):
			return true
	return false
