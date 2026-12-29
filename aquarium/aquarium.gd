# The Aquarium: the screen with its buttons, and what the mouse does in the tank.
# It saves when you open it, when you close it, after everything that matters and every half minute.
class_name Aquarium
extends Control

signal closed

const TOOLS := [["feed", "Feed"], ["clean", "Clean"], ["egg", "Place egg"], ["shop", "Decorations"], ["wear", "Wardrobe"], ["stocks", "Stocks"], ["fish", "Fish"], ["diary", "Diary"], ["guide", "Guide"]]
const WHY_NOT := "Only a bigger tank would hold more."

var sim: AquaSim
var view := AquaView.new()
var audio: Audio
var path := AquaSim.FILE
var clock := func() -> float: return Time.get_unix_time_from_system()

var _tick := 0.0
var _save_in := 30.0
var _bar := PanelContainer.new()
var _money: Label
var _state: Label
var _clean := ProgressBar.new()
var _tools := PanelContainer.new()
var _tool_b := {}
var _side := PanelContainer.new()
var _side_title: Label
var _side_box: VBoxContainer
var _side_scroll := ScrollContainer.new()
var _open := ""
var _side_was := ""
var _card := PanelContainer.new()
var _card_box: VBoxContainer
var _card_dress: Button
var _card_for := 0
var _toasts := VBoxContainer.new()
var exchange := Exchange.new()
var _title := Label.new()
var _under := Label.new()
var _naming := PanelContainer.new()
var _name: LineEdit
var _name_for := 0
var _flash := ColorRect.new()
var _hint: Label
var _drag := {} # a decoration that is being moved
var _down := Vector2.ZERO
var _moved := false


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	view.ate.connect(_on_ate)
	view.hatched.connect(_on_hatched)
	view.sound = func(n: String, v := 1.0, r := 1.0): audio.sfx(n, null, v, r)
	_make_bar()
	_make_tools()
	_make_side()
	_make_card()
	exchange.dealt.connect(func(got: float):
		audio.sfx("ammo" if got < 0 else "armor", null, 0.8, 1.0 if got < 0 else 1.2)
		save()
		refresh())
	add_child(exchange)
	exchange.hide()
	_make_naming()
	hide()


func _exit_tree() -> void:
	if is_instance_valid(view) and view.get_parent() == null:
		view.crt.free()
		view.free()


# ---------- opening and closing ----------

func open(arena_fish: Array[ArrayMesh], into: Node) -> void:
	sim = AquaSim.load_from(path)
	var now: float = clock.call()
	var gone := now - sim.at if sim.at > 0 else 0.0
	view.arena_fish = arena_fish
	view.sim = sim
	exchange.sim = sim
	var shares := sim.market.worth()
	if view.get_parent() == null:
		into.add_child(view)
	view.show()
	view.cam.make_current()
	view.actors = {}
	view.pellets = []
	view.parts = []
	view.victims = []
	view.birth = {}
	view.picked = 0
	view.carried = {}
	_drag = {}
	sim.catch_up(now)
	show()
	_pick("")
	_look_at(0)
	_naming.hide()
	_title.text = ""
	_under.text = ""
	if sim.fresh:
		sim.fresh = false
		sim.place_egg(0.0)
		_pick("guide")
	elif gone > 15 * AquaData.MINUTE:
		_away(gone)
	var earned := 0.0
	for k in sim.tips:
		earned += sim.tips[k]
	if earned >= 1:
		toast("Your happy fish earned %d doubloons." % int(earned), Ui.TIN, 9)
	if shares > 0 and gone > 15 * AquaData.MINUTE:
		var now_worth := sim.market.worth()
		toast("Your shares went %s from %d to %d doubloons." % ["up" if now_worth >= shares else "down", int(shares), int(now_worth)], Exchange.UP if now_worth >= shares else Exchange.DOWN, 9)
	_pay_day()
	sim.market.headlines.clear()
	sim.tips.clear()
	sim.events.clear()
	for f in sim.fish: # a fish that hatched and was never named, because the game was closed
		if f.get("unnamed", false):
			_ask_name(f)
	save()


func close() -> void:
	if not visible:
		return
	if not view.birth.is_empty() and view.birth.fish.is_empty():
		view.birth = {}
	_finish_naming()
	_let_go()
	sim.catch_up(clock.call())
	save()
	hide()
	view.hide()
	closed.emit()


func save() -> void:
	_save_in = 30
	if not sim.save(path):
		toast("The aquarium could not be saved. Is the disk full?", Ui.RED)


