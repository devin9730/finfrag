# The end of a match: the cursor comes free, maps and modes are apart, and clicks and keys both count.
# It plays a match with four fish, then a round of a race, where only the map can be chosen.
extends "res://scripts/main.gd"

var t := 0.0
var did := 0
var bad := 0


func check(what: String, ok: bool, more = "") -> void:
	bad += 0 if ok else 1
	print("  ok  " if ok else "  WRONG  ", what, "  ", more)


func _notification(_what: int) -> void:
	pass # the test window has no focus, which would pause the game


func press(k: Key) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = true
	_key(e)


func click(text: String) -> void:
	for q in finish._rows:
		if q[0].text.ends_with(text.to_upper()):
			for down in [true, false]:
				var e := InputEventMouseButton.new()
				e.button_index = MOUSE_BUTTON_LEFT
				e.pressed = down
				e.position = get_viewport().get_final_transform() * (q[0].get_global_transform_with_canvas() * (q[0].size / 2))
				e.global_position = e.position
				Input.parse_input_event(e)


func end_one(mode: String, bots: int) -> void:
	set_up.mode = mode
	set_up.bots = bots
	set_up.map = 2
	play()
	_grab(true)
	for e in game.ents:
		e.frags = randi() % 15
		if bots > 5 and e != game.me: # twelve fish take too long to draw here
			e.dead = true
			e.rt = 99
	game.me.frags = 20 if mode != "race" else 8
	game.end_match()


var plan := [
	[0.6, func():
		view.screen(false, 0.25)
		end_one("ffa", 11)
		check("the mouse is caught while playing", Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)],
	[2.2, func():
		check("free once the scores are up", finish.visible and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE)
		finish._shown_at = Time.get_ticks_msec() + 9999 # as if it had only just opened
		click("The Pool")],
	[2.6, func():
		check("a stray click in the first moment does nothing", finish.my_vote == null, finish.my_vote)
		finish._shown_at = 0],
	[3.2, func(): click("The Pool")],
	[3.6, func():
		check("a click votes for a map", finish.my_vote == 6 and game.vote.c.max() == 1, finish.my_vote)
		check("and leaves the mode alone", finish.my_mode == null)
		click("Teams")],
	[4.0, func():
		check("a click votes for a mode", finish.my_mode == 1, finish.my_mode)
		check("the mouse stays free", Input.mouse_mode == Input.MOUSE_MODE_VISIBLE)
		press(KEY_1)
		press(KEY_R)
		check("keys work too", finish.my_vote == 0 and finish.my_mode == 3, [finish.my_vote, finish.my_mode])
		press(KEY_0)
		check("0 is the tenth map", finish.my_vote == 10, finish.my_vote)
		press(KEY_6)
		press(KEY_W)
		check("both changed again", finish.my_vote == 6 and finish.my_mode == 1, [finish.my_vote, finish.my_mode])],
	[6.0, func(): press(KEY_ENTER)],
	[6.5, func():
		check("the next match is what was chosen", game.on and not game.over and game.world.index == 6 and game.cfg.mode == "team", [game.world.d.name, game.cfg.mode])
		check("and takes the mouse", Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or not get_window().has_focus(), get_window().has_focus())
		leave_match()
		check("leaving goes back to the menu", menu.visible and not finish.visible and not hud.visible)
		end_one("race", 3)],
	[8.2, func():
		check("no mode between the rounds of a race", finish.visible and finish._rows.all(func(q): return not q[3]) and finish._rows.size() == 10)
		print("wrong: ", bad)],
]


func _process(dt: float) -> void:
	super(dt)
	t += minf(dt, 0.1)
	if did < plan.size() and t > plan[did][0]:
		did += 1
		plan[did - 1][1].call()
