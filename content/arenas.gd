# Converted from the original Finfrag builders by a program and checked against them number by number.
class_name Arenas
extends RefCounted


static func list() -> Array:
	return [
		{"name": "The Cannery", "note": "Two floors, long halls. Good for 5 to 8 fish.", "fog": "#0f5560", "den": 0.017, "amb": [0.3, 0.4, 0.42], "sun": [1.05, 1.02, 0.8], "build": ArenaTheCannery.build_the_cannery},
		{"name": "Trench Nine", "note": "Islands over a very long drop. Mind the edges.", "fog": "#123a63", "den": 0.0125, "amb": [0.32, 0.38, 0.52], "sun": [0.95, 1, 0.95], "build": ArenaTrenchNine.build_trench_nine},
		{"name": "The Fishbowl", "note": "Small and quick. Best for 2 to 4 fish.", "fog": "#1c7a86", "den": 0.009, "amb": [0.4, 0.46, 0.46], "sun": [1.1, 1.05, 0.85], "build": ArenaTheFishbowl.build_the_fishbowl},
		{"name": "The Fishrooms", "note": "An endless damp aquarium with nobody in it. Very large: made for 8 fish.", "fog": "#4f6b62", "den": 0.024, "amb": [0.33, 0.36, 0.32], "sun": [0, 0, 0], "build": ArenaTheFishrooms.build_the_fishrooms},
		{"name": "The Tank", "note": "A long glass aquarium full of ornaments, in the middle of a pet shop. Made for 8 fish.", "fog": "#2b8f98", "den": 0.0075, "amb": [0.4, 0.46, 0.46], "sun": [1.1, 1.08, 0.95], "shop": 1, "build": ArenaTheTank.build_the_tank},
		{"name": "The Bottom", "note": "The sea bed, in the dark. Do not touch the cracks. Do not stare into the distance. Best for 4 fish.", "fog": "#010306", "den": 0.03, "amb": [0.007, 0.012, 0.018], "sun": [0, 0, 0], "dark": 1, "build": ArenaTheBottom.build_the_bottom},
		{"name": "The Pool", "note": "A swimming hall with a deep end, a slide and changing rooms. Made for 4 fish.", "fog": "#6fc4cc", "den": 0.006, "amb": [0.5, 0.55, 0.56], "sun": [0.85, 0.8, 0.62], "build": ArenaThePool.build_the_pool},
		{"name": "The Rapture", "note": "A drowned city of brass and neon: four halls, two floors and glass tunnels. Made for 8 fish.", "fog": "#0f4650", "den": 0.0105, "amb": [0.21, 0.27, 0.28], "sun": [0, 0, 0], "build": ArenaTheRapture.build_the_rapture},
		{"name": "The Lost City", "note": "Atlantis, from the canals up to the temple roof. Seven floors and a lot of launch pads. Made for 8 fish.", "fog": "#2a8f9c", "den": 0.0085, "amb": [0.34, 0.41, 0.43], "sun": [0.95, 0.88, 0.66], "build": ArenaTheLostCity.build_the_lost_city},
		{"name": "The Globe", "note": "A Christmas village in a snow globe, on a table in somebody's living room. Made for 6 fish.", "fog": "#2b4270", "den": 0.006, "amb": [0.27, 0.31, 0.44], "sun": [0.36, 0.42, 0.6], "room": 1, "snow": 1, "build": ArenaTheGlobe.build_the_globe},
		{"name": "The Mall", "note": "It is 1986: a food court, 44 shops round it and dark corridors behind them. After a minute and a half the lights go out, your weapons are gone, and something hunts you for two minutes. Made for 12 fish.", "fog": "#2a1c40", "den": 0.0085, "amb": [0.15, 0.145, 0.18], "sun": [0, 0, 0], "hunter": 90.0, "speakers": 1, "build": ArenaTheMall.build_the_mall},
	]


# To add an arena, copy one of the files in content/arenas, change its build function and add a row above.
# fog and den are the colour and thickness of the water, amb is the light everywhere and sun the light from above.
# shop puts the pet shop outside, and dark turns the sky and the shine on rocks off. Boxes made with k.b are
# solid and drawn; k.body is solid but drawn by the models in k.deco.
# room puts a living room outside, snow lets it snow, and hunter is after how many seconds something wakes up.
# Bots plan 39 metres from the middle and no further, unless k.reach says otherwise.
