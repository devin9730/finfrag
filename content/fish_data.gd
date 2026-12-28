# Converted from the original Finfrag builders by a program and checked against them number by number.
class_name FishData
extends RefCounted


static func list() -> Array:
	return [
		{"id": "sword", "name": "Swordfish", "hp": 90, "spd": 1.12, "col": "#2f6fd0", "ab": "Skewer", "cd": 6, "abText": "Dash bill first. Anything in the way takes 65.", "bio": "Quickest thing in the water, and the first to run out of it.", "bots": ["Sir Loin", "En Garde", "Pointy Pete"], "make": make_sword},
		{"id": "hammer", "name": "Hammerhead", "hp": 110, "spd": 1.03, "col": "#7d93a3", "ab": "Blood scent", "cd": 14, "abText": "See every rival through walls and swim 25% faster for 5 seconds.", "bio": "Wide view, narrow interests.", "bots": ["Ball Peen", "Claw Marks", "Sledge"], "make": make_hammer},
		{"id": "puffer", "name": "Pufferfish", "hp": 130, "spd": 0.93, "col": "#f0c53a", "ab": "Inflate", "cd": 9, "abText": "Blow up: 45 damage and a hard shove to anyone near, half damage taken for 2 seconds.", "bio": "Personal space, enforced.", "bots": ["Huff", "Do Not Pet", "Big Breath"], "make": make_puffer},
		{"id": "angler", "name": "Anglerfish", "hp": 100, "spd": 1, "col": "#8b5fbf", "ab": "Lights out", "cd": 13, "abText": "Nearly invisible for 6 seconds, or until you fire.", "bio": "You will like the light. Everyone does, briefly.", "bots": ["Dim Bulb", "Lurelei", "Come Closer"], "make": make_angler},
		{"id": "eel", "name": "Electric eel", "hp": 95, "spd": 1.06, "col": "#37d6c4", "ab": "Discharge", "cd": 9, "abText": "Arcs 40 damage into as many as three rivals within 13 metres.", "bio": "Technically not an eel. Technically not your problem for long.", "bots": ["Ohm My Cod", "Current Affairs", "Watt Now"], "wig": 0.2, "make": make_eel},
		{"id": "flying", "name": "Flying fish", "hp": 85, "spd": 1.1, "col": "#5fc2f0", "ab": "Take off", "cd": 4.5, "abText": "Launch up and forward, then hold jump to glide.", "bio": "Has never once stayed in its lane.", "bots": ["Gull Bait", "Frequent Flyer", "Wing It"], "make": make_flying},
		{"id": "gold", "name": "Goldfish", "hp": 100, "spd": 1.02, "col": "#ff8b1f", "ab": "Forget", "cd": 12, "abText": "Go back to where you were 3 seconds ago, with the health you had.", "bio": "Holds grudges for up to three seconds.", "bots": ["Won At Fair", "Bag Boy", "Who Are You"], "make": make_gold},
		{"id": "blob", "name": "Blobfish", "hp": 150, "spd": 0.87, "col": "#f0a3a8", "ab": "Belly flop", "cd": 8, "abText": "Slam down for as much as 75 damage to everything around you. Higher is better.", "bio": "Fine. Everything is fine.", "bots": ["Monday", "Gelatin Dave", "Meh"], "wig": 0.05, "make": make_blob},
	]


static func make_sword(m):
	var A = J.hex("#1d4fa8")
	var B = J.hex("#dfe9ee")
	var K = J.hex("#123066")
	var f_1 = func(t=null, u=null, _p2=null):
		return (J.mix(A, K, J.cl((u - 0.3), 0.0, 1.0)) if (u > 0.15) else (J.hex("#6fa3e0") if (u > -0.1) else B))
	m.loft([[-0.9, 0.02, 0.03, 0.0], [-0.72, 0.13, 0.15, 0.01], [-0.4, 0.2, 0.27, 0.02], [0.0, 0.19, 0.28, 0.02], [0.4, 0.12, 0.18, 0.02], [0.75, 0.045, 0.07, 0.02], [0.9, 0.02, 0.05, 0.02]], f_1)
	m.cone([0.0, 0.02, -0.82], [0.0, 0.05, -1.7], 0.055, 0.004, K, 8.0, 0.0, J.hex("#c9d6de"))
	m.fin([[0.0, 0.2, 0.05], [0.0, 0.24, -0.42], [0.0, 0.72, -0.3], [0.0, 0.62, -0.05], [0.0, 0.38, 0.2], [0.0, 0.2, 0.4]], K, J.hex("#5b8fe6"))
	m.fin([[0.0, 0.02, 0.8], [0.0, 0.58, 1.2], [0.0, 0.3, 1.05], [0.0, 0.03, 0.97], [0.0, -0.26, 1.05], [0.0, -0.52, 1.2]], A, K)
	var f_3 = func(s=null, _p4=null, _p5=null):
		m.fin([[(0.17 * s), -0.08, -0.3], [(0.6 * s), -0.28, 0.05], [(0.5 * s), -0.25, 0.12], [(0.17 * s), -0.12, -0.08]], A, K)
	J.both(f_3)
	m.fin([[0.0, -0.2, 0.25], [0.0, -0.45, 0.5], [0.0, -0.14, 0.5]], A, K)
	J.eyes(m, 0.135, 0.09, -0.62, 0.075, K)


