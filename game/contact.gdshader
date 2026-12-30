shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;
void fragment(){
 vec2 p=UV*2.-1.;
 float near=1.-smoothstep(.025,.98,dot(p,p));
 ALBEDO=vec3(.004,.006,.011);
 ALPHA=near*.64;
}
