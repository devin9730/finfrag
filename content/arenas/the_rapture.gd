# The Rapture: a drowned art deco city for eight. A domed atrium with a balcony all round, a theatre to the east, a
# fish bar to the west, a harbour to the north and a garden to the south. Doors join each hall to the atrium on two
# floors, and glass tunnels over the sea bed join the halls to each other. The whole is 74 by 62 metres.
class_name ArenaTheRapture
extends RefCounted

const GOLD := "#c99a3f"


static func build_the_rapture(k):
	var marble = J.mat("#e6e8da", 13.0)
	var dark = J.mat("#3d5a60", 2.0)
	var green = J.mat("#276d65", 14.0)
	var brass = J.mat("#cf9c42", 5.0)
	var gold = J.mat("#b58838", 2.0)
	var carpet = J.mat("#b83c44", 8.0)
	var tile = J.mat("#4f9c98", 12.0)
	var ceiling = J.mat("#48706d", 2.0)
	var lamp = J.mat("#ffdf9a", 6.0)

	# ---- the atrium
	k.b(-16, -2, -16, 16, 0, 16, marble)
	k.b(-3, 0, -3, 3, 0.5, 3, dark)
	k.b(-2.1, 0.5, -2.1, 2.1, 1.0, 2.1, gold)
	k.body(-0.9, 1.0, -0.9, 0.9, 6.5, 0.9) # the statue
	k.b(-9, 13.4, -9, 9, 14.6, -7.6, ceiling) # the rim under the dome
	k.b(-9, 13.4, 7.6, 9, 14.6, 9, ceiling)
	k.b(-7.6, 14.0, -7.6, 7.6, 14.6, 7.6, null)

	k.sym(func(side, _s2, b):
		var plush = J.mat("#7c2b35" if side > 0 else "#294a80", 14.0)
		var shore = J.mat("#2f7482" if side > 0 else "#57773a", 14.0)
		# walls of the atrium, with a door on both floors in each
		for z in [-1.0, 1.0]:
			b.call(12, 0, z * 3, 16, 14, z * 16, green)
			b.call(z * 3, 0, -16, z * 12, 14, -12, green)
		b.call(12, 4, -3, 16, 5, 3, dark)
		b.call(12, 9, -3, 16, 14, 3, green)
		b.call(-3, 4, -16, 3, 5, -12, dark)
		b.call(-3, 9, -16, 3, 14, -12, green)
		b.call(9, 13.4, -16, 16, 14.6, 16, ceiling)
		b.call(-9, 13.4, -16, 9, 14.6, -9, ceiling)
		b.call(7.6, 13.4, -7.6, 9, 14.6, 7.6, ceiling)
		# the balcony, its rail and a stair that climbs to it
		b.call(9, 4.5, -12, 12, 5, 12, dark)
		b.call(-9, 4.5, -12, 9, 5, -9, dark)
		b.call(8.94, 4.6, -9, 9.02, 4.9, 9, lamp, 1)
		b.call(-9, 4.6, -9.02, 9, 4.9, -8.94, lamp, 1)
		b.call(9, 5, -6.6, 9.15, 5.8, 9, brass)
		b.call(-9, 5, -9.15, 9, 5.8, -9, brass)
		for i in 10:
			b.call(0.9 * i, 0, -8.94, 0.9 * (i + 1), 0.5 * (i + 1), -6.7, marble)
		for p in [[9.5, 9.5], [9.5, -9.5]]:
			b.call(p[0] - 0.45, 0, p[1] - 0.45, p[0] + 0.45, 13.4, p[1] + 0.45, gold)
		b.call(9.3, 0, 3.7, 9.9, 4.5, 4.3, gold)
		b.call(9.3, 0, -4.3, 9.9, 4.5, -3.7, gold)
		b.call(-4.3, 0, -9.9, -3.7, 4.5, -9.3, gold)

		# ---- the hall to the side: the theatre, or the fish bar
		b.call(16, -2, -12, 36, 0, 12, carpet if side > 0 else marble)
		b.call(36, -2, -12, 37, 10, 12, plush)
		b.call(16, 9, -12, 37, 10, 12, ceiling)
		for z in [-1.0, 1.0]:
			b.call(16, 0, z * 11, 20, 9, z * 12, plush)
			b.call(24, 0, z * 11, 36, 9, z * 12, plush)
			b.call(20, 3.6, z * 11, 24, 9, z * 12, plush)
			b.call(16, 4.5, z * 8.4, 29, 5, z * 11, dark)
			b.call(18.6, 5, z * 8.4, 29, 5.8, z * 8.55, brass)
			b.call(18.6, 4.6, z * 8.34, 29, 4.9, z * 8.42, lamp, 1)
			b.call(18.45, 5, z * 1.7, 18.6, 5.8, z * 8.4, brass)
			b.call(28.4, 0, z * 8.4, 29, 4.5, z * 9.0, gold)
			b.call(18.4, 0, z * 8.0, 19.0, 4.5, z * 8.6, gold)
		b.call(16, 4.5, -8.4, 18.6, 5, 8.4, dark)
		b.call(29, 0, -9, 36, 1.2, 11, gold)
		b.call(28.2, 0, -2.2, 29, 0.6, 2.2, gold)
		b.call(28.94, 1.0, -9, 29.0, 1.24, 11, lamp, 1)
		for i in 7:
			b.call(29 + i * 1.0, 0, -11, 30 + i * 1.0, 4.5 - i * 0.5, -9, dark)
		if side < 0: # tanks to hide behind, and the bar
			for z in [-1.0, 1.0]:
				b.call(21.4, 0, z * 2.4, 23.2, 0.5, z * 6.2, dark)
				b.call(21.5, 0.5, z * 2.5, 23.1, 2.6, z * 6.1, J.mat("#ffffff", 11.0))
				b.call(21.4, 2.6, z * 2.4, 23.2, 2.8, z * 6.2, gold)
			b.call(31, 1.2, -5, 31.8, 2.3, 5, J.mat("#7a4a2a", 3.0))

		# ---- the hall ahead: the harbour, or the garden
		b.call(-12, -2, -31, 12, 0, -27, marble)
		b.call(-12, -2, -20, 12, 0, -16, marble)
		for x in [-1.0, 1.0]:
			b.call(x * 6, -2, -27, x * 12, 0, -20, marble)
			b.call(x * 5.2, -2, -27, x * 6, -0.5, -20, tile)
			b.call(x * 4.4, -2, -27, x * 5.2, -1.0, -20, tile)
			b.call(x * 11, 0, -31, x * 12, 9, -23, shore)
			b.call(x * 11, 0, -19, x * 12, 9, -16, shore)
			b.call(x * 11, 3.6, -23, x * 12, 9, -19, shore)
			b.call(x * 8, 0, -31, x * 11, 9, -30, shore)
			b.call(x * 7.4, 0, -28.6, x * 8.8, 1.2, -27.4, J.mat("#8a6238", 3.0) if side > 0 else tile)
		b.call(7.4, 0, -25.6, 8.7, 1.3, -24.3, J.mat("#8a6238", 3.0) if side > 0 else tile)
		b.call(-6, -2.4, -27, 6, -1.5, -20, tile)
		b.call(-8, 0, -31, 8, 1.0, -30, shore)
		b.call(-8, 7.6, -31, 8, 9, -30, shore)
		b.call(-8, 1.0, -30.8, 8, 7.6, -30.4, null)
		b.call(-12, 9, -31, 12, 10, -16, ceiling)
		b.call(-5, 4.5, -18.6, 5, 5, -16, dark)
		b.call(-5, 5, -18.6, 5, 5.8, -18.45, brass)
		b.call(-5, 5, -18.45, -4.85, 5.8, -16, brass)
		b.call(-5, 4.6, -18.66, 5, 4.9, -18.58, lamp, 1)
		for i in 9:
			b.call(5 + i * 0.66, 0, -18.6, 5.66 + i * 0.66, 4.5 - i * 0.5, -16, marble)
		b.call(-5, 0, -18.6, -4.4, 4.5, -18.0, gold)

		# ---- the glass tunnels, bent round both corners
		for q in [-1.0, 1.0]:
			b.call(12, -1, q * 23, 24, 0, q * 19, dark)
			b.call(20, -1, q * 19, 24, 0, q * 12, dark)
			b.call(12, 0, q * 23, 24.5, 4.2, q * 23.5, null)
			b.call(24, 0, q * 23, 24.5, 4.2, q * 12, null)
			b.call(12, 0, q * 18.5, 20, 4.2, q * 19, null)
			b.call(19.5, 0, q * 12, 20, 4.2, q * 19, null)
			b.call(12, 3.6, q * 23, 24, 4.2, q * 19, null)
			b.call(20, 3.6, q * 19, 24, 4.2, q * 12, null)
			b.call(12, 0, q * 23, 24, 0.35, q * 22.8, gold)
			b.call(23.8, 0, q * 23, 24, 0.35, q * 12, gold)
			b.call(12, 0, q * 19.2, 20.2, 0.35, q * 19, gold)
			b.call(20, 0, q * 19, 20.2, 0.35, q * 12, gold))

	# seats in the theatre, a diving bell in the harbour and a tree in the garden
	for x in [21.0, 23.2, 25.4]:
		for z in [-1.0, 1.0]:
			k.body(x - 0.35, 0, z * 2.0, x + 0.4, 0.5, z * 7.0)
			k.body(x - 0.45, 0, z * 2.0, x - 0.25, 1.1, z * 7.0)
	k.body(-1.5, -1.5, -25, 1.5, 2.3, -22)
	k.body(-1.6, -1.5, 21.9, 1.6, 0.4, 25.1)
	k.body(-0.4, 0.4, 23.1, 0.4, 6.0, 23.9)

	k.pad([5.0, 0.0, 4.4], [10.6, 5.0, 4.4])
	k.pad([-5.0, 0.0, -4.4], [-10.6, 5.0, -4.4])
	k.pad([26.6, 0.0, 0.0], [17.3, 5.0, 0.0])
	k.pad([-26.6, 0.0, 0.0], [-17.3, 5.0, 0.0])
	k.pad([-3.2, -1.5, -21.4], [-3.0, 5.0, -17.2])
	k.pad([3.2, -1.5, 21.4], [3.0, 5.0, 17.2])
	k.tele([-9.6, 0.0, -25.0], [9.4, 0.0, 28.6], 0.0)
	k.tele([9.6, 0.0, 25.0], [-9.4, 0.0, -28.6], PI)

	var warm := [1.0, 0.78, 0.48]
	var sea := [0.3, 0.85, 0.9]
	k.l([0.0, 12.6, 0.0], [0.55, 0.95, 1.0], 20.0)
	k.l([0.0, 8.5, 3.4], [1.0, 0.85, 0.55], 11.0)
	k.l([0.0, 8.5, -3.4], [1.0, 0.85, 0.55], 11.0)
	for s in [-1.0, 1.0]:
		for z in [-10.5, 0.0, 10.5]:
			k.l([s * 10.6, 4.1, z], warm, 8.5)
			k.l([s * 10.8, 8.4, z], warm, 8.5)
		k.l([0.0, 4.1, s * 10.6], warm, 8.5)
		k.l([0.0, 8.4, s * 10.8], [0.4, 1.0, 0.9] if s < 0 else [0.6, 1.0, 0.45], 9.0)
		k.l([s * 10.6, 10.2, 0.0], [1.0, 0.3, 0.45] if s > 0 else [0.35, 0.6, 1.0], 8.0)
		var hall := [1.0, 0.66, 0.42] if s > 0 else [0.6, 0.75, 1.0]
		k.l([s * 22.0, 7.8, s * 4.5], hall, 13.0)
		k.l([s * 22.0, 7.8, s * -4.5], hall, 13.0)
		k.l([s * 32.5, 7.0, 0.0], [1.0, 0.8, 0.5] if s > 0 else [1.0, 0.4, 0.75], 13.0)
		k.l([s * 21.0, 3.9, 9.7], warm, 7.5)
		k.l([s * 21.0, 3.9, -9.7], warm, 7.5)
		var shore := [0.45, 0.95, 1.0] if s < 0 else [0.85, 1.0, 0.55]
		k.l([-7.0, 7.4, s * 25.0], shore, 13.0)
		k.l([7.0, 7.4, s * 25.0], shore, 13.0)
		k.l([0.0, -0.6, s * 26.2], sea, 8.0)
		k.l([0.0, 3.9, s * 17.2], warm, 7.0)
		for q in [-1.0, 1.0]:
			k.l([s * 22.0, 2.9, q * 20.8], sea, 9.0)
			k.l([s * 15.0, 2.9, q * 21.0], sea, 7.0)
			k.l([s * 22.0, 2.9, q * 14.8], sea, 7.0)

	for q in k.lights: # bright enough to fight in
		q.c = [q.c[0] * 1.35, q.c[1] * 1.35, q.c[2] * 1.35]
		q.r *= 1.25

	# everything twice, once in each half
	var two := func(n: String, x: float, y: float, z: float) -> void:
		k.i(n, [x, y, z])
		k.i(n, [-x, y, -z])
	k.i("frenzy", [0.0, 1.0, 1.5])
	two.call("w6", 33.6, 1.2, 0.0)
	two.call("h100", 27.4, 5.0, 9.7)
	two.call("s100", 3.0, -1.5, -25.5)
	two.call("w4", 0.0, 5.0, -10.5)
	two.call("w5", 22.0, 0.0, -21.0)
	two.call("w5", 10.6, 5.0, 10.6)
	two.call("w7", 22.0, 0.0, 21.0)
	two.call("w3", 9.6, 0.0, -26.6)
	two.call("w2", 6.0, 0.0, -4.0)
	two.call("w2", 17.4, 0.0, 6.0)
	two.call("w7", 0.0, 0.0, -28.6)
	two.call("s50", 10.7, 5.0, -10.4)
	two.call("s50", 32.0, 1.2, 8.0)
	two.call("h50", 10.6, 0.0, -10.6)
	two.call("h50", 17.4, 5.0, -5.0)
	for i in 3:
		two.call("s5", 14.0 + i * 1.5, 0.0, -21.0)
		two.call("h25", 22.0, 0.0, 13.6 + i * 1.5)
		two.call("s5", 20.5 + i * 1.8, 5.0, -9.7)
		two.call("h25", -10.6, 0.0, -1.6 + i * 1.6)
	two.call("a4", 14.0, 5.0, 0.0)
	two.call("a6", 3.6, 5.0, -17.2)
	two.call("a5", -8.0, 0.0, -17.6)
	two.call("a2", 27.0, 0.0, -6.0)
	two.call("a7", 0.0, 0.0, -14.0)
	two.call("a3", 19.6, 0.0, -10.0)
	two.call("a1", -6.0, 0.0, -5.6)
	for q in [[18.0, 0.0, -4.0], [34.4, 1.2, 9.6], [9.8, 0.0, -21.0], [-9.2, 0.0, -18.0], [22.0, 0.0, -14.4], [22.0, 0.0, 14.4], [10.6, 0.0, 6.6], [10.6, 5.0, -7.0]]:
		k.s(q[0], q[1], q[2])
		k.s(-q[0], q[1], -q[2])

	k.vent([2.6, -1.5, -25.6], 9.0, 16, 0.4, 0.13)
	k.vent([-2.6, -1.5, 25.6], 9.0, 16, 0.4, 0.13)
	for q in [[18, 25], [27, 17], [-18, -25], [-27, -17], [27, -17], [-27, 17], [16, -26], [-16, 26]]: # outside the glass
		k.vent([q[0], -2.4, q[1]], 22.0, 22, 0.6, 0.16)
	k.menu = [[-10.8, 7.1, 6.6], -0.98]
	k.deco = _things
	k.glass = _panes


