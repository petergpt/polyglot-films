// The Bitter Sun | eight seconds, stereo 48 kHz.
// The clock is an integer sample index so that starting a voice is exact.
typedef float2 lr;
#define SEC (1.f/48000.f)
#define TURN 6.28318530718f
inline float osc(float cycles){return sin(TURN*cycles);}
inline float sq(float a){return a*a;}
inline float bell(float x){return exp(-x*x);}
inline float rise(float a,float b,float t){return smoothstep(a,b,t);}
inline float sat(float x){return clamp(x,0.f,1.f);}
inline lr stereo(float sample,float pan){ return sample*sqrt((lr)(1.f-pan,1.f+pan)); }
inline uint stir(uint x){
    x^=x>>16;x*=0x7feb352du;
    x^=x>>15;x*=0x846ca68bu;
    return x^(x>>16);
}
inline float pick(int i){return convert_float(stir(as_uint(i))>>8)/16777216.f;}
inline float noise(float phase,int id){
    int k=convert_int_rtn(phase);
    float f=phase-convert_float(k);
    return mix(pick(id+k),pick(id+k+1),f*f*(3.f-2.f*f))*2.f-1.f;
}
// The first difference rejects stationary pressure in the textured sounds.
inline float grit(float t,float speed,int id){
    float p=t*speed;
    return noise(p+.39f,id)-noise(p-.39f,id);
}

// MALLETS
// Beat, frequency, strike strength, position along the graduated rack.
__constant float4 chart[9]={
    (float4)(0.f,391.995436f,.91f,-.21f),
    (float4)(1.f,587.329536f,.844f,.068f),
    (float4)(2.f,880.f,.978f,.351f),
    (float4)(2.5f,698.456463f,.762f,.173f),
    (float4)(3.f,587.329536f,.911f,.068f),
    (float4)(4.f,659.255114f,.976f,.126f),
    (float4)(5.5f,466.163762f,.781f,-.112f),
    (float4)(6.f,391.995436f,.842f,-.21f),
    (float4)(7.f,523.251131f,1.f,-.036f)
};
// The mallet moves off the bar, the colliding surface relaxes, the higher
// bending modes die quickly and a column of air picks up the first mode.
inline lr bar(int age,float f,float v,float pan,int hand){
    if(age<=0||age>=151200)return (lr)(0.f);
    float s=age*SEC;
    float registerRatio=sqrt(f/520.f);
    float t=s*registerRatio;
    float attack=1.f-exp(-1620.f*t);
    float felt=1.f-exp(-4560.f*s);
    float tap=.16f*grit(s,8216.f,hand*573+418)*exp(-664.f*s);
    tap+=.205f*grit(s,2120.f,hand*1277+734)*exp(-358.f*s);
    tap+=.282f*osc((214.f+63.f*v)*s+.114f*(1.f-exp(-880.f*s)))*exp(-263.f*s);
    float cycle=f*(s+.000072f*v*(1.f-exp(-116.f*s)));
    float first=osc(cycle)*(.316f*exp(-6.81f*t)+.091f*exp(-24.f*t)+.048f*exp(-2.81f*t));
    float air=.19f*osc(cycle-.067f)*exp(-3.42f*t)*(1.f-exp(-123.f*t));
    float second=.139f*v*osc(cycle*4.006f+.052f)*exp(-15.8f*t);
    float third=.107f*v*v*osc(cycle*9.806f-.11f)*exp(-48.f*t);
    float upper=.042f*v*v*osc(cycle*14.362f+.124f)*exp(-113.f*t);
    // Small torsional and edge modes give these hollow bars their glass rim.
    float edge=.056f*osc(cycle*2.681f+.24f)*exp(-21.4f*t);
    edge+=.077f*osc(cycle*2.002f+.078f)*exp(-9.02f*t);
    float rim=.054f*osc(cycle*4.006f+3.17f*s+.054f)*exp(-7.23f*t);
    float rimbeat=.023f*osc(cycle*6.091f-2.14f*s-.034f)*exp(-9.01f*t);
    // A glancing second contact with the edge excites its coupled
    // bending modes. Harder strokes bounce sooner and die sooner.
    float u=s-.0019f-.0047f*(1.f-v);
    float bounce=0.f;
    if(u>0.f){
        bounce=.069f*v*v*osc((f*5.131f-3.21f)*u+.128f)*exp(-69.f*u);
        bounce+=.03f*osc(f*8.004f*u-.011f)*exp(-14.1f*u);
        bounce*=1.f-exp(-4200.f*u);
    }
    float side=hand%2?.16f:-.16f;
    lr voice=stereo(felt*tap*v+attack*(first+second+third+upper),pan);
    voice+=stereo(attack*edge+bounce,pan-side)+stereo(attack*(rim+rimbeat),pan+side);
    voice+=stereo(air,pan*.397f);
    return voice*v*(1.f-rise(2.71f,3.135f,s));
}

