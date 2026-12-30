# Draws a match: the arena, fish, weapon in your hand, bubbles, lights and the creatures of The Bottom.
# It only looks at the match and never changes it.
class_name View
extends Node3D

const SPRITES := 2600
const FLOATS := 20 # per sprite: a 3x4 matrix, a colour and four numbers of ours
const TEAM_COLOURS := [Color(1, 0.32, 0.26), Color(0.25, 0.6, 1)]

var game: Match
var fov := 100.0
var my_fish := 0
var zoom := 0.0
# outlines round the fish: how solid, how wide in pixels on a full HD screen, and the colour outside team matches
var line_alpha := 0.8
var line_width := 2.5
var line_colour := Color("#ffc62e")
var line_own := false # everybody in the colour of their own kind instead
var show_wear := {} # what it has on
var showing := true # the fish beside the menu
var show_side := 0.4 # where it is, from the middle (0) to the right edge (1)
var show_up := 0.0
var show_size := 1.0
var now := 0.0
var shake := 0.0
var paused := false
var dim := 1.0 # the lights of the arena. They go down when something wakes up in The Mall
var torch_on := true
var torch_mesh: ArrayMesh
var dread := 0.0 # how near it is to you

var cam := Camera3D.new()
var eye := Vector3(0, 2, 0)
var cy := 0.0
var cx := 0.0
var cz := 0.0
var crt := ColorRect.new()

# effects
var parts: Array = [] # [place, speed, size, colour, life, full life, kind, fall, grow]
var fxs: Array = [] # [kind, from, to, colour, life, full life, radius, fish, big]
var lamps: Array = [] # [place, radius, colour, life, full life]
var bones: Array = [] # [place, speed, turn, roll, life]

# models
var fish_mesh: Array[ArrayMesh] = []
var hand_mesh: Array[ArrayMesh] = []
var gun_mesh: Array[ArrayMesh] = []
var item := {}
var deep := {}

var _world_mat := ShaderMaterial.new()
var _arena := MeshInstance3D.new()
var _halls: Array[MeshInstance3D] = [] # further parts of a very large arena
var _sky := MeshInstance3D.new()
var _pool := {} # drawn models, reused every frame. kind: [how many are in use, [node, material, settings], ...]
var _kinds := {} # shaders made for one fish at a time, see _marked()
var _rings := {} # model: the same model eight times over, for its outline
var _mm := MultiMesh.new()
var _mm_through := MultiMesh.new()
var _stream := MultiMeshInstance3D.new()
var _buf := PackedFloat32Array()
var _n := 0
var _buf2 := PackedFloat32Array()
var _n2 := 0
var _specks: Array = []
var _flakes := PackedVector3Array()
var _amb := Vector3.ONE
var _shown := {"p": Vector3.ZERO, "wig": 0.0, "t": 0.0}

# the smiler: how long you have looked, how far into its lunge it is, a rest, and the dark after the bite
var stare := 0.0
var lunge := 0.0
var rest := 0.0
var maw := 0.0
var smiler := Vector3(0, 11, -85)
var squid := Vector3(43, 15, 0)
var motes: Array = []
var jellies: Array = []


func _ready() -> void:
	_world_mat.shader = load("res://shaders/world.gdshader")
	_arena.material_override = _world_mat
	add_child(_arena)
	var box := BoxMesh.new()
	box.size = Vector3(2, 2, 2)
	_sky.mesh = box
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/sky.gdshader")
	m.render_priority = -20 # behind everything, the glass of The Tank too
	_sky.material_override = m
	_sky.extra_cull_margin = 1000
	_sky.scale = Vector3.ONE * 110
	add_child(_sky)
	cam.near = 0.025
	cam.far = 230
	cam.rotation_order = EULER_ORDER_YXZ
	add_child(cam)
	cam.make_current()
	_sprites(_mm, SPRITES, "res://shaders/sprite.gdshader", 2)
	_sprites(_mm_through, 40, "res://shaders/sprite_through.gdshader", 3)
	_buf.resize(SPRITES * FLOATS)
	_buf2.resize(40 * FLOATS)
	_stream.material_override = _mat("res://shaders/stream.gdshader", 1)
	_stream.extra_cull_margin = 1000
	add_child(_stream)
	for i in 420:
		_flakes.append(Vector3(randf(), randf(), randf()))
	for i in 70:
		_specks.append([randf_range(-1, 1), randf(), randf_range(-1, 1), randf_range(0.02, 0.07)])
	var layer := CanvasLayer.new()
	layer.layer = 0
	crt.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	crt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var c := ShaderMaterial.new()
	c.shader = load("res://shaders/crt.gdshader")
	crt.material = c
	layer.add_child(crt)
	add_child(layer)
	_make_models()
	check_colours()


# Some versions of Godot brighten what a shader gives and some do not. This draws one grey square out of sight,
# looks at what came out and tells the shaders, so that the arenas look the same in all of them.
func check_colours() -> void:
	var port := SubViewport.new()
	port.size = Vector2i(8, 8)
	port.own_world_3d = true
	port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var look := Camera3D.new()
	port.add_child(look)
	var m := MeshInstance3D.new()
	m.mesh = _square()
	m.position.z = -0.5
	var s := Shader.new()
	s.code = "shader_type spatial; render_mode unshaded, cull_disabled; void fragment() { ALBEDO = vec3(0.2); }"
	m.material_override = ShaderMaterial.new()
	m.material_override.shader = s
	port.add_child(m)
	add_child(port)
	look.make_current()
	for i in 3:
		await RenderingServer.frame_post_draw
	var got := port.get_texture().get_image()
	if got != null and not got.is_empty():
		var g := got.get_pixel(4, 4).r
		print("a grey of 0.2 comes out as ", g)
		if g > 0.05:
			RenderingServer.global_shader_parameter_set("fin_raw", 1.0 if g < 0.33 else 0.0)
	port.queue_free()


func _mat(path: String, priority := 0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(path)
	m.render_priority = priority
	return m


func _square() -> QuadMesh:
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	return q


func _sprites(mm: MultiMesh, n: int, path: String, priority: int) -> void:
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = _square()
	mm.instance_count = n
	mm.visible_instance_count = 0
	mm.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000)
	var i := MultiMeshInstance3D.new()
	i.multimesh = mm
	i.material_override = _mat(path, priority)
	i.extra_cull_margin = 1000
	add_child(i)


func _make_models() -> void:
	for f in FishData.list():
		var m := MB.new(J.tail_aux())
		f.make.call(m)
		fish_mesh.append(m.done())
		m = MB.new()
		WeaponModels.make_hand(m, J.hex(f.col))
		hand_mesh.append(m.done())
	for make in WeaponModels.makers():
		var m := MB.new()
		make.call(m)
		gun_mesh.append(m.done())
	torch_mesh = _torch()
	var wp := Weapons.LIST.map(func(w): return {"rgb": [w.colour.r, w.colour.g, w.colour.b]})
	WeaponModels.make_items(item, FishData.list(), wp)


