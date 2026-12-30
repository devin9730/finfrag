# One loaded arena: what is solid, how it is lit, and how bots find their way through it.
class_name World
extends RefCounted

const RADIUS := 0.45 # half the width of a fish
const HEIGHT := 1.75
const NAV_STEP := 1.5
const CELL := 4.0
const CELLS := 72 # the grid covers 144 metres each way from the middle
const SUN := Vector3(0.363803, 0.883522, 0.311831)

var index := 0
var d: Dictionary # the row in arenas.gd
var kit: ArenaKit
var dark := false
var abyss := false
var fog := Color.BLACK
var amb := Vector3.ZERO
var sun := Vector3.ZERO
var base_items := 0
var items: Array = []
var spawns: Array[Vector3] = []
var pads: Array = [] # {p, t, v, T}
var teles: Array = [] # {p, t, y}
var cracks: Array = [] # {a, b, w}
var lights: Array = [] # [position, colour, radius]
var hunter := 0.0 # after how many seconds something wakes up, or 0 for never

var mesh: ArrayMesh
var deco: ArrayMesh
var more: Array[ArrayMesh] = []
var walls: Array[ArrayMesh] = [] # the same for the parts after the first
var glass: ArrayMesh
var lava: ArrayMesh

# boxes
var lo := PackedVector3Array()
var hi := PackedVector3Array()
var mats: Array = []
var _solid: Array[PackedInt32Array] = []
var _lit: Array[PackedInt32Array] = []
var _near: Array[PackedInt32Array] = []
var _inside: Array[PackedInt32Array] = []
var _lamps: Array[PackedInt32Array] = [] # which lights reach a cell
var _roofs := {}

# what the last trace() hit
var hit := -1
var hit_t := 0.0
var hit_n := Vector3.ZERO

# navigation
var nav := PackedVector3Array()
var _nav_at := {}
var _first := PackedInt32Array()
var _to := PackedInt32Array()
var _cost := PackedFloat32Array()
var _kind := PackedByteArray() # 0 walk, 1 launch pad, 2 teleporter
var _from_p := PackedVector3Array()

var _parts: Array = []
var _drawn := PackedInt32Array()
var _rough: Array = []


static func v3(a) -> Vector3:
	return Vector3(a[0], a[1], a[2])


func load_arena(i: int, with_models := true) -> void:
	index = i
	d = Arenas.list()[i]
	kit = ArenaKit.new()
	d.build.call(kit)
	dark = d.has("dark")
	hunter = d.get("hunter", 0.0)
	abyss = kit.abyss > 0
	fog = Color.html(d.fog)
	amb = v3(d.amb)
	sun = v3(d.sun)
	for s in kit.spawns:
		spawns.append(v3(s))
	for p in kit.pads:
		pads.append({"p": v3(p.p), "t": v3(p.t), "v": v3(p.v), "T": p.T})
	for t in kit.teles:
		teles.append({"p": v3(t.p), "t": v3(t.t), "y": float(t.y)})
	for l in kit.lights:
		lights.append([v3(l.p), v3(l.c), float(l.r)])
	if kit.cracks != null:
		for c in kit.cracks:
			cracks.append({"a": Vector2(c.a[0], c.a[1]), "b": Vector2(c.b[0], c.b[1]), "w": float(c.w)})
	for it in kit.items:
		items.append({"k": it.k, "p": v3(it.p), "on": true, "t": 0.0, "drop": 0.0, "node": -1})
	base_items = items.size()
	_make_boxes()
	_sort_lights()
	# the models are put together on other cores while light and ways are worked out here
	var jobs := []
	if with_models:
		jobs = [kit.deco] + kit.more
		for f in [kit.glass, kit.lava]:
			if f != null:
				jobs.append(f)
	var made := jobs.map(func(_f): return MB.new())
	var task := WorkerThreadPool.add_group_task(func(i): jobs[i].call(made[i]), jobs.size(), -1, true) if with_models else -1
	if with_models:
		_bake()
	_build_nav()
	if with_models:
		WorkerThreadPool.wait_for_group_task_completion(task)
		deco = made.pop_front().done()
		for f in kit.more:
			more.append(made.pop_front().done())
		if kit.glass != null:
			glass = made.pop_front().done()
		if kit.lava != null:
			lava = made.pop_front().done()
	for it in items:
		it.node = near(it.p)