# ---------- glass ----------

static func _panes(m: MB) -> void:
	var c := [0.55, 0.95, 1.0]
	for i in 6: # the dome
		for j in 24:
			var q := []
			for w in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
				q.append(_dome(w[0] / 6.0, w[1] / 24.0, 0.0))
			m.fin(q, c)
	for s in [-1.0, 1.0]:
		m.fin([[-8, 1, s * 30.5], [8, 1, s * 30.5], [8, 7.6, s * 30.5], [-8, 7.6, s * 30.5]], c)
		for x in [-1.0, 1.0]:
			for i in 8:
				var a: Array = _arch(i / 8.0)
				var b: Array = _arch((i + 1) / 8.0)
				m.fin([[x * 12, a[1], s * (21 + a[0])], [x * (22 + a[0]), a[1], s * (21 + a[0])], [x * (22 + b[0]), b[1], s * (21 + b[0])], [x * 12, b[1], s * (21 + b[0])]], c)
				m.fin([[x * (22 + a[0]), a[1], s * 12], [x * (22 + a[0]), a[1], s * (21 + a[0])], [x * (22 + b[0]), b[1], s * (21 + b[0])], [x * (22 + b[0]), b[1], s * 12]], c)


# up goes from the rim to the top, round once about
static func _dome(up: float, round_: float, out: float) -> Array:
	var a := up * PI / 2
	var r := (10.4 + out) * cos(a)
	return [cos(round_ * TAU) * r, 14.0 + sin(a) * (5.6 + out), sin(round_ * TAU) * r]


