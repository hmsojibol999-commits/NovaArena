extends Node2D
class_name TownProp

var kind: String = "shop"
var title: String = ""
var palette: int = 0

const INK := Color("263442")
const CREAM := Color("f7ead7")
const ROSE := Color("e7a9a5")
const TEAL := Color("6b9c9b")
const DEEP := Color("314d5c")
const GOLD := Color("e6bd75")

func configure(p_kind: String, p_title: String = "", p_palette: int = 0) -> void:
	kind = p_kind
	title = p_title
	palette = p_palette
	queue_redraw()

func _draw() -> void:
	match kind:
		"shop": _draw_shop(false)
		"cafe": _draw_shop(true)
		"house": _draw_house()
		"tree": _draw_tree()
		"vending": _draw_vending()
		"lamp": _draw_lamp()
		"planter": _draw_planter()
		"post": _draw_post()
		"bench": _draw_bench()

func _outline_rect(rect: Rect2, fill: Color, outline: Color = INK, width: float = 3.0) -> void:
	draw_rect(rect, fill, true)
	draw_rect(rect, outline, false, width, true)

func _shape(points: PackedVector2Array, fill: Color, outline: Color = INK, width: float = 3.0) -> void:
	draw_colored_polygon(points, fill)
	var closed := points.duplicate()
	closed.append(points[0])
	draw_polyline(closed, outline, width, true)

func _draw_shop(is_cafe: bool) -> void:
	var wall := Color("f2d9bd") if not is_cafe else Color("e9d8c2")
	var roof := Color("4a5a68") if not is_cafe else Color("a65d58")
	var accent := Color("d87978") if not is_cafe else Color("6d9b94")
	# Ground shadow and raised foundation.
	draw_set_transform(Vector2(0, 96), 0.0, Vector2(1.55, 0.28))
	draw_circle(Vector2.ZERO, 130, Color(0.16, 0.22, 0.24, 0.18))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_shape(PackedVector2Array([Vector2(-140, 44), Vector2(140, 44), Vector2(153, 72), Vector2(-127, 72)]), Color("9c9a91"), INK, 3)
	# Main facade, roof and side plane create a little 2.5D volume.
	_shape(PackedVector2Array([Vector2(-128, -94), Vector2(96, -94), Vector2(138, -58), Vector2(138, 52), Vector2(-128, 52)]), wall, INK, 4)
	_shape(PackedVector2Array([Vector2(96, -94), Vector2(138, -58), Vector2(138, 48), Vector2(96, 16)]), Color("d5bca7"), INK, 3)
	_shape(PackedVector2Array([Vector2(-145, -103), Vector2(93, -103), Vector2(151, -60), Vector2(-94, -60)]), roof, INK, 4)
	# Roof seams and edge trim.
	for i in range(5):
		var x := -112.0 + float(i) * 48.0
		draw_line(Vector2(x, -98), Vector2(x + 48, -64), Color(1, 1, 1, 0.18), 2.0, true)
	# Signboard.
	_outline_rect(Rect2(-78, -82, 158, 30), accent, INK, 2)
	var sign := title if title != "" else ("SAKURA MART" if not is_cafe else "MIZU CAFE")
	draw_string(ThemeDB.fallback_font, Vector2(-64, -61), sign, HORIZONTAL_ALIGNMENT_LEFT, 132, 16, Color("fff7e8"))
	# Wide display window with reflected panes.
	_outline_rect(Rect2(-102, -38, 104, 74), Color("8ab3b4"), INK, 3)
	draw_rect(Rect2(-95, -31, 90, 59), Color("b8d9d5"), true)
	draw_line(Vector2(-52, -31), Vector2(-52, 28), Color("fff5df"), 4, true)
	draw_line(Vector2(-95, 2), Vector2(-5, 2), Color("fff5df"), 2, true)
	draw_line(Vector2(-88, -25), Vector2(-64, -25), Color(1, 1, 1, 0.55), 4, true)
	# Door and warm interior glow.
	_outline_rect(Rect2(20, -34, 49, 86), Color("79675e"), INK, 3)
	draw_rect(Rect2(26, -27, 37, 77), Color("f1c98c"), true)
	draw_rect(Rect2(31, -20, 27, 50), Color("9cb9b1"), true)
	draw_circle(Vector2(57, 13), 3.0, GOLD)
	# Fabric awning and stripes.
	_shape(PackedVector2Array([Vector2(-111, -47), Vector2(73, -47), Vector2(92, -16), Vector2(-100, -16)]), accent, INK, 2)
	for i in range(5):
		var xx := -98.0 + float(i) * 37.0
		draw_line(Vector2(xx, -44), Vector2(xx + 15, -18), Color(1, 1, 1, 0.35), 5, true)
	# Potted detail.
	_outline_rect(Rect2(-133, 22, 19, 25), Color("ba7d65"), INK, 2)
	draw_line(Vector2(-123, 22), Vector2(-134, 4), Color("527d65"), 4, true)
	draw_circle(Vector2(-137, 2), 8, Color("729b75"))
	draw_circle(Vector2(-119, 7), 7, Color("8bb184"))

