# What you see after a match: the scores, and the vote for what comes next. It is made of the same red words, iron
# frames and smoke as the title screen. The cursor is free here; main.gd sees to that.
class_name EndScreen
extends Control

signal again
signal leave_match
signal voted(i: int, for_mode: bool)

const MODE_KEYS := [KEY_Q, KEY_W, KEY_E, KEY_R]

var game: Match
var net: NetPlay
var audio: Audio
var my_vote = null
var my_mode = null

var _title: Label
var _note: Label
var _table := GridContainer.new()
var _frames := HBoxContainer.new()
var _rows: Array = [] # [word, votes, index, for mode]
var _voting := [] # what the frames were made for
var _bottom := HBoxContainer.new()
var _leave: Button
var _go: Button
var _wait: Label
var _shown_at := 0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	var smoke := ColorRect.new()
	smoke.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	smoke.mouse_filter = MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/menu_smoke.gdshader")
	m.set_shader_parameter("thick", 0.6)
	smoke.material = m
	add_child(smoke)
	_title = Menu._big("", 58, Menu.BLOOD)
	_title.add_theme_constant_override("outline_size", 14)
	_title.add_theme_color_override("font_outline_color", Color("#1a0302"))
	_title.anchor_right = 1
	_title.offset_top = 6
	_title.offset_bottom = 78
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_title)

	var v := Ui.column(10)
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	v.anchor_left = 0.06
	v.anchor_right = 0.94
	v.offset_top = 82
	v.offset_bottom = -76
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(v)
	_note = Ui.label("", 22, Menu.HOT)
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.hide()
	v.add_child(_note)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Menu._iron(Vector2(8, 6)))
	_table.columns = 4
	_table.add_theme_constant_override("h_separation", 0)
	_table.add_theme_constant_override("v_separation", 0)
	p.add_child(_table)
	v.add_child(p)
	_frames.add_theme_constant_override("separation", 26)
	v.add_child(_frames)

	_bottom.anchor_top = 1
	_bottom.anchor_right = 1
	_bottom.anchor_bottom = 1
	_bottom.offset_left = 46
	_bottom.offset_right = -46
	_bottom.offset_top = -72
	_bottom.offset_bottom = -12
	_leave = _word("LEAVE", 40, func(): leave_match.emit())
	_bottom.add_child(_leave)
	_wait = Ui.label("", 24, Menu.BONE)
	_wait.size_flags_horizontal = SIZE_EXPAND_FILL
	_wait.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bottom.add_child(_wait)
	_go = _word("START NOW", 44, func(): again.emit())
	_bottom.add_child(_go)
	add_child(_bottom)
	hide()


# the cursor comes free while some are still firing, so a click in the first moment does nothing
func _word(text: String, size_: int, what: Callable) -> Button:
	var b := Menu.word(text, size_)
	b.focus_mode = FOCUS_NONE
	b.mouse_entered.connect(func(): audio.sfx("tick", null, 0.45, 0.8))
	b.pressed.connect(func():
		if Time.get_ticks_msec() - _shown_at > 500:
			what.call())
	return b


# sheet comes from Hud.sheet()
func open(sheet: Dictionary) -> void:
	my_vote = null
	my_mode = null
	_voting = []
	_shown_at = Time.get_ticks_msec()
	_note.hide()
	_title.text = str(sheet.title).to_upper()
	var wide := Ui.big().get_string_size(_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 58).x
	_title.add_theme_font_size_override("font_size", mini(58, int(58 * 1100 / maxf(1, wide))))
	for c in _table.get_children():
		_table.remove_child(c)
		c.queue_free()
	# with a crowd: the best eight in small letters, and you if you are not among them
	var rows: Array = sheet.rows
	var small := rows.size() > 8
	if rows.size() > 10:
		var mine := rows.filter(func(r): return r[1] and not r in rows.slice(0, 9))
		rows = rows.slice(0, 9) + mine
	for r in rows:
		for i in 4:
			var p := PanelContainer.new()
			p.size_flags_horizontal = SIZE_EXPAND_FILL
			p.add_theme_stylebox_override("panel", Ui.box(Color(1, 0.25, 0.1, 0.24) if r[1] else Color(0, 0, 0, 0), 0, Vector2(16, 0 if small else 1)))
			var l := Ui.label(str(r[0][i]), (14 if r[2] else 15) if small else (17 if r[2] else 20), Menu.ASH if r[2] else (Menu.HOT if r[1] else Menu.BONE))
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if i == 0 else HORIZONTAL_ALIGNMENT_RIGHT
			p.add_child(l)
			_table.add_child(p)
	_go.visible = net.role != "client"
	show()
	update(0)


