# The screen of The Fish Exchange: the companies on the left, one of them with its chart on the right, news below.
class_name Exchange
extends PanelContainer

signal dealt(gain: float) # after every deal: what came in, or below zero what was spent

const UP := Color("#5dd39e")
const DOWN := Color("#ff6a5c")
const SPANS := [["1 hour", 120, 30.0], ["1 day", 288, 300.0], ["1 week", 168, 3600.0]]

var sim: AquaSim
var picked := 0
var span := 1

var _tape := Tape.new()
var _sums: Label
var _rows: Array = [] # [button, price, change, how many, small chart]
var _name: Label
var _about: Label
var _price: Label
var _change: Label
var _own: Label
var _span_b: Array = []
var _chart := Chart.new()
var _deals := {} # n, or "max" / "all": button
var _news: VBoxContainer
var _news_was := -1


# prices drawn as a line
class Chart extends Control:
	var line: Array = []
	var small := false
	var bought := 0.0 # what you paid for a share
	var secs := 300.0 # between two points
	var mouse := -1.0

	func _ready() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE if small else MOUSE_FILTER_PASS
		mouse_exited.connect(func():
			mouse = -1
			queue_redraw())

	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseMotion:
			mouse = ev.position.x
			queue_redraw()

	func _draw() -> void:
		if line.size() < 2 or size.x < 10:
			return
		var low: float = line.min()
		var high: float = line.max()
		if bought > 0 and not small and bought > low * 0.7 and bought < high * 1.4:
			low = minf(low, bought)
			high = maxf(high, bought)
		var gap := maxf((high - low) * 0.08, high * 0.002)
		low -= gap
		high += gap
		var right := 0.0 if small else 62.0
		var under := 0.0 if small else 24.0
		var w := size.x - right
		var h := size.y - under
		var y := func(v: float) -> float: return h * (1 - (v - low) / (high - low))
		var c := UP if line[-1] >= line[0] else DOWN
		var f := Ui.plain()
		if not small:
			draw_rect(Rect2(0, 0, w, h), Color(0, 0, 0, 0.28))
			for i in 5:
				var v: float = lerpf(low, high, (i + 0.5) / 5)
				draw_line(Vector2(0, y.call(v)), Vector2(w, y.call(v)), Color(1, 1, 1, 0.08), 1)
				draw_string(f, Vector2(w + 8, y.call(v) + 5), Exchange.money(v), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Ui.PALE)
			for i in 4:
				var ago: float = secs * (line.size() - 1) * (1 - i / 4.0)
				draw_string(f, Vector2(w * i / 4.0 + 4, size.y - 5), "%d min ago" % roundi(ago / 60) if ago < 5400 else ("%d h ago" % roundi(ago / 3600) if ago < 130000 else "%d days ago" % roundi(ago / 86400)), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Ui.PALE)
			draw_string(f, Vector2(w - 34, size.y - 5), "now", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Ui.PALE)
		var p := PackedVector2Array()
		for i in line.size():
			p.append(Vector2(w * i / (line.size() - 1.0), y.call(line[i])))
		if not small:
			for i in p.size() - 1: # a soft light under the line
				draw_colored_polygon(PackedVector2Array([p[i], p[i + 1], Vector2(p[i + 1].x + 0.01, h + 0.01), Vector2(p[i].x, h + 0.01)]), Color(c, 0.13))
			if bought > 0 and bought > low and bought < high:
				draw_dashed_line(Vector2(0, y.call(bought)), Vector2(w, y.call(bought)), Ui.TIN, 1.5, 7)
				draw_string(f, Vector2(6, y.call(bought) - 5), "you paid %s" % Exchange.money(bought), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Ui.TIN)
		draw_polyline(p, c, 1.5 if small else 2.5, true)
		if small:
			return
		draw_circle(p[-1], 4.5, c)
		if mouse >= 0 and mouse <= w:
			var i := clampi(roundi(mouse / w * (line.size() - 1)), 0, line.size() - 1)
			draw_line(Vector2(p[i].x, 0), Vector2(p[i].x, h), Color(1, 1, 1, 0.35), 1)
			draw_circle(p[i], 4, Ui.CREAM)
			var s := Exchange.money(line[i])
			var tw := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
			var at := Vector2(clampf(p[i].x + 10, 0, w - tw - 14), 8)
			draw_rect(Rect2(at, Vector2(tw + 14, 27)), Ui.INK)
			draw_string(f, at + Vector2(7, 20), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Ui.CREAM)


