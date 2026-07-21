class_name LumenWorldInputController
extends Node

signal branch_selected(branch_id: StringName)
signal selection_cancelled

const LEFT_BRANCH: StringName = &"left"
const RIGHT_BRANCH: StringName = &"right"
const LEFT_TARGET: Vector3 = Vector3(-2.8, 0.2, -0.2)
const RIGHT_TARGET: Vector3 = Vector3(2.8, 0.2, -0.2)
const CENTER_TARGET: Vector3 = Vector3(0.0, 0.2, 0.7)

var camera: Camera3D
var selection_active: bool = false
var selected_signal_id: StringName = &""


func configure(active_camera: Camera3D) -> void:
	camera = active_camera


func set_selection(active: bool, signal_id: StringName = &"") -> void:
	selection_active = active
	selected_signal_id = signal_id if active else &""


func get_branch_screen_position(branch_id: StringName) -> Vector2:
	if camera == null:
		return Vector2.ZERO
	return camera.unproject_position(LEFT_TARGET if branch_id == LEFT_BRANCH else RIGHT_TARGET)


func _unhandled_input(event: InputEvent) -> void:
	if not selection_active or camera == null:
		return
	if event.is_action_pressed("ui_left"):
		branch_selected.emit(LEFT_BRANCH)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_right"):
		branch_selected.emit(RIGHT_BRANCH)
		get_viewport().set_input_as_handled()
		return
	if selected_signal_id == &"anchor" and event.is_action_pressed("ui_accept"):
		branch_selected.emit(&"center")
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel"):
		selection_cancelled.emit()
		get_viewport().set_input_as_handled()
		return
	var release_position: Vector2 = Vector2.ZERO
	var released: bool = false
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		released = not touch.pressed
		release_position = touch.position
	elif event is InputEventMouseButton:
		var mouse_button: InputEventMouseButton = event as InputEventMouseButton
		released = mouse_button.button_index == MOUSE_BUTTON_LEFT and not mouse_button.pressed
		release_position = mouse_button.position
	if not released:
		return
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var hit_radius: float = clampf(minf(viewport_size.x, viewport_size.y) * 0.17, 92.0, 190.0)
	if selected_signal_id == &"anchor":
		var center_position: Vector2 = camera.unproject_position(CENTER_TARGET)
		if release_position.distance_to(center_position) <= hit_radius:
			branch_selected.emit(&"center")
		else:
			selection_cancelled.emit()
		get_viewport().set_input_as_handled()
		return
	var left_distance: float = release_position.distance_to(get_branch_screen_position(LEFT_BRANCH))
	var right_distance: float = release_position.distance_to(get_branch_screen_position(RIGHT_BRANCH))
	if minf(left_distance, right_distance) <= hit_radius:
		branch_selected.emit(LEFT_BRANCH if left_distance <= right_distance else RIGHT_BRANCH)
	else:
		selection_cancelled.emit()
	get_viewport().set_input_as_handled()