static func make_hammer(m):
	var A = J.hex("#6e8597")
	var B = J.hex("#e9efef")
	var K = J.hex("#465a6b")
	var f_1 = func(t=null, u=null, _p2=null):
		return (J.mix(A, K, (J.cl(u, 0.0, 1.0) * 0.6)) if (u > -0.2) else B)
	m.loft([[-0.86, 0.09, 0.05, 0.0], [-0.68, 0.19, 0.15, 0.0], [-0.35, 0.27, 0.29, 0.0], [0.0, 0.25, 0.28, 0.01], [0.4, 0.15, 0.18, 0.03], [0.75, 0.06, 0.08, 0.05], [0.92, 0.03, 0.05, 0.06]], f_1)
	var f_3 = func(a=null, b=null, _p4=null):
		return (A if (b > -0.1) else B)
	m.ball([0.0, 0.0, -0.84], [0.66, 0.075, 0.17], f_3, 10.0, 19.0)
	var f_5 = func(s=null, _p6=null, _p7=null):
		var f_8 = func(a_2=null, b_2=null, _p9=null):
			return (K if (b_2 > 0.45) else J.WHITE)
		m.ball([(0.63 * s), 0.02, -0.88], 0.085, f_8)
		m.ball([(0.66 * s), 0.02, -0.94], 0.052, J.INK, 6.0, 9.0)
		m.fin([[(0.22 * s), -0.1, -0.32], [(0.78 * s), -0.3, 0.12], [(0.6 * s), -0.25, 0.16], [(0.22 * s), -0.14, -0.02]], A, K)
		var i = 0.0
		while (i < 4.0):
			m.fin([[(0.262 * s), 0.09, (-0.33 + (i * 0.055))], [(0.268 * s), -0.08, (-0.31 + (i * 0.055))], [(0.262 * s), -0.08, (-0.295 + (i * 0.055))]], J.INK)
			i += 1.0
	J.both(f_5)
	var i_2 = -4.0
	while (i_2 <= 4.0):
		m.fin([[((i_2 * 0.035) - 0.017), -0.09, -0.72], [((i_2 * 0.035) + 0.017), -0.09, -0.72], [(i_2 * 0.035), -0.15, -0.73]], J.TOOTH)
		i_2 += 1.0
	m.fin([[0.0, 0.24, -0.2], [0.0, 0.72, 0.1], [0.0, 0.62, 0.14], [0.0, 0.24, 0.14]], A, K)
	m.fin([[0.0, 0.06, 0.82], [0.0, 0.68, 1.28], [0.0, 0.52, 1.24], [0.0, 0.12, 1.0], [0.0, -0.28, 1.12], [0.0, -0.2, 0.98]], A, K)
	m.fin([[0.0, 0.13, 0.5], [0.0, 0.25, 0.68], [0.0, 0.1, 0.66]], A, K)


