// Fish, eggs and everything solid that needs one of the special looks of the aquarium.
// The colours are worked out in aqua_fish.gdshaderinc by shade(), which the see-through twin of this file uses as well:
//   look 0  the fish as it is
//   look 1  reverse: every colour is turned into its opposite
//   look 2  holographic: foil whose colours slide over the body as the fish turns, with fine lines and sparks
//   look 3  ghost: pale blue, faintly glowing. Drawn with aqua_ghost.gdshader
//   look 4  an egg, which can crack and let out its inner light
// grey takes the colour out of fish that mourn, are ill or have died. tint flashes red after a fight.
// amb is the light in the room: a little blue and darker at night, and dimmer when the water is dirty.
// wig moves the body: how far along the beat is, how strong it is and how many waves fit on the fish. The model says
// in UV.x how much each point takes part, from nothing at the head to everything at the tail.
// The haze of the water comes from fogc() in common.gdshaderinc. AquaView makes it thicker and greener with the dirt.
// Everything is unshaded in Godot's sense: the light is computed here, so the tank looks the same on every computer.
// All shaders of the aquarium start with common.gdshaderinc: lin() turns the finished colour into what this version of
// Godot expects, ca() is the moving net of light, and fogc() lets things fade into the colour of the water.
// fin_now is the clock shared by every shader, in seconds. AquaView sets it once a frame while the aquarium is open,
shader_type spatial;
render_mode unshaded, cull_disabled;
#include "common.gdshaderinc"
#include "aqua_fish.gdshaderinc"

varying vec3 p;
varying vec3 q0;
varying vec3 n0;
varying vec4 c0;

void vertex() {
	q0 = VERTEX;
	VERTEX.x += sin(wig.x - VERTEX.z * wig.z) * wig.y * UV.x;
	p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	n0 = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	c0 = COLOR;
}

void fragment() {
	ALBEDO = lin(haze(shade(CAMERA_POSITION_WORLD, p, q0, n0, c0), p, CAMERA_POSITION_WORLD));
}
