# Hats, glasses and trails for every fish, in the arena and in the tank. They are bought once with doubloons and
# then every fish may wear them. Prices are here, and so is where each kind of fish has its head and its eyes.
# An outfit is a dictionary: {"hat": id, "glasses": id, "trail": id}, with nothing in it for what is not worn.
class_name Wardrobe
extends RefCounted

const KINDS := [["hat", "Hats"], ["glasses", "Glasses"], ["trail", "Trails"]]
const ITEMS := {
	"hat": [
		{"id": "paper", "name": "Paper hat", "cost": 30, "bio": "Yesterday's news. Do not get it wet."},
		{"id": "party", "name": "Party hat", "cost": 60, "bio": "It is always somebody's birthday."},
		{"id": "cone", "name": "Traffic cone", "cost": 120, "bio": "Found at the bottom of every river."},
		{"id": "beanie", "name": "Propeller beanie", "cost": 250, "bio": "The propeller turns. It does not help."},
		{"id": "chef", "name": "Chef's hat", "cost": 450, "bio": "Which side of the menu are you on?"},
		{"id": "cowboy", "name": "Cowboy hat", "cost": 800, "bio": "For herding sea horses."},
		{"id": "pirate", "name": "Pirate hat", "cost": 1400, "bio": "The doubloons were yours anyway."},
		{"id": "top", "name": "Top hat", "cost": 2400, "bio": "For sole traders and other rich fish."},
		{"id": "viking", "name": "Viking helmet", "cost": 4000, "bio": "Horns were never accurate. They are great."},
		{"id": "crown", "name": "Royal crown", "cost": 7500, "bio": "Long live the kingfish. The jewels glow."},
	],
	"glasses": [
		{"id": "reading", "name": "Reading glasses", "cost": 40, "bio": "For the small print on the bait."},
		{"id": "goggles", "name": "Swimming goggles", "cost": 180, "bio": "Keeps the water in."},
		{"id": "three", "name": "3D glasses", "cost": 500, "bio": "You are already in 3D. Now more so."},
		{"id": "star", "name": "Star glasses", "cost": 1500, "bio": "Your future is so bright."},
		{"id": "pixel", "name": "Pixel shades", "cost": 4500, "bio": "Deal with it."},
	],
	"trail": [
		{"id": "bubbles", "name": "Bubbles", "cost": 50, "bio": "Perfectly natural."},
		{"id": "ink", "name": "Ink", "cost": 200, "bio": "Borrowed from a squid."},
		{"id": "hearts", "name": "Hearts", "cost": 600, "bio": "Krill them with kindness."},
		{"id": "stars", "name": "Stars", "cost": 1600, "bio": "A shooting starfish."},
		{"id": "coins", "name": "Loose change", "cost": 3200, "bio": "You can afford to drop a few."},
		{"id": "rainbow", "name": "Rainbow", "cost": 6500, "bio": "Six colours, no apologies."},
	],
}

# hat: height, place from nose (-) to tail (+), size, lean back. eye: side, height, place, size
# ear: where the arms of the glasses end. over: how high the bridge goes over the nose. look: which way the eyes face
const FIT := {
	"sword": {"hat": [0.2, -0.56, 0.15, 0.12], "eye": [0.135, 0.09, -0.62, 0.075], "ear": [0.21, -0.32], "over": 0.17},
	"hammer": {"hat": [0.23, -0.44, 0.2, 0.1], "eye": [0.64, 0.02, -0.92, 0.085], "ear": [0.68, -0.76], "over": 0.03, "look": [0.3, 0.0, -0.95]},
	"puffer": {"hat": [0.45, -0.14, 0.3, 0.05], "eye": [0.27, 0.2, -0.42, 0.13], "ear": [0.5, -0.1], "over": 0.25},
	"angler": {"hat": [0.44, -0.04, 0.24, 0.16], "eye": [0.25, 0.3, -0.5, 0.085], "ear": [0.42, -0.2], "over": 0.36},
	"eel": {"hat": [0.14, -0.64, 0.15, 0.05], "eye": [0.12, 0.1, -0.78, 0.06], "ear": [0.2, -0.5], "over": 0.15},
	"flying": {"hat": [0.18, -0.44, 0.16, 0.08], "eye": [0.125, 0.07, -0.6, 0.095], "ear": [0.21, -0.28], "over": 0.13},
	"gold": {"hat": [0.36, -0.33, 0.22, 0.02], "eye": [0.25, 0.12, -0.46, 0.15], "ear": [0.38, -0.08], "over": 0.16},
	"blob": {"hat": [0.44, -0.24, 0.32, 0.04], "eye": [0.27, 0.19, -0.53, 0.1], "ear": [0.56, -0.24], "over": 0.28},
	"lion": {"hat": [0.26, -0.5, 0.16, -0.16], "eye": [0.155, 0.1, -0.55, 0.075], "ear": [0.28, -0.26], "over": 0.15},
	"smiler": {"hat": [0.62, -0.1, 0.36, 0.0], "eye": [0.33, 0.31, -0.73, 0.15], "ear": [0.72, -0.3], "over": 0.31, "look": [0.12, 0.0, -0.99]},
}

