# The Mall: 140 metres of 1986. Two floors of shops along a hall with a fountain, a food court with a carousel at one
# end and a department store at the other. Every shop can be entered, and every shop has a back door. Behind the shops
# run bare corridors on both floors, with a boiler room, stores and stairwells: that is where the thing in the dark
# comes from when a match takes longer than three minutes (see hunter.gd).
# Along x: food court -70 to -42, shops -42 to 42, department store 42 to 70. Across, on both sides of the middle:
# open hall 0 to 4.5, galleries to 9, shops to 26, corridors to 30 and store rooms to 38. The upper floor is at 6.
class_name ArenaTheMall
extends RefCounted

const UP := 6.0
const TOP := 11.6
const PINK := [1.0, 0.25, 0.62]
const TEAL := [0.2, 0.95, 0.9]
const GOLD := [1.0, 0.78, 0.25]
const VIOLET := [0.68, 0.42, 1.0]
const LIME := [0.6, 1.0, 0.35]
const RED := [1.0, 0.28, 0.22]
const SKY := [0.35, 0.65, 1.0]
# side (1 or -1), floor, place in the row from left to right, name, what is in it, neon, floor, wall
const SHOPS := [
	[1, 0, 0, "TILT TIDE", "arcade", PINK, ["#1b1440", 17], "#3a2a6e"], [1, 0, 1, "VINYL REEF", "shelves", GOLD, ["#8a4a2a", 3], "#e0a04a"],
	[1, 0, 2, "SOLE MATES", "shoes", SKY, ["#c9b8d8", 18], "#7fa9d8"], [1, 0, 4, "KOI TOYS", "toys", RED, ["#f0d060", 1], "#58b8c8"],
	[1, 0, 5, "OFF THE HOOK", "phones", LIME, ["#6a7a8a", 8], "#9fd08a"], [1, 0, 6, "REEL VIDEO", "video", SKY, ["#28336e", 17], "#e8c85a"],
	[-1, 0, 0, "HAIR RAYZ", "salon", PINK, ["#f2d6dc", 12], "#f0a0b8"], [-1, 0, 1, "SQUID INK", "shelves", VIOLET, ["#5a3a2a", 3], "#8a6a4a"],
	[-1, 0, 2, "PEARLS", "jewels", GOLD, ["#6a2038", 8], "#d8c8b0"], [-1, 0, 4, "BASS BOUTIQUE", "clothes", PINK, ["#e6d8e8", 18], "#c87ab0"],
	[-1, 0, 5, "CARP PETS", "pets", TEAL, ["#7ab8a8", 12], "#5aa890"], [-1, 0, 6, "SPORT TROUT", "gym", RED, ["#c89858", 3], "#d86a4a"],
	[1, 1, 0, "WATERBED WORLD", "beds", SKY, ["#3a4a8a", 8], "#8aa8e0"], [1, 1, 1, "MICRO FICHE", "tech", LIME, ["#5a6068", 1], "#b8c0b0"],
	[1, 1, 2, "DENIM DEEP", "clothes", SKY, ["#8a6038", 3], "#4a6a9a"], [1, 1, 3, "TUNA PIANOS", "music", GOLD, ["#7a2a3a", 8], "#c8a060"],
	[1, 1, 4, "SUN KISSED", "beds", GOLD, ["#f0c890", 12], "#f0a050"], [1, 1, 5, "COMIC SANDS", "shelves", LIME, ["#d8c060", 1], "#e86a4a"],
	[1, 1, 6, "WALLEYE OPTICS", "jewels", TEAL, ["#d8e0e0", 18], "#a8d0d0"],
	[-1, 1, 0, "CANDY KELP", "candy", PINK, ["#ffc8e0", 1], "#ff9ac0"], [-1, 1, 1, "FIN FITNESS", "gym", RED, ["#3a4048", 5], "#5a6a7a"],
	[-1, 1, 2, "CLAM CLOCKS", "jewels", GOLD, ["#4a3020", 3], "#a07a4a"], [-1, 1, 3, "SCREEN SHOAL", "tech", VIOLET, ["#20243a", 17], "#5a5a9a"],
	[-1, 1, 4, "TIDE & SEEK", "toys", LIME, ["#60b0d0", 1], "#f0c040"], [-1, 1, 5, "SEQUIN SEA", "clothes", VIOLET, ["#d0b0e0", 18], "#9a5ac0"],
	[-1, 1, 6, "SALE FISH", "shelves", RED, ["#c8c0b0", 18], "#e0d060"],
]
const STALLS := [
	[1, -65.8, "WOK LOBSTER", RED], [1, -54.0, "PIZZA PIKE", GOLD], [1, -45.2, "GILLS", TEAL],
	[-1, -65.8, "TACO TETRA", LIME], [-1, -54.0, "COD & CHIPS", SKY], [-1, -45.2, "SUNDAES", PINK],
]
const TABLES := [[-62.0, 9.0], [-66.5, 6.0], [-61.0, 14.5], [-48.6, 7.6], [-52.6, 7.6], [-67.0, 13.0], [-48.2, 2.6], [-57.0, 8.4]]