# the CRT filter, and squares instead of a blur at the smallest picture size
func screen(filter: bool, res: float) -> void:
	get_viewport().scaling_3d_scale = res
	crt.visible = filter or res < 0.3
	crt.material.set_shader_parameter("on", 1.0 if filter else 0.0)
	crt.material.set_shader_parameter("block", 4.0 if res < 0.3 else 1.0)


# ---------- called by the match ----------

func arena_loaded() -> void:
	var w := game.world
	_arena.mesh = w.mesh
	for q in _halls:
		q.queue_free()
	_halls = []
	for q in w.walls:
		var i := MeshInstance3D.new()
		i.mesh = q
		i.material_override = _world_mat
		add_child(i)
		_halls.append(i)
	RenderingServer.global_shader_parameter_set("fin_fog", Vector3(w.fog.r, w.fog.g, w.fog.b))
	RenderingServer.global_shader_parameter_set("fin_den", float(w.d.den))
	RenderingServer.global_shader_parameter_set("fin_dark", 1.0 if w.dark else 0.0)
	_sky.material_override.set_shader_parameter("scene", 2.0 if w.dark else (1.0 if w.d.has("shop") else (3.0 if w.d.has("room") else 0.0)))
	_dim(1.0)
	clear_effects()
	motes = []
	jellies = []
	if w.kit.motes != null:
		for m in w.kit.motes:
			motes.append({"b": World.v3(m.b), "p": World.v3(m.p), "c": Color(m.c[0], m.c[1], m.c[2])})
		for m in w.kit.jelly:
			jellies.append({"b": World.v3(m.b), "p": World.v3(m.p), "c": Color(m.c[0], m.c[1], m.c[2]), "i": m.i})
	if w.dark and deep.is_empty():
		DeepCreatures.make(deep)
	_make_stream()


# a flashlight, held like a weapon: the lens looks along -z
func _torch() -> ArrayMesh:
	var m := MB.new()
	var grip := J.hex("#c8302c")
	m.cone([0, 0, 0.3], [0, 0, -0.22], 0.075, 0.075, grip, 12)
	for i in 5:
		m.cone([0, 0, 0.24 - i * 0.07], [0, 0, 0.215 - i * 0.07], 0.084, 0.084, J.INK, 12)
	m.cone([0, 0, -0.22], [0, 0, -0.42], 0.078, 0.15, J.hex("#d8dce0"), 14)
	m.cone([0, 0, -0.42], [0, 0, -0.46], 0.16, 0.16, J.INK, 14)
	m.cone([0, 0, -0.462], [0, 0, -0.466], 0.135, 0.135, [1.0, 0.95, 0.75], 14, 1.0)
	m.box([-0.02, 0.07, -0.12], [0.02, 0.095, -0.04], J.INK)
	return m.done()


func _dim(to: float) -> void:
	dim = to
	var w := game.world
	RenderingServer.global_shader_parameter_set("fin_dim", dim)
	RenderingServer.global_shader_parameter_set("fin_fog", Vector3(w.fog.r, w.fog.g, w.fog.b) * dim)


# the lights go out, and flicker when it is near
func _gloom(dt: float) -> void:
	var h := game.hunter if game.on else null
	dread = h.dread(eye) if h != null and not game.over else 0.0
	var to := 1.0
	var quick := 3.0
	if h != null and h.awake and not game.over:
		# they flicker while the loudspeakers call, and are as good as out after that
		var call := fmod(h.since, Hunter.CALLS)
		to = 0.02
		quick = 22.0
		if call < (5.5 if h.since < Hunter.CALLS else 3.0):
			var n := sin(floorf(now * 5.5) * 12.9898) * 43758.5
			to = [0.02, 0.05, 0.75, 0.3][int(fposmod(n, 1.0) * 4)] * (1 - call / 7)
	if absf(dim - to) > 0.002:
		_dim(lerpf(dim, to, 1 - exp(-dt * quick)) if dt > 0 else dim)
	# the ground shakes under its weight, step by step
	if dread > 0 and not paused and not game.me.dead:
		shake = maxf(shake, minf(1.25, dread * 1.7) * (0.45 + 0.55 * pow(absf(sin(now * 3.6)), 6)))


# your flashlight. F turns it off and on while the lights are out
func _point_torch(dark: bool) -> void:
	if not dark:
		torch_on = true # ready for the next time
	var on := dark and torch_on and not game.me.dead
	var strength := 0.0
	if on:
		strength = clampf((0.75 - dim) * 1.6, 0, 1)
		if dread > 0.35 and fposmod(sin(floorf(now * 6) * 78.2) * 43758.5, 1.0) < (dread - 0.3) * 0.5:
			strength *= 0.35 # it does not like what is coming
	var b := cam.global_transform.basis
	var at := eye + b.x * 0.16 - b.y * 0.14
	RenderingServer.global_shader_parameter_set("fin_tp", Vector4(at.x, at.y, at.z, strength))
	RenderingServer.global_shader_parameter_set("fin_td", (-b.z + b.y * 0.012 * sin(now * 1.9) + b.x * 0.012 * sin(now * 1.3)).normalized())


func clear_effects() -> void:
	parts = []
	fxs = []
	lamps = []
	bones = []
	shake = 0
	stare = 0
	lunge = 0
	maw = 0


func _make_stream() -> void:
	var l := [] # [place, a, b, custom, colour]
	var w := game.world
	for v in w.kit.vents:
		for i in v.n:
			l.append([World.v3(v.p), Vector3(v.h, v.s, v.w), Vector3.ZERO, [0.0, i, v.n], Color(v.c[0], v.c[1], v.c[2])])
	for p in w.pads:
		var long := 0.0
		var at := func(t: float) -> Vector3: return p.v * t - Vector3(0, 12.5 * t * t, 0)
		for i in 20:
			long += at.call(i / 20.0 * p.T).distance_to(at.call((i + 1) / 20.0 * p.T))
		var n := maxi(6, roundi(long / 1.25))
		for i in n:
			l.append([p.p, p.v, Vector3(p.T, 0.8 / long, 0), [1.0, i, n], Color(0.72, 0.95, 1)])
	for i in w.cracks.size():
		var c: Dictionary = w.cracks[i]
		var n := maxi(1, roundi(c.a.distance_to(c.b) / 1.3))
		for j in n:
			var q: Vector2 = c.a.lerp(c.b, (j + 0.5) / n)
			l.append([Vector3(q.x, 0.3, q.y), Vector3.ZERO, Vector3.ZERO, [2.0, i + j, 1.25 + c.w], Color(1, 0.27, 0.04)])
			l.append([Vector3(q.x, 0, q.y), Vector3.ZERO, Vector3.ZERO, [3.0, i, j], Color(1, 0.5, 0.15)])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = _square()
	mm.instance_count = l.size()
	mm.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000)
	for i in l.size():
		var q: Array = l[i]
		mm.set_instance_transform(i, Transform3D(q[1], q[2], Vector3.ZERO, q[0]))
		mm.set_instance_color(i, q[4])
		mm.set_instance_custom_data(i, Color(q[3][0], q[3][1], q[3][2], 0))
	_stream.multimesh = mm


