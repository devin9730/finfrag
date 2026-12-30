# How bots think: what to chase, where to swim, when to shoot.
class_name Bots
extends RefCounted

const LIKES := [1.0, 9.0, 4.0, 9.0, 10.0, 12.0, 24.0, 12.0] # the distance each weapon likes


static func think(m: Match, e: Swimmer, dt: float) -> void:
	var a := e.ai
	var skill: Dictionary = Match.SKILLS[m.cfg.skill]
	var level: int = m.cfg.skill
	var w := m.world
	var o := e.eye()
	a.scan -= dt
	if a.scan <= 0:
		a.scan = 0.12
		_look(m, e, o)
	var t: Swimmer = a.vis if a.vis != null and not a.vis.dead and not a.vis.gone else null
	if t != null:
		a.see += dt
	a.gt -= dt
	if (a.path.is_empty() or a.gt <= 0 or a.pi >= a.path.size()) and e.ground and a.next < m.t:
		a.next = m.t + 0.25
		_plan(m, e)

	if m.hunter != null and m.hunter.out and not a.ran and m.hunter.p.distance_to(e.mid()) < 20:
		a.ran = true
		a.path = []
		a.next = 0.0
	elif a.ran and (m.hunter == null or not m.hunter.out or m.hunter.p.distance_to(e.mid()) > 27):
		a.ran = false

	var go := Vector2.ZERO
	var jump := false
	var look = null
	var has_step := a.pi < a.path.size()
	if has_step:
		var s: Dictionary = a.path[a.pi]
		var n: Vector3 = s.n
		var k: int = s.k
		var to: Vector3 = s.p if k and not a.used else n
		var dx := to.x - e.p.x
		var dz := to.z - e.p.z
		var d := Vector2(dx, dz).length()
		if k == 1 and e.pad_t > 0:
			a.used = true
		if k == 2 and e.p.distance_to(n) < 4:
			a.used = true
		if (not k or a.used) and d < 0.85 and absf(e.p.y - n.y) < 1 and (e.ground or a.pi + 1 < a.path.size()) and e.pad_t <= 0:
			a.pi += 1
			a.used = false
			a.stuck = 0
		else:
			a.stuck += dt
			if a.stuck > (4.0 if k else 1.6) or e.ground and e.pad_t <= 0 and not k and (d > 6 or n.y - e.p.y > 1.6):
				a.path = []
				a.used = false
		if not k and d < 0.8 and e.ground and e.p.y - n.y > 0.9: # step off the ledge
			var q := Vector2(cos(e.id + int(a.stuck * 2) * 2.0), sin(e.id + int(a.stuck * 2) * 2.0))
			if a.pi > 0 and a.pi - 1 < a.path.size():
				var b: Vector3 = a.path[a.pi - 1].n
				if Vector2(n.x - b.x, n.z - b.z).length() > 0.01:
					q = Vector2(n.x - b.x, n.z - b.z)
			go = q.normalized()
		elif d > 0.05 and e.pad_t <= 0:
			go = Vector2(dx, dz) / d
		if not a.path.is_empty():
			look = a.path[mini(a.pi + 3, a.path.size() - 1)].n
		if e.wall > 0 and e.ground and (t == null or n.y > e.p.y + 0.6):
			jump = true
		if t == null and e.ground and not w.abyss and d > 1 and randf() < dt * 0.5:
			jump = true

	# footwork in a fight
	if t != null and e.pad_t <= 0:
		var d := maxf(0.01, e.p.distance_to(t.p))
		a.st_t -= dt
		if a.st_t <= 0:
			a.st_t = randf_range(0.35, 1.1)
			a.st = -1.0 if randf() < 0.5 else 1.0
			a.fight = randf() < (0.3 if e.hp < 45 else 0.78)
			a.hop = randf() < 0.15 + level * 0.11
		if a.fight:
			var g := Vector2(t.p.x - e.p.x, t.p.z - e.p.z) / d
			var q := clampf((d - LIKES[e.w]) / 5.0, -1, 1)
			var s := Vector2(-g.y * a.st + g.x * q, g.x * a.st + g.y * q)
			s = s.normalized() if s.length() > 0.001 else Vector2.RIGHT
			if e.wall > 0:
				a.st *= -1
				e.wall = 0
			if _safe(w, e, s):
				go = s
				jump = a.hop and e.ground and (not w.abyss or _safe(w, e, s * 2.2) and _lands(w, e))
				a.stuck = 0
				if a.gt < 4:
					a.path = []
			else:
				a.st *= -1
				if not has_step:
					go = -s if _safe(w, e, -s) else Vector2.ZERO

	# aim
	var ty := e.yaw
	var tp := 0.0
	if t != null:
		var gun := Weapons.LIST[e.w]
		var c := t.mid()
		var d := o.distance_to(c)
		if gun.speed > 0:
			var fly := d / gun.speed * (0.9 if level > 0 else 0.5)
			c += Vector3(t.v.x * fly, 0.0 if t.ground else clampf(t.v.y * fly, -2, 2), t.v.z * fly)
			if e.w == Weapons.TORPEDO and t.ground and level > 0 and o.y > t.p.y + 0.8:
				c.y = t.p.y + 0.15
			if e.w == Weapons.URCHIN:
				c.y += d * d * 0.017 - d * 0.09
		a.et -= dt
		if a.et <= 0:
			a.et = randf_range(0.15, 0.45)
			var s: float = skill.err * (4.0 if t.cloak > 0 else 1.0) * (1 + Vector2(t.v.x, t.v.z).length() * 0.04)
			a.ex = randf_range(-s, s)
			a.ez = randf_range(-s, s) * 0.6
		a.ey = lerpf(a.ey, a.ex, minf(1, dt * 5))
		a.ep = lerpf(a.ep, a.ez, minf(1, dt * 5))
		var v := c - o
		ty = atan2(-v.x, -v.z) + a.ey
		tp = atan2(v.y, Vector2(v.x, v.z).length()) + a.ep
		var off := absf(angle_difference(e.yaw, ty)) + absf(tp - e.pitch)
		a.wt -= dt
		if a.wt <= 0:
			a.wt = randf_range(0.6, 1.4)
			_choose(m, e, d)
		var ready: bool = a.see > skill.react and off < (0.16 if e.w == 2 else (0.5 if e.w == 0 else 0.1 + 0.5 / d)) and randf() < skill.fire
		if ready and e.w == Weapons.TORPEDO and d < 2.6 or e.w == Weapons.NET and d > 2.9:
			ready = false
		if ready and (e.w == Weapons.URCHIN or e.w == Weapons.TORPEDO):
			w.trace(o, e.aim(), 4.2)
			ready = w.hit_t >= 4.1
		if ready:
			m.fire(e)
		if e.ab <= 0 and a.see > skill.react and randf() < dt * (1 + level) and _use_ability(w, e, d, off):
			m.ability(e)
	elif look != null:
		var v: Vector3 = look - e.p
		if Vector2(v.x, v.z).length() > 0.5:
			ty = atan2(-v.x, -v.z)
		tp = clampf(v.y * 0.1, -0.5, 0.5)
		if e.f.id == "hammer" and e.ab <= 0 and randf() < dt * 0.1:
			m.ability(e)
		if a.tgt != null and m.t - e.hurt_t < 0.8:
			ty = atan2(-(a.tgt.p.x - e.p.x), -(a.tgt.p.z - e.p.z))

	# do not run off an edge
	if w.abyss and e.ground and e.pad_t <= 0:
		var v := Vector2(e.v.x, e.v.z).length()
		if v > 4 and not w.trace(Vector3(e.p.x + e.v.x * 0.24, e.p.y + 0.8, e.p.z + e.v.z * 0.24), Vector3.DOWN, 9):
			jump = false
			if t != null or v > 11:
				go = -Vector2(e.v.x, e.v.z) / v
	# jump over lava
	if not w.cracks.is_empty() and e.ground and e.p.y < 0.3 and e.pad_t <= 0 and (w.crack_at(e.p.x + go.x * 1.3, e.p.z + go.y * 1.3, 0.25) or w.crack_at(e.p.x, e.p.z, 0.3)):
		jump = true
	var mt: float = skill.turn * dt
	e.yaw += clampf(angle_difference(e.yaw, ty) * minf(1, dt * 14), -mt, mt)
	e.pitch = clampf(e.pitch + clampf((tp - e.pitch) * minf(1, dt * 14), -mt, mt), -1.4, 1.4)
	m.move(e, dt, go.x, go.y, jump)