# what happened while nobody was looking
func _away(gone: float) -> void:
	var l := []
	for e in sim.events:
		if e.text != "" and not e.what in ["fight", "better"]:
			l.append(e.text)
	var fights := sim.events.filter(func(e): return e.what == "fight").size()
	if fights:
		l.append("There %s." % ("was a fight" if fights == 1 else "were %d fights" % fights))
	var h := int(gone / 3600)
	toast("You were away for %s." % (("%d days" % (h / 24)) if h >= 48 else ("%d hours" % h if h > 1 else "%d minutes" % int(gone / 60))), Ui.TIN, 9)
	for i in mini(5, l.size()):
		toast(l[i], Ui.CREAM, 9)
	if l.size() > 5:
		toast("And %d more things. See the diary." % (l.size() - 5), Ui.PALE, 9)


# ---------- the parts of the screen ----------

func _panel(p: PanelContainer, c: Color, pad := Vector2(14, 10)) -> void:
	p.add_theme_stylebox_override("panel", Ui.box(c, 10, pad))
	add_child(p)


func _make_bar() -> void:
	_panel(_bar, Color(Ui.DEEP, 0.9))
	_bar.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	_bar.offset_left = 12
	_bar.offset_right = -12
	_bar.offset_top = 10
	var r := Ui.row(18)
	_bar.add_child(r)
	r.add_child(Ui.label("The Aquarium", 26, Ui.TIN, true))
	_money = Ui.label("", 22, Ui.CREAM)
	_money.custom_minimum_size.x = 150
	r.add_child(_money)
	_state = Ui.label("", 18, Ui.PALE)
	_state.size_flags_horizontal = SIZE_EXPAND_FILL
	r.add_child(_state)
	r.add_child(Ui.label("Clean", 18, Ui.PALE))
	_meter(_clean, Ui.TIN)
	_clean.custom_minimum_size = Vector2(130, 12)
	r.add_child(_clean)
	r.add_child(Ui.alt("Close", func(): close()))
	_toasts.set_anchors_and_offsets_preset(PRESET_TOP_LEFT)
	_toasts.offset_left = 20
	_toasts.offset_top = 84
	_toasts.mouse_filter = MOUSE_FILTER_IGNORE
	_toasts.add_theme_constant_override("separation", 5)
	add_child(_toasts)
	for q in [[_title, 46, 0.14, true], [_under, 24, 0.225, false]]:
		var l: Label = q[0]
		l.add_theme_font_override("font", Ui.big() if q[3] else Ui.plain())
		l.add_theme_font_size_override("font_size", q[1])
		l.anchor_right = 1
		l.anchor_top = q[2]
		l.anchor_bottom = q[2]
		l.offset_bottom = 60
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = MOUSE_FILTER_IGNORE
		Ui.shadowed(l)
		add_child(l)


func _meter(b: ProgressBar, c: Color) -> void:
	b.show_percentage = false
	b.max_value = 1
	b.step = 0.001
	b.custom_minimum_size.y = 11
	b.size_flags_vertical = SIZE_SHRINK_CENTER
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.add_theme_stylebox_override("background", Ui.box(Color(0, 0, 0, 0.4), 6, Vector2.ZERO))
	b.add_theme_stylebox_override("fill", Ui.box(c, 6, Vector2.ZERO))


func _make_tools() -> void:
	_panel(_tools, Color(Ui.DEEP, 0.9), Vector2(10, 8))
	_tools.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
	_tools.grow_horizontal = GROW_DIRECTION_BOTH
	_tools.grow_vertical = GROW_DIRECTION_BEGIN
	_tools.offset_bottom = -10
	var r := Ui.row(7)
	_tools.add_child(r)
	for t in TOOLS:
		var b := Ui.alt(t[1], func(): _press(t[0]))
		b.focus_mode = FOCUS_NONE
		r.add_child(b)
		_tool_b[t[0]] = b
	_hint = Ui.shadowed(Ui.label("", 19, Ui.CREAM))
	_hint.anchor_right = 1
	_hint.anchor_top = 1
	_hint.anchor_bottom = 1
	_hint.offset_top = -112
	_hint.offset_bottom = -82
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_hint)


func _make_side() -> void:
	_panel(_side, Color(Ui.DEEP, 0.95))
	_side.anchor_left = 1
	_side.anchor_right = 1
	_side.anchor_bottom = 1
	_side.offset_left = -412
	_side.offset_right = -12
	_side.offset_top = 80
	_side.offset_bottom = -84
	var v := Ui.column(8)
	_side.add_child(v)
	var r := Ui.row()
	_side_title = Ui.label("", 26, Ui.TIN, true)
	_side_title.size_flags_horizontal = SIZE_EXPAND_FILL
	r.add_child(_side_title)
	r.add_child(Ui.alt("Hide", func(): _pick("")))
	v.add_child(r)
	_side_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_side_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(_side_scroll)
	var m := MarginContainer.new()
	m.size_flags_horizontal = SIZE_EXPAND_FILL
	m.add_theme_constant_override("margin_right", 14)
	_side_scroll.add_child(m)
	_side_box = Ui.column(8)
	m.add_child(_side_box)
	_side.hide()


