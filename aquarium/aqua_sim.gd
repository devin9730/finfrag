# Everything that goes on in the tank, without any drawing: eggs, hunger, growth, dirt, friends, enemies, children
# and coins. It runs the same way whether you watch or not, so the tank lives on while the game is closed.
# events collects what happened, for the screen to show and for the diary.
class_name AquaSim
extends RefCounted

const FILE := "user://aquarium.json"
const VERSION := 1
const COLS := 12
const ROWS := 8
const LONGEST := 14 * AquaData.DAY # nothing would be left to work out after this

var fish: Array = []
var eggs: Array = [] # {id, sp, var, left, x, parents}. left is the time until it can hatch
var stored := 1 # eggs won but not placed yet
var coins := 10.0
var decor: Array = [] # {id, x, z, flip}
var owned := {} # decorations bought and not placed: how many
var wardrobe: Array = [] # hats, glasses and trails you own, as "hat:crown". Every fish may wear them
var poops: Array = [] # [x, z]
var algae := PackedFloat32Array() # COLS x ROWS patches on the glass, 0 to 1
var bonds := {} # "3:7": {s: how they get on, -100 to 100, c: chemistry, k: "" / "bond" / "family"}
var diary: Array = [] # [time, text]
var lost: Array = [] # {name, sp, var, why, at}
var next_id := 1
var at := 0.0 # the time up to which everything has been worked out
var fresh := true # never opened
var market := Market.new()
var seen := {} # species ever hatched, with their variants

var events: Array = []
var tips := {} # what each fish has earned by being happy since the screen last looked
var rng := RandomNumberGenerator.new()
var _pair_wait := 0.0


func _init() -> void:
	algae.resize(COLS * ROWS)
	rng.randomize()


# ---------- eggs ----------

func roll_species() -> String:
	var r := rng.randf() * 100
	var kind := 0
	for i in 3:
		if r < AquaData.ODDS[i]:
			kind = i
			break
		r -= AquaData.ODDS[i]
	var l := AquaData.SPECIES.filter(func(s): return s.rare == kind)
	return l[rng.randi() % l.size()].id


func roll_variant() -> String:
	var r := rng.randf() * 100
	for k in AquaData.VARIANT_ODDS:
		if r < AquaData.VARIANT_ODDS[k]:
			return k
		r -= AquaData.VARIANT_ODDS[k]
	return ""


func room() -> int:
	return AquaData.ROOM - living().size() - eggs.size()


func living() -> Array:
	return fish.filter(func(f): return not f.dead)


# puts one of your eggs into the tank
func place_egg(x := INF) -> Dictionary:
	if stored <= 0 or room() <= 0:
		return {}
	stored -= 1
	return _lay(roll_species(), roll_variant(), x if is_finite(x) else _free_x(), [])


func _free_x() -> float:
	var best := 0.0
	var far := -1.0
	for i in 12:
		var x := rng.randf_range(-5.5, 5.5)
		var d := 99.0
		for e in eggs:
			d = minf(d, absf(e.x - x))
		if d > far:
			far = d
			best = x
	return best


func _lay(sp: String, variant: String, x: float, parents: Array) -> Dictionary:
	var e := {"id": next_id, "sp": sp, "var": variant, "left": AquaData.HATCH, "x": clampf(x, -6.5, 6.5), "parents": parents}
	next_id += 1
	eggs.append(e)
	return e


# opens an egg that is ready. The fish has no name until you give it one
func hatch(id: int) -> Dictionary:
	var e := {}
	for q in eggs:
		if q.id == id:
			e = q
	if e.is_empty() or e.left > 0:
		return {}
	eggs.erase(e)
	var f := {
		"id": e.id, "sp": e.sp, "var": e.var, "name": _name(), "born": at, "grow": 0.0, "full": 0.7, "happy": 75.0,
		"health": 100.0, "poop": 0.0, "fed": at, "mate": 0, "grief": 0.0, "lost": "", "rest": 0.0, "parents": e.parents,
		"dead": false, "why": "", "x": e.x, "hurt": 0.0, "foes": 0, "tip": 0.0, "hat": "", "glasses": "", "trail": "",
	}
	for o in fish:
		if o.dead:
			continue
		var family: bool = o.id in e.parents or (not e.parents.is_empty() and o.parents.any(func(p): return p in e.parents)) or f.id in o.parents
		var start := 60.0 if o.id in e.parents else (30.0 if family else 0.0)
		bonds[_key(f.id, o.id)] = {"s": start, "c": rng.randf_range(-1, 1), "k": "family" if family else ""}
	fish.append(f)
	seen[f.sp] = seen.get(f.sp, [])
	if not f.var in seen[f.sp]:
		seen[f.sp].append(f.var)
	_note("%s hatched." % _a(AquaData.full_name(f.sp, f.var)))
	return f


