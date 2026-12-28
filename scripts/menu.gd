# The main menu. The same panel, laid over the match, is the pause menu.
class_name Menu
extends Control

const MODE_NAMES := ["Every fish for itself", "Teams: Coral and Tide", "Harpoons only, one hit", "Aquatic Arms Race"]
const SKILL_NOTES := ["easy", "medium", "hard", "brutal"]
const SIZES := [["Full", 1.0], ["75%, faster", 0.75], ["50%, fastest", 0.5], ["25%, chunky", 0.25]]
const KEYS := [
	["W A S D", "Swim"], ["Mouse", "Aim. Left button fires, right button zooms"], ["Space", "Jump. Hold it to keep hopping"],
	["E or Shift", "Your fish's ability"], ["1 to 8, wheel", "Pick a weapon. Q goes back to the last one"], ["Tab", "Scores"], ["Esc", "Pause"], ["F11", "Full screen on and off"],
]

var boss # main.gd, which does what the buttons ask for
var set_up: Settings
var game: Match
var net: NetPlay
var pausing := false
var pend := {} # arena and mode picked during a match, for the restart

var _back := ColorRect.new()
var _panel := PanelContainer.new()
var _scroll := ScrollContainer.new()
var _list := VBoxContainer.new()
var _head := VBoxContainer.new()
var _pause := VBoxContainer.new()
var _pause_title: Label
var _restart: Button
var _roster := GridContainer.new()
var _roster_b: Array[Button] = []
var _swap := HBoxContainer.new()
var _swap_text: Label
var _swap_b: Button
var _opts: GridContainer
var _pick := {} # setting: its dropdown
var _limit_cell: Control
var _play: Button
var _aquarium: Button
var _note: Label
var _race_note: Label
var _card := PanelContainer.new()
var _card_box: VBoxContainer
var _xh_view := Control.new()
var _xh_name: Label
var _xh_op: Label
var _xh_b: Array[Button] = []

# playing with friends
var _friends: Control
var _msg: Label
var _names: Label
var _closed: VBoxContainer
var _hosting: VBoxContainer
var _lan_box: VBoxContainer
var _room_box: VBoxContainer
var _addresses: Label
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
var _pick_full: OptionButton
var _quit: Button
var _look := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_back.color = Color(0.012, 0.11, 0.137, 0.6)
	_back.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_back)
	_panel.anchor_bottom = 1
	_panel.offset_bottom = 0
	_panel.offset_right = 560
	_panel.add_theme_stylebox_override("panel", Ui.box(Ui.DEEP, 0, Vector2(0, 0)))
	add_child(_panel)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_panel.add_child(_scroll)
	var m := MarginContainer.new()
	m.size_flags_horizontal = SIZE_EXPAND_FILL
	for k in [["left", 26], ["right", 30], ["top", 22], ["bottom", 26]]:
		m.add_theme_constant_override("margin_" + k[0], k[1])
	_scroll.add_child(m)
	_list.add_theme_constant_override("separation", 14)
	m.add_child(_list)

	_pause.add_theme_constant_override("separation", 8)
	_pause_title = Ui.label("Paused", 46, Ui.TIN, true)
	_pause.add_child(_pause_title)
	_pause.add_child(Ui.go("Keep swimming", func(): boss.resume()))
	var r := Ui.row()
	_restart = Ui.alt("Restart match", func(): boss.restart())
	_restart.size_flags_horizontal = SIZE_EXPAND_FILL
	r.add_child(_restart)
	var out := Ui.alt("Leave match", func(): boss.leave_match())
	out.size_flags_horizontal = SIZE_EXPAND_FILL
	r.add_child(out)
	_pause.add_child(r)
	_list.add_child(_pause)

	_head.add_theme_constant_override("separation", 0)
	_head.add_child(Ui.label("Finfrag", 64, Ui.TIN, true))
	_head.add_child(Ui.label("Eight kinds of fish. Eight weapons. No bag limit.", 19, Ui.PALE))
	_list.add_child(_head)
	_make_roster()
	_make_options()
	_play = Ui.go("Dive in", func(): boss.play())
	_list.add_child(_play)
	_aquarium = Ui.alt("The Aquarium", func(): boss.open_aquarium())
	_aquarium.add_theme_font_size_override("font_size", 22)
	_aquarium.custom_minimum_size.y = 52
	_list.add_child(_aquarium)
	_note = Ui.words("", 17, Ui.PALE)
	_list.add_child(_note)
	_race_note = Ui.words("Every krill gives you the next of 8 weapons, and a krill with the last one wins the round. The first fish to win 2 rounds wins the race.", 17)
	_list.add_child(_race_note)
	_make_friends()
	_make_crosshair()
	_make_controls()
	_make_screen()
	_quit = Ui.alt("Quit", func(): boss.quit())
	_list.add_child(_quit)
	_make_card()
	show_pause(false)


