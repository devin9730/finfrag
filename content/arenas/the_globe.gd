# The Globe: a Christmas village inside a snow globe that stands in somebody's living room. A great tree with three
# rings of branches to stand on is in the middle, houses with open doors stand round it, and over everything is glass.
# The snow is 66 metres across. Every roof can be climbed, since roofs are steps with snow on them.
class_name ArenaTheGlobe
extends RefCounted

const R := 33.0
const MID := 4.0 # the glass ball's middle is this high
const BALL := 33.6
const RINGS := [[3.2, 5.0, 3.3], [6.8, 3.8, 2.2], [10.4, 2.5, 0.0]] # of the tree: height, radius, and how far the next cone reaches
# houses: x0, z0, x1, z1, height of the walls, does the roof run along x, walls, tiles, doors and windows by side
const HOUSES := [
	["bakery", -22.5, -6.0, -13.5, 3.0, 3.6, false, "#9a5a30", 21, "#d8556a"],
	["toys", 13.5, -8.0, 24.5, 4.0, 5.4, false, "#b5423a", 21, "#3d8a66"],
	["church", -5.0, -29.0, 5.0, -16.0, 5.0, false, "#c9c2b8", 15, "#56688f"],
	["ne", 10.5, -22.0, 19.5, -14.0, 3.6, true, "#d9c48f", 7, "#b04a3c"],
	["nw", -19.5, -22.0, -10.5, -14.0, 3.6, true, "#8fb0c4", 3, "#4a5f96"],
	["inn", -21.0, 9.5, -10.5, 19.0, 3.8, true, "#c98d4d", 3, "#a83c34"],
	["post", -6.0, 19.0, 3.0, 27.0, 3.6, true, "#b8504a", 21, "#5a7a50"],
]


