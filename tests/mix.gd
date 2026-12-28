# Plays made-up sounds through the real sound script and prints how loud they come out.
extends Node

const NEAR := Vector3(0, 0, -1)
var cap := AudioEffectCapture.new()
var audio := Audio.new()
var view := View.new()
var game := Match.new()


func tone(path: String, hz: float, secs: float) -> void:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 44100
	var b := PackedByteArray()
	b.resize(int(44100 * secs) * 2)
	for i in b.size() / 2:
		b.encode_s16(i * 2, int(30000 * sin(i * TAU * hz / 44100)))
	w.data = b
	w.save_to_wav(path)


func silence() -> void:
	await get_tree().process_frame
	while (audio._flat + audio._round).any(func(s): return s[0].playing or s[4] != null) or audio._voice.playing:
		await get_tree().process_frame
	await get_tree().create_timer(0.35).timeout


func heard(what: String, f: Callable) -> void:
	# the test machine plays sound slower than real time, so wait for the sounds and not for the clock
	await silence()
	cap.clear_buffer()
	f.call()
	await silence()
	var top := 0.0
	var sum := 0.0
	var x := cap.get_buffer(cap.get_frames_available())
	for q in x:
		top = maxf(top, maxf(absf(q.x), absf(q.y)))
		sum += q.x * q.x + q.y * q.y
	print(what, ": peak ", snappedf(linear_to_db(top + 1e-6), 0.1), " average ", snappedf(linear_to_db(sqrt(sum / maxf(1, x.size())) + 1e-6), 0.1))


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("user://sounds")
	for q in [["bubbler-1", 440, 0.3], ["torpedo-tube-1", 440, 0.46], ["explosion-1", 440, 0.2], ["explosion-2", 440, 0.2], ["scattershell-1", 6000, 0.46], ["hit-1", 440, 0.16], ["krill-double-1", 440, 0.46], ["eel-cable-1", 440, 0.5]]:
		tone("user://sounds/%s.wav" % q[0], q[1], q[2])
	add_child(view.cam)
	view.eye = Vector3.ZERO
	view.cam.make_current()
	audio.view = view
	audio.game = game
	add_child(audio)
	cap.buffer_length = 4
	AudioServer.add_bus_effect(0, cap)
	audio.volume(0.7, 0.35)
	print("expected before the limiter: file gain x 0.7 + 2 dB. torpedo ", snappedf(linear_to_db(audio.MIX["torpedo-tube-1"] * 0.7 * 30000 / 32768.0) + 2, 0.1))
	await heard("high sound at 20 m", func(): audio.sfx("w2", NEAR * 20))
	await heard("ten blasts at once", func():
		for i in 10:
			audio.sfx("boom")
			audio.sfx("boom", NEAR * 2))
	await heard("quiet sound right after them", func(): audio.sfx("hit"))
	var most := 0
	for i in 12: # a second of the bubbler with everyone else firing too
		await get_tree().create_timer(0.1).timeout
		audio.sfx("w1")
		for j in 6:
			audio.sfx("w1", NEAR * (3 + j * 3))
		most = maxi(most, (audio._flat + audio._round).filter(func(s): return s[0].playing).size())
	print("bubblers sounding at once, at most ", most)
	await silence()
	print("still sounding afterwards ", (audio._flat + audio._round).filter(func(s): return s[0].playing or s[4] != null).size())
	audio.voice("krill2")
	await get_tree().create_timer(0.35).timeout
	print("while the announcer speaks: music bus ", snappedf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")), 0.1), " dB, others ", snappedf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("World")), 0.1))
	await silence()
	await get_tree().create_timer(0.5).timeout
	print("afterwards: music bus ", snappedf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")), 0.1), " dB, others ", snappedf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("World")), 0.1))
	print("done")
