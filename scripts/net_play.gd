# Playing together. The host's computer runs the match. Everyone else moves their own fish right away and
# reports it; the host decides hits, damage, pickups and scores, and sends the state of the match back.
class_name NetPlay
extends Node

signal changed # somebody joined or left, or the link opened or closed

var game: Match
var link: Links.Link = null
var role := "" # "", "host" or "client"
var note := ""

# host
var players := {} # id: {id, fi, name, e, x, had}
var roster_changed := false
var _events: Array = []
var _wait := 0.0
var _ids := 0

# guest
var names: Array = [] # who is in the lobby
var live := false # a match is running that we can jump into
var up: Array = []
var _saved = null
var _off = null # host clock minus ours
var _late := 0.0
var _behind := 0.055 # how far in the past other fish are drawn
var _seen := 0.0
var _last_shot := -9.0
var _asked := false
var _said := false
var clock := func() -> float: return Time.get_ticks_usec() / 1e6


func my_name() -> String:
	return game.my_name


# ---------- opening and closing ----------

func host_with(l: Links.Link) -> void:
	leave()
	link = l
	role = "host"
	note = ""
	players = {}
	_events = []
	roster_changed = true
	if game.on:
		game.me.name = my_name()
	changed.emit()


func join_with(l: Links.Link) -> void:
	leave()
	link = l
	role = "client"
	note = ""
	names = []
	live = false
	_said = false
	changed.emit()


func leave() -> void:
	if role == "client":
		if link.state == "open":
			link.send("host", {"t": "leave"})
		_close()
		if game.on:
			_guest_stop()
	elif role == "host":
		link.send("", {"t": "closed"})
		for id in players:
			if players[id].e != null and game.on:
				game.drop_swimmer(players[id].e)
		players = {}
		_close()
		if game.on:
			game.fill_bots(true)
	changed.emit()


func _close() -> void:
	link.poll()
	link.close()
	link = null
	role = ""
	names = []
	live = false


# call this every frame, before the match moves on
func poll() -> void:
	if role == "":
		return
	for q in link.poll():
		if role == "host":
			_from_player(str(q[0]), q[1])
		elif role == "client":
			_from_host(q[1])
		if role == "":
			return
	if role == "client" and link.state == "open" and not _said:
		_said = true
		link.send("host", {"t": "join", "name": my_name(), "fi": game.my_fish, "w": game.my_wear})
		changed.emit()
	if link.state == "closed":
		note = link.problem if link.problem != "" else "The connection closed."
		var was := role
		link = null
		role = ""
		players = {}
		if was == "client" and game.on:
			_guest_stop()
		changed.emit()


# ---------- the host ----------

func rec(a: Array) -> void:
	if role == "host" and game.on:
		_events.append(a)
	elif role == "client" and _seen > 0 and (a[0] == "s" or a[0] == "b"):
		up.append(["fx", a])


func tell_player(id: int, what: String, args: Array) -> void:
	for k in players:
		if players[k].e != null and players[k].e.nid == id:
			players[k].x.append([what, args])


func roster() -> Array:
	return game.ents.map(func(e): return [e.id, e.fi, e.name, e.team, e.bot, e.rounds, e.wear])


func _start_msg(p: Dictionary) -> Dictionary:
	return {"t": "start", "map": game.cfg.map, "mode": game.cfg.mode, "limit": game.cfg.limit, "round": game.round_no, "you": p.e.id, "r": roster(), "left": game.left}


func add_missing_players() -> void:
	for id in players:
		var p: Dictionary = players[id]
		if p.e == null or not p.e in game.ents:
			p.e = game.add_swimmer(p.fi, p.name, false, p.n)
			p.e.wear = p.wear


func match_started() -> void:
	_events = []
	_wait = 0
	roster_changed = false
	for id in players:
		players[id].x = []
		link.send(id, _start_msg(players[id]))


func lobby() -> void:
	if role != "host":
		return
	var l := [my_name()]
	for id in players:
		l.append(players[id].name)
	names = l
	link.send("", {"t": "lobby", "l": l, "on": game.on and not game.over, "up": game.on})
	changed.emit()