static func build_the_mall(k):
	var hall = J.mat("#e3d3c6", 18.0)
	var conc = J.mat("#7d8078", 19.0)
	var block = J.mat("#a9ad9c", 19.0)
	var cream = J.mat("#e8dccf", 19.0)
	var ceil_ = J.mat("#d8d2c4", 9.0)
	var brass = J.mat("#c89a4a", 2.0)
	var steel = J.mat("#8f98a0", 5.0)
	var tiles = J.mat("#e8c8a8", 1.0)
	var lamp = J.mat("#fff0d0", 6.0)
	var bad = J.mat("#cfe0c0", 10.0)
	var plum = J.mat("#7a3a6a", 8.0)
	k.reach = 72.0
	k.tall = 7.0
	k.grain = 2.0

	# ---- floors
	k.b(-42, -1, -9, 42, 0, 9, hall)
	k.b(-70, -1, -26, -42, 0, 26, tiles)
	k.b(42, -1, -26, 70, 0, 26, J.mat("#d8c4d0", 13.0))
	k.b(-6, -1, 9, 6, 0, 26, hall)
	k.b(-6, -1, -26, 6, 0, -9, hall)
	k.b(-46, 5.4, -17, -42, UP, 17, hall) # over the way into the food court
	k.b(-70, 5.4, -17, -66, UP, 17, hall)
	k.b(42, 5.4, -26, 52, UP, 26, plum)
	k.b(62, 5.4, -26, 70, UP, 26, plum)
	# ---- what keeps everybody in
	k.b(-71, 0, -39, -70, TOP, 39, cream)
	k.b(70, 0, -39, 71, TOP, 39, cream)
	k.b(-42, TOP, -4.5, 42, TOP + 0.8, 4.5, null)
	k.b(-71, TOP, -4.5, -42, TOP + 0.8, 4.5, ceil_)
	k.b(42, TOP, -4.5, 71, TOP + 0.8, 4.5, ceil_)
	for i in 8: # beams across the skylight
		k.b(-42 + i * 12, TOP - 0.3, -4.5, -41.6 + i * 12, TOP + 0.3, 4.5, brass)
	# ---- the ends of the hall
	k.wall(false, -26, 26, 42, 42.4, 0, 5.4, cream, [[0.0, 7.5, 0.0, 4.6]])
	k.wall(false, -26, 26, 42, 42.4, UP, TOP, cream, [[-6.75, 2.0, UP, 9.4], [6.75, 2.0, UP, 9.4]])
	k.b(41.9, 4.7, -8.6, 42.5, 4.9, 8.6, brass, 1)

	for s in [1.0, -1.0]:
		var b := func(x, y, z, x2, y2, z2, m = null, g = null): k.b(x, y, z * s, x2, y2, z2 * s, m, g)
		var wx := func(from, to, a, a2, y, y2, m, holes = []): k.wall(true, from, to, minf(a * s, a2 * s), maxf(a * s, a2 * s), y, y2, m, holes)
		# floors of the corridors, galleries and balconies
		b.call(-70, -1, 26, 70, 0, 39, conc)
		b.call(-70, 3.2, 26, 70, UP, 30, conc)
		b.call(-70, 9.2, 26, 70, TOP, 30, conc)
		b.call(-42, 5.4, 4.5, 42, UP, 9, hall)
		b.call(-70, 5.4, 17, -42, UP, 26, hall)
		b.call(52, 5.4, 6, 62, UP, 26, plum)
		b.call(-71, TOP, 4.5, 71, TOP + 0.8, 39, ceil_)
		b.call(-42, 5.2, 4.46, 42, 5.4, 4.62, J.mat("#ff5aa8" if s > 0 else "#38e0d8", 6.0), 1)
		b.call(-42, 5.14, 8.4, 42, 5.41, 8.7, lamp, 1)
		b.call(-42, TOP - 0.1, 5.0, 42, TOP + 0.01, 5.4, J.mat("#38e0d8" if s > 0 else "#ff5aa8", 6.0), 1)

		# the wall between shops and corridors: every shop has its back door
		var low := [[-60.0, 1.1, 0.0, 2.6], [-48.0, 1.1, 0.0, 2.6]]
		var high := [[-54.0, 1.1, UP, 8.6]]
		for i in 7:
			var c := -36.0 + i * 12
			low.append([0.0, 2.6, 0.0, 2.8] if i == 3 else [c + 3, 1.05, 0.0, 2.6])
			high.append([c + 3, 1.05, UP, 8.6])
		low.append_array([[54.0, 1.1, 0.0, 2.6], [66.0, 1.1, 0.0, 2.6]])
		high.append([60.0, 1.1, UP, 8.6])
		wx.call(-70, 70, 25.6, 26, 0, 5.4, block, low)
		wx.call(-70, 70, 25.6, 26, 5.4, TOP, block, high)
		# the outer wall of the corridors, with the store rooms behind it and a stairwell at one end
		var out := [[-30.0, 1.1, 0.0, 2.6], [0.0, 1.1, 0.0, 2.6], [30.0, 1.1, 0.0, 2.6]]
		if s > 0:
			out.append_array([[45.0, 0.9, 0.0, 2.6], [58.5, 1.2, UP, 8.8]])
		else:
			out = [[-58.5, 1.2, UP, 8.8], [-45.0, 0.9, 0.0, 2.6]] + out
		wx.call(-70, 70, 30, 30.4, 0, 9.2, block, out)
		b.call(-70, 9.2, 30, 70, TOP, 30.4, block)
		for q in [[-12.0, 12.0, 38.0, 5.0], [24.0, 36.0, 37.0, 3.6], [-36.0, -24.0, 37.0, 3.6]]:
			b.call(q[0] - 0.4, 0, 30.4, q[0], q[3], q[2], block)
			b.call(q[1], 0, 30.4, q[1] + 0.4, q[3], q[2], block)
			b.call(q[0] - 0.4, 0, q[2], q[1] + 0.4, q[3], q[2] + 0.4, block)
			b.call(q[0] - 0.4, q[3], 30.4, q[1] + 0.4, q[3] + 0.4, q[2] + 0.4, conc)
		b.call(s * 43.6, 0, 30.4, s * 44, 9.2, 34, block)
		b.call(s * 61, 0, 30.4, s * 61.4, 9.2, 34, block)
		b.call(s * 43.6, 0, 34, s * 61.4, 9.2, 34.4, block)
		b.call(s * 43.6, 9.2, 30.4, s * 61.4, 9.6, 34.4, conc)
		for i in 12:
			b.call(s * (46.5 + i * 0.9), 0, 30.4, s * (47.4 + i * 0.9), 0.5 * (i + 1), 34, conc)
		b.call(s * 57.3, 5.4, 30.4, s * 61, UP, 34, conc)
		# things that stand about in the corridors
		for q in [[-20.0, 29.0, 1.0], [9.0, 26.2, 1.3], [22.0, 29.0, 0.9], [50.0, 26.2, 1.1], [-54.0, 29.0, 1.2], [-41.0, 26.2, 1.0], [63.0, 29.0, 1.4]]:
			b.call(q[0], 0, q[1], q[0] + 1.6, q[2], q[1] + 0.8, J.mat("#8a6a42", 3.0))
			b.call(-q[0], UP, q[1], -q[0] - 1.2, UP + q[2], q[1] + 0.8, J.mat("#8a6a42", 3.0))
		for x in [-62.0, -38.0, -14.0, 10.0, 34.0, 58.0]: # few lamps, and some of them fail
			b.call(x - 0.7, 3.1, 27.7, x + 0.7, 3.21, 28.3, bad if int(x) % 4 else lamp, 1)
			b.call(-x - 0.7, 9.1, 27.7, -x + 0.7, 9.21, 28.3, bad if int(x) % 4 == 0 else lamp, 1)
			k.l([x, 2.7, 28.0 * s], [1.0, 1.15, 0.85], 8.5)
			k.l([-x, 8.7, 28.0 * s], [1.0, 1.15, 0.85], 8.5)
		k.l([s * 48, 5.0, 32.2 * s], [0.6, 0.35, 0.25], 9.0)
		k.l([0.0, 2.4, 35.6 * s], [1.1, 0.35, 0.12], 10.0)
		k.l([30.0, 2.8, 34.0 * s], [0.45, 0.5, 0.55], 7.5)
		k.l([-30.0, 2.4, 34.0 * s], [0.25, 0.55, 0.7], 8.0)
		# the boiler room: two boilers and pipes
		b.call(-9.4, 0, 33.6, -5.0, 3.4, 37.4, J.mat("#7a4a3a", 2.0))
		b.call(5.0, 0, 33.6, 9.4, 3.4, 37.4, J.mat("#7a4a3a", 2.0))
		b.call(-5.0, 2.6, 35.6, 5.0, 3.0, 36.0, J.mat("#a05a3a", 2.0))
		# guards' room
		b.call(-34.4, 0, 35.6, -26.0, 0.95, 36.4, steel)
		b.call(-34.4, 1.3, 36.6, -26.0, 3.0, 37.0, J.mat("#202428", 23.0))

		# walls between the shops, and pillars of the galleries
		for i in 8:
			var x := -42.0 + i * 12
			b.call(x - 0.2, 0, 9, x + 0.2, TOP, 25.6, cream if i % 2 else J.mat("#e6c8d4", 7.0))
		for x in [-39.0, -27.0, -15.0, 15.0, 27.0, 39.0]:
			b.call(x - 0.35, 0, 4.7, x + 0.35, 5.4, 5.4, brass)
			b.call(x - 0.35, UP, 4.7, x + 0.35, TOP, 5.4, brass)
		# railings, open at the bridges
		for q in [[-19.8, 19.8], [24.0, 33.0], [36.0, 42.0], [-33.0, -24.0], [-42.0, -36.0]]:
			b.call(q[0], UP, 4.5, q[1], UP + 0.85, 4.62, steel)
		b.call(-66, UP, 17, -57.0, UP + 0.85, 17.12, steel)
		b.call(-54.6, UP, 17, -46, UP + 0.85, 17.12, steel)
		b.call(-46.1, UP, 0, -46, UP + 0.85, 10.6, steel)
		b.call(-66, UP, 0, -65.9, UP + 0.85, 17, steel)
		b.call(52, UP, 6, 62, UP + 0.85, 6.12, steel)
		b.call(51.9, UP, 0, 52, UP + 0.85, 6, steel)
		b.call(62, UP, 3.2, 62.1, UP + 0.85, 6, steel)
		for x in [-62.0, -50.0]:
			b.call(x - 0.4, 0, 17.2, x + 0.4, 5.4, 18, brass)
			b.call(x - 0.4, UP, 17.2, x + 0.4, TOP, 18, brass)
		# the ends of the galleries lead past a wall with a round window
		b.call(-42.4, 0, 9, -42, TOP, 25.6, cream)

		# escalators to the bridges, and the bridges
		for q in [-1.0, 1.0]:
			for i in 12:
				b.call(q * (9 + i * 0.9), 0, 0.6, q * (9.9 + i * 0.9), 0.5 * (i + 1), 3.2, steel)
			b.call(q * 19.8, 5.4, 0, q * 24, UP, 4.5, hall)
			b.call(q * 33, 5.4, 0, q * 36, UP, 4.5, hall)
			b.call(q * 24, UP, 0, q * 23.88, UP + 0.85, 4.5, steel)
			b.call(q * 33, UP, 0, q * 33.12, UP + 0.85, 4.5, steel)
			b.call(q * 36, UP, 0, q * 35.88, UP + 0.85, 4.5, steel)
			b.call(q * 19.92, UP, 3.3, q * 19.8, UP + 0.85, 4.5, steel)
			# plants to hide behind
			b.call(q * 26.2, 0, 3.0, q * 27.8, 0.7, 4.2, J.mat("#b8685a", 21.0))
			b.call(q * 6.2, 0, 5.8, q * 7.8, 0.7, 7.0, J.mat("#b8685a", 21.0))
			b.call(q * 21, 0, 1.4, q * 23, 0.5, 2.2, J.mat("#8a5a38", 3.0))
			k.pad([q * 38.2, 0.0, 1.8 * s], [q * 38.2, UP, 6.8 * s])
		# stairs of the food court
		for i in 12:
			b.call(-56.8 + i * 0.9, 0, 11, -55.9 + i * 0.9, 0.5 * (i + 1), 14, tiles)
		# escalators of the department store
		for i in 12:
			b.call(51.2 + i * 0.9, 0, 0.4, 52.1 + i * 0.9, 0.5 * (i + 1), 3.0, steel)
		k.pad([-64.2, 0.0, 13.2 * s], [-64.4, UP, 21.4 * s])

		# food stalls: a counter, and a board with the food behind it
		for q in STALLS:
			if q[0] != s:
				continue
			var half := 2.6 if q[1] > -46 else 3.7
			b.call(q[1] - half, 0, 19.4, q[1] + half, 1.1, 20.2, J.mat("#d86a5a", 12.0))
			b.call(q[1] - half, 0, 23.6, q[1] + half, 3.6, 23.9, J.mat("#e8e0d0", 12.0))
			b.call(q[1] - half, 3.6, 19.2, q[1] + half, 5.4, 19.5, cream)
			k.l([q[1], 4.4, 21.6 * s], [1.2, 0.95, 0.65], 8.0)
			k.l([q[1], 4.2, 17.6 * s], [q[3][0] * 0.9, q[3][1] * 0.9, q[3][2] * 0.9], 7.0)
		for q in TABLES:
			k.drum(q[0], q[1] * s, 0.75, 0, 0.78)
		k.l([-56.0, 9.6, 8.0 * s], [2.2, 1.75, 1.9], 18.0)
		k.l([-56.0, 9.6, 21.5 * s], [1.6, 1.4, 1.3], 13.0)
		k.l([-66.0, 4.0, 9.0 * s], [0.9, 0.6, 0.9], 10.0)

		# the department store: racks, counters and beds of scent downstairs, more upstairs
		var clothes = J.mat("#c0a0b0", 24.0)
		for q in [[46.0, 9.0, 50.0, 1.1, 10.0, plum], [46.0, 12.0, 50.0, 1.1, 13.0, plum], [56.0, 10.5, 60.6, 1.5, 11.3, clothes], [56.0, 14.0, 60.6, 1.5, 14.8, clothes], [56.0, 17.5, 60.6, 1.5, 18.3, clothes],
				[45.0, 17.0, 50.6, 1.9, 17.9, J.mat("#c8a070", 22.0)], [45.0, 21.0, 50.6, 1.9, 21.9, J.mat("#c8a070", 22.0)], [65.0, 9.0, 67.4, 1.1, 14.0, plum]]:
			b.call(q[0], 0, q[1], q[2], q[3], q[4], q[5])
		for q in [[45.0, 11.0, 49.4, 1.5, 11.8, clothes], [45.0, 15.0, 49.4, 1.5, 15.8, clothes], [54.0, 10.0, 58.0, 0.6, 12.4, J.mat("#c8b0d8", 8.0)], [54.0, 15.0, 58.0, 0.6, 17.4, J.mat("#a8c8d8", 8.0)],
				[54.0, 20.0, 58.0, 0.6, 22.4, J.mat("#d8a8a8", 8.0)], [68.6, 9.0, 69.6, 3.2, 20.0, J.mat("#30343c", 23.0)], [64.4, 10.0, 65.6, 0.6, 18.0, J.mat("#7a5a8a", 8.0)]]:
			b.call(q[0], UP, q[1], q[2], UP + q[3], q[4], q[5])
		for q in [[47.6, 15.0], [59.0, 21.4], [66.0, 20.4]]:
			b.call(q[0] - 0.45, 0, q[1] - 0.45, q[0] + 0.45, 5.4, q[1] + 0.45, brass)
		for x in [48.0, 64.0]:
			for z in [12.0, 21.0]:
				k.l([x, 4.6, z * s], [1.6, 1.35, 1.25], 13.0)
				k.l([x, 10.4, z * s], [1.5, 1.3, 1.6], 13.0)
		k.l([57.0, 10.6, 3.0 * s], [1.1, 0.9, 0.7], 12.0)

		# passages from the hall to the corridors, with telephones and machines
		b.call(-6, 4.6, 9.4, 6, 5.4, 25.6, ceil_)
		b.call(-5.8, 0, 12.0, -4.9, 2.0, 15.6, J.mat("#c8302c", 2.0))
		b.call(4.9, 0, 17.0, 5.8, 1.9, 22.0, J.mat("#d8d0c0", 12.0))
		b.call(-1.0, 0, 12.4, 1.0, 0.7, 14.4, J.mat("#b8685a", 21.0))
		b.call(-0.5, 4.52, 11.0, 0.5, 4.61, 21.0, lamp, 1)
		k.l([0.0, 4.2, 12.6 * s], [1.0, 0.85, 0.7], 8.5)
		k.l([0.0, 4.2, 20.6 * s], [0.8, 0.8, 0.7], 8.0)
		for x in [-36.0, -22.0, -8.0, 8.0, 22.0, 36.0]: # daylight tubes over the hall
			k.l([x, 10.8, 5.6 * s], [1.3, 1.15, 1.35], 14.0)

	for h in SHOPS:
		_shop(k, h)

	# the fountain in the middle: a rim to stand on and steps up to the statue
	k.drum(0, 0, 4.4, 0, 0.5)
	k.drum(0, 0, 2.3, 0.5, 1.0)
	k.drum(0, 0, 1.3, 1.0, 2.6)
	# a stand with sunglasses, one with cookies
	for x in [-30.0, 30.0]:
		k.b(x - 1.6, 0, -1.3, x + 1.6, 1.1, 1.3, J.mat("#c85a9a" if x < 0 else "#4ab0c0", 12.0))
	# the carousel
	k.drum(-58.0, 0.0, 5.0, 0, 0.4)
	k.drum(-58.0, 0.0, 1.0, 0.4, 4.4)
	for i in 6:
		var a := i * TAU / 6 + 0.3
		k.body(-58 + cos(a) * 3.4 - 0.35, 0.4, sin(a) * 3.4 - 0.35, -58 + cos(a) * 3.4 + 0.35, 1.9, sin(a) * 3.4 + 0.35)
	k.l([-58.0, 3.6, 3.0], [1.3, 1.0, 0.6], 8.0)
	k.l([-58.0, 3.6, -3.0], [1.3, 1.0, 0.6], 8.0)
	k.l([0.0, 3.4, 3.6], [0.4, 0.9, 1.0], 10.0)
	k.l([0.0, 3.4, -3.6], [1.0, 0.45, 0.8], 10.0)
	for x in [-30.0, -18.0, 18.0, 30.0]:
		k.l([x, 4.8, 0.0], [1.6, 1.35, 1.35], 12.0)
	k.l([46.0, 4.4, 0.0], [1.6, 1.3, 1.0], 12.0)

	_goods(k)
	k.lairs = [[0.0, 0.0, 32.4], [0.0, 0.0, -32.4], [30.0, 0.0, 33.0], [-30.0, 0.0, -33.0], [-67.5, 0.0, 28.0], [67.5, 0.0, -28.0], [67.5, UP, 28.0], [-67.5, UP, -28.0]]
	for a in [0.4, 2.0, 3.5, 5.1]:
		k.vent([cos(a) * 1.8, 1.0, sin(a) * 1.8], 5.0, 16, 0.3, 0.12, [0.6, 0.9, 1.0])
	k.menu = [[-16.5, 7.7, 6.9], -1.72]
	k.deco = _things
	k.glass = _panes