# prices running past along the top
class Tape extends Control:
	var words: Array = [] # [text, colour]
	var at := 0.0

	func _ready() -> void:
		clip_contents = true
		custom_minimum_size.y = 28
		size_flags_horizontal = SIZE_EXPAND_FILL
		mouse_filter = MOUSE_FILTER_IGNORE

	func _process(dt: float) -> void:
		if is_visible_in_tree():
			at += dt * 45
			queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.4))
		if words.is_empty():
			return
		var f := Ui.plain()
		var wide := 0.0
		for w in words:
			wide += f.get_string_size(w[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + (28 if w[2] else 8)
		var x := -fposmod(at, wide)
		while x < size.x:
			for w in words:
				draw_string(f, Vector2(x, 20), w[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, w[1])
				x += f.get_string_size(w[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + (28 if w[2] else 8)


static func money(v: float) -> String:
	return "%.2f" % v if v < 1000 else "%.0f" % v


static func per_cent(v: float) -> String:
	return "%+.1f%%" % (v * 100)


func _ready() -> void:
	add_theme_stylebox_override("panel", Ui.box(Color(Ui.DEEP, 0.97), 10, Vector2(16, 12)))
	anchor_left = 0.03
	anchor_right = 0.97
	anchor_bottom = 1
	offset_top = 78
	offset_bottom = -82
	mouse_filter = MOUSE_FILTER_STOP
	var v := Ui.column(8)
	add_child(v)
	var head := Ui.row(16)
	head.add_child(Ui.label("The Fish Exchange", 26, Ui.TIN, true))
	_sums = Ui.label("", 19, Ui.CREAM)
	_sums.size_flags_horizontal = SIZE_EXPAND_FILL
	_sums.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	head.add_child(_sums)
	v.add_child(head)
	v.add_child(_tape)
	var both := Ui.row(16)
	both.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(both)
	both.add_child(_make_list())
	both.add_child(_make_one())


func _make_list() -> Control:
	var v := Ui.column(4)
	v.size_flags_stretch_ratio = 0.72
	for i in Market.FIRMS.size():
		var f: Dictionary = Market.FIRMS[i]
		var b := Button.new()
		b.focus_mode = FOCUS_NONE
		b.custom_minimum_size.y = 44
		b.size_flags_vertical = SIZE_EXPAND_FILL
		b.pressed.connect(func(): choose(i))
		var r := Ui.row(8)
		r.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		r.offset_left = 10
		r.offset_right = -10
		r.mouse_filter = MOUSE_FILTER_IGNORE
		var n := Ui.column(-3)
		n.alignment = BoxContainer.ALIGNMENT_CENTER
		n.mouse_filter = MOUSE_FILTER_IGNORE
		n.add_child(Ui.label(f.name, 19, Color(f.col)))
		var own := Ui.label("", 14, Ui.PALE)
		n.add_child(own)
		r.add_child(n)
		var c := Chart.new()
		c.small = true
		c.custom_minimum_size = Vector2(84, 26)
		c.size_flags_vertical = SIZE_SHRINK_CENTER
		r.add_child(c)
		var p := Ui.label("", 20)
		var m := Ui.label("", 17)
		for q in [[p, 66], [m, 66]]:
			q[0].custom_minimum_size.x = q[1]
			q[0].horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			q[0].size_flags_vertical = SIZE_SHRINK_CENTER
			r.add_child(q[0])
		b.add_child(r)
		v.add_child(b)
		_rows.append([b, p, m, own, c])
	return v


func _make_one() -> Control:
	var v := Ui.column(6)
	var r := Ui.row(12)
	_name = Ui.label("", 28, Ui.CREAM, true)
	r.add_child(_name)
	_price = Ui.label("", 28, Ui.CREAM)
	_price.size_flags_horizontal = SIZE_EXPAND_FILL
	_price.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	r.add_child(_price)
	_change = Ui.label("", 20)
	r.add_child(_change)
	v.add_child(r)
	var r2 := Ui.row(6)
	_about = Ui.words("", 17, Ui.PALE)
	r2.add_child(_about)
	for i in SPANS.size():
		var b := Ui.alt(SPANS[i][0], func():
			span = i
			refresh())
		b.focus_mode = FOCUS_NONE
		b.custom_minimum_size.y = 34
		b.size_flags_vertical = SIZE_SHRINK_BEGIN
		_span_b.append(b)
		r2.add_child(b)
	v.add_child(r2)
	_chart.size_flags_vertical = SIZE_EXPAND_FILL
	_chart.size_flags_horizontal = SIZE_EXPAND_FILL
	_chart.custom_minimum_size.y = 130
	v.add_child(_chart)
	_own = Ui.words("", 18)
	v.add_child(_own)
	var r3 := Ui.row(6)
	for q in [[1, "Buy 1"], [10, "Buy 10"], ["max", "Buy most"], [-1, "Sell 1"], [-10, "Sell 10"], ["all", "Sell all"]]:
		var b := Ui.alt(q[1], func(): _deal(q[0]))
		b.focus_mode = FOCUS_NONE
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		var buys: bool = q[0] is int and q[0] > 0 or q[0] is String and q[0] == "max"
		Ui.paint(b, Color("#1d6b4c") if buys else Color("#7c2f2b"), Color("#28916a") if buys else Color("#a5403a"))
		r3.add_child(b)
		_deals[q[0]] = b
	v.add_child(r3)
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.custom_minimum_size.y = 96
	_news = Ui.column(1)
	s.add_child(_news)
	v.add_child(s)
	return v


func choose(i: int) -> void:
	picked = i
	_news_was = -1
	refresh()


func _deal(n) -> void:
	var m := sim.market
	var i := picked
	var k: int
	if n is String:
		k = m.most(i, sim.coins) if n == "max" else -m.have(i)
	else:
		k = n if n > 0 else -mini(-n, m.have(i)) # "Sell 10" with seven left sells those
	var got := sim.trade(i, k)
	if got != 0:
		dealt.emit(got)
	refresh()


func refresh() -> void:
	if sim == null or not visible:
		return
	var m := sim.market
	_sums.text = "%d doubloons   |   Your shares %d   |   All companies %d" % [int(sim.coins), int(m.worth()), roundi(m.index())]
	_tape.words = []
	for i in Market.FIRMS.size():
		var d := m.moved(i)
		var c := UP if d >= 0 else DOWN
		_tape.words.append(["%s %s" % [Market.FIRMS[i].id, money(m.price(i))], Ui.CREAM, false])
		_tape.words.append([per_cent(d), c, true])
		var q: Array = _rows[i]
		var on := i == picked
		if q[0].get_meta("on", false) != on or not q[0].has_theme_stylebox_override("normal"):
			q[0].set_meta("on", on)
			Ui.paint(q[0], Color("#15606e") if on else Color(Ui.SEA, 0.45), Color("#15606e"))
		q[1].text = money(m.price(i))
		q[2].text = per_cent(d)
		q[2].add_theme_color_override("font_color", c)
		q[3].text = "%d shares" % m.have(i) if m.have(i) else Market.FIRMS[i].risk
		q[3].add_theme_color_override("font_color", Ui.TIN if m.have(i) else Ui.PALE)
		q[4].line = m.last_day[i] + [m.price(i)]
		q[4].queue_redraw()
	_draw_one()


func _draw_one() -> void:
	var m := sim.market
	var i := picked
	var f: Dictionary = Market.FIRMS[i]
	var n := m.have(i)
	_name.text = f.name
	_name.add_theme_color_override("font_color", Color(f.col))
	_price.text = money(m.price(i))
	_change.text = per_cent(m.moved(i)) + " today"
	_change.add_theme_color_override("font_color", UP if m.moved(i) >= 0 else DOWN)
	_about.text = "%s %s.%s" % [f.bio, f.risk, " Pays %.1f%% a day." % (f.div * 100) if f.div > 0 else ""]
	for k in _span_b.size():
		Ui.paint(_span_b[k], Ui.TIN if k == span else Ui.SEA, Ui.TIN if k == span else Color("#15606e"), Ui.INK if k == span else Ui.CREAM, 6, Vector2(10, 3))
	_chart.line = [m.last_hour, m.last_day, m.last_week][span][i] + [m.price(i)]
	_chart.secs = SPANS[span][2]
	_chart.bought = m.paid.get(f.id, 0.0) / n if n else 0.0
	_chart.queue_redraw()
	if n:
		var now := m.total(i, -n)
		var gain: float = now - m.paid.get(f.id, 0.0)
		_own.text = "You own %d of at most %d. Sold now they bring %s, %s of %s." % [n, Market.MOST, money(now), "a gain" if gain >= 0 else "a loss", money(absf(gain))]
		_own.add_theme_color_override("font_color", UP if gain >= 0 else DOWN)
	else:
		_own.text = "You own none. The broker keeps %d%% of every deal." % roundi(Market.FEE * 100)
		_own.add_theme_color_override("font_color", Ui.PALE)
	var can := m.most(i, sim.coins)
	_deals[1].disabled = can < 1
	_deals[10].disabled = can < 10
	_deals["max"].disabled = can < 1
	_deals["max"].text = "Buy %d" % can if can > 0 else "Buy most"
	_deals[-1].disabled = n < 1
	_deals[-10].disabled = n < 1
	_deals["all"].disabled = n < 1
	var stamp: int = (m.news[0][0] if not m.news.is_empty() else 0) + m.tick / 2
	if stamp == _news_was:
		return
	_news_was = stamp
	for c in _news.get_children():
		_news.remove_child(c)
		c.queue_free()
	for q in m.news.slice(0, 20):
		var secs: float = (m.tick - q[0]) * Market.TICK
		var ago := "Just now" if secs < 60 else ("%d min ago" % int(secs / 60) if secs < 5400 else ("%d h ago" % roundi(secs / 3600) if secs < 172800 else "%d days ago" % int(secs / 86400)))
		_news.add_child(Ui.words("%s: %s." % [ago, q[2]], 17, Ui.CREAM if q[1] == f.id else Color(Ui.PALE, 0.8)))
	if m.news.is_empty():
		_news.add_child(Ui.words("No news.", 17, Ui.PALE))
