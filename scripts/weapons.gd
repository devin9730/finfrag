# The eight weapons. Slot numbers are what the number keys pick, starting from 0.
# To change how a weapon feels, change its row in LIST: cool is the time between shots in seconds, dmg the harm
# of one pellet or blast, and most, gives and tin how much ammo there is.
class_name Weapons
extends RefCounted

const NET := 0
const BUBBLER := 1
const SCATTERSHELL := 2
const URCHIN := 3
const TORPEDO := 4
const EEL := 5
const HARPOON := 6
const PLANKTON := 7

static var LIST: Array[Weapon] = [
	Weapon.new("Net", "#ffd35c", {"cool": 0.5, "melee": 55.0, "reach": 3.1, "most": INF, "gives": INF}),
	Weapon.new("Bubbler", "#ff7fb0", {"cool": 0.1, "dmg": 7.0, "spread": 0.018, "most": 200.0, "gives": 100.0, "tin": 50.0}),
	Weapon.new("Scattershell", "#ff9a3c", {"cool": 0.95, "dmg": 9.0, "pellets": 11, "spread": 0.075, "most": 50.0, "gives": 10.0, "tin": 10.0}),
	Weapon.new("Urchin lobber", "#b98cff", {"cool": 0.8, "dmg": 100.0, "blast": 4.6, "speed": 21.0, "most": 40.0, "gives": 10.0, "tin": 5.0}),
	Weapon.new("Torpedo tube", "#ff4b3a", {"cool": 0.8, "dmg": 100.0, "blast": 3.9, "speed": 29.0, "most": 50.0, "gives": 10.0, "tin": 5.0}),
	Weapon.new("Eel cable", "#6ff5e4", {"cool": 0.05, "dmg": 7.0, "reach": 23.0, "most": 200.0, "gives": 100.0, "tin": 60.0}),
	Weapon.new("Harpoon gun", "#8dff6b", {"cool": 1.5, "dmg": 95.0, "most": 40.0, "gives": 10.0, "tin": 5.0}),
	Weapon.new("Plankton blaster", "#59b6ff", {"cool": 0.1, "dmg": 19.0, "blast": 1.1, "speed": 52.0, "most": 200.0, "gives": 50.0, "tin": 30.0}),
]


class Weapon:
	var name: String
	var colour: Color
	var cool := 0.5 # seconds between shots
	var dmg := 0.0
	var melee := 0.0
	var reach := 140.0
	var spread := 0.0
	var pellets := 1
	var blast := 0.0 # radius of the explosion
	var speed := 0.0 # above zero for things that fly
	var most := 0.0 # most ammo you can carry
	var gives := 0.0 # ammo that comes with the weapon
	var tin := 0.0 # ammo in a box

	func _init(n: String, c: String, v: Dictionary) -> void:
		name = n
		colour = Color.html(c)
		for k in v:
			set(k, v[k])
