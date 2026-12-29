# The Lost City: Atlantis, built upwards. A hollow stepped pyramid stands in the middle, with a shaft that throws you
# from its heart up to the temple on top. Round it runs a sunken canal, over the outer streets an aqueduct on arches,
# and in the corners are towers. Stones held up by crystals are the last steps to the temple roof.
# Floors: canal -2.5, streets 0, terrace 4, aqueduct and bridges 8, temple and floating stones 12, tower tops 13, and
# the temple roof 17.2. The whole is 72 by 62 metres.
class_name ArenaTheLostCity
extends RefCounted

const ROOF := 17.2
const CYAN := [0.35, 1.0, 0.95]
const AMBER := [1.0, 0.66, 0.24]


static func build_the_lost_city(k):
	var stone = J.mat("#d9cdb0", 15.0)
	var pale = J.mat("#efe7d2", 15.0)
	var warm = J.mat("#c9a77c", 15.0)
	var wet = J.mat("#7fa79c", 15.0)
	var mosaic = J.mat("#e6dcc0", 16.0)
	var gold = J.mat("#c8973a", 2.0)
	var glow = J.mat("#5ffff0", 6.0)
	var ember = J.mat("#ffb04a", 6.0)
	k.tall = 24.0 # bots find their way up here too

	k.b(-20, -3.5, -19.5, 20, 0, 19.5, mosaic)
	k.b(-24, -4.5, -23.5, 24, -2.5, 23.5, wet)
	k.sym(func(_side, _s2, b):
		# streets beyond the canal, and what keeps everybody in
		b.call(24, -4.5, -31, 36, 0, 31, warm)
		b.call(-24, -4.5, -31, 24, 0, -23.5, warm)
		b.call(35.3, 0, -31, 36, 1.5, 31, stone)
		b.call(-36, 0, -31, 36, 1.5, -30.3, stone)
		b.call(36, 0, -32, 37, 30, 32, null)
		b.call(-37, 0, -32, 37, 30, -31, null)
		b.call(-37, 29, -32, 37, 30, 0, null)

		# ---- the pyramid. Every storey is a ring round the shaft, with ways in from the outside
		for z in [-1.0, 1.0]:
			b.call(4, 0, z * 2, 12, 4, z * 12, stone)
			b.call(z * 2, 0, -12, z * 4, 4, -4, stone)
			b.call(4, 4, z * 1.4, 8.5, 8, z * 8.5, pale)
			b.call(z * 1.4, 4, -8.5, z * 4, 8, -4, pale)
			b.call(4, 8, z * 1.4, 5.5, 12, z * 5.5, stone)
		b.call(4, 3.2, -2, 12, 4, 2, stone)
		b.call(-2, 3.2, -12, 2, 4, -4, stone)
		b.call(4, 6.8, -1.4, 8.5, 8, 1.4, pale)
		b.call(-1.4, 6.8, -8.5, 1.4, 8, -4, pale)
		b.call(4, 10.8, -1.4, 5.5, 12, 1.4, stone)
		b.call(-4, 8, -5.5, 4, 12, -4, stone)
		for y in [4.0, 8.0, 12.0]: # ledges inside the shaft
			b.call(2.6, y - 0.6, -4, 4, y, 4, mosaic)
			b.call(-2.6, y - 0.6, -4, 2.6, y, -2.6, mosaic)
			b.call(2.54, y - 0.4, -2.6, 2.62, y - 0.2, 2.6, glow, 1)
			b.call(-2.6, y - 0.4, -2.62, 2.6, y - 0.2, -2.54, glow, 1)
		b.call(11.95, 3.6, -12.05, 12.05, 3.8, 12.05, gold, 1)
		b.call(-12.05, 3.6, -12.05, 12.05, 3.8, -11.95, gold, 1)
		b.call(8.45, 7.6, -8.55, 8.55, 7.8, 8.55, gold, 1)
		b.call(-8.55, 7.6, -8.55, 8.55, 7.8, -8.45, gold, 1)
		# outside stairs: streets to terrace, terrace to the bridges, and up to the temple
		for i in 8:
			b.call(3, 0, -18.4 + i * 0.8, 7, 0.5 * (i + 1), -17.6 + i * 0.8, pale)
			b.call(8.5, 4, 1.6 + i * 0.9, 10.4, 4.5 + i * 0.5, 2.5 + i * 0.9, stone)
			b.call(-2.2 + i * 0.75, 8, -7.3, -1.45 + i * 0.75, 8.5 + i * 0.5, -5.5, pale)

		# ---- the temple
		for c in [[4.7, 4.7], [4.7, 1.6], [4.7, -1.6], [4.7, -4.7], [1.6, -4.7], [-1.6, -4.7]]:
			b.call(c[0] - 0.4, 12, c[1] - 0.4, c[0] + 0.4, 16.4, c[1] + 0.4, null)
		b.call(0, 16.4, -6, 6, ROOF, 6, pale)
		b.call(5.7, ROOF, -6, 6, ROOF + 0.5, -2.2, gold)
		b.call(5.7, ROOF, 2.2, 6, ROOF + 0.5, 6, gold)

		# ---- the canal: bridges over it and steps out of it
		b.call(20, -0.4, -2.5, 24, 0, 2.5, stone)
		b.call(-2.5, -0.4, -23.5, 2.5, 0, -19.5, stone)
		for q in [-1.0, 1.0]:
			b.call(20, -0.4, q * 11.4, 24, 0, q * 13.6, stone)
			for i in 5:
				b.call(20, -2.5, q * (4.0 + i * 0.9), 21.4, -2.0 + i * 0.5, q * (4.9 + i * 0.9), pale)
				b.call(q * (6.0 + i * 0.9), -2.5, -23.5, q * (6.9 + i * 0.9), -2.0 + i * 0.5, -22.1, pale)
			b.call(23.9, -0.5, q * 2.5, 24.02, -0.3, q * 23.5, glow, 1)
			b.call(19.98, -0.5, q * 2.5, 20.1, -0.3, q * 19.5, glow, 1)
			b.call(q * 2.5, -0.5, -23.52, q * 24, -0.3, -23.4, glow, 1)
			b.call(q * 2.5, -0.5, -19.6, q * 20, -0.3, -19.48, glow, 1)
			# pavilions, with planks from the terrace to their roofs
			b.call(14.4, 3.5, q * 6.4, 19.2, 4, q * 11.2, pale)
			for x in [14.5, 18.5]:
				for z in [6.5, 10.5]:
					b.call(x, 0, q * z, x + 0.6, 3.5, q * (z + 0.6), warm)
			b.call(12, 3.75, q * 8.0, 14.4, 4, q * 9.6, J.mat("#8d6238", 3.0))

		# ---- the aqueduct, with the bridge to the pyramid and a long stair up from the street
		b.call(29.5, 7.4, -23, 32.5, 8, 23, stone)
		b.call(-27.5, 7.4, -28, 27.5, 8, -25, stone)
		for q in [-1.0, 1.0]:
			b.call(29.5, 8, q * 1.4, 29.8, 8.5, q * 23, pale)
		b.call(32.2, 8, -23, 32.5, 8.5, 17.2, pale)
		b.call(32.2, 8, 18.6, 32.5, 8.5, 23, pale)
		b.call(-27.5, 8, -28, 27.5, 8.5, -27.7, pale)
		b.call(2.0, 8, -25.3, 27.5, 8.5, -25, pale)
		b.call(-27.5, 8, -25.3, -2.0, 8.5, -25, pale)
		for z in [-18.0, -11.0, -4.0, 4.0, 11.0, 18.0]:
			b.call(30.1, 0, z - 0.7, 31.9, 7.4, z + 0.7, warm)
		for x in [-21.0, -14.0, -7.0, 7.0, 14.0, 21.0]:
			b.call(x - 0.7, 0, -27.4, x + 0.7, 7.4, -25.6, warm)
		b.call(8.5, 7.5, -1.3, 29.5, 8, 1.3, pale)
		for x in [14.0, 18.6, 25.6]:
			b.call(x - 0.45, 0, -0.45, x + 0.45, 7.5, 0.45, warm)
		for i in 16:
			b.call(32.5, 0, 4.0 + i * 0.9, 35.0, 0.5 * (i + 1), 4.9 + i * 0.9, stone)

		# ---- towers in two corners. The other two are the same thing turned round
		for q in [-1.0, 1.0]:
			for x in [27.5, 33.1]:
				for z in [23.0, 28.6]:
					b.call(x, 0, q * z, x + 1.4, 17.4, q * (z + 1.4), stone)
			b.call(27.5, 7.4, q * 23, 34.5, 8, q * 30, mosaic)
			b.call(27.5, 12.4, q * 23, 29.7, 13, q * 30, mosaic)
			b.call(32.3, 12.4, q * 23, 34.5, 13, q * 30, mosaic)
			b.call(29.7, 12.4, q * 23, 32.3, 13, q * 25.2, mosaic)
			b.call(29.7, 12.4, q * 27.8, 32.3, 13, q * 30, mosaic)
			b.call(27.2, 17.4, q * 22.7, 34.8, 18.1, q * 30.3, pale)
			b.call(27.45, 12.55, q * 22.9, 34.55, 12.8, q * 23.0, ember, 1)
			b.call(27.4, 12.55, q * 23, 27.5, 12.8, q * 30, ember, 1)

		# ---- floating stones on the way to the roof, and smaller ones to rest on
		for q in [[0.93, 0.4], [0.72, 0.72], [0.4, 0.93]]:
			b.call(-2.7 * q[0], 11.2, -16 - 2.7 * q[1], 2.7 * q[0], 12, -16 + 2.7 * q[1], mosaic)
			b.call(16.5 - 2.2 * q[0], 11.3, -15 - 2.2 * q[1], 16.5 + 2.2 * q[0], 12, -15 + 2.2 * q[1], mosaic)

		# cover in the outer streets
		b.call(25.6, 0, -9.6, 26.9, 1.2, -6.0, stone)
		b.call(25.6, 0, 14.4, 26.9, 1.2, 18.0, stone)
		b.call(14.6, 0, -15.8, 16.0, 1.2, -14.4, pale)
		b.call(-12.0, 0, -15.8, -8.4, 1.1, -14.8, pale))

	# up. The shaft throws you from the heart of the pyramid into the temple
	k.pad([0.0, 0.0, 0.0], [3.3, 12.0, 0.0])
	k.pad([26.0, 0.0, -12.5], [31.0, 8.0, -12.5])
	k.pad([-26.0, 0.0, 12.5], [-31.0, 8.0, 12.5])
	k.pad([-14.0, -2.5, -21.4], [-14.0, 8.0, -26.5])
	k.pad([14.0, -2.5, 21.4], [14.0, 8.0, 26.5])
	k.pad([0.0, 8.0, -26.4], [0.0, 12.0, -17.0])
	k.pad([0.0, 8.0, 26.4], [0.0, 12.0, 17.0])
	k.pad([0.0, 12.0, -14.8], [0.0, ROOF, -4.0])
	k.pad([0.0, 12.0, 14.8], [0.0, ROOF, 4.0])
	k.pad([16.8, 4.0, -8.8], [16.5, 12.0, -14.4])
	k.pad([-16.8, 4.0, 8.8], [-16.5, 12.0, 14.4])
	for s in [-1.0, 1.0]:
		k.pad([s * 31.0, 8.0, 26.5], [s * 33.4, 13.0, 26.5])
		k.pad([s * 31.0, 8.0, -26.5], [s * 33.4, 13.0, -26.5])
	k.tele([31.0, 0.0, -26.5], [-28.6, 13.0, 28.9], -PI / 4)
	k.tele([-31.0, 0.0, 26.5], [28.6, 13.0, -28.9], PI * 0.75)

	k.l([0.0, 2.6, 0.0], CYAN, 9.0)
	k.l([0.0, 6.6, 0.0], CYAN, 8.0)
	k.l([0.0, 10.4, 0.0], CYAN, 8.0)
	k.l([0.0, 15.6, 0.0], [1.3, 1.05, 0.65], 11.0)
	for s in [-1.0, 1.0]:
		k.l([s * 8.0, 2.6, 0.0], AMBER, 7.0)
		k.l([0.0, 2.6, s * 8.0], AMBER, 7.0)
		for q in [-1.0, 1.0]:
			k.l([s * 16.8, 3.0, q * 8.8], AMBER, 7.5)
			k.l([s * 31.0, 6.4, q * 26.5], AMBER, 9.0)
			k.l([s * 31.0, 11.6, q * 26.5], CYAN, 8.0)
			k.l([s * 31.0, 15.6, q * 26.5], [1.1, 0.85, 0.5], 9.0)
			k.l([s * 31.0, 6.2, q * 14.5], AMBER, 9.0)
			k.l([s * 31.0, 6.2, q * 7.5], AMBER, 8.0)
			k.l([s * 10.5, 6.2, q * 26.5], AMBER, 9.0)
			k.l([s * 17.5, 6.2, q * 26.5], AMBER, 8.0)
			k.l([s * 22.0, -0.8, q * 17.0], CYAN, 8.5)
			k.l([s * 22.0, -0.8, q * 7.5], CYAN, 7.5)
			k.l([s * 12.0, -0.8, q * 21.5], CYAN, 8.5)

	var two := func(n: String, x: float, y: float, z: float) -> void:
		k.i(n, [x, y, z])
		k.i(n, [-x, y, -z])
	k.i("frenzy", [0.0, ROOF, 0.0]) # the best is right at the top, where everybody can see you take it
	two.call("w6", 28.7, 13.0, -26.5)
	two.call("h100", -28.7, 13.0, -26.5)
	two.call("s100", 22.2, -2.5, 0.0)
	two.call("w5", 3.2, 12.0, 3.2)
	two.call("w4", 3.1, 0.0, -3.1)
	two.call("w4", 31.0, 8.0, 5.0)
	two.call("w5", 27.0, 0.0, -18.0)
	two.call("w7", 19.5, 8.0, 0.0)
	two.call("w7", -22.0, -2.5, -21.4)
	two.call("w3", 10.3, 4.0, -10.3)
	two.call("w3", 26.8, 0.0, 6.0)
	two.call("w2", 16.8, 0.0, -8.8)
	two.call("w2", 0.0, 0.0, -15.5)
	two.call("s50", 7.0, 8.0, 7.0)
	two.call("s50", 16.5, 12.0, -16.0)
	two.call("s50", 13.0, 0.0, -29.2)
	two.call("h50", 16.8, 4.0, 8.8)
	two.call("h50", 3.3, 8.0, 3.3)
	two.call("h50", 34.0, 0.0, -14.0)
	for i in 3:
		two.call("s5", 11.0 + i * 2.0, 8.0, 0.6)
		two.call("h25", 31.0, 8.0, -3.0 - i * 2.0)
		two.call("s5", 9.0 + i * 1.6, 8.0, -26.5)
		two.call("h25", 6.0 + i * 2.0, 0.0, 0.0)
	two.call("a4", 3.3, 4.0, 3.3)
	two.call("a6", 20.0, 8.0, -26.5)
	two.call("a5", 10.3, 4.0, -5.0)
	two.call("a2", 34.0, 0.0, 0.0)
	two.call("a7", 10.0, 0.0, -17.0)
	two.call("a3", 22.2, -2.5, 14.0)
	two.call("a1", -20.0, 0.0, -29.0)
	for q in [[14.0, 0.0, 15.5], [27.0, 0.0, 10.0], [27.0, 0.0, -3.0], [-10.4, 4.0, -10.4], [31.0, 8.0, -18.0], [-18.0, 8.0, -26.5], [0.0, 0.0, -29.0], [22.2, -2.5, 10.0]]:
		k.s(q[0], q[1], q[2])
		k.s(-q[0], q[1], -q[2])

	for q in [-1.0, 1.0]:
		k.vent([q * 2.3, 0.0, q * 2.3], 16.0, 22, 0.35, 0.12, [0.5, 1.0, 0.95])
		k.vent([q * 22.0, -2.5, q * -9.0], 14.0, 14, 0.5, 0.13)
		k.vent([q * 10.0, -2.5, q * 21.5], 14.0, 14, 0.5, 0.13)
	k.menu = [[-25.5, 9.8, 20.5], -0.88]
	k.deco = _things