static func build_the_globe(k):
	var snow = J.mat("#eef4ff", 20.0)
	var ice = J.mat("#8fcbe8", 20.0)
	var cobble = J.mat("#8d8a94", 15.0)
	var wood = J.mat("#8a5a34", 3.0)
	k.tall = 18.0
	k.lim = 30.0

	# the ground is a round plate made of strips, with a frozen pond half a metre lower
	for i in 33:
		var z := -33.0 + i * 2.0
		var x := sqrt(maxf(0.0, R * R - (z + 1) * (z + 1))) + 1.2
		if z >= 9.0 and z < 19.0:
			k.b(-x, -2, z, 8, 0, z + 2, snow)
			k.b(20, -2, z, x, 0, z + 2, snow)
		else:
			k.b(-x, -2, z, x, 0, z + 2, snow)
	k.b(8, -2, 9, 20, -0.5, 19, ice)
	for q in [[-9.5, -8.0, 9.5, 8.0], [-2.0, 8.0, 2.0, 19.0], [-13.5, -2.4, -9.5, 0.4], [9.5, -3.0, 13.5, 0.6], [-1.8, -11.0, 1.8, -8.0]]:
		k.b(q[0], -0.1, q[1], q[2], 0.03, q[3], cobble, 1)

	# the glass: rows of boxes nobody sees, narrower the higher they are
	var low := -4.0
	for high in [9.0, 15.0, 20.0, 25.0, 30.0, 34.0]:
		var up: float = high - MID
		var r := sqrt(BALL * BALL - up * up)
		var n := ceili(r * 0.72 / 1.5)
		for i in n:
			for s in [-1.0, 1.0]:
				var a: float = i * 1.5
				var out := sqrt(maxf(0, r * r - (a + 0.75) * (a + 0.75)))
				for t in [-1.0, 1.0]:
					k.b(t * out, low, s * a, t * 40, high, s * (a + 1.5), null)
					k.b(s * a, low, t * out, s * (a + 1.5), high, t * 40, null)
		low = high
	k.b(-40, 34, -40, 40, 36, 40, null)

	# the tree: three rings of branches round a trunk
	k.drum(0, 0, 1.0, 0, 10.4)
	for i in 3:
		var q: Array = RINGS[i]
		k.drum(0, 0, q[1], q[0] - 0.5, q[0])
		if q[2] > 0:
			k.drum(0, 0, q[2], q[0], RINGS[i + 1][0])
	k.body(-0.14, 10.4, -0.14, 0.14, 13.5, 0.14)
	k.pad([9.6, 0.0, 5.4], [3.6, 3.2, 2.0])
	k.pad([-9.6, 0.0, -5.4], [-3.6, 3.2, -2.0])
	k.pad([0.0, 3.2, 4.45], [0.0, 6.8, 2.95])
	k.pad([0.0, 3.2, -4.45], [0.0, 6.8, -2.95])
	k.pad([3.3, 6.8, 0.0], [1.4, 10.4, 0.0])
	k.pad([-3.3, 6.8, 0.0], [-1.4, 10.4, 0.0])

	for h in HOUSES:
		_house(k, h)
	# the toy workshop has a loft with a stair, and a workbench
	k.b(13.9, 2.7, -7.6, 16.5, 3.0, 3.6, wood)
	for i in 6:
		k.b(16.5 + (5 - i) * 0.8, 0, 1.6, 17.3 + (5 - i) * 0.8, 0.5 * (i + 1), 3.6, wood)
	k.b(20.5, 0, -6.2, 23.3, 1.0, -5.0, wood)
	# the inn: a bar and two tables
	k.b(-19.0, 0, 16.2, -14.0, 1.1, 16.9, wood)
	k.drum(-13.0, 12.0, 0.6, 0, 0.85)
	k.drum(-18.5, 12.6, 0.6, 0, 0.85)
	k.b(-21.6 + 1.0, 0, -4.6, -20.0, 1.0, 1.2, wood) # the baker's counter
	for i in 3: # benches in the church, and the altar
		for s in [-1.0, 1.0]:
			k.b(s * 1.4, 0, -18.8 - i * 2.4, s * 3.9, 0.5, -18.2 - i * 2.4, wood)
	k.b(-1.6, 0, -27.6, 1.6, 1.0, -26.6, J.mat("#e8dcc0", 15.0))
	k.b(-4.6, 0, 24.2, -1.0, 1.0, 25.0, wood) # letters are sorted here

	# the church tower. The bells hang where the wind gets in
	var stone = J.mat("#c9c2b8", 15.0)
	k.wall(true, -2.8, 2.8, -11.0, -10.6, 0, 9.0, stone, [[0.0, 1.2, 0.0, 3.0]])
	k.wall(true, -2.8, 2.8, -16.0, -15.6, 5.0, 9.0, stone)
	k.wall(false, -15.6, -11.0, -2.8, -2.4, 0, 9.0, stone, [[-13.5, 1.0, 0.0, 2.8]])
	k.wall(false, -15.6, -11.0, 2.4, 2.8, 0, 9.0, stone, [[-13.5, 1.0, 0.0, 2.8]])
	k.b(-2.8, 9.0, -16.0, 2.8, 9.5, -10.6, wood)
	for x in [-2.8, 2.1]:
		for z in [-16.0, -11.3]:
			k.b(x, 9.5, z, x + 0.7, 13.4, z + 0.7, stone)
	k.b(-3.1, 13.4, -16.3, 3.1, 13.9, -10.3, stone)
	k.b(-2.4, 13.9, -15.6, 2.4, 14.4, -11.0, snow)
	k.pad([8.9, 0.0, -12.4], [1.2, 9.5, -13.2])
	k.pad([-8.9, 0.0, -12.4], [-1.2, 9.5, -13.2])

	# the bridge over the pond
	for i in 6:
		var y: float = [0.5, 1.0, 1.5, 1.5, 1.0, 0.5][i]
		k.b(8 + i * 2.0, y - 0.35, 13.0, 10 + i * 2.0, y, 15.4, wood)
	# market stalls, with roofs to jump on
	for q in [[-8.6, 9.6, "#c8372d"], [5.0, 9.2, "#2f7d4f"], [4.4, -12.6, "#2f7d4f"], [-26.6, 5.2, "#c8372d"]]:
		k.b(q[0], 0, q[1], q[0] + 3.0, 1.0, q[1] + 0.8, wood)
		k.b(q[0] - 0.2, 2.5, q[1] - 0.5, q[0] + 3.2, 2.72, q[1] + 1.9, J.mat(q[2], 3.0))
		k.b(q[0] - 0.3, 2.72, q[1] - 0.6, q[0] + 3.3, 2.88, q[1] + 2.0, snow)
	# presents, a snowman, a toy train, walls of a snowball fight and logs
	for q in GIFTS:
		k.body(q[0] - q[3], 0, q[1] - q[3], q[0] + q[3], q[2], q[1] + q[3])
	k.drum(-8.0, 14.6, 1.05, 0, 2.9)
	for q in [[9.2, 12.0, 2.3], [5.6, 8.6, 1.5], [2.0, 5.0, 1.5]]:
		k.body(27.4, 0, q[0], 29.4, q[2], q[1])
	for q in [[-29.0, -8.0, -25.5, -7.2], [-25.5, -8.0, -24.7, -4.5], [22.0, -14.0, 22.8, -10.0], [22.8, -10.8, 26.0, -10.0], [6.0, 24.0, 10.5, 24.8], [-27.0, 14.0, -26.2, 18.0], [-9.5, 23.0, -8.7, 26.0]]:
		k.b(q[0], 0, q[1], q[2], 1.2, q[3], snow)
	k.body(20.8, 0, 6.4, 24.0, 1.0, 7.8)
	# up to the roofs
	k.pad([-10.6, 0.0, 6.6], [-15.8, 7.4, 13.8])
	k.pad([11.8, 0.0, -10.8], [15.0, 6.6, -17.2])
	k.pad([-11.8, 0.0, -10.8], [-15.0, 6.6, -17.2])
	k.pad([27.8, 0.0, -3.0], [19.4, 9.4, -2.8])
	k.pad([-25.6, 0.0, 0.8], [-18.0, 7.1, -1.2])

	var warm := [1.25, 0.85, 0.42]
	for q in [[-18.0, 2.9, -1.5], [20.5, 3.8, -2.5], [16.0, 2.1, -4.0], [15.0, 2.9, -18.0], [-15.0, 2.9, -18.0], [-15.8, 3.1, 14.2], [-1.5, 2.9, 23.0], [0.0, 3.6, -20.0], [0.0, 3.6, -26.0]]:
		k.l(q, warm, 9.5)
	k.l([0.0, 4.0, -13.3], warm, 6.0)
	k.l([0.0, 12.4, -13.3], [1.1, 0.8, 0.5], 9.0)
	for q in LAMPS:
		k.l([q[0], 3.3, q[1]], [1.1, 0.78, 0.4], 9.0)
	for i in 6: # the tree lights up the square
		var a := i * TAU / 6
		k.l([cos(a) * 6.4, 2.2 + 1.8 * (i % 2), sin(a) * 6.4], [[1.0, 0.35, 0.3], [0.4, 0.9, 0.45], [1.0, 0.75, 0.3]][i % 3], 8.0)
	k.l([1.8, 12.8, 1.8], [1.3, 1.1, 0.6], 10.0)
	k.l([14.0, 0.6, 14.2], [0.35, 0.75, 1.0], 9.0)

	k.i("frenzy", [0.0, 10.4, 1.5])
	for q in [["w6", 0.0, 9.5, -14.4], ["s100", 0.0, 0.0, -24.6], ["h100", 15.0, 3.0, -3.0], ["w4", 21.8, 0.0, -2.0], ["w4", -17.0, 0.0, -1.6], ["w5", -16.0, 0.0, 14.0],
			["w5", 15.0, 0.0, -18.6], ["w7", 14.0, 1.5, 14.2], ["w3", -15.0, 0.0, -18.4], ["w3", 0.6, 0.0, 22.2], ["w2", 9.0, 0.0, -5.6], ["w2", -9.0, 0.0, 5.6], ["w2", 25.2, 0.0, 10.4],
			["s50", 17.0, -0.5, 17.0], ["s50", -27.4, 0.0, -5.0], ["s50", -14.6, 0.0, -11.0], ["h50", 0.0, 0.0, -13.3], ["h50", 11.0, 0.0, 22.6], ["h50", -23.4, 0.0, 9.0], ["h50", 24.4, 0.0, -12.6],
			["a4", -12.4, 0.0, 17.4], ["a4", 26.2, 0.0, -6.0], ["a5", 7.4, 0.0, -20.0], ["a6", 4.4, 3.2, 0.6], ["a7", 10.0, -0.5, 11.0], ["a3", -7.6, 0.0, -20.0], ["a2", 0.0, 0.0, 12.6], ["a1", 5.2, 0.0, 16.4]]:
		k.i(q[0], [q[1], q[2], q[3]])
	for i in 3:
		k.i("h25", [-3.0 + i * 1.6, 0.0, 7.0])
		k.i("s5", [-4.4, 3.2, -0.8 + i * 0.8])
		k.i("s5", [11.0, 0.0, -2.2 + i * 0.9 - 0.0])
		k.i("h25", [-24.6, 0.0, -14.0 + i * 1.6])
		k.i("s5", [9.0 + i * 5.0, [0.5, 1.5, 0.5][i], 14.2])
	for q in [[7.0, -7.0], [-7.0, 7.0], [0.0, 17.0], [-24.0, -11.0], [24.0, -17.0], [25.0, 8.0], [-24.0, 21.0], [8.0, -26.0], [-8.4, -26.0], [22.0, 21.0], [-29.0, 2.0], [28.5, -4.0], [6.0, 27.5]]:
		k.s(q[0], 0.0, q[1])
	k.s(-18.0, 0.0, 2.0)
	k.s(3.0, 0.0, -17.2)
	k.menu = [[-10.5, 2.6, 11.0], -0.72]
	k.deco = _things
	k.glass = _panes