func _make_card() -> void:
	_panel(_card, Color(Ui.DEEP, 0.95), Vector2(16, 12))
	_card.anchor_top = 1
	_card.anchor_bottom = 1
	_card.grow_vertical = GROW_DIRECTION_BEGIN
	_card.offset_left = 12
	_card.offset_right = 372
	_card.custom_minimum_size.x = 360
	_card.offset_bottom = -84
	_card.offset_top = -84
	_card_box = Ui.column(5)
	var v := Ui.column(8)
	v.add_child(_card_box)
	# apart from the rest, which is made anew every second and would swallow a click
	_card_dress = Ui.alt("Dress up", func(): _pick("wear"))
	v.add_child(_card_dress)
	_card.add_child(v)
	_card.hide()


func _make_naming() -> void:
	_flash.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_flash.color = Color(1, 1, 1, 0)
	_flash.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_flash)
	_naming.add_theme_stylebox_override("panel", Ui.edged(Ui.DEEP, 12, Vector2(20, 14), Ui.CREAM, 4))
	_naming.anchor_left = 0.5
	_naming.anchor_right = 0.5
	_naming.anchor_top = 0.8
	_naming.anchor_bottom = 0.8
	_naming.grow_horizontal = GROW_DIRECTION_BOTH
	_naming.custom_minimum_size.x = 440
	var v := Ui.column(8)
	v.add_child(Ui.label("What is its name?", 20, Ui.PALE))
	var r := Ui.row()
	_name = Ui.field("Name", 18)
	_name.text_submitted.connect(func(_s): _finish_naming())
	r.add_child(_name)
	var b := Ui.go("Welcome", _finish_naming, 20)
	b.custom_minimum_size = Vector2(130, 44)
	r.add_child(b)
	v.add_child(r)
	_naming.add_child(v)
	add_child(_naming)
	_naming.hide()


func toast(s: String, c := Ui.CREAM, secs := 5.0) -> void:
	while _toasts.get_child_count() > 6:
		var old := _toasts.get_child(0)
		_toasts.remove_child(old)
		old.queue_free()
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Ui.box(Color(Ui.DEEP, 0.88), 8, Vector2(12, 5)))
	p.mouse_filter = MOUSE_FILTER_IGNORE
	p.size_flags_horizontal = SIZE_SHRINK_BEGIN
	p.add_child(Ui.label(s, 18, c))
	_toasts.add_child(p)
	var t := p.create_tween()
	t.tween_interval(secs)
	t.tween_property(p, "modulate:a", 0.0, 0.5)
	t.tween_callback(p.queue_free)


# ---------- the tools ----------

func _press(id: String) -> void:
	if not view.birth.is_empty():
		return
	audio.sfx("tick", null, 0.6)
	if id == "egg":
		if sim.stored <= 0:
			toast("You have no eggs. Win a match to get one.", Ui.TIN)
		elif sim.room() <= 0:
			toast("The tank is full: %d fish and eggs. %s" % [AquaData.ROOM, WHY_NOT], Ui.TIN)
		else:
			var e := sim.place_egg()
			view.burst(Vector3(e.x, 1, 0.6), 14, Color(0.8, 1, 1), 2, 1.2, 1, 0.12, -2)
			audio.sfx("health")
			toast("The egg can hatch in five minutes. You can close the game while you wait.")
			save()
			refresh()
		return
	_pick("" if _open == id else id)


func _pick(id: String) -> void:
	_let_go()
	_open = id
	view.tool_ = id if id in ["feed", "clean"] else ""
	view.wiping = false
	exchange.visible = id == "stocks"
	_toasts.modulate.a = 0.0 if exchange.visible else 1.0 # they would cover the list
	if exchange.visible:
		_look_at(0)
		exchange.refresh()
	_side.visible = id in ["shop", "wear", "fish", "diary", "guide"]
	if view.tool_ != "":
		_look_at(0)
	if id == "feed":
		view.shaker.p = Vector3(clampf(view.pointer.x, -7, 7), 11, 0)
		view.shaker.v = Vector3.ZERO
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if view.tool_ != "" else Input.MOUSE_MODE_VISIBLE
	for k in _tool_b:
		var on: bool = k == id
		Ui.paint(_tool_b[k], Ui.TIN if on else Ui.SEA, Ui.TIN if on else Color("#15606e"), Ui.INK if on else Ui.CREAM)
	if _side.visible:
		_fill_side()
	refresh()