static func make_puffer(m):
	var A = J.hex("#e3aa25")
	var B = J.hex("#fff3cf")
	var K = J.hex("#6b4313")
	var f_1 = func(t=null, u=null, p=null):
		if (u < -0.15):
			return B
		var s = (sin(((J.at(p, 2) * 13.0) + 1.0)) * sin(((J.at(p, 0) * 11.0) + (J.at(p, 1) * 4.0))))
		return (K if (s > 0.38) else A)
	m.loft([[-0.62, 0.1, 0.09, 0.0], [-0.55, 0.24, 0.22, 0.0], [-0.35, 0.45, 0.43, 0.0], [0.0, 0.54, 0.52, 0.0], [0.32, 0.4, 0.4, 0.02], [0.55, 0.14, 0.15, 0.03], [0.72, 0.05, 0.09, 0.03]], f_1)
	var i = 0.0
	while (i < 46.0):
		var a = (i * 2.4)
		var z = (-0.38 + ((i / 46.0) * 0.8))
		var r = (sqrt(maxf(0.0, (1.0 - pow((z / 0.62), 2.0)))) * 0.53)
		var c = cos(a)
		var s_2 = sin(a)
		if ((((z < -0.2) and (absf(c) > 0.5)) and (s_2 > -0.2)) and (s_2 < 0.7)):
			i += 1.0
			continue
		m.cone([((c * r) * 0.95), ((s_2 * r) * 0.93), z], [(c * (r + 0.17)), (s_2 * (r + 0.17)), (z * 1.15)], 0.035, 0.002, (B if (s_2 < -0.15) else A), 5.0, 0.0, J.WHITE)
		i += 1.0
	var f_2 = func(s_3=null, _p3=null, _p4=null):
		m.fin([[(0.48 * s_3), -0.02, -0.05], [(0.82 * s_3), 0.12, 0.1], [(0.86 * s_3), -0.05, 0.16], [(0.76 * s_3), -0.2, 0.14], [(0.47 * s_3), -0.12, 0.05]], J.hex("#f7d867"), K)
		m.box([(0.005 if (s_3 > 0.0) else -0.07), -0.1, -0.67], [(0.07 if (s_3 > 0.0) else -0.005), 0.02, -0.6], J.TOOTH)
	J.both(f_2)
	m.fin([[0.0, 0.03, 0.65], [0.0, 0.3, 0.98], [0.0, 0.03, 1.02], [0.0, -0.24, 0.98]], A, K)
	m.fin([[0.0, 0.38, 0.28], [0.0, 0.64, 0.5], [0.0, 0.3, 0.52]], A, K)
	J.eyes(m, 0.27, 0.2, -0.42, 0.13, A, J.INK, 0.3)


static func make_angler(m):
	var A = J.hex("#4b3168")
	var B = J.hex("#81598f")
	var K = J.hex("#24163a")
	var f_1 = func(t=null, u=null, p=null):
		return J.mix((A if (u > -0.3) else B), K, (0.35 + (0.35 * sin(((J.at(p, 2) * 19.0) + (J.at(p, 1) * 13.0))))))
	m.loft([[-0.66, 0.3, 0.09, 0.12], [-0.55, 0.41, 0.3, 0.07], [-0.25, 0.47, 0.47, 0.03], [0.1, 0.36, 0.38, 0.03], [0.45, 0.18, 0.2, 0.04], [0.72, 0.06, 0.08, 0.04]], f_1)
	var f_2 = func(a=null, b=null, _p3=null):
		return (J.hex("#d6456b") if (b > 0.25) else B)
	m.ball([0.0, -0.2, -0.5], [0.4, 0.15, 0.3], f_2, 8.0, 17.0)
	m.ball([0.0, 0.0, -0.6], [0.33, 0.13, 0.1], J.hex("#5c1230"), 6.0, 13.0)
	var i = 0.0
	while (i < 9.0):
		var x = ((i - 4.0) * 0.085)
		var z = (-0.76 + (absf(x) * 0.4))
		m.cone([x, -0.13, z], [(x * 1.05), (0.07 + (fmod(i, 2.0) * 0.07)), (z - 0.03)], 0.025, 0.002, J.TOOTH, 5.0)
		if J.t(fmod(i, 2.0)):
			m.cone([(x * 0.9), 0.17, (z + 0.08)], [x, -0.05, (z - 0.01)], 0.022, 0.002, J.TOOTH, 5.0)
		i += 1.0
	var q = [0.0, 0.45, -0.3]
	var i_2 = 1.0
	while (i_2 <= 7.0):
		var t_2 = (i_2 / 7.0)
		var n = [0.0, (0.45 + (sin((t_2 * 2.3)) * 0.42)), (-0.3 - (t_2 * 0.72))]
		m.cone(q, n, 0.025, 0.022, A, 6.0)
		q = n
		i_2 += 1.0
	m.ball(q, 0.085, [0.65, 1.0, 0.8], 8.0, 13.0, 1.0)
	var f_4 = func(s=null, _p5=null, _p6=null):
		m.fin([[(0.34 * s), -0.08, 0.05], [(0.68 * s), 0.08, 0.24], [(0.72 * s), -0.1, 0.3], [(0.62 * s), -0.26, 0.26], [(0.32 * s), -0.2, 0.15]], B, K)
	J.both(f_4)
	m.fin([[0.0, 0.05, 0.65], [0.0, 0.36, 1.02], [0.0, 0.05, 1.08], [0.0, -0.28, 1.02]], B, K)
	m.fin([[0.0, 0.36, 0.1], [0.0, 0.62, 0.32], [0.0, 0.55, 0.46], [0.0, 0.2, 0.45]], B, K)
	J.eyes(m, 0.25, 0.3, -0.5, 0.085, K, J.hex("#0a3a34"), 0.3)


