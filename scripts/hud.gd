extends Control
class_name SakuraHUD

signal camera_action(action: String)
signal camera_pan(delta: Vector2)
signal camera_zoom(amount: float)

var joystick_touch := -999
var camera_touch := -999
var joystick_vector := Vector2.ZERO
var touch_positions: Dictionary = {}
var pinch_distance := 0.0
var mouse_mode := ""
var mouse_last := Vector2.ZERO

const INK := Color("263744")
const UI_DARK := Color(0.10, 0.16, 0.20, 0.70)
const UI_LIGHT := Color(0.96, 0.91, 0.83, 0.92)
const ACCENT := Color("d98e91")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_viewport().size_changed.connect(queue_redraw)
	queue_redraw()

func get_move_vector() -> Vector2:
	return joystick_vector

func _joystick_center() -> Vector2:
	return Vector2(112, size.y - 116)

func _button_centers() -> Dictionary:
	var w := size.x
	var h := size.y
	return {
		"follow": Vector2(w - 115, h - 222),
		"reset": Vector2(w - 53, h - 222),
		"rotate_left": Vector2(w - 115, h - 151),
		"rotate_right": Vector2(w - 53, h - 151),
		"zoom_in": Vector2(w - 115, h - 81),
		"zoom_out": Vector2(w - 53, h - 81)
	}

func _action_at(point: Vector2) -> String:
	var centers := _button_centers()
	for action in centers:
		if point.distance_to(centers[action]) <= 27.0:
			return str(action)
	return ""

func _update_joystick(point: Vector2) -> void:
	var delta := point - _joystick_center()
	var radius := 54.0
	if delta.length() > radius:
		delta = delta.normalized() * radius
	var raw := delta / radius
	var dead_zone := 0.13
	if raw.length() < dead_zone:
		joystick_vector = Vector2.ZERO
	else:
		joystick_vector = raw.normalized() * inverse_lerp(dead_zone, 1.0, raw.length())
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			touch_positions[touch.index] = touch.position
			if touch.position.distance_to(_joystick_center()) < 86.0 and joystick_touch == -999:
				joystick_touch = touch.index
				_update_joystick(touch.position)
			else:
				var action := _action_at(touch.position)
				if action != "":
					camera_action.emit(action)
				else:
					camera_touch = touch.index
				if touch_positions.size() >= 2 and joystick_touch == -999:
					var ids := touch_positions.keys()
					var first_pos: Vector2 = touch_positions[ids[0]]
					var second_pos: Vector2 = touch_positions[ids[1]]
					pinch_distance = first_pos.distance_to(second_pos)
		else:
			touch_positions.erase(touch.index)
			if touch.index == joystick_touch:
				joystick_touch = -999
				joystick_vector = Vector2.ZERO
			if touch.index == camera_touch:
				camera_touch = -999
			pinch_distance = 0.0
			queue_redraw()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if touch_positions.has(drag.index):
			if drag.index == joystick_touch:
				_update_joystick(drag.position)
			elif touch_positions.size() >= 2 and joystick_touch == -999:
				var ids := touch_positions.keys()
				var other_id = ids[0] if ids[1] == drag.index else ids[1]
				var other: Vector2 = touch_positions[other_id]
				var old_distance := pinch_distance
				touch_positions[drag.index] = drag.position
				var new_distance := drag.position.distance_to(other)
				if old_distance > 1.0:
					camera_zoom.emit((new_distance - old_distance) * 0.004)
				pinch_distance = new_distance
			else:
				touch_positions[drag.index] = drag.position
				if drag.index == camera_touch:
					camera_pan.emit(drag.relative)
	elif event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.button_index == MOUSE_BUTTON_LEFT:
			if mouse_button.pressed:
				mouse_last = mouse_button.position
				if mouse_last.distance_to(_joystick_center()) < 86.0:
					mouse_mode = "joystick"
					_update_joystick(mouse_last)
				else:
					var mouse_action := _action_at(mouse_last)
					if mouse_action != "":
						camera_action.emit(mouse_action)
						mouse_mode = ""
					else:
						mouse_mode = "camera"
			else:
				mouse_mode = ""
				joystick_vector = Vector2.ZERO
				queue_redraw()
		elif mouse_button.button_index == MOUSE_BUTTON_RIGHT:
			mouse_mode = "camera" if mouse_button.pressed else ""
			mouse_last = mouse_button.position
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if mouse_mode == "joystick":
			_update_joystick(motion.position)
		elif mouse_mode == "camera":
			camera_pan.emit(motion.relative)

func _draw() -> void:
	var center := _joystick_center()
	# A quiet label keeps the scene itself dominant.
	draw_string(ThemeDB.fallback_font, Vector2(30, 42), "SAKURA WALK", HORIZONTAL_ALIGNMENT_LEFT, 230, 22, Color(0.16, 0.23, 0.27, 0.82))
	draw_string(ThemeDB.fallback_font, Vector2(30, 63), "TINY TOWN EXPERIMENT", HORIZONTAL_ALIGNMENT_LEFT, 250, 11, Color(0.25, 0.34, 0.36, 0.78))
	# Joystick base and live stick.
	draw_circle(center, 68, Color(0.09, 0.15, 0.19, 0.23))
	draw_arc(center, 67, 0.0, TAU, 72, Color(0.98, 0.93, 0.84, 0.72), 2.2, true)
	draw_circle(center, 52, Color(0.96, 0.91, 0.84, 0.10))
	var stick_pos := center + joystick_vector * 52.0
	draw_circle(stick_pos + Vector2(0, 3), 25, Color(0.08, 0.13, 0.16, 0.24))
	draw_circle(stick_pos, 24, Color(0.96, 0.90, 0.80, 0.92))
	draw_arc(stick_pos, 23, 0.0, TAU, 48, Color(0.36, 0.44, 0.46, 0.75), 2, true)
	# Camera controls.
	var centers := _button_centers()
	for action in centers:
		var p: Vector2 = centers[action]
		draw_circle(p + Vector2(0, 2), 27, Color(0.08, 0.13, 0.17, 0.22))
		draw_circle(p, 26, Color(0.96, 0.91, 0.83, 0.89))
		draw_arc(p, 25, 0.0, TAU, 48, Color(0.25, 0.34, 0.39, 0.74), 1.7, true)
		_draw_button_icon(action, p)

func _draw_button_icon(action: String, p: Vector2) -> void:
	match action:
		"zoom_in":
			draw_line(p + Vector2(-8, 0), p + Vector2(8, 0), INK, 3, true)
			draw_line(p + Vector2(0, -8), p + Vector2(0, 8), INK, 3, true)
		"zoom_out":
			draw_line(p + Vector2(-8, 0), p + Vector2(8, 0), INK, 3, true)
		"rotate_left":
			draw_arc(p, 10, deg_to_rad(30), deg_to_rad(315), 28, INK, 3, true)
			draw_line(p + Vector2(-9, -5), p + Vector2(-11, 4), INK, 3, true)
		"rotate_right":
			draw_arc(p, 10, deg_to_rad(220), deg_to_rad(505), 28, INK, 3, true)
			draw_line(p + Vector2(9, -5), p + Vector2(11, 4), INK, 3, true)
		"follow":
			draw_circle(p, 8, Color("d8898c"))
			draw_circle(p, 3, Color("fff3df"))
		"reset":
			draw_arc(p, 10, deg_to_rad(35), deg_to_rad(320), 28, INK, 3, true)
			draw_line(p + Vector2(8, -8), p + Vector2(11, 0), INK, 3, true)
