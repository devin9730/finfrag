# The numbers behind The Aquarium. Change these to make it kinder, richer or crueller.
class_name AquaData
extends RefCounted

const MINUTE := 60.0
const HOUR := 3600.0
const DAY := 86400.0

const HATCH := 5 * MINUTE # from placing an egg until it is ready
const GROW := HOUR # from hatching to full size, as long as the fish is not hungry
const HUNGRY_AFTER := 48 * HOUR # from full to starving
const PELLET := 0.08 # how much one pellet fills a fish
const ROOM := 14 # fish and eggs that fit into the tank

const RARITY := ["Common", "Ultra rare", "Mythic"]
const RARITY_COLOURS := ["#fff6dc", "#c58cff", "#ffc62e"]
const ODDS := [93.5, 6.0, 0.5] # percent, shared by the species of each kind

# likes and dislikes are what a species thinks of others. size is how big it is when grown
const SPECIES := [
	{"id": "gold", "name": "Goldfish", "rare": 0, "size": 0.85, "speed": 1.0, "likes": ["gold", "blob", "flying"], "hates": ["hammer", "angler"], "bio": "Forgives everything, mostly by accident."},
	{"id": "blob", "name": "Blobfish", "rare": 0, "size": 0.8, "speed": 0.55, "likes": ["gold", "puffer", "blob"], "hates": ["sword"], "bio": "Happy on the bottom. Happy anywhere, probably."},
	{"id": "puffer", "name": "Pufferfish", "rare": 0, "size": 0.75, "speed": 0.75, "likes": ["blob", "lion"], "hates": ["hammer", "eel"], "bio": "Small, round and easily offended."},
	{"id": "flying", "name": "Flying fish", "rare": 0, "size": 0.85, "speed": 1.3, "likes": ["gold", "sword"], "hates": ["angler", "eel"], "bio": "Keeps looking at the lid."},
	{"id": "hammer", "name": "Hammerhead", "rare": 0, "size": 1.1, "speed": 1.05, "likes": ["sword", "hammer"], "hates": ["puffer", "lion", "gold"], "bio": "Sees everyone. Trusts few of them."},
	{"id": "sword", "name": "Swordfish", "rare": 0, "size": 1.05, "speed": 1.45, "likes": ["flying", "hammer"], "hates": ["blob", "eel"], "bio": "Would like a longer tank, please."},
	{"id": "eel", "name": "Electric eel", "rare": 1, "size": 1.0, "speed": 0.9, "likes": ["angler", "eel"], "hates": ["sword", "puffer"], "bio": "Keeps to itself. Everyone prefers it that way."},
	{"id": "angler", "name": "Anglerfish", "rare": 1, "size": 0.9, "speed": 0.7, "likes": ["eel", "smiler"], "hates": ["gold", "flying"], "bio": "Brings its own light."},
	{"id": "lion", "name": "Lionfish", "rare": 1, "size": 0.9, "speed": 0.75, "likes": ["puffer", "lion"], "hates": ["hammer", "smiler"], "bio": "All fins, all drama, some venom."},
	{"id": "smiler", "name": "The Smiler", "rare": 2, "size": 1.0, "speed": 0.6, "likes": ["angler"], "hates": ["hammer", "sword", "lion"], "bio": "From The Bottom. It is only little. It is still smiling."},
]

# rolled apart from the species. Most fish are plain
const VARIANTS := ["", "ghost", "reverse", "holo"]
const VARIANT_NAMES := {"": "", "ghost": "Ghost", "reverse": "Reverse", "holo": "Holographic"}
const VARIANT_ODDS := {"ghost": 5.0, "reverse": 3.5, "holo": 1.5} # percent
const INHERIT := 0.25 # chance that a child takes after a parent who is not plain

# doubloons for one eaten pellet, before the fish's size is counted
const PAY := [2.0, 5.0, 12.0]
const VARIANT_PAY := {"": 1.0, "ghost": 1.5, "reverse": 1.75, "holo": 3.0}

# a happy fish also earns by itself: this much each time when it is grown, before its size and look are counted
const EARN_EVERY := 10 * MINUTE
const EARN := [1.5, 4.0, 10.0]
const HAPPY := 60.0 # how happy it has to be, out of 100

# hide is how well small fish can hide in it
const DECOR := [
	{"id": "plant", "name": "Plastic plant", "cost": 8, "hide": 0.05, "wide": 0.6, "bio": "It has never been alive."},
	{"id": "sign", "name": "No Fishing sign", "cost": 15, "hide": 0.0, "wide": 0.6, "bio": "They cannot read, but it helps."},
	{"id": "pot", "name": "Broken pot", "cost": 30, "hide": 0.15, "wide": 0.8, "bio": "Sold as broken. Honest, at least."},
	{"id": "wood", "name": "Driftwood", "cost": 70, "hide": 0.12, "wide": 1.3, "bio": "A stick with a story."},
	{"id": "coral", "name": "Coral garden", "cost": 140, "hide": 0.15, "wide": 1.1, "bio": "Bright, branching and lovely to hide in."},
	{"id": "skull", "name": "Giant skull", "cost": 260, "hide": 0.2, "wide": 1.0, "bio": "Nobody asks whose it was."},
	{"id": "chest", "name": "Bubbling chest", "cost": 500, "hide": 0.05, "wide": 0.9, "bio": "Opens, burps, closes. All day."},
	{"id": "diver", "name": "Deep-sea diver", "cost": 950, "hide": 0.05, "wide": 0.7, "bio": "He has been down here a while."},
	{"id": "castle", "name": "Sunken castle", "cost": 1800, "hide": 0.35, "wide": 1.8, "bio": "Every fish's home is one."},
	{"id": "ship", "name": "Pirate shipwreck", "cost": 3500, "hide": 0.4, "wide": 2.7, "bio": "The big one. Where the doubloons came from."},
]
const MOST_DECOR := 16

const NAMES := ["Bubbles", "Sushi", "Gil", "Marlin Brando", "Captain", "Wet Dave", "Pickles", "Admiral", "Noodle", "Susan", "Tuna Turner", "Moby", "Crumb", "Kevin", "Splash", "Biscuit", "Doctor Fin", "Salty", "Pearl", "Chips", "Swim Shady", "Button", "Old Greg", "Turbo", "Mrs. Puddle", "Anchor", "Fishstick", "Blub", "Pasta", "Tiny", "Sir Swims", "Egg", "Olive", "Waffles", "Gary", "Bait"]


static func species(id: String) -> Dictionary:
	for s in SPECIES:
		if s.id == id:
			return s
	return SPECIES[0]


static func decor(id: String) -> Dictionary:
	for d in DECOR:
		if d.id == id:
			return d
	return DECOR[0]


# what two species think of each other, from -1 (hate) to 1 (love)
static func regard(a: String, b: String) -> float:
	var r := 0.0
	for q in [[a, b], [b, a]]:
		var s := species(q[0])
		if q[1] in s.likes:
			r += 0.5
		if q[1] in s.hates:
			r -= 0.5
	return r


static func full_name(id: String, variant: String) -> String:
	var n: String = species(id).name
	if variant == "":
		return n
	if n.begins_with("The "):
		return "The " + VARIANT_NAMES[variant] + " " + n.trim_prefix("The ")
	return VARIANT_NAMES[variant] + " " + n.to_lower()
