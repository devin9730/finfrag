# The Fish Exchange as you see it, worked with real clicks. It uses a tank of its own.
extends "res://scripts/main.gd"

var t := 0.0
var did := 0
var bad := 0
var later := 0.0


func check(what: String, ok: bool, more = "") -> void:
	bad += 0 if ok else 1
	print("  ok  " if ok else "  WRONG  ", what, "  ", more)


func _notification(_what: int) -> void:
	pass


func click(b: Control) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = get_viewport().get_final_transform() * (b.get_global_transform_with_canvas() * (b.size / 2))
		e.global_position = e.position
		Input.parse_input_event(e)


var plan := [
	[0.3, func():
		for k in ["", ".old", ".new"]:
			DirAccess.remove_absolute("user://market_look.json" + k)
		var s := AquaSim.new()
		s.fresh = false
		s.coins = 2000
		s.at = Time.get_unix_time_from_system()
		s._lay("gold", "", 0, [])
		s.eggs[-1].left = 0.0
		s.hatch(s.eggs[-1].id)
		s.save("user://market_look.json")
		aquarium.path = "user://market_look.json"
		aquarium.clock = func() -> float: return Time.get_unix_time_from_system() + later
		open_aquarium()],
	[0.5, func(): click(aquarium._tool_b.stocks)],
	[0.7, func():
		check("the button opens the exchange", aquarium.exchange.visible and not aquarium._side.visible and not aquarium._card.visible)
		click(aquarium.exchange._rows[3][0])],
	[1.0, func():
		check("a click picks a company", aquarium.exchange.picked == 3 and aquarium.exchange._name.text == "Angler Lighting")
		click(aquarium.exchange._deals[10])],
	[1.3, func():
		check("buys ten", aquarium.sim.market.shares == {"ANGL": 10} and aquarium.sim.coins < 2000, [aquarium.sim.coins, aquarium._money.text])
		check("and saves at once", AquaSim.load_from("user://market_look.json").market.shares == {"ANGL": 10})
		aquarium.exchange.choose(5)
		click(aquarium.exchange._deals["max"])],
	[1.6, func():
		check("spends all but the change", aquarium.sim.coins < aquarium.sim.market.price(5) * 1.01 and aquarium.sim.market.have(5) > 5, [aquarium.sim.coins, aquarium.sim.market.shares])
		later = 7200.0],
	[2.9, func():
		aquarium.exchange.choose(3)
		check("two hours later", aquarium.sim.market.tick == int((Time.get_unix_time_from_system() + later) / 30), aquarium.exchange._own.text)],
	[4.2, func():
		click(aquarium.exchange._deals["all"])],
	[4.5, func():
		check("sells all", aquarium.sim.market.have(3) == 0 and aquarium.sim.coins > 10, aquarium.sim.coins)
		later += 86400.0
		aquarium.back()
		check("Esc closes the exchange first", aquarium.visible and not aquarium.exchange.visible)
		aquarium.close()
		later += 86400.0
		open_aquarium()
		check("away for a day", aquarium._toasts.get_child_count() > 1, aquarium._toasts.get_children().map(func(c): return c.get_child(0).text))
		aquarium.close()
		print("wrong: ", bad)
		aquarium.clock = func() -> float: return Time.get_unix_time_from_system() + later
		open_aquarium()
		aquarium._pick("stocks")
		aquarium.exchange.span = 2
		aquarium.exchange.choose(7)],
]


func _process(dt: float) -> void:
	super(dt)
	t += minf(dt, 0.1)
	if did < plan.size() and t > plan[did][0]:
		did += 1
		plan[did - 1][1].call()
