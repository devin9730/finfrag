# Converted from the original Finfrag builders by a program and checked against them number by number.
class_name WeaponModels
extends RefCounted


static func makers() -> Array:
	return [make_net, make_bubbler, make_scattershell, make_urchin_lobber, make_torpedo_tube, make_eel_cable, make_harpoon_gun, make_plankton_blaster]


static func make_net(m):
	var wood = J.hex("#a86f3c")
	var cord = J.hex("#e9f2ea")
	var knot = J.hex("#8fd6cf")
	m.cone([0.0, 0.0, 0.42], [0.0, 0.0, -0.36], 0.026, 0.022, wood, 8.0)
	m.cone([0.0, 0.0, 0.44], [0.0, 0.0, 0.24], 0.036, 0.034, J.hex("#e2382d"), 8.0)
	m.cone([0.0, 0.0, -0.3], [0.0, 0.012, -0.44], 0.036, 0.03, J.BRASS, 8.0)
	var N = 16.0
	var C = [0.0, 0.02, -0.7]
	var R = 0.27
	var f_1 = func(a=null, k=null, d=null):
		var x = ((cos(a) * R) * k)
		var y = ((sin(a) * R) * k)
		return [(J.at(C, 0) + x), ((J.at(C, 1) + (y * 0.62)) - (d * 0.8)), ((J.at(C, 2) + (y * 0.8)) + (d * 0.22))]
	var at = f_1
	var f_2 = func(k_2=null, _p3=null, _p4=null):
		return J.at([1.0, 0.97, 0.86, 0.66, 0.36, 0.08], k_2)
	var P = f_2
	var f_5 = func(k_3=null, _p6=null, _p7=null):
		return J.at([0.0, 0.09, 0.19, 0.29, 0.36, 0.39], k_3)
	var Z = f_5
	var i = 0.0
	while (i < N):
		var a_2 = ((i / N) * TAU)
		var b = (((i + 1.0) / N) * TAU)
		m.cone(at.call(a_2, 1.0, 0.0), at.call(b, 1.0, 0.0), 0.017, 0.017, J.BRASS, 6.0)
		var k_4 = 0.0
		while (k_4 < 5.0):
			m.cone(at.call((a_2 + (k_4 * 0.196)), P.call(k_4), Z.call(k_4)), at.call((a_2 + ((k_4 + 1.0) * 0.196)), P.call((k_4 + 1.0)), Z.call((k_4 + 1.0))), 0.0055, 0.0055, cord, 3.0)
			m.cone(at.call((a_2 - (k_4 * 0.196)), P.call(k_4), Z.call(k_4)), at.call((a_2 - ((k_4 + 1.0) * 0.196)), P.call((k_4 + 1.0)), Z.call((k_4 + 1.0))), 0.0055, 0.0055, (knot if J.t(fmod(k_4, 2.0)) else cord), 3.0)
			k_4 += 1.0
		i += 1.0


static func make_bubbler(m):
	for e_1 in [0.0, 1.0, 2.0]:
		var a = e_1
		var x = (cos((((a * TAU) / 3.0) + 0.5)) * 0.045)
		var y = (sin((((a * TAU) / 3.0) + 0.5)) * 0.045)
		m.cone([x, y, 0.05], [x, y, -0.55], 0.03, 0.026, J.hex("#ff7fb0"), 8.0)
		m.cone([x, y, -0.5], [x, y, -0.6], 0.04, 0.04, J.BRASS, 8.0)
	m.box([-0.06, -0.09, -0.12], [0.06, 0.06, 0.22], J.IRON)
	m.ball([0.0, 0.085, 0.04], [0.05, 0.05, 0.09], [0.45, 0.8, 1.0], 8.0, 12.0, 0.3)
	m.box([-0.03, -0.22, 0.06], [0.03, -0.06, 0.14], J.DARK)


static func make_scattershell(m):
	var f_1 = func(s=null, _p2=null, _p3=null):
		m.cone([(s * 0.045), 0.0, 0.1], [(s * 0.045), 0.0, -0.48], 0.042, 0.052, J.IRON, 9.0)
	J.both(f_1)
	m.box([-0.09, -0.07, -0.05], [0.09, 0.05, 0.25], J.hex("#a5562a"))
	var i = 0.0
	while (i < 9.0):
		var a = ((i - 4.5) * 0.3)
		var b = (a + 0.3)
		var c = (J.hex("#ff9a3c") if J.t(fmod(i, 2.0)) else J.hex("#ffc890"))
		m.fin([[0.0, 0.02, -0.4], [(sin(a) * 0.2), (cos(a) * 0.2), -0.52], [(sin(b) * 0.2), (cos(b) * 0.2), -0.52]], c, c)
		i += 1.0


