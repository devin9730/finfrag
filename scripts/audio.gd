# Every sound and both tracks. They are ordinary files in the folders sounds and music, which are looked for
# in the project first and then beside the finished game. Without them the game is silent but plays on.
#
# Your own recordings: put a file named after the sound into the folder, for example bubbler.wav, torpedo-tube.ogg
# or kill.mp3. It is used in place of bubbler-1.wav, bubbler-2.wav and so on. NAMES lists every name.
class_name Audio
extends Node

const NAMES := {
	"w0": "net", "bag": "net-catch", "w1": "bubbler", "w2": "scattershell", "w3": "urchin-lobber", "w4": "torpedo-tube",
	"w5": "eel-cable", "w6": "harpoon-gun", "w7": "plankton-blaster", "boom": "explosion", "empty": "empty",
	"weapon": "weapon", "bounce": "bounce", "zap": "zap", "hit": "hit", "kill": "kill", "hurt": "hurt", "jump": "jump",
	"land": "land", "pad": "jump-pad", "tele": "teleporter", "pop": "pop", "health": "health", "mega": "whale-tin",
	"scale": "scale", "armor": "armour", "ammo": "ammo", "frenzy": "frenzy", "gib": "burst", "ab": "ability",
	"slam": "slam", "medal": "medal", "end": "match-end", "tick": "tick", "krill2": "krill-double",
	"krill3": "krill-triple", "krill4": "krill-quad", "krill5": "krill-ultra", "krill6": "krill-krillionaire", "rumble": "rumble", "hunt": "hunting",
}
# How loud each recording that comes with the game is played. The recordings were measured and set so that your own
# shots, blasts and krills stand out, and footwork and pickups stay under them. 1 plays a file as it is
const MIX := {
	"ability-1": 0.77, "ability-2": 0.9, "ammo-1": 0.58, "ammo-2": 0.57, "ammo-3": 0.57, "armour-1": 0.64,
	"bounce-1": 0.73, "bubbler-1": 0.64, "bubbler-2": 0.65, "bubbler-3": 0.54, "bubbler-4": 0.67, "burst-1": 1.18,
	"burst-2": 0.77, "eel-cable-1": 0.45, "empty-1": 1.09, "explosion-1": 1.06, "explosion-2": 1.38,
	"frenzy-1": 0.88, "harpoon-gun-1": 1.0, "health-1": 1.18, "health-2": 1.14, "health-3": 0.51, "hit-1": 1.08,
	"hit-2": 1.0, "hit-3": 1.12, "hurt-1": 1.25, "hurt-2": 0.99, "hurt-3": 1.2, "jump-1": 0.8, "jump-2": 0.81,
	"jump-3": 0.92, "jump-pad-1": 0.73, "kill-1": 0.45, "krill-double-1": 1.58, "krill-krillionaire-1": 1.38,
	"krill-quad-1": 1.51, "krill-triple-1": 1.59, "krill-ultra-1": 1.82, "land-1": 0.97, "land-2": 0.83,
	"land-3": 1.07, "match-end-1": 1.0, "medal-1": 0.84, "net-1": 1.18, "net-2": 0.94, "net-catch-1": 0.92,
	"net-catch-2": 0.87, "plankton-blaster-1": 0.65, "plankton-blaster-2": 0.6, "plankton-blaster-3": 0.54,
	"pop-1": 0.64, "pop-2": 0.66, "pop-3": 0.63, "scale-1": 0.47, "scale-2": 0.56, "scattershell-1": 0.88,
	"scattershell-2": 0.92, "slam-1": 1.36, "slam-2": 1.46, "teleporter-1": 0.68, "teleporter-2": 0.72,
	"tick-1": 0.53, "tick-2": 0.51, "torpedo-tube-1": 0.73, "urchin-lobber-1": 1.53, "weapon-1": 0.98,
	"rumble-1": 1.0, "whale-tin-1": 0.91, "zap-1": 0.54,
}
# the same for recordings of your own, by the short name
const LOUD := {
	"w0": 0.75, "w1": 0.62, "w2": 0.95, "w3": 1.0, "w4": 0.85, "w5": 0.5, "w6": 1.0, "w7": 0.55, "boom": 1.1, "hit": 0.8,
	"kill": 0.62, "bag": 0.95, "hurt": 0.95, "jump": 0.75, "land": 0.9, "pad": 0.7, "tele": 0.75, "pop": 0.6, "health": 0.95,
	"mega": 1.0, "scale": 0.45, "armor": 0.65, "ammo": 0.6, "frenzy": 0.9, "gib": 0.95, "ab": 0.75, "slam": 1.1,
	"medal": 0.95, "end": 1.0, "tick": 0.45,
}
const TRACKS := {"menu": 1.3, "battle": 1.0}
# how many of one sound may play at once, for you and for everyone else together. The oldest fades out for a new one,
# because five copies of one shot on top of each other sound thin instead of loud
const MOST := {"w1": 2, "w7": 2, "hit": 2, "kill": 2, "boom": 4}
const GAP := 0.045 # the same sound from two others closer together than this is played once
const KINDS := ["wav", "ogg", "mp3"]

