shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D surface_map : repeat_enable, filter_linear_mipmap;
uniform sampler2D plates : repeat_enable, filter_linear_mipmap;
uniform float wear_strength : hint_range(0.0,1.0)=.65;
void fragment(){
 vec4 plate=texture(plates,UV*.55);
 float n=texture(surface_map,UV*.23).r;
 float led=COLOR.a;
 float cavity=smoothstep(.15,.62,plate.a);
 float rust=smoothstep(.55,.72,plate.b*.63+n*.37)*wear_strength;
 float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 vec3 pigment=mix(COLOR.rgb,vec3(.173,.061,.028),rust);
 ALBEDO=(pigment*(.44+.89*plate.b)+vec3(.017,.024,.028))*(.32+.68*cavity)*(1.-led);
 ROUGHNESS=clamp(.24+.38*plate.b+.29*rust,.22,.89);
 METALLIC=(.67-.45*rust)*(1.-led);
 NORMAL_MAP=vec3(plate.rg,1.);
 NORMAL_MAP_DEPTH=.69*(1.-led);
 AO=.37+.63*cavity;
 vec3 lamp=mix(COLOR.rgb,vec3(1.),.065);
 EMISSION=lamp*led*1.13+vec3(.035,.064,.075)*edge*(1.-led);
}
