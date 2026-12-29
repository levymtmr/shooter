shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D grain : repeat_enable, filter_linear;
uniform int room = -1;
void fragment(){
 vec2 p=(UV-.5)*vec2(204.,94.);
 vec2 a=abs(p);
 vec2 f=abs(fract(p/vec2(3.,2.))-.5);
 float n=texture(grain,p*.026).r;
 float grit=texture(grain,p*vec2(.14,.67)).r;
 float wet=smoothstep(.47,.64,n+.13*(grit-.5));
 float seam=smoothstep(.48,.5,max(f.x,f.y));
 vec3 base=vec3(.029,.049,.084)*(.25+n+grit*.55)*(1.-.77*seam);
 vec3 lights;
 float ao=1.;
 if(room>=0){
  if(a.x>17.||a.y>12.)discard;
  bool forge=room==0;
  vec3 tint=forge?vec3(1.,.22,.022):vec3(.01,.58,.94);
  float r=forge?max(a.x,a.y):length(p);
  float edge=abs(fract(r*.20)-.5);
  float stripe=smoothstep(.476,.489,edge);
  float grate=step(abs((forge?a.x:a.y)-6.),.71);
  base*=mix(vec3(.38,.44,.58),tint,.14);
  base*=1.-grate*.78*step(.54,fract((forge?p.y:p.x)*3.));
  float lines=step(abs(a.y-9.),.23)*step(.5,fract((p.x+p.y)*1.24));
  base+=tint*(.21*lines+.085*stripe);
  lights=tint*(stripe*.95+.14/(.12+abs(r-6.))+.28*grate);
  float scuff=smoothstep(.53,.73,grit)*smoothstep(.3,.55,n);
  base=mix(base,vec3(.11,.039,.014),scuff*.38);
  vec2 cover=abs(a-(forge?vec2(6.,4.):vec2(9.,5.)))-(forge?vec2(2.5,.5):vec2(.5,2.5));
  vec2 pillar=abs(a-(forge?vec2(11.,6.):vec2(4.,3.)))-1.;
  ao=.18+.82*smoothstep(0.,.95,min(length(max(cover,vec2(0.))),length(max(pillar,vec2(0.)))));
 }else{
 if(a.x>61. && a.x<69. && a.y<2.2)discard;
 vec2 block=vec2(clamp(round((a.x-11.)/16.),0.,2.),step(18.,a.y));
 vec2 local=a-vec2(11.)-block*vec2(16.,14.);
 vec2 edge=max(abs(local)-vec2(5.5,5.),vec2(0.));
 float dist=length(edge);
 float lane=min(a.x,a.y);
 float paint=step(abs(lane-.14),.045)*step(.35,fract(max(a.x,a.y)*.55));
 paint+=step(abs(lane-3.12),.055);
 paint+=step(abs(dist-.5),.18)*step(.55,fract((p.x+p.y)*1.44));
 float ring=step(abs(length(p)-2.6),.047)+step(abs(length(p)-2.8),.025);
 base+=vec3(.52,.24,.038)*paint*smoothstep(.32,.66,grit);
 base+=vec3(.09,.24,.29)*ring*grit;
 if(abs(dist-.94)<.19)base*=.14+.6*step(.72,fract((p.x+p.y)*4.));
 vec3 neon=mix(vec3(.01,.42,.8),vec3(.96,.014,.16),smoothstep(-4.,4.,p.x));
 float streak=abs(fract((p.x+.6*grit)/4.)-.5);
 float reflection=(.54+.57/(1.+200.*streak*streak))/(1.+.19*dist*dist);
 vec2 delta=a-vec2(6.+16.*clamp(round((a.x-6.)/16.),0.,2.),4.);
 float pool=1./(1.+dot(delta*vec2(.43,1.),delta*vec2(.43,1.)));
 lights=neon*reflection+vec3(.01,.36,.45)*pool;
 ao=.15+.85*smoothstep(0.,.85,min(length(max(abs(delta)-vec2(2.5,.52),vec2(0.))),dist));
 }
 ALBEDO=base*.84;
 AO=ao;
 ROUGHNESS=mix(.89,.105,wet)*(1.-.15*seam);
 METALLIC=.12+.21*wet;
 NORMAL_MAP=texture(relief,p*vec2(.23,.78)).rgb;
 NORMAL_MAP_DEPTH=.48-.31*wet;
 EMISSION=ao*lights*(.04+grit*(.09+wet*.26));
 if(room<0 && a.x>51.){
  vec3 biome=p.x<0.?vec3(.24,.065,.018):vec3(.012,.14,.104);
  ALBEDO=mix(ALBEDO,biome*(n+grit*.6),smoothstep(51.,55.,a.x)*.74);
  EMISSION+=biome*.38*wet;
 }
 if(a.x>90.||a.y>34.)ALBEDO*=.12;
 vec2 border=SCREEN_UV*2.-1.;
 float vignette=1.-.26*smoothstep(.48,1.85,dot(border,border));
 ALBEDO*=vignette;
 EMISSION*=vignette;
}