# a heading that opens and closes what is under it
func _fold(title: String, open := false) -> VBoxContainer:
	var v := Ui.column(6)
	var b := Button.new()
	b.add_theme_font_override("font", Ui.plain())
	b.add_theme_font_size_override("font_size", 20)
	Ui.paint(b, Color(0, 0, 0, 0), Color(1, 1, 1, 0.06), Ui.CREAM, 4, Vector2(4, 4))
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var inside := Ui.column(8)
	var draw := func():
		b.text = ("–  " if inside.visible else "+  ") + title
	inside.visible = open
	draw.call()
	b.pressed.connect(func():
		inside.visible = not inside.visible
		draw.call())
	v.add_child(b)
	v.add_child(inside)
	_list.add_child(v)
	return inside


func _cell(grid: Container, title: String, c: Control) -> VBoxContainer:
	var v := Ui.column(2)
	var l := Ui.label(title, 16, Ui.PALE)
	v.add_child(l)
	c.size_flags_horizontal = SIZE_EXPAND_FILL
	v.add_child(c)
	grid.add_child(v)
	return v


func _grid() -> GridContainer:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 10)
	g.size_flags_horizontal = SIZE_EXPAND_FILL
	return g


func _choice(names: Array, at: int, done: Callable) -> OptionButton:
	var o := OptionButton.new()
	for n in names:
		o.add_item(n)
	o.selected = at
	o.add_theme_font_override("font", Ui.plain())
	o.add_theme_font_size_override("font_size", 18)
	Ui.paint(o, Ui.SEA, Color("#15606e"), Ui.CREAM, 6, Vector2(10, 8))
	o.custom_minimum_size.y = 42
	o.fit_to_longest_item = false
	o.clip_text = true
	var p := o.get_popup()
	p.add_theme_font_override("font", Ui.plain())
	p.add_theme_font_size_override("font_size", 18)
	p.add_theme_stylebox_override("panel", Ui.box(Ui.SEA, 6))
	p.add_theme_stylebox_override("hover", Ui.box(Color("#2a8792"), 4, Vector2(4, 2)))
	p.add_theme_color_override("font_color", Ui.CREAM)
	o.item_selected.connect(done)
	return o


func _slide(key: String, low: float, high: float, step: float, also := Callable()) -> HSlider:
	var s := HSlider.new()
	s.min_value = low
	s.max_value = high
	s.step = step
	s.value = set_up.get(key)
	s.custom_minimum_size.y = 28
	s.scrollable = false # the wheel moves the menu, not the setting under the mouse
	var line := Ui.box(Ui.SEA, 4, Vector2(0, 0))
	line.content_margin_top = 8
	s.add_theme_stylebox_override("slider", line)
	var full := Ui.box(Ui.TIN, 4, Vector2(0, 0))
	full.content_margin_top = 8
	s.add_theme_stylebox_override("grabber_area", full)
	s.add_theme_stylebox_override("grabber_area_highlight", full)
	s.value_changed.connect(func(v: float):
		set_up.set(key, v)
		boss.option(key)
		if also.is_valid():
			also.call())
	return s


# ---------- fish ----------

func _make_roster() -> void:
	_roster.columns = 4
	_roster.add_theme_constant_override("h_separation", 6)
	_roster.add_theme_constant_override("v_separation", 6)
	for i in game.fish.size():
		var b := Button.new()
		b.text = game.fish[i].name
		b.add_theme_font_override("font", Ui.plain())
		b.add_theme_font_size_override("font_size", 17)
		b.custom_minimum_size.y = 46
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.pressed.connect(func(): boss.pick_fish(i))
		_roster.add_child(b)
		_roster_b.append(b)
	_list.add_child(_roster)
	_swap_text = Ui.words("", 18)
	_swap.add_child(_swap_text)
	_swap_b = Ui.alt("Switch now", func(): boss.swap_fish())
	_swap.add_child(_swap_b)
	_list.add_child(_swap)


