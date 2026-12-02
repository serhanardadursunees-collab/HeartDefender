class_name Shield
extends Node2D

## A short line that can sit above, below, left or right of the heart.
## Arrows that reach it are destroyed.
##
## Hidden assist: after a side change the previous side keeps blocking for a
## short moment and shows as a faint fading trail. The player reads it as a
## motion trail, but it forgives switching a moment too early. It gets shorter
## as the difficulty rises.

enum Side { UP, DOWN, LEFT, RIGHT }

const LENGTH := 124.0
const THICKNESS := 10.0
const DISTANCE := 96.0
const COLOR := Color("#5ce1e6")

var side: int = Side.UP
var ghost_time := 0.15
var _ghost_side: int = -1
var _ghost_left := 0.0


func _ready() -> void:
	queue_redraw()


func set_side(new_side: int) -> void:
	if new_side == side:
		return
	_ghost_side = side
	_ghost_left = ghost_time
	side = new_side
	queue_redraw()


func _process(delta: float) -> void:
	if _ghost_left > 0.0:
		_ghost_left = maxf(_ghost_left - delta, 0.0)
		queue_redraw()


func _draw() -> void:
	if _ghost_left > 0.0 and _ghost_side >= 0 and _ghost_side != side:
		var fade := minf(_ghost_left / maxf(ghost_time, 0.001), 1.0)
		draw_line(_from(_ghost_side), _to(_ghost_side), Color(COLOR, 0.32 * fade), THICKNESS, true)

	var from := _from(side)
	var to := _to(side)
	draw_line(from, to, Color(COLOR, 0.20), THICKNESS + 10.0, true)
	draw_line(from, to, COLOR, THICKNESS, true)


## Returns the side that stops this point (current or ghost), or -1.
func hit_side(point: Vector2) -> int:
	if _blocks_on(side, point):
		return side
	if _ghost_left > 0.0 and _ghost_side >= 0 and _ghost_side != side:
		if _blocks_on(_ghost_side, point):
			return _ghost_side
	return -1


func flash() -> void:
	modulate = Color(2.2, 2.2, 2.2)
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, 0.18)


func _blocks_on(side_id: int, point: Vector2) -> bool:
	var local := point - _center(side_id)
	if _is_vertical(side_id):
		return absf(local.x) <= THICKNESS * 0.5 + 8.0 and absf(local.y) <= LENGTH * 0.5 + 4.0
	return absf(local.x) <= LENGTH * 0.5 + 4.0 and absf(local.y) <= THICKNESS * 0.5 + 8.0


func _is_vertical(side_id: int) -> bool:
	return side_id == Side.LEFT or side_id == Side.RIGHT


func _center(side_id: int) -> Vector2:
	match side_id:
		Side.UP:
			return Vector2(0.0, -DISTANCE)
		Side.DOWN:
			return Vector2(0.0, DISTANCE)
		Side.LEFT:
			return Vector2(-DISTANCE, 0.0)
		_:
			return Vector2(DISTANCE, 0.0)


func _from(side_id: int) -> Vector2:
	var half := Vector2(0.0, -LENGTH * 0.5) if _is_vertical(side_id) else Vector2(-LENGTH * 0.5, 0.0)
	return _center(side_id) + half


func _to(side_id: int) -> Vector2:
	var half := Vector2(0.0, LENGTH * 0.5) if _is_vertical(side_id) else Vector2(LENGTH * 0.5, 0.0)
	return _center(side_id) + half