var view: View
var game: Match
var bank := {} # name: [recordings]
var music := {} # name: recording
var folders: Array[String] = ["res://"]
var missing := 0

var _flat: Array = [] # [player, sound, when it started, loudness, fade]
var _round: Array = []
var _last := {} # sound: [when, loudness] of the last one from somebody else
var _duck := 0.0 # 1 while the announcer speaks
var _all := 0.7
var _tunes := 0.35
var _voice := AudioStreamPlayer.new()
var _voice_in := 0.0
var _growl: AudioStreamPlayer3D # what hunts you in The Mall
# The loudspeakers of The Mall: one for the music and one for the call. They sound from where the nearest speakers hang
var _speaker: AudioStreamPlayer3D
var _caller: AudioStreamPlayer3D
var _said := -1 # how many times it has been called in this hunt
var _over_speakers := false
var _arcs := {} # fish: [player, time of its last shot]
var _decks: Array[AudioStreamPlayer] = []
var _deck := 0
var _track := ""
var _now := 0.0


func _ready() -> void:
	# World is everyone else, You is what you do yourself. All go through Sound, which the volume setting turns
	for bus in ["Sound", "Music", "World", "You", "Voice"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, bus)
			AudioServer.set_bus_send(i, "Master" if bus == "Sound" else "Sound")
	# Only catches the very loudest peaks. No compressor here: Godot's pushes loud sounds far below quiet ones
	var stop := AudioEffectHardLimiter.new()
	stop.pre_gain_db = 2
	stop.ceiling_db = -1.5
	AudioServer.add_bus_effect(0, stop)
	for bus in ["Tannoy", "Call"]: # small loudspeakers high up in a large hall
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, bus)
			AudioServer.set_bus_send(i, "Music" if bus == "Tannoy" else "Sound")
			var low := AudioEffectHighPassFilter.new()
			low.cutoff_hz = 480
			AudioServer.add_bus_effect(i, low)
			AudioServer.add_bus_effect(i, low.duplicate())
			var high := AudioEffectLowPassFilter.new()
			high.cutoff_hz = 3300
			AudioServer.add_bus_effect(i, high)
			var rough := AudioEffectDistortion.new()
			rough.mode = AudioEffectDistortion.MODE_OVERDRIVE
			rough.drive = 0.22 if bus == "Tannoy" else 0.35
			rough.post_gain = -2
			AudioServer.add_bus_effect(i, rough)
			var hall := AudioEffectReverb.new()
			hall.room_size = 0.86
			hall.damping = 0.55
			hall.predelay_msec = 45
			hall.hipass = 0.25
			hall.wet = 0.3 if bus == "Tannoy" else 0.42
			hall.dry = 0.75
			AudioServer.add_bus_effect(i, hall)
	for i in 20:
		var p := AudioStreamPlayer.new()
		p.bus = "You"
		add_child(p)
		_flat.append([p, "", 0.0, 0.0, null])
	for i in 28:
		_round.append([_place_player(), "", 0.0, 0.0, null])
	_voice.bus = "Voice"
	add_child(_voice)
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = "Music"
		add_child(p)
		_decks.append(p)
	if not OS.has_feature("editor"):
		folders.append(OS.get_executable_path().get_base_dir() + "/")
	folders.append("user://")
	_load_all()
	_speaker = _place_player()
	_speaker.bus = "Tannoy"
	_caller = _place_player()
	_caller.bus = "Call"
	for p in [_speaker, _caller]:
		p.attenuation_filter_cutoff_hz = 20500
	_growl = _place_player()
	_growl.attenuation_filter_cutoff_hz = 20500
	_growl.stream = _looped(bank.rumble[0][0]) if bank.has("rumble") else _own_rumble()


