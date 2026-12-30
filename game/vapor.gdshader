shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color;
void vertex(){
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz,0.),vec4(INV_VIEW_MATRIX[1].xyz,0.),vec4(INV_VIEW_MATRIX[2].xyz,0.),MODEL_MATRIX[3]);
}
void fragment(){
 vec2 p=UV;
 float seed=fract(dot(MODEL_MATRIX[3].xz,vec2(.133,.287)));
 float n=texture(grain,p*.14+seed+vec2(TIME*.012,TIME*.09)).r;
 float fine=texture(grain,p*.26+vec2(TIME*.033,TIME*.119)).r;
 n=mix(n,fine,.36);
 float beam=abs(p.x-.5+.19*(n-.5));
 float a=1.-smoothstep(.02,.45-.37*p.y,beam);
 ALBEDO=tint*mix(.66,1.3,p.y);
 vec2 field=p*vec2(11.,15.)+vec2(sin(TIME*.8+p.y*3.),TIME*1.05);
 float speck=texture(grain,floor(field)*.071).r;
 float dust=(1.-smoothstep(.014,.087,length(fract(field)-.5)))*step(.64,speck);
 float cone=(1.-smoothstep(.0,.42-.29*p.y,abs(p.x-.5)))*smoothstep(.0,.57,p.y)*(1.-smoothstep(.8,1.,p.y));
 ALBEDO+=dust*1.35;
 ALPHA=a*n*smoothstep(0.,.75,p.y)*(1.-smoothstep(.88,1.,p.y))*.62+cone*(.105+dust*.55);
}