static func _ok(v) -> bool:
	return v is Vector3 and v.is_finite() and absf(v.x) < 500 and absf(v.y) < 500 and absf(v.z) < 500


static func _num(v) -> bool:
	return (v is float or v is int) and is_finite(v)


func _from_player(id: String, m: Dictionary) -> void:
	var p = players.get(id)
	match m.t:
		"join":
			if p != null:
				return
			if players.size() >= 7:
				link.send(id, {"t": "full"})
				return
			var who := str(m.get("name", "Fish")).strip_edges().left(16)
			if who == "":
				who = "Fish"
			var base := who
			var i := 2
			while who == my_name() or players.values().any(func(q): return q.name == who):
				who = base.left(14) + " %d" % i
				i += 1
			_ids += 1
			p = {"id": id, "n": _ids, "fi": clampi(int(m.get("fi", 0)) if _num(m.get("fi", 0)) else 0, 0, 7), "name": who, "wear": Wardrobe.clean(m.get("w")), "e": null, "x": []}
			players[id] = p
			if game.on and not game.over:
				p.e = game.add_swimmer(p.fi, p.name, false, p.n)
				p.e.wear = p.wear
				if game.race():
					var low := 7
					for e in game.ents:
						if e != p.e:
							low = mini(low, e.frags)
					p.e.frags = low
				game.fill_bots(true)
				link.send(id, _start_msg(p))
				game.spawn(p.e)
				roster_changed = true
				game.notice_all(p.name + " jumped in")
			lobby()
		"_left", "leave":
			if p == null:
				return
			players.erase(id)
			if p.e != null and game.on:
				game.notice_all(p.name + " left")
				game.drop_swimmer(p.e)
				if not game.over:
					game.fill_bots(true)
				roster_changed = true
			lobby()
		"fish":
			if p != null and _num(m.get("fi")):
				p.fi = clampi(int(m.fi), 0, 7)
				p.wear = Wardrobe.clean(m.get("w"))
				if p.e != null:
					p.e.next_fish = p.fi
					p.e.next_wear = p.wear
		"i":
			if p != null and p.e != null and game.on:
				_report(p.e, m)


func _report(e: Swimmer, m: Dictionary) -> void:
	var u: Array = m.get("u") if m.get("u") is Array else []
	u = u.slice(0, 60)
	if game.over:
		for a in u:
			if a is Array and a.size() == 2 and (a[0] is String) and (a[0] == "vote" or a[0] == "mode_vote") and _num(a[1]):
				game.cast_vote(e, int(a[1]), a[0] == "mode_vote")
		return
	var fresh: bool = m.get("sq") == e.sq
	if fresh and not e.dead and _ok(m.get("p")) and _ok(m.get("v")) and _num(m.get("y")) and _num(m.get("x")):
		var o: Vector3 = e.p + e.so - m.p
		e.so = o if o.length() < 2.5 else Vector3.ZERO
		e.age = 0
		e.p = m.p
		e.v = m.v
		e.yaw = m.y
		e.pitch = clampf(m.x, -1.55, 1.55)
		e.ground = m.get("g") == true
		if _num(m.get("w")) and m.w != e.want and m.w >= 0 and m.w < 8 and e.has[int(m.w)]:
			e.want = int(m.w)
			e.sw = 0.32
	for a in u:
		if not a is Array or a.is_empty() or not a[0] is String:
			continue
		if a[0] == "back":
			e.re = true
			continue
		if e.dead or not fresh:
			continue
		match a[0]:
			"shot":
				_shot(e, a)
			"ab":
				if e.ab < 0.4:
					e.ab = 0
					game.ability(e)
					e.flop = 0
			"swap":
				game.swap_now(e)
			"flop":
				if e.f.id == "blob" and e.ab > 0 and a.size() > 1 and _num(a[1]):
					game.flop_hit(e, clampf(a[1], 0, 60))
			"tele":
				game.tele_hit(e)
			"eaten":
				if game.world.dark:
					game.hurt(e, e, 9999, Vector3.ZERO, "eaten")
			"fx":
				if a.size() > 1 and a[1] is Array:
					_player_fx(e, a[1])


