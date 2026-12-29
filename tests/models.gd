extends Node3D
# Compares every converted model and arena with figures taken from the original game.
var good := 0
var bad := 0


func check(what: String, got: Array, tol := 0.004) -> void:
	var want: Array = Golden.DATA[what]
	for i in want.size():
		var w := float(want[i])
		if absf(float(got[i]) - w) > maxf(0.02, absf(w) * tol):
			bad += 1
			print("DIFFERENT ", what, " figure ", i, " want ", w, " got ", got[i])
			return
	good += 1


func model(f: Callable, aux = null, extra = []) -> Array:
	var m := MB.new(aux)
	f.callv([m] + extra)
	return m.sums()


func mesh_sums(m: ArrayMesh) -> Array:
	var a := m.surface_get_arrays(0)
	var b := MB.new()
	b.v = a[Mesh.ARRAY_VERTEX]
	b.n = a[Mesh.ARRAY_NORMAL]
	b.c = a[Mesh.ARRAY_COLOR]
	b.x = a[Mesh.ARRAY_TEX_UV]
	return b.sums()


func _ready() -> void:
	J.fixed = true
	var t0 := Time.get_ticks_msec()
	var fish := FishData.list()
	for f in fish:
		check("fish " + f.id, model(f.make, J.tail_aux()))
		check("hand " + f.id, model(WeaponModels.make_hand, null, [J.hex(f.col)]))
	var makers := WeaponModels.makers()
	for i in makers.size():
		check("weapon %d" % i, model(makers[i]))
	print("fish and weapons ms ", Time.get_ticks_msec() - t0)
	for i in 6: # the arenas of the original game
		t0 = Time.get_ticks_msec()
		var d: Dictionary = Arenas.list()[i]
		var k := ArenaKit.new()
		d.build.call(k)
		var s := 0.0
		for b in k.boxes:
			s += b.x0 * 1.1 + b.y0 * 1.3 + b.z0 * 1.7 + b.x1 * 1.9 + b.y1 * 2.3 + b.z1 * 2.9 + (float(b.m[3]) if b.m != null else 0.0) + (5.0 if b.ghost else 0.0) + (7.0 if b.s else 0.0)
		var it := 0.0
		for j in k.items.size():
			var p: Array = k.items[j].p
			it += (j + 1) * (p[0] * 1.1 + p[1] * 1.3 + p[2] * 1.7)
		var pd := 0.0
		for j in k.pads.size():
			var v: Array = k.pads[j].v
			pd += (j + 1) * (v[0] + v[1] * 2 + v[2] * 3 + k.pads[j].T)
		var rg := 0.0
		for tri in k.rough if k.rough != null else []:
			for q in 3:
				rg += tri[q][0] * 1.1 + tri[q][1] * 1.3 + tri[q][2] * 1.7
		check("arena %d plan" % i, [k.boxes.size(), s, k.items.size(), it, k.spawns.size(), k.pads.size(), pd, k.teles.size(), k.lights.size(), k.vents.size(), k.cracks.size() if k.cracks != null else 0, k.rough.size() if k.rough != null else 0, rg])
		check("arena %d decor" % i, model(k.deco))
		if k.glass != null:
			check("arena %d glass" % i, model(k.glass))
		if k.lava != null:
			check("arena %d lava" % i, model(k.lava))
		print(d.name, " ms ", Time.get_ticks_msec() - t0)
	var deep := {}
	DeepCreatures.make(deep)
	for key in deep:
		check("deep " + key, mesh_sums(deep[key]))
	var its := {}
	var wp := []
	for c in ["#ffd35c", "#ff7fb0", "#ff9a3c", "#b98cff", "#ff4b3a", "#6ff5e4", "#8dff6b", "#59b6ff"]:
		wp.append({"rgb": J.hex(c)})
	WeaponModels.make_items(its, fish, wp)
	for key in its:
		if key == "ammo":
			for i in 8:
				check("ammo %d" % i, mesh_sums(its.ammo[i]))
		else:
			check("item " + key, mesh_sums(its[key]))
	print("SAME ", good, " DIFFERENT ", bad)
