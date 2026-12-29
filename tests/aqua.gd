# Runs the aquarium's clock forward by days and weeks and checks that it behaves.
extends Node

const P := "user://aqua_test.json"
var bad := 0


func check(what: String, ok: bool, more = "") -> void:
	if not ok:
		bad += 1
	print("  ok  " if ok else "  WRONG  ", what, "  ", more)


func made(l: Array) -> AquaSim:
	var s := AquaSim.new()
	s.at = 1e9
	for q in l:
		s._lay(q[0], q[1] if q.size() > 1 else "", 0, [])
		s.eggs[-1].left = 0.0
		s.hatch(s.eggs[-1].id)
	return s


func care(s: AquaSim, days: float) -> void:
	for i in int(days * 4):
		s.catch_up(s.at + 6 * 3600)
		for f in s.living():
			for k in 20:
				s.eat(f)
		s.poops.clear()
		s.algae.fill(0)


func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	var s := AquaSim.new()
	var c := {}
	var v := {}
	for i in 20000:
		var k := s.roll_species()
		c[k] = c.get(k, 0) + 1
		var w := s.roll_variant()
		v[w] = v.get(w, 0) + 1
	for k in c:
		c[k] = snappedf(c[k] / 200.0, 0.01)
	for k in v:
		v[k] = snappedf(v[k] / 200.0, 0.01)
	check("ten species, percent", c.size() == 10 and absf(c.smiler - 0.5) < 0.2 and absf(c.eel - 2) < 0.4, c)
	check("variants, percent", v[""] > 89 and v[""] < 91, v)

	s = AquaSim.new()
	s.catch_up(1e9)
	var e := s.place_egg()
	s.catch_up(s.at + 290)
	check("egg not ready before five minutes", s.hatch(e.id).is_empty())
	s.catch_up(s.at + 11)
	check("ready after five", e.left == 0 and s.events[-1].what == "ready")
	var f := s.hatch(e.id)
	check("hatched", not f.is_empty() and s.stored == 0 and s.place_egg().is_empty(), f.name)

	s = made([["gold"]])
	s.catch_up(s.at + 45 * 60)
	var part: float = s.fish[0].grow
	s.catch_up(s.at + 16 * 60)
	check("grows in an hour", absf(part - 0.75) < 0.1 and s.fish[0].grow == 1, part)
	var purse := s.coins
	s.tips.clear()
	s.catch_up(s.at + 3600)
	check("a happy goldfish earns every ten minutes", absf(s.coins - purse - 6 * 1.5 * 0.85) < 0.01 and s.tips.has(s.fish[0].id), s.coins - purse)
	s.fish[0].happy = 20.0
	s.fish[0].full = 0.0
	purse = s.coins
	s.catch_up(s.at + 3600)
	check("an unhappy one does not", s.coins == purse)
	s.coins = 100.0
	check("too expensive", not s.buy_wear("hat", "crown") and s.coins == 100)
	check("buys a hat once", s.buy_wear("hat", "party") and s.coins == 40 and not s.buy_wear("hat", "party") and s.owns("hat", "party") and not s.owns("hat", "paper"))
	s.fish[0].hat = "party"
	s.fish[0].trail = "nonsense"
	var again := AquaSim.new()
	again._unpack(JSON.parse_string(JSON.stringify(s.pack())))
	check("clothes are saved", again.fish[0].hat == "party" and again.fish[0].trail == "" and again.wardrobe == ["hat:party"])
	check("outfits from outside are cleaned", Wardrobe.clean({"hat": "crown", "glasses": 7, "trail": "x", "y": "z"}) == {"hat": "crown"} and Wardrobe.clean([1]) == {})
	for k in [["gold", 1], ["eel", 2], ["smiler", 3]]:
		var w := made([[k[0]]])
		w.catch_up(w.at + 3700)
		print("      earns every ten minutes when grown: ", k[0], " ", w.earns(w.fish[0]))

	s = made([["gold"], ["blob"], ["gold"]])
	care(s, 1.5)
	var log := []
	var dead_at := 0.0
	for i in 24 * 10:
		s.catch_up(s.at + 3600)
		if i % 24 == 23:
			log.append([i / 24 + 1, "dirt", snappedf(s.dirt(), 0.01), "happy", int(s.fish[0].happy), "health", int(s.fish[0].health)])
		if dead_at == 0 and s.living().size() < 3:
			dead_at = i / 24.0
	check("neglect kills, but not at once", dead_at > 2 and dead_at < 7, [snappedf(dead_at, 0.1), log.slice(0, 5), s.lost.map(func(q): return q.why)])

	# fed but never cleaned
	s = made([["gold"], ["blob"], ["gold"], ["puffer"], ["blob"]])
	log = []
	for i in 48:
		s.catch_up(s.at + 6 * 3600)
		for q in s.living():
			for k in 20:
				s.eat(q)
		if i % 4 == 3:
			log.append([snappedf(s.dirt(), 0.01), int(s.fish[0].happy) if not s.fish.is_empty() else -1])
	check("a dirty tank alone makes them ill too", s.lost.size() > 0, [log, s.lost.map(func(q): return q.why)])

	# couples, children, enemies, grief
	var n := {"bond": 0, "egg": 0, "fight": 0, "eaten": 0, "grief": 0, "death": 0}
	var days := 0.0
	var first_bond := []
	for run in 5:
		s = made([["gold"], ["gold"], ["blob"], ["hammer"], ["angler"], ["sword"]])
		var got := false
		for d in 14:
			care(s, 1)
			days += 1
			for q in s.events:
				if n.has(q.what):
					n[q.what] += 1
				if q.what == "bond" and not got:
					got = true
					first_bond.append(d + 1)
				if q.what == "ready":
					s.hatch(q.extra)
			s.events.clear()
	check("couples form, breed, and there is trouble", n.bond > 1 and n.egg > 1 and n.fight > 3, [n, "in tank days", days, "first couple on day", first_bond])
	s = made([["gold"], ["gold"]])
	s.fish[0].mate = s.fish[1].id
	s.fish[1].mate = s.fish[0].id
	s.fish[0].why = "tested"
	s._die(s.fish[0])
	check("the partner grieves", s.fish[1].grief > 0 and s.fish[1].mate == 0 and s.fish[1].happy <= 35)
	care(s, 1.75)
	check("and gets over it", s.fish[1].grief == 0 and s.fish[1].happy > 60, s.fish[1].happy)

	# the same whether it runs in one go or was watched
	var many := [0.0, 0.0]
	for i in 3:
		var a := made([["gold"]]) # alone, because company brings luck and bad luck
		var b := made([["gold"]])
		a.catch_up(a.at + 20 * 3600)
		for k in 20 * 60:
			b.step(60)
		many[0] += a.fish[0].happy + a.fish[0].full * 100 + a.dirt() * 100
		many[1] += b.fish[0].happy + b.fish[0].full * 100 + b.dirt() * 100
	check("away and watched agree", absf(many[0] - many[1]) < many[1] * 0.03, many)

	# saving
	s = made([["eel", "holo"], ["smiler", "ghost"]])
	s.coins = 5000
	s.buy("ship")
	s.set_down("ship", 1.5, -1)
	s.buy("plant")
	care(s, 2)
	s.stored = 3
	s.poops = [[1.0, 2.0]]
	check("saves", s.save(P))
	var r := AquaSim.load_from(P)
	check("and comes back the same", JSON.stringify(r.pack()) == JSON.stringify(s.pack()) and r.fish[0].id is int)
	AquaSim.win_egg(P)
	r = AquaSim.load_from(P)
	check("winning adds an egg and nothing else", r.stored == 4 and r.at == s.at)
	FileAccess.open(P, FileAccess.WRITE).store_string("{broken")
	r = AquaSim.load_from(P)
	check("a broken file falls back to the one before", r.stored == 3 and r.fish.size() == 2)
	r.catch_up(r.at - 5000)
	check("a clock turned back does no harm", r.fish.size() == 2)
	var t1 := Time.get_ticks_msec()
	s = made([["gold"], ["gold"], ["blob"], ["gold"], ["gold"], ["blob"], ["gold"], ["gold"], ["blob"], ["gold"], ["gold"], ["blob"], ["gold"], ["gold"]])
	s.catch_up(s.at + 30 * 86400)
	check("a month away, all gone", s.living().is_empty(), "%d ms" % (Time.get_ticks_msec() - t1))
	print("wrong: ", bad, "  ms ", Time.get_ticks_msec() - t0)
