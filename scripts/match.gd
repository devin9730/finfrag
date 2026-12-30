# The rules of a match: moving, shooting, abilities, pickups, scores, races and votes.
# It knows nothing about drawing. Whatever shows the game sets `show` and gets told what happened,
# and `net` carries the match to other computers. Both can be missing, as they are in the tests.
class_name Match
extends Node

const GRAV := 25.0
const SKILLS := [
	{"n": "Fry", "err": 0.13, "turn": 4.0, "react": 0.65, "dmg": 0.55, "fire": 0.55},
	{"n": "Keeper", "err": 0.07, "turn": 6.5, "react": 0.4, "dmg": 0.8, "fire": 0.8},
	{"n": "Trophy", "err": 0.038, "turn": 10.0, "react": 0.24, "dmg": 1.0, "fire": 0.95},
	{"n": "Leviathan", "err": 0.016, "turn": 16.0, "react": 0.13, "dmg": 1.0, "fire": 1.0},
]
const MODES := [["ffa", "Every fish for itself"], ["team", "Teams"], ["harpoon", "Harpoons only"], ["race", "Aquatic Arms Race"]]
const TEAMS := ["Coral", "Tide"]
const KRILL := ["", "", "Double Krill", "Triple Krill", "Quad Krill", "Ultra Krill", "Krillionaire"]
const VERBS := {"tele": "telefragged", "ram": "skewered", "puff": "popped", "zap": "short-circuited", "flop": "flattened", "lava": "cooked", "fall": "knocked into the deep"}
const GUN_VERBS := ["netted", "bubbled", "peppered", "urchined", "torpedoed", "cabled", "harpooned", "sprinkled"]
const ITEMS := {
	"h25": {"n": "Krill tin", "h": 25.0, "r": 22.0}, "h50": {"n": "Prawn tin", "h": 50.0, "r": 28.0}, "h100": {"n": "Whale tin", "h": 100.0, "r": 38.0, "m": 200.0},
	"s5": {"n": "Scale", "s": 5.0, "r": 22.0}, "s50": {"n": "Scale mail", "s": 50.0, "r": 28.0}, "s100": {"n": "Shell plate", "s": 100.0, "r": 32.0},
	"frenzy": {"n": "Feeding frenzy: triple damage", "r": 90.0},
}
# Aquatic Arms Race: every krill hands you the next weapon in this order. A krill with the last one wins
# the round, and the first fish to win two rounds wins the race. frags holds the weapon you are on.
const RACE := [4, 5, 7, 2, 1, 6, 3, 0]
const ROUNDS := 2

var cfg := {"map": 0, "mode": "ffa", "bots": 5, "skill": 1, "limit": 20, "fill": true}
var my_name := "You"
var my_fish := 0
var my_wear := {} # what your fish has on

var show = null
var net = null
var world: World
var hunter: Hunter = null # what wakes up in The Mall
var fish: Array = FishData.list()

var on := false
var over := false
var sim := false # a test is running the match with nobody watching
var models := true # tests leave the drawing out
var t := 0.0
var left := 0.0
var ents: Array[Swimmer] = []
var me: Swimmer
var shots: Array = [] # {id, w, e, p, v, l, t, off, r, dead, ghost}
var round_no := 1
var first := true
var warned := 0
var vote = null # {o, c, v, mo, mc, mv, t, more}
var next_id := 1
var next_shot := 0
var next_bot := 0

# what the player is holding down
var keys := {"f": 0, "b": 0, "l": 0, "r": 0, "j": 0, "fire": 0, "zoom": 0, "ab": 0, "tap": 0, "jt": 0}

# the last hit_ents()
var he: Swimmer
var ht := 0.0
var _quiet := 0
var _built := {}


func tell_show(what: String, args := []) -> void:
	if show != null and not sim:
		show.callv(what, args)


func client() -> bool:
	return net != null and net.role == "client"


func hosting() -> bool:
	return net != null and net.role == "host"


# notes something for the other computers
func rec(a: Array) -> void:
	if net != null and _quiet == 0:
		net.rec(a)


func race() -> bool:
	return cfg.mode == "race"


func foe(a: Swimmer, b: Swimmer) -> bool:
	return a != b and (cfg.mode != "team" or a.team != b.team)


func by_id(i) -> Swimmer:
	for e in ents:
		if e.id == i:
			return e
	return null


func humans() -> Array[Swimmer]:
	return ents.filter(func(e): return not e.bot)


func load_world(i: int, with_models := true) -> void:
	if world != null and world.index == i and (world.mesh != null or not with_models):
		return
	# an arena that was built once is kept, so that coming back to it takes no time
	if with_models and _built.has(i):
		world = _built[i]
	else:
		world = World.new()
		world.load_arena(i, with_models)
		if with_models:
			_built[i] = world
	tell_show("arena_loaded")


# ---------- starting and joining ----------

func new_swimmer(id: int, fi: int, who: String, bot: bool) -> Swimmer:
	var e := Swimmer.new()
	e.id = id
	e.fi = fi
	e.f = fish[fi]
	e.name = who
	e.bot = bot
	e.team = id % 2
	e.wig = randf() * 9.0
	e.has.resize(8)
	e.am.resize(8)
	return e


func add_swimmer(fi: int, who: String, bot: bool, nid := 0) -> Swimmer:
	var e := new_swimmer(next_id, fi, who, bot)
	next_id += 1
	var c := [0, 0]
	for o in ents:
		c[o.team] += 1
	e.team = 1 if c[1] < c[0] else 0
	e.nid = nid
	ents.append(e)
	return e


func drop_swimmer(e: Swimmer) -> void:
	e.dead = true
	e.gone = true
	ents.erase(e)
	tell_show("left", [e])


# bots fill whatever places people leave free
func fill_bots(fresh := false) -> void:
	var want: int = cfg.bots
	if net != null and net.role != "":
		want = maxi(0, cfg.bots + 1 - humans().size()) if cfg.fill else 0
	var b := ents.filter(func(e): return e.bot)
	while b.size() > want:
		var c := [0, 0]
		for o in ents:
			c[o.team] += 1
		var big := 1 if c[1] > c[0] else 0
		var out: Swimmer = b[0]
		for x in b:
			if x.team == big:
				out = x
				break
		drop_swimmer(out)
		b.erase(out)
	while b.size() < want:
		var fi := next_bot % 8
		next_bot += 1
		var names: Array = fish[fi].bots
		var who: String = names.pick_random()
		for n in names:
			if not ents.any(func(e): return e.name == n):
				who = n
				break
		var e := add_swimmer(fi, who, true)
		b.append(e)
		if fresh:
			spawn(e)


