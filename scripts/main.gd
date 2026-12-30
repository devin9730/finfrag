# Finfrag. Ties the match, the drawing, the sound, the menus and the network together and reads the keys.
extends Node

const KEYS := {
	KEY_W: "f", KEY_UP: "f", KEY_S: "b", KEY_DOWN: "b", KEY_A: "l", KEY_LEFT: "l", KEY_D: "r", KEY_RIGHT: "r", KEY_SPACE: "j",
}

var set_up := Settings.new()
var game := Match.new()
var net := NetPlay.new()
var view := View.new()
var audio := Audio.new()
var hud := Hud.new()
var finish := EndScreen.new() # the scores and the vote after a match
var menu := Menu.new()
var room_setup := RoomSetup.new()
var aquarium := Aquarium.new()
var paused := false
var net_note := ""
var purse := AquaSim.new() # the doubloons and clothes in the aquarium when it was last saved

var _board_in := 0.0
var _prize := false # an egg is still due for this match
var _save_in := 0.0


func _ready() -> void:
	set_up.read()
	purse = AquaSim.load_from()
	add_child(game)
	net.game = game
	game.net = net
	game.show = self
	game.add_child(net)
	net.changed.connect(_net_changed)
	view.game = game
	view.fov = set_up.fov
	view.my_fish = set_up.fish
	view.show_wear = wear_of(set_up.fish)
	add_child(view)
	audio.view = view
	audio.game = game
	add_child(audio)
	add_child(room_setup)
	var layer := CanvasLayer.new()
	layer.layer = 1
	add_child(layer)
	hud.game = game
	hud.view = view
	hud.set_up = set_up
	hud.net = net
	finish.again.connect(_again)
	finish.leave_match.connect(leave_match)
	finish.voted.connect(func(i, for_mode):
		audio.sfx("tick", null, 0.8)
		net.vote_for(i, for_mode))
	layer.add_child(hud)
	hud.hide()
	finish.game = game
	finish.net = net
	finish.audio = audio
	layer.add_child(finish)
	menu.boss = self
	menu.set_up = set_up
	menu.game = game
	menu.net = net
	layer.add_child(menu)
	aquarium.audio = audio
	aquarium.closed.connect(_aquarium_closed)
	layer.add_child(aquarium)
	_apply()
	_to_cfg()
	_background()
	_lines()
	view.screen(set_up.crt, set_up.res)
	audio.volume(set_up.vol, set_up.music)
	audio.play_track("menu")
	if set_up.full:
		_full(true)
	get_window().size_changed.connect(_fit)
	_fit()


# the menus grow with the window, but a little slower than it
func _fit() -> void:
	var h := float(get_window().size.y)
	get_window().content_scale_factor = lerpf(1.0, 0.8, clampf((h - 720) / 360, 0, 1))


func _apply() -> void:
	game.my_fish = set_up.fish
	game.my_wear = wear_of(set_up.fish)
	view.show_wear = game.my_wear
	game.my_name = set_up.name if set_up.name.strip_edges() != "" else game.fish[set_up.fish].name


# what a kind of fish has on. Only things that you own
func wear_of(i: int) -> Dictionary:
	var o := Wardrobe.clean(set_up.looks.get(game.fish[i].id))
	for k in o.keys():
		if not purse.owns(k, o[k]):
			o.erase(k)
	return o


# id "" takes it off
func wear(kind: String, id: String) -> void:
	var o := wear_of(set_up.fish)
	if id == "":
		o.erase(kind)
	elif purse.owns(kind, id):
		o[kind] = id
	set_up.looks[game.fish[set_up.fish].id] = o
	_apply()
	_save_soon()
	net.pick_fish(set_up.fish)


func buy_wear(kind: String, id: String) -> bool:
	purse = AquaSim.buy_from_menu(kind, id)
	return purse.owns(kind, id)


func _to_cfg() -> void:
	for k in ["map", "mode", "bots", "skill", "limit", "fill"]:
		game.cfg[k] = set_up.get(k)


func _save_soon() -> void:
	_save_in = 0.5