# ---------- collision ----------

func _cell(x: float, z: float) -> int:
	return clampi(int(floorf(x / CELL)) + CELLS / 2, 0, CELLS - 1) * CELLS + clampi(int(floorf(z / CELL)) + CELLS / 2, 0, CELLS - 1)


func _make_boxes() -> void:
	for a in [_solid, _lit, _near, _inside]:
		a.resize(CELLS * CELLS)
	for b in kit.boxes:
		var n := lo.size()
		lo.append(Vector3(b.x0, b.y0, b.z0))
		hi.append(Vector3(b.x1, b.y1, b.z1))
		mats.append(b.m)
		if b.m != null:
			_drawn.append(n)
		if b.ghost:
			continue
		_put(_solid, n, 0.01)
		_put(_near, n, 0.6)
		if b.m != null or b.s:
			_put(_lit, n, 0.01)
		if b.m != null:
			_put(_inside, n, 0.01)


func _put(grid: Array[PackedInt32Array], n: int, grow: float) -> void:
	var a := lo[n]
	var b := hi[n]
	for i in range(clampi(int(floorf((a.x - grow) / CELL)) + CELLS / 2, 0, CELLS - 1), clampi(int(floorf((b.x + grow) / CELL)) + CELLS / 2, 0, CELLS - 1) + 1):
		for j in range(clampi(int(floorf((a.z - grow) / CELL)) + CELLS / 2, 0, CELLS - 1), clampi(int(floorf((b.z + grow) / CELL)) + CELLS / 2, 0, CELLS - 1) + 1):
			grid[i * CELLS + j].append(n)


func _sort_lights() -> void:
	_lamps.resize(CELLS * CELLS)
	for n in lights.size():
		var p: Vector3 = lights[n][0]
		var r: float = lights[n][2]
		for i in range(clampi(int(floorf((p.x - r) / CELL)) + CELLS / 2, 0, CELLS - 1), clampi(int(floorf((p.x + r) / CELL)) + CELLS / 2, 0, CELLS - 1) + 1):
			for j in range(clampi(int(floorf((p.z - r) / CELL)) + CELLS / 2, 0, CELLS - 1), clampi(int(floorf((p.z + r) / CELL)) + CELLS / 2, 0, CELLS - 1) + 1):
				_lamps[i * CELLS + j].append(n)


# how high the topmost thing over this square metre is, so that snow does not fall into houses
func roof_at(x: float, z: float) -> float:
	var k := Vector2i(floori(x), floori(z))
	if not _roofs.has(k):
		var r := _ray(Vector3(k.x + 0.5, 60, k.y + 0.5), Vector3.DOWN, 80, _lit)
		_roofs[k] = 60 - r.x
	return _roofs[k]


# the first solid box a fish standing at p would be stuck in, or -1
func over(p: Vector3, r := RADIUS, h := HEIGHT) -> int:
	var x0 := p.x - r
	var x1 := p.x + r
	var z0 := p.z - r
	var z1 := p.z + r
	var y1 := p.y + h
	for n in _near[_cell(p.x, p.z)]:
		var a := lo[n]
		var b := hi[n]
		if x1 > a.x and x0 < b.x and z1 > a.z and z0 < b.z and y1 > a.y and p.y < b.y:
			return n
	return -1


func _is_inside(p: Vector3) -> bool:
	for n in _inside[_cell(p.x, p.z)]:
		var a := lo[n]
		var b := hi[n]
		if p.x > a.x + 0.001 and p.x < b.x - 0.001 and p.y > a.y + 0.001 and p.y < b.y - 0.001 and p.z > a.z + 0.001 and p.z < b.z - 0.001:
			return true
	return false