func start(keep := false) -> void:
	sim = false
	load_world(cfg.map, show != null and models)
	world.items.resize(world.base_items)
	on = true
	t = 0.0
	shots = []
	over = false
	left = 600.0
	first = true
	warned = 0
	vote = null
	wake_hunter()
	if keep:
		for e in ents:
			e.frags = 0
			e.deaths = 0
			e.shots = 0
			e.hits = 0
			e.multi = 0
			e.multi_t = -99.0
			e.rail_run = 0
			e.lead = -1
			e.hurt_t = -9.0
			e.last_t = -99.0
			e.last = null
			e.swap_t = -99.0
			e.trail = 0.0
			e.so = Vector3.ZERO
			e.ai.next = 0.0
			e.ai.vis = null
			e.ai.tgt = null
	else:
		round_no = 1
		ents = []
		me = new_swimmer(0, my_fish, my_name if net != null and net.role != "" else "You", false)
		me.wear = my_wear
		ents.append(me)
		next_id = 1
		next_bot = randi() % 8
	if hosting():
		net.add_missing_players()
	fill_bots()
	if hosting():
		net.match_started()
	for it in world.items:
		it.on = it.k != "frenzy"
		it.t = 0.0 if it.on else 30.0
		if race() and (it.k == "frenzy" or it.k[0] == "w" or it.k[0] == "a"):
			it.on = false
			it.t = INF
	for e in ents:
		spawn(e)
	tell_show("match_started")


# while something hunts in the dark, nobody can shoot
func unarmed() -> bool:
	return hunter != null and hunter.awake and not over


func wake_hunter() -> void:
	hunter = Hunter.new() if world.hunter > 0 else null


func stop() -> void:
	on = false
	over = false
	vote = null


# become the fish you picked right away, unless you are in the middle of a fight
func swap_now(e: Swimmer) -> void:
	if e.next_fish < 0 or e.next_fish == e.fi or e.dead or over:
		return
	if t - e.hurt_t < 3.0 or t - e.swap_t < 10.0:
		tell(e, "notice", ["Too soon to switch. You change at your next respawn"])
		return
	e.swap_t = t
	spawn(e)
	if e == me:
		tell_show("respawned")


func spawn(e: Swimmer) -> void:
	if e.next_fish >= 0:
		e.fi = e.next_fish
		e.f = fish[e.fi]
		e.next_fish = -1
		e.wear = e.next_wear
		if hosting():
			net.roster_changed = true
	var best := world.spawns[0]
	var bs := -1e9
	for s in world.spawns:
		var d := 30.0
		for o in ents:
			if not o.dead and o != e:
				d = minf(d, s.distance_to(o.p) * (1.0 if foe(e, o) else 2.0))
		d += randf() * 9.0
		if d > bs:
			bs = d
			best = s
	e.p = best
	e.v = Vector3.ZERO
	e.yaw = atan2(best.x, best.z)
	e.pitch = 0.0
	e.hp = e.f.hp
	e.ar = 0.0
	e.dead = false
	reset_effects(e)
	e.safe = 1.2
	e.streak = 0
	if cfg.mode == "harpoon":
		_kit(e, [0, 6])
		e.w = 6
	elif race():
		_kit(e, [race_weapon(e)])
		e.w = race_weapon(e)
	else:
		_kit(e, [0, 1])
		e.am[1] = 100.0
		e.w = 1
	e.want = e.w
	e.re = false
	e.past = []
	e.ai.path = []
	e.ai.tgt = null
	e.ai.gt = 0.0
	if e.nid:
		e.sq += 1
		tell(e, "spawn", [e.p, e.yaw, e.sq])
	rec(["sp", e.mid()])
	spawn_fx(e.mid())


func reset_effects(e: Swimmer) -> void:
	for k in ["fz", "ab", "cloak", "scent", "puff", "dash", "flop", "glide", "pad_t", "sw", "step", "burn"]:
		e.set(k, 0.0)
	e.cool = 0.2
	e.hist = []


# exactly these weapons, with endless ammo
func _kit(e: Swimmer, which: Array) -> void:
	for i in 8:
		e.has[i] = 1 if i in which else 0
		e.am[i] = INF if i in which else 0.0


func race_weapon(e: Swimmer) -> int:
	return RACE[clampi(e.frags, 0, 7)]


func race_up(e: Swimmer) -> void:
	if e.frags >= 8:
		return
	var w := race_weapon(e)
	_kit(e, [w])
	e.prev = -1
	e.want = w
	e.sw = 0.32
	if e == me:
		tell_show("weapon_name", [w])
	esfx(e, "weapon", 0.7)
	if e.frags == 7:
		for h in humans():
			tell(h, "notice", ["Last weapon! Net one more fish to win the round" if h == e else e.name + " is on the last weapon"])


# ---------- effects ----------

# runs something whose effects the other computers work out for themselves
func quietly(f: Callable) -> void:
	_quiet += 1
	f.call()
	_quiet -= 1


func wsfx(n: String, p: Vector3, v := 1.0, r := 1.0) -> void:
	rec(["s", n, -1, p, v, r])
	tell_show("sfx", [n, p, v, r])


func esfx(e: Swimmer, n: String, v := 1.0, r := 1.0) -> void:
	rec(["s", n, e.id, e.p, v, r])
	tell_show("sfx", [n, null if e == me else e.p, v, r])


func burst(p: Vector3, n: int, c: Color, sp: float, l := 0.5, k := 0, s := 0.1, g := 0.0) -> void:
	rec(["b", p, n, c, sp, l, k, s, g])
	tell_show("burst", [p, n, c, sp, l, k, s, g])


func flash(p: Vector3, r: float, c: Vector3, l := 0.15) -> void:
	rec(["f", p, r, c, l])
	tell_show("light", [p, r, c, l])


# kind: rail, bolt, trace or ring
func fx(k: String, a: Vector3, b: Vector3, c: Color, l: float, r := 0.0, e: Swimmer = null, big := false) -> void:
	rec(["x", k, a, b, c, l, r, e.id if e != null else -1, big])
	tell_show("fx", [k, a, b, c, l, r, e, big])


func part(p: Vector3, v: Vector3, s: float, c: Color, l: float, k := 0, g := 0.0, gr := 0.0) -> void:
	tell_show("part", [p, v, s, c, l, k, g, gr])


func spawn_fx(p: Vector3) -> void:
	quietly(func():
		burst(p, 16, Color(0.6, 1, 0.95), 4, 0.8, 1, 0.13, -2)
		wsfx("tele", p, 0.5))


