# Builds the game's models from simple shapes: bodies, balls, cones, boxes and fins.
class_name MB
extends RefCounted

var v := PackedVector3Array()
var n := PackedVector3Array()
var c := PackedColorArray() # alpha is how much the surface glows by itself
var x := PackedVector2Array() # x is how much the point sways
var aux = null
var oz := 0.0 # moves everything along z, and wide moves the two sides apart (see ArenaKit)
var wide := 0.0
var turn := 0


func _init(sway = null) -> void:
	aux = sway


func pt(p, nor, col, e = 0.0):
	v.append(Vector3(p[0], p[1], p[2]))
	n.append(Vector3(nor[0], nor[1], nor[2]))
	c.append(Color(col[0], col[1], col[2], col[3] if col.size() > 3 else e))
	x.append(Vector2(aux.call(p) if aux != null else 0.0, 0.0))


func _pv(p: Vector3, nor: Vector3, col, e: float) -> void:
	if oz != 0 or wide != 0:
		p.z += oz + (signf(p.z) * wide if absf(p.z) > 4.2 else 0.0)
	if turn > 0:
		p = [Vector3(p.z, p.y, -p.x), Vector3(-p.x, p.y, -p.z), Vector3(-p.z, p.y, p.x)][turn - 1]
		nor = [Vector3(nor.z, nor.y, -nor.x), Vector3(-nor.x, nor.y, -nor.z), Vector3(-nor.z, nor.y, nor.x)][turn - 1]
	v.append(p)
	n.append(nor)
	c.append(Color(col[0], col[1], col[2], col[3] if col.size() > 3 else e))
	x.append(Vector2(aux.call([p.x, p.y, p.z]) if aux != null else 0.0, 0.0))


func tri(a, b, d, ca, cb = null, cc = null, e = 0.0):
	var pa := Vector3(a[0], a[1], a[2])
	var pb := Vector3(b[0], b[1], b[2])
	var pc := Vector3(d[0], d[1], d[2])
	var nor := (pb - pa).cross(pc - pa).normalized()
	_pv(pa, nor, ca, e)
	_pv(pb, nor, cb if cb != null else ca, e)
	_pv(pc, nor, cc if cc != null else ca, e)


# a fan of points, from a root colour to a tip colour
func fin(ps, col, tip = null, e = 0.0):
	if tip == null:
		tip = col
	for i in range(1, ps.size() - 1):
		tri(ps[0], ps[i], ps[i + 1], col, tip, tip, e)


func _grid(rows: Array, col: Callable, e: float) -> void:
	var last := rows.size() - 1
	var s: int = rows[0].size()
	var nor := []
	var cols := []
	for i in rows.size():
		var row: Array = rows[i]
		var nr := PackedVector3Array()
		var cr := []
		for j in s:
			var u: Vector3 = rows[mini(i + 1, last)][j] - rows[maxi(i - 1, 0)][j]
			var w: Vector3 = row[(j + 1) % (s - 1)] - row[(j - 1 + s - 1) % (s - 1)]
			var k := w.cross(u)
			nr.append(k.normalized() if k.length() >= 1e-9 else Vector3(0, 0, 1 if i else -1))
			cr.append(col.call(i, j, row[j]))
		nor.append(nr)
		cols.append(cr)
	for i in last:
		for j in s - 1:
			for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				_pv(rows[i + q[0]][j + q[1]], nor[i + q[0]][j + q[1]], cols[i + q[0]][j + q[1]], e)


# a body: rows of [z, half width, half height, y offset], smoothly joined. col(t nose to tail, up -1..1, point)
func loft(pr, col: Callable, rows = 30, sides = 17, e = 0.0):
	var r_n := int(rows)
	var s := int(sides)
	var ps := []
	var ts := []
	var top: int = pr.size() - 1
	for i in r_n + 1:
		var f := i / float(r_n) * top
		var k := mini(int(f), top - 1)
		var t := f - k
		var g := [0.0, 0.0, 0.0, 0.0]
		for q in 4:
			var a: float = pr[maxi(k - 1, 0)][q]
			var b: float = pr[k][q]
			var d: float = pr[k + 1][q]
			var h: float = pr[mini(k + 2, top)][q]
			g[q] = 0.5 * (2 * b + (d - a) * t + (2 * a - 5 * b + 4 * d - h) * t * t + (3 * b - a - 3 * d + h) * t * t * t)
		var w := maxf(0.0, g[1])
		var hh := maxf(0.0, g[2])
		ts.append(i / float(r_n))
		var row := []
		for j in s:
			var an := j / float(s - 1) * TAU
			row.append(Vector3(cos(an) * w, g[3] + sin(an) * hh, g[0]))
		ps.append(row)
	_grid(ps, func(i, j, p): return col.call(ts[i], sin(j / float(s - 1) * TAU), [p.x, p.y, p.z]), e)
	# close both ends, so nobody can look inside
	for q in [[0, -1.0], [r_n, 1.0]]:
		var i: int = q[0]
		var k: Array = pr[top] if i else pr[0]
		var mid := Vector3(0, k[3], k[0] + q[1] * minf(k[1], k[2]) * 0.35)
		var nor := Vector3(0, 0, q[1])
		for j in s - 1:
			for jj in [j, j + 1]:
				var p: Vector3 = ps[i][jj]
				_pv(p, nor, col.call(ts[i], sin(jj / float(s - 1) * TAU), [p.x, p.y, p.z]), e)
			_pv(mid, nor, col.call(ts[i], 0.0, [mid.x, mid.y, mid.z]), e)


