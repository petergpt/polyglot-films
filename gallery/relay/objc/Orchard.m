#import <Foundation/Foundation.h>
#include <stdint.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>

// Spring on the Far Bank. A silk zither, a cherry bough and water below.
enum { Rate=48000, Length=384000, Picture=36000 };
static const double tau=6.283185307179586;
static inline double unit(double x){return fmax(0,fmin(1,x));}
static inline double smooth(double x){x=unit(x);return x*x*(3-2*x);}
static inline double arc(double a,double b,double t){return smooth((t-a)/(b-a));}
static inline double square(double x){return x*x;}
static inline double hump(double t,double center,double width){
    double h=unit(1-square((t-center)/width));
    return h*h*h*h;
}
static inline uint32_t stir(uint32_t x){
    x^=x>>16;x*=0x7feb352d;x^=x>>15;x*=0x846ca68b;x^=x>>16;return x;
}
typedef uint32_t Seed;
static inline double hash(Seed x){return (stir(x)>>8)/16777216.;}
static inline double randomUnit(Seed*s){return hash((*s)++);}
static inline double between(Seed*s,double a,double b){return a+(b-a)*randomUnit(s);}
static inline double air(Seed*s){return 2*randomUnit(s)-1;}
static inline double wander(double t,Seed s){
    double i=floor(t),u=smooth(t-i);
    return 2*((1-u)*hash(s+(int)i)+u*hash(s+(int)i+1))-1;
}
static inline int onset(double t){return Picture+(int)llround(Rate*t);}

// A two-pole acoustic resonance, with unity response at its centre.
typedef struct {double b,g,h,x,y;} Mode;
static inline Mode band(double f,double Q){
    double w=tau*f/Rate,a=sin(w)/(2*Q);
    return (Mode){a/(1+a),2*cos(w)/(1+a),(a-1)/(1+a),0,0};
}
static inline double resonate(Mode*m,double input){
    double v=m->b*input+m->x;
    m->x=m->g*v+m->y;
    m->y=m->h*v-m->b*input;
    return v;
}
typedef struct {double l,r;} Pair;
static inline void place(Pair*bus,int i,double sample,double pan){
    if((unsigned)i>=Length)return;
    bus[i].l+=sample*sqrt(1-pan);
    bus[i].r+=sample*sqrt(1+pan);
}

@interface Performance : NSObject{
@protected
    Pair *bus;
}
-(int)writePeak:(double)goal;
@end
@implementation Performance
-(instancetype)init{
    if((self=[super init])){bus=calloc(Length,sizeof(Pair));if(!bus)abort();}
    return self;
}
-(void)dealloc{free(bus);}
-(int)writePeak:(double)goal{
    double peak=0;
    Pair dc={0};
    for(int i=0;i<Length;i++){
        double fade=arc(0,1100,i)*arc(Length-1,Length-8500,i);
        Pair v=bus[i];
        dc.l+=.0025*(v.l-dc.l);dc.r+=.0025*(v.r-dc.r);
        v.l=(v.l-dc.l)*fade;v.r=(v.r-dc.r)*fade;
        if(!isfinite(v.l)||!isfinite(v.r))return 3;
        peak=fmax(peak,fmax(fabs(v.l),fabs(v.r)));
        bus[i]=v;
    }
    if(peak<1.e-9)return 4;
    uint8_t buffer[4*1024];
    double gain=32767*goal/peak;
    for(int j=0;j<Length;j+=1024){
        int size=Length-j>1024?1024:Length-j;
        for(int i=0;i<size;i++){
            Pair v=bus[j+i];
            uint16_t l=(int16_t)lrint(gain*v.l),r=(int16_t)lrint(gain*v.r);
            buffer[i*4]=l&255;buffer[i*4+1]=l>>8;
            buffer[i*4+2]=r&255;buffer[i*4+3]=r>>8;
        }
        if(fwrite(buffer,4,size,stdout)!=size)return 5;
    }
    return 0;
}
@end

