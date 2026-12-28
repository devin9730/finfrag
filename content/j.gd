# Small helpers shared by everything that builds shapes. Points are [x, y, z] arrays and
# colours are [r, g, b] or [r, g, b, glow] arrays; only the builders use them.
class_name J
extends RefCounted

const WHITE := [0.96, 0.97, 0.95]
const INK := [0.03, 0.05, 0.08]
const TOOTH := [0.98, 0.96, 0.86]
const BRASS := [201.0 / 255.0, 154.0 / 255.0, 63.0 / 255.0]
const IRON := [75.0 / 255.0, 90.0 / 255.0, 99.0 / 255.0]
const DARK := [34.0 / 255.0, 45.0 / 255.0, 53.0 / 255.0]


static func t(v) -> bool:
	if v == null:
		return false
	if v is Array or v is Dictionary or v is Callable or v is Object:
		return true
	if v is float and is_nan(v):
		return false
	return bool(v)


static func orr(a, b):
	return a if t(a) else b


# the value, or a default where there is none
static func df(v, d):
	return d if v == null else v


static func at(a, i):
	var k := int(i)
	return a[k] if k >= 0 and k < a.size() else null


static func cat(parts: Array) -> Array:
	var o := []
	for p in parts:
		o.append_array(p)
	return o


static func map(a, f: Callable) -> Array:
	var o := []
	for i in a.size():
		o.append(f.call(a[i], float(i)))
	return o


static func mapn(n, f: Callable) -> Array:
	var o := []
	for i in int(n):
		o.append(f.call(null, float(i)))
	return o


static func has(a: Array, v) -> bool:
	return v in a


static func add(a: Array, v) -> void:
	if not v in a:
		a.append(v)


# tests set this so that random colours come out the same every time
static var fixed := false


static func pick(a: Array):
	if fixed:
		return a[0]
	return a[randi() % a.size()]


static func rnd(a := 1.0, b = null) -> float:
	return randf() * a if b == null else a + randf() * (b - a)


static func rnd0(x) -> float:
	return floorf(x + 0.5)


static func hy(a, b) -> float:
	return sqrt(a * a + b * b)


static func hy3(a, b, c) -> float:
	return sqrt(a * a + b * b + c * c)


static func hyv(a: Array) -> float:
	var s := 0.0
	for x in a:
		s += x * x
	return sqrt(s)


static func maxv(a: Array) -> float:
	return a.max()


static func minv(a: Array) -> float:
	return a.min()


static func cl(v, a, b):
	return a if v < a else (b if v > b else v)


static func lp(a, b, k):
	return a + (b - a) * k


static func hex(h) -> Array:
	var s := String(h)
	return [s.substr(1, 2).hex_to_int() / 255.0, s.substr(3, 2).hex_to_int() / 255.0, s.substr(5, 2).hex_to_int() / 255.0]


static func mat(h, kind) -> Array:
	var c := hex(h)
	c.append(kind)
	return c


static func mix(a, b, k) -> Array:
	return [lp(a[0], b[0], k), lp(a[1], b[1], k), lp(a[2], b[2], k)]


static func sc(c, v) -> Array:
	return [c[0] * v, c[1] * v, c[2] * v]


static func norm(v) -> Array:
	var l := sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2])
	if l == 0.0:
		l = 1.0
	return [v[0] / l, v[1] / l, v[2] / l]


static func dist(a, b) -> float:
	return hy3(a[0] - b[0], a[1] - b[1], a[2] - b[2])


static func both(f: Callable) -> void:
	f.call(1.0)
	f.call(-1.0)


# how much each point of a body sways: nothing at the front, more toward the tail
static func tail_aux(z0 := -0.1, z1 := 1.0) -> Callable:
	return func(p):
		var k := clampf((p[2] - z0) / (z1 - z0), 0.0, 1.4)
		return k * k


static func eyes(m, x, y, z, r, lid, iris = INK, lid_at = 0.35) -> void:
	for s in [-1.0, 1.0]:
		m.ball([x * s, y, z], r, func(a, b, _c): return lid if b + a * s * -0.35 > lid_at else WHITE, 8, 13)
		var d := norm([0.72 * s, -0.04, -0.7])
		m.ball([x * s + d[0] * r * 0.52, y + d[1] * r * 0.5, z + d[2] * r * 0.52], r * 0.6, iris, 6, 9)
		m.ball([x * s + d[0] * r * 1.04, y + r * 0.18, z + d[2] * r * 1.04], r * 0.13, WHITE, 4, 7, 1.0)


