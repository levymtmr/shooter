shader_type spatial;
render_mode unshaded;
void fragment(){
 vec2 p=VERTEX.xy;
 vec2 q=UV*vec2(42.,25.);
 float ripple=sin(q.y*92.+TIME*3.+sin(q.x*7.))*.05;
 float wet=smoothstep(.2,1.,sin(q.x*2.+sin(q.y))+cos(q.y*3.)+ripple*5.);
 vec3 neon=mix(vec3(.015,.38,.54),vec3(.65,.025,.21),step(21.,q.x));
 float shine=pow(abs(q.x-21.)/21.,4.)+exp(-abs(q.y-1.)*.45)*(.6+.4*sin(q.x*2.));
 vec2 edge=abs(fract(q*.5)-.5);
 ALBEDO=vec3(.012,.025,.052)+neon*shine*(.08+wet*.33+ripple)+step(.491,max(edge.x,edge.y))*.025;
}