func hurt_fx(e: Swimmer, d: float, dir: Vector3) -> void:
	e.flash = 0.12
	if show == null or sim:
		return
	var m := e.mid()
	for i in int(minf(12, 2 + d / 9.0)):
		part(m, Vector3(randf_range(-3, 3) + dir.x * 3, randf_range(-1, 4), randf_range(-3, 3) + dir.z * 3), randf_range(0.04, 0.13), Color(0.75, 0.95, 1) if i % 3 else Color.html(e.f.col), randf_range(0.4, 0.9), 1 if i % 3 else 4, -3.0 if i % 3 else 8.0)


func die_fx(e: Swimmer, m: Vector3, v: Vector3) -> void:
	var c := Color.html(e.f.col)
	quietly(func():
		burst(m, 26, c, 8, 1.1, 4, 0.11, 12)
		burst(m, 30, Color(0.8, 1, 1), 6, 1.4, 1, 0.16, -4)
		burst(m, 8, c.lerp(Color(0.96, 0.97, 0.95), 0.3), 3, 0.7, 2, 0.7)
		wsfx("gib", m)
		tell_show("bones", [m, Vector3(v.x * 0.4 + randf_range(-1, 1), 5, v.z * 0.4 + randf_range(-1, 1)), e.yaw]))


func boom_fx(p: Vector3, kind: int, rad: float) -> void:
	var c := Weapons.LIST[kind].colour
	quietly(func():
		if kind != Weapons.PLANKTON:
			wsfx("boom", p)
			burst(p, 16, Color(1, 0.75, 0.35), 9, 0.45, 0, 0.5)
			burst(p, 14, Color(0.7, 0.95, 1), 7, 1, 1, 0.2, -5)
			for i in 5:
				part(p, Vector3(randf_range(-2, 2), randf_range(0, 3), randf_range(-2, 2)), randf_range(0.7, 1.2), Color(0.25, 0.3, 0.32), 0.8, 2, 0, 1.5)
			fx("ring", p, p, c, 0.35, rad)
			flash(p, rad * 3.4, Vector3(1.9, 1.2, 0.6), 0.35)
			tell_show("shake_from", [p, 14.0, 0.8])
		else:
			wsfx("pop", p, 0.35)
			burst(p, 6, c, 4, 0.3, 0, 0.2)
			flash(p, 4, Vector3(c.r, c.g, c.b), 0.12))


# a message for one player's screen, wherever that player is
func tell(e: Swimmer, what: String, args: Array) -> void:
	if e == me:
		tell_show("on_" + what, args)
	elif e.nid and net != null:
		net.tell_player(e.nid, what, args)


func notice_all(s: String) -> void:
	rec(["n", s])
	tell_show("on_notice", [s])


func feed(a: Swimmer, e: Swimmer, v: String) -> void:
	if hosting():
		rec(["feed", a.id if a != null else -1, e.id, v])
	tell_show("feed", [a, e, v])


# ---------- movement ----------

func move(e: Swimmer, dt: float, wx: float, wz: float, jump: bool) -> void:
	var sp: float = 10.2 * e.f.spd * (1.25 if e.scent > 0 else 1.0)
	var v := e.v
	if e.dash > 0:
		e.dash -= dt
	elif e.ground and not jump:
		var s := Vector2(v.x, v.z).length()
		if s > 0.01:
			var k := maxf(0.0, s - maxf(s, 3.2) * 6.0 * dt) / s
			v.x *= k
			v.z *= k
	if e.ground and jump and e.flop <= 0:
		v.y = 8.6
		e.ground = false
		esfx(e, "jump", 0.45)
	e.gliding = e.glide > 0 and jump and v.y < 2
	if e.glide > 0:
		e.glide -= dt
	var l := Vector2(wx, wz).length()
	if l > 0.01 and e.dash <= 0:
		wx /= l
		wz /= l
		var cur := v.x * wx + v.z * wz
		var push := 10.0 if e.ground else (3.0 if e.gliding else 1.2 * clampf(1.0 - (Vector2(v.x, v.z).length() - 13.0) / 14.0, 0.06, 1.0))
		var add := minf(sp - cur, push * sp * dt)
		if add > 0:
			v.x += wx * add
			v.z += wz * add
	if not e.ground:
		v.y -= GRAV * dt * (0.16 if e.gliding else 1.0) * (0.1 if e.dash > 0 else 1.0)
	if e.gliding and v.y < -2.5:
		v.y = lerpf(v.y, -2.5, minf(1.0, dt * 7.0))
	if e.pad_t > 0:
		e.pad_t -= dt
	var was := e.ground
	var fell := v.y
	var n := maxi(1, ceili(v.length() * dt / 0.22))
	var h := dt / n
	var p := e.p
	e.ground = false
	for q in n:
		for ax in [0, 2]:
			if v[ax] == 0.0:
				continue
			var old: float = p[ax]
			p[ax] += v[ax] * h
			var b := world.over(p)
			if b >= 0:
				var top := world.hi[b].y
				var up := top - p.y
				if up > 0 and up <= 0.58 and (was or v.y <= 1.0) and world.over(Vector3(p.x, top + 0.002, p.z)) < 0:
					e.step += p.y - (top + 0.002)
					p.y = top + 0.002
					if v.y < 0:
						v.y = 0
				else:
					p[ax] = old
					v[ax] = 0
					e.wall = 0.2
		p.y += v.y * h
		for g in 5:
			var b := world.over(p)
			if b < 0:
				break
			if v.y <= 0:
				p.y = world.hi[b].y + 0.002
				e.ground = true
			else:
				p.y = world.lo[b].y - World.HEIGHT - 0.002
			v.y = 0.0 if e.ground else minf(v.y, 0.0)
	if not e.ground and v.y <= 0.1:
		var b := world.over(p - Vector3(0, 0.05, 0))
		if b >= 0:
			e.ground = true
			p.y = world.hi[b].y + 0.002
			v.y = 0
		elif was and e.pad_t <= 0:
			b = world.over(p - Vector3(0, 0.56, 0))
			if b >= 0 and world.hi[b].y <= p.y:
				var d := p.y - world.hi[b].y - 0.002
				p.y -= d
				e.step += d
				e.ground = true
				v.y = 0
	e.p = p
	e.v = v
	if e.wall > 0:
		e.wall -= dt
	if e.ground and not was:
		if fell < -9:
			esfx(e, "land", 0.5)
		e.glide = 0
		if e.flop > 0:
			flop_hit(e, -fell)
	e.step *= exp(-dt * 14.0)
	for a in world.pads:
		if absf(e.p.x - a.p.x) < 1.25 and absf(e.p.z - a.p.z) < 1.25 and absf(e.p.y - a.p.y) < 0.7 and e.pad_t <= 0:
			e.p.x = a.p.x
			e.p.z = a.p.z
			e.v = a.v
			e.ground = false
			e.pad_t = a.T * 0.9
			e.dash = 0
			e.trail = a.T * 0.8
			esfx(e, "pad", 0.8)
			burst(a.p + Vector3(0, 0.3, 0), 10, Color(1, 0.8, 0.3), 4, 0.5, 0, 0.2)
	for a in world.teles:
		if Vector2(e.p.x - a.p.x, e.p.z - a.p.z).length() < 0.95 and absf(e.p.y - a.p.y) < 1.2:
			burst(e.mid(), 18, Color(0.5, 1, 0.95), 5, 0.6, 0, 0.25)
			e.p = a.t
			e.v = Swimmer.dir(a.y, 0) * maxf(6.0, Vector2(e.v.x, e.v.z).length())
			e.yaw = a.y
			e.ai.path = []
			esfx(e, "tele", 0.9)
			burst(e.mid(), 18, Color(0.5, 1, 0.95), 5, 0.6, 0, 0.25)
			if client():
				net.up.append(["tele"])
			else:
				tele_hit(e)
	fall_check(e)


