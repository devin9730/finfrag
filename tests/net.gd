# One host and two guests in one program, joined by a pretend network with delay and lost messages.
# Follows a whole race: joining, shooting, levelling up, dying, winning, voting and playing again,
# then a match on The Bottom with lava and the smiling fish.
extends Node3D

var h: Match
var a: Match
var b: Match
var clock := [0.0]


class Log:
	var seen: Array = []
	var last := {}
	var lines: Array = []

	func note(what: String, args: Array) -> void:
		seen.append(what)
		last[what] = args

	func arena_loaded(): pass
	func match_started(): note("match_started", [])
	func match_left(): note("match_left", [])
	func match_ended(): note("match_ended", [])
	func next_match(): note("next_match", [])
	func respawned(): note("respawned", [])
	func left(e): note("left", [e])
	func weapon_name(i): note("weapon_name", [i])
	func sfx(n, p, v = 1.0, r = 1.0): note("sfx", [n, p, v, r])
	func arc(_e): pass
	func burst(p, n, c, sp, l = 0.5, k = 0, s = 0.1, g = 0.0): note("burst", [p, n, c, sp, l, k, s, g])
	func light(p, r, c, l = 0.15): note("light", [p, r, c, l])
	func fx(k, p, q, c, l, r = 0.0, e = null, big = false): note("fx", [k, p, q, c, l, r, e, big])
	func part(_p, _v, _s, _c, _l, _k = 0, _g = 0.0, _gr = 0.0): pass
	func bones(_p, _v, _y): pass
	func shake(_x): pass
	func shake_from(_p, _r, _x): pass
	func krillionaire(e): note("krillionaire", [e])
	func feed(x, e, v): lines.append((x.name + " " if x != null else "") + (v + " " + e.name if x != null else e.name + " " + v))
	func on_notice(s): note("notice", [s])
	func on_hit(k, d): note("hit", [k, d])
	func on_ouch(d, i, own): note("ouch", [d, i, own])
	func on_krill(n, s): note("krill", [n, s])
	func on_centre(x, y): note("centre", [x, y])
	func on_medal(s, q): note("medal", [s, q])
	func on_pick(s): note("pick", [s])
	func on_dead(i, k): note("dead", [i, k])


func make(who: String) -> Match:
	var m := Match.new()
	add_child(m)
	m.my_name = who
	m.show = Log.new()
	m.models = false
	m.load_world(0, false)
	m.net = NetPlay.new()
	m.net.game = m
	m.net.clock = func(): return clock[0]
	m.add_child(m.net)
	return m


func run(secs: float) -> void:
	for i in int(secs * 60):
		clock[0] += 1 / 60.0
		for m in [h, a, b]:
			m.net.poll()
			if m.on:
				m.advance(1 / 60.0)


func still_bots() -> void:
	for e in h.ents:
		if e.bot:
			e.dead = true
			e.rt = 1e6


func krill(who: String) -> void:
	var x: Swimmer
	var t: Swimmer
	for e in h.ents:
		if e.name == who:
			x = e
		if e.bot:
			t = e
	t.dead = false
	t.hp = 1
	t.ar = 0
	t.safe = 0
	t.p = Vector3(20, 0, 20)
	h.hurt(t, x, 50, Vector3.UP, x.w)
	t.rt = 1e6


func who(m: Match, n: String) -> Swimmer:
	for e in m.ents:
		if e.name == n:
			return e
	return null