static func urchin(m, c, r) -> void:
	m.ball(c, r, hex("#3a2466"), 7, 10)
	for i in 34:
		var y := 1.0 - 2.0 * (i + 0.5) / 34.0
		var q := sqrt(1.0 - y * y)
		var a := i * 2.4
		var d := [cos(a) * q, y, sin(a) * q]
		m.cone([c[0] + d[0] * r * 0.8, c[1] + d[1] * r * 0.8, c[2] + d[2] * r * 0.8], [c[0] + d[0] * r * 2.0, c[1] + d[1] * r * 2.0, c[2] + d[2] * r * 2.0], r * 0.13, 0.001, hex("#7a55c9"), 4, 0.0, hex("#e0c8ff"))


# a shape turned round an upright axis. col is asked once per facet; span(y) limits the arc; wob(a) stretches it
static func lathe(m, x, z, pr, col: Callable, sides = 24, span = null, wob = null) -> void:
	var n := int(sides)
	for i in pr.size() - 1:
		var r: float = pr[i][0]
		var y: float = pr[i][1]
		var r2: float = pr[i + 1][0]
		var y2: float = pr[i + 1][1]
		var a: Array = span.call(y) if span != null else [0.0, TAU]
		var b: Array = span.call(y2) if span != null else [0.0, TAU]
		var l := hy(y2 - y, r2 - r)
		if l == 0.0:
			l = 1.0
		var ny := (r - r2) / l
		var nr := (y2 - y) / l
		var ps := [[], []]
		for up in 2:
			for j in n + 1:
				var an: float = lerpf(b[0] if up else a[0], b[1] if up else a[1], j / float(n))
				var w: Array = wob.call(an) if wob != null else [1.0, 1.0]
				var q := r2 if up else r
				ps[up].append([[x + cos(an) * q * w[0], y2 if up else y, z + sin(an) * q * w[1]], norm([cos(an) * nr, ny if ny != 0.0 else 1e-4, sin(an) * nr])])
		for j in n:
			var c = col.call(float(i), float(j))
			for q in [ps[0][j], ps[0][j + 1], ps[1][j + 1], ps[0][j], ps[1][j + 1], ps[1][j]]:
				m.pt(q[0], q[1], c)


# a ring or chain link facing along n, optionally stretched upward
static func torus(m, p, r, tube, c, n, st = 1.0) -> void:
	n = norm(n)
	var u := norm([1.0, 0.0, 0.0] if absf(n[1]) > 0.8 else [n[2], 0.0, -n[0]])
	var v := [n[1] * u[2] - n[2] * u[1], n[2] * u[0] - n[0] * u[2], n[0] * u[1] - n[1] * u[0]]
	var pts := []
	for i in 11:
		var a := i / 10.0 * TAU
		var x: float = cos(a) * r
		var y: float = sin(a) * r * st
		pts.append([p[0] + u[0] * x + v[0] * y, p[1] + u[1] * x + v[1] * y, p[2] + u[2] * x + v[2] * y])
	for i in 10:
		m.cone(pts[i], pts[i + 1], tube, tube, c, 6)


static func kelp(m, p, h) -> void:
	var old = m.aux
	m.aux = func(q): return pow(clampf((q[1] - p[1]) / h, 0.0, 1.0), 1.5)
	for j in 3:
		var x: float = p[0] + j * 0.22 - 0.2
		var z: float = p[2] + (j % 2) * 0.25
		var tall: float = h * (1.0 - j * 0.18)
		var c := hex("#1f6b3f")
		var tip := hex("#8fcf5a")
		for i in 7:
			var a := i / 7.0 * tall
			var b := (i + 1) / 7.0 * tall
			var w := 0.13 * (1.0 - i / 9.0)
			var v := 0.13 * (1.0 - (i + 1) / 9.0)
			m.tri([x - w, p[1] + a, z], [x + w, p[1] + a, z], [x + v, p[1] + b, z], mix(c, tip, i / 7.0))
			m.tri([x - w, p[1] + a, z], [x + v, p[1] + b, z], [x - v, p[1] + b, z], mix(c, tip, i / 7.0))
			var s := 1.0 if i % 2 else -1.0
			m.fin([[x, p[1] + a, z], [x + s * 0.34, p[1] + a + 0.18, z + 0.1], [x + s * 0.3, p[1] + a + 0.3, z + 0.1]], c, tip)
	m.aux = old


static func coral(m, p, s, c) -> void:
	_branch(m, c, p, [0.0, 1.0, 0.0], 0.55 * s, 0.14 * s, 2)


static func _branch(m, c, a, d, l, r, n) -> void:
	var b := [a[0] + d[0] * l, a[1] + d[1] * l, a[2] + d[2] * l]
	m.cone(a, b, r, r * 0.7, c, 7, 0.0, mix(c, WHITE, 0.25))
	if n == 0:
		m.ball(b, r * 0.95, mix(c, WHITE, 0.4), 5, 7)
		return
	for i in 3:
		var k: float = i * 2.1 + n + a[0]
		_branch(m, c, b, norm([d[0] + cos(k) * 0.7, d[1] + 0.25, d[2] + sin(k) * 0.7]), l * 0.72, r * 0.7, n - 1)