func _name() -> String:
	var l := AquaData.NAMES.filter(func(n): return not fish.any(func(f): return f.name == n))
	return l[rng.randi() % l.size()] if not l.is_empty() else "Fish"


func _a(s: String) -> String:
	return s if s.begins_with("The ") else ("An " if s[0] in "AEIOU" else "A ") + s.to_lower()


func by_id(id) -> Dictionary:
	for f in fish:
		if f.id == int(id):
			return f
	return {}


# ---------- food, coins and cleaning ----------

func hungry(f: Dictionary) -> bool:
	return not f.dead and f.full < 0.95


# a fish swallows a pellet. Returns the doubloons it pays
func eat(f: Dictionary) -> float:
	if not hungry(f):
		return 0.0
	var room_left := minf(1.0, (1.0 - f.full) / AquaData.PELLET)
	f.full = minf(1, f.full + AquaData.PELLET)
	f.fed = at
	f.happy = minf(100, f.happy + 1.5)
	f.poop += 0.1
	var pay: float = AquaData.PAY[AquaData.species(f.sp).rare] * AquaData.VARIANT_PAY[f.var] * (0.5 + 0.5 * f.grow) * room_left
	coins += pay
	return pay


# what a happy fish earns every ten minutes: rare ones more, big ones more, special looks more
func earns(f: Dictionary) -> float:
	var kind := AquaData.species(f.sp)
	return AquaData.EARN[kind.rare] * AquaData.VARIANT_PAY[f.var] * kind.size * (0.25 + 0.75 * f.grow)


# food nobody ate rots
func rot() -> void:
	var i := rng.randi() % algae.size()
	algae[i] = minf(1, algae[i] + 0.12)


# 0 is spotless, 1 is a swamp
func dirt() -> float:
	var a := 0.0
	for q in algae:
		a += q
	return clampf(a / algae.size() * 0.8 + poops.size() / 40.0 * 0.5, 0, 1)


func buy(id: String) -> bool:
	var d := AquaData.decor(id)
	if floorf(coins) < d.cost:
		return false
	coins -= d.cost
	owned[id] = int(owned.get(id, 0)) + 1
	return true


func owns(kind: String, id: String) -> bool:
	return id == "" or Wardrobe.key(kind, id) in wardrobe


func buy_wear(kind: String, id: String) -> bool:
	var i := Wardrobe.find(kind, id)
	if i.is_empty() or owns(kind, id) or floorf(coins) < i.cost:
		return false
	coins -= i.cost
	wardrobe.append(Wardrobe.key(kind, id))
	return true


# buys n shares of a company, or sells when n is below zero. Returns what came in, or below zero what was spent
func trade(i: int, n: int) -> float:
	var got := market.deal(i, n, coins)
	coins = maxf(0, coins + got)
	return got


static func outfit(f: Dictionary) -> Dictionary:
	var o := {}
	for k in ["hat", "glasses", "trail"]:
		if f.get(k, "") != "":
			o[k] = f[k]
	return o


func set_down(id: String, x: float, z: float) -> Dictionary:
	if int(owned.get(id, 0)) <= 0 or decor.size() >= AquaData.MOST_DECOR:
		return {}
	owned[id] -= 1
	if owned[id] <= 0:
		owned.erase(id)
	var d := {"id": id, "x": x, "z": z, "flip": false}
	decor.append(d)
	return d


func pick_up(d: Dictionary) -> void:
	if d in decor:
		decor.erase(d)
		owned[d.id] = int(owned.get(d.id, 0)) + 1


func hiding() -> float:
	var h := 0.0
	for d in decor:
		h += AquaData.decor(d.id).hide
	return minf(0.75, h)


# say goodbye to a fish that died in the tank
func bury(f: Dictionary) -> void:
	fish.erase(f)


# ---------- friends and enemies ----------

static func _key(a: int, b: int) -> String:
	return "%d:%d" % [mini(a, b), maxi(a, b)]


func bond(a: Dictionary, b: Dictionary) -> Dictionary:
	var k := _key(a.id, b.id)
	if not bonds.has(k):
		bonds[k] = {"s": 0.0, "c": rng.randf_range(-1, 1), "k": ""}
	return bonds[k]


func enemies(a: Dictionary, b: Dictionary) -> bool:
	return bond(a, b).s <= -40


func grown(f: Dictionary) -> bool:
	return f.grow >= 1


func small(f: Dictionary) -> bool:
	return f.grow < 0.35