func refresh() -> void:
	_money.text = "%d doubloons" % int(sim.coins)
	var alive := sim.living().size()
	var s := "%d fish" % alive
	if not sim.eggs.is_empty():
		var next := 1e9
		var ready := 0
		for e in sim.eggs:
			if e.left <= 0:
				ready += 1
			else:
				next = minf(next, e.left)
		s += ", %d %s" % [sim.eggs.size(), "egg" if sim.eggs.size() == 1 else "eggs"]
		if ready:
			s += ". Click the glowing egg to hatch it"
		elif next < 1e9:
			s += ". Next one ready in %d:%02d" % [int(next) / 60, int(next) % 60]
	_state.text = s
	_clean.value = 1 - sim.dirt()
	_clean.add_theme_stylebox_override("fill", Ui.box(Color("#5dd39e") if sim.dirt() < 0.35 else (Ui.TIN if sim.dirt() < 0.7 else Ui.RED), 6, Vector2.ZERO))
	_tool_b.egg.text = "Place egg (%d)" % sim.stored
	_tool_b.egg.disabled = sim.stored <= 0
	var h := ""
	if view.tool_ == "feed":
		h = "Shake the tin with the mouse, or click to tap it. Every pellet a fish eats earns doubloons."
	elif view.tool_ == "clean":
		h = "Hold the button and scrub the green off the glass. Wipe over the droppings as well."
	elif not view.carried.is_empty():
		h = "Click to put it down. Right click to put it away."
	elif not _drag.is_empty() and _moved:
		h = "Let go to put it down"
	_hint.text = h
	if _card.visible and _card_for and not sim.by_id(_card_for).get("dead", _card_box.get_child_count() == 0):
		_fill_card()


func _fill_side() -> void:
	var where := _side_scroll.scroll_vertical if _side_was == _open else 0
	_side_was = _open
	_scroll_to.call_deferred(where)
	for c in _side_box.get_children():
		_side_box.remove_child(c)
		c.queue_free()
	_side_title.text = {"shop": "Decorations", "wear": "Wardrobe", "fish": "Your fish", "diary": "Diary", "guide": "Guide"}[_open]
	match _open:
		"shop": _shop()
		"wear": _clothes()
		"fish": _list()
		"diary": _diary()
		"guide": _guide()


# the list is as long as before only after a frame
func _scroll_to(y: int) -> void:
	await get_tree().process_frame
	_side_scroll.scroll_vertical = y


func _line(s: String, size_ := 17, c := Ui.CREAM) -> Label:
	var l := Ui.words(s, size_, c)
	_side_box.add_child(l)
	return l


func _shop() -> void:
	_line("Drag things in the tank to move them. Right click puts them away.", 16, Ui.PALE)
	for d in AquaData.DECOR:
		var have := int(sim.owned.get(d.id, 0))
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", Ui.box(Color(Ui.SEA, 0.55), 8, Vector2(12, 8)))
		var r := Ui.row(10)
		var v := Ui.column(0)
		v.add_child(Ui.words(d.name, 20))
		v.add_child(Ui.words(d.bio + ("  Hides small fish." if d.hide >= 0.12 else ""), 15, Ui.PALE))
		r.add_child(v)
		if have:
			r.add_child(Ui.alt("Place (%d)" % have, func(): _carry(d.id)))
		var b := Ui.alt("Buy  %d" % d.cost, func(): _buy(d.id))
		b.disabled = floorf(sim.coins) < d.cost
		r.add_child(b)
		p.add_child(r)
		_side_box.add_child(p)


# hats, glasses and trails for the fish on the card
func _clothes() -> void:
	var f := sim.by_id(_card_for)
	if f.is_empty() or f.dead:
		_line("Who wants something nice?" if not sim.living().is_empty() else "Nobody is here to dress up yet.", 18)
		for q in sim.living():
			_side_box.add_child(Ui.alt(q.name, func():
				_look_at(q.id)
				_fill_side()))
		return
	_line("For %s" % f.name, 20, Ui.TIN)
	_line("Buy it once and every fish can wear it, your fighters too: Main menu, Your fish, Dress up.", 16, Ui.PALE)
	for k in Wardrobe.KINDS:
		_line(k[1], 20, Ui.TIN)
		for i in Wardrobe.ITEMS[k[0]]:
			var p := PanelContainer.new()
			var on: bool = f[k[0]] == i.id
			p.add_theme_stylebox_override("panel", Ui.box(Color(Ui.SEA, 0.95 if on else 0.55), 8, Vector2(12, 8)))
			var r := Ui.row(10)
			var v := Ui.column(0)
			v.add_child(Ui.words(i.name, 20))
			v.add_child(Ui.words(i.bio, 15, Ui.PALE))
			r.add_child(v)
			if sim.owns(k[0], i.id):
				r.add_child(Ui.alt("Take off" if on else "Put on", func(): _wear(k[0], "" if on else i.id)))
			else:
				var b := Ui.alt("Buy  %d" % i.cost, func():
					if sim.buy_wear(k[0], i.id):
						audio.sfx("mega" if i.cost >= 1000 else "armor", null, 0.8)
						_wear(k[0], i.id))
				b.disabled = floorf(sim.coins) < i.cost
				r.add_child(b)
			p.add_child(r)
			_side_box.add_child(p)