# a line under the title, such as the egg you won
func tell(s: String) -> void:
	_note.text = s
	_note.show()


# Two frames side by side: where to swim on the left, what to play on the right. Maps have the number keys and modes
# the letters below them. Between the rounds of a race there is no mode to choose.
func _make() -> void:
	for c in _frames.get_children():
		_frames.remove_child(c)
		c.queue_free()
	_rows = []
	var v = game.vote
	var maps := Arenas.list()
	for part in [[v.o, false], [v.mo, true]]:
		if part[0] == null:
			continue
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", Menu._iron(Vector2(16, 8)))
		p.size_flags_horizontal = SIZE_EXPAND_FILL
		p.size_flags_stretch_ratio = 1.0 if part[1] else 1.55
		_frames.add_child(p)
		var box := Ui.column(4)
		p.add_child(box)
		var head := Ui.row(12)
		head.add_child(Menu._big("GAME MODE" if part[1] else "MAP", 28, Menu.HOT))
		var note := Ui.label("No votes: stays the same" if part[1] else "No votes: a random one", 16, Menu.ASH)
		note.size_flags_horizontal = SIZE_EXPAND_FILL
		note.size_flags_vertical = SIZE_SHRINK_END
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		head.add_child(note)
		box.add_child(head)
		var line := ColorRect.new()
		line.color = Menu.EDGE
		line.custom_minimum_size.y = 2
		box.add_child(line)
		var g := GridContainer.new()
		g.columns = 1 if part[1] else (2 if v.mo != null else 3)
		g.add_theme_constant_override("h_separation", 14)
		g.add_theme_constant_override("v_separation", 1)
		g.size_flags_horizontal = SIZE_EXPAND_FILL
		box.add_child(g)
		for i in part[0].size():
			var r := Ui.row(0)
			var key := Ui.label(_key_name(MODE_KEYS[i]) if part[1] else str((i + 1) % 10), 20, Menu.ASH)
			key.custom_minimum_size.x = 18
			r.add_child(key)
			var what: String = Match.MODES[part[0][i]][1] if part[1] else maps[part[0][i]].name
			var b := _word(what.to_upper(), 25, func(): vote_for(i, part[1]))
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.size_flags_horizontal = SIZE_EXPAND_FILL
			b.custom_minimum_size.y = 34
			b.set_meta("name", b.text)
			r.add_child(b)
			var n := Ui.label("", 18, Menu.BONE)
			r.add_child(n)
			g.add_child(r)
			_rows.append([b, n, i, part[1]])


# what the letter keys are called on this keyboard
static func _key_name(k: Key) -> String:
	var here := DisplayServer.keyboard_get_keycode_from_physical(k)
	return OS.get_keycode_string(here if here != KEY_NONE else k)


# i counts from the first map or the first mode
func vote_for(i: int, for_mode: bool) -> void:
	var v = game.vote
	if v == null or not visible:
		return
	var l = v.mo if for_mode else v.o
	if l == null or i < 0 or i >= l.size():
		return
	if for_mode:
		my_mode = l[i]
	else:
		my_vote = l[i]
	voted.emit(l[i], for_mode)


func update(dt: float) -> void:
	if not visible:
		return
	_title.modulate = Color.WHITE.lerp(Color(1.35, 1.1, 1), 0.5 + 0.5 * sin(Time.get_ticks_msec() / 770.0))
	for b in [_leave, _go]:
		Menu.breathe(b, b.is_hovered(), dt)
	var v = game.vote
	if v == null:
		return
	if _voting != [v.o, v.mo]:
		_voting = [v.o, v.mo]
		_make()
	for q in _rows:
		var b: Button = q[0]
		var n: int = v["mc" if q[3] else "c"][q[2]]
		q[1].text = "" if n == 0 else ("1 vote" if n == 1 else "%d votes" % n)
		var mine: bool = v["mo" if q[3] else "o"][q[2]] == (my_mode if q[3] else my_vote)
		b.text = ("> " if mine else "") + str(b.get_meta("name"))
		if not b.has_meta("mine") or b.get_meta("mine") != mine:
			b.set_meta("mine", mine)
			Menu._ink(b, Menu.HOT if mine else Menu.BLOOD)
		Menu.breathe(b, b.is_hovered(), dt)
	_wait.text = "Next %s in %d" % ["match" if v.mo != null else "round", maxi(0, ceili(v.t))]
