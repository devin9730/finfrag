# How many corners each arena has to draw, and how long it takes to build.
extends Node


func _ready() -> void:
	for i in Arenas.list().size():
		var t0 := Time.get_ticks_msec()
		var w := World.new()
		w.load_arena(i)
		var o := []
		for m in [w.mesh, w.deco, w.glass]:
			o.append(m.surface_get_array_len(0) if m != null else 0)
		print(w.d.name, " ms ", Time.get_ticks_msec() - t0, " walls ", o[0], " things ", o[1], " glass ", o[2])
