/* The Third Lid | Relay, C
 *
 * A thumb draws up a small patch of loaded skin and lets it slip.
 * Two outputs hear the same performance from opposite sides of the rim.
 * The world uses a separate seed and its own miniature acoustics.
 */
#ifdef __APPLE__
#include <pthread/qos.h>
#endif
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum { HZ=48000, FRAMES=8*HZ, PRE=36000, BEAT=36000, FPSAMPLES=2000 };
#define PI 3.14159265358979323846
#define TAU (2.0*PI)
typedef struct { double l, r; } Pair;
static Pair track[FRAMES];
static uint32_t seed;
static inline double noise(void){
    seed ^= seed << 13; seed ^= seed >> 17; seed ^= seed << 5;
    return seed*(1./2147483648.)-1;
}
static inline double rand01(void){ return .5*(noise()+1); }
static inline double sq(double x){ return x*x; }
static inline double ramp(double x){
    if(x<=0) return 0;
    if(x>=1) return 1;
    return x*x*(3-2*x);
}
static inline double ease(double lo,double hi,double x){ return ramp((x-lo)/(hi-lo)); }
static inline double mix(double a,double b,double u){ return a+(b-a)*u; }
static inline double bump(double x){ return exp(-x*x); }
static inline void put(int i,double x,double pan){
    if((unsigned)i>=FRAMES) return;
    track[i].l+=sqrt(1-pan)*x;
    track[i].r+=sqrt(1+pan)*x;
}
static inline int seconds(double t){return (int)lround(t*HZ);}
static inline int picture(double t){return PRE+seconds(t);}

/* A band of filtered air, in a state-variable filter with a moving pole.
 * Internal state is continuous even across a fast resonant sweep. */
typedef struct {double a,b;} Band;
static inline double band(Band *s,double x,double hz,double q){
    double g=tan(PI*hz/HZ), k=1./q;
    double high=(x-(g+k)*s->a-s->b)/(1+g*(g+k));
    double mid=s->a+g*high, low=s->b+g*mid;
    s->a=mid+g*high;
    s->b=low+g*mid;
    return k*mid*sqrt(3*HZ*q/(PI*hz));
}

/* The first family of modes comes from the loaded centre. The other,
 * short-lived family belongs to the unweighted circular rim. Its modes
 * travel in pairs, split a little by the uneven pull of the lacing. */
typedef struct {
    double ratio,weight,decay,phase,position;
} Mode;
static const Mode modes[]={
   {1.00000, .843, .427,  .00,  .00},
   {2.00168, .361, .332,  .28, -.34},
   {2.99650,-.219, .281, -.27,  .31},
   {4.01570, .137, .132,  .92,  .37},
   {4.98240, .076, .142, -.36, -.25},
   {6.03750,-.059, .107,  .34,  .32},
   {7.06100, .027, .076,  .05, -.38},
   {1.59334, .221, .132,  .74, -.29},
   {1.60432, .111, .118, -.35,  .31},
   {2.13553,-.106, .054,  .81, -.18},
   {2.29499, .198, .087, -.26,  .22},
   {2.30723, .079, .059, -.25, -.21},
   {2.65784, .075, .061,  .32, -.23},
   {2.91342,-.045, .092,  .95,  .38},
   {3.15455, .084, .037, -.43, -.46},
   {3.49992, .058, .049,  .63,  .51},
   {3.61502,-.044, .053, -.50,  .28},
   {4.78352, .033, .030,  .71, -.24},
   {5.63190,-.032, .036,  .13,  .28},
   {7.44617, .024, .029, -.62,  .39},
   {1.00323, .137, .409,  .98, -.29},
   {1.98831, .134, .258,  .29,  .48},
   {3.01264, .081, .235, -.78, -.43},
   {4.00217, .072, .209, -.71,  .51}
};
typedef struct {
    double beat,hz,level,hard,place,pan,stop;
} Stroke;
static const Stroke part[]={
 /* Dm9. The first and third fingerings are allowed to ring. */
 {0,   293.664768,.95, .42,.21,-.10,1.143},
 {1.5, 440.000000,.69, .31,.37, .05, .303},
 {2,   659.255114,.84, .57,.33, .13, .878},
 {3.5, 698.456463,.61, .29,.39, .07, .284},
 /* Am7. The pads return late on the last three notes. */
 {4,   659.255114,.87, .54,.24, .11,1.424},
 {6,   523.251131,.74, .45,.32, .01, .684},
 {7,   440.000000,.82, .26,.19,-.09,1.752}
};

