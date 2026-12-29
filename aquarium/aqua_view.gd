# Draws the tank and moves what is in it: fish, food, bubbles, the shaker and the hatching egg.
# What the fish are and how they feel is decided in AquaSim; here they only act it out.
class_name AquaView
extends View

signal ate(f: Dictionary, pay: float, at: Vector3)
signal hatched(f: Dictionary)

const FLOOR := 0.35
const TOP := 8.7 # the surface of the water
const LOW := Vector3(-7.7, 0.7, -1.9)
const HIGH := Vector3(7.7, 8.1, 1.9)

var sim: AquaSim
var sound := func(_n: String, _v := 1.0, _r := 1.0): pass
var arena_fish: Array[ArrayMesh] = [] # the models of the arena, shared with it

var actors := {} # fish id: where it is and what it is up to
var victims: Array = [] # [fish, actor, who eats it, seconds]
var pellets: Array = [] # [place, speed, in the water, age, lies on the ground]
var tool_ := "" # "feed", "clean" or ""
var pointer := Vector3(0, 11, 0) # where the mouse points, on the plane of the tool
var wiping := false
var carried := {} # a decoration being placed: {id, x, z}
var picked := 0 # id of the fish that is looked at

var shaker := {"p": Vector3(0, 11, 0), "v": Vector3.ZERO, "a": 2.6, "w": 0.0, "due": 0.0, "way": 0.0}
var birth := {} # the hatching: {egg, t, fish, beat}
var flash := 0.0

var _meshes := {}
var _index := {}
var _fancy: Array = []
var _fancy_n := 0
var _ghosts: Array = []
var _ghosts_n := 0
var _glass := MeshInstance3D.new()
var _back := MeshInstance3D.new()
var _algae := Image.create_empty(AquaSim.COLS, AquaSim.ROWS, false, Image.FORMAT_RF)
var _algae_t: ImageTexture
var _shells: Array = [] # [place, speed, turn, life]
var _light := Vector3.ONE
var _sponge := Vector3(0, 5, 3.3)
var _murk := 0.0
var _slow := 0.0


func _ready() -> void:
	for n in [_arena, _sky, _stream, crt]:
		n.free()
	cam.near = 0.1
	cam.far = 90
	cam.fov = 34
	cam.rotation_order = EULER_ORDER_YXZ
	add_child(cam)
	_sprites(_mm, SPRITES, "res://shaders/sprite.gdshader", 2)
	_sprites(_mm_through, 40, "res://shaders/sprite_through.gdshader", 3)
	_buf.resize(SPRITES * FLOATS)
	_buf2.resize(40 * FLOATS)
	var q := QuadMesh.new()
	q.size = Vector2(90, 50)
	_back.mesh = q
	_back.position = Vector3(0, 6, -3)
	_back.material_override = _mat("res://shaders/aqua_back.gdshader")
	add_child(_back)
	q = QuadMesh.new()
	q.size = Vector2(17.5, 9.0)
	_glass.mesh = q
	_glass.position = Vector3(0, 4.5, 2.95)
	_glass.material_override = _mat("res://shaders/aqua_glass.gdshader", 4)
	_algae_t = ImageTexture.create_from_image(_algae)
	_glass.material_override.set_shader_parameter("algae", _algae_t)
	add_child(_glass)
	_aim(0)


func mesh(id: String) -> ArrayMesh:
	if not _meshes.has(id):
		match id:
			"tank": _meshes[id] = AquaModels.tank()
			"shaker": _meshes[id] = AquaModels.shaker()
			"sponge": _meshes[id] = AquaModels.sponge()
			"poop": _meshes[id] = AquaModels.poop()
			"pellet": _meshes[id] = AquaModels.pellet()
			"shell": _meshes[id] = AquaModels.shell()
			"lion": _meshes[id] = AquaModels.lionfish()
			_: _meshes[id] = AquaModels.decor(id)
	return _meshes[id]


func egg_mesh(e: Dictionary) -> ArrayMesh:
	var kind: int = AquaData.species(e.sp).rare
	var k := "egg%d%d" % [kind, e.id % 4]
	if not _meshes.has(k):
		_meshes[k] = AquaModels.egg(kind, e.id % 4)
	return _meshes[k]


# ---------- fish ----------

func actor(f: Dictionary) -> Dictionary:
	if not actors.has(f.id):
		var p := Vector3(clampf(f.x + randf_range(-1, 1), -7, 7), randf_range(1.5, 7), randf_range(-1.5, 1.5))
		actors[f.id] = {"p": p, "v": Vector3.ZERO, "yaw": randf() * TAU, "pitch": 0.0, "roll": 0.0, "wig": randf() * 9, "goal": p, "think": 0.0, "act": "", "with": 0, "t": 0.0, "smile": 0.0, "big": 1.0}
	return actors[f.id]


func length(f: Dictionary) -> float:
	return AquaData.species(f.sp).size * lerpf(0.28, 1, f.grow) * 0.92


