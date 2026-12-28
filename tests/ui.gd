# Walks through every menu page and message and shows them on sheets of four pictures.
extends "res://scripts/main.gd"

var step := 0
var wait := 0.0
var sheet := Image.create_empty(1280, 720, false, Image.FORMAT_RGB8)
var board := TextureRect.new()
var n := 0


func _ready() -> void:
	super()
	var l := CanvasLayer.new()
	l.layer = 9
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_child(board)
	add_child(l)


func _input(_ev: InputEvent) -> void:
	pass # the test presses keys of its own


func photo() -> void:
	var i := get_viewport().get_texture().get_image()
	i.convert(Image.FORMAT_RGB8)
	i.resize(640, 360, Image.INTERPOLATE_LANCZOS)
	sheet.blit_rect(i, Rect2i(0, 0, 640, 360), Vector2i(n % 2 * 640, n / 2 % 2 * 360))
	n += 1


func folds(open: Array) -> void:
	for b in menu._list.find_children("*", "Button", true, false):
		for t in open:
			if b.text.ends_with(t):
				b.pressed.emit()


func _process(dt: float) -> void:
	if board.visible and board.texture != null:
		wait -= dt
		if wait > 0:
			return
		board.hide()
		board.texture = null
	super(dt)
	wait += dt
	if wait < 0.5:
		return
	wait = 0
	if step > 0:
		photo()
	print("step ", step)
	if n > 0 and n % 4 == 0 and step > 0 and board.texture == null:
		board.texture = ImageTexture.create_from_image(sheet)
		board.show()
		wait = 3.4
	match step:
		0:
			pass
		1:
			folds(["Crosshair", "Play with friends"])
			menu._scroll.set_deferred("scroll_vertical", 400)
		2:
			set_up.fish = 4
			pick_fish(4)
			folds(["Crosshair", "Controls", "Mouse, sound and screen"])
			menu._scroll.set_deferred("scroll_vertical", 900)
		3:
			folds(["Play with friends"])
			host_lan()
			menu._scroll.set_deferred("scroll_vertical", 0)
		4:
			leave_net()
			set_up.map = 2
			set_up.crt = true
			play()
			game.keys.fire = 1
			hud.krill("Double Krill!", "You netted Meh. 1st place with 3")
			hud.medal("In the bag")
			hud.feed(game.me, game.ents[1], "netted")
			hud.feed(game.ents[2], game.ents[1], "cabled")
		5:
			print("shots ", game.me.shots)
			on_ouch(30, game.ents[1].id, false)
			hud.hit_mark(true)
			game.me.hp = 20
		6:
			pause(true)
		7:
			resume()
			game.cfg.mode = "race"
			game.start()
			game.end_match()
			game.vote.mo = [0, 1, 2, 3]
			game.vote.mc = [0, 0, 0, 0]
		8, 9:
			hud.vote_by_number(1)
			hud.vote_by_number(7)
			step += 0
	step += 1
