# Where the time goes when an arena is loaded, and how heavy its models are.
extends Node3D


func _ready() -> void:
	for i in [8, 10]:
		var t := [Time.get_ticks_msec()]
		var say := func(what: String): print("  ", what, " ", Time.get_ticks_msec() - t[0], " ms"); t[0] = Time.get_ticks_msec()
		var w := World.new()
		w.load_arena(i, false)
		print(w.d.name, " boxes ", w.lo.size(), " lights ", w.lights.size(), " things ", w.items.size())
		say.call("boxes and ways")
		w._bake()
		say.call("light")
		for f in [w.kit.deco] + w.kit.more:
			var m := MB.new()
			f.call(m)
			say.call("model")
			m.done()
			print("  corners ", m.v.size())
			say.call("mesh")
		w.kit = ArenaKit.new()
		w.d.build.call(w.kit)
		say.call("list of boxes")