static void thumb(Stroke p,int start){
    Band pad={0},flesh={0},fibre={0};
    double h=p.hard;
    double pull=.00259-.00131*h;
    double attack=TAU*p.hz;

    for(int n=0;n<seconds(.082);n++){
        double t=n/(double)HZ, breath=noise();
        double b=band(&pad,breath,461-122*ramp(t/.019),1.35);
        double m=band(&flesh,breath,1620-547*ramp(t/.018),1.11);
        double k=band(&fibre,breath,3670,1.94);
        double sound=(.134*b+.062*m+.071*h*k)*ramp(t/.0014)*exp(-t/.0111);
        /* A dull knock from the thumb giving way, coupled to the head. */
        sound+=.492*ramp(t/.00162)*exp(-t/.0186)*sin(TAU*(106*t+.93*(1-exp(-t/.0051))));
        sound+=.296*ramp(t/.0021)*exp(-t/.019)*sin(TAU*(199*t+.417*(1-exp(-t/.0039))));
        sound*=ease(.082,.067,t);
        put(start+n,sound*p.level,p.pan-.061);
    }
    for(size_t k=0;k<sizeof(modes)/sizeof(modes[0]);k++){
        Mode m=modes[k];
        double f=m.ratio;
        double brightness=exp(-.111*(f-1)*(.95-h));
        double shape=.946+.193*cos((k+1)*p.place*PI+.36);
        double amp=m.weight*p.level*brightness*shape;
        double life=m.decay*(.883+.137*h+.224*sqrt(293.664768/p.hz));
        double place=p.pan+m.position;
        double phase=m.phase+.112*noise();
        double pressure=.018+.021*h;
        double ring=m.ratio<=1.001?0:(.00053*noise());
        double wob=.0000077*sqrt(f)*noise();
        double shoulder=exp(-1./(life*HZ)),v=amp;
        int len=seconds(fmin(8.,fmin(life*11.,p.stop+.306)));
        for(int n=0;n<len&&start+n<FRAMES;n++){
            double t=n/(double)HZ;
            double damper=fmax(0,t-p.stop);
            double contact=ramp(t/(pull*(1+.231*f)));
            double slip=pressure*.023*(1-exp(-t/.023));
            double relaxed=(1+ring)*t+slip+wob*sin(29*t+phase);
            double phi=attack*f*relaxed+phase;
            double tremor=1+.045*(1-exp(-t/.086))*sin(TAU*(3.51+.148*k)*t+phase);
            double value=v*contact*sin(phi)*tremor*exp(-damper*(17.+3.4*f));
            value*=ease(len,len-207,n);
            put(start+n,value,place);
            v*=shoulder;
        }

    }

}
/* Short, lossy return paths through the instrument's wooden hoop.
 * No external room, delay bed, accompaniment or backing track. */
static void hoop(void){
    double l=0,r=0;
    for(int i=213;i<FRAMES;i++){
        double a=track[i-81].l-.41*track[i-171].r+.35*track[i-208].l;
        double b=track[i-87].r-.41*track[i-160].l+.35*track[i-213].r;
        l+=.315*(a-l); r+=.315*(b-r);
        track[i].l+=.174*l;
        track[i].r+=.174*r;
    }
}
static void melody(int single){
    seed=0x1123207bu;
    if(single){
        Stroke d=part[0];
        d.pan=0; d.stop=5.7;
        thumb(d,seconds(.020));
    }else{
        for(size_t k=0;k<sizeof(part)/sizeof(part[0]);k++){
            Stroke p=part[k];
            thumb(p,PRE+(int)lround(BEAT*p.beat));
        }
    }
    hoop();
}

