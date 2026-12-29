shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never;
uniform vec3 tint : source_color;
void fragment(){
 float rim=pow(1.-abs(dot(NORMAL,VIEW)),2.);
 float scan=step(.44,fract(UV.y*38.-TIME*1.8));
 ALBEDO=tint*(.25+rim*1.25+scan*.95);
 ALPHA=.76;
}
