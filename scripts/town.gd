extends Node2D
class_name SakuraTown

const PropScript = preload("res://scripts/prop.gd")
const MAP_SIZE := Vector2(1600, 1200)
const ASPHALT := Color("667477")
const ROAD_EDGE := Color("d9d1bb")
const INK := Color("384852")

func _ready() -> void:
	_build_props()
	queue_redraw()

func _build_props() -> void:
	_add_prop("shop", Vector2(320, 300), "SAKURA MART", 0, 370)
	_add_prop("cafe", Vector2(1270, 295), "MIZU CAFE", 0, 370)
	_add_prop("house", Vector2(330, 925), "", 0, 980)
	_add_prop("house", Vector2(1265, 925), "", 1, 980)
	_add_prop("tree", Vector2(560, 815), "", 0, 890)
	_add_prop("tree", Vector2(1060, 390), "", 0, 470)
	_add_prop("vending", Vector2(1000, 680), "", 0, 760)
	_add_prop("lamp", Vector2(575, 600), "", 0, 690)
	_add_prop("lamp", Vector2(1080, 785), "", 0, 850)
	_add_prop("planter", Vector2(515, 525), "", 0, 555)
	_add_prop("planter", Vector2(1115, 525), "", 0, 555)
	_add_prop("planter", Vector2(520, 1035), "", 0, 1070)
	_add_prop("post", Vector2(1440, 700), "", 0, 790)
	_add_prop("bench", Vector2(705, 880), "", 0, 930)

func _add_prop(kind: String, at: Vector2, label: String, pal: int, sorting_y: int) -> void:
	var prop := Node2D.new()
	prop.set_script(PropScript)
	prop.position = at
	prop.z_index = sorting_y
	prop.call("configure", kind, label, pal)
	add_child(prop)

func create_collisions(parent: Node) -> void:
	_add_blocker(parent, Vector2(320, 305), Vector2(300, 260), "Shop")
	_add_blocker(parent, Vector2(1270, 305), Vector2(300, 260), "Cafe")
	_add_blocker(parent, Vector2(330, 925), Vector2(300, 250), "HouseWest")
	_add_blocker(parent, Vector2(1265, 925), Vector2(300, 250), "HouseEast")
	_add_blocker(parent, Vector2(560, 888), Vector2(36, 32), "CherryTree")
	_add_blocker(parent, Vector2(1060, 463), Vector2(36, 32), "CherryTreeNorth")
	_add_blocker(parent, Vector2(575, 676), Vector2(16, 18), "StreetLampWest")
	_add_blocker(parent, Vector2(1080, 861), Vector2(16, 18), "StreetLampEast")
	_add_blocker(parent, Vector2(1000, 680), Vector2(76, 142), "VendingMachine")
	_add_blocker(parent, Vector2(705, 887), Vector2(105, 28), "Bench")
	# Invisible perimeter walls keep the tiny experiment area contained.
	_add_blocker(parent, Vector2(800, -26), Vector2(1700, 50), "NorthBoundary")
	_add_blocker(parent, Vector2(800, 1226), Vector2(1700, 50), "SouthBoundary")
	_add_blocker(parent, Vector2(-26, 600), Vector2(50, 1300), "WestBoundary")
	_add_blocker(parent, Vector2(1626, 600), Vector2(50, 1300), "EastBoundary")

func _add_blocker(parent: Node, at: Vector2, size: Vector2, label: String) -> void:
	var body := StaticBody2D.new()
	body.name = label
	body.position = at
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.add_child(shape)
	parent.add_child(body)