# sounds and bubbles that a player made: checked, shown here and passed on to the others
func _player_fx(e: Swimmer, a: Array) -> void:
	if a.size() == 6 and a[0] is String and a[0] == "s" and a[1] is String and _ok(a[3]) and _num(a[4]) and _num(a[5]):
		a = ["s", a[1], e.id, a[3], clampf(a[4], 0, 1), clampf(a[5], 0.3, 2)]
	elif a.size() == 9 and a[0] is String and a[0] == "b" and _ok(a[1]) and _num(a[2]) and a[3] is Color and [4, 5, 6, 7, 8].all(func(i): return _num(a[i])):
		a = a.duplicate()
		a[2] = clampi(int(a[2]), 0, 30)
	else:
		return
	_events.append(a + [{"no": e.id}])
	_play(a)


func _shot(e: Swimmer, a: Array) -> void:
	if game.unarmed() or a.size() != 7 or not _num(a[1]) or not _num(a[2]) or not _num(a[3]) or not _ok(a[4]) or not _num(a[5]) or not _num(a[6]):
		return
	var w := int(a[1])
	if w < 0 or w > 7 or not e.has[w] or e.am[w] <= 0 or e.cool > 0.32 or a[4].distance_to(e.p) > 6:
		return
	var keep := [e.p, e.yaw, e.pitch]
	e.p = a[4]
	e.yaw = a[2]
	e.pitch = clampf(a[3], -1.55, 1.55)
	e.w = w
	e.want = w
	e.sw = 0
	var c := maxf(0, e.cool)
	e.cool = 0
	var seen := float(a[5]) if a[5] > 0 else game.t
	if Weapons.LIST[w].speed > 0:
		var n := game.shots.size()
		game.fire(e)
		var fresh := game.shots.slice(n)
		var others := game.shots.slice(0, n)
		game.shots = fresh
		game.move_shots(clampf(game.t - seen - clampf(a[6], 0, 0.3), 0, 0.2))
		game.shots = others + game.shots
	else:
		_rewound(e, seen)
	e.cool += c
	if not e.dead:
		e.p = keep[0]
		e.yaw = keep[1]
		e.pitch = keep[2]


# judge a shot against what the shooter was seeing at the time
func _rewound(e: Swimmer, at: float) -> void:
	at = clampf(at, game.t - 0.5, game.t)
	var moved := []
	for o in game.ents:
		if o == e or o.dead or o.past.size() < 2:
			continue
		var i: int = o.past.size() - 1
		while i > 0 and o.past[i - 1][0] > at:
			i -= 1
		var b: Array = o.past[i]
		var a: Array = o.past[maxi(0, i - 1)]
		if at >= b[0] or a[1].distance_to(b[1]) > 4:
			continue
		moved.append([o, o.p])
		o.p = a[1].lerp(b[1], clampf((at - a[0]) / maxf(0.001, b[0] - a[0]), 0, 1))
	game.fire(e)
	for q in moved:
		if not q[0].dead:
			q[0].p = q[1]