# ---------- the shops ----------

# front, ceiling, floor and what stands in it. u goes along the hall and w into the shop
static func _shop(k, h: Array) -> void:
	var s: float = h[0]
	var y: float = h[1] * UP
	var c: float = -36.0 + h[2] * 12
	var top: float = TOP if h[1] else 5.4
	var kind: String = h[4]
	var floor_ = J.mat(h[6][0], h[6][1])
	var paint = J.mat(h[7], 19.0)
	var neon: Array = h[5]
	var b := func(u, y0, w, u2, y1, w2, m = null, g = null): k.b(c + u, y + y0, s * (9 + w), c + u2, y + y1, s * (9 + w2), m, g)
	b.call(-6, -1.0 if h[1] == 0 else -0.6, 0, 6, 0, 17, floor_)
	b.call(-5.8, 4.6, 0.4, 5.8, top - y, 16.6, J.mat("#d8d2c4", 9.0))
	b.call(-3.4, 4.52, 3.0, 3.4, 4.61, 3.4, J.mat("#fff0d0", 6.0), 1)
	b.call(-3.4, 4.52, 11.0, 3.4, 4.61, 11.4, J.mat("#fff0d0", 6.0), 1)
	# the front: windows left and right of a wide door, or open from side to side
	var open := kind in ["arcade", "candy", "gym", "music"]
	var holes := [[c, 5.2, y, y + 3.3]] if open else [[c - 3.8, 1.4, y + 0.5, y + 3.3], [c, 2.0, y, y + 3.3], [c + 3.8, 1.4, y + 0.5, y + 3.3]]
	k.wall(true, c - 5.8, c + 5.8, minf(s * 9, s * 9.4), maxf(s * 9, s * 9.4), y, top, paint, holes)
	if not open:
		for u in [-3.8, 3.8]:
			b.call(u - 1.4, 0.5, 0.15, u + 1.4, 3.3, 0.25, null)
	k.l([c, y + 4.0, s * 7.4], [0.2 + neon[0] * 0.7, 0.17 + neon[1] * 0.7, 0.2 + neon[2] * 0.7], 8.0)
	k.l([c, y + 3.9, s * 16.5], [1.15 + neon[0] * 0.5, 1.1 + neon[1] * 0.5, 1.02 + neon[2] * 0.5], 13.0)

	var wood = J.mat("#a8743e", 3.0)
	var white = J.mat("#ece6e0", 12.0)
	match kind:
		"shelves", "video":
			var goods = J.mat(h[7], 22.0)
			for u in [-4.4, -1.6, 1.2, 4.0]:
				b.call(u, 0, 4.0, u + 0.8, 1.6 if kind == "shelves" else 1.95, 11.6, goods)
			b.call(-5.8, 0, 3.4, -5.45, 3.2, 16.6, goods)
			b.call(-5.4, 0, 16.0, 1.2, 3.2, 16.6, goods)
			b.call(-5.4, 0, 1.4, -2.8, 1.1, 2.2, wood)
			if kind == "video":
				b.call(5.45, 0.9, 3.4, 5.8, 3.2, 9.0, J.mat("#202428", 23.0))
		"arcade":
			for i in 7:
				b.call(-5.8, 0, 1.4 + i * 1.9, -4.9, 2.0, 2.4 + i * 1.9, J.mat("#201838", 2.0))
				b.call(4.9, 0, 1.4 + i * 1.7, 5.8, 2.0, 2.4 + i * 1.7, J.mat("#201838", 2.0))
			for i in 4:
				b.call(-1.9, 0, 4.0 + i * 1.9, -0.1, 2.0, 5.0 + i * 1.9, J.mat("#201838", 2.0))
			b.call(-4.6, 0, 15.4, 0.6, 1.1, 16.2, J.mat("#c83a8a", 2.0))
		"shoes":
			for u in [-3.2, 1.4]:
				b.call(u, 0, 4.6, u + 1.8, 0.5, 5.4, J.mat("#d86a5a", 8.0))
				b.call(u, 0, 8.6, u + 1.8, 0.5, 9.4, J.mat("#5a7ad8", 8.0))
			b.call(-5.8, 0, 2.0, -5.3, 3.2, 16.6, J.mat(h[7], 22.0))
			b.call(5.3, 0, 2.0, 5.8, 3.2, 14.0, J.mat(h[7], 22.0))
			b.call(-4.6, 0, 13.0, 0.4, 1.1, 13.8, wood)
		"toys":
			for q in [[-4.6, 4.0, 1.4, "#e8402c"], [-3.2, 4.0, 1.4, "#3a6ad8"], [-4.6, 5.4, 1.4, "#f0c02c"], [2.6, 8.0, 1.4, "#3aa84c"], [4.0, 8.0, 1.4, "#e8402c"], [3.3, 9.4, 1.4, "#3a6ad8"]]:
				k.body(c + q[0], y, s * (9 + q[1]), c + q[0] + q[2], y + q[2] - 0.1, s * (9 + q[1] + q[2]))
			k.body(c + q_mid(-4.6, -3.2), y + 1.3, s * 13.7, c + q_mid(-4.6, -3.2) + 1.4, y + 2.6, s * 15.1)
			b.call(-5.8, 0, 9.0, -5.3, 3.2, 16.6, J.mat(h[7], 22.0))
			b.call(-3.6, 0, 10.6, 0.8, 1.6, 11.4, J.mat(h[7], 22.0))
			b.call(-5.2, 0, 14.6, 0.6, 1.1, 15.4, wood)
			b.call(5.3, 0, 2.0, 5.8, 3.2, 7.4, J.mat(h[7], 22.0))
		"phones", "tech":
			for w in [4.0, 7.6, 11.2]:
				b.call(-4.4, 0, w, -0.9, 1.0, w + 1.0, white)
				b.call(1.4, 0, w, 4.4, 1.0, w + 1.0, white)
			if kind == "tech":
				b.call(-5.8, 0.6, 3.0, -5.4, 4.0, 15.0, J.mat("#202428", 23.0))
				b.call(-4.6, 0, 15.6, 1.0, 3.6, 16.4, J.mat("#202428", 23.0))
			else:
				b.call(-5.8, 0, 3.0, -5.4, 3.2, 15.0, J.mat(h[7], 22.0))
				b.call(-4.6, 0, 14.4, 0.6, 1.1, 15.2, wood)
		"salon":
			for w in [3.0, 6.0, 9.0, 12.0]:
				k.body(c - 5.0, y, s * (9 + w), c - 4.0, y + 1.0, s * (10 + w))
				k.body(c + 4.0, y, s * (9 + w), c + 5.0, y + 1.0, s * (10 + w))
			b.call(-1.0, 0, 5.0, 0.0, 2.2, 11.0, white)
			b.call(-4.4, 0, 15.2, 0.4, 1.1, 16.0, white)
		"jewels":
			for q in [[-4.0, 4.4, -3.1, 11.4], [3.4, 4.4, 4.3, 11.4], [-3.1, 10.5, 0.6, 11.4], [-0.9, 5.6, 0.9, 6.6]]:
				b.call(q[0], 0, q[1], q[2], 1.1, q[3], J.mat("#5a2a30", 3.0))
			b.call(-5.8, 0, 2.0, -5.4, 3.2, 16.0, J.mat(h[7], 22.0))
			b.call(5.4, 0, 2.0, 5.8, 3.2, 13.0, J.mat(h[7], 22.0))
		"clothes":
			var rail = J.mat(h[7], 24.0)
			for q in [[-4.4, 3.6, -1.8, 4.3], [1.8, 3.6, 4.4, 4.3], [-4.4, 7.0, -1.8, 7.7], [1.8, 7.0, 4.4, 7.7], [-4.4, 10.4, -1.8, 11.1], [1.8, 10.4, 4.4, 11.1]]:
				b.call(q[0], 0, q[1], q[2], 1.5, q[3], rail)
			b.call(-5.8, 0, 2.0, -5.3, 1.9, 16.0, rail)
			b.call(5.3, 0, 2.0, 5.8, 1.9, 13.0, rail)
			b.call(-4.4, 0, 14.6, 0.6, 1.1, 15.4, wood)
		"pets":
			for q in [[-5.8, 2.6, -4.8, 14.0], [4.8, 2.6, 5.8, 12.0], [-2.6, 5.0, -1.6, 11.0], [0.8, 5.0, 1.8, 11.0]]:
				b.call(q[0], 0, q[1], q[2], 0.8, q[3], wood)
				b.call(q[0], 0.8, q[1], q[2], 2.1, q[3], J.mat("#2a90a8", 11.0))
			b.call(-4.0, 0, 14.8, 0.8, 1.1, 15.6, wood)
		"gym":
			for w in [3.6, 6.6, 9.6]:
				b.call(-4.6, 0, w, -2.4, 0.4, w + 1.0, J.mat("#30343c", 5.0))
				b.call(2.0, 0, w, 4.4, 0.5, w + 0.7, J.mat("#b83a34", 8.0))
			b.call(-5.8, 0, 12.6, 0.6, 0.35, 16.6, J.mat("#3a6ac8", 8.0))
			b.call(5.4, 0, 1.4, 5.8, 3.2, 13.0, J.mat(h[7], 22.0))
		"beds":
			for q in [[-4.8, 3.4], [-4.8, 7.4], [-4.8, 11.4], [1.6, 3.4], [1.6, 7.4]]:
				b.call(q[0], 0, q[1], q[0] + 3.0, 0.55, q[1] + 2.2, J.mat("#4a7ad0" if h[2] == 0 else "#f0d8b0", 8.0))
				b.call(q[0], 0, q[1] + 2.2, q[0] + 3.0, 1.3, q[1] + 2.45, wood)
			b.call(-3.8, 0, 15.2, 0.6, 1.1, 16.0, wood)
		"music":
			k.body(c - 4.4, y, s * 13.4, c - 1.6, y + 1.2, s * 16.0)
			k.body(c + 2.0, y, s * 12.6, c + 4.6, y + 1.2, s * 15.2)
			b.call(-4.6, 0, 9.6, 0.8, 0.5, 13.4, J.mat("#5a3020", 3.0))
			b.call(-5.8, 0, 2.0, -5.4, 3.2, 16.0, J.mat(h[7], 22.0))
			b.call(-4.0, 0, 15.2, 0.6, 1.1, 16.0, wood)
		"candy":
			for q in [[-3.4, 4.0], [3.4, 4.0], [0.0, 7.0], [-3.4, 10.0], [4.0, 9.0]]:
				k.drum(c + q[0], s * (9 + q[1]), 0.95, y, y + 1.15)
			b.call(-5.8, 0, 2.0, -5.3, 3.2, 16.0, J.mat("#ff90c0", 22.0))
			b.call(5.3, 0, 2.0, 5.8, 3.2, 13.0, J.mat("#90e0c0", 22.0))
			b.call(-4.4, 0, 14.4, 0.6, 1.1, 15.2, J.mat("#ff70a8", 12.0))


