# The menus: big red letters over a dark arena, one page at a time. The pause menu is made of the same pages.
class_name Menu
extends Control

const MODE_NAMES := ["Every fish for itself", "Teams: Coral and Tide", "Harpoons only, one hit", "Aquatic Arms Race"]
const SKILL_NOTES := ["easy", "medium", "hard", "brutal"]
const SIZES := [["Full", 1.0], ["75%, faster", 0.75], ["50%, fastest", 0.5], ["25%, chunky", 0.25]]
const KEYS := [
	["W A S D", "Swim"], ["Mouse", "Aim. Left button fires, right button zooms"], ["Space", "Jump. Hold it to keep hopping"],
	["E or Shift", "Your fish's ability"], ["1 to 8, wheel", "Pick a weapon. Q goes back to the last one"], ["Tab", "Scores"], ["Esc", "Pause, and back in the menus"], ["F11", "Full screen on and off"],
]
const LINES := [["Yellow", "#ffc62e"], ["Red", "#ff3b2f"], ["Orange", "#ff8a1f"], ["Green", "#5dff6b"], ["Aqua", "#4ff3ff"], ["Pink", "#ff5fd0"], ["White", "#ffffff"]]

const BLOOD := Color("#d02a1c") # letters
const HOT := Color("#ffd24a") # the letters you point at
const BONE := Color("#f1e3cf")
const ASH := Color("#c99a86")
const IRON := Color(0.07, 0.035, 0.035, 0.86)
const EDGE := Color("#6d1d14")

var boss # main.gd, which does what the buttons ask for
var set_up: Settings
var game: Match
var net: NetPlay
var pausing := false
var pend := {} # arena and mode picked during a match, for the restart
var page := ""

var _smoke := ColorRect.new()
var _pages := {} # name: its container
var _title: Label
var _under: Label
var _bottom := HBoxContainer.new()
var _back: Button
var _go: Button
var _items := {} # the big words of the front page
var _pick := {} # setting: [button, names, values]
var _arena_b: Array[Button] = []
var _limit_row: Control
var _note: Label
var _race_note: Label
var _roster_b: Array[Button] = []
var _plate: VBoxContainer
var _swap_text: Label
var _swap_b: Button
var _shop_tabs := {} # hats, glasses, trails
var _shop_list: VBoxContainer
var _shop_kind := "hat"
var _shop_note: Label
var _coins: Label
var _try := {} # things that the fish beside the menu tries on before you pay
var _tabs := {} # name: [button, its page]
var _xh_view := Control.new()
var _xh_name: Label
var _xh_op: Label
var _xh_b: Array[Button] = []
var _line_op: Label
var _aquarium: Button

# playing with friends
var _msg: Label
var _names: Label
var _closed: VBoxContainer
var _hosting: VBoxContainer
var _lan_box: VBoxContainer
var _room_box: VBoxContainer
var _addresses: VBoxContainer
var _shown_addresses := ["?"]
var _code: Label
var _invite: LineEdit
var _addr: LineEdit
var _room: LineEdit
var _stop: Button
var _host_room: Button
var _service: LineEdit
var _setup_msg: Label
var _setup_go: Button
var _setup_key: LineEdit
var _look := 0.0
var _hush := false


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_smoke.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_smoke.mouse_filter = MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/menu_smoke.gdshader")
	_smoke.material = m
	add_child(_smoke)

	_title = _big("FINFRAG", 104, BLOOD)
	_title.add_theme_constant_override("outline_size", 16)
	_title.add_theme_color_override("font_outline_color", Color("#1a0302"))
	_across(_title, 0, 18, 130)
	_under = Ui.label("", 20, ASH)
	_across(_under, 0, 142, 26)

	_make_front()
	_make_fight()
	_make_friends()
	_make_fish()
	_make_dress()
	_make_setup_page()

	_bottom.anchor_top = 1
	_bottom.anchor_right = 1
	_bottom.anchor_bottom = 1
	_bottom.offset_left = 46
	_bottom.offset_right = -46
	_bottom.offset_top = -74
	_bottom.offset_bottom = -16
	_back = _item("BACK", func(): back(), 40)
	_bottom.add_child(_back)
	var gap := Control.new()
	gap.size_flags_horizontal = SIZE_EXPAND_FILL
	gap.mouse_filter = MOUSE_FILTER_IGNORE
	_bottom.add_child(gap)
	_go = _item("FIGHT", _go_on, 48)
	_bottom.add_child(_go)
	add_child(_bottom)
	show_pause(false)


# ---------- letters and frames ----------

