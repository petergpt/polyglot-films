// SPLASH, a Pelican Express film. All timing comes from the requested frame.
#include "form.h"
#include "lens.h"
#include "cycle.h"
#include "bird.h"
#include "wing.h"
#include "breaker.h"
#include "coast.h"
#include "optics.h"

static void direct(f t){
    sec=t;
    f crank=t*.903f+.127f*(1-smooth(0,1.23f,t))+.024f*sinf(t*2.8f)-.137f*smooth(2.86f,3.49f,t)+.1f*smooth(3.62f,4.85f,t);
    phase=TAU*(crank+.081f);
    travel=phase*(GEAR/COG)*WR;
    reach=bump(t,2.979f,3.587f,3.899f,4.73f);
    gust=bump(t,2.9f,3.31f,3.45f,4.52f);
    excite=bump(t,2.905f,3.107f,3.566f,4.813f);
    shock=bump(t,2.842f,3.063f,3.312f,4.137f);
    fluff=.18f*bump(t,2.51f,2.88f,3.33f,3.94f)+gust*(.73f+.164f*sinf(26*t));
    pride=smooth(4.442f,5.177f,t);
    dip=bump(t,2.97f,3.392f,3.73f,4.4f);
    tuck=bump(t,4.f,4.531f,4.606f,5.098f);
    wince=bump(t,3.05f,3.132f,3.157f,3.221f);
    blink=mx(mx(bump(t,1.267f,1.363f,1.387f,1.483f),wince),bump(t,4.573f,4.677f,4.71f,4.819f));
    blink=sat(blink*1.082f);
    grin=.002f+.081f*shock+.019f*pride;
    f pressure=sinf(2*phase-.764f);
    bob=.025f*pressure+.018f*sinf(phase-.48f)-.070f*gust+.029f*tuck;
    tilt=.023f*sinf(phase+.335f)-.042f*gust+.056f*pride;
    hip=V(-.456,1.495,0);
    head=V(.421+.040*sinf(phase+.215f)-.129*shock-.061*pride,2.875+.018*sinf(phase*2-1.26f)-.12*dip+.058*pride,.019*cosf(phase));
    f widen=bump(t,2.383f,3.431f,4.092f,5.418f);
    yaw=RAD*(25.f*(1-smooth(-.39f,3.61f,t))+4.61f*widen-1.7f*smooth(4.0f,6,t));
    f high=1.642f+.088f*widen+.048f*pride+.012f*sinf(t*2.5f);
    P target=V(.095+.053*cosf(t*.78)-.104*widen,high,0);
    f pull=7.363f+1.018f*widen+.12f*smooth(0,2.45f,t);
    camera=target+V(pull*sinf(yaw),1.577f+.112f*sinf(t*1.2f+.42f)-high,pull*cosf(yaw));
    forward=unit(target-camera);right=unit(cross(forward,Y));up=cross(right,forward);
    focal=H*1.979f;
    sun=unit(V(-.313,.099,-1));key=unit(V(-.677,.705,-.49));
}
static void hero(void){
    f wobble=.016f*sinf(phase-.784f)+.062f*excite*sinf(10.8f*sec);
    Matrix bike=pivot(ID,O,X,wobble);
    neckPose=shift(pivot(bike,hip,Z,tilt),Y*bob);
    neckPose=pivot(neckPose,hip,Y,.055f*sinf(phase)-.18f*gust);
    f nod=.022f*sinf(phase*2-1.78f)+.033f*sinf(sec*4.f)+.094f*shock-.109f*dip+.124f*pride;
    headPose=pivot(shift(neckPose,head),O,Y,-.084f-.098f*sinf(3.31f*sec)-.109f*gust);
    headPose=pivot(headPose,O,Z,nod);
    model=bike;cycle();
    for(int s=-1;s<=1;s+=2){
        P k=pos(neckPose,V(-.024+.126*s*cosf(phase),1.402-.041*s*sinf(phase),.306*s))-bike.o;
        foot(s,V(dot(k,bike.x),dot(k,bike.y),dot(k,bike.z)));
    }
    model=neckPose;trunk();neck();wings();
    face();model=ID;
}
static void frame(int index,int total){
    model=ID;
    direct((f)(6.0*index/total));
    sky();
    hero();
    light_rider();
    street();splash();
    paint(W>=1280?2:3);
    finish();
}
int main(int argc,char **argv){
    if(argc!=7||atoi(argv[1])!=6)return 1;
    W=atoi(argv[2]);H=atoi(argv[3]);int first=atoi(argv[4]),count=atoi(argv[5]),total=atoi(argv[6]);
    if(W<1||H<1||first<0||count<1||first+count>total)return 2;
    image=malloc(W*H*sizeof(Pixel));out=malloc(W*H*3);
    if(!image||!out)return 3;
    loop(i,count){
        frame(first+i,total);
        if(fwrite(out,3,W*H,stdout)!=(size_t)(W*H))return 4;
    }
    return fflush(stdout)?5:0;
}