# a low noise worked out here, for when the recording is not beside the game
func _own_rumble() -> AudioStream:
	var n := 22050 * 3
	var d := PackedByteArray()
	d.resize(n * 2)
	var a := 0.0
	var b := 0.0
	for i in n:
		a = lerpf(a, randf_range(-1, 1), 0.02)
		b = lerpf(b, a, 0.05)
		var t := i / 22050.0
		var fade := minf(1, minf(i, n - i) / 2000.0)
		d.encode_s16(i * 2, int(clampf((b * 9 + 0.3 * sin(TAU * 46 * t) + 0.2 * sin(TAU * 71 * t)) * (0.7 + 0.3 * sin(TAU * t)) * fade, -1, 1) * 26000))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = 22050
	s.data = d
	return _looped(s)


# it is heard from thirty metres away, through walls too, and deeper and louder the nearer it comes
func _rumble() -> void:
	var h := game.hunter if game != null and game.on and not game.over else null
	var d := h.p.distance_to(view.eye) if h != null and h.out else 99.0
	if d > 32 or view.paused:
		if _growl.playing:
			_growl.volume_linear = move_toward(_growl.volume_linear, 0, 0.05)
			if _growl.volume_linear <= 0.001:
				_growl.stop()
		return
	if not _growl.playing:
		_growl.volume_linear = 0.0
		_growl.play(randf() * 2)
	var k := 1 - d / 32
	_growl.position = h.p
	_growl.pitch_scale = 1.05 - 0.2 * k
	_growl.volume_linear = lerpf(_growl.volume_linear, 1.9 * k * k + 0.06 * k, 0.12)


# In an arena with loudspeakers the battle music comes out of them instead of out of nowhere. When the lights fail it
# dies away, and the call is played in its place
func _tannoy(dt: float) -> void:
	var here: bool = game != null and game.on and game.world != null and not game.world.kit.speakers.is_empty() and _track == "battle"
	if here != _over_speakers:
		_over_speakers = here
		var deck := _decks[_deck]
		if here and deck.stream != null:
			_speaker.stream = deck.stream
			_speaker.volume_linear = 0.0
			_speaker.play(deck.get_playback_position())
		deck.stream_paused = here
	if not here:
		if _speaker.playing:
			_speaker.volume_linear = move_toward(_speaker.volume_linear, 0, dt * 2)
			if _speaker.volume_linear <= 0.001:
				_speaker.stop()
		_caller.stop()
		_said = -1
		return
	# those near you together: straight above when you are under one, from the side when it is further along
	var at := Vector3.ZERO
	var all := 0.0
	var near := 1e9
	for q in game.world.kit.speakers:
		var p := World.v3(q)
		var d := p.distance_squared_to(view.eye) + (30.0 if absf(p.y - view.eye.y - 2) > 6 else 0.0)
		near = minf(near, d)
		var w := 1 / pow(d + 2, 2)
		at += p * w
		all += w
	at /= all
	var loud := clampf(1.15 - sqrt(near) / 45, 0.35, 1)
	for p in [_speaker, _caller]:
		p.position = p.position.lerp(at, 1 - exp(-dt * 5)) if p.position.distance_to(at) < 40 else at
	var h := game.hunter
	var dark := h != null and h.awake and not game.over
	_speaker.volume_linear = move_toward(_speaker.volume_linear, 0.0 if dark else 2.6 * loud, dt * (3.0 if dark else 1.5))
	_speaker.pitch_scale = move_toward(_speaker.pitch_scale, 0.55 if dark else 1.0, dt * 0.6) # the tape runs down
	if dark:
		var n := int(h.since / Hunter.CALLS)
		if n != _said and bank.has("hunt"):
			_said = n
			_caller.stream = bank.hunt[0][0]
			_caller.play()
		_caller.volume_linear = 5.0 * loud
	else:
		_said = -1
	_caller.stream_paused = view.paused
	_speaker.stream_paused = view.paused


