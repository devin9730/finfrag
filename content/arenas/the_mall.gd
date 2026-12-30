# The Mall: 1986, a square 140 metres across. The food court with its carousel is in the middle under a skylight. Round
# it run two floors of shops, and in the corners are a department store, a skating rink, a warehouse and a cinema.
# Every shop can be entered and has a back door. Behind them run bare corridors with store rooms and stairwells: that is
# where the thing in the dark comes from (see hunter.gd).
# It is made of four like sides, each built as if it lay at z > 0 and then turned (see turn in arena_kit.gd). In a side,
# numbers for z from 4.5 on are moved out by 33 (OUT): galleries 4.5 to 9, shops to 26, corridors to 30, store rooms to
# 38. The upper floor is at 6.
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
const OUT := 33.0
# the shops of the second and the fourth side: name and what is in it, in the order of SHOPS
const OTHERS := [
	["SHELL SHOCK", "arcade"], ["BARNACLE BOOKS", "shelves"], ["LOBSTER ROLLERS", "shoes"], ["GUPPY LOVE", "toys"], ["SEA SHELLULAR", "phones"], ["HOOKED ON TAPE", "video"],
	["CORAL CUTS", "salon"], ["PRAWN SHOP", "shelves"], ["OYSTER BLING", "jewels"], ["HADDOCK HATS", "clothes"], ["PIKE PLACE PETS", "pets"], ["MUSSEL BEACH", "gym"],
	["MANTA MATTRESS", "beds"], ["BREAM MACHINE", "tech"], ["ANCHOVY ATTIRE", "clothes"], ["TROUT MASK", "music"], ["STINGRAY TANS", "beds"], ["CRABBY CARDS", "shelves"], ["FISH EYES", "jewels"],
	["KELP YOURSELF", "candy"], ["EEL GOOD", "gym"], ["THE PLAICE", "shelves"], ["COD MOTHERS", "clothes"], ["MINNOW KIDS", "toys"], ["FLOUNDER & SONS", "shoes"], ["WHALE OF A SALE", "video"],
]
const LOOKS := {"arcade": ["#1b1440", 17, "#3a2a6e"], "shelves": ["#8a4a2a", 3, "#c89a5a"], "shoes": ["#c9b8d8", 18, "#7fa9d8"], "toys": ["#f0d060", 1, "#58b8c8"], "phones": ["#6a7a8a", 8, "#9fd08a"],
	"video": ["#28336e", 17, "#e8c85a"], "salon": ["#f2d6dc", 12, "#f0a0b8"], "jewels": ["#6a2038", 8, "#d8c8b0"], "clothes": ["#e6d8e8", 18, "#b87ac0"], "pets": ["#7ab8a8", 12, "#5aa890"],
	"gym": ["#3a4048", 5, "#d86a4a"], "beds": ["#3a4a8a", 8, "#8aa8e0"], "tech": ["#5a6068", 1, "#a8b0c0"], "music": ["#7a2a3a", 8, "#c8a060"], "candy": ["#ffc8e0", 1, "#ff9ac0"]}
# where something can lie in a shop without a shelf in the way
const FREE := {"arcade": [1.6, 9.0], "shelves": [0.0, 12.8], "shoes": [0.0, 7.0], "toys": [0.0, 7.0], "phones": [0.0, 7.0], "video": [0.2, 13.4], "salon": [2.0, 8.0], "jewels": [0.0, 9.0], "clothes": [0.0, 9.0],
	"pets": [3.0, 8.0], "gym": [0.0, 9.0], "beds": [0.0, 8.0], "tech": [0.2, 9.6], "music": [0.0, 6.0], "candy": [0.0, 4.0]}
# two to each side of the food court
const STALLS := [["WOK LOBSTER", RED], ["PIZZA PIKE", GOLD], ["TACO TETRA", LIME], ["COD & CHIPS", SKY], ["BURGER BREAM", GOLD], ["SUNDAES", PINK], ["HOT DOGFISH", RED], ["GILL GRILL", TEAL]]
const TABLES := [[3.4, 9.4], [-4.0, 11.4], [9.6, 11.2], [-10.6, 12.4], [4.6, 23.6], [-5.4, 24.4], [-14.4, 23.0], [22.6, 21.0], [21.4, 6.4]]
const CORNERS := ["BARRACUDA & SONS", "ROLLER REEF", "MARLIN HARDWARE", "REEF CINEMA"]


# loudspeakers of one side: along the ground floor, along the gallery, and over the food court
const SPEAKERS := [[-28.0, 5.0, 7.0], [-9.0, 5.0, 7.0], [9.0, 5.0, 7.0], [28.0, 5.0, 7.0], [-28.0, 11.1, 7.0], [-9.0, 11.1, 7.0], [9.0, 11.1, 7.0], [28.0, 11.1, 7.0], [0.0, 4.3, 18.0], [36.0, 4.2, 18.0], [36.0, 10.2, 18.0]]


static func build_the_mall(k):
	k.reach = 72.0
	k.tall = 7.0
	k.grain = 2.5
	k.roof = 12.0
	k.quick = true
	_court(k)
	for n in 4:
		k.turn = n
		k.wide = OUT
		_side(k, n)
		k.wide = 0.0
		_corner(k, n)
	k.turn = 0
	k.menu = [[-33.0, 8.2, 38.6], -0.72]
	k.deco = _middle
	for n in 4:
		k.more.append(_things.bind(n))
	k.glass = _panes


