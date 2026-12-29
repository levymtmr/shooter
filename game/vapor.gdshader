shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color;
void vertex(){
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz,0.),vec4(INV_VIEW_MATRIX[1].xyz,0.),vec4(INV_VIEW_MATRIX[2].xyz,0.),MODEL_MATRIX[3]);
}
void fragment(){
 vec2 p=UV;
 float n=texture(grain,p*.14+vec2(TIME*.012,TIME*.09)).r;
 float beam=abs(p.x-.5+.19*(n-.5));
 float a=1.-smoothstep(.02,.45-.37*p.y,beam);
 ALBEDO=tint;
 ALPHA=a*n*smoothstep(0.,.75,p.y)*(1.-smoothstep(.88,1.,p.y))*.46;
}