static var _hats := {}
static var _glasses := {}


static func find(kind: String, id: String) -> Dictionary:
	for i in ITEMS.get(kind, []):
		if i.id == id:
			return i
	return {}


# what may come from a file or from another player, cut down to things that exist
static func clean(v) -> Dictionary:
	var o := {}
	if v is Dictionary:
		for k in KINDS:
			var id = v.get(k[0])
			if id is String and not find(k[0], id).is_empty():
				o[k[0]] = id
	return o


# the name under which something you own is kept
static func key(kind: String, id: String) -> String:
	return kind + ":" + id


# ---------- the models ----------

# what to draw for an outfit: [model, place on the fish, "hat" / "glasses"]
static func parts(wear: Dictionary, fish: String, now: float) -> Array:
	var o := []
	if wear.is_empty() or not FIT.has(fish):
		return o
	var id: String = wear.get("hat", "")
	if id != "":
		var h: Array = FIT[fish].hat
		var t := View.place(Vector3(0, h[0], h[1]), 0, h[3], 0, Vector3.ONE * h[2])
		o.append([hat(id), t, "hat"])
		if id == "beanie":
			o.append([hat("propeller"), t * View.place(Vector3(0, 1.12, 0), now * 9), "hat"])
	id = wear.get("glasses", "")
	if id != "":
		o.append([glasses(id, fish), Transform3D.IDENTITY, "glasses"])
	return o


# a hat stands on y = 0, its head has a radius of 1 and its front is at -z
static func hat(id: String) -> ArrayMesh:
	if not _hats.has(id):
		var m := MB.new()
		_make_hat(m, id)
		_hats[id] = m.done()
	return _hats[id]


# a brim: at(angle) gives [radius, height] of its edge. Angle 0 is to the right, a quarter turn is the back
static func _brim(m: MB, r: float, at: Callable, col, trim = null) -> void:
	var n := 28
	for i in n:
		var a := i * TAU / n
		var b := (i + 1) * TAU / n
		var p: Array = at.call(a)
		var q: Array = at.call(b)
		var pa := [cos(a) * r, 0.02, sin(a) * r]
		var pb := [cos(b) * r, 0.02, sin(b) * r]
		var qa := [cos(a) * p[0], p[1], sin(a) * p[0]]
		var qb := [cos(b) * q[0], q[1], sin(b) * q[0]]
		m.tri(pa, qa, qb, col)
		m.tri(pa, qb, pb, col)
		m.cone(qa, qb, 0.05, 0.05, trim if trim != null else col, 5)