# ---------- things ----------

static func _things(m: MB) -> void:
	var white := J.hex("#efe8d6")
	var gold := J.hex("#d6a03c")
	_temple(m, white, gold)
	for s in [-1.0, 1.0]:
		for q in [-1.0, 1.0]:
			_tower(m, s * 31.0, q * 26.5, white, gold)
		# arches under the aqueduct
		for i in 7:
			_arch(m, [s * 29.6, 0, -21.5 + i * 7.17], [0, 0, 1], white)
			_arch(m, [-21.5 + i * 7.17, 0, s * 25.1], [1, 0, 0], white)
		# floating stones hang on crystals
		for f in [[0.0, 11.2, s * -16.0, 2.7], [s * 16.5, 11.3, s * -15.0, 2.2]]:
			_crystal(m, [f[0], f[1] - 1.5, f[2]], f[3] * 0.42, 1.5, CYAN)
			for i in 5:
				var a := i * TAU / 5
				_crystal(m, [f[0] + cos(a) * f[3] * 0.62, f[1] - 0.6, f[2] + sin(a) * f[3] * 0.62], 0.26, 0.8, CYAN)
			m.cone([f[0], f[1] - 0.95, f[2]], [f[0], f[1] + 0.02, f[2]], f[3] * 0.35, f[3] * 0.96, J.hex("#a89a7c"), 14)
		# braziers of orichalcum beside every way in
		for w in [[12.4, 2.7], [12.4, -2.7]]:
			_brazier(m, [s * w[0], 0, w[1]], gold)
			_brazier(m, [w[1], 0, s * w[0]], gold)
			_brazier(m, [s * 8.9, 4, w[1] * 0.72 - 0.6], gold)
		for z in [-13.6, -11.4, 11.4, 13.6, -2.5, 2.5]:
			for x in [20.0, 24.0]:
				m.cone([s * x, -0.4, z], [s * x, 0.9, z], 0.16, 0.13, white, 8)
				m.ball([s * x, 1.05, z], 0.2, gold, 6, 10)
		# a fish king watches from either end, far outside
		_king(m, s, white, gold)
		# broken columns lying about
		for w in [[26.4, -21.0, 0.4], [33.6, -8.0, 1.2], [-17.5, -29.2, 0.2], [17.6, -17.4, 0.9]]:
			var x: float = s * w[0]
			var z: float = s * w[1]
			var a: float = w[2]
			for i in 3:
				var d := i * 1.05 - 1.0
				m.cone([x + cos(a) * d, 0.42, z + sin(a) * d], [x + cos(a) * (d + 0.96), 0.42, z + sin(a) * (d + 0.96)], 0.42, 0.42, white if i != 1 else J.hex("#c9bfa4"), 12)
		for w in [[34.6, -20.0, 3.0], [34.4, 24.0, 2.6], [24.7, 20.5, 2.4], [-6.0, -29.8, 3.2], [9.0, -30.0, 2.6], [13.2, 13.0, 1.8], [19.0, -18.6, 2.0]]:
			J.kelp(m, [s * w[0], 0.0, s * w[1]], w[2])
		for w in [[23.4, -20.4, "#ff8f7d", 1.0], [20.6, 16.5, "#b58cff", 0.8], [-17.0, -20.1, "#ffb95e", 0.9], [34.4, -3.0, "#ff8f7d", 0.9]]:
			J.coral(m, [s * w[0], -2.5 if absf(w[0]) < 24.0 else 0.0, s * w[1]], w[3], J.hex(w[2]))
	# the light in the shaft
	for i in 6:
		var a := i * TAU / 6
		_crystal(m, [cos(a) * 1.5, 0.5 + 0.25 * (i % 2), sin(a) * 1.5], 0.22, 0.75, CYAN)
	_outside(m, white, gold)


