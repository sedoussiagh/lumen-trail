class_name LumenMenuBackdrop
extends Control


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func _draw() -> void:
	var width: float = size.x
	var height: float = size.y
	var horizon_y: float = height * 0.64
	draw_circle(Vector2(width * 0.5, horizon_y - height * 0.1), width * 0.22, Color("0d3444"))
	draw_circle(Vector2(width * 0.5, horizon_y - height * 0.1), width * 0.13, Color("125166"))
	var distant_hills: PackedVector2Array = PackedVector2Array([
		Vector2(0.0, horizon_y),
		Vector2(width * 0.18, horizon_y - height * 0.08),
		Vector2(width * 0.34, horizon_y - height * 0.02),
		Vector2(width * 0.53, horizon_y - height * 0.1),
		Vector2(width * 0.72, horizon_y - height * 0.025),
		Vector2(width, horizon_y - height * 0.08),
		Vector2(width, height),
		Vector2(0.0, height),
	])
	draw_colored_polygon(distant_hills, Color("082a33"))
	var trail: PackedVector2Array = PackedVector2Array([
		Vector2(width * 0.45, height),
		Vector2(width * 0.49, horizon_y),
		Vector2(width * 0.53, horizon_y),
		Vector2(width * 0.68, height),
	])
	draw_colored_polygon(trail, Color("24434c"))
	for index: int in range(9):
		var side: float = -1.0 if index % 2 == 0 else 1.0
		var row: int = index / 2
		var x: float = width * 0.5 + side * (width * 0.18 + float(row) * width * 0.08)
		var y: float = horizon_y + float(row) * height * 0.07
		var tree_scale: float = 1.0 + float(row) * 0.24
		_draw_tree(Vector2(x, y), tree_scale)
	var lantern_position: Vector2 = Vector2(width * 0.51, horizon_y + height * 0.04)
	draw_circle(lantern_position, width * 0.035, Color(1.0, 0.66, 0.2, 0.16))
	draw_circle(lantern_position, width * 0.012, Color("ffbf4a"))


func _draw_tree(base: Vector2, scale_value: float) -> void:
	var trunk_width: float = 12.0 * scale_value
	var trunk_height: float = 72.0 * scale_value
	draw_rect(Rect2(base.x - trunk_width * 0.5, base.y - trunk_height, trunk_width, trunk_height), Color("102027"))
	var crown: PackedVector2Array = PackedVector2Array([
		Vector2(base.x, base.y - 175.0 * scale_value),
		Vector2(base.x - 62.0 * scale_value, base.y - 46.0 * scale_value),
		Vector2(base.x - 25.0 * scale_value, base.y - 58.0 * scale_value),
		Vector2(base.x - 48.0 * scale_value, base.y - 8.0 * scale_value),
		Vector2(base.x + 48.0 * scale_value, base.y - 8.0 * scale_value),
		Vector2(base.x + 25.0 * scale_value, base.y - 58.0 * scale_value),
		Vector2(base.x + 62.0 * scale_value, base.y - 46.0 * scale_value),
	])
	draw_colored_polygon(crown, Color("0b3a3e"))