# the square in the middle: carousel, food stalls, tables, hedges and the skylight
static func _court(k) -> void:
	var brass = J.mat("#c89a4a", 2.0)
	k.b(-42, -1, -42, 42, 0, 42, J.mat("#e3d3c6", 18.0))
	k.b(-26, -0.1, -26, 26, 0.02, 26, J.mat("#e8c8a8", 1.0), 1)
	k.b(-37.5, TOP, -37.5, 37.5, TOP + 0.8, 37.5, null)
	for i in 5:
		var x := -25.0 + i * 12.5
		k.b(x - 0.2, TOP - 0.2, -37.5, x + 0.2, TOP + 0.3, 37.5, brass)
		k.b(-37.5, TOP - 0.6, x - 0.2, 37.5, TOP - 0.2, x + 0.2, brass)
	_ride(k)
	for x in [-30.0, 30.0]: # a stand with sunglasses, one with cookies
		k.b(x - 1.6, 0, -1.3, x + 1.6, 1.1, 1.3, J.mat("#c85a9a" if x < 0 else "#4ab0c0", 12.0))
	var hedge = J.mat("#2f7a3a", 8.0)
	var pot = J.mat("#b8685a", 21.0)
	for n in 4:
		k.turn = n
		for x in [-8.25, 8.25]:
			k.b(x - 3.4, 0, 16.0, x + 3.4, 1.1, 16.7, J.mat("#d86a5a", 12.0))
			k.b(x - 3.4, 0, 17.9, x + 3.4, 3.5, 19.6, J.mat("#e8e0d0", 12.0))
			k.b(x - 3.6, 3.5, 15.8, x + 3.6, 3.8, 19.8, brass)
		for q in TABLES:
			k.drum(q[0], q[1], 0.75, 0, 0.78)
		for q in [[23.0, 28.6, 30.4, 29.2], [29.8, 22.0, 30.4, 28.6], [-10.0, 30.4, -3.0, 31.0], [-24.0, 27.0, -23.4, 33.0], [24.0, 10.0, 24.6, 16.0]]:
			k.b(q[0], 0, q[1], q[2], 2.2, q[3], hedge)
			k.b(q[0] - 0.12, 0, q[1] - 0.12, q[2] + 0.12, 0.35, q[3] + 0.12, pot)
		k.l([13.0, 10.4, 13.0], [2.5, 2.1, 2.2], 21.0)
		k.l([0.0, 10.4, 27.0], [1.6, 1.4, 1.7], 19.0)
		k.l([27.0, 9.0, 27.0], [1.1, 1.0, 1.4], 16.0)
		k.l([-8.25, 3.0, 17.3], [1.2, 0.95, 0.65], 6.0)
		k.l([8.25, 3.0, 17.3], [1.2, 0.95, 0.65], 6.0)
		k.l([-8.25, 4.0, 14.4], [1.1, 0.8, 0.7], 8.0)
		k.l([8.25, 4.0, 14.4], [0.8, 1.0, 1.1], 8.0)
		k.i(["w4", "w5", "w7", "w3"][n], [0.0, 0.0, 22.0])
		k.i("s50" if n % 2 else "h50", [-8.0, 0.0, 27.6])
		k.i(["a4", "a5", "a6", "a7"][n], [18.6, 0.0, 14.0])
		for i in 3:
			k.i("s5", [-2.0 + i * 2.0, 0.0, 14.0])
		k.s(-3.0, 0.0, 27.0)
		k.s(27.0, 0.0, 18.6)
		k.speakers.append(k._at([14.0, 9.4, 14.0]))
	k.turn = 0
	k.i("frenzy", [0.0, 0.4, 4.3])


