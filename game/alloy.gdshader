shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D skin_albedo : source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D skin_normal : hint_normal,repeat_enable,filter_linear_mipmap;
uniform sampler2D skin_orm : repeat_enable,filter_linear_mipmap;
uniform bool has_skin=false;
uniform sampler2D surface_map : repeat_enable, filter_linear_mipmap;
uniform sampler2D service : repeat_enable, filter_linear_mipmap;
uniform sampler2D plates : repeat_enable, filter_linear_mipmap;
uniform float wear_strength : hint_range(0.0,1.0)=.65;
uniform int sector = -1;
#include "res://floor_maps.gdshaderinc"
uniform bool deck=false;
uniform bool shop=false;
uniform sampler2DArray irradiance : filter_linear_mipmap, repeat_disable;
varying vec3 local_pos;
varying flat vec4 borders;
void vertex(){
 local_pos=VERTEX;
 borders=INSTANCE_CUSTOM;
 if(deck)local_pos=mat3(MODEL_MATRIX)*VERTEX;
}
void fragment(){
 vec2 uv=UV*.55;
 vec3 skin=vec3(.3);
 vec3 finish=vec3(1.,.5,.6);
 vec4 plate;
 if(has_skin){
  skin=texture(skin_albedo,uv).rgb;
  finish=texture(skin_orm,uv).rgb;
  plate=vec4(texture(skin_normal,uv).rg,finish.g,finish.r*.69);
 }else{
  plate=texture(plates,uv);
 }
 float n=has_skin?finish.g:texture(surface_map,UV*.23).r;
 // Offset the grime from the panel UVs to break up repeating modules.
 vec2 dirt_uv=vec2(local_pos.x+local_pos.z*.78,local_pos.y*.34+local_pos.z*.13);
 float dirt=has_skin?.37+.22*finish.r:texture(surface_map,dirt_uv*.22).r;
 float led=COLOR.a;
 float cavity=smoothstep(.15,.62,plate.a);
 float bare=smoothstep(.57,.73,plate.b*.47+n*.32+dirt*.21);
 float rust=smoothstep(.50,.73,n*.42+dirt*.58)*wear_strength*(1.-bare*.58);
 float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 float enamel=smoothstep(.038,.24,max(COLOR.r,COLOR.b)-min(COLOR.r,COLOR.b));
 float grease=(1.-smoothstep(.24,.44,dirt))*(1.-cavity*.59);
 vec3 paint=COLOR.rgb*(.55+.81*plate.b)+vec3(.014,.021,.025);
 vec3 pigment=mix(paint,vec3(.32,.374,.398),bare*.71);
 pigment=mix(pigment,vec3(.182,.062,.022)*(.54+dirt),rust);
 ALBEDO=pigment*(.32+.68*cavity)*(1.-.53*grease)*(1.-led);
 ROUGHNESS=clamp(.27+.32*plate.b+.33*rust-.21*bare-.19*grease,.16,.89);
 METALLIC=clamp(.61-.31*enamel+.28*bare-.54*rust,.07,.94)*(1.-led);
 NORMAL_MAP=vec3(plate.rg,1.);
 NORMAL_MAP_DEPTH=(.62+.19*rust)*(1.-led);
 AO=.37+.63*cavity;
 if(has_skin){
  vec3 coat=COLOR.rgb*(.57+skin*1.36)+skin*.056;
  ALBEDO=coat*(1.-led)*(.47+.53*finish.r);
  ROUGHNESS=clamp(finish.g+.035-.095*enamel,.19,.85);
  METALLIC=finish.b*(1.-.32*enamel);
  NORMAL_MAP_DEPTH=.73*(1.-led);
  AO=finish.r;
 }
 vec3 lamp=mix(COLOR.rgb,vec3(1.),.065);
 if(sector>=0){
  vec3 tint=sector==0?vec3(1.,.29,.037):(sector==1?vec3(.07,.79,1.):vec3(.29,.91,.085));
  lamp=mix(lamp,tint,.78);
  ALBEDO*=sector==0?vec3(1.38,.81,.59):(sector==1?vec3(1.04,1.32,1.54):vec3(.73,1.17,.62));
  if(sector==2)ROUGHNESS*=.62;
 }
 // Per-module occlusion from the generated floor plan. No screen-space pass.
 float shade=1.;
 if(deck){
  vec4 mask=borders;
  float cargo=step(1.5,mask.x);
  mask.x-=cargo*2.;
  vec2 q=local_pos.xz;
  vec4 gap=2.-vec4(q,-q);
  float edge_ao=dot(mask,1.-smoothstep(vec4(.24),vec4(1.24),gap));
  float box_ao=1.-smoothstep(.02,.69,length(max(abs(q)-vec2(1.),vec2(0.))));
  shade=clamp(1.-edge_ao*.62-cargo*box_ao*.73,.16,1.);
  vec2 floor_uv=(MODEL_MATRIX[3].xz+q)*.125;
  vec4 wear=texture(service,floor_uv);
  if(has_albedo)ALBEDO=texture(floor_albedo,floor_uv).rgb*shade;
  if(has_normal)NORMAL_MAP=texture(floor_normal,floor_uv).rgb;
  float wet=.12+.48*clamp(edge_ao,0.,1.)+.14*(1.-cavity);
  ALBEDO=mix(ALBEDO,vec3(.51,.235,.019),wear.r*.8)*(1.-.11*wear.g-.26*wet);
  METALLIC=mix(METALLIC,.8,wet);
  ROUGHNESS=mix(wear.b,.05,wet);
  if(has_orm){
   vec3 packed_map=texture(floor_orm,floor_uv).rgb;
   AO*=packed_map.r;
   ROUGHNESS=mix(packed_map.g,.05,wet);
   METALLIC=mix(packed_map.b,.8,wet);
  }
  if(has_roughness)ROUGHNESS=mix(texture(floor_roughness,floor_uv).r,.05,wet);
  led=max(led,wear.a*.68);
  lamp=mix(lamp,sector==0?vec3(1.,.3,.04):vec3(.01,.76,1.),wear.a);
  AO*=shade;
  ALBEDO*=shade;
 }
 float rose=smoothstep(.35,.79,lamp.r-lamp.g)*smoothstep(.04,.23,lamp.b);
 lamp=mix(lamp,vec3(.52,.128,.14),rose*.68);
 float core=.54+.32*cavity;
 // Diffuse reflections must not turn lit metal into a white disk.
 METALLIC*=1.-led;
 ROUGHNESS=mix(ROUGHNESS,.72,led);
 EMISSION=lamp*led*core+vec3(.035,.064,.075)*edge*(1.-led)*shade;
 if(shop){
  vec2 uv=(MODEL_MATRIX*vec4(local_pos,1.)).xz/vec2(248.,112.)+.5;
  vec3 bounce=texture(irradiance,vec3(uv,0.)).rgb;
  bounce.g+=.077*bounce.r;
  EMISSION+=bounce*(.032+ALBEDO*1.25)*cavity*(1.-led);
 }
 EMISSION=min(EMISSION,vec3(1.04));
}