# across a tunnel: [side, height]
static func _arch(f: float) -> Array:
	var a := f * PI
	return [cos(a) * 2.0, 0.35 + pow(sin(a), 0.6) * 3.45]


# ---------- things ----------

static func _things(m: MB) -> void:
	var gold := J.hex(GOLD)
	var bronze := J.hex("#7d5a2a")
	_statue(m, gold, bronze)
	for i in 12: # ribs of the dome
		var q = _dome(0, i / 12.0, 0.05)
		for j in 8:
			var p = _dome((j + 1) / 8.0, i / 12.0, 0.05)
			m.cone(q, p, 0.13, 0.13, bronze, 6)
			q = p
	for r in [0.0, 0.35, 0.66]:
		for i in 24:
			m.cone(_dome(r, i / 24.0, 0.05), _dome(r, (i + 1) / 24.0, 0.05), 0.1, 0.1, bronze, 6)
	m.ball(_dome(1, 0, 0.0), [1.0, 0.35, 1.0], gold, 8, 15)

	# names over the doors, each written so that it reads from the middle
	_neon(m, "THEATRE", [11.9, 10.6, 0], [0, 0, 1], 1.3, [1.0, 0.25, 0.4])
	_neon(m, "FISH BAR", [-11.9, 10.6, 0], [0, 0, -1], 1.3, [0.35, 0.65, 1.0])
	_neon(m, "HARBOUR", [0, 10.6, -11.9], [1, 0, 0], 1.3, [0.3, 1.0, 0.85])
	_neon(m, "GARDEN", [0, 10.6, 11.9], [-1, 0, 0], 1.3, [0.65, 1.0, 0.35])
	for q in [[11.88, 0, 0, 1], [-11.88, 0, 0, -1], [0, -11.88, 1, 0], [0, 11.88, -1, 0]]:
		_fan(m, [q[0], 9.25, q[1]], [q[2], 0, q[3]], 0.95, gold)

	for s in [-1.0, 1.0]:
		# banners in the corners of the atrium, with a golden fish on each
		for q in [[11.86, 7.6], [11.86, -7.6]]:
			var x: float = s * q[0]
			var z: float = q[1]
			m.fin([[x, 12.6, z - 1.1], [x, 12.6, z + 1.1], [x, 7.0, z + 1.1], [x, 6.2, z], [x, 7.0, z - 1.1]], J.hex("#7e1f2a"), J.hex("#a02c36"))
			m.cone([x, 12.65, z - 1.25], [x, 12.65, z + 1.25], 0.07, 0.07, gold, 7)
			_sign_fish(m, [x - s * 0.05, 9.7, z], [0, 0, 1], 0.75, gold)
		for x in [-9.5, 9.5]: # lamps on the big pillars
			for y in [3.2, 8.0]:
				_sconce(m, [x - signf(x) * 0.47, y, s * 9.5], [-signf(x), 0, 0], gold)
				_sconce(m, [x, y, s * 9.03], [0, 0, -s], gold)
			for y in [0.0, 4.98, 12.9]:
				m.box([x - 0.6, y, s * 9.5 - 0.6], [x + 0.6, y + 0.35, s * 9.5 + 0.6], gold)
		for z in [-9.0, -6.0, 6.0, 9.0]:
			_sconce(m, [s * 35.95, 5.6, z], [-s, 0, 0], gold)
		for x in [18.0, 26.0, 33.0]:
			for z in [-10.95, 10.95]:
				_sconce(m, [s * x, 7.2, z], [0, 0, -signf(z)], gold)
		for x in [-10.95, 10.95]:
			for z in [18.0, 25.0, 29.0]:
				_sconce(m, [x, 5.6, s * z], [-signf(x), 0, 0], gold)
		# frames of the great windows
		for i in 7:
			var x := -8.0 + i * 16.0 / 6
			m.cone([x, 1.0, s * 30.5], [x, 7.6, s * 30.5], 0.09, 0.09, bronze, 6)
		for i in 5:
			var a: float = PI * (i + 1) / 6.0
			m.cone([0, 1.0, s * 30.5], [cos(a) * 7.9, 1.0 + sin(a) * 6.6, s * 30.5], 0.07, 0.07, gold, 6)
		# hoops round the tunnels
		for x in [-1.0, 1.0]:
			for d in [12.2, 14.4, 16.6, 18.8]:
				_hoop(m, func(a): return [x * d, a[1], s * (21 + a[0])], bronze)
			for d in [12.2, 14.4, 16.6, 18.6]:
				_hoop(m, func(a): return [x * (22 + a[0]), a[1], s * d], bronze)
			_hoop(m, func(a): return [x * (22 + a[0]), a[1], s * (21 + a[0])], gold)
			for i in [2, 4, 6]: # and bars along them
				var a := _arch(i / 8.0)
				m.cone([x * 12, a[1], s * (21 + a[0])], [x * (22 + a[0]), a[1], s * (21 + a[0])], 0.05, 0.05, bronze, 5)
				m.cone([x * (22 + a[0]), a[1], s * (21 + a[0])], [x * (22 + a[0]), a[1], s * 12], 0.05, 0.05, bronze, 5)
			for q in [[15.5, 21.0], [22.0, 21.0], [22.0, 15.5]]:
				m.ball([x * q[0], 3.45, s * q[1]], [0.3, 0.16, 0.3], [0.8, 1.0, 0.95], 6, 11, 0.95)
	_theatre(m, gold)
	_bar(m, gold)
	_harbour(m, gold, bronze)
	_garden(m, gold)
	_city(m)


