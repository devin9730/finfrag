# What the player has chosen, kept in settings.cfg in Godot's folder for this game.
class_name Settings
extends RefCounted

const FILE := "user://settings.cfg"

var sens := 2.2 # mouse speed
var fov := 100.0
var vol := 0.7
var music := 0.35
var res := 1.0 # picture size
var full := false # full screen
var crt := true
var xh := 0 # crosshair template, see Hud.CROSSHAIRS
var xo := 1.0 # its opacity
var xs := 1.0 # its size
var xc := 0 # its colour, see Hud.COLOURS
var xl := true # its outline
var lc := 0 # colour of the line round other fish, see Menu.LINES. The last one is each fish its own
var lo := 0.8 # how solid that line is
var lw := 2.5 # how wide
var scene := 3 # the arena behind the menu, or -1 for the one you play in
var fish := 0
var looks := {} # what each kind of fish wears: {"gold": {"hat": "crown"}}
var name := ""
var map := 0
var mode := "ffa"
var bots := 5
var skill := 1
var limit := 20
var fill := true
var address := "" # the last network address you joined
var service := "" # address of the online room service

const LIMITS := {
	"sens": [0.4, 7.0], "fov": [75.0, 125.0], "vol": [0.0, 1.0], "music": [0.0, 1.0], "res": [0.25, 1.0], "xh": [0, 11],
	"xo": [0.1, 1.0], "xs": [0.5, 2.0], "xc": [0, 7], "lc": [0, 7], "lo": [0.0, 1.0], "lw": [1.0, 6.0], "scene": [-1, 10], "fish": [0, 7], "map": [0, 10], "bots": [1, 11], "skill": [0, 3], "limit": [10, 50],
}
const ALL := ["sens", "fov", "vol", "music", "res", "full", "crt", "xh", "xo", "xs", "xc", "xl", "lc", "lo", "lw", "scene", "fish", "looks", "name", "map", "mode", "bots", "skill", "limit", "fill", "address", "service"]


func read() -> void:
	var f := ConfigFile.new()
	if f.load(FILE) == OK:
		for k in ALL:
			var v = f.get_value("finfrag", k, get(k))
			if typeof(v) != typeof(get(k)):
				continue
			if LIMITS.has(k):
				if v is float and not is_finite(v):
					continue
				v = clamp(v, LIMITS[k][0], LIMITS[k][1])
			set(k, v)
	if not mode in ["ffa", "team", "harpoon", "race"]:
		mode = "ffa"
	if not limit in [10, 20, 30, 50]:
		limit = 20
	name = name.left(16)
	if service == "": # the room service you set up with the first version of Finfrag
		service = good_address(FileAccess.get_file_as_string(old_file()) if FileAccess.file_exists(old_file()) else "")


static func old_file() -> String:
	return OS.get_config_dir() + "/Finfrag/online.txt"


# "" when s is not the address of a room service
static func good_address(s: String) -> String:
	s = s.strip_edges().to_lower().trim_suffix("/")
	var r := RegEx.create_from_string("^(https://[a-z0-9.-]+|http://localhost:[0-9]+)$")
	return s if r.search(s) != null else ""


func write() -> void:
	var f := ConfigFile.new()
	for k in ALL:
		f.set_value("finfrag", k, get(k))
	f.save(FILE)
