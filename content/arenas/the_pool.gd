# The Pool: a tiled swimming hall for four. A sunken pool in the middle, shallow at one end and deep at the other,
# decks round it, changing rooms at both ends and a gallery on top of each of them. Stairs, a slide and a diving
# platform join them up. The hall is 48 metres long and 26 wide.
class_name ArenaThePool
extends RefCounted

const X := 16.0 # where the changing rooms begin
const Z := 13.0 # the long walls
const UP := 4.5 # the galleries
const TOP := 9.6 # the ceiling


static func build_the_pool(k):
	var white = J.mat("#f6fbfa", 12.0)
	var deck = J.mat("#dfeae7", 12.0)
	var aqua = J.mat("#58b9d6", 12.0)
	var blue = J.mat("#2f7fb8", 12.0)
	var navy = J.mat("#1d4a80", 12.0)
	var roof = J.mat("#dfe6df", 9.0)
	var steel = J.mat("#8fa3aa", 5.0)
	var wood = J.mat("#c08a52", 3.0)
	var lamp = J.mat("#fff4d6", 6.0)

	# the pool: 1.5 metres deep on the left, then three steps down to 3 metres
	k.b(-10, -4, -6.5, -3, -1.5, 6.5, aqua)
	k.b(-3, -4, -6.5, -2.1, -2.0, 6.5, aqua)
	k.b(-2.1, -4, -6.5, -1.2, -2.5, 6.5, aqua)
	k.b(-1.2, -4, -6.5, 10, -3.0, 6.5, aqua)
	for i in 2: # wide steps out of the shallow end
		k.b(-10, -1.5, -6.5, -9.2 + i * 0.8, -0.5 - i * 0.5, 6.5, white)
	for i in 5: # and a stair along the wall out of the deep one
		k.b(5.5 + i * 0.9, -3.0, -6.5, 10, -2.5 + i * 0.5, -5.0, white)
	for z in [-4.3, 0.0, 4.3]: # the lines the swimmers follow
		k.b(-8.3, -1.52, z - 0.14, -3.0, -1.485, z + 0.14, navy, 1)
		k.b(-1.2, -3.02, z - 0.14, 8.6, -2.985, z + 0.14, navy, 1)

	# the floor round it, with a dark edge
	k.b(-24, -4, -14, 24, 0, -6.5, deck)
	k.b(-24, -4, 6.5, 24, 0, 14, deck)
	k.b(-24, -4, -6.5, -10, 0, 6.5, deck)
	k.b(10, -4, -6.5, 24, 0, 6.5, deck)
	k.b(-10.5, -0.1, -7.0, 10.5, 0.02, -6.5, navy, 1)
	k.b(-10.5, -0.1, 6.5, 10.5, 0.02, 7.0, navy, 1)
	k.b(-10.5, -0.1, -6.5, -10.0, 0.02, 6.5, navy, 1)
	k.b(10.0, -0.1, -6.5, 10.5, 0.02, 6.5, navy, 1)

	# each half: the long wall with its windows, the changing room, the gallery and its stair
	k.sym(func(side, _s2, b):
		b.call(-24.3, -1.0, -Z - 0.9, 24.3, 1.1, -Z, blue)
		b.call(-24.3, 1.1, -Z - 0.9, 24.3, 2.6, -Z, white)
		b.call(-24.3, 7.6, -Z - 0.9, 24.3, TOP, -Z, white)
		for i in 5: # the walls between the windows
			var from: float = [-24.3, -9.6, -1.4, 6.8, 15.0][i]
			var to: float = [-14.9, -6.8, 1.4, 9.6, 24.3][i]
			b.call(from, 2.6, -Z - 0.9, to, 7.6, -Z, white)
		b.call(-15.0, 2.5, -Z - 0.9, 15.1, 7.7, -Z - 0.5, null) # glass that nobody gets through
		b.call(X + 7.5, -1.0, -Z, X + 8.3, TOP, Z, white)
		# the front of the changing room: a door at either side and an open counter between them
		b.call(X, 0, -Z, X + 0.5, 4.0, -10.2, white)
		b.call(X, 0, 10.2, X + 0.5, 4.0, Z, white)
		b.call(X, 0, -7.2, X + 0.5, 4.0, -3.0, white)
		b.call(X, 0, 3.0, X + 0.5, 4.0, 7.2, white)
		b.call(X, 3.0, -10.2, X + 0.5, 4.0, -7.2, white)
		b.call(X, 3.0, 7.2, X + 0.5, 4.0, 10.2, white)
		b.call(X, 0, -3.0, X + 0.5, 1.1, 3.0, blue)
		b.call(X, 3.0, -3.0, X + 0.5, 4.0, 3.0, white)
		b.call(X, 4.0, -Z, X + 7.5, UP, Z, deck)
		# lockers and a bench
		var paint = J.mat("#e0a23a" if side > 0 else "#3fa58c", 2.0)
		b.call(X + 4.4, 0, -5.4, X + 7.5, 2.3, -4.6, paint)
		b.call(X + 4.4, 0, 4.6, X + 7.5, 2.3, 5.4, paint)
		b.call(X + 3.4, 0, -1.6, X + 4.2, 0.5, 1.6, wood)
		b.call(X + 2.4, 3.93, -8.2, X + 5.2, 4.01, -7.4, lamp, 1)
		b.call(X + 2.4, 3.93, 7.4, X + 5.2, 4.01, 8.2, lamp, 1)
		b.call(X + 2.4, 3.93, -0.4, X + 5.2, 4.01, 0.4, lamp, 1)
		# the gallery's railing, open at the stair and in the middle
		b.call(X, UP, -10.6, X + 0.2, UP + 0.85, -1.3, steel)
		b.call(X, UP, 1.3, X + 0.2, UP + 0.85, Z, steel)
		for i in 9:
			b.call(X - 0.9 * (9 - i), 0, -Z, X - 0.9 * (8 - i), 0.5 * (i + 1), -10.9, white)
		b.call(X - 8.1, 0, -10.9, X - 7.8, 1.0, -10.7, steel)
		# pillars and low tiled walls to hide behind
		b.call(5.6, 0, -9.7, 6.5, TOP, -8.8, blue)
		b.call(-6.5, 0, -9.7, -5.6, TOP, -8.8, blue)
		b.call(-12.9, 0, -9.6, -11.5, 1.1, -7.0, blue)
		b.call(10.9, 0, -8.6, 12.5, 1.1, -7.2, blue))

	# the diving platform over the deep end, from the right gallery
	k.b(8.2, UP - 0.35, -1.1, X, UP, 1.1, aqua)
	k.b(12.0, 0, -0.4, 12.8, UP - 0.35, 0.4, white)
	# a springboard under it
	k.b(10.9, 0, -0.6, 11.9, 0.9, 0.6, blue)
	k.b(7.6, 0.9, -0.45, 11.9, 1.02, 0.45, white)

	# the slide from the left gallery into the shallow end. It is drawn as one smooth piece below
	for i in 10:
		k.body(-X + i * 0.75, UP - 0.95 - i * 0.45, -0.95, -X + (i + 1) * 0.75, UP - 0.45 - i * 0.45, 0.95)

	# a ceiling with three rows of skylights. Nobody can leave, but the sun comes in
	for q in [[-24.3, -12.0], [-7.5, -2.2], [2.2, 7.5], [12.0, 24.3]]:
		k.b(q[0], TOP, -13.9, q[1], TOP + 0.6, 13.9, roof)
	for q in [[-12.0, -7.5], [-2.2, 2.2], [7.5, 12.0]]:
		k.b(q[0], TOP, -13.9, q[1], TOP + 0.6, -9.0, roof)
		k.b(q[0], TOP, 9.0, q[1], TOP + 0.6, 13.9, roof)
		k.b(q[0], TOP + 0.1, -9.0, q[1], TOP + 0.6, 9.0, null)
		for z in [-4.5, 0.0, 4.5]:
			k.b(q[0], TOP, z - 0.15, q[1], TOP + 0.35, z + 0.15, white)

	# things that stand about: a lifeguard's chair, sun loungers, a beach ball and a very large duck
	k.body(-0.75, 0, -9.6, 0.75, 2.5, -8.2)
	k.body(-0.75, 2.5, -9.6, 0.75, 3.7, -9.35)
	for x in [-2.6, 2.6]:
		k.body(x - 0.5, 0, 8.7, x + 0.5, 0.45, 10.9)
	k.body(-0.55, 0, 10.6, 0.55, 1.1, 11.7)
	k.body(3.0, -0.95, 1.3, 5.4, 0.75, 3.3)
	k.body(4.6, 0.75, 1.7, 5.7, 1.95, 2.9)

	# ways up, besides the stairs
	k.pad([6.4, -3.0, 4.9], [19.2, UP, 5.0])
	k.pad([-12.6, 0.0, 5.2], [-19.2, UP, -4.5])

	for s in [-1.0, 1.0]:
		for z in [-7.8, 0.0, 7.8]:
			k.l([s * 19.8, 3.4, z], [1.0, 0.92, 0.72], 8.5)
		k.l([s * 20.0, 8.4, 6.5], [0.95, 0.95, 0.85], 11.0)
		k.l([s * 20.0, 8.4, -6.5], [0.95, 0.95, 0.85], 11.0)
		k.l([s * 6.5, 8.2, s * 9.8], [1.0, 0.95, 0.85], 12.0)
		k.l([s * -6.5, 8.2, s * 9.8], [1.0, 0.95, 0.85], 12.0)
	for q in [[-6.5, -0.8, -5.6], [-6.5, -0.8, 5.6], [2.0, -1.6, -5.6], [2.0, -1.6, 5.6], [8.8, -1.6, 0.0]]:
		k.l(q, [0.25, 0.85, 1.0], 7.5) # lamps under water

	# the good things are in the open, or need a climb
	k.i("w6", [9.2, UP, 0.0])
	k.i("frenzy", [4.2, -3.0, 0.0])
	k.i("w7", [-5.8, -1.5, 0.0])
	k.i("w4", [19.0, 0.0, 9.6])
	k.i("w4", [-19.0, 0.0, -9.6])
	k.i("w5", [-20.5, UP, 0.0])
	k.i("w5", [13.4, 0.0, 9.0])
	k.i("w3", [21.8, 0.0, 0.0])
	k.i("w3", [-14.0, 0.0, 9.2])
	k.i("w2", [0.0, 0.0, 8.2])
	k.i("w2", [2.6, 0.0, -11.4])
	k.i("s100", [21.2, UP, 9.5])
	k.i("h100", [-21.2, UP, -9.5])
	k.i("s50", [-21.8, 0.0, 0.0])
	k.i("s50", [8.6, -3.0, 2.2])
	k.i("h50", [21.8, 0.0, -9.6])
	k.i("h50", [-21.8, 0.0, 9.6])
	for i in 3:
		k.i("s5", [14.2 - i * 1.5, UP, 0.0])
		k.i("h25", [-6.4 + i * 1.5, 0.0, 11.8])
		k.i("h25", [8.0 - i * 1.6, 0.0, -7.7])
		k.i("s5", [-7.4 + i * 1.5, -1.5, -4.3])
	k.i("a4", [0.6, -3.0, -4.3])
	k.i("a6", [-19.5, UP, 9.5])
	k.i("a5", [-3.0, 0.0, -7.7])
	k.i("a2", [13.8, 0.0, -5.0])
	k.i("a7", [6.8, 0.0, 11.5])
	k.i("a3", [20.0, UP, -9.0])

	k.s(19.0, 0.0, -11.4)
	k.s(19.0, 0.0, 11.6)
	k.s(-19.0, 0.0, -11.6)
	k.s(-19.0, 0.0, 11.4)
	k.s(-13.8, 0.0, -11.0)
	k.s(8.5, 0.0, 9.0)
	k.s(20.5, UP, -4.0)
	k.s(-20.5, UP, 4.0)
	k.s(1.5, -3.0, 5.0)

	k.vent([10.0 - 0.4, -3.0, -3.0], 3.0, 14, 0.2, 0.2)
	k.vent([-1.6, -2.5, 6.1], 2.6, 14, 0.2, 0.2)
	k.vent([3.0, -3.0, -4.0], 12.0, 12, 0.5, 0.11)
	k.menu = [[-10.6, 2.6, 8.8], -0.95]
	k.deco = _things
	k.glass = _panes