# follows a ray through the grid. Gives the distance and the box, and is safe to call from several threads
func _ray(o: Vector3, dir: Vector3, far: float, grid: Array[PackedInt32Array]) -> Vector2:
	var dx := dir.x if absf(dir.x) > 1e-9 else 1e-9
	var dy := dir.y if absf(dir.y) > 1e-9 else 1e-9
	var dz := dir.z if absf(dir.z) > 1e-9 else 1e-9
	var inv := Vector3(1.0 / dx, 1.0 / dy, 1.0 / dz)
	var best := far
	var box := -1
	var i := int(floorf(o.x / CELL))
	var j := int(floorf(o.z / CELL))
	var si := 1 if dx > 0 else -1
	var sj := 1 if dz > 0 else -1
	var ti := ((i + (1 if dx > 0 else 0)) * CELL - o.x) * inv.x
	var tj := ((j + (1 if dz > 0 else 0)) * CELL - o.z) * inv.z
	var wi := CELL * absf(inv.x)
	var wj := CELL * absf(inv.z)
	const HALF := CELLS / 2
	while true:
		for n in grid[clampi(i + HALF, 0, CELLS - 1) * CELLS + clampi(j + HALF, 0, CELLS - 1)]:
			var a := (lo[n] - o) * inv
			var b := (hi[n] - o) * inv
			var tn := a.min(b)
			var tf := a.max(b)
			var t0 := maxf(maxf(tn.x, tn.y), maxf(tn.z, 0.0))
			if t0 < best and t0 <= minf(tf.x, minf(tf.y, tf.z)):
				best = t0
				box = n
		var leave := minf(ti, tj)
		if best <= leave or leave > 400.0:
			break
		if ti < tj:
			i += si
			ti += wi
		else:
			j += sj
			tj += wj
	return Vector2(best, box)


# where a ray first meets something solid: hit_t, hit (-1 for nothing) and hit_n
func trace(o: Vector3, dir: Vector3, far: float, only_drawn := false) -> bool:
	var r := _ray(o, dir, far, _lit if only_drawn else _solid)
	hit_t = r.x
	hit = int(r.y)
	hit_n = Vector3.ZERO
	if hit < 0:
		return false
	var a := lo[hit] - o
	var b := hi[hit] - o
	var top := 0.0
	for ax in 3:
		if absf(dir[ax]) < 1e-9:
			continue
		var t := minf(a[ax] / dir[ax], b[ax] / dir[ax])
		if t > top:
			top = t
			hit_n = Vector3.ZERO
			hit_n[ax] = -signf(dir[ax])
	return true


func clear(a: Vector3, b: Vector3, only_drawn := false) -> bool:
	var v := b - a
	var l := v.length()
	return l < 0.01 or _ray(a, v / l, l, _lit if only_drawn else _solid).y < 0