func _make_card() -> void:
	_card.add_theme_stylebox_override("panel", Ui.edged(Ui.TIN, 12, Vector2(0, 0), Ui.CREAM, 4))
	_card.anchor_left = 1
	_card.anchor_right = 1
	_card.anchor_top = 1
	_card.anchor_bottom = 1
	_card.grow_vertical = GROW_DIRECTION_BEGIN
	_card.offset_bottom = -26
	_card.offset_top = -26
	_card_box = Ui.column(9)
	_card.add_child(_card_box)
	add_child(_card)
	resized.connect(_place_card)
	_place_card.call_deferred()


func _place_card() -> void:
	# in the middle of what the panel leaves free
	var free := size.x - 560
	var w := minf(470, free - 32)
	_card.visible = w > 240
	_card.offset_left = -free / 2 - w / 2
	_card.offset_right = -free / 2 + w / 2


func draw_card() -> void:
	var f: Dictionary = game.fish[set_up.fish]
	for i in _roster_b.size():
		var c := Color(game.fish[i].col)
		var on := i == set_up.fish
		for k in ["normal", "hover", "pressed", "hover_pressed"]:
			var b := Ui.box(c if on else (Ui.SEA if k == "normal" else Color("#15606e")), 6, Vector2(6, 4))
			b.border_width_bottom = 5
			b.border_color = c
			_roster_b[i].add_theme_stylebox_override(k, b)
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			_roster_b[i].add_theme_color_override(k, Ui.INK if on and c.get_luminance() > 0.45 else Ui.CREAM)
	for c in _card_box.get_children():
		_card_box.remove_child(c)
		c.queue_free()
	var head := PanelContainer.new()
	var hb := Ui.box(Ui.RED, 0, Vector2(16, 9))
	hb.corner_radius_top_left = 8
	hb.corner_radius_top_right = 8
	head.add_theme_stylebox_override("panel", hb)
	head.add_child(Ui.label(f.name, 30, Color.WHITE, true))
	_card_box.add_child(head)
	var inside := MarginContainer.new()
	for k in [["left", 16], ["right", 16], ["bottom", 14]]:
		inside.add_theme_constant_override("margin_" + k[0], k[1])
	_card_box.add_child(inside)
	var v := Ui.column(8)
	inside.add_child(v)
	v.add_child(Ui.words(f.bio, 19, Ui.INK))
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 10)
	for q in [["Health", f.hp / 150.0, str(int(f.hp))], ["Speed", (f.spd - 0.75) / 0.4, "%d%%" % roundi(f.spd * 100)]]:
		g.add_child(Ui.label(q[0], 18, Ui.INK))
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.max_value = 1
		bar.step = 0.001
		bar.value = q[1]
		bar.custom_minimum_size.y = 12
		bar.size_flags_horizontal = SIZE_EXPAND_FILL
		bar.size_flags_vertical = SIZE_SHRINK_CENTER
		bar.add_theme_stylebox_override("background", Ui.box(Color("#d99a10"), 6, Vector2(0, 0)))
		bar.add_theme_stylebox_override("fill", Ui.box(Ui.INK, 6, Vector2(0, 0)))
		g.add_child(bar)
		g.add_child(Ui.label(q[2], 18, Ui.INK))
	v.add_child(g)
	v.add_child(Ui.words(f.ab + ". " + f.abText, 19, Ui.INK))


# ---------- the match ----------