static func make_eel(m):
	m.aux = J.tail_aux(-0.6, 1.1)
	var A = J.hex("#2b4a45")
	var B = J.hex("#e88b3d")
	var G = [0.35, 1.0, 0.9, 0.85]
	var f_1 = func(t=null, u=null, _p2=null):
		return (B if (u < -0.45) else (G if ((absf((u - 0.1)) < 0.2) and (sin((t * 46.0)) > -0.2)) else A))
	m.loft([[-0.95, 0.05, 0.05, 0.0], [-0.82, 0.16, 0.13, 0.0], [-0.6, 0.19, 0.17, 0.0], [-0.2, 0.17, 0.18, 0.0], [0.3, 0.15, 0.17, 0.0], [0.8, 0.11, 0.14, 0.0], [1.25, 0.05, 0.09, 0.0], [1.5, 0.01, 0.03, 0.0]], f_1, 48.0)
	var F = J.hex("#1b8f84")
	var i = 0.0
	while (i < 16.0):
		var z = (-0.45 + (i * 0.12))
		m.fin([[0.0, -0.1, z], [0.0, (-0.3 + ((0.05 * (i - 12.0)) if (i > 12.0) else 0.0)), (z + 0.03)], [0.0, (-0.3 + ((0.05 * (i - 11.0)) if (i > 12.0) else 0.0)), (z + 0.15)], [0.0, -0.1, (z + 0.12)]], F, [0.4, 1.0, 0.9])
		if (i > 2.0):
			m.fin([[0.0, 0.12, z], [0.0, (0.24 - (i * 0.004)), (z + 0.03)], [0.0, (0.24 - (i * 0.004)), (z + 0.15)], [0.0, 0.1, (z + 0.12)]], F, [0.4, 1.0, 0.9])
		i += 1.0
	var f_3 = func(s=null, _p4=null, _p5=null):
		m.fin([[(0.17 * s), -0.03, -0.52], [(0.38 * s), 0.03, -0.36], [(0.36 * s), -0.14, -0.32], [(0.16 * s), -0.08, -0.42]], F, [0.4, 1.0, 0.9])
	J.both(f_3)
	var i_2 = -3.0
	while (i_2 <= 3.0):
		m.cone([(i_2 * 0.035), -0.035, -0.9], [(i_2 * 0.035), -0.1, -0.92], 0.012, 0.002, J.TOOTH, 4.0)
		i_2 += 1.0
	J.eyes(m, 0.12, 0.1, -0.78, 0.06, A, J.INK, 0.3)


static func make_flying(m):
	var A = J.hex("#2a7fc4")
	var B = J.hex("#eef6f7")
	var K = J.hex("#174f86")
	var W = J.hex("#ffd35c")
	var f_1 = func(t=null, u=null, _p2=null):
		return (A if (u > 0.05) else (W if (u > -0.12) else B))
	m.loft([[-0.85, 0.03, 0.03, 0.0], [-0.7, 0.13, 0.13, 0.0], [-0.35, 0.2, 0.21, 0.0], [0.05, 0.18, 0.19, 0.0], [0.45, 0.1, 0.12, 0.0], [0.75, 0.04, 0.06, 0.0], [0.85, 0.02, 0.05, 0.0]], f_1)
	var f_3 = func(s=null, _p4=null, _p5=null):
		var r = [(0.17 * s), 0.05, -0.4]
		var e = [[(1.05 * s), 0.3, -0.28], [(1.2 * s), 0.32, -0.08], [(1.02 * s), 0.26, 0.12], [(0.78 * s), 0.2, 0.27], [(0.5 * s), 0.13, 0.33], [(0.17 * s), 0.04, 0.1]]
		m.fin(J.cat([[r], e]), K, [0.62, 0.88, 0.98])
		for e_6 in e:
			var q = e_6
			m.cone(r, q, 0.014, 0.005, K, 4.0)
		m.fin([[(0.1 * s), -0.12, 0.2], [(0.42 * s), -0.22, 0.42], [(0.3 * s), -0.2, 0.55], [(0.08 * s), -0.1, 0.42]], K, W)
	J.both(f_3)
	m.fin([[0.0, 0.02, 0.78], [0.0, 0.36, 1.1], [0.0, 0.05, 0.95], [0.0, -0.5, 1.22]], A, W)
	m.fin([[0.0, 0.15, 0.3], [0.0, 0.36, 0.46], [0.0, 0.1, 0.6]], A, W)
	J.eyes(m, 0.125, 0.07, -0.6, 0.095, K, J.INK, 0.4)