# somebody does something to somebody: fight, love or eat
func act(what: String, a: Dictionary, b: Dictionary, secs := 2.2) -> void:
	for q in [[a, b], [b, a]]:
		if q[0].is_empty() or q[1].is_empty():
			continue
		var m := actor(q[0])
		m.act = what
		m.with = q[1].id
		m.t = secs


func eaten(by: Dictionary, f: Dictionary) -> void:
	victims.append([f, actor(f), by.id, 3.0])
	actors.erase(f.id)
	var m := actor(by)
	m.act = "eat"
	m.with = f.id
	m.t = 3.0


func _move_fish(f: Dictionary, dt: float, near: Array) -> void:
	var m := actor(f)
	var s := length(f)
	var kind := AquaData.species(f.sp)
	if f.dead: # it floats up, belly first
		m.v = m.v.lerp(Vector3(sin(now * 0.4 + f.id) * 0.1, 0.5 if m.p.y < TOP - 0.25 else 0.0, 0), 1 - exp(-dt * 2))
		m.p += m.v * dt
		m.p.y = minf(m.p.y, TOP - 0.2 + sin(now * 1.4 + f.id) * 0.04)
		m.roll = lerpf(m.roll, PI, 1 - exp(-dt))
		m.pitch = lerpf(m.pitch, 0, 1 - exp(-dt))
		return
	var pace: float = 1.25 * kind.speed * lerpf(0.75, 1, f.grow) * (0.55 + 0.45 * f.happy / 100) * (0.6 + 0.4 * f.health / 100)
	var hurry := 1.0
	m.t -= dt
	m.think -= dt
	if m.t <= 0:
		m.act = ""
	var goal: Vector3 = m.goal
	var food := -1
	if sim.hungry(f) and m.act == "" and f.grief <= 0:
		var best := 1e9
		for i in pellets.size():
			if pellets[i][2]:
				var d: float = pellets[i][0].distance_squared_to(m.p)
				if d < best:
					best = d
					food = i
	if food >= 0:
		goal = pellets[food][0]
		hurry = 1.5 + 1.4 * (1 - f.full)
		var mouth: Vector3 = m.p + Swimmer.dir(m.yaw, m.pitch) * s * 0.7
		if minf(mouth.distance_to(goal), m.p.distance_to(goal)) < 0.22 + s * 0.35:
			var at: Vector3 = pellets[food][0]
			pellets.remove_at(food)
			ate.emit(f, sim.eat(f), at)
			m.big = 1.12
	elif m.act != "":
		var o: Dictionary = actors.get(m.with, {})
		if m.act == "eat":
			for q in victims:
				if q[0].id == m.with:
					goal = q[1].p
					hurry = 3.4
		elif not o.is_empty():
			if m.act == "fight":
				# both circle and dash at each other
				goal = o.p + Vector3(sin(now * 7 + f.id * 2) * 1.1, cos(now * 6 + f.id) * 0.7, sin(now * 4 + f.id))
				hurry = 3.0
			else:
				goal = o.p + Vector3(cos(now * 2.4 + (PI if f.id > m.with else 0.0)) * 1.0, sin(now * 2.4 + (PI if f.id > m.with else 0.0)) * 0.8, 0)
				hurry = 1.6
	elif f.grief > 0:
		if m.think <= 0:
			m.think = randf_range(6, 12)
			m.goal = Vector3(randf_range(-6, 6), 0.75, randf_range(-1.6, 0))
		hurry = 0.3
	elif m.think <= 0:
		m.think = randf_range(1.6, 5)
		m.goal = Vector3(randf_range(LOW.x, HIGH.x), randf_range(1.0, 7.8), randf_range(LOW.z, HIGH.z))
		if f.sp == "blob" or f.sp == "angler":
			m.goal.y = randf_range(0.8, 3.6)
		if f.sp == "flying":
			m.goal.y = randf_range(4.5, 8.1)
		var friend := {}
		if f.mate != 0 and randf() < 0.65:
			friend = actors.get(f.mate, {})
		elif sim.small(f) and not f.parents.is_empty() and randf() < 0.7:
			friend = actors.get(f.parents.pick_random(), {})
		elif randf() < 0.3:
			for o in near:
				if o.id != f.id and not o.dead and sim.bond(f, o).s > 25:
					friend = actor(o)
		if not friend.is_empty():
			m.goal = friend.p + Vector3(randf_range(-1, 1), randf_range(-0.7, 0.7), randf_range(-0.8, 0.8))
	var to: Vector3 = goal - m.p
	var far: float = to.length()
	var want: Vector3 = to / maxf(far, 0.01) * pace * hurry * clampf(far * 0.9, 0.12, 1)
	if not birth.is_empty(): # everybody makes room for the newcomer
		var d := Vector2(m.p.x - birth.p.x, m.p.y - birth.p.y)
		if d.length() < 4.2:
			want += Vector3(d.x, d.y, 0).normalized() * (4.2 - d.length()) * 1.5
		want.z -= 1.5
	# keep a little distance, and more from enemies
	for o in near:
		if o.id == f.id or o.dead or m.act != "":
			continue
		var d: Vector3 = m.p - actor(o).p
		var l := d.length()
		var space := (s + length(o)) * 0.55
		if sim.enemies(f, o):
			space += 1.6
		if l < space and l > 0.001:
			want += d / l * (space - l) * 1.6
	m.v = m.v.lerp(want, 1 - exp(-dt * (1.6 + hurry)))
	m.p += m.v * dt
	m.p = m.p.clamp(LOW + Vector3(s * 0.3, s * 0.15, 0), HIGH - Vector3(s * 0.3, 0, 0))
	var v: Vector3 = m.v
	if Vector2(v.x, v.z).length() > 0.06:
		# seen from the side as long as it can, so that everybody has a good view
		var turn := atan2(-v.x, -v.z * 0.45)
		if f.sp == "smiler":
			turn = lerp_angle(turn, PI, 0.42)
		m.yaw = lerp_angle(m.yaw, turn, 1 - exp(-dt * 3.2 * (0.7 + 0.3 * hurry)))
	m.pitch = lerpf(m.pitch, clampf(v.y / maxf(0.6, v.length()), -0.7, 0.7) * 0.8 - (0.25 if f.grief > 0 else 0.0), 1 - exp(-dt * 4))
	m.roll = lerpf(m.roll, 0.0, 1 - exp(-dt * 3))
	m.big = lerpf(m.big, 1.0, 1 - exp(-dt * 8))
	m.wig += dt * (3.5 + v.length() * 4.5)
	if f.trail != "" and v.length() > 0.35:
		Wardrobe.leave(f.trail, dt * 0.7, self, m.p - Swimmer.dir(m.yaw, m.pitch) * s * (1.2 if f.sp == "smiler" else tail(fish_mesh_of(f.sp))), v * -0.1, s * 0.8)
	if randf() < dt * 0.12:
		part(m.p + Swimmer.dir(m.yaw, 0) * s * 0.8, Vector3(0, 0.9, 0), randf_range(0.04, 0.09), Color(0.8, 1, 1), 5, 1, -0.6)