func feels(a: Dictionary, b: Dictionary) -> String:
	var q := bond(a, b)
	if a.mate == b.id:
		return "partner"
	if q.k == "family":
		return "family" if q.s > -40 else "family feud"
	if q.s >= 60:
		return "best friends"
	if q.s >= 25:
		return "friends"
	if q.s <= -70:
		return "sworn enemies"
	if q.s <= -40:
		return "enemies"
	if q.s <= -15:
		return "do not get along"
	return "neutral"


func _pairs(dt: float) -> void:
	var h := dt / AquaData.HOUR
	var l := living()
	for f in l:
		f.foes = 0
	for i in l.size():
		for j in range(i + 1, l.size()):
			var a: Dictionary = l[i]
			var b: Dictionary = l[j]
			if a.dead or b.dead:
				continue
			var q := bond(a, b)
			var mood: float = 12.0 * ((a.happy + b.happy) / 100 - 1)
			var goal := clampf(AquaData.regard(a.sp, b.sp) * 60 + q.c * 60 + mood + (45.0 if q.k != "" else 0.0), -100, 100)
			q.s = clampf(move_toward(q.s, goal, 6 * h) + rng.randf_range(-2.5, 2.5) * sqrt(h), -100, 100)
			if q.s <= -40:
				a.foes += 1
				b.foes += 1
			# two grown fish who really like each other become a couple
			if q.s >= 65 and q.k == "" and a.mate == 0 and b.mate == 0 and grown(a) and grown(b) and a.grief <= 0 and b.grief <= 0:
				a.mate = b.id
				b.mate = a.id
				q.k = "bond"
				_happen("bond", a, b, "%s and %s have bonded." % [a.name, b.name])
			if a.mate == b.id and grown(a) and grown(b) and a.rest <= 0 and b.rest <= 0 and a.happy >= 55 and b.happy >= 55 and room() > 0 and _chance(0.12, h):
				var who: Dictionary = a if rng.randf() < 0.5 else b
				var variant := ""
				for p in [a, b]:
					if variant == "" and p.var != "" and rng.randf() < AquaData.INHERIT:
						variant = p.var
				var e := _lay(who.sp, variant if variant != "" else roll_variant(), rng.randf_range(-5, 5), [a.id, b.id])
				a.rest = 36 * AquaData.HOUR
				b.rest = a.rest
				_happen("egg", a, b, "%s and %s laid an egg." % [a.name, b.name], e.id)
			if q.s <= -40 and not small(a) and not small(b) and _chance(0.06 * -q.s / 100, h):
				_fight(a, b, q)
	# the children of an enemy are not safe until they have grown a little
	for c in l:
		if c.dead or not small(c) or c.parents.is_empty():
			continue
		for e in l:
			if e.dead or e.grow < 0.6 or e.id in c.parents or e.grief > 0:
				continue
			var angry := false
			for p in c.parents:
				var parent := by_id(p)
				if not parent.is_empty() and not parent.dead and enemies(parent, e):
					angry = true
			if angry and _chance(0.35 * (1 - hiding()), h):
				c.why = "was eaten by " + e.name
				_happen("eaten", e, c, "%s ate little %s." % [e.name, c.name])
				_die(c, true)
				break


func _chance(per_hour: float, h: float) -> bool:
	return rng.randf() < 1 - pow(1 - per_hour, h)


func _fight(a: Dictionary, b: Dictionary, q: Dictionary) -> void:
	var pa: float = (0.3 + a.grow) * AquaData.species(a.sp).size * (0.5 + a.health / 200) * rng.randf_range(0.6, 1.4)
	var pb: float = (0.3 + b.grow) * AquaData.species(b.sp).size * (0.5 + b.health / 200) * rng.randf_range(0.6, 1.4)
	var win := a if pa >= pb else b
	var lose := b if pa >= pb else a
	lose.health -= rng.randf_range(7, 16)
	win.health = maxf(5, win.health - rng.randf_range(0, 5))
	lose.happy = maxf(0, lose.happy - 6)
	lose.hurt = AquaData.HOUR
	q.s = maxf(-100, q.s - 2)
	_happen("fight", win, lose, "%s and %s fought. %s won." % [a.name, b.name, win.name])
	if lose.health <= 0:
		lose.why = "lost a fight with " + win.name
		_die(lose)


