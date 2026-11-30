extends CharacterBody2D
class_name SakuraPlayer

const WALK_SPEED := 205.0
const OUTLINE := Color("243544")
const HAIR := Color("202d3b")
const HAIR_LIGHT := Color("405466")
const JACKET := Color("477d82")
const JACKET_LIGHT := Color("6ca1a0")
const SHIRT := Color("f2e8d8")
const TROUSERS := Color("394a5b")
const SHOE := Color("e9ddd0")

var move_input := Vector2.ZERO
var facing := "down"
var walk_clock := 0.0
var idle_clock := 0.0
var bob := 0.0

func _ready() -> void:
	z_index = int(global_position.y)
	var collision := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 12.0
	shape.height = 30.0
	collision.shape = shape
	collision.position = Vector2(0, -2)
	add_child(collision)
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	floor_snap_length = 0.0
	queue_redraw()

func set_move_input(value: Vector2) -> void:
	move_input = value.limit_length(1.0)

func _physics_process(delta: float) -> void:
	velocity = move_input * WALK_SPEED
	if move_input.length() > 0.08:
		if absf(move_input.x) > absf(move_input.y):
			facing = "right" if move_input.x > 0.0 else "left"
		else:
			facing = "down" if move_input.y > 0.0 else "up"
		walk_clock += delta * 10.8
		idle_clock += delta * 2.0
	else:
		velocity = Vector2.ZERO
		idle_clock += delta * 2.0
		walk_clock = move_toward(walk_clock, 0.0, delta * 5.0)
	bob = sin(idle_clock) * (1.2 if move_input.length() < 0.08 else 0.0)
	move_and_slide()
	z_index = clampi(int(global_position.y), 0, 2000)
	queue_redraw()

func _poly(points: PackedVector2Array, fill: Color, border: Color = OUTLINE, width: float = 2.5) -> void:
	draw_colored_polygon(points, fill)
	var contour := points.duplicate()
	contour.append(points[0])
	draw_polyline(contour, border, width, true)

func _segment(start: Vector2, angle: float, length: float, width: float, color: Color, shoe: bool = false) -> void:
	draw_set_transform(start + Vector2(0, bob), angle, Vector2.ONE)
	draw_rect(Rect2(-width * 0.5, 0, width, length), color, true)
	draw_rect(Rect2(-width * 0.5, 0, width, length), OUTLINE, false, 2.0, true)
	draw_circle(Vector2(0, length - 1), width * 0.43, color)
	if shoe:
		_shape_shoe(Vector2(0, length - 1), width)
	draw_set_transform(Vector2(0, bob), 0.0, Vector2.ONE)

func _shape_shoe(at: Vector2, limb_width: float) -> void:
	var shoe_width := limb_width + 7.0
	var shoe_rect := Rect2(Vector2(-shoe_width * 0.5, 0), Vector2(shoe_width, 10))
	draw_rect(shoe_rect, SHOE, true)
	draw_rect(shoe_rect, OUTLINE, false, 2.0, true)
	draw_line(Vector2(-shoe_width * 0.3, 4), Vector2(shoe_width * 0.3, 4), Color("b7a99b"), 1.6, true)