func tele_hit(e: Swimmer) -> void:
	for o in ents.duplicate():
		if o != e and not o.dead and o.p.distance_to(e.p) < 1.1:
			hurt(o, e, 500, Vector3.UP, "tele")


func burn(e: Swimmer, dt: float) -> void:
	if world.cracks.is_empty() or over:
		return
	if e.burn > 0:
		e.burn -= dt
		return
	if e.p.y > 0.3 or e.safe > 0 or not world.crack_at(e.p.x, e.p.z, 0.12):
		return
	e.burn = 0.35
	burst(e.p, 12, Color(1, 0.45, 0.12), 4, 0.6, 0, 0.22, -2)
	esfx(e, "zap", 0.5, 0.6)
	var by := e
	if e.last != null and not e.last.gone and t - e.last_t < 5 and e.hp <= 14 and foe(e.last, e):
		by = e.last
	hurt(e, by, 31 if by == e else 14, Vector3(0, 0.3, 0), "lava")


func fall_check(e: Swimmer) -> void:
	if e.p.y < (-26.0 if world.abyss else -8.0):
		hurt(e, e.last if e.last != null and not e.last.gone and t - e.last_t < 5 else e, 9999, Vector3.ZERO, "fall")


# ---------- damage ----------

# kind is a weapon number or one of the words in VERBS
func hurt(e: Swimmer, a: Swimmer, d: float, dir: Vector3, kind, kb := 1.0) -> void:
	if e.dead or over or client():
		return
	var word := kind is String
	var own := e == a
	if not own and not foe(a, e) and not (word and kind == "fall"):
		return
	if not own and a.fz > 0:
		d *= 3
	if not own and a.bot and not e.bot:
		d *= SKILLS[cfg.skill].dmg
	if e.puff > 0 and d < 500:
		d *= 0.5
	var k: float = minf(d, 180) * 0.15 * (0.78 if own else 1.0) * kb * (0.7 if e.f.id == "blob" else 1.0)
	if d < 900:
		e.v += dir * k
		if dir.y * k > 2:
			e.ground = false
		if e.nid and k > 0.05:
			tell(e, "push", [dir * k])
	if own and d < 900:
		d *= 0.45
	if e.safe > 0 and not (word and kind in ["fall", "tele", "eaten"]):
		return
	if cfg.mode == "harpoon" and not word and kind == Weapons.HARPOON:
		d = 9999
	var soaked := 0.0
	if d < 500:
		soaked = minf(e.ar, d * 0.66)
		e.ar -= soaked
	e.hp -= d - soaked
	e.flash = 0.12
	e.hurt_t = t
	if not own:
		e.last = a
		e.last_t = t
	if e.bot and not own and e.ai.tgt == null:
		e.ai.tgt = a
		e.ai.see = 0
	hurt_fx(e, d, dir)
	rec(["h", e.id, minf(d, 200), dir])
	if not a.bot and not own:
		tell(a, "hit", [e.hp <= 0, d])
	if not e.bot and d > 1:
		tell(e, "ouch", [d, a.id, own])
	if e.hp <= 0:
		die(e, a, kind)


func die(e: Swimmer, a: Swimmer, kind) -> void:
	var word := kind is String
	var own := e == a
	e.dead = true
	e.deaths += 1
	e.rt = randf_range(1.8, 3.2) if e.bot else 1.1
	e.killer = null if own else a
	e.streak = 0
	e.died_at = e.p
	var m := e.mid()
	rec(["die", e.id, m, e.v])
	die_fx(e, m, e.v)
	if e.fz > 2:
		world.items.append({"k": "frenzy", "p": e.p, "on": true, "t": 0.0, "drop": e.fz, "node": -1})
	elif e.w > 1 and cfg.mode != "harpoon" and not race() and not (world.abyss and e.p.y < -4):
		world.items.append({"k": "w%d" % e.w, "p": e.p, "on": true, "t": 0.0, "drop": 18.0, "node": -1})
	if own:
		if not race() and not (word and kind in ["eaten", "dark"]):
			e.frags -= 1
	else:
		a.frags += 1
		a.streak += 1
		if race():
			race_up(a)
		var verb: String = VERBS[kind] if word else GUN_VERBS[kind]
		feed(a, e, verb)
		a.multi = a.multi + 1 if t - a.multi_t < 4 else 1
		a.multi_t = t
		if not a.bot:
			_praise(a, e, kind, verb)
		first = false
		if a.multi == 6:
			rec(["kr", a.id])
			tell_show("krillionaire", [a])
	if own:
		var how := "did that to themselves"
		if word:
			how = {"fall": "swam off the edge", "lava": "touched the lava", "eaten": "got eaten for staring", "dark": "was dragged into the dark"}.get(kind, how)
		feed(null, e, how)
	if not e.bot:
		tell(e, "dead", [-1 if own else a.id, kind])
	check_end()


func _praise(a: Swimmer, e: Swimmer, kind, verb: String) -> void:
	var word := kind is String
	var md := ""
	if first:
		md = "First bite"
	if not word and kind == Weapons.HARPOON:
		a.rail_run += 1
		if a.rail_run % 2 == 0:
			md = "Two on the line"
	else:
		a.rail_run = 0
	if not word and kind == Weapons.TORPEDO and not e.ground and e.p.y > 1 and md == "":
		md = "Mid-water catch"
	if not word and kind == Weapons.NET:
		md = "In the bag"
	if word and kind == "flop":
		md = "Pancaked"
	if a.streak == 5:
		md = "Five-fish streak"
	if a.streak == 10:
		md = "Overfishing"
	var did := "You " + verb + " " + e.name
	# quick krills in a row. The first four are for the scorer alone; a Krillionaire is news for everyone
	var special := a.multi >= 2 and a.multi <= 6
	if special:
		tell(a, "krill", [a.multi, did + ". " + rank_text(a)])
	else:
		tell(a, "centre", [did, rank_text(a)])
	if md != "" and a.multi < 6:
		tell(a, "medal", [md, special])


