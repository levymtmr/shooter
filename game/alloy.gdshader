shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D surface_map : repeat_enable, filter_linear_mipmap;
uniform sampler2D plates : repeat_enable, filter_linear_mipmap;
uniform float wear_strength : hint_range(0.0,1.0)=.65;
uniform int sector = -1;
varying vec3 local_pos;
void vertex(){local_pos=VERTEX;}
void fragment(){
 vec4 plate=texture(plates,UV*.55);
 float n=texture(surface_map,UV*.23).r;
 // Offset the grime from the panel UVs to break up repeating modules.
 vec2 dirt_uv=vec2(local_pos.x+local_pos.z*.78,local_pos.y*.34+local_pos.z*.13);
 float dirt=texture(surface_map,dirt_uv*.22).r;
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
 vec3 lamp=mix(COLOR.rgb,vec3(1.),.065);
 if(sector>=0){
  vec3 tint=sector==0?vec3(1.,.29,.037):(sector==1?vec3(.07,.79,1.):vec3(.29,.91,.085));
  lamp=mix(lamp,tint,.78);
  ALBEDO*=sector==0?vec3(1.38,.81,.59):(sector==1?vec3(1.04,1.32,1.54):vec3(.73,1.17,.62));
  if(sector==2)ROUGHNESS*=.62;
 }
 EMISSION=lamp*led*1.13+vec3(.035,.064,.075)*edge*(1.-led);
}