func _draw() -> void:
	# A soft contact shadow anchors the character to the pavement.
	draw_set_transform(Vector2(0, 5), 0.0, Vector2(1.35, 0.34))
	draw_circle(Vector2.ZERO, 22.0, Color(0.13, 0.17, 0.19, 0.25))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_set_transform(Vector2(0, bob), 0.0, Vector2.ONE)
	var moving := move_input.length() > 0.08
	var stride := sin(walk_clock) if moving else 0.0
	var swing := cos(walk_clock) if moving else 0.0
	var side_sign := -1.0 if facing == "left" else 1.0
	var side_view := facing == "left" or facing == "right"
	var back_view := facing == "up"
	# Rear satchel is visible from rear and side angles.
	if back_view or side_view:
		_draw_satchel(side_sign, back_view)
	# Legs: alternating steps use separated, articulated thigh and shin shapes.
	var leg_swing := stride * 0.34
	if not moving:
		leg_swing = 0.0
	_segment(Vector2(-7, -39), -leg_swing, 27, 10, TROUSERS, false)
	_segment(Vector2(-7, -12) + Vector2(-sin(leg_swing) * 6, 0), leg_swing * 0.72, 17, 9, TROUSERS, true)
	_segment(Vector2(7, -39), leg_swing, 27, 10, TROUSERS, false)
	_segment(Vector2(7, -12) + Vector2(-sin(-leg_swing) * 6, 0), -leg_swing * 0.72, 17, 9, TROUSERS, true)
	# Torso silhouette and layered jacket.
	_poly(PackedVector2Array([Vector2(-15, -57), Vector2(-12, -69), Vector2(-7, -73), Vector2(7, -73), Vector2(13, -68), Vector2(16, -57), Vector2(14, -36), Vector2(9, -31), Vector2(-10, -31), Vector2(-15, -38)]), JACKET)
	_poly(PackedVector2Array([Vector2(-8, -69), Vector2(0, -61), Vector2(8, -69), Vector2(6, -48), Vector2(0, -43), Vector2(-6, -49)]), SHIRT, OUTLINE, 1.8)
	# Jacket seams, collar, zipper and pocket.
	draw_line(Vector2(-13, -61), Vector2(-8, -37), JACKET_LIGHT, 2.0, true)
	draw_line(Vector2(13, -61), Vector2(8, -37), Color("315e68"), 2.0, true)
	draw_line(Vector2(0, -60), Vector2(0, -37), Color("d5c6ae"), 1.5, true)
	_poly(PackedVector2Array([Vector2(-8, -70), Vector2(0, -62), Vector2(-2, -55), Vector2(-11, -66)]), Color("f5eadb"), OUTLINE, 1.5)
	_poly(PackedVector2Array([Vector2(8, -70), Vector2(0, -62), Vector2(2, -55), Vector2(11, -66)]), Color("f5eadb"), OUTLINE, 1.5)
	_outline_pocket()
	# Arms swing opposite the legs. Keep the arm silhouettes outside the torso.
	var arm_a := -swing * 0.24 if moving else 0.06
	var arm_b := swing * 0.24 if moving else -0.06
	_segment(Vector2(-13, -64), arm_a, 24, 8, JACKET, false)
	_segment(Vector2(-13, -40) + Vector2(-sin(arm_a) * 5, 0), -arm_a * 0.55, 10, 7, Color("e6c1a7"), false)
	_segment(Vector2(13, -64), arm_b, 24, 8, JACKET_LIGHT if back_view else JACKET, false)
	_segment(Vector2(13, -40) + Vector2(-sin(arm_b) * 5, 0), -arm_b * 0.55, 10, 7, Color("e6c1a7"), false)
	# Head and neck.
	draw_rect(Rect2(-5, -78, 10, 11), Color("e8bda4"), true)
	if back_view:
		_draw_back_head()
	else:
		_draw_front_head(side_view, side_sign)
	# Small wind/light accents on hair, kept in the same illustration language.
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _outline_pocket() -> void:
	_poly(PackedVector2Array([Vector2(5, -48), Vector2(11, -48), Vector2(10, -41), Vector2(5, -41)]), Color("5f9695"), Color("294952"), 1.2)
	draw_line(Vector2(6, -45), Vector2(10, -45), Color("b7d1c8"), 1.0, true)

func _draw_satchel(side_sign: float, back_view: bool) -> void:
	var sx := -side_sign * 11.0
	_poly(PackedVector2Array([Vector2(sx - 8, -65), Vector2(sx + 9, -64), Vector2(sx + 12, -43), Vector2(sx - 7, -40)]), Color("98694e"), OUTLINE, 2.2)
	draw_line(Vector2(sx - 7, -62), Vector2(sx + 7, -47), Color("d4a47a"), 2.4, true)
	draw_line(Vector2(sx - 7, -44), Vector2(sx + 10, -44), Color("d6a77f"), 2, true)
	if back_view:
		draw_circle(Vector2(sx + 1, -54), 2.4, Color("e7c98a"))