# is this spot within pad of a lava crack?
func crack_at(x: float, z: float, pad := 0.0) -> bool:
	var p := Vector2(x, z)
	for c in cracks:
		var ab: Vector2 = c.b - c.a
		var t := clampf((p - c.a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		if p.distance_to(c.a + ab * t) < c.w + pad:
			return true
	return false


# ---------- light ----------

# n is the way the surface faces, or zero for something that catches light from all round
func light_at(p: Vector3, n := Vector3.ZERO) -> Vector3:
	var r := amb
	var free := n == Vector3.ZERO
	var nd := 0.7 if free else maxf(0.0, n.dot(SUN))
	if nd > 0.0 and sun != Vector3.ZERO and _ray(p, SUN, 40.0, _lit).y < 0:
		r += sun * (nd * 0.75)
	for i in _lamps[_cell(p.x, p.z)]:
		var l: Array = lights[i]
		var v: Vector3 = l[0] - p
		var q := v.length()
		if q > l[2] or q < 1e-6:
			continue
		var c := 0.7 if free else v.dot(n) / q
		if c <= 0.0:
			continue
		var k: float = 1.0 - q / l[2]
		var add: Vector3 = l[1] * (k * k * (0.25 + 0.75 * c) * 1.7)
		if kit.quick and add.x + add.y + add.z < 0.09 or not clear(p, l[0], true):
			continue
		r += add
	return r


func _bake() -> void:
	_rough = kit.rough if kit.rough != null else []
	var chunks := ceili(_rough.size() / 200.0)
	_parts = []
	_parts.resize(_drawn.size() + chunks)
	if not _parts.is_empty():
		var g := WorkerThreadPool.add_group_task(_bake_part, _parts.size(), -1, true)
		WorkerThreadPool.wait_for_group_task_completion(g)
	var zones: Array = kit.zones if not kit.zones.is_empty() else [0.0]
	var all := zones.map(func(_z): return [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedVector2Array(), PackedFloat32Array()])
	for n in _parts.size():
		var to := 0
		if n < _drawn.size():
			var z := (lo[_drawn[n]].z + hi[_drawn[n]].z) / 2
			for i in zones.size():
				if absf(z - zones[i]) < absf(z - zones[to]):
					to = i
		for i in 5:
			all[to][i].append_array(_parts[n][i])
	_parts = []
	for i in zones.size():
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = all[i][0]
		arr[Mesh.ARRAY_NORMAL] = all[i][1]
		arr[Mesh.ARRAY_COLOR] = all[i][2]
		arr[Mesh.ARRAY_TEX_UV] = all[i][3]
		arr[Mesh.ARRAY_CUSTOM0] = all[i][4]
		var made := ArrayMesh.new()
		made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		if i == 0:
			mesh = made
		else:
			walls.append(made)


func in_sight(eye: Vector3, part: int) -> bool:
	return not kit.in_sight.is_valid() or kit.in_sight.call(eye, part)


func _bake_part(which: int) -> void:
	var out := [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedVector2Array(), PackedFloat32Array()]
	if which < _drawn.size():
		_bake_box(_drawn[which], out)
	else:
		var from := (which - _drawn.size()) * 200
		for i in range(from, mini(from + 200, _rough.size())):
			var q: Array = _rough[i]
			var a := v3(q[0])
			var b := v3(q[1])
			var c := v3(q[2])
			var n := (b - a).cross(c - a).normalized()
			for p in [a, b, c]:
				var at: Vector3 = p + n * 0.3
				at.y = maxf(0.12, at.y)
				_emit(out, p, n, light_at(at, n), q[3])
	_parts[which] = out


func _emit(out: Array, p: Vector3, n: Vector3, l: Vector3, m: Array) -> void:
	out[0].append(p)
	out[1].append(n)
	out[2].append(Color(m[0], m[1], m[2]))
	out[3].append(Vector2(m[3], 0))
	out[4].append(l.x)
	out[4].append(l.y)
	out[4].append(l.z)


func _bake_box(b: int, out: Array) -> void:
	var a := lo[b]
	var z := hi[b]
	var m: Array = mats[b]
	var glows: bool = m[3] == 6 or m[3] == 10 or m[3] == 11
	var dome := PackedVector3Array()
	var rays := 5 if kit.quick else 9
	for i in rays:
		var y := (i + 0.5) / rays
		var q := sqrt(1.0 - y * y)
		dome.append(Vector3(cos(i * 2.4) * q, y, sin(i * 2.4) * q))
	for ax in 3:
		for s in [-1.0, 1.0]:
			if ax == 1 and (s < 0 and a.y <= -1.0 or s > 0 and z.y > kit.roof):
				continue
			var u := (ax + 1) % 3
			var v := (ax + 2) % 3
			var n := Vector3.ZERO
			n[ax] = s
			var nu := maxi(1, ceili((z[u] - a[u]) / kit.grain))
			var nv := maxi(1, ceili((z[v] - a[v]) / kit.grain))
			var pts := PackedVector3Array()
			var cols := PackedVector3Array()
			var hid := PackedByteArray()
			for i in nu + 1:
				for j in nv + 1:
					var p := Vector3.ZERO
					p[ax] = z[ax] if s > 0 else a[ax]
					p[u] = lerpf(a[u], z[u], i / float(nu))
					p[v] = lerpf(a[v], z[v], j / float(nv))
					var q := p
					q[ax] += s * 0.04
					q[u] = clampf(q[u], a[u] + 0.03, z[u] - 0.03)
					q[v] = clampf(q[v], a[v] + 0.03, z[v] - 0.03)
					var h := _is_inside(q)
					var c := Vector3.ZERO
					if not h and not glows:
						var occ := 0.0
						for e in dome:
							var dir := Vector3(s * e.y, e.x, e.z) if ax == 0 else (Vector3(e.x, s * e.y, e.z) if ax == 1 else Vector3(e.x, e.z, s * e.y))
							var t := _ray(q, dir, 3.2, _lit)
							if t.y >= 0:
								occ += 1.0 - t.x / 3.2
						c = light_at(q, n) * (1.0 - 0.75 * occ / rays)
					pts.append(p)
					cols.append(c)
					hid.append(1 if h else 0)
			for i in nu:
				for j in nv:
					var f := [i * (nv + 1) + j, (i + 1) * (nv + 1) + j, (i + 1) * (nv + 1) + j + 1, i * (nv + 1) + j + 1]
					var av := Vector3.ZERO
					var seen := 0
					for k in f:
						if not hid[k]:
							seen += 1
							av += cols[k]
					if seen == 0:
						continue
					av /= seen
					for k in ([0, 1, 2, 0, 2, 3] if s > 0 else [0, 2, 1, 0, 3, 2]):
						var g: int = f[k]
						_emit(out, pts[g], n, av * 0.55 if hid[g] else cols[g], m)


# ---------- navigation ----------

func _build_nav() -> void:
	var lists: Array = []
	var far := int(kit.reach / NAV_STEP)
	var far_z := int(maxf(kit.reach, kit.reach_z) / NAV_STEP)
	for i in range(-far, far + 1):
		for j in range(-far_z, far_z + 1):
			var x := i * NAV_STEP
			var z := j * NAV_STEP
			if kit.lim != null and (absf(x) > kit.lim or absf(z) > kit.lim):
				continue
			var ys := {}
			for n in _solid[_cell(x, z)]:
				if x >= lo[n].x and x <= hi[n].x and z >= lo[n].z and z <= hi[n].z:
					ys[hi[n].y] = true
			var here := PackedInt32Array()
			for y in ys:
				if y < kit.tall and over(Vector3(x, y + 0.57, z), 0.42, 1.2) < 0:
					here.append(nav.size())
					nav.append(Vector3(x, y, z))
					lists.append([])
			if not here.is_empty():
				_nav_at[Vector2i(i, j)] = here
	var keys := _nav_at.keys()
	var part := func(which: int) -> void: # each writes only into the lists of its own places
		for q in range(which * 64, mini(which * 64 + 64, keys.size())):
			for a in _nav_at[keys[q]]:
				for di in range(-1, 2):
					for dj in range(-1, 2):
						if di != 0 or dj != 0:
							_link_cell(a, keys[q] + Vector2i(di, dj), di, dj, lists)
	if not keys.is_empty():
		WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(part, ceili(keys.size() / 64.0), -1, true))
	for p in pads:
		_link_jump(p.p, p.t, 1, p.T * 9.0, lists)
	for t in teles:
		_link_jump(t.p, t.t, 2, 3.0, lists)
	for a in lists:
		_first.append(_to.size())
		for e in a:
			_to.append(e[0])
			_cost.append(e[1])
			_kind.append(e[2])
			_from_p.append(e[3])
	_first.append(_to.size())


func _link_cell(ia: int, key: Vector2i, di: int, dj: int, lists: Array) -> void:
	if not _nav_at.has(key):
		return
	var a := nav[ia]
	var best := -1
	for ib in _nav_at[key]:
		var b := nav[ib]
		var dy := b.y - a.y
		if dy > 1.25 or dy < -9.0:
			continue
		var top := maxf(a.y, b.y) + 0.57
		var ok := true
		for t in [0.25, 0.5, 0.75]:
			if over(Vector3(lerpf(a.x, b.x, t), top, lerpf(a.z, b.z, t)), 0.42, 1.2) >= 0:
				ok = false
				break
		if not ok:
			continue
		if dy < -0.8: # only the first ledge below
			var down := _ray(Vector3(b.x, a.y + 0.3, b.z), Vector3.DOWN, 30.0, _solid) # not trace, which is for one thread
			if down.y < 0 or absf(a.y + 0.3 - down.x - b.y) > 0.05:
				continue
		elif abyss:
			var gap := false
			for t in [0.3, 0.6]:
				if over(Vector3(lerpf(a.x, b.x, t), minf(a.y, b.y) - 0.6, lerpf(a.z, b.z, t)), 0.1, 0.7) < 0:
					gap = true
			if gap:
				continue
		if best < 0 or absf(dy) < absf(nav[best].y - a.y):
			best = ib
		var c := Vector2(NAV_STEP * di, NAV_STEP * dj).length() * (1.0 + (0.6 if dy > 0.6 else 0.0) + (0.5 if dy < -0.8 else 0.0))
		if not cracks.is_empty():
			var g := nav[best]
			if g.y < 0.3 and crack_at(g.x, g.z, 0.3) or a.y < 0.3 and crack_at((a.x + g.x) / 2.0, (a.z + g.z) / 2.0, 0.2):
				c += 4.0
		lists[ia].append([ib, c, 0, Vector3.ZERO])


func _link_jump(p: Vector3, t: Vector3, kind: int, c: float, lists: Array) -> void:
	var a := near(p)
	var b := near(t)
	if a >= 0 and b >= 0:
		lists[a].append([b, c, kind, p])


# the place on the map of ways that is closest to p
func near(p: Vector3) -> int:
	var best := -1
	var bd := 1e9
	var ci := roundi(p.x / NAV_STEP)
	var cj := roundi(p.z / NAV_STEP)
	for i in range(ci - 3, ci + 4):
		for j in range(cj - 3, cj + 4):
			var key := Vector2i(i, j)
			if _nav_at.has(key):
				for n in _nav_at[key]:
					var w := _nav_dist(nav[n], p)
					if w < bd:
						bd = w
						best = n
	if bd <= 4.5:
		return best
	for n in nav.size():
		var w := _nav_dist(nav[n], p)
		if w < bd:
			bd = w
			best = n
	return best


func _nav_dist(n: Vector3, p: Vector3) -> float:
	var dy := n.y - p.y
	return Vector2(n.x - p.x, n.z - p.z).length() + absf(dy) * (5.0 if dy > 0.8 else 2.0)


# distances from one place to everywhere, with the way back. Only reads, so bots can ask from another thread.
# It can stop early: most metres away, or once it has the way to goal
func flood(src: int, most := 1e9, goal := -1) -> Array:
	var n := nav.size()
	var dist := PackedFloat32Array()
	dist.resize(n)
	dist.fill(1e9)
	var prev := PackedInt32Array()
	prev.resize(n)
	prev.fill(-1)
	var edge := PackedInt32Array()
	edge.resize(n)
	edge.fill(-1)
	dist[src] = 0.0
	# places wait in rows by distance, one row for each metre
	var rows: Array[PackedInt32Array] = [PackedInt32Array([src])]
	var r := 0
	while r < rows.size() and r <= most and (goal < 0 or dist[goal] >= r):
		var k := 0
		while k < rows[r].size():
			var i := rows[r][k]
			k += 1
			var here := dist[i]
			if int(here) != r:
				continue
			for e in range(_first[i], _first[i + 1]):
				var q := here + _cost[e]
				var to := _to[e]
				if q < dist[to]:
					dist[to] = q
					prev[to] = i
					edge[to] = e
					var row := int(q)
					while rows.size() <= row:
						rows.append(PackedInt32Array())
					rows[row].append(to)
		r += 1
	return [dist, prev, edge, src]


# how far a bot looks round for something to do. The whole of a very large arena would take too long to work out
func sight() -> float:
	return 1e9 if nav.size() < 4000 else 50.0


# steps from a flood's start to t: {n: place, k: kind, p: pad or teleporter}
func path(f: Array, t: int) -> Array:
	var o := []
	if t < 0 or f[0][t] > 1e8:
		return o
	var i := t
	var g := 0
	while i != f[3] and g < 400:
		g += 1
		var e: int = f[2][i]
		o.append({"n": nav[i], "k": _kind[e], "p": _from_p[e]})
		i = f[1][i]
	o.reverse()
	return o


func nav_figures() -> Array:
	var c := 0.0
	for x in _cost:
		c += x
	return [nav.size(), _to.size(), c]
