# Seven fish in two rows, close enough to judge the lines round them.
extends "res://scripts/main.gd"

var t := 0.0
var step := -1


func _input(_ev: InputEvent) -> void:
	pass


func _process(dt: float) -> void:
	if game.on:
		var i := 0
		for e in game.ents:
			if e == game.me:
				continue
			e.fi = i
			e.f = game.fish[i]
			e.p = Vector3(-3.6 + (i % 4) * 2.4 + (1.2 if i > 3 else 0.0), 1.2 if i > 3 else -0.6, 9.4)
			e.v = Vector3.ZERO
			e.yaw = 1.4
			e.pitch = 0
			e.safe = 0
			e.dead = false
			e.hp = 100
			e.flash = 0
			i += 1
		game.me.p = Vector3(0, 0.02, 15)
		game.me.v = Vector3.ZERO
		game.me.yaw = 0
		game.me.pitch = 0
		game.me.dead = false
	view.draw(0.016)
	t += minf(dt, 0.1)
	var want := int(t / 2.0)
	if want != step:
		step = want
		if step == 0:
			set_up.map = 0
			set_up.bots = 7
			set_up.mode = "ffa"
			set_up.lc = 3
			_lines()
			play()
			hud.hide()
		elif step == 1:
			view.line_alpha = 1.0
			view.line_width = 4
		elif step == 2:
			game.cfg.mode = "team"
