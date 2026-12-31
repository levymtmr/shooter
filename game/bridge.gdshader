shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D skin_albedo : source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D skin_normal : hint_normal,repeat_enable,filter_linear_mipmap;
uniform sampler2D skin_orm : repeat_enable,filter_linear_mipmap;
uniform bool has_skin=false;
uniform float cutaway=0.;
varying vec3 local_pos;
void vertex(){local_pos=VERTEX;}
void fragment(){
 if(cutaway>0. && abs(local_pos.z)<5.){
  float pattern=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.00584))));
  if(pattern<cutaway*(abs(local_pos.x)>1.25?.38:.76))discard;
 }
 ALBEDO=COLOR.rgb;
 ROUGHNESS=.58;
 METALLIC=.5;
 float led=COLOR.a;
 if(has_skin){
  vec2 uv=UV*.58;
  vec3 data=texture(skin_orm,uv).rgb;
  ALBEDO=(COLOR.rgb+.055)*(.61+texture(skin_albedo,uv).rgb)*(1.-led);
  NORMAL_MAP=texture(skin_normal,uv).rgb;
  NORMAL_MAP_DEPTH=.78;
  AO=data.r;
  ROUGHNESS=data.g;
  METALLIC=data.b*.87;
 }
 float stripe=1.-smoothstep(.048,.073,abs(abs(local_pos.x)-1.03));
 float tread=step(.55,fract((local_pos.z+local_pos.x)*2.));
 float strip=step(2.97,local_pos.y)*step(local_pos.y,3.012)*stripe;
 ALBEDO=mix(ALBEDO,vec3(.56,.25,.039),strip*(.23+.77*tread));
 EMISSION=COLOR.rgb*led*.83+vec3(.019,.041,.052)*strip;
}