func _wear(kind: String, id: String) -> void:
	var f := sim.by_id(_card_for)
	if f.is_empty():
		return
	f[kind] = id
	audio.sfx("tick", null, 0.7)
	view.burst(view.actor(f).p + Vector3(0, 0.3, 0.3), 10, Color(0.85, 1, 1), 1.4, 0.8, 1, 0.09, -1)
	save()
	refresh()
	_fill_side()


func _buy(id: String) -> void:
	if sim.buy(id):
		audio.sfx("mega" if AquaData.decor(id).cost >= 500 else "armor", null, 0.8)
		save()
		_carry(id)


func _carry(id: String) -> void:
	if sim.decor.size() >= AquaData.MOST_DECOR:
		toast("There is no room for more decorations.", Ui.TIN)
		_fill_side()
		return
	_pick("")
	view.carried = {"id": id, "x": 0.0, "z": 0.0, "flip": false}
	refresh()


func _list() -> void:
	if sim.living().is_empty():
		_line("Nobody yet. Eggs take five minutes.")
	for f in sim.fish:
		var r := Ui.row(8)
		var b := Ui.alt(f.name, func(): _look_at(f.id))
		b.custom_minimum_size.x = 130
		b.clip_text = true
		r.add_child(b)
		var v := Ui.column(3)
		v.add_child(Ui.words(AquaData.full_name(f.sp, f.var) + (", dead" if f.dead else ""), 16, Color(AquaData.RARITY_COLOURS[AquaData.species(f.sp).rare])))
		if not f.dead:
			var m := ProgressBar.new()
			_meter(m, _mood_colour(f.happy))
			m.value = f.happy / 100
			v.add_child(m)
		r.add_child(v)
		_side_box.add_child(r)
	_line("Found so far: %d of %d kinds" % [sim.seen.size(), AquaData.SPECIES.size()], 20, Ui.TIN)
	for s in AquaData.SPECIES:
		var got = sim.seen.get(s.id)
		if got == null:
			_line("???  (%s)" % str(AquaData.RARITY[s.rare]).to_lower(), 16, Ui.PALE)
		else:
			var also := []
			for q in got:
				if q != "":
					also.append(str(AquaData.VARIANT_NAMES[q]).to_lower())
			_line(s.name + (", also " + " and ".join(also) if not also.is_empty() else ""), 17, Color(AquaData.RARITY_COLOURS[s.rare]))
	if not sim.lost.is_empty():
		_line("Remembered", 20, Ui.TIN)
		for q in sim.lost.slice(0, 20):
			_line("%s, %s, %s" % [q.name, AquaData.full_name(q.sp, q.var).to_lower(), q.why], 16, Ui.PALE)


func _diary() -> void:
	if sim.diary.is_empty():
		_line("Nothing has happened yet.")
	for q in sim.diary:
		_line("%s: %s" % [_ago(sim.at - q[0]), q[1]], 16)


func _ago(s: float) -> String:
	if s < 60:
		return "Just now"
	if s < 3600:
		return "%d min ago" % int(s / 60)
	if s < 172800:
		return "%d h ago" % int(s / 3600)
	return "%d days ago" % int(s / 86400)