func _grab(v: bool) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if v else Input.MOUSE_MODE_VISIBLE
	if v:
		var f := get_viewport().gui_get_focus_owner()
		if f != null:
			f.release_focus()


func _full(v: bool) -> void:
	get_window().mode = Window.MODE_FULLSCREEN if v else Window.MODE_WINDOWED


# ---------- what the buttons do ----------

func play() -> void:
	if net.role == "client" or net.role == "host" and net.link.state != "open":
		return
	net_note = ""
	_apply()
	_to_cfg()
	set_up.write()
	game.start()
	_grab(true)


# the arena behind the menu: the one you like best, or the one you are about to play in
func _background() -> void:
	if not game.on:
		game.load_world(set_up.map if menu.page == "fight" or set_up.scene < 0 else set_up.scene)


func _lines() -> void:
	view.line_own = set_up.lc >= Menu.LINES.size()
	view.line_colour = Color(Menu.LINES[mini(set_up.lc, Menu.LINES.size() - 1)][1])
	view.line_alpha = set_up.lo
	view.line_width = set_up.lw


func menu_page(id: String) -> void:
	view.showing = id in ["fish", "setup", "dress"]
	view.show_side = {"fish": 0.42, "dress": 0.55}.get(id, 0.7)
	view.show_up = {"fish": 0.42, "dress": 0.0}.get(id, 0.0)
	view.show_size = {"fish": 1.0, "dress": 0.8}.get(id, 0.55)
	_background()


func open_aquarium() -> void:
	if game.on or aquarium.visible:
		return
	menu.hide()
	view.hide()
	aquarium.open(view.fish_mesh, self)


func _aquarium_closed() -> void:
	purse = AquaSim.load_from()
	_apply()
	view.show()
	view.cam.make_current()
	view.arena_loaded() # the aquarium has changed the light and the water
	if not game.on:
		_grab(false)
		menu.show()
		menu.open("main")


# winning a match earns an egg for The Aquarium
func _give_prize() -> void:
	if not _prize:
		return
	_prize = false
	if game.i_won():
		AquaSim.win_egg()
		purse = AquaSim.load_from()
		finish.tell("You won an egg! Open it in The Aquarium")
		audio.sfx("medal", null, 0.8)


func resume() -> void:
	pause(false)


func pause(v: bool) -> void:
	if not game.on or game.over:
		return
	paused = v
	view.paused = v
	game.clear_keys()
	menu.visible = v
	hud.visible = not v
	if v:
		_from_cfg()
		menu.show_pause(true)
	_grab(not v)


# what is being played now, which a vote may have changed
func _from_cfg() -> void:
	if net.role != "client":
		for k in ["map", "mode"]:
			set_up.set(k, game.cfg[k])


func restart() -> void:
	for k in menu.pend:
		set_up.set(k, menu.pend[k])
	play()


func leave_match() -> void:
	_give_prize()
	if net.role == "client":
		net.leave()
	else:
		_from_cfg()
		game.stop()
		_to_menu()
		if net.role == "host":
			net.lobby()


func _to_menu() -> void:
	paused = false
	view.paused = false
	_board_in = 0
	game.clear_keys()
	view.clear_effects()
	_grab(false)
	hud.hide()
	finish.hide()
	menu.show()
	menu.show_pause(false)
	audio.play_track("menu")
	if net.role != "client":
		_to_cfg()
	_background()


func pick_fish(i: int) -> void:
	set_up.fish = i
	view.my_fish = i
	_apply()
	_save_soon()
	if game.on and game.me != null and net.role != "client":
		game.me.next_fish = i
		game.me.next_wear = game.my_wear
	net.pick_fish(i)
	menu.draw_card()
	menu.refresh()


func swap_fish() -> void:
	net.swap()
	pause(false)