func ball(o, r, col, rows = 8, sides = 13, e = 0.0):
	var q: Array = r if r is Array else [r, r, r]
	var r_n := int(rows)
	var s := int(sides)
	var ps := []
	for i in r_n + 1:
		var a := i / float(r_n) * PI
		var row := []
		for j in s:
			var b := j / float(s - 1) * TAU
			row.append(Vector3(o[0] + sin(a) * cos(b) * q[0], o[1] + sin(a) * sin(b) * q[1], o[2] - cos(a) * q[2]))
		ps.append(row)
	if col is Callable:
		_grid(ps, func(_i, _j, p): return col.call((p.x - o[0]) / q[0], (p.y - o[1]) / q[1], (p.z - o[2]) / q[2]), e)
	else:
		_grid(ps, func(_i, _j, _p): return col, e)


func cone(a, b, r0, r1, col, sides = 9, e = 0.0, colb = null):
	if colb == null:
		colb = col
	var ra := float(r0)
	var rb := float(r1)
	var pa := Vector3(a[0], a[1], a[2])
	var pb := Vector3(b[0], b[1], b[2])
	var d := (pb - pa).normalized()
	var u := (Vector3(d.z, 0, -d.x) if absf(d.y) < 0.9 else Vector3(1, 0, 0)).normalized()
	var w := d.cross(u)
	var s := int(sides)
	for i in s:
		var n0 := u * cos(i / float(s) * TAU) + w * sin(i / float(s) * TAU)
		var n1 := u * cos((i + 1) / float(s) * TAU) + w * sin((i + 1) / float(s) * TAU)
		var p0 := pa + n0 * ra
		var p1 := pa + n1 * ra
		var p2 := pb + n1 * rb
		var p3 := pb + n0 * rb
		n0 = n0.normalized()
		n1 = n1.normalized()
		_pv(p0, n0, col, e)
		_pv(p1, n1, col, e)
		_pv(p2, n1, colb, e)
		_pv(p0, n0, col, e)
		_pv(p2, n1, colb, e)
		_pv(p3, n0, colb, e)
		if ra > 0.004:
			_flat(pa, p1, p0, col, e)
		if rb > 0.004:
			_flat(pb, p3, p2, colb, e)


func _flat(a: Vector3, b: Vector3, d: Vector3, col, e: float) -> void:
	var nor := (b - a).cross(d - a).normalized()
	_pv(a, nor, col, e)
	_pv(b, nor, col, e)
	_pv(d, nor, col, e)


func box(a, b, col, e = 0.0):
	var lo := Vector3(a[0], a[1], a[2])
	var hi := Vector3(b[0], b[1], b[2])
	var k := func(i: int, j: int, l: int) -> Vector3: return Vector3(hi.x if i else lo.x, hi.y if j else lo.y, hi.z if l else lo.z)
	for f in [[0, 0, 1, 1, 0, 1, 1, 1, 1, 0, 1, 1], [1, 0, 0, 0, 0, 0, 0, 1, 0, 1, 1, 0], [1, 0, 1, 1, 0, 0, 1, 1, 0, 1, 1, 1], [0, 0, 0, 0, 0, 1, 0, 1, 1, 0, 1, 0], [0, 1, 1, 1, 1, 1, 1, 1, 0, 0, 1, 0], [0, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 1]]:
		var p: Vector3 = k.call(f[0], f[1], f[2])
		var q: Vector3 = k.call(f[3], f[4], f[5])
		var r: Vector3 = k.call(f[6], f[7], f[8])
		var s: Vector3 = k.call(f[9], f[10], f[11])
		_flat(p, q, r, col, e)
		_flat(p, r, s, col, e)


func done() -> ArrayMesh:
	var m := ArrayMesh.new()
	if v.is_empty():
		return m
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = c
	arr[Mesh.ARRAY_TEX_UV] = x
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


# the figures used to compare a model with the original game
func sums() -> Array:
	var p := Vector3.ZERO
	var q := Vector3.ZERO
	var k := [0.0, 0.0, 0.0, 0.0, 0.0]
	for i in v.size():
		p += v[i].abs()
		q += n[i].abs()
		k[0] += c[i].r
		k[1] += c[i].g
		k[2] += c[i].b
		k[3] += c[i].a
		k[4] += x[i].x
	return [v.size(), p.x, p.y, p.z, q.x, q.y, q.z, k[0], k[1], k[2], k[3], k[4]]
