extends Node3D
# Compares navigation and baked light with the original game, and times them.
func _ready() -> void:
	J.fixed = true
	for i in 6:
		var t0 := Time.get_ticks_msec()
		var w := World.new()
		w.load_arena(i)
		var ms := Time.get_ticks_msec() - t0
		t0 = Time.get_ticks_usec()
		for k in 10:
			w.flood((k * 97) % w.nav.size())
		var fl := (Time.get_ticks_usec() - t0) / 10000.0
		var l := w.mesh.surface_get_arrays(0)
		var c: PackedFloat32Array = l[Mesh.ARRAY_CUSTOM0]
		var s := [0.0, 0.0, 0.0]
		for q in c.size():
			s[q % 3] += c[q]
		var got: Array = w.nav_figures() + [l[Mesh.ARRAY_VERTEX].size()] + s
		var want: Array = Golden.DATA["arena %d nav" % i] + Golden.DATA["arena %d light" % i]
		var worst := 0.0
		for q in want.size():
			worst = maxf(worst, absf(got[q] - want[q]) / absf(want[q]))
		print(w.d.name, " load ms ", ms, " flood ms ", fl, " worst difference % ", snappedf(worst * 100, 0.001), " nav ", got.slice(0, 3), " want ", want.slice(0, 3))
