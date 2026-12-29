# Every kind of fish in every hat and pair of glasses, close up. Four sheets.
extends "res://scripts/main.gd"

var t := 0.0
var step := -1
const HATS := ["paper", "party", "cone", "beanie", "chef", "cowboy", "pirate", "top", "viking", "crown"]
const EYES := ["reading", "goggles", "three", "star", "pixel"]


func _input(_ev: InputEvent) -> void:
	pass


func _process(dt: float) -> void:
	t += minf(dt, 0.1)
	step = int(t / 1.6)
	menu.hide()
	view.now += dt
	view._start_pools()
	view._n = 0
	view._n2 = 0
	view.eye = Vector3(0, 2, 0)
	view.cam.position = view.eye
	view.cam.rotation = Vector3.ZERO
	view.cam.fov = 40
	view.crt.hide()
	for i in 10:
		var col := i % 5
		var row := i / 5
		var p := Vector3(-5.0 + col * 2.5, 3.2 - row * 2.2, -6.6)
		var hat: String = HATS[(i * 3 + step * 3) % 10]
		var eyes: String = EYES[(i + step + row) % 5]
		var turn: float = PI + [0.6, -0.5, 0.1, 1.5][step % 4]
		var wear := {"hat": hat, "glasses": eyes}
		if i < 8:
			view._draw_fish(View.place(p, turn, 0.12), i, 1, 0, Vector3.ONE, {}, i + 1, Color(1, 0.78, 0.18, 0.8), wear)
		else:
			var sp: String = ["lion", "smiler"][i - 8]
			if view.deep.is_empty():
				DeepCreatures.make(view.deep)
			var at := View.place(p, turn, 0.12)
			if sp == "lion":
				view.model(aquarium.view.mesh("lion"), at, Vector3.ONE)
			else:
				view.model(view.deep.head, at * View.place(Vector3.ZERO, 0, 0, 0, Vector3.ONE * 0.78), Vector3.ONE)
				view.model(view.deep.jaw, at * View.place(Vector3.ZERO, 0, 0, 0, Vector3.ONE * 0.78), Vector3.ONE)
				for s in [-1.0, 1.0]:
					view.model(view.deep.eye, at * View.place(Vector3(s * 0.33, 0.31, -0.73), 0, 0, 0, Vector3.ONE * 0.15), Vector3.ONE)
			for q in Wardrobe.parts(wear, sp, view.now):
				view.model(q[0], at * q[1], Vector3.ONE)
	view._hide_rest()
	view._mm.visible_instance_count = 0
# One sheet each second and a half. Look for hats that float or sink, for fins that stick through a brim, and for glasses that miss the eyes of a fish.
# To look at a single fish, change the loop. The numbers behind all this are in Wardrobe.FIT, one line for each kind of fish.
