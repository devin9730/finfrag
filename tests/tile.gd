# Takes one clean picture of a fight for the launcher, and shows it in three parts so that it arrives in full size.
extends "res://tests/new_arenas.gd"

const WEAR := [
	{"hat": "crown", "glasses": "pixel", "trail": "rainbow"}, {"hat": "pirate", "trail": "hearts"}, {"hat": "viking", "trail": "stars"},
	{"hat": "cowboy", "glasses": "star", "trail": "coins"}, {"hat": "top", "trail": "bubbles"}, {"hat": "party", "glasses": "three", "trail": "ink"}, {"hat": "cone"},
]
# fish, place seen from the camera (right, up, ahead), which way it looks (0: away, PI: at us), gun, outfit
const CAST := [
	[6, Vector3(-1.75, -0.55, 4.2), 3.75, 5, 0], [2, Vector3(1.5, -0.35, 4.4), 2.6, 7, 1], [0, Vector3(3.6, 1.0, 7.2), 2.2, 6, 3],
	[1, Vector3(-4.0, 1.15, 7.6), 4.3, 3, 2], [3, Vector3(4.3, -1.3, 7.0), 2.4, 2, 5], [7, Vector3(-0.1, 1.2, 8.0), 3.3, 4, 4],
]
const EYE := Vector3(-25.5, 9.8, 20.5)
const TO := Vector3(0, 10.5, 0)
var clock := 0.0
var got := false


func _ready() -> void:
	add_child(g)
	g.show = self
	v.game = g
	add_child(v)
	g.load_world(8)
	var l := CanvasLayer.new()
	l.layer = 5
	l.add_child(board)
	add_child(l)
	v.crt.hide()
	board.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	board.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	board.size = Vector2(1008, 1280 / 720.0 * 400)
	big.size = Vector2i(1200, 567)
	big.msaa_3d = Viewport.MSAA_4X
	big.world_3d = get_viewport().world_3d
	big.render_target_update_mode = SubViewport.UPDATE_DISABLED
	big.add_child(lens)
	add_child(big)


func _process(dt: float) -> void:
	clock += minf(dt, 0.1)
	if got:
		if parts.is_empty():
			return
		var part := clampi(int((clock - 1.2) / 1.0), 0, 2)
		board.texture = parts[part]
		return
	v.now += minf(dt, 0.05)
	RenderingServer.global_shader_parameter_set("fin_now", v.now)
	v._start_pools()
	v._n = 0
	v._n2 = 0
	v.eye = EYE
	var d := TO - EYE
	var turn := atan2(-d.x, -d.z)
	var base := Basis(Vector3.UP, turn)
	v.cam.position = v.eye
	v.cam.rotation = Vector3(atan2(d.y, Vector2(d.x, d.z).length()), turn, 0)
	v.cam.fov = 58
	v._sky.position = v.eye
	v._set_lights()
	v._draw_arena()
	v._age_parts(minf(dt, 0.05))
	for q in CAST:
		var from: Vector3 = q[1]
		var at := EYE + base * Vector3(from.x, from.y, -from.z)
		var look: float = turn + q[2]
		var ahead := Swimmer.dir(look, 0)
		var kind: Dictionary = WEAR[q[4]]
		v._draw_fish(View.place(at, look, 0.06), q[0], q[3], v.now * 6, Vector3.ONE * 1.3, {}, q[0] + 1, Color(Color(g.fish[q[0]].col), 0.8), kind)
		if kind.has("trail"):
			Wardrobe.leave(kind.trail, 0.05, v, at - ahead * View.tail(v.fish_mesh[q[0]]) * 1.3, ahead * -4.0, 1.4)
	v._draw_effects()
	v._hide_rest()
	v._mm.buffer = v._buf
	v._mm.visible_instance_count = v._n
	v._mm_through.buffer = v._buf2
	v._mm_through.visible_instance_count = v._n2
	if clock > 1.2:
		got = true
		lens.global_transform = v.cam.global_transform
		lens.fov = v.cam.fov
		lens.near = v.cam.near
		lens.far = v.cam.far
		lens.cull_mask = v.cam.cull_mask
		big.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var i := big.get_texture().get_image()
		i.convert(Image.FORMAT_RGB8)
		print("size ", i.get_size())
		for n in 3: # three columns, each lying on its side, so that every one fits the test's pictures
			var o := i.get_region(Rect2i(n * 400, 0, 400, 567))
			o.rotate_90(CLOCKWISE)
			parts.append(ImageTexture.create_from_image(o))
		clock = 1.2


var parts := []
var big := SubViewport.new()
var lens := Camera3D.new()
