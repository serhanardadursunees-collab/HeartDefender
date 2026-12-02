extends Node2D

## Heart Guardian - a simple protection game.
## The heart sits in the middle. Arrows fly in from the screen edges pointing
## at it. The shield line can be moved to the four sides of the heart; blocked
## arrows are destroyed. If an arrow reaches the heart, the game is over.

const BACKGROUND := Color("#0b0e16")
const SPAWN_MARGIN := 90.0
const HEART_HIT_RADIUS := 44.0
const SCORE_PATH := "user://skorlar.cfg"
const TABLE_SIZE := 5

# Difficulty: every DIFFICULTY_STEP blocked arrows raises the level by one.
# Each level closes DIFFICULTY_CURVE of the remaining distance to the end values,
# so the game keeps getting harder with diminishing steps and never hits a hard
# cap.
const DIFFICULTY_STEP := 5
const DIFFICULTY_CURVE := 0.90
const SPAWN_INTERVAL_START := 0.95
const SPAWN_INTERVAL_END := 0.48
const ARROW_SPEED_START := 250.0
const ARROW_SPEED_END := 620.0
const MIN_GAP_START := 0.30
const MIN_GAP_END := 0.18
const GHOST_START := 0.15
const GHOST_END := 0.07

# Hidden assist: two arrows never reach the shield closer than this in time.
const MIN_SPEED_SCALE := 0.70
const MAX_SPEED_SCALE := 1.20

var field: Node2D
var heart: Heart
var shield: Shield
var arrows: Array[Arrow] = []
var sfx: BlockSound

var game_over := false
var spawn_accum := -0.6
var score := 0
var scores: Array[int] = []

var level := 0
var spawn_interval := SPAWN_INTERVAL_START
var arrow_speed := ARROW_SPEED_START
var min_arrival_gap := MIN_GAP_START

var overlay: CanvasLayer
var hud_label: Label
var score_label: Label
var best_label: Label
var table_label: Label


func _ready() -> void:
	field = Node2D.new()
	field.name = "Field"
	add_child(field)

	heart = Heart.new()
	heart.name = "Heart"
	field.add_child(heart)

	shield = Shield.new()
	shield.name = "Shield"
	field.add_child(shield)

	sfx = BlockSound.new()
	sfx.name = "BlockSound"
	add_child(sfx)

	_load_scores()
	_build_hud()
	_build_overlay()
	_update_hud()
	_recenter()
	get_viewport().size_changed.connect(_recenter)


func _recenter() -> void:
	if field:
		field.position = get_viewport_rect().size * 0.5
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), BACKGROUND)


func _process(delta: float) -> void:
	if game_over:
		return
	spawn_accum += delta
	if spawn_accum >= spawn_interval:
		spawn_accum -= spawn_interval
		_spawn_arrow()
	_move_arrows(delta)


func _move_arrows(delta: float) -> void:
	for i in range(arrows.size() - 1, -1, -1):
		var arrow: Arrow = arrows[i]
		arrow.position += arrow.velocity * delta
		var tip := arrow.position + Vector2(Arrow.TIP_OFFSET, 0.0).rotated(arrow.rotation)
		var hit := shield.hit_side(tip)
		if hit != -1:
			if hit == shield.side:
				shield.flash()
				sfx.play(false)
			else:
				sfx.play(true)
			_despawn(i)
			_add_point()
			continue
		if tip.length() <= HEART_HIT_RADIUS:
			_despawn(i)
			_end_game()
			return
		if arrow.position.length() > 2000.0:
			_despawn(i)


func _despawn(index: int) -> void:
	var arrow: Arrow = arrows[index]
	arrows.remove_at(index)
	arrow.queue_free()