# a tall eight sided crystal that glows from inside
static func _crystal(m: MB, at: Array, r: float, high: float, c: Array) -> void:
	for i in 6:
		var a := i * TAU / 6
		var b := (i + 1) * TAU / 6
		var p := [at[0] + cos(a) * r, at[1] + high * 0.15, at[2] + sin(a) * r]
		var q := [at[0] + cos(b) * r, at[1] + high * 0.15, at[2] + sin(b) * r]
		var shade: float = 0.72 + 0.28 * absf(sin(a * 1.5 + 0.6))
		var d := [c[0] * shade, c[1] * shade, c[2] * shade]
		m.tri(p, q, [at[0], at[1] + high, at[2]], d, d, [0.95, 1.0, 1.0], 0.75)
		m.tri(p, q, [at[0], at[1] - high, at[2]], d, d, d, 0.75)


# a fluted column with a base and a capital
static func _column(m: MB, x: float, z: float, y: float, top: float, r: float, white: Array, gold: Array) -> void:
	m.box([x - r * 1.35, y, z - r * 1.35], [x + r * 1.35, y + r * 0.5, z + r * 1.35], white)
	m.cone([x, y + r * 0.5, z], [x, top - r * 1.1, z], r, r * 0.84, white, 12)
	for i in 12:
		var a := (i + 0.5) * TAU / 12
		m.cone([x + cos(a) * r, y + r * 0.5, z + sin(a) * r], [x + cos(a) * r * 0.84, top - r * 1.1, z + sin(a) * r * 0.84], r * 0.12, r * 0.1, J.hex("#c7bda2"), 4)
	m.cone([x, top - r * 1.1, z], [x, top - r * 0.5, z], r * 0.9, r * 1.35, gold, 12)
	m.box([x - r * 1.45, top - r * 0.5, z - r * 1.45], [x + r * 1.45, top, z + r * 1.45], white)


