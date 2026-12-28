// The room behind the tank and the water in it, painted on one big square behind everything.
// dirt comes from AquaSim.dirt() and turns the water green and murky, night follows the clock of the computer.
// The lamp, the window and the bookshelf are only soft blobs, so that the eye stays on the tank.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
#include "common.gdshaderinc"

uniform float dirt = 0.0;
uniform float night = 0.0;
varying vec3 w;

void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float blob(vec2 z, vec2 o, vec2 r) {
	return 1.0 - smoothstep(0.75, 1.25, length((z - o) / r));
}

void fragment() {
	// painted as if it were on the front glass, so that the water always fills the frame
	vec3 e = CAMERA_POSITION_WORLD;
	vec2 at = e.xy + (w.xy - e.xy) * (e.z - 2.95) / (e.z - w.z);
	vec3 c;
	if (abs(at.x) < 8.75 && at.y > -0.2 && at.y < 9.1) {
		float y = clamp(at.y / 9.0, 0.0, 1.0);
		c = mix(vec3(0.02, 0.17, 0.27), vec3(0.16, 0.62, 0.72), y * y * 0.8 + y * 0.2);
		c += ca(vec2(at.x * 0.55, at.y * 0.4 + fin_now * 0.05), fin_now * 0.7) * vec3(0.1, 0.24, 0.24) * (0.25 + y);
		float ray = sin(at.x * 1.1 + at.y * 0.35 + sin(fin_now * 0.23) * 1.5) * 0.5 + 0.5;
		ray *= sin(at.x * 2.7 + at.y * 0.8 - fin_now * 0.11) * 0.5 + 0.5;
		c += ray * y * vec3(0.12, 0.2, 0.18);
		c = mix(c, vec3(0.17, 0.24, 0.06) * (0.4 + 0.8 * y), dirt * 0.8);
		c *= mix(vec3(1.0), vec3(0.5, 0.56, 0.78), night);
	} else {
		// a cosy room, out of focus
		c = mix(vec3(0.2, 0.13, 0.12), vec3(0.33, 0.23, 0.19), clamp(at.y / 14.0 + 0.3, 0.0, 1.0));
		c = mix(c, vec3(0.95, 0.72, 0.42), blob(at, vec2(-15.0, 9.5), vec2(3.2, 3.4)) * 0.55);
		c = mix(c, vec3(0.45, 0.62, 0.75), blob(at, vec2(16.5, 8.5), vec2(3.6, 5.0)) * (0.65 - 0.5 * night));
		float book = floor(at.x * 1.3);
		float shelf = step(at.y, 14.5) * step(11.6, at.y);
		c = mix(c, vec3(0.3 + 0.3 * fract(book * 0.37), 0.2 + 0.25 * fract(book * 0.71), 0.22 + 0.2 * fract(book * 0.13)), shelf * 0.35);
		c *= mix(vec3(1.0), vec3(0.55, 0.52, 0.66), night);
	}
	ALBEDO = lin(c);
}