static func q_mid(a: float, b: float) -> float:
	return (a + b) / 2


# weapons, tins and places to come in
static func _goods(k) -> void:
	k.i("frenzy", [0.0, 0.5, 3.2])
	# [what, place in the row, floor, side, u, w]
	for q in [["w4", 0, 0, 1, 1.6, 9.0], ["w3", 1, 0, 1, 0.0, 12.8], ["w2", 2, 0, 1, 0.0, 7.0], ["w5", 4, 0, 1, 0.0, 7.0], ["s50", 5, 0, 1, 0.2, 9.8], ["w6", 6, 0, 1, 3.0, 13.4],
			["h50", 0, 0, -1, 2.0, 8.0], ["w4", 1, 0, -1, 0.0, 12.8], ["s100", 2, 0, -1, 0.0, 9.0], ["w3", 4, 0, -1, 0.0, 9.0], ["w7", 5, 0, -1, 3.0, 8.0], ["w5", 6, 0, -1, 0.0, 9.0],
			["w5", 0, 1, 1, 0.0, 8.0], ["w7", 1, 1, 1, 0.2, 9.6], ["h50", 2, 1, 1, 0.0, 9.0], ["w6", 3, 1, 1, 0.0, 6.0], ["s50", 4, 1, 1, 0.0, 9.0], ["w2", 5, 1, 1, 0.0, 12.8], ["h100", 6, 1, 1, 0.0, 8.6],
			["h50", 0, 1, -1, 0.0, 4.0], ["w4", 1, 1, -1, 0.0, 8.0], ["w3", 2, 1, -1, 0.0, 9.0], ["s50", 3, 1, -1, 0.2, 9.6], ["w2", 4, 1, -1, 0.0, 6.0], ["w6", 5, 1, -1, 0.0, 9.0], ["w5", 6, 1, -1, 0.0, 12.8]]:
		k.i(q[0], [-36.0 + q[1] * 12 + q[4], q[2] * UP, q[3] * (9 + q[5])])
		# ammunition for it near the back door
		var n: String = q[0]
		k.i("a" + n[1] if n[0] == "w" else "s5", [-36.0 + q[1] * 12 + 3.0, q[2] * UP, q[3] * 24.2])
	for s in [1.0, -1.0]:
		k.i("w4", [-64.0, UP, 21.5 * s])
		k.i("w7", [-60.0, 0.0, 21.6 * s])
		k.i("s50", [s * 59.2, UP, 32.2 * s])
		k.i("h50", [10.4, 0.0, 32.0 * s])
		k.i("s100" if s > 0 else "h100", [33.0, 0.0, 34.6 * s])
		k.i("w6", [-28.0, 0.0, 33.0 * s])
		k.i("w5", [53.0, 0.0, 12.5 * s])
		k.i("w3", [61.0, UP, 13.8 * s])
		k.i("w2", [47.0, UP, 13.4 * s])
		k.i("h50", [66.0, 0.0, 17.0 * s])
		k.i("s50", [51.6, UP, 19.0 * s])
		k.i("a4", [-50.0, UP, 23.0 * s])
		k.i("a5", [62.6, 0.0, 20.0 * s])
		k.i("a6", [24.0, 0.0, 28.0 * s])
		k.i("a7", [-24.0, UP, 28.0 * s])
		for i in 3:
			k.i("h25", [-2.6 + i * 2.6, UP, 7.0 * s])
			k.i("s5", [26.0 + i * 1.6, UP, 7.0 * s])
			k.i("s5", [-52.0 + i * 1.6, 0.0, 15.6 * s])
			k.i("h25", [21.9, UP, (0.8 + i * 1.2) * s])
			k.i("h25", [-34.6, UP, (0.8 + i * 1.2) * s])
			k.i("s5", [40.0 + i * 1.7, UP, 28.0 * s])
			k.i("h25", [-10.0 - i * 1.7, 0.0, 28.0 * s])
		for q in [[-36.0, 0.0, 11.2], [-12.0, 0.0, 11.2], [12.0, 0.0, 11.2], [36.0, 0.0, 11.2], [-24.0, UP, 11.2], [24.0, UP, 11.2], [0.0, UP, 11.2], [-68.0, 0.0, 16.0], [-44.0, UP, 8.0], [68.0, 0.0, 4.0], [66.0, UP, 22.0], [44.0, 0.0, 24.0], [-68.0, UP, 23.0], [30.0, 0.0, 28.0]]:
			k.s(q[0], q[1], q[2] * s)