static func _temple(m: MB, white: Array, gold: Array) -> void:
	for c in [[4.7, 4.7], [4.7, 1.6], [4.7, -1.6], [4.7, -4.7], [1.6, -4.7], [-1.6, -4.7]]:
		for s in [-1.0, 1.0]:
			_column(m, s * c[0], s * c[1], 12.0, 16.4, 0.4, white, gold)
	for s in [-1.0, 1.0]: # a golden rail and lamps on the roof, which stays free to stand on
		for q in [-1.0, 1.0]:
			m.cone([s * -2.2, ROOF + 0.05, q * 5.95], [s * -6.0, ROOF + 0.05, q * 5.95], 0.12, 0.12, gold, 6)
			_crystal(m, [s * 5.7, ROOF + 1.5, q * 5.7], 0.4, 1.0, AMBER)
			m.cone([s * 5.7, ROOF, q * 5.7], [s * 5.7, ROOF + 0.5, q * 5.7], 0.5, 0.3, gold, 8)
		# waves along the edge of the roof
		for i in 12:
			var z := -5.5 + i * 1.0
			J.torus(m, [s * 6.06, 16.8, z], 0.24, 0.05, gold, [1.0, 0.0, 0.0])
			J.torus(m, [z, 16.8, s * 6.06], 0.24, 0.05, gold, [0.0, 0.0, 1.0])
	# the heart of the city floats over everything
	_crystal(m, [0, 23.2, 0], 1.25, 3.2, CYAN)
	for i in 3:
		J.torus(m, [0, 23.2, 0], 2.0 + i * 0.45, 0.07, gold, [[0.3, 1.0, 0.0], [-0.4, 1.0, 0.5], [0.1, 1.0, -0.6]][i])


