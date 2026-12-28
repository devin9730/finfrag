// What is beyond the arena: open water, a pet shop seen from inside a tank, or the dark.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
#include "common.gdshaderinc"

uniform float scene = 0.0; // 0 water, 1 pet shop, 2 darkness
varying vec3 d;

void vertex() {
	d = VERTEX;
}

float hh(float n){return fract(sin(n*127.1)*43758.5);}
float bx(float x,float a,float b,float s){return smoothstep(a-s,a+s,x)*(1.-smoothstep(b-s,b+s,x));}
vec3 goods(float k){return k<.17?vec3(.86,.3,.24):k<.34?vec3(.95,.72,.25):k<.5?vec3(.3,.52,.78):k<.67?vec3(.4,.68,.38):k<.84?vec3(.9,.88,.8):vec3(.62,.38,.66);}
vec3 shelf(vec2 p,float kind,float s){float row=floor(p.y/12.5),y=p.y-row*12.5,w=kind<.5?19.:6.5,col=floor(p.x/w),x=p.x-col*w,id=hh(col*3.1+row*17.3+kind*71.);vec3 c=vec3(.33,.31,.28);
 if(kind<.5){vec3 t=mix(vec3(.16,.5,.72),vec3(.2,.66,.55),id);t+=.12*sin(x*.9+id*20.)*bx(y,2.,9.,2.);t=mix(t,vec3(.62,.5,.34),1.-smoothstep(2.4,4.4,y));t=mix(t,vec3(.16,.46,.2),bx(x,3.+id*7.,6.+id*7.,1.4)*bx(y,2.5,6.5+id*2.,1.6)*.8);
  float fx=mod(fin_now*(.5+id)+id*40.,24.)-3.;t=mix(t,vec3(1.,.55,.2),bx(x,fx-1.,fx+1.,.9)*bx(y,5.2+id*2.,6.+id*2.,.7)*.9);t+=vec3(.5,.55,.5)*bx(y,8.8,9.8,.8);c=mix(c,t*1.15,bx(x,1.3,17.7,s*.7)*bx(y,1.8,10.2,s*.7));}
 else{float top=6.+4.4*id;vec3 g=goods(hh(id*91.+col));g=mix(g,vec3(.95),bx(y,top*.35,top*.62,.8)*.55);c=mix(c,g,bx(x,.4,w-.4,s*.75)*(1.-smoothstep(top-s,top+s,y)));}
 return mix(c,vec3(.72,.69,.62),bx(y,-1.,.9,s*.6));}