func _die(f: Dictionary, vanish := false) -> void:
	f.dead = true
	f.health = 0.0
	lost.push_front({"name": f.name, "sp": f.sp, "var": f.var, "why": f.why, "at": at})
	if lost.size() > 60:
		lost.resize(60)
	if f.mate != 0:
		var m := by_id(f.mate)
		if not m.is_empty() and not m.dead:
			m.mate = 0
			m.grief = AquaData.DAY
			m.lost = f.name
			m.happy = minf(m.happy, 35)
			_happen("grief", m, f, "%s is mourning %s." % [m.name, f.name])
		f.mate = 0
	for p in f.parents:
		var parent := by_id(p)
		if not parent.is_empty() and not parent.dead:
			parent.happy = maxf(0, parent.happy - 25)
	if not vanish:
		_happen("death", f, {}, "%s %s." % [f.name, f.why])
	for k in bonds.keys():
		if str(f.id) in k.split(":"):
			bonds.erase(k)
	if vanish:
		fish.erase(f)


func _happen(what: String, a: Dictionary, b: Dictionary, text: String, extra := 0) -> void:
	events.append({"what": what, "a": a, "b": b, "text": text, "extra": extra})
	_note(text)


func _note(text: String) -> void:
	diary.push_front([at, text])
	if diary.size() > 80:
		diary.resize(80)


# ---------- time ----------

# works out everything from the last save until now
func catch_up(now: float) -> void:
	coins += market.catch_up(now)
	if at <= 0 or now < at: # the first time, or the computer's clock was turned back
		at = now
		return
	var gone := minf(now - at, LONGEST)
	at = now - gone
	while gone > 0:
		# long absences are worked out in bigger steps
		var dt := minf(gone, (20 if gone > AquaData.DAY else 5) * AquaData.MINUTE)
		step(dt)
		gone -= dt
	at = now


func step(dt: float) -> void:
	at += dt
	for e in eggs:
		if e.left > 0:
			e.left = maxf(0, e.left - dt)
			if e.left <= 0:
				_happen("ready", {}, {}, "An egg is ready to hatch.", e.id)
	var alive := living()
	var d := dirt()
	var h := dt / AquaData.HOUR
	var nice := minf(10, decor.size() * 2.0)
	for f in alive:
		f.full = maxf(0, f.full - dt / AquaData.HUNGRY_AFTER)
		if f.full > 0.2 and f.grow < 1:
			f.grow = minf(1, f.grow + dt / AquaData.GROW)
			if f.grow >= 1:
				_happen("grown", f, {}, "%s is fully grown." % f.name)
		f.rest = maxf(0, f.rest - dt)
		f.hurt = maxf(0, f.hurt - dt)
		if f.grief > 0:
			f.grief -= dt
			if f.grief <= 0:
				f.grief = 0.0
				_happen("better", f, {}, "%s is feeling better." % f.name)
		# how it feels: food first, then a clean tank and company
		var goal: float = 100 * clampf(f.full * 1.7, 0, 1) - 75 * clampf((d - 0.3) / 0.6, 0, 1) + nice
		if f.mate != 0:
			goal += 12
		goal -= 5 * f.foes
		if f.grief > 0:
			goal = minf(goal, 30)
		f.happy = lerpf(f.happy, clampf(goal, 0, 100), 1 - exp(-h / 3))
		if f.happy < 12 or f.full <= 0 or d > 0.9:
			f.health -= 100 * h / 60
			f.why = "starved" if f.full <= 0 else ("could not live in the dirty water" if d > 0.6 else "died of sadness")
		elif f.happy > 40:
			f.health = minf(100, f.health + 4 * h)
		if f.health <= 0:
			_die(f)
			continue
		if f.happy >= AquaData.HAPPY:
			f.tip += dt
			while f.tip >= AquaData.EARN_EVERY:
				f.tip -= AquaData.EARN_EVERY
				var pay := earns(f)
				coins += pay
				tips[f.id] = tips.get(f.id, 0.0) + pay
		f.poop += h / 8 * (0.35 + 0.65 * f.grow) * (1.0 if f.full > 0.05 else 0.0)
		while f.poop >= 1:
			f.poop -= 1
			if poops.size() < 40:
				poops.append([rng.randf_range(-7.2, 7.2), rng.randf_range(-1.8, 1.8)])
				events.append({"what": "poop", "a": f, "b": {}, "text": "", "extra": poops.size() - 1})
	# algae likes a crowd, and bodies most of all
	var grows := (0.05 + 0.02 * alive.size() + 0.15 * (fish.size() - living().size())) * h / 24
	for i in algae.size():
		algae[i] = minf(1, algae[i] + grows * (0.5 + fmod(i * 0.618, 1.0)))
	_pair_wait += dt
	if _pair_wait >= 5:
		_pairs(_pair_wait)
		_pair_wait = 0.0


# ---------- saving ----------

