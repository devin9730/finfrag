# Everything drawn over a match: health, ammo, messages, crosshair, scores and the vote.
class_name Hud
extends Control

# lines, an optional ring and an optional dot, on a square of 34 units
const CROSSHAIRS := [
	{"n": "Classic", "l": [[0, -13, 0, -6], [0, 13, 0, 6], [-13, 0, -6, 0], [13, 0, 6, 0]], "d": 1.6},
	{"n": "Dot", "d": 2.6},
	{"n": "Tiny dot", "d": 1.4},
	{"n": "Cross", "l": [[0, -9, 0, 9], [-9, 0, 9, 0]]},
	{"n": "Open cross", "l": [[0, -12, 0, -5], [0, 12, 0, 5], [-12, 0, -5, 0], [12, 0, 5, 0]]},
	{"n": "Ring", "r": 9.0},
	{"n": "Ring and dot", "r": 9.0, "d": 1.7},
	{"n": "Wide ring", "r": 14.0, "l": [[0, -14, 0, -10], [0, 14, 0, 10], [-14, 0, -10, 0], [14, 0, 10, 0]], "d": 1.3},
	{"n": "T shape", "l": [[0, 13, 0, 5], [-13, 0, -5, 0], [13, 0, 5, 0]], "d": 1.4},
	{"n": "Arrow", "l": [[-8, 9, 0, 1, 8, 9]]},
	{"n": "Corners", "l": [[-11, -6, -11, -11, -6, -11], [11, -6, 11, -11, 6, -11], [-11, 6, -11, 11, -6, 11], [11, 6, 11, 11, 6, 11]], "d": 1.5},
	{"n": "Diagonal", "l": [[-10, -10, -4, -4], [10, -10, 4, -4], [-10, 10, -4, 4], [10, 10, 4, 4]]},
]
const COLOURS := [["Cream", "#fff6dc"], ["White", "#ffffff"], ["Yellow", "#ffc62e"], ["Green", "#5dff6b"], ["Aqua", "#4ff3ff"], ["Pink", "#ff5fa8"], ["Red", "#ff4136"], ["Black", "#0a0f12"]]

signal again
signal leave_match
signal voted(i: int, for_mode: bool)

var game: Match
var view: View
var set_up: Settings
var net: NetPlay

var _t := {} # message: seconds it still shows
var _l := {} # name: label
var _feed: Array = [] # [text, ours, seconds]
var _hit := 0.0
var _hit_big := false
var _dir := 0.0
var _dir_at := 0.0
var _red := 0.0
var _name := ""
var my_vote = null
var my_mode = null