func host_send(dt: float) -> void:
	_wait += dt
	if _wait < 1.0 / link.rate:
		return
	_wait = 0
	for e in game.ents:
		e.past.append([game.t, e.p])
		if e.past.size() > 30:
			e.past.pop_front()
	if players.is_empty():
		_events = []
		return
	if roster_changed:
		roster_changed = false
		link.send("", {"t": "r", "r": roster()})
	var rows := []
	for e in game.ents:
		rows.append(PackedFloat32Array([e.id, e.p.x, e.p.y, e.p.z, e.v.x, e.v.y, e.v.z, e.yaw, e.pitch, ceilf(e.hp), ceilf(e.ar), e.w, e.frags, e.deaths, (1 if e.dead else 0) | (2 if e.ground else 0), e.fz, e.cloak, e.scent, e.puff, e.safe, e.shots, e.hits]))
	var sh := []
	for s in game.shots:
		sh.append(PackedFloat32Array([s.id, s.w, s.p.x, s.p.y, s.p.z, s.v.x, s.v.y, s.v.z, s.l, s.e.id]))
	var its := PackedByteArray()
	var dr := []
	for i in game.world.items.size():
		var it: Dictionary = game.world.items[i]
		if i < game.world.base_items:
			its.append(1 if it.on else 0)
		elif it.on:
			dr.append([it.k, it.p])
	var msg := {"t": "s", "T": game.t, "left": game.left, "e": rows, "sh": sh, "it": its, "dr": dr, "vt": _vote_msg()}
	if game.hunter != null:
		msg.hu = game.hunter.told()
	for id in players:
		var p: Dictionary = players[id]
		if p.e == null:
			continue
		if not _events.is_empty() or not p.x.is_empty():
			link.send(id, {"t": "v", "ev": _events, "x": p.x, "has": p.e.has, "am": p.e.am})
			p.x = []
		msg.has = p.e.has
		msg.am = p.e.am
		link.send(id, msg, false)
	_events = []


func _vote_msg():
	var v = game.vote
	return null if v == null else [v.o, v.c, ceilf(v.t), v.mo, v.mc]


# ---------- a guest ----------

func _apply_roster(r: Array) -> void:
	var old := {}
	for e in game.ents:
		old[e.id] = e
	var l: Array[Swimmer] = []
	for a in r.slice(0, 16):
		var fi := clampi(int(a[1]), 0, 7)
		var e: Swimmer = old.get(int(a[0]))
		if e == null:
			e = game.new_swimmer(int(a[0]), fi, str(a[2]), a[4] == true)
		e.fi = fi
		e.f = game.fish[fi]
		e.name = str(a[2]).left(20)
		e.team = 1 if a[3] else 0
		e.rounds = clampi(int(a[5]), 0, 9)
		e.wear = Wardrobe.clean(a[6]) if a.size() > 6 else {}
		old.erase(e.id)
		l.append(e)
	game.ents = l
	for id in old:
		game.tell_show("left", [old[id]])


func _guest_start(m: Dictionary) -> void:
	if _saved == null:
		_saved = game.cfg.duplicate()
	game.cfg.map = clampi(int(m.map), 0, Arenas.list().size() - 1)
	game.cfg.mode = m.mode if m.mode in ["ffa", "team", "harpoon", "race"] else "ffa"
	game.cfg.limit = clampi(int(m.limit), 1, 999)
	game.load_world(game.cfg.map, game.show != null and game.models)
	game.world.items.resize(game.world.base_items)
	game.wake_hunter()
	game.on = true
	game.over = false
	game.vote = null
	game.t = 0
	game.shots = []
	game.ents = []
	game.left = m.left
	game.round_no = clampi(int(m.round), 1, 99)
	_apply_roster(m.r)
	game.me = game.by_id(int(m.you))
	game.me.nid = 0
	game.clear_keys()
	_off = null
	_late = 0
	up = []
	_last_shot = -9
	live = true
	game.tell_show("match_started")


func _guest_stop() -> void:
	if _saved != null:
		game.cfg = _saved
		_saved = null
	game.stop()
	game.tell_show("match_left")


func _from_host(m: Dictionary) -> void:
	match m.t:
		"lobby":
			names = m.l
			live = m.on
			if not m.on and game.on and (not game.over or not m.up):
				_guest_stop()
			changed.emit()
		"full":
			note = "That match is full."
			_close()
			changed.emit()
		"closed":
			note = "The host stopped hosting."
			_close()
			if game.on:
				_guest_stop()
			changed.emit()
		"start":
			_guest_start(m)
			changed.emit()
		"r":
			if game.on:
				_apply_roster(m.r)
		"v":
			if game.on:
				_mine(m)
				for a in m.ev:
					var a2: Array = a
					if a[-1] is Dictionary:
						if a[-1].no == game.me.id:
							continue
						a2 = a.slice(0, -1)
					_play(a2)
				for a in m.x:
					_told(a[0], a[1])
		"s":
			if game.on:
				_state(m)