func team_score(i: int) -> int:
	var s := 0
	for e in ents:
		if e.team == i:
			s += e.frags
	return s


func ranked() -> Array[Swimmer]:
	var r := ents.duplicate()
	r.sort_custom(func(a, b): return a.deaths < b.deaths if a.frags == b.frags else a.frags > b.frags)
	return r


# whether you have won the match that is over. In a race only the last round counts
func i_won() -> bool:
	if not over or me == null or ents.size() < 2:
		return false
	if race():
		return me.rounds >= ROUNDS
	if cfg.mode == "team":
		return team_score(me.team) > team_score(1 - me.team)
	return ents.all(func(e): return e == me or e.frags < me.frags or e.frags == me.frags and ranked()[0] == me)


func rank_text(m: Swimmer) -> String:
	if race():
		return "That was all eight weapons" if m.frags >= 8 else "Weapon %d of 8: %s" % [m.frags + 1, Weapons.LIST[race_weapon(m)].name]
	if cfg.mode == "team":
		return "%s %d, %s %d" % [TEAMS[0], team_score(0), TEAMS[1], team_score(1)]
	var place := 1
	var same := 0
	for e in ents:
		if e.frags > m.frags:
			place += 1
		elif e.frags == m.frags:
			same += 1
	return ("Tied for " if same > 1 else "") + (["1st", "2nd", "3rd"][place - 1] if place < 4 else "%dth" % place) + " place with %d" % m.frags


func check_end() -> void:
	if over:
		return
	if race():
		if left <= 0 or ents.any(func(e): return e.frags >= 8):
			end_match()
		return
	var top := maxi(team_score(0), team_score(1)) if cfg.mode == "team" else ranked()[0].frags
	if top >= cfg.limit or left <= 0:
		end_match()
		return
	var q: int = cfg.limit - top
	if q <= 3 and q != warned:
		warned = q
		notice_all("%d %s left" % [q, "frag" if q == 1 else "frags"])
	if cfg.mode == "team":
		return
	for h in humans():
		var lead := 1 if ents.size() > 1 and ents.all(func(e): return e == h or e.frags < h.frags) else 0
		if h.lead != -1 and lead != h.lead:
			tell(h, "notice", ["You took the lead" if lead else "You lost the lead"])
		h.lead = lead


# ---------- the end, and the vote for what comes next ----------

func end_match() -> void:
	if over:
		return
	over = true
	if not client() and (not sim or race()):
		var more := false
		if race():
			var w := ranked()[0]
			w.rounds += 1
			more = w.rounds < ROUNDS
		if hosting():
			net.roster_changed = true
		var o := range(Arenas.list().size())
		o.erase(cfg.map)
		vote = {"o": o, "c": _zeros(o.size()), "v": {}, "mo": null if more else range(MODES.size()), "mc": _zeros(MODES.size()), "mv": {}, "t": 18.0, "more": more}
	if hosting():
		rec(["over"])
	tell_show("match_ended")


func _zeros(n: int) -> Array:
	var a := []
	a.resize(n)
	a.fill(0)
	return a


func cast_vote(e: Swimmer, i, for_mode := false) -> void:
	if vote == null:
		return
	var o = vote.mo if for_mode else vote.o
	if o == null or not i in o:
		return
	var b: Dictionary = vote.mv if for_mode else vote.v
	b[e.id] = i
	var c := []
	for x in o:
		var n := 0
		for q in ents:
			if b.get(q.id) == x:
				n += 1
		c.append(n)
	vote["mc" if for_mode else "c"] = c


func _winner(o: Array, c: Array) -> int:
	var top: int = c.max()
	var best := []
	for i in o.size():
		if c[i] == top:
			best.append(o[i])
	return best.pick_random()


# true when it has started the next match
func tick_vote(dt: float) -> bool:
	vote.t -= dt
	if vote.t > 3 and humans().all(func(h): return vote.v.has(h.id) and (vote.mo == null or vote.mv.has(h.id))):
		vote.t = 3.0
	if vote.t > 0:
		return false
	var v: Dictionary = vote
	vote = null
	cfg.map = _winner(v.o, v.c)
	if v.mo != null and v.mc.max() > 0:
		cfg.mode = MODES[_winner(v.mo, v.mc)][0]
	if v.more:
		round_no += 1
	var was := sim
	start(v.more)
	sim = was
	clear_keys()
	tell_show("next_match")
	return true


func clear_keys() -> void:
	for k in keys:
		keys[k] = 0


# ---------- weapons ----------

# the nearest fish a ray goes through before far. Sets he and ht
func hit_ents(o: Vector3, d: Vector3, far: float, own: Swimmer, pad := 0.0, only: Swimmer = null) -> bool:
	he = null
	ht = far
	for e in ents:
		if e == own or e.dead or only != null and e != only:
			continue
		var r := 0.56 + pad + (0.3 if e.puff > 0 else 0.0)
		var lo := Vector3(e.p.x - r, e.p.y - 0.05 - pad, e.p.z - r)
		var hi := Vector3(e.p.x + r, e.p.y + 1.85 + pad, e.p.z + r)
		var a := 0.0
		var z := ht
		var ok := true
		for i in 3:
			if absf(d[i]) < 1e-9:
				if o[i] < lo[i] or o[i] > hi[i]:
					ok = false
					break
			else:
				var p := (lo[i] - o[i]) / d[i]
				var q := (hi[i] - o[i]) / d[i]
				a = maxf(a, minf(p, q))
				z = minf(z, maxf(p, q))
				if a > z:
					ok = false
					break
		if ok and a < ht:
			ht = a
			he = e
	return he != null


func muzzle(e: Swimmer) -> Vector3:
	if e == me and not e.dead:
		return e.eye() + e.aim() * 0.9 + e.side() * 0.24 - Vector3(0, 0.2, 0)
	return e.p + Swimmer.dir(e.yaw, e.pitch * 0.7) + e.side() * 0.34 + Vector3(0, 0.8, 0)