const LAMPS := [[8.6, 8.8], [-10.4, -7.8], [10.4, -7.8], [-3.4, 16.4], [-23.6, 5.0], [23.0, 9.6], [6.6, -15.2], [-8.6, -23.6], [23.8, -21.0], [7.0, 21.0], [-23.0, -12.4]]
const GIFTS := [[5.6, 5.4, 1.6, 0.8, "#c8283c", "#ffd45a"], [7.2, 4.2, 1.0, 0.5, "#2c6fbf", "#f4f4f0"], [-5.8, 5.0, 2.1, 0.95, "#2c8a4c", "#e8403c"], [-6.6, -2.8, 1.3, 0.65, "#7b3fa8", "#ffd45a"],
	[5.4, -5.8, 1.9, 0.9, "#e0a52c", "#b32232"], [6.6, -4.0, 0.95, 0.48, "#e25a94", "#ffffff"], [-4.6, -6.6, 1.0, 0.5, "#2aa3a8", "#ffd45a"]]


# four walls with ways through, and a roof of steps
static func _house(k, h: Array) -> void:
	var x0: float = h[1]
	var z0: float = h[2]
	var x1: float = h[3]
	var z1: float = h[4]
	var top: float = h[5]
	var m = J.mat(h[7], h[8])
	var tiles = J.mat(h[9], 2.0)
	var snow = J.mat("#eef4ff", 20.0)
	var planks = J.mat("#7d5232", 3.0)
	k.b(x0, -0.1, z0, x1, 0.02, z1, planks if h[0] != "church" else J.mat("#a89a8c", 15.0), 1)
	var mx := roundf((x0 + x1) / 3.0) * 1.5
	var mz := roundf((z0 + z1) / 3.0) * 1.5
	var win := func(c: float) -> Array: return [c, 0.75, 1.0, 2.3]
	var door := func(c: float) -> Array: return [c, 1.0, 0.0, 2.7]
	var n := []
	var s := []
	var w := []
	var e := []
	match h[0]:
		"bakery":
			e = [win.call(mz - 3.0), door.call(mz), win.call(mz + 3.0)]
			n = [win.call(mx - 1.5), door.call(mx + 1.5)]
			s = [door.call(mx - 1.5), win.call(mx + 1.5)]
		"toys":
			w = [win.call(mz - 3.6), door.call(mz), win.call(mz + 3.2)]
			n = [door.call(mx + 3.0)]
			s = [win.call(mx - 3.0)]
			e = [door.call(mz - 1.5)]
		"church":
			s = [[0.0, 1.4, 0.0, 3.2]]
			w = [win.call(mz - 3.6), door.call(mz), win.call(mz + 3.6)]
			e = w
		"ne":
			s = [door.call(mx - 1.5), win.call(mx + 2.0)]
			w = [win.call(mz)]
			n = [win.call(mx - 2.0), door.call(mx + 1.5)]
		"nw":
			s = [win.call(mx - 2.0), door.call(mx + 1.5)]
			e = [win.call(mz)]
			n = [door.call(mx - 1.5), win.call(mx + 2.0)]
		"inn":
			n = [win.call(mx - 3.0), door.call(mx), win.call(mx + 3.0)]
			e = [door.call(mz)]
			w = [win.call(mz)]
			s = [win.call(mx - 2.0), door.call(mx + 3.0)]
		"post":
			n = [win.call(mx - 2.6), door.call(mx), win.call(mx + 2.6)]
			e = [door.call(mz)]
			w = [win.call(mz)]
	k.wall(true, x0, x1, z0, z0 + 0.4, 0, top, m, n)
	k.wall(true, x0, x1, z1 - 0.4, z1, 0, top, m, s)
	k.wall(false, z0 + 0.4, z1 - 0.4, x0, x0 + 0.4, 0, top, m, w)
	k.wall(false, z0 + 0.4, z1 - 0.4, x1 - 0.4, x1, 0, top, m, e)
	var half: float = ((z1 - z0) if h[6] else (x1 - x0)) / 2 + 0.6
	var steps := int(half / 0.72)
	for i in steps:
		var a: float = i * 0.72 - 0.6
		for q in [[0.0, 0.34, tiles, 0.0], [0.34, 0.5, snow, 0.03]]:
			var y: float = top + i * 0.5
			if h[6]:
				k.b(x0 - 0.6 - q[3], y + q[0], z0 + a - q[3], x1 + 0.6 + q[3], y + q[1], z1 - a + q[3], q[2])
			else:
				k.b(x0 + a - q[3], y + q[0], z0 - 0.6 - q[3], x1 - a + q[3], y + q[1], z1 + 0.6 + q[3], q[2])


