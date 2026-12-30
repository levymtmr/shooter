shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : repeat_enable, filter_linear_mipmap;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
 vec2 p=vec2(pos.x+.82*pos.z,pos.y+.27*pos.z);
 vec3 g=texture(grain,p*.81).rgb;
 float fine=texture(grain,p*4.6).r;
 vec4 trim=texture(relief,p*.54);
 float peak=max(COLOR.r,max(COLOR.g,COLOR.b));
 float chroma=peak-min(COLOR.r,min(COLOR.g,COLOR.b));
 float plate=smoothstep(.046,.15,peak);
 float enamel=plate*smoothstep(.05,.22,chroma);
 float rim=pow(1.-clamp(dot(normalize(NORMAL),VIEW),0.,1.),3.);
 float closeup=1.-smoothstep(.002,.012,max(fwidth(p.x),fwidth(p.y)));
 float weave=sin((p.x+p.y)*390.)*sin((p.y-p.x)*340.)*closeup;
 float scuff=closeup*smoothstep(.62,.77,fine*.58+trim.b*.42);
 float grit=(1.-smoothstep(.26,.52,g.r))*(1.-COLOR.a);
 // Woven underlayer, machined substrate, chipped lacquer and grime in seams.
 float chip=smoothstep(.61,.79,.37*g.r+.31*fine+.32*trim.b)*plate;
 float seam=(1.-smoothstep(.12,.59,trim.a))*plate;
 vec3 alloy=vec3(.43,.48,.51)*(.71+.48*fine);
 vec3 cloth=COLOR.rgb*(.72+.38*g.r+.17*weave);
 vec3 paint=mix(COLOR.rgb*(.64+.41*g.r+.26*trim.b),alloy,chip);
 ALBEDO=mix(cloth,paint,plate)*(1.-.48*seam)+vec3(.007,.011,.015);
 ALBEDO=mix(ALBEDO,alloy,scuff*.37*plate)*(1.-.31*grit);
 METALLIC=mix(.035,.79,plate)-.46*enamel*(1.-chip);
 ROUGHNESS=clamp(.85-.5*plate+.22*(fine-.45)+.19*seam+.12*chip+.09*grit,.24,.92);
 NORMAL_MAP=vec3(.5+(g.rg-.5)*.19+(trim.rg-.5)*plate*.4+vec2(weave,-weave)*.066*(1.-plate),1.);
 AO=1.-.44*seam;
 EMISSION=COLOR.rgb*COLOR.a*.94+vec3(.044,.076,.102)*rim;
}