# a bronze fish leaps out of the waves with a pearl on its sword
static func _statue(m: MB, gold: Array, bronze: Array) -> void:
	m.cone([0, 1.0, 0], [0, 1.9, 0], 1.15, 0.85, J.hex("#2c3f42"), 8)
	m.cone([0, 1.9, 0], [0, 2.05, 0], 0.95, 0.95, gold, 8)
	for i in 11:
		var a := i * TAU / 11
		var q := [cos(a) * 0.62, 2.0, sin(a) * 0.62]
		for j in 5:
			var f := (j + 1) / 5.0
			var p := [cos(a + f * 0.9) * (0.62 + 0.45 * sin(f * 2.6)), 2.0 + 1.5 * f - 0.8 * f * f, sin(a + f * 0.9) * (0.62 + 0.45 * sin(f * 2.6))]
			m.cone(q, p, 0.16 * (1.1 - f), 0.16 * (1.0 - f) + 0.01, J.mix(bronze, J.hex("#4f8f80"), 0.5), 6)
			q = p
	var t := MB.new()
	FishData.make_sword(t)
	var turn := Basis.from_euler(Vector3(1.38, 0.5, 0)) * 2.15
	var at := Vector3(0, 4.5, 0)
	for i in t.v.size():
		m.v.append(turn * t.v[i] + at)
		m.n.append((turn * t.n[i]).normalized())
		var l := t.c[i].get_luminance()
		m.c.append(Color(0.5 + 0.42 * l, 0.36 + 0.34 * l, 0.14 + 0.2 * l, 0.2))
		m.x.append(Vector2.ZERO)
	var tip := turn * Vector3(0, 0.05, -1.7) + at
	m.ball([tip.x, tip.y + 0.55, tip.z], 0.62, [0.95, 1.0, 0.92], 12, 21, 0.75)
	J.torus(m, [tip.x, tip.y + 0.55, tip.z], 0.86, 0.06, gold, [0.3, 1.0, 0.2])
	J.torus(m, [tip.x, tip.y + 0.55, tip.z], 0.86, 0.05, gold, [1.0, 0.2, 0.3])


