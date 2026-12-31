shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D cloth : source_color, repeat_disable, filter_linear_mipmap;
uniform sampler2D relief : hint_normal, repeat_disable, filter_linear_mipmap;
uniform sampler2D packed : repeat_disable, filter_linear_mipmap;
uniform sampler2D patina : repeat_enable, filter_linear_mipmap;
varying vec2 pattern;
varying float fabric;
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
 vec3 pos=VERTEX;
 // Weighted surfaces store rest coordinates above the legacy joint tags.
 bool bound=UV2.y>1.;
 fabric=step(9.,UV2.y);
 pattern=bound?UV2:vec2(pos.x+.73*pos.z,pos.y-.44*pos.z)*1.53;
 int joint=bound?0:int(UV2.x+.5);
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
 float peak=max(COLOR.r,max(COLOR.g,COLOR.b));
 float chroma=peak-min(COLOR.r,min(COLOR.g,COLOR.b));
 vec2 tile=vec2(step(.076,peak),step(.055,chroma));
 tile=mix(tile,vec2(0.),fabric);
 vec2 uv=.5*tile+.012+fract(pattern)*.476;
 vec2 dx=dFdx(pattern)*.476;
 vec2 dy=dFdy(pattern)*.476;
 vec3 tex=textureGrad(cloth,uv,dx,dy).rgb;
 vec3 orm=textureGrad(packed,uv,dx,dy).rgb;
 NORMAL_MAP=textureGrad(relief,uv,dx,dy).rgb;
 NORMAL_MAP_DEPTH=.88;
 ALBEDO=COLOR.rgb*(.15+tex*1.17)+vec3(.006,.009,.014);
 ALBEDO*=mix(vec3(1.),dye,smoothstep(.025,.095,abs(COLOR.r-COLOR.b)));
 // Break up large painted areas with brushed edges and faded field dyes.
 float luma=dot(ALBEDO,vec3(.2126,.7152,.0722));
 float enamel=(1.-COLOR.a)*smoothstep(.045,.25,chroma);
 ALBEDO=mix(ALBEDO,luma*vec3(1.,.93,.81),.34*enamel);
 AO=orm.r;
 float lens=step(.5,COLOR.a);
 ROUGHNESS=mix(clamp(.29+.69*orm.g,.5,.94),.34,lens);
 SPECULAR=mix(.31,.12,fabric);
 METALLIC=orm.b*.81;
 vec3 weather=texture(patina,pattern*.83).rgb;
 float field=mix(.62,1.29,weather.g);
 ALBEDO*=mix(vec3(1.),vec3(field,field*.98,field*.91),fabric*.91);
 ALBEDO*=.68+.6*weather.r;
 float wear=max(smoothstep(.69,.87,tex.r),smoothstep(.69,.91,weather.r))*tile.x;
 ROUGHNESS=clamp(ROUGHNESS+.27*(weather.r-.5),.32,.94);
 ALBEDO=mix(ALBEDO,vec3(.34,.39,.42),wear*.68);
 float rim=pow(1.-clamp(dot(normalize(NORMAL),VIEW),0.,1.),3.);
 vec3 key=mat3(VIEW_MATRIX)*normalize(vec3(.70,.63,.34));
 float facing=.35+.65*max(0.,dot(NORMAL,key));
 EMISSION=min(vec3(1.03),COLOR.rgb*COLOR.a*.54+vec3(.045,.078,.11)*rim*facing);
}
