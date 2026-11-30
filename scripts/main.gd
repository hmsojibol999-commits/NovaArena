extends Node2D

const TownScript = preload("res://scripts/town.gd")
const PlayerScript = preload("res://scripts/player.gd")
const HUDScript = preload("res://scripts/hud.gd")

var town: Node2D
var player: CharacterBody2D
var camera: Camera2D
var hud: Control
var camera_follow := true
var current_zoom := 0.78

func _ready() -> void:
	_setup_keyboard_actions()
	_build_world()
	_build_camera()
	_build_hud()
	print("SAKURA_WALK_READY")

func _setup_keyboard_actions() -> void:
	var actions := {
		"move_left": KEY_A,
		"move_right": KEY_D,
		"move_up": KEY_W,
		"move_down": KEY_S
	}
	for action_name in actions:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name, 0.18)
		var key_event := InputEventKey.new()
		key_event.physical_keycode = actions[action_name]
		InputMap.action_add_event(action_name, key_event)

func _build_world() -> void:
	town = TownScript.new() as Node2D
	town.name = "TinyJapaneseTown"
	add_child(town)
	town.call("create_collisions", self)
	player = PlayerScript.new() as CharacterBody2D
	player.name = "AnimeProtagonist"
	player.position = Vector2(800, 630)
	add_child(player)
	# Player's z index is updated from world Y by its movement script.

func _build_camera() -> void:
	camera = Camera2D.new()
	camera.name = "TownCamera"
	camera.position = player.position
	camera.zoom = Vector2(current_zoom, current_zoom)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 1600
	camera.limit_bottom = 1200
	add_child(camera)
	camera.make_current()

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	hud = HUDScript.new() as Control
	hud.name = "TouchControls"
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.connect("camera_action", Callable(self, "_on_camera_action"))
	hud.connect("camera_pan", Callable(self, "_on_camera_pan"))
	hud.connect("camera_zoom", Callable(self, "_on_camera_zoom"))

func _process(_delta: float) -> void:
	if player == null or hud == null:
		return
	var direction: Vector2 = hud.call("get_move_vector")
	if direction.length() < 0.04:
		direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	player.call("set_move_input", direction)
	if camera_follow:
		camera.global_position = player.global_position

func _on_camera_action(action: String) -> void:
	match action:
		"zoom_in":
			_set_zoom(current_zoom + 0.10)
		"zoom_out":
			_set_zoom(current_zoom - 0.10)
		"rotate_left":
			camera.rotation -= deg_to_rad(15.0)
		"rotate_right":
			camera.rotation += deg_to_rad(15.0)
		"follow":
			camera_follow = not camera_follow
			if camera_follow:
				camera.global_position = player.global_position
		"reset":
			camera_follow = true
			camera.global_position = player.global_position
			camera.rotation = 0.0
			_set_zoom(0.78)

func _on_camera_pan(screen_delta: Vector2) -> void:
	camera_follow = false
	var world_delta := screen_delta.rotated(camera.rotation) / maxf(current_zoom, 0.01)
	camera.global_position -= world_delta

func _on_camera_zoom(amount: float) -> void:
	_set_zoom(current_zoom + amount)

func _set_zoom(value: float) -> void:
	current_zoom = clampf(value, 0.58, 1.42)
	camera.zoom = Vector2(current_zoom, current_zoom)