static func _tower(m: MB, x: float, z: float, white: Array, gold: Array) -> void:
	for i in 6: # a stepped cone of a roof
		m.cone([x, 18.1 + i * 0.62, z], [x, 18.72 + i * 0.62, z], 3.6 - i * 0.6, 3.3 - i * 0.6, J.hex("#2c8f95") if i % 2 else J.hex("#3aa9a8"), 12)
	_crystal(m, [x, 23.3, z], 0.55, 1.4, AMBER)
	for s in [-1.0, 1.0]:
		for q in [-1.0, 1.0]:
			m.box([x + s * 2.8 - 0.78, 7.95, z + q * 2.8 - 0.78], [x + s * 2.8 + 0.78, 8.3, z + q * 2.8 + 0.78], gold)
			m.box([x + s * 2.8 - 0.78, 17.0, z + q * 2.8 - 0.78], [x + s * 2.8 + 0.78, 17.4, z + q * 2.8 + 0.78], gold)
		_arch(m, [x + s * 3.45, 0, z], [0, 0, 1], white, 2.1, 7.3)
		_arch(m, [x, 0, z + s * 3.45], [1, 0, 0], white, 2.1, 7.3)
	J.torus(m, [x, 12.98, z], 1.72, 0.09, CYAN + [0.9], [0.0, 1.0, 0.0])


