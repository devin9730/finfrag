// The front glass: algae that grows in patches and can be wiped off, and a little shine.
// The algae picture has 12 x 8 points, one for each patch that AquaSim keeps. AquaView copies them into it every frame,
// and the smooth filter between the points together with the noise below makes them look like growing spots.
// Wiping with the sponge lowers the patches near it, see AquaView._wipe().
// The shine is two slanted streaks of light that stay where they are, so that one can tell there is glass at all.
// Change the last number of the smoothstep to make the edges of the spots softer or harder.
// All shaders of the aquarium start with common.gdshaderinc: lin() turns the finished colour into what this version of
// Godot expects, ca() is the moving net of light, and fogc() lets things fade into the colour of the water.
// fin_now is the clock shared by every shader, in seconds. AquaView sets it once a frame while the aquarium is open,
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
#include "common.gdshaderinc"

uniform sampler2D algae : filter_linear, repeat_disable; // how green each patch of the glass is
varying vec2 at;

void vertex() {
	at = VERTEX.xy;
}

float h(vec2 z) {
	return fract(sin(dot(z, vec2(12.99, 78.23))) * 43758.5);
}

float ns(vec2 z) {
	vec2 i = floor(z);
	vec2 f = fract(z);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	float g = texture(algae, vec2(UV.x, UV.y)).r;
	float spots = ns(at * 2.2) * 0.5 + ns(at * 6.0) * 0.32 + ns(at * 17.0) * 0.18;
	float a = smoothstep(1.02 - g * 1.05, 1.35 - g * 1.05, spots + 0.32) * min(1.0, g * 2.5);
	vec3 green = mix(vec3(0.16, 0.3, 0.07), vec3(0.36, 0.5, 0.14), ns(at * 9.0));
	float shine = (1.0 - smoothstep(0.25, 0.5, abs(at.x + at.y * 0.5 + 4.6))) * 0.06 + (1.0 - smoothstep(0.05, 0.2, abs(at.x + at.y * 0.5 + 3.7))) * 0.05;
	float alpha = clamp(a * 0.86, 0.0, 1.0);
	ALBEDO = lin(mix(vec3(1.0), green, alpha / max(0.001, alpha + shine)));
	ALPHA = clamp(alpha + shine * (1.0 - alpha), 0.0, 1.0);
}