# ---------- what cannot be swum through but seen through ----------

static func _panes(m: MB) -> void:
	for h in SHOPS:
		if h[4] in ["arcade", "candy", "gym", "music"]:
			continue
		var c: float = -36.0 + h[2] * 12
		var y: float = h[1] * UP
		var z: float = h[0] * 9.2
		for u in [-3.8, 3.8]:
			m.fin([[c + u - 1.4, y + 0.5, z], [c + u + 1.4, y + 0.5, z], [c + u + 1.4, y + 3.3, z], [c + u - 1.4, y + 3.3, z]], J.hex("#a8d8e8"))
	for i in 7:
		var x := -41.6 + i * 12
		m.fin([[x, TOP + 0.1, -4.5], [x, TOP + 0.1, 4.5], [x + 11.6, TOP + 0.1, 4.5], [x + 11.6, TOP + 0.1, -4.5]], J.hex("#5a70b8"))
	for i in 16: # the water in the fountain
		var a := i * TAU / 16
		var b := (i + 1) * TAU / 16
		m.fin([[cos(a) * 2.2, 0.62, sin(a) * 2.2], [cos(b) * 2.2, 0.62, sin(b) * 2.2], [cos(b) * 4.1, 0.62, sin(b) * 4.1], [cos(a) * 4.1, 0.62, sin(a) * 4.1]], J.hex("#60e0ff"))


# ---------- things ----------

static func _things(m: MB) -> void:
	for h in SHOPS:
		_front(m, h)
	for q in STALLS:
		var s: float = q[0]
		Neon.sign(m, q[2], [q[1], 4.5, s * 19.05], [-s, 0, 0], 0.95, q[3], 5.0 if q[1] > -46 else 7.0)
		for i in 5: # striped awning and the menu
			var half := 2.6 if q[1] > -46 else 3.7
			var a: float = q[1] - half + i * half * 0.4
			m.fin([[a, 3.6, s * 19.2], [a + half * 0.4, 3.6, s * 19.2], [a + half * 0.4, 3.1, s * 18.3], [a, 3.1, s * 18.3]], q[3] if i % 2 == 0 else J.WHITE, null, 0.12)
			m.box([a + 0.1, 1.9, s * 23.55 - 0.02], [a + half * 0.4 - 0.1, 3.1, s * 23.55 + 0.02], [[1.0, 0.85, 0.5], [1.0, 0.7, 0.6], [0.8, 0.95, 0.7]][i % 3], 0.75)
			m.ball([a + 0.4, 1.2, s * 19.8], [0.2, 0.12, 0.2], [[0.9, 0.5, 0.2], [0.8, 0.25, 0.2], [0.95, 0.85, 0.4]][i % 3], 5, 8)
	for s in [1.0, -1.0]:
		for q in TABLES:
			_table(m, q[0], q[1] * s)
		_corridor(m, s)
		for q in [-1.0, 1.0]:
			_palm(m, [q * 27.0, 0.7, 3.6 * s], 4.4)
			_palm(m, [q * 7.0, 0.7, 6.4 * s], 3.6)
			# sides of the escalators with their moving rails
			for z in [0.55, 3.25]:
				var a := [q * 9.0, 0.95, z * s]
				var b := [q * 19.8, 6.95, z * s]
				m.fin([[a[0], 0.0, a[2]], a, b, [b[0], 6.0, b[2]]], J.hex("#9fb4bc"))
				m.cone(a, b, 0.07, 0.07, J.INK, 6)
				m.cone([a[0], 0.5, a[2]], [b[0], 6.5, b[2]], 0.03, 0.03, PINK if s > 0 else TEAL, 5, 1.0)
		for z in [0.35, 3.05]:
			m.cone([51.2, 0.95, z * s], [62.0, 6.95, z * s], 0.07, 0.07, J.INK, 6)
			m.cone([51.2, 0.5, z * s], [62.0, 6.5, z * s], 0.03, 0.03, VIOLET, 5, 1.0)
		_palm(m, [0.0, 0.7, 13.4 * s], 3.2)
		# telephones and machines in the passages
		for i in 4:
			var z: float = (12.5 + i * 0.9) * s
			m.box([-4.92, 0.9, z - 0.25], [-4.7, 1.7, z + 0.25], J.hex("#2a3038"))
			m.cone([-4.62, 1.55, z - 0.16], [-4.62, 1.0, z - 0.16], 0.05, 0.05, J.INK, 6)
			m.box([-4.7, 1.45, z - 0.05], [-4.68, 1.6, z + 0.2], [0.6, 0.9, 0.8], 0.5)
		for i in 3:
			var z: float = (17.9 + i * 1.6) * s
			m.box([4.84, 0.2, z - 0.66], [4.9, 1.85, z + 0.66], [[0.9, 0.2, 0.2], [0.2, 0.4, 0.9], [0.95, 0.7, 0.2]][i], 0.4)
			m.box([4.8, 1.0, z - 0.5], [4.85, 1.6, z + 0.25], [1.0, 0.95, 0.85], 0.8)
		Neon.sign(m, "REST ROOMS", [0.0, 5.0, 8.9 * s], [-s, 0, 0], 0.4, TEAL)
		Neon.sign(m, "EXIT", [0.0, 3.5, 25.5 * s], [-s, 0, 0], 0.5, RED)
	Neon.sign(m, "BARRACUDA & SONS", [41.8, 7.7, 0.0], [0, 0, 1], 1.0, GOLD, 8.8)
	Neon.sign(m, "FOOD COURT", [-41.9, 5.75, 0.0], [0, 0, -1], 0.42, PINK)
	Neon.sign(m, "EAT", [-69.8, 9.2, 0.0], [0, 0, -1], 2.0, TEAL)
	_fountain(m)
	_carousel(m)
	_stands(m)
	_store(m)
	# shapes that hang over the hall, because it is 1986
	for i in 9:
		var x := -38.0 + i * 9.5
		if absf(x) < 3:
			continue
		var c: Array = [PINK, TEAL, GOLD, VIOLET][i % 4]
		var y := 9.6 + 0.5 * (i % 2)
		m.cone([x, TOP, 0], [x, y + 0.8, 0], 0.012, 0.012, J.WHITE, 3)
		var p := []
		var n: int = [3, 4, 20][i % 3]
		for j in n:
			var a := j * TAU / n + PI / 2
			p.append([x + cos(a) * 0.95, y + sin(a) * 0.95, sin(i * 1.0) * 0.8])
		for j in n:
			m.cone(p[j], p[(j + 1) % n], 0.06, 0.06, c, 5, 1.0)