func part(p: Vector3, v: Vector3, s: float, c: Color, l: float, k := 0, g := 0.0, gr := 0.0) -> void:
	if parts.size() < 700:
		parts.append([p, v, s, c, l, l, k, g, gr])


func burst(p: Vector3, n: int, c: Color, sp: float, l := 0.5, k := 0, s := 0.1, g := 0.0) -> void:
	for i in n:
		var d := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized()
		part(p, d * randf_range(0.2, 1) * sp, s * randf_range(0.5, 1.3), c, l * randf_range(0.5, 1.2), k, g)


func light(p: Vector3, r: float, c: Vector3, l := 0.15) -> void:
	lamps.append([p, r, c, l, l])


func fx(k: String, a: Vector3, b: Vector3, c: Color, l: float, r := 0.0, e: Swimmer = null, big := false) -> void:
	fxs.append([k, a, b, c, l, l, r, e, big])


# ---------- moving effects on ----------

func advance(dt: float) -> void:
	for e in game.ents:
		if e.trail > 0:
			e.trail -= dt
			if e.dead or e.ground and e.pad_t <= 0:
				e.trail = 0
			elif randf() < dt * 14:
				part(e.p + Vector3(randf_range(-0.3, 0.3), randf_range(0.2, 1.4), randf_range(-0.3, 0.3)), Vector3(0, randf_range(0.2, 0.8), 0), randf_range(0.06, 0.16), Color(0.8, 1, 1), 0.9, 1, -0.6)
		# your own trail would only float in front of your eyes, and a hidden anglerfish leaves none
		if e.wear.has("trail") and e != game.me and not e.dead and e.cloak <= 0 and e.v.length() > 2.5:
			Wardrobe.leave(e.wear.trail, dt, self, e.mid() - Swimmer.dir(e.yaw, 0) * tail(fish_mesh[e.fi]), e.v * 0.12)
	_age_parts(dt)
	for q in fxs:
		q[4] -= dt
	fxs = fxs.filter(func(q): return q[4] > 0)
	for q in lamps:
		q[3] -= dt
	lamps = lamps.filter(func(q): return q[3] > 0)
	for q in bones:
		q[4] -= dt
		q[1].y -= Match.GRAV * 0.5 * dt
		var s: float = q[1].length()
		if s > 0.001 and game.world.trace(q[0], q[1] / s, s * dt + 0.15):
			q[1] = (q[1] - game.world.hit_n * (1.4 * q[1].dot(game.world.hit_n))) * 0.7
		else:
			q[0] += q[1] * dt
		q[3] += dt * q[1].length() * 0.8
	bones = bones.filter(func(q): return q[4] > 0)
	shake = maxf(0, shake - dt * 2.4)


func _age_parts(dt: float) -> void:
	var k := exp(-dt * 1.6)
	var gone := false
	for q in parts:
		q[4] -= dt
		var v: Vector3 = q[1]
		v.y -= q[7] * dt
		v *= k
		q[1] = v
		q[0] += v * dt
		q[2] += q[8] * dt
		if q[4] <= 0:
			gone = true
	if gone:
		parts = parts.filter(func(q): return q[4] > 0)


# the slow life of The Bottom, and what happens when you stare at it. Returns true when you have been eaten
func advance_deep(dt: float) -> bool:
	for i in motes.size():
		_drift(motes[i], i)
	for i in jellies.size():
		_drift(jellies[i], i)
	maw = maxf(0, maw - dt * 0.9)
	rest -= dt
	var me := game.me
	if not game.on or me == null or me.dead or game.over or paused and lunge <= 0:
		stare = 0
		lunge = 0
		return false
	if lunge > 0:
		lunge += dt
		shake = maxf(shake, 0.5 * clampf(lunge / 0.85, 0, 1))
		if lunge > 0.95:
			lunge = 0
			stare = 0
			rest = 2
			maw = 1.25
			return true
		return false
	# hold the zoom on it for five seconds and it comes
	var o := me.eye()
	var d := (smiler - o).normalized()
	var sees: bool = rest <= 0 and game.keys.zoom and zoom > 0.5 and me.aim().dot(d) > 0.9905 and not game.world.trace(o, d, 40, true)
	var was := stare
	stare = stare + dt if sees else maxf(0, stare - dt * 2.5)
	if sees:
		for q in [1.6, 2.7, 3.6, 4.3, 4.8]:
			if was < q and stare >= q:
				game.tell_show("sfx", ["land", null, 0.35 + q * 0.13, 0.5])
	if stare >= 5:
		lunge = 0.001
		game.tell_show("sfx", ["slam", null, 1.0, 0.42])
		game.tell_show("sfx", ["tele", null, 1.0, 0.45])
	return false


func _drift(m: Dictionary, i: int) -> void:
	m.p = m.b + Vector3(sin(now * 0.21 + i * 1.9) * 1.9, sin(now * 0.37 + i) * 0.55, cos(now * 0.17 + i * 2.3) * 1.9)


# ---------- drawing ----------

static func place(p: Vector3, y := 0.0, x := 0.0, z := 0.0, s := Vector3.ONE) -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(x, y, z), EULER_ORDER_YXZ) * Basis.from_scale(s), p)


# draws a model this frame. o may hold amb, wig, tint, a (how solid), nofog and lamps
func model(m: Mesh, t: Transform3D, amb: Vector3, o := {}) -> void:
	var kind := "clear" if o.get("a", 1.0) < 1.0 else ("fish%d" % o.mark if o.has("mark") else "solid")
	var q := _take(kind)
	q[0].visible = true
	if q[0].mesh != m:
		q[0].mesh = m
	q[0].transform = t
	_param(q, "amb", amb)
	_param(q, "wig", o.get("wig", Vector4.ZERO))
	_param(q, "tint", o.get("tint", Vector4.ZERO))
	_param(q, "nofog", o.get("nofog", 0.0))
	_param(q, "lamps", o.get("lamps", 1.0))
	if kind == "clear":
		_param(q, "alpha", o.a)


