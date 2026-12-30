shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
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
 EMISSION=COLOR.rgb*COLOR.a*1.1;
}
