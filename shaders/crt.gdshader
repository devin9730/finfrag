// A gentle old-monitor look: fine scanlines, faint colour fringing, soft glow, slight curve.
// What each part does, in order, in case you want to change it:
//   1. the picture is bent very slightly, like the glass of an old tube (0.022 is how much)
//   2. red and blue are pulled apart by a third of a pixel, a little more toward the corners
//   3. bright places glow a little into their surroundings
//   4. every third line is darker by up to 15 percent, less where the picture is bright
//   5. a faint pattern of red, green and blue stripes
//   6. the corners are darkened, and the brightness trembles by half a percent
// pitch is the distance between two dark lines in pixels. The players can turn all of this off in the menu.
// It only covers the arena: the menus and the score are drawn above it and stay sharp.
// Turning it off costs nothing and gives back a little speed on slow graphics cards, because the finished
// picture no longer has to be copied and read again. The switch is View.crt.visible, set from the menu.
// fin_now is the game's clock in seconds, shared by every shader and set once a frame in View.draw().
shader_type canvas_item;
global uniform float fin_now;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform float pitch = 3.0;
uniform float block = 1.0; // above 1 the picture is made of squares that many pixels wide
uniform float on = 1.0; // 0 leaves only the squares
#define T(q) texture(screen, block > 1.0 ? (floor((q) / SCREEN_PIXEL_SIZE / block) + 0.5) * block * SCREEN_PIXEL_SIZE : (q))

void fragment() {
if (on < 0.5) {
	COLOR = vec4(T(UV).rgb, 1.0);
} else {
vec2 q=UV*2.-1.;q*=(1.+.022*q.yx*q.yx)/1.022;vec2 u=q*.5+.5,px=SCREEN_PIXEL_SIZE;float e=dot(q,q);
vec2 f=vec2(.35+.9*e,0.0)*px*max(1.,pitch/3.);vec3 c=vec3(T(u+f).r,T(u).g,T(u-f).b);
vec3 b=vec3(0.0);vec2 g=px*pitch*1.1;b+=T(u+g*vec2(1.0,.6)).rgb+T(u+g*vec2(-1.0,-.6)).rgb+T(u+g*vec2(-.6,1.6)).rgb+T(u+g*vec2(.6,-1.6)).rgb;b*=.25;c+=max(b-.45,0.)*.3;
float s=.5+.5*cos(6.28318*FRAGCOORD.y/pitch);float l=dot(c,vec3(.3,.59,.11));c*=1.-(.15-.07*l)*(1.-s);
float m=mod(floor(FRAGCOORD.x),3.);c*=pitch<2.5?vec3(1.0):vec3(m<.5?1.035:.985,m>.5&&m<1.5?1.035:.985,m>1.5?1.035:.985);
c*=1.-.13*e*e*.5;c*=1.+.006*sin(fin_now*9.+UV.y*5.);COLOR = vec4(c * 1.055, 1.0);
}
}