static func _make_hat(m: MB, id: String) -> void:
	var gold := J.hex("#f2b632")
	match id:
		"paper":
			var a := J.hex("#f4f0e2")
			var b := J.hex("#d6d1c0")
			for s in [-1.0, 1.0]:
				for z in [-1.0, 1.0]:
					m.tri([0, 0.12, z * 1.05], [s * 0.72, 0.1, 0], [0, 1.45, 0], a, a, b)
				m.tri([0, 0.5, -1.45], [s * 0.86, -0.05, 0], [0, 0.02, -0.6], a, b, b)
				m.tri([0, 0.5, 1.45], [s * 0.86, -0.05, 0], [0, 0.02, 0.6], a, b, b)
				m.tri([0, 0.5, -1.45], [s * 0.86, -0.05, 0], [s * 0.7, 0.5, 0], a, b, a)
				m.tri([0, 0.5, 1.45], [s * 0.86, -0.05, 0], [s * 0.7, 0.5, 0], a, b, a)
				for z in [-1.0, 1.0]: # the headlines
					for i in 4:
						var y := 0.6 + i * 0.17
						var k := (1.45 - y) / 1.35
						m.cone([s * 0.74 * k * 0.9, y, z * 1.05 * k * 0.1], [s * 0.74 * k * 0.35, y, z * 1.05 * k * 0.65], 0.022, 0.022, J.hex("#6e6a60"), 4)
		"party":
			for i in 7:
				m.cone([0, i * 0.3, 0], [0, (i + 1) * 0.3, 0], 0.82 * (1 - i / 7.2), 0.82 * (1 - (i + 1) / 7.2), J.hex(["#ff4f9a", "#ffd13f", "#35d0e8"][i % 3]), 18)
			m.ball([0, 2.15, 0], 0.24, J.hex("#fff6dc"), 7, 11)
			m.cone([0, 0, 0], [0, 0.08, 0], 0.9, 0.9, J.hex("#fff6dc"), 18)
		"cone":
			var o := J.hex("#ff6a1a")
			m.box([-1.05, 0, -1.05], [1.05, 0.16, 1.05], o)
			for q in [[0.16, 0.7, 0.76, 0.6, o], [0.7, 1.12, 0.6, 0.47, J.WHITE], [1.12, 1.5, 0.47, 0.35, o], [1.5, 1.78, 0.35, 0.27, J.WHITE], [1.78, 2.1, 0.27, 0.17, o]]:
				m.cone([0, q[0], 0], [0, q[1], 0], q[2], q[3], q[4], 18)
		"beanie":
			var l := ["#e2382d", "#ffc62e", "#2f8fe0", "#49b85a"]
			m.ball([0, 0, 0], [0.95, 0.98, 0.95], func(a, _b, c): return J.hex(l[posmod(int(floorf(atan2(c, a) / TAU * 8)), 4)]), 14, 25)
			m.cone([0, -0.02, 0], [0, 0.14, 0], 1.0, 0.99, J.hex("#1b3f7a"), 20)
			m.cone([0, 0.95, 0], [0, 1.2, 0], 0.05, 0.05, J.IRON, 6)
			m.ball([0, 0.1, -1.05], [0.62, 0.05, 0.42], J.hex("#1b3f7a"), 6, 13)
		"propeller":
			for s in [-1.0, 1.0]:
				m.fin([[0, 0.05, 0], [s * 0.35, 0.16, 0.15], [s * 0.9, 0.18, 0.17], [s * 0.98, 0.05, 0], [s * 0.9, -0.05, -0.17], [s * 0.35, -0.04, -0.15]], J.hex("#e2382d"), J.hex("#ffc62e"))
			m.ball([0, 0.05, 0], 0.11, gold, 6, 9)
		"chef":
			var a := J.hex("#fbfaf4")
			var b := J.hex("#dcdad0")
			for i in 18: # the pleats
				var w := i * TAU / 18
				m.cone([cos(w) * 0.74, 0, sin(w) * 0.74], [cos(w) * 0.8, 1.05, sin(w) * 0.8], 0.14, 0.15, b if i % 2 else a, 7)
			for i in 6:
				var w := i * TAU / 6
				m.ball([cos(w) * 0.62, 1.32, sin(w) * 0.62], [0.55, 0.42, 0.55], a, 9, 13)
			m.ball([0, 1.55, 0], [0.75, 0.4, 0.75], a, 9, 15)
		"cowboy":
			var a := J.hex("#a4652c")
			var b := J.hex("#7c4518")
			_brim(m, 0.7, func(w): return [1.55 + 0.25 * absf(sin(w)), 0.62 * pow(absf(cos(w)), 3.0) + 0.05], a, b)
			m.cone([0, 0, 0], [0, 0.95, 0], 0.88, 0.7, a, 20)
			m.ball([0, 0.95, 0], [0.7, 0.28, 0.7], a, 9, 17)
			m.ball([0, 1.14, -0.05], [0.18, 0.13, 0.62], b, 7, 11)
			m.cone([0, 0.05, 0], [0, 0.24, 0], 0.91, 0.87, J.hex("#3a1d0a"), 20)
			m.ball([0, 0.16, -0.9], [0.13, 0.13, 0.05], gold + [0.2], 6, 9)
		"pirate":
			var k := J.hex("#1d1a20")
			_brim(m, 0.8, func(w): return [1.3 + 0.35 * absf(cos(w)), 0.42 + 0.95 * pow(absf(sin(w)), 1.4)], k, gold)
			m.ball([0, 0, 0], [0.92, 1.0, 0.92], J.hex("#2c2731"), 10, 17)
			var z := -1.24 # skull and bones on the front
			m.ball([0, 0.92, z], [0.21, 0.2, 0.09], J.WHITE, 8, 13)
			m.box([-0.11, 0.62, z - 0.05], [0.11, 0.78, z + 0.05], J.WHITE)
			for s in [-1.0, 1.0]:
				m.ball([s * 0.08, 0.9, z - 0.085], [0.05, 0.06, 0.03], J.INK, 5, 7)
				m.cone([s * -0.4, 0.42, z + 0.12], [s * 0.4, 0.72, z + 0.02], 0.045, 0.045, J.WHITE, 6)
				m.ball([s * -0.42, 0.41, z + 0.12], 0.075, J.WHITE, 5, 7)
				m.ball([s * 0.42, 0.73, z + 0.02], 0.075, J.WHITE, 5, 7)
		"top":
			var k := J.hex("#26222e")
			m.cone([0, 0, 0], [0, 0.09, 0], 1.5, 1.52, k, 26)
			m.cone([0, 0.05, 0], [0, 1.85, 0], 0.86, 1.0, k, 24, 0.0, J.hex("#3b3548"))
			m.cone([0, 0.09, 0], [0, 0.46, 0], 0.89, 0.92, J.hex("#b3202c"), 24)
			m.cone([0, 0.44, 0], [0, 0.5, 0], 0.93, 0.93, gold + [0.25], 24)
			m.box([-0.17, 0.12, -1.0], [0.17, 0.44, -0.86], gold + [0.25])
		"viking":
			var i1 := J.hex("#8d9aa5")
			m.ball([0, 0, 0], [0.98, 1.12, 0.98], func(a, b, c): return gold if absf(a) < 0.1 or absf(c) < 0.08 else J.mix(i1, J.hex("#c6d0d6"), J.cl(b, 0.0, 1.0)), 14, 33)
			m.cone([0, -0.05, 0], [0, 0.2, 0], 1.06, 1.05, gold, 24)
			for i in 12:
				var w := (i + 0.5) * TAU / 12
				m.ball([cos(w) * 1.07, 0.08, sin(w) * 1.07], 0.06, J.hex("#fff0b0"), 5, 7)
			m.box([-0.09, -0.5, -1.12], [0.09, 0.05, -1.0], gold)
			for s in [-1.0, 1.0]:
				var q := [s * 0.88, 0.35, 0.0]
				for i in 9:
					var f := (i + 1) / 9.0
					var p := [s * (0.88 + 0.85 * sin(f * 1.9)), 0.35 + 1.35 * f * f + 0.1 * f, 0.0]
					m.cone(q, p, 0.27 * (1 - i / 9.6), 0.27 * (1 - (i + 1) / 9.6), J.mix(J.hex("#fff4d8"), J.hex("#6d4a26"), f * f), 11)
					q = p
				m.cone([s * 0.8, 0.3, 0], [s * 0.98, 0.42, 0], 0.32, 0.3, gold, 13)
		"crown":
			var shine := gold + [0.22]
			m.ball([0, 0.35, 0], [0.8, 0.72, 0.8], J.hex("#8f1430"), 9, 17)
			m.cone([0, 0, 0], [0, 0.5, 0], 0.92, 1.0, shine, 24)
			m.cone([0, 0, 0], [0, 0.14, 0], 1.0, 1.0, J.hex("#fff3e2"), 24) # ermine
			for i in 8:
				var w := i * TAU / 8 + PI / 8
				var at := func(r: float, y: float, o := 0.0) -> Array: return [cos(w + o) * r, y, sin(w + o) * r]
				m.tri(at.call(1.0, 0.45, -0.37), at.call(1.0, 0.45, 0.37), at.call(1.16, 1.22), shine)
				var gem := [[1.0, 0.16, 0.25, 0.9], [0.2, 0.6, 1.0, 0.9], [0.25, 1.0, 0.45, 0.9]]
				m.ball(at.call(1.17, 1.26), 0.1, gem[i % 3], 6, 9, 0.9)
				m.ball(at.call(0.99, 0.32), [0.09, 0.09, 0.09], gem[(i + 1) % 3], 6, 9, 0.9)