# one side: gallery, eleven shops, the way into a corner, corridors, store rooms and a stairwell
static func _side(k, n: int) -> void:
	var hall = J.mat("#e3d3c6", 18.0)
	var conc = J.mat("#7d8078", 19.0)
	var block = J.mat("#a9ad9c", 19.0)
	var cream = J.mat("#e8dccf", 19.0)
	var ceil_ = J.mat("#d8d2c4", 9.0)
	var brass = J.mat("#c89a4a", 2.0)
	var steel = J.mat("#8f98a0", 5.0)
	var lamp = J.mat("#fff0d0", 6.0)
	var bad = J.mat("#cfe0c0", 10.0)
	var pot = J.mat("#b8685a", 21.0)
	k.b(-42, -1, 26, 42, 0, 39, conc)
	k.b(-6, -1, 9, 6, 0, 26, hall)
	k.b(30, -1, 9, 42, 0, 26, hall)
	k.b(30, 5.4, 9, 42, UP, 26, hall)
	k.b(-42, 3.2, 26, 42, UP, 30, conc)
	k.b(-42, 9.2, 26, 42, TOP, 30, conc)
	k.b(-37.5, 5.4, 4.5, 42, UP, 9, hall)
	k.b(-37.5, TOP, 4.5, 72, TOP + 0.8, 39, ceil_)
	k.b(-37.5, 5.2, 4.46, 37.5, 5.4, 4.62, J.mat("#38e0d8" if n % 2 else "#ff5aa8", 6.0), 1)
	k.b(-41, 5.14, 8.4, 41, 5.41, 8.7, lamp, 1)
	k.b(-38, TOP - 0.1, 5.0, 38, TOP + 0.01, 5.4, J.mat("#ff5aa8" if n % 2 else "#38e0d8", 6.0), 1)

	# the wall between shops and corridors: every shop has its back door
	var low := []
	var high := []
	for i in 7:
		var c := -36.0 + i * 12
		low.append([0.0, 2.6, 0.0, 2.8] if i == 3 else [c + 3, 1.05, 0.0, 2.6])
		high.append([c + 3, 1.05, UP, 8.6])
	k.wall(true, -42, 42, 25.6, 26, 0, 5.4, block, low)
	k.wall(true, -42, 42, 25.6, 26, 5.4, TOP, block, high)
	# the outer wall of the corridors, with the store rooms behind it
	k.wall(true, -42, 42, 30, 30.4, 0, 9.2, block, [[-39.0, 0.9, 0.0, 2.6], [-25.5, 1.2, UP, 8.8], [0.0, 1.1, 0.0, 2.6], [30.0, 1.1, 0.0, 2.6]])
	k.b(-42, 9.2, 30, 42, TOP, 30.4, block)
	for q in [[-12.0, 12.0, 38.0, 5.0], [24.0, 36.0, 37.0, 3.6]]:
		k.b(q[0] - 0.4, 0, 30.4, q[0], q[3], q[2], block)
		k.b(q[1], 0, 30.4, q[1] + 0.4, q[3], q[2], block)
		k.b(q[0] - 0.4, 0, q[2], q[1] + 0.4, q[3], q[2] + 0.4, block)
		k.b(q[0] - 0.4, q[3], 30.4, q[1] + 0.4, q[3] + 0.4, q[2] + 0.4, conc)
	# the stairwell
	k.b(-40.4, 0, 30.4, -40, 9.2, 34, block)
	k.b(-23, 0, 30.4, -22.6, 9.2, 34, block)
	k.b(-40.4, 0, 34, -22.6, 9.2, 34.4, block)
	k.b(-40.4, 9.2, 30.4, -22.6, 9.6, 34.4, conc)
	for i in 12:
		k.b(-37.5 + i * 0.9, 0, 30.4, -36.6 + i * 0.9, 0.5 * (i + 1), 34, conc)
	k.b(-26.7, 5.4, 30.4, -23, UP, 34, conc)
	k.l([-35.0, 5.0, 32.2], [0.6, 0.35, 0.25], 9.0)
	for q in [[-19.0, 0.0, 29.0, 1.0], [9.0, 0.0, 26.2, 1.3], [22.0, 0.0, 29.0, 0.9], [-6.0, UP, 29.0, 1.2], [11.0, UP, 26.2, 1.0], [34.0, UP, 29.0, 1.4]]:
		k.b(q[0], q[1], q[2], q[0] + 1.6, q[1] + q[3], q[2] + 0.8, J.mat("#8a6a42", 3.0))
	for x in [-38.0, -14.0, 10.0, 34.0]: # few lamps, and some of them fail
		k.b(x - 0.7, 3.1, 27.7, x + 0.7, 3.21, 28.3, bad if x < 0 else lamp, 1)
		k.b(-x - 0.7, 9.1, 27.7, -x + 0.7, 9.21, 28.3, bad if x > 0 else lamp, 1)
		k.l([x, 2.7, 28.0], [1.0, 1.15, 0.85], 8.5)
		k.l([-x, 8.7, 28.0], [1.0, 1.15, 0.85], 8.5)
	# the boiler room: two boilers and pipes
	k.l([0.0, 2.4, 35.6], [1.1, 0.35, 0.12], 10.0)
	k.b(-9.4, 0, 33.6, -5.0, 3.4, 37.4, J.mat("#7a4a3a", 2.0))
	k.b(5.0, 0, 33.6, 9.4, 3.4, 37.4, J.mat("#7a4a3a", 2.0))
	k.b(-5.0, 2.6, 35.6, 5.0, 3.0, 36.0, J.mat("#a05a3a", 2.0))
	# the other room holds dolls (see _corridor) or the guards' desk
	k.l([30.0, 2.8, 34.0], [0.45, 0.5, 0.55] if n % 2 == 0 else [0.25, 0.55, 0.7], 8.0)
	if n % 2:
		k.b(25.0, 0, 35.4, 34.6, 0.95, 36.2, steel)
		k.b(25.0, 1.3, 36.6, 34.6, 3.0, 37.0, J.mat("#202428", 23.0))

	# walls between the shops. The last one is open to the corner hall
	for i in 7:
		var x := -42.0 + i * 12
		k.b(x - 0.2, 0, 9, x + 0.2, TOP, 25.6, cream if i % 2 else J.mat("#e6c8d4", 7.0))
	k.wall(false, 9, 25.6, 41.8, 42.2, 0, 5.4, cream, [[17.25, 5.25, 0.0, 4.6]])
	k.wall(false, 9, 25.6, 41.8, 42.2, 5.4, TOP, cream, [[17.25, 5.25, UP, 10.4]])
	for x in [-42.0, 42.0]: # and the corridors have doors to both corners
		k.wall(false, 25.6, 39, x - 0.2, x + 0.2, 0, 5.4, block, [[28.5, 1.1, 0.0, 2.6]])
		k.wall(false, 25.6, 39, x - 0.2, x + 0.2, 5.4, TOP, block, [[28.5, 1.1, UP, 8.6]] if x > 0 else [])
	k.b(30.2, 4.6, 9, 41.8, 5.4, 25.6, ceil_)
	k.b(30.2, 10.6, 9, 41.8, TOP, 25.6, ceil_)
	k.b(35.5, 4.52, 11.0, 36.5, 4.61, 23.0, lamp, 1)
	k.b(35.5, 10.52, 11.0, 36.5, 10.61, 23.0, lamp, 1)
	k.l([36.0, 4.0, 17.0], [1.4, 1.2, 1.1], 13.0)
	k.l([36.0, 10.0, 17.0], [1.4, 1.2, 1.1], 13.0)
	for x in [-27.0, -15.0, 21.0, 33.0, 37.95]:
		k.b(x - 0.35, 0, 4.6, x + 0.35, 5.4, 5.3, brass)
		k.b(x - 0.35, UP, 4.6, x + 0.35, TOP, 5.3, brass)
	for q in [[-37.5, 11.9], [18.1, 37.5]]:
		k.b(q[0], UP, 4.5, q[1], UP + 0.85, 4.62, steel)
	for x in [-34.0, -22.0, 4.6, 27.0]: # plants to hide behind
		k.b(x - 0.9, 0, 6.2, x + 0.9, 0.7, 7.6, pot)

	# the passage from the ring to the corridor, with telephones and machines
	k.b(-6, 4.6, 9.4, 6, 5.4, 25.6, ceil_)
	k.b(-5.8, 0, 12.0, -4.9, 2.0, 15.6, J.mat("#c8302c", 2.0))
	k.b(4.9, 0, 17.0, 5.8, 1.9, 22.0, J.mat("#d8d0c0", 12.0))
	k.b(-1.0, 0, 12.4, 1.0, 0.7, 14.4, pot)
	k.b(-0.5, 4.52, 11.0, 0.5, 4.61, 16.0, lamp, 1)
	k.l([0.0, 4.2, 12.6], [1.0, 0.85, 0.7], 8.5)
	k.l([0.0, 4.2, 20.6], [0.8, 0.8, 0.7], 8.0)
	for x in [-32.0, -11.0, 11.0, 32.0]:
		k.l([x, 10.8, 5.6], [1.6, 1.4, 1.65], 16.0)
	for h in shops(n):
		_shop(k, h)
	_goods(k, n)
	for q in [[33.0, 0.0, 32.0], [0.0, 0.0, 32.4], [-24.6, UP, 32.4], [-20.0, 0.0, 28.0], [20.0, UP, 28.0], [38.0, 0.0, 28.0]]:
		k.lairs.append(k._at(q))
	for q in SPEAKERS:
		k.speakers.append(k._at(q))

	# escalators, and a way up for those in a hurry. These stand in the court, where nothing is moved
	k.wide = 0.0
	for i in 12:
		for x in [12.0, 15.4]:
			k.b(x, 0, 26.7 + i * 0.9, x + 2.6, 0.5 * (i + 1), 27.6 + i * 0.9, steel)
	k.pad([-31.5, 0.0, 31.5], [-31.5, UP, 39.8])