func _mine(m: Dictionary) -> void:
	var me := game.me
	me.has = m.has
	var busy: bool = clock.call() - _last_shot < 0.2
	for i in 8:
		if not (busy and i == me.want and absf(m.am[i] - me.am[i]) < 6):
			me.am[i] = m.am[i]
	if game.race() and not me.has[me.want]:
		var w := me.has.find(1)
		if w >= 0:
			game.set_weapon(me, w)
			me.prev = -1


func _state(m: Dictionary) -> void:
	var o: float = m.T - clock.call()
	_off = o if _off == null or o > _off else _off + (o - _off) * 0.004
	var j: float = _off - o
	_late = j if j > _late else _late * 0.995
	_behind = lerpf(_behind, clampf(1.0 / link.rate * 1.6 + _late, 0.055, 0.35), 0.05)
	game.left = m.left
	var me := game.me
	for a in m.e:
		var e := game.by_id(int(a[0]))
		if e == null:
			continue
		var was := e.dead
		e.hp = a[9]
		e.ar = a[10]
		e.frags = int(a[12])
		e.deaths = int(a[13])
		e.fz = a[15]
		e.cloak = a[16]
		e.scent = a[17]
		e.puff = a[18]
		e.safe = a[19]
		e.shots = int(a[20])
		e.hits = int(a[21])
		var flags := int(a[14])
		if e == me:
			if flags & 1:
				e.dead = true
			continue
		e.dead = flags & 1 == 1
		e.ground = flags & 2 == 2
		e.w = clampi(int(a[11]), 0, 7)
		if was and not e.dead:
			e.snaps = []
		if not e.snaps.is_empty() and e.snaps[-1][0] >= m.T:
			continue
		var p := Vector3(a[1], a[2], a[3])
		e.snaps.append([m.T, p, Vector3(a[4], a[5], a[6]), a[7], a[8]])
		if e.snaps.size() > 30:
			e.snaps.pop_front()
		if e.snaps.size() == 1:
			e.p = p
			e.yaw = a[7]
	_mine(m)
	game.vote = null if m.vt == null else {"o": m.vt[0], "c": m.vt[1], "t": m.vt[2], "mo": m.vt[3], "mc": m.vt[4], "v": {}, "mv": {}, "more": m.vt[3] == null}
	_state_shots(m.sh)
	if game.hunter != null:
		game.hunter.hear(m.get("hu"))
	var w := game.world
	w.items.resize(w.base_items)
	for i in mini(w.base_items, m.it.size()):
		w.items[i].on = m.it[i] == 1
	for a in m.dr:
		w.items.append({"k": str(a[0]), "p": a[1], "on": true, "t": 0.0, "drop": 9.0, "node": -1})


# our own shots fly at once as ghosts, until the host's version of the same shot arrives
func _state_shots(rows: Array) -> void:
	var old := {}
	var ghosts := []
	for s in game.shots:
		if s.ghost:
			if s.t < 0.5:
				ghosts.append(s)
		else:
			old[s.id] = s
	var l := []
	for a in rows:
		var id := int(a[0])
		if not old.has(id) and int(a[9]) == game.me.id and not ghosts.is_empty():
			ghosts.pop_front()
		var s: Dictionary = old.get(id, {"id": id, "w": int(a[1]), "e": game.by_id(int(a[9])), "t": 0.0, "off": Vector3.ZERO, "r": randf() * 9.0, "dead": false, "ghost": false})
		s.p = Vector3(a[2], a[3], a[4])
		s.v = Vector3(a[5], a[6], a[7])
		s.l = a[8]
		l.append(s)
	game.shots = l + ghosts