# the name over a shop, dolls and goods in the windows
static func _front(m: MB, h: Array) -> void:
	var s: float = h[0]
	var c: float = -36.0 + h[2] * 12
	var y: float = h[1] * UP
	var neon: Array = h[5]
	Neon.sign(m, h[3], [c, y + 4.25, s * 8.86], [-s, 0, 0], 0.95, neon, 9.6, [0.05, 0.03, 0.08])
	for u in [-5.55, 5.55]:
		m.cone([c + u, y + 0.2, s * 8.9], [c + u, y + 3.3, s * 8.9], 0.04, 0.04, neon, 5, 1.0)
	var at := func(u: float, up: float, w: float) -> Array: return [c + u, y + up, s * (9 + w)]
	var col := J.hex(h[7])
	match h[4]:
		"clothes", "shoes":
			for u in [-4.4, -3.2, 3.2, 4.4]:
				_doll(m, at.call(u, 0.0, 1.1), [neon, J.hex("#e8e0d8"), col, J.hex("#3a3a5a")][int(absf(u * 5)) % 4], s)
		"arcade":
			for i in 7:
				_cabinet(m, c - 4.88, y, s * (10.9 + i * 1.9), 1.0, i)
				_cabinet(m, c + 4.88, y, s * (10.9 + i * 1.7), -1.0, i + 3)
			for i in 4:
				_cabinet(m, c - 1.92, y, s * (13.5 + i * 1.9), -1.0, i + 5)
				_cabinet(m, c - 0.08, y, s * (13.5 + i * 1.9), 1.0, i + 1)
		"toys":
			for q in [[-4.6, 0.0, 4.0, "#e8402c"], [-3.2, 0.0, 4.0, "#3a6ad8"], [-4.6, 0.0, 5.4, "#f0c02c"], [2.6, 0.0, 8.0, "#3aa84c"], [4.0, 0.0, 8.0, "#e8402c"], [3.3, 0.0, 9.4, "#3a6ad8"], [-3.9, 1.3, 4.7, "#3aa84c"]]:
				_block(m, at.call(q[0] + 0.7, q[1] + 0.65, q[2] + 0.7), 0.67, J.hex(q[3]))
			_bear(m, at.call(4.0, 0.0, 2.0), s, J.hex("#c88a4a"))
			_bear(m, at.call(-4.2, 0.0, 1.6), s, J.hex("#e88ab0"))
		"phones", "tech":
			for i in 3:
				for u in [-3.9, -2.9, -1.7, 2.0, 3.1, 4.0]:
					var p: Array = at.call(u, 1.0, 4.5 + i * 3.6)
					if h[4] == "tech":
						m.box([p[0] - 0.26, p[1], p[2] - 0.22], [p[0] + 0.26, p[1] + 0.46, p[2] + 0.22], J.hex("#d8d0bc"))
						m.box([p[0] - 0.2, p[1] + 0.1, p[2] - s * 0.225 - 0.01], [p[0] + 0.2, p[1] + 0.4, p[2] - s * 0.225 + 0.01], [0.2, 0.95, 0.5] if i % 2 else [1.0, 0.7, 0.25], 0.9)
					else:
						m.box([p[0] - 0.16, p[1], p[2] - 0.16], [p[0] + 0.16, p[1] + 0.12, p[2] + 0.16], [neon, RED, GOLD, J.WHITE][int(absf(u * 3)) % 4])
						m.cone([p[0] - 0.24, p[1] + 0.2, p[2]], [p[0] + 0.24, p[1] + 0.2, p[2]], 0.06, 0.06, J.INK, 6)
		"salon":
			for i in 4:
				for t in [-1.0, 1.0]:
					var p: Array = at.call(t * 4.5, 0.0, 3.5 + i * 3.0)
					m.cone(p, [p[0], p[1] + 0.45, p[2]], 0.3, 0.08, J.hex("#c0c8d0"), 10)
					m.box([p[0] - 0.42, p[1] + 0.45, p[2] - 0.42], [p[0] + 0.42, p[1] + 0.62, p[2] + 0.42], J.hex("#d83a7a"))
					m.box([p[0] - 0.42, p[1] + 0.62, p[2] + s * 0.3 - 0.1], [p[0] + 0.42, p[1] + 1.4, p[2] + s * 0.3 + 0.1], J.hex("#d83a7a"))
					m.ball([p[0], p[1] + 1.95, p[2] + s * 0.1], [0.4, 0.42, 0.4], J.hex("#e8ecf0"), 8, 13)
					m.box([c + t * 5.76 - 0.03, p[1] + 0.9, p[2] - 0.7], [c + t * 5.76 + 0.03, p[1] + 2.5, p[2] + 0.7], [0.75, 0.88, 0.95], 0.5)
		"jewels":
			for i in 14:
				var p: Array = at.call([-3.55, 3.85][i % 2], 1.14, 4.8 + i * 0.46)
				if h[3] == "WALLEYE OPTICS":
					for t in [-0.1, 0.1]:
						J.torus(m, [p[0], p[1] + 0.09, p[2] + t], 0.08, 0.018, [neon, RED, GOLD][i % 3], [1.0, 0.0, 0.0])
				else:
					m.ball(p, 0.07, [[1.0, 0.95, 0.85], [0.5, 0.9, 1.0], [1.0, 0.5, 0.6]][i % 3], 5, 7, 0.6)
					J.torus(m, p, 0.12, 0.02, J.hex("#e8b840"), [0.0, 1.0, 0.0])
			if h[3] == "CLAM CLOCKS":
				for i in 5:
					var p: Array = at.call(-4.4 + i * 1.5, 2.4 + 0.4 * (i % 2), 16.5)
					m.cone(p, [p[0], p[1], p[2] - s * 0.1], 0.5, 0.5, J.hex("#c89040"), 18)
					m.cone([p[0], p[1], p[2] - s * 0.1], [p[0], p[1], p[2] - s * 0.12], 0.42, 0.42, J.WHITE, 18, 0.4)
					for a in [i * 1.3, i * 2.9 + 1]:
						m.cone([p[0], p[1], p[2] - s * 0.14], [p[0] + cos(a) * 0.32, p[1] + sin(a) * 0.32, p[2] - s * 0.14], 0.03, 0.015, J.INK, 5)
		"gym":
			for i in 3:
				var p: Array = at.call(3.2, 1.2, 3.95 + i * 3.0)
				m.cone([p[0] - 1.3, p[1], p[2]], [p[0] + 1.3, p[1], p[2]], 0.04, 0.04, J.hex("#c0c8d0"), 6)
				for t in [-1.1, 1.1]:
					m.cone([p[0] + t - 0.09, p[1], p[2]], [p[0] + t + 0.09, p[1], p[2]], 0.4, 0.4, J.INK, 14)
					m.cone([p[0] + t * 0.7, y, p[2]], [p[0] + t * 0.7, p[1], p[2]], 0.05, 0.05, J.hex("#808890"), 6)
				var q: Array = at.call(-2.5, 0.4, 4.1 + i * 3.0)
				m.cone([q[0], q[1], q[2] - 0.4], [q[0] + 0.2, q[1] + 1.1, q[2] - 0.4], 0.05, 0.05, J.hex("#808890"), 6)
				m.cone([q[0], q[1], q[2] + 0.4], [q[0] + 0.2, q[1] + 1.1, q[2] + 0.4], 0.05, 0.05, J.hex("#808890"), 6)
				m.box([q[0] + 0.1, q[1] + 1.05, q[2] - 0.45], [q[0] + 0.3, q[1] + 1.4, q[2] + 0.45], RED, 0.35)
		"beds":
			for q in [[-3.3, 4.0], [-3.3, 8.0], [-3.3, 12.0], [3.1, 4.0], [3.1, 8.0]]:
				for t in [-0.7, 0.7]:
					var p: Array = at.call(q[0] + t, 0.66, q[1] + 1.2)
					m.ball(p, [0.55, 0.16, 0.3], J.WHITE, 6, 10)
		"music":
			for q in [[-3.0, 5.7, "#1a1418"], [3.3, 4.9, "#e8e0d0"]]:
				_piano(m, at.call(q[0], 0.0, q[1]), J.hex(q[2]), s)
			var d: Array = at.call(-1.9, 0.5, 11.2) # drums on the stage
			m.cone([d[0], d[1] + 0.5, d[2] - 0.3], [d[0], d[1] + 0.5, d[2] + 0.3], 0.5, 0.5, RED, 18)
			for t in [-0.8, 0.8]:
				m.cone([d[0] + t, d[1] + 0.5, d[2] + s * 0.3], [d[0] + t, d[1] + 0.85, d[2] + s * 0.3], 0.3, 0.3, RED, 14)
				m.cone([d[0] + t * 1.5, d[1], d[2] + s * 0.4], [d[0] + t * 1.5, d[1] + 1.4, d[2] + s * 0.4], 0.03, 0.03, J.hex("#c0c8d0"), 5)
				m.cone([d[0] + t * 1.5, d[1] + 1.38, d[2] + s * 0.4], [d[0] + t * 1.5, d[1] + 1.44, d[2] + s * 0.4], 0.45, 0.05, J.hex("#e8b840"), 16)
		"candy":
			for q in [[-3.4, 4.0], [3.4, 4.0], [0.0, 7.0], [-3.4, 10.0], [4.0, 9.0]]:
				var p: Array = at.call(q[0], 0.0, q[1])
				m.cone([p[0], y, p[2]], [p[0], y + 1.0, p[2]], 0.9, 0.95, [1.0, 0.55, 0.78] if q[0] > 0 else [0.45, 0.9, 0.8], 16)
				for i in 16:
					var a := i * 2.4
					var r := 0.2 * sqrt(i)
					m.ball([p[0] + cos(a) * r, y + 1.12 + 0.12 * (1 - r), p[2] + sin(a) * r], 0.17, [PINK, GOLD, LIME, SKY, RED][i % 5], 5, 7, 0.15)
			for t in [-1.0, 1.0]: # two lollipops taller than you
				var p: Array = at.call(t * 5.0, 0.0, 0.9)
				m.cone(p, [p[0], y + 2.0, p[2]], 0.06, 0.06, J.WHITE, 7)
				for i in 4:
					m.cone([p[0], y + 2.5, p[2] - 0.07 - i * 0.012], [p[0], y + 2.5, p[2] + 0.07 + i * 0.012], 0.62 - i * 0.15, 0.62 - i * 0.15, PINK if i % 2 == 0 else J.WHITE, 18, 0.2)
		"pets":
			for i in 3: # rocks with eyes, the pet of the year
				var p: Array = at.call(-3.2 + i * 1.1, 1.1, 15.2)
				m.ball([p[0], p[1] + 0.16, p[2]], [0.28, 0.2, 0.22], J.hex("#8a8a84"), 6, 9)
				for t in [-0.09, 0.09]:
					m.ball([p[0] + t, p[1] + 0.3, p[2] - s * 0.17], 0.06, J.WHITE, 5, 7)
					m.ball([p[0] + t, p[1] + 0.3, p[2] - s * 0.22], 0.03, J.INK, 4, 6)
		_:
			for u in [-4.6, -3.8, -3.0, 3.0, 3.8, 4.6]: # posters and piles in the window
				var p: Array = at.call(u, 0.0, 0.9)
				m.box([p[0] - 0.33, p[1] + 0.02, p[2] - 0.3], [p[0] + 0.33, p[1] + 0.55 + 0.35 * absf(sin(u * 3)), p[2] + 0.3], [neon, col, J.WHITE][int(absf(u * 5)) % 3])
				m.fin([[p[0] - 0.36, p[1] + 1.5, p[2]], [p[0] + 0.36, p[1] + 1.5, p[2]], [p[0] + 0.36, p[1] + 2.5, p[2]], [p[0] - 0.36, p[1] + 2.5, p[2]]], [GOLD, neon, SKY][int(absf(u * 5)) % 3], col, 0.25)