func _draw_house() -> void:
	draw_set_transform(Vector2(0, 78), 0.0, Vector2(1.55, 0.25))
	draw_circle(Vector2.ZERO, 126, Color(0.12, 0.18, 0.19, 0.17))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_shape(PackedVector2Array([Vector2(-131, 35), Vector2(130, 35), Vector2(145, 62), Vector2(-116, 62)]), Color("aaa69b"), INK, 3)
	_shape(PackedVector2Array([Vector2(-120, -65), Vector2(87, -65), Vector2(123, -28), Vector2(123, 42), Vector2(-120, 42)]), Color("f0dfc8"), INK, 4)
	_shape(PackedVector2Array([Vector2(87, -65), Vector2(123, -28), Vector2(123, 40), Vector2(87, 15)]), Color("d2bda7"), INK, 3)
	_shape(PackedVector2Array([Vector2(-142, -70), Vector2(-9, -147), Vector2(139, -70), Vector2(91, -50), Vector2(-98, -50)]), Color("a65d58"), INK, 4)
	for i in range(6):
		var x := -105.0 + float(i) * 40.0
		draw_line(Vector2(x, -71), Vector2(x + 42, -94), Color("e39a83"), 2, true)
	# Sliding doors, window lattice and warm curtain.
	_outline_rect(Rect2(-91, -27, 75, 65), Color("a6c6bf"), INK, 3)
	_outline_rect(Rect2(-83, -19, 59, 50), Color("e9d9bd"), INK, 2)
	for i in range(1, 4):
		draw_line(Vector2(-83 + i * 14, -18), Vector2(-83 + i * 14, 30), Color("697c78"), 2, true)
	draw_line(Vector2(-82, 3), Vector2(-25, 3), Color("697c78"), 2, true)
	_outline_rect(Rect2(13, -26, 67, 68), Color("a7c6c1"), INK, 3)
	draw_rect(Rect2(20, -18, 53, 53), Color("e6b98f"), true)
	draw_line(Vector2(46, -18), Vector2(46, 35), Color("647b79"), 3, true)
	_outline_rect(Rect2(-5, -2, 42, 45), Color("715b52"), INK, 3)
	draw_rect(Rect2(1, 4, 30, 39), Color("9b6c58"), true)
	draw_circle(Vector2(25, 21), 2.5, GOLD)
	# Roof eave and stone step.
	draw_line(Vector2(-130, -66), Vector2(132, -66), Color("f2c8a7"), 7, true)
	draw_line(Vector2(-10, 44), Vector2(65, 44), Color("8f8d84"), 6, true)

func _draw_tree() -> void:
	# Trunk with branch forks.
	_shape(PackedVector2Array([Vector2(-12, 80), Vector2(-4, 5), Vector2(0, -42), Vector2(9, -43), Vector2(7, 10), Vector2(19, 77)]), Color("795646"), INK, 3)
	draw_line(Vector2(2, -8), Vector2(-47, -66), Color("795646"), 9, true)
	draw_line(Vector2(1, -17), Vector2(48, -70), Color("795646"), 9, true)
	var blooms := [Vector2(-47, -76), Vector2(-18, -104), Vector2(20, -108), Vector2(52, -80), Vector2(-2, -60), Vector2(-66, -43), Vector2(63, -42), Vector2(-33, -23), Vector2(36, -24)]
	for i in range(blooms.size()):
		var p: Vector2 = blooms[i]
		var r := 30.0 if i % 3 == 0 else 25.0
		draw_circle(p + Vector2(2, 5), r, Color("cf879a"))
		draw_circle(p, r, Color("f0b8c1"))
		draw_circle(p + Vector2(-8, -8), r * 0.42, Color(1.0, 0.8784, 0.8627, 0.88))
	# Blossom clusters and loose petals.
	for p in [Vector2(-80, -85), Vector2(74, -66), Vector2(-14, -136), Vector2(5, -40)]:
		draw_circle(p, 7, Color("fff0eb"))
	_outline_rect(Rect2(-36, 74, 72, 17), Color("c2b9a7"), INK, 2)