static func make_urchin_lobber(m):
	m.cone([0.0, 0.0, 0.18], [0.0, 0.0, -0.42], 0.09, 0.11, J.hex("#6d5aa0"), 12.0)
	m.cone([0.0, 0.0, -0.36], [0.0, 0.0, -0.46], 0.13, 0.13, J.BRASS, 12.0)
	m.cone([0.0, -0.13, 0.05], [0.0, -0.13, -0.25], 0.07, 0.07, J.IRON, 9.0)
	J.urchin(m, [0.0, 0.01, -0.47], 0.075)


static func make_torpedo_tube(m):
	m.cone([0.0, 0.0, 0.28], [0.0, 0.0, -0.5], 0.1, 0.1, J.hex("#d8392b"), 12.0)
	m.cone([0.0, 0.0, -0.44], [0.0, 0.0, -0.56], 0.13, 0.135, J.BRASS, 12.0)
	m.cone([0.0, 0.0, 0.24], [0.0, 0.0, 0.36], 0.12, 0.08, J.BRASS, 12.0)
	m.ball([0.0, 0.0, -0.5], [0.075, 0.075, 0.12], J.hex("#ffe9b0"), 7.0, 11.0)
	m.box([-0.012, 0.09, -0.32], [0.012, 0.135, -0.22], J.IRON)
	var f_1 = func(s=null, _p2=null, _p3=null):
		m.fin([[(s * 0.1), 0.0, 0.1], [(s * 0.24), 0.0, 0.3], [(s * 0.1), 0.0, 0.28]], J.BRASS, J.BRASS)
	J.both(f_1)


static func make_eel_cable(m):
	m.cone([0.0, 0.0, 0.2], [0.0, 0.0, -0.25], 0.07, 0.06, J.IRON, 10.0)
	var f_1 = func(s=null, _p2=null, _p3=null):
		m.cone([(s * 0.05), 0.0, -0.22], [(s * 0.1), 0.0, -0.42], 0.022, 0.02, J.BRASS, 7.0)
		m.cone([(s * 0.1), 0.0, -0.42], [(s * 0.04), 0.0, -0.62], 0.02, 0.005, J.BRASS, 7.0)
	J.both(f_1)
	var i = 0.0
	while (i < 4.0):
		m.cone([0.0, 0.0, (-0.2 + (i * 0.09))], [0.0, 0.0, (-0.16 + (i * 0.09))], 0.09, 0.09, [0.4, 1.0, 0.9], 10.0, 0.8)
		i += 1.0
	m.cone([0.0, -0.05, 0.18], [0.0, -0.16, 0.4], 0.03, 0.03, J.hex("#1b8f84"), 7.0)


static func make_harpoon_gun(m):
	m.cone([0.0, 0.0, 0.25], [0.0, 0.0, -0.5], 0.045, 0.035, J.IRON, 9.0)
	m.cone([0.0, 0.01, -0.3], [0.0, 0.01, -0.85], 0.014, 0.012, J.hex("#dfe6e8"), 6.0)
	m.cone([0.0, 0.01, -0.82], [0.0, 0.01, -0.98], 0.045, 0.002, J.hex("#8dff6b"), 6.0, 0.4)
	m.cone([-0.05, -0.09, 0.0], [0.05, -0.09, 0.0], 0.09, 0.09, J.BRASS, 14.0)
	m.cone([-0.06, -0.09, 0.0], [0.06, -0.09, 0.0], 0.06, 0.06, J.hex("#8dff6b"), 12.0, 0.5)
	m.box([-0.04, -0.07, 0.05], [0.04, 0.05, 0.34], J.hex("#8a5a33"))


static func make_plankton_blaster(m):
	m.box([-0.07, -0.06, -0.1], [0.07, 0.07, 0.24], J.hex("#e8eef0"))
	m.cone([0.0, 0.0, -0.08], [0.0, 0.0, -0.4], 0.05, 0.075, J.hex("#2f6fd0"), 10.0)
	m.cone([0.0, 0.0, -0.38], [0.0, 0.0, -0.44], 0.085, 0.085, J.hex("#e8eef0"), 12.0)
	m.cone([0.0, 0.13, 0.18], [0.0, 0.13, -0.12], 0.055, 0.055, [0.3, 0.75, 1.0], 10.0, 0.9)
	m.cone([0.0, 0.13, -0.12], [0.0, 0.13, -0.16], 0.065, 0.065, J.IRON, 10.0)