func _draw_back_head() -> void:
	draw_circle(Vector2(0, -91), 21, Color("e4b79f"))
	# Hair cap and tapered back locks.
	_poly(PackedVector2Array([Vector2(-21, -91), Vector2(-18, -108), Vector2(-7, -117), Vector2(8, -116), Vector2(20, -106), Vector2(22, -88), Vector2(15, -79), Vector2(9, -91), Vector2(1, -81), Vector2(-7, -91), Vector2(-15, -80)]), HAIR)
	_poly(PackedVector2Array([Vector2(-16, -85), Vector2(-12, -71), Vector2(-20, -73), Vector2(-23, -86)]), HAIR_LIGHT, OUTLINE, 1.5)
	draw_line(Vector2(-8, -108), Vector2(-1, -113), Color("667586"), 2, true)
	draw_line(Vector2(5, -110), Vector2(12, -105), Color("667586"), 2, true)

func _draw_front_head(side_view: bool, side_sign: float) -> void:
	var head_x := 0.0
	if side_view:
		head_x = side_sign * 3.5
	draw_circle(Vector2(head_x, -91), 20.5, Color("edc6ad"))
	# Hair silhouette behind the face, then fringe strands.
	_poly(PackedVector2Array([Vector2(head_x - 21, -91), Vector2(head_x - 20, -106), Vector2(head_x - 10, -116), Vector2(head_x + 4, -119), Vector2(head_x + 17, -110), Vector2(head_x + 22, -96), Vector2(head_x + 17, -82), Vector2(head_x + 11, -89), Vector2(head_x + 5, -82), Vector2(head_x - 1, -90), Vector2(head_x - 10, -82), Vector2(head_x - 15, -89)]), HAIR)
	_poly(PackedVector2Array([Vector2(head_x - 17, -104), Vector2(head_x - 5, -116), Vector2(head_x + 3, -111), Vector2(head_x - 5, -96)]), HAIR_LIGHT, OUTLINE, 1.5)
	_poly(PackedVector2Array([Vector2(head_x - 3, -115), Vector2(head_x + 11, -115), Vector2(head_x + 7, -98), Vector2(head_x + 1, -91), Vector2(head_x - 4, -102)]), HAIR, OUTLINE, 1.5)
	_poly(PackedVector2Array([Vector2(head_x + 9, -111), Vector2(head_x + 20, -105), Vector2(head_x + 18, -88), Vector2(head_x + 12, -93)]), HAIR_LIGHT, OUTLINE, 1.5)
	# Face features are simplified but expressive; side view shows one eye.
	if side_view:
		var eye_x := head_x + side_sign * 8.0
		draw_line(Vector2(eye_x - 2, -93), Vector2(eye_x + 2, -93), Color("36465a"), 2.4, true)
		draw_circle(Vector2(head_x + side_sign * 12.0, -87), 1.5, Color("c88982"))
		draw_line(Vector2(head_x + side_sign * 6.0, -83), Vector2(head_x + side_sign * 11.0, -82), Color("ad6b6a"), 1.1, true)
	else:
		# Soft eyebrows and eyes.
		draw_line(Vector2(-11, -98), Vector2(-5, -99), Color("5b4a4a"), 1.5, true)
		draw_line(Vector2(5, -99), Vector2(11, -98), Color("5b4a4a"), 1.5, true)
		draw_line(Vector2(-10, -94), Vector2(-5, -93), Color("3b5362"), 2.2, true)
		draw_line(Vector2(5, -93), Vector2(10, -94), Color("3b5362"), 2.2, true)
		draw_circle(Vector2(-5, -93), 1.5, Color("e7f2eb"))
		draw_circle(Vector2(5, -94), 1.5, Color("e7f2eb"))
		draw_line(Vector2(-2, -86), Vector2(1, -85), Color("c58c7c"), 1.0, true)
		draw_line(Vector2(-4, -81), Vector2(4, -81), Color("b36f70"), 1.1, true)
		draw_circle(Vector2(-14, -86), 3.5, Color(0.9137, 0.6392, 0.6275, 0.35))
		draw_circle(Vector2(14, -86), 3.5, Color(0.9137, 0.6392, 0.6275, 0.35))