# glasses are made to measure, because every kind of fish has its eyes somewhere else
static func glasses(id: String, fish: String) -> ArrayMesh:
	var k := id + fish
	if not _glasses.has(k):
		var m := MB.new()
		_make_glasses(m, id, FIT[fish])
		_glasses[k] = m.done()
	return _glasses[k]


static func _shape(id: String) -> Array:
	var o := []
	match id:
		"reading":
			for i in 20:
				o.append(Vector2(cos(i * TAU / 20), sin(i * TAU / 20)) * 1.0)
		"goggles":
			for i in 20:
				var a := i * TAU / 20
				o.append(Vector2(signf(cos(a)) * pow(absf(cos(a)), 0.7) * 1.2, signf(sin(a)) * pow(absf(sin(a)), 0.7) * 0.95))
		"three":
			o = [Vector2(-1.2, -0.75), Vector2(1.2, -0.75), Vector2(1.2, 0.85), Vector2(-1.2, 0.85)]
		"star":
			for i in 10:
				var a := i * TAU / 10 + PI / 2
				o.append(Vector2(cos(a), sin(a)) * (0.68 if i % 2 else 1.5))
		"pixel":
			o = [Vector2(-0.6, -0.9), Vector2(0.6, -0.9), Vector2(0.6, -0.5), Vector2(1.0, -0.5), Vector2(1.0, 0.0), Vector2(1.4, 0.0), Vector2(1.4, 0.8), Vector2(-1.4, 0.8), Vector2(-1.4, 0.0), Vector2(-1.0, 0.0), Vector2(-1.0, -0.5), Vector2(-0.6, -0.5)]
	return o