func _draw_vending() -> void:
	draw_set_transform(Vector2(0, 4), -0.04, Vector2.ONE)
	_shape(PackedVector2Array([Vector2(-39, -91), Vector2(33, -91), Vector2(43, -78), Vector2(43, 83), Vector2(-39, 83)]), Color("e9eee7"), INK, 3)
	_outline_rect(Rect2(-30, -77, 62, 100), Color("b6d2cf"), INK, 2)
	_outline_rect(Rect2(-24, -69, 50, 72), Color("d9ece1"), Color("54716f"), 2)
	var colors := [Color("e4a4a0"), Color("edc17f"), Color("94b6ab"), Color("9ba9c8"), Color("e5d4a8"), Color("d58d80")]
	for i in range(6):
		var x := -18.0 + float(i % 3) * 18.0
		var y := -60.0 + float(i / 3) * 28.0
		draw_circle(Vector2(x, y), 7.0, colors[i])
		draw_line(Vector2(x - 4, y - 3), Vector2(x + 3, y - 3), Color(1, 1, 1, 0.7), 2, true)
	_outline_rect(Rect2(-28, 12, 53, 18), Color("526a72"), INK, 2)
	draw_rect(Rect2(-24, 39, 45, 29), Color("d2e2d9"), true)
	draw_circle(Vector2(25, 21), 3, Color("e7c77c"))
	draw_line(Vector2(-28, -84), Vector2(27, -84), Color("d56f72"), 5, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_lamp() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.4, 0.3))
	draw_circle(Vector2.ZERO, 21, Color(0.13, 0.18, 0.17, 0.2))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_line(Vector2(0, 76), Vector2(0, -86), Color("394b56"), 8, true)
	draw_line(Vector2(0, -79), Vector2(22, -92), Color("394b56"), 7, true)
	_shape(PackedVector2Array([Vector2(10, -103), Vector2(36, -103), Vector2(42, -89), Vector2(6, -89)]), Color("374a55"), INK, 2)
	_outline_rect(Rect2(12, -88, 23, 24), Color("f5dba2"), INK, 2)
	draw_line(Vector2(8, -61), Vector2(38, -61), Color("394b56"), 4, true)

func _draw_planter() -> void:
	_shape(PackedVector2Array([Vector2(-30, -4), Vector2(30, -4), Vector2(22, 36), Vector2(-22, 36)]), Color("ba7d68"), INK, 3)
	draw_line(Vector2(-27, -5), Vector2(27, -5), Color("e7b29a"), 7, true)
	for i in range(5):
		var x := -21.0 + float(i) * 10.0
		draw_line(Vector2(x, -8), Vector2(x + (i - 2) * 4.0, -45 - (i % 2) * 10), Color("4f886c"), 4, true)
		draw_circle(Vector2(x + (i - 2) * 4.0, -46 - (i % 2) * 10), 8, Color("82aa78"))
		draw_circle(Vector2(x + (i - 2) * 4.0 - 3, -49), 3, Color("bfd3a4"))

func _draw_post() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.3, 0.3))
	draw_circle(Vector2.ZERO, 17, Color(0.12, 0.16, 0.16, 0.2))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_line(Vector2(0, 78), Vector2(0, -90), Color("554f4b"), 9, true)
	draw_line(Vector2(-28, -58), Vector2(28, -58), Color("554f4b"), 6, true)
	draw_line(Vector2(-20, -89), Vector2(20, -89), Color("554f4b"), 5, true)
	draw_line(Vector2(-25, -58), Vector2(-25, -89), Color("554f4b"), 4, true)
	draw_line(Vector2(25, -58), Vector2(25, -89), Color("554f4b"), 4, true)
	draw_line(Vector2(-40, -99), Vector2(40, -99), Color("554f4b"), 3, true)

func _draw_bench() -> void:
	_shape(PackedVector2Array([Vector2(-45, 7), Vector2(45, 7), Vector2(50, 20), Vector2(-40, 20)]), Color("a96d54"), INK, 3)
	_shape(PackedVector2Array([Vector2(-44, -14), Vector2(44, -14), Vector2(47, 0), Vector2(-41, 0)]), Color("c78b67"), INK, 3)
	draw_line(Vector2(-28, 20), Vector2(-33, 55), INK, 5, true)
	draw_line(Vector2(31, 20), Vector2(35, 55), INK, 5, true)