# the halls in the corners: 28 metres square and two floors high, with a balcony over the entrance and a stair
static func _corner(k, n: int) -> void:
	var cream = J.mat("#e8dccf", 19.0)
	var steel = J.mat("#8f98a0", 5.0)
	k.b(42, -1, 42, 70, 0, 70, [J.mat("#d8c4d0", 13.0), J.mat("#d8a868", 3.0), J.mat("#9a9a98", 19.0), J.mat("#5a1a38", 17.0)][n])
	k.b(70, 0, 42, 71, TOP, 71, cream)
	k.b(42, 0, 70, 70, TOP, 71, cream)
	k.b(42.2, 5.4, 42.2, 48, UP, 70, J.mat("#7a3a6a", 8.0))
	k.b(47.9, UP, 42.2, 48, UP + 0.85, 64.0, steel)
	k.b(47.9, UP, 67.6, 48, UP + 0.85, 70, steel)
	for i in 12:
		k.b(48 + (11 - i) * 0.9, 0, 64.0, 48.9 + (11 - i) * 0.9, 0.5 * (i + 1), 67.6, steel)
	for z in [50.0, 60.0]:
		k.b(47.2, 0, z - 0.4, 48.0, 5.4, z + 0.4, J.mat("#c89a4a", 2.0))
	var on: float = [1.2, 0.55, 0.75, 0.22][n]
	for q in [[53.0, 10.2, 49.0], [64.0, 10.2, 49.0], [58.0, 10.2, 62.0]]:
		k.l(q, [1.7 * on, 1.45 * on, 1.4 * on], 17.0)
	k.l([45.0, 4.2, 56.0], [1.0 * on, 0.8 * on, 0.9 * on], 12.0)
	k.i("w4" if n == 2 else "h50", [45.0, UP, 68.0])
	k.i(["w7", "s50", "w5", "w3"][n], [66.6, 0.0, 66.8])
	k.i("s50", [45.0, 0.0, 66.0])
	k.s(45.0, UP, 46.0)
	k.s(63.0, 0.0, 67.5)
	k.lairs.append(k._at([68.0, 0.0, 68.4]))
	match n:
		0: # the department store
			var clothes = J.mat("#c0a0b0", 24.0)
			var plum = J.mat("#7a3a6a", 8.0)
			for z in [45.0, 48.6, 52.2, 55.8, 59.4]:
				k.b(51.0, 0, z, 55.6, 1.5, z + 0.8, clothes)
			for z in [46.0, 51.0, 56.0]:
				k.b(58.6, 0, z, 62.6, 1.1, z + 1.0, plum)
				k.b(65.6, 0, z, 67.6, 1.9, z + 3.0, J.mat("#c8a070", 22.0))
			k.b(43.0, UP, 54.0, 43.8, UP + 1.5, 60.0, clothes)
		1: # the rink
			var wall = J.mat("#e04a8a", 12.0)
			for q in [[51.0, 45.0, 57.6, 45.3], [60.6, 45.0, 67.4, 45.3], [51.0, 60.7, 57.6, 61.0], [60.6, 60.7, 67.4, 61.0], [51.0, 45.3, 51.3, 51.4], [51.0, 54.4, 51.3, 60.7], [67.1, 45.3, 67.4, 51.4], [67.1, 54.4, 67.4, 60.7]]:
				k.b(q[0], 0, q[1], q[2], 0.9, q[3], wall)
			k.b(43.0, 0, 46.0, 43.8, 1.1, 53.0, J.mat("#5a3a9a", 12.0)) # skates to hire
			for q in [[55.0, 49.0, PINK], [63.5, 49.0, TEAL], [59.0, 57.5, VIOLET]]:
				k.l([q[0], 5.6, q[1]], [q[2][0] * 1.7, q[2][1] * 1.7, q[2][2] * 1.7], 13.0)
			k.i("w6", [59.0, 0.0, 53.0])
		2: # shelves up to the ceiling: a maze
			var goods = J.mat("#d89038", 22.0)
			for i in 4:
				var x := 51.6 + i * 4.5
				for q in [[43.6, 48.4], [51.0, 56.4], [59.0, 62.4]] if i % 2 else [[45.6, 52.0], [54.6, 60.4]]:
					k.b(x, 0, q[0], x + 1.2, 7.6, q[1], goods)
			for q in [[54.0, 57.4], [58.4, 46.0], [62.9, 53.4], [66.9, 60.0]]:
				k.b(q[0], 0, q[1], q[0] + 1.5, 1.3, q[1] + 1.5, J.mat("#a87a4a", 3.0))
			k.i("w2", [59.0, 0.0, 53.4])
		3: # the cinema: rows of seats that step down towards the screen
			var red = J.mat("#7a1a2a", 8.0)
			for i in 6:
				k.b(50.6 + i * 2.6, 0, 45.4, 53.2 + i * 2.6, 0.4 * (5 - i) + 0.01, 60.6, J.mat("#3a2438", 8.0))
				for q in [[46.0, 51.6], [54.4, 60.0]]:
					k.b(51.0 + i * 2.6, 0.4 * (5 - i), q[0], 51.7 + i * 2.6, 0.4 * (5 - i) + 0.75, q[1], red)
			k.l([67.0, 4.8, 53.0], [0.6, 0.85, 1.4], 17.0)
			k.i("w7", [67.6, 0.0, 53.0])


