// The coloured line round a fish. The fish is drawn eight times, each time a little to another side, and only where
// its own number is not in the stencil yet. View._marked() puts that number in, one copy of this shader for each fish.
// The first of the eight that covers a point also leaves the number there, so a half see-through line stays even.
// The line is as wide on the screen near by as far away, down to a limit, and fades with the water like its fish.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "common.gdshaderinc"

uniform vec4 colour = vec4(1.0);
uniform float wide = 2.5; // in pixels on a screen 1080 pixels high
uniform vec4 wig = vec4(0.0); // the same movement as in model.gdshader

varying float far;

void vertex() {
	vec3 a = VERTEX;
	a.x += sin(wig.x - VERTEX.z * wig.z) * wig.y * UV.x;
	vec4 v = MODELVIEW_MATRIX * vec4(a, 1.0);
	far = -v.z;
	float turn = float(INSTANCE_ID) * 0.7853982;
	float px = wide * VIEWPORT_SIZE.y / 1080.0 * clamp(14.0 / max(far, 0.1), 0.45, 1.0);
	POSITION = PROJECTION_MATRIX * v;
	POSITION.xy += vec2(cos(turn), sin(turn)) * max(px, 0.75) * 2.0 / VIEWPORT_SIZE * POSITION.w;
}

void fragment() {
	ALBEDO = lin(colour.rgb);
	ALPHA = colour.a * exp(-far * fin_den * 0.8);
}