func pack() -> Dictionary:
	return {
		"version": VERSION, "at": at, "fresh": fresh, "coins": coins, "stored": stored, "next_id": next_id, "fish": fish, "eggs": eggs,
		"decor": decor, "owned": owned, "wardrobe": wardrobe, "poops": poops, "algae": Array(algae), "bonds": bonds, "diary": diary, "lost": lost, "seen": seen, "market": market.pack(),
	}


# the file is written beside the old one first, so that a crash can never leave half a tank
func save(path := FILE) -> bool:
	var f := FileAccess.open(path + ".new", FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(pack()))
	f.close()
	var d := DirAccess.open(path.get_base_dir())
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".old"):
			d.remove(path + ".old")
		d.rename(path, path + ".old")
	return d.rename(path + ".new", path) == OK


static func load_from(path := FILE) -> AquaSim:
	for p in [path, path + ".old", path + ".new"]:
		if FileAccess.file_exists(p):
			var v = JSON.parse_string(FileAccess.get_file_as_string(p))
			if v is Dictionary and v.has("fish"):
				var s := AquaSim.new()
				s._unpack(v)
				return s
	return AquaSim.new()


func _unpack(v: Dictionary) -> void:
	# JSON knows only one kind of number, so everything is put back into its own kind here
	at = float(v.get("at", 0))
	fresh = bool(v.get("fresh", false))
	coins = maxf(0, float(v.get("coins", 0)))
	stored = maxi(0, int(v.get("stored", 0)))
	next_id = int(v.get("next_id", 1))
	for q in v.get("fish", []):
		var f := {
			"id": 0, "sp": "gold", "var": "", "name": "Fish", "born": 0.0, "grow": 0.0, "full": 0.5, "happy": 50.0, "health": 100.0, "poop": 0.0,
			"fed": 0.0, "mate": 0, "grief": 0.0, "lost": "", "rest": 0.0, "parents": [], "dead": false, "why": "", "x": 0.0, "hurt": 0.0, "foes": 0, "tip": 0.0, "hat": "", "glasses": "", "trail": "",
		}
		_fill(f, q)
		if q.get("unnamed", false):
			f["unnamed"] = true
		for k in Wardrobe.KINDS:
			if Wardrobe.find(k[0], f[k[0]]).is_empty():
				f[k[0]] = ""
		if not f.var in AquaData.VARIANTS:
			f.var = ""
		fish.append(f)
		next_id = maxi(next_id, f.id + 1)
	for q in v.get("eggs", []):
		var e := {"id": 0, "sp": "gold", "var": "", "left": 0.0, "x": 0.0, "parents": []}
		_fill(e, q)
		eggs.append(e)
		next_id = maxi(next_id, e.id + 1)
	for q in v.get("decor", []):
		var d := {"id": "plant", "x": 0.0, "z": 0.0, "flip": false}
		_fill(d, q)
		decor.append(d)
	for k in v.get("owned", {}):
		owned[k] = int(v.owned[k])
	for k in v.get("wardrobe", []):
		if k is String and not k in wardrobe:
			wardrobe.append(k)
	for q in v.get("poops", []):
		poops.append([float(q[0]), float(q[1])])
	var a: Array = v.get("algae", [])
	for i in mini(a.size(), algae.size()):
		algae[i] = clampf(float(a[i]), 0, 1)
	for k in v.get("bonds", {}):
		var q: Dictionary = v.bonds[k]
		bonds[k] = {"s": float(q.s), "c": float(q.c), "k": str(q.k)}
	for q in v.get("diary", []):
		diary.append([float(q[0]), str(q[1])])
	lost = v.get("lost", [])
	seen = v.get("seen", {})
	if v.get("market") is Dictionary:
		market.unpack(v.market)


static func _fill(o: Dictionary, q: Dictionary) -> void:
	for k in o:
		if not q.has(k):
			continue
		match typeof(o[k]):
			TYPE_INT: o[k] = int(q[k])
			TYPE_FLOAT: o[k] = float(q[k])
			TYPE_BOOL: o[k] = bool(q[k])
			TYPE_STRING: o[k] = str(q[k])
			TYPE_ARRAY: o[k] = Array(q[k]).map(func(i): return int(i))


# an egg for winning a match, also when the aquarium is closed. The time in the tank does not move
static func win_egg(path := FILE) -> void:
	var s := load_from(path)
	s.stored += 1
	s.save(path)


# buying something for the arena, from the menu. The time in the tank does not move here either
static func buy_from_menu(kind: String, id: String, path := FILE) -> AquaSim:
	var s := load_from(path)
	if s.buy_wear(kind, id):
		s.save(path)
	return s