func _spawn_arrow() -> void:
	var half := get_viewport_rect().size * 0.5
	var side := randi() % 4
	var start := Vector2.ZERO
	var direction := Vector2.ZERO
	match side:
		0:
			start = Vector2(0.0, -half.y - SPAWN_MARGIN)
			direction = Vector2.DOWN
		1:
			start = Vector2(0.0, half.y + SPAWN_MARGIN)
			direction = Vector2.UP
		2:
			start = Vector2(-half.x - SPAWN_MARGIN, 0.0)
			direction = Vector2.RIGHT
		_:
			start = Vector2(half.x + SPAWN_MARGIN, 0.0)
			direction = Vector2.LEFT
	var arrow := Arrow.new()
	arrow.position = start
	arrow.setup(direction, arrow_speed)
	arrow.speed_scale = _traffic_scale(arrow)
	arrow.apply_speed()
	field.add_child(arrow)
	arrows.append(arrow)


## Hidden assist: if this arrow would reach the shield almost at the same time
## as one already in flight from a *different* side, nudge its own speed a
## little so the two arrivals stay min_arrival_gap apart. Two arrows that need
## the same shield side never conflict: a single position stops both.
## Speed is fixed at spawn, so it never changes while the player watches an
## arrow move.
func _traffic_scale(arrow: Arrow) -> float:
	var base_time := _travel_to_shield(arrow) / arrow.speed
	var target := base_time
	var need := _shield_side(arrow.direction)
	for _pass in 3:
		for other in arrows:
			if _shield_side(other.direction) == need:
				continue
			var other_time := _travel_to_shield(other) / (other.speed * other.speed_scale)
			if absf(target - other_time) >= min_arrival_gap:
				continue
			target = _better_target(base_time, other_time)
	return base_time / target


## Chooses whether this arrow should arrive just before or just after another
## one: whichever needs the smaller speed change and still keeps the gap.
func _better_target(base_time: float, other_time: float) -> float:
	var before := _candidate(base_time, other_time - min_arrival_gap)
	var after := _candidate(base_time, other_time + min_arrival_gap)
	var gap_before: float = absf(before.time - other_time)
	var gap_after: float = absf(after.time - other_time)
	var ok_before: bool = gap_before >= min_arrival_gap - 0.001
	var ok_after: bool = gap_after >= min_arrival_gap - 0.001
	if ok_before != ok_after:
		return before.time if ok_before else after.time
	if ok_before and ok_after:
		return before.time if absf(before.scale - 1.0) <= absf(after.scale - 1.0) else after.time
	return before.time if gap_before >= gap_after else after.time


func _candidate(base_time: float, wanted_time: float) -> Dictionary:
	var scale := clampf(base_time / wanted_time, MIN_SPEED_SCALE, MAX_SPEED_SCALE)
	return {"time": base_time / scale, "scale": scale}


## The shield side that stops an arrow travelling in this direction.
func _shield_side(direction: Vector2) -> int:
	if direction.x > 0.5:
		return Shield.Side.LEFT
	if direction.x < -0.5:
		return Shield.Side.RIGHT
	if direction.y > 0.5:
		return Shield.Side.UP
	return Shield.Side.DOWN


## Distance the arrow tip still has to travel to reach the shield line.
func _travel_to_shield(arrow: Arrow) -> float:
	var travelled := absf(arrow.position.dot(arrow.direction))
	return maxf(travelled - Arrow.TIP_OFFSET - Shield.DISTANCE, 0.0)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_LEFT, KEY_A:
			shield.set_side(Shield.Side.LEFT)
		KEY_RIGHT, KEY_D:
			shield.set_side(Shield.Side.RIGHT)
		KEY_UP, KEY_W:
			shield.set_side(Shield.Side.UP)
		KEY_DOWN, KEY_S:
			shield.set_side(Shield.Side.DOWN)
		KEY_SPACE, KEY_R:
			if game_over:
				get_tree().reload_current_scene()


func _add_point() -> void:
	score += 1
	_update_difficulty()
	_update_hud()