func fire(e: Swimmer) -> void:
	if e.cool > 0 or e.sw > 0 or e.dead or unarmed():
		return
	var slot := e.w
	var w := Weapons.LIST[slot]
	if e.am[slot] <= 0:
		if e == me and e.emp <= 0:
			tell_show("sfx", ["empty", null, 1.0, 1.0])
			e.emp = 0.4
			auto_switch(e)
		return
	e.cool = w.cool
	e.am[slot] -= 1
	e.mz = 0.06
	e.kick = 1.0
	e.cloak = 0
	e.safe = 0
	e.shots += 1
	var ends := []
	var o := e.eye()
	var mz := muzzle(e)
	var f := e.aim()
	_quiet += 1
	if slot == Weapons.EEL:
		tell_show("arc", [e])
	else:
		esfx(e, "w%d" % slot, 0.7)
	if e.fz > 0 and randf() < 0.5:
		esfx(e, "frenzy", 0.25, 2)
	if slot:
		flash(mz, 5, Vector3(w.colour.r, w.colour.g, w.colour.b), 0.08)
	_quiet -= 1
	if w.melee > 0:
		if hit_ents(o, f, w.reach, e, 0.25) and world.clear(o, he.mid()):
			hurt(he, e, w.melee, Vector3(f.x, 0.35, f.z), 0, 1.6)
			if not client():
				esfx(e, "bag", 0.85)
	elif w.speed > 0:
		var p := o + f * 0.5
		if not world.clear(o, p):
			p = o
		next_shot += 1
		shots.append({"id": next_shot, "w": slot, "e": e, "p": p, "v": f * w.speed + Vector3(0, 3 if slot == Weapons.URCHIN else 0, 0), "l": 2.4 if slot == Weapons.URCHIN else 6.0, "t": 0.0, "off": mz - p, "r": randf() * 9.0, "dead": false, "ghost": false})
	else:
		_hitscan(e, slot, w, o, f, mz, ends)
	rec(["w", e.id, slot, ends])


func _hitscan(e: Swimmer, slot: int, w: Weapons.Weapon, o: Vector3, f: Vector3, mz: Vector3, ends: Array) -> void:
	var sum := {} # fish: [damage, direction]
	var rt := e.side()
	var up := rt.cross(f)
	for i in w.pellets:
		var a := randf() * TAU
		var r := sqrt(randf()) * w.spread
		var d := (f + rt * (cos(a) * r) + up * (sin(a) * r)).normalized()
		var wall := world.trace(o, d, w.reach)
		var wt := world.hit_t
		var wn := world.hit_n
		if slot == Weapons.HARPOON: # goes through every fish in line
			var end := o + d * wt
			var hit := []
			for x in ents:
				if x != e and not x.dead and hit_ents(o, d, wt, e, 0, x):
					hit.append(x)
			for x in hit:
				hurt(x, e, w.dmg, d, slot)
			if hit.is_empty():
				e.rail_run = 0
			else:
				e.hits += 1
			ends.append(end)
			quietly(func():
				fx("rail", mz, end, w.colour, 0.7, 0, e)
				burst(end, 10, w.colour, 4, 0.4, 0, 0.18))
			continue
		var got := hit_ents(o, d, wt, e, 0.12 if slot == Weapons.EEL else 0.0)
		var end := o + d * ht
		if got:
			if not sum.has(he):
				sum[he] = [0.0, d]
			sum[he][0] += w.dmg
		elif wall and (slot != Weapons.EEL or randf() < 0.4):
			var at := end + wn * 0.05
			part(at, wn * 2 + Vector3(randf_range(-1, 1), randf(), randf_range(-1, 1)), randf_range(0.05, 0.12), Color(1, 0.7, 0.4) if slot == Weapons.SCATTERSHELL else w.colour, 0.35, 1 if slot == Weapons.BUBBLER else 0, -1)
			if slot != Weapons.EEL:
				part(at, wn * 0.5, 0.2, Color(0.4, 0.45, 0.45), 0.4, 2)
		if ends.size() < 5:
			ends.append(end)
		if slot == Weapons.EEL:
			quietly(func(): fx("bolt", mz, end, w.colour, 0.055, 0, e))
		elif slot == Weapons.BUBBLER or randf() < 0.5:
			quietly(func(): fx("trace", mz, end, w.colour, 0.07, 0, e))
	for x in sum:
		e.hits += 1
		hurt(x, e, sum[x][0], sum[x][1], slot, 0.7 if slot == Weapons.EEL else 1.0)


func boom(p: Vector3, e: Swimmer, slot: int, direct: Swimmer = null) -> void:
	var w := Weapons.LIST[slot]
	rec(["q", p, slot, w.blast])
	boom_fx(p, slot, w.blast)
	for x in ents.duplicate():
		if x.dead:
			continue
		var c := Vector3(clampf(p.x, x.p.x - 0.5, x.p.x + 0.5), clampf(p.y, x.p.y, x.p.y + 1.8), clampf(p.z, x.p.z - 0.5, x.p.z + 0.5))
		var d := 0.0 if x == direct else p.distance_to(c)
		if d >= w.blast:
			continue
		var m: Vector3 = x.mid()
		if x != direct and not world.clear(p, m) and not world.clear(p, x.eye()):
			continue
		hurt(x, e, w.dmg * (1.0 - d / w.blast * 0.9), (m - p + Vector3(0, 0.25, 0)).normalized(), slot)


func move_shots(dt: float) -> void:
	for s in shots:
		s.t += dt
		s.l -= dt
		var slot: int = s.w
		if slot == Weapons.URCHIN:
			s.v.y -= 17 * dt
		var rest := dt
		var n := 0
		while rest > 1e-5 and n < 4 and not s.dead:
			n += 1
			var sp: float = s.v.length()
			var d: Vector3 = s.v / (sp if sp > 0 else 1.0)
			var far := sp * rest
			var wall := world.trace(s.p, d, far + 0.02)
			var wt := world.hit_t
			var wn := world.hit_n
			var got := hit_ents(s.p, d, wt, s.e if s.t < 0.12 or slot != Weapons.URCHIN else null, 0.1 if slot == Weapons.PLANKTON else 0.0)
			if got and (slot != Weapons.URCHIN or foe(s.e, he) or he == s.e and s.t > 0.6):
				var x := he
				s.p += d * maxf(0.0, ht - 0.05)
				s.dead = true
				if foe(s.e, x):
					s.e.hits += 1
				boom(s.p, s.e, slot, x)
				break
			if wall:
				s.p += d * maxf(0.0, wt - 0.03)
				if slot == Weapons.URCHIN:
					var k: float = s.v.dot(wn)
					s.v = (s.v - wn * (1.62 * k)) * 0.82
					if absf(k) > 3:
						wsfx("bounce", s.p, 0.6)
					if s.v.length() < 1.2:
						s.v = Vector3.ZERO
					rest -= wt / (sp if sp > 0 else 1.0)
					if sp < 1.2:
						break
				else:
					s.p += wn * 0.06
					s.dead = true
					boom(s.p, s.e, slot)
			else:
				s.p += d * far
				rest = 0.0
		if s.p.y < -40:
			s.dead = true
		if s.l <= 0 and not s.dead:
			s.dead = true
			if slot == Weapons.URCHIN:
				boom(s.p, s.e, slot)
		if slot == Weapons.TORPEDO and randf() < dt * 60:
			torpedo_trail(s)
	shots = shots.filter(func(s): return not s.dead)


