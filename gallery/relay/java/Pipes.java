import static java.lang.Math.*;
import java.io.*;

/**
 * Cloud Harbour, a consort of three wooden wind pipes and the close sounds of a
 * sky junk. Every sound starts as oscillation, an impulse, or deterministic air.
 * Times in instrument() refer to the file. Foley times refer to the first image.
 */
public final class Pipes {
    static final int SR=48000, N=SR*8;
    static final double TAU=PI*2, PRE=.75, FILM=143./24, BEAT=.75;
    static final double D4=293.664768;
    final double[] left=new double[N],right=new double[N];

    static int index(double t){return (int)round(SR*t);}
    static double t(int n){return n/(double)SR;}
    static double sq(double q){return q*q;}
    static double bell(double x,double center,double width){return exp(-sq((x-center)/width));}
    static double smooth(double a,double b,double x){
        double q=max(0,min(1,(x-a)/(b-a)));
        return q*q*(3-2*q);
    }
    static double mix(double a,double b,double q){return a+(b-a)*q;}
    static double midi(int key){return 440*pow(2,(key-69)/12.);}
    static final class Noise {
        long x;
        Noise(long seed){x=seed*0x9E3779B97F4A7C15L+0x4B1D27B34872L;}
        double air(){
            x^=x>>>12;x^=x<<25;x^=x>>>27;
            return (x*2685821657736338717L)*(1./0x1.0p63);
        }
        double unit(){return .5*(1+air());}
    }
    /** Complex damped resonator. Noise input and impulse input are normalised separately. */
    static final class Mode {
        final double cx,cy,scale;
        double x,y;
        Mode(double hz,double decay){
            double a=TAU*hz/SR,r=exp(-1/(SR*decay));
            cx=cos(a)*r;cy=sin(a)*r;scale=sqrt(2*(1-r*r));
        }
        double hit(double s){
            double m=x*cx-y*cy+s;
            y=x*cy+y*cx;x=m;
            return y;
        }
        double sing(double s){return hit(s*scale);}
        static Mode band(double hz,double width){return new Mode(hz,1/(PI*width));}
    }
    /** A smoothed source with unit-variance normalisation for broadband air. */
    static final class Pole {
        final double rate,scale;
        double state;
        Pole(double hz){rate=1-exp(-TAU*hz/SR);scale=sqrt((2-rate)/rate);}
        double low(double s){return state+=rate*(s-state);}
        double drift(double s){return scale*low(s);}
    }
    void pan(int pos,double v,double p){
        if(pos<0||pos>=N)return;
        double x=max(-.96,min(.96,p));
        left[pos]+=sqrt(.5-.5*x)*v;right[pos]+=sqrt(.5+.5*x)*v;
    }
    /** The middle pipe is stopped. Two more open mouths admit extra even harmonics.
     * Wind speed controls the edge tone, resonance, attack noise and partial balance. */
    void pipe(int seed,int seat,double start,double hold,double f,double weight,
              double tongue,double expression,double position){
        Noise air=new Noise(0x6a045L+seed*131L+seat);
        Pole wind=new Pole(8),grain=new Pole(47),rasp=new Pole(1870);
        Mode lip=Mode.band(min(3320,3.08*f+486+49*seat),693);
        Mode mouth=Mode.band(f*(seat==0?1.02:1.96),.29*f);
        Mode rim=Mode.band(2584+294*seat,1297);
        Mode chiff=Mode.band(2.03*f,129);
        double lag=seat==0?0:seat<0?.011:.021;
        int first=index(start+lag);
        double duration=hold-lag;
        double release=seat==0?.203:.263;
        double voiceLevel=seat==0?1:seat<0?.423:.348;
        double cents=seat==0?0:seat<0?-4.331:4.751;
        double vibratoHz=4.81+.23*seat+.26*air.air();
        double vibratoPhase=.91*air.air()+.37*seat;
        double phase=seat==0?0:TAU*f*lag+.43*seat;
        double rise=.049+.011*seat-.023*tongue+.013*(440/f);
        double swell=.572+.185*air.air();
        double bend=-19.4-17*air.unit()+4*seat;
        double[] partial=new double[10];
        for(int h=2;h<partial.length;h++){
            double hue=seat==0?new double[]{0,0,.128,.284,.047,.091,.029,.039,.013,.014}[h]
                              :new double[]{0,0,.326,.161,.076,.048,.043,.028,.021,.014}[h];
            double wood=.875+.39*bell(h*f,1231+seat*114,441)+.32*bell(h*f,2330,343);
            partial[h]=hue*wood*exp(-sq(h*f/4550.))*(1+.069*air.air());
        }
        double low=exp(-.000677*max(0,f-340));
        for(int j=0;j<index(duration+release)&&first+j<N;j++){
            double u=t(j),q=u/max(duration,.1);
            double w=wind.drift(air.air()),grainAir=grain.drift(air.air());
            double white=air.air(),turbulent=rasp.drift(white);
            double pressure=(.712+.308*expression*bell(q,swell,.281)+.115*bell(q,.191,.146)
                          +.032*w+.009*grainAir)*(1-.29*smooth(.571,1.08,q));
            double attack=smooth(0,rise,u);
            double closing=smooth(duration+release,duration,u);
            double env=attack*closing;
            double transientAir=smooth(0,.005,u)*exp(-u/.042);
            double chiffEnv=smooth(0,.0037,u)*exp(-u/.051);
            double flutter=sin(TAU*vibratoHz*u+vibratoPhase+.091*w)*smooth(.089,.37,u);
            double drift=cents+bend*exp(-u/.023)+(1.17+2.88*expression)*flutter
                        +1.53*w+.36*grainAir+.33*turbulent-17.32*(1-closing);
            phase+=TAU*f/SR*(1+.00057762265*drift);
            if(phase>TAU)phase-=TAU;
            double sn=sin(phase),cs=cos(phase);
            double odd=sn,prev=0,cur=sn;
            double brightness=pressure*(.778+.35*attack)+.92*tongue*chiffEnv;
            for(int h=2;h<partial.length;h++){
                double next=2*cs*cur-prev;prev=cur;cur=next;
                double level=partial[h]*(h<4?brightness:sq(brightness));
                if(h==2)level+=.231*tongue*chiffEnv;
                odd+=level*next;
            }
            double edge=mouth.sing(white),tone=lip.sing(white),whistle=rim.sing(white),throat=chiff.sing(white);
            double breath=(.104*edge+.081*tone+.037*whistle+.068*throat);
            double jet=(.106*turbulent+.243*tone+.175*whistle+.289*throat)*transientAir*(.677+.61*tongue);
            double body=env*pressure*(1+.014*flutter+.013*turbulent)*odd;
            double lipPuff=.094*bell(u,duration+.038,.062)*smooth(duration+release,duration+.125,u);
            double speaking=body+jet+lipPuff*(.67*tone+.418*whistle+.83*throat)+env*breath*(.72+.51*pressure);
            double panning=position+.51*seat+.018*sin(.97*u+.3*seat);
            pan(first+j,voiceLevel*low*weight*speaking,panning);
        }
    }
    void instrument(int seed,double start,double hold,double frequency,
                    double strength,double tongue,double expression,double pan){
        for(int seat=-1;seat<=1;seat++)
            pipe(seed,seat,start,hold,frequency,strength,tongue,expression,pan);
        // A longer flute in the same wind chest doubles the top of the phrase.
        if(frequency>570)pipe(seed+39,0,start+.017,hold-.026,.5*frequency,.247*strength,.49*tongue,.81*expression,pan-.117);
    }
    void note(){instrument(14,.020,1.5,D4,1,.595,.793,0);}
    void music(){
        // Measure one. The two quick answering notes share a breath.
        instrument(1,PRE,1.024,D4,.928,.751,.803,-.096);
        instrument(2,PRE+1.5*BEAT,.322,midi(69),.837,.964,.537,-.043);
        instrument(3,PRE+2*BEAT,1.032,midi(76),1.034,.402,.931,.072);
        instrument(4,PRE+3.5*BEAT,.294,midi(77),.916,.87,.473,.076);
        // Measure two. A gentler E gives way to a crest and a falling release.
        instrument(5,PRE+4*BEAT,.638,midi(76),.942,.334,.698,.033);
        instrument(6,PRE+5*BEAT,1.014,midi(79),1.076,.618,1.12,.097);
        instrument(7,PRE+6.5*BEAT,1.181,midi(74),.896,.382,.641,-.036);
    }