static func make_gold(m):
	var A = J.hex("#ff8a1c")
	var B = J.hex("#ffe29a")
	var K = J.hex("#e2510f")
	var V = J.hex("#ffd2a0")
	var f_1 = func(t=null, u=null, p=null):
		var s = (sin((J.at(p, 2) * 30.0)) * sin(((J.at(p, 1) * 26.0) + (floorf((J.at(p, 2) * 9.5)) * PI))))
		return (B if (u < -0.5) else (J.mix(A, B, 0.35) if (s > 0.55) else J.mix(A, K, J.cl((u * 0.7), 0.0, 1.0))))
	m.loft([[-0.7, 0.07, 0.07, 0.0], [-0.58, 0.2, 0.2, 0.0], [-0.3, 0.35, 0.4, 0.02], [0.05, 0.36, 0.43, 0.02], [0.35, 0.2, 0.25, 0.03], [0.6, 0.07, 0.1, 0.04]], f_1)
	var f_2 = func(s_2=null, _p3=null, _p4=null):
		m.fin([[(0.02 * s_2), 0.05, 0.52], [(0.12 * s_2), 0.62, 0.95], [(0.22 * s_2), 0.6, 1.25], [(0.24 * s_2), 0.25, 1.35], [(0.26 * s_2), -0.1, 1.42], [(0.24 * s_2), -0.45, 1.3], [(0.12 * s_2), -0.5, 1.0]], A, V)
		m.fin([[(0.33 * s_2), -0.1, -0.12], [(0.68 * s_2), -0.05, 0.12], [(0.7 * s_2), -0.26, 0.22], [(0.52 * s_2), -0.36, 0.18], [(0.3 * s_2), -0.2, 0.02]], A, V)
	J.both(f_2)
	m.fin([[0.0, 0.38, -0.15], [0.0, 0.78, 0.05], [0.0, 0.8, 0.25], [0.0, 0.6, 0.42], [0.0, 0.25, 0.35]], K, V)
	m.fin([[0.0, -0.36, 0.12], [0.0, -0.62, 0.4], [0.0, -0.2, 0.42]], K, V)
	m.ball([0.0, -0.05, -0.7], [0.09, 0.06, 0.05], K, 6.0, 11.0)
	J.eyes(m, 0.25, 0.12, -0.46, 0.15, A, J.INK, 0.42)


static func make_blob(m):
	var A = J.hex("#eba0a4")
	var B = J.hex("#f9ccc6")
	var K = J.hex("#c46f7d")
	var f_1 = func(t=null, u=null, p=null):
		return J.mix((A if (u > -0.4) else B), K, (0.18 + ((0.18 * sin((J.at(p, 0) * 9.0))) * sin((J.at(p, 2) * 8.0)))))
	m.loft([[-0.73, 0.05, 0.03, -0.06], [-0.69, 0.2, 0.13, -0.055], [-0.62, 0.34, 0.24, -0.05], [-0.52, 0.48, 0.38, -0.03], [-0.25, 0.58, 0.5, 0.0], [0.08, 0.48, 0.42, 0.0], [0.4, 0.26, 0.24, -0.02], [0.68, 0.08, 0.1, -0.02]], f_1)
	m.ball([0.0, 0.0, -0.7], [0.16, 0.21, 0.17], B, 8.0, 13.0)
	m.ball([0.0, -0.14, -0.77], [0.13, 0.11, 0.1], J.hex("#f7b9b5"), 8.0, 13.0)
	var i = 0.0
	while (i < 8.0):
		var f_2 = func(t_2=null, _p3=null, _p4=null):
			var a = (((t_2 / 8.0) - 0.5) * 2.0)
			return [(a * 0.42), (-0.24 - ((a * a) * 0.14)), (-0.66 + (absf(a) * 0.17))]
		var f = f_2
		m.cone(f.call(i), f.call((i + 1.0)), 0.045, 0.045, K, 7.0)
		i += 1.0
	var f_5 = func(s=null, _p6=null, _p7=null):
		m.fin([[(0.48 * s), -0.12, 0.02], [(0.8 * s), -0.05, 0.2], [(0.82 * s), -0.25, 0.26], [(0.66 * s), -0.36, 0.22], [(0.42 * s), -0.24, 0.14]], A, K)
	J.both(f_5)
	m.fin([[0.0, 0.0, 0.6], [0.0, 0.26, 0.95], [0.0, -0.02, 1.02], [0.0, -0.28, 0.95]], A, K)
	J.eyes(m, 0.27, 0.19, -0.53, 0.1, A, J.INK, 0.05)