// A pluck displaces the two sides of a silk string in a triangle. The
// Fourier coefficients vary with pick position. Velocity at the bridge
// drives the body, so the lower modes gain roughly a power of n.
typedef struct {
    double beat,hz,strength,point,damper,pressure,bendAt,bendWidth;
} Stroke;
typedef struct {
    double ratio,amplitude,decay,lag,other,detune,side;
} Partial;

// A second, quieter rail carries the fine rasp of the plectrum. The
// reflection from the nut removes harmonics which have a node under it.
// During a bend the travel time of the wave changes with the tension.
typedef struct {
    double ring[512], excitation[512];
    double previous;
} StringRail;
static inline double travel(StringRail*r,int t,double pitch,double pick,double noise){
    double delay=Rate/pitch-.186;
    int i=floor(delay),j=(t-i)&511;
    double read=r->ring[j]+(delay-i)*(r->ring[(j-1)&511]-r->ring[j]);
    double bridge=.814*read+.186*r->previous;
    r->previous=read;
    int pos=t&511;
    r->excitation[pos]=noise;
    double pulse=noise-r->excitation[(t-(int)round(pick*delay))&511];
    double amplitude=bridge*.9915;
    r->ring[pos]=pulse+amplitude;
    return bridge;
}
@interface Silk : Performance
-(void)phrase;
-(void)single;
@end
@implementation Silk
-(void)pluck:(Stroke)e sample:(int)start seed:(Seed)seed{
    double f=e.hz,pan=-.17+.37*unit((f-295)/630);
    double life=fmin(5.1,e.damper+.24);
    int count=fmin(Length-start,round(Rate*life));
    Partial modes[42];
    int n=fmin(42,floor(14800/f));
    double point=e.point*.592,stiffness=.000042*pow(410/f,.47);
    double registerScale=.43+.57*sqrt(394/f);
    for(int i=0;i<n;i++){
        double h=i+1;
        double ratio=h*sqrt((1+stiffness*h*h)/(1+stiffness));
        double hz=f*ratio;
        double pluck=sin(.5*tau*h*point)/sin(.5*tau*point);
        double coating=1/(1+square(hz/(6800+2300*e.strength)));
        double radiation=.9+.23*hump(hz,1150,780)+.31*hump(hz,2710,1870);
        double amp=pluck*pow(h,-1.217)*coating*radiation*between(&seed,.92,1.08);
        double duration=registerScale*(.574/(1+.331*(h-1)+.027*square(h-1))+.017);
        modes[i]=(Partial){ratio,amp,exp(-1/(duration*Rate)),
            between(&seed,-.46,.46),between(&seed,.12,.29),
            between(&seed,.00047,.00121),between(&seed,-.16,.16)};
    }
    if(e.pressure==0)modes[0].detune=0; // Hold the tuning reference at concert D.
    Mode wood=band(816,1.83),pick=band(3920,.82),wire=band(7421,1.11);
    Mode finger=band(1581,1.27);
    Mode thumb=band(531,2.2),hull=band(291,4.3);
    Mode belly=band(1283,3.3),grain0=band(3309,3.17);
    double cycles=0;
    StringRail rail={0};
    Mode buzz=band(f*2.13,.63),scratch=band(3961,.71);
    Mode bridge=band(513,13),box=band(242,10),soundhole=band(901,11);
    Mode after=band(1441.+.31*f,33.),foot=band(652.,15.);
    Seed friction=seed+573856;
    
    for(int i=0;i<count;i++){
        double t=i/(double)Rate;
        double vibrato=e.pressure==0?0:3.6*sin(tau*(4.41*t+.69*t*t))*arc(.17,.62,t);
        double bend=e.pressure*hump(t,e.bendAt,e.bendWidth);
        double pressure=bend+vibrato+(e.pressure==0?0.:11.)*exp(-52*t);
        double pitch=exp2(pressure/1200.);
        double lift=arc(0,.00271,t),damp=arc(life,life-.071,t);
        double d=exp(-29*fmax(0,t-e.damper));
        double mid=0,side=0;
        for(int h=0;h<n;h++){
            Partial*p=&modes[h];
            double phi=tau*cycles*p->ratio+p->lag;
            // The second plane of vibration stores some energy and returns
            // it slightly out of tune. The beat rate grows with the partial.
            double a=sin(phi+.23*sin(.27*phi/(h+1))*exp(-85*t));
            double b=sin(phi*(1+p->detune)+.192);
            double vib=p->amplitude*(a+(b-a)*p->other);
            mid+=vib;
            side+=p->amplitude*(b-a)*p->other*.41+vib*p->side;
            p->amplitude*=p->decay;
        }
        cycles+=f*pitch/Rate;
        double scraping=air(&seed);
        double nail=arc(0,.00041,t)*exp(-131*t);
        double flesh=arc(0,.00057,t)*exp(-78*t);
        double grain=air(&seed)*exp(-t*38);
        double releaseNoise=(e.damper>2?0:1)*arc(0,.004,t-e.damper)*exp(-83*fmax(0,t-e.damper));
        double contact=resonate(&pick,scraping*nail)*.71+resonate(&wire,scraping*nail)*.34;
        contact+=resonate(&wood,grain*flesh)*1.38;
        contact+=resonate(&finger,scraping*(.11*releaseNoise+.028*bend/44.));
        double bruise=sin(tau*256*t)*exp(-121*t);
        double flick=grain*flesh*.79+bruise*.48;
        contact+=2.4*resonate(&thumb,flick)+1.7*resonate(&hull,flick);
        contact+=1.61*resonate(&belly,flick)+1.24*resonate(&grain0,scraping*nail);
        contact+=.31*bruise;
        double force=e.strength*damp;
        double pull=arc(0,.001,t)*exp(-t*176);
        double string=.83+.17*exp(-14*t);
        double wave=travel(&rail,i,f*pitch,point,air(&friction)*pull);
        double catchTone=.77*resonate(&buzz,wave)+.88*resonate(&scratch,wave);
        double impact=sin(tau*371*t)*arc(.0,.00061,t)*exp(-t*168);
        double chest=1.24*resonate(&bridge,impact)+1.73*resonate(&box,impact)+.64*resonate(&soundhole,impact);
        contact+=1.97*catchTone+chest*1.21;
        double behindBridge=resonate(&after,(.48*mid*pull+wave));
        double underBridge=resonate(&foot,contact*.31);
        contact+=.81*behindBridge+.72*underBridge;
        side+=.35*catchTone-.14*chest-.38*behindBridge+.16*underBridge;
        mid*=string;side*=string;
        place(bus,start+i,(mid*lift*d+contact*1.12)*force,pan);
        double width=side*lift*d*force*1.17;
        bus[start+i].l+=width;bus[start+i].r-=width;
    }
}
-(void)soundboard{
    // Short local resonances of the thin wooden top, plus the two air holes.
    const double center[]={188,257,344,461,592,813,1061,1372,1722,2349,3074,4268,6221};
    const double gain[]={.48,.69,.34,.38,.17,.24,.37,.18,.19,.13,.24,.17,.12};
    enum{N=13};Mode board[N];double balance[N];
    for(int j=0;j<N;j++){
        board[j]=band(center[j],3.8+8*hash(j+113));
        balance[j]=.31*sin(6.13*j+1.73*j);
    }
    for(int i=0;i<Length;i++){
        Pair direct=bus[i];
        double v=.5*(direct.l+direct.r),l=0,r=0;
        for(int j=0;j<N;j++){
            double x=resonate(&board[j],v)*gain[j];
            l+=x*(1+balance[j]);r+=x*(1-balance[j]);
        }
        // Yield of the wood against the bridge rounds only the tallest peaks.
        bus[i]=(Pair){tanh((direct.l*.74+l)*.287),tanh((direct.r*.74+r)*.287)};
    }
}
-(void)phrase{
    const Stroke melody[]={
        {0,391.995436,.93,.182,1.76,47,.465,.39},
        {1.5,587.329536,.71,.136,.581,7,.239,.165},
        {2,880,.87,.217,1.10,61,.592,.434},
        {3.5,932.327523,.67,.151,.379,9,.162,.143},
        {4,783.990872,.97,.190,1.23,32,.352,.298},
        {5.5,659.255114,.63,.165,.615,8,.201,.189},
        {6,523.251131,.81,.206,1.11,19,.376,.337},
        {7,440,.82,.235,2.71,48,.438,.392}
    };
    for(int j=0;j<8;j++)[self pluck:melody[j] sample:onset(melody[j].beat*.75) seed:0xa473+j*97471];
    [self soundboard];
}
-(void)single{
    Stroke d={0,293.664768,.89,.184,5.04,0,0,1};
    [self pluck:d sample:960 seed:0x5821];
    [self soundboard];
}
@end

