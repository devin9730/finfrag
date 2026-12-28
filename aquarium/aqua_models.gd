# The shapes that only the aquarium needs. Things stand on y = 0 and face the viewer, who looks along -z.
class_name AquaModels
extends RefCounted


static func _shade(a: String, b: String) -> Callable:
	return func(_x, y, _z): return J.mix(J.hex(a), J.hex(b), J.cl(0.5 + y * 0.5, 0.0, 1.0))


static func lionfish() -> ArrayMesh:
	var m := MB.new(J.tail_aux())
	var red := J.hex("#b8322c")
	var pale := J.hex("#fbeadb")
	var dark := J.hex("#6d1518")
	m.loft([[-0.74, 0.07, 0.07, 0.0], [-0.6, 0.18, 0.18, 0.0], [-0.32, 0.27, 0.32, 0.01], [0.0, 0.25, 0.32, 0.02], [0.35, 0.14, 0.19, 0.03], [0.62, 0.05, 0.09, 0.04]], func(_t, u, p):
		var band := sin(p[2] * 24.0 + p[1] * 3.0)
		return pale if band > 0.25 or u < -0.75 else J.mix(red, dark, J.cl(u * 0.6, 0.0, 1.0)))
	for i in 11: # the tall striped spines on its back
		var z := -0.42 + i * 0.075
		var h := 0.62 + 0.2 * sin(i * 0.5 + 0.6)
		var y := 0.27
		for k in 6:
			m.cone([0, y + h * k / 6.0, z + k * 0.035], [0, y + h * (k + 1) / 6.0, z + (k + 1) * 0.035], 0.018 - k * 0.002, 0.016 - k * 0.002, red if k % 2 else pale, 5)
		if i < 10:
			m.fin([[0, y, z], [0, y + h * 0.5, z + 0.1], [0, y + h * 0.42, z + 0.17], [0, y, z + 0.075]], red, pale)
	J.both(func(s):
		for i in 9: # fans of feathers on both sides
			var a := -1.0 + i * 0.27
			var l := 0.85 - absf(i - 4) * 0.05
			var tip := [s * (0.2 + l * cos(a) * 0.75), -0.05 + sin(a) * l, -0.1 + l * 0.55]
			var mid := [s * (0.2 + l * cos(a) * 0.38), -0.05 + sin(a) * l * 0.5, -0.2 + l * 0.28]
			m.cone([s * 0.2, -0.05, -0.25], mid, 0.02, 0.016, dark, 5)
			m.cone(mid, tip, 0.016, 0.004, pale, 5)
			m.fin([[s * 0.2, -0.05, -0.25], [mid[0], mid[1] + 0.09, mid[2]], [tip[0] * 0.92, tip[1] * 0.92, tip[2] * 0.9], [mid[0], mid[1] - 0.05, mid[2]]], red if i % 2 else dark, pale)
		m.cone([s * 0.09, 0.2, -0.62], [s * 0.16, 0.42, -0.72], 0.022, 0.004, red, 5))
	m.fin([[0, 0.03, 0.55], [0, 0.4, 0.95], [0, 0.32, 1.12], [0, 0.05, 1.2], [0, -0.26, 1.1], [0, -0.32, 0.93]], red, pale)
	m.fin([[0, -0.24, 0.05], [0, -0.55, 0.32], [0, -0.42, 0.48], [0, -0.12, 0.42]], dark, pale)
	J.eyes(m, 0.155, 0.1, -0.55, 0.075, dark)
	return m.done()


# seed changes the spots, so that eggs do not all look alike
static func egg(kind: int, seed_: int) -> ArrayMesh:
	var m := MB.new()
	var base: Array = J.hex(["#f4e6c8", "#cdb6ea", "#ffd873"][kind])
	var spot: Array = J.hex(["#7fb7a6", "#6a3fb0", "#c2362c"][kind])
	m.ball([0, 0, 0], [0.5, 0.66, 0.5], func(a, b, c):
		var p := Vector3(a, b, c).normalized()
		for i in 13:
			var y := 1 - 2 * (i + 0.5) / 13.0
			var an := i * 2.4 + seed_ * 1.7
			var q := Vector3(cos(an) * sqrt(1 - y * y), y, sin(an) * sqrt(1 - y * y))
			if p.distance_to(q) < 0.2 + 0.09 * sin(i * 3.1 + seed_):
				return spot
		return base, 26, 37)
	return m.done()