func _guide() -> void:
	for q in [
		["Eggs", "You start with one and win another with every match you win. An egg needs five minutes. When it glows, click it."],
		["What can hatch", "Six common fish (%.1f%% together), three ultra rare ones (%.0f%%) and one mythic (%.1f%%). On top of that a fish can turn out ghost (%.0f%%), reverse (%.1f%%) or holographic (%.1f%%). Most are plain." % [AquaData.ODDS[0], AquaData.ODDS[1], AquaData.ODDS[2], AquaData.VARIANT_ODDS.ghost, AquaData.VARIANT_ODDS.reverse, AquaData.VARIANT_ODDS.holo]],
		["Food", "Fish are hungry again after a day and starving after two. A fish that is not hungry is fully grown after about an hour. Food that nobody eats rots."],
		["Doubloons", "Every happy fish earns some every ten minutes, also while the game is closed. Every pellet a hungry fish eats pays as well. Big, rare and special fish bring in the most."],
		["Wardrobe", "Hats, glasses and trails. Click a fish, then Dress up. You buy a thing once and all of your fish can wear it, in the tank and in the arena."],
		["Stocks", "Buy shares of eight companies for doubloons and sell them for more, or for less. Prices never stop moving, also while the game is closed. Headlines move them most, but about one in four turns out to be wrong. Some companies pay their owners every six hours. The broker keeps 1% of every deal."],
		["Cleaning", "Fish make droppings and the glass turns green. In a dirty tank they get unhappy, then ill."],
		["Friends and enemies", "Some kinds like each other and some cannot stand each other, and every two fish also have their own chemistry. Enemies fight. Click a fish to see how it gets along."],
		["Couples", "Two grown fish who like each other enough bond for life. If they are happy they lay eggs of their own."],
		["Little ones", "Enemies of the parents may eat small children. Decorations to hide in help."],
		["Loss", "Neglected fish die after about four days. A partner left behind mourns for a day."],
		["While you are away", "Time in the tank goes on when the game is closed. It saves by itself."],
	]:
		_line(q[0], 20, Ui.TIN)
		_line(q[1], 17)


# ---------- one fish ----------

func _mood_colour(h: float) -> Color:
	return Color("#5dd39e") if h >= 60 else (Ui.TIN if h >= 30 else Color("#ff6a5c"))


func _look_at(id: int) -> void:
	_card_for = id
	view.picked = id
	_card.visible = id != 0
	if id:
		_fill_card()


func _fill_card() -> void:
	var f := sim.by_id(_card_for)
	if f.is_empty():
		_look_at(0)
		return
	if _card_box.get_child_count() and get_viewport().gui_get_focus_owner() is LineEdit and _card.is_ancestor_of(get_viewport().gui_get_focus_owner()):
		return # somebody is typing a new name
	for c in _card_box.get_children():
		_card_box.remove_child(c)
		c.queue_free()
	_card_dress.visible = not f.dead
	var kind := AquaData.species(f.sp)
	var n := Ui.field("Name", 18)
	n.text = f.name
	n.add_theme_font_size_override("font_size", 24)
	n.text_submitted.connect(func(_s): n.release_focus())
	n.focus_exited.connect(func():
		var s := n.text.strip_edges()
		if s != "" and s != f.name:
			f.name = s
			save())
	_card_box.add_child(n)
	_card_box.add_child(Ui.words("%s, %s" % [AquaData.full_name(f.sp, f.var), str(AquaData.RARITY[kind.rare]).to_lower()], 18, Color(AquaData.RARITY_COLOURS[kind.rare])))
	if f.dead:
		_card_box.add_child(Ui.words("%s %s." % [f.name, f.why], 18))
		_card_box.add_child(Ui.alt("Say goodbye", func(): _goodbye(f)))
		_fit_card()
		return
	_card_box.add_child(Ui.words(kind.bio, 16, Ui.PALE))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12)
	for q in [["Happy", f.happy / 100, _mood_colour(f.happy)], ["Fed", f.full, _mood_colour(f.full * 130)], ["Health", f.health / 100, _mood_colour(f.health)], ["Size", 0.15 + 0.85 * f.grow, Ui.PALE]]:
		g.add_child(Ui.label(q[0], 17))
		var m := ProgressBar.new()
		_meter(m, q[2])
		m.value = q[1]
		g.add_child(m)
	_card_box.add_child(g)
	var fed: float = sim.at - f.fed
	var s := "Last fed %s. " % _ago(fed).to_lower()
	s += "Fully grown." if f.grow >= 1 else ("Too hungry to grow." if f.full <= 0.2 else "Grown in about %d min." % maxi(1, ceili((1 - f.grow) * AquaData.GROW / 60)))
	s += (" Earns %.1f doubloons every ten minutes." % sim.earns(f)) if f.happy >= AquaData.HAPPY else " Not happy enough to earn doubloons."
	if f.grief > 0:
		s += " Mourning %s." % f.lost
	_card_box.add_child(Ui.words(s, 16, Ui.PALE))
	var others := sim.living().filter(func(o): return o.id != f.id)
	others.sort_custom(func(a, b): return absf(sim.bond(f, a).s) > absf(sim.bond(f, b).s))
	for o in others.slice(0, 5):
		var how := sim.feels(f, o)
		var c := Ui.PALE
		if how in ["partner", "best friends", "friends", "family"]:
			c = Color("#ff9fc0") if how == "partner" else Color("#5dd39e")
		elif how in ["enemies", "sworn enemies", "family feud", "do not get along"]:
			c = Color("#ff6a5c")
		_card_box.add_child(Ui.words("%s: %s" % [o.name, how], 16, c))
	_fit_card()