# a round arch between two pillars, along the way right points
static func _arch(m: MB, at: Array, right: Array, c: Array, r := 2.75, top := 7.3) -> void:
	var q := []
	for i in 13:
		var a := PI * i / 12.0
		q.append([at[0] + right[0] * cos(a) * r, top - r + sin(a) * r, at[2] + right[2] * cos(a) * r])
	for i in 12:
		m.cone(q[i], q[i + 1], 0.3, 0.3, c if i % 2 else J.mix(c, J.hex("#a8926a"), 0.35), 6)


static func _brazier(m: MB, at: Array, gold: Array) -> void:
	m.cone(at, [at[0], at[1] + 0.9, at[2]], 0.11, 0.09, gold, 8)
	m.cone([at[0], at[1] + 0.9, at[2]], [at[0], at[1] + 1.2, at[2]], 0.12, 0.36, gold, 12)
	_crystal(m, [at[0], at[1] + 1.35, at[2]], 0.2, 0.5, AMBER)


# a crowned fish of stone with a trident, thirty metres high
static func _king(m: MB, s: float, white: Array, gold: Array) -> void:
	var t := MB.new()
	FishData.make_hammer(t)
	var turn := Basis.from_euler(Vector3(1.45, 0.0 if s > 0 else PI, 0)) * 10.5
	var at := Vector3(0, 11.0, s * 47.0)
	for i in t.v.size():
		m.v.append(turn * t.v[i] + at)
		m.n.append((turn * t.n[i]).normalized())
		var l := t.c[i].get_luminance()
		m.c.append(Color(0.34 + 0.36 * l, 0.42 + 0.34 * l, 0.4 + 0.3 * l, 0.0))
		m.x.append(Vector2.ZERO)
	m.box([-9, -4, s * 47 - 7], [9, 1.5, s * 47 + 7], J.hex("#8d9c8c"))
	var x := 8.4 * s
	var z := s * 43.5
	m.cone([x, -3, z], [x, 24, z], 0.42, 0.36, gold, 10)
	for i in [-1.0, 0.0, 1.0]:
		m.cone([x + i * 1.9, 24.0, z], [x + i * 1.9, 28.0 + (1.4 if i == 0.0 else 0.0), z], 0.3, 0.02, gold, 8)
	m.cone([x - 2.1, 24.0, z], [x + 2.1, 24.0, z], 0.32, 0.32, gold, 8)
	for i in 9: # its crown
		var a := i * TAU / 9
		m.cone([cos(a) * 2.3, 20.4, s * 47 + sin(a) * 2.3], [cos(a) * 2.9, 23.4, s * 47 + sin(a) * 2.9], 0.5, 0.05, gold, 6)
	m.cone([0, 19.6, s * 47], [0, 20.8, s * 47], 2.4, 2.5, gold, 16)


