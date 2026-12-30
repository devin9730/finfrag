# What an arena is made of. The builders in arenas.gd call these.
class_name ArenaKit
extends RefCounted

const GRAV := 25.0

var boxes := [] # {x0, y0, z0, x1, y1, z1, m, ghost, s}
var lights := []
var items := []
var spawns := []
var pads := []
var teles := []
var vents := []
var abyss = 0.0 # above zero when falling off the edge means a long drop
var menu = null
var deco = null
var glass = null
var zones := [] # the middle of each such part along z. What cannot be seen from another part is then not drawn
var in_sight := Callable() # given where you are and the number of a part: could any of it be seen?
var quick := false # leaves out light too weak to notice, so that a very large arena loads in time
var roof := 1e9 # nobody sees what lies above this
var more := [] # further models like deco, for arenas so large that not all is seen at once
var lava = null
var rough = null
var cracks = null
var motes = null
var jelly = null
var glow = null
var rocks = null
var marb = null
var lim = null
var tall := 12.0 # bots plan no higher than this
var reach := 39.0 # and no further than this from the middle. The most is 140
var reach_z := 0.0 # the same along z, if it differs
var grain := 1.25 # how finely light is worked out, in metres
var lairs := [] # where the hunter comes from
# A large arena can be made of parts that lie side by side: each is built round z = 0 and moved by oz. wide pulls the
# two sides of a part apart by that many metres; what is within 3.6 of its middle keeps its place
var oz := 0.0
var wide := 0.0
var turn := 0 # and turned by this many quarters, for an arena with four like sides
var speakers := [] # where loudspeakers hang. The music comes out of them


func at_z(z: float) -> float:
	return oz + signf(z) * apart(absf(z), wide)


static func apart(a: float, by: float) -> float:
	return a + by * clampf((a - 3.6) / 0.9, 0, 1)


func b(x, y, z, x2, y2, z2, m = null, ghost = null):
	_put(x, y, at_z(z), x2, y2, at_z(z2), m, ghost)


# (x, z) after the quarter turns
static func turned(x: float, z: float, by: int) -> Array:
	return [[x, z], [z, -x], [-x, -z], [-z, x]][by]


func _put(x, y, z, x2, y2, z2, m, ghost):
	var p := turned(x, z, turn)
	var q := turned(x2, z2, turn)
	x = p[0]
	z = p[1]
	x2 = q[0]
	z2 = q[1]
	boxes.append({"x0": minf(x, x2), "y0": minf(y, y2), "z0": minf(z, z2), "x1": maxf(x, x2), "y1": maxf(y, y2), "z1": maxf(z, z2), "m": m, "ghost": J.t(ghost), "s": false})


# solid, but drawn by a model instead of as a box
func body(x, y, z, x2, y2, z2):
	b(x, y, z, x2, y2, z2, null)
	boxes[-1].s = true


func drum(x, z, r, y, y2):
	for q in [[0.93, 0.4], [0.72, 0.72], [0.4, 0.93]]:
		_put(x - r * q[0], y, at_z(z) - r * q[1], x + r * q[0], y2, at_z(z) + r * q[1], null, null)
		boxes[-1].s = true


func vent(p, h, count = 20.0, w = 0.4, s = 0.12, c = [0.8, 1.0, 1.0]):
	vents.append({"p": _at(p), "h": h, "n": int(count), "w": w, "s": s, "c": c})


# a wall along x or z with holes in it: [middle, half its width, bottom, top], in order and apart from each other.
# from and to are its ends, a and b its two sides
func wall(along_x, from, to, a, b2, y0, y1, m, holes = []):
	var put := func(p, q, lo, hi):
		if q - p > 0.01 and hi - lo > 0.01:
			if along_x:
				b(p, lo, a, q, hi, b2, m)
			else:
				b(a, lo, p, b2, hi, q, m)
	var at: float = from
	for h in holes:
		put.call(at, h[0] - h[1], y0, y1)
		put.call(h[0] - h[1], h[0] + h[1], y0, h[2])
		put.call(h[0] - h[1], h[0] + h[1], h[3], y1)
		at = h[0] + h[1]
	put.call(at, to, y0, y1)


# builds one half; the other half is the same thing turned round
func sym(f: Callable):
	f.call(1.0, 1.0, func(x, y, z, x2, y2, z2, m = null, g = null): b(x, y, z, x2, y2, z2, m, g))
	f.call(-1.0, -1.0, func(x, y, z, x2, y2, z2, m = null, g = null): b(-x, y, -z, -x2, y2, -z2, m, g))


func _at(p) -> Array:
	var q := turned(p[0], at_z(p[2]), turn)
	return [q[0], p[1], q[1]]


func pad(p, to, over = null):
	p = _at(p)
	to = _at(to)
	var ap: float = maxf(p[1], to[1]) + (1.4 if J.t(over) else 2.2)
	var vy := sqrt(2.0 * GRAV * (ap - p[1]))
	var time: float = vy / GRAV + sqrt(2.0 * (ap - to[1]) / GRAV)
	pads.append({"p": p, "t": to, "v": [(to[0] - p[0]) / time, vy, (to[2] - p[2]) / time], "T": time})


func tele(p, to, y):
	teles.append({"p": _at(p), "t": _at(to), "y": y})


func l(p, c, r):
	lights.append({"p": _at(p), "c": c, "r": r})


func i(k, p):
	items.append({"k": k, "p": _at(p)})


func s(x, y, z):
	spawns.append(_at([x, y, z]))