func _make_options() -> void:
	_opts = _grid()
	var maps := Arenas.list().map(func(a): return a.name)
	_pick.map = _choice(maps, set_up.map, func(i): _picked("map", i))
	_cell(_opts, "Arena", _pick.map)
	_pick.mode = _choice(MODE_NAMES, _mode_at(set_up.mode), func(i): _picked("mode", Match.MODES[i][0]))
	_cell(_opts, "Mode", _pick.mode)
	_pick.bots = _choice(range(1, 8).map(func(i): return str(i)), set_up.bots - 1, func(i): _picked("bots", i + 1))
	_cell(_opts, "Rivals", _pick.bots)
	var skills := []
	for i in 4:
		skills.append("%s (%s)" % [Match.SKILLS[i].n, SKILL_NOTES[i]])
	_pick.skill = _choice(skills, set_up.skill, func(i): _picked("skill", i))
	_cell(_opts, "Difficulty", _pick.skill)
	_pick.limit = _choice(["10", "20", "30", "50"], [10, 20, 30, 50].find(set_up.limit), func(i): _picked("limit", [10, 20, 30, 50][i]))
	_limit_cell = _cell(_opts, "Frags to win", _pick.limit)
	_list.add_child(_opts)


func _mode_at(m: String) -> int:
	for i in Match.MODES.size():
		if Match.MODES[i][0] == m:
			return i
	return 0


func _picked(k: String, v) -> void:
	if game.on and k in ["map", "mode"]:
		pend[k] = v # needs a new match
		refresh()
		return
	set_up.set(k, v)
	boss.option(k)
	refresh()


# brings the dropdowns back to what is really being played
func sync() -> void:
	pend = {}
	_pick.map.selected = set_up.map
	_pick.mode.selected = _mode_at(set_up.mode)
	_pick.bots.selected = set_up.bots - 1
	_pick.skill.selected = set_up.skill
	_pick.limit.selected = maxi(0, [10, 20, 30, 50].find(set_up.limit))


func show_pause(v: bool) -> void:
	pausing = v
	_back.visible = v
	_pause.visible = v
	_head.visible = not v
	_aquarium.visible = not v
	_quit.visible = not v
	_swap.visible = v
	# paused: the buttons first, then your fish. In the main menu playing together comes before the fish
	var order := [_pause, _roster, _swap, _friends, _head] if v else [_pause, _head, _aquarium, _friends, _roster, _swap]
	for i in order.size():
		_list.move_child(order[i], i)
	_scroll.scroll_vertical = 0
	sync()
	draw_card()
	refresh()


func _a(fish: String) -> String:
	return ("an " if fish[0] in "AEIOU" else "a ") + fish.to_lower()


func refresh() -> void:
	var guest := net.role == "client"
	var live := game.on and pausing
	_race_note.visible = pend.get("mode", set_up.mode) == "race"
	_limit_cell.visible = not _race_note.visible
	_note.text = Arenas.list()[pend.get("map", set_up.map)].note
	for k in _pick:
		_pick[k].disabled = guest
	_play.visible = not live
	_aquarium.visible = not game.on
	_play.disabled = guest
	_play.text = "Start for everyone" if net.role == "host" else ("Dive in" if not guest else "Waiting for " + (str(net.names[0]) if not net.names.is_empty() else "the host"))
	_pause_title.text = "The match goes on" if net.role != "" else "Paused"
	if live and game.me != null:
		var e := game.me
		var other: bool = set_up.fish != e.fi
		_swap_text.text = "You become %s at your next respawn." % _a(game.fish[set_up.fish].name) if other else "You are %s. Pick another fish to switch." % _a(e.f.name)
		_swap_b.visible = other
		_restart.visible = not guest
		var what := ""
		if pend.has("map") and pend.map != game.cfg.map:
			what = "arena"
		elif pend.has("mode") and pend.mode != game.cfg.mode:
			what = "mode"
		_restart.text = "Restart with the new " + what if what else "Restart match"
	_draw_friends()


# ---------- playing with friends ----------

