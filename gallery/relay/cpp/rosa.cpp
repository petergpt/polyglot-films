// The Rose Court | two measures, two sides of the courtyard
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <numbers>
#include <string_view>
#include <vector>

namespace rosa {
using std::abs;
using std::min;
using std::max;
using Real = double;
constexpr Real sr=48000.,pi=std::numbers::pi,tau=2*pi,beat=.75,first=.75;
constexpr int count=8*48000;
Real square(Real x){return x*x;}
Real unit(Real x){return std::clamp(x,0.,1.);}
Real smooth(Real a,Real b,Real x){Real u=unit((x-a)/(b-a));return u*u*(3-2*u);}
Real mix(Real a,Real b,Real u){return a+(b-a)*u;}
Real bell(Real x){return std::exp(-x*x);}
int index(Real t){return int(std::llround(t*sr));}
Real sine(Real f,Real t){return std::sin(tau*f*t);}
Real sinc(Real x){return abs(x)<1e-9?1:std::sin(pi*x)/(pi*x);}
struct Random{
    uint32_t state;
    explicit Random(uint32_t seed):state(seed){}
    Real u(){
        state^=state<<13;state^=state>>17;state^=state<<5;
        return (state+.5)/4294967296.;
    }
    Real n(){return u()*2-1;}
    Real range(Real a,Real b){return mix(a,b,u());}
};
struct Stereo{
    Real l=0,r=0;
    Stereo operator*(Real v)const{return {l*v,r*v};}
    Stereo& operator+=(Stereo a){l+=a.l;r+=a.r;return *this;}
};
using Sound=std::vector<Stereo>;
void put(Sound& bus,int k,Real x,Real pan=0.){
    if(k<0||k>=count)return;
    bus[k].l+=x*std::sqrt(1-pan);bus[k].r+=x*std::sqrt(1+pan);
}
template<class Fn> void strike(Real at,Real duration,Fn act){
    int from=index(at),to=min(count,from+index(duration));
    for(int k=max(0,from);k<to;k++)act(k,(k-from)/sr);
}
struct Low{
    Real alpha,m=0;
    explicit Low(Real f):alpha(1-std::exp(-tau*f/sr)){}
    Real operator()(Real x){return m+=alpha*(x-m);}
};
struct Mode{
    Real b,a1,a2,p=0,q=0;
    Mode(Real hz,Real quality){
        Real w=tau*hz/sr,k=std::sin(w)/(2*quality);
        b=k/(1+k);a1=2*std::cos(w)/(1+k);a2=(k-1)/(k+1);
    }
    Real operator()(Real x){
        Real y=b*x+p;
        p=q+a1*y;q=-b*x+a2*y;
        return y;
    }
};
struct BodyMode{
    Mode filter;
    Real l,r;
    BodyMode(Real f,Real Q,Real strength,Real pan)
       :filter(f,Q),l(strength*(1-pan)),r(strength*(1+pan)){}
    void respond(Stereo& out,Real x){
        Real v=filter(x);
        out.l+=l*v;out.r+=r*v;
    }
};

// Each stroke states the moment the nail leaves the melody string. An
// octave catches an earlier or later fingertip on the same sweeping hand.
struct Touch{
    Real time,hz,power,pick,nail,vibrato;
    bool upward=false;
    Real doubleStop=0;
    // 0 for a single pluck, positive for a rake across the stopped strings
    Real rake=0;
};

struct Guitar{
    Sound& out;
    Random rd{0x54921a};
    bool solo;
    std::vector<Real> bridge=std::vector<Real>(count);
    Guitar(Sound& bus,bool isolated):out(bus),solo(isolated){}
    // A short impulse through the bridge. Air and wood answer at different
    // rates, with the broad, low pulse arriving before the dry nail click.
    void bodyTap(Real at,Real weight,Real hardness){
        strike(at,.138,[&](int k,Real t){
            Real v=.65*sine(101.6,t)*std::exp(-29*t)
                +.89*sine(187.2,t)*std::exp(-36*t)
                +.51*sine(222.9,t)*std::exp(-51*t)
                +.29*sine(367,t)*std::exp(-60*t)
                +hardness*(.21*sine(487,t)+.13*sine(878,t))*std::exp(-96*t);
            put(out,k,v*weight*smooth(.135,.093,t),-.095);
        });
    }
    void nail(Real time,Real weight,Real sharp,Real pan){
        Mode scrape(2050+1740*sharp,1.42),tap(925+225*sharp,1.28);
        Low tip(6900);
        Real duration=.00181+.00149*rd.u();
        strike(time,.026,[&](int k,Real t){
            Real x=rd.n();
            Real snick=tip(scrape(x)),pad=tap(x);
            Real click=(std::exp(-t/duration)+.25*std::exp(-t/.0053))*smooth(0,.00017,t)*smooth(.026,.017,t);
            put(out,k,weight*click*(.57*pad+(.32+1.11*sharp)*snick),pan);
        });
    }
    // Pulses from a left fingertip sliding over the windings. The speed
    // peaks between stopped notes, only the grain of the wire is heard.
    void shift(Real at,Real duration,Real gain,Real speed){
        Real phase=0,grain=0,fric=0;
        Mode winding(2150,2.65),ridge(3900,2.2);
        Low pulp(1650);
        strike(at,duration,[&](int k,Real t){
            Real s=t/duration,w=square(std::sin(pi*s));
            fric+=.033*(rd.n()-fric);
            phase+=(125+speed*(.15+.85*w))*(1+.94*fric)/sr;
            if(phase>=1){phase-=1;grain=rd.range(.25,1.5);}
            Real n=rd.n();
            Real rasp=grain+.045*n;
            grain*=.575;
            put(out,k,gain*w*(.423*pulp(n)+1.67*winding(rasp)+.48*ridge(rasp)+.117*std::sin(phase*tau)),-.235);
        });
    }
    // Fixed-end modes for a finite-width triangular displacement. A pair
    // of polarizations feeds a fast and a slow tail into the bridge. The
    // softer component survives as the transverse motion is damped away.
    void wire(Touch stroke,Real off,bool octave){
        Real freq=stroke.hz,amp=stroke.power,position=stroke.pick,hard=stroke.nail;
        Real at=stroke.time;
        Real life=min(8-at,off-at);
        if(life<=0)return;
        Real stop=solo?.25:std::clamp(.09*life,.004,.014);
        Real B=.000052*std::pow(freq/360.,1.47)*(octave?.75:1);
        Real bite=solo?0:.0039*amp*(.77+.51*hard);
        Real md=rd.range(.97,1.055),wander=rd.range(4.9,5.8),offset=rd.range(0,pi);
        Real direction=stroke.upward?-1:1;
        Real stiff=rd.range(.00091,.00186);
        Real baseT=(.785+.245*hard)*(1-.153*smooth(470,935,freq));
        int harmonics=min(41,int(14700/freq));
        int start=index(at),samples=min(count-start,index(life));
        std::vector<Real> cycles(samples);
        Real phase=0;
        for(int j=0;j<samples;j++){
            Real t=j/sr;
            Real bend=bite*std::exp(-t/.031)+stroke.vibrato*smooth(.067,.237,t)*
                std::sin(tau*wander*t+.29*sine(1.74,t)+offset);
            cycles[j]=phase;
            phase+=tau*freq*(1+bend)/sr;
        }
        for(int n=1;n<=harmonics;n++){
            Real partial=n*std::sqrt((1+B*n*n)/(1+B));
            Real f=freq*partial;
            Real tone=std::sin(n*pi*position)/(n*std::sin(pi*position));
            tone=(.791+(.246+.19*hard)*smooth(350,1670,f))*tone;
            Real contact=.022+.027*(1-hard);
            tone*=sinc(n*contact)*sinc(n*(.033-.016*hard));
            tone/=std::sqrt(1+square(f/(1970+hard*2410)));
            // Reduce cancellation between the upper note and its octave.
            if(octave&&n==2)tone*=.61;
            if(!octave&&n==1)tone*=1.194;
            Real gain=direction*amp*tone*baseT*rd.range(.962,1.038);
            Real loss=md*(1.85+.00227*f+.000000187*f*f)*rd.range(.86,1.175);
            Real polish=.231+.116*std::cos(pi*n*position*.57)+rd.range(.011,.066);
            Real detune=solo&&n==1?0:stiff*(.84+.14*std::sin(n));
            Real relative=rd.range(-1.16,1.16);
            Real fall=std::exp(-loss*2.47/sr),linger=std::exp(-loss*.43/sr);
            Real primary=gain*(1-polish),second=gain*polish;
            Real delay=(.238+.36*hard)*std::sin(pi*position*n)+rd.range(-1.11,1.11);
            Real flash=gain*(.30+.29*hard)*std::sqrt(n);
            Real damping=std::exp(-(19+.0042*f)/sr);
            Real startPhase=rd.range(-2.66,2.85);
            if(n==1)startPhase=delay+startPhase*.347;
            int limit=min(samples,index(15/(loss*.43)));
            for(int j=0;j<limit;j++){
                Real angle=cycles[j]*partial;
                Real x=primary*std::cos(angle+delay)
                     +second*std::cos(angle*(1+detune)+relative+delay);
                if(j<15000)x+=flash*std::cos(angle*(1+detune*3)+startPhase)*smooth(15000,14300,j);
                flash*=damping;
                Real t=j/sr;
                Real open=smooth(0,.00048+.0013*(1-hard),t);
                Real release=smooth(life,life-stop,t);
                bridge[start+j]+=x*(open*release);
                primary*=fall;second*=linger;
            }
        }
        Real pan=octave?-.127:.092;
        nail(at,amp*(.69+1.06*hard),hard,pan);
        bodyTap(at+.00092,.478*amp*(1+.521*hard),hard);
        // The nail slips as it leaves the string. Short reflected pulses
        // return from both ends, at delays set by the actual contact point.
        Real periodSamples=sr/freq;
        int toNut=max(1,int(periodSamples*(1-position)+.5));
        int toBridge=max(1,int(periodSamples*position+.5));
        int loop=toNut+toBridge;
        std::vector<Real> taps(index(.046));
        Random fibre(0xcc11ab9u+uint32_t(start));
        Low silk(5380),flesh(1424);
        strike(at,.046,[&](int k,Real t){
            int z=k-start;
            Real grit=fibre.n();
            Real grain=silk(grit)-flesh(grit);
            Real impulse=grain*std::exp(-t/.00143)*smooth(0,.00013,t);
            auto echo=[&](int d){return z<d?0.:taps[z-d];};
            taps[z]=impulse+(.647+.113*hard)*echo(loop);
            Real a=taps[z]-.54*echo(toBridge)-.39*echo(toNut);
            bridge[k]+=amp*(.39+.564*hard)*a*smooth(.046,.034,t);
        });
        // At the bridge a tiny amount of fret rattle rides the first few periods.
        Low grain(6900),edge(1710);
        Real roll=rd.range(.05,.23);
        strike(at,.096,[&](int k,Real t){
            Real phase=t*freq*(1+bite*std::exp(-t/.02));
            Real contact=bell((std::sin(pi*(phase+roll)))/.323);
            Real n=rd.n(); Real dust=grain(n)-edge(n);
            Real chatter=(.18+.35*hard)*contact*std::exp(-t/.027);
            put(out,k,dust*chatter*amp*smooth(0,.00071,t)*smooth(.096,.063,t),pan*.45);
        });
        if(!solo&&off<7.5)nail(off-.0064,.071*amp,.061,-.12);
    }
    // A rake brushes damped courses before it releases the open treble.
    // These are stopped string attacks within the same instrument.
    void brush(Touch s){
        Real span=rd.range(.0171,.0317)-.0041*s.nail;
        for(int j=0;j<3;j++){
            Real when=s.time+(s.upward?1:-1)*(2.13-.86*j)*span;
            Real weight=s.power*s.rake*rd.range(1.32,1.83);
            Mode dry(570+328*j,1.58),thread(1967+583*j,2.47);
            Real f=rd.range(131,203)+60*j;
            nail(when,.49*weight,s.nail*.9,j?.08:-.109);
            strike(when,.062,[&](int k,Real t){
                Real n=rd.n();
                Real sound=.236*dry(n)+.166*thread(n)+.158*sine(f,t)+.11*sine(2.08*f,t);
                Real envelope=weight*smooth(0,.0003,t)*std::exp(-t/.0176)*smooth(.061,.039,t);
                put(out,k,sound*envelope,-.08+j*.07);
            });
            bodyTap(when,weight*.134,.84);
        }
    }
    // Distant strings pick up a little of the attack through the shared
    // bridge. Their lightly damped modes follow the playing hand.
    void sympathy(){
        BodyMode response[]={
           {98.4,26,.19,-.25},{196,78,.59,.26},{247,82,.45,-.281},
           {329.65,92,.57,.21},{440,94,.284,-.25},
           {294.1,63,.28,.139},{394.65,88,.198,.123},{496.5,75,.159,.131},
           {591,121,.149,.12},{663,84,.169,-.111},
           {795.3,79,.18,-.21},{891.3,98,.157,.13}
        };
        Sound direct=out;
        for(int k=0;k<count-43;k++){
            Real x=direct[k].l*.96+bridge[k]*.42;
            for(auto& b:response)b.respond(out[k+43],x);
        }
    }
    void transmit(){
        sympathy();
        // Board modes are band-pass responses to the actual string force.
        // The channels are two views of the same plate, never a second take.
        BodyMode plate[]={
            {100,12,.65,-.11},{185,10,.67,.12},{219,13,.35,-.19},
            {303,6,.46,.09},{369,10,.313,-.12},{431,7,.47,.21},
            {523,8,.33,-.08},{602,10,.43,-.19},{689,7,.29,.17},
            {783,8,.47,.11},{907,10,.38,-.12},{1093,6,.39,-.23},
            {1238,6,.28,.19},{1464,5,.23,-.22},{1824,4,.31,.19},
            {2281,5,.32,-.17},{2862,4,.225,.24},{3468,4,.19,-.2}
        };
        Low left(7000),right(7340);
        for(int k=0;k<count;k++){
            Real x=bridge[k];
            if(k>116)x+=.176*bridge[k-34]-.124*bridge[k-57]+.093*bridge[k-116];
            Stereo response{.366*x,.404*x};
            for(auto& resonant:plate)resonant.respond(response,x);
            out[k]+=Stereo{left(response.l),right(response.r)};
        }
        // A quiet early return from each side of the instrument.
        Low l(3890),r(4070);
        for(int k=0;k<count-1013;k++){
            out[k+431].l+=.159*l(out[k].r);
            out[k+657].r+=.131*r(out[k].l);
            out[k+1013]+=out[k]*.027;
        }
    }
    void perform(){
        if(solo){
            wire({.020,293.664768,.81,.153,.509,0},8,false);
            transmit();return;
        }
        constexpr Real G4=391.995436,D5=587.329536,A5=880,Bb5=932.327523,
                       G5=783.990872,E5=659.255114,C5=523.251131;
        // Melody, plus a fan which passes from flesh through four nails.
        // The curling return stroke catches the same note on the way back.
        Touch notes[]={
          {0,       G4,.84,.184,.37,.0031,true,.367,.0},
          {1.5*beat,D5,.83,.188,.53,.0021,false,.24,.36},
          {2*beat, A5,.835,.224,.51,.0031,false,.44,.345},
          {1.935,  A5,.351,.215,.55,.0016,true,.391,.4},
          {2.244,  A5,.478,.218,.67,.0019,false,.55,.58},
          {2.469,  A5,.59,.178,.71,.0007,true,.48,.74},
          {3.5*beat,Bb5,.844,.231,.619,.0016,false,.587,.665},
          {2.764,  Bb5,.52,.214,.68,0,false,.53,.78},
          {2.884,  Bb5,.62,.201,.76,0,true,.48,.81},
          {4*beat, G5,.895,.194,.71,0,false,.49,.74},
          {3.105,  G5,.337,.242,.66,0,false,.592,.85},
          {3.202,  G5,.416,.199,.73,0,false,.613,.88},
          {3.289,  G5,.508,.207,.756,0,true,.64,.77},
          {4.5*beat,E5,.927,.214,.61,.0035,false,.381,.59},
          {5.5*beat,D5,.661,.257,.27,.0027,false,.213,.0},
          {6*beat, C5,.745,.199,.48,.0037,false,.185,.231},
          {7*beat, G4,.77,.205,.381,.0023,false,.257,.156}
        };
        for(size_t j=0;j<std::size(notes);j++){
            Touch s=notes[j];
            Real next=j+1<std::size(notes)?notes[j+1].time:8-first;
            Real stop=first+next;
            if(j==0||j==15)stop-=.072;
            if(j==1||j==13)stop-=.027;
            s.time+=first;
            if(s.rake)brush(s);
            if(s.doubleStop){
                Touch a=s;
                a.hz*=.5;a.power*=s.doubleStop*1.34;
                a.time+=(a.upward?1:-1)*(.0221-.009*a.nail+rd.range(-.0031,.0047));
                a.pick*=.734;a.nail*=.76;
                wire(a,min(8.,stop+(.014+.013*a.nail)),true);
            }
            wire(s,stop,false);
        }
        shift(first+1.021,.091,.042,1024);
        shift(first+1.434,.057,.032,1197);
        shift(first+4.033,.077,.027,940);
        shift(first+5.152,.09,.036,1035);
        transmit();
    }
};

// Picture time in seconds is independent of the preroll in the audio file.
struct Turn{
    Real u,angle,camera,flare,speed,arm;
    explicit Turn(Real t){
        u=unit(t*24/143.);
        Real m=unit((u-.09)/.814);
        angle=-pi-.47+2.18*tau*smooth(.09,.904,u)+.064*std::sin(7*u);
        camera=std::atan2(1.31-2.6*u,3.621+.35*std::sin(pi*u));
        flare=smooth(.103,.43,u)*smooth(.984,.64,u);
        speed=4*m*(1-m);
        arm=.71*bell((u-.212)/.106)+.45*bell((u-.356)/.117)+bell((u-.873)/.078);
    }
};
Real frame(Real k){return first+k/24;}

struct Courtyard{
    Sound& out;
    Random rd{0x5b722d5};
    // A hard heel, the leather under it, and the shorter, higher response
    // of a glaze over stone. This pulse is also used at very low gain
    // when the planted shoe takes more of the dancer's weight.
    void contact(Real pictureFrame,Real power,Real pan,Real heel){
        Real time=frame(pictureFrame),tune=rd.range(.964,1.073);
        Mode click(3145+155*rd.n(),.83),sole(471,1.4),clay(1184,2.63);
        Mode hollow(189,1.22),knock(790,2.6),shoe(1759,1.35),chip(4175,1.16);
        Low rough(8320),muffle(391);
        strike(time,.207,[&](int k,Real t){
            Real x=rd.n(),f=t*tune;
            Real pressure=.221*sine(116,f)*std::exp(-51*t)+.209*sine(154,f)*std::exp(-66*t)
                +.14*sine(236,f)*std::exp(-66*t)+.075*sine(328,t)*std::exp(-46*t);
            Real wood=(.215*sine(578,f)+.148*sine(819,f)+.101*sine(1157,t))*std::exp(-123*t);
            Real tile=.114*sine(1615,t)*std::exp(-83*t)+(.112*sine(2706,t)+.075*sine(4391,t))*std::exp(-146*t);
            tile+=(.073*sine(2088,t)+.046*sine(3280,t)+.051*sine(4297,t))*std::exp(-82*t);
            Real clack=rough(1.13*click(x)+.59*clay(x)+.379*chip(x))*std::exp(-214*t);
            Real shoeNoise=(.752*sole(x)+.644*knock(x)+.581*shoe(x))*std::exp(-117*t);
            Real load=(.939*hollow(x)+.75*muffle(x))*std::exp(-57*t);
            Real edge=heel*(tile+clack);
            Real seat=smooth(0,.0017,t)*(pressure+.94*load);
            Real step=power*(seat+wood+edge+shoeNoise);
            put(out,k,step*smooth(0,.00016,t)*smooth(.207,.128,t),pan);
        });
        // The rim of the heel seats in two stages. The ball of the foot
        // follows with a lower, less pitched thud from the sole.
        Real second=rd.range(.0048,.0092),flexTime=rd.range(.013,.021);
        for(int i=0;i<2;i++){
            Mode flex(i?1140:2189,1.35),clack(i?553:743,1.58);
            Mode lip(4318,1.1),shock(i?181:349,2.56);
            Real gain=i?.493:.761;
            strike(time+(i?flexTime:second),.085,[&](int k,Real t){
                Real n=rd.n();
                Real edge=(.93*heel*flex(n)+.54*heel*lip(n))*std::exp(-212*t);
                Real slap=(.83*clack(n)+1.46*shock(n))*std::exp(-93*t);
                put(out,k,(edge+slap)*gain*power*smooth(0,.0002,t)*smooth(.085,.052,t),pan+.018);
            });
        }
    }
    void swivel(Real pictureFrame,Real duration,Real power,Real pan,Real pitch){
        Mode a(375,2.36),b(1320,1.8),c(2540,1.4);
        Low pressure(32),touch(171),grain(5680);
        Real phase=0,impulse=0;
        strike(frame(pictureFrame)-.46*duration,duration,[&](int k,Real t){
            Real u=t/duration,s=std::sin(pi*u);
            Real wobble=pressure(rd.n()),rough=touch(rd.n());
            Real w=unit(s+.42*wobble);
            Real f=pitch*(.72+.44*w+.054*sine(26,t)+.36*rough);
            phase+=f/sr;
            if(phase>=1){phase-=1;impulse=rd.range(.29,1.64);}
            impulse*=.51;
            Real n=rd.n(),grip=.37+.63*bell((u-.38)/.197);
            Real leather=a(n)*.87+b(n)*.56+c(n)*.164;
            Real slip=(.391*impulse+.042*std::sin(tau*phase))*grip*(.62+1.25*wobble);
            Real envelope=power*s*s*(.89+.86*rough+1.27*wobble);
            put(out,k,grain(leather+slip)*envelope,pan);
        });
    }
    void droplet(Real at,Real power,Real pan,Real radius){
        Real f=rd.range(1230,2510)/radius;
        Real damp=rd.range(254,388)/radius;
        Mode spray(4600,1.06);
        strike(at,.076,[&](int k,Real t){
            Real phase=t*f*(.967+2.53*t);
            Real bubble=(std::sin(tau*phase)+.26*std::sin(tau*phase*1.74))*std::exp(-damp*t);
            Real sound=.42*bubble+1.67*spray(rd.n())*std::exp(-243*t);
            put(out,k,power*sound*smooth(0,.00031,t)*smooth(.076,.048,t),pan);
        });
    }
    void wetEdge(Real pictureFrame,Real power,Real pan){
        Real at=frame(pictureFrame);
        Mode water(1643,1.13),spray(4390,1.23);
        strike(at,.162,[&](int k,Real t){
            Real n=rd.n();
            Real x=.21*water(n)+spray(n)*.153;
            put(out,k,x*power*smooth(0,.005,t)*std::exp(-29*t)*smooth(.162,.105,t),pan);
        });
        for(int j=0;j<24;j++){
            Real age=square(rd.u());
            Real amp=.098*power*rd.range(.32,1.)*(1-.59*age);
            Real layer=rd.range(.54,1.49);
            Real drift=rd.n()*.23;
            droplet(at+.009+.194*age,amp,pan+drift,layer);
        }
    }
    void feet(){
        // The ball of the supporting foot stays planted. There is no
        // alternating walk during the turn. The pressure swells are fitted
        // to the angle of this shoe as it shears across the shallow water.
        swivel(10.7,.195,.151,.01,482);
        contact(12.82,.707,.028,.83);
        contact(13.61,.272,.027,.41);
        wetEdge(13.52,.492,.019);
        swivel(15.1,.112,.261,-.078,737);
        wetEdge(15.35,.576,-.12);
        constexpr Real facing[]={27.77,42.03,51.99,61.86,70.72,79.79,88.87,99.1,112.06};
        constexpr Real load[]={.239,.107,.375,.163,.396,.156,.314,.197,.343};
        for(size_t i=0;i<std::size(facing);i++){
            Real p=facing[i],w=load[i];
            Turn turn(p/24);
            Real pan=.036*std::sin(turn.angle-turn.camera+.35);
            swivel(p,.222-.082*turn.speed,w,pan,405+193*turn.speed+98*rd.n());
            if(!(i%2)){
                contact(p+.4,w*.407,pan,.258);
                wetEdge(p+.53,w*.59,pan);
            }
        }
        swivel(126.2,.278,.245,.015,524);
        contact(129.19,.507,.013,.65);
        wetEdge(129.49,.414,.018);
        swivel(138.47,.169,.228,-.059,721);
        contact(140.52,.277,-.051,.328);
        wetEdge(141.83,.532,-.052);
        contact(141.68,.809,-.053,.872);
    }
    void bangles(Real pictureFrame,Real pan,Real strength){
        // A gold cuff and the wires on either side come into contact.
        for(int j=0;j<3;j++){
            Real base=j==1?2167:2539+173*j;
            Real pitch=base*rd.range(.904,1.099);
            Real time=frame(pictureFrame)+j*.019+rd.range(-.007,.009);
            Real power=strength*rd.range(.89,1.28)*(j==1?.078:.047);
            Real d=rd.range(41,67);
            Mode tick(4850,1.68),ping(pitch,13);
            strike(time,.249,[&](int k,Real t){
                Real ring=.32*sine(pitch,t)+.29*sine(1.634*pitch,t)+.21*sine(pitch*2.482,t)+.19*sine(pitch*2.152,t);
                Real x=rd.n();
                Real metal=(ring+1.21*ping(x))*std::exp(-d*t)+2.27*tick(x)*std::exp(-251*t);
                put(out,k,metal*power*smooth(0,.00011,t)*smooth(.249,.155,t),pan);
            });
        }
    }
    void fabric(){
        // The low folds pull air. The exposed outer edge is much brighter
        // and more granular. Six independent flounces turn at different
        // angular offsets, with the same lag and flare as the picture.
        for(int j=0;j<6;j++){
            Mode velvet(172+57.2*j,1.43),weave(804+281*j,1.49),thread(3511+479*j,1.18);
            Low rustle(6780),bunch(31+j*4),scratch(176+j*19);
            Real h=j/5.,seed=rd.u()*tau;
            Real puff=0;
            Mode billow(126+29*j,.89),sizzle(5854+j*578,1.77);
            strike(first-.217,6.68,[&](int k,Real){
                Real t=k/sr-first;
                Turn turn(t);
                Real spin=turn.speed,flare=turn.flare;
                Real az=turn.angle+turn.camera+(j+.48)*tau/6-(1.41*flare+.23)*square(.304+.107*j+.105);
                Real front=.5+.5*std::sin(az);
                Real swing=std::cos(az);
                Real pan=.63*swing*(.38+.62*flare);
                Real speed=(.136+.285*h)*flare+.628*spin+.148*turn.arm;
                Real gust=.54+.46*std::sin(az*3+turn.u*9);
                Real fire=.057+.943*front*front;
                Real fold=.22+.78*square(std::sin(3.45*az+turn.u*11+seed));
                Real scrunch=bunch(rd.n())*8,crack=scratch(rd.n())*4;
                Real grain=square(unit(.58+.45*scrunch+.22*crack));
                if(rd.u()<(.0004+speed*.0028)*fold)puff=rd.range(.53,2.86);
                puff*=.972;
                Real n=rd.n();
                Real rush=velvet(n)*(.53+1.43*gust)+weave(n)*(.228+.224*h);
                rush+=billow(n)*(1.13+.76*front)*flare*flare;
                Real zip=thread(n)*(.065+.242*h)*(.67+.75*puff+.437*crack);
                zip+=sizzle(n)*puff*.288*(.38+.62*h);
                Real energy=speed*(.29+fire)*(.52+.68*grain)*(.23+.99*fold);
                Real billowFront=.49+.85*square(std::sin(1.29*turn.angle-.41*flare));
                Real envelope=smooth(-.216,.222,t)*smooth(6.455,5.68,t);
                put(out,k,.191*energy*rustle(rush+zip)*envelope*billowFront,pan);
            });
        }
    }
    void hem(Real pictureFrame,Real duration,Real power,Real edge){
        Mode low(521,1.15),high(3190,1.26),mid(1646,1.18),deep(172,1.58);
        Low wrinkle(55);
        strike(frame(pictureFrame)-.42*duration,duration,[&](int k,Real t){
            Real q=t/duration,depth=std::sin(pi*q);
            Real n=rd.n();
            Real surge=std::max(.08,.71+4.2*wrinkle(rd.n()));
            Real rip=.599*low(n)+.286*mid(n)+.202*high(n)+1.013*deep(n);
            Real shape=depth*depth*(.31+.84*bell((q-.39)/.164));
            put(out,k,power*shape*surge*rip,edge*(q-.39));
        });
    }
    // The court's 246 rose petals. A separate counter reconstructs the
    // six numbers for each launch. Audio randomness cannot move a petal.
    static Real petal(uint32_t key){
        key^=key>>16;key*=0x7feb352du;
        key^=key>>15;key*=0x846ca68bu;
        key^=key>>16;
        return Real(key>>8)/16777216.;
    }
    void garden(){
        for(int j=0;j<246;j++){
            uint32_t k=92074+6*j;
            Real launch=.45*petal(k),flight=.36+.4*petal(k+1);
            Real a=tau*petal(k+2),spin=1.75+3.41*petal(k+3);
            Real radius=.64+1.54*petal(k+4),height=.19+1.8*petal(k+5);
            // Find the closest point in the flight relative to the moving lens.
            Real closest=10,centre=0;
            for(int n=0;n<=100;n++){
                Real q=n*.01,u=launch+flight*q;
                if(u>1)break;
                Real theta=a+q*spin,r=radius+q*.425;
                Real dx=r*std::cos(theta)-1.31+2.6*u;
                Real dy=.008+height*std::sin(pi*q)-.514-.42*u;
                Real dz=r*std::sin(theta)-3.621-.35*std::sin(pi*u);
                Real d=std::sqrt(dx*dx+dy*dy+dz*dz);
                if(d<closest){closest=d;centre=q;}
            }
            if(closest<1.917&&centre>.085&&centre<.95){
                Real near=smooth(1.93,1.49,closest);
                Mode brush(rd.range(1940,4210),1.34),edge(rd.range(4100,6260),1.81);
                Real dur=rd.range(.094,.223)/(.58+.112*spin);
                Real peak=frame(143*(launch+centre*flight));
                strike(peak-dur*.5,dur,[&](int i,Real t){
                    Real q=centre+(t-.5*dur)/(flight*143/24);
                    Real u=launch+q*flight;
                    Real theta=a+spin*q+std::atan2(1.31-2.6*u,3.621+.35*std::sin(pi*u));
                    Real pan=std::clamp(.415*std::cos(theta)*(radius+.425*q),-.81,.81);
                    Real x=rd.n(),w=square(std::sin(pi*t/dur));
                    Real curl=.83+.17*std::sin(28*pi*q+2*a);
                    Real gain=(.022+.079*near)*w*curl;
                    put(out,i,gain*(brush(x)+.54*edge(x)),pan);
                });
            }
            // Surface tension gives a tiny tick just as a petal comes to rest.
            if(launch+flight<=1){
                Real theta=a+spin;
                Real gain=.0023+.0077*height*(.68+.32*std::sin(theta));
                Real pan=.283*(radius+.425)*std::cos(theta);
                droplet(frame(143*(launch+flight)),gain,pan,rd.range(.59,1.21));
            }
        }
        // Small circulating ripples continue between gestures.
        Mode pool(263,.91),hiss(2697,.79),sky(841,1.11);
        Low ripple(52);
        strike(.005,7.88,[&](int k,Real t){
            Real x=rd.n(),flow=.79+2.3*ripple(rd.n());
            Real envelope=smooth(0,.55,t)*smooth(7.87,6.51,t);
            put(out,k,(.016*pool(x)+.0034*hiss(x)*flow+.0053*sky(x))*envelope,.12*sine(.275,t));
        });
    }
    void colonnade(){
        Sound direct=out;
        // Specular early returns. No sustained reverberator.
        constexpr Real delay[]={.0118,.0172,.0238,.0339,.056,.0795,.1153,.1706};
        for(int j=0;j<8;j++){
            int d=index(delay[j]);
            Real g=.238*std::exp(-delay[j]*9.45),side=j%2?.46:-.46;
            Low bounce(5144-361*j),air(4884-387*j);
            for(int k=0;k<count-d;k++){
                Real l=bounce(direct[k].r*.778+direct[k].l*.222);
                Real r=air(direct[k].l*.778+direct[k].r*.222);
                out[k+d]+=Stereo{l*(1-side),r*(1+side)}*g;
            }
        }
    }
    void perform(){
        garden();
        rd=Random{0xd92ab74};feet();
        rd=Random{0xf6a8e1};fabric();
        hem(15.36,.423,.193,-.66);
        hem(31.97,.401,.249,.82);
        hem(45.6,.324,.329,-.731);
        hem(67.7,.433,.317,.846);
        hem(88.93,.359,.272,.816);
        hem(107.44,.447,.301,.704);
        hem(126.91,.528,.282,-.656);
        hem(139.8,.391,.179,-.35);
        rd=Random{0xab3e698};
        bangles(5.4,.30,.336);
        bangles(29.7,-.34,.77);
        // Flexion and release of each wrist in turn.
        bangles(51.78,.138,.56);
        bangles(59.96,-.139,.69);
        bangles(80.42,-.105,.58);
        bangles(85.84,.119,.42);
        bangles(93.21,-.117,.64);
        bangles(113.7,.35,.76);
        bangles(129.7,-.38,.51);
        bangles(139.9,-.29,.33);
        colonnade();
    }
};
bool finish(Sound& a,Real goal){
    Low dcL(22),dcR(22);
    Real peak=0;
    for(int k=0;k<count;k++){
        auto& x=a[k];
        x.l-=dcL(x.l);x.r-=dcR(x.r);
        x=x*smooth(count-3,count-index(.25),k);
        if(!std::isfinite(x.l+x.r))return false;
        peak=max(peak,max(abs(x.l),abs(x.r)));
    }
    if(peak<1.e-7)return false;
    std::vector<unsigned char> bytes;
    bytes.reserve(count*4);
    Real drive=.94; Low hp[2]={Low(18),Low(18)};int i=0;
    for(auto s:a)for(Real v:{s.l,s.r}){
        Real x=goal*std::tanh(drive*v/peak)/std::tanh(drive);
        x-=hp[i++&1](x);
        uint16_t u=uint16_t(std::lround(x*32767));
        bytes.push_back(u&255);bytes.push_back(u>>8);
    }
    return std::fwrite(bytes.data(),1,bytes.size(),stdout)==bytes.size();
}
}
int main(int argc,char** argv){
    using namespace rosa;
    if(argc!=2)return 2;
    std::string_view part=argv[1];
    Sound a(count);
    if(part=="music"||part=="note")Guitar(a,part=="note").perform();
    else if(part=="world")Courtyard{a}.perform();
    else return 2;
    return finish(a,part=="world"?.73:.749)?0:1;
}