var _vig := TextureRect.new()
var _frenzy := TextureRect.new()
var _dark := TextureRect.new()
var _maw := TextureRect.new()
var _feed_box := VBoxContainer.new()
var _medal := PanelContainer.new()
var _top := HBoxContainer.new()
var _top_l: Array[Label] = []
var _slots: Array = [] # [panel, number, count]
var _guns := HBoxContainer.new()
var _marks := Control.new()
var board := PanelContainer.new()
var _table := GridContainer.new()
var _title: Label
var _vote_box := VBoxContainer.new()
var _vote_text: Label
var _vote_rows: Array = [] # [button, count label, index, for mode]
var _voting := []
var ended := false


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_shade(_vig, Color(0.89, 0.16, 0.12, 0), Color(0.89, 0.16, 0.12, 0.75), 0.45)
	_shade(_frenzy, Color(1, 0.18, 0.43, 0), Color(1, 0.18, 0.43, 1), 0.62)
	_shade(_dark, Color(0, 0, 0, 0), Color.BLACK, 0.22)
	_shade(_maw, Color("#120002"), Color("#3a0206"), 0.3)
	_marks.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_marks.mouse_filter = MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_marks)
	add_child(_marks)
	_word("hp_n", "Health", 18, Ui.CREAM, false, 0, 1, Rect2(22, -98, 120, 24))
	_word("hp", "", 54, Ui.CREAM, true, 0, 1, Rect2(22, -78, 130, 62))
	_word("ar_n", "Armour", 18, Color("#8fe3c8"), false, 0, 1, Rect2(160, -98, 120, 24))
	_word("ar", "", 54, Color("#8fe3c8"), true, 0, 1, Rect2(160, -78, 130, 62))
	_word("am_n", "", 18, Ui.CREAM, false, 1, 1, Rect2(-262, -98, 240, 24), 2)
	_word("am", "", 54, Ui.CREAM, true, 1, 1, Rect2(-262, -78, 240, 62), 2)
	_word("pick", "", 21, Ui.CREAM, false, 0, 1, Rect2(22, -146, 400, 28))
	_word("gun", "", 21, Ui.CREAM, false, 1, 1, Rect2(-322, -132, 300, 28), 2)
	_word("ab", "", 18, Ui.CREAM, false, 0.5, 1, Rect2(-150, -118, 300, 24), 1)
	_word("target", "", 18, Ui.CREAM, false, 0.5, 0.5, Rect2(-250, 44, 500, 26), 1)
	_word("speed", "", 17, Color(Ui.CREAM, 0.75), false, 0.5, 0.5, Rect2(-100, 72, 200, 24), 1)
	_word("not", "", 23, Ui.TIN, false, 0.5, 0, Rect2(-500, 62, 1000, 32), 1)
	_word("krill", "", 48, Ui.TIN, true, 0.5, 0.27, Rect2(-600, -28, 1200, 60), 1)
	_word("ctr_b", "", 27, Ui.CREAM, true, 0.5, 0.27, Rect2(-600, 0, 1200, 36), 1)
	_word("ctr", "", 21, Ui.CREAM, false, 0.5, 0.27, Rect2(-600, 36, 1200, 30), 1)

	_medal.set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
	_medal.anchor_top = 0.16
	_medal.anchor_bottom = 0.16
	_medal.grow_horizontal = GROW_DIRECTION_BOTH
	_medal.mouse_filter = MOUSE_FILTER_IGNORE
	_l.med = Ui.label("", 27, Ui.INK, true)
	_medal.add_child(_l.med)
	_medal.hide()
	add_child(_medal)

	_top.set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
	_top.offset_top = 12
	_top.grow_horizontal = GROW_DIRECTION_BOTH
	_top.add_theme_constant_override("separation", 4)
	_top.mouse_filter = MOUSE_FILTER_IGNORE
	for i in 3:
		var p := PanelContainer.new()
		p.mouse_filter = MOUSE_FILTER_IGNORE
		p.custom_minimum_size.x = 64
		var l := Ui.label("", 24, Ui.CREAM)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		p.add_child(l)
		_top.add_child(p)
		_top_l.append(l)
	add_child(_top)

	_feed_box.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)
	_feed_box.offset_left = -520
	_feed_box.offset_right = -18
	_feed_box.offset_top = 14
	_feed_box.add_theme_constant_override("separation", 1)
	_feed_box.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_feed_box)

	_guns.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
	_guns.offset_top = -70
	_guns.offset_bottom = -18
	_guns.grow_horizontal = GROW_DIRECTION_BOTH
	_guns.add_theme_constant_override("separation", 5)
	_guns.mouse_filter = MOUSE_FILTER_IGNORE
	for i in 8:
		var p := PanelContainer.new()
		p.custom_minimum_size = Vector2(46, 52)
		p.mouse_filter = MOUSE_FILTER_IGNORE
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", -4)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.mouse_filter = MOUSE_FILTER_IGNORE
		var a := Ui.label(str(i + 1), 17)
		var b := Ui.label("", 14)
		a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(a)
		v.add_child(b)
		p.add_child(v)
		_guns.add_child(p)
		_slots.append([p, a, b])
	add_child(_guns)
	_make_board()


