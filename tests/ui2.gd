# Three places at full size: the main menu, a fight, and the vote after a match.
extends "res://scripts/main.gd"

var t := 0.0
var did := 0


func _process(dt: float) -> void:
	super(dt)
	t += minf(dt, 0.1)
	if did == 0 and t > 3:
		did = 1
		set_up.map = 5
		set_up.fish = 0
		play()
		game.keys.fire = 1
	if did == 1 and t < 7.5 and game.on:
		game.me.safe = 1
		game.me.dead = false
	if did == 1 and t > 8:
		did = 2
		for e in game.ents:
			e.frags = randi() % 12
		game.end_match()
	if did == 2 and t > 10:
		did = 3
		hud.vote_by_number(2)
		hud.vote_by_number(8)
		print("votes ", game.vote.c, game.vote.mc)
