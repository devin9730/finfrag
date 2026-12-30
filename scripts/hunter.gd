# The Undertow: the thing in The Mall. After a minute and a half the lights fail for two minutes, and so on. Then all
# weapons are gone, everybody has a flashlight, and it comes out of a dark corner not far from somebody. It is faster
# than a fish that only swims, so hop, turn corners and use the back doors. Whoever it reaches is gone, and it goes for the next one. Nothing hurts it. The host's computer moves it; guests are told where it is.
class_name Hunter
extends RefCounted

const WARNING := 10.0 # seconds before it wakes that the loudspeakers say so
const LASTS := 120.0 # seconds of each hunt
const CALLS := 40.0 # seconds between the calls over the loudspeakers, when the lights flicker
const SPEED := 13.0 # metres a second. Fish swim 9 to 12 and faster when they hop
const GROWS := 0.4 # what it gains with every hunt
const MOST := 16.0
const REACH := 1.7

var p := Vector3.ZERO # the middle of it, a metre above the floor
var v := Vector3.ZERO
var awake := false # the lights are out and nobody has a weapon
var since := 0.0 # seconds since they went out
var out := false # it is somewhere in the arena right now
var times := 0 # hunts so far

var _said := false
var _rest := 2.5
var _path: Array = []
var _at := 0
var _plan := 0.0
var _to := Vector3.ZERO # guests: where the host says it is


func tick(m: Match, dt: float) -> void:
	if m.over:
		return
	var every: float = m.world.hunter
	var into := fmod(m.t, every + LASTS) # first the quiet, then the hunt
	var hunts := into >= every
	if hunts:
		_said = false
	elif not _said and into > every - WARNING and into < every - 1:
		_said = true
		m.notice_all("Attention shoppers: the mall closes in %d seconds" % roundi(WARNING))
	if hunts and not awake:
		awake = true
		since = 0
		times += 1
		_rest = 5.0 # time to hear the call and get away
		m.notice_all("It is hunting. Your weapons are gone. Run" if times == 1 else "It is hunting again. Run")
		m.wsfx("slam", m.me.p, 0.9, 0.4)
	elif awake and not hunts:
		if out:
			_smoke(m, p)
		awake = false
		out = false
		m.notice_all("The lights are back. So are your weapons")
	if not awake:
		return
	since += dt
	if not out:
		_rest -= dt
		if _rest <= 0:
			_appear(m)
		return
	_plan -= dt
	if _plan <= 0:
		_look(m)
	var goal := p
	if _at < _path.size():
		goal = _path[_at]
		if goal.distance_to(p) < 1.1:
			_at += 1
	var d := goal - p
	v = v.lerp(d.normalized() * minf(MOST, SPEED + GROWS * (times - 1)) if d.length() > 0.2 else Vector3.ZERO, 1 - exp(-dt * 7))
	p += v * dt
	for e in m.ents.duplicate():
		if not e.dead and e.safe <= 0 and e.mid().distance_to(p) < REACH and m.world.clear(p, e.mid()):
			_take(m, e)
			return


func _smoke(m: Match, at: Vector3) -> void:
	m.burst(at, 26, Color(0.02, 0.015, 0.03), 4, 1.6, 2, 1.0)


func _take(m: Match, e: Swimmer) -> void:
	m.wsfx("slam", e.p, 1.0, 0.45)
	_smoke(m, e.mid())
	m.hurt(e, e, 9999, Vector3.ZERO, "dark")
	out = false
	_rest = 5.0


# out of a corner some forty metres from somebody, so that they hear it coming
func _appear(m: Match) -> void:
	var there := m.ents.filter(func(e): return not e.dead and e.safe <= 0)
	if there.is_empty():
		return
	var e: Swimmer = there.pick_random()
	var best := 1e9
	for q in m.world.kit.lairs:
		var at := World.v3(q) + Vector3(0, 1, 0)
		var d := absf(e.p.distance_to(at) - 40)
		if d < best:
			best = d
			p = at
	v = Vector3.ZERO
	out = true
	_plan = 0
	_path = []
	_at = 0


# who is nearest, and the way there. In sight it comes straight at you
func _look(m: Match) -> void:
	var t: Swimmer = null
	var bd := 1e9
	for e in m.ents:
		if e.dead or e.safe > 0 or e.cloak > 0:
			continue
		var d := Vector2(e.p.x - p.x, e.p.z - p.z).length() + absf(e.p.y + 1 - p.y) * 4
		if d < bd:
			bd = d
			t = e
	_plan = 0.25 if bd < 12 else clampf(bd / 14, 0.8, 5.0) # a long way takes long to work out
	if t == null:
		_path = []
		return
	_at = 0
	if m.world.clear(p, t.mid()) and bd < 30:
		_path = [t.mid()]
		return
	var w := m.world
	var goal := w.near(t.p)
	_path = []
	for s in w.path(w.flood(w.near(p - Vector3(0, 1, 0)), 1e9, goal), goal):
		_path.append(s.n + Vector3(0, 1.1, 0))
	if bd < 12:
		_plan = 0.6


# how near it is to somebody, 0 (far away or not there) to 1 (it has you)
func dread(at: Vector3) -> float:
	return clampf(1 - p.distance_to(at) / 24, 0, 1) if out else 0.0


# ---------- for guests ----------

func told() -> PackedFloat32Array:
	return PackedFloat32Array([(1 if awake else 0) | (2 if out else 0), p.x, p.y, p.z, v.x, v.y, v.z])


func hear(a) -> void:
	if not a is PackedFloat32Array or a.size() != 7:
		return
	var was := out
	var dark := awake
	awake = int(a[0]) & 1 == 1
	if awake and not dark:
		since = 0
	out = int(a[0]) & 2 == 2
	_to = Vector3(a[1], a[2], a[3])
	v = Vector3(a[4], a[5], a[6])
	if not was or p.distance_to(_to) > 6:
		p = _to


func follow(dt: float) -> void:
	since += dt
	_to += v * dt
	p = p.lerp(_to, 1 - exp(-dt * 10))