func fish_mesh_of(sp: String) -> ArrayMesh:
	if sp == "lion":
		return mesh("lion")
	if _index.is_empty():
		var l := FishData.list()
		for i in l.size():
			_index[l[i].id] = i
	return arena_fish[_index.get(sp, 0)]


func _dress(f: Dictionary, t: Transform3D, o: Dictionary) -> void:
	var with := {"amb": o.amb, "grey": o.grey}
	for q in Wardrobe.parts(AquaSim.outfit(f), f.sp, now):
		thing(q[0], t * q[1], with)


# draws a fish anywhere, also in the hatching
func draw_fish(f: Dictionary, t: Transform3D, wig: float, smile := 0.0) -> void:
	var o := {"amb": _light * 1.12, "look": {"": 0.0, "reverse": 1.0, "holo": 2.0, "ghost": 3.0}[f.var]}
	o.grey = 0.9 if f.dead else clampf(maxf(0.6 if f.grief > 0 else 0.0, 1 - f.health / 70.0), 0, 0.8)
	if f.hurt > 3500:
		o.tint = Vector4(1, 0.2, 0.15, 0.25)
	_dress(f, t, o)
	if f.sp == "smiler":
		if deep.is_empty():
			DeepCreatures.make(deep)
		var head := t * place(Vector3.ZERO, 0, 0, 0, Vector3.ONE * 0.78)
		var jaw := head * place(Vector3(0, -0.05, 0.35), 0, -smile) * place(Vector3(0, 0.05, -0.35))
		thing(deep.head, head, o, f.var == "ghost")
		thing(deep.jaw, jaw, o, f.var == "ghost")
		for s in [-1.0, 1.0]:
			var e: Vector3 = head * Vector3(s * 0.42, 0.4, -0.93)
			var d := cam.position - e
			var k: float = t.basis.get_scale().x * 0.78
			thing(deep.eye, place(e, atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()), 0, Vector3.ONE * k * (0.2 if s > 0 else 0.18)), o, false)
		return
	o.wig = Vector4(wig * 1.6, 0.0 if f.dead else (0.05 if f.sp == "blob" else 0.1), 4.4 if f.sp == "eel" else 2.3, 0)
	thing(fish_mesh_of(f.sp), t, o, f.var == "ghost")
	if f.sp == "angler" and not f.dead:
		var bulb := t * Vector3(0, 0.62, -1.15)
		sprite(bulb, 0.5 * t.basis.get_scale().x, Color(0.6, 1, 0.75), 0.7)
	if f.var == "holo":
		for i in 3:
			var a: float = now * 1.3 + i * 2.1 + f.id
			sprite(t * Vector3(sin(a * 1.7) * 0.4, cos(a) * 0.4, sin(a * 0.8) * 0.9), 0.1, Color.from_hsv(fmod(a * 0.2, 1), 0.4, 1), 0.5 + 0.5 * sin(a * 5))