func torpedo_trail(s: Dictionary) -> void:
	part(shot_pos(s), Vector3(randf_range(-0.4, 0.4), randf_range(0.3, 1.2), randf_range(-0.4, 0.4)), randf_range(0.08, 0.2), Color(1, 0.6, 0.3) if randf() < 0.4 else Color(0.8, 1, 1), 0.8, 1, -1.5)


# shots leave from the eye but are drawn leaving the muzzle
func shot_pos(s: Dictionary) -> Vector3:
	return s.p + s.off * maxf(0.0, 1.0 - s.t * 5.0)


func set_weapon(e: Swimmer, i: int) -> void:
	if i == e.want or i < 0 or not e.has[i]:
		return
	e.prev = e.w
	e.want = i
	e.sw = 0.32
	if e == me:
		tell_show("sfx", ["tick", null, 0.5, 1.0])
		tell_show("weapon_name", [i])


func auto_switch(e: Swimmer) -> void:
	for i in [4, 6, 5, 7, 2, 3, 1, 0]:
		if e.has[i] and e.am[i] > 0:
			set_weapon(e, i)
			return


# ---------- abilities ----------

func ability(e: Swimmer) -> void:
	if e.ab > 0 or e.dead:
		return
	var f := e.aim()
	var m := e.mid()
	var cd: float = e.f.cd
	match e.f.id:
		"sword":
			e.v = Vector3(f.x * 31, clampf(f.y * 31, -14, 14) + 1.5, f.z * 31)
			e.ground = false
			e.dash = 0.3
			e.rammed = []
		"hammer":
			e.scent = 5
		"puffer":
			e.puff = 2
			wsfx("slam", e.p, 0.8, 1.1)
			fx("ring", m, m, Color(1, 0.85, 0.3), 0.4, 6)
			for x in ents.duplicate():
				if foe(e, x) and not x.dead and m.distance_to(x.mid()) < 6 and world.clear(m, x.mid()):
					var a: Vector3 = x.p - e.p
					hurt(x, e, 45, Vector3(a.x, 0.55 * Vector2(a.x, a.z).length() + 0.5, a.z).normalized(), "puff", 2.3)
		"angler":
			e.cloak = 6
			burst(m, 24, Color(0.15, 0.1, 0.25), 3, 1, 2, 0.7)
		"eel":
			var from := m
			var hit := []
			while hit.size() < 3:
				var b: Swimmer = null
				var bd := 13.0
				for x in ents:
					if foe(e, x) and not x.dead and not x in hit:
						var d := from.distance_to(x.mid())
						if d < bd and world.clear(from, x.mid()):
							bd = d
							b = x
				if b == null:
					break
				hit.append(b)
				fx("bolt", from, b.mid(), Color(0.5, 1, 0.9), 0.45, 0, null, true)
				from = b.mid()
			burst(m, 24, Color(0.5, 1, 0.9), 8, 0.4, 0, 0.25)
			flash(m, 14, Vector3(0.6, 1.6, 1.5), 0.4)
			wsfx("zap", e.p)
			for x in hit:
				hurt(x, e, 40, Vector3(x.p.x - e.p.x, 0.5, x.p.z - e.p.z).normalized(), "zap")
			if hit.is_empty():
				cd = 3
		"flying":
			e.v = Vector3(f.x * 9 + e.v.x * 0.6, 12.5, f.z * 9 + e.v.z * 0.6)
			e.ground = false
			e.glide = 4
			burst(e.p, 14, Color(0.8, 1, 1), 4, 0.8, 1, 0.2)
		"gold":
			if e.hist.is_empty():
				return
			var h: Array = e.hist[0]
			burst(m, 20, Color(1, 0.7, 0.3), 5, 0.6, 0, 0.3)
			fx("rail", m, h[0] + Vector3(0, 0.95, 0), Color(1, 0.7, 0.3), 0.5)
			e.p = h[0]
			e.v = Vector3.ZERO
			e.hp = maxf(e.hp, h[1])
			e.hist = []
			e.ai.path = []
			burst(e.mid(), 20, Color(1, 0.7, 0.3), 5, 0.6, 0, 0.3)
		"blob":
			if e.ground:
				e.v.y = 11
				e.ground = false
				e.flop = 0.28
			else:
				e.flop = 0.01
	e.ab = cd
	e.safe = 0
	if e.f.id != "angler":
		e.cloak = 0
	esfx(e, "ab", 0.6)


func flop_hit(e: Swimmer, sp: float) -> void:
	e.flop = 0
	if client():
		tell_show("shake", [0.8])
		net.up.append(["flop", sp])
		return
	var m := e.p + Vector3(0, 0.3, 0)
	var d := clampf(28 + sp * 1.35, 30, 75)
	wsfx("slam", e.p, 1)
	fx("flat", m, m, Color(1, 0.6, 0.65), 0.45, 7)
	burst(m, 26, Color(0.8, 1, 1), 9, 0.8, 1, 0.2, -3)
	if e == me:
		tell_show("shake", [0.8])
	for x in ents.duplicate():
		if foe(e, x) and not x.dead:
			var q := m.distance_to(x.p)
			if q < 7 and world.clear(m, x.mid()):
				hurt(x, e, d * (1 - q / 7 * 0.5), Vector3(x.p.x - e.p.x, maxf(2, q * 0.7), x.p.z - e.p.z).normalized(), "flop", 1.2)