func _shade(r: TextureRect, inside: Color, outside: Color, from: float) -> void:
	var g := GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.offsets = PackedFloat32Array([from, 1.0])
	g.gradient.colors = PackedColorArray([inside, outside])
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.13, 0.5)
	g.width = 256
	g.height = 256
	r.texture = g
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	r.mouse_filter = MOUSE_FILTER_IGNORE
	r.modulate.a = 0
	add_child(r)


func _word(id: String, text: String, size_: int, c: Color, heavy: bool, ax: float, ay: float, r: Rect2, side := 0) -> void:
	var l := Ui.shadowed(Ui.label(text, size_, c, heavy))
	l.anchor_left = ax
	l.anchor_right = ax
	l.anchor_top = ay
	l.anchor_bottom = ay
	l.offset_left = r.position.x
	l.offset_top = r.position.y
	l.offset_right = r.end.x
	l.offset_bottom = r.end.y
	l.horizontal_alignment = [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][side]
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(l)
	_l[id] = l


# ---------- messages ----------

func say(id: String, text: String, secs: float) -> void:
	_l[id].text = text
	_t[id] = secs


func notice(s: String) -> void:
	say("not", s, 2.4)


func pickup(s: String) -> void:
	say("pick", s, 1.6)


func weapon_name(s: String) -> void:
	say("gun", s, 1.3)


func centre(a: String, b: String, secs := 2.2) -> void:
	say("krill", "", 0)
	say("ctr_b", a, secs)
	say("ctr", b, secs)


func krill(a: String, b: String) -> void:
	say("ctr_b", "", 0)
	say("krill", a, 2.8)
	say("ctr", b, 2.8)
	_pop(_l.krill)


func medal(s: String, secs := 2.0, krillionaire := false) -> void:
	_l.med.add_theme_color_override("font_color", Color.WHITE if krillionaire else Ui.INK)
	_l.med.add_theme_font_size_override("font_size", 38 if krillionaire else 27)
	_medal.add_theme_stylebox_override("panel", Ui.edged(Ui.RED if krillionaire else Ui.TIN, 10, Vector2(20, 7), Ui.CREAM, 4))
	say("med", s, secs)
	_medal.show()
	_medal.reset_size()
	_pop(_medal)


