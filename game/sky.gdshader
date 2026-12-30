shader_type sky;
// Static light strips and dark silhouettes for the specular environment.
void sky(){
 vec3 d=EYEDIR;
 float u=atan(d.z,d.x)*3.81972;
 float tower=fract(sin(floor(u)*31.4)*493.7);
 float h=d.y;
 vec3 tint=mix(vec3(.02,.65,1.),vec3(.55,.138,.16),smoothstep(-.34,.34,d.x));
 vec3 sky=mix(vec3(.095,.11,.21),vec3(.025,.055,.13),max(h,0.));
 if(h<tower*.64+.19){
  float windows=step(.42,fract(h*21.))*step(.25,fract(u*3.));
  sky=vec3(.015,.022,.05)+tint*(windows*.22+step(.93,fract(u))*1.7);
 }
 COLOR=sky*.27+vec3(.19,.29,.34)*smoothstep(.82,.99,d.y);
}
