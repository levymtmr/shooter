shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
instance uniform vec4 gait=vec4(0.);
uniform sampler2D shell : source_color, filter_linear_mipmap;
uniform sampler2D relief : hint_normal, filter_linear_mipmap;
uniform sampler2D orm : filter_linear_mipmap;
uniform vec3 signal_color : source_color;
uniform int species;
varying float strike;
void vertex(){
 // Stagger neighbouring pairs and pin the roots to the thorax.
 float side=sign(VERTEX.z);
 float spread=abs(VERTEX.z);
 float tripod=side*sin(gait.x+VERTEX.x*(species==0?10.:8.));
 float tip=smoothstep(.21,.69,spread)*(1.-smoothstep(.19,.57,VERTEX.y));
 float jaw=smoothstep(.29,.81,VERTEX.x);
 float tail=species==2?smoothstep(.68,1.64,VERTEX.y):0.;
 tip*=1.-jaw;
 VERTEX.x+=tip*tripod*.16*gait.y+tail*(.38*gait.z-.05*sin(gait.x));
 VERTEX.y+=tip*max(0.,tripod)*.193*gait.y-tail*.26*gait.z;
 VERTEX.z*=1.-tip*gait.w*.52+jaw*gait.z*.36;
 VERTEX.x+=jaw*gait.z*.12;
 VERTEX.y*=1.-.74*gait.w;
 strike=max(jaw,tail)*gait.z;
}
void fragment(){
 vec3 tex=texture(shell,UV).rgb;
 vec3 mask=texture(orm,UV).rgb;
 NORMAL_MAP=texture(relief,UV).rgb;
 ALBEDO=tex;
 ROUGHNESS=clamp(mask.g,.32,.91);
 METALLIC=mask.b*.65;
 float rim=pow(1.-max(0.,dot(NORMAL,VIEW)),3.);
 EMISSION=signal_color*(rim*.11+strike*.29)+tex*.09;
}