# letters as strokes on a grid two wide and four high
const LETTERS := {
	"A": [[0, 0, 0, 3, 1, 4, 2, 3, 2, 0], [0, 1.8, 2, 1.8]], "B": [[0, 0, 0, 4, 1.4, 4, 2, 3.4, 2, 2.6, 1.4, 2.1, 0, 2.1], [1.4, 2.1, 2, 1.5, 2, 0.6, 1.4, 0, 0, 0]],
	"D": [[0, 0, 0, 4, 1.2, 4, 2, 3.1, 2, 0.9, 1.2, 0, 0, 0]], "E": [[2, 0, 0, 0, 0, 4, 2, 4], [0, 2.1, 1.5, 2.1]], "F": [[0, 0, 0, 4, 2, 4], [0, 2.1, 1.5, 2.1]],
	"G": [[2, 3.3, 1.4, 4, 0.6, 4, 0, 3.3, 0, 0.7, 0.6, 0, 1.4, 0, 2, 0.7, 2, 1.8, 1.1, 1.8]], "H": [[0, 0, 0, 4], [2, 0, 2, 4], [0, 2.1, 2, 2.1]], "I": [[1, 0, 1, 4]],
	"N": [[0, 0, 0, 4, 2, 0, 2, 4]], "O": [[0.6, 0, 0, 0.7, 0, 3.3, 0.6, 4, 1.4, 4, 2, 3.3, 2, 0.7, 1.4, 0, 0.6, 0]],
	"R": [[0, 0, 0, 4, 1.4, 4, 2, 3.4, 2, 2.6, 1.4, 2.1, 0, 2.1], [1.1, 2.1, 2, 0]], "S": [[2, 3.4, 1.4, 4, 0.6, 4, 0, 3.4, 0, 2.7, 0.6, 2.1, 1.4, 2.0, 2, 1.4, 2, 0.6, 1.4, 0, 0.6, 0, 0, 0.6]],
	"T": [[1, 0, 1, 4], [0, 4, 2, 4]], "U": [[0, 4, 0, 0.7, 0.6, 0, 1.4, 0, 2, 0.7, 2, 4]],
}


