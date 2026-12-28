// How the fish of the aquarium are lit, and their holographic, reverse and ghost looks. Shared by the solid and the
// see-through shader so that both always look the same.
uniform vec3 amb = vec3(1.0);
uniform vec4 wig = vec4(0.0);
uniform vec4 tint = vec4(0.0);
uniform float look = 0.0; // 0 plain, 1 reverse, 2 holographic, 3 ghost, 4 an egg
uniform float grey = 0.0; // sad and ill fish lose their colour
uniform float crack = 0.0; // how far an egg has cracked
uniform vec3 inner = vec3(1.0); // the light inside an egg

vec3 rainbow(float h) {
	return clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);
}

float hash3(vec3 a) {
	return fract(sin(dot(a, vec3(12.99, 78.23, 37.7))) * 43758.5);
}

float noise3(vec3 a) {
	vec3 i = floor(a);
	vec3 f = fract(a);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash3(i), hash3(i + vec3(1.0, 0.0, 0.0)), f.x), mix(hash3(i + vec3(0.0, 1.0, 0.0)), hash3(i + vec3(1.0, 1.0, 0.0)), f.x), f.y), mix(mix(hash3(i + vec3(0.0, 0.0, 1.0)), hash3(i + vec3(1.0, 0.0, 1.0)), f.x), mix(hash3(i + vec3(0.0, 1.0, 1.0)), hash3(i + vec3(1.0, 1.0, 1.0)), f.x), f.y), f.z);
}

vec3 shade(vec3 eye, vec3 p, vec3 q0, vec3 n0, vec4 c0) {
	vec3 n = normalize(n0);
	vec3 v = normalize(eye - p);
	if (dot(n, v) < 0.0) n = -n;
	vec3 sun = normalize(vec3(0.25, 0.85, 0.5));
	vec3 base = c0.rgb;
	float rim = pow(1.0 - max(0.0, dot(n, v)), 3.0);
	float glow = c0.a;
	if (look > 0.5 && look < 1.5) {
		base = vec3(1.0) - base;
	} else if (look > 1.5 && look < 2.5) {
		// foil: colours slide over the body as it turns
		float l = dot(base, vec3(0.3, 0.59, 0.11));
		float h = dot(n, v) * 1.1 + q0.y * 0.55 - q0.z * 0.4 + fin_now * 0.12;
		vec3 foil = rainbow(fract(h)) * 0.75 + 0.25;
		float lines = 0.5 + 0.5 * sin((q0.y + q0.z) * 42.0);
		base = mix(base, foil * (0.45 + 0.75 * l), 0.78) + foil * lines * 0.12;
		base += pow(max(0.0, sin(h * 9.0 + q0.z * 6.0)), 18.0) * 0.55;
		if (hash3(floor(q0 * 26.0) + floor(fin_now * 3.0)) > 0.985) base += 0.7;
	} else if (look > 2.5 && look < 3.5) {
		float l = dot(base, vec3(0.3, 0.59, 0.11));
		base = mix(vec3(0.55, 0.85, 1.0), vec3(0.92, 1.0, 1.0), l) * (0.75 + 0.25 * sin(fin_now * 1.7 + q0.z * 3.0));
		glow = max(glow, 0.35);
	}
	base = mix(base, vec3(dot(base, vec3(0.3, 0.59, 0.11))) * 0.8, grey);
	float k = 0.5 + 0.55 * max(0.0, dot(n, sun)) + 0.15 * max(0.0, -n.y);
	vec3 c = base * amb * k;
	c += pow(max(0.0, dot(n, normalize(v + sun))), 34.0) * (look > 1.5 && look < 2.5 ? 0.8 : 0.3) * amb;
	c += rim * (look > 2.5 && look < 3.5 ? vec3(0.4, 0.75, 0.95) : vec3(0.1, 0.24, 0.27));
	c += base * ca(p.xz * 0.9 + p.y, fin_now) * 0.25 * max(0.0, n.y) * amb;
	c = mix(c, base * 1.3, glow);
	if (look > 3.5) {
		// cracks run along the borders of a noise and let the light out
		float w = abs(noise3(q0 * 5.5) - 0.5) + abs(noise3(q0 * 11.0 + 7.0) - 0.5) * 0.35;
		float open = 1.0 - smoothstep(crack * 0.05, crack * 0.05 + 0.02, w - 0.005);
		open *= step(0.02, crack) * smoothstep(1.15 - crack * 1.3, 1.0 - crack * 1.1, noise3(q0 * 2.3 + 3.0));
		c = mix(c, inner * 1.5, open);
		c += inner * crack * crack * 0.35 * (0.6 + 0.4 * sin(fin_now * 30.0));
	}
	return mix(c, tint.rgb, tint.a);
}

// the haze is only in the water, not on the frame, the table or the tools in front of the glass
vec3 haze(vec3 c, vec3 p, vec3 eye) {
	bool dry = p.z > 2.84 || p.y > 8.9 || p.y < -0.45;
	return dry ? c : fogc(c, p, eye);
}
