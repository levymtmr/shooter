shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;
varying vec2 ground;
void vertex(){
 ground=VERTEX.xz;
}
void fragment(){
 vec2 q=abs(ground);
 vec2 d=max(q-vec2(1.42,.52),vec2(0.));
 float shade=.84*(1.-smoothstep(.01,.37,dot(d,d)));
 float x=ground.x;
 float front=smoothstep(1.62,1.92,x)*(1.-smoothstep(1.94,4.26,x));
 float rear=smoothstep(1.62,1.95,-x)*(1.-smoothstep(1.97,3.18,-x));
 float spread=.21+.23*max(0.,q.x-1.86);
 float beam=(front+rear)*(1.-smoothstep(.02,spread,abs(q.y-.47)));
 ALBEDO=mix(vec3(.003,.006,.009),x>0.?vec3(.35,.76,1.):vec3(1.,.012,.05),beam);
 ALPHA=max(shade,beam*.58);
}
