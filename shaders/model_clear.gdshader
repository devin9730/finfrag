// The same as model.gdshader, for things you can see through.
// Used for the walls of The Tank, for a cloaked anglerfish and for your own weapon while you are cloaked.
// It must stay a second file because Godot sorts see-through things after everything solid, and it decides
// that when the shader is read. When you change one of the two, change the other in the same way.
// alpha is how solid the thing is: 0.17 for glass, 0.1 for a cloaked fish and 0.25 for your own weapon.
// Things drawn with this never hide what is behind them, and are drawn after the solid parts of the arena and
// before the bubbles, which is what the render priorities in View are for.
// Your own weapon uses it only while you are cloaked, so most of the time nothing here is on screen at all.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
#include "common.gdshaderinc"

uniform vec3 amb = vec3(1.0);
uniform vec4 wig = vec4(0.0); // phase, size and wave length of a swimming body; w sways plants
uniform vec4 tint = vec4(0.0);
uniform float alpha = 1.0;
uniform float nofog = 0.0;
uniform float lamps = 1.0;

varying vec3 p;
varying vec3 n0;
varying vec4 c0;

void vertex() {
	vec3 a = VERTEX;
	float x = UV.x;
	VERTEX.x += sin(wig.x - a.z * wig.z) * wig.y * x;
	VERTEX.x += sin(fin_now * 1.3 + a.y * 0.7 + a.z) * x * wig.w;
	VERTEX.z += cos(fin_now * 1.1 + a.y * 0.6 + a.x) * x * wig.w * 0.6;
	p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	n0 = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	c0 = COLOR;
}

void fragment() {
vec3 n=normalize(n0),v=normalize(CAMERA_POSITION_WORLD-p);if(dot(n,v)<0.)n=-n;float k=.45+.55*max(0.,dot(n,normalize(vec3(.35,.85,.3))))+.18*max(0.,-n.y);
vec3 c=c0.rgb*(amb*k+dyn(p,n)*lamps);vec3 hv=normalize(v+normalize(vec3(.35,.85,.3)));c+=pow(max(0.,dot(n,hv)),30.)*.28*amb*(1.-fin_dark);
c+=pow(1.-max(0.,dot(n,v)),3.)*vec3(.12,.3,.33)*(1.-.62*fin_dark);c+=c0.rgb*ca(p.xz*1.1+p.y,fin_now)*.22*max(0.,n.y);c=mix(c,c0.rgb*1.35,c0.a);c=mix(c,tint.rgb,tint.a);
if(nofog<.5)c=fogc(c,p,CAMERA_POSITION_WORLD);ALBEDO = lin(c);
ALPHA = alpha;
}
