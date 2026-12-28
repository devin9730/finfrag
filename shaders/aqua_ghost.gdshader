// The see-through twin of aqua_fish.gdshader, for ghosts.
// A ghost is thinnest where you look straight at it and densest along its edges, which is what rim is for.
// It writes its depth as well, so that its far side never shines through its near side in patches.
// alpha is how solid it is in the middle. Below about 0.3 one loses sight of small ghosts in front of the sand.
// See aqua_fish.gdshader for what the other values mean. When you change how one of the two moves, change the other in
// the same way, or a ghost would swim differently from everybody else.
// It is drawn after everything solid and before the bubbles, which is set by the render priority in AquaView.thing().
// Only fish use it. Their eyes, when they are separate models as with The Smiler, stay solid on purpose.
// All shaders of the aquarium start with common.gdshaderinc: lin() turns the finished colour into what this version of
// Godot expects, ca() is the moving net of light, and fogc() lets things fade into the colour of the water.
// fin_now is the clock shared by every shader, in seconds. AquaView sets it once a frame while the aquarium is open,
// and View does while it is closed. The arena sets its own water and light again when the aquarium closes.
// To see a change quickly, run the scene test tests/aqua_look.gd: it opens a full tank and hatches an egg.
shader_type spatial;
render_mode unshaded, cull_back, depth_draw_always;
#include "common.gdshaderinc"
#include "aqua_fish.gdshaderinc"

varying vec3 p;
varying vec3 q0;
varying vec3 n0;
varying vec4 c0;

uniform float alpha = 0.45;

void vertex() {
	q0 = VERTEX;
	VERTEX.x += sin(wig.x - VERTEX.z * wig.z) * wig.y * UV.x;
	p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	n0 = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	c0 = COLOR;
}

void fragment() {
	float rim = pow(1.0 - abs(dot(normalize(n0), normalize(CAMERA_POSITION_WORLD - p))), 1.6);
	ALBEDO = lin(haze(shade(CAMERA_POSITION_WORLD, p, q0, n0, c0), p, CAMERA_POSITION_WORLD));
	ALPHA = clamp(alpha * (0.55 + rim), 0.0, 1.0);
}