static func shell() -> ArrayMesh:
	var m := MB.new()
	m.fin([[0, 0, 0], [0.2, 0.05, 0.03], [0.24, 0.2, 0.08], [0.08, 0.28, 0.06], [-0.1, 0.16, 0.03]], J.hex("#f4e6c8"), J.WHITE)
	return m.done()


# the food tin, standing upright with its holes on top
static func shaker() -> ArrayMesh:
	var m := MB.new()
	var red := J.hex("#e2382d")
	var tin := J.hex("#ffc62e")
	var steel := J.hex("#c9d3d6")
	J.lathe(m, 0, 0, [[0.0, -0.75], [0.46, -0.75], [0.5, -0.7], [0.5, 0.48], [0.47, 0.55]], func(i, j):
		if i == 0 or i == 1:
			return steel
		return tin if fmod(j, 8.0) < 4.0 else red, 32)
	J.lathe(m, 0, 0, [[0.53, 0.5], [0.53, 0.72], [0.42, 0.8], [0.0, 0.82]], func(_i, _j): return steel, 32)
	J.lathe(m, 0, 0, [[0.505, -0.3], [0.505, 0.22]], func(_i, _j): return J.hex("#fff6dc"), 32)
	for i in 7:
		var a := i / 6.0 * TAU
		var r := 0.0 if i == 6 else 0.22
		m.ball([cos(a) * r, 0.815, sin(a) * r], [0.05, 0.02, 0.05], J.INK, 5, 9)
	# a fish on the label
	m.ball([-0.03, -0.04, 0.5], [0.17, 0.09, 0.03], J.hex("#0d4752"), 7, 13)
	m.fin([[0.1, -0.04, 0.52], [0.27, 0.08, 0.5], [0.22, -0.04, 0.51], [0.27, -0.16, 0.5]], J.hex("#0d4752"))
	m.ball([-0.12, -0.02, 0.53], 0.018, J.WHITE, 4, 7)
	return m.done()


static func sponge() -> ArrayMesh:
	var m := MB.new()
	m.box([-0.6, -0.35, -0.16], [0.6, 0.35, 0.12], J.hex("#ffd23f"))
	m.box([-0.6, -0.35, 0.12], [0.6, 0.35, 0.22], J.hex("#3f9b57"))
	for i in 22:
		var x := -0.5 + fmod(i * 0.618, 1.0) * 1.0
		var y := -0.28 + fmod(i * 0.377, 1.0) * 0.56
		m.ball([x, y, 0.22], [0.045, 0.045, 0.012], J.hex("#2f7a43"), 4, 7)
	return m.done()


static func poop() -> ArrayMesh:
	var m := MB.new()
	for i in 3:
		m.ball([sin(i * 2.0) * 0.02, 0.05 + i * 0.075, 0], [0.13 - i * 0.035, 0.06, 0.13 - i * 0.035], _shade("#4a3216", "#7a5626"), 6, 11)
	return m.done()


static func pellet() -> ArrayMesh:
	var m := MB.new()
	m.ball([0, 0, 0], [0.075, 0.06, 0.075], _shade("#8a3d17", "#d9772f"), 5, 8)
	return m.done()


