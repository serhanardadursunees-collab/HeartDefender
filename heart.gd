class_name Heart
extends Node2D

## The character: a heart that stays in the middle of the screen.
## It is never moved by the player, only protected.

const SAMPLES := 160
const SHAPE_SCALE := 2.7


func _draw() -> void:
	var points := _heart_points()
	draw_colored_polygon(points, Color("#e8365c"))
	var outline := points.duplicate()
	outline.append(points[0])
	draw_polyline(outline, Color("#ff8fa5"), 3.0, true)


func _heart_points() -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in SAMPLES:
		var t := TAU * float(i) / float(SAMPLES)
		var x := 16.0 * pow(sin(t), 3.0)
		var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
		points.append(Vector2(x, y - 2.5) * SHAPE_SCALE)
	return points