static func _ride(k) -> void:
	k.drum(0.0, 0.0, 5.0, 0, 0.4)
	k.drum(0.0, 0.0, 1.0, 0.4, 4.4)
	for i in 6:
		var a := i * TAU / 6 + 0.3
		k.body(cos(a) * 3.4 - 0.35, 0.4, sin(a) * 3.4 - 0.35, cos(a) * 3.4 + 0.35, 1.9, sin(a) * 3.4 + 0.35)
	k.l([0.0, 3.6, 3.0], [1.3, 1.0, 0.6], 9.0)
	k.l([0.0, 3.6, -3.0], [1.3, 1.0, 0.6], 9.0)


# ---------- the shops ----------

# the shops of one side. The last place on each floor is the way into the corner instead
static func shops(n: int) -> Array:
	var all := []
	for i in SHOPS.size():
		var h: Array = SHOPS[i]
		if h[0] != (1 if n < 2 else -1) or h[2] == 6:
			continue
		if n % 2 == 0:
			all.append([1, h[1], h[2], h[3], h[4], h[5], h[6], h[7]])
		else:
			var q: Array = OTHERS[i]
			var l: Array = LOOKS[q[1]]
			all.append([1, h[1], h[2], q[0], q[1], [PINK, TEAL, GOLD, VIOLET, LIME, SKY, RED][(i * 3 + n) % 7], [l[0], l[1]], l[2]])
	return all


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
static func _goods(k, side: int) -> void:
	var n := side * 5
	for h in shops(side):
		var what: String = ["w4", "w3", "h50", "w5", "w2", "s50", "w7", "w6", "w4", "s50", "w5", "h50", "w3", "s50"][n % 14]
		var at: Array = FREE[h[4]]
		n += 1
		k.i(what, [-36.0 + h[2] * 12 + at[0], h[1] * UP, 9 + at[1]])
		k.i("a" + what[1] if what[0] == "w" else "s5", [-36.0 + h[2] * 12 + 3.0, h[1] * UP, 24.2]) # near the back door
	k.i(["w4", "w7", "w6", "w5"][side], [36.0, UP, 17.0])
	k.i("s50", [-24.6, UP, 32.2])
	k.i("h50", [2.0, 0.0, 35.0])
	k.i("s100" if side == 0 else ("h100" if side == 2 else "w6"), [33.0, 0.0, 33.6])
	k.i("a" + str(4 + side), [24.0, UP, 28.0])
	for i in 3:
		k.i("h25", [-2.6 + i * 2.6, UP, 7.0])
		k.i("s5", [22.0 + i * 1.6, UP, 7.0])
		k.i("h25", [-10.0 - i * 1.7, 0.0, 28.0])
		k.i("s5", [30.0, UP, 27.0 + i])
	for q in [[-36.0, 0.0, 11.2], [-12.0, 0.0, 11.2], [12.0, 0.0, 11.2], [36.0, 0.0, 12.0], [-24.0, UP, 11.2], [0.0, UP, 11.2], [24.0, UP, 11.2], [33.0, 0.0, 28.0]]:
		k.s(q[0], q[1], q[2])