func thing(m: Mesh, t: Transform3D, o: Dictionary, see_through := false) -> void:
	var list := _ghosts if see_through else _fancy
	var n := _ghosts_n if see_through else _fancy_n
	if see_through:
		_ghosts_n += 1
	else:
		_fancy_n += 1
	if n >= list.size():
		var node := MeshInstance3D.new()
		node.material_override = _mat("res://shaders/aqua_ghost.gdshader" if see_through else "res://shaders/aqua_fish.gdshader", 1 if see_through else 0)
		node.extra_cull_margin = 4
		add_child(node)
		list.append([node, node.material_override, {}])
	var q: Array = list[n]
	q[0].visible = true
	if q[0].mesh != m:
		q[0].mesh = m
	q[0].transform = t
	_param(q, "amb", o.get("amb", _light))
	_param(q, "wig", o.get("wig", Vector4.ZERO))
	_param(q, "tint", o.get("tint", Vector4.ZERO))
	_param(q, "look", o.get("look", 0.0))
	_param(q, "grey", o.get("grey", 0.0))
	_param(q, "crack", o.get("crack", 0.0))
	_param(q, "inner", o.get("inner", Vector3.ONE))


# ---------- the shaker and the food ----------

func _move_shaker(dt: float) -> void:
	# a tin on a spring: it lags behind the hand, swings, and spills when it is jerked
	var n := maxi(1, ceili(dt / 0.008))
	var h := dt / n
	for i in n:
		var to := Vector3(clampf(pointer.x, -7.6, 7.6), clampf(pointer.y, 9.9, 11.2), 0)
		var push: Vector3 = (to - shaker.p) * 260.0 - shaker.v * 17.0
		shaker.v += push * h
		shaker.p += shaker.v * h
		var lean: float = 2.75 + clampf(shaker.v.x * 0.05, -0.7, 0.7)
		shaker.w += ((lean - shaker.a) * 190.0 - shaker.w * 13.0) * h
		shaker.a += shaker.w * h
		var jerk := push.length()
		if jerk > 70:
			shaker.due += (jerk - 70) * h * 0.11
		var way := signf(shaker.v.y + shaker.v.x * 0.5)
		if way != shaker.way and shaker.v.length() > 5:
			shaker.way = way
			sound.call("ammo", 0.5, randf_range(1.3, 1.6))
	shaker.due = minf(shaker.due, 6)
	while shaker.due >= 1:
		shaker.due -= 1
		if pellets.size() < 140:
			var out := place(shaker.p, 0, 0, shaker.a) * Vector3(randf_range(-0.25, 0.25), 0.85, randf_range(-0.25, 0.25))
			pellets.append([out, shaker.v * 0.22 + Vector3(randf_range(-0.7, 0.7), -2.0, randf_range(-0.8, 0.8)), false, 0.0, false])


# one tap, for people who would rather click than shake
func tap() -> void:
	shaker.v += Vector3(randf_range(-3, 3), -20, 0)


func _move_food(dt: float) -> void:
	for i in range(pellets.size() - 1, -1, -1):
		var q: Array = pellets[i]
		q[3] += dt
		if q[2]:
			if not q[4]:
				# sinking: it slows down in the water and drifts from side to side
				var drift := Vector3(sin(now * 1.7 + i * 2.1) * 0.35, -0.75 - 0.2 * sin(i * 1.3), cos(now * 1.3 + i) * 0.2)
				q[1] = q[1].lerp(drift, 1 - exp(-dt * 3.5))
		else:
			q[1].y -= 16 * dt
		q[0] += q[1] * dt
		for a in [0, 2]:
			var wide := 8.4 if a == 0 else 2.6
			if absf(q[0][a]) > wide:
				q[0][a] = clampf(q[0][a], -wide, wide)
				q[1][a] *= -0.4
		if not q[2] and q[0].y < TOP:
			q[2] = true
			q[1] *= 0.3
			sound.call("pop", 0.18, randf_range(1.4, 2.0))
			for k in 3:
				part(q[0], Vector3(randf_range(-0.8, 0.8), randf_range(1, 2.2), randf_range(-0.4, 0.4)), 0.04, Color(0.8, 1, 1), 0.4, 1, 7)
		if q[2] and not q[4] and q[0].y < FLOOR - q[0].z * 0.03:
			q[4] = true
			q[1] = Vector3.ZERO
		if q[3] > 45:
			sim.rot()
			pellets.remove_at(i)


# ---------- cleaning ----------