static func _shade(a: Array, b: Array) -> Callable:
	return func(_x, y, _z): return J.mix(a, b, clampf(0.5 + y * 0.5, 0.0, 1.0))


# the surface of the pool and the panes of the windows and skylights
static func _panes(m: MB) -> void:
	var sea := [0.35, 0.85, 1.0]
	for i in 10:
		for j in 6:
			var x := -10.0 + i * 2.0
			var z := -6.5 + j * 13.0 / 6
			m.fin([[x, -0.24, z], [x, -0.24, z + 13.0 / 6], [x + 2, -0.24, z + 13.0 / 6], [x + 2, -0.24, z]], sea)
	for q in [[-12.0, -7.5], [-2.2, 2.2], [7.5, 12.0]]:
		m.fin([[q[0], TOP + 0.2, -9], [q[0], TOP + 0.2, 9], [q[1], TOP + 0.2, 9], [q[1], TOP + 0.2, -9]], J.WHITE)


static func _things(m: MB) -> void:
	var steel := J.hex("#c3d0d4")
	var red := J.hex("#e2382d")
	var yellow := J.hex("#ffc62e")
	# the window frames
	for s in [-1.0, 1.0]:
		for w in [[-14.9, -9.6], [-6.8, -1.4], [1.4, 6.8], [9.6, 14.9]]:
			var a: float = w[0] * s
			var b: float = w[1] * s
			for i in 3:
				var x := lerpf(a, b, (i + 1) / 4.0)
				m.box([x - 0.06, 2.6, s * -13.5 - 0.06], [x + 0.06, 7.6, s * -13.5 + 0.06], J.WHITE)
			m.box([minf(a, b), 5.6, s * -13.5 - 0.06], [maxf(a, b), 5.72, s * -13.5 + 0.06], J.WHITE)
			m.box([minf(a, b), 2.6, s * -13.45 - 0.45], [maxf(a, b), 2.68, s * -13.45 + 0.45], J.WHITE)
	# ropes of floats between the lanes. They hang on the surface and stop nobody
	for z in [-2.2, 2.2]:
		for i in 44:
			var x := -9.8 + i * 0.455
			if z > 0 and x > 2.6 and x < 5.8:
				continue # the duck is there
			m.ball([x, -0.22, z], [0.19, 0.11, 0.11], red if i / 3 % 2 else J.WHITE, 5, 7)
	# ladders, one on each side
	for q in [[-4.5, 6.5, 1.0], [2.5, 6.5, 1.0], [-6.5, -6.5, -1.0]]:
		for s in [-0.3, 0.3]:
			var p := [[q[0] + s, 0.0, q[1] + q[2] * 0.7], [q[0] + s, 0.75, q[1] + q[2] * 0.6], [q[0] + s, 0.9, q[1] + q[2] * 0.25], [q[0] + s, 0.7, q[1] - q[2] * 0.1], [q[0] + s, -1.4, q[1] - q[2] * 0.12]]
			for i in 4:
				m.cone(p[i], p[i + 1], 0.045, 0.045, steel, 7)
		for i in 3:
			m.cone([q[0] - 0.3, -0.3 - i * 0.4, q[1] - q[2] * 0.12], [q[0] + 0.3, -0.3 - i * 0.4, q[1] - q[2] * 0.12], 0.04, 0.04, steel, 6)
	# lamps under water
	for q in [[-6.5, -0.8, -6.46, 0, 1], [-6.5, -0.8, 6.46, 0, -1], [2.0, -1.6, -6.46, 0, 1], [2.0, -1.6, 6.46, 0, -1], [9.96, -1.6, 0.0, -1, 0]]:
		m.cone([q[0], q[1], q[2]], [q[0] + q[3] * 0.08, q[1], q[2] + q[4] * 0.08], 0.34, 0.3, steel, 16)
		m.cone([q[0], q[1], q[2]], [q[0] + q[3] * 0.1, q[1], q[2] + q[4] * 0.1], 0.24, 0.24, [0.75, 1.0, 1.0], 16, 1.0)
	_slide(m, yellow, red)
	_duck(m, [4.1, -0.1, 2.3])
	_chair(m, red, steel)
	for x in [-2.6, 2.6]:
		_lounger(m, x, J.hex("#ff7a4d") if x < 0 else J.hex("#35b7c9"))
	# a parasol between them
	m.cone([0, 0, 9.5], [0, 2.9, 9.5], 0.05, 0.05, J.WHITE, 8)
	for i in 12:
		var a := i * TAU / 12
		var b := (i + 1) * TAU / 12
		m.tri([0, 3.1, 9.5], [cos(a) * 1.7, 2.55, 9.5 + sin(a) * 1.7], [cos(b) * 1.7, 2.55, 9.5 + sin(b) * 1.7], red if i % 2 else J.WHITE)
	# a beach ball
	var l := [J.WHITE, red, J.WHITE, yellow, J.WHITE, J.hex("#2f8fe0")]
	m.ball([0, 0.56, 11.15], 0.56, func(a, _b, c): return l[posmod(int(floorf(atan2(c, a) / TAU * 6)), 6)], 12, 25)
	# life rings on the pillars
	for q in [[-6.05, -8.74, 1], [6.05, -8.74, 1], [-6.05, 8.74, -1], [6.05, 8.74, -1]]:
		J.torus(m, [q[0], 2.1, q[1]], 0.36, 0.1, J.WHITE, [0.0, 0.0, 1.0])
		for i in 4:
			var a := i * PI / 2 + PI / 4
			m.ball([q[0] + cos(a) * 0.36, 2.1 + sin(a) * 0.36, q[1]], 0.125, red, 6, 9)
	_signs(m, red)
	# plants in the low walls and up on the galleries
	for s in [-1.0, 1.0]:
		for i in 3:
			J.kelp(m, [s * -12.2, 1.1, s * (-9.0 + i * 0.8)], 1.3)
		J.kelp(m, [s * 11.6, 1.1, s * -7.9], 1.6)
		for z in [-12.2, 12.2]:
			m.cone([s * 22.8, UP, z], [s * 22.8, UP + 0.55, z], 0.32, 0.42, J.hex("#e8e2d0"), 14)
			J.kelp(m, [s * 22.8, UP + 0.5, z], 2.2)
		# doors and handles on the lockers
		for z in [-5.0, 5.0]:
			for f in [-0.41, 0.41]:
				for i in 5:
					var x: float = s * (X + 4.7 + i * 0.62)
					m.box([x - 0.27, 0.12, z + f - 0.015], [x + 0.27, 2.2, z + f + 0.015], J.hex("#f0bd62") if s > 0 else J.hex("#5cc4aa"))
					m.box([x + 0.12, 1.1, z + f - 0.04], [x + 0.17, 1.35, z + f + 0.04], steel)
		# showers along the end wall
		for z in [-11.2, -9.4, -7.6, 7.6, 9.4, 11.2]:
			m.cone([s * 23.45, 0.9, z], [s * 23.45, 2.75, z], 0.035, 0.035, steel, 6)
			m.cone([s * 23.45, 2.75, z], [s * 23.05, 2.85, z], 0.035, 0.035, steel, 6)
			m.cone([s * 23.05, 2.88, z], [s * 23.05, 2.76, z], 0.05, 0.15, steel, 10)
	# the bracket of the springboard, and rails beside the platform
	m.cone([10.0, 0.0, -0.4], [10.0, 0.9, -0.4], 0.05, 0.05, steel, 6)
	m.cone([10.0, 0.0, 0.4], [10.0, 0.9, 0.4], 0.05, 0.05, steel, 6)
	for z in [-1.06, 1.06]:
		for x in [10.4, 12.2, 14.0, 15.9]:
			m.cone([x, UP, z], [x, UP + 0.9, z], 0.035, 0.035, steel, 6)
		m.cone([10.4, UP + 0.9, z], [15.9, UP + 0.9, z], 0.04, 0.04, steel, 6)


