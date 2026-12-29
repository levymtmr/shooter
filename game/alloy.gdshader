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
 EMISSION=COLOR.rgb*led*1.8;
}