func _wipe(dt: float) -> void:
	var to := Vector3(clampf(pointer.x, -8.3, 8.3), clampf(pointer.y, 0.3, 8.8), 3.3 if wiping else 3.9)
	var was := _sponge
	_sponge = _sponge.lerp(to, 1 - exp(-dt * 22))
	if not wiping:
		return
	var moved := _sponge.distance_to(was)
	var got := 0.0
	for y in AquaSim.ROWS:
		for x in AquaSim.COLS:
			var c := Vector2((x + 0.5) / AquaSim.COLS * 17.5 - 8.75, 9.0 - (y + 0.5) / AquaSim.ROWS * 9.0)
			var k := clampf(1.5 - c.distance_to(Vector2(_sponge.x, _sponge.y)), 0, 1) * (moved * 1.1 + dt * 0.5)
			var i := y * AquaSim.COLS + x
			if k > 0 and sim.algae[i] > 0:
				got += minf(k, sim.algae[i])
				sim.algae[i] = maxf(0, sim.algae[i] - k)
	if moved > 0.02 and randf() < moved * 3:
		part(_sponge + Vector3(randf_range(-0.6, 0.6), randf_range(-0.4, 0.4), 0.2), Vector3(randf_range(-0.6, 0.6), randf_range(-0.4, 0.7), 0.4), randf_range(0.06, 0.16), Color(0.92, 1, 1), 0.8, 1, 0.8)
	_slow -= dt
	if got > 0.02 and moved > 0.05 and _slow <= 0:
		_slow = 0.16
		sound.call("scale", 0.5, randf_range(0.6, 0.8))
	var on_screen := cam.unproject_position(_sponge)
	var reach := cam.unproject_position(_sponge + Vector3(0.95, 0, 0)).x - on_screen.x
	for i in range(sim.poops.size() - 1, -1, -1):
		if cam.unproject_position(Vector3(sim.poops[i][0], 0.3, sim.poops[i][1])).distance_to(on_screen) < reach:
			burst(Vector3(sim.poops[i][0], 0.4, sim.poops[i][1]), 6, Color(0.55, 0.42, 0.25), 1.6, 0.7, 2, 0.12)
			sim.poops.remove_at(i)
			sound.call("pop", 0.7, 0.8)


# ---------- the hatching ----------

const WARM := 4.6 # seconds until the shell bursts

func start_show(e: Dictionary) -> void:
	birth = {"egg": e, "t": 0.0, "fish": {}, "beat": 0.6, "p": Vector3(e.x, 0.85, 0.6)}


func _run_show(dt: float) -> void:
	birth.t += dt
	var t: float = birth.t
	var home := Vector3(0, 4.4, 2.2)
	if birth.fish.is_empty():
		var kind: int = AquaData.species(birth.egg.sp).rare
		var c := Color(AquaData.RARITY_COLOURS[kind])
		birth.p = birth.p.lerp(home, 1 - exp(-dt * 2.4))
		var k := clampf((t - 0.9) / (WARM - 0.9), 0, 1)
		# a heartbeat that gets faster and louder
		birth.beat -= dt
		if birth.beat <= 0:
			birth.beat = lerpf(0.72, 0.11, k)
			birth.hit = 1.0
			sound.call("land", 0.5 + k * 0.7, 0.5 + k * 0.5)
			if k > 0.3:
				sound.call("tick", 0.4 + k * 0.4, 0.8 + k * 1.2)
				shake = maxf(shake, k * 0.35)
		birth.hit = maxf(0, birth.get("hit", 0.0) - dt * 5)
		# light and dust are drawn in
		for i in int(dt * 60 * (0.3 + 2.2 * k) + randf()):
			var a := randf() * TAU
			var d := Vector3(cos(a), sin(a), randf_range(-0.3, 0.3))
			var far := randf_range(2.6, 4.6)
			part(birth.p + d * far, -d * far * 2.0, randf_range(0.05, 0.13), c, 0.5, 0)
		if t >= WARM:
			var f := sim.hatch(birth.egg.id)
			if f.is_empty():
				birth = {}
				return
			birth.fish = f
			birth.t = 0.0
			flash = 1.0
			shake = 0.8
			sound.call("gib", 1.0, 1.1)
			sound.call(["medal", "frenzy", "mega"][kind], 1.0, 1.0)
			burst(birth.p, 60 + 50 * kind, c, 7, 1.2, 0, 0.3)
			burst(birth.p, 40, Color(0.8, 1, 1), 5, 2.0, 1, 0.16, -2)
			for i in 22:
				var d := Vector3(randf_range(-1, 1), randf_range(-0.3, 1), randf_range(-0.6, 1)).normalized()
				_shells.append([birth.p + d * 0.4, d * randf_range(3, 7), Vector3(randf(), randf(), randf()) * 9, 2.4])
			var m := actor(f)
			m.p = birth.p
			m.goal = birth.p
			hatched.emit(f)


func end_show() -> void:
	if not birth.is_empty() and not birth.fish.is_empty():
		var m := actor(birth.fish)
		m.p = birth.p + Vector3(0, 0, -1.4)
		m.yaw = PI
	birth = {}


