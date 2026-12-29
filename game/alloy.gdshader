shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D surface_map : repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap;
void fragment(){
 vec3 wear=texture(surface_map,UV).rgb;
 float led=COLOR.a;
 ALBEDO=COLOR.rgb*(1.-led)* (.76+.48*wear.r);
 ROUGHNESS=mix(.28,.68,wear.g);
 METALLIC=(.28+.43*wear.b)*(1.-led);
 NORMAL_MAP=texture(relief,UV).rgb;
 NORMAL_MAP_DEPTH=.24*(1.-led);
 float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 EMISSION=COLOR.rgb*led*1.8+vec3(.024,.072,.105)*edge*(1.-led);
 vec2 border=SCREEN_UV*2.-1.;
 float vignette=1.-.26*smoothstep(.48,1.85,dot(border,border));
 ALBEDO*=vignette;
 EMISSION*=vignette;
}