static func _cabinet(m: MB, x: float, y: float, z: float, out: float, i: int) -> void:
	var c: Array = [PINK, TEAL, GOLD, LIME, SKY, RED][i % 6]
	var d: Array = [VIOLET, SKY, RED, TEAL, PINK, LIME][i % 6]
	m.fin([[x, y + 1.05, z - 0.4], [x, y + 1.05, z + 0.4], [x - out * 0.02, y + 1.62, z + 0.4], [x - out * 0.02, y + 1.62, z - 0.4]], [0.03, 0.04, 0.1], null, 0.6)
	for j in 7: # little shapes on the screen
		var a := fposmod(sin(i * 7.3 + j * 3.1) * 43.7, 1.0)
		var b := fposmod(sin(i * 3.7 + j * 5.9) * 91.3, 1.0)
		m.box([x + out * 0.005 - 0.004, y + 1.1 + a * 0.42, z - 0.32 + b * 0.56], [x + out * 0.005 + 0.004, y + 1.16 + a * 0.42, z - 0.24 + b * 0.56], c if j % 2 else d, 1.0)
	m.box([x - 0.03, y + 1.7, z - 0.46], [x + 0.03, y + 1.95, z + 0.46], c, 0.95)
	m.fin([[x, y + 0.98, z - 0.45], [x, y + 0.98, z + 0.45], [x + out * 0.3, y + 0.86, z + 0.45], [x + out * 0.3, y + 0.86, z - 0.45]], d, null, 0.2)
	m.cone([x + out * 0.16, y + 0.9, z - 0.2], [x + out * 0.16, y + 1.08, z - 0.2], 0.02, 0.02, J.INK, 4)
	m.ball([x + out * 0.16, y + 1.1, z - 0.2], 0.045, RED, 5, 7)
	for j in 2:
		m.ball([x + out * 0.18, y + 0.93, z + 0.08 + j * 0.14], 0.035, GOLD, 4, 6, 0.8)
	for t in [-0.47, 0.47]:
		m.fin([[x, y, z + t], [x, y + 2.0, z + t], [x + out * 0.06, y + 2.0, z + t], [x + out * 0.06, y + 1.0, z + t], [x + out * 0.3, y + 0.86, z + t], [x + out * 0.06, y, z + t]], d)


static func _doll(m: MB, at: Array, c: Array, s: float, skin := [0.86, 0.8, 0.76]) -> void:
	var p := func(x: float, y: float, z: float) -> Array: return [at[0] + x, at[1] + y, at[2] + z * s]
	m.cone(p.call(0, 0, 0), p.call(0, 0.05, 0), 0.3, 0.3, J.INK, 12)
	m.cone(p.call(0, 0, 0), p.call(0, 0.7, 0), 0.03, 0.03, J.hex("#a0a8b0"), 5)
	m.ball(p.call(0, 1.1, 0), [0.26, 0.5, 0.2], c, 8, 11) # a fish that stands on its tail
	m.fin([p.call(0, 0.75, 0), p.call(-0.34, 0.42, 0), p.call(0, 0.55, 0), p.call(0.34, 0.42, 0)], skin)
	m.ball(p.call(0, 1.66, -0.03), [0.2, 0.24, 0.27], skin, 8, 11)
	for t in [-1.0, 1.0]:
		m.fin([p.call(t * 0.22, 1.35, 0), p.call(t * 0.6, 1.1, -0.1), p.call(t * 0.52, 0.9, -0.05), p.call(t * 0.22, 1.05, 0)], c)


static func _block(m: MB, p: Array, r: float, c: Array) -> void:
	m.box([p[0] - r, p[1] - r + 0.02, p[2] - r], [p[0] + r, p[1] + r, p[2] + r], c)
	for i in 4:
		m.cone([p[0] + (i % 2 - 0.5) * r, p[1] + r, p[2] + (i / 2 - 0.5) * r], [p[0] + (i % 2 - 0.5) * r, p[1] + r + 0.1, p[2] + (i / 2 - 0.5) * r], r * 0.3, r * 0.3, J.mix(c, J.WHITE, 0.15), 12)


static func _bear(m: MB, p: Array, s: float, c: Array) -> void:
	m.ball([p[0], p[1] + 0.55, p[2]], [0.5, 0.55, 0.42], c, 9, 13)
	m.ball([p[0], p[1] + 1.3, p[2]], 0.4, c, 9, 13)
	m.ball([p[0], p[1] + 1.2, p[2] - s * 0.34], [0.18, 0.14, 0.12], J.mix(c, J.WHITE, 0.5), 6, 9)
	for t in [-1.0, 1.0]:
		m.ball([p[0] + t * 0.3, p[1] + 1.64, p[2]], 0.14, c, 6, 9)
		m.ball([p[0] + t * 0.14, p[1] + 1.4, p[2] - s * 0.35], 0.05, J.INK, 5, 7)
		m.ball([p[0] + t * 0.48, p[1] + 0.75, p[2] - s * 0.2], [0.15, 0.15, 0.3], c, 6, 9)
		m.ball([p[0] + t * 0.3, p[1] + 0.18, p[2] - s * 0.4], [0.18, 0.18, 0.3], c, 6, 9)


static func _piano(m: MB, p: Array, c: Array, s: float) -> void:
	var y: float = p[1]
	m.cone([p[0], y + 0.72, p[2]], [p[0], y + 1.05, p[2]], 1.2, 1.2, c, 20)
	m.box([p[0] - 1.2, y + 0.72, p[2] - s * 0.6 - 0.65], [p[0] + 1.2, y + 1.0, p[2] - s * 0.6 + 0.65], c)
	m.box([p[0] - 1.1, y + 0.84, p[2] - s * 1.36 - 0.13], [p[0] + 1.1, y + 0.92, p[2] - s * 1.36 + 0.13], J.WHITE)
	for i in 15:
		if i % 7 != 2 and i % 7 != 6:
			m.box([p[0] - 1.0 + i * 0.14, y + 0.92, p[2] - s * 1.32 - 0.08], [p[0] - 0.93 + i * 0.14, y + 0.96, p[2] - s * 1.32 + 0.08], J.INK)
	m.fin([[p[0] - 1.15, y + 1.06, p[2] - 0.8], [p[0] - 1.15, y + 1.06, p[2] + 0.9], [p[0] + 0.5, y + 2.2, p[2] + 0.9], [p[0] + 0.5, y + 2.2, p[2] - 0.8]], c)
	for q in [[-1.0, -0.9], [1.0, -0.9], [0.0, 0.9]]:
		m.cone([p[0] + q[0], y, p[2] + s * q[1]], [p[0] + q[0], y + 0.72, p[2] + s * q[1]], 0.06, 0.1, c, 7)


static func _table(m: MB, x: float, z: float) -> void:
	m.cone([x, 0, z], [x, 0.72, z], 0.07, 0.07, J.hex("#c0c8d0"), 7)
	m.cone([x, 0.7, z], [x, 0.78, z], 0.8, 0.8, J.hex("#f0e6d8"), 18)
	J.torus(m, [x, 0.74, z], 0.8, 0.045, TEAL, [0.0, 1.0, 0.0])
	for i in 4:
		var a := i * TAU / 4 + 0.6
		var p := [x + cos(a) * 1.25, 0.0, z + sin(a) * 1.25]
		m.cone(p, [p[0], 0.45, p[2]], 0.04, 0.04, J.hex("#c0c8d0"), 5)
		m.cone([p[0], 0.45, p[2]], [p[0], 0.52, p[2]], 0.28, 0.28, J.hex("#e8508a") if i % 2 else J.hex("#38b8b0"), 12)
	m.cone([x + 0.2, 0.78, z], [x + 0.2, 1.06, z], 0.07, 0.09, RED, 8)
	m.box([x - 0.4, 0.78, z - 0.2], [x - 0.02, 0.82, z + 0.15], J.hex("#c86a3a"))


static func _palm(m: MB, at: Array, h: float) -> void:
	var x: float = at[0]
	var y: float = at[1]
	var z: float = at[2]
	for i in 6:
		m.cone([x + 0.03 * i, y + h * i / 6.0, z], [x + 0.03 * (i + 1), y + h * (i + 1) / 6.0, z], 0.15 - i * 0.01, 0.12 - i * 0.01, J.hex("#8a6238") if i % 2 else J.hex("#7a5430"), 7)
	for i in 9:
		var a := i * TAU / 9
		var d := [cos(a), sin(a)]
		var last := [x + 0.18, y + h, z]
		for j in 4:
			var t := (j + 1) / 4.0
			var p := [x + 0.18 + d[0] * t * 1.5, y + h + 0.45 * sin(t * 2.6) - 0.6 * t * t, z + d[1] * t * 1.5]
			var w := 0.2 * (1.15 - t)
			m.fin([[last[0] - d[1] * w, last[1], last[2] + d[0] * w], [p[0], p[1], p[2]], [last[0] + d[1] * w, last[1], last[2] - d[0] * w]], J.hex("#2a8a4a"), J.hex("#6ac860"))
			last = p


