// The dark red smoke that drifts over the arena behind the menu. It is thin in the middle, where the arena should show,
// and thick at the edges and behind the lists. heat makes it redder, thick makes everything darker.
shader_type canvas_item;

uniform float thick = 0.55;
uniform float heat = 1.0;
uniform float lean = 0.0; // -1 keeps the right half clear, 0 the middle
varying vec2 at;

float h(vec2 z) {
	return fract(sin(dot(z, vec2(12.99, 78.23))) * 43758.5);
}

float ns(vec2 z) {
	vec2 i = floor(z);
	vec2 f = fract(z);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}

float cloud(vec2 z) {
	return ns(z) * 0.5 + ns(z * 2.1 + 3.7) * 0.28 + ns(z * 4.3 + 9.1) * 0.15 + ns(z * 8.9) * 0.07;
}

void fragment() {
	vec2 q = UV * vec2(3.2, 1.8);
	float drift = cloud(q + vec2(TIME * 0.035, -TIME * 0.05));
	float smoke = cloud(q * 1.5 + drift * 1.8 + vec2(-TIME * 0.02, TIME * 0.03));
	vec2 e = (UV - vec2(0.5 - lean * 0.22, 0.5)) * vec2(1.7, 1.9);
	float edge = smoothstep(0.15, 1.05, length(e));
	float ember = pow(smoke, 3.0) * 2.2 * (0.35 + edge);
	vec3 c = mix(vec3(0.03, 0.0, 0.0), vec3(0.62, 0.07, 0.02), clamp(ember * heat, 0.0, 1.0));
	c += vec3(0.9, 0.3, 0.05) * pow(smoke, 9.0) * 3.0 * heat;
	float a = clamp(thick * (0.62 + 0.6 * edge) + smoke * 0.25 * edge, 0.0, 0.96);
	COLOR = vec4(c, a);
}
