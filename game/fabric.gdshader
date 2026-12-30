shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
 vec2 p=vec2(pos.x+.82*pos.z,pos.y+.27*pos.z);
 vec3 g=texture(grain,p*.81).rgb;
 float fine=texture(grain,p*4.6).r;
 float metal=smoothstep(.042,.125,max(COLOR.r,max(COLOR.g,COLOR.b)));
 metal*=1.-.76*smoothstep(.12,.31,max(COLOR.r,max(COLOR.g,COLOR.b))-min(COLOR.r,min(COLOR.g,COLOR.b)));
 float rim=pow(1.-clamp(dot(VIEW,NORMAL),0.,1.),3.);
 float weave=sin(p.x*380.)*sin(p.y*430.)*(1.-smoothstep(.002,.014,fwidth(p.x)));
 float wear=smoothstep(.61,.84,g.r*.52+fine*.48)*metal;
 vec3 surface=mix(COLOR.rgb,vec3(.40,.35,.28),wear*.76);
 ALBEDO=surface*(.59+.59*g.r+.31*fine+.14*weave)+vec3(.009,.012,.015);
 METALLIC=.08+.57*metal;
 ROUGHNESS=clamp(.84-.48*metal+.31*(fine-.45),.26,.92);
 NORMAL_MAP=vec3(.5+(g.rg-.5)*.32,1.);
 EMISSION=COLOR.rgb*COLOR.a*.83+vec3(.044,.076,.102)*rim;
}
