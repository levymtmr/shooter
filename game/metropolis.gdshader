shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform sampler2D paint : source_color, filter_linear_mipmap;
uniform sampler2D grain : hint_normal, filter_linear_mipmap;
uniform sampler2D finish_map : filter_linear_mipmap;
uniform vec3 tint : source_color=vec3(1.);
uniform vec3 lamp : source_color=vec3(.1,.74,1.);
uniform float light_gain=0.;
uniform bool asphalt=false;
uniform bool vehicle=false;
varying vec3 local;
void vertex(){
 local=VERTEX;
}
void fragment(){
 vec3 base=texture(paint,UV).rgb;
 vec3 orm=texture(finish_map,UV).rgb;
 NORMAL_MAP=texture(grain,UV).rgb;
 ALBEDO=base*tint;
 ROUGHNESS=clamp(orm.g,.25,.88);
 METALLIC=min(orm.b,.74);
 float peak=max(base.r,max(base.g,base.b));
 float neon=smoothstep(.36,.93,peak)*light_gain;
 EMISSION=lamp*neon+base*.034;
 if(vehicle){
  float side=abs(local.z);
  float lamp_mask=smoothstep(.29,.41,side)*(1.-smoothstep(.69,.77,side));
  lamp_mask*=smoothstep(1.43,1.79,abs(local.x))*(1.-smoothstep(.014,.049,abs(local.y-.52)));
  EMISSION+=lamp_mask*(local.x>0.?vec3(.55,1.06,1.36):vec3(1.5,.04,.017));
  ROUGHNESS=clamp(orm.g*.69,.21,.64);
 }
 if(asphalt){
  vec2 p=(MODEL_MATRIX*vec4(local,1.)).xz;
  float edge=abs(p.y);
  float lane=1.-smoothstep(.038,.059,abs(edge-3.08));
  float dash=(1.-smoothstep(.057,.082,edge))*step(.31,fract((p.x+.32)*.36));
  float stripe=max(lane,dash)*smoothstep(.06,.45,orm.g+.22*base.r);
  float wet=smoothstep(.25,.86,orm.g+base.r*.39);
  ALBEDO=mix(ALBEDO*.71+vec3(.006,.013,.023),vec3(.59,.27,.057),stripe*.85);
  ROUGHNESS=mix(.54,.12,wet);
  METALLIC=.32+.24*wet;
  float band=abs(fract(p.x/16.-.5)-.5);
  float spill=1./(1.+band*band*680.+pow(abs(edge-2.33),2.));
  EMISSION=mix(vec3(.012,.22,.38),vec3(.58,.17,.021),step(0.,p.y))*spill*(.22+wet*.78);
 }
}