# a node for a model of this kind, new or left over from the last frame
func _take(kind: String) -> Array:
	if not _pool.has(kind):
		_pool[kind] = [0]
	var l: Array = _pool[kind]
	l[0] += 1
	if l[0] >= l.size():
		var ring := kind.begins_with("ring")
		var node: GeometryInstance3D = MultiMeshInstance3D.new() if ring else MeshInstance3D.new()
		var mat: ShaderMaterial
		if ring or kind.begins_with("fish"):
			mat = ShaderMaterial.new()
			mat.shader = _marked(kind)
			mat.render_priority = 1 if ring else 0
		else:
			mat = _mat("res://shaders/model_clear.gdshader" if kind == "clear" else "res://shaders/model.gdshader")
		node.material_override = mat
		node.extra_cull_margin = 6
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		l.append([node, mat, {}])
	return l[l[0]]


func _start_pools() -> void:
	for k in _pool:
		_pool[k][0] = 0


func _hide_rest() -> void:
	for k in _pool:
		for i in range(_pool[k][0] + 1, _pool[k].size()):
			_pool[k][i][0].visible = false


# Every fish leaves its own number in the stencil, a second picture of plain numbers. Its outline is the fish drawn
# eight times, a little to all sides, wherever that number is missing: so it goes round the whole shape, fins and
# weapon included, never over the fish itself, and walls still hide it.
func _marked(kind: String) -> Shader:
	if not _kinds.has(kind):
		var ring := kind.begins_with("ring")
		var s := Shader.new()
		var code: String = load("res://shaders/outline.gdshader" if ring else "res://shaders/model.gdshader").code
		var mark := int(kind.trim_prefix("ring" if ring else "fish"))
		var mode := "stencil_mode read, compare_not_equal, write, %d;" if ring else "stencil_mode write, compare_always, %d;"
		s.code = code.replace("#include \"common.gdshaderinc\"", (mode % mark) + "\n#include \"res://shaders/common.gdshaderinc\"")
		_kinds[kind] = s
	return _kinds[kind]


func ring(m: Mesh, t: Transform3D, mark: int, c: Color, wig := Vector4.ZERO) -> void:
	if not _rings.has(m):
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = m
		mm.instance_count = 8
		for i in 8:
			mm.set_instance_transform(i, Transform3D.IDENTITY)
		_rings[m] = mm
	var q := _take("ring%d" % mark)
	q[0].visible = true
	if q[0].multimesh != _rings[m]:
		q[0].multimesh = _rings[m]
	q[0].transform = t
	_param(q, "wig", wig)
	_param(q, "colour", c)
	_param(q, "wide", line_width)


func _param(q: Array, k: String, v) -> void:
	if q[2].get(k) != v:
		q[2][k] = v
		q[1].set_shader_parameter(k, v)


func sprite(p: Vector3, s: float, c: Color, a := 1.0, k := 0, flat := false) -> void:
	if _n < SPRITES:
		_write(_buf, _n * FLOATS, p, Vector3.RIGHT, s, c, a, k, flat)
		_n += 1


func _write(b: PackedFloat32Array, i: int, p: Vector3, d: Vector3, s: float, c: Color, a: float, k: int, flat: bool) -> void:
	b[i] = d.x
	b[i + 3] = p.x
	b[i + 4] = d.y
	b[i + 5] = 1.0
	b[i + 7] = p.y
	b[i + 8] = d.z
	b[i + 10] = 1.0
	b[i + 11] = p.z
	b[i + 12] = c.r
	b[i + 13] = c.g
	b[i + 14] = c.b
	b[i + 15] = a
	b[i + 16] = s
	b[i + 17] = k
	b[i + 18] = 1.0 if flat else 0.0


func beam(a: Vector3, b: Vector3, w: float, c: Color, al := 1.0) -> void:
	if _n < SPRITES:
		_write(_buf, _n * FLOATS, a, b - a, w, c, al, 3, false)
		_n += 1


func _light_on(e: Swimmer) -> Vector3:
	if absf(now - e.lit_t) > 0.12:
		var l := game.world.light_at(e.p + Vector3(0, 1, 0)) * 1.05 + Vector3.ONE * (0.035 if game.world.dark else 0.12)
		l = l.min(Vector3.ONE * 1.7)
		e.lit = l if e.lit_t < 0 else e.lit.lerp(l, 0.4)
		e.lit_t = now
	return e.lit * dim


func draw(dt: float) -> void:
	now += dt
	RenderingServer.global_shader_parameter_set("fin_now", fmod(now, 3600.0))
	_start_pools()
	_n = 0
	_n2 = 0
	_gloom(dt)
	if game.world != null and game.world.mesh != null:
		_aim_camera(dt)
		_point_torch(game.on and game.unarmed())
		_set_lights()
		_draw_arena()
		if game.on:
			_draw_match()
		else:
			_age_parts(dt)
			if showing:
				_draw_shown(dt)
		if game.world.dark:
			_draw_deep()
		if game.on and game.hunter != null and game.hunter.out:
			_draw_hunter()
		if game.world.d.has("snow"):
			_draw_snow()
		_draw_effects()
		if game.on and not game.me.dead and zoom < 0.6 and lunge <= 0:
			_draw_hand()
	_hide_rest()
	_mm.buffer = _buf
	_mm.visible_instance_count = _n
	_mm_through.buffer = _buf2
	_mm_through.visible_instance_count = _n2


func _aim_camera(dt: float) -> void:
	var size := get_viewport().get_visible_rect().size
	var wide := size.x / maxf(1, size.y)
	var me := game.me
	zoom = lerpf(zoom, 1.0 if game.on and game.keys.zoom and not me.dead else 0.0, 1 - exp(-dt * 18))
	var fy := 2 * atan(tan(deg_to_rad(lerpf(fov, 34, zoom)) / 2) / (16 / 9.0))
	if not game.on:
		var m: Array = game.world.kit.menu
		fy = 0.8
		eye = World.v3(m[0])
		cy = m[1]
		cx = -0.05
		cz = 0
		# the camera looks about a little
		cy += sin(now * 0.09) * 0.16
		cx += sin(now * 0.13) * 0.02
		var away := 3.7
		var side := tan(fy / 2) * wide * away * show_side
		_shown.p = eye + Swimmer.dir(cy, 0) * away + Vector3(cos(cy), 0, -sin(cy)) * side + Vector3(0, show_up, 0)
	elif me.dead:
		var k := me.killer
		var at := k.mid() if k != null and not k.dead else me.died_at + Vector3(0, 0.95, 0)
		var c := Vector3(me.died_at.x, maxf(me.died_at.y, -4.0 if game.world.abyss else 0.0) + 2.6, me.died_at.z)
		if game.world.abyss or game.world.clear(me.died_at + Vector3(0, 1, 0), c):
			eye = eye.lerp(c, 1 - exp(-dt * 5))
		var d := at - eye
		if Vector2(d.x, d.z).length() > 0.6:
			cy += wrapf(atan2(-d.x, -d.z) - cy, -PI, PI) * minf(1, dt * 6)
			cx += (atan2(d.y, Vector2(d.x, d.z).length()) - cx) * minf(1, dt * 6)
		cz = 0
	else:
		eye = me.eye() + Vector3(0, me.step, 0)
		var s := shake * shake * 0.05
		cy = me.yaw + randf_range(-s, s)
		cx = me.pitch + randf_range(-s, s)
		cz = clampf(me.v.dot(me.side()) * -0.0022, -0.03, 0.03)
	cam.position = eye
	cam.rotation = Vector3(cx, cy, cz)
	cam.fov = rad_to_deg(fy)
	_sky.position = eye