func _make_friends() -> void:
	var v := _fold("Play with friends", true)
	_friends = v.get_parent()
	var n := Ui.field("Uses your fish if blank", 16)
	n.text = set_up.name
	n.text_changed.connect(func(s: String):
		set_up.name = s.left(16)
		boss.option("name"))
	v.add_child(Ui.label("Your name", 16, Ui.PALE))
	v.add_child(n)
	_msg = Ui.words("", 18, Ui.TIN)
	v.add_child(_msg)
	_closed = Ui.column(8)
	v.add_child(_closed)

	_closed.add_child(Ui.label("Same network, or Hamachi", 16, Ui.PALE))
	_closed.add_child(Ui.alt("Host on this network", func(): boss.host_lan()))
	var r := Ui.row()
	_addr = Ui.field("Friend's network or Hamachi address")
	_addr.text = set_up.address
	_addr.text_submitted.connect(func(_s): boss.join_lan(_addr.text))
	r.add_child(_addr)
	r.add_child(Ui.alt("Connect", func(): boss.join_lan(_addr.text)))
	_closed.add_child(r)
	_closed.add_child(Ui.label("Over the internet, with a room code", 16, Ui.PALE))
	_host_room = Ui.alt("Host online", func(): boss.host_room())
	_closed.add_child(_host_room)
	r = Ui.row()
	_room = Ui.field("Room code or invite")
	_room.text_submitted.connect(func(_s): boss.join_room(_room.text))
	r.add_child(_room)
	r.add_child(Ui.alt("Join", func(): boss.join_room(_room.text)))
	_closed.add_child(r)
	_make_setup()

	_hosting = Ui.column(8)
	v.add_child(_hosting)
	_lan_box = Ui.column(2)
	_lan_box.add_child(Ui.words("Friends type one of these into their own Finfrag:", 18))
	_addresses = Ui.words("", 24, Ui.TIN)
	_lan_box.add_child(_addresses)
	_lan_box.add_child(Ui.words("Using Hamachi? Turn it on before you host and its address appears here. If Windows asks, allow Finfrag on private and public networks.", 16, Ui.PALE))
	_hosting.add_child(_lan_box)
	_room_box = Ui.column(4)
	_room_box.add_child(Ui.label("Room code", 16, Ui.PALE))
	_code = Ui.label("", 40, Ui.TIN, true)
	_room_box.add_child(_code)
	r = Ui.row()
	_invite = Ui.field("")
	_invite.editable = false
	r.add_child(_invite)
	var copy := Ui.alt("Copy invite", func(): DisplayServer.clipboard_set(_invite.text))
	r.add_child(copy)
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
	_names = Ui.words("", 18)
	v.add_child(_names)
	_stop = Ui.alt("Leave", func(): boss.leave_net())
	v.add_child(_stop)


func _make_setup() -> void:
	var v := Ui.column(8)
	var b := Ui.alt("Online room service", func(): v.visible = not v.visible)
	_closed.add_child(b)
	v.visible = false
	_closed.add_child(v)
	v.add_child(Ui.words("One of you needs a free room service, once. If you set one up with the first Finfrag on this computer, its address is already here.", 17, Ui.PALE))
	_service = Ui.field("Service address, https://…")
	_service.text = set_up.service
	_service.text_changed.connect(func(s: String): boss.set_service(s))
	v.add_child(_service)
	v.add_child(Ui.words("To make one: create a free Cloudflare account and confirm your email, then open the key page. It should ask for Workers Scripts: Edit and Account Settings: Read. Create the key, copy it and paste it here. It goes only to Cloudflare and is not saved.", 17, Ui.PALE))
	var r := Ui.row()
	r.add_child(Ui.alt("Cloudflare account", func(): OS.shell_open(RoomSetup.SIGN_UP)))
	r.add_child(Ui.alt("Key page", func(): OS.shell_open(RoomSetup.KEY_PAGE)))
	v.add_child(r)
	r = Ui.row()
	_setup_key = Ui.field("Cloudflare key")
	_setup_key.secret = true
	r.add_child(_setup_key)
	_setup_go = Ui.alt("Install", func():
		var k := _setup_key.text.strip_edges()
		_setup_key.text = ""
		boss.install_service(k))
	r.add_child(_setup_go)
	v.add_child(r)
	_setup_msg = Ui.words("", 17, Ui.TIN)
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
				_addresses.text = "No network found yet. Connect to Wi-Fi or turn on Hamachi." if l.is_empty() else "\n".join(l.map(func(a): return "%s: %s:%d" % [a[0], a[1], port]))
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


# ---------- crosshair ----------

