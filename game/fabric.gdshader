shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : repeat_enable, filter_linear_mipmap;
varying vec3 pos;
// UV2.x identifies vertices authored for a limb, including wearable layers.
// The fitting room uses the same meshes with neutral instance parameters.
instance uniform vec3 dye=vec3(1.);
instance uniform vec4 limb_a=vec4(0.);
instance uniform vec4 limb_b=vec4(0.);
uniform vec4 squad_paint : source_color = vec4(0.);
uniform vec4 boss_paint : source_color = vec4(0.);
void vertex(){
 if(boss_paint.a>.5 && COLOR.r>COLOR.g*1.65 && COLOR.r>.08){
  COLOR.rgb=boss_paint.rgb*(.28+.72*COLOR.r);
 }
 if(squad_paint.a>.5 && COLOR.a<.5 && max(COLOR.r,max(COLOR.g,COLOR.b))>.083){
  COLOR.rgb=mix(COLOR.rgb,squad_paint.rgb,.54);
 }
 pos=VERTEX;
 int joint=int(UV2.x+.5);
 if(joint==1 || joint==2){
  vec3 hand=joint==1?limb_a.xyz:limb_b.xyz;
  float wrist=smoothstep(joint==1?.19:.045,joint==1?.702:.364,pos.x);
  float elbow=1.-smoothstep(1.12,1.39,pos.y);
  VERTEX+=hand*mix(.32*elbow,1.,wrist);
 }else if(joint==3){
  float a=limb_a.x*sign(pos.z);
  float bend=1.-smoothstep(.94,1.09,pos.y);
  float ang=a+bend*abs(a)*.46;
  mat2 turn=mat2(vec2(cos(ang),sin(ang)),vec2(-sin(ang),cos(ang)));
  VERTEX.xy=vec2(0.,1.27)+turn*(pos.xy-vec2(0.,1.27));
  NORMAL.xy=turn*NORMAL.xy;
 }else if(joint==4){
  float shin=clamp((pos.y-.21)/.28,0.,1.);
  float thigh=clamp((pos.y-.49)/.37,0.,1.);
  VERTEX+=mix(limb_b.xyz*shin,limb_a.xyz,thigh);
 }else if(joint==5){
  float shin=1.-smoothstep(-.52,-.23,pos.y);
  VERTEX.x+=limb_a.x*shin;
  VERTEX.y+=limb_a.y*shin;
 }
}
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
 ALBEDO*=mix(vec3(1.),dye,smoothstep(.025,.095,max(COLOR.r,COLOR.b)-min(COLOR.r,COLOR.b)));
 ALBEDO=mix(ALBEDO,alloy,scuff*.37*plate)*(1.-.31*grit);
 METALLIC=mix(.035,.79,plate)-.46*enamel*(1.-chip);
 ROUGHNESS=clamp(.85-.5*plate+.22*(fine-.45)+.19*seam+.12*chip+.09*grit,.24,.92);
 NORMAL_MAP=vec3(.5+(g.rg-.5)*.19+(trim.rg-.5)*plate*.4+vec2(weave,-weave)*.066*(1.-plate),1.);
 AO=1.-.44*seam;
 vec3 key=mat3(VIEW_MATRIX)*normalize(vec3(.70,.63,.34));
 float facing=.35+.65*max(0.,dot(NORMAL,key));
 EMISSION=min(vec3(1.03),COLOR.rgb*COLOR.a*.86+vec3(.105,.163,.21)*rim*facing);
}
