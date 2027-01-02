shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D service : repeat_enable, filter_linear_mipmap;
uniform sampler2D grain : repeat_enable, filter_linear;
uniform sampler2D plates : repeat_enable, filter_linear_mipmap;
#include "res://floor_maps.gdshaderinc"
uniform float reflection_strength : hint_range(0.,2.)=1.;
uniform float wear_strength : hint_range(0.,1.)=.8;
uniform bool hive=false;
uniform int sector = -1;
uniform int room = -1;
void fragment(){
 vec2 p=(UV-.5)*vec2(248.,112.);
 vec2 a=abs(p);
 vec4 sheet=texture(plates,p*.125);
 vec4 wear=texture(service,p*.125);
 float n=texture(grain,p*.012).r;
 float grit=texture(grain,p*.061).r;
 float erosion=sheet.b*.6+.4*grit;
 // Moisture follows service channels and low seams, away from plate centres.
 vec2 tile=abs(fract(p*.5)-.5)*2.;
 float groove=smoothstep(.7,.99,max(tile.x,tile.y));
 float channel=1.-smoothstep(.12,.78,abs(a.y-3.38));
 if(room>=0)channel=1.-smoothstep(.12,.67,abs(a.x-6.15));
 float wet=clamp(.16+groove*.24+channel*(.42+.18*n)+wear.g*.17,0.,1.);
 float exposed=smoothstep(.56,.73,sheet.b*.57+grit*.43);
 float seam=1.-smoothstep(.21,.61,sheet.a);
 float rust=smoothstep(.52,.78,erosion)*wear_strength*groove*.46;
 vec3 base=mix(vec3(.082,.109,.129),vec3(.135,.083,.061),rust);
 if(has_albedo)base=texture(floor_albedo,p*.125).rgb;
 base*=.69+erosion*.42;
 base=mix(base,vec3(.023,.022,.037),wear.g*.19);
 base=mix(base,vec3(.61,.287,.043),wear.r*.83);
 vec2 ripple=(sheet.rg-.5)*.28+(grit-.5)*vec2(.11,.21);
 vec3 lights;
 float ao=1.;
 float walk=0.;
 if(room>=0){
  if(a.x>17.||a.y>12.)discard;
  bool forge=room==0;
  vec3 tint=forge?vec3(1.,.37,.077):vec3(.05,.65,.95);
  if(hive){
   tint=vec3(.99,.44,.058);
   float resin=smoothstep(.48,.67,grit+.16*sin(p.x*1.83+sheet.g*4.1+p.y*.65));
   base=mix(base*vec3(1.4,1.08,.76),vec3(.077,.048,.035),resin);
   wet=max(wet,resin*.84);
   base+=vec3(.17,.25,.03)*resin*smoothstep(.69,.75,erosion);
  }else if(sector==0){
   tint=vec3(1.,.24,.03);
   base=mix(base,vec3(.19,.099,.063),.23*rust);
  }else if(sector==1){
   tint=vec3(.1,.8,1.);
   vec2 tile=abs(fract(p*.7)-.5);
   base=mix(base,vec3(.22,.34,.38),.65*(1.-step(.48,max(tile.x,tile.y)))*smoothstep(.28,.54,grit));
  }else if(sector==2){
   tint=vec3(.36,.88,.03);
   float stream=1.-smoothstep(.59,.72,abs(a.x-3.1));
   wet=max(wet,stream);
   base=mix(base,vec3(.034,.105,.024),.46+stream*.4);
   base+=stream*tint*.18*smoothstep(.42,.58,texture(grain,p*.19+vec2(0.,TIME*.06)).r);
  }
  float paint=step(abs(a.y-7.75),.36)*step(.48,fract((p.x+p.y)*.72));
  paint+=step(abs(a.y-5.4),.058)*step(a.x,5.4);
  paint+=step(abs(a.x-7.08),.09)*step(a.y,7.);
  base=mix(base,vec3(.46,.215,.055),paint*smoothstep(.34,.54,erosion)*.78);
  float drain=1.-smoothstep(.38,.43,abs(a.x-6.15));
  float bars=smoothstep(.24,.38,abs(fract(p.y*5.)-.5));
  base=mix(base,vec3(.009,.012,.014)+bars*vec3(.14,.154,.16),drain);
  float oil=smoothstep(.58,.66,grit)*wet;
  base*=1.-.41*oil;
  vec2 strip=abs(p+ripple*1.7)-vec2(5.,4.);
  float shine=1./(1.+dot(strip*vec2(.52,3.8),strip*vec2(.52,3.8)));
  float wall=1./(1.+4.*pow(abs(a.y-9.85+ripple.y),2.));
  lights=tint*(.41*shine+wall*.38+(sector>=0?.16:0.));
  lights+=vec3(.12,.32,.44)*(.09+.26*wet)/(1.+.3*abs(a.x-8.));
  vec2 cover=abs(a-(forge?vec2(5.,4.):vec2(4.,3.)))-(forge?vec2(2.5,.5):vec2(1.));
  ao=.17+.83*smoothstep(0.,.85,length(max(cover,vec2(0.))));
  ao*=1.-.56*smoothstep(7.45,8.65,a.x)*step(1.8,a.y)*step(a.y,7.9);
  wet*=1.-drain;
  base=mix(base,vec3(.045,.075,.085),.11);
 }else{
 if(a.x>61. && a.x<73. && a.y<2.2)discard;
 vec2 block=vec2(clamp(round((a.x-11.)/16.),0.,2.),step(18.,a.y));
 vec2 local=a-vec2(11.)-block*vec2(16.,14.);
 if(a.x>86.)local=a-vec2(97.,a.y>22.5?30.:15.);
 vec2 edge=max(abs(local)-vec2(5.5,5.),vec2(0.));
 float dist=length(edge);
 float road=3.46+2.78*smoothstep(44.,59.,a.x);
 float lane=min(a.x,a.y);
 float paint=step(abs(lane-.14),.045)*step(.35,fract(max(a.x,a.y)*.55));
 paint+=step(abs(lane-3.12),.055);
 paint+=step(abs(dist-.5),.18)*step(.55,fract((p.x+p.y)*1.44));
 float ring=step(abs(length(p)-2.6),.047)+step(abs(length(p)-2.8),.025);
 base+=vec3(.52,.24,.038)*paint*smoothstep(.32,.66,grit);
 base+=vec3(.09,.24,.29)*ring*grit;
 if(abs(dist-.94)<.19)base*=.14+.6*step(.72,fract((p.x+p.y)*4.));
 vec3 neon=mix(vec3(.01,.42,.8),vec3(.34,.086,.14),smoothstep(-4.,4.,p.x));
 // Match the signed block indices used by the storefront generator.
 vec2 center=(a-local)*sign(p);
 float shop=mod(trunc(center.x/4.)+trunc(center.y/7.),3.);
 if(center.y==-11. && center.x==-11.)shop=2.;
 if(center.y==-11. && center.x==-27.)shop=0.;
 vec3 tint=shop<.5?vec3(.047,.48,.64):(shop<1.5?vec3(.54,.114,.16):vec3(1.,.48,.046));
 neon=mix(neon,tint,1.-smoothstep(48.,54.,a.x));
 float streak=abs(fract((local.x+.59*grit+.21*n)/2.1)-.5);
 float tread=abs(abs(a.y-1.92)-.69);
 float track=(1.-smoothstep(.075,.23,tread))*smoothstep(.14,.56,grit);
 base*=1.-.42*track;
 wet*=1.-.48*track;
 float drain=(1.-smoothstep(.121,.16,abs(a.y-3.38)))*step(.31,fract(a.x*.43));
 base=mix(base,vec3(.014,.019,.023)+vec3(.119)*smoothstep(.51,.84,fract(a.x*7.)),drain);
 wet*=1.-drain;
 float reflection=(.54+.57/(1.+200.*streak*streak))/(1.+.19*dist*dist);
 vec2 delta=a-vec2(6.+16.*clamp(round((a.x-6.)/16.),0.,2.),4.);
 float pool=1./(1.+dot(delta*vec2(.43,1.),delta*vec2(.43,1.)));
 float spill=1.-smoothstep(.3,5.9,abs(p.y-center.y-5.));
 reflection+=spill*(.45+1.8/(1.+115.*streak*streak))*(1.-smoothstep(4.,6.,abs(local.x)));
 lights=neon*reflection+vec3(.01,.36,.45)*pool;
 float gate=length(max(a-vec2(72.,2.42),vec2(0.)));
 lights+=step(60.,a.x)*mix(vec3(1.,.34,.02),vec3(.02,.75,1.),step(0.,p.x))*.37/(1.+gate*gate);
 // Wide concrete pedestrian ribbons, recessed joints and worn safety paint.
 float curb=a.y-road;
 float plaza=step(abs(a.x-27.),6.)*step(abs(a.y-25.),5.6);
 walk=max(plaza,1.-smoothstep(1.48,1.55,dist));
 walk=max(walk,step(0.,curb)*(1.-smoothstep(2.24,2.34,curb))*step(a.x,97.));
 float north=step(abs(p.y+32.1),1.56)*step(a.x,46.);
 walk=max(walk,north);
 float joint=max(tile.x,tile.y);
 float slab=1.-smoothstep(.92,.998,joint);
 vec3 concrete=vec3(.235,.29,.32)*(.66+.46*grit)*(.35+.65*slab);
 float trim=1.-smoothstep(.055,.089,abs(curb-.14));
 trim*=step(a.x,97.)*step(.12,fract(a.x*.48));
 concrete=mix(concrete,vec3(.68,.39,.085),trim*(.68+.3*erosion));
 float guide=north*step(abs(p.y+30.76),.065)*step(.14,fract(a.x*.39));
 concrete=mix(concrete,vec3(.61,.42,.12),guide);
 base=mix(base,concrete,walk*.88);
 wet*=1.-.61*walk;
 seam*=1.-.8*walk;
 float pole=abs(mod(a.x-4.+8.,16.)-8.);
 vec2 glow=vec2(pole,(a.y-7.91)*1.35);
 vec2 entry=vec2(a.x-27.,p.y+33.45);
 lights+=mix(vec3(1.,.41,.08),vec3(.08,.7,1.),step(0.,p.x))*.86/(1.+dot(entry,entry)*.56);
 lights+=step(48.,a.x)*vec3(.10,.37,.49)/(1.+dot(glow,glow));
 ao=.15+.85*smoothstep(0.,.85,min(length(max(abs(delta)-vec2(.54,.34),vec2(0.))),dist+plaza));
 }
 // Worn edges catch light along the grooves; fine debris stays in the seams.
 float lip=(1.-smoothstep(.03,.145,abs(sheet.a-.63)))*exposed;
 base=mix(base,vec3(.31,.34,.36),lip*.65);
 base*=1.-.41*seam*grit;
 ALBEDO=base*(1.-.76*seam)*(1.-.64*wet);
 AO=ao;
 ROUGHNESS=mix(clamp(wear.b+.19*rust-.2*lip,.28,.89),.05,wet);
 METALLIC=mix(.45+.29*lip-.31*rust,.8,wet);
 if(has_orm){
  vec3 orm=texture(floor_orm,p*.125).rgb;
  AO*=orm.r;
  METALLIC=mix(orm.b,.8,wet);
  ROUGHNESS=mix(orm.g,.05,wet);
 }
 if(has_roughness)ROUGHNESS=mix(texture(floor_roughness,p*.125).r,.05,wet);
 NORMAL_MAP=has_normal?texture(floor_normal,p*.125).rgb:vec3(sheet.rg,1.);
 NORMAL_MAP_DEPTH=.84-.66*wet;
 EMISSION=wear.a*vec3(.027,.63,.82)+ao*lights*(.036+.18*wet+.029*grit)*reflection_strength;
 if(room<0 && a.x>51.){
  vec3 biome=p.x<0.?vec3(.24,.065,.018):vec3(.012,.14,.104);
  float roadway=abs(length(vec2(max(a.x-97.,0.),a.y))-mix(1.92,4.7,smoothstep(44.,59.,a.x)));
  float verge=smoothstep(1.35,1.56,roadway);
  ALBEDO=mix(ALBEDO,biome*(n+grit*.6),smoothstep(51.,55.,a.x)*.66*verge*(1.-walk));
  ALBEDO*=.56+.44*verge;
  vec2 rim=max(abs(a-vec2(66.75,2.46))-vec2(6.22,.38),vec2(0.));
  float contact=smoothstep(0.,.84,length(rim));
  ALBEDO*=.27+.73*contact;
  AO*=.3+.7*contact;
  float service_lane=step(52.,a.x)*step(a.x,73.)*step(a.y,3.4);
  float stripes=step(.53,fract((p.x+p.y)*1.35))*step(2.87,a.y);
  ALBEDO=mix(ALBEDO,vec3(.47,.26,.05),stripes*service_lane*smoothstep(.31,.55,erosion));
  ALBEDO*=1.-service_lane*seam*.58;
  EMISSION+=biome*.38*wet;
 }
 if(a.x>110.||a.y>42.)ALBEDO*=.12;
 vec2 border=SCREEN_UV*2.-1.;
 float vignette=1.-.26*smoothstep(.48,1.85,dot(border,border));
 ALBEDO*=vignette;
 EMISSION=min(EMISSION,vec3(.78))*vignette;
}