func _pop(c: Control) -> void:
	c.pivot_offset = c.size / 2
	c.scale = Vector2.ONE * 0.4
	create_tween().tween_property(c, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func hit_mark(big: bool) -> void:
	_hit = 0.35 if big else 0.16
	_hit_big = big


func hurt_from(a: Swimmer, own: bool) -> void:
	if not own and a != null:
		_dir = 0.9
		var d := a.p - game.me.p
		_dir_at = atan2(-d.x, -d.z)
	_red = 0.8


func feed(a: Swimmer, e: Swimmer, v: String) -> void:
	_feed.append([(a.name + " " + v + " " + e.name) if a != null else e.name + " " + v, a == game.me or e == game.me, 5.0])
	if _feed.size() > 5:
		_feed.pop_front()
	_draw_feed()


func _draw_feed() -> void:
	for c in _feed_box.get_children():
		c.queue_free()
	for f in _feed:
		var l := Ui.shadowed(Ui.label(f[0], 19, Ui.TIN if f[1] else Ui.CREAM))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_feed_box.add_child(l)


func died(k: Swimmer, kind) -> void:
	var s := "That was you"
	if k != null:
		s = k.name + " got you"
	elif kind is String and kind == "fall":
		s = "Off the edge"
	elif kind is String and kind == "lava":
		s = "The lava got you"
	elif kind is String and kind == "eaten":
		s = "You looked too long"
	centre(s, "Click to jump back in", 5)


func reset() -> void:
	for id in ["krill", "ctr_b", "ctr", "not", "med", "pick", "gun", "target"]:
		_l[id].text = ""
		_t[id] = 0
	_medal.hide()
	_feed = []
	_draw_feed()
	_hit = 0
	_dir = 0
	_red = 0
	ended = false
	_voting = []
	board.hide()
	my_vote = null
	my_mode = null
	var me := game.me
	if game.race():
		say("not", "Round %d. First through all 8 weapons%s" % [game.round_no, ". You have won %d" % me.rounds if me.rounds else ""], 3)
	elif game.cfg.mode == "team":
		say("not", "You swim for %s. First to %d" % [Match.TEAMS[me.team], game.cfg.limit], 3)
	else:
		say("not", "First to %d frags" % game.cfg.limit, 3)


# ---------- every frame ----------

func update(dt: float) -> void:
	var e := game.me
	for id in _t:
		if _t[id] > 0:
			_t[id] -= dt
			if _t[id] <= 0:
				_l[id].text = ""
				if id == "med":
					_medal.hide()
	var gone := false
	for f in _feed:
		f[2] -= dt
		gone = gone or f[2] <= 0
	if gone:
		_feed = _feed.filter(func(f): return f[2] > 0)
		_draw_feed()
	_hit -= dt
	_dir -= dt
	_red = maxf(0, _red - dt * 1.8)
	_vig.modulate.a = maxf(0.35 if e.hp < 30 and not e.dead else 0.0, _red)
	_frenzy.modulate.a = 0.55 if e.fz > 0 and not e.dead else 0.0
	var dark := game.world.dark
	_dark.modulate.a = clampf(view.stare / 5, 0, 1) * 0.85 if dark else 0.0
	_maw.modulate.a = clampf(view.maw, 0, 1) if dark else 0.0
	_marks.queue_redraw()
	_l.speed.text = "" if e.dead else "%d km/h" % roundi(Vector2(e.v.x, e.v.z).length() * 3.6)
	var who := ""
	if not e.dead:
		var o := e.eye()
		var f := e.aim()
		var far := game.world.hit_t if game.world.trace(o, f, 70) else 70.0
		if game.hit_ents(o, f, far, e) and game.he.cloak <= 0:
			who = game.he.name + ", " + game.he.f.name
			if game.cfg.mode == "team":
				who += " (" + Match.TEAMS[game.he.team] + ")"
	_l.target.text = who
	_numbers(e)
	if board.visible and not ended:
		show_board()
	if ended:
		_draw_vote()


func _numbers(e: Swimmer) -> void:
	_l.hp.text = str(maxi(0, ceili(e.hp)))
	_l.hp.add_theme_color_override("font_color", Color("#ff6a5c") if e.hp < 30 else (Color("#7fc4ff") if e.hp > e.f.hp else Ui.CREAM))
	_l.ar.text = str(ceili(e.ar))
	var am := e.am[e.want]
	_l.am.text = "" if is_inf(am) else str(int(am))
	_l.am_n.text = Weapons.LIST[e.want].name
	_l.ab.text = e.f.ab + (": press E" if e.ab <= 0 else "")
	var race := game.race()
	for i in 8:
		var slot: int = Match.RACE[i] if race else i
		var c := Weapons.LIST[slot].colour
		var held: bool = i <= mini(e.frags, 7) if race else e.has[i] > 0
		var on: bool = i == mini(e.frags, 7) if race else i == e.want
		var s := ""
		if race:
			s = "done" if i < e.frags else ("now" if i == e.frags else "–")
		else:
			s = "∞" if is_inf(e.am[i]) else str(int(e.am[i]))
		var key := "%s%s%s" % [slot, held, on]
		var q: Array = _slots[i]
		if q[0].get_meta("key", "") != key:
			q[0].set_meta("key", key)
			var b := Ui.box(c if on else Ui.GLASS, 6, Vector2(2, 2))
			b.border_width_top = 6
			b.border_color = c
			q[0].add_theme_stylebox_override("panel", b)
			q[0].modulate.a = 1.0 if held else 0.32
			for l in [q[1], q[2]]:
				l.add_theme_color_override("font_color", Ui.INK if on else Ui.CREAM)
		q[2].text = s
	var secs := maxi(0, ceili(game.left))
	var tm := "%d:%02d" % [secs / 60, secs % 60]
	if game.cfg.mode == "team":
		_tops(str(game.team_score(0)), Ui.RED, Ui.CREAM, tm, str(game.team_score(1)), Color("#2f78d6"))
		return
	var other: Swimmer = null
	for x in game.ranked():
		if x != e:
			other = x
			break
	if race:
		_tops("%d of 8" % mini(8, e.frags + 1), Ui.TIN, Ui.INK, tm, "%d of 8" % mini(8, other.frags + 1) if other else "–", Ui.RED)
	else:
		_tops(str(e.frags), Ui.TIN, Ui.INK, tm, str(other.frags) if other else "0", Ui.RED)


func _tops(a: String, ca: Color, ta: Color, tm: String, b: String, cb: Color) -> void:
	for q in [[0, a, ca, ta], [1, tm, Color(0, 0.11, 0.14, 0.72), Ui.CREAM], [2, b, cb, Color.WHITE]]:
		var l := _top_l[q[0]]
		if l.text == q[1] and l.get_meta("c", Color()) == q[2]:
			continue
		l.text = q[1]
		l.set_meta("c", q[2])
		l.add_theme_color_override("font_color", q[3])
		l.get_parent().add_theme_stylebox_override("panel", Ui.box(q[2], 5, Vector2(14, 3)))


# crosshair, hit mark, the direction a hit came from and how far the ability has recovered
func _draw_marks() -> void:
	if game == null or game.me == null:
		return
	var e := game.me
	var mid := _marks.size / 2
	if not e.dead:
		draw_crosshair(_marks, mid, set_up, set_up.xo)
	if _hit > 0:
		var s := 1.5 if _hit_big else 1.0
		for q in [[-17, -17, -9, -9], [17, -17, 9, -9], [-17, 17, -9, 9], [17, 17, 9, 9]]:
			_marks.draw_line(mid + Vector2(q[0], q[1]) * s, mid + Vector2(q[2], q[3]) * s, Color("#ff5a3c"), 4 * s, true)
	if _dir > 0:
		var a := e.yaw - _dir_at - PI / 2
		_marks.draw_arc(mid, 148, a - 0.3, a + 0.3, 20, Color(1, 0.29, 0.23, clampf(_dir * 2, 0, 1)), 9, true)
	var w := Vector2(190, 8)
	var at := Vector2(mid.x - w.x / 2, _marks.size.y - 92)
	_marks.draw_rect(Rect2(at, w), Color(0, 0.1, 0.13, 0.6))
	_marks.draw_rect(Rect2(at, Vector2(w.x * clampf(1 - e.ab / e.f.cd, 0, 1), w.y)), Ui.TIN)


static func draw_crosshair(on: CanvasItem, mid: Vector2, s: Settings, alpha := 1.0, which := -1, size_ := 0.0) -> void:
	var t: Dictionary = CROSSHAIRS[s.xh if which < 0 else which]
	var c := Color(COLOURS[s.xc][1])
	var edge := Color("#e8f6f4") if s.xc == 7 else Ui.DEEP
	var k := s.xs if size_ == 0.0 else size_
	for layer in ([0, 1] if s.xl else [1]):
		var col := Color(edge if layer == 0 else c, alpha)
		if t.has("r"):
			on.draw_arc(mid, t.r * k, 0, TAU, 48, col, (4.6 if layer == 0 else 2.0) * k, true)
		for l in t.get("l", []):
			var pts := PackedVector2Array()
			for i in l.size() / 2:
				pts.append(mid + Vector2(l[i * 2], l[i * 2 + 1]) * k)
			var w := (4.8 if layer == 0 else 2.3) * k
			on.draw_polyline(pts, col, w, true)
			if alpha > 0.99: # round ends. They would show as darker spots on a see-through line
				for p in pts:
					on.draw_circle(p, w / 2, col, true, -1, true)
		if t.has("d"):
			on.draw_circle(mid, (t.d + (1.3 if layer == 0 else 0.0)) * k, col, true, -1, true)


# ---------- scores and the vote ----------

func _make_board() -> void:
	board.set_anchors_and_offsets_preset(PRESET_CENTER)
	board.grow_horizontal = GROW_DIRECTION_BOTH
	board.grow_vertical = GROW_DIRECTION_BOTH
	board.custom_minimum_size.x = 790
	board.add_theme_stylebox_override("panel", Ui.edged(Ui.DEEP, 12, Vector2(0, 0), Ui.CREAM, 4))
	var v := Ui.column(0)
	var head := PanelContainer.new()
	var hb := Ui.box(Ui.RED, 0, Vector2(18, 10))
	hb.corner_radius_top_left = 8
	hb.corner_radius_top_right = 8
	head.add_theme_stylebox_override("panel", hb)
	_title = Ui.label("", 28, Color.WHITE, true)
	head.add_child(_title)
	v.add_child(head)
	_table.columns = 4
	_table.add_theme_constant_override("h_separation", 0)
	_table.add_theme_constant_override("v_separation", 0)
	v.add_child(_table)
	var m := MarginContainer.new()
	for k in ["left", "right"]:
		m.add_theme_constant_override("margin_" + k, 18)
	m.add_theme_constant_override("margin_top", 10)
	m.add_theme_constant_override("margin_bottom", 14)
	_vote_box.add_theme_constant_override("separation", 8)
	m.add_child(_vote_box)
	v.add_child(m)
	board.add_child(v)
	board.hide()
	add_child(board)


func _cells(a: Array, mine: bool, head := false) -> void:
	for i in a.size():
		var p := PanelContainer.new()
		p.size_flags_horizontal = SIZE_EXPAND_FILL
		p.add_theme_stylebox_override("panel", Ui.box(Ui.TIN if mine else Color(0, 0, 0, 0), 0, Vector2(18, 3)))
		var l := Ui.label(str(a[i]), 17 if head else 20, Ui.PALE if head else (Ui.INK if mine else Ui.CREAM))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if i == 0 else HORIZONTAL_ALIGNMENT_RIGHT
		p.add_child(l)
		_table.add_child(p)


func show_board(end := false) -> void:
	var r := game.ranked()
	var me := game.me
	var win: Swimmer = r[0]
	var title := "Scores"
	for c in _table.get_children():
		_table.remove_child(c)
		c.queue_free()
	if game.race():
		title = "Round %d" % game.round_no
		if end:
			if win.rounds >= Match.ROUNDS:
				title = "You win the Aquatic Arms Race" if win == me else win.name + " wins the Aquatic Arms Race"
			else:
				title = ("You win round %d" if win == me else win.name.replace("%", "%%") + " wins round %d") % game.round_no
		_cells(["Fish", "Rounds won", "Weapon", "Deaths"], false, true)
		for e in r:
			_cells([_who(e), "%d of %d" % [e.rounds, Match.ROUNDS], "All 8" if e.frags >= 8 else "%d of 8" % (e.frags + 1), e.deaths], e == me)
	else:
		if end and game.cfg.mode == "team":
			var a := game.team_score(0)
			var b := game.team_score(1)
			var w := 0 if a > b else 1
			title = "A draw" if a == b else Match.TEAMS[w] + " wins" + (". That is you" if w == me.team else "")
		elif end:
			title = "Catch of the day: you" if win == me else win.name + " wins"
		_cells(["Fish", "Frags", "Deaths", "Accuracy"], false, true)
		for e in r:
			_cells([_who(e), e.frags, e.deaths, "%d%%" % (mini(100, roundi(e.hits * 100.0 / e.shots)) if e.shots else 0)], e == me)
	_title.text = title
	board.show()
	if end:
		ended = true
	_vote_box.get_parent().visible = ended


func _who(e: Swimmer) -> String:
	var s := e.name
	if game.race() and e == game.me:
		s = e.name + " (you)" if net.role != "" else "You"
	s += ", " + str(e.f.name).to_lower()
	if game.cfg.mode == "team":
		s += " (" + Match.TEAMS[e.team] + ")"
	return s


func _make_vote() -> void:
	for c in _vote_box.get_children():
		_vote_box.remove_child(c)
		c.queue_free()
	_vote_rows = []
	_vote_text = Ui.words("", 20)
	_vote_box.add_child(_vote_text)
	var v = game.vote
	var maps := Arenas.list()
	for part in [[v.o, false], [v.mo, true]]:
		if part[0] == null:
			continue
		var g := GridContainer.new()
		g.columns = 3
		g.add_theme_constant_override("h_separation", 7)
		g.add_theme_constant_override("v_separation", 7)
		for i in part[0].size():
			var n: int = i + (v.o.size() if part[1] else 0)
			var what: String = Match.MODES[part[0][i]][1] if part[1] else maps[part[0][i]].name
			var b := Ui.alt("%d   %s" % [(n + 1) % 10, what], func(): vote_by_number(n))
			b.focus_mode = FOCUS_NONE
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.size_flags_horizontal = SIZE_EXPAND_FILL
			b.custom_minimum_size.x = 244
			var l := Ui.label("", 14)
			l.set_anchors_and_offsets_preset(PRESET_CENTER_RIGHT)
			l.offset_right = -10
			l.grow_horizontal = GROW_DIRECTION_BEGIN
			b.add_child(l)
			g.add_child(b)
			_vote_rows.append([b, l, i, part[1]])
		_vote_box.add_child(g)
	var row := Ui.row(10)
	if net.role != "client":
		var b := Ui.go("Start now (Enter)", func(): again.emit(), 22)
		b.custom_minimum_size.y = 50
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.focus_mode = FOCUS_NONE
		row.add_child(b)
	var b2 := Ui.alt("Leave", func(): leave_match.emit())
	b2.focus_mode = FOCUS_NONE
	row.add_child(b2)
	_vote_box.add_child(row)
	board.reset_size()


func _draw_vote() -> void:
	var v = game.vote
	if v == null:
		return
	if _voting != [v.o, v.mo]:
		_voting = [v.o, v.mo]
		_make_vote()
	for q in _vote_rows:
		var n: int = v["mc" if q[3] else "c"][q[2]]
		q[1].text = "" if n == 0 else ("1 vote" if n == 1 else "%d votes" % n)
		var mine: bool = v["mo" if q[3] else "o"][q[2]] == (my_mode if q[3] else my_vote)
		if str(q[0].get_meta("mine", "")) != str(mine):
			q[0].set_meta("mine", mine)
			for k in ["normal", "hover", "pressed"]:
				q[0].add_theme_stylebox_override(k, Ui.edged(Ui.SEA, 6, Vector2(12, 7), Ui.TIN, 3) if mine else Ui.box(Ui.SEA if k == "normal" else Color("#15606e"), 6, Vector2(12, 7)))
	_vote_text.text = "Vote for what comes next. Press a number for the arena%s%s. %d s left" % [" and one for the mode" if v.mo != null else "", ", or Esc for the mouse" if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else "", maxi(0, ceili(v.t))]


# number keys work while the mouse is captured, so the next match starts without a click
func vote_by_number(n: int) -> void:
	var v = game.vote
	if v == null or not ended:
		return
	var for_mode: bool = n >= v.o.size()
	var i: int = n - v.o.size() if for_mode else n
	var l = v.mo if for_mode else v.o
	if l == null or i < 0 or i >= l.size():
		return
	if for_mode:
		my_mode = l[i]
	else:
		my_vote = l[i]
	voted.emit(l[i], for_mode)
