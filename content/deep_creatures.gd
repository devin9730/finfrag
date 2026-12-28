# Converted from the original Finfrag builders by a program and checked against them number by number.
class_name DeepCreatures
extends RefCounted


static func make(DEEP):
	var f_1 = func(p=null, _p2=null, _p3=null):
		return J.cl(((J.at(p, 2) - 2.0) / 16.0), 0.0, 1.6)
	var m = MB.new(f_1)
	var S = J.hex("#7d8fa0")
	var K = J.hex("#39485a")
	var f_4 = func(t=null, u=null, _p5=null):
		return J.mix(S, K, J.cl((0.5 + (u * 0.5)), 0.0, 1.0))
	m.loft([[-17.0, 0.1, 0.08, 0.0], [-14.5, 1.3, 1.05, 0.0], [-9.0, 2.7, 2.3, 0.0], [-3.0, 2.6, 2.2, 0.0], [0.0, 1.6, 1.5, 0.0], [2.2, 2.0, 1.8, 0.0], [4.6, 1.3, 1.1, 0.0]], f_4, 34.0, 19.0)
	var f_6 = func(s=null, _p7=null, _p8=null):
		m.fin([[0.0, 0.2, -16.8], [(3.4 * s), 0.1, -15.2], [(6.0 * s), 0.0, -11.6], [(3.6 * s), 0.1, -8.6], [0.0, 0.2, -7.4]], K, S)
		m.ball([(1.75 * s), 0.25, 2.3], [0.55, 0.85, 0.85], [0.95, 0.75, 0.3, 0.55], 10.0, 15.0)
		m.ball([(2.22 * s), 0.25, 2.25], [0.14, 0.24, 0.6], J.INK, 6.0, 9.0)
	J.both(f_6)
	var i = 0.0
	while (i < 8.0):
		var a = (((i + 0.5) / 8.0) * TAU)
		var q = [(cos(a) * 0.9), (sin(a) * 0.8), 4.0]
		var j = 1.0
		while (j <= 11.0):
			var t_2 = (j / 11.0)
			var w = ((1.0 + (t_2 * 1.5)) + (sin(((t_2 * 6.0) + i)) * 0.5))
			var n = [(cos((a + (t_2 * 0.5))) * w), (sin((a + (t_2 * 0.5))) * w), (4.0 + (t_2 * 13.0))]
			m.cone(q, n, ((0.42 * (1.0 - (t_2 * 0.86))) + 0.03), ((0.42 * (1.0 - ((t_2 + 0.08) * 0.86))) + 0.03), J.mix(S, K, t_2), 7.0)
			if (fmod(j, 3.0) == 0.0):
				m.ball(n, 0.09, [0.5, 0.9, 1.0, 0.5], 4.0, 6.0)
			q = n
			j += 1.0
		i += 1.0
	var f_9 = func(s_2=null, _p10=null, _p11=null):
		var q_2 = [(0.4 * s_2), -0.5, 4.0]
		var j_2 = 1.0
		while (j_2 <= 15.0):
			var t_3 = (j_2 / 15.0)
			var n_2 = [(s_2 * (0.4 + (sin((t_3 * 5.0)) * 1.3))), (-0.5 - (sin((t_3 * 3.0)) * 1.4)), (4.0 + (t_3 * 21.0))]
			m.cone(q_2, n_2, 0.17, 0.16, S, 6.0)
			q_2 = n_2
			j_2 += 1.0
		m.ball(q_2, [0.5, 0.28, 1.7], J.mix(S, J.WHITE, 0.2), 7.0, 11.0)
	J.both(f_9)
	var i_2 = 0.0
	while (i_2 < 9.0):
		var f_12 = func(s_3=null, _p13=null, _p14=null):
			m.ball([(s_3 * (1.9 + (0.6 * sin(i_2)))), -0.9, (-13.0 + (i_2 * 1.7))], 0.1, [0.45, 0.85, 1.0, 0.6], 4.0, 6.0)
		J.both(f_12)
		i_2 += 1.0
	DEEP.squid = m.done()
	var H = J.hex("#55606a")
	var D = J.hex("#1a1c22")
	var G = [0.42, 0.03, 0.04]
	var f_15 = func(th=null, _p16=null, _p17=null):
		return (-0.3 + (0.5 * pow((th / 1.28), 2.0)))
	var lip = f_15
	var f_18 = func(th_2=null, ph=null, k=null):
		if k == null:
			k = 1.0
		return [((sin(th_2) * cos(ph)) * k), ((sin(ph) * 0.86) * k), ((((-cos(th_2)) * cos(ph)) * 1.12) * k)]
	var E = f_18
	var f_19 = func(a_2=null, b=null, _p20=null):
		var q_3 = (sin(((a_2 * 12.9) + (b * 78.2))) * 43758.5)
		return (q_3 - floorf(q_3))
	var hh = f_19
	var f_21 = func(m_2=null, lo=null, hi=null, rows=null):
		var n_3 = 40.0
		var i_3 = 0.0
		while (i_3 < n_3):
			var j_3 = 0.0
			while (j_3 < rows):
				var f_22 = func(i_4=null, j_4=null, _p23=null):
					var th_3 = (((i_4 / n_3) - 0.5) * TAU)
					var l = (lip.call(th_3) if (absf(th_3) < 1.28) else (lip.call(1.28) * maxf(0.0, (1.0 - ((absf(th_3) - 1.28) / 0.5)))))
					var a_3 = lo.call(l)
					var b_2 = hi.call(l)
					return E.call(th_3, J.lp(a_3, b_2, (j_4 / rows)), (1.0 + ((hh.call(fmod(i_4, n_3), j_4) - 0.5) * 0.045)))
				var P = f_22
				var c = J.sc(J.mix(H, D, ((hh.call(i_3, j_3) * 0.5) + 0.15)), 1.0)
				m_2.tri(P.call(i_3, j_3), P.call((i_3 + 1.0), j_3), P.call((i_3 + 1.0), (j_3 + 1.0)), c)
				m_2.tri(P.call(i_3, j_3), P.call((i_3 + 1.0), (j_3 + 1.0)), P.call(i_3, (j_3 + 1.0)), c)
				j_3 += 1.0
			i_3 += 1.0
	var skin = f_21
	var f_24 = func(m_3=null, up=null, _p25=null):
		var n_4 = (19.0 if J.t(up) else 18.0)
		var i_5 = 0.0
		while (i_5 < n_4):
			var th_4 = ((((i_5 + (0.5 if J.t(up) else 1.0)) / 19.0) - 0.5) * 2.42)
			var l_2 = lip.call(th_4)
			var L = ((0.2 + (0.17 * hh.call(i_5, (3.0 if J.t(up) else 8.0)))) * (1.0 - ((0.45 * absf(th_4)) / 1.21)))
			var a_4 = E.call((th_4 - 0.045), (l_2 + (0.05 if J.t(up) else -0.05)), 0.99)
			var b_3 = E.call((th_4 + 0.045), (l_2 + (0.05 if J.t(up) else -0.05)), 0.99)
			var c_2 = E.call((th_4 + ((hh.call(i_5, 5.0) - 0.5) * 0.05)), (l_2 + ((-L) if J.t(up) else L)), 1.03)
			var d = E.call(th_4, (l_2 + (0.06 if J.t(up) else -0.06)), 0.9)
			var t_4 = [0.86, 0.84, 0.68, 0.42]
			var r = [0.55, 0.42, 0.3, 0.2]
			m_3.tri(a_4, b_3, c_2, r, r, t_4)
			m_3.tri(b_3, d, c_2, r, r, t_4)
			m_3.tri(d, a_4, c_2, r, r, t_4)
			i_5 += 1.0
		var i_6 = 0.0
		while (i_6 < 30.0):
			var t0 = (((i_6 / 30.0) - 0.5) * 2.56)
			var t1 = ((((i_6 + 1.0) / 30.0) - 0.5) * 2.56)
			var e = (1.0 if J.t(up) else -1.0)
			var g = J.cat([G, [0.35]])
			m_3.tri(E.call(t0, (lip.call(t0) + (0.03 * e)), 1.01), E.call(t1, (lip.call(t1) + (0.03 * e)), 1.01), E.call(t1, (lip.call(t1) + (0.1 * e)), 1.02), g)
			m_3.tri(E.call(t0, (lip.call(t0) + (0.03 * e)), 1.01), E.call(t1, (lip.call(t1) + (0.1 * e)), 1.02), E.call(t0, (lip.call(t0) + (0.1 * e)), 1.02), g)
			i_6 += 1.0
	var teeth = f_24
	m = MB.new()
	var f_26 = func(l_3=null, _p27=null, _p28=null):
		return (l_3 + 0.05)
	var f_29 = func(_p30=null, _p31=null, _p32=null):
		return (PI / 2.0)
	skin.call(m, f_26, f_29, 9.0)
	teeth.call(m, 1.0)
	var i_7 = 0.0
	while (i_7 < 9.0):
		m.fin([[0.0, (0.8 - (0.03 * i_7)), (-0.25 + (i_7 * 0.24))], [0.0, ((1.15 + (0.12 * hh.call(i_7, 2.0))) - (0.05 * i_7)), (-0.05 + (i_7 * 0.25))], [0.0, (0.78 - (0.03 * i_7)), (-0.02 + (i_7 * 0.24))]], D, H)
		i_7 += 1.0
	var f_33 = func(t_5=null, u_2=null, _p34=null):
		return J.mix(H, D, (0.5 + (t_5 * 0.4)))
	m.loft([[0.3, 0.95, 0.8, 0.0], [1.2, 0.8, 0.72, 0.0], [2.4, 0.5, 0.52, 0.0], [3.8, 0.2, 0.26, 0.0], [4.8, 0.04, 0.1, 0.0]], f_33, 16.0, 17.0)
	var f_35 = func(s_4=null, _p36=null, _p37=null):
		m.fin([[(0.85 * s_4), -0.1, 0.4], [(1.6 * s_4), 0.2, 0.9], [(1.75 * s_4), -0.15, 1.2], [(1.5 * s_4), -0.5, 1.2], [(0.8 * s_4), -0.3, 0.8]], H, D)
		m.ball([(s_4 * 0.42), 0.36, -0.8], [0.25, 0.27, 0.2], D, 9.0, 13.0)
	J.both(f_35)
	m.ball([0.0, 0.0, 0.05], [0.86, 0.72, 0.86], [0.02, 0.004, 0.006, 1.0], 12.0, 17.0)
	DEEP.head = m.done()
	m = MB.new()
	var f_38 = func(_p39=null, _p40=null, _p41=null):
		return ((-PI) / 2.0)
	var f_42 = func(l_4=null, _p43=null, _p44=null):
		return (l_4 - 0.05)
	skin.call(m, f_38, f_42, 6.0)
	teeth.call(m, 0.0)
	m.fin([[-0.35, -0.32, -0.75], [0.35, -0.32, -0.75], [0.3, -0.36, 0.1], [-0.3, -0.36, 0.1]], [0.3, 0.05, 0.07, 0.2])
	DEEP.jaw = m.done()
	m = MB.new()
	m.ball([0.0, 0.0, 0.0], 1.0, [0.93, 0.9, 0.78, 0.55], 12.0, 19.0)
	m.ball([0.0, 0.0, -0.8], [0.44, 0.44, 0.26], [0.85, 0.62, 0.12, 0.7], 8.0, 15.0)
	m.ball([0.0, 0.0, -0.94], [0.13, 0.34, 0.14], [0.0, 0.0, 0.0, 1.0], 7.0, 11.0)
	DEEP.eye = m.done()
	m = MB.new()
	var i_8 = 0.0
	while (i_8 < 6.0):
		var a_5 = (((i_8 / 6.0) * PI) / 2.0)
		var b_4 = ((((i_8 + 1.0) / 6.0) * PI) / 2.0)
		m.cone([0.0, (sin(a_5) * 0.5), 0.0], [0.0, (sin(b_4) * 0.5), 0.0], (cos(a_5) * 0.7), ((cos(b_4) * 0.7) + 0.004), [0.55, 0.55, 0.6, 0.55], 16.0, 0.0, [0.8, 0.8, 0.85, 0.75])
		i_8 += 1.0
	var i_9 = 0.0
	while (i_9 < 10.0):
		var a_6 = ((i_9 * TAU) / 10.0)
		var r_2 = (0.55 if J.t(fmod(i_9, 2.0)) else 0.25)
		var q_4 = [(cos(a_6) * r_2), 0.0, (sin(a_6) * r_2)]
		var j_5 = 1.0
		while (j_5 < 7.0):
			var n_5 = [(((cos(a_6) * r_2) * (1.0 - (j_5 * 0.06))) + (sin(((j_5 * 1.3) + i_9)) * 0.08)), ((-j_5) * 0.38), (((sin(a_6) * r_2) * (1.0 - (j_5 * 0.06))) + (cos(((j_5 * 1.1) + i_9)) * 0.08))]
			m.cone(q_4, n_5, 0.03, 0.022, [0.6, 0.6, 0.7, 0.7], 4.0)
			q_4 = n_5
			j_5 += 1.0
		i_9 += 1.0
	DEEP.jelly = m.done()
