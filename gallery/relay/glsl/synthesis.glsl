#version 410 core
// A Sea Apart. One stereo sample at a time from the two towers of the gate.
uniform int stem;
layout(location=0) out vec2 sound;
const float tau=6.283185307179586;
const float sr=48000.;
float wave(float cycles){return sin(tau*fract(cycles));}
vec2 wave2(vec2 cycles){return sin(tau*fract(cycles));}
float sat(float x){return clamp(x,0.,1.);}
float rise(float start,float end,float x){
    float u=sat((x-start)/(end-start)); return u*u*(3.-2.*u);
}
float pulse(float a,float b,float c,float d,float t){return rise(a,b,t)*rise(d,c,t);}
float randomAt(int i,int seed){
    uint x=uint(i)+uint(seed)*0x83d2e21du+247917u;
    x=(x^(x>>16u))*0x7feb352du;
    x=(x^(x>>15u))*0x846ca68bu;
    return float(x^(x>>16u))*(1./2147483648.)-1.;
}
float noiseAt(float step,int seed){
    int i=int(floor(step));
    float f=fract(step);
    return mix(randomAt(i,seed),randomAt(i+1,seed),f*f*(3.-2.*f));
}
// Differencing two overlapping air columns keeps pressure centred at rest.
float air(float t,float hz,int seed){
    return noiseAt(t*hz,seed)-noiseAt(t*hz-.713,seed);
}
vec2 stereoAir(float t,float hz,int seed){return vec2(air(t,hz,seed),air(t,hz,seed+131));}
vec2 place(float pan){return sqrt(vec2(1.-pan,1.+pan));}
float bell(float x,float spread){float q=x/spread;return exp(-q*q);}