func option(k: String) -> void:
	_save_soon()
	match k:
		"fov":
			view.fov = set_up.fov
		"vol", "music":
			audio.volume(set_up.vol, set_up.music)
		"scene":
			_background()
		"lc", "lo", "lw":
			_lines()
		"res", "crt":
			view.screen(set_up.crt, set_up.res)
		"full":
			_full(set_up.full)
		"name":
			_apply()
			if net.role == "host":
				net.lobby()
		"map":
			if not game.on:
				game.cfg.map = set_up.map
				_background()
		"mode", "bots", "skill", "limit", "fill":
			if net.role != "client":
				game.cfg[k] = set_up.get(k)
				if game.on and k in ["bots", "fill"] and not game.over:
					game.fill_bots(true)
					net.roster_changed = true


func _net_changed() -> void:
	if menu.is_node_ready():
		menu.refresh()


func host_lan() -> void:
	net_note = ""
	_apply()
	var l := Links.Lan.new()
	l.host()
	if l.state == "closed":
		net_note = l.problem
	else:
		net.host_with(l)
	menu.refresh()


func join_lan(text: String) -> void:
	var a := text.strip_edges().to_lower().trim_prefix("http://")
	a = a.get_slice("/", 0)
	var r := RegEx.create_from_string("^([a-z0-9.-]+)(:([0-9]{1,5}))?$").search(a)
	if r == null or int(r.get_string(3)) > 65535:
		net_note = "Type the address your friend sees, like 192.168.1.20:7777."
		menu.refresh()
		return
	_leave_first()
	set_up.address = a
	_save_soon()
	var l := Links.Lan.new()
	l.join(r.get_string(1), int(r.get_string(3)) if r.get_string(3) != "" else Links.Lan.PORT)
	net.join_with(l)


func host_room() -> void:
	net_note = ""
	_apply()
	var l := Links.Room.new()
	l.host(set_up.service)
	net.host_with(l)


func join_room(text: String) -> void:
	var t := text.strip_edges()
	var base := set_up.service
	if "#" in t:
		var b := Settings.good_address(t.get_slice("#", 0))
		if b != "":
			base = b
		t = t.get_slice("#", 1)
	t = t.to_upper()
	net_note = ""
	if RegEx.create_from_string("^[A-HJ-NP-Z2-9]{5}$").search(t) == null:
		net_note = "A room code is 5 letters and numbers, like K7PQM. You can also paste the whole invite."
	elif base == "":
		net_note = "Paste the whole invite the first time, not only the code."
	if net_note != "":
		menu.refresh()
		return
	_leave_first()
	var l := Links.Room.new()
	l.join(base, t)
	net.join_with(l)


func _leave_first() -> void:
	net_note = ""
	_apply()
	if game.on:
		leave_match()


func leave_net() -> void:
	net_note = ""
	net.leave()
	menu.refresh()


func set_service(s: String) -> void:
	set_up.service = Settings.good_address(s)
	_save_soon()
	menu.refresh()


func install_service(key: String) -> void:
	if RegEx.create_from_string("^[A-Za-z0-9_-]{30,100}$").search(key) == null:
		menu.setup_says("That does not look like a Cloudflare key. Copy the whole key and paste it here.", false)
		return
	menu.setup_says("Setting up your room service. This can take a minute or two…", true)
	var u := await room_setup.install(key)
	if u != "":
		set_up.service = u
		set_up.write()
	menu.setup_says(room_setup.problem if room_setup.problem != "" else "Done. Online play is ready.", false)


func quit() -> void:
	aquarium.close()
	set_up.write()
	net.leave()
	get_tree().quit()


# ---------- keys and mouse ----------

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and game.on:
		game.clear_keys()
		if not game.over and not paused:
			pause(true)
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		_give_prize()
		aquarium.close()
		set_up.write()
		net.leave()


func _input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_F11:
		set_up.full = not set_up.full
		_full(set_up.full)
		menu.full_changed()
		_save_soon()
		return
	if aquarium.visible:
		if ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_ESCAPE:
			aquarium.back()
			get_viewport().set_input_as_handled()
		return
	if not game.on:
		if ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_ESCAPE:
			menu.back()
			get_viewport().set_input_as_handled()
			return
		if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode in [KEY_ENTER, KEY_KP_ENTER] and get_viewport().gui_get_focus_owner() == null:
			play()
			get_viewport().set_input_as_handled()
		return
	if ev is InputEventMouseMotion:
		if not paused and not game.over and not game.me.dead and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			var k := set_up.sens * 0.00095 * lerpf(1, 0.32, view.zoom)
			game.me.yaw -= ev.screen_relative.x * k
			game.me.pitch = clampf(game.me.pitch - ev.screen_relative.y * k, -1.54, 1.54)
	elif ev is InputEventMouseButton:
		_mouse(ev)
	elif ev is InputEventKey:
		_key(ev)


