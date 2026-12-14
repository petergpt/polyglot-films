// Air Mail. A small acoustical workshop for a Tcl score.
// This program takes notes and gestures on stdin. No samples or input media.
#include <stdio.h>
#include <stdint.h>
#include <stdbool.h>
#include <string.h>
#include <stdlib.h>
#include <math.h>

enum { SR=48000, TAB=65536 };
static const double tau=6.28318530717958647692;
typedef struct { float left,right; } Stereo;
typedef struct { double x,y; } Band;
static Stereo *dry,*send;
static int n,rotation;
static double wave[TAB+1];
static double clip(double t){return t<=0?0:t>=1?1:t;}
static double ease(double t){t=clip(t);return t*t*(3.-2.*t);}
static double oscillator(double cycles){
    cycles-=floor(cycles);
    double p=cycles*TAB;
    unsigned i=(unsigned)p;
    return wave[i]+(wave[i+1]-wave[i])*(p-i);
}
static double db(double d){return pow(10,d/20);}
static double noise(uint32_t *r){
    *r^=*r<<13;*r^=*r>>17;*r^=*r<<5;
    return (int32_t)*r*(1.0/2147483648.0);
}
static double lp(double *s,double x,double alpha){*s+=(x-*s)*alpha;return *s;}
static double band(Band *b,double x,double hz,double q){
    double f=2*oscillator(.5*fmin(hz,10000)/SR);
    b->x+=f*b->y;
    b->y+=f*(x-b->x-b->y/q);
    return b->y;
}
static void put(int i,double value,double pan,double wet){
    double left=value*sqrt(.5-.5*pan),right=value*sqrt(.5+.5*pan);
    dry[i].left+=left;dry[i].right+=right;
    send[i].left+=left*wet;send[i].right+=right*wet;
}
enum Voice{REED,WOOD,GLASS,BOW,BASS,AIR,BRUSH,WATER,SWEEP,THUD,RATTLE,MOTOR,PUFF,BUBBLE,PING,HALO,WHISTLE,PAPER,DRUM};
static int instrument(const char *code){
    static const char *names[]={"reed","wood","glass","bow","bass","air","brush","water","sweep","thud","rattle","motor","puff","bubble","ping","halo","whistle","paper","drum",NULL};
    for(int i=0;names[i];i++)if(!strcmp(names[i],code))return i;
    fprintf(stderr,"Unknown instrument %s\n",code);exit(2);
}
static void voice(int id,double when,double len,const char *name,double hz,double amp,double pan0,double pan1,double a,double wet) {
    const int type=instrument(name),samples=lround(len*SR);
    if(samples<3||len>12||!isfinite(amp)||hz<=0||hz>15000||fabs(pan0)>1||fabs(pan1)>1){fprintf(stderr,"Bad parameters on note %d\n",id);exit(2);}
    int i=(int)lround(when*SR)-rotation;
    i=(i%n+n)%n;
    uint32_t seed=0x928af35du+(uint32_t)id*0x85ebca6bu;
    const double v=.5+.496*noise(&seed),p0=.5*noise(&seed),base=hz/SR;
    double ph=0,ph1=0,ph2=0,lp1=0,lp2=0,low=0,lp4=0;
    Band b1={0},b2={0},b3={0};
    double crack=0,curl=0;
    amp=db(amp);
    for(int j=0;j<samples;j++,i=(i+1==n?0:i+1)){
        double t=j/(double)SR,u=j/(double)samples,fromEnd=len-t;
        double input=noise(&seed),s=0,delta=base;
        double vibrato=oscillator((4.68+v*.95)*t+p0);
        double drift=oscillator(t*(.72+.22*v)+v);
        double pan=pan0+(pan1-pan0)*ease(u);
        double fizz=input-lp(&lp4,input,.35);
        switch(type){
        case REED:{
            // Two free reeds very slightly apart. Breath pressure also affects tuning.
            double env=ease(t/.045)*ease(fromEnd/.095)*(.87+.07*drift+.06*vibrato)*exp(-.28*u);
            double breath=lp(&lp1,input,.009);
            delta*=1-.015*exp(-t*67)+.0029*vibrato*ease(t/.18)+.0016*drift+.014*breath+a*ease((u-.53)/.43);
            ph1+=delta*(1.0032+.0008*v);
            double p=ph+.022*oscillator(ph*2.004);
            s=(.53*oscillator(p)+.37*oscillator(ph1)+.29*oscillator(2*p)+.11*oscillator(2*ph1)+.13*oscillator(3*p)+.075*oscillator(4*p))*env;
            s+=.20*exp(-t*24)*band(&b1,fizz,2200,.75)*ease(t/.004);
            break;}
        case WOOD:case GLASS:case PING:{
            double x=type==WOOD?5.7:type==PING?2.3:1.5;
            double e=exp(-t*x)*ease(t/.0021)*ease(fromEnd/.073);
            double pa=type==WOOD?2.012:type==PING?2.68:2.0037;
            double pb=type==WOOD?3.93:type==PING?4.50:3.009;
            double shell=.84*oscillator(ph)+.21*oscillator(ph*1.003);
            shell+=exp(-t*4)*(.43*oscillator(pa*ph)+.23*oscillator(pb*ph))+.13*oscillator(ph*5.01)*exp(-t*19);
            s=e*(shell+.52*exp(-t*82)*fizz);
            delta*=1+a*exp(-t*30);break;}
        case BOW:{
            // Each note has three separately bowed string lengths.
            delta*=1.+.0024*drift+.0042*ease(t/.36)*vibrato+a*ease(u);
            ph1+=base*(1.0041+.0028*oscillator(t*5.1+v));
            ph2+=base*(.9958+.003*oscillator(t*4.42+p0));
            double edge=.21*lp(&lp1,input,.19);
            double x=0;
            for(int k=1;k<=7;k++){
                double gain=(k==1?.56:.41/k)*(1-.55*ease(k*hz/6000));
                x+=gain*(oscillator(k*ph)+.61*oscillator(k*ph1+v)+.62*oscillator(k*ph2-v));
            }
            s=(x+.083*band(&b1,edge,1400,2.2))*ease(t/.29)*ease(fromEnd/.41)*(.83+.17*drift);
            break;}
        case BASS:{
            double e=ease(t/.008)*exp(-1.6*t)*ease(fromEnd/.115);
            s=e*(oscillator(ph)+.46*oscillator(2*ph)*exp(-1.1*t)+.28*oscillator(3.007*ph)*exp(-6*t)+.08*oscillator(4.004*ph));
            delta*=1.+.025*exp(-t*44)+a*ease(u);break;}
        case AIR:case WHISTLE:{
            double breath=band(&b1,input,hz*2.8,1.3);
            double slow=lp(&lp1,input,.007);
            delta*=1.+a*ease(u)+.0032*vibrato+.015*slow-.019*exp(-t*23);
            double e=ease(t/(type==AIR?.083:.048))*ease(fromEnd/.135);
            s=(.86*oscillator(ph)+.19*oscillator(2*ph)+.055*oscillator(3*ph)+.27*breath)*e*(.90+.10*drift);
            if(type==WHISTLE)s+=e*.26*oscillator(1.49*ph);
            break;}
        case BRUSH:{
            double e=exp(-t*21)*ease(t/.002)*ease(fromEnd/.05);
            s=(1.55*band(&b1,input,hz*(1+a*u),1.1)+.08*fizz+.5*band(&b2,input,hz*.43,1.55))*e;
            break;}
        case PAPER:{
            // A bending sheet releases stored energy at little creases. Each
            // release excites a different mix of the scrape and the sheet modes.
            double tension=.65+.20*oscillator(11*t+v)+.15*oscillator(27*t+p0);
            if(noise(&seed)>1.-tension*.0057){
                crack=.48+.44*noise(&seed);
                curl=.61+.36*noise(&seed);
            }
            crack*=.9933;
            double e=ease(u/.103)*ease((1-u)/.29);
            double body=band(&b1,input,hz*(1+a*u)*.84,1.38);
            double ridge=band(&b2,input,hz*.39,2.61);
            double edge=band(&b3,input,hz*(1.2+curl),1.18);
            s=(body*(.43*tension+crack)+ridge*(.29+1.18*crack)+edge*(.07+.91*crack)+.026*fizz)*e;
            break;}
        case WATER:{
            double phs=v+t*(.71+.13*v);
            double env=ease(u/.145)*ease((1-u)/.51)*(.76+.17*oscillator(phs)+.07*oscillator(2.61*phs));
            double caustic=2.3*lp(&lp2,input,.085);
            double rumble=5.3*lp(&low,input,.011);
            double hiss=band(&b1,input,2600+1300*oscillator(.5*phs),1.3);
            double spray=band(&b2,input,hz*(1+.15*drift),.82);
            s=(.68*caustic+.82*rumble+.44*a*hiss+1.27*spray)*env;
            break;}
        case SWEEP:{
            // Air moving past the ear. Negative a reverses the direction.
            double e=ease(u/.52)*ease((1-u)/.45);
            double f=hz*pow(2.,a*(u-.5));
            s=(1.18*band(&b1,input,f,1.7)+.24*band(&b2,input,f*2.25,1.1)+2.3*lp(&low,input,.019))*e;
            break;}
        case THUD:case DRUM:{
            double d=type==THUD?18:7;
            double e=exp(-t*d)*ease(t/.0012)*ease(fromEnd/.045);
            s=e*(oscillator(ph)+.49*oscillator(ph*1.66)+.3*oscillator(ph*3.82)*exp(-t*31)
              +.9*exp(-t*67)*input+.7*band(&b1,input,530,1.8));
            delta*=1+a*exp(-t*49);break;}
        case RATTLE:{
            // Different gears excite bodies of different sizes. Teeth arrive in
            // pairs, with a slightly irregular gap and one stronger impulse.
            double rotation=t*hz+a*t*t+.039*oscillator(2.53*t+v);
            double beat=rotation+.08*oscillator(.5*rotation);
            double strength=.7+.22*oscillator(.5*beat+.14)+.075*oscillator(.13*beat);
            double strike=pow(.5+.5*oscillator(beat),13)*strength;
            double body=330+390*v+hz*5;
            double ping=.71*oscillator(body*t+p0)+.31*oscillator(body*1.58*t+v);
            s=ease(t/.032)*ease(fromEnd/.076)*strike*(.23*input+
                1.06*band(&b1,input,1150+v*1260,2.6)+.43*ping+.79*band(&b2,input,body,4.6));
            break;}
        case MOTOR:{
            double e=ease(u/.31)*ease((1-u)/.39);
            delta*=1+a*(.5-ease(u))+.013*drift+.002*vibrato;
            double roar=.65+.35*oscillator(ph*2);
            s=(.46*oscillator(ph)+.32*oscillator(ph*2)+.22*oscillator(ph*5)+.16*oscillator(ph*9)
             +roar*(1.55*band(&b1,input,470,1)+.86*band(&b2,input,1240,1.4)))*e;
            break;}
        case PUFF:{
            double e=ease(t/.063)*ease(fromEnd/.125);
            delta*=1.+a*ease(u)+.11*oscillator(u*.91)+.018*oscillator(t*15)+.08*lp(&lp1,input,.04);
            double source=oscillator(ph+.19*oscillator(ph))+.51*oscillator(2*ph)+.25*oscillator(ph*3.04)+.22*input;
            s=e*(.34*source+.25*band(&b1,source,550+110*drift,3.1)+.2*band(&b2,source,930+40*drift,3.3));
            break;}
        case BUBBLE:
            delta*=1+a*ease(u);
            s=ease(t/.003)*ease(fromEnd/.025)*exp(-3*u)*(oscillator(ph)+.28*oscillator(ph*2.007));break;
        case HALO:{
            double e=ease(u/.41)*ease((1-u)/.45);
            delta*=1+.002*vibrato+a*ease(u);
            ph1+=delta*.995;ph2+=delta*1.005;
            s=e*(.46*oscillator(ph)+.27*oscillator(ph1)+.27*oscillator(ph2)+.21*oscillator(2.01*ph)+.08*oscillator(3.0*ph));
            break;}
        }
        ph+=delta;
        if(!isfinite(s)){fprintf(stderr,"Unstable voice %d\n",id);exit(2);}
        put(i,s*amp,pan,wet);
    }
}
// An eight-line diffuse room. Run the end of the loop first so the room
// and bass filter have the same state at the first and last samples.
static void hall(void){
    const int span[8]={1337,1583,1729,1987,2111,2467,2593,2861};
    float history[8][3000]={{0}};
    int at[8]={0};
    double smooth[8]={0},dcL=0,dcR=0;
    for(int step=-SR*8;step<n;step++){
        int i=(step%n+n)%n;
        double x[8],y[8];
        for(int k=0;k<8;k++)x[k]=y[k]=lp(smooth+k,history[k][at[k]],.43);
        for(int b=1;b<8;b*=2)for(int k=0;k<8;k+=b*2)for(int l=0;l<b;l++){
            double a=y[k+l],q=y[k+b+l];y[k+l]=a+q;y[k+b+l]=a-q;
        }
        for(int k=0;k<8;k++){
            history[k][at[k]]=.276*y[k]+((k&1)?send[i].right:send[i].left)*((k&2)?-.33:.33);
            if(++at[k]==span[k])at[k]=0;
        }
        double l=dry[i].left+.43*(x[0]-x[1]+x[2]+x[5]-x[7]);
        double r=dry[i].right+.43*(x[1]-x[3]+x[4]+x[6]-x[7]);
        l-=lp(&dcL,l,.0034);r-=lp(&dcR,r,.0034);
        if(step>=0){dry[i].left=l;dry[i].right=r;}
    }
}
static void byte(unsigned a){putchar(a&255);}
static void little(unsigned a,int count){while(count--){byte(a);a>>=8;}}
int main(int argc,char **argv){
    if(argc!=4)return 2;
    n=atoi(argv[1])*SR;rotation=atoi(argv[2])*(SR/24);
    double gain=db(atof(argv[3]));
    if(n<=0||n>SR*200)return 2;
    dry=calloc(n,sizeof(Stereo));send=calloc(n,sizeof(Stereo));
    if(!dry||!send)return 2;
    for(int i=0;i<=TAB;i++)wave[i]=sin(tau*i/TAB);
    double when,len,f,level,pan,to,mod,room;
    char kind[24];int id,jobs=0,r;
    while((r=scanf("%d%lf%lf%23s%lf%lf%lf%lf%lf%lf",&id,&when,&len,kind,&f,&level,&pan,&to,&mod,&room))==10){
        voice(id,when,len,kind,f,level,pan,to,mod,room);jobs++;
    }
    if(!feof(stdin)||!jobs){fprintf(stderr,"Malformed score\n");return 2;}
    hall();free(send);
    fwrite("RIFF",1,4,stdout);little(36+6*n,4);fwrite("WAVEfmt ",1,8,stdout);
    little(16,4);little(1,2);little(2,2);little(SR,4);little(SR*6,4);little(6,2);little(24,2);
    fwrite("data",1,4,stdout);little(n*6,4);
    double peak=0,energy=0;uint32_t state=34567216u;
    for(int i=0;i<n;i++){
        for(int c=0;c<2;c++){
            double x=(c?dry[i].right:dry[i].left)*gain;
            double y=.852*tanh(x/.852);
            peak=fmax(peak,fabs(y));energy+=y*y;
            little((unsigned)(int)lrint(y*8388607+.5*noise(&state)+.5*noise(&state)),3);
        }
    }
    fprintf(stderr,"%d gestures, %.1f dB peak, %.1f dB RMS, %d sample frames\n",jobs,20*log10(peak),10*log10(energy/(n*2)),n);
    free(dry);
    return ferror(stdout)?1:0;
}