# the drowned land all round: terraces, ruins and a mountain that still glows
static func _outside(m: MB, white: Array, gold: Array) -> void:
	var h := func(n: float) -> float: return fposmod(sin(n * 127.1) * 43758.5, 1.0)
	var sand := J.hex("#8fae98")
	for i in 24:
		var a := i * TAU / 24
		var b := (i + 1) * TAU / 24
		m.tri([0, -4.4, 0], [cos(a) * 140, -4.4, sin(a) * 140], [cos(b) * 140, -4.4, sin(b) * 140], sand)
	for i in 26:
		var a: float = i * TAU / 26 + 0.12 * h.call(i)
		var r: float = 52.0 + 34 * h.call(i + 5)
		var x := cos(a) * r
		var z := sin(a) * r
		if absf(x) < 14.0 and absf(z) < 60.0:
			continue # the kings stand here
		var w: float = 4.0 + 3.0 * h.call(i + 9)
		var y := -4.4
		var n: int = 2 + int(3.0 * h.call(i + 31))
		for j in n: # stepped houses, each with a row of columns
			var s: float = w * (1.0 - 0.24 * j)
			m.box([x - s, y, z - s], [x + s, y + 3.6, z + s], J.mix(J.hex("#7f9c92"), J.hex("#b4b49a"), h.call(i + j * 7)))
			for c in int(s):
				var u: float = -s + 0.8 + c * 2.0
				if u < s and h.call(i * 3 + c + j * 11) > 0.25:
					var sx: float = x - signf(x) * (s + 0.3)
					m.cone([sx, y, z + u], [sx, y + 3.4, z + u], 0.3, 0.26, white, 6)
				if u < s and h.call(i * 5 + c + j * 13) > 0.72:
					var gx: float = x - signf(x) * (s + 0.05)
					m.fin([[gx, y + 1, z + u + 0.6], [gx, y + 1, z + u + 1.3], [gx, y + 2.6, z + u + 1.3], [gx, y + 2.6, z + u + 0.6]], AMBER, null, 0.85)
			y += 3.6
		if i % 3 == 0:
			m.ball([x, y, z], [w * 0.5, w * 0.42, w * 0.5], J.hex("#3aa9a8"), 8, 15)
			m.cone([x, y + w * 0.4, z], [x, y + w * 0.4 + 2.6, z], 0.22, 0.04, gold, 6)
		elif i % 3 == 1:
			_crystal(m, [x, y + 3.0, z], 0.8, 2.2, CYAN)
	for i in 30: # lone columns, some of them broken
		var a: float = i * 2.4
		var r: float = 42.0 + 12 * h.call(i + 77)
		var x := cos(a) * r * 1.05
		var z := sin(a) * r
		if absf(x) < 13.0:
			continue
		var high: float = 3.0 + 9 * h.call(i + 50)
		m.cone([x, -4.4, z], [x + 0.4 * h.call(i), high, z], 0.75, 0.6, white, 10)
		if high > 7.0:
			m.box([x - 1.0, high, z - 1.0], [x + 1.4, high + 0.6, z + 1.0], white)
		J.kelp(m, [x + 2.0, -4.4, z + 1.0], 5.0 + 5 * h.call(i + 3))
	var peak := [-88.0, -4.4, -72.0] # the mountain
	for j in 6:
		m.cone([peak[0], peak[1] + j * 9.0, peak[2]], [peak[0], peak[1] + (j + 1) * 9.0, peak[2]], 44.0 - j * 6.6, 37.4 - j * 6.6, J.mix(J.hex("#4d6a66"), J.hex("#6d5348"), j / 5.0), 14)
	m.cone([peak[0], peak[1] + 53.6, peak[2]], [peak[0], peak[1] + 54.4, peak[2]], 4.2, 3.6, [1.0, 0.45, 0.15], 14, 0.9)
