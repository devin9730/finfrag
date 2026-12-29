# Turns the pages of the menu and looks at outlined fish. Sheets of four pictures.
# Change plan to look at other pages. A picture is taken before each step, and four of them make a sheet that stays
# on the screen for three seconds. The last picture of the test run shows the sheet once more.
extends "res://scripts/main.gd"

var t := 0.0
var did := 0
var n := 0
var hold := 0.0
var sheet := Image.create_empty(1280, 720, false, Image.FORMAT_RGB8)
var board := TextureRect.new()

var plan: Array = [
	func():
		set_up.scene = 6
		set_up.map = 6
		menu.open("main"),
	func(): menu.open("fight"),
	func():
		menu.open("setup")
		menu._tab("screen"),
	func():
		set_up.bots = 3
		set_up.mode = "ffa"
		play()
		game.me.frags = 20
		hud.hide(),
	func(): pass,
]


# stands the others in front of you, one of them half behind a wall
func look(mode: String) -> void:
	set_up.map = 0
	set_up.mode = mode
	set_up.bots = 6
	play()
	var me := game.me
	me.p = Vector3(0, 0.02, 14)
	me.yaw = 0
	me.pitch = 0
	place_them()


func place_them() -> void:
	var i := 0
	for e in game.ents:
		if e == game.me:
			continue
		e.p = Vector3(-3.4 + i * 1.35, 0.02, 9.5 - i * 1.6)
		e.v = Vector3.ZERO
		e.yaw = 0.6 + i
		e.pitch = 0
		e.safe = 0
		e.dead = false
		e.hp = 100
		i += 1
	game.me.p = Vector3(0, 0.02, 14) if game.cfg.map == 0 else Vector3(10, 0.02, 9)
	game.me.v = Vector3.ZERO
	game.me.yaw = 0.0 if game.cfg.map == 0 else 0.9
	game.me.pitch = 0
	game.me.hp = 100
	game.me.dead = false


func _ready() -> void:
	super()
	var l := CanvasLayer.new()
	l.layer = 9
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_child(board)
	add_child(l)


func _input(_ev: InputEvent) -> void:
	pass


func photo() -> void:
	var i := get_viewport().get_texture().get_image()
	i.convert(Image.FORMAT_RGB8)
	i.resize(640, 360, Image.INTERPOLATE_LANCZOS)
	sheet.blit_rect(i, Rect2i(0, 0, 640, 360), Vector2i(n % 2 * 640, n / 2 % 2 * 360))
	n += 1
	if n % 4 == 0:
		board.texture = ImageTexture.create_from_image(sheet)
		hold = 3.0


func _process(dt: float) -> void:
	if hold > 0:
		hold -= dt
		if hold <= 0:
			board.texture = null
		return
	super(dt)
	if game.on and not paused:
		place_them()
	t += minf(dt, 0.1)
	if t > 0.9 and did < plan.size():
		t = 0.0
		photo()
		if hold <= 0 or true:
			plan[did].call()
			did += 1
