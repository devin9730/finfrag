# Stares at the thing on The Bottom until it comes, with made-up sounds to check that sound files are found.
extends "res://scripts/main.gd"

var sheet := Image.create_empty(1280, 720, false, Image.FORMAT_RGB8)
var board := TextureRect.new()
var n := 0
var began := false
var t := 0.0
var loud := 0.0
var log_at := 0.0


func tone(path: String, hz: float, secs: float) -> void:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	var b := PackedByteArray()
	b.resize(int(22050 * secs) * 2)
	for i in b.size() / 2:
		b.encode_s16(i * 2, int(9000 * sin(i * TAU * hz / 22050)))
	w.data = b
	w.save_to_wav(path)


func _ready() -> void:
	for f in ["sounds", "music"]:
		DirAccess.make_dir_recursive_absolute("user://" + f)
	tone("user://sounds/bubbler-1.wav", 300, 0.2)
	tone("user://sounds/bubbler-2.wav", 350, 0.2)
	tone("user://sounds/eel-cable.wav", 200, 0.5)
	tone("user://sounds/krill-double-1.wav", 500, 0.4)
	tone("user://music/menu.wav", 100, 1)
	tone("user://music/battle.wav", 120, 1)
	super()
	print("sounds found: ", audio.bank.keys(), " ", audio.bank.w1.size(), " music ", audio.music.keys(), " not found ", audio.missing)
	print("loops ", audio.bank.w5[0][0].loop_mode, " ", audio.bank.w5[0][0].loop_end, " music ", audio.music.menu.loop_end)
	var l := CanvasLayer.new()
	l.layer = 9
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_child(board)
	add_child(l)


func photo(n: int) -> void:
	var i := get_viewport().get_texture().get_image()
	i.convert(Image.FORMAT_RGB8)
	i.resize(640, 360)
	sheet.blit_rect(i, Rect2i(0, 0, 640, 360), Vector2i(n % 2 * 640, n / 2 % 2 * 360))
	if n == 3:
		board.texture = ImageTexture.create_from_image(sheet)
		board.show()


func _process(dt: float) -> void:
	t += minf(dt, 0.05)
	log_at -= dt
	loud = maxf(loud, AudioServer.get_bus_peak_volume_left_db(0, 0))
	if not began:
		if t > 1.5:
			began = true
			print("menu music playing ", audio._decks.map(func(d): return d.playing))
			set_up.map = 5
			set_up.bots = 1
			play()
		super(dt)
		return
	if game.on:
		if log_at < 0:
			log_at = 1.5
			print("t ", snappedf(t, 0.1), " music ", audio._decks.map(func(d): return [d.playing, snappedf(d.volume_linear, 0.01)]), " master ", snappedf(AudioServer.get_bus_peak_volume_left_db(0, 0), 0.1), " dB, arcs ", audio._arcs.size(), " stare ", snappedf(view.stare, 0.1))
			audio.sfx("w1")
			audio.sfx("w1", game.me.eye() + Vector3(3, 0, 0))
			audio.voice("krill2")
		for e in game.ents:
			if e.bot:
				e.dead = true
				e.rt = 1e6
		if not game.me.dead:
			if t < 3.5:
				audio.arc(game.me)
			game.me.p = Vector3(0, 2.98, 0)
			game.me.v = Vector3.ZERO
			game.me.hp = 100
			var d := view.smiler - game.me.eye()
			game.me.yaw = atan2(-d.x, -d.z)
			game.me.pitch = atan2(d.y, Vector2(d.x, d.z).length())
			game.keys.zoom = 1
	var was := view.lunge
	super(minf(dt, 0.05))
	if n == 0 and view.stare > 4 or n == 1 and view.lunge > 0.4 or n == 2 and view.lunge > 0.72 or n == 3 and was > 0 and view.lunge == 0:
		if n == 3:
			print("eaten: dead ", game.me.dead, " krills ", game.me.frags, " maw ", snappedf(view.maw, 0.01), " says ", hud._l.ctr_b.text)
		n += 1
		await RenderingServer.frame_post_draw
		photo(n - 1)