func _update_difficulty() -> void:
	var new_level := score / DIFFICULTY_STEP
	if new_level == level:
		return
	level = new_level
	var t := 1.0 - pow(DIFFICULTY_CURVE, float(level))
	spawn_interval = lerpf(SPAWN_INTERVAL_START, SPAWN_INTERVAL_END, t)
	arrow_speed = lerpf(ARROW_SPEED_START, ARROW_SPEED_END, t)
	min_arrival_gap = lerpf(MIN_GAP_START, MIN_GAP_END, t)
	shield.ghost_time = lerpf(GHOST_START, GHOST_END, t)


func _end_game() -> void:
	game_over = true
	for i in range(arrows.size() - 1, -1, -1):
		_despawn(i)
	_record_score()
	hud_label.visible = false
	score_label.text = "Skor: %d" % score
	best_label.text = "En iyi: %d" % _best_score()
	table_label.text = _table_text()
	overlay.visible = true


# --- Scores ---------------------------------------------------------------

func _load_scores() -> void:
	scores.clear()
	var config := ConfigFile.new()
	if config.load(SCORE_PATH) != OK:
		return
	for value in config.get_value("skor", "liste", PackedInt32Array()):
		scores.append(int(value))


func _record_score() -> void:
	scores.append(score)
	scores.sort()
	while scores.size() > TABLE_SIZE:
		scores.remove_at(0)
	var config := ConfigFile.new()
	config.set_value("skor", "liste", PackedInt32Array(scores))
	config.save(SCORE_PATH)


func _best_score() -> int:
	if scores.is_empty():
		return 0
	return scores[scores.size() - 1]


func _table_text() -> String:
	var lines: Array[String] = []
	var rank := 1
	for i in range(scores.size() - 1, -1, -1):
		lines.append("%d.  %d" % [rank, scores[i]])
		rank += 1
	return "\n".join(lines)


# --- HUD ------------------------------------------------------------------

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	add_child(layer)

	hud_label = Label.new()
	hud_label.position = Vector2(28.0, 18.0)
	hud_label.add_theme_font_size_override("font_size", 26)
	hud_label.add_theme_color_override("font_color", Color("#dbe4f7"))
	layer.add_child(hud_label)


func _update_hud() -> void:
	hud_label.text = "Skor: %d" % score


# --- Game over overlay ----------------------------------------------------

func _build_overlay() -> void:
	overlay = CanvasLayer.new()
	overlay.name = "Overlay"
	overlay.visible = false
	add_child(overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.06, 0.62)
	overlay.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var top := CenterContainer.new()
	overlay.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	top.offset_top = -215.0
	top.offset_bottom = -215.0

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	top.add_child(box)

	var title := Label.new()
	title.text = "Oyun Bitti"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 54)
	title.add_theme_color_override("font_color", Color("#ff5c7a"))
	box.add_child(title)

	score_label = Label.new()
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.add_theme_font_size_override("font_size", 30)
	score_label.add_theme_color_override("font_color", Color("#eef3ff"))
	box.add_child(score_label)

	best_label = Label.new()
	best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	best_label.add_theme_font_size_override("font_size", 20)
	best_label.add_theme_color_override("font_color", Color("#8fa3c8"))
	box.add_child(best_label)

	var hint := Label.new()
	hint.text = "Yeniden başlatmak için Boşluk"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 20)
	hint.add_theme_color_override("font_color", Color("#dbe4f7"))
	box.add_child(hint)

	var bottom := CenterContainer.new()
	overlay.add_child(bottom)
	bottom.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bottom.offset_top = 360.0

	var table_box := VBoxContainer.new()
	table_box.add_theme_constant_override("separation", 8)
	bottom.add_child(table_box)

	var table_title := Label.new()
	table_title.text = "EN İYİ 5"
	table_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	table_title.add_theme_font_size_override("font_size", 16)
	table_title.add_theme_color_override("font_color", Color("#5ce1e6"))
	table_box.add_child(table_title)

	table_label = Label.new()
	table_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	table_label.add_theme_font_size_override("font_size", 22)
	table_label.add_theme_color_override("font_color", Color("#dbe4f7"))
	table_box.add_child(table_label)
