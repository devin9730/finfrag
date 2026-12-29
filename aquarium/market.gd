# The Fish Exchange: eight companies whose shares are bought and sold for doubloons. Prices move every half minute,
# also while the game is closed. The dice are part of the saved game, so loading it again brings the same prices.
class_name Market
extends RefCounted

const TICK := 30.0 # seconds
const DAY := 2880 # ticks
const WEEK := DAY * 7 # nothing further back is worked out
const FEE := 0.01 # what the broker keeps of every deal
const MOST := 500 # shares of one company that you may own
const PAYDAY := DAY / 4 # dividends come every six hours
const NEWS := 1.0 / 900 # chance per company and tick: about every seven and a half hours each
const TRUTH := 0.72 # how often a headline is right
const PULL := 0.14 / DAY # prices drift slowly back to what a company is worth

# base is what a share is worth, vol how far it moves on a common day, div the share of its price paid out in a day
const FIRMS := [
	{"id": "KRIL", "name": "Krill & Co", "base": 20.0, "vol": 0.07, "div": 0.012, "col": "#ff9d7a", "risk": "Calm",
		"bio": "Snacks. Everybody eats them, some more than once.",
		"good": ["Krill & Co sells a record number of snacks", "Whale orders lunch from Krill & Co. All of it", "Krill & Co opens a shop on every reef"],
		"bad": ["Krill & Co lunch box found with a hook inside", "Whales go on a diet, Krill & Co worries", "Krill & Co workers swim out"]},
	{"id": "WAVE", "name": "Current Power", "base": 60.0, "vol": 0.05, "div": 0.016, "col": "#5fe0c8", "risk": "Very calm",
		"bio": "Electricity from tides and eels. Dull, and pays well.",
		"good": ["Current Power hires forty more eels", "Strong tides forecast, Current Power beams", "Current Power wins the lighthouse contract"],
		"bad": ["Eels demand shorter shifts at Current Power", "Current Power has a flat week. The sea was calm", "Blackout on the reef blamed on Current Power"]},
	{"id": "RAPT", "name": "Rapture Realty", "base": 85.0, "vol": 0.1, "div": 0.008, "col": "#d9a441", "risk": "Steady",
		"bio": "Flats with a sea view on all sides. Slightly damp.",
		"good": ["Rapture Realty sells its last leaking flat", "Hermit crabs queue for Rapture Realty homes", "Rapture Realty finds a dry room"],
		"bad": ["Rapture Realty admits to a small leak", "Hermit crabs move out of Rapture Realty tower", "Rapture Realty lift stuck since spring"]},
	{"id": "ANGL", "name": "Angler Lighting", "base": 45.0, "vol": 0.12, "div": 0.005, "col": "#ffe27a", "risk": "Steady",
		"bio": "Lamps for the deep. Customers rarely come back.",
		"good": ["Angler Lighting lamp named product of the year", "The deep is dark again, Angler Lighting delighted", "Angler Lighting customers finally come back"],
		"bad": ["Angler Lighting asked where its customers went", "Jellyfish glow for free, Angler Lighting falls ill", "Angler Lighting recalls a lamp with teeth"]},
	{"id": "PUFF", "name": "Puffer Airbags", "base": 32.0, "vol": 0.15, "div": 0.0, "col": "#f2c14e", "risk": "Lively",
		"bio": "Safety through sudden growth.",
		"good": ["Puffer Airbags passes crash test, wall does not", "Every torpedo to carry a Puffer airbag", "Puffer Airbags swells after good results"],
		"bad": ["Puffer Airbags go off during the board meeting", "Puffer Airbags pricked by an urchin", "Puffer Airbags results were mostly air"]},
	{"id": "TUNA", "name": "Tuna Records", "base": 26.0, "vol": 0.2, "div": 0.0, "col": "#ff7ac0", "risk": "Lively",
		"bio": "Music with scales. One hit away from fame, as always.",
		"good": ["Tuna Records has the hit of the season", "Humpback signs with Tuna Records for one very long song", "Tuna Records tour sold out in every bay"],
		"bad": ["Tuna Records singer turns out to be a sardine", "New Tuna Records album called flat", "Tuna Records loses its bass"]},
	{"id": "DEEP", "name": "Trench Mining", "base": 14.0, "vol": 0.3, "div": 0.0, "col": "#9aa7ff", "risk": "Risky",
		"bio": "It digs where nobody should. Now and then it finds something.",
		"good": ["Trench Mining strikes gold", "Trench Mining finds a galleon, still full", "Something in the trench stopped growling. Trench Mining digs on"],
		"bad": ["Trench Mining finds a door. It is locked from inside", "Trench Mining shaft floods with even more water", "Trench Mining asked to put it back"]},
	{"id": "BLOB", "name": "Blobcoin", "base": 3.0, "vol": 0.48, "div": 0.0, "col": "#ff8fa8", "risk": "Reckless",
		"bio": "Nobody knows what it is for. That has never stopped anybody.",
		"good": ["Famous blobfish says the word Blobcoin", "Blobcoin now accepted at one kiosk", "Blobcoin goes up because it went up"],
		"bad": ["Blobcoin founder last seen heading for open water", "Someone asks what Blobcoin is for", "Kiosk stops taking Blobcoin"]},
]