# lines that wrap have to know their width before the card can know its height
func _fit_card() -> void:
	for l in _card_box.get_children():
		if l is Label:
			l.custom_minimum_size.x = 326
	_card.reset_size.call_deferred()


func _goodbye(f: Dictionary) -> void:
	view.burst(view.actor(f).p, 20, Color(0.8, 1, 1), 2, 2, 1, 0.14, -2)
	audio.sfx("tele", null, 0.6, 0.7)
	sim.bury(f)
	view.actors.erase(f.id)
	_look_at(0)
	save()
	if _side.visible:
		_fill_side()


# ---------- eating and hatching ----------

func _on_ate(_f: Dictionary, pay: float, at: Vector3) -> void:
	audio.sfx("pop", null, 0.45, randf_range(0.7, 0.9))
	view.burst(at, 3, Color(0.85, 0.5, 0.25), 0.8, 0.5, 2, 0.05)
	if pay > 0:
		view.part(at + Vector3(0, 0.3, 0.3), Vector3(0, 1.2, 0), 0.1 + minf(0.12, pay * 0.012), Ui.TIN, 0.9, 4)
	refresh()


func _start_hatching(e: Dictionary) -> void:
	_pick("")
	_look_at(0)
	view.start_show(e)
	_bar.hide()
	_tools.hide()
	_toasts.hide()
	_hint.hide()