    /** Position the passing air across the listener. The falls first appear at
     * the left, then another draws level off the starboard side and crosses. */
    void slipstream(){
        Noise noise=new Noise(97174);
        Mode water=Mode.band(540,520),mist=Mode.band(2391,1711),roar=Mode.band(117,122);
        Mode jet=Mode.band(428,81),tube=Mode.band(682,103);
        Pole pressure=new Pole(2),gust=new Pole(6.7),mottle=new Pole(36);
        Pole life=new Pole(92),diffuse=new Pole(720);
        for(int i=0;i<N;i++){
            double u=t(i)-PRE;
            double glow=smooth(-.747,.104,u)*smooth(7.074,5.79,u);
            double v=noise.air(),a=noise.air(),q=noise.air();
            double swell=.676+.127*pressure.drift(v)+.147*gust.drift(a);
            double freestream=life.drift(v),air=diffuse.drift(q);
            double clothSpeed=.48+.32*sq(cos(TAU*u/FILM+.27))+.24*bell(u,2.62,1.389);
            double wind=.087*freestream+.037*roar.sing(a)+.024*air+.015*tube.sing(v)+.013*jet.sing(q);
            double camera=.26*sin(TAU*u/FILM-.93);
            pan(i,glow*clothSpeed*swell*wind,camera);
            double rush=.14*bell(u,.21,.51)+.83*bell(u,2.512,1.026)+.546*bell(u,4.736,.81);
            double loc=.77-.153*smooth(.33,1.69,u)-1.191*smooth(1.702,3.482,u)
                       +1.147*smooth(3.513,4.443,u)-.739*smooth(4.851,6.08,u)
                       -1.525*smooth(1.116,.274,u);
            double surf=.062*water.sing(v)+.035*mist.sing(a)+.014*air;
            pan(i,glow*rush*surf*(1+.152*mottle.drift(q)),loc);
        }
        // Two decorrelated, quiet eddies sit behind the hull sounds.
        for(int side:new int[]{-1,1}){
            Pole swirl=new Pole(111),spray=new Pole(2107);
            Mode edge=Mode.band(773+74*side,507),whoosh=Mode.band(237,173);
            Pole movement=new Pole(4.8);
            for(int i=0;i<N;i++){
                double u=t(i)-PRE,a=noise.air(),q=noise.air();
                double body=.034*swirl.drift(a)+.034*whoosh.sing(q)+.018*edge.sing(a);
                double wake=(.012*spray.drift(q)+.005*a)*bell(u,2.72,.91);
                double gl=smooth(-.717,.602,u)*smooth(7.071,5.52,u);
                pan(i,(body+wake)*gl*(.71+.183*movement.drift(noise.air())),.863*side);
            }
        }
    }
    /** Brief flexural modes in a timber oarlock, followed by the brass pin. */
    void bearing(double time,double pos,double size,double level,int seed){
        Noise n=new Noise(seed);
        int first=index(PRE+time);
        double frequency=179/size;
        Mode body=new Mode(frequency,.011*size),rim=new Mode(frequency*1.715,.0091*size);
        Mode axle=new Mode(1297/size,.0071*size),pin=new Mode(2937/size,.012*size);
        Mode click=new Mode(5112/size,.0051);
        double after=.009+.013*n.unit();
        double swing=.18+.37*n.unit();
        for(int j=0;j<index(.238);j++){
            double u=t(j);
            double strike=bell(u,.00126,.00041)+swing*bell(u,after,.00035);
            double jitter=n.air()*(bell(u,.003,.0031)+.46*bell(u,after,.0024));
            double wood=strike+.724*jitter;
            double knock=.036*body.hit(wood)+.038*rim.hit(wood)+.028*axle.hit(jitter)
                        +.025*pin.hit(jitter)+.018*click.hit(wood);
            pan(first+j,level*knock*smooth(0,.00077,u)*smooth(.235,.159,u),pos);
        }
    }
    /** Dry rope runs over a wooden sheave. Alternating stick and slip excites a
     * hollow box, the pin, and the fibres. Load changes during the catch. */
    void strain(double start,double duration,double pos,double scale,double gain,int seed){
        int first=index(PRE+start);Noise n=new Noise(seed);
        Mode trough=Mode.band(219*scale,109),oak=Mode.band(517*scale,67);
        Mode spindle=Mode.band(963*scale,144),rope=Mode.band(1887*scale,493);
        Mode thread=Mode.band(2951*scale,1104);
        Pole jitter=new Pole(36),slow=new Pole(8.4),fibres=new Pole(1418);
        double phase=0,hit=0,rate=.99;
        double upward=seed%2==1?1:-1;
        for(int j=0;j<index(duration+.083);j++){
            double u=t(j),v=u/duration;
            double load=sin(PI*min(1,v)),pressure=.55+.45*load;
            double wobble=jitter.drift(n.air()),variation=slow.drift(n.air());
            double speed=.183+.592*load+.47*upward*(v-.5)+.127*variation;
            double hz=(13+85*max(.072,speed))*scale*(1+.135*wobble)*rate;
            phase+=hz/SR;
            if(phase>=1){
                phase-=1;
                rate=1+.148*n.air();
                hit=.513+.479*n.unit();
            }
            hit*=.971;
            double rub=n.air(),env=smooth(0,.21,v)*smooth(1,.761,v);
            double pulse=(hit*env)*(1+.39*rub);
            double frame=.132*trough.hit(pulse)+.198*oak.hit(pulse)+.137*spindle.hit(pulse);
            double grit=rope.sing(rub)+.43*thread.sing(rub)+.51*fibres.drift(rub);
            double fray=(.26+hit)*grit*env;
            pan(first+j,gain*pressure*(.121*frame+.246*fray)*smooth(duration+.081,duration,u),pos);
        }
    }
    /** Threaded fan of paddles. Each blade sweeps air as the cyclic handle
     * passes centre and loads the bearing at the two reversals of its stroke. */
    void sweep(){
        for(int j=0;j<6;j++){
            Noise air=new Noise(1385+48*j);
            Mode high=Mode.band(763+139*j,387),low=Mode.band(149+12*j,106);
            double delay=.461*j,pan=-.335+.132*j;
            for(int i=index(PRE-.134);i<index(PRE+6.499);i++){
                double u=t(i)-PRE,phase=3*TAU*u/FILM-delay;
                double speed=cos(phase);
                double edge=(.015*high.sing(air.air())+.031*low.sing(air.air()));
                double vel=sq(speed)*(.65+.35*speed);
                double env=smooth(-.134,.07,u)*smooth(6.49,5.941,u);
                pan(i,vel*env*edge,pan-.073*speed);
            }
            for(int k=-1;k<6;k++){
                double at=(PI/2+k*PI+delay)*FILM/(3*TAU);
                if(at<.04||at>5.989)continue;
                int seed=421+7*j+17*k;
                double loud=(.67+.41*cos(j*2.84+k*1.57))*(.896+.23*sin(3.54*j+k*.571));
                double p=pan-.162*cos(TAU*at/FILM);
                bearing(at,p,1+.163*cos(j*1.81),loud*.218,seed);
                if((k+2*j)%5==0)strain(at-.107,.214,p,1.519,.291,seed+79);
            }
        }
    }
    /** A broad pressure pop as the canvas fills, a rippling hem, then the
     * narrower cloth snaps made by consecutive battens taking up their load. */
    void canvas(double time,double duration,double pos,double pitch,double volume,int seed){
        Noise r=new Noise(seed);
        int first=index(PRE+time);
        Mode drum=Mode.band(82*pitch,51),body=Mode.band(194*pitch,186);
        Mode weave=Mode.band(571*pitch,437),hem=Mode.band(1827*pitch,1451);
        Pole rough=new Pole(39),flutter=new Pole(16);
        double press=.43+.35*r.unit();
        for(int i=0;i<index(duration);i++){
            double u=t(i),f=u/duration,q=r.air(),w=r.air();
            double attack=smooth(0,.037,f);
            double pull=attack*smooth(1,.71,f)*(.28+.61*bell(f,.194,.234)+.46*bell(f,.61,.177));
            double breakage=bell(f,.112,.042)+press*bell(f,.281,.071)+.421*bell(f,.59,.073);
            double shudder=.731+.229*flutter.drift(w)+.131*rough.drift(q);
            double flap=.18*drum.sing(q)+.139*body.sing(w);
            double rustle=.105*weave.sing(q)+.078*hem.sing(w);
            double canvas=pull*shudder*(flap+rustle)+breakage*attack*(.747*flap+.931*rustle);
            pan(first+i,volume*canvas,pos-.11*f);
        }
        // The short unequal delays give each snap a broadband, ragged tail.
        for(int n=0;n<15;n++){
            int sample=first+index(duration*(.052+.693*sq(r.unit())));
            double decay=.0031+.015*r.unit(),strength=.036+.151*r.unit();
            Pole filter=new Pole(871+1753*r.unit());
            Mode thread=Mode.band(1679+1144*r.air(),1111);
            for(int i=0;i<index(decay*6);i++){
                double q=r.air(),u=t(i);
                double d=smooth(0,.00147,u)*exp(-u/decay)*smooth(decay*6,decay*4,u);
                pan(sample+i,volume*strength*d*(filter.drift(q)+.518*thread.sing(q)),pos-.034*n/15.);
            }
        }
    }
    void rig(){
        // The spars reach their extreme angles in sequence, just as in the picture.
        for(int turn=0;turn<2;turn++)for(int sail=2;sail>=0;sail--){
            double at=FILM*(PI*.5+turn*PI-.27*sail)/TAU;
            double level=sail==1?1:sail==0?.562:.724;
            double pan=.31*(sail-1)-.062*turn;
            int seed=601+23*turn+31*sail;
            strain(at-.224,.449+.067*sail,pan,1.08+.138*(sail-1),.871*level,seed);
            canvas(at-.138,.421+.069*(2-sail),pan,.783+.137*sail,.829*level,seed+4);
            bearing(at+.019,pan,1.54,.216*level,seed+523);
        }
        canvas(.133,.332,-.244,1.45,.498,413);
        canvas(1.761,.462,.227,1.073,.508,821);
        canvas(2.794,.58,-.311,.826,.71,807);
        canvas(3.252,.339,.389,1.27,.473,755);
        canvas(5.239,.38,-.272,1.113,.519,153);
        strain(2.462,.527,-.305,.744,.414,691);
        strain(5.403,.364,.271,.821,.49,374);
    }
    /** A few distant short cries, turning with the small flock. */
    void bird(double time,double duration,double pitch,double pos,int seed){
        Noise n=new Noise(seed);int first=index(PRE+time);
        double phase=0;Pole warble=new Pole(43);Mode throat=Mode.band(pitch*1.33,919);
        for(int i=0;i<index(duration);i++){
            double u=t(i),q=u/duration,gust=warble.drift(n.air());
            double hz=pitch*(1+.26*bell(q,.26,.273)-.26*q+.017*gust+.018*sin(127*u));
            phase+=TAU*hz/SR;
            double call=sin(phase)+.29*sin(2*phase+.61)+.116*sin(3*phase);
            double env=smooth(0,.13,q)*smooth(1,.376,q)*(.76+.24*bell(q,.22,.14));
            pan(first+i,.039*env*(call+.183*throat.sing(n.air())),pos-.083*q);
        }
    }
    /** Light touches the metal throat of each lantern. The two partial clusters
     * belong to the same object and spread in pitch with the size of the ring. */
    void lantern(double time,double pos,double pitch,double level,int seed){
        Noise n=new Noise(seed);int first=index(PRE+time);
        Mode clink=Mode.band(4463,2111);
        double detune=3.41+2.3*n.air();
        for(int i=0;i<index(.99);i++){
            double u=t(i),p=TAU*pitch*u;
            double ring=.49*sin(p)+.358*sin(p+TAU*detune*u);
            double rim=.361*sin(1.613*p+.11)+.296*sin(2.427*p)+.179*sin(3.921*p);
            double stroke=clink.sing(n.air());
            double tint=ring*exp(-u/.213)+rim*exp(-u/.086)+.809*stroke*exp(-u/.009);
            pan(first+i,level*tint*smooth(0,.0032,u)*smooth(.974,.541,u),pos);
        }
    }
    void world(){
        slipstream();sweep();rig();
        bird(1.918,.223,1514,.421,417);
        bird(2.183,.173,1845,.349,628);
        bird(2.629,.219,1328,.112,511);
        bird(2.95,.172,1471,-.121,873);
        for(int j=10;j>=0;j--){
            double f=j/11.,at=(.9105-.173*f)*FILM;
            double radius=.859+.087*(j%3)-.039*sin(j*1.63);
            double pitch=1981/radius,level=.036+.042*sq(1-f)+.016*cos(j*2.38);
            lantern(at,.397+.329*f,pitch,level,491+17*j);
            lantern(at+.019,.277+.351*f,pitch*.983,.617*level,612+41*j);
        }
    }