func tick_ability(e: Swimmer, dt: float) -> void:
	e.ab = maxf(0, e.ab - dt)
	e.cloak = maxf(0, e.cloak - dt)
	e.scent = maxf(0, e.scent - dt)
	e.puff = maxf(0, e.puff - dt)
	e.fz = maxf(0, e.fz - dt)
	e.safe = maxf(0, e.safe - dt)
	e.emp = maxf(0, e.emp - dt)
	e.mz = maxf(0, e.mz - dt)
	e.flash = maxf(0, e.flash - dt)
	if e.flop > 0:
		if e.flop > 0.02:
			e.flop -= dt
			if e.flop <= 0.02:
				e.flop = 0.01
		if e.flop <= 0.02:
			e.v.y = minf(e.v.y, -30)
			e.v.x *= 0.98
			e.v.z *= 0.98
	if e.dash > 0 and e.f.id == "sword":
		for x in ents.duplicate():
			if foe(e, x) and not x.dead and not x in e.rammed and e.mid().distance_to(x.mid()) < 1.9:
				e.rammed.append(x)
				hurt(x, e, 65, Vector3(e.v.x, 8, e.v.z).normalized(), "ram", 1.2)
		part(e.mid(), Vector3.ZERO, 0.4, Color(0.4, 0.7, 1), 0.3, 0)
	e.hist_t -= dt
	if e.hist_t <= 0:
		e.hist_t = 0.25
		if e.ground or e.f.id != "gold":
			e.hist.append([e.p, e.hp])
		if e.hist.size() > 12:
			e.hist.pop_front()
	if e.hp > e.f.hp:
		e.decay += dt
		if e.decay > 1:
			e.decay = 0
			e.hp -= 1
	if e.ar > 150 and randf() < dt:
		e.ar -= 1


# ---------- items ----------

func wants(e: Swimmer, k: String) -> bool:
	if ITEMS.has(k):
		var d: Dictionary = ITEMS[k]
		if d.has("h"):
			return e.hp < d.get("m", e.f.hp)
		if d.has("s"):
			return e.ar < 200
		return true
	var i := int(k[1])
	return k[0] == "w" and not e.has[i] or e.am[i] < Weapons.LIST[i].most


func move_items(dt: float) -> void:
	if cfg.mode == "harpoon":
		return
	for it in world.items:
		if not it.on:
			it.t -= dt
			if it.t <= 0 and it.drop <= 0:
				it.on = true
				wsfx("pop", it.p, 0.6)
				burst(it.p + Vector3(0, 0.7, 0), 10, Color(0.7, 1, 1), 3, 0.6, 1, 0.14, -1)
				if it.k == "frenzy":
					notice_all("Feeding frenzy is up")
			continue
		if it.drop > 0:
			it.drop -= dt
			if it.drop <= 0:
				it.on = false
				it.gone = true
				continue
		for e in ents:
			if e.dead or absf(e.p.x - it.p.x) > 1.05 or absf(e.p.z - it.p.z) > 1.05 or e.p.y - it.p.y > 1.3 or it.p.y - e.p.y > 1.7 or not wants(e, it.k):
				continue
			_take(e, it)
			break
	if world.items.any(func(i): return i.has("gone")):
		world.items = world.items.filter(func(i): return not i.has("gone"))


func _take(e: Swimmer, it: Dictionary) -> void:
	var k: String = it.k
	var d = ITEMS.get(k)
	var s := "ammo"
	var label := ""
	if d != null:
		label = d.n
		if d.has("h"):
			e.hp = minf(d.get("m", e.f.hp), e.hp + d.h)
			s = "mega" if d.has("m") else "health"
		elif d.has("s"):
			e.ar = minf(200, e.ar + d.s)
			s = "armor" if d.s > 5 else "scale"
		else:
			e.fz = it.drop if it.drop > 0 else 25.0
			s = "frenzy"
			for h in humans():
				tell(h, "notice", ["Feeding frenzy! Triple damage" if h == e else e.name + " has the feeding frenzy"])
	else:
		var i := int(k[1])
		var w := Weapons.LIST[i]
		label = w.name
		if k[0] == "w":
			var fresh := not e.has[i]
			e.has[i] = 1
			e.am[i] = minf(w.most, e.am[i] + w.gives)
			s = "weapon"
			if fresh and (e.bot or i > e.want and e.want < 4):
				if e.nid:
					tell(e, "take_up", [i])
				else:
					set_weapon(e, i)
		else:
			label += " ammo"
			e.am[i] = minf(w.most, e.am[i] + w.tin)
	esfx(e, s, 0.75)
	if not e.bot:
		tell(e, "pick", [label])
	it.on = false
	if it.drop > 0:
		it.gone = true
	it.t = d.r if d != null else (6.0 if k[0] == "w" else 24.0)


# ---------- the clock ----------

# moves everything on by dt. Cut into small steps so that fast fish do not skip through things
func advance(dt: float) -> void:
	var n := maxi(1, ceili(dt / 0.0085))
	for i in n:
		if client():
			net.guest_step(dt / n)
		else:
			tick(dt / n)
	if client():
		net.guest_sync(dt)
	elif hosting():
		net.host_send(dt)


func tick(dt: float) -> void:
	if vote != null and tick_vote(dt):
		return
	t += dt
	if not over:
		left -= dt
		if left <= 0:
			check_end()
	for e in ents.duplicate():
		if e.gone:
			continue
		if e.dead:
			e.rt -= dt
			if not over and e.rt <= 0 and (e.bot or (e.re if e.nid else keys.fire or keys.j) or e.rt < -4):
				spawn(e)
				if e == me:
					tell_show("respawned")
			continue
		burn(e, dt)
		if e.dead:
			continue
		tick_ability(e, dt)
		if e.cool > 0:
			e.cool -= dt
		if e.sw > 0:
			e.sw -= dt
			if e.sw <= 0.16:
				e.w = e.want
		if e.nid: # this fish moves on its own computer; carry it on smoothly between reports
			if e.dash > 0:
				e.dash -= dt
			e.age += dt
			if e.age < 0.15:
				e.p += e.v * dt
			e.so *= exp(-dt * 11)
			fall_check(e)
			e.wig += dt * (5 + Vector2(e.v.x, e.v.z).length() * 1.1)
			continue
		if over:
			move(e, dt, 0, 0, false)
			continue
		if e.bot:
			Bots.think(self, e, dt)
		else:
			steer(e, dt)
			if not e.dead:
				if keys.fire or keys.tap:
					fire(e)
				keys.tap = 0
				if keys.ab:
					ability(e)
					keys.ab = 0
		e.kick *= exp(-dt * 12)
		e.wig += dt * (5 + Vector2(e.v.x, e.v.z).length() * 1.1)
	move_shots(dt)
	move_items(dt)
	if hunter != null:
		hunter.tick(self, dt)


func steer(e: Swimmer, dt: float) -> void:
	var s := sin(e.yaw)
	var c := cos(e.yaw)
	var f: float = keys.f - keys.b
	var r: float = keys.r - keys.l
	move(e, dt, -s * f + c * r, -c * f - s * r, keys.j or keys.jt)
	keys.jt = 0