static func _look(m: Match, e: Swimmer, o: Vector3) -> void:
	var a := e.ai
	var b: Swimmer = null
	if m.unarmed(): # nothing to fight with, and other things to think about
		a.tgt = null
		a.vis = null
		return
	var bs := 1e9
	var f := Swimmer.dir(e.yaw, 0)
	for t in m.ents:
		if t.dead or not m.foe(e, t):
			continue
		var c: Vector3 = t.mid()
		var d := o.distance_to(c)
		if t.cloak > 0 and d > 5 or m.world.dark and d > 17 and t.mz <= 0:
			continue
		var g := Vector3(c.x - o.x, 0, c.z - o.z).normalized()
		if f.dot(g) < -0.15 and t != a.tgt and d > 7 and m.t - e.hurt_t > 1:
			continue
		if not m.world.clear(o, c) and not m.world.clear(o, t.eye()):
			continue
		var s := d * (0.65 if t == a.tgt else 1.0) * (0.8 if t.hp < 40 else 1.0)
		if s < bs:
			bs = s
			b = t
	if b != a.vis:
		if b != null and b != a.tgt:
			a.see = 0
		a.vis = b
	if b != null:
		a.tgt = b
		a.lost = 0
	elif a.tgt != null:
		a.lost += 0.12
		if a.lost > 2.5 or a.tgt.dead or a.tgt.gone:
			a.tgt = null