var tick := 0 # how many half minutes since 1970 have been worked out
var x := PackedFloat64Array() # logarithm of the price against base
var push := PackedFloat64Array() # what a headline will still do
var shares := {} # id: how many you own
var paid := {} # id: what you gave for them
var last_hour := [] # prices per company: every tick of the last hour,
var last_day := [] # every five minutes of the last day
var last_week := [] # and every hour of the last week
var news: Array = [] # [tick, id, text], the latest first
var dividends := 0.0 # paid out since the screen last looked
var headlines: Array = [] # news since the screen last looked
var earned := 0.0 # made or lost with everything sold so far, dividends included
var rng := RandomNumberGenerator.new()


func _init() -> void:
	rng.randomize()
	for f in FIRMS:
		x.append(rng.randfn() * f.vol * 1.2)
		push.append(0.0)
		last_hour.append([])
		last_day.append([])
		last_week.append([])


static func find(id: String) -> int:
	for i in FIRMS.size():
		if FIRMS[i].id == id:
			return i
	return -1


func price(i: int) -> float:
	return FIRMS[i].base * exp(x[i])


func have(i: int) -> int:
	return shares.get(FIRMS[i].id, 0)


# what all your shares would fetch now, after the broker's part
func worth() -> float:
	var s := 0.0
	for i in FIRMS.size():
		s += have(i) * price(i)
	return s * (1 - FEE)


# how much a price has moved in a day, 0.1 for ten per cent
func moved(i: int) -> float:
	return price(i) / last_day[i][0] - 1 if not last_day[i].is_empty() else 0.0


# all companies together, 1000 when each is worth what it should be
func index() -> float:
	var s := 0.0
	for v in x:
		s += exp(v)
	return 1000 * s / x.size()


# ---------- time ----------

# works out everything up to now, and returns the dividends for that time
func catch_up(now: float) -> float:
	var goal := int(now / TICK)
	if tick == 0: # a new exchange starts with a week behind it, so that there is something to look at
		tick = goal - WEEK
	elif tick - goal > DAY: # the computer's clock was turned back a long way
		tick = goal
	tick = maxi(tick, goal - WEEK)
	var before := dividends
	while tick < goal:
		_step(goal - tick - 1)
	return dividends - before


# left is how many steps are still to come, so that old prices nobody will see are not written down
func _step(left: int) -> void:
	tick += 1
	var sea := rng.randfn() * 0.5 # what moves everybody
	for i in FIRMS.size():
		var vol: float = FIRMS[i].vol
		var v := vol / 53.67 # the square root of the ticks in a day
		# prices that jump up by half and fall by a third stand still, yet would make every owner rich on average. The
		# part with v and _shock takes that away again
		x[i] += -PULL * x[i] - v * v * 0.5 - NEWS * 0.258 * pow(_shock(vol), 2) + v * (sea + 0.866 * rng.randfn())
		if push[i] != 0:
			var p := push[i] * 0.12
			x[i] += p
			push[i] = 0.0 if absf(push[i]) < 0.002 else push[i] - p
		if rng.randf() < NEWS:
			_break_news(i, left)
		x[i] = clampf(x[i], -2.6, 2.6)
		if left < 120:
			_write(last_hour[i], i, 120)
		if tick % 10 == 0 and left < DAY:
			_write(last_day[i], i, 288)
		if tick % 120 == 0:
			_write(last_week[i], i, 168)
	if tick % PAYDAY == 0:
		for i in FIRMS.size():
			dividends += have(i) * price(i) * FIRMS[i].div / 4