static func _panes(m: MB) -> void:
	for i in 13:
		var a := lerpf(-0.12, PI / 2, i / 13.0)
		var b := lerpf(-0.12, PI / 2, (i + 1) / 13.0)
		for j in 40:
			var p := j * TAU / 40
			var q := (j + 1) * TAU / 40
			var at := func(u: float, w: float) -> Array: return [cos(u) * cos(w) * 34.2, MID + sin(u) * 34.2, cos(u) * sin(w) * 34.2]
			# a window and a lamp of the room are mirrored in the glass
			var shine := i in [4, 5, 6] and j in [5, 6, 8, 9] or i in [7, 8] and j in [24, 25]
			var c := [0.95, 1.0, 1.1] if shine else [0.16, 0.24, 0.36]
			m.fin([at.call(a, p), at.call(a, q), at.call(b, q), at.call(b, p)], c)


static func _things(m: MB) -> void:
	var white := J.hex("#f4f8ff")
	var gold := J.hex("#e0ac3c")
	_tree(m, gold)
	# the snow rises where it meets the glass, and the globe stands on a wooden foot
	for i in 48:
		var a := i * TAU / 48
		var b := (i + 1) * TAU / 48
		m.fin([[cos(a) * 31.6, 0.0, sin(a) * 31.6], [cos(b) * 31.6, 0.0, sin(b) * 31.6], [cos(b) * 34.0, 1.5, sin(b) * 34.0], [cos(a) * 34.0, 1.5, sin(a) * 34.0]], white)
		m.fin([[cos(a) * 34.0, 0.2, sin(a) * 34.0], [cos(b) * 34.0, 0.2, sin(b) * 34.0], [cos(b) * 37.5, -1.0, sin(b) * 37.5], [cos(a) * 37.5, -1.0, sin(a) * 37.5]], gold)
		m.fin([[cos(a) * 37.5, -1.0, sin(a) * 37.5], [cos(b) * 37.5, -1.0, sin(b) * 37.5], [cos(b) * 43.0, -12.0, sin(b) * 43.0], [cos(a) * 43.0, -12.0, sin(a) * 43.0]], J.hex("#5a2f1c") if i % 2 else J.hex("#643622"))
	for h in HOUSES:
		_dress(m, h, white)
	for q in LAMPS:
		var dark := J.hex("#26323a")
		m.cone([q[0], 0, q[1]], [q[0], 0.4, q[1]], 0.2, 0.1, dark, 8)
		m.cone([q[0], 0.4, q[1]], [q[0], 2.9, q[1]], 0.06, 0.05, dark, 8)
		m.box([q[0] - 0.17, 2.95, q[1] - 0.17], [q[0] + 0.17, 3.4, q[1] + 0.17], [1.0, 0.82, 0.45], 1.0)
		m.cone([q[0], 3.4, q[1]], [q[0], 3.72, q[1]], 0.32, 0.03, white, 8)
		J.torus(m, [q[0], 2.5, q[1]], 0.24, 0.07, J.hex("#2c7a45"), [1.0, 0.0, 1.0])
		m.ball([q[0], 2.27, q[1]], 0.09, J.hex("#e03030"), 5, 7)
	for q in GIFTS:
		var c := J.hex(q[4])
		var r := J.hex(q[5])
		var x: float = q[0]
		var z: float = q[1]
		var h: float = q[2]
		var s: float = q[3]
		m.box([x - s, 0, z - s], [x + s, h, z + s], c)
		m.box([x - s - 0.03, h * 0.84, z - s - 0.03], [x + s + 0.03, h + 0.02, z + s + 0.03], J.mix(c, J.WHITE, 0.15))
		m.box([x - s * 0.16, 0, z - s - 0.05], [x + s * 0.16, h + 0.04, z + s + 0.05], r)
		m.box([x - s - 0.05, 0, z - s * 0.16], [x + s + 0.05, h + 0.04, z + s * 0.16], r)
		for t in [-1.0, 1.0]:
			J.torus(m, [x + t * s * 0.3, h + s * 0.24, z], s * 0.28, s * 0.08, r, [0.0, 0.2, 1.0])
	_snowman(m, white)
	_train(m, white)
	_market(m, white)
	# wires with lamps from the tree to the roofs
	for q in [[-13.4, 4.6, -1.5], [13.4, 5.2, -2.0], [-2.8, 7.0, -10.7], [2.8, 7.0, -10.7], [-12.0, 4.6, 9.6], [-1.5, 4.6, 19.0], [10.6, 4.6, -14.0], [-10.6, 4.6, -14.0], [8.6, 3.6, 8.8]]:
		var l := Vector2(q[0], q[2]).normalized() * 3.7
		Neon.garland(m, [l.x, 6.6, l.y], q, 1.1, 15)
	# firs round the edge
	for i in 26:
		var a := i * TAU / 26 + 0.1 * sin(i * 5.0)
		var r := 30.2 + 1.2 * sin(i * 3.7)
		var x := cos(a) * r
		var z := sin(a) * r
		if x > 25 and z > -1 and z < 14 or absf(z + 29) < 3 and absf(x) < 7:
			continue
		_fir(m, x, z, 2.6 + 1.3 * absf(sin(i * 2.3)), white)
	# icicles of the bridge, and its rails
	for z in [13.05, 15.35]:
		var last := []
		for i in 7:
			var p := [8.0 + i * 2.0, [0.9, 1.6, 2.2, 2.45, 2.2, 1.6, 0.9][i], z]
			m.cone([p[0], p[1] - 1.0, z], p, 0.06, 0.06, J.hex("#6d452a"), 6)
			m.ball([p[0], p[1] + 0.06, z], 0.12, white, 5, 7)
			if not last.is_empty():
				m.cone(last, p, 0.05, 0.05, J.hex("#6d452a"), 6)
			last = p
	# two skates somebody forgot, and lines they left on the ice
	for i in 5:
		J.torus(m, [11.0 + i * 1.7, -0.5, 17.0 - (i % 3) * 2.6], 0.9 + 0.3 * (i % 2), 0.012, J.WHITE, [0.0, 1.0, 0.0])
	m.cone([22.4, 0.5, 6.4], [22.4, 0.5, 7.8], 0.5, 0.5, J.hex("#6d452a"), 12)
	for x in [21.3, 23.4]:
		m.cone([x, 0.5, 6.4], [x, 0.5, 7.8], 0.5, 0.5, J.hex("#7d5232"), 12, 0.0)
	m.cone([22.4, 0.98, 6.4], [22.4, 0.98, 7.8], 0.28, 0.28, white, 8)