# the eight nearest moving lights
func _set_lights() -> void:
	var l := [] # [place, radius, colour]
	for q in lamps:
		l.append([q[0], q[1], q[2] * (q[3] / q[4])])
	if game.on:
		for s in game.shots:
			if s.w != Weapons.URCHIN:
				var c := Weapons.LIST[s.w].colour
				l.append([game.shot_pos(s), 8.0 if s.w == Weapons.TORPEDO else 4.0, Vector3(c.r, c.g, c.b)])
		for e in game.ents:
			if e.dead:
				continue
			if e.fz > 0:
				l.append([e.mid(), 8.0, Vector3(1.2, 0.15, 0.45)])
			if e.f.id == "angler" and e != game.me and e.cloak <= 0:
				l.append([e.eye() + Swimmer.dir(e.yaw, 0) * 0.9, 4.0, Vector3(0.4, 0.8, 0.55)])
	var by := func(a, b): return a[0].distance_squared_to(eye) < b[0].distance_squared_to(eye)
	if not motes.is_empty():
		var q := []
		for m in motes:
			q.append([m.p, 9.0, Vector3(m.c.r, m.c.g, m.c.b) * (0.62 + 0.12 * sin(now * 0.8 + m.b.x))])
		for m in jellies:
			q.append([m.p, 8.0, Vector3(m.c.r, m.c.g, m.c.b) * 0.6])
		q.sort_custom(by)
		l.append_array(q.slice(0, maxi(3, 8 - l.size())))
	if game.on and game.unarmed():
		for e in game.ents:
			if not e.dead and e != game.me and e.p.distance_squared_to(eye) < 1600:
				var f := e.aim()
				var o := e.eye() + e.side() * 0.4 - Vector3(0, 0.2, 0)
				var far := 14.0
				if game.world.trace(o, f, far):
					far = game.world.hit_t
				l.append([o + f * maxf(0.3, far - 1.2), 6.5, Vector3(0.9, 0.82, 0.62)])
				beam(o + f * 0.5, o + f * minf(far, 7), 0.28, Color(1, 0.93, 0.7), 0.07)
				sprite(o + f * 0.55, 0.3, Color(1, 0.93, 0.7), 0.5)
	l.sort_custom(by)
	if game.on and game.hunter != null and game.hunter.out: # it swallows the light around it
		l.insert(0, [game.hunter.p, 13.0, Vector3(-0.55, -0.55, -0.5)])
	for i in 8:
		var p := Vector4.ZERO
		var c := Vector4.ZERO
		if i < l.size():
			p = Vector4(l[i][0].x, l[i][0].y, l[i][0].z, l[i][1])
			c = Vector4(l[i][2].x, l[i][2].y, l[i][2].z, 0)
		RenderingServer.global_shader_parameter_set("fin_lp%d" % i, p)
		RenderingServer.global_shader_parameter_set("fin_lc%d" % i, c)


func _draw_arena() -> void:
	var w := game.world
	_amb = (w.amb * 1.5 + Vector3.ONE * (0.06 if w.dark else 0.35)) * dim
	_arena.visible = w.in_sight(eye, 0)
	if _arena.visible:
		model(w.deco, Transform3D.IDENTITY, _amb, {"wig": Vector4(0, 0, 0, 0.35)})
	for i in w.more.size():
		var seen := w.in_sight(eye, i + 1)
		if i < _halls.size():
			_halls[i].visible = seen
		if seen:
			model(w.more[i], Transform3D.IDENTITY, _amb, {"wig": Vector4(0, 0, 0, 0.35)})
	if w.lava != null:
		model(w.lava, Transform3D.IDENTITY, Vector3.ONE, {"tint": Vector4(0.3, 0.02, 0, 0.13 + 0.13 * sin(now * 1.7) * sin(now * 0.63))})
	if w.glass != null:
		model(w.glass, Transform3D.IDENTITY, Vector3(1.1, 1.15, 1.15), {"a": 0.17, "nofog": 1.0})
	for p in w.pads:
		model(item.pad, place(p.p, atan2(p.p.x - p.t.x, p.p.z - p.t.z)), _amb)
		sprite(p.p + Vector3(0, 0.5, 0), 1.1, Color(1, 0.7, 0.2), (0.3 + 0.15 * sin(now * 5)) * dim)
	for t in w.teles:
		model(item.tele, place(t.p, 0.0 if absf(t.p.z) > absf(t.p.x) else PI / 2), _amb)
		sprite(t.p + Vector3(0, 1.4, 0), 1.5 + 0.1 * sin(now * 5), Color(0.4, 0.95, 0.9), 0.75)
	if game.on and game.cfg.mode == "harpoon":
		return
	var here := (0.5 if w.dark else 1.0) * dim
	for it in w.items:
		if not it.on or it.p.distance_squared_to(eye) > 8100:
			continue
		var k: String = it.k
		var p: Vector3 = it.p + Vector3(0, 0.62 + sin(now * 2.2 + it.p.x) * 0.08, 0)
		var y: float = now * 1.6 + it.p.z
		var c := Color(0.5, 1, 0.8)
		if k == "frenzy":
			c = Color(1, 0.18, 0.43)
			model(item.frenzy, place(p, y, 0, 0, Vector3.ONE * (1 + 0.1 * sin(now * 7))), Vector3.ONE * 1.1 * here)
		elif k[0] == "w":
			c = Weapons.LIST[int(k[1])].colour
			model(gun_mesh[int(k[1])], place(p, y, 0.25, 0, Vector3.ONE * 1.75), Vector3.ONE * 1.15 * here)
		elif k[0] == "a":
			model(item.ammo[int(k[1])], place(it.p + Vector3(0, 0.3, 0), y * 0.4), _amb)
			continue
		else:
			if k[0] == "h":
				c = Color(1, 0.8, 0.35)
			model(item[k], place(p, y), Vector3.ONE * 1.1 * here)
			if k == "h25" or k == "s5":
				continue
		sprite(p, 1.9 if k == "frenzy" else 1.05, c, (0.55 if k == "frenzy" else 0.28) * dim)