float person(vec2 q){return max(1.-smoothstep(.8,1.25,length((q-vec2(0.0,17.))/vec2(5.6,13.))),1.-smoothstep(.75,1.2,length((q-vec2(0.0,34.))/vec2(3.9,4.8))));}
vec3 shop(vec3 ro,vec3 v){v+=.0032*vec3(sin(v.y*41.+fin_now*.9),sin(v.x*37.-fin_now*.7),sin(v.y*33.+fin_now*.6));const float F=-27.,C=58.;vec3 R=vec3(130.,0.0,100.);vec3 iv=1./(abs(v)+1e-4);
 float tx=(R.x-ro.x*sign(v.x))*iv.x,tz=(R.z-ro.z*sign(v.z))*iv.z,ty=v.y<0.?(ro.y-F)*iv.y:(C-ro.y)*iv.y,t=min(min(tx,tz),ty);vec3 p=ro+v*t,c;float s=1.7,h=p.y-F;
 if(t==ty){if(v.y<0.){float k=smoothstep(-.5,.5,sin(p.x*.2)*sin(p.z*.2));c=mix(vec3(.72,.7,.6),vec3(.5,.62,.58),k)*(.75+.25*smoothstep(120.,30.,length(p.xz)));}
  else{c=vec3(.7,.72,.69);float l=bx(mod(p.z+15.,30.),12.,18.,2.2)*bx(mod(p.x+26.,52.),8.,44.,4.);c=mix(c,vec3(1.25,1.25,1.15),l);}}
 else if(t==tz){if(v.z<0.)c=h<50.?shelf(vec2(p.x,h),0.,s):vec3(.32,.52,.55);else c=h<50.?shelf(vec2(p.x+400.,h),1.,s):vec3(.32,.52,.55);c=mix(c,vec3(.95,.62,.3),bx(h,51.,54.,1.6));}
 else if(v.x<0.){ // street windows and the door
  vec3 o=mix(vec3(.55,.56,.52),vec3(1.05,1.1,1.12),smoothstep(14.,46.,h));o=mix(o,vec3(.5,.62,.42),bx(h,14.,28.,6.)*(.5+.5*sin(p.z*.13)));float cx=mod(fin_now*9.,420.)-210.;o=mix(o,vec3(.75,.25,.2),bx(p.z,cx-14.,cx+14.,5.)*bx(h,8.,17.,3.)*.8);
  float w=bx(mod(p.z+17.,34.),2.5,31.5,1.8)*bx(h,9.,48.,2.);c=mix(vec3(.3,.42,.44),o,w);c=mix(c,vec3(.8,.3,.26),bx(h,48.,54.,2.)*smoothstep(-.4,.4,sin(p.z*.35)));}
 else{ // the counter, a till and a board of leads and collars
  c=vec3(.86,.55,.42);c=mix(c,vec3(.93,.88,.76),bx(p.z,-58.,-8.,3.)*bx(h,22.,50.,3.));for(int i=0;i<7;i++){float z=-53.+float(i)*6.6;c=mix(c,goods(hh(float(i)+4.)),bx(p.z,z-1.1,z+1.1,1.)*bx(h,25.+4.*hh(float(i)),46.,2.));}
  c=mix(c,vec3(.25,.5,.5),bx(p.z,16.,56.,3.)*bx(h,30.,48.,3.));c=mix(c,vec3(.95,.93,.82),bx(p.z,24.,48.,3.)*bx(h,36.,42.,2.));c=mix(c,vec3(.5,.34,.22),bx(p.z,-70.,40.,2.5)*(1.-smoothstep(17.,20.,h)));c=mix(c,vec3(.2,.22,.24),bx(p.z,4.,16.,1.6)*bx(h,18.,28.,1.6));}
 { // big painted paw prints high on the walls
  vec2 w=abs(p.x)>=abs(tx<tz&&tx<ty?R.x:1e9)-.01?vec2(v.x>0.?p.z+8.:p.z-900.,h-69.):vec2(v.z<0.?p.x+52.:p.x-40.,h-69.);if(t!=ty){float a=1.-smoothstep(.72,1.12,length((w+vec2(0.0,4.))/vec2(6.6,5.4)));for(int i=0;i<4;i++){float k=float(i)-1.5;a=max(a,1.-smoothstep(.66,1.2,length((w-vec2(k*4.9,6.2-abs(k)*2.3))/vec2(2.2,3.1))));}c=mix(c,vec3(1.,.93,.78),a);}}
 for(int i=0;i<2;i++){float sd=i==0?1.:-1.;if(v.z*sd<=.001)continue;float z=i==0?66.:-70.,tt=(z-ro.z)/v.z;if(tt>t)continue;vec3 q=ro+v*tt;float g=q.y-F,mk=i==0?(bx(q.x,-104.,-22.,2.2)+bx(q.x,22.,104.,2.2))*(1.-smoothstep(30.5,33.5,g)):bx(q.x,-46.,46.,2.2)*(1.-smoothstep(17.,20.,g));c=mix(c,shelf(vec2(q.x+200.,g),1.+float(i),s),mk);
  float px=(i==0?92.:-70.)*sin(fin_now*(i==0?.045:.03)+float(i)*2.);float pm=person(vec2(q.x-px,g));vec3 pc=g>28.5?(i==0?vec3(.55,.38,.28):vec3(.82,.62,.5)):(i==0?vec3(.2,.32,.5):vec3(.62,.24,.3));c=mix(c,pc,pm*.92);}
 float l=dot(c,vec3(.3,.59,.11));c=mix(vec3(l),c,.86);return mix(c,fin_fog*1.2,.15)*.98;}
void fragment() {
	vec3 v = normalize(d);
	vec3 o;
	if (scene > 1.5) {
		o = fin_fog * (0.6 + 0.4 * clamp(v.y, 0.0, 1.0));
	} else if (scene > 0.5) {
		o = shop(CAMERA_POSITION_WORLD, v);
	} else {
vec3 c=fin_fog*(1.+clamp(v.y,-.7,1.)*.5);if(v.y>.02){vec2 q=v.xz/(v.y+.12);float s=ca(q*1.4,fin_now*.7)*smoothstep(.05,.7,v.y);c+=s*fin_fog*1.6;c+=pow(max(0.,dot(v,normalize(vec3(.35,.85,.3)))),9.)*vec3(.35,.5,.45);
float ray=sin(atan(v.x-.35,v.z-.3)*17.+sin(fin_now*.2)*2.)*.5+.5;c+=ray*ray*fin_fog*.35*smoothstep(.1,.8,v.y);}o = c;
	}
	ALBEDO = lin(o);
}