func _on_hatched(f: Dictionary) -> void:
	var kind: int = AquaData.species(f.sp).rare
	var c := Color(AquaData.RARITY_COLOURS[kind])
	_title.text = AquaData.full_name(f.sp, f.var) + "!"
	_title.add_theme_color_override("font_color", c)
	_under.text = AquaData.RARITY[kind] + (", with a special look" if f.var != "" else "")
	_title.pivot_offset = _title.size / 2
	_title.scale = Vector2.ONE * 0.3
	create_tween().tween_property(_title, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	f["unnamed"] = true
	sim.events.clear()
	save()
	get_tree().create_timer(1.1).timeout.connect(func():
		if visible and _name_for == 0 and sim.fish.has(f):
			_ask_name(f))


func _ask_name(f: Dictionary) -> void:
	_name_for = f.id
	_name.text = f.name
	_naming.show()
	_name.grab_focus()
	_name.select_all()


func _finish_naming() -> void:
	if _name_for == 0:
		return
	var f := sim.by_id(_name_for)
	_name_for = 0
	if not f.is_empty():
		var s := _name.text.strip_edges()
		if s != "":
			f.name = s
		f.erase("unnamed")
	_name.release_focus()
	_naming.hide()
	_title.text = ""
	_under.text = ""
	view.end_show()
	for p in [_bar, _tools, _toasts, _hint]:
		p.show()
	audio.sfx("health", null, 0.8)
	save()
	refresh()


# ---------- the mouse ----------

func _gui_input(ev: InputEvent) -> void:
	if not view.birth.is_empty():
		return
	if ev is InputEventMouse:
		view.pointer = view.world_at(ev.position, 3.3 if view.tool_ == "clean" else 0.0)
	if ev is InputEventMouseMotion:
		if not view.carried.is_empty():
			_put(view.carried, ev.position)
		elif not _drag.is_empty() and (_moved or ev.position.distance_to(_down) > 8):
			_moved = true
			_put(_drag, ev.position)
			_hint.text = "Let go to put it down"
	elif ev is InputEventMouseButton:
		if ev.button_index == MOUSE_BUTTON_LEFT:
			_click(ev.position, ev.pressed)
		elif ev.button_index == MOUSE_BUTTON_RIGHT and ev.pressed:
			_put_away(ev.position)


func _put(d: Dictionary, at: Vector2) -> void:
	var g := view.ground_at(at)
	var w: float = AquaData.decor(d.id).wide
	d.x = clampf(g.x, -8.2 + w, 8.2 - w)
	d.z = clampf(g.z, -1.9, 0.5 if w > 1 else 1.7)


func _click(at: Vector2, down: bool) -> void:
	if get_viewport().gui_get_focus_owner() != null and down:
		get_viewport().gui_get_focus_owner().release_focus()
	if view.tool_ == "feed":
		if down:
			view.tap()
		return
	if view.tool_ == "clean":
		view.wiping = down
		if not down:
			save()
			refresh()
		return
	if not down:
		if not _drag.is_empty():
			if _moved:
				audio.sfx("land", null, 0.5)
				save()
			_drag = {}
			_moved = false
			refresh()
		return
	if not view.carried.is_empty():
		_put(view.carried, at)
		var d := sim.set_down(view.carried.id, view.carried.x, view.carried.z)
		view.carried = {}
		if not d.is_empty():
			audio.sfx("land")
			view.burst(Vector3(d.x, 0.4, d.z), 14, Color(0.85, 0.75, 0.5), 1.8, 0.9, 2, 0.16)
			save()
		_pick("shop")
		return
	var e := view.egg_at(at)
	if not e.is_empty():
		if e.left <= 0:
			_start_hatching(e)
		else:
			toast("It needs %d:%02d more." % [int(e.left) / 60, int(e.left) % 60])
		return
	var f := view.fish_at(at)
	if not f.is_empty():
		audio.sfx("tick", null, 0.6)
		_look_at(f.id)
		if _open == "wear":
			_fill_side()
		return
	_look_at(0)
	_drag = view.decor_at(at)
	_down = at
	_moved = false


func _put_away(at: Vector2) -> void:
	if view.tool_ != "":
		_pick("")
	elif not view.carried.is_empty():
		view.carried = {}
		_pick("shop")
	else:
		var d := view.decor_at(at)
		if not d.is_empty():
			sim.pick_up(d)
			audio.sfx("ammo", null, 0.7)
			toast("%s is in your decorations." % AquaData.decor(d.id).name)
			save()
			if _open == "shop":
				_fill_side()


func _let_go() -> void:
	view.carried = {}
	_drag = {}
	_moved = false


# Esc goes back one step at a time
func back() -> void:
	if _name_for:
		_finish_naming()
	elif not view.birth.is_empty():
		return
	elif _open != "" or not view.carried.is_empty():
		_pick("")
	elif _card.visible:
		_look_at(0)
	else:
		close()


# ---------- every frame ----------

func tick(dt: float) -> void:
	_tick += dt
	_save_in -= dt
	if _tick >= 1:
		_tick = 0
		if view.birth.is_empty():
			sim.catch_up(clock.call())
			_react()
			refresh()
	if _save_in <= 0:
		save()
	view.advance(dt)
	view.draw(dt)
	_flash.color.a = view.flash
	# the cursor comes back over the buttons
	if view.tool_ != "":
		var over := get_viewport().gui_get_hovered_control()
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if over == self else Input.MOUSE_MODE_VISIBLE


func _pay_day() -> void:
	if sim.market.dividends >= 0.05:
		toast("Dividends: %.1f doubloons." % sim.market.dividends, Ui.TIN, 7)
	sim.market.dividends = 0.0


# the tank acts out what the simulation has decided
func _react() -> void:
	exchange.refresh()
	for q in sim.market.headlines:
		if sim.market.shares.has(q[0]) or exchange.visible:
			audio.sfx("medal", null, 0.5, 1.3)
			toast("News: %s." % q[1], Ui.TIN, 8)
	sim.market.headlines.clear()
	_pay_day()
	for id in sim.tips:
		var f := sim.by_id(id)
		if f.is_empty():
			continue
		var p: Vector3 = view.actor(f).p
		for i in mini(8, 1 + int(sim.tips[id])):
			view.part(p + Vector3(randf_range(-0.3, 0.3), 0.3, 0.4), Vector3(randf_range(-0.8, 0.8), randf_range(1.4, 2.4), 0), 0.15, Color(1, 0.76, 0.16), 1.6, 8, 0.6)
		audio.sfx("ammo", null, 0.4, 1.5)
	sim.tips.clear()
	for e in sim.events:
		if e.text != "":
			toast(e.text, {"bond": Color("#ff9fc0"), "egg": Ui.TIN, "ready": Ui.TIN, "eaten": Color("#ff6a5c"), "death": Color("#ff6a5c")}.get(e.what, Ui.CREAM), 7)
		match e.what:
			"fight":
				view.act("fight", e.a, e.b)
				audio.sfx("hurt", null, 0.5)
			"bond", "egg":
				view.act("love", e.a, e.b, 5)
				audio.sfx("health", null, 0.8)
			"eaten":
				view.eaten(e.a, e.b)
			"ready":
				audio.sfx("medal", null, 0.7)
			"death":
				audio.sfx("end", null, 0.5, 0.7)
			"poop":
				var m := view.actor(e.a)
				if e.extra < sim.poops.size():
					sim.poops[e.extra] = [clampf(m.p.x, -7.4, 7.4), clampf(m.p.z, -1.8, 1.8)]
				view.part(m.p, Vector3(0, -0.7, 0), 0.07, Color(0.45, 0.3, 0.15), 2.5, 2, 0.8)
	if sim.events.any(func(e): return e.what in ["bond", "egg", "eaten", "ready", "death", "grown"]):
		save()
	sim.events.clear()