func _draw_show() -> void:
	var t: float = birth.t
	# the rest of the tank sinks into the dark
	sprite(birth.p + Vector3(0, 0, -1.6), 13, Color(0.0, 0.02, 0.05), 0.85 * clampf(t / 1.5, 0, 1) if birth.fish.is_empty() else 0.6, 2)
	if birth.fish.is_empty():
		var e: Dictionary = birth.egg
		var kind: int = AquaData.species(e.sp).rare
		var c := Color(AquaData.RARITY_COLOURS[kind])
		var k := clampf((t - 0.9) / (WARM - 0.9), 0, 1)
		var hit: float = birth.get("hit", 0.0)
		var wob := sin(t * (12 + 34 * k)) * (0.05 + 0.3 * k * k) * (0.4 + hit)
		var s := 1.5 + 0.25 * k + hit * 0.13
		var grow := lerpf(0.9, s, clampf(t / 0.9, 0, 1))
		thing(egg_mesh(e), place(birth.p + Vector3(sin(t * 61) * 0.04 * k * k, 0, 0), t * 0.7, 0, wob, Vector3(grow, grow * (1 + hit * 0.06), grow)), {"look": 4.0, "crack": k * k, "inner": Vector3(c.r, c.g, c.b), "amb": Vector3.ONE * 1.1})
		sprite(birth.p, 2.2 + 2.6 * k + hit * 0.7, c, 0.25 + 0.75 * k * k)
		for i in 12: # rays that break out of the shell
			var a := i * 2.399 + t * 0.45
			var on := clampf(k * 14 - i, 0, 1)
			if on > 0:
				var l := (1.5 + 3.2 * k) * (0.8 + 0.3 * sin(t * 9 + i * 3)) * on
				beam(birth.p, birth.p + Vector3(cos(a) * l, sin(a) * l, 0.4), 0.16 + 0.22 * k, c, 0.5 * on)
	else:
		var f: Dictionary = birth.fish
		var c := Color(AquaData.RARITY_COLOURS[AquaData.species(f.sp).rare])
		var up := 1 - exp(-t * 5) * cos(t * 13)
		var kind := AquaData.species(f.sp)
		var turn := PI + 0.9 * sin(t * 0.8) if f.sp == "smiler" else PI * 0.5 + 0.45 + 0.55 * sin(t * 0.8)
		draw_fish(f, place(birth.p + Vector3(0, sin(t * 1.6) * 0.12, 0), turn, 0, 0, Vector3.ONE * 1.55 * kind.size * up), t * 7, 0.12 + 0.1 * sin(t * 1.4))
		for i in 14:
			var a := i * TAU / 14 + t * 0.25
			beam(birth.p + Vector3(0, 0, -1.3), birth.p + Vector3(cos(a) * 6, sin(a) * 6, -1.3), 0.5, c, 0.13 + 0.05 * sin(t * 3 + i))
		sprite(birth.p + Vector3(0, 0, -1.2), 3.6, c, 0.35)
		if randf() < 0.25 * (1 + kind.rare):
			part(birth.p + Vector3(randf_range(-4, 4), 4, randf_range(-0.6, 0.8)), Vector3(0, -1.2, 0), 0.09, Color.from_hsv(randf(), 0.6, 1), 4, 4, 0.3)


# ---------- every frame ----------

func advance(dt: float) -> void:
	now += dt
	_murk = lerpf(_murk, sim.dirt(), 1 - exp(-dt * 2))
	var near := sim.fish.duplicate()
	for f in near:
		if birth.is_empty() or birth.fish.is_empty() or birth.fish.id != f.id:
			_move_fish(f, dt, near)
	for i in range(victims.size() - 1, -1, -1):
		var q: Array = victims[i]
		q[3] -= dt
		var by: Dictionary = actors.get(q[2], {})
		var m: Dictionary = q[1]
		if not by.is_empty():
			m.v = m.v.lerp((m.p - by.p).normalized() * 2.2, 1 - exp(-dt * 4))
			m.p = (m.p + m.v * dt).clamp(LOW, HIGH)
			m.yaw = lerp_angle(m.yaw, atan2(-m.v.x, -m.v.z * 0.45), 1 - exp(-dt * 6))
			m.wig += dt * 22
		if by.is_empty() or by.p.distance_to(m.p) < 0.75 or q[3] <= 0:
			burst(m.p, 14, Color(1, 0.45, 0.4), 2.5, 0.8, 4, 0.1, 3)
			burst(m.p, 12, Color(0.8, 1, 1), 2.5, 1.2, 1, 0.12, -2)
			sound.call("bag", 0.9, 0.7)
			if not by.is_empty():
				by.big = 1.3
				by.act = ""
			victims.remove_at(i)
	if tool_ == "feed":
		_move_shaker(dt)
	if tool_ == "clean":
		_wipe(dt)
	_move_food(dt)
	if not birth.is_empty():
		_run_show(dt)
	for d in sim.decor:
		if d.id in ["chest", "diver"]:
			var lift := maxf(0, sin(now * 0.7 + d.x)) if d.id == "chest" else 1.0
			if randf() < dt * (14 * lift if d.id == "chest" and lift > 0.6 else 2.5):
				var at := Vector3(d.x + randf_range(-0.3, 0.3), 1.0 if d.id == "chest" else 2.1, d.z)
				part(at, Vector3(0, 1.3, 0), randf_range(0.05, 0.14), Color(0.85, 1, 1), 6, 1, -0.9)
	if randf() < dt * 5: # the pump in the corner
		part(Vector3(8.0 + randf_range(-0.15, 0.15), 0.4, -1.8), Vector3(0, 1.6, 0), randf_range(0.05, 0.13), Color(0.85, 1, 1), 6, 1, -0.9)
	var k := exp(-dt * 1.3)
	for q in parts:
		q[4] -= dt
		q[1].y -= q[7] * dt
		q[1] *= k
		q[0] += q[1] * dt
		if q[6] == 1 and q[0].y > TOP and q[7] < 0:
			q[4] = 0
	parts = parts.filter(func(q): return q[4] > 0)
	for q in _shells:
		q[3] -= dt
		q[1].y -= 5 * dt
		q[1] *= exp(-dt * 1.2)
		q[0] += q[1] * dt
	_shells = _shells.filter(func(q): return q[3] > 0)
	flash = maxf(0, flash - dt * 1.7)
	shake = maxf(0, shake - dt * 1.6)