static func _fir(m: MB, x: float, z: float, h: float, white: Array) -> void:
	m.cone([x, 0, z], [x, h * 0.3, z], h * 0.07, h * 0.06, J.hex("#5b3a22"), 6)
	for i in 3:
		var y := h * (0.18 + i * 0.25)
		var r := h * (0.36 - i * 0.09)
		m.cone([x, y, z], [x, y + h * 0.36, z], r, 0.02, J.hex("#1f5a3a") if i % 2 else J.hex("#276a44"), 9)
		m.cone([x, y + h * 0.13, z], [x, y + h * 0.37, z], r * 0.68, 0.02, white, 9)


static func _tree(m: MB, gold: Array) -> void:
	var green := J.hex("#1d6b3c")
	var light := J.hex("#2f9152")
	m.cone([0, 0, 0], [0, 3.2, 0], 1.15, 0.9, J.hex("#5b3a22"), 12)
	for i in 3:
		var y: float = RINGS[i][0]
		var r: float = RINGS[i][1]
		var up: float = RINGS[i][2]
		var n := 22 - i * 5
		# branches hang down round the edge, and the ring itself is flat enough to stand on
		m.cone([0, y - 0.55, 0], [0, y, 0], r * 0.96, r, light, 24)
		for j in n:
			var a := j * TAU / n
			var d := [cos(a), sin(a)]
			for t in 2:
				var w := 0.62 - t * 0.12
				var o := r * (0.98 - t * 0.3)
				var low := y - 0.95 - 0.35 * t - 0.25 * sin(j * 2.6)
				m.fin([[d[0] * o - d[1] * w, y - 0.05 - t * 0.4, d[1] * o + d[0] * w], [d[0] * (o + 0.55), low, d[1] * (o + 0.55)], [d[0] * o + d[1] * w, y - 0.05 - t * 0.4, d[1] * o - d[0] * w]], green if (j + t) % 2 else light, J.hex("#4fae6a"))
			if j % 2 == i % 2:
				var c: Array = [[1.0, 0.25, 0.2], [1.0, 0.8, 0.3], [0.35, 0.65, 1.0], [1.0, 0.45, 0.8]][(j / 2) % 4]
				m.ball([d[0] * (r + 0.42), y - 1.1, d[1] * (r + 0.42)], 0.26, c, 7, 11, 0.45)
			else:
				m.ball([d[0] * (r + 0.1), y - 0.12, d[1] * (r + 0.1)], 0.11, [1.0, 0.85, 0.5], 5, 7, 1.0)
		if up > 0:
			var next: float = RINGS[i + 1][0]
			m.cone([0, y, 0], [0, next - 0.5, 0], up, up * 0.62, green, 20, 0.0, light)
			for j in 30: # candles go round and round
				var t := j / 30.0
				var a := t * TAU * 1.5 + i
				var q := lerpf(up, up * 0.62, t) + 0.06
				m.ball([cos(a) * q, y + 0.3 + t * (next - y - 1.2), sin(a) * q], 0.085, [[1.0, 0.85, 0.5], [1.0, 0.35, 0.3], [0.4, 0.9, 1.0]][j % 3], 4, 6, 1.0)
	m.cone([0, 10.4, 0], [0, 12.6, 0], 0.85, 0.05, green, 14, 0.0, light)
	for s in [0.0, 1.0]: # the star
		var p := []
		for i in 10:
			var a := i * TAU / 10 + PI / 2
			var q := 1.05 if i % 2 == 0 else 0.44
			p.append([cos(a) * q * (1 - s), 13.5 + sin(a) * q, cos(a) * q * s])
		for i in 10:
			for z in [-0.22, 0.22]:
				m.tri([z * s, 13.5, z * (1 - s)], p[i], p[(i + 1) % 10], [1.0, 0.85, 0.35], null, null, 0.8)
	J.torus(m, [0, 13.5, 0], 1.3, 0.035, gold, [0.3, 1.0, 0.2])