func _mouse(ev: InputEventMouseButton) -> void:
	if not ev.pressed:
		if ev.button_index == MOUSE_BUTTON_LEFT:
			game.keys.fire = 0
		elif ev.button_index == MOUSE_BUTTON_RIGHT:
			game.keys.zoom = 0
		return
	if paused or game.over:
		return
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		_grab(true)
	match ev.button_index:
		MOUSE_BUTTON_LEFT:
			game.keys.fire = 1
			game.keys.tap = 1
		MOUSE_BUTTON_RIGHT:
			game.keys.zoom = 1
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
			var e := game.me
			var i := e.want
			for n in 8:
				i = posmod(i + (1 if ev.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1), 8)
				if e.has[i] and e.am[i] > 0:
					break
			game.set_weapon(e, i)


func _key(ev: InputEventKey) -> void:
	var c := ev.physical_keycode
	if not ev.pressed:
		if KEYS.has(c):
			game.keys[KEYS[c]] = 0
		if c == KEY_TAB and not game.over:
			hud.board.hide()
		return
	if paused:
		if c == KEY_ESCAPE and not ev.echo:
			if not menu.back():
				pause(false)
			get_viewport().set_input_as_handled()
		return
	get_viewport().set_input_as_handled()
	if ev.echo:
		return
	if game.over:
		if c in [KEY_ENTER, KEY_KP_ENTER]:
			_again()
		elif c >= KEY_0 and c <= KEY_9:
			finish.vote_for(posmod(c - KEY_1, 10), false)
		elif c >= KEY_KP_0 and c <= KEY_KP_9:
			finish.vote_for(posmod(c - KEY_KP_1, 10), false)
		elif c in EndScreen.MODE_KEYS:
			finish.vote_for(EndScreen.MODE_KEYS.find(c), true)
		return
	if KEYS.has(c):
		game.keys[KEYS[c]] = 1
		if c == KEY_SPACE:
			game.keys.jt = 1
		return
	match c:
		KEY_TAB:
			hud.show_board()
		KEY_ESCAPE, KEY_P:
			pause(true)
		KEY_F when game.unarmed():
			view.torch_on = not view.torch_on
			audio.sfx("tick", null, 0.6, 0.7)
		KEY_E, KEY_F, KEY_SHIFT:
			game.keys.ab = 1
		KEY_Q:
			if game.me.prev >= 0:
				game.set_weapon(game.me, game.me.prev)
		_:
			if c >= KEY_1 and c <= KEY_8 and not game.me.dead:
				game.set_weapon(game.me, c - KEY_1)


func _again() -> void:
	if game.vote != null and net.role != "client" and finish.visible:
		game.vote.t = 0
		_grab(true)


# ---------- every frame ----------

func _process(dt: float) -> void:
	dt = minf(dt, 0.12 if net.role != "" else 0.05)
	if _save_in > 0:
		_save_in -= dt
		if _save_in <= 0:
			set_up.write()
	net.poll()
	if aquarium.visible:
		aquarium.tick(dt)
		return
	var moving := game.on and (not paused or net.role != "")
	if moving:
		game.advance(dt)
	if game.on and moving:
		view.advance(dt)
	if game.world.dark and (moving or not game.on) and view.advance_deep(dt):
		_eaten()
	view.draw(dt if moving or not game.on else 0.0)
	if game.on and moving:
		hud.update(dt)
		finish.update(dt)
	if _board_in > 0:
		_board_in -= dt
		if _board_in <= 0 and game.on and game.over:
			finish.open(hud.sheet(true))
			hud.hide()
			_grab(false) # to click on what comes next. The next match takes the mouse again
			_give_prize()