# ---------- what cannot be swum through but seen through ----------

static func _panes(m: MB) -> void:
	for n in 4:
		m.turn = n
		m.wide = OUT
		for h in shops(n):
			if h[4] in ["arcade", "candy", "gym", "music"]:
				continue
			var c: float = -36.0 + h[2] * 12
			var y: float = h[1] * UP
			for u in [-3.8, 3.8]:
				m.fin([[c + u - 1.4, y + 0.5, 9.2], [c + u + 1.4, y + 0.5, 9.2], [c + u + 1.4, y + 3.3, 9.2], [c + u - 1.4, y + 3.3, 9.2]], J.hex("#a8d8e8"))
	m.turn = 0
	m.wide = 0.0
	for i in 6: # the skylight
		var x := -37.5 + i * 12.5
		m.fin([[x, TOP + 0.4, -37.5], [x, TOP + 0.4, 37.5], [x + 12.5, TOP + 0.4, 37.5], [x + 12.5, TOP + 0.4, -37.5]], J.hex("#5a70b8"))


# ---------- things ----------

static func _things(m: MB, n: int) -> void:
	m.turn = n
	m.wide = OUT
	for h in shops(n):
		_front(m, h)
	_corridor(m, n)
	for x in [-34.0, -22.0, 4.6, 27.0]:
		_palm(m, [x, 0.7, 6.9], 3.6)
	_palm(m, [0.0, 0.7, 13.4], 3.2)
	# telephones and machines in the passage
	for i in 4:
		var z: float = 12.5 + i * 0.9
		m.box([-4.92, 0.9, z - 0.25], [-4.7, 1.7, z + 0.25], J.hex("#2a3038"))
		m.cone([-4.62, 1.55, z - 0.16], [-4.62, 1.0, z - 0.16], 0.05, 0.05, J.INK, 6)
		m.box([-4.7, 1.45, z - 0.05], [-4.68, 1.6, z + 0.2], [0.6, 0.9, 0.8], 0.5)
	for i in 3:
		var z: float = 17.9 + i * 1.6
		m.box([4.84, 0.2, z - 0.66], [4.9, 1.85, z + 0.66], [[0.9, 0.2, 0.2], [0.2, 0.4, 0.9], [0.95, 0.7, 0.2]][i], 0.4)
		m.box([4.8, 1.0, z - 0.5], [4.85, 1.6, z + 0.25], [1.0, 0.95, 0.85], 0.8)
	Neon.sign(m, "REST ROOMS", [0.0, 5.0, 8.9], [-1, 0, 0], 0.4, TEAL)
	Neon.sign(m, "EXIT", [0.0, 3.5, 25.5], [-1, 0, 0], 0.5, RED)
	Neon.sign(m, CORNERS[n], [36.0, 5.0, 8.8], [-1, 0, 0], 0.8, [GOLD, VIOLET, LIME, RED][n], 10.4, [0.05, 0.03, 0.08])
	Neon.sign(m, CORNERS[n], [36.0, 10.9, 8.8], [-1, 0, 0], 0.8, [GOLD, VIOLET, LIME, RED][n], 10.4)
	m.wide = 0.0
	# sides of the escalators with their moving rails
	for x in [11.95, 14.65, 15.35, 18.05]:
		m.fin([[x, 0.0, 26.7], [x, 0.95, 26.7], [x, 6.95, 37.5], [x, 6.0, 37.5]], J.hex("#9fb4bc"))
		m.cone([x, 0.95, 26.7], [x, 6.95, 37.5], 0.07, 0.07, J.INK, 6)
		m.cone([x, 0.5, 26.7], [x, 6.5, 37.5], 0.03, 0.03, [PINK, TEAL][n % 2], 5, 1.0)
	for i in 2:
		_stall(m, 8.25 if i else -8.25, STALLS[n * 2 + i], n + i)
	for q in TABLES:
		_table(m, q[0], q[1])
	_palm(m, [26.4, 0.0, 26.4], 6.4)
	_palm(m, [31.6, 0.0, 24.0], 5.2)
	_palm(m, [-20.0, 0.0, 30.8], 5.6)
	for q in SPEAKERS: # round grilles that hang from the ceiling
		_speaker(m, [q[0], q[1], q[2] + (OUT if q[2] > 4 else 0.0)])
	match n:
		0: _store(m)
		1: _disco(m)
		2: _hardware(m)
		3: _pictures(m)