inline lr melody(int tick){
    lr mixdown=(lr)(0.f);
    for(int j=0;j<9;j++){
        float4 n=chart[j];
        int age=tick-36000-convert_int_rte(36000.f*n.x);
        mixdown+=bar(age,n.y,n.z,n.w,j);
    }
    return mixdown;
}

// WORLD
// A tiny pocket of gas, excited by a rupture. As the cavity pinches
// closed, its resonance rises fast enough to hear the change in pitch.
inline float cavity(float t,float hz,float life,float bend,int id) {
    float u=t/life;
    float phase=hz*(t+life*bend*(u-.41f*(1.f-exp(-u/.41f))));
    float body=osc(phase)+.17f*osc(2.168f*phase-.075f)*exp(-1.5f*u);
    float burst=(1.f-exp(-t*9800.f))*exp(-u);
    float snap=grit(t,7131.f,id)*.51f*exp(-u*3.35f);
    return burst*(body+snap);
}
// Sample the same 115 birth clocks and radii as the flying beads in the
// picture. Size controls both the pitch and the envelope of the rupture.
inline lr juice(float t){
    lr result=(lr)(0.f);
    for(int i=0;i<115;i++) {
        int seed=3*(i+120),bead=3*(i+912);
        float born=(.213f+.24f*pick(seed+1))*(143.f/24.f);
        float s=t-born;
        if(s<0.f||s>.156f)continue;
        float r=pick(bead+1);
        float size=sq(sq(r));
        float lift=pick(bead+2);
        float wet=pick(bead+3);
        float pitch=(546.f+3231.f*sq(1.f-size))*(.728f+.56f*wet);
        float life=.0033f+.0089f*size;
        float pan=.135f+.285f*lift;
        float p=cavity(s,pitch,life,.507f+.461f*wet,i*117);
        float atomize=.377f*grit(s,8724.f,i*8419)+.259f*grit(s,14215.f,i*643+311);
        p+=atomize*(1.f-exp(-9553.f*s))*exp(-s*155.f);
        float b=s-.0023f-.021f*wet;
        if(b>0.f) p+=.43f*cavity(b,pitch*.729f,life*.74f,.449f,i*863+8311);
        float gain=.031f+.123f*size;
        result+=stereo(gain*p*(1.f-rise(.115f,.155f,s)),pan);
    }
    return result;
}
// The cut is full of embedded pockets of gas. Tiny irregular salt-like
// hits separate the continuous rub of the pith from the larger beads.
inline lr vesicles(float t,float force){
    float clock=t*139.f;
    lr gas=(lr)(0.f);
    int current=convert_int_rtn(clock);
    for(int k=current-4;k<=current;k++){
        int id=10123+k*13;
        float s=(clock-(float)k-.89f*pick(id))*(1.f/139.f);
        if(s<=0.f||s>.031f) continue;
        float weight=pick(id+4);
        float pan=pick(id+3)*1.512f-.773f+.133f*force;
        float level=.024f+.105f*force+.038f*rise(2.81f,5.77f,t);
        float life=.00079f+.00184f*weight;
        float rate=1762.f+4870.f*pick(id+1);
        if(pick(id+2)>.356f+.421f*force+.188f*rise(2.12f,4.98f,t)) continue;
        float pulse=cavity(s,rate,life,.51f,id);
        gas+=stereo(level*sq(weight)*pulse*(1.f-rise(.022f,.03f,s)),pan);
    }
    return gas;
}
// Handfuls of juice cells crumple together. Their friction comes in
// packets as strips of membrane slide over the neighbouring segments.
inline lr pith(float t,float force){
    float press=rise(.986f,1.752f,t)*(1.f-rise(2.493f,2.767f,t));
    float spring=rise(2.439f,3.162f,t)*(1.f-rise(3.274f,4.334f,t));
    float slip=bell((t-1.402f)*7.19f)+.816f*bell((t-2.452f)*9.84f)+.57f*bell((t-3.08f)*10.63f);
    float mass=.161f+.818f*press+.442f*spring+.421f*slip;
    float u=t+.041f*force;
    float rub=.043f*grit(u,318.f,7761)+.019f*grit(u,784.f,9254)+.0093f*grit(u,2243.f,76214);
    float rasp=.0086f*grit(u,5412.f,7740)+.0061f*grit(u,11575.f,72745);
    float grain=(.36f+.47f*sq(1.02f+noise(t*84.f,7624)))*(.57f+.63f*sq(1.f+noise(t*23.f,6664)));
    float low=.059f*grit(t,131.f,11455)*(.46f+press+slip);
    float back=.031f*grit(t,197.f,1835)+.0128f*grit(t,1942.f,186316);
    return stereo(mass*((rub+rasp)*(.39f+.48f*grain)+low),-.274f)
           +stereo(back*mass,.076f);
}
// Accelerate a close airy pass through the right of the field as a large
// drop crosses the focal plane. A low pressure wave bends down in pitch.
inline lr transit(float t,float event,float width,float gain,int id){
    float u=(t-event)/width;
    if(fabs(u)>3.7f)return (lr)(0.f);
    float speed=.776f*u-.061f*u*u;
    float wave=grit(speed,width*327.f,id)*.511f+grit(speed,width*124.f,id+1114)*.574f;
    float spray=grit(speed,width*1483.f,11754+id)*.137f+grit(speed,width*6271.f,178+id)*.096f;
    float pan=.142f+.656f*rise(-1.32f,1.132f,u);
    return stereo(gain*(wave+spray)*bell(u),pan);
}
// Scrape the pith before the stream breaks. A dimmer granular spray
// circles round the last of the large drops as the lens moves inward.
inline lr tear(float t,float force){
    float snap=bell((t-1.279f)*19.83f)+.66f*bell((t-1.85f)*27.3f)
              +1.14f*bell((t-2.516f)*17.4f)+.636f*bell((t-2.769f)*31.7f)
              +.421f*bell((t-3.986f)*13.3f);
    float close=bell((t-4.726f)*4.32f)+.836f*bell((t-5.345f)*3.72f);
    float edge=rise(.78f,1.309f,t)*(1.f-rise(1.61f,2.804f,t));
    float angle=.352f+.322f*rise(2.17f,5.96f,t);
    float stutter=(.33f+sq(.77f+.85f*noise(t*89.f,134125)));
    float sand=grit(t,5180.f,11134)+.781f*grit(t,11586.f,141414);
    float silk=grit(t,2829.f,127744)+.537f*grit(t,6847.f,912234);
    float dry=(.017f*edge+.0271f*snap)*stutter;
    float wet=.014f*force+.016f*close+.021f*snap;
    float husk=grit(t,983.f,752791)+.427f*grit(t,1381.f,421213);
    return stereo(sand*dry+.037f*husk*snap,-.416f)
           +stereo(silk*wet,angle);
}
// Heighten the air escaping the leading beads at their closest pass.
// Off-axis little doublets mark the eyelens glints without adding notes.
inline lr glint(float t,float time,float pan,float amp,int id){
    float u=t-time;
    if(u<-.063f||u>.126f)return (lr)(0.f);
    float hiss=grit(u,7413.f,143691+id)+.384f*grit(u,3159.f,97173+id);
    float bead=.079f*bell(u*41.f)*hiss;
    float Hz=937.f+557.f*pick(id+3771);
    if(u>0.f)bead+=cavity(u,Hz,.0087f,.678f,id);
    float s=u-.0091f-.024f*pick(id+124);
    if(s>0.f)bead+=.421f*cavity(s,Hz*1.772f,.00441f,.448f,id+293);
    return stereo(amp*bead,pan);
}
inline lr world(float t){
    float force=rise(.17f,.43f,t*24.f/143.f)*(1.f-rise(.43f,.72f,t*24.f/143.f));
    lr sound=pith(t,force)+vesicles(t,force)*(1.f-rise(5.16f,6.09f,t))+tear(t,force);
    if(t>1.26f&&t<2.87f)sound+=juice(t);
    sound+=transit(t,.63f,.53f,.037f,11517);
    sound+=transit(t,2.558f,.293f,.178f,9325);
    sound+=transit(t,3.684f,.313f,.105f,6255);
    sound+=transit(t,4.639f,.326f,.126f,631);
    sound+=transit(t,5.294f,.395f,.137f,3103);
    sound+=transit(t,5.869f,.352f,.076f,17341);
    sound+=glint(t,3.292f,.43f,.109f,23);
    sound+=glint(t,3.792f,.57f,.123f,54);
    sound+=glint(t,4.083f,.82f,.097f,88);
    sound+=glint(t,4.792f,.673f,.139f,53);
    sound+=glint(t,5.333f,.73f,.158f,38);
    sound+=glint(t,5.417f,.823f,.072f,49);
    sound+=glint(t,5.915f,.602f,.097f,77);
    return sound*rise(-.618f,.272f,t)*(1.f-rise(5.967f,6.717f,t));
}
__kernel void play(__global lr *pressure,int mode){
    int index=get_global_id(0);
    lr result;
    if(mode==0)result=melody(index);
    else if(mode==1)result=world((index-36000)*SEC)*1.381f;
    else result=bar(index-960,293.664768f,1.f,0.f,4);
    float close=1.f-rise(7.561f,7.993f,index*SEC);
    pressure[index]=tanh(result)*close;
}

// A 19 Hz DC blocker before quantization. One ordered pass through a
// stereo buffer is sufficient. No audio calculations run on the host.
__kernel void speaker(__global const lr *pressure,__global short2 *output){
    lr slow=(lr)(0.f);
    for(int i=0;i<384000;i++){
        lr signal=pressure[i];
        slow+=.002484f*(signal-slow);
        output[i]=convert_short2_sat_rte((signal-slow)*32767.f);
    }
}