# how much a headline moves a company, more or less
static func _shock(vol: float) -> float:
	return 0.04 + vol * 0.45


func _write(to: Array, i: int, most: int) -> void:
	to.append(snappedf(price(i), 0.001))
	if to.size() > most:
		to.pop_front()


# A headline moves the price at once and then for some minutes more. Those who read it first can profit, but now and
# then it was not true, and everything goes the other way
func _break_news(i: int, left: int) -> void:
	var f: Dictionary = FIRMS[i]
	var good := rng.randf() < 0.5
	var size: float = (0.4 + 0.8 * rng.randf()) * _shock(f.vol) * (1 if good else -1)
	var text: String = f.good[rng.randi() % f.good.size()] if good else f.bad[rng.randi() % f.bad.size()]
	x[i] += size * 0.3
	push[i] = size * 0.7 if rng.randf() < TRUTH else -size * 0.6
	news.push_front([tick, f.id, text])
	if news.size() > 40:
		news.pop_back()
	if left < 4:
		headlines.append([f.id, text])


# ---------- dealing ----------

# what n shares cost, or bring when n is below zero, with the broker's part
func total(i: int, n: int) -> float:
	return n * price(i) * (1 + FEE) if n > 0 else -n * price(i) * (1 - FEE)


# how many you could buy with this much money
func most(i: int, money: float) -> int:
	return clampi(floori(money / (price(i) * (1 + FEE)) + 0.000001), 0, MOST - have(i))


# Buys n shares, or sells when n is below zero. Returns what happens to your money: 0 when the deal was not possible
func deal(i: int, n: int, money: float) -> float:
	var id: String = FIRMS[i].id
	if n > 0:
		if n > most(i, money):
			return 0.0
		var cost := total(i, n)
		shares[id] = have(i) + n
		paid[id] = paid.get(id, 0.0) + cost
		return -cost
	n = -n
	if n <= 0 or n > have(i):
		return 0.0
	var gain := total(i, -n)
	var part: float = paid.get(id, 0.0) * n / have(i)
	shares[id] = have(i) - n
	paid[id] = paid.get(id, 0.0) - part
	earned += gain - part
	if shares[id] == 0:
		shares.erase(id)
		paid.erase(id)
	return gain


# ---------- the file ----------

func pack() -> Dictionary:
	# the state of the dice is too long for the numbers of a JSON file
	return {"tick": tick, "dice": str(rng.state), "seed": str(rng.seed), "x": Array(x), "push": Array(push), "shares": shares, "paid": paid, "hour": last_hour, "day": last_day, "week": last_week, "news": news, "earned": earned}


# companies are matched by their place in the list, so new ones go at the end
func unpack(v: Dictionary) -> void:
	tick = int(v.get("tick", 0))
	if v.has("dice"):
		rng.seed = str(v.get("seed", "0")).to_int()
		rng.state = str(v.dice).to_int()
	earned = float(v.get("earned", 0))
	for q in [["x", x], ["push", push]]:
		var a: Array = v.get(q[0], [])
		for i in mini(a.size(), FIRMS.size()):
			if q[0] == "x":
				x[i] = clampf(float(a[i]), -2.6, 2.6)
			else:
				push[i] = clampf(float(a[i]), -1, 1)
	for q in [["hour", last_hour], ["day", last_day], ["week", last_week]]:
		var a: Array = v.get(q[0], [])
		for i in mini(a.size(), FIRMS.size()):
			q[1][i] = Array(a[i]).map(func(p): return maxf(0.001, float(p)))
	for f in FIRMS:
		var n := clampi(int(v.get("shares", {}).get(f.id, 0)), 0, MOST)
		if n > 0:
			shares[f.id] = n
			paid[f.id] = maxf(0, float(v.get("paid", {}).get(f.id, 0)))
	for q in v.get("news", []):
		if find(str(q[1])) >= 0:
			news.append([int(q[0]), str(q[1]), str(q[2])])