# window frames, icicles, a chimney and what is inside
static func _dress(m: MB, h: Array, white: Array) -> void:
	var x0: float = h[1]
	var z0: float = h[2]
	var x1: float = h[3]
	var z1: float = h[4]
	var top: float = h[5]
	var n := int((x1 - x0) / 0.5)
	for i in n:
		for z in [z0 - 0.58, z1 + 0.58]:
			var l := 0.16 + 0.34 * absf(sin(i * 2.7 + z))
			m.cone([x0 + i * 0.5, top, z], [x0 + i * 0.5, top - l, z], 0.05, 0.004, J.hex("#cfeaff"), 5, 0.15)
	Neon.garland(m, [x0 - 0.5, top - 0.05, z0 - 0.62], [x1 + 0.5, top - 0.05, z0 - 0.62], 0.0, 18, 0.07)
	Neon.garland(m, [x0 - 0.5, top - 0.05, z1 + 0.62], [x1 + 0.5, top - 0.05, z1 + 0.62], 0.0, 18, 0.07)
	var mid := [(x0 + x1) / 2, (z0 + z1) / 2]
	var red := J.hex("#c22e2e")
	var brick := J.hex("#8a3c30")
	match h[0]:
		"bakery":
			# icing along the walls and sweets on it
			for z in [z0 - 0.03, z1 + 0.03]:
				for i in 16:
					m.ball([x0 + 0.3 + i * 0.56, top - 0.25 - 0.18 * absf(sin(i * 1.7)), z], [0.3, 0.26, 0.1], white, 5, 8)
			for i in 8:
				m.ball([x1 + 0.04, 0.35, z0 + 0.8 + i * 1.05], [0.08, 0.2, 0.2], [[0.9, 0.2, 0.3], [0.3, 0.75, 0.4], [1.0, 0.75, 0.2]][i % 3], 5, 9)
			for z in [mid[1] - 1.5, mid[1] + 1.2]: # canes at the door
				_cane(m, [x1 + 0.4, 0, z], 2.6, red)
			Neon.sign(m, "BAKERY", [x1 + 0.7, top + 0.35, mid[1]], [0, 0, -1], 0.7, [1.0, 0.7, 0.35])
			for i in 5:
				m.ball([-20.5, 1.12, -4.0 + i * 1.1], [0.3, 0.16, 0.22], J.hex("#c98a46"), 5, 9)
		"toys":
			Neon.sign(m, "TOYS", [x0 - 0.7, top + 0.4, mid[1]], [0, 0, 1], 0.9, [0.45, 1.0, 0.5])
			for i in 6: # toys on the bench and the loft
				m.box([20.7 + i * 0.42, 1.0, -5.9], [21.0 + i * 0.42, 1.3 + 0.1 * (i % 3), -5.5], [[0.9, 0.25, 0.2], [0.25, 0.5, 0.9], [1.0, 0.8, 0.25]][i % 3])
			m.ball([15.0, 3.45, 2.6], 0.45, J.hex("#e0483c"), 8, 13)
			for i in 3:
				m.cone([14.6, 3.0, -6.6 + i * 1.2], [14.6, 3.9, -6.6 + i * 1.2], 0.35, 0.02, J.hex("#e8b23a"), 8)
		"church":
			for s in [-1.0, 1.0]: # coloured windows, seen from both sides
				for i in 3:
					var z := -18.6 - i * 3.6
					for j in 4:
						m.box([s * 5.04 - 0.03, 3.2 + j * 0.32, z - 0.42], [s * 5.04 + 0.03, 3.48 + j * 0.32, z + 0.42], [[0.95, 0.3, 0.3], [0.3, 0.6, 1.0], [1.0, 0.8, 0.3], [0.4, 0.9, 0.5]][(i + j) % 4], 0.8)
			for i in 4:
				m.cone([-1.2 + i * 0.8, 1.0, -27.1], [-1.2 + i * 0.8, 1.4, -27.1], 0.06, 0.05, J.WHITE, 6)
				m.ball([-1.2 + i * 0.8, 1.5, -27.1], [0.05, 0.1, 0.05], [1.0, 0.75, 0.3], 5, 7, 1.0)
			# the bells and the roof of the tower
			m.cone([0, 13.4, -13.3], [0, 12.9, -13.3], 0.05, 0.05, J.INK, 5)
			J.lathe(m, 0.0, -13.3, [[0.62, 11.9], [0.55, 12.05], [0.36, 12.4], [0.3, 12.75], [0.08, 12.92]], func(_i, _j): return J.hex("#d8a53c"), 16)
			m.ball([0, 11.86, -13.3], 0.12, J.hex("#7d5c20"), 5, 8)
			m.cone([0, 14.4, -13.3], [0, 19.4, -13.3], 3.2, 0.05, J.hex("#4c5f8c"), 4)
			m.cone([0, 17.2, -13.3], [0, 19.45, -13.3], 1.5, 0.05, white, 4)
			m.ball([0, 19.6, -13.3], 0.24, J.hex("#e8b840"), 6, 9, 0.4)
			m.cone([0, 7.2, -10.58], [0, 7.2, -10.5], 1.0, 1.0, J.WHITE, 20, 0.5) # a clock, five to twelve
			for i in 12:
				var a := i * TAU / 12
				m.ball([cos(a) * 0.82, 7.2 + sin(a) * 0.82, -10.48], 0.05, J.INK, 4, 6)
			m.cone([0, 7.2, -10.46], [-0.33, 7.86, -10.46], 0.035, 0.02, J.INK, 5)
			m.cone([0, 7.2, -10.44], [0, 7.7, -10.44], 0.05, 0.03, J.INK, 5)
		"inn":
			Neon.sign(m, "INN", [mid[0], top + 0.3, z0 - 0.85], [-1, 0, 0], 0.8, [1.0, 0.45, 0.35])
			for i in 7:
				m.cone([-18.7 + i * 0.7, 1.1, 16.5], [-18.7 + i * 0.7, 1.42, 16.5], 0.09, 0.07, [[0.4, 0.8, 0.5], [0.9, 0.6, 0.2], [0.7, 0.3, 0.3]][i % 3], 7, 0.25)
		"post":
			Neon.sign(m, "POST", [mid[0], top + 0.35, z0 - 0.85], [-1, 0, 0], 0.75, [0.5, 0.8, 1.0])
			for i in 9:
				m.box([-4.4 + i * 0.36, 1.0, 24.4], [-4.12 + i * 0.36, 1.04 + 0.03 * (i % 4), 24.8], J.WHITE if i % 2 else J.hex("#f2d9b8"))
			m.cone([-7.0, 0, 18.6], [-7.0, 1.0, 18.6], 0.09, 0.09, J.INK, 7) # a letter box
			m.box([-7.35, 1.0, 18.3], [-6.65, 1.75, 18.9], red)
			m.cone([-7.0, 1.75, 18.3], [-7.0, 1.75, 18.9], 0.35, 0.35, red, 12)
	if h[0] != "church": # a chimney with a warm glow, and a fire in the room
		var cx := x0 + 1.2 if h[0] in ["bakery", "nw", "inn"] else x1 - 1.4
		var cz := z1 - 1.4
		m.box([cx - 0.45, top, cz - 0.45], [cx + 0.45, top + 3.6, cz + 0.45], brick)
		m.box([cx - 0.55, top + 3.5, cz - 0.55], [cx + 0.55, top + 3.72, cz + 0.55], white)
		if h[0] in ["ne", "nw", "post"]:
			var fz := z1 - 0.45
			var fx: float = mid[0] + (3.0 if h[0] == "ne" else -2.9 if h[0] == "nw" else 3.2)
			m.box([fx - 0.9, 0, fz - 0.3], [fx + 0.9, 1.7, fz + 0.04], brick)
			m.box([fx - 0.55, 0.05, fz - 0.33], [fx + 0.55, 1.0, fz - 0.28], [0.05, 0.02, 0.02])
			for i in 5:
				m.cone([fx - 0.4 + i * 0.2, 0.1, fz - 0.36], [fx - 0.36 + i * 0.18, 0.5 + 0.24 * (i % 3), fz - 0.36], 0.1, 0.01, [1.0, 0.55 + 0.1 * (i % 2), 0.15], 5, 1.0)
	for q in [[x0 + 0.02, z0 - 0.2], [x1 - 0.02, z0 - 0.2], [x0 + 0.02, z1 + 0.2], [x1 - 0.02, z1 + 0.2]]:
		m.ball([q[0], 0.1, q[1]], [0.9, 0.42, 0.6], white, 6, 10)


