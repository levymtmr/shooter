shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform float age;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
void vertex(){
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz,0.),vec4(INV_VIEW_MATRIX[1].xyz,0.),vec4(INV_VIEW_MATRIX[2].xyz,0.),MODEL_MATRIX[3]);
}
void fragment(){
 vec2 p=UV*2.-1.;
 float n=texture(grain,p*.093+vec2(age*.09,.3)).r;
 float r=length(p);
 float core=1.-smoothstep(.02,.24+.32*n,r);
 float glow=1.-smoothstep(.06,1.,r);
 float spark=pow(max(0.,1.-abs(p.y)*22.),3.)*glow;
 float flame=1.-smoothstep(.0,.19+.22*n,r);
 vec3 color=vec3(1.,.31,.054)*(core*core*2.6+glow*glow*.47+spark*.63);
 ALBEDO=(color+vec3(3.,2.,1.)*flame)*(1.-smoothstep(.03,.34,age));
 float smoke=glow*n*n*smoothstep(.04,.2,age)*(1.-smoothstep(.23,1.,age));
 ALBEDO+=vec3(.53,.41,.33)*smoke;
 ALPHA=1.;
}