func _make_crosshair() -> void:
	var v := _fold("Crosshair")
	var r := Ui.row(14)
	_xh_view.custom_minimum_size = Vector2(112, 84)
	_xh_view.draw.connect(func():
		var s := _xh_view.size
		_xh_view.draw_rect(Rect2(0, 0, s.x, s.y * 0.34), Color("#5fb9c0"))
		_xh_view.draw_rect(Rect2(0, s.y * 0.34, s.x, s.y * 0.28), Color("#8a6a3e"))
		_xh_view.draw_rect(Rect2(0, s.y * 0.62, s.x, s.y * 0.38), Color("#123c45"))
		Hud.draw_crosshair(_xh_view, s / 2, set_up, set_up.xo))
	r.add_child(_xh_view)
	_xh_name = Ui.label("", 20)
	r.add_child(_xh_name)
	v.add_child(r)
	var g := GridContainer.new()
	g.columns = 8
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	for i in Hud.CROSSHAIRS.size():
		var b := Button.new()
		b.custom_minimum_size = Vector2(56, 52)
		b.tooltip_text = Hud.CROSSHAIRS[i].n
		b.pressed.connect(func():
			set_up.xh = i
			boss.option("xh")
			draw_crosshairs())
		b.draw.connect(func(): Hud.draw_crosshair(b, b.size / 2, set_up, 1.0, i, 1.0))
		g.add_child(b)
		_xh_b.append(b)
	v.add_child(g)
	var o := _grid()
	var cell := _cell(o, "Opacity", _slide("xo", 0.1, 1, 0.05, draw_crosshairs))
	_xh_op = cell.get_child(0)
	_cell(o, "Size", _slide("xs", 0.5, 2, 0.1, draw_crosshairs))
	_cell(o, "Colour", _choice(Hud.COLOURS.map(func(c): return c[0]), set_up.xc, func(i):
		set_up.xc = i
		boss.option("xc")
		draw_crosshairs()))
	_cell(o, "Outline", _choice(["On", "Off"], 0 if set_up.xl else 1, func(i):
		set_up.xl = i == 0
		boss.option("xl")
		draw_crosshairs()))
	v.add_child(o)
	draw_crosshairs()


func draw_crosshairs() -> void:
	_xh_view.queue_redraw()
	_xh_name.text = Hud.CROSSHAIRS[set_up.xh].n
	_xh_op.text = "Opacity %d%%" % roundi(set_up.xo * 100)
	for i in _xh_b.size():
		var on := i == set_up.xh
		for k in ["normal", "hover", "pressed"]:
			_xh_b[i].add_theme_stylebox_override(k, Ui.edged(Color("#2a8792"), 6) if on else Ui.box(Ui.SEA if k == "normal" else Color("#15606e")))
		_xh_b[i].queue_redraw()


# ---------- controls, sound and screen ----------

func _make_controls() -> void:
	var v := _fold("Controls")
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 14)
	for k in KEYS:
		g.add_child(Ui.label(k[0], 17, Ui.TIN))
		g.add_child(Ui.words(k[1], 17))
	v.add_child(g)
	v.add_child(Ui.words("For more speed, hold jump and one strafe key and turn the mouse the same way. Fire a torpedo at your feet as you jump to reach high ledges.", 17))


func _make_screen() -> void:
	var v := _fold("Mouse, sound and screen")
	var g := _grid()
	_cell(g, "Mouse speed", _slide("sens", 0.4, 7, 0.1))
	_cell(g, "Field of view", _slide("fov", 75, 125, 1))
	_cell(g, "Volume", _slide("vol", 0, 1, 0.05))
	_cell(g, "Music", _slide("music", 0, 1, 0.05))
	var at := 0
	for i in SIZES.size():
		if is_equal_approx(SIZES[i][1], set_up.res):
			at = i
	_cell(g, "Picture size", _choice(SIZES.map(func(s): return s[0]), at, func(i):
		set_up.res = SIZES[i][1]
		boss.option("res")))
	_cell(g, "CRT screen filter", _choice(["On", "Off"], 0 if set_up.crt else 1, func(i):
		set_up.crt = i == 0
		boss.option("crt")))
	_pick_full = _choice(["Window", "Full screen"], 1 if set_up.full else 0, func(i):
		set_up.full = i == 1
		boss.option("full"))
	_cell(g, "Window", _pick_full)
	v.add_child(g)


func full_changed() -> void:
	_pick_full.selected = 1 if set_up.full else 0


func _process(dt: float) -> void:
	if not visible:
		return
	_look -= dt # names and addresses can change while you wait
	if _look <= 0 and net.role != "":
		_look = 1
		refresh()