// A centre diapason has a gently wandering wind supply. Its mouth narrows
// as pressure grows. Short upper pipes answer sooner than the stopped foot.
vec2 voiced(float t,float f,float gate,float opening,float force,int k){
    if(t<0.||t>gate+.733)return vec2(0.);
    float off=max(t-gate,0.);
    float empty=rise(.706,.461,off);
    float lift=rise(.006,.206,t);
    float swell=rise(.031,.316,t);
    float vowel=opening*(.62+.38*swell);
    float wind=.034*wave(4.814*t+.731*float(k))+.022*noiseAt(8.47*t,k+151);
    float pressure=1.+wind+.106*exp(-8.1*t);
    float phase=f*t-.022*wave(4.819*t+.44*float(k))+.013*noiseAt(t*12.37,k+112);
    // The pipe begins a fraction flat before the air column locks.
    phase+=.092*exp(-61.*t)-.153*off*off;
    float mouth=.018*exp(-21.*t)*air(t,1067.,k+214);
    phase+=mouth;
    float main8=rise(.0015,.051,t)*exp(-7.34*off);
    float stopped16=rise(.003,.124,t)*exp(-5.74*off);
    float principal4=rise(.002,.093,t)*exp(-9.7*off);
    float fundamental=wave(phase);
    float halfPhase=.5*phase+.132+.013*wave(t*2.17);
    float foot=wave(halfPhase)+.203*wave(3.*halfPhase+.141)+.047*wave(5.*halfPhase+.327);
    float lower=.451+.334*opening;
    float body=.783*fundamental+.233*wave(phase*2.+.251)+.076*wave(phase*3.+.314);
    float centre=main8*body+stopped16*lower*foot;
    float foundation=.19+.158*opening;
    float pedal=.25*phase+.153+.037*wave(t*1.643);
    centre+=foundation*stopped16*wave(pedal)*(.23+.77*lift)*rise(240.,421.,f);
    // Comb-like mixtures and two moving formants change from "oo" to "ah".
    float colour=0.;
    for(int i=2;i<=13;i++){
        float n=float(i);
        float hz=n*f;
        float box=bell(hz-(711.+173.*vowel),361.)*.153
                 +bell(hz-(1227.+348.*vowel),286.)*.077
                 +bell(hz-2612.,523.)*.047;
        float scale=(.091/n+box)*(.41+.714*vowel)*exp(-.078*(n-2.));
        float onset=rise(.003,.097-.0036*n,t);
        float attack=1.+(.172+.049*n)*exp(-19.6*t);
        colour+=wave(n*phase+.041*n*n+.125*float(i%2))*scale*attack*onset;
    }
    centre+=colour*principal4;
    // The two side galleries have independent tuning drift and slow beating.
    vec2 tuning=vec2(-.413,.579)*(.941+.00061*f);
    vec2 side=phase+t*tuning+vec2(.116,-.138)+.023*wave2(t*vec2(3.731,2.641));
    vec2 gallery=wave2(side)*.287+wave2(2.*side+.193)*(.147+.068*vowel)
                +wave2(3.*side+.411)*(.047+.031*vowel);
    vec2 glint=wave2(4.*side+.18)*(.037+.053*vowel)+wave2(6.*side+.49)*.029;
    gallery=gallery*main8+glint*principal4*lift;
    vec2 rank16=wave2(halfPhase+.5*t*tuning+vec2(-.089,.12));
    gallery+=rank16*stopped16*.217;
    // A coupled rail of bright short pipes resonates past the principal.
    vec2 mixturePhase=phase*2.+vec2(-.73,.88)*t+vec2(.382,.067);
    vec2 mixture=wave2(mixturePhase)*.179+wave2(2.*mixturePhase+.11)*.091;
    mixture+=wave2(3.*mixturePhase+.26)*.044+wave2(4.*mixturePhase+.43)*.017;
    gallery+=mixture*rise(.008,.163,t)*exp(-5.11*off)*(.417+.951*opening);
    vec2 voice=centre+1.014*gallery+.103*gallery.yx;
    // Chiff, valve travel and the brief low breath of the key closing.
    float transient=rise(.0,.006,t)*exp(-36.2*t);
    float spill=.047*main8+.283*transient;
    vec2 hiss=stereoAir(t,3183.,k+401)*.37+stereoAir(t,7139.,k+378)*.119;
    voice+=spill*(hiss+.209*air(t,1477.,k+427));
    voice+=transient*(.137*wave(phase*2.014+.23)+.096*wave(phase*3.997));
    voice+=.071*rise(.0,.002,t)*exp(-96.*t)*air(t,422.,k+43);
    voice+=.037*rise(.0,.009,off)*exp(-46.*off)*air(off,711.,k+42);
    return force*empty*pressure*voice;
}
vec2 music(float t){
    if(t<.0||t>6.)return vec2(.0);
    vec2 v=voiced(t,293.664768,1.127,.131,.88,11);
    v+=voiced(t-1.125,440.,.374,.319,.801,12);
    v+=voiced(t-1.5,659.255114,1.119,.427,.747,13);
    v+=voiced(t-2.625,698.456463,.323,.412,.672,14);
    v+=voiced(t-3.,739.988845,.768,.954,.871,15);
    v+=voiced(t-3.75,659.255114,.756,.853,.831,16);
    v+=voiced(t-4.5,587.329536,.946,1.,1.01,17);
    return .216*v*rise(5.977,5.723,t);
}
// Sparse rain drops on either tower. The hollow channel in each raindrop
// closes as it hits, so the pitch rises before its energy dies away.
vec2 rain(float t,float rate,int seed){
    float p=t*rate;
    vec2 c=vec2(.0);
    for(int j=0;j<3;j++){
        int i=int(floor(p))-j;
        float size=.5+.5*randomAt(i,seed);
        float pan=.88*randomAt(i,seed+1);
        float dt=(p-float(i)-.51-.411*randomAt(i,seed+2))/rate;
        if(dt<.0||dt>.047)continue;
        float f=816.+3531.*size*size;
        float rim=wave(f*dt*(.87+9.51*dt));
        float drop=.369*rim+.73*air(dt,7523.,seed+i);
        float env=rise(.0,.0013,dt)*exp(-dt*(173.+127.*size));
        c+=place(pan)*drop*env*(.184+.816*size);
    }
    return c;
}
vec2 coast(float t,float z){
    float breaker=.5+.5*wave(.329*t-.13+.061*noiseAt(t,43));
    float foam=.57+.43*noiseAt(1.71*t,317);
    float swell=.41+.22*breaker+.36*foam;
    float fall=pulse(.17,.51,.65,.99,z);
    vec2 depth=.57*air(t,133.,519)+.74*stereoAir(t,216.,71);
    vec2 rush=stereoAir(t,713.,78)+.53*stereoAir(t,1837.,79);
    vec2 spray=stereoAir(t,4237.,61)+.408*stereoAir(t,9811.,88);
    vec2 c=(depth*.077+rush*.041+spray*.014)*swell;
    vec2 torrent=vec2(.83)+.29*stereoAir(t,3.71,77);
    c+=fall*torrent*(depth*.042+rush*.048+spray*.029);
    c+=.047*rain(t,43.,133)+.034*rain(t,77.,361);
    // The crest reaches the near caissons after it has left the opening.
    float crash=pulse(.63,.818,.842,.991,z);
    c+=crash*foam*(.063*depth+.057*rush+.019*spray);
    return c;
}
// 96 grip teeth pass the guides through a 0.68 radian rotation. Invert
// the picture's smoothstep to locate each physical contact in seconds.
vec2 guides(float t){
    vec2 v=vec2(.0);
    for(int j=0;j<11;j++){
        float f=(float(j)+.27)*tau/(96.*.68);
        float u=.5-sin(asin(1.-2.*f)/3.);
        float start=(.10+.74*u)*(143./24.);
        float x=t-start;
        if(x<.0||x>.73)continue;
        float force=.827+.173*randomAt(j,637);
        float pitch=1.+.061*randomAt(j,209);
        float strike=rise(.0,.0037,x)*exp(-x*14.81);
        float knock=.747*wave(86.1*x*pitch-.26*exp(-57.*x));
        knock+=.43*wave(157.4*x*pitch+.041)+.21*wave(303.1*x+.179);
        float clink=.214*wave(451.3*x*pitch)+.137*wave(1142.4*x);
        clink+=.071*wave(1827.14*x*pitch)+.059*wave(613.86*x);
        float ring=exp(-x*6.96)*rise(.0,.0033,x)*clink;
        float hit=rise(.0,.0012,x)*exp(-119.*x)*air(x,3461.,j+8);
        float scrape=air(x,2387.,j+49)*rise(.0,.003,x)*exp(-17.61*x);
        vec2 close=place(.497*randomAt(j,14))*(.781*knock*strike+ring+.89*hit+.241*scrape);
        float y=max(.0,x-.031);
        float answer=wave(y*102.731)+.394*wave(y*238.196);
        vec2 far=place(.427)*answer*rise(.0,.004,y)*exp(-y*16.3);
        v+=force*(.173*close+.072*far)*rise(.731,.492,x);
    }
    return v;
}
vec2 hoist(float t,float z){
    float moving=pulse(.025,.197,.684,.87,z);
    float dt=max(.0,t-.149);
    float boom=rise(.0,.016,dt)*exp(-4.21*dt);
    float thunder=wave(38.17*dt-.616*exp(-17.*dt))+.28*wave(79.521*dt);
    vec2 c=boom*(.247*thunder+.117*stereoAir(dt,167.,101));
    // The two winches accelerate under load, then retreat behind the light.
    float drive=36.71*t-4.81*wave(t*.168)+.066*noiseAt(t*3.23,178);
    float growl=wave(drive)+.49*wave(drive*2.011)+.157*wave(drive*5.13);
    vec2 cable=wave2(vec2(3.461,3.479)*drive)+.437*wave2(vec2(6.42,6.478)*drive);
    vec2 creak=wave2(vec2(9.737,9.801)*drive+.072*stereoAir(t,46.,138));
    c+=moving*(.103*growl+.053*cable+.027*creak*rise(.14,.39,z));
    c+=guides(t);
    float y=max(.0,t-.87*(143./24.));
    float catchRing=wave(y*57.417-.484*exp(-41.*y))+.61*wave(y*131.89);
    float clang=wave(y*321.871)+.27*wave(y*812.417);
    c+=rise(.0,.004,y)*(.191*catchRing*exp(-6.31*y)+.061*clang*exp(-10.61*y));
    return c;
}
vec2 daylight(float t,float z){
    float open=pulse(.316,.471,.537,.619,z);

    // The bright front races inward. A hollow whistle climbs in each wall,
    // with a deliberately different chirp speed on the two sides of the gate.
    float x=t-1.876;
    float glide=x*(91.41+x*(31.51+23.19*x));
    vec2 hollow=wave2(glide*vec2(1.003,1.067)+.237*stereoAir(t,67.,184));
    hollow+=.47*wave2(glide*vec2(3.017,3.114)+.261*stereoAir(t,93.,43));
    vec2 c=open*(.061*hollow+.063*stereoAir(t,1341.,227)+.036*stereoAir(t,2791.,227));
    // Centre closes at about 59% of the move.
    float y=max(.0,t-3.526);
    float shock=rise(.0,.036,y)*exp(-3.81*y);
    float pressure=wave(36.776*y-1.176*exp(-13.19*y))+.63*wave(73.731*y-.74*exp(-17.36*y));
    c+=shock*(.412*pressure+.181*stereoAir(y,381.13,161));
    float wake=rise(.0,.071,y)*exp(-2.096*y);
    vec2 brass=wave2(vec2(146.71,147.18)*y+.018*wave(7.14*y));
    brass+=.389*wave2(vec2(369.91,370.54)*y);
    brass+=.246*wave2(vec2(877.3,882.7)*y);
    c+=wake*(.118*brass+.113*stereoAir(y,1831.,341));
    vec2 gleam=vec2(.0);
    for(int i=0;i<14;i++){
        float age=t-3.526-.046*float(i)-.037*(1.+randomAt(i,272));
        if(age<.0)continue;
        float f=1254.+1681.*(.5+.5*randomAt(i,917));
        float g=rise(.0,.061,age)*exp(-4.811*age);
        gleam+=place(.853*randomAt(i,713))*wave(f*age)*g;
    }
    c+=.0091*gleam;
    return c;
}
vec2 world(float t){
    if(t>5.998)return vec2(.0);
    float z=t*24./143.;
    float exposure=pulse(.461,.568,.614,.742,z);
    float weather=.763-.377*rise(.471,.696,z)-.319*exposure;
    vec2 c=coast(t,z)*weather;
    c+=(1.-.71*exposure)*hoist(t,z);
    c+=daylight(t,z);
    float room=(.071+.929*rise(-.13,.163,t))*pulse(-.736,-.249,5.39,5.971,t);
    // Balance the small mean pressure of these finite asymmetric impacts.
    // The envelope also closes the trim, preserving exact silence outside it.
    return .916*room*(c-vec2(.000159736,.000110973));
}

void main(){
    int i=int(gl_FragCoord.x)+768*int(gl_FragCoord.y);
    float t=float(i-36000)/sr;
    if(stem==2)sound=.252*voiced(float(i-960)/sr,293.664768,1.5,.581,1.,11);
    else if(stem==1)sound=world(t);
    else sound=music(t);
}