# how far behind the middle of a fish its tail ends
static func tail(m: Mesh) -> float:
	return m.get_aabb().end.z * 0.95


func fish_place(e: Swimmer) -> Transform3D:
	var roll := clampf(e.v.dot(e.side()) * -0.028, -0.35, 0.35)
	return place(e.p + e.so + Vector3(0, 0.95 + sin(e.wig * 0.35) * 0.05 + e.step, 0), e.yaw, e.pitch * 0.7, roll, Vector3.ONE * (1.38 if e.puff > 0 else 1.0))


# mark is the number of its outline, from 1 on, or 0 for none
func _draw_fish(t: Transform3D, fi: int, gun: int, wig: float, amb: Vector3, o: Dictionary, mark := 0, line := Color.WHITE, wear := {}) -> void:
	var f: Dictionary = game.fish[fi]
	var with := o.duplicate()
	with.wig = Vector4(wig * 1.6, f.get("wig", 0.1), 4.4 if f.id == "eel" else 2.3, 0)
	if o.get("a", 1.0) < 1 or line.a < 0.02:
		mark = 0 # nobody gives a hidden anglerfish away
	if game.on and game.unarmed() and dim < 0.3:
		mark = 0 # and no line gives anybody away in the dark
	if mark:
		with.mark = mark
		o = o.duplicate()
		o.mark = mark
	model(fish_mesh[fi], t, amb, with)
	var s := 0.6 if f.id in ["blob", "puffer"] else (0.42 if f.id == "hammer" else 0.36)
	var held := t * place(Vector3(s, -0.22, -0.35), 0, 0, 0, Vector3.ONE * 1.35)
	var tool := gun_mesh[gun]
	if game.on and game.unarmed():
		tool = torch_mesh
	model(tool, held, amb, o)
	if mark:
		ring(fish_mesh[fi], t, mark, line, with.wig)
		if gun != Weapons.NET: # a line round every string would hide the net
			ring(tool, held, mark, line)
	for q in Wardrobe.parts(wear, f.id, now):
		model(q[0], t * q[1], amb, o)
		if mark and q[2] == "hat":
			ring(q[0], t * q[1], mark, line)


func line_of(e: Swimmer) -> Color:
	var c := line_colour
	if game.cfg.mode == "team":
		c = TEAM_COLOURS[e.team]
	elif line_own:
		c = Color(e.f.col)
	return Color(c, line_alpha)


func _draw_match() -> void:
	var me := game.me
	var mark := 0
	for e in game.ents:
		if e.dead or e == me:
			continue
		var o := {}
		if e.cloak > 0:
			o.a = 0.1
		if e.fz > 0:
			o.tint = Vector4(1, 0.12, 0.4, 0.3 + 0.15 * sin(now * 12))
		if e.flash > 0:
			o.tint = Vector4(1, 1, 1, 0.55)
		elif e.safe > 0:
			o.tint = Vector4(0.6, 1, 1, 0.35)
		mark += 1
		_draw_fish(fish_place(e), e.fi, e.w, e.wig, _light_on(e), o, mark, line_of(e), e.wear)
		if game.cfg.mode == "team":
			sprite(e.p + Vector3(0, 2.25, 0), 0.16, TEAM_COLOURS[e.team], 1, 4)
		if e.mz > 0 and e.w:
			sprite(game.muzzle(e), 0.5, Weapons.LIST[e.w].colour, 0.9)
		if me.scent > 0 and game.foe(me, e) and _n2 < 38:
			_write(_buf2, _n2 * FLOATS, e.mid(), Vector3.RIGHT, 1.3, Color(1, 0.25, 0.2), 0.55, 0, false)
			_write(_buf2, (_n2 + 1) * FLOATS, e.mid(), Vector3.RIGHT, 0.9, Color(1, 0.45, 0.3), 0.7, 5, false)
			_n2 += 2
	for s in game.shots:
		var p := game.shot_pos(s)
		var y := atan2(-s.v.x, -s.v.z)
		var x := atan2(s.v.y, Vector2(s.v.x, s.v.z).length())
		if s.w == Weapons.TORPEDO:
			model(item.torp, place(p, y, x, s.t * 6, Vector3.ONE * 1.15), Vector3.ONE * 1.2)
			var b: Vector3 = p - s.v.normalized() * 0.45
			sprite(b, 0.55, Color(1, 0.6, 0.25), 0.9)
			sprite(b, 0.2, Color(1, 1, 0.8))
		elif s.w == Weapons.URCHIN:
			model(item.urchin, place(p, s.r + s.t * 4, s.t * 5, 0, Vector3.ONE * 1.1), Vector3(1.2, 1.1, 1.4), {"tint": Vector4(1, 0.3, 0.3, 0.5 if s.l < 0.8 and fmod(s.l * 10, 2) < 1 else 0.0)})
			sprite(p, 0.5, Weapons.LIST[3].colour, 0.3)
		else:
			sprite(p, 0.42, Weapons.LIST[7].colour, 0.95)
			sprite(p, 0.16, Color(0.9, 1, 1))
	for q in bones:
		model(item.bones, place(q[0], q[2], q[3], q[3] * 0.6, Vector3.ONE * minf(1, q[4])), _amb)


# the fish turning beside the menu
func _draw_shown(dt: float) -> void:
	_shown.wig += dt * 6
	_shown.t += dt
	var l := (game.world.light_at(_shown.p) * 1.05 + Vector3.ONE * (0.035 if game.world.dark else 0.12)).min(Vector3.ONE * 1.7)
	var turn: float = cy + PI + 0.75 + sin(_shown.t * 0.45) * 0.75
	var at: Vector3 = _shown.p + Vector3(0, sin(_shown.wig * 0.35) * 0.05, 0)
	_draw_fish(place(at, turn, 0, 0, Vector3.ONE * show_size), my_fish, Weapons.TORPEDO, _shown.wig, l, {}, 1, Color(Color(game.fish[my_fish].col) if line_own else line_colour, line_alpha), show_wear)
	if show_wear.has("trail"):
		var ahead := Swimmer.dir(turn, 0)
		Wardrobe.leave(show_wear.trail, dt, self, at - ahead * tail(fish_mesh[my_fish]) * show_size, ahead * -3.2 * show_size, show_size)


