shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never;
uniform vec3 tint : source_color;
void fragment(){
 float rim=pow(1.-abs(dot(NORMAL,VIEW)),2.);
 float scan=step(.44,fract(UV.y*38.-TIME*1.8));
 ALBEDO=min(tint*(.18+rim*.69+scan*.47),vec3(.91));
 ALPHA=.62;
}
