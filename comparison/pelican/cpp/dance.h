#pragma once
#include "forms.h"
// Timings are continuous in seconds so overview renders sample the same ride.
struct Motion{
 float t,ang,wheel,speed,road,stride,kick,bump,alarm,brave,hold,rock,breathe,squall,blink;
 V shift;
 float pitch,look,headPitch;
 V head;
 float flight(float dt=0)const{
  float u=t-dt;
  return pulse(u,3.075f,3.57f,4.18f,4.94f);
 }
 void set(float T,int w,int h){
  t=T;
  ang=.68f-tau*.754f*t+.047f*sin(2*tau*.754f*t)-.127f*pulse(t,3.0f,3.62f,3.84f,4.35f);
  wheel=2*ang;road=.412f*(1.36f-wheel);speed=.754f*tau*.824f;
  stride=cos(ang);kick=sin(ang*2+.3f);
  bump=.005f*sin(3*road)+.0018f*sin(9.5f*road);
  alarm=pulse(t,2.97f,3.32f,3.66f,4.42f);
  brave=sstep(4.36f,5.17f,t);
  hold=flight();
  rock=pulse(t,3.0f,3.4f,3.51f,3.88f)-.79f*pulse(t,3.46f,3.96f,4.04f,4.65f)+.27f*pulse(t,4.05f,4.56f,4.61f,5.03f);
  squall=pulse(t,2.855f,3.09f,3.84f,4.81f);
  lean=.027f*stride+.089f*rock;
  breathe=sin(t*4.35f);
  blink=0;
  for(float close:{.882f,2.31f,2.988f,4.466f,5.51f})
    blink=max(blink,pulse(t,close-.07f,close-.015f,close+.006f,close+.079f));
  shift=V(.024f*stride-.056f*alarm,.014f*kick+.007f*breathe+.044f*alarm+bump,.018f*stride);
  pitch=-.034f*stride-.026f*kick+.095f*alarm+.04f*brave;
  look=-.211f*pulse(t,.025f,.49f,1.45f,2.23f)-.21f*pulse(t,3.23f,3.68f,3.76f,4.4f)+.009f*stride;
  headPitch=.018f*sin(ang*2+.53f)+.018f*breathe+.07f*pulse(t,.48f,.9f,1.38f,2.3f)
   -.127f*pulse(t,2.86f,3.006f,3.025f,3.17f)+.199f*alarm-.094f*pulse(t,3.69f,4.1f,4.22f,4.74f)
   +.192f*brave;
  head=body({.294f+.019f*stride-.108f*alarm,2.444f+.014f*sin(ang*2+.76f)+.018f*breathe+.04f*brave+.053f*alarm,0});
  float ease=sstep(-1.15f,4.0f,t);
  float move=pulse(t,2.979f,3.68f,4.373f,5.072f);
  cam.place({.052f+.164f*(1-ease)-.09f*move,1.394f+.216f*move+.052f*brave,0},5.36f+1.65f*ease+1.38f*move,-.012f-.022f*move,.811f-.734f*ease+.084f*move,3.244f+.568f*move+.062f*brave,w,h);
 }
 V body(V p)const{
  V hip(-.243f,1.37f,0);
  return hip+rotZ(p-hip,pitch)+shift;
 }
 V skull(V p)const{return head+rotY(rotZ(p,headPitch),look);}
} act;
