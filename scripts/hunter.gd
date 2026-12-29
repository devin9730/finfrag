# The Undertow: the thing that wakes up in The Mall when a match takes too long. It swims after the nearest fish, a
# little slower than they are at first, and takes whoever it reaches. Then it is gone for a while and comes back out
# of another dark corner. Nothing hurts it. The host's computer moves it; guests are told where it is.
class_name Hunter
extends RefCounted

const WARNING := 30.0 # seconds before it wakes that the loudspeakers say so
const SLOW := 7.6 # metres a second when it wakes. The slowest fish swims 9
const FAST := 10.4
const GROWS := 0.011 # what it gains each second
const REACH := 1.7

var p := Vector3.ZERO # the middle of it, a metre above the floor
var v := Vector3.ZERO
var awake := false # the lights are out from now on
var out := false # it is somewhere in the arena right now
var age := 0.0

var _said := false
var _rest := 2.5
var _path: Array = []
var _at := 0
var _plan := 0.0
var _to := Vector3.ZERO # guests: where the host says it is


func tick(m: Match, dt: float) -> void:
	if m.over:
		return
	var wakes: float = m.world.hunter
	if not _said and m.t > wakes - WARNING:
		_said = true
		m.notice_all("Attention shoppers: the mall closes in %d seconds" % roundi(WARNING))
	if not awake:
		if m.t < wakes:
			return
		awake = true
		m.notice_all("The mall is closed. You are not alone")
		m.wsfx("slam", World.v3(m.world.kit.lairs[0]), 1.0, 0.4)
	age += dt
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
		if goal.distance_to(p) < 0.9:
			_at += 1
	var d := goal - p
	var speed := minf(FAST, SLOW + GROWS * age)
	v = v.lerp(d.normalized() * speed if d.length() > 0.2 else Vector3.ZERO, 1 - exp(-dt * 5))
	p += v * dt
	for e in m.ents.duplicate():
		if not e.dead and e.safe <= 0 and e.mid().distance_to(p) < REACH and m.world.clear(p, e.mid()):
			_take(m, e)
			return


func _take(m: Match, e: Swimmer) -> void:
	m.wsfx("slam", e.p, 1.0, 0.45)
	m.burst(e.mid(), 26, Color(0.02, 0.015, 0.03), 4, 1.6, 2, 1.0)
	m.hurt(e, e, 9999, Vector3.ZERO, "dark")
	out = false
	_rest = randf_range(5, 8)


# out of the corner that is furthest from everybody
func _appear(m: Match) -> void:
	var best := -1.0
	for q in m.world.kit.lairs:
		var at := World.v3(q)
		var d := 200.0
		for e in m.ents:
			if not e.dead:
				d = minf(d, e.p.distance_to(at))
		if d > best:
			best = d
			p = at + Vector3(0, 1, 0)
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
	awake = int(a[0]) & 1 == 1
	out = int(a[0]) & 2 == 2
	_to = Vector3(a[1], a[2], a[3])
	v = Vector3(a[4], a[5], a[6])
	if not was or p.distance_to(_to) > 6:
		p = _to


func follow(dt: float) -> void:
	_to += v * dt
	p = p.lerp(_to, 1 - exp(-dt * 10))
