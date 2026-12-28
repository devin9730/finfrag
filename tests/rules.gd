# Plays matches on every arena with bots only and checks that they make sense.
# For each match it prints how long a second of play takes to work out, how many krills there were, whether anyone
# ended up inside a wall or stood still, and for races whether everyone always held the right weapon.
extends Node3D


func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	# more than about six matches do not fit into one test run
	for q in [[3, "team"], [3, "ffa"], [3, "harpoon"]]:
		play(q[0], q[1])
	print("all done ms ", Time.get_ticks_msec() - t0)


func play(i: int, mode: String) -> void:
	var t0 := Time.get_ticks_usec()
	var m := Match.new()
	add_child(m)
	m.cfg = {"map": i, "mode": mode, "bots": 7, "skill": 1, "limit": 999, "fill": true}
	m.load_world(i, false)
	var load_ms := (Time.get_ticks_usec() - t0) / 1000
	m.start()
	m.sim = true
	m.me.bot = true
	var bad := 0
	var still := 0
	var alive := 0
	var own := 0
	var weps := {}
	var fake := 0
	var last := {}
	var rounds := []
	t0 = Time.get_ticks_usec()
	var secs := 50
	for s in secs * 120:
		m.tick(1 / 120.0)
		if m.vote != null:
			if m.vote.t > 17.98:
				rounds.append("%s %ds" % [m.world.d.name, int(m.t)])
			m.vote.t = 0
		if s % 60 == 0:
			for e in m.ents:
				if e.dead:
					last.erase(e.id)
					continue
				alive += 1
				if not e.p.is_finite() or not e.v.is_finite() or m.world.over(e.p + Vector3(0, 0.01, 0)) >= 0:
					bad += 1
					var k := m.world.over(e.p + Vector3(0, 0.01, 0))
					print("  inside ", e.f.id, " at ", e.p, " speed ", e.v, " ground ", e.ground, " block ", m.world.lo[k], " to ", m.world.hi[k])
				if last.has(e.id) and last[e.id].distance_to(e.p) < 0.05:
					still += 1
				last[e.id] = e.p
				weps[e.w] = true
				if mode == "race" and not m.over and (e.want != m.race_weapon(e) or not e.has[e.want]):
					fake += 1
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	var fr := 0
	var de := 0
	for e in m.ents:
		fr += e.frags
		de += e.deaths
	print(m.world.d.name, " ", mode, ": load ", load_ms, " ms, one second costs ", snappedf(ms / secs, 0.1), " ms, frags ", fr, " deaths ", de, ", inside walls ", bad, ", standing still ", snappedf(float(still) / alive, 0.01), ", weapons ", weps.size(), "" if mode != "race" else " wrong weapon %d rounds %s wins %s" % [fake, rounds, m.ents.map(func(e): return e.rounds)])
	m.free()