# a half pipe that follows the steps the fish really stand on
static func _slide(m: MB, a: Array, b: Array) -> void:
	var pts := []
	for i in 21:
		var f := i / 20.0
		pts.append([-X - 0.05 + f * 7.6, UP - 0.02 - f * 4.5])
	for i in 20:
		for j in 10:
			var c: Array = b if j in [0, 9] else a
			var q := []
			for w in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
				var an: float = PI + w[1] / 10.0 * PI
				var p: Array = pts[w[0]]
				q.append([p[0], p[1] + 0.62 + sin(an) * 0.68, cos(an) * 1.05])
			m.tri(q[0], q[1], q[2], c)
			m.tri(q[0], q[2], q[3], c)
	for i in 20:
		for s in [-1.0, 1.0]:
			m.cone([pts[i][0], pts[i][1] + 0.62, s * 1.05], [pts[i + 1][0], pts[i + 1][1] + 0.62, s * 1.05], 0.08, 0.08, b, 6)
	for q in [[-13.6, 2.9], [-11.4, 1.6]]:
		for s in [-0.7, 0.7]:
			m.cone([q[0], 0, s], [q[0], q[1], s], 0.09, 0.09, J.WHITE, 8)


static func _duck(m: MB, p: Array) -> void:
	var y := J.hex("#ffd02e")
	var dark := J.hex("#e8a512")
	var at := func(x, h, z) -> Array: return [p[0] + x, p[1] + h, p[2] + z]
	m.ball(at.call(0, 0, 0), [1.5, 0.85, 1.12], _shade(dark, y), 14, 23)
	m.cone(at.call(-1.0, 0.25, 0), at.call(-1.75, 0.95, 0), 0.5, 0.04, y, 12)
	for s in [-1.0, 1.0]:
		m.ball(at.call(-0.15, 0.2, s * 0.98), [0.75, 0.42, 0.24], _shade(dark, y), 9, 15)
		m.ball(at.call(1.38, 1.62, s * 0.4), [0.12, 0.16, 0.1], J.INK, 7, 11)
		m.ball(at.call(1.46, 1.68, s * 0.45), 0.04, J.WHITE, 4, 7, 0.6)
	m.ball(at.call(1.0, 1.42, 0), [0.68, 0.66, 0.64], _shade(dark, y), 12, 19)
	m.ball(at.call(1.68, 1.34, 0), [0.36, 0.09, 0.3], J.hex("#ff7a1f"), 7, 13)
	m.ball(at.call(1.62, 1.22, 0), [0.28, 0.07, 0.24], J.hex("#d95c10"), 7, 13)


