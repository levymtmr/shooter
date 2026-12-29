shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D noise_map : repeat_enable, filter_linear;
uniform float age=0.;
uniform vec2 seed;
void fragment(){
 vec2 p=UV*2.-1.;
 float t=age;
 float rad=length(p);
 vec2 st=p*(.093-.035*t)+seed+vec2(0.,t*.085);
 float cloud=texture(noise_map,st).r;
 float fold=texture(noise_map,st*2.15-vec2(t*.16,0.)).r;
 float grain=texture(noise_map,st*5.4).r;
 float n=(cloud*.57+fold*.31+grain*.12)-.5;
 float d=rad-n*.92;
 float density=1.-smoothstep(.27,.87,d);
 float heat=clamp(1.12-2.46*t-1.06*rad+1.38*n,0.,1.);
 vec3 smoke=mix(vec3(.009,.009,.014),vec3(.13,.109,.097),clamp(.47+n*2.+p.y*.2,0.,1.));
 vec3 fire=mix(vec3(1.05,.033,.003),vec3(3.8,.96,.044),smoothstep(.1,.7,heat));
 fire=mix(fire,vec3(5.,3.5,1.28),smoothstep(.68,1.,heat));
 ALBEDO=mix(smoke,fire,smoothstep(.02,.35,heat));
 ALPHA=density*(1.-smoothstep(.39,1.,t))*(.82+.18*heat);
}