# something the host told only us
func _told(what: String, args: Array) -> void:
	var me := game.me
	match what:
		"push":
			me.v += args[0]
			if args[0].y > 2:
				me.ground = false
		"take_up":
			me.has[args[0]] = 1
			if me.am[args[0]] <= 0:
				me.am[args[0]] = 1
			game.set_weapon(me, args[0])
		"spawn":
			me.p = args[0]
			me.v = Vector3.ZERO
			me.yaw = args[1]
			me.pitch = 0
			me.sq = args[2]
			me.dead = false
			me.ground = false
			game.reset_effects(me)
			me.w = 6 if game.cfg.mode == "harpoon" else (maxi(0, me.has.find(1)) if game.race() else 1)
			me.want = me.w
			me.prev = -1
			_asked = false
			game.tell_show("respawned")
		"dead":
			me.dead = true
			me.died_at = me.p
			me.killer = game.by_id(args[0])
			game.tell_show("on_dead", args)
		"notice", "hit", "ouch", "krill", "centre", "medal", "pick":
			game.tell_show("on_" + what, args)


# replays something that happened in the match
func _play(a: Array) -> void:
	match a[0]:
		"s":
			var e := game.by_id(a[2]) if a[2] >= 0 else null
			game.tell_show("sfx", [a[1], null if e != null and e == game.me else a[3], a[4], a[5]])
		"b":
			game.tell_show("burst", a.slice(1))
		"f":
			game.tell_show("light", a.slice(1))
		"x":
			var e := game.by_id(a[7])
			var from: Vector3 = game.muzzle(e) if e != null and e == game.me and not e.dead else a[2]
			game.tell_show("fx", [a[1], from, a[3], a[4], a[5], a[6], e, a[8]])
		"h":
			var e := game.by_id(a[1])
			if e != null:
				game.hurt_fx(e, a[2], a[3])
		"q":
			game.boom_fx(a[1], a[2], a[3])
		"w":
			_weapon_fx(game.by_id(a[1]), a[2], a[3])
		"die":
			var e := game.by_id(a[1])
			if e != null:
				game.die_fx(e, a[2], a[3])
		"sp":
			game.spawn_fx(a[1])
		"n":
			game.tell_show("on_notice", [a[1]])
		"kr":
			game.tell_show("krillionaire", [game.by_id(a[1])])
		"feed":
			var e := game.by_id(a[2])
			if e != null:
				game.tell_show("feed", [game.by_id(a[1]), e, a[3]])
		"over":
			game.end_match()


func _weapon_fx(e: Swimmer, slot: int, ends: Array) -> void:
	if e == null or e == game.me:
		return
	var w := Weapons.LIST[slot]
	e.mz = 0.06
	e.w = slot
	if slot == Weapons.EEL:
		game.tell_show("arc", [e])
	else:
		game.tell_show("sfx", ["w%d" % slot, e.p, 0.8, 1.0])
	var mz := game.muzzle(e)
	if slot:
		game.tell_show("light", [mz, 5.0, Vector3(w.colour.r, w.colour.g, w.colour.b), 0.08])
	for b in ends:
		game.tell_show("fx", ["rail" if slot == Weapons.HARPOON else ("bolt" if slot == Weapons.EEL else "trace"), mz, b, w.colour, 0.7 if slot == Weapons.HARPOON else 0.07, 0.0, e, false])
		game.part(b, Vector3(randf_range(-1, 1), randf(), randf_range(-1, 1)), randf_range(0.06, 0.14), w.colour, 0.35, 1 if slot == Weapons.BUBBLER else 0, -1)