# your own weapon, drawn small and close so that it never sinks into a wall
func _draw_hand() -> void:
	var me := game.me
	var sp := Vector2(me.v.x, me.v.z).length()
	var bt := me.wig * 0.75 if me.ground else 0.0
	var sw := sin(clampf(me.sw / 0.32, 0, 1) * PI) * 0.45 if me.sw > 0 else 0.0
	var kk := me.kick
	var bare: bool = game.unarmed()
	var net := me.w == Weapons.NET and not bare
	var slap := sin(clampf(1 - me.cool / 0.5, 0, 1) * PI) if net and me.cool > 0 else 0.0
	var p := Vector3(0.27 + cos(bt) * 0.006 * sp * 0.12 - (-0.06 + slap * 0.42 if net else 0.0), -0.27 + (0.02 + slap * 0.13 if net else 0.0) - absf(sin(bt)) * 0.008 * sp * 0.12 - sw + clampf(-me.v.y * 0.002, -0.03, 0.03), -0.66 + (-slap * 0.2 if net else kk * 0.09))
	var t := place(p, -0.12 + slap * 0.85 if net else 0.05, 0.5 - slap * 0.75 - sw * 0.7 if net else kk * 0.12 - sw * 0.7, -0.25 + slap * 0.9 if net else 0.0)
	# it keeps the same shape whatever the field of view
	var wide := tan(deg_to_rad(cam.fov) / 2) / tan(0.475)
	var root := Transform3D(cam.transform.basis * Basis.from_scale(Vector3(wide, wide, 1) * 0.3), eye)
	var amb := _light_on(me) + (Vector3.ONE * 0.8 if me.mz > 0 else Vector3.ZERO)
	var o := {"nofog": 1.0, "lamps": 0.0}
	if me.cloak > 0:
		o.a = 0.25
	if me.fz > 0:
		o.tint = Vector4(1, 0.12, 0.4, 0.3)
	if me.puff > 0:
		o.tint = Vector4(1, 0.85, 0.3, 0.35)
	model(hand_mesh[me.fi], root * t * place(Vector3(0, -0.03, 0.12)), amb, o)
	if bare:
		amb = amb.max(Vector3.ONE * (0.32 if torch_on else 0.04)) # a little of it falls back on your hand
		model(torch_mesh, root * t, amb, o)
		return
	model(gun_mesh[me.w], root * t, amb, o)
	if me.mz > 0 and me.w and me.w != Weapons.EEL:
		var m := root * Vector3(p.x - 0.01, p.y + 0.02, p.z - 0.62)
		sprite(m, (0.16 + randf() * 0.07) * 0.3 * wide, Weapons.LIST[me.w].colour)
		sprite(m, 0.07 * 0.3 * wide, Color(1, 1, 0.9))


func _draw_effects() -> void:
	for f in fxs:
		var k: float = f[4] / f[5]
		var c: Color = f[3]
		match f[0]:
			"rail":
				beam(f[1], f[2], 0.05 + 0.09 * (1 - k), c, k)
				beam(f[1], f[2], 0.03, Color.WHITE, k * k)
				var d: Vector3 = f[2] - f[1]
				var n := mini(60, int(d.length() * 2))
				d = d.normalized()
				var u := Vector3(d.z + 0.01, 0, -d.x).normalized()
				var v := d.cross(u)
				for i in n:
					sprite(f[1] + d * (i * 0.5) + (u * cos(i * 0.9) + v * sin(i * 0.9)) * (0.12 + 0.25 * (1 - k)), 0.09, c, k, 1)
			"trace":
				beam(f[1], f[2], 0.025, c, k * 0.8)
			"bolt":
				var s: Vector3 = game.muzzle(game.me) if f[7] != null and f[7] == game.me and not game.me.dead else f[1]
				var q := s
				var n := maxi(3, int(s.distance_to(f[2]) * 0.9))
				for i in range(1, n + 1):
					var j := 0.0 if i == n else (0.35 if f[8] else 0.17)
					var r := s.lerp(f[2], i / float(n)) + Vector3(randf_range(-j, j), randf_range(-j, j), randf_range(-j, j))
					beam(q, r, 0.13 if f[8] else 0.08, c, k)
					beam(q, r, 0.025, Color.WHITE, k)
					q = r
				sprite(f[2], 0.5, c, 0.8 * k)
			"ring":
				sprite(f[1], f[6] * (1 - k * k), c, k * 0.8, 5)
				sprite(f[1], f[6] * 0.75 * k, c, k * k)
			"flat":
				sprite(f[1], f[6] * (1 - k * k), c, k, 5, true)
	for q in parts:
		sprite(q[0], q[2], q[3], minf(1, q[4] / q[5] * 1.6), q[6])
	for b in _specks: # specks that are always around you
		var x: float = eye.x + wrapf(b[0] * 26 - eye.x, -26, 26) + sin(now + b[1] * 9) * 0.2
		var z: float = eye.z + wrapf(b[2] * 26 - eye.z, -26, 26)
		sprite(Vector3(x, eye.y - 7 + fposmod(b[1] * 20 + now * (0.4 + b[3] * 9) - eye.y, 20) * 0.8, z), b[3], Color(0.7, 0.95, 1), 0.16 if game.world.dark else 0.6, 1)


# snow that falls everywhere but under a roof
func _draw_snow() -> void:
	var w := game.world
	for i in _flakes.size():
		var b: Vector3 = _flakes[i]
		var x := eye.x + wrapf(b.x * 34 + now * 0.5 - eye.x, -17, 17) + sin(now * 0.7 + i) * 0.4
		var z := eye.z + wrapf(b.z * 34 + sin(now * 0.05) * 4 - eye.z, -17, 17) + cos(now * 0.6 + i * 1.7) * 0.4
		var y := eye.y + wrapf(b.y * 18 - now * (0.7 + 0.5 * fposmod(b.x * 7, 1)) - eye.y, -7, 11)
		if y > w.roof_at(x, z):
			sprite(Vector3(x, y, z), 0.035 + 0.035 * fposmod(b.z * 9, 1), Color(0.95, 0.98, 1), 0.95, 2)


