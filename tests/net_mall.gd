# Needs no drawing. One host and two guests in The Mall: does everybody see the same hunter, and what happens to a guest it catches.
extends "res://tests/net.gd"


func _ready() -> void:
	h = make("Dana")
	a = make("Ravi")
	b = make("Mia")
	h.cfg = {"map": 10, "mode": "ffa", "bots": 11, "skill": 0, "limit": 50, "fill": true}
	var end := Links.Loop.new()
	end.clock = clock
	h.net.host_with(end)
	var ea := Links.Loop.new(end, "7")
	ea.lose = 0.05
	end.lose = 0.05
	a.net.join_with(ea)
	b.net.join_with(Links.Loop.new(end, "9"))
	run(0.3)
	h.start()
	run(0.7)
	print("fish seen by all: ", [h, a, b].map(func(x): return x.ents.size()), " arena ", a.world.d.name)
	still_bots()
	print("hunter before its time: ", [h, a, b].map(func(x): return [x.hunter.awake, x.hunter.out]))
	h.t = 79.9
	run(0.5)
	print("loudspeaker: ", a.show.last.notice)
	h.t = 89.9
	run(0.5)
	print("it wakes: ", [h, a, b].map(func(x): return x.hunter.awake), " ", b.show.last.notice)
	run(4.0)
	print("it is out: ", [h, a, b].map(func(x): return x.hunter.out), " and a guest sees it ", snappedf(a.hunter.p.distance_to(h.hunter.p), 0.01), " m from where it is, moving at ", snappedf(a.hunter.v.length(), 0.1))
	var shots: int = who(h, "Ravi").shots
	a.keys.tap = 1
	h.keys.tap = 1
	run(0.6)
	print("nobody can shoot: ", who(h, "Ravi").shots == shots and h.me.shots == 0 and h.shots.is_empty())
	var m := who(h, "Ravi")
	m.safe = 0
	h.me.safe = 999
	who(h, "Mia").safe = 999
	h.hunter.p = m.mid() + Vector3(2.5, 0, 0)
	h.hunter._plan = 0
	var frags: int = m.frags
	run(1.2)
	print("guest taken: ", a.me.dead, " ", a.show.last.get("dead"), " frags ", frags, " to ", a.me.frags, " | ", b.show.lines[-1] if not b.show.lines.is_empty() else "nothing said", " | gone for now ", not b.hunter.out)
	a.keys.fire = 1
	run(1.0)
	a.keys.fire = 0
	print("guest is back ", not a.me.dead)
	h.t = 209.9
	run(0.5)
	print("lights on again: ", [h, a, b].map(func(x): return [x.hunter.awake, x.hunter.out]), " ", a.show.last.notice)
	a.me.cool = 0
	a.keys.tap = 1
	run(0.5)
	print("and now they can: ", who(h, "Ravi").shots > shots)
	h.end_match()
	run(0.5)
	print("vote: ", b.vote.o.size(), " maps")
	h.net.vote_for(9, false)
	a.net.vote_for(9, false)
	b.net.vote_for(9, false)
	h.vote.t = 0.5
	run(1.5)
	print("next: ", [h, a, b].map(func(x): return [x.world.d.name, x.hunter == null, x.ents.size()]))
	print("bytes a second from the host, about ", int(end.bytes / clock[0]))