# pipes, doors nobody opens, a mop, and dolls that were put away
static func _corridor(m: MB, s: float) -> void:
	for y in [2.95, 8.95]:
		for z in [26.3, 26.65]:
			m.cone([-69.8, y, z * s], [69.8, y, z * s], 0.09, 0.09, J.hex("#8a4a34") if z < 26.5 else J.hex("#6a7a80"), 6)
	for i in 9:
		var x := -64.0 + i * 16.0
		if absf(x) < 3:
			continue
		m.box([x - 0.5, 0.3, 29.94 * s - 0.03], [x + 0.5, 1.9, 29.94 * s + 0.03], J.hex("#5a5e58")) # fuse boxes
		m.box([x - 0.12, 1.2, 29.9 * s - 0.03], [x + 0.12, 1.5, 29.9 * s + 0.03], [1.0, 0.8, 0.2], 0.25)
		m.cone([x + 3.0, 3.18, 28.0 * s], [x + 3.0, 2.7, 28.0 * s], 0.01, 0.01, J.INK, 3)
	# the store room full of dolls. They all look at the door
	for i in 11:
		var x := 25.2 + (i % 5) * 2.3 + 0.4 * sin(i * 3.0)
		var z := 36.2 - (i / 5) * 1.3
		if absf(x - 30) < 1.2 and z < 35:
			continue
		_doll(m, [x, 0.0, z * s], J.hex("#8a8884") if i != 7 else J.hex("#a02a2a"), s, [0.62, 0.6, 0.58])
	# valves on the boilers and a fire behind bars
	for x in [-7.2, 7.2]:
		J.torus(m, [x, 1.9, 33.5 * s], 0.34, 0.05, RED, [0.0, 0.0, 1.0])
		for i in 5:
			m.box([x - 0.7 + i * 0.3, 0.35, 33.56 * s - 0.02], [x - 0.54 + i * 0.3, 0.95, 33.56 * s + 0.02], [1.0, 0.42, 0.08], 1.0)
		m.cone([x, 3.4, 35.5 * s], [x, 5.0, 35.5 * s], 0.5, 0.5, J.hex("#5a4038"), 12)
	# writing on the wall
	Neon.sign(m, "STAFF ONLY", [-20.0, 2.0, 29.95 * s], [-s, 0, 0], 0.32, [0.55, 0.12, 0.1])
	Neon.sign(m, "IT IS STILL OPEN", [40.0, 8.0, 29.95 * s], [-s, 0, 0], 0.4, [0.35, 0.05, 0.05])


static func _fountain(m: MB) -> void:
	var stone := J.hex("#e8d8d0")
	J.torus(m, [0, 0.5, 0], 4.25, 0.16, stone, [0.0, 1.0, 0.0])
	m.cone([0, 0, 0], [0, 0.5, 0], 4.4, 4.4, stone, 28)
	m.cone([0, 0.5, 0], [0, 1.0, 0], 2.3, 2.3, J.hex("#e0a8c0"), 24)
	m.cone([0, 1.0, 0], [0, 2.6, 0], 1.35, 1.1, stone, 20)
	J.torus(m, [0, 0.98, 0], 2.3, 0.07, TEAL + [1.0], [0.0, 1.0, 0.0])
	J.torus(m, [0, 2.6, 0], 1.12, 0.07, PINK + [1.0], [0.0, 1.0, 0.0])
	var t := MB.new() # a goldfish of chrome leaps out of it
	FishData.make_gold(t)
	var turn := Basis.from_euler(Vector3(0.95, 0.6, 0.2)) * 2.4
	for i in t.v.size():
		m.v.append(turn * t.v[i] + Vector3(0, 5.0, 0))
		m.n.append((turn * t.n[i]).normalized())
		var l := t.c[i].get_luminance()
		m.c.append(Color(0.55 + 0.45 * l, 0.6 + 0.4 * l, 0.75 + 0.35 * l, 0.12))
		m.x.append(Vector2.ZERO)
	for i in 3:
		J.torus(m, [0, 5.0, 0], 2.7 + i * 0.35, 0.05, [PINK, TEAL, GOLD][i] + [1.0], [[0.4, 1.0, 0.1], [-0.3, 1.0, 0.4], [0.0, 1.0, -0.5]][i])


static func _carousel(m: MB) -> void:
	var x := -58.0
	m.cone([x, 0, 0], [x, 0.4, 0], 5.0, 5.0, J.hex("#d8506a"), 28)
	m.cone([x, 0.4, 0], [x, 4.4, 0], 0.95, 0.95, J.hex("#f0e0c0"), 16)
	for i in 18:
		var a := i * TAU / 18
		var b := (i + 1) * TAU / 18
		var c := J.hex("#e84a5a") if i % 2 else J.hex("#f8ecd8")
		m.tri([x, 6.4, 0], [x + cos(a) * 5.5, 4.6, sin(a) * 5.5], [x + cos(b) * 5.5, 4.6, sin(b) * 5.5], c)
		m.fin([[x + cos(a) * 5.5, 4.6, sin(a) * 5.5], [x + cos(b) * 5.5, 4.6, sin(b) * 5.5], [x + cos(b) * 5.5, 4.1, sin(b) * 5.5], [x + cos((a + b) / 2) * 5.5, 3.85, sin((a + b) / 2) * 5.5], [x + cos(a) * 5.5, 4.1, sin(a) * 5.5]], GOLD if i % 2 else TEAL)
		m.ball([x + cos(a) * 5.52, 4.6, sin(a) * 5.52], 0.09, [1.0, 0.9, 0.6], 4, 6, 1.0)
		m.box([x + cos(a) * 0.98 - 0.04, 1.4, sin(a) * 0.98 - 0.04], [x + cos(a) * 0.98 + 0.04, 3.4, sin(a) * 0.98 + 0.04], [1.0, 0.9, 0.6], 0.8)
	m.ball([x, 6.6, 0], 0.32, GOLD, 7, 11, 0.4)
	for i in 6: # sea horses, of course
		var a := i * TAU / 6 + 0.3
		var up := 0.25 * sin(i * 2.1)
		var p := [x + cos(a) * 3.4, 1.3 + up, sin(a) * 3.4]
		var d := [-sin(a), cos(a)]
		var c: Array = [PINK, TEAL, GOLD, VIOLET, LIME, SKY][i]
		m.cone([p[0], 0.4, p[2]], [p[0], 4.6, p[2]], 0.045, 0.045, J.hex("#e8b840"), 7)
		var last := []
		for j in 12: # one long curl from the tail to the head
			var t := j / 11.0
			var f := 0.34 * sin(t * 5.2 + 2.6)
			var q := [p[0] + d[0] * f, p[1] - 0.75 + t * 1.75, p[2] + d[1] * f]
			if not last.is_empty():
				var r := 0.07 + 0.2 * sin(minf(t * 1.25, 1.0) * PI * 0.8)
				m.cone(last, q, r, r, c if j % 2 else J.mix(c, J.WHITE, 0.3), 8)
			last = q
		m.cone([last[0], last[1] + 0.04, last[2]], [last[0] + d[0] * 0.55, last[1] - 0.12, last[2] + d[1] * 0.55], 0.16, 0.06, c, 8)
		m.ball(last, 0.2, c, 6, 9)
		m.ball([last[0] + d[0] * 0.12 + cos(a) * 0.15, last[1] + 0.06, last[2] + d[1] * 0.12 + sin(a) * 0.15], 0.05, J.INK, 5, 7)


static func _stands(m: MB) -> void:
	for x in [-30.0, 30.0]:
		var c: Array = PINK if x < 0 else TEAL
		for i in 4:
			m.cone([x + (i % 2 * 2 - 1) * 1.5, 1.1, (i / 2 * 2 - 1) * 1.2], [x + (i % 2 * 2 - 1) * 1.5, 2.7, (i / 2 * 2 - 1) * 1.2], 0.05, 0.05, J.WHITE, 6)
		for i in 8:
			m.box([x - 1.9 + i * 0.475, 2.7, -1.6], [x - 1.425 + i * 0.475, 2.85, 1.6], c if i % 2 else J.WHITE)
		for s in [1.0, -1.0]:
			Neon.sign(m, "SHADES" if x < 0 else "COOKIES", [x, 3.2, s * 1.5], [s, 0, 0], 0.5, c)
		for i in 10:
			var p := [x - 1.35 + (i % 5) * 0.67, 1.1, -0.8 + (i / 5) * 1.6]
			if x > 0:
				m.cone(p, [p[0], 1.18, p[2]], 0.2, 0.2, J.hex("#c08040"), 10)
			else:
				for t in [-0.1, 0.1]:
					J.torus(m, [p[0] + t, 1.25, p[2]], 0.08, 0.025, [GOLD, RED, LIME][i % 3], [0.0, 0.0, 1.0])


# dolls on a platform, scent on the counters, and lamps
static func _store(m: MB) -> void:
	for s in [1.0, -1.0]:
		for i in 5:
			_doll(m, [44.0 + i * 1.1, 0.0, 6.9 * s], [PINK, GOLD, SKY, VIOLET, RED][i], -s)
			_doll(m, [55.0 + i * 1.3, UP, 24.6 * s], [TEAL, RED, LIME, PINK, GOLD][i], s)
		for q in [[46.0, 9.5], [46.0, 12.5]]:
			for i in 8:
				var p := [46.3 + i * 0.48, 1.1, q[1] * s]
				m.cone(p, [p[0], 1.3, p[2]], 0.09, 0.07, [PINK, GOLD, TEAL, VIOLET][i % 4], 7, 0.3)
				m.ball([p[0], 1.36, p[2]], 0.05, GOLD, 4, 6)
		for x in [48.0, 64.0]:
			for z in [12.0, 21.0]:
				m.box([x - 0.9, 5.3, z * s - 0.9], [x + 0.9, 5.39, z * s + 0.9], [1.0, 0.92, 0.8], 0.95)
				m.box([x - 0.9, TOP - 0.1, z * s - 0.9], [x + 0.9, TOP - 0.01, z * s + 0.9], [0.95, 0.9, 1.0], 0.95)
		for x in [-56.0]:
			for z in [8.0, 21.5]:
				J.torus(m, [x, TOP - 0.6, z * s], 1.5, 0.06, PINK + [1.0], [0.0, 1.0, 0.0])
				J.torus(m, [x, TOP - 0.6, z * s], 1.1, 0.06, TEAL + [1.0], [0.0, 1.0, 0.0])