func _eaten() -> void:
	audio.sfx("gib", null, 1.0, 0.55)
	audio.sfx("slam", null, 1.0, 0.6)
	if net.role == "client":
		net.up.append(["eaten"])
	else:
		game.hurt(game.me, game.me, 9999, Vector3.ZERO, "eaten")


# ---------- what the match tells us ----------

func arena_loaded() -> void:
	view.arena_loaded()


func match_started() -> void:
	aquarium.close()
	_prize = false
	paused = false
	view.paused = false
	_board_in = 0
	view.clear_effects()
	hud.reset()
	hud.show()
	finish.hide()
	menu.hide()
	audio.play_track("battle")
	if get_window().has_focus():
		_grab(true)


func match_left() -> void:
	_to_menu()


func match_ended() -> void:
	audio.sfx("end", null, 0.85)
	game.keys.fire = 0
	game.keys.zoom = 0
	if paused:
		paused = false
		view.paused = false
		menu.hide()
		hud.show()
	_board_in = 1.3
	_prize = true


func next_match() -> void:
	pass


func respawned() -> void:
	hud.centre("", "", 0)
	for k in ["fire", "tap", "jt", "ab"]:
		game.keys[k] = 0


func left(_e: Swimmer) -> void:
	pass


func weapon_name(i: int) -> void:
	hud.weapon_name(Weapons.LIST[i].name)


func sfx(n: String, p = null, v := 1.0, r := 1.0) -> void:
	audio.sfx(n, p, v, r)


func arc(e: Swimmer) -> void:
	audio.arc(e)


func burst(p, n, c, sp, l := 0.5, k := 0, s := 0.1, g := 0.0) -> void:
	view.burst(p, n, c, sp, l, k, s, g)


func light(p, r, c, l := 0.15) -> void:
	view.light(p, r, c, l)


func fx(k, a, b, c, l, r := 0.0, e = null, big := false) -> void:
	view.fx(k, a, b, c, l, r, e, big)


func part(p, v, s, c, l, k := 0, g := 0.0, gr := 0.0) -> void:
	view.part(p, v, s, c, l, k, g, gr)


func bones(p: Vector3, v: Vector3, yaw: float) -> void:
	view.bones.append([p, v, yaw, randf() * 9, 5.0])


func shake(x: float) -> void:
	view.shake = maxf(view.shake, x)


func shake_from(p: Vector3, far: float, most: float) -> void:
	shake(clampf(1 - p.distance_to(view.eye) / far, 0, most))


func krillionaire(e: Swimmer) -> void:
	if e != null:
		hud.medal("You are a Krillionaire!" if e == game.me else e.name + " is a Krillionaire!", 4.5, true)
		audio.voice("krill6")


func feed(a: Swimmer, e: Swimmer, v: String) -> void:
	if e != null:
		hud.feed(a, e, v)


func on_notice(s: String) -> void:
	hud.notice(s)
	audio.sfx("tick", null, 0.9, 0.7)


func on_hit(krill: bool, d: float) -> void:
	hud.hit_mark(krill)
	if krill:
		audio.sfx("kill", null, 1.0, 0.0)
	else:
		audio.sfx("hit", null, 0.9, 1.12 - minf(d, 100) / 500)


func on_ouch(d: float, id: int, own: bool) -> void:
	view.shake = minf(1, view.shake + d / 90)
	audio.sfx("hurt", null, 0.7)
	hud.hurt_from(game.by_id(id), own)


func on_krill(n: int, s: String) -> void:
	if n < 2 or n >= Match.KRILL.size():
		return
	hud.krill(Match.KRILL[n] + "!", s)
	if n < 6:
		audio.voice("krill%d" % n)


func on_centre(a: String, b: String) -> void:
	hud.centre(a, b)


func on_medal(s: String, quiet: bool) -> void:
	hud.medal(s)
	if not quiet:
		audio.sfx("medal", null, 0.7)


func on_pick(s: String) -> void:
	hud.pickup(s)


func on_dead(id: int, kind) -> void:
	game.keys.zoom = 0
	hud.died(game.by_id(id), kind)