# sand, frame, lamp and the table the tank stands on
static func tank() -> ArrayMesh:
	var m := MB.new()
	var sand := func(x: float, z: float) -> float: return 0.1 + 0.1 * sin(x * 0.9) * cos(z * 1.3) + 0.05 * sin(x * 2.3 + z) + 0.14 * (-z / 2.7)
	var n := 70
	for i in n:
		for j in 12:
			var x0 := -8.7 + 17.4 * i / n
			var x1 := -8.7 + 17.4 * (i + 1) / n
			var z0 := -2.9 + 5.8 * j / 12
			var z1 := -2.9 + 5.8 * (j + 1) / 12
			# a little wider at the back, so that it fills the picture there too
			var w0 := 1 + (2.9 - z0) * 0.0455
			var w1 := 1 + (2.9 - z1) * 0.0455
			var a := [x0 * w0, sand.call(x0, z0), z0]
			var b := [x0 * w1, sand.call(x0, z1), z1]
			var c := [x1 * w1, sand.call(x1, z1), z1]
			var d := [x1 * w0, sand.call(x1, z0), z0]
			var k := fmod(absf(sin(i * 12.9 + j * 78.2) * 437.5), 1.0)
			var col := J.mix(J.hex("#d9b878"), J.hex("#f3dda6"), k)
			if k > 0.93:
				col = J.hex(["#e2382d", "#59b6ff", "#fff6dc"][i % 3])
			m.tri(a, b, c, col)
			m.tri(a, c, d, col)
	m.box([-8.7, -0.55, 2.85], [8.7, 0.12, 2.9], J.hex("#d9b878")) # the sand seen through the front
	var black := J.hex("#1c2529")
	m.box([-9.0, -0.95, -3.1], [9.0, -0.5, 3.1], black)
	for s in [-1.0, 1.0]:
		m.box([minf(s * 8.75, s * 9.0), -0.6, 2.85], [maxf(s * 8.75, s * 9.0), 9.3, 3.1], black)
	m.box([-9.0, 9.05, 2.9], [9.0, 9.3, 3.1], black)
	m.box([-30, -1.6, -6], [30, -0.95, 6], J.hex("#7a4a2a"))
	m.box([-30, -8, 5.6], [30, -1.6, 6], J.hex("#5b351d"))
	return m.done()


