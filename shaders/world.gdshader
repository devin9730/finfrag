// Floors, walls and rocks. UV.x says which surface to draw: 0 gravel, 1 tiles, 2 riveted plates, 3 planks,
// 4 rock, 5 grating, 6 glowing, 7 fish wallpaper, 8 damp carpet, 9 ceiling tiles, 10 flickering lamp, 11 aquarium, 12 small pool tiles, 13 marble
// in black and white, 14 wallpaper of golden scales, 15 old
// stone blocks, 16 mosaic with circles, 17 carpet of an arcade, 18 polished floor with chips of stone, 19 painted
// concrete blocks, 20 snow, 21 bricks, 22 shelves full of things, 23 a wall of screens, 24 clothes on a rail.
shader_type spatial;
render_mode unshaded, cull_front;
#include "common.gdshaderinc"

varying vec3 p;
varying vec3 n0;
varying vec3 l0;
varying flat vec4 m0;

void vertex() {
	p = VERTEX;
	n0 = NORMAL;
	l0 = CUSTOM0.rgb;
	m0 = vec4(COLOR.rgb, UV.x);
}

float h(vec2 z){return fract(sin(dot(z,vec2(12.99,78.23)))*43758.5);}
float ns(vec2 z){vec2 i=floor(z),f=fract(z);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1.0,0.0)),f.x),mix(h(i+vec2(0.0,1.0)),h(i+vec2(1.0,1.0)),f.x),f.y);}
float ln(float x,float w){float d=abs(fract(x-.5)-.5),f=fwidth(x);return (1.-smoothstep(w,w+f*1.5,d))*clamp(1.-f*3.,0.,1.);}
void fragment() {
vec2 u=abs(n0.y)>.5?p.xz:abs(n0.x)>.5?p.zy:p.xy;vec3 c=m0.rgb;float t=m0.a,em=0.;float g=ns(u*1.3)*.5+ns(u*5.)*.3+ns(u*.35)*.4;
if(t<.5){vec2 q=u*5.2,b=floor(q),f=fract(q);float d1=9.,d2=9.,id=0.;for(int j=-1;j<2;j++)for(int i=-1;i<2;i++){vec2 k=vec2(float(i),float(j)),w=k+vec2(h(b+k),h(b+k+37.))*.8+.1-f;float d=dot(w,w);if(d<d1){d2=d1;d1=d;id=h(b+k+9.);}else d2=min(d2,d);}float fd=clamp(1.3-fwidth(q.x)*1.6,0.,1.);vec3 pb=id<.12?vec3(.35,.72,.78):id<.2?vec3(.9,.5,.42):id<.3?vec3(.95,.93,.85):c*(.7+.5*id);c=mix(c*.86,pb*(1.12-.5*d1)*mix(.28,1.,smoothstep(.02,.34,sqrt(d2)-sqrt(d1))),fd);c*=.8+.25*g;}
else if(t<1.5){vec2 q=u;float w=max(ln(q.x,.025),ln(q.y,.025));c*=.82+.3*h(floor(q))+.12*g;c=mix(c,c*.35,w);}
else if(t<2.5){vec2 q=u*.5;float w=max(ln(q.x,.012),ln(q.y,.012));vec2 r=abs(fract(q)-.5);float rv=1.-smoothstep(.022,.034,length(r-.44));c*=.75+g*.4;c=mix(c,c*.3,w);c+=rv*.13;c=mix(c,vec3(.34,.42,.3),smoothstep(.72,1.,ns(u*.8+7.))*.55);}
else if(t<3.5){float b=u.y/.4;float w=ln(b,.05);c*=.72+.3*h(vec2(floor(b),3.))+.25*ns(vec2(u.x*1.2,u.y*14.));w=max(w,ln(u.x*.33+h(vec2(floor(b),9.)),.008));c=mix(c,c*.3,w);}
else if(t<4.5){c*=.55+g*.75;c=mix(c,c*vec3(.7,1.1,.9),ns(u*.5+3.));}
else if(t<5.5){float w=max(ln(u.x*3.,.14),ln(u.y*3.,.14));c=mix(c*.35,c,w);}
else if(t<6.5){em=1.;c*=.85+.3*sin(fin_now*3.+p.x+p.z);}
else if(t<7.5){float aa=clamp(1.-fwidth(u.x)*5.,0.,1.);c*=1.-.07*step(.5,fract(u.x*1.25))*aa;float rw=floor(u.y/.72);vec2 q=fract(vec2(u.x/.8+.5*mod(rw,2.),u.y/.72))-.5;q.x*=mod(rw,2.)<.5?1.:-1.;float b=1.-smoothstep(.17,.2,length(q*vec2(1.,2.1)));float tl=step(.13,q.x)*step(q.x,.27)*step(abs(q.y),(q.x-.1)*.75);c=mix(c,c*vec3(.62,.8,.82),max(b,tl)*aa*.8);
 float dm=smoothstep(.45,.9,ns(vec2(u.x*.5,u.y*.9))+(1.4-u.y)*.22);c=mix(c,c*vec3(.55,.62,.42),dm*.55);c*=.9+.14*g;if(u.y<.16&&u.y>-.01)c=vec3(.5,.47,.38)*(.8+.3*g);}
else if(t<8.5){float f=ns(u*21.)*.5+ns(u*47.)*.5;c*=.62+.55*f;c=mix(c,c*vec3(.42,.5,.52),smoothstep(.5,.78,ns(u*.33+4.)*.7+ns(u*1.1)*.4));}
else if(t<9.5){vec2 q=u/1.375;float w=max(ln(q.x,.012),ln(q.y,.012));float sp=step(.8,h(floor(u*26.)))*clamp(1.-fwidth(u.x)*16.,0.,1.);c*=.93+.09*h(floor(q+.5))-sp*.16;c=mix(c,c*vec3(.72,.62,.42),smoothstep(.72,.95,ns(u*.42+9.)+.12*ns(u*2.))*.8);c=mix(c,c*.55,w);}
else if(t<10.5){em=1.;float k=floor(fin_now*11.);c*=.28+.75*step(.3,h(vec2(k,floor(p.x+p.z))))*step(.16,h(vec2(floor(fin_now*1.3),floor(p.x))));}
else if(t>23.5){ // clothes: folds that hang from a rail
	float b=floor(u.x/.17),q=fract(u.x/.17);float i=h(vec2(b,floor(p.y/6.)+3.));vec3 k=.5+.5*cos(6.28*(i*1.7+vec3(0.,.33,.67)));k=mix(k,vec3(.9,.88,.85),step(.8,h(vec2(b,8.))));k=mix(k,c,.3);
	float low=.25+.35*h(vec2(b,5.));float y=mod(u.y,6.);c=y<low?vec3(.05,.05,.06):k*(.55+.45*sin(q*3.14))*(.85+.15*step(.5,fract(u.y*(3.+4.*i))));if(abs(n0.y)>.5)c=k*.6;}
else if(t>22.5){ // screens
	em=1.;vec2 q=u/vec2(1.1,.85),b=floor(q),f=fract(q)-.5;float i=h(b+2.),ti=floor(fin_now*(.6+i));float md=floor(h(b+ti)*4.);vec2 s=floor(f*vec2(26.,20.));vec3 k;
	if(md<1.)k=.5+.5*cos(6.28*(floor((f.x+.5)*7.)/7.+vec3(0.,.33,.67)));else if(md<2.)k=vec3(h(s+floor(fin_now*14.)))*.8;else if(md<3.)k=mix(vec3(.05,.02,.25),vec3(1.,.25,.6),smoothstep(.3,-.4,f.y))*(.6+.6*step(length(f-vec2(0.,.05)),.24));else k=vec3(.02,.12,.1)+vec3(.2,1.,.6)*step(.72,h(vec2(floor(f.x*14.),floor(f.y*12.+fin_now*3.))));
	float in_=step(abs(f.x),.42)*step(abs(f.y),.4);k*=.8+.2*sin(u.y*220.)*clamp(1.-fwidth(u.y)*90.,0.,1.);if(abs(n0.y)>.5)in_=0.;c=mix(c*.12,k,in_);}
else if(t>21.5){ // shelves: a board every half metre and boxes, books or records on it
	if(abs(n0.y)>.5)c*=.8+.2*g;else{float y=mod(u.y,.52),r=floor(u.y/.52);float wd=.16+.16*h(vec2(r,floor(u.x/3.)));float b=floor(u.x/wd),q=fract(u.x/wd);float i=h(vec2(b,r+.5));float hi=.26+.17*h(vec2(floor(u.x/1.1),r+4.))+.05*i;
	vec3 k=.55+.45*cos(6.28*(i+vec3(0.,.3,.6)));k=mix(k,c,.25)*(.75+.35*h(vec2(b,r+7.)));k=mix(k,vec3(.95,.93,.85),step(.12,abs(y-.2))<.5?.5*step(.5,h(vec2(b,r+2.))):0.);k*=1.-.5*smoothstep(.42,.5,abs(q-.5));
	float fd=clamp(1.3-fwidth(u.x)*5.,0.,1.);k=mix(vec3(.5,.45,.42),k,fd);c=y<.05?c:(y<hi?k:c*.16);}}
else if(t>20.5){ // bricks
	float row=floor(u.y/.19);vec2 q=vec2(u.x/.5+.5*mod(row,2.),u.y/.19);vec2 b=floor(q),f=fract(q);vec2 e=min(f,1.-f)*vec2(.5,.19);float fw=fwidth(u.x),fd=clamp(1.3-fw*9.,0.,1.);float j=(1.-smoothstep(.008,.018+fw,min(e.x,e.y)))*fd;c*=.72+.45*h(b)*fd+.22*(1.-fd)+.15*(g-.5);c=mix(c,vec3(.62,.58,.52)*(.8+.2*g),j*.8);}
else if(t>19.5){ // snow
	float s=ns(u*.7)*.6+ns(u*2.3)*.4;c*=.84+.2*s;c=mix(c,c*vec3(.72,.82,1.),smoothstep(.55,.2,s)*.6);c+=step(.985,h(floor(u*34.)))*clamp(1.-fwidth(u.x)*18.,0.,1.)*(.25+.35*sin(fin_now*2.+h(floor(u*34.)+3.)*40.));}
else if(t>18.5){ // painted blocks, dirty towards the floor
	float row=floor(u.y/.4);vec2 q=vec2(u.x/.8+.5*mod(row,2.),u.y/.4);vec2 f=fract(q);vec2 e=min(f,1.-f)*vec2(.8,.4);float fw=fwidth(u.x),fd=clamp(1.3-fw*6.,0.,1.);float j=(1.-smoothstep(.006,.02+fw,min(e.x,e.y)))*fd;
	c*=.8+.22*g+.05*h(floor(q));c=mix(c,c*.55,j*step(abs(n0.y),.5));if(abs(n0.y)<.5){float y=mod(u.y,6.);c=mix(c,c*vec3(.5,.46,.38),smoothstep(1.,.0,y+.7*ns(u*2.))*.7);float d=ns(vec2(u.x*3.,u.y*.35));c=mix(c,c*vec3(.55,.5,.4),smoothstep(.72,.95,d)*.7);}else c=mix(c,c*vec3(.55,.55,.5),smoothstep(.45,.9,ns(u*.6+5.))*.8);}
else if(t>17.5){ // polished floor: chips of stone, big slabs, a coloured diamond in every fourth
	vec2 q=u/1.5;vec2 b=floor(q+.5),f=fract(q+.5)-.5;float fd=clamp(1.2-fwidth(u.x)*14.,0.,1.);float i=h(floor(u*17.));c=mix(c,i<.5?c*.72:vec3(.95,.8,.75),step(.78,h(floor(u*17.)+9.))*fd*.7);c*=.94+.08*g;
	if(mod(b.x,2.)+mod(b.y,2.)<.5&&abs(f.x)+abs(f.y)<.34)c=mix(b.x*.25-floor(b.x*.25)<.3?vec3(.13,.62,.66):vec3(.93,.36,.55),c,.25);float w=max(ln(q.x+.5,.008),ln(q.y+.5,.008));c=mix(c,vec3(.55,.42,.25),w*.8);}
else if(t>16.5){ // carpet: shapes thrown about on something dark
	vec2 q=u/.85,b=floor(q),f=fract(q)-.5;float i=h(b),a=h(b+4.)*6.28;f+=(vec2(h(b+7.),h(b+11.))-.5)*.3;f=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*f;float d;
	if(i<.28)d=abs(length(f)-.2)-.045;else if(i<.52)d=max(abs(f.x)*.87+f.y*.5,-f.y)-.15;else if(i<.8)d=max(abs(f.y-.07*sin(f.x*24.))-.035,abs(f.x)-.32);else d=length(fract(f*7.)-.5)*.14-.03+step(.24,max(abs(f.x),abs(f.y)));
	vec3 k=h(b+17.)<.34?vec3(1.,.2,.62):h(b+17.)<.67?vec3(.1,.85,.85):vec3(1.,.8,.2);float fw=fwidth(u.x);c*=.8+.4*ns(u*30.)*clamp(1.-fw*12.,0.,1.);c=mix(c,k*.9,(1.-smoothstep(0.,.02+fw,d))*clamp(1.4-fw*5.,0.,1.));}
else if(t>15.5){ // small stones laid in rings, three metres across
	vec2 s=floor(u*10.),q=(s+.5)/10.;vec2 b=floor(q/3.),f=(fract(q/3.)-.5)*3.;float d=length(f),r=floor(d*3.2);float an=atan(f.y,f.x);
	vec3 sea=vec3(.2,.56,.6),deep=vec3(.1,.32,.45),au=vec3(.78,.56,.2);vec3 k=c;
	if(d<1.45){float m=mod(r+mod(b.x+b.y,2.),4.);k=m<1.?sea:m<2.?c:m<3.?deep:c*.82;if(r>2.5&&r<3.5&&sin(an*8.)>.2)k=au;if(d<.3)k=au;}
	else if(abs(abs(f.x)-1.4)<.1||abs(abs(f.y)-1.4)<.1)k=deep;
	float fd=clamp(1.3-fwidth(u.x)*8.,0.,1.);k*=.86+.3*(h(s)-.5)*fd+.14*g;float w=max(ln(u.x*10.+.5,.07),ln(u.y*10.+.5,.07));c=mix(k,k*.55,w*.8);c=mix(c,c*vec3(.7,.85,.75),smoothstep(.6,.95,ns(u*.4+11.))*.5);}
else if(t>14.5){ // big blocks in courses, worn at the edges, with weed in the joints
	float row=floor(u.y/.9);vec2 q=vec2(u.x/1.9+.5*mod(row,2.)+.13*h(vec2(row,2.)),u.y/.9);vec2 b=floor(q),f=fract(q);vec2 e=min(f,1.-f)*vec2(1.9,.9);float ed=min(e.x,e.y)+.03*(ns(u*4.)-.5);
	float fw=fwidth(u.x),fd=clamp(1.3-fw*5.,0.,1.);float j=(1.-smoothstep(.008,.034+fw,ed))*fd;c*=.8+.24*h(b)+.22*(g-.5);c*=.9+.1*smoothstep(0.,.16,ed);c-=.10*smoothstep(.62,.8,ns(u*7.+b))*fd;c=mix(c,c*vec3(.5,.55,.47),j);c=mix(c,vec3(.27,.42,.3)*(.7+.5*g),smoothstep(.62,.98,ns(u*.55+3.)+.3*j-.05*u.y*step(abs(n0.y),.5))*.6);}
else if(t>13.5){ // rows of half circles, each over the one above it
	vec2 q=u/1.3;float l=.5;for(int j=0;j<3;j++){float r=floor(q.y*4.)-float(j),o=.5*mod(r,2.);float d=length(vec2(q.x-floor(q.x-o)-.5-o,q.y-r*.25));if(d<.5)l=d;}
	float w=fwidth(q.x),fd=clamp(1.3-w*14.,0.,1.);float ring=(smoothstep(.45-w,.45+w,l)+smoothstep(.27-w,.27+w,l)*(1.-smoothstep(.3-w,.3+w,l))*.7)*fd;
	c*=(.62+.75*l)*(.85+.3*g);c=mix(c,vec3(.74,.54,.22)*(.8+.3*g),clamp(ring,0.,1.)*.75+(1.-fd)*.12);}
else if(t>12.5){vec2 q=u/1.1;vec2 b=floor(q+.5);float w=max(ln(q.x,.008),ln(q.y,.008));float odd=mod(b.x+b.y,2.);float vein=1.-smoothstep(.0,.09,abs(ns(u*1.6+b*3.1)+.45*ns(u*5.+b)-.72));vec3 a=c*(.82+.2*g),k=vec3(.055,.075,.085)*(.8+.6*g);c=mix(a-vein*.16,k+vein*.1,odd);c=mix(c,vec3(.45,.34,.15),w*.7);}
else if(t>11.5){vec2 q=u*4.;float w=max(ln(q.x,.045),ln(q.y,.045));vec2 b=floor(q+.5);float fd=clamp(1.2-fwidth(q.x)*2.,0.,1.);c*=.9+.12*g*.8+(h(b)-.5)*.2*fd;c=mix(c,c*vec3(.72,.86,.9),step(.93,h(b+5.))*fd*.8);c=mix(c,c*.55+vec3(.1,.13,.14),w*.8);}
else{em=1.;float y=u.y;c=mix(vec3(.01,.09,.16),vec3(.07,.42,.5),clamp(.2+y*.2,0.,1.));c+=ca(u*1.15,fin_now)*vec3(.1,.24,.24);
 for(int i=0;i<5;i++){float k=float(i),dr=mod(k,2.)<.5?1.:-1.;float x=(mod(u.x*dr-fin_now*(.35+.13*k)+k*7.3+floor(p.x+p.z)*.0,8.+k)-4.)/(.85+.1*k),yy=(y-(1.05+.37*k)-.09*sin(fin_now*.8+k*2.))/(.85+.1*k);float b=1.-smoothstep(.9,1.,length(vec2(x/.3,yy/.12)));float tx=x+.26;float tl=step(-.2,tx)*step(tx,.03)*step(abs(yy),.02-tx*.5);vec3 fc=k<.5?vec3(1.,.5,.12):k<1.5?vec3(.95,.85,.3):k<2.5?vec3(.35,.75,.95):k<3.5?vec3(.9,.35,.4):vec3(.75,.8,.85);c=mix(c,fc*(.55+.12*k*.5),max(b,tl)*.88);c=mix(c,vec3(.02),step(length(vec2(x-.17,yy-.02)),.02));}
 float sx=mod(u.x-fin_now*.55,46.)-23.;float sh=1.-smoothstep(.75,1.05,length(vec2(sx/2.6,(y-1.7)/.55)));sh=max(sh,step(-3.25,sx)*step(sx,-2.2)*step(abs(y-1.7),.03+(-2.2-sx)*.36));c*=1.-.72*sh;}
vec3 li=l0*fin_dim;if(fin_dark<.5){if(n0.y>.5)li+=ca(p.xz*.75,fin_now)*vec3(.3,.42,.4)*(.25+l0.g)*fin_dim;else if(abs(n0.y)<.5)li+=ca(u*.55+3.,fin_now)*vec3(.1,.15,.14)*(.2+l0.g)*fin_dim;}
vec3 r=em>.5?c*(1.25*mix(.02,1.,fin_dim)+torch(p,n0)*.5):c*(li+dyn(p,n0)+torch(p,n0));r=fogc(r,p,CAMERA_POSITION_WORLD);ALBEDO = lin(r);
}