static func _cane(m: MB, at: Array, h: float, red: Array) -> void:
	var p := []
	for i in 9:
		p.append([at[0], at[1] + h * i / 9.0, at[2]])
	for i in 7:
		var a := i * PI / 6
		p.append([at[0] + 0.0, at[1] + h * 0.9 + sin(a) * 0.32, at[2] + 0.32 - cos(a) * 0.32])
	for i in p.size() - 1:
		m.cone(p[i], p[i + 1], 0.11, 0.11, red if i % 2 else J.WHITE, 8)


static func _snowman(m: MB, white: Array) -> void:
	var x := -8.0
	var z := 14.6
	m.ball([x, 0.8, z], 1.05, white, 10, 17)
	m.ball([x, 2.05, z], 0.75, white, 10, 17)
	m.ball([x, 3.0, z], 0.52, white, 10, 17)
	var to := Vector2(8, -12).normalized()
	for i in 3:
		m.ball([x + to.x * 0.74, 1.8 + i * 0.26, z + to.y * 0.74], 0.07, J.INK, 5, 7)
	var side := [-to.y, to.x]
	for s in [-1.0, 1.0]:
		m.ball([x + to.x * 0.46 + side[0] * s * 0.18, 3.12, z + to.y * 0.46 + side[1] * s * 0.18], 0.07, J.INK, 5, 7)
		m.cone([x + side[0] * s * 0.6, 2.2, z + side[1] * s * 0.6], [x + side[0] * s * 1.6, 2.8, z + side[1] * s * 1.6], 0.05, 0.03, J.hex("#5b3a22"), 5)
	m.cone([x + to.x * 0.45, 2.98, z + to.y * 0.45], [x + to.x * 1.0, 2.92, z + to.y * 1.0], 0.09, 0.01, J.hex("#ff8a2a"), 7)
	J.torus(m, [x, 2.62, z], 0.5, 0.11, J.hex("#c22e2e"), [0.0, 1.0, 0.0])
	m.cone([x, 3.4, z], [x, 3.45, z], 0.62, 0.62, J.INK, 16)
	m.cone([x, 3.45, z], [x, 4.05, z], 0.4, 0.38, J.INK, 16)