/* Film time is normalised over the first through the last picture,
 * so the 143 intervals of the eye score occupy 143/24 seconds. */
static inline double cues(double key){ return key*143./24.; }

/* Saccades. A quiet, short, pressure-driven scrape moves with the
 * pupil. The fluid in the corner gathers and releases after the turn. */
static void turn(double key0,double key1,double dx,double weight){
    double begin=cues(key0),length=cues(key1-key0);
    Band soft={0},fibre={0},tear={0};
    double phase=0;
    for(int n=0;n<seconds(length+.051);n++){
        double t=n/(double)HZ,u=t/length;
        double env=pow(fmax(0.,sin(PI*fmin(1.,u))),1.6);
        double pan=dx*(-.189+.378*ramp(u));
        double air=noise();
        double a=band(&soft,air,142+72*bump((u-.43)/.33),1.67);
        double b=band(&fibre,air,865+632*ramp(u),2.51);
        double c=band(&tear,air,2190-1211*ramp(u),2.26);
        double snap=bump((u-.737)/.093);
        phase+=TAU*(461+264*ramp(u)+56*snap)/HZ;
        double v=(.064*a+.021*b+.009*c+.146*sin(phase)*snap)*env;
        v+=.024*snap*(c+b)*.63;
        double slow=bump((u-.804)/.157);
        double glide=TAU*length*(249*u+49*u*u+64*u*u*u);
        v+=.054*slow*sin(glide)*env;
        put(picture(begin)+n,weight*v,pan);
    }
}
/* An individual capillary detaching from the rim leaves a minute
 * upward bubble tone. Its radius falls, so its resonant pitch rises. */
static void bead(double onset,double initial,double decay,double gain,double pan){
    int count=seconds(8*decay);
    double phase=0;
    Band snap={0};
    for(int n=0;n<count;n++){
        double t=n/(double)HZ,u=t/decay;
        phase+=TAU*initial*(1+.327*(1-exp(-u)))/HZ;
        double b=band(&snap,noise(),1320,2.16);
        double v=sin(phase)+.14*sin(phase*1.943)+.154*b*exp(-u);
        v*=gain*ramp(t/.00054)*exp(-u)*ease(8.,7.,u);
        put(picture(onset)+n,v,pan);
    }
}
/* The transparent membrane goes right to left first, then springs
 * back. Friction follows its velocity, while a wet seal seats at rest. */
static void swipe(double key0,double key1,int dir,double gain){
    double begin=cues(key0),length=cues(key1-key0);
    int start=picture(begin);
    Band low={0},wet={0},silk={0},bubbles={0},edge={0};
    double phase=0;
    for(int n=0;n<seconds(length);n++){
        double t=n/(double)HZ,u=t/length,pos=ramp(u);
        double speed=4*u*(1-u),enter=ramp((u-.036)/.153)*ramp((.957-u)/.157);
        double pan=dir*(pos-.5)*1.394;
        double a=noise(),c=noise();
        double f=dir<0?mix(982,329,pos):mix(329,1190,pos);
        double skin=band(&low,a,110+165*speed,1.04);
        double pad=band(&wet,a,f,2.03);
        double sheen=band(&silk,c,1560+1630*speed,1.31);
        double torn=band(&bubbles,c,3890+760*pos,2.39);
        double fluid=band(&edge,a,2.043*f,3.69);
        double ripple=.739+.136*sin(TAU*(8.771*pos))+.111*sin(TAU*(17*pos+.237));
        double drag=bump((u-.209)/.062)+bump((u-.804)/.116);
        phase+=TAU*(140+157*speed+59*pos)/HZ;
        double sig=.135*skin+.066*pad+.057*fluid+.017*sheen+.007*torn;
        sig*=speed*enter*ripple;
        sig+=drag*(.044*pad+.014*sheen+.208*sin(phase))*enter;
        put(start+n,sig*gain,pan);
    }
    for(int k=0;k<27;k++){
        double u=.154+.70*rand01(),pos=ramp(u);
        double f=.5+.5*(dir<0?1-pos:pos);
        double base=(831+962*rand01())*f;
        double decay=.0034+.0117*rand01();
        double volume=gain*(.061+.118*rand01());
        bead(begin+u*length,base,decay,volume,dir*1.246*(pos-.5));
    }
    double end=begin+.817*length;
    /* The first meniscus parts at the old corner. Smaller droplets
     * trail it by a few milliseconds in the direction of travel. */
    bead(begin+.157*length,dir<0?303:382,.0146,gain*.346,-dir*.457);
    bead(begin+.186*length,dir<0?473:612,.0086,gain*.205,-dir*.378);
    bead(begin+.203*length,dir<0?778:856,.0046,gain*.156,-dir*.336);
    double phase2=0;
    for(int n=0;n<seconds(.119);n++){
        double t=n/(double)HZ;
        double x=t/.019;
        phase2+=TAU*(86+169*exp(-x*1.8))/HZ;
        double seal=.692*sin(phase2)+.147*sin(phase2*2.33)+.041*noise();
        put(picture(end)+n,gain*seal*ramp(t/.0032)*exp(-x)*ease(.119,.097,t),dir*.404);
    }
    bead(end+.0017,dir<0?637:864,.0106,gain*.251,dir*.429);
    bead(end+.0314,dir<0?692:756,.0061,gain*.182,dir*.483);
    bead(end+.0121,dir<0?373:534,.0161,gain*.277,dir*.513);
}
/* The little shape crossing the canopy's reflection beats at the
 * picture's exact 117 radians per shot. Each downstroke folds air. */