    void finish(double desired)throws IOException {
        double peak=0;
        for(double[] channel:new double[][]{left,right}){
            // Remove any slow pressure offset and close both ends before quantising.
            Pole dc=new Pole(17);
            for(int i=0;i<N;i++){
                double a=(channel[i]-dc.low(channel[i]))*smooth(0,.008,t(i))*smooth(8,7.873,t(i));
                if(!Double.isFinite(a))throw new ArithmeticException("Non-finite pressure");
                channel[i]=a;peak=max(peak,abs(a));
            }
        }
        if(peak<1e-9)throw new IllegalStateException("No audio generated");
        byte[] bytes=new byte[N*4]; double gain=32767*desired/peak;
        for(int i=0,k=0;i<N;i++){
            int l=(int)round(gain*left[i]),r=(int)round(gain*right[i]);
            bytes[k++]=(byte)l;bytes[k++]=(byte)(l>>8);bytes[k++]=(byte)r;bytes[k++]=(byte)(r>>8);
        }
        try(OutputStream out=new BufferedOutputStream(new FileOutputStream(FileDescriptor.out))){out.write(bytes);}
    }
    public static void main(String[] argv)throws Exception{
        Pipes p=new Pipes();
        switch(argv[0]){
            case "music" -> p.music();
            case "note" -> p.note();
            case "world" -> p.world();
            default -> throw new IllegalArgumentException("music / world / note");
        }
        p.finish(argv[0].equals("world")?.737:.714);
    }
}
