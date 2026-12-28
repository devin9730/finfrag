# Converted from the original Finfrag builders by a program and checked against them number by number.
class_name ArenaTheFishrooms
extends RefCounted


static func build_the_fishrooms(k):
	var WP7 = J.mat("#b9d3bb", 7.0)
	var CP = J.mat("#4f7f86", 8.0)
	var CT = J.mat("#d8dccb", 9.0)
	var LG = J.mat("#fff6d2", 6.0)
	var FL = J.mat("#fff1c4", 10.0)
	var TK = J.mat("#ffffff", 11.0)
	var RM = J.mat("#54626a", 2.0)
	var TL = J.mat("#7fc3bd", 1.0)
	var PT = J.mat("#a8c4b4", 7.0)
	var GR = J.mat("#8a999d", 5.0)
	var BX = J.mat("#b08a58", 3.0)
	var H = 4.4
	var S = 11.0
	var E = 33.0
	var sd = [90210.0]
	var f_1 = func(_p2=null, _p3=null, _p4=null):
		sd[0] = fmod((sd[0] * 16807.0), 2147483647.0)
		return (sd[0] / 2147483647.0)
	var r = f_1
	var f_5 = func(i=null, _p6=null, _p7=null):
		return (-27.5 + (S * i))
	var cen = f_5
	var f_8 = func(i_2=null, j=null, _p9=null):
		return (((i_2 == 2.0) or (i_2 == 3.0)) and ((j == 2.0) or (j == 3.0)))
	var hall = f_8
	k.b(((-E) - 1.0), -2.0, ((-E) - 1.0), (-E), H, (E + 1.0), WP7)
	k.b(E, -2.0, ((-E) - 1.0), (E + 1.0), H, (E + 1.0), WP7)
	k.b((-E), -2.0, ((-E) - 1.0), E, H, (-E), WP7)
	k.b((-E), -2.0, E, E, H, (E + 1.0), WP7)
	k.b((-E), H, (-E), E, 13.0, (-S), CT)
	k.b((-E), H, S, E, 13.0, E, CT)
	k.b((-E), H, (-S), (-S), 13.0, S, CT)
	k.b(S, H, (-S), E, 13.0, S, CT)
	k.b((-S), 10.0, (-S), S, 13.0, S, CT)
	k.b((-S), -2.0, (-S), S, 0.0, S, CP)
	var f_10 = func(b=null, v=null, q=null, a=null, c=null, y=null, Y=null, m=null, t=null):
		if t == null:
			t = 0.25
		return (b.call((q - t), y, a, (q + t), Y, c, m) if J.t(v) else b.call(a, y, (q - t), c, Y, (q + t), m))
	var bar = f_10
	var pit = []
	var f_11 = func(b_2=null, X=null, Z=null):
		b_2.call((X - 5.5), -2.0, (Z - 5.5), (X + 5.5), 0.0, (Z - 3.5), CP)
		b_2.call((X - 5.5), -2.0, (Z + 3.5), (X + 5.5), 0.0, (Z + 5.5), CP)
		b_2.call((X - 5.5), -2.0, (Z - 3.5), (X - 3.5), 0.0, (Z + 3.5), CP)
		b_2.call((X + 3.5), -2.0, (Z - 3.5), (X + 5.5), 0.0, (Z + 3.5), CP)
		b_2.call((X - 3.5), -2.0, (Z - 3.5), (X + 3.5), -1.0, (Z + 3.5), TL)
		b_2.call((X - 3.5), -1.0, (Z - 3.5), (X + 3.5), -0.5, (Z - 2.5), TL)
		b_2.call((X - 3.5), -1.0, (Z + 2.5), (X + 3.5), -0.5, (Z + 3.5), TL)
		b_2.call((X - 3.5), -1.0, (Z - 2.5), (X - 2.5), -0.5, (Z + 2.5), TL)
		b_2.call((X + 2.5), -1.0, (Z - 2.5), (X + 3.5), -0.5, (Z + 2.5), TL)
	var low = f_11
	var f_12 = func(x=null, z=null, b_3=null):
		if (x < 0.0):
			sd[0] = 90210.0
		var j_2 = 0.0
		while (j_2 < 3.0):
			var i_3 = 0.0
			while (i_3 < 6.0):
				if J.t(hall.call(i_3, j_2)):
					i_3 += 1.0
					continue
				var X_2 = cen.call(i_3)
				var Z_2 = cen.call(j_2)
				var t_2 = fmod(((i_3 * 3.0) + (j_2 * 5.0)), 7.0)
				if (t_2 == 3.0):
					low.call(b_3, X_2, Z_2)
				else:
					b_3.call((X_2 - 5.5), -2.0, (Z_2 - 5.5), (X_2 + 5.5), 0.0, (Z_2 + 5.5), CP)
				if (t_2 == 0.0):
					for e_13 in [[-3.0, -3.0], [3.0, -3.0], [-3.0, 3.0], [3.0, 3.0]]:
						var u = J.at(e_13, 0)
						var w = J.at(e_13, 1)
						b_3.call(((X_2 + u) - 0.45), 0.0, ((Z_2 + w) - 0.45), ((X_2 + u) + 0.45), H, ((Z_2 + w) + 0.45), PT)
				if (t_2 == 1.0):
					b_3.call((X_2 - 3.6), 0.0, (Z_2 - 2.3), (X_2 + 0.4), 1.2, (Z_2 - 1.9), PT)
					b_3.call((X_2 - 0.4), 0.0, (Z_2 + 1.9), (X_2 + 3.6), 1.2, (Z_2 + 2.3), PT)
				if (t_2 == 2.0):
					b_3.call((X_2 - 2.0), 0.0, (Z_2 + 2.2), (X_2 + 2.0), 0.5, (Z_2 + 3.8), RM)
					b_3.call((X_2 - 1.9), 0.5, (Z_2 + 2.3), (X_2 + 1.9), 2.7, (Z_2 + 3.7), TK)
					b_3.call((X_2 - 2.0), 2.7, (Z_2 + 2.2), (X_2 + 2.0), 2.9, (Z_2 + 3.8), RM)
				if (t_2 == 4.0):
					b_3.call((X_2 + 2.4), 0.0, (Z_2 - 3.8), (X_2 + 3.8), 1.2, (Z_2 - 2.4), BX)
					b_3.call((X_2 + 2.4), 0.0, (Z_2 - 2.4), (X_2 + 3.6), 2.3, (Z_2 - 1.2), BX)
					b_3.call((X_2 - 3.7), 0.0, (Z_2 + 2.5), (X_2 - 2.4), 1.2, (Z_2 + 3.8), BX)
				if (t_2 == 5.0):
					b_3.call((X_2 - 3.9), 0.0, (Z_2 - 1.9), (X_2 - 3.4), H, (Z_2 + 2.6), WP7)
					b_3.call((X_2 - 3.4), 0.0, (Z_2 - 1.9), (X_2 - 0.9), H, (Z_2 - 1.4), WP7)
				if (t_2 == 6.0):
					b_3.call((X_2 + 1.9), 0.0, (Z_2 - 3.6), (X_2 + 3.5), 0.5, (Z_2 + 0.4), RM)
					b_3.call((X_2 + 2.0), 0.5, (Z_2 - 3.5), (X_2 + 3.4), 2.7, (Z_2 + 0.3), TK)
					b_3.call((X_2 + 1.9), 2.7, (Z_2 - 3.6), (X_2 + 3.5), 2.9, (Z_2 + 0.4), RM)
				var bad = (fmod(((i_3 * 7.0) + (j_2 * 3.0)), 9.0) == 4.0)
				b_3.call((X_2 - 1.4), (H - 0.07), (Z_2 - 0.7), (X_2 + 1.4), (H + 0.01), (Z_2 + 0.7), (FL if J.t(bad) else LG), 1.0)
				i_3 += 1.0
			j_2 += 1.0
		var f_14 = func(v_2=null, q_2=null, a_2=null):
			var t_3 = r.call()
			var c_2 = (a_2 + S)
			if (t_3 < 0.12):
				return
			if (t_3 < 0.26):
				bar.call(b_3, v_2, q_2, a_2, c_2, 0.0, 0.8, WP7)
				bar.call(b_3, v_2, q_2, a_2, c_2, 3.1, H, WP7)
				bar.call(b_3, v_2, q_2, a_2, (a_2 + 2.2), 0.8, 3.1, WP7)
				bar.call(b_3, v_2, q_2, (c_2 - 2.2), c_2, 0.8, 3.1, WP7)
				bar.call(b_3, v_2, q_2, (a_2 + 2.2), (c_2 - 2.2), 0.8, 3.1, TK, 0.2)
				bar.call(b_3, v_2, q_2, (a_2 + 2.1), (c_2 - 2.1), 0.72, 0.84, RM, 0.3)
				bar.call(b_3, v_2, q_2, (a_2 + 2.1), (c_2 - 2.1), 3.06, 3.18, RM, 0.3)
				return
			var w_2 = (6.4 if (t_3 < 0.5) else 3.8)
			var o = (((S - w_2) / 2.0) if (t_3 < 0.5) else (((S - w_2) / 2.0) if (t_3 < 0.72) else (1.1 if (t_3 < 0.86) else ((S - w_2) - 1.1))))
			bar.call(b_3, v_2, q_2, a_2, (a_2 + o), 0.0, H, WP7)
			bar.call(b_3, v_2, q_2, ((a_2 + o) + w_2), c_2, 0.0, H, WP7)
			bar.call(b_3, v_2, q_2, (a_2 + o), ((a_2 + o) + w_2), 3.2, H, WP7)
		var edge = f_14
		var j_3 = 0.0
		while (j_3 < 3.0):
			var i_4 = 0.0
			while (i_4 < 5.0):
				if not ((i_4 == 2.0) and (j_3 == 2.0)):
					edge.call(1.0, (-22.0 + (S * i_4)), ((-E) + (S * j_3)))
				i_4 += 1.0
			j_3 += 1.0
		var j_4 = 0.0
		while (j_4 < 2.0):
			var i_5 = 0.0
			while (i_5 < 6.0):
				edge.call(0.0, (-22.0 + (S * j_4)), ((-E) + (S * i_5)))
				i_5 += 1.0
			j_4 += 1.0
		var i_6 = 0.0
		while (i_6 < 3.0):
			if (i_6 != 2.0):
				edge.call(0.0, 0.0, ((-E) + (S * i_6)))
			i_6 += 1.0
		b_3.call((-S), 3.5, (-S), -7.6, 4.0, S, GR)
		b_3.call(-7.6, 3.5, (-S), 7.6, 4.0, -7.6, GR)
		var i_7 = 0.0
		while (i_7 < 8.0):
			b_3.call(-7.6, 0.0, (3.6 - i_7), -5.8, (0.5 * (i_7 + 1.0)), (4.6 - i_7), RM)
			i_7 += 1.0
		b_3.call(-7.6, 3.5, -7.6, -5.8, 4.0, -3.4, GR)
		b_3.call((-S), H, (-S), ((-S) + 0.12), (H + 0.25), S, LG, 1.0)
		b_3.call(-3.0, 9.93, -6.4, 3.0, 10.01, -4.4, LG, 1.0)
	k.sym(f_12)
	k.b(-3.7, 0.0, -3.7, 3.7, 0.6, 3.7, RM)
	k.b(-3.5, 0.6, -3.5, 3.5, 5.4, 3.5, TK)
	k.b(-3.7, 5.4, -3.7, 3.7, 5.8, 3.7, GR)
	k.pad([0.0, 0.0, 6.6], [0.0, 5.8, 1.2], 1.0)
	k.pad([0.0, 0.0, -6.6], [0.0, 5.8, -1.2], 1.0)
	var j_5 = 0.0
	while (j_5 < 6.0):
		var i_8 = 0.0
		while (i_8 < 6.0):
			if J.t(hall.call(i_8, j_5)):
				i_8 += 1.0
				continue
			var I = (i_8 if (j_5 < 3.0) else (5.0 - i_8))
			var J_ = (j_5 if (j_5 < 3.0) else (5.0 - j_5))
			var bad_2 = (fmod(((I * 7.0) + (J_ * 3.0)), 9.0) == 4.0)
			k.l([cen.call(i_8), (H - 0.5), cen.call(j_5)], ([0.42, 0.38, 0.24] if J.t(bad_2) else [1.0, 0.95, 0.72]), 10.5)
			i_8 += 1.0
		j_5 += 1.0
	for e_15 in [-1.0, 1.0]:
		var s = e_15
		k.l([0.0, 9.4, (s * 5.4)], [1.0, 0.95, 0.75], 17.0)
		k.l([(s * 5.2), 2.6, 0.0], [0.2, 0.75, 0.85], 9.0)
		k.l([0.0, 2.6, (s * 5.2)], [0.2, 0.75, 0.85], 9.0)
	var f_16 = func(f=null, i_9=null, j_6=null, x_2=null, z_2=null):
		if x_2 == null:
			x_2 = 0.0
		if z_2 == null:
			z_2 = 0.0
		for e_17 in [1.0, -1.0]:
			var s_2 = e_17
			var I_2 = (i_9 if (s_2 > 0.0) else (5.0 - i_9))
			var J__2 = (j_6 if (s_2 > 0.0) else (5.0 - j_6))
			var p = fmod(((I_2 * 3.0) + (J__2 * 5.0)), 7.0)
			var t_4 = fmod((((i_9 if (s_2 > 0.0) else (5.0 - I_2)) * 3.0) + ((j_6 if (s_2 > 0.0) else (5.0 - J__2)) * 5.0)), 7.0)
			f.call([(cen.call(I_2) + (x_2 * s_2)), (-1.0 if (((t_4 == 3.0) and (absf(x_2) < 2.5)) and (absf(z_2) < 2.5)) else 0.0), (cen.call(J__2) + (z_2 * s_2))])
	var at = f_16
	var f_18 = func(n=null, i_10=null, j_7=null, x_3=null, z_3=null):
		var f_19 = func(p_2=null, _p20=null, _p21=null):
			k.i(n, p_2)
		at.call(f_19, i_10, j_7, x_3, z_3)
	var it = f_18
	k.i("w6", [0.0, 5.8, 0.0])
	k.i("frenzy", [-9.3, 4.0, -9.3])
	k.i("h100", [9.3, 4.0, 9.3])
	k.i("w6", [9.3, 4.0, 0.0])
	k.i("s100", [-9.3, 4.0, 0.0])
	it.call("w2", 1.0, 1.0)
	it.call("w4", 4.0, 1.0)
	it.call("w5", 0.0, 2.0)
	it.call("w7", 2.0, 1.0)
	it.call("w3", 5.0, 0.0)
	it.call("w4", 1.0, 0.0)
	it.call("w2", 5.0, 2.0)
	it.call("w5", 3.0, 0.0)
	it.call("w7", 0.0, 0.0)
	it.call("h50", 0.0, 1.0)
	it.call("s50", 4.0, 0.0)
	it.call("h50", 4.0, 2.0)
	it.call("s50", 1.0, 2.0)
	it.call("s50", 3.0, 1.0, 1.0, -1.0)
	it.call("h50", 2.0, 0.0)
	for e_22 in [[0.0, 0.0], [2.0, 1.0], [4.0, 1.0], [5.0, 1.0], [1.0, 2.0], [3.0, 0.0]]:
		var i_11 = J.at(e_22, 0)
		var j_8 = J.at(e_22, 1)
		it.call("h25", i_11, j_8, -1.4, 1.2)
		it.call("s5", i_11, j_8, 1.4, 1.2)
	it.call("a4", 5.0, 1.0)
	it.call("a6", 3.0, 1.0, -1.2, 0.0)
	it.call("a5", 0.0, 1.0, 1.6, 0.0)
	it.call("a2", 2.0, 0.0, -1.5, 0.0)
	it.call("a7", 4.0, 0.0, -1.5, 0.0)
	it.call("a3", 1.0, 1.0, 1.5, 0.0)
	it.call("a1", 4.0, 2.0, 1.5, 0.0)
	var f_23 = func(i_12=null, j_9=null, x_4=null, z_4=null):
		var f_24 = func(p_3=null, _p25=null, _p26=null):
			k.callv("s", J.cat([p_3]))
		at.call(f_24, i_12, j_9, x_4, z_4)
	var sp = f_23
	sp.call(0.0, 0.0, 0.0, -1.2)
	sp.call(1.0, 0.0, 0.0, -1.2)
	sp.call(3.0, 0.0, 0.0, -1.2)
	sp.call(5.0, 0.0, 0.0, -1.2)
	sp.call(0.0, 2.0, 0.0, -1.2)
	sp.call(2.0, 1.0, 0.0, -1.2)
	sp.call(4.0, 1.0, 0.0, -1.2)
	sp.call(5.0, 2.0, 0.0, -1.2)
	k.menu = [[8.9, 1.75, 9.2], 0.72]
	var f_27 = func(m_2=null, _p28=null, _p29=null):
		var f_30 = func(x_5=null, z_5=null, y_2=null):
			if y_2 == null:
				y_2 = 0.0
			var c_3 = J.hex("#ffc62e")
			for e_31 in [-1.0, 1.0]:
				var s_3 = e_31
				m_2.tri([(x_5 - 0.3), y_2, (z_5 + (s_3 * 0.24))], [(x_5 + 0.3), y_2, (z_5 + (s_3 * 0.24))], [(x_5 + 0.2), (y_2 + 0.8), z_5], c_3, c_3, c_3, 0.12)
				m_2.tri([(x_5 - 0.3), y_2, (z_5 + (s_3 * 0.24))], [(x_5 + 0.2), (y_2 + 0.8), z_5], [(x_5 - 0.2), (y_2 + 0.8), z_5], c_3, c_3, c_3, 0.12)
				m_2.ball([(x_5 - 0.02), (y_2 + 0.36), (z_5 + (s_3 * 0.17))], [0.12, 0.06, 0.02], J.INK, 5.0, 9.0)
				m_2.tri([(x_5 + 0.08), ((y_2 + 0.36) - 0.02), (z_5 + (s_3 * 0.18))], [(x_5 + 0.2), (y_2 + 0.43), (z_5 + (s_3 * 0.155))], [(x_5 + 0.2), (y_2 + 0.28), (z_5 + (s_3 * 0.195))], J.INK)
		var wet = f_30
		var f_32 = func(s_4=null, _p33=null, _p34=null):
			for e_35 in [[0.0, 0.0, 4.6, -4.6], [2.0, 1.0, -4.7, 4.4], [5.0, 1.0, 4.7, -4.5], [3.0, 0.0, -4.6, -4.7], [1.0, 2.0, 4.5, 4.6], [4.0, 2.0, 4.7, 4.7]]:
				var i_13 = J.at(e_35, 0)
				var j_10 = J.at(e_35, 1)
				var x_6 = J.at(e_35, 2)
				var z_6 = J.at(e_35, 3)
				var X_3 = (s_4 * (cen.call(i_13) + x_6))
				var Z_3 = (s_4 * (cen.call(j_10) + z_6))
				J.kelp(m_2, [X_3, 0.0, Z_3], (2.4 + (fmod(i_13, 3.0) * 0.5)))
				if J.t(fmod((i_13 + j_10), 2.0)):
					J.coral(m_2, [(X_3 - (s_4 * 0.7)), 0.0, Z_3], 0.7, J.hex(("#ff8f7d" if J.t(fmod(i_13, 2.0)) else "#8f7bd6")))
			for e_36 in [[1.0, 1.0, 4.2, 0.0], [4.0, 1.0, -4.4, 1.0], [0.0, 2.0, 3.9, -4.2]]:
				var i_14 = J.at(e_36, 0)
				var j_11 = J.at(e_36, 1)
				var x_7 = J.at(e_36, 2)
				var z_7 = J.at(e_36, 3)
				wet.call((s_4 * (cen.call(i_14) + x_7)), (s_4 * (cen.call(j_11) + z_7)))
			for e_37 in [[-10.4, -9.8], [-10.2, 8.8], [10.3, -9.6]]:
				var x_8 = J.at(e_37, 0)
				var z_8 = J.at(e_37, 1)
				J.kelp(m_2, [(s_4 * x_8), 4.0, (s_4 * z_8)], 1.9)
			J.coral(m_2, [(s_4 * -6.2), 0.0, (s_4 * -10.2)], 1.0, J.hex("#ff8f7d"))
		J.both(f_32)
		m_2.box([-1.0, 2.75, -32.98], [1.0, 3.35, -32.86], J.hex("#0d3b2e"))
		var i_15 = 0.0
		while (i_15 < 3.0):
			m_2.fin([[(-0.62 + (i_15 * 0.5)), 2.9, -32.84], [(-0.32 + (i_15 * 0.5)), 3.05, -32.84], [(-0.62 + (i_15 * 0.5)), 3.2, -32.84]], [0.4, 1.0, 0.7], [0.4, 1.0, 0.7], 1.0)
			i_15 += 1.0
	k.deco = f_27