func _place_player() -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.bus = "World"
	# loudness is worked out below; Godot only decides how far left or right it sounds
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
	# what is far away and quiet also sounds duller, so that it stays behind what is near
	p.attenuation_filter_cutoff_hz = 4500
	p.attenuation_filter_db = -14
	p.panning_strength = 0.8
	p.max_db = 6
	add_child(p)
	return p


func _load_all() -> void:
	for k in NAMES:
		var l := []
		var own := _find("sounds/" + NAMES[k])
		if own != null:
			l.append([own, 1.35 if k.begins_with("krill") else LOUD.get(k, 1.0)])
		else:
			for i in range(1, 9):
				var s := _find("sounds/%s-%d" % [NAMES[k], i])
				if s == null:
					break
				l.append([s, MIX.get("%s-%d" % [NAMES[k], i], LOUD.get(k, 1.0))])
		if l.is_empty():
			missing += 1
		else:
			bank[k] = l
	if bank.has("w5"):
		for i in bank.w5.size():
			bank.w5[i][0] = _looped(bank.w5[i][0])
	for k in TRACKS:
		var s := _find("music/" + k)
		if s == null:
			missing += 1
		else:
			music[k] = _looped(s)


func _find(path: String) -> AudioStream:
	for f in folders:
		for k in KINDS:
			var at: String = f + path + "." + k
			if f == "res://":
				if ResourceLoader.exists(at):
					var s = load(at)
					if s is AudioStream:
						return s
			elif FileAccess.file_exists(at):
				var s: AudioStream = null
				match k:
					"wav": s = AudioStreamWAV.load_from_file(at)
					"ogg": s = AudioStreamOggVorbis.load_from_file(at)
					"mp3": s = AudioStreamMP3.load_from_file(at)
				if s != null:
					return s
	return null


func _looped(s: AudioStream) -> AudioStream:
	if s is AudioStreamWAV:
		s = s.duplicate()
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = int(s.get_length() * s.mix_rate)
	else:
		s.loop = true
	return s


func volume(all: float, tunes: float) -> void:
	_all = all
	_tunes = tunes
	_levels()


func _levels() -> void:
	# the announcer pushes the music and the other fish back a little while speaking
	for q in [["Sound", _all], ["Music", _tunes * db_to_linear(-6 * _duck)], ["World", 0.8 * db_to_linear(-3 * _duck)]]:
		var i := AudioServer.get_bus_index(q[0])
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(q[1], 0.0001)))
		AudioServer.set_bus_mute(i, q[1] <= 0.001)


# how loud something at p is where you are
func _gain(p: Vector3, v: float) -> float:
	return v / (1 + pow(p.distance_to(view.eye) / 9, 1.6))


func sfx(n: String, p = null, v := 1.0, rate := 1.0) -> void:
	if not bank.has(n):
		return
	var q: Array = bank[n].pick_random()
	var g: float = q[1] * v
	var pool := _flat
	if p != null:
		g = _gain(p, g)
		if g < 0.02:
			return
		var was = _last.get(n)
		if was != null and _now - was[0] < GAP and was[1] >= g:
			return
		_last[n] = [_now, g]
		pool = _round
	var slot := _slot(pool, n, g)
	if slot.is_empty():
		return
	slot[1] = n
	slot[2] = _now
	slot[3] = g
	var a = slot[0]
	a.stream = q[0]
	a.pitch_scale = rate * randf_range(0.95, 1.05) if rate > 0 else 1.0
	# a sound with a place comes out 3 decibels quieter in Godot than one without
	a.volume_db = linear_to_db(maxf(g, 0.001)) + (3.0 if p != null else 0.0)
	if p != null:
		a.position = p
	a.play()


