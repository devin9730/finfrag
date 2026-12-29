# Goes through the aquarium the way a player does, with a clock that can jump ahead, and prints what happened.
extends "res://scripts/main.gd"

var skip := 0.0
var bad := 0
var t := 0.0
var did := 0


func _input(_ev: InputEvent) -> void:
	pass


func check(what: String, ok: bool, more = "") -> void:
	bad += 0 if ok else 1
	print("  ok  " if ok else "  WRONG  ", what, "  ", more)


func _ready() -> void:
	for f in ["", ".old", ".new"]:
		DirAccess.remove_absolute(AquaSim.FILE + f)
	super()
	aquarium.clock = func(): return Time.get_unix_time_from_system() + skip


func win(mode: String, mine: int, theirs: int) -> int:
	set_up.mode = mode
	set_up.bots = 3
	play()
	if mode == "ffa" and mine > theirs:
		check("your fish wears it in the match", game.me.wear.get("hat", "") == "party")
	var before := AquaSim.load_from().stored
	for e in game.ents:
		e.frags = theirs if e.team != game.me.team or mode != "team" else 0
	game.me.frags = mine
	if mode == "race":
		game.me.rounds = 1 if mine > theirs else 0
	game.end_match()
	leave_match()
	return AquaSim.load_from().stored - before


