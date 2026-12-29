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


func b(x, y, z, x2, y2, z2, m = null, ghost = null):
	boxes.append({"x0": minf(x, x2), "y0": minf(y, y2), "z0": minf(z, z2), "x1": maxf(x, x2), "y1": maxf(y, y2), "z1": maxf(z, z2), "m": m, "ghost": J.t(ghost), "s": false})


# solid, but drawn by a model instead of as a box
func body(x, y, z, x2, y2, z2):
	b(x, y, z, x2, y2, z2, null)
	boxes[-1].s = true


func drum(x, z, r, y, y2):
	for q in [[0.93, 0.4], [0.72, 0.72], [0.4, 0.93]]:
		body(x - r * q[0], y, z - r * q[1], x + r * q[0], y2, z + r * q[1])


func vent(p, h, count = 20.0, w = 0.4, s = 0.12, c = [0.8, 1.0, 1.0]):
	vents.append({"p": p, "h": h, "n": int(count), "w": w, "s": s, "c": c})


# builds one half; the other half is the same thing turned round
func sym(f: Callable):
	f.call(1.0, 1.0, func(x, y, z, x2, y2, z2, m = null, g = null): b(x, y, z, x2, y2, z2, m, g))
	f.call(-1.0, -1.0, func(x, y, z, x2, y2, z2, m = null, g = null): b(-x, y, -z, -x2, y2, -z2, m, g))


func pad(p, to, over = null):
	var ap: float = maxf(p[1], to[1]) + (1.4 if J.t(over) else 2.2)
	var vy := sqrt(2.0 * GRAV * (ap - p[1]))
	var time: float = vy / GRAV + sqrt(2.0 * (ap - to[1]) / GRAV)
	pads.append({"p": p, "t": to, "v": [(to[0] - p[0]) / time, vy, (to[2] - p[2]) / time], "T": time})


func tele(p, to, y):
	teles.append({"p": p, "t": to, "y": y})


func l(p, c, r):
	lights.append({"p": p, "c": c, "r": r})


func i(k, p):
	items.append({"k": k, "p": p})


func s(x, y, z):
	spawns.append([x, y, z])
