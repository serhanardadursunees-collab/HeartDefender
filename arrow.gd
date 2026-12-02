class_name Arrow
extends Node2D

## An arrow that flies toward the heart. It is drawn pointing along +X and
## rotated so that it always points at the heart (opposite of where it came from).

const SHAFT_LENGTH := 34.0
const SHAFT_WIDTH := 7.0
const HEAD_LENGTH := 19.0
const HEAD_WIDTH := 17.0
const TIP_OFFSET := SHAFT_LENGTH * 0.5 + HEAD_LENGTH

var direction := Vector2.ZERO
var speed := 0.0
var speed_scale := 1.0
var velocity := Vector2.ZERO


func setup(dir: Vector2, base_speed: float) -> void:
	direction = dir
	speed = base_speed
	rotation = dir.angle()
	apply_speed()
	queue_redraw()


func apply_speed() -> void:
	velocity = direction * speed * speed_scale


func _draw() -> void:
	var neck := SHAFT_LENGTH * 0.5
	var tail := -SHAFT_LENGTH * 0.5
	var tip := neck + HEAD_LENGTH
	var body := Color("#e8eefc")
	var edge := Color("#93a9cc")

	var shaft := PackedVector2Array([
		Vector2(tail, -SHAFT_WIDTH * 0.5),
		Vector2(neck, -SHAFT_WIDTH * 0.5),
		Vector2(neck, SHAFT_WIDTH * 0.5),
		Vector2(tail, SHAFT_WIDTH * 0.5),
	])
	draw_colored_polygon(shaft, body)
	draw_polyline(_closed(shaft), edge, 2.0, true)

	var head := PackedVector2Array([
		Vector2(neck, -HEAD_WIDTH * 0.5),
		Vector2(neck, HEAD_WIDTH * 0.5),
		Vector2(tip, 0.0),
	])
	draw_colored_polygon(head, body)
	draw_polyline(_closed(head), edge, 2.0, true)


func _closed(points: PackedVector2Array) -> PackedVector2Array:
	var closed := points.duplicate()
	closed.append(points[0])
	return closed