# neon tubes. right is the reader's right, high the height of a letter
static func _neon(m: MB, text: String, at: Array, right: Array, high: float, c: Array) -> void:
	var k := high / 4.0
	var x := -(text.length() * 2.9 - 0.9) / 2.0
	var side := -x * k + 0.35 # a dark board with a golden edge behind the letters
	var back := [-right[2] * -0.07, right[0] * -0.07]
	var board := []
	for q in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
		board.append([at[0] + right[0] * side * q[0] + back[0], at[1] + q[1] * (high * 0.5 + 0.28), at[2] + right[2] * side * q[0] + back[1]])
	m.fin(board, [0.02, 0.05, 0.06])
	for i in 4:
		m.cone(board[i], board[(i + 1) % 4], 0.05, 0.05, J.hex(GOLD), 5)
	for letter in text:
		for line in LETTERS.get(letter, []):
			for i in line.size() / 2 - 1:
				var p := []
				for j in [i, i + 1]:
					var u: float = (x + line[j * 2]) * k
					p.append([at[0] + right[0] * u, at[1] + (line[j * 2 + 1] - 2) * k, at[2] + right[2] * u])
				m.cone(p[0], p[1], 0.07, 0.07, c, 6, 1.0)
		x += 2.9


# a half circle of golden rays, the mark of the whole place
static func _fan(m: MB, at: Array, right: Array, r: float, gold: Array) -> void:
	for i in 9:
		var a := PI * i / 8.0
		var l := r * (1.0 if i % 2 == 0 else 0.72)
		m.cone([at[0], at[1], at[2]], [at[0] + right[0] * cos(a) * l * 1.5, at[1] + sin(a) * l, at[2] + right[2] * cos(a) * l * 1.5], 0.05, 0.025, gold, 5)
	m.ball(at, 0.16, [1.0, 0.85, 0.5], 6, 9, 0.9)


static func _sign_fish(m: MB, at: Array, right: Array, s: float, c: Array) -> void:
	var p := func(x: float, y: float) -> Array: return [at[0] + right[0] * x * s, at[1] + y * s, at[2] + right[2] * x * s]
	var body := []
	for i in 14:
		var a := i * TAU / 14
		body.append(p.call(cos(a), sin(a) * 0.5))
	m.fin(body, c, null, 0.15)
	m.fin([p.call(-0.8, 0.0), p.call(-1.5, 0.55), p.call(-1.3, 0.0), p.call(-1.5, -0.55)], c, null, 0.15)


# a lamp like an open shell. out is the way off the wall
static func _sconce(m: MB, at: Array, out: Array, gold: Array) -> void:
	var right := [-out[2], 0, out[0]]
	for i in 7:
		var a := PI * (0.12 + 0.76 * i / 6.0)
		var tip := [at[0] + right[0] * cos(a) * 0.42 + out[0] * 0.24, at[1] + sin(a) * 0.62, at[2] + right[2] * cos(a) * 0.42 + out[2] * 0.24]
		m.cone([at[0], at[1], at[2]], tip, 0.035, 0.075, gold if i % 2 else [1.0, 0.86, 0.55, 0.9], 5)
	m.ball([at[0] + out[0] * 0.08, at[1], at[2] + out[2] * 0.08], 0.12, gold, 5, 8)


static func _hoop(m: MB, put: Callable, c: Array) -> void:
	for i in 10:
		m.cone(put.call(_arch(i / 10.0)), put.call(_arch((i + 1) / 10.0)), 0.11, 0.11, c, 6)


static func _theatre(m: MB, gold: Array) -> void:
	var red := J.hex("#a3202c")
	var deep := J.hex("#5e0f1a")
	for x in [21.0, 23.2, 25.4]:
		for z in [-1.0, 1.0]:
			for i in 5:
				var c: float = z * (2.5 + i)
				m.box([x - 0.3, 0.32, c - 0.42], [x + 0.4, 0.5, c + 0.42], red)
				m.box([x - 0.44, 0.32, c - 0.42], [x - 0.28, 1.1, c + 0.42], red)
				m.box([x - 0.4, 0.0, c + 0.42], [x + 0.36, 0.72, c + 0.5], gold)
	for s in [-1.0, 1.0]: # curtains, drawn to the sides
		for i in 9:
			var z0: float = s * (4.6 + i * 0.5)
			var z1: float = s * (5.1 + i * 0.5)
			var d := 0.22 if i % 2 else -0.05
			var e := -0.05 if i % 2 else 0.22
			m.fin([[35.6 - d, 8.9, z0], [35.6 - e, 8.9, z1], [35.6 - e, 1.2, z1], [35.6 - d, 1.2, z0]], red if i % 2 else deep, deep)
	for i in 12: # and a frill along the top
		var z := -9.0 + i * 1.5
		m.fin([[35.2, 8.95, z], [35.2, 8.95, z + 1.5], [35.2, 7.9, z + 1.4], [35.2, 7.5, z + 0.75], [35.2, 7.9, z + 0.1]], red, gold)
	_neon(m, "THE BENDS", [35.8, 5.6, 0], [0, 0, 1], 0.95, [1.0, 0.8, 0.35])
	for i in 9: # a shell for the band
		var a := PI * i / 8.0
		m.cone([35.7, 1.2, 0], [35.4, 1.2 + sin(a) * 3.2, cos(a) * 3.6], 0.12, 0.3, J.hex("#e9b7a4") if i % 2 else J.hex("#c98776"), 7)
	for i in 10: # footlights
		m.ball([29.2, 1.26, -8.0 + i * 2.0], [0.16, 0.13, 0.2], [1.0, 0.9, 0.6], 5, 8, 0.95)


