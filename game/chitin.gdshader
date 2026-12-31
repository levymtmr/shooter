shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
instance uniform vec4 gait=vec4(0.);
uniform sampler2D scales : repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap;
varying vec2 shell_uv;
varying vec2 flank;
void vertex(){
 flank=vec2(VERTEX.x,abs(VERTEX.z));
 shell_uv=vec2(VERTEX.x+VERTEX.z*.48,VERTEX.y-VERTEX.z*.6)*.57;
 float joint=UV2.x;
 if(joint>.5 && joint<2.5){
  float swing=sin(gait.x)*(joint<1.5?1.:-1.);
  float tip=smoothstep(.23,.7,abs(VERTEX.z));
  VERTEX.x+=tip*swing*.265*gait.y;
  VERTEX.y+=tip*max(0.,cos(gait.x)*(joint<1.5?1.:-1.))*.236*gait.y;
  VERTEX.z*=1.-tip*gait.w*.45;
 }else if(joint>2.5){
  VERTEX.z*=1.+gait.z*.6;
  VERTEX.x+=gait.z*.21;
 }
 VERTEX.y*=1.-.77*gait.w;
}
void fragment(){
 NORMAL_MAP=texture(relief,shell_uv).rgb;
 NORMAL_MAP_DEPTH=.67;
 vec3 pits=texture(scales,shell_uv*.72).rgb;
 float ridge=smoothstep(.29,.73,pits.b);
 float bands=smoothstep(.14,.46,abs(fract(flank.x*4.9+flank.y*1.22+pits.b*.31)-.5));
 float plate=1.-smoothstep(.21,.39,flank.y);
 ALBEDO=COLOR.rgb*(.24+1.19*ridge)*vec3(.93,.81,.69);
 ALBEDO*=1.-.55*plate*bands;
 ALBEDO+=vec3(.26,.15,.064)*plate*smoothstep(.71,.86,pits.r);
 NORMAL_MAP.xy+=vec2(pits.r-.5,pits.b-.5)*.36;
 AO=.52+.48*ridge;
 ROUGHNESS=.41+.34*pits.g;
 METALLIC=.16;
 EMISSION=COLOR.a*COLOR.rgb*(.66+gait.z*1.6);
}
