# The arenas made for this version: plays a match with bots only and says who got stuck where, then looks at the arena
# from eight places. WHICH says which one.
# Everything that lies about must be reachable from everywhere, and every spawn must be free.
extends "res://tests/rules.gd"

const GAMES := ["ffa"] # any of ffa, team, harpoon and race
const WHICH := 10
var views := {6: [
	[Vector3(-14.5, 5.9, 0), Vector3(0, 0, 0)], [Vector3(14, 1.6, 11.5), Vector3(-6, 1, -4)], [Vector3(-8, 0.2, -4.5), Vector3(8, 0, 3)], [Vector3(19, 1.6, 11), Vector3(20, 1.2, -8)],
	[Vector3(19.5, 6.1, 9), Vector3(-6, 1, -4)], [Vector3(-2, 1.6, 12), Vector3(-15, 2.5, -3)], [Vector3(1, -1.4, -5), Vector3(8, 1.5, 3)], [Vector3(-12.5, 1.6, -5.5), Vector3(6, 2, 8)],
], 7: [
	[Vector3(-10.8, 7.1, 6.6), Vector3(3, 6, -4)], [Vector3(6.5, 1.6, 6.5), Vector3(-4, 7, -4)], [Vector3(17.5, 6.6, 0), Vector3(35, 3, 0)], [Vector3(-17.5, 6.6, 0), Vector3(-35, 3.5, 0)],
	[Vector3(4, 6.6, -17.2), Vector3(-1, 2.2, -29)], [Vector3(-8, 1.6, 17.5), Vector3(2, 3.5, 27)], [Vector3(14, 1.6, -21), Vector3(27, 3.2, -22.5)], [Vector3(22, 1.6, 13), Vector3(24, 4.5, 32)],
], 8: [
	[Vector3(-25.5, 9.8, 20.5), Vector3(0, 9, 0)], [Vector3(27, 1.6, 9.5), Vector3(0, 9, 0)], [Vector3(-14, 1.6, 15), Vector3(0, 9, -4)], [Vector3(-3, 13.4, 3), Vector3(3, 14, -10)],
	[Vector3(3, 18.9, 4), Vector3(-6, 15, -40)], [Vector3(22, -1, -16), Vector3(16, 9, 10)], [Vector3(33.5, 14.6, 24), Vector3(0, 8, 0)], [Vector3(-12, 1.6, -29), Vector3(10, 5, -22)],
], 9: [
	[Vector3(-14, 8.6, 27), Vector3(2, 3, 0)], [Vector3(24, 1.6, 8), Vector3(0, 6, -6)], [Vector3(-10, 1.6, -11), Vector3(4, 3, 6)], [Vector3(-15, 1.6, 12), Vector3(-18, 1.2, 18)],
	[Vector3(0, 11.2, -12), Vector3(0, 9, 4)], [Vector3(16, 1.6, 2.6), Vector3(21, 1, -6)], [Vector3(0, 1.6, -17.5), Vector3(0, 1.8, -28)], [Vector3(30, 12, -8), Vector3(-10, 4, 6)],
], 10: [
	[Vector3(-36.5, 8.6, 36.5), Vector3(0, 2, 0)], [Vector3(22, 1.6, 24), Vector3(0, 3, 6)], [Vector3(-20, 1.6, 39.5), Vector3(36, 4, 42)], [Vector3(39, 7.6, 50), Vector3(62, 3, 56)],
	[Vector3(-50, 7.6, 39), Vector3(-53, 5, 70)], [Vector3(-39, 7.6, -50), Vector3(-60, 3, -54)], [Vector3(50, 7.6, -39), Vector3(54, 5, -70)], [Vector3(-30, 1.6, 61.5), Vector3(20, 1.4, 61.5)],
]}
var v := View.new()
var g := Match.new()
const FIRST := 0 # 0 or 4: which four views come first
var n := FIRST - 1
var wait := 0.0
var hold := 0.0
var sheet := Image.create_empty(1280, 720, false, Image.FORMAT_RGB8)
var board := TextureRect.new()


func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	add_child(g)
	g.show = self
	v.game = g
	add_child(v)
	g.load_world(WHICH)
	var w := g.world
	print("cores ", OS.get_processor_count(), " built in ms ", Time.get_ticks_msec() - t0, " places ", w.nav.size())
	var f := w.flood(w.near(w.spawns[0]))
	for it in w.items:
		if f[0][it.node] > 1e8 or w.nav[it.node].distance_to(it.p) > 1.7 or w.over(it.p + Vector3(0, 0.05, 0), 0.3, 0.8) >= 0:
			print("  WRONG item ", it.k, " at ", it.p, " nearest ", w.nav[it.node], " way ", f[0][it.node])
	for s in w.spawns:
		var back := w.flood(w.near(s), 1e9, w.near(w.items[0].p))
		if w.over(s + Vector3(0, 0.02, 0)) >= 0 or not w.trace(s + Vector3(0, 0.3, 0), Vector3.DOWN, 0.4) or back[0][w.near(w.items[0].p)] > 1e8:
			print("  WRONG spawn ", s)
	for q in w.pads:
		if w.over(q.p + Vector3(0, 0.02, 0)) >= 0:
			print("  WRONG pad ", q.p)
		var p: Vector3 = q.p
		var up: Vector3 = q.v
		var time := 0.0
		while time < q.T - 0.03:
			time += 0.01
			up.y -= 25 * 0.01
			p += up * 0.01
			if w.over(p) >= 0:
				print("  WRONG pad from ", q.p, " hits something at ", p)
				break
	for q in GAMES:
		play(WHICH, q)
	var l := CanvasLayer.new()
	l.layer = 5
	l.add_child(board)
	add_child(l)


func arena_loaded() -> void:
	v.arena_loaded()


func _process(dt: float) -> void:
	if hold > 0:
		hold -= dt
		if hold <= 0 and n < 7:
			board.texture = null
		return
	if g.world == null or n > 7:
		return
	wait -= dt
	if n >= FIRST and wait <= 0:
		var i := get_viewport().get_texture().get_image()
		i.convert(Image.FORMAT_RGB8)
		i.resize(640, 360, Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(i, Rect2i(0, 0, 640, 360), Vector2i(n % 2 * 640, n / 2 % 2 * 360))
		if n % 4 == 3:
			board.texture = ImageTexture.create_from_image(sheet)
			hold = 2.5
	if wait <= 0:
		n += 1
		wait = 0.35
		if n > 7 or hold > 0:
			return
	var d: Vector3 = views[WHICH][n][1] - views[WHICH][n][0]
	v.now += 0.016
	RenderingServer.global_shader_parameter_set("fin_now", v.now)
	v._start_pools()
	v._n = 0
	v.eye = views[WHICH][n][0]
	v.cam.position = v.eye
	v.cam.rotation = Vector3(atan2(d.y, Vector2(d.x, d.z).length()), atan2(-d.x, -d.z), 0)
	v.cam.fov = 68
	v._sky.position = v.eye
	v._set_lights()
	v._draw_arena()
	v._hide_rest()
	v._mm.buffer = v._buf
	v._mm.visible_instance_count = v._n