static func _plan(m: Match, e: Swimmer) -> void:
	var a := e.ai
	var w := m.world
	var fl := w.flood(w.near(e.p), w.sight())
	var best := -1
	var bs := 0.0
	var goal = null
	if m.cfg.mode != "harpoon":
		for it in w.items:
			if not it.on and it.t >= 3 or not m.wants(e, it.k):
				continue
			if it.node < 0:
				it.node = w.near(it.p)
			var d: float = fl[0][it.node]
			if d > 1e8:
				continue
			var k: String = it.k
			var v := 3.0
			match k:
				"frenzy": v = 160
				"h100": v = 90
				"s100": v = 80
				"s50": v = 45
				"s5": v = 9
				_:
					if k[0] == "h":
						v = (e.f.hp - e.hp) * 1.1 + 4
					elif k[0] == "w":
						v = 6.0 if e.has[int(k[1])] else (75.0 if int(k[1]) > 3 else 50.0)
					elif e.has[int(k[1])] and e.am[int(k[1])] < Weapons.LIST[int(k[1])].gives:
						v = 24
			v = v / (d + 9) * randf_range(0.75, 1.25)
			if v > bs:
				bs = v
				best = it.node
				goal = it
	if (best < 0 or bs < 0.55) and a.tgt != null and not a.tgt.dead:
		best = w.near(a.tgt.p)
		goal = null
	# nobody waits for the thing in the dark: of all the places within reach, swim to the one furthest from it
	if m.hunter != null and m.hunter.out and m.hunter.p.distance_to(e.mid()) < 22:
		var fb := -1e9
		goal = null
		for i in 30:
			var n := randi() % w.nav.size()
			var s: float = m.hunter.p.distance_to(w.nav[n]) - fl[0][n] * 0.5
			if fl[0][n] < 45 and s > fb:
				fb = s
				best = n
	if best < 0 or fl[0][best] > 1e8:
		goal = null
		for i in 20:
			best = randi() % w.nav.size()
			if fl[0][best] < 1e8:
				break
	a.path = w.path(fl, best)
	if goal != null:
		a.path.append({"n": goal.p, "k": 0, "p": Vector3.ZERO})
	a.pi = 0
	a.used = false
	a.gt = randf_range(5, 9)
	a.stuck = 0


static func _safe(w: World, e: Swimmer, d: Vector2) -> bool:
	for s in [1.0, 2.2]:
		if not w.trace(Vector3(e.p.x + d.x * s + e.v.x * 0.12, e.p.y + 0.8, e.p.z + d.y * s + e.v.z * 0.12), Vector3.DOWN, 2.4 if w.abyss else 9.0):
			return false
	return true


static func _lands(w: World, e: Swimmer) -> bool:
	for k in [0.35, 0.7, 0.95]:
		if not w.trace(Vector3(e.p.x + e.v.x * k, e.p.y + 1, e.p.z + e.v.z * k), Vector3.DOWN, 3):
			return false
	return true


static func _choose(m: Match, e: Swimmer, d: float) -> void:
	var sc := [60.0 if d < 2.6 else -9.0, 20 - d * 0.3, 75 - d * 6 if d < 9 else 4.0, 34.0 if d > 5 and d < 17 else 0.0, 78.0 if d > 3.5 and d < 26 else 12.0, 72.0 if d < 21 else -9.0, 70.0 if d > 9 else 30.0, 56.0 if d < 24 else 15.0]
	var best := -1
	var bs := -90.0
	for i in 8:
		if e.has[i] and e.am[i] > 0:
			var s: float = sc[i] + randf() * 12
			if s > bs:
				bs = s
				best = i
	m.set_weapon(e, best)


static func _use_ability(w: World, e: Swimmer, d: float, off: float) -> bool:
	match e.f.id:
		"sword": return d < 9 and off < 0.2 and not w.abyss
		"puffer": return d < 5
		"eel": return d < 12
		"blob": return d < 6
		"angler": return e.hp < 60
		"gold": return e.hp < 35 and not e.hist.is_empty() and e.hist[0][1] > e.hp + 30
	return false
