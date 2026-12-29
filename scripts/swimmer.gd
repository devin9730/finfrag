# One fish in a match, whoever is steering it.
class_name Swimmer
extends RefCounted

var id := 0
var fi := 0 # which kind of fish
var f: Dictionary
var name := ""
var bot := false
var nid := 0 # network id of a player on another computer, on the host only
var team := 0
var gone := false

var p := Vector3.ZERO
var v := Vector3.ZERO
var yaw := 0.0
var pitch := 0.0
var ground := false
var wall := 0.0
var step := 0.0 # smooths stairs for the eye
var wig := 0.0

var hp := 100.0
var ar := 0.0
var has := PackedByteArray()
var am := PackedFloat32Array()
var w := 1
var want := 1
var prev := -1
var sw := 0.0
var cool := 0.0
var mz := 0.0
var kick := 0.0
var emp := 0.0

var dead := true
var rt := 0.0
var re := false # a player elsewhere asked to come back
var safe := 0.0
var fz := 0.0
var ab := 0.0
var cloak := 0.0
var scent := 0.0
var puff := 0.0
var dash := 0.0
var flop := 0.0
var glide := 0.0
var gliding := false
var pad_t := 0.0
var trail := 0.0
var burn := 0.0
var flash := 0.0
var rammed: Array = []
var hist: Array = [] # [place, health] four times a second
var hist_t := 0.0
var decay := 0.0

var frags := 0
var deaths := 0
var rounds := 0
var shots := 0
var hits := 0
var streak := 0
var multi := 0
var multi_t := -99.0
var rail_run := 0
var lead := -1
var last: Swimmer = null
var last_t := -99.0
var hurt_t := -9.0
var swap_t := -99.0
var next_fish := -1
var wear := {} # hat, glasses and trail, see Wardrobe
var next_wear := {}
var killer: Swimmer = null
var died_at := Vector3.ZERO

# network
var sq := 0
var age := 0.0
var so := Vector3.ZERO
var past: Array = [] # [time, place] on the host, for judging shots fairly
var snaps: Array = [] # [time, place, speed, yaw, pitch] on a guest

# light where the fish is, refreshed now and then
var lit := Vector3.ONE
var lit_t := -9.0

var ai := Brain.new()


class Brain:
	var ran := false # from the thing in The Mall
	var path: Array = []
	var pi := 0
	var gt := 0.0
	var next := 0.0
	var used := false
	var scan := 0.0
	var tgt: Swimmer = null
	var vis: Swimmer = null
	var see := 0.0
	var lost := 0.0
	var st := 1.0
	var st_t := 0.0
	var fight := false
	var hop := false
	var stuck := 0.0
	var ey := 0.0
	var ep := 0.0
	var ex := 0.0
	var ez := 0.0
	var et := 0.0
	var wt := 0.0


func eye() -> Vector3:
	return p + Vector3(0, 1.42, 0)


func mid() -> Vector3:
	return p + Vector3(0, 0.95, 0)


static func dir(y: float, x: float) -> Vector3:
	return Vector3(-sin(y) * cos(x), sin(x), -cos(y) * cos(x))


func aim() -> Vector3:
	return dir(yaw, pitch)


func side() -> Vector3:
	return Vector3(cos(yaw), 0, -sin(yaw))