static func make_items(M, FISH, WP):
	var m = MB.new()
	J.urchin(m, [0.0, 0.0, 0.0], 0.13)
	M.urchin = m.done()
	m = MB.new()
	m.cone([0.0, 0.0, 0.28], [0.0, 0.0, -0.18], 0.09, 0.1, J.hex("#ffe9b0"), 10.0)
	m.ball([0.0, 0.0, -0.18], [0.1, 0.1, 0.16], J.hex("#d8392b"), 6.0, 11.0)
	var i = 0.0
	while (i < 4.0):
		var a = ((i * PI) / 2.0)
		m.fin([[0.0, 0.0, 0.1], [(cos(a) * 0.2), (sin(a) * 0.2), 0.32], [0.0, 0.0, 0.3]], J.BRASS)
		i += 1.0
	M.torp = m.done()
	var f_1 = func(c=null, r=null, h=null, top=null):
		var m_2 = MB.new()
		m_2.cone([0.0, (-h), 0.0], [0.0, h, 0.0], r, r, c, 16.0)
		m_2.cone([0.0, h, 0.0], [0.0, (h + 0.03), 0.0], (r * 1.05), (r * 1.05), J.hex("#dfe6e8"), 16.0)
		m_2.cone([0.0, ((-h) - 0.03), 0.0], [0.0, (-h), 0.0], (r * 1.05), (r * 1.05), J.hex("#dfe6e8"), 16.0)
		var f_2 = func(s=null, _p3=null, _p4=null):
			var z = (s * (r + 0.012))
			m_2.box([-0.13, -0.04, minf(z, (z * 0.96))], [0.13, 0.04, maxf(z, (z * 0.96))], J.WHITE, 0.6)
			m_2.box([-0.04, -0.13, minf(z, (z * 0.96))], [0.04, 0.13, maxf(z, (z * 0.96))], J.WHITE, 0.6)
		J.both(f_2)
		return m_2.done()
	var tin = f_1
	M.h25 = tin.call(J.hex("#e8b62c"), 0.24, 0.17)
	M.h50 = tin.call(J.hex("#e2382d"), 0.3, 0.22)
	M.h100 = tin.call(J.hex("#2f8df0"), 0.42, 0.34)
	var f_5 = func(c_2=null, s_2=null, _p6=null):
		var m_3 = MB.new()
		var i_2 = 0.0
		while (i_2 < 10.0):
			var a_2 = ((i_2 - 5.0) * 0.28)
			var b = (a_2 + 0.28)
			var k = (c_2 if J.t(fmod(i_2, 2.0)) else J.mix(c_2, J.WHITE, 0.45))
			var f_7 = func(t=null, z_2=null, _p8=null):
				return [((sin(t) * 0.42) * s_2), (((cos(t) * 0.42) - 0.12) * s_2), z_2]
			var f = f_7
			var f_9 = func(q=null, _p10=null, _p11=null):
				m_3.tri([0.0, (-0.22 * s_2), (0.02 * q)], f.call(a_2, (0.02 * q)), f.call(b, (0.02 * q)), k)
				m_3.tri([0.0, (-0.05 * s_2), ((0.13 * s_2) * q)], f.call(a_2, (0.02 * q)), f.call(b, (0.02 * q)), k)
				m_3.tri([0.0, (-0.05 * s_2), ((0.13 * s_2) * q)], [0.0, (-0.22 * s_2), 0.0], f.call(a_2, (0.02 * q)), k)
			J.both(f_9)
			i_2 += 1.0
		return m_3.done()
	var shell = f_5
	M.s5 = shell.call(J.hex("#8fe3c8"), 0.42)
	M.s50 = shell.call(J.hex("#ffcf4a"), 0.9)
	M.s100 = shell.call(J.hex("#ff6a5c"), 1.15)
	var f_12 = func(w=null, _p13=null, _p14=null):
		var m_4 = MB.new()
		m_4.box([-0.2, -0.17, -0.14], [0.2, 0.17, 0.14], J.DARK)
		m_4.box([-0.21, -0.06, -0.15], [0.21, 0.08, 0.15], w.rgb, 0.55)
		return m_4.done()
	M.ammo = J.map(WP, f_12)
	m = MB.new()
	var i_3 = 0.0
	while (i_3 < 22.0):
		var y = (1.0 - ((2.0 * (i_3 + 0.5)) / 22.0))
		var q_2 = sqrt((1.0 - (y * y)))
		var a_3 = (i_3 * 2.4)
		m.cone([0.0, 0.0, 0.0], [((cos(a_3) * q_2) * 0.5), (y * 0.5), ((sin(a_3) * q_2) * 0.5)], 0.12, 0.002, J.hex("#ff2f6d"), 5.0, 0.7, J.hex("#ffd0e0"))
		i_3 += 1.0
	M.frenzy = m.done()
	m = MB.new()
	var bo = J.hex("#f3efdf")
	m.cone([0.0, 0.0, -0.4], [0.0, 0.0, 0.7], 0.035, 0.02, bo, 7.0)
	m.ball([0.0, 0.02, -0.55], [0.17, 0.2, 0.26], bo, 8.0, 13.0)
	var f_15 = func(s_3=null, _p16=null, _p17=null):
		m.ball([(s_3 * 0.13), 0.06, -0.62], 0.06, J.INK, 6.0, 9.0)
	J.both(f_15)
	var i_4 = 0.0
	while (i_4 < 7.0):
		var h_2 = (0.32 - (absf((i_4 - 2.0)) * 0.04))
		var z_3 = (-0.25 + (i_4 * 0.13))
		var f_18 = func(s_4=null, _p19=null, _p20=null):
			m.cone([0.0, 0.0, z_3], [0.0, (s_4 * h_2), (z_3 + 0.09)], 0.022, 0.008, bo, 5.0)
		J.both(f_18)
		i_4 += 1.0
	var f_21 = func(s_5=null, _p22=null, _p23=null):
		m.cone([0.0, 0.0, 0.68], [0.0, (s_5 * 0.3), 0.92], 0.025, 0.01, bo, 5.0)
	J.both(f_21)
	M.bones = m.done()
	m = MB.new()
	m.box([-1.2, 0.0, -1.2], [1.2, 0.12, 1.2], J.DARK)
	m.cone([0.0, 0.1, 0.0], [0.0, 0.16, 0.0], 1.0, 1.0, J.hex("#ffc62e"), 20.0, 0.9)
	m.cone([0.0, 0.15, 0.0], [0.0, 0.19, 0.0], 0.72, 0.72, J.DARK, 20.0)
	var i_5 = 0.0
	while (i_5 < 3.0):
		var a_4 = ((i_5 * TAU) / 3.0)
		m.fin([[(sin(a_4) * 0.6), 0.22, (cos(a_4) * 0.6)], [(sin((a_4 + 0.7)) * 0.25), 0.22, (cos((a_4 + 0.7)) * 0.25)], [(sin((a_4 - 0.7)) * 0.25), 0.22, (cos((a_4 - 0.7)) * 0.25)]], J.hex("#ff6a3c"), J.hex("#ff6a3c"), 1.0)
		i_5 += 1.0
	M.pad = m.done()
	m = MB.new()
	var i_6 = 0.0
	while (i_6 < 24.0):
		var a_5 = ((i_6 / 24.0) * TAU)
		var b_2 = (((i_6 + 1.0) / 24.0) * TAU)
		var f_24 = func(t_2=null, _p25=null, _p26=null):
			return [(cos(t_2) * 1.15), (1.45 + (sin(t_2) * 1.35)), 0.0]
		var f_2 = f_24
		m.cone(f_2.call(a_5), f_2.call(b_2), 0.12, 0.12, (J.BRASS if J.t(fmod(i_6, 2.0)) else J.hex("#e2382d")), 8.0)
		i_6 += 1.0
	M.tele = m.done()


static func make_hand(m, c):
	var f_1 = func(t=null, u=null, _p2=null):
		return J.mix(c, J.INK, (0.15 + (0.25 if (u < 0.0) else 0.0)))
	m.loft([[0.5, 0.09, 0.1, -0.16], [0.25, 0.085, 0.09, -0.1], [0.05, 0.08, 0.07, -0.06], [-0.08, 0.05, 0.05, -0.04], [-0.14, 0.01, 0.01, -0.03]], f_1, 10.0, 11.0)
	m.fin([[-0.05, -0.05, 0.1], [-0.16, 0.04, -0.02], [-0.13, 0.09, -0.14], [-0.02, 0.08, -0.16]], c, J.mix(c, J.WHITE, 0.5))