func _aim(dt: float) -> void:
	var size := get_viewport().get_visible_rect().size if is_inside_tree() else Vector2(16, 9)
	var wide := size.x / maxf(1, size.y)
	var t := tan(deg_to_rad(cam.fov) / 2)
	var home := Vector3(0, 4.85, maxf(6.9 / t, 9.6 / (t * wide)) + 2)
	if tool_ == "feed" and birth.is_empty(): # room for the tin above the tank
		home += Vector3(0, 1.0, home.z * 0.1)
	if not birth.is_empty():
		home = Vector3(birth.p.x * 0.6, lerpf(4.85, birth.p.y, 0.9), 12.5)
	eye = home if dt <= 0 else eye.lerp(home, 1 - exp(-dt * 2.6))
	var s := shake * shake * 0.35
	cam.position = eye + Vector3(randf_range(-s, s), randf_range(-s, s), 0)


func draw(dt: float) -> void:
	var hour: float = Time.get_time_dict_from_system().hour + Time.get_time_dict_from_system().minute / 60.0
	var night := clampf(maxf((hour - 19) / 2, (7.5 - hour) / 2), 0, 1) if not has_meta("day") else 0.0
	_light = Vector3.ONE.lerp(Vector3(0.76, 0.8, 1.0), night) * lerpf(1.05, 0.8, _murk)
	RenderingServer.global_shader_parameter_set("fin_now", fmod(now, 3600.0))
	RenderingServer.global_shader_parameter_set("fin_dark", 0.0)
	RenderingServer.global_shader_parameter_set("fin_den", lerpf(0.004, 0.034, _murk))
	RenderingServer.global_shader_parameter_set("fin_fog", Vector3(0.06, 0.36, 0.45).lerp(Vector3(0.2, 0.27, 0.07), minf(1, _murk * 1.3)) * lerpf(1.0, 0.45, night))
	for i in 8:
		RenderingServer.global_shader_parameter_set("fin_lp%d" % i, Vector4.ZERO)
	_back.material_override.set_shader_parameter("dirt", _murk)
	_back.material_override.set_shader_parameter("night", night)
	for y in AquaSim.ROWS:
		for x in AquaSim.COLS:
			_algae.set_pixel(x, y, Color(sim.algae[y * AquaSim.COLS + x], 0, 0))
	_algae_t.update(_algae)
	_glass.visible = birth.is_empty()
	_aim(dt)
	_fancy_n = 0
	_ghosts_n = 0
	_n = 0
	_n2 = 0
	thing(mesh("tank"), Transform3D.IDENTITY, {"amb": _light})
	for d in sim.decor + ([carried] if not carried.is_empty() else []):
		var t := place(Vector3(d.x, 0.08 - d.z * 0.04, d.z), PI if d.get("flip", false) else 0.0)
		var o := {"amb": _light * 1.05}
		if d == carried:
			o.tint = Vector4(1, 1, 1, 0.18 + 0.08 * sin(now * 6))
		thing(mesh(d.id), t, o)
		if d.id == "chest":
			var up := maxf(0, sin(now * 0.7 + d.x))
			thing(mesh("chest_lid"), t * place(Vector3(0, 0.62, -0.45), 0, 0.12 + up * 0.8) * place(Vector3(0, 0, 0.45)), o)
			if up > 0.4:
				sprite(t * Vector3(0, 0.95, 0.2), 1.0, Color(1, 0.8, 0.3), up * 0.4)
	for q in sim.poops:
		thing(mesh("poop"), place(Vector3(q[0], 0.16 - q[1] * 0.05, q[1]), q[0] * 7), {"amb": _light})
	for e in sim.eggs:
		if not birth.is_empty() and birth.fish.is_empty() and birth.egg.id == e.id:
			continue
		var ready: bool = e.left <= 0
		var c := Color(AquaData.RARITY_COLOURS[AquaData.species(e.sp).rare])
		var wob := sin(now * 16) * 0.13 * maxf(0, sin(now * 2.2 + e.id)) if ready else 0.03 * sin(now * 1.3 + e.id)
		var at := Vector3(e.x, 0.82, 0.6)
		thing(egg_mesh(e), place(at, e.id, 0, wob, Vector3.ONE * (0.95 + (0.04 * sin(now * 5) if ready else 0.0))), {"look": 4.0, "crack": 0.16 if ready else 0.0, "inner": Vector3(c.r, c.g, c.b), "amb": _light * 1.05})
		if ready:
			sprite(at, 1.5 + 0.2 * sin(now * 5), c, 0.55)
	for f in sim.fish:
		if not birth.is_empty() and not birth.fish.is_empty() and birth.fish.id == f.id:
			continue
		var m := actor(f)
		if f.sp == "smiler":
			m.smile = 0.14 + 0.12 * sin(now * 0.8 + f.id) + (0.6 if m.act in ["eat", "fight"] else 0.0)
		draw_fish(f, place(m.p, m.yaw, m.pitch, m.roll, Vector3.ONE * length(f) * m.big), m.wig, m.smile)
		var above: Vector3 = m.p + Vector3(0, length(f) * 0.75 + 0.3, 0)
		if picked == f.id:
			sprite(above + Vector3(0, 0.1 * sin(now * 4), 0), 0.16, Color(1, 0.78, 0.18), 1, 4)
		if f.grief > 0 and fmod(now + f.id, 2.4) < 0.03:
			part(m.p + Vector3(0, 0.1, 0.3), Vector3(0, -0.3, 0), 0.08, Color(0.45, 0.7, 1), 1.6, 2, 0.5)
		if m.act == "love" and randf() < 0.12:
			part(above, Vector3(randf_range(-0.3, 0.3), 0.8, 0), 0.11, Color(1, 0.45, 0.6), 1.1, 4)
		if m.act == "fight" and randf() < 0.25:
			part(m.p, Vector3(randf_range(-2, 2), randf_range(-1, 2), 0.5), 0.12, Color(0.9, 1, 1), 0.6, 1)
	for q in victims:
		draw_fish(q[0].merged({"dead": false, "health": 100.0}, true), place(q[1].p, q[1].yaw, 0, 0, Vector3.ONE * length(q[0])), q[1].wig)
	for q in pellets:
		thing(mesh("pellet"), place(q[0], q[3] * 3, q[3] * 2, 0, Vector3.ONE * (1.0 if q[3] < 40 else (45 - q[3]) / 5)), {"amb": _light * 1.1})
	for q in _shells:
		thing(mesh("shell"), place(q[0], q[2].x * q[3], q[2].y * q[3], q[2].z * q[3], Vector3.ONE * minf(1.4, q[3])), {"amb": Vector3.ONE * 1.1})
	if tool_ == "feed" and birth.is_empty():
		thing(mesh("shaker"), place(shaker.p, 0.35, 0.12, shaker.a, Vector3.ONE * 1.05), {"amb": Vector3.ONE * 1.1})
	if tool_ == "clean" and birth.is_empty():
		thing(mesh("sponge"), place(_sponge, PI, 0, -0.2 + sin(_sponge.x * 2) * 0.1), {"amb": Vector3.ONE * 1.1})
	# the surface of the water
	for i in 34:
		var x := -8.5 + i * 0.52
		beam(Vector3(x, TOP + 0.04 * sin(now * 1.6 + x * 1.3), 2.8), Vector3(x + 0.52, TOP + 0.04 * sin(now * 1.6 + (x + 0.52) * 1.3), 2.8), 0.05, Color(0.75, 1, 1), 0.55)
	if not birth.is_empty():
		_draw_show()
	for q in parts:
		sprite(q[0], q[2], q[3], minf(1, q[4] / q[5] * 1.6), q[6])
	for l in [[_fancy, _fancy_n], [_ghosts, _ghosts_n]]:
		for i in range(l[1], l[0].size()):
			l[0][i][0].visible = false
	_mm.buffer = _buf
	_mm.visible_instance_count = _n
	_mm_through.visible_instance_count = 0


