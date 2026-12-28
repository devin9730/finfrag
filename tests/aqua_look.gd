# Shows the aquarium at work: a hatching, a full tank, feeding and cleaning. Uses a tank of its own.
# All shaders of the aquarium start with common.gdshaderinc: lin() turns the finished colour into what this version of
extends "res://scripts/main.gd"

const P := "user://aqua_look.json"
var t := 0.0
var did := 0


func _input(_ev: InputEvent) -> void:
	pass


func fill() -> void:
	var s := AquaSim.new()
	s.at = Time.get_unix_time_from_system()
	s.fresh = false
	s.coins = 4321
	s.stored = 2
	for q in [["gold", "", 1.0], ["blob", "reverse", 1.0], ["puffer", "", 0.3], ["flying", "", 0.8], ["hammer", "", 1.0], ["sword", "holo", 1.0], ["eel", "", 1.0], ["angler", "ghost", 1.0], ["lion", "", 1.0], ["smiler", "", 1.0], ["gold", "ghost", 0.0]]:
		s._lay(q[0], q[1], 0, [])
		s.eggs[-1].left = 0.0
		var f := s.hatch(s.eggs[-1].id)
		f.grow = q[2]
		f.full = 0.4
	for d in [["ship", 4.4, -1.4], ["castle", -5.2, -1.5], ["chest", 0.6, 0.4], ["diver", -2.2, 0.2], ["coral", 1.9, -0.5], ["plant", -7.2, 0.8], ["skull", -3.3, -1.0], ["sign", 7.2, 1.0], ["pot", 3.4, 1.0], ["wood", -0.7, -1.4]]:
		s.owned[d[0]] = 1
		s.set_down(d[0], d[1], d[2])
	s._lay("lion", "holo", -4.2, [])
	s.eggs[-1].left = 0.0
	s._lay("gold", "", 6.0, [])
	s.save(P)


var sheet := Image.create_empty(1280, 720, false, Image.FORMAT_RGB8)
var n := 0


func photo() -> void:
	var i := get_viewport().get_texture().get_image()
	i.convert(Image.FORMAT_RGB8)
	i.resize(640, 360, Image.INTERPOLATE_LANCZOS)
	sheet.blit_rect(i, Rect2i(0, 0, 640, 360), Vector2i(n % 2 * 640, n / 2 % 2 * 360))
	n += 1
	if n % 4 == 0:
		var l := CanvasLayer.new()
		l.layer = 9
		var b := TextureRect.new()
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.texture = ImageTexture.create_from_image(sheet)
		l.add_child(b)
		add_child(l)
		await get_tree().create_timer(3.2).timeout
		l.queue_free()


# [seconds, what to do then]. A picture is taken just before each step after the first
var plan := [
	[0.5, func():
		aquarium.path = P
		aquarium.view.set_meta("day", true)
		fill()
		open_aquarium()
		aquarium.sim.algae.fill(0.75)
		aquarium.sim.coins = 300
		for i in 14:
			aquarium.sim.poops.append([-6.5 + i, sin(i * 3.0) * 1.5])
		aquarium._pick("clean")],
	[3.2, func():
		aquarium._pick("shop")
		aquarium.sim.algae.fill(0.2)],
	[4.2, func():
		aquarium._pick("fish")
		var s := aquarium.sim
		s.bond(s.fish[0], s.fish[1]).s = 70
		s.bond(s.fish[0], s.fish[4]).s = -80
		s.fish[0].mate = s.fish[1].id
		s.fish[1].mate = s.fish[0].id
		aquarium._look_at(s.fish[0].id)],
	[5.2, func():
		aquarium._pick("")
		aquarium.sim.fish[3].dead = true
		aquarium.sim.fish[3].why = "starved"
		aquarium.sim.fish[8].grief = 9999.0
		aquarium.sim.fish[8].lost = "Bob"
		aquarium._look_at(aquarium.sim.fish[8].id)
		aquarium.view.act("fight", aquarium.sim.fish[4], aquarium.sim.fish[5], 9)],
	[7.2, func(): pass],
	[8.6, func(): aquarium._start_hatching(aquarium.sim.eggs[0])],
	[10.8, func(): pass],
	[12.2, func(): pass],
	[12.95, func(): pass],
	[13.6, func(): pass],
]


func _process(dt: float) -> void:
	super(dt)
	t += minf(dt, 0.1)
	if did == 1:
		var a := t * 5
		aquarium.view.pointer = Vector3(sin(a) * 3.4 - 2, 5 + cos(a * 0.7) * 2.4, 3.3)
		aquarium.view.wiping = true
	if did < plan.size() and t > plan[did][0]:
		if did > 0 and did != 5:
			photo()
		plan[did][1].call()
		did += 1
