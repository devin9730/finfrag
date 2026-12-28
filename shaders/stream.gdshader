// Bubbles and embers that never stop. The graphics card moves them, so they cost nothing to keep going.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, skip_vertex_transform;
#include "common.gdshaderinc"

// kinds: 0 glow, 1 bubble, 2 smoke, 3 beam, 4 diamond, 5 ring, 6 solid bubble
varying vec3 p;
varying vec2 uv0;
varying vec4 c0;
varying flat float kind;

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 a = MODEL_MATRIX[0].xyz;
	vec3 b = MODEL_MATRIX[1].xyz;
	float mode = INSTANCE_CUSTOM.x;
	float i = INSTANCE_CUSTOM.y;
	float n = INSTANCE_CUSTOM.z;
	float size = 0.0;
	uv0 = VERTEX.xy;
	c0 = COLOR;
	p = o;
	if (mode < 0.5) { // bubbles rising from a vent. a: height, speed, width
		float f = fract(fin_now * a.y + i / n + mod(i * 0.37, 0.1));
		float g = i * 2.4 + fin_now * 0.7;
		float w = a.z * (0.25 + f);
		p += vec3(cos(g) * w, f * a.x, sin(g) * w);
		size = 0.07 + 0.15 * mod(i * 5.0, 7.0) / 7.0 * (0.6 + f);
		c0.a = min(1.0, min(f * 8.0, (1.0 - f) * 5.0)) * 0.9;
		kind = 1.0;
	} else if (mode < 1.5) { // bubbles drifting along a launch pad's flight. a: speed, b: time in the air, pace
		float f = fract(fin_now * b.y + i / n);
		float t = f * b.x * 0.97;
		p += vec3(0.0, 0.7, 0.0) + a * t - vec3(0.0, 12.5 * t * t, 0.0);
		p.y += sin(i * 2.4) * 0.07;
		size = 0.07 + 0.1 * f + 0.025 * mod(i, 3.0);
		c0.a = min(1.0, min(f * 12.0, (1.0 - f) * 10.0)) * 0.15;
		kind = 6.0;
	} else if (mode < 2.5) { // glow over a lava crack
		size = n;
		c0.a = 0.13 + 0.05 * sin(fin_now * 1.9 + i);
		kind = 0.0;
	} else { // embers
		float f = fract(fin_now * 0.23 + i * 0.37 + n * 0.61);
		p += vec3(sin(fin_now + i + n) * 0.25, 0.1 + f * 2.6, cos(fin_now * 0.8 + n) * 0.25);
		size = 0.035;
		c0.a = (1.0 - f) * 0.9;
		kind = 0.0;
	}
	p += (INV_VIEW_MATRIX[0].xyz * uv0.x + INV_VIEW_MATRIX[1].xyz * uv0.y) * size;
	VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
}

void fragment() {
	vec4 o;
float r=length(uv0),f=exp(-length(p-CAMERA_POSITION_WORLD)*fin_den*.7);float a;
if(kind<.5){a=max(0.,1.-r);a*=a;o=vec4(c0.rgb*a*c0.a*f,0.0);}
else if(kind<1.5){a=smoothstep(1.,.88,r)*(.18+.8*smoothstep(.6,.95,r));a+=(1.-smoothstep(.1,.28,length(uv0-vec2(-.35,.4))))*.8;a*=c0.a*f;o=vec4(c0.rgb*a,a*.6);}
else if(kind<2.5){a=smoothstep(1.,.1,r)*c0.a*f;o=vec4(c0.rgb*a,a);}
else if(kind<3.5){a=1.-abs(uv0.y);a=a*a+pow(a,10.);o=vec4(c0.rgb*a*c0.a*f,0.0);}
else if(kind<4.5){a=step(abs(uv0.x)+abs(uv0.y),1.)*c0.a*f;o=vec4(c0.rgb*a,a);}
else if(kind<5.5){a=smoothstep(1.,.93,r)*smoothstep(.55,.93,r)*c0.a*f;o=vec4(c0.rgb*a,a*.15);}
else{a=smoothstep(1.,.86,r)*c0.a*mix(1.,f,.4);vec3 q=c0.rgb*(.8+.16*uv0.y+.3*smoothstep(.6,.95,r))+(1.-smoothstep(.12,.34,length(uv0-vec2(-.34,.38))))*.6;o=vec4(q*a,a);}
	ALBEDO = lin(o.rgb);
	ALPHA = clamp(o.a, 0.0, 1.0);
}