# ---------- what is under the mouse ----------

func world_at(screen: Vector2, z: float) -> Vector3:
	var o := cam.project_ray_origin(screen)
	var d := cam.project_ray_normal(screen)
	return o + d * ((z - o.z) / d.z) if absf(d.z) > 1e-6 else o


func ground_at(screen: Vector2) -> Vector3:
	var o := cam.project_ray_origin(screen)
	var d := cam.project_ray_normal(screen)
	if d.y > -0.01:
		return Vector3(world_at(screen, -1.9).x, 0, -1.9)
	var p := o + d * ((0.1 - o.y) / d.y)
	return Vector3(clampf(p.x, -7.6, 7.6), 0, clampf(p.z, -1.9, 1.9))


func _near(p: Vector3, screen: Vector2, r: float) -> bool:
	var c := cam.unproject_position(p)
	return c.distance_to(screen) < absf(cam.unproject_position(p + Vector3(r, 0, 0)).x - c.x)


func fish_at(screen: Vector2) -> Dictionary:
	var best := {}
	var front := -99.0
	for f in sim.fish:
		var m := actor(f)
		if m.p.z > front and _near(m.p, screen, maxf(0.45, length(f) * 0.85)):
			best = f
			front = m.p.z
	return best


func egg_at(screen: Vector2) -> Dictionary:
	for e in sim.eggs:
		if _near(Vector3(e.x, 0.82, 0.6), screen, 0.75):
			return e
	return {}


func decor_at(screen: Vector2) -> Dictionary:
	var best := {}
	var front := -99.0
	for d in sim.decor:
		var w: float = AquaData.decor(d.id).wide
		if d.z > front and _near(Vector3(d.x, minf(1.0, w * 0.7), d.z), screen, w):
			best = d
			front = d.z
	return best