# a wooden train on its way round the village
static func _train(m: MB, white: Array) -> void:
	for x in [27.7, 29.1]:
		m.box([x - 0.05, 0.02, -9.0], [x + 0.05, 0.1, 14.5], J.hex("#8f9aa4"))
	for i in 26:
		m.box([27.4, 0.0, -9.0 + i * 0.92], [29.4, 0.05, -8.7 + i * 0.92], J.hex("#6d452a"))
	var red := J.hex("#c8302c")
	var green := J.hex("#2c7d4c")
	m.cone([28.4, 1.1, 9.3], [28.4, 1.1, 11.0], 0.7, 0.7, red, 16)
	m.box([27.6, 0.4, 9.2], [29.2, 0.7, 12.0], green)
	m.box([27.6, 0.7, 10.8], [29.2, 2.1, 12.0], green)
	m.box([27.45, 2.1, 10.6], [29.35, 2.3, 12.1], white)
	m.cone([28.4, 1.7, 9.8], [28.4, 2.3, 9.8], 0.16, 0.26, J.INK, 10)
	m.ball([28.4, 1.1, 9.26], 0.22, [1.0, 0.9, 0.6], 6, 9, 1.0)
	for i in 2:
		var z := 5.6 - i * 3.6
		m.box([27.5, 0.4, z], [29.3, 1.2, z + 3.0], [J.hex("#2f5fae"), J.hex("#d9932c")][i])
		for j in 5:
			m.box([27.6 + 0.85 * (j % 2), 1.2, z + 0.1 + j * 0.56], [28.3 + 0.85 * (j % 2), 1.5, z + 0.6 + j * 0.56], [[0.9, 0.3, 0.3], [0.3, 0.7, 0.4], [0.95, 0.8, 0.3]][j % 3])
	for q in [9.8, 11.4, 6.2, 8.0, 2.6, 4.4]:
		for x in [27.45, 29.35]:
			m.cone([x - 0.06, 0.42, q], [x + 0.06, 0.42, q], 0.38, 0.38, J.hex("#e8b23a"), 14)


static func _market(m: MB, white: Array) -> void:
	for q in [[-8.6, 9.6], [5.0, 9.2], [4.4, -12.6], [-26.6, 5.2]]:
		for x in [0.0, 3.0]:
			for z in [-0.3, 1.7]:
				m.cone([q[0] + x, 0, q[1] + z], [q[0] + x, 2.5, q[1] + z], 0.06, 0.06, J.hex("#6d452a"), 6)
		for i in 11:
			m.cone([q[0] - 0.2 + i * 0.34, 2.5, q[1] - 0.52], [q[0] - 0.2 + i * 0.34, 2.22, q[1] - 0.52], 0.17, 0.02, white if i % 2 else J.hex("#c8372d"), 6)
		for i in 7:
			m.ball([q[0] + 0.3 + i * 0.4, 1.14, q[1] + 0.4], 0.16, [[0.95, 0.5, 0.15], [0.8, 0.2, 0.2], [0.9, 0.8, 0.4]][i % 3], 5, 8)
	Neon.garland(m, [-8.6, 2.9, 9.4], [5.0, 2.9, 9.0], 0.35, 16)