# a loudspeaker on a short rod. Its place is the middle of the grille
static func _speaker(m: MB, p: Array) -> void:
	m.cone([p[0], p[1] + 0.12, p[2]], [p[0], p[1] + 0.45, p[2]], 0.03, 0.03, J.INK, 5)
	m.cone([p[0], p[1] - 0.12, p[2]], [p[0], p[1] + 0.12, p[2]], 0.42, 0.24, J.hex("#e8e0d0"), 16)
	for i in 3:
		J.torus(m, [p[0], p[1] - 0.13, p[2]], 0.1 + i * 0.12, 0.02, J.hex("#5a5650"), [0.0, 1.0, 0.0])


# an open kitchen between two counters
static func _stall(m: MB, x: float, q: Array, i: int) -> void:
	for s in [-1.0, 1.0]:
		var z := 15.7 if s < 0 else 19.9
		Neon.sign(m, q[0], [x, 4.3, z], [s, 0, 0], 0.9, q[1], 6.4, [0.05, 0.03, 0.08])
		for j in 6: # a striped awning
			var a := x - 3.6 + j * 1.2
			m.fin([[a, 3.5, z], [a + 1.2, 3.5, z], [a + 1.2, 3.0, z + s * 0.9], [a, 3.0, z + s * 0.9]], q[1] if j % 2 == 0 else J.WHITE, null, 0.12)
	for j in 5: # the menu and what lies on the counter
		var a := x - 2.9 + j * 1.2
		m.box([a, 1.8, 17.84], [a + 1.0, 3.1, 17.88], [[1.0, 0.85, 0.5], [1.0, 0.7, 0.6], [0.8, 0.95, 0.7]][(i + j) % 3], 0.75)
		m.ball([a + 0.4, 1.2, 16.35], [0.2, 0.12, 0.2], [[0.9, 0.5, 0.2], [0.8, 0.25, 0.2], [0.95, 0.85, 0.4]][(i + j) % 3], 5, 8)


# what stands in the middle belongs to no side
static func _middle(m: MB) -> void:
	_carousel(m)
	_stands(m)
	for i in 8: # shapes that hang over the court, because it is 1986
		var a := i * TAU / 8 + 0.4
		var x := cos(a) * (12.0 + 7.0 * (i % 2))
		var z := sin(a) * (12.0 + 7.0 * (i % 2))
		var c: Array = [PINK, TEAL, GOLD, VIOLET][i % 4]
		var y := 9.0 + 0.7 * (i % 3)
		m.cone([x, TOP, z], [x, y + 1.3, z], 0.012, 0.012, J.WHITE, 3)
		var p := []
		var n: int = [3, 4, 20][i % 3]
		for j in n:
			var b := j * TAU / n + PI / 2
			p.append([x + cos(b) * 1.5 * cos(a), y + sin(b) * 1.5, z + cos(b) * 1.5 * sin(a)])
		for j in n:
			m.cone(p[j], p[(j + 1) % n], 0.08, 0.08, c, 5, 1.0)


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
static func _corridor(m: MB, n: int) -> void:
	for y in [2.95, 8.95]:
		for z in [26.3, 26.65]:
			m.cone([-41.8, y, z], [41.8, y, z], 0.09, 0.09, J.hex("#8a4a34") if z < 26.5 else J.hex("#6a7a80"), 6)
	for x in [-30.0, -12.0, 17.0, 36.0]:
		m.box([x - 0.5, 0.3, 29.91], [x + 0.5, 1.9, 29.97], J.hex("#5a5e58")) # fuse boxes
		m.box([x - 0.12, 1.2, 29.87], [x + 0.12, 1.5, 29.93], [1.0, 0.8, 0.2], 0.25)
	if n % 2 == 0: # the store room full of dolls. They all look at the door
		for i in 11:
			var x := 25.2 + (i % 5) * 2.3 + 0.4 * sin(i * 3.0)
			var z := 36.2 - (i / 5) * 1.3
			if absf(x - 30) < 1.2 and z < 35:
				continue
			_doll(m, [x, 0.0, z], J.hex("#8a8884") if i != 7 else J.hex("#a02a2a"), 1.0, [0.62, 0.6, 0.58])
	# valves on the boilers and a fire behind bars
	for x in [-7.2, 7.2]:
		J.torus(m, [x, 1.9, 33.5], 0.34, 0.05, RED, [0.0, 0.0, 1.0])
		for i in 5:
			m.box([x - 0.7 + i * 0.3, 0.35, 33.54], [x - 0.54 + i * 0.3, 0.95, 33.58], [1.0, 0.42, 0.08], 1.0)
		m.cone([x, 3.4, 35.5], [x, 5.0, 35.5], 0.5, 0.5, J.hex("#5a4038"), 12)
	# writing on the wall
	Neon.sign(m, "STAFF ONLY", [-20.0, 2.0, 29.95], [-1, 0, 0], 0.32, [0.55, 0.12, 0.1])
	Neon.sign(m, "IT IS STILL OPEN", [14.0, 8.0, 29.95], [-1, 0, 0], 0.4, [0.35, 0.05, 0.05])


static func _carousel(m: MB) -> void:
	var x := 0.0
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