static func _chair(m: MB, red: Array, steel: Array) -> void:
	for x in [-0.65, 0.65]:
		m.cone([x * 1.1, 0, -8.15], [x, 2.5, -8.5], 0.07, 0.07, J.WHITE, 8)
		m.cone([x * 1.1, 0, -9.65], [x, 3.7, -9.4], 0.07, 0.07, J.WHITE, 8)
		m.cone([x, 2.95, -9.45], [x, 2.95, -8.4], 0.05, 0.05, J.WHITE, 8)
	for i in 5:
		m.cone([-0.68, 0.4 + i * 0.45, -8.2 - i * 0.06], [0.68, 0.4 + i * 0.45, -8.2 - i * 0.06], 0.045, 0.045, steel, 6)
	m.box([-0.72, 2.38, -9.5], [0.72, 2.5, -8.25], red)
	m.box([-0.72, 2.75, -9.55], [0.72, 3.65, -9.45], red)
	m.box([-0.12, 2.9, -9.44], [0.12, 3.5, -9.42], J.WHITE)
	m.box([-0.3, 3.08, -9.44], [0.3, 3.32, -9.42], J.WHITE)


static func _lounger(m: MB, x: float, c: Array) -> void:
	for i in 9:
		m.box([x - 0.48, 0.36, 8.75 + i * 0.16], [x + 0.48, 0.44, 8.87 + i * 0.16], c if i % 2 else J.WHITE)
	for i in 5: # the back, folded up a little
		m.box([x - 0.48, 0.4 + i * 0.1, 10.2 + i * 0.13], [x + 0.48, 0.5 + i * 0.1, 10.32 + i * 0.13], c if i % 2 else J.WHITE)
	for sx in [-0.42, 0.42]:
		for z in [8.9, 10.5]:
			m.cone([x + sx, 0, z], [x + sx, 0.4, z], 0.04, 0.04, J.WHITE, 6)


