# Shows each arena in turn from the same places as the pictures of the original game.
extends Node3D
var m := Match.new()
var v := View.new()
var t := 0.0
var shot := -1
const SHOTS := [[4, [-14, 2, 14], [-26, 2.5, 5]], [4, [12, 6, -4], [2, 3, 22]], [5, [-19, 1.6, 14], "squid"], [5, [14, 1.6, -1], [6, 0.5, 3]], [3, [3, 1.7, -8], [-6, 1.7, 0]]]


func _ready() -> void:
	add_child(m)
	m.show = self
	v.game = m
	add_child(v)


func arena_loaded(): v.arena_loaded()
func match_started(): pass
func burst(p, n, c, sp, l = 0.5, k = 0, s = 0.1, g = 0.0): v.burst(p, n, c, sp, l, k, s, g)
func light(p, r, c, l = 0.15): v.light(p, r, c, l)
func fx(k, a, b, c, l, r = 0.0, e = null, big = false): v.fx(k, a, b, c, l, r, e, big)
func part(p, w, s, c, l, k = 0, g = 0.0, gr = 0.0): v.part(p, w, s, c, l, k, g, gr)
func bones(p, w, y): v.bones.append([p, w, y, 0.0, 5.0])


func sfx(_n, _p, _v = 1.0, _r = 1.0): pass
func arc(_e): pass
func feed(_a, _e, _v): pass
func left(_e): pass
func shake(_x): pass
func shake_from(_p, _r, _x): pass
func weapon_name(_i): pass
func respawned(): pass
func on_notice(_s): pass
func on_ouch(_d, _i, _o): pass
func on_hit(_k, _d): pass
func on_dead(_i, _k): pass
func on_pick(_s): pass
func krillionaire(_e): pass
func match_ended(): pass
func next_match(): pass


# four pictures on one sheet, so that more places can be looked at in one run
var sheet := Image.create_empty(1280, 720, false, Image.FORMAT_RGB8)
var board := TextureRect.new()


func photo(n: int) -> void:
	var i := get_viewport().get_texture().get_image()
	i.convert(Image.FORMAT_RGB8)
	i.resize(640, 360)
	sheet.blit_rect(i, Rect2i(0, 0, 640, 360), Vector2i(n % 2 * 640, n / 2 % 2 * 360))
	if n % 4 == 3:
		if board.get_parent() == null:
			var l := CanvasLayer.new()
			l.layer = 5
			l.add_child(board)
			add_child(l)
		board.texture = ImageTexture.create_from_image(sheet)
		board.show()


func _process(dt: float) -> void:
	t += minf(dt, 0.1)
	# 0 to 5.2 four places, their sheet until 7.0, then four more and their sheet
	var want := int(t / 1.3) if t < 7.0 else 4 + int((t - 7.0) / 1.3)
	if t >= 5.2 and t < 7.0:
		if shot == 3 and not board.visible or board.texture == null:
			photo(3)
		return
	if want >= 8:
		if shot == 7:
			photo(7)
			shot = 8
		return
	if want != shot and shot >= 0 and shot != 3:
		photo(shot)
	if want != shot:
		board.hide()
	if want != shot and want < SHOTS.size():
		shot = want
		var s: Array = SHOTS[shot]
		m.stop()
		m.cfg.map = s[0]
		m.cfg.bots = 5
		var t0 := Time.get_ticks_msec()
		m.start()
		print(m.world.d.name, " start ms ", Time.get_ticks_msec() - t0)
	if m.on:
		var s: Array = SHOTS[shot]
		m.me.p = World.v3(s[1]) - Vector3(0, 1.42, 0)
		m.me.v = Vector3.ZERO
		m.me.safe = 5
		var d: Vector3 = (v.squid if s[2] is String and s[2] == "squid" else v.smiler if s[2] is String else World.v3(s[2])) - World.v3(s[1])
		m.me.yaw = atan2(-d.x, -d.z)
		m.me.pitch = atan2(d.y, Vector2(d.x, d.z).length())
		for e in m.ents:
			if e.bot:
				Bots.think(m, e, 0.016)
		v.advance(0.016)
	v.advance_deep(0.016)
	var t1 := Time.get_ticks_usec()
	v.draw(0.016)
	if Engine.get_process_frames() % 60 == 0:
		print("draw code ms ", (Time.get_ticks_usec() - t1) / 1000.0, " sprites ", v._n)