static func _make_glasses(m: MB, id: String, fit: Dictionary) -> void:
	var e: Array = fit.eye
	var look: Array = fit.get("look", [0.72, -0.04, -0.7])
	var r: float = e[3] * 1.45
	var rim: Array = {"reading": J.hex("#c9a03f"), "goggles": J.hex("#16323e"), "three": J.hex("#f6f3ea"), "star": J.hex("#ff3f9f") + [0.25], "pixel": J.hex("#0c0c10")}[id]
	var thick: float = r * {"reading": 0.09, "goggles": 0.2, "three": 0.13, "star": 0.12, "pixel": 0.07}[id]
	var shape := _shape(id)
	var inner := []
	for s in [-1.0, 1.0]:
		var d := Vector3(look[0] * s, look[1], look[2]).normalized()
		var u: Vector3 = Vector3.UP.cross(d).normalized() * -s # from the nose to the ear
		var up := Vector3.UP
		var at: Vector3 = Vector3(e[0] * s, e[1], e[2]) + d * e[3] * 1.22
		var put := func(q: Vector2, off := 0.0) -> Array:
			var p: Vector3 = at + u * q.x * r + up * q.y * r + d * off
			return [p.x, p.y, p.z]
		for i in shape.size():
			m.cone(put.call(shape[i]), put.call(shape[(i + 1) % shape.size()]), thick, thick, rim, 6)
		var lens = null
		match id:
			"goggles": lens = [0.25, 0.75, 1.0, 0.25]
			"three": lens = [0.95, 0.12, 0.12, 0.3] if s < 0 else [0.1, 0.45, 1.0, 0.3]
			"star": lens = [0.32, 0.06, 0.3]
			"pixel": lens = rim
		if lens != null:
			for i in shape.size():
				m.tri(put.call(Vector2.ZERO), put.call(shape[i]), put.call(shape[(i + 1) % shape.size()]), lens)
		else: # clear glass is only a glint
			m.tri(put.call(Vector2(-0.5, 0.1)), put.call(Vector2(0.1, 0.7)), put.call(Vector2(-0.35, 0.55)), J.WHITE)
		if id == "pixel": # the white squares
			for q in [[-1.0, 0.4], [-0.6, 0.4], [-0.6, 0.0], [-0.2, 0.0], [-0.2, -0.4]]:
				var c := Vector2(q[0], q[1])
				for k in [[c, c + Vector2(0.36, 0), c + Vector2(0.36, 0.36)], [c, c + Vector2(0.36, 0.36), c + Vector2(0, 0.36)]]:
					m.tri(put.call(k[0], thick), put.call(k[1], thick), put.call(k[2], thick), J.WHITE)
		var side: float = shape.map(func(q): return q.x).max()
		inner.append(put.call(Vector2(-(0.68 if id == "star" else side), 0.25)))
		var a: Array = put.call(Vector2(0.68 if id == "star" else side, 0.25))
		var ear := [fit.ear[0] * s, e[1] + r * 0.2, fit.ear[1]]
		m.cone(a, ear, thick * 1.1, thick * 0.9, rim, 6)
	var mid := [0.0, fit.over, minf(inner[0][2], inner[1][2]) - (0.0 if fit.has("look") else r * 0.1)]
	for q in inner:
		m.cone(q, mid, thick, thick, rim, 6)


