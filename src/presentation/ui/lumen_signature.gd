class_name LumenSignature
extends Control

## Shared brand mark: a trail connecting the three living lanterns.
## It is vector-drawn so it stays crisp from a phone to a tablet splash screen.

const COLOR_GOLD: Color = Color("ffbd4a")
const COLOR_CYAN: Color = Color("6fe8ef")
const COLOR_INK: Color = Color("07101f")

@export_range(0.5, 1.8, 0.05) var mark_scale: float = 1.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var scale_value: float = min(size.x / 260.0, size.y / 120.0) * mark_scale
	var origin: Vector2 = Vector2(size.x * 0.5, size.y * 0.5)
	var lantern_positions: Array[Vector2] = [
		origin + Vector2(-64.0, 18.0) * scale_value,
		origin + Vector2(0.0, -18.0) * scale_value,
		origin + Vector2(64.0, 18.0) * scale_value,
	]
	var trail: PackedVector2Array = PackedVector2Array([
		lantern_positions[0],
		origin + Vector2(-30.0, -4.0) * scale_value,
		lantern_positions[1],
		origin + Vector2(30.0, -4.0) * scale_value,
		lantern_positions[2],
	])
	draw_polyline(trail, Color(COLOR_CYAN, 0.38), 12.0 * scale_value, true)
	draw_polyline(trail, COLOR_GOLD, 3.0 * scale_value, true)
	for lantern_position: Vector2 in lantern_positions:
		_draw_lantern(lantern_position, scale_value)


func _draw_lantern(center: Vector2, scale_value: float) -> void:
	var outer_radius: float = 22.0 * scale_value
	draw_circle(center, outer_radius * 1.45, Color(COLOR_GOLD, 0.12))
	draw_circle(center, outer_radius, COLOR_INK)
	draw_circle(center, outer_radius - 3.0 * scale_value, COLOR_GOLD)
	draw_circle(center, outer_radius * 0.34, Color("fff5c9"))
	var cap: PackedVector2Array = PackedVector2Array([
		center + Vector2(-outer_radius * 0.42, -outer_radius * 0.7),
		center + Vector2(0.0, -outer_radius * 1.24),
		center + Vector2(outer_radius * 0.42, -outer_radius * 0.7),
	])
	draw_colored_polygon(cap, COLOR_CYAN)