# a free player for one more n. Fades out the oldest n when there are enough of them
func _slot(pool: Array, n: String, g: float) -> Array:
	var free := []
	var quiet := []
	var same := []
	for s in pool:
		if not s[0].playing:
			if free.is_empty():
				free = s
		elif s[4] == null:
			if s[1] == n:
				same.append(s)
			if quiet.is_empty() or s[3] < quiet[3]:
				quiet = s
	if same.size() >= MOST.get(n, 3):
		var old: Array = same[0]
		for s in same:
			if s[2] < old[2]:
				old = s
		var t := create_tween()
		old[4] = t
		t.tween_property(old[0], "volume_db", old[0].volume_db - 40, 0.06)
		t.tween_callback(func():
			old[0].stop()
			old[4] = null)
	if not free.is_empty():
		return free
	return quiet if not quiet.is_empty() and quiet[3] < g else []


# the announcer: one line at a time, a beat after the ding. A better krill cuts off the last one
func voice(n: String) -> void:
	if not bank.has(n):
		return
	_voice.stop()
	_voice.stream = bank[n][0][0]
	_voice.volume_db = linear_to_db(bank[n][0][1])
	_voice_in = 0.16


# the eel cable is one unbroken arc for as long as it fires
func arc(e: Swimmer) -> void:
	if not bank.has("w5"):
		return
	if not _arcs.has(e):
		var p := _place_player()
		var q: Array = bank.w5.pick_random()
		p.stream = q[0]
		_arcs[e] = [p, _now, q[1]]
		if e == game.me:
			p.bus = "You"
			p.attenuation_filter_cutoff_hz = 20500
		_arc_at(e, p)
		p.play(randf() * p.stream.get_length() * 0.9)
		sfx("zap", null if e == game.me else e.p, 0.35)
	_arcs[e][1] = _now


func _arc_at(e: Swimmer, p: AudioStreamPlayer3D) -> void:
	var mine := e == game.me
	p.position = view.eye - view.cam.basis.z * 0.5 if mine else e.p
	p.volume_db = linear_to_db(maxf(0.001, _arcs[e][2] if mine else _gain(e.p, _arcs[e][2]))) + 3


func play_track(n: String) -> void:
	if _track == n:
		return
	_track = n
	var old := _decks[_deck]
	_deck = 1 - _deck
	var deck := _decks[_deck]
	if old.playing:
		var out := create_tween()
		out.tween_property(old, "volume_linear", 0.0, 0.7)
		out.tween_callback(old.stop)
	if not music.has(n):
		return
	deck.stream_paused = false
	deck.stream = music[n]
	deck.volume_linear = 0.0 if old.playing else TRACKS[n]
	deck.play()
	if old.playing:
		create_tween().tween_property(deck, "volume_linear", TRACKS[n], 0.35)


func _process(dt: float) -> void:
	_now += dt
	_rumble()
	_tannoy(dt)
	var to := 1.0 if _voice.playing or _voice_in > 0 else 0.0
	if absf(to - _duck) > 0.001:
		_duck = move_toward(_duck, to, dt / (0.08 if to > _duck else 0.35))
		_levels()
	if _voice_in > 0:
		_voice_in -= dt
		if _voice_in <= 0:
			_voice.play()
	for e in _arcs.keys():
		var p: AudioStreamPlayer3D = _arcs[e][0]
		if _now - _arcs[e][1] > 0.16 or e.dead or not game.on:
			_arcs.erase(e)
			var t := create_tween()
			t.tween_property(p, "volume_db", -60.0, 0.06)
			t.tween_callback(p.queue_free)
		else:
			_arc_at(e, p)