# ---------- the corner halls ----------

# dolls on a platform, scent on the counters, and lamps
static func _store(m: MB) -> void:
	for i in 6:
		_doll(m, [51.6 + i * 1.3, 0.0, 43.4], [PINK, GOLD, SKY, VIOLET, RED, LIME][i], -1.0)
	for z in [46.5, 51.5, 56.5]:
		for i in 7:
			m.cone([58.9 + i * 0.56, 1.1, z], [58.9 + i * 0.56, 1.3, z], 0.09, 0.07, [PINK, GOLD, TEAL, VIOLET][i % 4], 7, 0.3)
			m.ball([58.9 + i * 0.56, 1.36, z], 0.05, GOLD, 4, 6)
	for q in [[53.0, 49.0], [64.0, 49.0], [58.0, 62.0]]:
		m.box([q[0] - 0.9, TOP - 0.1, q[1] - 0.9], [q[0] + 0.9, TOP - 0.01, q[1] + 0.9], [0.95, 0.9, 1.0], 0.95)
		for r in [1.5, 1.9]:
			J.torus(m, [q[0], TOP - 0.5, q[1]], r, 0.05, (GOLD if r < 1.7 else PINK) + [1.0], [0.0, 1.0, 0.0])
	Neon.sign(m, "BARRACUDA", [69.8, 8.6, 56.0], [0, 0, 1], 2.0, GOLD)


static func _hardware(m: MB) -> void:
	Neon.sign(m, "AISLE FOUR", [69.8, 9.2, 56.0], [0, 0, 1], 1.4, LIME)
	for q in [[53.0, 49.0], [64.0, 49.0], [58.0, 62.0]]:
		m.cone([q[0], TOP, q[1]], [q[0], 9.8, q[1]], 0.02, 0.02, J.INK, 4)
		m.cone([q[0], 9.4, q[1]], [q[0], 9.9, q[1]], 0.7, 0.15, J.hex("#4a5a52"), 14)
		m.ball([q[0], 9.4, q[1]], 0.24, [1.0, 0.95, 0.8], 6, 9, 1.0)


# the ball over the rink, and lines on its floor
static func _disco(m: MB) -> void:
	var at := Vector3(59.2, 8.2, 53)
	m.cone([at.x, TOP, at.z], [at.x, 9.6, at.z], 0.03, 0.03, J.INK, 5)
	for i in 12:
		for j in 24:
			var a := (i + 0.5) * PI / 12
			var b := j * TAU / 24
			var d := Vector3(sin(a) * cos(b), cos(a), sin(a) * sin(b))
			var u := d.cross(Vector3.UP).normalized() * 0.17 * sin(a)
			var w := d.cross(u).normalized() * 0.16
			var p := at + d * 1.4
			var q := []
			for t in [-u - w, u - w, u + w, -u + w]:
				var z: Vector3 = p + t
				q.append([z.x, z.y, z.z])
			m.fin(q, [[0.95, 0.95, 1.0], PINK, TEAL, [0.8, 0.8, 0.9], GOLD][(i * 7 + j * 3) % 5], null, 0.55 if (i + j) % 3 == 0 else 0.1)
	J.torus(m, [at.x, 0.02, at.z], 3.0, 0.05, PINK + [0.9], [0.0, 1.0, 0.0])
	J.torus(m, [at.x, 0.02, at.z], 5.5, 0.05, TEAL + [0.9], [0.0, 1.0, 0.0])
	Neon.sign(m, "ROLLER REEF", [69.8, 8.6, 54.0], [0, 0, 1], 1.8, VIOLET)


# what is on tonight: a fin in the moonlight
static func _pictures(m: MB) -> void:
	var at := func(u: float, y: float, near: float) -> Array: return [69.9 - near, y, 53.0 + u]
	m.fin([at.call(-8.4, 1.4, 0.0), at.call(8.4, 1.4, 0.0), at.call(8.4, 9.4, 0.0), at.call(-8.4, 9.4, 0.0)], [0.1, 0.16, 0.42], null, 0.9)
	m.fin([at.call(-8.4, 1.4, 0.03), at.call(8.4, 1.4, 0.03), at.call(8.4, 4.0, 0.03), at.call(-8.4, 4.0, 0.03)], [0.03, 0.09, 0.2], null, 0.9)
	var moon := []
	for i in 22:
		moon.append(at.call(4.2 + cos(i * TAU / 22) * 1.3, 7.2 + sin(i * TAU / 22) * 1.3, 0.05))
	m.fin(moon, [1.0, 0.96, 0.8], null, 1.0)
	m.fin([at.call(-3.0, 3.6, 0.08), at.call(1.2, 3.6, 0.08), at.call(0.7, 5.2, 0.08), at.call(1.4, 6.6, 0.08), at.call(-0.7, 5.8, 0.08)], [0.01, 0.02, 0.05], null, 0.6)
	for i in 5:
		m.fin([at.call(2.4 + i * 0.4, 3.6 - i * 0.44, 0.07), at.call(6.2 - i * 0.5, 3.6 - i * 0.44, 0.07), at.call(6.0 - i * 0.5, 3.48 - i * 0.44, 0.07), at.call(2.6 + i * 0.4, 3.48 - i * 0.44, 0.07)], [0.8, 0.8, 0.7], null, 0.8)