static func _big(text: String, size_: int, c: Color) -> Label:
	var l := Ui.label(text, size_, c, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("shadow_offset_x", 4)
	l.add_theme_constant_override("shadow_offset_y", 5)
	return l


func _across(c: Control, from_top: float, y: float, h: float) -> void:
	c.anchor_right = 1
	c.anchor_top = from_top
	c.anchor_bottom = from_top
	c.offset_top = y
	c.offset_bottom = y + h
	if c is Label:
		c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(c)


# a word to choose, as it looks. The end screen is made of the same ones
static func word(text: String, size_ := 46) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", Ui.big())
	b.add_theme_font_size_override("font_size", size_)
	var none := StyleBoxEmpty.new()
	none.content_margin_left = 18
	none.content_margin_right = 18
	for k in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		b.add_theme_stylebox_override(k, none)
	b.add_theme_constant_override("outline_size", maxi(6, size_ / 5))
	b.add_theme_color_override("font_outline_color", Color("#160302"))
	b.add_theme_color_override("font_disabled_color", Color(0.45, 0.3, 0.27))
	_ink(b, BLOOD)
	var glow := TextureRect.new()
	glow.texture = _glow()
	glow.show_behind_parent = true
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	glow.offset_left = -34
	glow.offset_right = 34
	glow.offset_top = -14
	glow.offset_bottom = 14
	glow.mouse_filter = MOUSE_FILTER_IGNORE
	glow.modulate.a = 0
	b.add_child(glow)
	b.set_meta("glow", glow)
	return b


# the word you point at glows and breathes
static func breathe(b: Button, on: bool, dt: float) -> void:
	var g: TextureRect = b.get_meta("glow")
	g.modulate.a = lerpf(g.modulate.a, 0.75 + 0.25 * sin(Time.get_ticks_msec() / 200.0) if on else 0.0, 1 - exp(-dt * 14))


func _item(text: String, what: Callable, size_ := 46) -> Button:
	var b := word(text, size_)
	b.mouse_entered.connect(func():
		if not b.disabled:
			b.grab_focus())
	b.focus_entered.connect(func():
		if not _hush:
			boss.audio.sfx("tick", null, 0.45, 0.8))
	b.pressed.connect(func():
		boss.audio.sfx("weapon", null, 0.7)
		what.call())
	return b


static func _ink(b: Button, c: Color) -> void:
	for k in ["font_color", "font_pressed_color"]:
		b.add_theme_color_override(k, c)
	for k in ["font_hover_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, HOT)


static var _glow_t: GradientTexture2D

static func _glow() -> Texture2D:
	if _glow_t == null:
		_glow_t = GradientTexture2D.new()
		_glow_t.gradient = Gradient.new()
		_glow_t.gradient.offsets = PackedFloat32Array([0.0, 1.0])
		_glow_t.gradient.colors = PackedColorArray([Color(1, 0.22, 0.05, 0.75), Color(0.8, 0.05, 0.0, 0)])
		_glow_t.fill = GradientTexture2D.FILL_RADIAL
		_glow_t.fill_from = Vector2(0.5, 0.5)
		_glow_t.fill_to = Vector2(1, 0.5)
	return _glow_t


static func _iron(pad := Vector2(22, 16)) -> StyleBoxFlat:
	var b := Ui.edged(IRON, 2, pad, EDGE, 2)
	b.border_width_top = 5
	b.shadow_color = Color(0, 0, 0, 0.5)
	b.shadow_size = 8
	return b


func _small(text: String, what: Callable) -> Button:
	var b := Ui.alt(text, func():
		boss.audio.sfx("tick", null, 0.6)
		what.call())
	_plain_paint(b)
	return b


func _plain_paint(b: Button) -> void:
	Ui.paint(b, Color("#3a120e"), Color("#7d2117"), BONE, 2, Vector2(12, 7))
	b.add_theme_stylebox_override("focus", Ui.edged(Color(0, 0, 0, 0), 2, Vector2(12, 7), HOT, 2))


func _field(hint: String, most := 0) -> LineEdit:
	var e := Ui.field(hint, most)
	e.add_theme_stylebox_override("normal", Ui.edged(Color(0, 0, 0, 0.55), 2, Vector2(10, 6), EDGE, 1))
	e.add_theme_stylebox_override("read_only", Ui.edged(Color(0, 0, 0, 0.35), 2, Vector2(10, 6), EDGE, 1))
	e.add_theme_stylebox_override("focus", Ui.edged(Color(0, 0, 0, 0), 2, Vector2(10, 6), HOT, 2))
	e.add_theme_color_override("font_color", BONE)
	e.add_theme_color_override("font_placeholder_color", Color(ASH, 0.7))
	return e


# a page of the menu between the title and the words at the bottom. wide is a share of the screen
func _page(id: String, left: float, right: float, framed := true) -> VBoxContainer:
	var p := PanelContainer.new()
	p.anchor_left = left
	p.anchor_right = right
	p.anchor_bottom = 1
	p.offset_top = 112
	p.offset_bottom = -88
	p.add_theme_stylebox_override("panel", _iron() if framed else StyleBoxEmpty.new())
	p.hide()
	add_child(p)
	if not _pages.has(id):
		_pages[id] = []
	_pages[id].append(p)
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	p.add_child(s)
	var m := MarginContainer.new()
	m.size_flags_horizontal = SIZE_EXPAND_FILL
	m.size_flags_vertical = SIZE_EXPAND_FILL
	m.add_theme_constant_override("margin_right", 10)
	s.add_child(m)
	var v := Ui.column(9)
	m.add_child(v)
	return v


# "Name: value" with the name on the left of the middle and the value on the right
func _row(to: Container, title: String, c: Control) -> HBoxContainer:
	var r := Ui.row(18)
	var l := Ui.label(title, 20, ASH)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	l.size_flags_stretch_ratio = 0.8
	r.add_child(l)
	c.size_flags_horizontal = SIZE_EXPAND_FILL
	r.add_child(c)
	to.add_child(r)
	return r


# a value that goes on to the next with every click. Right click and the wheel go the other way
func _choice(key: String, names: Array, values: Array, now, done: Callable) -> Button:
	var b := Button.new()
	b.add_theme_font_override("font", Ui.plain())
	b.add_theme_font_size_override("font_size", 21)
	Ui.paint(b, Color(0, 0, 0, 0), Color(1, 0.25, 0.1, 0.16), BONE, 2, Vector2(10, 4))
	b.add_theme_stylebox_override("focus", Ui.edged(Color(1, 0.25, 0.1, 0.1), 2, Vector2(10, 4), EDGE, 1))
	b.add_theme_color_override("font_hover_color", HOT)
	b.add_theme_color_override("font_focus_color", HOT)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_pick[key] = [b, names, values]
	_show_value(key, now)
	var turn := func(by: int):
		var i := posmod(values.find(b.get_meta("value")) + by, values.size())
		_show_value(key, values[i])
		boss.audio.sfx("tick", null, 0.6)
		done.call(values[i])
	b.pressed.connect(func(): turn.call(1))
	b.gui_input.connect(func(ev: InputEvent):
		if b.disabled:
			return
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT:
			turn.call(-1)
			b.accept_event()
		elif ev is InputEventKey and ev.pressed and ev.keycode in [KEY_LEFT, KEY_RIGHT]:
			turn.call(1 if ev.keycode == KEY_RIGHT else -1)
			b.accept_event())
	return b


func _show_value(key: String, v) -> void:
	var q: Array = _pick[key]
	var i: int = q[2].find(v)
	q[0].set_meta("value", v)
	q[0].text = "<  %s  >" % (q[1][i] if i >= 0 else str(v))


func _slide(key: String, low: float, high: float, step: float, also := Callable()) -> HSlider:
	var s := HSlider.new()
	s.min_value = low
	s.max_value = high
	s.step = step
	s.value = set_up.get(key)
	s.custom_minimum_size.y = 30
	s.size_flags_vertical = SIZE_SHRINK_CENTER
	s.scrollable = false # the wheel moves the page, not the setting under the mouse
	var line := Ui.box(Color(0, 0, 0, 0.6), 1, Vector2.ZERO)
	line.content_margin_top = 8
	s.add_theme_stylebox_override("slider", line)
	var full := Ui.box(BLOOD, 1, Vector2.ZERO)
	full.content_margin_top = 8
	s.add_theme_stylebox_override("grabber_area", full)
	var hot := Ui.box(HOT, 1, Vector2.ZERO)
	hot.content_margin_top = 8
	s.add_theme_stylebox_override("grabber_area_highlight", hot)
	s.value_changed.connect(func(v: float):
		set_up.set(key, v)
		boss.option(key)
		if also.is_valid():
			also.call())
	return s


func _head(to: Container, text: String) -> void:
	var l := _big(text, 26, HOT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	to.add_child(l)


# ---------- turning pages ----------

func open(id: String) -> void:
	page = id
	for k in _pages:
		for p in _pages[k]:
			p.visible = k == id
	var front := id == "main"
	_title.text = {"main": "PAUSED" if pausing and net.role == "" else ("THE MATCH GOES ON" if pausing else "FINFRAG"), "fight": "CHOOSE YOUR WATERS" if not pausing else "THE MATCH", "friends": "MULTIPLAYER", "fish": "YOUR FISH", "dress": "DRESS UP", "setup": "SETUP"}[id]
	_title.add_theme_font_size_override("font_size", 104 if front and not pausing else (74 if front else 58))
	_title.offset_top = 18 if front else 22
	_title.offset_bottom = _title.offset_top + (130 if front else 76)
	_under.text = "Eight kinds of fish. Eight weapons. No bag limit." if front and not pausing else ""
	_back.visible = not front
	_smoke.material.set_shader_parameter("lean", 0.0 if front else -1.0)
	_smoke.material.set_shader_parameter("thick", (0.42 if front else 0.36) + (0.16 if pausing else 0.0))
	boss.menu_page(id)
	_try = {}
	if id == "fish":
		draw_card()
	elif id == "dress":
		draw_dress()
	refresh()
	var first: Control = _back
	match id:
		"main": first = _items.resume if pausing else _items.play
		"fight": first = _go if _go.visible else _back
	if is_visible_in_tree():
		_hush = true
		first.grab_focus()
		_hush = false


# one step back. False when there is nowhere to go
func back() -> bool:
	if page == "main" or page == "":
		return false
	boss.audio.sfx("tick", null, 0.6, 0.6)
	open("fish" if page == "dress" else "main")
	return true


func show_pause(v: bool) -> void:
	pausing = v
	sync()
	open("main")


func _make_front() -> void:
	var v := _page("main", 0.0, 1.0, false)
	v.get_parent().get_parent().get_parent().offset_top = 178
	v.get_parent().get_parent().get_parent().offset_bottom = -20
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 2)
	for q in [
		["resume", "KEEP SWIMMING", func(): boss.resume()],
		["play", "PLAY", func(): open("fight")],
		["friends", "MULTIPLAYER", func(): open("friends")],
		["aquarium", "THE AQUARIUM", func(): boss.open_aquarium()],
		["fish", "YOUR FISH", func(): open("fish")],
		["match", "THE MATCH", func(): open("fight")],
		["setup", "SETUP", func(): open("setup")],
		["leave", "LEAVE MATCH", func(): boss.leave_match()],
		["quit", "QUIT", func(): boss.quit()],
	]:
		var b := _item(q[1], q[2], 50)
		b.size_flags_horizontal = SIZE_SHRINK_CENTER
		b.custom_minimum_size.y = 64
		v.add_child(b)
		_items[q[0]] = b
	_aquarium = _items.aquarium


# ---------- the match ----------

func _make_fight() -> void:
	var v := _page("fight", 0.04, 0.52)
	v.add_theme_constant_override("separation", 3)
	var maps := Arenas.list()
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 0)
	g.add_theme_constant_override("v_separation", 4)
	v.add_child(g)
	for i in maps.size():
		var b := _item(maps[i].name.to_upper(), func(): _picked("map", i), 26)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 36
		g.add_child(b)
		_arena_b.append(b)
	_note = Ui.words("", 18, ASH)
	_note.custom_minimum_size.y = 46
	v.add_child(_note)
	_row(v, "Mode", _choice("mode", MODE_NAMES, Match.MODES.map(func(m): return m[0]), set_up.mode, func(x): _picked("mode", x)))
	_row(v, "Rivals", _choice("bots", range(1, 12).map(func(i): return str(i)), range(1, 12), set_up.bots, func(x): _picked("bots", x)))
	var skills := []
	for i in 4:
		skills.append("%s (%s)" % [Match.SKILLS[i].n, SKILL_NOTES[i]])
	_row(v, "Difficulty", _choice("skill", skills, range(4), set_up.skill, func(x): _picked("skill", x)))
	_limit_row = _row(v, "Frags to win", _choice("limit", ["10", "20", "30", "50"], [10, 20, 30, 50], set_up.limit, func(x): _picked("limit", x)))
	_race_note = Ui.words("Every krill gives you the next of 8 weapons, and a krill with the last one wins the round. The first fish to win 2 rounds wins the race.", 17, ASH)
	v.add_child(_race_note)


func _picked(k: String, v) -> void:
	if game.on and k in ["map", "mode"]:
		pend[k] = v # needs a new match
		refresh()
		return
	set_up.set(k, v)
	boss.option(k)
	refresh()


# brings the values back to what is really being played
func sync() -> void:
	pend = {}
	for k in ["mode", "bots", "skill", "limit"]:
		_show_value(k, set_up.get(k))


# the word at the bottom right
func _go_on() -> void:
	if page == "fish":
		open("dress")
	elif page == "dress":
		_pay()
	elif pausing:
		boss.restart()
	else:
		boss.play()


func _a(fish: String) -> String:
	return ("an " if fish[0] in "AEIOU" else "a ") + fish.to_lower()


func refresh() -> void:
	var guest := net.role == "client"
	var live := game.on and pausing
	for q in [["resume", live], ["match", live], ["leave", live], ["play", not live], ["aquarium", not live], ["quit", not live]]:
		_items[q[0]].visible = q[1]
	_race_note.visible = pend.get("mode", set_up.mode) == "race"
	_limit_row.visible = not _race_note.visible
	var map: int = pend.get("map", game.cfg.map if live else set_up.map)
	_note.text = Arenas.list()[map].note
	for i in _arena_b.size():
		_ink(_arena_b[i], HOT if i == map else BLOOD)
		_arena_b[i].text = ("> " if i == map else "") + str(Arenas.list()[i].name).to_upper()
		_arena_b[i].disabled = guest
	for k in ["mode", "bots", "skill", "limit"]:
		_pick[k][0].disabled = guest
	_go.visible = page in ["fight", "friends"] and not (live and page == "friends")
	_go.disabled = guest or net.role == "host" and net.link.state != "open"
	_go.text = "FIGHT"
	if guest:
		_go.text = "WAITING FOR " + (str(net.names[0]) if not net.names.is_empty() else "THE HOST").to_upper()
	elif live:
		_go.text = "RESTART"
		if pend.has("map") and pend.map != game.cfg.map or pend.has("mode") and pend.mode != game.cfg.mode:
			_go.text = "RESTART WITH THIS"
	elif net.role == "host":
		_go.text = "START FOR EVERYONE"
	if page == "fish":
		_go.visible = not live
		_go.disabled = false
		_go.text = "DRESS UP"
	elif page == "dress":
		_go_dress()
	_swap_text.visible = live
	_swap_b.visible = false
	if live and game.me != null:
		var e := game.me
		var other: bool = set_up.fish != e.fi
		_swap_text.text = "You become %s at your next respawn." % _a(game.fish[set_up.fish].name) if other else "You are %s. Pick another fish to switch." % _a(e.f.name)
		_swap_b.visible = other
	_draw_friends()


# ---------- fish ----------

func _make_fish() -> void:
	var v := _page("fish", 0.04, 0.42)
	for i in game.fish.size():
		var b := _item(game.fish[i].name.to_upper(), func(): boss.pick_fish(i), 34)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.y = 45
		v.add_child(b)
		_roster_b.append(b)
	_swap_text = Ui.words("", 19, ASH)
	v.add_child(_swap_text)
	_swap_b = _small("Switch now", func(): boss.swap_fish())
	v.add_child(_swap_b)
	_plate = _page("fish", 0.5, 0.95)
	var p: PanelContainer = _plate.get_parent().get_parent().get_parent()
	p.anchor_top = 1
	p.offset_top = -298


func draw_card() -> void:
	var f: Dictionary = game.fish[set_up.fish]
	for i in _roster_b.size():
		_ink(_roster_b[i], HOT if i == set_up.fish else BLOOD)
		_roster_b[i].text = ("> " if i == set_up.fish else "") + str(game.fish[i].name).to_upper()
	for c in _plate.get_children():
		_plate.remove_child(c)
		c.queue_free()
	_head(_plate, f.name.to_upper())
	_plate.add_child(Ui.words(f.bio, 19, BONE))
	for q in [["Health", f.hp / 150.0, str(int(f.hp))], ["Speed", (f.spd - 0.75) / 0.4, "%d%%" % roundi(f.spd * 100)]]:
		var r := Ui.row(12)
		var n := Ui.label(q[0], 19, ASH)
		n.custom_minimum_size.x = 62
		r.add_child(n)
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.max_value = 1
		bar.step = 0.001
		bar.value = q[1]
		bar.custom_minimum_size.y = 12
		bar.size_flags_horizontal = SIZE_EXPAND_FILL
		bar.size_flags_vertical = SIZE_SHRINK_CENTER
		bar.add_theme_stylebox_override("background", Ui.box(Color(0, 0, 0, 0.6), 1, Vector2.ZERO))
		bar.add_theme_stylebox_override("fill", Ui.box(Color(f.col), 1, Vector2.ZERO))
		r.add_child(bar)
		r.add_child(Ui.label(q[2], 19, BONE))
		_plate.add_child(r)
	_plate.add_child(Ui.words(f.ab + ". " + f.abText, 19, HOT))


# ---------- hats, glasses and trails ----------

func _make_dress() -> void:
	var v := _page("dress", 0.04, 0.47)
	v.add_theme_constant_override("separation", 2)
	_coins = Ui.label("", 24, HOT)
	v.add_child(_coins)
	var names := game.fish.map(func(f): return f.name)
	_row(v, "Your fish", _choice("dress", names, range(names.size()), set_up.fish, func(i):
		_try = {}
		boss.pick_fish(i)
		draw_dress()))
	var r := Ui.row(0)
	for k in Wardrobe.KINDS:
		var b := _item(k[1].to_upper(), func():
			_shop_kind = k[0]
			draw_dress(), 28)
		b.custom_minimum_size.y = 40
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		r.add_child(b)
		_shop_tabs[k[0]] = b
	v.add_child(r)
	_shop_list = Ui.column(0)
	v.add_child(_shop_list)
	_shop_note = Ui.words("", 18, ASH)
	_shop_note.custom_minimum_size.y = 48
	v.add_child(_shop_note)


func draw_dress() -> void:
	_show_value("dress", set_up.fish)
	for k in _shop_tabs:
		_ink(_shop_tabs[k], HOT if k == _shop_kind else BLOOD)
	for c in _shop_list.get_children():
		_shop_list.remove_child(c)
		c.queue_free()
	var on: Dictionary = boss.wear_of(set_up.fish)
	var look := on.merged(_try, true)
	for i in [{"id": "", "name": "Nothing", "cost": 0}] + Wardrobe.ITEMS[_shop_kind]:
		var mine: bool = boss.purse.owns(_shop_kind, i.id)
		var worn: bool = on.get(_shop_kind, "") == i.id
		var seen: bool = look.get(_shop_kind, "") == i.id
		var b := Button.new()
		b.add_theme_font_override("font", Ui.plain())
		b.add_theme_font_size_override("font_size", 20)
		Ui.paint(b, Color(1, 0.25, 0.1, 0.22) if seen else Color(0, 0, 0, 0), Color(1, 0.25, 0.1, 0.16), HOT if seen else BONE, 2, Vector2(12, 0))
		b.add_theme_stylebox_override("focus", Ui.edged(Color(0, 0, 0, 0), 2, Vector2(12, 0), EDGE, 1))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text = i.name
		var price := Ui.label("Wearing" if worn else ("" if i.id == "" else ("Yours" if mine else str(i.cost))), 20, HOT if worn or not mine and i.cost <= boss.purse.coins else ASH)
		price.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		price.offset_right = -12
		price.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		price.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		b.add_child(price)
		b.pressed.connect(func(): _choose(i.id))
		_shop_list.add_child(b)
	boss.view.show_wear = look
	refresh()


# puts it on if it is yours, and only lets the fish try it if not
func _choose(id: String) -> void:
	boss.audio.sfx("tick", null, 0.6)
	if boss.purse.owns(_shop_kind, id):
		_try.erase(_shop_kind)
		boss.wear(_shop_kind, id)
	else:
		_try[_shop_kind] = id
	draw_dress.call_deferred()


func _go_dress() -> void:
	var money := int(boss.purse.coins)
	_coins.text = "%d doubloons" % money
	var i := Wardrobe.find(_shop_kind, _try.get(_shop_kind, ""))
	_go.visible = not i.is_empty()
	if i.is_empty():
		_shop_note.text = "Happy fish in The Aquarium earn doubloons. What they made since your last visit is added when you open it."
		return
	_shop_note.text = i.bio
	_go.disabled = money < i.cost
	_go.text = "BUY FOR %d" % i.cost if money >= i.cost else "%d SHORT" % (i.cost - money)


func _pay() -> void:
	var id: String = _try.get(_shop_kind, "")
	if id == "" or not boss.buy_wear(_shop_kind, id):
		draw_dress()
		return
	boss.audio.sfx("mega" if Wardrobe.find(_shop_kind, id).cost >= 1000 else "armor", null, 0.8)
	_try.erase(_shop_kind)
	boss.wear(_shop_kind, id)
	draw_dress()


# ---------- playing with friends ----------

func _make_friends() -> void:
	var v := _page("friends", 0.04, 0.56)
	var n := _field("Uses your fish if blank", 16)
	n.text = set_up.name
	n.text_changed.connect(func(s: String):
		set_up.name = s.left(16)
		boss.option("name"))
	v.add_child(Ui.label("Your name", 16, ASH))
	v.add_child(n)
	_msg = Ui.words("", 18, HOT)
	v.add_child(_msg)
	_closed = Ui.column(8)
	v.add_child(_closed)

	_closed.add_child(Ui.label("Same network, or Hamachi", 16, ASH))
	_closed.add_child(_small("Host on this network", func(): boss.host_lan()))
	var r := Ui.row()
	_addr = _field("Friend's network or Hamachi address")
	_addr.text = set_up.address
	_addr.text_submitted.connect(func(_s): boss.join_lan(_addr.text))
	r.add_child(_addr)
	r.add_child(_small("Connect", func(): boss.join_lan(_addr.text)))
	_closed.add_child(r)
	_closed.add_child(Ui.label("Over the internet, with a room code", 16, ASH))
	_host_room = _small("Host online", func(): boss.host_room())
	_closed.add_child(_host_room)
	r = Ui.row()
	_room = _field("Room code or invite")
	_room.text_submitted.connect(func(_s): boss.join_room(_room.text))
	r.add_child(_room)
	r.add_child(_small("Join", func(): boss.join_room(_room.text)))
	_closed.add_child(r)
	_make_setup()

	_hosting = Ui.column(8)
	v.add_child(_hosting)
	_lan_box = Ui.column(2)
	_lan_box.add_child(Ui.words("Friends type one of these into their own Finfrag:", 18, BONE))
	_addresses = Ui.column(5)
	_lan_box.add_child(_addresses)
	_lan_box.add_child(Ui.words("Using Hamachi? Turn it on before you host and its address appears here. If Windows asks, allow Finfrag on private and public networks.", 16, ASH))
	_hosting.add_child(_lan_box)
	_room_box = Ui.column(4)
	_room_box.add_child(Ui.label("Room code", 16, ASH))
	_code = Ui.label("", 40, HOT, true)
	_room_box.add_child(_code)
	r = Ui.row()
	_invite = _field("")
	_invite.editable = false
	r.add_child(_invite)
	r.add_child(_copy("Copy invite", func(): return _invite.text))
	_room_box.add_child(r)
	_hosting.add_child(_room_box)
	var fill := CheckBox.new()
	fill.text = "Bots fill empty places"
	fill.button_pressed = set_up.fill
	fill.add_theme_font_override("font", Ui.plain())
	fill.add_theme_font_size_override("font_size", 18)
	fill.toggled.connect(func(on: bool):
		set_up.fill = on
		boss.option("fill"))
	_hosting.add_child(fill)
	_names = Ui.words("", 18, BONE)
	v.add_child(_names)
	_stop = _small("Leave", func(): boss.leave_net())
	v.add_child(_stop)


func _make_setup() -> void:
	var v := Ui.column(8)
	var b := _small("Online room service", func(): v.visible = not v.visible)
	_closed.add_child(b)
	v.visible = false
	_closed.add_child(v)
	v.add_child(Ui.words("One of you needs a free room service, once. If you set one up with the first Finfrag on this computer, its address is already here.", 17, ASH))
	_service = _field("Service address, https://…")
	_service.text = set_up.service
	_service.text_changed.connect(func(s: String): boss.set_service(s))
	v.add_child(_service)
	v.add_child(Ui.words("To make one: create a free Cloudflare account and confirm your email, then open the key page. It should ask for Workers Scripts: Edit and Account Settings: Read. Create the key, copy it and paste it here. It goes only to Cloudflare and is not saved.", 17, ASH))
	var r := Ui.row()
	r.add_child(_small("Cloudflare account", func(): OS.shell_open(RoomSetup.SIGN_UP)))
	r.add_child(_small("Key page", func(): OS.shell_open(RoomSetup.KEY_PAGE)))
	v.add_child(r)
	r = Ui.row()
	_setup_key = _field("Cloudflare key")
	_setup_key.secret = true
	r.add_child(_setup_key)
	_setup_go = _small("Install", func():
		var k := _setup_key.text.strip_edges()
		_setup_key.text = ""
		boss.install_service(k))
	r.add_child(_setup_go)
	v.add_child(r)
	_setup_msg = Ui.words("", 17, HOT)
	v.add_child(_setup_msg)


func setup_says(s: String, busy: bool) -> void:
	_setup_msg.text = s
	_setup_go.disabled = busy
	if not busy:
		_service.text = set_up.service
	refresh()


func _draw_friends() -> void:
	var role := net.role
	_closed.visible = role == ""
	_hosting.visible = role == "host" and net.link.state == "open"
	_host_room.visible = set_up.service != ""
	_stop.visible = role != ""
	_stop.text = "Stop hosting" if role == "host" else "Leave"
	var s: String = boss.net_note if boss.net_note != "" else net.note
	if role != "":
		var opening: bool = net.link.state == "opening"
		var alone := net.names.size() < 2
		if role == "host":
			s = "Opening a room…" if opening else ("Nobody has joined yet. You can start now and they can jump in later." if alone else "")
			if net.link is Links.Lan:
				var l := Links.addresses()
				var port: int = net.link.port
				_draw_addresses(l.map(func(a): return [a[0], "%s:%d" % [a[1], port]]))
			elif net.link is Links.Room:
				_code.text = net.link.code
				_invite.text = net.link.base + "/#" + net.link.code
			_lan_box.visible = net.link is Links.Lan
			_room_box.visible = net.link is Links.Room
		else:
			s = "Connecting…" if opening else ("" if game.on else "You are in. The match opens when the host starts it.")
	_msg.text = s
	_msg.visible = s != ""
	_names.text = "In: " + ", ".join(net.names)
	_names.visible = not net.names.is_empty() and role != ""


# one line for each address, with a button that copies it
func _draw_addresses(l: Array) -> void:
	if l == _shown_addresses: # this is asked often, and a new button would lose the click on the old one
		return
	_shown_addresses = l
	for c in _addresses.get_children():
		_addresses.remove_child(c)
		c.queue_free()
	if l.is_empty():
		_addresses.add_child(Ui.words("No network found yet. Connect to Wi-Fi or turn on Hamachi.", 20, HOT))
	for a in l:
		var r := Ui.row(12)
		var v := Ui.column(0)
		v.add_child(Ui.label(a[0], 16, ASH))
		v.add_child(Ui.label(a[1], 24, HOT))
		r.add_child(v)
		r.add_child(_copy("Copy IP", func(): return a[1]))
		_addresses.add_child(r)


# a button that copies something and says so for a moment
func _copy(text: String, what: Callable) -> Button:
	var b := _small(text, func(): pass)
	b.custom_minimum_size.x = 120
	b.size_flags_vertical = SIZE_SHRINK_CENTER
	b.pressed.connect(func():
		DisplayServer.clipboard_set(what.call())
		b.text = "Copied"
		var t := b.create_tween()
		t.tween_interval(1.5)
		t.tween_callback(func(): b.text = text))
	return b


# ---------- setup ----------

func _make_setup_page() -> void:
	var v := _page("setup", 0.03, 0.26, false)
	for q in [["cross", "CROSSHAIR"], ["lines", "OUTLINES"], ["view", "MOUSE"], ["screen", "SCREEN"], ["sound", "SOUND"], ["keys", "CONTROLS"]]:
		var b := _item(q[1], func(): _tab(q[0]), 36)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.y = 54
		v.add_child(b)
		_tabs[q[0]] = [b, null]
	var w := _page("setup", 0.27, 0.68)
	for k in _tabs:
		var c := Ui.column(10)
		w.add_child(c)
		_tabs[k][1] = c
	_make_crosshair(_tabs.cross[1])
	_make_lines(_tabs.lines[1])
	_make_screen()
	_make_controls(_tabs.keys[1])
	_tab("cross")


func _tab(id: String) -> void:
	for k in _tabs:
		_tabs[k][1].visible = k == id
		_ink(_tabs[k][0], HOT if k == id else BLOOD)


func _make_crosshair(v: Container) -> void:
	var r := Ui.row(16)
	_xh_view.custom_minimum_size = Vector2(150, 96)
	_xh_view.draw.connect(func():
		var s := _xh_view.size
		_xh_view.draw_rect(Rect2(0, 0, s.x, s.y * 0.34), Color("#5fb9c0"))
		_xh_view.draw_rect(Rect2(0, s.y * 0.34, s.x, s.y * 0.28), Color("#8a6a3e"))
		_xh_view.draw_rect(Rect2(0, s.y * 0.62, s.x, s.y * 0.38), Color("#123c45"))
		Hud.draw_crosshair(_xh_view, s / 2, set_up, set_up.xo))
	r.add_child(_xh_view)
	_xh_name = _big("", 26, HOT)
	r.add_child(_xh_name)
	v.add_child(r)
	var g := GridContainer.new()
	g.columns = 6
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	for i in Hud.CROSSHAIRS.size():
		var b := Button.new()
		b.custom_minimum_size = Vector2(70, 54)
		b.tooltip_text = Hud.CROSSHAIRS[i].n
		b.pressed.connect(func():
			set_up.xh = i
			boss.option("xh")
			draw_crosshairs())
		b.draw.connect(func(): Hud.draw_crosshair(b, b.size / 2, set_up, 1.0, i, 1.0))
		g.add_child(b)
		_xh_b.append(b)
	v.add_child(g)
	_xh_op = _row(v, "Opacity", _slide("xo", 0.1, 1, 0.05, draw_crosshairs)).get_child(0)
	_row(v, "Size", _slide("xs", 0.5, 2, 0.1, draw_crosshairs))
	_row(v, "Colour", _choice("xc", Hud.COLOURS.map(func(c): return c[0]), range(8), set_up.xc, func(i):
		set_up.xc = i
		boss.option("xc")
		draw_crosshairs()))
	_row(v, "Outline", _choice("xl", ["On", "Off"], [true, false], set_up.xl, func(x):
		set_up.xl = x
		boss.option("xl")
		draw_crosshairs()))
	draw_crosshairs()


func draw_crosshairs() -> void:
	_xh_view.queue_redraw()
	_xh_name.text = Hud.CROSSHAIRS[set_up.xh].n.to_upper()
	_xh_op.text = "Opacity %d%%" % roundi(set_up.xo * 100)
	for i in _xh_b.size():
		var on := i == set_up.xh
		for k in ["normal", "hover", "pressed", "focus"]:
			_xh_b[i].add_theme_stylebox_override(k, Ui.edged(Color("#5a1a14") if on or k == "hover" else Color(0, 0, 0, 0.55), 2, Vector2(4, 4), HOT if on else EDGE, 2 if on else 1))
		_xh_b[i].queue_redraw()


# the coloured line round every other fish
func _make_lines(v: Container) -> void:
	v.add_child(Ui.words("A line round every fish but your own, so that you find them sooner. Walls still hide them, and so does an anglerfish with its lights out.", 18, ASH))
	var names := LINES.map(func(c): return c[0])
	names.append("Each fish its own")
	_row(v, "Colour", _choice("lc", names, range(LINES.size() + 1), set_up.lc, func(i):
		set_up.lc = i
		boss.option("lc")))
	_line_op = _row(v, "Opacity", _slide("lo", 0, 1, 0.05, _draw_line_text)).get_child(0)
	_row(v, "Width", _slide("lw", 1, 6, 0.5))
	var t := Ui.row(10)
	v.add_child(t)
	t.add_child(Ui.words("In team matches the line shows the team instead:", 18, ASH))
	for i in 2:
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", Ui.edged(Color(0, 0, 0, 0.5), 2, Vector2(14, 4), View.TEAM_COLOURS[i], 3))
		p.size_flags_vertical = SIZE_SHRINK_CENTER
		p.add_child(Ui.label(Match.TEAMS[i], 20, View.TEAM_COLOURS[i]))
		t.add_child(p)
	_draw_line_text()


func _draw_line_text() -> void:
	_line_op.text = "Opacity %d%%" % roundi(set_up.lo * 100) if set_up.lo > 0.01 else "Opacity: off"


func _make_controls(v: Container) -> void:
	for k in KEYS:
		var r := Ui.row(18)
		var l := Ui.label(k[0], 20, HOT)
		l.custom_minimum_size.x = 120
		r.add_child(l)
		r.add_child(Ui.words(k[1], 20, BONE))
		v.add_child(r)
	v.add_child(Ui.words("For more speed, hold jump and one strafe key and turn the mouse the same way. Fire a torpedo at your feet as you jump to reach high ledges.", 18, ASH))


func _make_screen() -> void:
	_row(_tabs.view[1], "Mouse speed", _slide("sens", 0.4, 7, 0.1))
	_row(_tabs.view[1], "Field of view", _slide("fov", 75, 125, 1))
	_row(_tabs.sound[1], "Volume", _slide("vol", 0, 1, 0.05))
	_row(_tabs.sound[1], "Music", _slide("music", 0, 1, 0.05))
	var v: Container = _tabs.screen[1]
	var maps := Arenas.list().map(func(a): return a.name)
	maps.append("The arena you pick")
	_row(v, "Menu background", _choice("scene", maps, range(maps.size() - 1) + [-1], set_up.scene, func(i):
		set_up.scene = i
		boss.option("scene")))
	for q in [
		["Picture size", "res", SIZES.map(func(s): return s[0]), SIZES.map(func(s): return s[1])],
		["CRT screen filter", "crt", ["On", "Off"], [true, false]],
		["Window", "full", ["Window", "Full screen"], [false, true]],
	]:
		_row(v, q[0], _choice(q[1], q[2], q[3], set_up.get(q[1]), func(x):
			set_up.set(q[1], x)
			boss.option(q[1])))


func full_changed() -> void:
	_show_value("full", set_up.full)


func _process(dt: float) -> void:
	if not visible:
		return
	var t := Time.get_ticks_msec() / 1000.0
	var at := get_viewport().gui_get_focus_owner()
	for l in [_items.values(), _arena_b, _roster_b, _tabs.values().map(func(q): return q[0]), [_back, _go]]:
		for b in l:
			breathe(b, b == at or b.is_hovered() and not b.disabled, dt)
	_title.modulate = Color(1, 1, 1).lerp(Color(1.35, 1.1, 1), 0.5 + 0.5 * sin(t * 1.3))
	_look -= dt # names and addresses can change while you wait
	if _look <= 0 and net.role != "":
		_look = 1
		refresh()