func _draw() -> void:
	# Base neighborhood ground.
	draw_rect(Rect2(-80, -80, 1760, 1360), Color("c8d5c4"), true)
	# Broad sidewalks around the cross-shaped street.
	draw_rect(Rect2(80, 430, 1440, 420), Color("d9d5c7"), true)
	draw_rect(Rect2(655, 120, 300, 1010), Color("d9d5c7"), true)
	# Main asphalt lanes, with rounded-looking edge bands.
	draw_rect(Rect2(90, 500, 1420, 260), ROAD_EDGE, true)
	draw_rect(Rect2(104, 514, 1392, 232), ASPHALT, true)
	draw_rect(Rect2(705, 125, 200, 1010), ROAD_EDGE, true)
	draw_rect(Rect2(719, 140, 172, 980), ASPHALT, true)
	# Sidewalk tiles and small stone joints.
	for x in range(110, 1500, 64):
		draw_line(Vector2(x, 455), Vector2(x, 495), Color("c1bbaa"), 2, true)
		draw_line(Vector2(x, 765), Vector2(x, 805), Color("c1bbaa"), 2, true)
	for y in range(160, 1120, 62):
		draw_line(Vector2(660, y), Vector2(700, y), Color("c1bbaa"), 2, true)
		draw_line(Vector2(900, y), Vector2(944, y), Color("c1bbaa"), 2, true)
	# Asphalt grain: deterministic short strokes.
	for i in range(88):
		var px := float((i * 173 + 71) % 1380) + 110.0
		var py := float((i * 97 + 31) % 220) + 520.0
		draw_line(Vector2(px, py), Vector2(px + 7, py + 1), Color(0.88, 0.91, 0.87, 0.11), 1.5, true)
	for i in range(42):
		var px := float((i * 71 + 12) % 150) + 730.0
		var py := float((i * 149 + 20) % 950) + 150.0
		draw_line(Vector2(px, py), Vector2(px + 1, py + 8), Color(0.9, 0.92, 0.87, 0.1), 1.3, true)
	# Center road dashes and a small crosswalk.
	for x in range(190, 690, 90):
		draw_line(Vector2(x, 630), Vector2(x + 42, 630), Color("e9dfbd"), 5, true)
	for x in range(950, 1420, 90):
		draw_line(Vector2(x, 630), Vector2(x + 42, 630), Color("e9dfbd"), 5, true)
	for i in range(7):
		var y := 548.0 + float(i) * 27.0
		draw_rect(Rect2(736, y, 135, 13), Color("e5dec8"), true)
	# Kerbs / curb highlights.
	draw_line(Vector2(105, 500), Vector2(1495, 500), Color("f5eee0"), 4, true)
	draw_line(Vector2(105, 760), Vector2(1495, 760), Color("f5eee0"), 4, true)
	draw_line(Vector2(705, 140), Vector2(705, 1120), Color("f5eee0"), 4, true)
	draw_line(Vector2(895, 140), Vector2(895, 1120), Color("f5eee0"), 4, true)
	# Courtyard garden patches.
	_draw_garden_patch(Rect2(105, 120, 470, 280))
	_draw_garden_patch(Rect2(1040, 120, 440, 280))
	_draw_garden_patch(Rect2(95, 880, 480, 235))
	_draw_garden_patch(Rect2(1030, 880, 460, 235))
	# Narrow footpath links from the street toward the properties.
	draw_rect(Rect2(420, 380, 100, 120), Color("e4dfd1"), true)
	draw_rect(Rect2(1110, 380, 100, 120), Color("e4dfd1"), true)
	draw_rect(Rect2(420, 760, 100, 110), Color("e4dfd1"), true)
	draw_rect(Rect2(1110, 760, 100, 110), Color("e4dfd1"), true)
	# Small patches of fallen sakura petals on the street and sidewalk.
	for i in range(28):
		var x := float((i * 113 + 47) % 1320) + 140.0
		var y := float((i * 61 + 22) % 340) + 450.0
		if (i % 3) != 0:
			draw_circle(Vector2(x, y), 2.2, Color(0.9137, 0.6824, 0.7059, 0.62))
	# Distant boundary foliage softens the edges.
	for x in range(120, 1500, 82):
		draw_circle(Vector2(x, 95 + (x % 3) * 8), 18, Color("8fac8c"))
		draw_circle(Vector2(x + 12, 94 + (x % 4) * 5), 13, Color("a8bf9a"))

func _draw_garden_patch(rect: Rect2) -> void:
	draw_rect(rect, Color("b5c4a6"), true)
	draw_rect(rect, Color("95af8f"), false, 3, true)
	for i in range(22):
		var px := rect.position.x + 16 + float((i * 43) % int(rect.size.x - 32))
		var py := rect.position.y + 16 + float((i * 29) % int(rect.size.y - 32))
		draw_circle(Vector2(px, py), 2.5, Color(0.8784, 0.8941, 0.7608, 0.65))