static func _bar(m: MB, gold: Array) -> void:
	for z in 7:
		m.cone([-30.3, 1.2, -4.5 + z * 1.5], [-30.3, 1.95, -4.5 + z * 1.5], 0.05, 0.05, gold, 6)
		m.cone([-30.3, 1.95, -4.5 + z * 1.5], [-30.3, 2.08, -4.5 + z * 1.5], 0.27, 0.27, J.hex("#a3202c"), 12)
	var glass := [[0.35, 1.0, 0.55, 0.45], [1.0, 0.6, 0.2, 0.45], [0.4, 0.75, 1.0, 0.45], [1.0, 0.3, 0.5, 0.45]]
	for y in [2.6, 3.5, 4.4]: # bottles on three shelves
		m.box([-35.95, y - 0.08, -5.0], [-35.4, y, 5.0], J.hex("#5b3a22"))
		for i in 24:
			var z: float = -4.7 + i * 0.41
			var h := 0.36 + 0.16 * fmod(i * 0.618 + y, 1.0)
			var c: Array = glass[int(i * 7 + y * 3) % 4]
			m.cone([-35.65, y, z], [-35.65, y + h, z], 0.09, 0.09, c, 7)
			m.cone([-35.65, y + h, z], [-35.65, y + h + 0.18, z], 0.035, 0.035, c, 5)
	_neon(m, "THE NET", [-35.8, 6.3, 0], [0, 0, -1], 1.0, [1.0, 0.35, 0.75])
	for s in [-1.0, 1.0]: # a neon fish on either side
		var q := []
		for i in 15:
			var a := i * TAU / 14
			q.append([-35.85, 6.3 + sin(a) * 0.42, s * 6.2 + cos(a) * 0.85])
		for i in 14:
			m.cone(q[i], q[i + 1], 0.05, 0.05, [0.35, 0.95, 1.0], 6, 1.0)
		m.cone([-35.85, 6.3, s * 7.05], [-35.85, 6.8, s * 7.6], 0.05, 0.05, [0.35, 0.95, 1.0], 6, 1.0)
		m.cone([-35.85, 6.3, s * 7.05], [-35.85, 5.8, s * 7.6], 0.05, 0.05, [0.35, 0.95, 1.0], 6, 1.0)


static func _harbour(m: MB, gold: Array, bronze: Array) -> void:
	var hull := J.hex("#6c7f7c")
	var o := [0, 0.4, -23.5]
	m.ball(o, 1.85, func(_a, b, _c): return gold if absf(b) < 0.09 else J.mix(hull, bronze, clampf(0.4 - b * 0.5, 0.0, 1.0)), 16, 27)
	for q in [[0, 1, 0], [1, 0, 0], [-1, 0, 0]]: # portholes
		var d := Vector3(q[0], 0, 1.0 if q[1] else 0.25).normalized()
		for w in [[1.72, 1.98, 0.72, gold, 0.0], [1.9, 2.03, 0.52, [1.0, 0.9, 0.6], 0.9]]:
			m.cone([o[0] + d.x * w[0], o[1] + 0.15, o[2] + d.z * w[0]], [o[0] + d.x * w[1], o[1] + 0.15, o[2] + d.z * w[1]], w[2], w[2] * 0.94, w[3], 18, w[4])
	for i in 8:
		var a := i * TAU / 8 + 0.2
		m.ball([cos(a) * 1.3, 1.72, o[2] + sin(a) * 1.3], 0.09, gold, 5, 7)
		if i % 2:
			m.cone([cos(a) * 1.2, -0.9, o[2] + sin(a) * 1.2], [cos(a) * 1.7, -1.5, o[2] + sin(a) * 1.7], 0.12, 0.16, bronze, 7)
	m.cone([0, 2.15, o[2]], [0, 2.5, o[2]], 0.55, 0.5, gold, 14)
	for i in 14: # the chain it hangs on
		J.torus(m, [0, 2.75 + i * 0.46, o[2]], 0.2, 0.06, bronze, [1.0, 0.0, 0.0] if i % 2 else [0.0, 0.0, 1.0], 1.35)
	J.torus(m, [0, 8.6, o[2]], 0.7, 0.14, gold, [0.0, 0.0, 1.0])
	for x in [-6.6, 6.6]: # bollards
		for z in [-20.8, -26.2]:
			m.cone([x, 0, z], [x, 0.55, z], 0.2, 0.16, J.hex("#23323a"), 10)
			m.ball([x, 0.6, z], [0.28, 0.13, 0.28], gold, 6, 11)


