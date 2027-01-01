shader_type spatial;
render_mode unshaded;
uniform sampler2D skin_map : source_color;
void vertex(){
 float slice=floor(VERTEX.y*21.);
 float noise=fract(sin(slice*37.4+floor(TIME*13.))*4321.);
 VERTEX.x+=step(.91,noise)*(noise-.952)*4.;
}
void fragment(){
 float line=sin(FRAGCOORD.y*1.7+TIME*6.);
 float rim=pow(1.-abs(dot(NORMAL,VIEW)),2.);
 ALBEDO=texture(skin_map,UV).rgb*vec3(.36,.58,.81)+vec3(.07,.63,1.)*(.1+rim*.62+.05*line);
}
