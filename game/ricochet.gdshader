shader_type particles;
render_mode disable_force, disable_velocity;
// CUSTOM.x receives the walkable plane altitude at emission, including raised decks.
void process(){
 CUSTOM.y+=DELTA;
 VELOCITY.y-=21.*DELTA;
 TRANSFORM[3].xyz+=VELOCITY*DELTA;
 if(TRANSFORM[3].y<CUSTOM.x && VELOCITY.y<0.){
  TRANSFORM[3].y=CUSTOM.x;
  VELOCITY*=vec3(.74,-.49,.74);
 }
 vec3 z=normalize(VELOCITY+vec3(.0001,0.,0.));
 vec3 x=normalize(cross(z,vec3(0.,1.,0.)));
 TRANSFORM[0].xyz=x*.031;
 TRANSFORM[1].xyz=cross(z,x)*.031;
 TRANSFORM[2].xyz=z*(.041+length(VELOCITY)*.027);
 COLOR.rgb=vec3(5.,1.68,.15)*(1.-smoothstep(.26,.8,CUSTOM.y));
 if(CUSTOM.y>.79)ACTIVE=false;
}