# ---------- the trails ----------

# leaves a bit of the trail at p. back is where the water carries it, s the size of the fish
static func leave(id: String, dt: float, v: View, p: Vector3, back: Vector3, s := 1.0) -> void:
	if v.parts.size() > 460: # a crowd of rainbows must not take the place of real explosions
		return
	var rate: float = {"bubbles": 16.0, "ink": 13.0, "hearts": 7.0, "stars": 11.0, "coins": 7.0, "rainbow": 13.0}.get(id, 0.0)
	for i in int(rate * dt + randf()):
		var off := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.17 * s
		match id:
			"bubbles":
				v.part(p + off, back + off, randf_range(0.05, 0.13) * s, Color(0.8, 1, 1), 1.3, 1, -0.9)
			"ink":
				v.part(p + off * 0.6, back * 0.6 + off * 0.5, randf_range(0.13, 0.2) * s, Color(0.05, 0.03, 0.12), 1.2, 2, 0.0, 0.24 * s)
			"hearts":
				v.part(p + off, back * 0.7 + off, randf_range(0.1, 0.17) * s, Color(1, 0.25, 0.45), 1.3, 7, -0.5)
			"stars":
				v.part(p + off * 1.3, back * 0.6 + off, randf_range(0.08, 0.18) * s, [Color(1, 0.86, 0.3), Color(1, 1, 0.85), Color(0.5, 0.85, 1)].pick_random(), 1.1, 9)
			"coins":
				v.part(p + off, back * 0.7 + off * 2 + Vector3(0, 0.7, 0), 0.13 * s, Color(1, 0.76, 0.16), 1.3, 8, 2.6)
			"rainbow":
				for k in 6:
					v.part(p + Vector3(0, (2.5 - k) * 0.085 * s, 0), back * 0.55, 0.085 * s, Color.from_hsv(k / 7.2, 0.85, 1), 0.85, 6)
