# Pictures of the dressing page, the wardrobe in the tank, a chase with every trail, and the page with your addresses.
# Four pictures make a sheet. It uses a tank of its own, but the menu reads the real one, so do not run it on a
# computer where somebody keeps fish: it gives the player a lot of doubloons.
extends "res://tests/menu_look.gd"

const OUT := [
	{"hat": "crown", "glasses": "pixel", "trail": "rainbow"}, {"hat": "viking", "trail": "ink"}, {"hat": "pirate", "glasses": "star", "trail": "coins"},
	{"hat": "cowboy", "trail": "hearts"}, {"hat": "beanie", "glasses": "goggles", "trail": "stars"}, {"hat": "party", "trail": "bubbles"},
]
var chase := false


func _ready() -> void:
	super()
	purse.coins = 2500
	purse.wardrobe = ["hat:top", "hat:party", "glasses:star", "trail:hearts", "trail:rainbow", "hat:pirate"]
	set_up.looks = {"gold": {"hat": "top", "glasses": "star", "trail": "rainbow"}}
	plan = [
		func():
			pick_fish(6)
			menu.open("dress")
			menu._choose("viking"),
		func(): pass,
		func():
			menu.open("friends")
			host_lan()
			menu._closed.hide() # the test machine has no network
			menu._hosting.show()
			menu._lan_box.show()
			menu._room_box.hide()
			menu._draw_addresses([["Hamachi", "25.41.102.7:7777"], ["Your network", "192.168.1.20:7777"]])
			menu._addresses.get_child(0).get_child(1).pressed.emit()
			print("copied: ", DisplayServer.clipboard_get(), " ", menu._addresses.get_child(0).get_child(1).text),
		func():
			leave_net()
			menu.open("main")
			tank_later(),
		func(): aquarium._pick(""),
		func(): pass,
		func():
			aquarium.close()
			set_up.map = 0
			set_up.bots = 6
			set_up.mode = "ffa"
			chase = true
			play(),
		func(): pass,
	]


func tank_later() -> void:
	chase = false
	if game.on:
		leave_match()
	tank()


func tank() -> void:
	var s := AquaSim.new()
	s.at = Time.get_unix_time_from_system()
	s.fresh = false
	s.coins = 900
	s.wardrobe = ["hat:crown", "hat:party", "hat:beanie", "hat:chef", "glasses:pixel", "glasses:three", "trail:rainbow", "trail:coins"]
	for q in [["gold", "crown", "pixel", "rainbow"], ["blob", "chef", "", ""], ["puffer", "party", "three", ""], ["hammer", "beanie", "goggles", "coins"], ["smiler", "party", "three", "hearts"], ["lion", "", "pixel", ""]]:
		s._lay(q[0], "", 0, [])
		s.eggs[-1].left = 0.0
		var f := s.hatch(s.eggs[-1].id)
		f.grow = 1.0
		f.hat = q[1]
		f.glasses = q[2]
		f.trail = q[3]
	s.save("user://dress_look.json")
	aquarium.path = "user://dress_look.json"
	open_aquarium()
	aquarium._look_at(s.fish[0].id)
	for f in aquarium.sim.fish:
		aquarium.sim.tips[f.id] = 4.0
	aquarium._pick("wear")


func place_them() -> void:
	super()
	if not chase:
		return
	var i := 0
	for e in game.ents:
		if e == game.me:
			continue
		e.wear = OUT[i]
		e.p = Vector3(-4.2 + fmod(view.now * 5 + i * 1.3, 8.6), 0.4 + (i % 3) * 1.3, 8.6 - i * 0.5)
		e.v = Vector3(5, 0, 0)
		e.yaw = -PI / 2 + 0.35
		i += 1
