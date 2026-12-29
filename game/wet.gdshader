shader_type spatial;
render_mode unshaded;
uniform sampler2D grain : repeat_enable, filter_linear;
void fragment(){
 vec2 p=(UV-.5)*vec2(42.,25.);
 vec2 a=abs(p);
 vec2 f=abs(fract(p/vec2(3.,2.))-.5);
 float n=texture(grain,p*.026).r;
 float grit=texture(grain,p*vec2(.14,.67)).r;
 float wet=smoothstep(.47,.64,n+.13*(grit-.5));
 float seam=smoothstep(.48,.5,max(f.x,f.y));
 vec3 base=vec3(.029,.049,.084)*(.25+n+grit*.55)*(1.-.77*seam);
 float lane=abs(a.x-8.9);
 float paint=1.-smoothstep(.04,.07,lane);
 paint+=step(abs(a.y-8.9),.18)*step(.56,fract((p.x+p.y)*1.5))*step(a.x,9.);
 paint+=step(abs(a.x-1.85),.045)*step(.45,fract(p.y*.6));
 float ring=step(abs(length(p)-2.6),.047)+step(abs(length(p)-2.8),.025);
 base+=vec3(.52,.24,.038)*paint*smoothstep(.32,.66,grit);
 base+=vec3(.09,.24,.29)*ring*grit;
 vec2 drain=abs(a-vec2(15.,0.));
 if(drain.x<.42){
  base*=.14+.6*step(.72,fract(p.y*4.));
 }
 vec3 neon=mix(vec3(.01,.42,.8),vec3(.96,.014,.16),smoothstep(-3.,3.,p.x));
 float streak=abs(fract((p.x+.6*grit)/4.)-.5);
 float reflection=1./(1.+.13*(20.-a.x)*(20.-a.x));
 reflection+=(.2+.8/(1.+200.*streak*streak))/(1.+.09*(p.y+11.)*(p.y+11.));
 vec2 delta=a-vec2(6.,4.);
 float pool=1./(1.+dot(delta*vec2(.43,1.),delta*vec2(.43,1.)));
 vec2 pillar=a-vec2(12.,6.);
 float hot=1./(1.+dot(pillar,pillar));
 vec3 lights=neon*reflection+vec3(.01,.36,.45)*pool+vec3(.88,.12,.02)*hot;
 vec2 edge=max(abs(delta-vec2(.22,.31))-vec2(2.5,.52),vec2(0.));
 vec2 foot=max(abs(pillar-vec2(.32,.41))-1.14,vec2(0.));
 float ao=.15+.85*smoothstep(0.,.85,min(length(edge),length(foot)));
 ALBEDO=ao*(base+lights*(.074+grit*(.105+wet*.31)));
}
