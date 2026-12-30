// Fish, weapons, pickups and decorations.
// amb is how much light reaches the thing, worked out by World.light_at() for fish and fixed for the rest.
// The alpha of a vertex colour is how much that spot glows by itself, whatever the light.
// tint paints the whole thing in one colour: white when hit, pink in a feeding frenzy, pale blue when safe.
// The creatures of The Bottom use it the other way round, to sink almost into the black.
// UV.x is how much a vertex sways. It is set by the model builder: 0 at the head of a fish, 1 near its tail.
// Light comes from three places: amb, up to eight moving lights (see dyn in common.gdshaderinc), and a faint
// blue rim that keeps fish visible against dark water. The rim is much weaker on The Bottom.
shader_type spatial;
render_mode unshaded, cull_disabled;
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
float on=nofog>.5?1.:mix(.03,1.,fin_dim);vec3 c=c0.rgb*(amb*k+(dyn(p,n)+torch(p,n))*lamps);vec3 hv=normalize(v+normalize(vec3(.35,.85,.3)));c+=pow(max(0.,dot(n,hv)),30.)*.28*amb*(1.-fin_dark);
c+=pow(1.-max(0.,dot(n,v)),3.)*vec3(.12,.3,.33)*(1.-.62*fin_dark)*mix(.04,1.,fin_dim);c+=c0.rgb*ca(p.xz*1.1+p.y,fin_now)*.22*max(0.,n.y)*fin_dim;c=mix(c,c0.rgb*1.35*on+c*(1.-on),c0.a);c=mix(c,tint.rgb,tint.a);
if(nofog<.5)c=fogc(c,p,CAMERA_POSITION_WORLD);ALBEDO = lin(c);
}
