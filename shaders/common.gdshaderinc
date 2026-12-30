// Shared by everything drawn in the arena. Colours are worked out as they should appear on screen and
// turned into what Godot expects at the very end by lin().
global uniform vec3 fin_fog;
global uniform float fin_den;
global uniform float fin_now;
global uniform float fin_dark;
global uniform float fin_dim; // 1 with the lights on, less when they fail
global uniform vec4 fin_tp; // your flashlight: where it is and how strong
global uniform vec3 fin_td; // and where it points
global uniform float fin_raw; // 1 when this version of Godot shows colours exactly as a shader gives them, see View.check_colours()
global uniform vec4 fin_lp0;
global uniform vec4 fin_lp1;
global uniform vec4 fin_lp2;
global uniform vec4 fin_lp3;
global uniform vec4 fin_lp4;
global uniform vec4 fin_lp5;
global uniform vec4 fin_lp6;
global uniform vec4 fin_lp7;
global uniform vec4 fin_lc0;
global uniform vec4 fin_lc1;
global uniform vec4 fin_lc2;
global uniform vec4 fin_lc3;
global uniform vec4 fin_lc4;
global uniform vec4 fin_lc5;
global uniform vec4 fin_lc6;
global uniform vec4 fin_lc7;

vec3 lin(vec3 c) {
	if (fin_raw > 0.5) return c;
	return pow((max(c, vec3(0.0)) + 0.055) / 1.055, vec3(2.4));
}

vec3 one_light(vec4 at, vec4 colour, vec3 p, vec3 n) {
	if (at.w <= 0.0) return vec3(0.0);
	vec3 d = at.xyz - p;
	float l = length(d);
	float a = max(0.0, 1.0 - l / at.w);
	return colour.rgb * a * a * (0.35 + 0.65 * max(0.0, dot(n, d / max(l, 0.01))));
}

// light from shots, blasts, plankton and the like
vec3 dyn(vec3 p, vec3 n) {
	return one_light(fin_lp0, fin_lc0, p, n) + one_light(fin_lp1, fin_lc1, p, n) + one_light(fin_lp2, fin_lc2, p, n) + one_light(fin_lp3, fin_lc3, p, n) + one_light(fin_lp4, fin_lc4, p, n) + one_light(fin_lp5, fin_lc5, p, n) + one_light(fin_lp6, fin_lc6, p, n) + one_light(fin_lp7, fin_lc7, p, n);
}

// the round spot of the flashlight, brightest in the middle, with a faint ring round it
vec3 torch(vec3 p, vec3 n) {
	if (fin_tp.w <= 0.0) return vec3(0.0);
	vec3 d = p - fin_tp.xyz;
	float l = length(d);
	d /= max(l, 0.01);
	float c = dot(d, fin_td);
	float spot = smoothstep(0.86, 0.955, c) * 0.55 + smoothstep(0.95, 0.99, c) * 0.75 + smoothstep(0.55, 0.9, c) * 0.05;
	float far = max(0.0, 1.0 - l / 42.0);
	return vec3(1.25, 1.15, 0.92) * fin_tp.w * spot * far * far * (0.4 + 0.6 * max(0.0, -dot(n, d))) * 1.5;
}

// everything fades into the colour of the water
vec3 fogc(vec3 c, vec3 p, vec3 eye) {
	float d = length(p - eye);
	float f = 1.0 - exp(-d * fin_den);
	f = max(f, smoothstep(-6.0, -24.0, p.y) * 0.95);
	vec3 fc = fin_fog * (1.0 + clamp((p.y - eye.y) / max(d, 1.0), -0.7, 1.0) * 0.5);
	return mix(c, fc, clamp(f, 0.0, 1.0));
}

// the moving net of light that water throws on things
float ca(vec2 p, float t) {
	for (int i = 0; i < 3; i++) {
		float k = float(i);
		p += 0.75 * vec2(sin(p.y * 1.35 + t * 0.8 + k * 1.7), cos(p.x * 1.15 - t * 0.7 + k * 2.3));
	}
	return pow(1.0 - abs(sin(p.x) * cos(p.y)), 7.0);
}
