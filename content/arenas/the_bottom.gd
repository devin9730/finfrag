# Converted from the original Finfrag builders by a program and checked against them number by number.
class_name ArenaTheBottom
extends RefCounted


static func build_the_bottom(k):
	var FL = J.mat("#4a4f57", 4.0)
	var RK = "#565b66"
	var RD = "#4c4448"
	k.b(-40.0, -1.0, -40.0, 40.0, 0.0, 40.0, FL)
	for e_1 in [[-24.0, -24.0, 24.0, -22.0], [-24.0, 22.0, 24.0, 24.0], [-24.0, -22.0, -22.0, 22.0], [22.0, -22.0, 24.0, 22.0]]:
		var a = J.at(e_1, 0)
		var b = J.at(e_1, 1)
		var c = J.at(e_1, 2)
		var d = J.at(e_1, 3)
		k.b(a, 0.0, b, c, 60.0, d, null)
	var sd = [7331.0]
	var f_2 = func(_p3=null, _p4=null, _p5=null):
		sd[0] = fmod((sd[0] * 16807.0), 2147483647.0)
		return (sd[0] / 2147483647.0)
	var r = f_2
	k.rough = []
	var T = k.rough
	var f_6 = func(x=null, z=null, rings=null, c_2=null, n=null, cap=null, bot=null):
		if n == null:
			n = 8.0
		if cap == null:
			cap = true
		if bot == null:
			bot = false
		var m = J.mat(c_2, 4.0)
		var f_7 = func(a_8=null, _p9=null, _p10=null):
			var R = J.at(a_8, 0)
			var y = J.at(a_8, 1)
			var lx = J.df(J.at(a_8, 2), 0.0)
			var lz = J.df(J.at(a_8, 3), 0.0)
			var j = J.df(J.at(a_8, 4), 0.24)
			var f_11 = func(_u=null, i=null, _p12=null):
				var a_2 = (((i + (r.call() * 0.5)) / n) * TAU)
				var q = (R * ((1.0 - j) + ((r.call() * j) * 1.7)))
				return [((x + lx) + (cos(a_2) * q)), (y + (((((r.call() - 0.5) * R) * 0.22) * (1.0 if (y > 0.0) else 0.0)) if ((R > 0.0) and (j > 0.05)) else 0.0)), ((z + lz) + (sin(a_2) * q))]
			return J.mapn(n, f_11)
		var P = J.map(rings, f_7)
		var f_13 = func(a_3=null, b_2=null, c_3=null, o=null):
			var u = [(J.at(b_2, 0) - J.at(a_3, 0)), (J.at(b_2, 1) - J.at(a_3, 1)), (J.at(b_2, 2) - J.at(a_3, 2))]
			var w = [(J.at(c_3, 0) - J.at(a_3, 0)), (J.at(c_3, 1) - J.at(a_3, 1)), (J.at(c_3, 2) - J.at(a_3, 2))]
			var N = [((J.at(u, 1) * J.at(w, 2)) - (J.at(u, 2) * J.at(w, 1))), ((J.at(u, 2) * J.at(w, 0)) - (J.at(u, 0) * J.at(w, 2))), ((J.at(u, 0) * J.at(w, 1)) - (J.at(u, 1) * J.at(w, 0)))]
			var g = [((((J.at(a_3, 0) + J.at(b_2, 0)) + J.at(c_3, 0)) / 3.0) - J.at(o, 0)), ((((J.at(a_3, 1) + J.at(b_2, 1)) + J.at(c_3, 1)) / 3.0) - J.at(o, 1)), ((((J.at(a_3, 2) + J.at(b_2, 2)) + J.at(c_3, 2)) / 3.0) - J.at(o, 2))]
			if (J.hyv(N) < 0.000001):
				return
			T.append(([a_3, c_3, b_2, m] if ((((J.at(N, 0) * J.at(g, 0)) + (J.at(N, 1) * J.at(g, 1))) + (J.at(N, 2) * J.at(g, 2))) < 0.0) else [a_3, b_2, c_3, m]))
		var add = f_13
		var i_2 = 0.0
		while (i_2 < (float(P.size()) - 1.0)):
			var A = J.at(rings, i_2)
			var B = J.at(rings, (i_2 + 1.0))
			var o_2 = [(x + ((J.orr(J.at(A, 2), 0.0) + J.orr(J.at(B, 2), 0.0)) / 2.0)), ((J.at(A, 1) + J.at(B, 1)) / 2.0), (z + ((J.orr(J.at(A, 3), 0.0) + J.orr(J.at(B, 3), 0.0)) / 2.0))]
			var j_2 = 0.0
			while (j_2 < n):
				var q_2 = fmod((j_2 + 1.0), n)
				add.call(J.at(J.at(P, i_2), j_2), J.at(J.at(P, i_2), q_2), J.at(J.at(P, (i_2 + 1.0)), q_2), o_2)
				add.call(J.at(J.at(P, i_2), j_2), J.at(J.at(P, (i_2 + 1.0)), q_2), J.at(J.at(P, (i_2 + 1.0)), j_2), o_2)
				j_2 += 1.0
			i_2 += 1.0
		var f_14 = func(R_2=null, p=null, s=null):
			var c_4 = [(x + J.orr(J.at(R_2, 2), 0.0)), J.at(R_2, 1), (z + J.orr(J.at(R_2, 3), 0.0))]
			var j_3 = 0.0
			while (j_3 < n):
				add.call(c_4, J.at(p, j_3), J.at(p, fmod((j_3 + 1.0), n)), [J.at(c_4, 0), (J.at(c_4, 1) - s), J.at(c_4, 2)])
				j_3 += 1.0
		var lid = f_14
		if J.t(cap):
			lid.call(J.at(rings, (float(rings.size()) - 1.0)), J.at(P, (float(P.size()) - 1.0)), 1.0)
		if J.t(bot):
			lid.call(J.at(rings, 0), J.at(P, 0), -1.0)
	var stone = f_6
	var f_15 = func(x_2=null, z_2=null, R_3=null, h=null, solid=null):
		if solid == null:
			solid = 1.0
		var lx_2 = (((r.call() - 0.5) * h) * 0.3)
		var lz_2 = (((r.call() - 0.5) * h) * 0.3)
		stone.call(x_2, z_2, [[(R_3 * 1.15), -0.2], [(R_3 * 0.82), (h * 0.32), (lx_2 * 0.25), (lz_2 * 0.25)], [(R_3 * 0.5), (h * 0.68), (lx_2 * 0.65), (lz_2 * 0.65)], [0.04, h, lx_2, lz_2]], (RK if (r.call() < 0.5) else RD), 7.0, false)
		if J.t(solid):
			k.drum(x_2, z_2, (R_3 * 0.86), 0.0, (h * 0.34))
			k.drum((x_2 + (lx_2 * 0.4)), (z_2 + (lz_2 * 0.4)), (R_3 * 0.56), (h * 0.34), (h * 0.72))
	var crag = f_15
	var f_16 = func(x_3=null, z_3=null, R_4=null, h_2=null, c_5=null):
		if c_5 == null:
			c_5 = RK
		stone.call(x_3, z_3, [[(R_4 * 1.14), -0.2], [(R_4 * 1.04), (h_2 * 0.55)], [(R_4 * 0.97), h_2, 0.0, 0.0, 0.03]], c_5, 11.0)
		k.drum(x_3, z_3, (R_4 * 0.93), 0.0, h_2)
	var slab = f_16
	k.cracks = []
	var C = k.cracks
	var f_17 = func(p_2=null, w_2=null, _p18=null):
		for e_19 in [1.0, -1.0]:
			var s_2 = e_19
			var i_3 = 0.0
			while (i_3 < (float(p_2.size()) - 1.0)):
				C.append({"a": [(J.at(J.at(p_2, i_3), 0) * s_2), (J.at(J.at(p_2, i_3), 1) * s_2)], "b": [(J.at(J.at(p_2, (i_3 + 1.0)), 0) * s_2), (J.at(J.at(p_2, (i_3 + 1.0)), 1) * s_2)], "w": J.lp(w_2, (w_2 * 0.55), (i_3 / (float(p_2.size()) - 1.0)))})
				i_3 += 1.0
	var line = f_17
	line.call([[0.0, 0.0], [2.6, 1.8], [5.4, 1.2], [8.2, 4.2], [12.4, 3.4], [16.4, 6.2], [21.5, 5.2]], 0.72)
	line.call([[8.2, 4.2], [9.2, 8.0], [7.0, 11.4], [8.4, 15.4], [6.6, 21.6]], 0.52)
	line.call([[12.4, 3.4], [13.6, -0.6], [17.4, -3.4]], 0.42)
	var seen = []
	var l_20 = C
	for i_20 in l_20.size():
		var c_6 = l_20[i_20]
		var i_4 = float(i_20)
		var n_2 = maxf(1.0, J.rnd0((J.dist(J.cat([c_6.a, [0.0]]), J.cat([c_6.b, [0.0]])) / 2.6)))
		var j_4 = 0.0
		while (j_4 < n_2):
			var t = ((j_4 + 0.5) / n_2)
			var x_4 = J.lp(J.at(c_6.a, 0), J.at(c_6.b, 0), t)
			var z_4 = J.lp(J.at(c_6.a, 1), J.at(c_6.b, 1), t)
			k.l([x_4, 0.75, z_4], [1.0, 0.3, 0.05], (4.6 + (c_6.w * 4.0)))
			k.vent([x_4, 0.1, z_4], (5.0 + (fmod(((i_4 * 3.0) + j_4), 4.0) * 1.3)), 7.0, 0.16, (0.16 + (fmod((i_4 + j_4), 3.0) * 0.04)), [1.0, 0.62, 0.4])
			var dx = (J.at(c_6.b, 0) - J.at(c_6.a, 0))
			var dz = (J.at(c_6.b, 1) - J.at(c_6.a, 1))
			var l = J.hy(dx, dz)
			for e_21 in [-1.0, 1.0]:
				var s_3 = e_21
				var q_3 = 0.0
				while (q_3 < 2.0):
					var o_3 = ((c_6.w + 0.22) + (r.call() * 0.35))
					var u_2 = ((r.call() - 0.5) * 2.0)
					stone.call(((x_4 - (((dz / l) * o_3) * s_3)) + ((dx / l) * u_2)), ((z_4 + (((dx / l) * o_3) * s_3)) + ((dz / l) * u_2)), [[(0.3 + (r.call() * 0.24)), -0.05], [0.05, (0.22 + (r.call() * 0.34)), ((r.call() - 0.5) * 0.2), ((r.call() - 0.5) * 0.2)]], "#3b3234", 5.0, false)
					q_3 += 1.0
			j_4 += 1.0
	stone.call(0.0, 0.0, [[1.6, 1.95], [3.9, 2.3], [4.1, 2.62, 0.0, 0.0, 0.12], [3.95, 2.8, 0.0, 0.0, 0.03]], RK, 12.0, true, true)
	k.drum(0.0, 0.0, 3.7, 2.05, 2.8)
	var f_22 = func(x_5=null, z_5=null, b_3=null):
		var f_23 = func(f=null, X=null, Z=null, a_4=[]):
			return f.callv(J.cat([[(X * x_5), (Z * z_5)], a_4]))
		var at = f_23
		at.call(stone, -2.3, 2.5, [[[1.15, -0.2], [0.75, 1.0], [1.1, 2.2]], RD, 8.0])
		b_3.call(-2.95, 0.0, 1.85, -1.65, 2.1, 3.15, null)
		J.at(k.boxes, (float(k.boxes.size()) - 1.0)).s = 1.0
		at.call(slab, -4.7, 3.9, [1.5, 1.0])
		at.call(slab, -6.4, 1.6, [1.35, 0.55, RD])
		at.call(slab, -3.4, 5.6, [1.2, 1.9])
		at.call(slab, -14.6, -14.4, [4.6, 3.0])
		at.call(slab, -9.6, -12.2, [1.7, 1.0, RD])
		at.call(slab, -10.6, -15.4, [1.6, 2.0])
		at.call(crag, -18.6, -18.4, [2.6, 11.0])
		at.call(crag, -20.2, -13.2, [1.7, 7.0])
		at.call(crag, -3.6, -14.8, [2.1, 8.0])
		at.call(crag, -1.2, -17.0, [1.3, 4.6])
		at.call(crag, -8.4, -6.4, [1.7, 6.5])
		at.call(crag, -17.6, -3.0, [2.0, 8.5])
		at.call(crag, 3.4, -7.4, [1.4, 5.0])
		at.call(crag, 15.8, -15.8, [2.3, 9.5])
		at.call(crag, 18.6, -13.6, [1.5, 5.5])
		at.call(crag, 11.2, -9.4, [1.6, 6.0])
		at.call(crag, 20.0, -8.4, [1.4, 6.0])
		at.call(slab, 10.4, -17.0, [1.9, 1.1, RD])
	k.sym(f_22)
	var i_5 = 0.0
	while (i_5 < 54.0):
		var a_5 = ((i_5 / 54.0) * TAU)
		var e = maxf(absf(cos(a_5)), absf(sin(a_5)))
		var R_5 = ((23.6 + (r.call() * 3.4)) / e)
		crag.call((cos(a_5) * minf(R_5, 33.0)), (sin(a_5) * minf(R_5, 33.0)), (1.3 + (r.call() * 1.7)), ((6.0 + (r.call() * 6.0)) if (fmod(i_5, 6.0) == 0.0) else (1.4 + (r.call() * 2.2))), 0.0)
		i_5 += 1.0
	k.pad([11.6, 0.0, 19.4], [14.8, 3.0, 14.4])
	k.pad([-11.6, 0.0, -19.4], [-14.8, 3.0, -14.4])
	k.pad([12.4, 3.0, 11.6], [1.4, 2.8, 0.8])
	k.pad([-12.4, 3.0, -11.6], [-1.4, 2.8, -0.8])
	k.glow = []
	var glow = k.glow
	for e_24 in [-1.0, 1.0]:
		var s_4 = e_24
		for e_25 in [[-17.4, 6.8, [0.25, 1.0, 0.8], 0.0], [-10.6, 17.6, [0.7, 0.35, 1.0], 0.0], [-3.4, 19.8, [0.25, 0.75, 1.0], 0.0], [-15.8, -9.2, [0.3, 1.0, 0.55], 0.0], [-17.0, -15.6, [0.3, 0.8, 1.0], 3.0], [-6.0, -19.6, [0.95, 0.35, 0.8], 0.0], [-12.6, 8.2, [0.25, 0.9, 1.0], 0.0]]:
			var x_6 = J.at(e_25, 0)
			var z_6 = J.at(e_25, 1)
			var c_7 = J.at(e_25, 2)
			var y_2 = J.at(e_25, 3)
			glow.append([(x_6 * s_4), y_2, (z_6 * s_4), c_7])
			var f_26 = func(v=null, _p27=null, _p28=null):
				return (v * 0.55)
			k.l([(x_6 * s_4), (y_2 + 1.1), (z_6 * s_4)], J.map(c_7, f_26), 6.4)
	var f_29 = func(a_30=null, _p31=null, _p32=null):
		var x_7 = J.at(a_30, 0)
		var y_3 = J.at(a_30, 1)
		var z_7 = J.at(a_30, 2)
		var c_8 = J.at(a_30, 3)
		return {"b": [x_7, y_3, z_7], "p": [x_7, y_3, z_7], "c": c_8}
	k.motes = J.map([[-8.0, 2.6, 12.0, [0.35, 1.0, 0.85]], [8.0, 2.4, -13.0, [0.35, 0.8, 1.0]], [-16.0, 3.0, 3.0, [0.5, 1.0, 0.6]], [16.4, 3.2, -3.0, [0.4, 1.0, 0.9]], [0.0, 5.4, 0.0, [0.45, 0.85, 1.0]], [-1.0, 2.6, -10.6, [0.6, 1.0, 0.5]], [1.4, 2.6, 10.4, [0.35, 0.95, 1.0]], [13.4, 5.6, 14.0, [0.5, 0.9, 1.0]], [-13.6, 5.6, -14.4, [0.35, 1.0, 0.8]]], f_29)
	var f_33 = func(a_34=null, i_6=null, _p35=null):
		var x_8 = J.at(a_34, 0)
		var y_4 = J.at(a_34, 1)
		var z_8 = J.at(a_34, 2)
		var c_9 = J.at(a_34, 3)
		return {"b": [x_8, y_4, z_8], "p": [x_8, y_4, z_8], "c": c_9, "i": i_6}
	k.jelly = J.map([[-11.0, 7.0, 2.0, [0.75, 0.4, 1.0]], [10.0, 8.5, -4.0, [0.35, 0.75, 1.0]], [3.0, 7.5, 15.0, [1.0, 0.45, 0.75]], [-5.0, 9.0, -16.0, [0.4, 1.0, 0.9]]], f_33)
	k.i("w6", [0.0, 2.8, 0.0])
	for e_36 in [-1.0, 1.0]:
		var s_5 = e_36
		var f_37 = func(n_3=null, x_9=null, y_5=null, z_9=null):
			k.i(n_3, [(x_9 * s_5), y_5, (z_9 * s_5)])
		var i_7 = f_37
		i_7.call("w4", -15.6, 3.0, -15.2)
		i_7.call("w5", -13.6, 0.0, 12.6)
		i_7.call("w7", -19.6, 0.0, 5.0)
		i_7.call("w2", -6.2, 0.0, -16.6)
		i_7.call("w3", 16.8, 0.0, -10.6)
		i_7.call("h50", -13.0, 3.0, -16.6)
		i_7.call("s50", -4.7, 1.0, 3.9)
		i_7.call("h25", -7.6, 0.0, 8.2)
		i_7.call("h25", -9.0, 0.0, 9.6)
		i_7.call("s5", -12.6, 0.0, -6.6)
		i_7.call("s5", -13.8, 0.0, -5.2)
		i_7.call("s5", 5.4, 0.0, -10.4)
		i_7.call("s5", 6.8, 0.0, -11.4)
		i_7.call("a4", -20.4, 0.0, -7.0)
		i_7.call("a5", -15.4, 0.0, 18.4)
		i_7.call("a7", -10.4, 1.1, 17.0)
		i_7.call("a6", 1.6, 0.0, -13.0)
		i_7.call("a2", -17.4, 0.0, 15.0)
	k.i("h100", [19.6, 0.0, -18.6])
	k.i("s100", [-19.6, 0.0, 18.6])
	k.i("frenzy", [0.0, 0.0, -20.4])
	for e_38 in [-1.0, 1.0]:
		var s_6 = e_38
		for e_39 in [[-16.0, 11.6], [-10.0, -19.6], [-13.4, -1.4], [5.6, -14.6], [-7.4, 13.2]]:
			var x_10 = J.at(e_39, 0)
			var z_10 = J.at(e_39, 1)
			k.s((x_10 * s_6), 0.0, (z_10 * s_6))
	k.lim = 21.6
	k.menu = [[5.6, 1.7, -11.8], 2.5]
	var f_40 = func(m_2=null, _p41=null, _p42=null):
		for e_43 in glow:
			var x_11 = J.at(e_43, 0)
			var y_6 = J.at(e_43, 1)
			var z_11 = J.at(e_43, 2)
			var c_10 = J.at(e_43, 3)
			var i_8 = 0.0
			while (i_8 < 9.0):
				var a_6 = (i_8 * 2.4)
				var q_4 = (0.12 + (0.09 * i_8))
				var h_3 = (0.45 + (fmod((i_8 * 7.0), 5.0) * 0.17))
				var X_2 = (x_11 + (cos(a_6) * q_4))
				var Z_2 = (z_11 + (sin(a_6) * q_4))
				m_2.cone([X_2, y_6, Z_2], [(X_2 + (cos(a_6) * 0.16)), (y_6 + h_3), (Z_2 + (sin(a_6) * 0.16))], 0.045, 0.03, J.cat([J.sc(c_10, 0.16), [0.5]]), 5.0, 0.0, J.cat([J.sc(c_10, 0.7), [1.0]]))
				m_2.ball([(X_2 + (cos(a_6) * 0.16)), (y_6 + h_3), (Z_2 + (sin(a_6) * 0.16))], 0.075, J.cat([J.mix(c_10, J.WHITE, 0.25), [1.0]]), 4.0, 6.0)
				i_8 += 1.0
		var l_44 = C
		for i_44 in l_44.size():
			var c_11 = l_44[i_44]
			var i_9 = float(i_44)
			if J.t(fmod(i_9, 2.0)):
				continue
			var x_12 = J.at(c_11.a, 0)
			var z_12 = J.at(c_11.a, 1)
			var l_2 = J.dist(J.cat([c_11.a, [0.0]]), J.cat([c_11.b, [0.0]]))
			var ox = (((-(J.at(c_11.b, 1) - J.at(c_11.a, 1))) / l_2) * (c_11.w + 0.75))
			var oz = (((J.at(c_11.b, 0) - J.at(c_11.a, 0)) / l_2) * (c_11.w + 0.75))
			var j_5 = 0.0
			while (j_5 < 5.0):
				var X_3 = ((x_12 + ox) + (cos((j_5 * 2.4)) * 0.22))
				var Z_3 = ((z_12 + oz) + (sin((j_5 * 2.4)) * 0.22))
				var h_4 = (0.5 + (j_5 * 0.13))
				m_2.cone([X_3, 0.0, Z_3], [X_3, h_4, Z_3], 0.05, 0.055, [0.3, 0.24, 0.2, 0.25], 6.0)
				m_2.cone([X_3, h_4, Z_3], [X_3, (h_4 + 0.2), Z_3], 0.05, 0.1, [0.75, 0.07, 0.06, 0.55], 6.0, 0.0, [1.0, 0.2, 0.12, 0.75])
				j_5 += 1.0
	k.deco = f_40
	var f_45 = func(m_3=null, _p46=null, _p47=null):
		var n_4 = 0.0
		var f_48 = func(q_5=null, _p49=null, _p50=null):
			var s_7 = (sin((q_5 * 91.7)) * 43758.5)
			return (s_7 - floorf(s_7))
		var h_5 = f_48
		var l_51 = C
		for i_51 in l_51.size():
			var c_12 = l_51[i_51]
			var ci = float(i_51)
			var dx_2 = (J.at(c_12.b, 0) - J.at(c_12.a, 0))
			var dz_2 = (J.at(c_12.b, 1) - J.at(c_12.a, 1))
			var l_3 = J.hy(dx_2, dz_2)
			var N_2 = maxf(3.0, J.rnd0((l_3 / 0.42)))
			var nx = ((-dz_2) / l_3)
			var nz = (dx_2 / l_3)
			var P_2 = []
			var i_10 = 0.0
			while (i_10 <= N_2):
				var t_2 = (((i_10 / N_2) * (1.0 + (0.3 / l_3))) - (0.15 / l_3))
				var j_6 = (((h_5.call(((ci * 17.0) + i_10)) - 0.5) * 0.34) * c_12.w)
				var f_52 = func(e_2=null, _p53=null, _p54=null):
					return (c_12.w * (0.72 + (h_5.call((((ci * 31.0) + (i_10 * 3.0)) + e_2)) * 0.5)))
				var W = f_52
				var f_55 = func(q_6=null, y_7=null, _p56=null):
					return [((J.at(c_12.a, 0) + (dx_2 * t_2)) + (nx * (q_6 + j_6))), y_7, ((J.at(c_12.a, 1) + (dz_2 * t_2)) + (nz * (q_6 + j_6)))]
				var o_4 = f_55
				var A_2 = W.call(0.0)
				var B_2 = W.call(1.0)
				P_2.append([o_4.call(((-A_2) * 1.28), 0.018), o_4.call((-A_2), 0.024), o_4.call(((-A_2) * 0.45), 0.03), o_4.call(j_6, 0.032), o_4.call((B_2 * 0.45), 0.03), o_4.call(B_2, 0.024), o_4.call((B_2 * 1.28), 0.018)])
				i_10 += 1.0
			var K = [[0.05, 0.012, 0.008, 1.0], [0.5, 0.05, 0.01, 1.0], [1.0, 0.3, 0.03, 1.0], [1.0, 0.72, 0.24, 1.0], [1.0, 0.3, 0.03, 1.0], [0.5, 0.05, 0.01, 1.0], [0.05, 0.012, 0.008, 1.0]]
			var i_11 = 0.0
			while (i_11 < N_2):
				var j_7 = 0.0
				while (j_7 < 6.0):
					m_3.tri(J.at(J.at(P_2, i_11), j_7), J.at(J.at(P_2, (i_11 + 1.0)), j_7), J.at(J.at(P_2, (i_11 + 1.0)), (j_7 + 1.0)), J.at(K, j_7), J.at(K, j_7), J.at(K, (j_7 + 1.0)))
					m_3.tri(J.at(J.at(P_2, i_11), j_7), J.at(J.at(P_2, (i_11 + 1.0)), (j_7 + 1.0)), J.at(J.at(P_2, i_11), (j_7 + 1.0)), J.at(K, j_7), J.at(K, (j_7 + 1.0)), J.at(K, (j_7 + 1.0)))
					j_7 += 1.0
				i_11 += 1.0
	k.lava = f_45
