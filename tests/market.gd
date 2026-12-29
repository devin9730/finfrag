# The stock market: many exchanges over many days, to see that nobody gets rich by doing nothing clever, that saving
# and loading changes nothing, and that no doubloon appears or disappears in a deal.
extends Node

const NOW := 1.7e9
var bad := 0


func check(what: String, ok: bool, more = "") -> void:
	bad += 0 if ok else 1
	print("  ok  " if ok else "  WRONG  ", what, "  ", more)


func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	var m := Market.new()
	m.catch_up(NOW)
	check("a week to look back on", m.last_hour[0].size() == 120 and m.last_day[0].size() == 288 and m.last_week[0].size() == 168, "%d ms" % (Time.get_ticks_msec() - t0))
	check("news", m.news.size() > 5, m.news.slice(0, 3).map(func(q): return q[2]))

	# the same path after saving and loading, in one go or bit by bit
	var a := Market.new()
	a.unpack(JSON.parse_string(JSON.stringify(m.pack())))
	var b := Market.new()
	b.unpack(JSON.parse_string(JSON.stringify(m.pack())))
	a.catch_up(NOW + 7200)
	for i in 240:
		b.catch_up(NOW + (i + 1) * 30)
		if i == 100:
			var c := Market.new()
			c.unpack(JSON.parse_string(JSON.stringify(b.pack())))
			b = c
	var off := 0.0
	for i in 8:
		off = maxf(off, absf(a.price(i) / b.price(i) - 1))
	check("loading again changes nothing", off < 1e-6 and a.news.size() == b.news.size(), off)
	var was := a.price(3)
	a.catch_up(NOW)
	check("a clock turned back changes nothing", a.price(3) == was)

	# dealing
	var s := AquaSim.new()
	s.market = m
	s.coins = 1000
	check("cannot buy more than you can pay", s.trade(0, 501) == 0 and s.trade(2, 100) == 0 and s.coins == 1000)
	check("cannot sell what you do not have", s.trade(0, -1) == 0 and s.trade(0, 0) == 0)
	var p := m.price(0)
	s.trade(0, 10)
	check("buying costs the price and the fee", absf(s.coins - (1000 - 10 * p * 1.01)) < 1e-6 and m.have(0) == 10)
	s.trade(0, -4)
	check("selling part keeps the rest", m.have(0) == 6 and absf(m.paid.KRIL - 6 * p * 1.01) < 1e-6)
	s.trade(0, -6)
	check("there and back costs two fees", absf(s.coins - (1000 - 10 * p * 0.02)) < 1e-6 and m.shares.is_empty(), 1000 - s.coins)
	s.coins = 1e6
	check("no more than 500 of one", m.most(7, s.coins) == 500 and s.trade(7, 500) < 0 and m.most(7, s.coins) == 0)
	s.trade(1, 100)
	s.at = NOW
	var money := s.coins
	s.catch_up(NOW + 86400)
	check("dividends are paid", s.coins > money and s.coins - money < 200 * 1.6, s.coins - money)
	var again := AquaSim.new()
	again._unpack(JSON.parse_string(JSON.stringify(s.pack())))
	check("shares are saved with the tank", again.market.shares == {"BLOB": 500, "WAVE": 100} and absf(again.coins - s.coins) < 1e-3 and absf(again.market.worth() - s.market.worth()) < 0.01)
	var old := AquaSim.new()
	old._unpack({"fish": [], "coins": 5})
	old.catch_up(NOW)
	check("an aquarium from before gets an exchange", old.coins == 5 and old.market.last_day[0].size() == 288)

	# what a day brings: holding, and jumping on every headline for an hour
	var hold := []
	var up := []
	for i in 8:
		hold.append([])
	var read := []
	for n in 14:
		var q := Market.new()
		q.catch_up(NOW)
		for d in 6:
			var start := range(8).map(func(i): return q.price(i))
			var open := {}
			for t in 288:
				q.headlines.clear()
				q.catch_up(NOW + d * 86400 + (t + 1) * 300)
				for k in open.keys():
					if open[k][1] <= t:
						read.append(q.price(k) * 0.99 / (open[k][0] * 1.01) - 1)
						open.erase(k)
				for l in q.headlines:
					var i := Market.find(l[0])
					if l[1] in Market.FIRMS[i].good and not open.has(i):
						open[i] = [q.price(i), t + 6]
			for i in 8:
				hold[i].append(q.price(i) / start[i] - 1)
	for i in 8:
		var h: Array = hold[i]
		var mean: float = h.reduce(func(x, y): return x + y) / h.size()
		var far: float = h.reduce(func(x, y): return x + absf(y), 0.0) / h.size()
		print("      ", Market.FIRMS[i].id, " a day: mean ", Exchange.per_cent(mean), " typical move ", Exchange.per_cent(far), " worst ", Exchange.per_cent(h.min()), " best ", Exchange.per_cent(h.max()))
		up.append(mean)
	var gain: float = read.reduce(func(x, y): return x + y, 0.0) / maxi(1, read.size())
	print("      buying good news and selling half an hour later: ", Exchange.per_cent(gain), " each, right ", roundi(100.0 * read.filter(func(v): return v > 0).size() / read.size()), "% of ", read.size())
	print("wrong: ", bad, " ms ", Time.get_ticks_msec() - t0)