static void wings(void){
    Band pressure={0},silk={0},quill={0};
    for(int n=0;n<seconds(cues(.426));n++){
        double key=n/(143.*FPSAMPLES);
        double x=-1.09+4.77*key;
        double phase=117*key;
        double approach=exp(-sq(x/.753));
        double vel=fabs(cos(phase));
        double stroke=pow(vel,4.5)*(.70+.30*cos(phase))*(.87+.18*cos(phase*.417));
        double paper=.667+.187*cos(phase*12)+.127*sin(phase*23);
        double air=noise();
        double a=band(&pressure,air,331-104*x,1.18);
        double b=band(&silk,air,1811-614*x+466*vel,1.54);
        double c=band(&quill,air,4528-1771*x,2.46);
        double sound=(.069*a+.026*b+.021*paper*c)*stroke;
        sound+=.011*vel*(a+b);
        sound*=approach*ease(0,.024,key)*ease(.42,.387,key);
        put(PRE+n,sound,.784*tanh(1.994*x));
    }
}
/* A slow draw of breath and granular movement under the small scales,
 * following the tightening, expansion and last tightening of the slit. */
static void tension(double a,double b,int inhale,double amount){
    int start=picture(cues(a));
    double span=cues(b-a);
    Band throat={0},nostril={0},scale={0};
    for(int n=0;n<seconds(span);n++){
        double u=n/(span*HZ);
        double air=noise();
        double t=inhale?u:1-u;
        double chest=band(&throat,air,97+45*t,1.06);
        double hiss=band(&nostril,air,492+519*t,1.86);
        double skin=band(&scale,air,1726+760*t,.93);
        double env=sq(sin(PI*u))*(.897+.063*sin(17*u)+.052*cos(53*u));
        double sound=.041*chest+.017*hiss+.008*skin;
        put(start+n,sound*env*amount,inhale?.218:-.222);
    }
    for(int i=0;i<28;i++){
        double u=rand01(),f=392+.45*rand01()*3510;
        double t=cues(a)+span*u,angle=.7*noise();
        double strength=amount*.013*sq(sin(PI*u))*(1.+rand01());
        Band dust={0};
        for(int j=0;j<938;j++){
            double x=j/(double)HZ;
            double value=band(&dust,noise(),f,1.37)*ramp(x/.0013)*exp(-x/.0041);
            put(picture(t)+j,strength*value,angle);
        }
    }
}
/* Faint insect chirrs and leaf air behind the reflected boughs. */
static void canopy(void){
    Band layer[4]={0};
    for(int i=0;i<FRAMES;i++){
        double t=(i-PRE)/(double)HZ;
        double air=noise();
        double l=band(layer,air,824,1.19)+.383*band(layer+1,noise(),3530,1.6);
        double r=band(layer+2,air,716,1.1)+.393*band(layer+3,noise(),4307,1.28);
        double v=.0053*(.76+.19*cos(2.11*t)+.137*sin(9.9*t));
        v*=1-.593*(ease(2.1,2.46,t)-ease(2.72,3.15,t));
        v*=ease(-.73,.062,t)*ease(6.781,5.282,t);
        track[i].l+=v*l; track[i].r+=v*r;
    }
    for(int k=0;k<8;k++){
        double starts[]={-.112,.421,1.748,1.957,3.514,3.824,4.655,5.606};
        double phase=0,span=.061+.187*rand01();
        double freq=3319+918*rand01(),side=(k%2?-.671:.613);
        for(int n=0;n<seconds(span);n++){
            double t=n/(double)HZ,u=t/span;
            double chirp=sin(TAU*t*34.73);
            phase+=TAU*(freq*(1+.033*sin(PI*u))+.17*freq*.051*chirp)/HZ;
            double thin=.0136*(sin(phase)+.28*sin(phase*1.518));
            double pulse=sq(.5+.5*chirp);
            put(picture(starts[k])+n,thin*pulse*sq(sin(PI*u)),side);
        }
    }
}
static void world(void){
    seed=0x91d47751u;
    canopy();
    wings();
    turn(.121,.154, 1,.84);
    turn(.230,.265, 1,.56);
    turn(.412,.460,-1,.38);
    turn(.714,.748, 1,.90);
    turn(.876,.914,-1,.61);
    tension(.001,.159,1,.58);
    tension(.167,.317,0,.78);
    tension(.465,.804,1,1.);
    tension(.849,.999,0,.79);
    swipe(.366,.425,-1,1.);
    swipe(.431,.506,1,.87);
}

