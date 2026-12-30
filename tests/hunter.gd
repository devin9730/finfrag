# The Undertow: plays the end of a long match in The Mall with twelve bots, without drawing, and says how often it
# caught somebody, how close and how fast it was, and what a second costs. Then it is looked at from close by.
extends "res://scripts/main.gd"

const SUMS := false # false goes straight to the pictures
var wait := 0.0
var bad := 0


func check(what: String, ok: bool, more = "") -> void:
	bad += 0 if ok else 1
	print("  ok  " if ok else "  WRONG  ", what, "  ", more)


func _notification(_what: int) -> void:
	pass # the test window has no focus, which would pause the game


func _ready() -> void:
	super()
	if SUMS:
		play_out()
	set_up.map = 10
	set_up.bots = 3
	option("map")
	option("bots")
	play()
	game.t = 89.9
	view.screen(false, 0.5)


func play_out() -> void:
	var m := Match.new()
	add_child(m)
	m.cfg = {"map": 10, "mode": "ffa", "bots": 11, "skill": 1, "limit": 999, "fill": true}
	m.load_world(10, false)
	m.start()
	m.sim = true
	m.me.bot = true
	m.t = 88.0
	var h := m.hunter
	var taken := 0
	var last := {}
	var far := 0.0
	var gaps := []
	var seen := -1.0
	var slow := 0.0
	var fast := 0.0
	var worst := 0
	var t0 := Time.get_ticks_usec()
	var spans := []
	for s in 60 * 60:
		if s == 40 * 60:
			m.t = 205.0
		if s == 50 * 60:
			m.t = 295.0
		var lit := h.awake
		var u := Time.get_ticks_usec()
		var was := h.out
		m.tick(1 / 60.0)
		worst = maxi(worst, Time.get_ticks_usec() - u)
		if h.out and not was:
			seen = m.t
		if h.awake != lit:
			spans.append(snappedf(m.t, 0.1))
		if was and not h.out and h.awake:
			taken += 1
			gaps.append(snappedf(m.t - seen, 0.1))
		if h.out:
			fast = maxf(fast, h.v.length())
		if s % 600 == 599:
			print("  t ", int(m.t), " out ", h.out, " at ", h.p.snapped(Vector3.ONE * 0.1), " speed ", snappedf(h.v.length(), 0.1))
		if m.t < 89.9 and h.out:
			slow = 1
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	check("nothing before a minute and a half", slow == 0)
	check("two minutes, after a minute and a half", spans.size() == 3 and absf(spans[0] - 90) < 0.2 and absf(spans[1] - 210) < 0.2 and absf(spans[2] - 300) < 0.2, spans)
	check("it catches fish", taken >= 2, "%d times, hunting for %s seconds" % [taken, gaps])
	check("never faster than it should be", fast < Hunter.MOST + 0.1, fast)
	print("  one second costs ms ", snappedf(ms / 60, 0.1), " worst step ms ", worst / 1000.0, " krills ", m.ents.reduce(func(a, e): return a + maxi(0, e.frags), 0))
	var e := m.ents[1]
	var was: int = e.frags
	e.dead = false
	e.safe = 0
	m.hurt(e, e, 9999, Vector3.ZERO, "dark")
	check("being taken costs no frag", e.dead and e.frags == was)
	var g := Hunter.new()
	g.hear(h.told())
	check("guests hear the same", g.awake == h.awake and g.out == h.out)
	g.hear(null)
	g.hear(PackedFloat32Array([1, 2]))
	m.free()


func _process(dt: float) -> void:
	super(dt)
	if not game.on:
		return
	wait += dt
	var h := game.hunter
	if h.awake: # set it in front of you, nearer in every picture
		h.out = true
		h._plan = 9
		h._path = []
		h.v = Vector3.ZERO
		var where := int(wait * 2) % 3
		game.me.p = Vector3(-30, 0.002, 61.5 if where else 40)
		game.me.v = Vector3.ZERO
		game.me.yaw = -PI / 2
		game.me.pitch = 0.0
		h.p = game.me.p + Vector3([14.0, 7.0, 3.6][where], 1.1, 0.0)