static func _garden(m: MB, gold: Array) -> void:
	m.cone([0, -1.5, 23.5], [0, 0.4, 23.5], 2.0, 2.1, J.hex("#5f8f86"), 18)
	m.ball([0, 0.4, 23.5], [1.95, 0.3, 1.95], J.hex("#3f6b34"), 7, 19)
	var bark := J.hex("#6b4a3a")
	var pink := J.hex("#ff8fb0")
	m.cone([0, 0.3, 23.5], [0.1, 3.4, 23.5], 0.5, 0.34, bark, 10)
	m.cone([0.1, 3.4, 23.5], [0, 6.0, 23.5], 0.34, 0.2, bark, 9)
	for i in 9: # a tree of coral
		var a := i * 2.4
		var y := 2.7 + i * 0.36
		var l := 2.6 - i * 0.12
		var tip := [cos(a) * l, y + 1.4, 23.5 + sin(a) * l]
		m.cone([0, y, 23.5], tip, 0.17, 0.07, bark, 7)
		for j in 5:
			var b := j * 2.4 + i
			m.ball([tip[0] + cos(b) * 0.55, tip[1] + 0.2 * sin(b * 2), tip[2] + sin(b) * 0.55], [0.55, 0.36, 0.55], J.mix(pink, J.hex("#c9527f"), fmod(j * 0.37 + i * 0.21, 1.0)), 6, 9)
	for q in [[-9.9, 29.2, 3.4], [9.9, 29.0, 3.0], [-9.8, 22.0, 2.6], [9.9, 19.4, 2.8], [-6.7, 29.4, 2.2], [6.8, 29.4, 2.6]]:
		J.kelp(m, [q[0], 0.0, q[1]], q[2])
	for q in [[-8.1, 1.2, 28.0], [8.1, 1.2, 28.0], [-8.05, 1.3, 24.95]]:
		J.kelp(m, q, 1.5)
		m.ball([q[0], q[1], q[2]], [0.55, 0.12, 0.45], J.hex("#3f6b34"), 5, 11)
	for i in 16: # lights strung over the pond
		var f := i / 15.0
		m.ball([-10.8 + f * 21.6, 7.9 - sin(f * PI) * 1.1, 20.4], 0.1, [[1.0, 0.85, 0.5], [0.6, 1.0, 0.6]][i % 2], 5, 7, 1.0)
		m.ball([-10.8 + f * 21.6, 7.9 - sin(f * PI) * 1.1, 26.8], 0.1, [[0.6, 1.0, 0.6], [1.0, 0.85, 0.5]][i % 2], 5, 7, 1.0)


# the rest of the city, out in the dark. Nobody gets there
static func _city(m: MB) -> void:
	var h := func(n: float) -> float: return fposmod(sin(n * 127.1) * 43758.5, 1.0)
	var bed := J.hex("#1c3a3c")
	for i in 20: # the sea bed
		var a := i * TAU / 20
		var b := (i + 1) * TAU / 20
		m.tri([0, -2.5, 0], [cos(a) * 130, -2.5, sin(a) * 130], [cos(b) * 130, -2.5, sin(b) * 130], bed)
	for i in 26: # rocks and weed beside the tunnels
		var a := i * TAU / 26 + 0.1
		var r: float = 33.0 + 9 * h.call(i)
		var x := cos(a) * r * 1.25
		var z := sin(a) * r * 1.05
		m.ball([x, -2.5, z], [1.0 + 1.6 * h.call(i + 40), 0.6 + 1.3 * h.call(i + 60), 1.0 + 1.4 * h.call(i + 80)], J.hex("#2b4a4a"), 6, 9)
		J.kelp(m, [x + 1.8, -2.5, z + 1.0], 4.0 + 4 * h.call(i + 20))
	var stone := J.hex("#24464b")
	for i in 22:
		var a: float = i * TAU / 22 + 0.12 * h.call(i)
		var r: float = 60.0 + 30 * h.call(i + 5)
		var x := cos(a) * r
		var z := sin(a) * r
		var w: float = 4.0 + 3.5 * h.call(i + 9)
		var top: float = 12.0 + 26 * h.call(i + 13)
		var y := -2.5
		for step in 3: # each storey block a little narrower than the one below
			var up: float = lerpf(y, top, [0.55, 0.6, 1.0][step])
			var s: float = w * [1.0, 0.74, 0.46][step]
			m.box([x - s, y, z - s], [x + s, up, z + s], J.mix(stone, J.hex("#3b6a66"), step * 0.3))
			m.box([x - s - 0.2, up - 0.5, z - s - 0.2], [x + s + 0.2, up, z + s + 0.2], J.hex("#6e5a30"))
			var lit: Array = [[1.0, 0.82, 0.45], [0.55, 1.0, 0.9], [1.0, 0.7, 0.4]][i % 3]
			var rows := int((up - y - 1.5) / 2.1)
			for row in rows:
				for col in int(s * 2 / 1.5):
					var u := -s + 0.9 + col * 1.5
					var v := y + 1.0 + row * 2.1
					if h.call(i * 31 + row * 7 + col * 3 + step * 101) < 0.42: # the two sides that face us
						var sx := x - signf(x) * (s + 0.04)
						m.fin([[sx, v, z + u - 0.3], [sx, v, z + u + 0.3], [sx, v + 1.2, z + u + 0.3], [sx, v + 1.2, z + u - 0.3]], lit, null, 0.85)
					if h.call(i * 17 + row * 5 + col * 11 + step * 57) < 0.42:
						var sz := z - signf(z) * (s + 0.04)
						m.fin([[x + u - 0.3, v, sz], [x + u + 0.3, v, sz], [x + u + 0.3, v + 1.2, sz], [x + u - 0.3, v + 1.2, sz]], lit, null, 0.85)
			y = up
		m.cone([x, top, z], [x, top + 6 + 5 * h.call(i + 3), z], 0.5, 0.05, J.hex("#8a6d35"), 6)
		m.ball([x, top + 0.8, z], 0.9, [[1.0, 0.35, 0.4], [0.35, 1.0, 0.9], [1.0, 0.8, 0.35]][i % 3], 6, 9, 1.0)