static func decor(id: String) -> ArrayMesh:
	var m := MB.new()
	match id:
		"plant":
			for i in 9:
				var a := i * 0.7
				var h := 1.0 + 0.5 * sin(i * 1.9)
				var q := [cos(a) * 0.1, 0.05, sin(a) * 0.1]
				var o := [cos(a) * 0.45, h, sin(a) * 0.35]
				m.fin([q, [(q[0] + o[0]) * 0.5 - 0.12, h * 0.55, o[2] * 0.5], o, [(q[0] + o[0]) * 0.5 + 0.12, h * 0.5, o[2] * 0.5 + 0.05]], J.hex("#12a150"), J.hex("#86f06a"))
			J.lathe(m, 0, 0, [[0.3, 0.0], [0.28, 0.12], [0.0, 0.16]], func(_i, _j): return J.hex("#3b3f46"), 14)
		"sign":
			m.cone([0, 0, 0], [0, 1.0, 0], 0.05, 0.05, J.hex("#8a5a33"), 7)
			m.box([-0.5, 0.75, -0.04], [0.5, 1.45, 0.04], J.hex("#fff6dc"))
			J.torus(m, [0, 1.1, 0.06], 0.27, 0.035, J.hex("#e2382d"), [0, 0, 1])
			m.ball([-0.03, 1.1, 0.05], [0.14, 0.07, 0.02], J.INK, 6, 11)
			m.fin([[0.08, 1.1, 0.07], [0.2, 1.18, 0.07], [0.2, 1.02, 0.07]], J.INK)
			m.cone([-0.19, 0.91, 0.08], [0.19, 1.29, 0.08], 0.03, 0.03, J.hex("#e2382d"), 6)
		"pot":
			# lying on its side, open to the right, with a bite out of the rim
			for i in 26:
				for k in 7:
					var a0 := i / 26.0 * TAU
					var a1 := (i + 1) / 26.0 * TAU
					if k == 6 and i > 4 and i < 10:
						continue
					var r0: float = [0.28, 0.45, 0.58, 0.62, 0.56, 0.44, 0.5][k]
					var r1: float = [0.45, 0.58, 0.62, 0.56, 0.44, 0.5, 0.56][k]
					var x0 := -0.75 + k * 0.2
					var c := J.mix(J.hex("#a9502c"), J.hex("#d98350"), fmod(i * 0.37 + k * 0.21, 1.0) * 0.5 + (0.4 if k == 3 else 0.0))
					var p := func(x, r, a): return [x, 0.52 + sin(a) * r, cos(a) * r]
					m.tri(p.call(x0, r0, a0), p.call(x0 + 0.2, r1, a0), p.call(x0 + 0.2, r1, a1), c)
					m.tri(p.call(x0, r0, a0), p.call(x0 + 0.2, r1, a1), p.call(x0, r0, a1), c)
			m.fin([[0.75, 0.05, 0.4], [1.05, 0.02, 0.5], [1.0, 0.16, 0.62], [0.8, 0.14, 0.6]], J.hex("#c96f42"))
		"wood":
			var bark := J.hex("#5e4028")
			var light := J.hex("#9c7349")
			var l := [[-1.3, 0.18, 0.1], [-0.5, 0.42, 0.0], [0.3, 0.55, -0.1], [1.0, 1.0, 0.0], [1.35, 1.55, 0.1]]
			for i in 4:
				m.cone(l[i], l[i + 1], 0.27 - i * 0.05, 0.22 - i * 0.05, bark, 9, 0.0, light)
			m.cone([-0.4, 0.45, 0], [-0.7, 1.25, 0.2], 0.15, 0.05, bark, 7, 0.0, light)
			m.cone([-0.7, 1.25, 0.2], [-0.5, 1.7, 0.15], 0.06, 0.01, light, 6)
			m.cone([0.35, 0.55, -0.1], [0.3, 1.35, -0.4], 0.14, 0.03, bark, 7, 0.0, light)
			m.cone([-1.0, 0.28, 0.05], [-1.4, 0.0, 0.5], 0.14, 0.05, bark, 7)
			for i in 9:
				m.ball([-0.9 + i * 0.2, 0.5 + 0.1 * sin(i), 0.12], [0.13, 0.06, 0.12], J.hex("#5f9b45"), 5, 8)
		"coral":
			J.coral(m, [-0.5, 0, 0.1], 1.25, J.hex("#ff5f8f"))
			J.coral(m, [0.45, 0, -0.2], 1.5, J.hex("#ff9a3c"))
			J.coral(m, [0.1, 0, 0.45], 0.8, J.hex("#a86bff"))
			m.ball([0.95, 0.2, 0.3], [0.32, 0.27, 0.32], func(a, b, _c): return J.hex("#4fd0b4") if sin(a * 22) * sin(b * 22) > 0 else J.hex("#2b8f7c"), 14, 23)
			m.ball([-1.0, 0.12, 0.2], [0.26, 0.2, 0.26], _shade("#8a5a33", "#c98d55"), 6, 11)
		"skull":
			var bone := _shade("#b5a582", "#f3ead2")
			m.ball([0, 1.05, -0.1], [0.82, 0.78, 0.85], bone, 16, 25)
			m.ball([0, 0.5, 0.3], [0.52, 0.42, 0.42], bone, 10, 17)
			J.both(func(s):
				m.ball([s * 0.32, 0.98, 0.62], [0.22, 0.24, 0.14], J.hex("#17110f"), 9, 15)
				m.ball([s * 0.55, 0.62, 0.35], [0.2, 0.16, 0.25], bone, 7, 11))
			m.fin([[0, 0.86, 0.76], [-0.1, 0.62, 0.74], [0.1, 0.62, 0.74]], J.hex("#17110f"))
			for i in 6:
				m.box([-0.33 + i * 0.112, 0.2, 0.55], [-0.245 + i * 0.112, 0.42, 0.72], J.hex("#f3ead2"))
			m.fin([[0.25, 1.75, 0.2], [0.36, 1.5, 0.52], [0.31, 1.48, 0.53], [0.18, 1.74, 0.22]], J.hex("#4b3f2c"))
		"chest":
			var wood := J.hex("#7b4a24")
			var gold := J.hex("#ffc62e")
			m.box([-0.75, 0, -0.45], [0.75, 0.62, 0.45], wood)
			for x in [-0.72, 0.0, 0.62]:
				m.box([x - 0.05, 0, -0.48], [x + 0.1, 0.64, 0.48], J.hex("#3a4750"))
			for i in 26:
				m.ball([-0.6 + fmod(i * 0.618, 1.0) * 1.2, 0.64 + 0.09 * fmod(i * 0.37, 1.0), -0.33 + fmod(i * 0.77, 1.0) * 0.66], [0.11, 0.035, 0.11], gold + [0.25], 5, 9)
			m.ball([0.35, 0.76, 0.1], 0.1, J.hex("#e2382d") + [0.3], 4, 6)
			m.box([-0.1, 0.36, 0.45], [0.12, 0.6, 0.53], gold)
		"chest_lid":
			for i in 8:
				var a := i / 8.0 * PI
				var b := (i + 1) / 8.0 * PI
				var c := J.mix(J.hex("#7b4a24"), J.hex("#96602f"), (i % 2) * 1.0)
				var p := func(x, an): return [x, sin(an) * 0.34, 0.45 - cos(an) * 0.45]
				m.tri(p.call(-0.77, a), p.call(0.77, a), p.call(0.77, b), c)
				m.tri(p.call(-0.77, a), p.call(0.77, b), p.call(-0.77, b), c)
				for s in [-0.77, 0.77]:
					m.tri([s, 0, 0.45], p.call(s, a), p.call(s, b), J.hex("#5f381a"))
				for x in [-0.72, 0.0, 0.62]:
					m.tri([x - 0.05, p.call(0, a)[1] + 0.015, p.call(0, a)[2]], [x + 0.1, p.call(0, a)[1] + 0.015, p.call(0, a)[2]], [x + 0.1, p.call(0, b)[1] + 0.015, p.call(0, b)[2]], J.hex("#3a4750"))
					m.tri([x - 0.05, p.call(0, a)[1] + 0.015, p.call(0, a)[2]], [x + 0.1, p.call(0, b)[1] + 0.015, p.call(0, b)[2]], [x - 0.05, p.call(0, b)[1] + 0.015, p.call(0, b)[2]], J.hex("#3a4750"))
		"diver":
			var suit := _shade("#8a6a3e", "#d3a968")
			var brass := J.BRASS
			J.both(func(s):
				m.cone([s * 0.17, 0.15, 0], [s * 0.15, 0.75, 0], 0.15, 0.17, J.hex("#b68a4f"), 10)
				m.box([s * 0.17 - 0.14, 0, -0.13], [s * 0.17 + 0.14, 0.17, 0.28], J.IRON)
				m.cone([s * 0.3, 1.25, 0], [s * 0.55, 0.92, 0.12], 0.12, 0.1, J.hex("#b68a4f"), 9)
				m.ball([s * 0.58, 0.87, 0.15], 0.1, J.hex("#e2382d"), 6, 9))
			m.ball([0, 1.02, 0], [0.33, 0.42, 0.25], suit, 11, 17)
			J.lathe(m, 0, 0, [[0.35, 1.3], [0.26, 1.42]], func(_i, _j): return brass, 18)
			m.ball([0, 1.68, 0], 0.33, brass, 13, 21)
			m.ball([0, 1.68, 0.2], [0.19, 0.19, 0.17], J.hex("#0d2a33"), 9, 15)
			J.torus(m, [0, 1.68, 0.31], 0.19, 0.03, J.hex("#ffe08a"), [0, 0, 1])
			J.both(func(s): J.torus(m, [s * 0.31, 1.68, 0.05], 0.1, 0.022, J.hex("#ffe08a"), [1, 0, 0]))
			m.cone([0.58, 0.87, 0.15], [0.78, 1.75, 0.3], 0.025, 0.02, J.IRON, 6)
			m.box([-0.13, 0.78, -0.42], [0.13, 1.3, -0.2], J.IRON)
		"castle":
			var stone := func(i, j): return J.hex("#8b93a8") if fmod(i + j, 2.0) < 1.0 else J.hex("#a4abc0")
			for t in [[-1.35, 0.0, 0.42, 1.9], [1.35, 0.0, 0.42, 1.55], [0.35, -0.55, 0.5, 2.7]]:
				var h: float = t[3]
				J.lathe(m, t[0], t[1], [[t[2] * 1.1, 0.0], [t[2], 0.25], [t[2], h * 0.4], [t[2], h * 0.7], [t[2], h], [t[2] * 1.2, h + 0.05], [t[2] * 1.2, h + 0.22]], stone, 18)
				J.lathe(m, t[0], t[1], [[t[2] * 1.28, h + 0.2], [t[2] * 0.6, h + 0.68], [0.0, h + 1.15]], func(_i, _j): return J.hex("#c2413a"), 18)
				m.cone([t[0], h + 1.1, t[1]], [t[0], h + 1.5, t[1]], 0.02, 0.015, J.IRON, 5)
				m.fin([[t[0], h + 1.5, t[1]], [t[0] + 0.42, h + 1.4, t[1]], [t[0], h + 1.27, t[1]]], J.hex("#ffc62e"))
				m.ball([t[0], h * 0.68, t[1] + t[2] * 0.97], [0.11, 0.2, 0.05], [0.05, 0.07, 0.1], 7, 11)
			for i in 9:
				if absf(i - 4) > 1:
					m.box([-1.1 + i * 0.245, 0, -0.1], [-0.86 + i * 0.245, 1.05, 0.22], stone.call(i, 0))
				else:
					m.box([-1.1 + i * 0.245, 0.75, -0.1], [-0.86 + i * 0.245, 1.05, 0.22], stone.call(i, 1))
				if i % 2 == 0:
					m.box([-1.1 + i * 0.245, 1.05, -0.05], [-0.86 + i * 0.245, 1.25, 0.2], stone.call(i, 1))
			for i in 6:
				m.ball([-1.5 + i * 0.6, 0.06, 0.35 + 0.1 * sin(i * 2.0)], [0.2, 0.12, 0.17], J.hex("#4f8a4a"), 5, 8)
		"ship":
			# a broken hull that leans, with a hole to swim through
			var plank := func(i: int) -> Array: return J.hex(["#5a3a20", "#6b4728", "#4c301a"][i % 3])
			for s in [-1.0, 1.0]:
				for i in 16:
					for k in 5:
						if s > 0 and i in [6, 7, 8] and k in [1, 2, 3]:
							continue
						if i > 13 and k > 2:
							continue
						var p := func(a: int, b: int) -> Array:
							var x := -2.5 + a * 0.32
							var f := a / 16.0
							var w := 0.78 * sin(clampf(f * 1.15 + 0.12, 0, 1) * PI * 0.5) * (1.0 if f < 0.7 else 1.0 - (f - 0.7) * 2.9)
							var y := 0.02 + b * 0.27 + 0.35 * pow(absf(f - 0.45) * 2, 2.2) * (b / 5.0)
							return [x, y, s * w * (0.25 + 0.75 * sin(b / 5.0 * PI * 0.5))]
						m.tri(p.call(i, k), p.call(i + 1, k), p.call(i + 1, k + 1), plank.call(k + i / 4))
						m.tri(p.call(i, k), p.call(i + 1, k + 1), p.call(i, k + 1), plank.call(k + i / 4))
			for i in 9:
				if i != 4:
					m.box([-2.1 + i * 0.42, 1.1, -0.62], [-1.74 + i * 0.42, 1.16, 0.62], plank.call(i))
			m.box([-2.5, 1.2, -0.6], [-1.7, 1.95, 0.6], plank.call(1))
			m.box([-2.55, 1.95, -0.65], [-1.65, 2.03, 0.65], plank.call(2))
			for z in [-0.3, 0.05]:
				m.box([-1.72, 1.4, z], [-1.68, 1.75, z + 0.25], [1.0, 0.78, 0.35, 0.8])
			m.cone([-0.5, 1.0, 0], [-0.25, 3.7, 0], 0.1, 0.06, plank.call(0), 9)
			m.cone([-1.4, 2.95, 0.05], [0.85, 2.75, 0.05], 0.05, 0.05, plank.call(1), 7)
			m.cone([1.1, 1.0, 0], [1.35, 2.1, 0], 0.09, 0.08, plank.call(0), 9)
			m.cone([2.3, 1.3, 0], [3.3, 1.95, 0], 0.07, 0.03, plank.call(1), 7)
			for i in 5: # what is left of the sail
				var x := -1.25 + i * 0.4
				m.fin([[x, 2.9 - i * 0.03, 0.08], [x + 0.4, 2.87 - i * 0.03, 0.08], [x + 0.38, 1.9 + 0.35 * sin(i * 2.1), 0.3], [x + 0.05, 1.75 + 0.3 * cos(i * 1.7), 0.32]], J.hex("#d9cfb4"), J.hex("#a89f86"))
			m.ball([-0.3, 2.4, 0.33], [0.17, 0.18, 0.03], J.INK, 7, 11)
			m.fin([[-0.25, 3.7, 0], [0.45, 3.55, 0.05], [0.4, 3.25, 0.05], [-0.27, 3.32, 0]], J.INK)
			for i in 7:
				m.ball([-2.2 + i * 0.75, 0.05, 0.75 + 0.15 * sin(i * 2.4)], [0.28, 0.12, 0.2], J.hex("#4f8a4a") if i % 2 else J.hex("#c9a45e"), 5, 8)
	return m.done()