var plan := [
	func():
		check("menu button", menu._aquarium.text == "THE AQUARIUM" and menu._aquarium.visible)
		menu._aquarium.pressed.emit()
		check("opens with one egg in the tank", aquarium.visible and not menu.visible and aquarium.sim.eggs.size() == 1 and aquarium.sim.stored == 0)
		check("saved on opening", FileAccess.file_exists(AquaSim.FILE)),
	func():
		aquarium._click(aquarium.view.cam.unproject_position(Vector3(aquarium.sim.eggs[0].x, 0.82, 0.6)), true)
		check("egg not ready yet", aquarium.view.birth.is_empty(), int(aquarium.sim.eggs[0].left))
		aquarium.close()
		check("closing goes back to the menu", menu.visible and view.visible and view.cam.current and not aquarium.view.visible)
		skip += 400
		open_aquarium()
		check("ready after being closed", aquarium.sim.eggs[0].left == 0)
		aquarium._click(aquarium.view.cam.unproject_position(Vector3(aquarium.sim.eggs[0].x, 0.82, 0.6)), true)
		check("hatching starts", not aquarium.view.birth.is_empty()),
	func(): pass,
	func(): pass,
	func(): pass,
	func(): pass,
	func(): pass,
	func(): pass,
	func(): pass,
	func(): pass,
	func(): pass,
	func(): pass,
	func(): pass,
	func(): pass,
	func():
		check("asks for a name", aquarium._naming.visible and aquarium.sim.fish.size() == 1, aquarium._title.text)
		aquarium._name.text = "Finlay"
		aquarium._finish_naming()
		check("named", aquarium.sim.fish[0].name == "Finlay" and aquarium.view.birth.is_empty())
		aquarium.sim.fish[0].full = 0.3
		aquarium.sim.coins = 100
		aquarium._press("feed")
		aquarium.view.shaker.p = Vector3(aquarium.view.actor(aquarium.sim.fish[0]).p.x, 11, 0)
		aquarium.view.pointer = aquarium.view.shaker.p
		for i in 6:
			aquarium.view.tap(),
	func(): check("tapping the tin gives food", aquarium.view.pellets.size() > 0, aquarium.view.pellets.size()),
	func(): pass,
	func(): pass,
	func(): pass,
	func(): pass,
	func(): pass,
	func(): pass,
	func():
		check("the fish ate and paid", aquarium.sim.fish[0].full > 0.35 and aquarium.sim.coins > 100, [aquarium.sim.fish[0].full, aquarium.sim.coins])
		var c := aquarium.sim.coins
		aquarium._press("shop")
		aquarium._buy("wood")
		check("bought", absf(aquarium.sim.coins - c + 70) < 0.01 and aquarium.view.carried.id == "wood")
		aquarium._click(Vector2(600, 520), true)
		check("placed", aquarium.sim.decor.size() == 1 and aquarium.sim.owned.is_empty(), aquarium.sim.decor)
		aquarium._put_away(aquarium.view.cam.unproject_position(Vector3(aquarium.sim.decor[0].x, 0.9, aquarium.sim.decor[0].z)))
		check("put away", aquarium.sim.decor.is_empty() and aquarium.sim.owned.wood == 1)
		aquarium._pick("")
		aquarium.sim.poops = [[1.0, 0.0]]
		aquarium.close()
		skip += 20 * 3600
		open_aquarium()
		check("twenty hours later it has grown", aquarium.sim.fish[0].grow > 0.7 and aquarium.sim.fish[0].name == "Finlay" and aquarium.sim.owned.wood == 1, aquarium.sim.fish[0].grow)
		aquarium._look_at(aquarium.sim.fish[0].id)
		aquarium.sim.coins = 200
		aquarium._card_dress.pressed.emit()
		check("the wardrobe opens for the fish on the card", aquarium._open == "wear" and aquarium._side.visible)
		check("buys and puts on", aquarium.sim.buy_wear("hat", "party"))
		aquarium._wear("hat", "party")
		check("the fish wears it", aquarium.sim.fish[0].hat == "party" and aquarium.sim.coins == 140),
	func():
		aquarium.back()
		aquarium.back()
		aquarium.back()
		check("Esc closes step by step", not aquarium.visible)
		pick_fish(6)
		menu.open("fish")
		menu._go.pressed.emit()
		check("from your fish to the dressing page", menu.page == "dress" and menu._coins.text == "140 doubloons", menu._coins.text)
		menu._choose("party")
		check("a hat from the tank fits your fighter", set_up.looks.gold == {"hat": "party"} and game.my_wear == {"hat": "party"})
		menu._choose("crown")
		menu.draw_dress()
		check("trying on costs nothing and is not worn", view.show_wear == {"hat": "crown"} and game.my_wear == {"hat": "party"} and menu._go.disabled, menu._go.text)
		menu._shop_kind = "trail"
		menu._choose("bubbles")
		menu.draw_dress()
		check("can be bought", not menu._go.disabled and menu._go.text == "BUY FOR 50", menu._go.text)
		menu._go.pressed.emit()
		check("bought and worn", game.my_wear == {"hat": "party", "trail": "bubbles"} and AquaSim.load_from().coins == 90 and AquaSim.load_from().fish[0].hat == "party", game.my_wear)
		pick_fish(1)
		check("another fish has its own outfit", game.my_wear == {})
		pick_fish(6)
		check("and the first keeps its own", game.my_wear.size() == 2)
		menu.back()
		check("back goes to your fish", menu.page == "fish")
		menu._shop_kind = "hat"
		check("winning gives an egg", win("ffa", 20, 3) == 1)
		check("losing does not", win("ffa", 3, 20) == 0)
		check("team win", win("team", 20, 3) == 1)
		check("team loss", win("team", 3, 20) == 0)
		check("race win counts once it is over", win("race", 8, 3) == 1)
		check("race loss", win("race", 3, 8) == 0)
		open_aquarium()
		check("three eggs waiting", aquarium.sim.stored == 3)
		game.my_name = "x"
		aquarium._press("egg")
		check("one placed", aquarium.sim.stored == 2 and aquarium.sim.eggs.size() == 1)
		play()
		check("a match that starts closes the aquarium", not aquarium.visible and game.on)
		leave_match()
		check("and leaving early gives nothing", AquaSim.load_from().stored == 2)
		print("wrong: ", bad),
]


func _process(dt: float) -> void:
	super(dt)
	t += minf(dt, 0.1)
	if t > 0.5 + did * 0.45 and did < plan.size():
		plan[did].call()
		did += 1