/* Remove subsonic pressure, leave headroom, taper to silence and
 * encode explicit signed little-endian stereo samples without headers. */
static int finish(int scene){
    double last[2]={0},high[2]={0},peak=0;
    double pole=exp(-TAU*23/HZ);
    double bias[2]={0};
    for(int i=0;i<FRAMES;i++){
        double edge=ease(FRAMES-1,FRAMES-1-7200,i);
        double v[2]={track[i].l,track[i].r};
        for(int c=0;c<2;c++){
            high[c]=pole*(high[c]+v[c]-last[c]);
            last[c]=v[c];
            if(!isfinite(high[c])) return 3;
            double w=scene==1?.72:.618;
            double sample=tanh(w*high[c]);
            bias[c]+=.001963*(sample-bias[c]);
            v[c]=(sample-bias[c])*edge;
            peak=fmax(peak,fabs(v[c]));
        }
        track[i]=(Pair){v[0],v[1]};
    }
    if(!(peak>0))return 4;
    unsigned char bytes[4096];
    double scale=.724*32767/peak;
    for(int i=0;i<FRAMES;i++){
        uint16_t left=(uint16_t)(int16_t)lrint(track[i].l*scale);
        uint16_t right=(uint16_t)(int16_t)lrint(track[i].r*scale);
        int n=(i%1024)*4;
        bytes[n]=(uint8_t)left; bytes[n+1]=(uint8_t)(left>>8);
        bytes[n+2]=(uint8_t)right; bytes[n+3]=(uint8_t)(right>>8);
        if(n==4092&&fwrite(bytes,1,4096,stdout)!=4096) return 5;
    }
    return fflush(stdout)?6:0;
}
int main(int argc,char **argv){
    #ifdef __APPLE__
    pthread_set_qos_class_self_np(QOS_CLASS_UTILITY,-4);
#endif
    if(argc!=2) return 2;
    int mode=!strcmp(argv[1],"music")?0:!strcmp(argv[1],"world")?1:!strcmp(argv[1],"note")?2:-1;
    if(mode<0)return 2;
    if(mode==1)world();
    else melody(mode==2);
    return finish(mode);
}