# no fishing, the time, and how deep it is
static func _signs(m: MB, red: Array) -> void:
	for s in [-1.0, 1.0]:
		var x: float = s * 15.94
		m.box([x - 0.02, 3.12, -1.3], [x + 0.02, 3.88, 1.3], J.hex("#1d4a80"))
		for z in [-0.75, 0.0, 0.75]: # three fish in a row: this way to change
			m.ball([x - s * 0.05, 3.5, z], [0.02, 0.13, 0.22], J.hex("#8fe6ff") + [0.6], 6, 11)
			m.fin([[x - s * 0.06, 3.5, z + 0.18], [x - s * 0.06, 3.64, z + 0.34], [x - s * 0.06, 3.36, z + 0.34]], J.hex("#8fe6ff"), null, 0.6)
		var w: float = s * 12.96 # a hook, crossed out
		m.box([-0.6, 3.2, w - 0.02], [0.6, 4.4, w + 0.02], J.WHITE)
		J.torus(m, [0.0, 3.8, w - s * 0.05], 0.48, 0.05, red, [0.0, 0.0, 1.0])
		m.cone([-0.33, 4.13, w - s * 0.05], [0.33, 3.47, w - s * 0.05], 0.045, 0.045, red, 6)
		var q := [0.1, 4.12, w - s * 0.03]
		for i in 9:
			var a := i / 8.0 * PI * 1.15
			var n := [0.1 - 0.16 + cos(a) * 0.16, 3.72 - sin(a) * 0.18, w - s * 0.03]
			m.cone(q, n, 0.03, 0.03, J.INK, 5)
			q = n
	# a clock over the diving platform
	m.cone([23.45, 7.4, 0], [23.3, 7.4, 0], 0.95, 0.95, J.hex("#1d4a80"), 28)
	m.cone([23.4, 7.4, 0], [23.27, 7.4, 0], 0.83, 0.83, J.WHITE, 28, 0.35)
	for i in 12:
		var a := i * TAU / 12
		m.ball([23.26, 7.4 + cos(a) * 0.7, sin(a) * 0.7], 0.05, J.INK, 4, 7)
	m.cone([23.24, 7.4, 0], [23.24, 7.8, 0.25], 0.04, 0.03, J.INK, 5)
	m.cone([23.22, 7.4, 0], [23.22, 7.35, -0.6], 0.03, 0.02, red, 5)
