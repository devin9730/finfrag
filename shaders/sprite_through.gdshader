// Sprites seen through walls, for the hammerhead's blood scent.
// It is the same as sprite.gdshader except that walls do not hide it. Change both in the same way.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, skip_vertex_transform, depth_test_disabled;
#include "common.gdshaderinc"

// kinds: 0 glow, 1 bubble, 2 smoke, 3 beam, 4 diamond, 5 ring, 6 solid bubble
varying vec3 p;
varying vec2 uv0;
varying vec4 c0;
varying flat float kind;

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	float size = INSTANCE_CUSTOM.x;
	kind = INSTANCE_CUSTOM.y;
	uv0 = VERTEX.xy;
	c0 = COLOR;
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = INV_VIEW_MATRIX[1].xyz;
	if (kind > 2.5 && kind < 3.5) { // a beam from o along the first column of the matrix
		vec3 d = MODEL_MATRIX[0].xyz;
		vec3 side = cross(d, o - CAMERA_POSITION_WORLD);
		side *= size / max(length(side), 1e-6);
		p = o + d * (uv0.x * 0.5 + 0.5) + side * uv0.y;
	} else if (INSTANCE_CUSTOM.z > 0.5) { // lying flat
		p = o + vec3(uv0.x, 0.0, uv0.y) * size;
	} else {
		p = o + (right * uv0.x + up * uv0.y) * size;
	}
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