// Seconds in the following methods are relative to the first picture.
// The near branch remains to the left. Newly loose petals cross the lens,
// while wind through the distant orchard reaches both ears.
@interface FarBank : Performance
-(void)landscape;
@end
@implementation FarBank
-(void)gust{
    Seed seed=120973;
    Mode low=band(142,.81),cloth=band(415,.74),rush=band(1050,.86);
    Mode foliage=band(3170,.73),drift=band(647,.65);
    Mode wide=band(1630,1.12),grain=band(4260,.92);
    for(int i=0;i<Length;i++){
        double t=(i-Picture)/(double)Rate;
        double pressure=hump(t,2.58,1.69);
        double crossing=hump(t,3.401,2.19);
        double leaf=arc(.29,1.88,t)*arc(5.42,3.09,t);
        double enter=arc(-.49,.15,t)*arc(7.08,5.72,t);
        double pulse=1+.23*wander(t*3.2,5123)+.069*wander(t*16.6,411);
        double a=air(&seed),b=air(&seed),d=air(&seed);
        double undertow=resonate(&low,a)*.81+resonate(&cloth,b)*.37;
        double breath=resonate(&rush,b)*.12+resonate(&foliage,d)*.037;
        double back=resonate(&drift,d)*.42+resonate(&wide,a)*.23+resonate(&grain,b)*.043;
        double level=.12*enter*(.262+.63*pressure+.29*crossing+.06*leaf);
        double side=-.43+.87*arc(.77,4.43,t);
        place(bus,i,(undertow+breath)*pulse*level,side);
        place(bus,i,back*enter*(.041+.039*leaf)*(.79+.23*wander(t*2.7,900)),.34*sin(3.14*t));
        bus[i].l+=back*.028*enter;bus[i].r-=back*.028*enter;
    }
}
-(void)fibreAt:(double)at duration:(double)duration pressure:(double)load pan:(double)pan seed:(Seed)s{
    // Tiny slipping fibres give an otherwise smooth bend an irregular voice.
    Mode wood=band(between(&s,207,298),4.1);
    Mode bark=band(between(&s,779,966),5.7);
    Mode twig=band(between(&s,1520,2410),3.6);
    Mode fine=band(between(&s,2600,4151),1.46);
    int n=round(Rate*(duration+.049)),start=onset(at);
    double next=.001,strain=0;
    for(int j=0;j<n;j++){
        double t=j/(double)Rate,u=t/duration;
        double envelope=arc(0,.26,u)*arc(1,.63,u);
        if(t>=next&&u<1){
            double friction=between(&s,.44,1.33);
            strain+=friction*envelope*(randomUnit(&s)<.74?1:-1);
            next=t+between(&s,.0023,.0161)*(.53+1.06*u);
        }
        double hit=strain*(.62+.71*air(&s));
        strain*=.963;
        double hiss=air(&s)*envelope*(.11+.16*unit(strain));
        double x=.63*resonate(&wood,hit)+.77*resonate(&bark,hit);
        x+=.59*resonate(&twig,hiss+hit)+.26*resonate(&fine,hiss);
        place(bus,start+j,x*load*.73,pan-.12*u);
    }
}
-(void)twigAt:(double)at force:(double)level pan:(double)pan seed:(Seed)s{
    int start=onset(at);
    Mode p=band(between(&s,632,1137),7.3),q=band(between(&s,1230,2381),4.7),h=band(4019,1.27);
    for(int j=0;j<3291;j++){
        double t=j/(double)Rate;
        double impulse=air(&s)*arc(0,.00033,t)*exp(-398*t);
        impulse+=air(&s)*.39*arc(.0067,.0071,t)*exp(-489*fmax(0,t-.0071));
        double x=.89*resonate(&p,impulse)+.59*resonate(&q,impulse)+.29*resonate(&h,impulse);
        place(bus,start+j,x*level,pan);
    }
}
-(void)flutterAt:(double)at duration:(double)duration force:(double)level from:(double)pan span:(double)width seed:(Seed)s{
    int start=onset(at),n=llround(Rate*duration);
    double shape=between(&s,.71,1.22);
    Mode blown=band(944*shape,.97),thin=band(3241*shape,1.14);
    Mode edge=band(5910*shape,.79),hush=band(1812*shape,1.35);
    double turn=between(&s,1.3,4.7),phase=randomUnit(&s);
    Seed seam=stir(s);
    for(int j=0;j<n;j++){
        double u=j/(double)n;
        double angle=turn*(u-.19*u*u)+phase;
        double fold=square(sin(tau*angle));
        double veil=arc(0,.24,u)*arc(1,.41,u);
        double a=air(&s),b=air(&s);
        double x=.34*resonate(&blown,b)+.27*resonate(&thin,a);
        x+=.13*resonate(&edge,a)*fold+.23*resonate(&hush,b);
        double heading=fmax(-.96,fmin(.96,pan+width*(u-.5)));
        place(bus,start+j,level*x*veil*(.16+.85*fold)*(.86+.38*wander(11*u,seam)),heading);
    }
}
-(void)petals{
    // The release clock and near branch locations use the film's seed.
    Seed s=353+698*5;
    for(int i=0;i<224;i++){
        double launch=between(&s,.147,.559);
        double size=randomUnit(&s),speed=between(&s,.82,1.34);
        double along=between(&s,.53,1.);
        double angle=between(&s,0,tau),h=between(&s,-.28,.38);
        double z=between(&s,-.38,.39),fall=between(&s,.64,2.34);
        double a=along,b=1-a;
        double x=-4.25*b*b*b-3*3.4*b*b*a-3*1.68*b*a*a-.014*a*a*a;
        double camera=-.537+2.057*arc(.02,.98,launch);
        double left=(x-camera)/1.71;
        double sunlight=.67+.33*cos(angle);
        double force=.011*(.51+size)*(.87+.71*z)*sunlight;
        double at=6*launch;
        [self flutterAt:at duration:.051+.116*size force:force from:fmax(-.84,left) span:.061 seed:5317*i+9234];
        double transit=.13+.77*hash(i*31+401);
        double across=left+speed*.64*transit;
        if(across<-.93||across>.99)continue;
        double proximity=1.22-.36*fall+.33*h;
        [self flutterAt:at+transit duration:.12+.21*size force:force*proximity from:across span:.159 seed:8741*i+101];
    }
    // Three nearby brushes pass the microphone at different distances.
    [self flutterAt:.83 duration:.32 force:.023 from:-.61 span:.26 seed:11271];
    [self flutterAt:.18 duration:.48 force:.018 from:-.49 span:.26 seed:5116];
    [self flutterAt:1.436 duration:.61 force:.063 from:-.08 span:.74 seed:854];
    [self flutterAt:2.241 duration:.77 force:.077 from:.21 span:1.14 seed:18136];
    [self flutterAt:2.882 duration:.43 force:.041 from:.43 span:.58 seed:347];
    [self flutterAt:3.614 duration:.57 force:.051 from:.57 span:.62 seed:7253];
    [self flutterAt:4.107 duration:.28 force:.019 from:-.08 span:.34 seed:15672];
    [self flutterAt:4.417 duration:.84 force:.025 from:.12 span:.67 seed:631];
    [self flutterAt:5.382 duration:.45 force:.019 from:.68 span:.51 seed:12031];
}
-(void)water{
    // Low lapping rush on the visible water, with air trapped under
    // individual ripples. The bubbles drop in size and lift in pitch.
    Seed s=77412;
    const double arrivals[]={-.13,.72,1.89,2.601,3.193,3.847,4.816,5.438,5.892};
    for(int i=0;i<9;i++){
        double at=arrivals[i];
        double pan=between(&s,-.67,.49);
        double duration=between(&s,.31,.874);
        double volume=(.19+.81*arc(1.04,4.11,at))*between(&s,.072,.12);
        Mode low=band(between(&s,213,353),1.01),foam=band(between(&s,628,857),.71);
        Mode top=band(2172,1.08);
        for(int j=0;j<duration*Rate;j++){
            double u=j/(Rate*duration);
            double shape=arc(0,.28,u)*arc(1,.33,u);
            double volumeNow=shape*(.81+.23*wander(u*16,1238*i));
            double a=air(&s),b=air(&s);
            double wash=.51*resonate(&low,a)+.24*resonate(&foam,b)+.078*resonate(&top,a);
            place(bus,onset(at)+j,wash*volume*volumeNow,pan+.16*u);
        }
        for(int k=0;k<32;k++){
            double delay=between(&s,.17,.91);
            double f=between(&s,482,2426);
            double decay=between(&s,.004,.018);
            double amplitude=volume*between(&s,.019,.084)*arc(.92,.41,delay);
            double direction=pan+between(&s,-.19,.19);
            int first=onset(at+delay*duration);
            for(int j=0;j<decay*8*Rate;j++){
                double t=j/(double)Rate;
                double signal=sin(tau*f*t*(1+2.3*t))*exp(-t/decay)*arc(0,.00091,t);
                place(bus,first+j,amplitude*signal,direction);
            }
        }
    }
}
-(void)landscape{
    [self gust];
    [self petals];
    [self fibreAt:.247 duration:.244 pressure:.188 pan:-.26 seed:1123];
    [self twigAt:.561 force:.169 pan:-.36 seed:11851];
    [self fibreAt:1.115 duration:.321 pressure:.224 pan:-.38 seed:8417];
    [self twigAt:1.416 force:.217 pan:-.29 seed:211];
    [self fibreAt:1.973 duration:.226 pressure:.161 pan:-.42 seed:5883];
    [self fibreAt:2.204 duration:.472 pressure:.214 pan:-.51 seed:37];
    [self twigAt:2.473 force:.238 pan:-.48 seed:5278];
    [self fibreAt:2.807 duration:.264 pressure:.144 pan:-.61 seed:1083];
    [self twigAt:3.056 force:.13 pan:-.69 seed:54142];
    [self water];
}
@end

int main(int argc,char**argv){
    if(argc!=2)return 2;
    @autoreleasepool{
        if(strcmp(argv[1],"world")==0){
            FarBank* bank=[FarBank new];[bank landscape];return [bank writePeak:.72];
        }
        Silk* silk=[Silk new];
        if(strcmp(argv[1],"music")==0)[silk phrase];
        else if(strcmp(argv[1],"note")==0)[silk single];
        else return 2;
        return [silk writePeak:.754];
    }
}