# The Undertow: a head with too many teeth in a cloud that swallows light, and arms of smoke behind it
func _draw_hunter() -> void:
	var h := game.hunter
	if deep.is_empty():
		DeepCreatures.make(deep)
	var f := _facing(h.p, eye)
	var near := dread
	var at := h.p + Vector3(0, 0.25 + 0.12 * sin(now * 1.7), 0)
	var root := place(at, f.x + 0.12 * sin(now * 0.9), clampf(f.y, -0.5, 0.5), 0.1 * sin(now * 1.3), Vector3(0.72, 0.95, 0.72))
	var o := {"nofog": 1.0, "tint": Vector4(0.004, 0.003, 0.008, 0.85 - 0.4 * near)}
	var d := h.p - eye
	if torch_on and d.length() < 24 and d.normalized().dot(-cam.global_transform.basis.z) > 0.93:
		o.tint.w = 0.25 # caught in the light
	var amb := Vector3(0.5, 0.42, 0.45)
	var open := 0.22 + 0.5 * near + 0.1 * sin(now * 5)
	var toward := (eye - at).normalized()
	var side := toward.cross(Vector3.UP).normalized()
	# the cloud, behind the face as you see it
	for i in 34:
		var a := i * 2.4 + now * (0.35 + 0.02 * i)
		var r := 0.35 + 0.95 * fposmod(i * 0.618, 1.0)
		var q := at - toward * (0.55 + 0.4 * sin(a * 0.7)) + side * cos(a) * r + Vector3(0, sin(a) * r * 1.15 - 0.1, 0)
		sprite(q, 0.85 + 0.35 * sin(i + now * 0.9), Color(0.006, 0.004, 0.012), 0.72, 2)
	for i in 9: # arms that trail after it and feel along floor and ceiling
		var a := i * TAU / 9 + 0.3 * sin(now * 0.8 + i)
		var last := at - toward * 0.4
		for j in range(1, 9):
			var l := j * 0.42
			var q := at - toward * (0.4 + l * 0.35) - h.v * 0.03 * j + side * cos(a + 0.25 * sin(now * 2 - j * 0.6 + i)) * l + Vector3(0, sin(a + 0.25 * cos(now * 1.7 - j * 0.6 + i)) * l * 0.8, 0)
			sprite(last.lerp(q, 0.5), 0.34 - 0.024 * j, Color(0.004, 0.003, 0.008), 0.95, 2)
			sprite(q, 0.32 - 0.026 * j, Color(0.004, 0.003, 0.008), 0.95, 2)
			last = q
	model(deep.head, root, amb, o)
	model(deep.jaw, root * place(Vector3(0, -0.05, 0.35), 0, -open) * place(Vector3(0, 0.05, -0.35)), amb, o)
	for s in [-1.0, 1.0]:
		var e: Vector3 = root * Vector3(s * 0.42, 0.38, -0.98)
		var g := _facing(e, eye)
		model(deep.eye, place(e, g.x, g.y, 0, Vector3.ONE * (0.12 if s > 0 else 0.1)), Vector3.ONE, {"nofog": 1.0})
		sprite(e + toward * 0.12, 0.42, Color(1, 0.85, 0.6), 0.3 + 0.25 * near)


# ---------- The Bottom ----------

# where the smiler is, how big, how far open its mouth, and how clearly you see it
func _smile() -> Array:
	var a := 0.55 * sin(now * 0.045)
	var home := Vector3(sin(a) * 85, 12.5 + sin(now * 0.31) * 1.3, -cos(a) * 85)
	if lunge <= 0:
		var k := clampf(stare / 5, 0, 1)
		return [home, 13.0, k * 0.16, 0.34 + 0.5 * k]
	var k := clampf(lunge / 0.85, 0, 1)
	var e := k * k * k
	var to := eye + Swimmer.dir(cy, cx) * lerpf(85, 3.4, e) + Vector3(0, 2.5 * e, 0)
	return [home.lerp(to, clampf(k * 3, 0, 1)), lerpf(13, 4.4, e), 0.16 + 0.95 * minf(1, k * 1.5), 1.0]


static func _facing(a: Vector3, b: Vector3) -> Vector2:
	var d := b - a
	return Vector2(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))


func _draw_deep() -> void:
	for j in jellies:
		var b := 1 + 0.13 * sin(now * 2.1 + j.i * 2)
		model(deep.jelly, place(j.p, j.i + now * 0.1, 0.12 * sin(now * 0.5 + j.i), 0, Vector3(b, 2 - b, b)), Vector3.ONE * 0.4, {"tint": Vector4(j.c.r, j.c.g, j.c.b, 0.45)})
		sprite(j.p + Vector3(0, 0.1, 0), 1.7, j.c, 0.16)
	for m in motes:
		for i in 15:
			var a := i * 2.4 + now * (0.12 + (i % 3) * 0.05)
			var r := 0.35 + ((i * 7) % 11) * 0.17
			sprite(m.p + Vector3(cos(a) * r, ((i * 5) % 9 - 4) * 0.2 + 0.25 * sin(now * 0.7 + i), sin(a) * r), 0.07 + 0.045 * ((i * 3) % 4), m.c, 0.55 + 0.4 * sin(now * 1.3 + i * 1.7))
		sprite(m.p, 2, m.c, 0.1)
	for g in game.world.kit.glow:
		sprite(Vector3(g[0], g[1] + 0.7, g[2]), 1.3, Color(g[3][0], g[3][1], g[3][2]), 0.13)
	# the squid goes round once every minute and a half
	var a := now * TAU / 90
	squid = Vector3(cos(a) * 43, 15 + 4 * sin(now * 0.13), sin(a) * 43)
	model(deep.squid, place(squid, atan2(sin(a), -cos(a)), 0.12 * sin(now * 0.21), 0.35 * sin(now * 0.17), Vector3.ONE * 1.15), Vector3(0.3, 0.42, 0.5), {"nofog": 1.0, "wig": Vector4(now * 1.5, 1.5, 0.34, 0), "tint": Vector4(0.004, 0.012, 0.02, 0.72)})
	var q := _smile()
	smiler = q[0]
	var f := _facing(q[0], eye)
	var comes := lunge > 0
	var turn := 0.0 if comes else 0.3 * sin(now * 0.11) + 0.1
	var root := place(q[0], f.x + turn, f.y + (0.12 * q[2] if comes else 0.0), 0.0 if comes else 0.09 * sin(now * 0.07), Vector3.ONE * q[1])
	var amb := Vector3(0.85, 0.6, 0.55) if comes else Vector3(0.34, 0.36, 0.4)
	var o := {"nofog": 1.0, "tint": Vector4(0.004, 0.006, 0.01, 1 - q[3])}
	var eyes := []
	for s in [-1.0, 1.0]:
		var e: Vector3 = root * Vector3(s * 0.42, 0.4, -0.93)
		var g := _facing(e, eye)
		eyes.append(place(e, g.x, g.y, 0, Vector3.ONE * q[1] * (0.2 if s > 0 else 0.18)))
	var jaw := root * place(Vector3(0, -0.05, 0.35), 0, -q[2]) * place(Vector3(0, 0.05, -0.35))
	# once it comes, everything is drawn a tenth of the size and ten times closer, so no rock can hide it
	var near := Transform3D(Basis.from_scale(Vector3.ONE * 0.1), eye * 0.9) if comes else Transform3D.IDENTITY
	model(deep.head, near * root, amb, o)
	model(deep.jaw, near * jaw, amb, o)
	var eo := {"nofog": 1.0, "tint": Vector4(0.004, 0.006, 0.01, (1 - q[3]) * 0.8)}
	for e in eyes:
		model(deep.eye, near * e, amb, eo)