func _ready() -> void:
	h = make("Dana")
	a = make("Ravi")
	b = make("Ravi") # the same name twice on purpose
	h.cfg = {"map": 0, "mode": "race", "bots": 4, "skill": 0, "limit": 20, "fill": true}
	h.my_wear = {"hat": "top", "glasses": "star"}
	a.my_wear = {"hat": "crown", "trail": "ink"}
	var end := Links.Loop.new()
	end.clock = clock
	h.net.host_with(end)
	var ea := Links.Loop.new(end, "7")
	ea.lose = 0.05
	end.lose = 0.05
	a.net.join_with(ea)
	run(0.3)
	h.start()
	b.net.join_with(Links.Loop.new(end, "9"))
	run(1.5)
	print("outfits: ", [who(h, "Ravi").wear, who(b, "Ravi").wear, who(b, "Dana").wear, a.me.wear], " bots ", h.ents.filter(func(e): return e.bot and not e.wear.is_empty()).size())
	still_bots()
	print("in the match: ", h.ents.map(func(e): return e.name), " | guest sees ", a.ents.size(), " ", b.ents.size(), " me ", a.me.name, " ", b.me.name, " mode ", a.cfg.mode, " arena ", a.world.d.name)
	# a guest swims about; everybody should agree where it is
	a.keys.f = 1
	run(1.2)
	a.keys.f = 0
	run(3)
	var m: Swimmer = who(h, "Ravi")
	var sb: Swimmer = who(b, "Ravi")
	print("guest moved to ", a.me.p.snappedf(0.1), " host has it ", snappedf(m.p.distance_to(a.me.p), 0.01), " m off, other guest ", snappedf(sb.p.distance_to(a.me.p), 0.01), " m off")
	var ok := []
	for i in 7:
		krill("Ravi")
		run(0.5)
		ok.append(a.me.frags == i + 1 and a.me.w == Match.RACE[i + 1] and a.me.has[a.me.w] == 1 and a.me.am[a.me.w] == INF)
	print("levels up each krill ", ok, " | ", a.show.last.krill, " | others told: ", b.show.last.notice)
	var n: int = m.shots
	a.keys.tap = 1
	run(0.6)
	print("guest's own shot counted ", m.shots - n)
	m.safe = 0
	h.hurt(m, h.me, 9999, Vector3.UP, 4)
	run(1.5)
	var dead := a.me.dead
	a.keys.fire = 1
	run(0.6)
	a.keys.fire = 0
	print("died ", dead, " ", a.show.last.dead, " back ", not a.me.dead, " still on weapon ", a.me.w, " krills ", a.me.frags)
	krill("Ravi")
	run(1.0)
	print("round over ", [h.over, a.over, b.over], " rounds won seen by the other guest ", who(b, "Ravi").rounds, " vote ", b.vote.o, " mode vote ", b.vote.mo)
	a.net.vote_for(4, false)
	b.net.vote_for(4, false)
	run(0.3)
	h.net.vote_for(1, false)
	run(0.4)
	print("votes seen ", h.vote.c, a.vote.c, b.vote.c, " time left ", b.vote.t)
	run(3.6)
	print("next round: ", [h, a, b].map(func(x): return [x.world.d.name, x.round_no, x.over, x.me.frags, x.ents.map(func(e): return e.rounds)]))
	still_bots()
	who(h, "Ravi").frags = 7
	krill("Ravi")
	run(1.0)
	print("race over: rounds ", who(b, "Ravi").rounds, " mode vote now ", b.vote.mo)
	for x in [h, a, b]:
		x.net.vote_for(5, false)
		x.net.vote_for(0, true)
	run(4.5)
	print("then: ", [h, a, b].map(func(x): return [x.world.d.name, x.cfg.mode, x.over, x.ents.size()]))
	still_bots()
	for e in h.ents:
		e.safe = 0
	run(0.2)
	# a moving target hit by a guest's harpoon, judged by what the guest saw
	m = who(h, "Ravi")
	m.has[6] = 1
	m.am[6] = 20
	run(0.2)
	var got := 0
	for i in 5:
		for e in h.ents:
			e.safe = 0
		a.me.p = Vector3(-14.6, 3.01, -14.4)
		a.me.v = Vector3.ZERO
		a.me.want = 6
		a.me.w = 6
		h.me.p = Vector3(-14.6 + 3, 3.05, -14.4 + 2 - i)
		h.me.hp = 9000
		h.me.dead = false
		h.keys.r = 1
		run(0.35)
		var t := who(a, "Dana")
		var d: Vector3 = t.mid() - a.me.eye()
		a.me.yaw = atan2(-d.x, -d.z)
		a.me.pitch = atan2(d.y, Vector2(d.x, d.z).length())
		var hits: int = m.hits
		a.me.cool = 0
		a.me.sw = 0
		a.keys.tap = 1
		run(0.1)
		h.keys.r = 0
		run(1.5)
		got += m.hits - hits
	print("guest harpoon on a moving fish: ", got, " of 5")
	h.me.hp = 100
	a.net.up.append(["eaten"])
	run(0.5)
	print("eaten: ", a.show.last.dead, " feed ", h.show.lines[-1], " | ", b.show.lines[-1])
	var c: Dictionary = b.world.cracks[2]
	b.me.p = Vector3((c.a.x + c.b.x) / 2, 0.01, (c.a.y + c.b.y) / 2)
	b.me.v = Vector3.ZERO
	run(4)
	print("lava: ", b.show.last.dead, " feed ", a.show.lines[-1])
	# bad messages must not break the host
	for bad in [{"t": "i", "u": 5, "sq": a.me.sq}, {"t": "i", "p": Vector3(INF, 0, 0), "v": 3, "sq": 0}, {"t": "i", "sq": a.me.sq, "u": [["shot"], ["shot", 99, 0, 0, Vector3.ZERO, 0, 0], 7, ["fx", ["s"]], ["fx", 3], ["flop", "x"], []]}, {"t": "join"}, {"t": "fish", "fi": "x"}, {"t": "what"}]:
		ea.send("host", bad)
	run(0.3)
	a.net.leave()
	run(0.5)
	print("one leaves: ", h.ents.map(func(e): return e.name), " | ", b.show.last.notice, " | guest back in menu ", not a.on, " mode restored ", a.cfg.mode, " bots ", a.cfg.bots)
	h.net.leave()
	run(0.5)
	print("host stops: guest in menu ", not b.on, " note ", b.net.note, " | host match goes on ", h.on, " with ", h.ents.size())
	print("bytes a second from the host, about ", int(end.bytes / clock[0]))