func guest_step(dt: float) -> void:
	game.t += dt
	game.left = maxf(0, game.left - dt)
	if game.hunter != null:
		game.hunter.follow(dt)
	var e := game.me
	for o in game.ents:
		o.flash = maxf(0, o.flash - dt)
		o.mz = maxf(0, o.mz - dt)
		o.wig += dt * (5 + Vector2(o.v.x, o.v.z).length() * 1.1)
	for s in game.shots:
		s.t += dt
		s.l -= dt
		if s.ghost and not game.world.clear(s.p, s.p + s.v * dt):
			s.t = 9.0
			s.v = Vector3.ZERO
		if s.w == Weapons.URCHIN:
			s.v.y -= 17 * dt
		s.p += s.v * dt
		if s.w == Weapons.TORPEDO and randf() < dt * 60:
			game.torpedo_trail(s)
	var k := game.keys
	if e.dead:
		if (k.fire or k.j) and not _asked:
			up.append(["back"])
			_asked = true
		elif not k.fire and not k.j:
			_asked = false
		return
	if game.over:
		return
	var keep := [e.fz, e.cloak, e.scent, e.puff, e.safe, e.flash, e.mz]
	game.tick_ability(e, dt)
	e.fz = keep[0]
	e.cloak = keep[1]
	e.scent = keep[2]
	e.puff = keep[3]
	e.safe = keep[4]
	e.flash = keep[5]
	e.mz = keep[6]
	e.cool = maxf(0, e.cool - dt)
	if e.sw > 0:
		e.sw -= dt
		if e.sw <= 0.16:
			e.w = e.want
	_seen = 1
	game.steer(e, dt)
	_seen = 0
	if k.fire or k.tap:
		_guest_fire(e)
	k.tap = 0
	if k.ab:
		k.ab = 0
		if e.ab <= 0:
			up.append(["ab"])
			var show = game.show
			game.show = null # the host sends the sounds and bubbles
			game.ability(e)
			game.show = show
	e.kick *= exp(-dt * 12)


func _guest_fire(e: Swimmer) -> void:
	if e.cool > 0 or e.sw > 0 or game.unarmed():
		return
	if e.am[e.w] <= 0:
		game.fire(e)
		return
	_last_shot = clock.call()
	var n := game.shots.size()
	up.append(["shot", e.w, e.yaw, e.pitch, e.p, _seen_time(), _behind])
	game.fire(e)
	for s in game.shots.slice(n):
		s.ghost = true
		s.id = -s.id


# the moment of the match we are looking at
func _seen_time() -> float:
	return clock.call() + (_off if _off != null else 0.0) - _behind


func guest_sync(dt: float) -> void:
	var rt := _seen_time()
	for e in game.ents:
		if e == game.me or e.snaps.is_empty():
			continue
		var s: Array = e.snaps
		var i := s.size() - 1
		while i > 0 and s[i - 1][0] > rt:
			i -= 1
		var b: Array = s[i]
		var a: Array = s[maxi(0, i - 1)]
		if rt >= b[0]:
			e.p = b[1] + b[2] * minf(rt - b[0], 0.1)
			e.yaw = b[3]
			e.pitch = b[4]
		elif a[1].distance_to(b[1]) > 4:
			e.p = b[1]
			e.yaw = b[3]
		else:
			var k := clampf((rt - a[0]) / maxf(0.001, b[0] - a[0]), 0, 1)
			e.p = a[1].lerp(b[1], k)
			e.yaw = lerp_angle(a[3], b[3], k)
			e.pitch = lerpf(a[4], b[4], k)
		e.v = b[2]
	_wait += dt
	if _wait < 1.0 / (link.rate * 1.35):
		return
	_wait = 0
	var e := game.me
	# shots, votes and the like must arrive; where we are is out of date a moment later anyway
	link.send("host", {"t": "i", "p": e.p, "v": e.v, "y": e.yaw, "x": e.pitch, "g": e.ground, "w": e.want, "sq": e.sq, "u": up}, not up.is_empty())
	up = []


func vote_for(i: int, for_mode: bool) -> void:
	if role == "client":
		up.append(["mode_vote" if for_mode else "vote", i])
	else:
		game.cast_vote(game.me, i, for_mode)


func swap() -> void:
	if role == "client":
		up.append(["swap"])
	else:
		game.swap_now(game.me)


func pick_fish(fi: int) -> void:
	if role == "client" and link.state == "open":
		link.send("host", {"t": "fish", "fi": fi, "w": game.my_wear})
