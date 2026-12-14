// Rim · The Shepherd
// One lane per stereo frame. Time dependence is analytic so that even the
// frequency glides can be evaluated in any order.
#include <metal_stdlib>
using namespace metal;
constant float TAU=6.283185307179586f;
constant float SR=48000.f;
constant float D4=293.664768f;
inline float sq(float x) { return x*x; }
inline float sine(float turns) { return sin(TAU*fract(turns)); }
inline float cosine(float turns) { return cos(TAU*fract(turns)); }
inline float bell(float x,float center,float width) { return exp(-sq((x-center)/width)); }
inline float ease(float a,float b,float t) {
    float f=saturate((t-a)/(b-a));
    return f*f*(3.f-2.f*f);
}
inline float2 position(float p) { return sqrt(float2(1.f-p,1.f+p)); }
inline float random01(uint n) {
    n^=n>>16;n*=0x7feb352du;n^=n>>15;n*=0x846ca68bu;n^=n>>16;
    return float(n>>8)*5.960464477539063e-8f;
}
inline float grain(float t,uint seed) {
    int cell=int(floor(t));float w=fract(t);
    float v=mix(random01(uint(cell)+seed),random01(uint(cell+1)+seed),w*w*(3.f-2.f*w));
    return 2.f*v-1.f;
}
// Finger pressure excites a pair of closely spaced modes. The rim presents
// a different nodal axis to each ear. The centre component stays coherent.
inline float2 pairMode(float turns,float drift,float width,float fraction,float split) {
    float skew=.026f*sine(.487f*drift+.63f*width);
    float2 core=float2(sine(turns-skew),sine(turns+skew));
    float2 side=float2(sine(turns+drift-.097f),sine(turns+drift+.097f));
    return core*(1.f-fraction)*position(width)+side*fraction*position(split);
}
constant float ratios[7]={2.694f,5.174f,8.259f,12.123f,16.661f,21.37f,27.731f};
constant float levels[7]={.151f,.074f,.041f,.019f,.011f,.0064f,.004f};
inline float2 bow(int frame,float f,float hold,float growth,float lean,float force,uint seed) {
    float t=float(frame)/SR;
    if(frame<0||t>hold+2.64f)return float2(0);
    float off=max(0.f,t-hold);
    float at=min(t,hold);
    float bowing=ease(-.004f,.021f,t)*ease(hold+.017f,hold-.061f,t);
    float pressure=1.f-exp(-t*22.71f);
    pressure*=.117f+.883f*ease(.0f,growth,at);
    float slip=grain(t*31.8f,seed)+.417f*grain(t*91.2f,seed+731u);
    float movement=grain(at*3.317f,seed+67u);
    float speed=.67f+.236f*sine(at*.811f+.06f)+.117f*movement+.048f*slip;
    float phrase=at/hold;
    float arc=.809f+.211f*sine(.796f*phrase-.136f);
    float excite=pressure*arc*(.897f+.167f*speed+.031f*grain(at*5.914f,seed+111u));
    float tail=exp(-off*3.71f)*ease(2.63f,2.07f,off);
    float contact=ease(.0f,.017f,t);
    float first=contact*exp(-t*9.67f);
    float vibrato=ease(.071f,.413f,t)*(.029f*sine(4.553f*t+.081f*movement)+.0097f*sine(6.13f*t));
    float grab=.037f*exp(-23.7f*t);
    float bend=(vibrato+.0083f*movement+.0028f*slip-grab)*bowing;
    float p=f*t;
    float phase=p+bend;
    float2 fundamental=pairMode(phase,.381f*t+.026f,lean,.187f,-lean-.219f);
    float2 out=excite*tail*fundamental;
    // Stick-slip produces integer partials while the bow is moving.
    float harmonic=.233f*sine(2.f*phase+.17f+.037f*speed)+.081f*sine(3.f*phase+.561f)
                  +.037f*sine(4.f*phase+.827f);
    out+=harmonic*position(lean+.121f)*(bowing*.631f+.083f)*excite*tail;
    // Independent flexural modes of the glass. Higher modes ring less long,
    // break into close doublets and catch the bow at different pressures.
    for(int i=0;i<7;i++){
        float mode=float(i);
        float ratio=ratios[i];
        float drive=.53f+.44f*speed+.13f*grain(t*(4.7f+mode),seed+137u*uint(i));
        float impulse=first*(.357f+.093f*mode);
        float swell=excite*(.07f+.971f*drive)*(.871f+.213f*sine(.717f*t+.267f*mode))*exp(-off*(4.91f+.87f*mode));
        float ring=(swell+impulse)*levels[i]*ease(2.39f,1.989f,off);
        float phi=p*ratio+bend*min(ratio,3.7f)+.17f*mode;
        float rattle=t*(.947f+.31f*mode+.19f*ratio);
        float az=.43f*sine(.533f*mode+.194f);
        out+=ring*pairMode(phi,rattle+.13f,az,.31f,-az);
    }
    // Short scrapes on the rim before stable rotation locks in.
    float friction=grain(t*6113.f,seed+314u)-grain(t*4511.f,seed+314u);
    float drag=grain(t*2123.f,seed+67u);
    float wake=grain(t*9711.f,seed+83u);
    float hiss=(.026f*first+.0067f*bowing*(1.f+.38f*speed))*contact;
    out+=hiss*(friction*position(lean)+.73f*drag*position(lean-.211f)+.381f*wake*position(.541f));
    return out*force;
}
inline float2 music(int sampleIndex) {
    int i=sampleIndex-36000;
    float2 s=bow(i,.5f*D4,1.137f,.473f,-.143f,.78f,1147u);
    s+=bow(i-54000,220.f,.321f,.16f,-.041f,.693f,5773u);
    s+=bow(i-72000,329.627557f,.897f,.291f,.056f,.931f,6334u);
    s+=bow(i-126000,349.228231f,1.764f,.463f,.167f,.894f,337u);
    s+=bow(i-216000,D4,1.281f,.378f,.013f,.919f,7257u);
    return .574f*s;
}
// The same orbit, time warp, bank, lens and camera as the picture. Return
// horizontal position of the satellite, its apparent radius and camera bank.
inline float3 orbit(float seconds) {
    float t=saturate(seconds*24.f/143.f);
    t+=.54f*t*sq(sq(t))*(1.f-t);
    float a=.29f+1.187f*t;
    float3 moon=float3(cos(a)*1.724f,.08f+.053f*cos(a),sin(a)*1.724f);
    float3 cam=float3(-.48f+.84f*t,.94f-.857f*t,3.89f-1.69f*t);
    float3 target=float3(.57f-.173f*t,-.012f+.07f*t,0.f);
    float3 z=normalize(target-cam),r=normalize(cross(z,float3(0,1,0))),v=cross(r,z);
    float3 rel=moon-cam;
    float lens=1.426f-.341f*t;
    float bank=.325f-.581f*t;
    float proj=lens/dot(rel,z);
    float x=dot(rel,r)*cos(bank)+dot(rel,v)*sin(bank);
    return float3(1.125f*proj*x,.104f*proj,bank);
}
inline float bendPath(float t,float center,float width) {
    // Integral of a sigmoid. Its slope goes smoothly from zero to one.
    return width*log(1.f+exp((t-center)/width));
}
// The displacement difference removes the steady component from the noise.
inline float shear(float phase,uint seed) {
    return grain(phase+.373f,seed)-grain(phase-.373f,seed);
}
inline float2 ice(float t,float rate,float stretch,float locus,uint seed) {
    // Randomly sized chips fail at the surface. Distant cracks only send
    // back a brief sizzle. The largest chunks have a much longer ring.
    float index=t*rate;
    int now=int(floor(index));
    float2 out=0;
    for(int n=0;n<11;n++){
        int i=now-n;
        uint h=uint(i)*371753u+seed;
        float q=(index-float(i)-.961f*random01(h))/rate;
        if(q<.0f)continue;
        float depth=random01(h+671u);
        float z=random01(h+357u);
        float bright=random01(h+511u);
        float life=stretch*(.016f+.037f*sq(depth));
        if(q>life)continue;
        float pitch=(1740.f+5011.f*sq(z))/stretch;
        float strain=.093f*(1.f-exp(-q*914.f));
        float body=.437f*sine(q*pitch+strain);
        body+=.27f*sine(q*(pitch*1.471f)-strain)*exp(-q*39.f);
        body+=.14f*sine(q*min(18131.f,pitch*2.137f)+strain)*exp(-q*71.f);
        float crack=shear(q*12373.f,h+34u)+.673f*shear(q*5317.f,h+911u);
        body+=.483f*crack*exp(-q*131.f);
        float impulse=ease(.0f,.00061f,q)*exp(-4.03f*q/life)*ease(life,.633f*life,q);
        float pan=clamp(.43f*locus+1.73f*(depth-.5f),-.91f,.91f);
        out+=position(pan)*impulse*body*(.103f+.671f*sq(bright));
    }
    return out;
}
inline float2 scrape(float t,float width,uint seed) {
    float v=t+.0031f*grain(t*9.14f,seed)+.00031f*grain(t*21.4f,seed+773u);
    float2 sound=position(width*.5f)*shear(v*714.f,seed+17u);
    sound+=position(-width*.8f)*.633f*shear(v*1711.f,seed+417u);
    sound+=position(width)*.37f*shear(v*3993.f,seed+761u);
    sound+=position(-width)*.316f*shear(v*7169.f,seed+193u);
    return sound*(.531f+.277f*grain(t*9.273f,seed+29u)+.149f*grain(v*113.f,seed+959u));
}
// Grazing illumination catches adjacent ice lanes at slightly different
// times. Each lane is a cluster of short, noisy resonances. Pitch and
// image follow its slide through the beam as the camera rolls level.
inline float2 scatter(float t,float bank) {
    float2 sum=0;
    for(int i=0;i<18;i++) {
        uint id=uint(i)*577u+6731u;
        float radius=random01(id);
        float q=t-(2.275f+1.973f*radius);
        float sparkle=bell(q,0.f,.633f+.251f*random01(id+1u));
        if(sparkle<.0002f) continue;
        float center=1231.f+2493.f*sq(radius)+23.f*random01(id+3u);
        float r=q*center-.036f*q*q*center;
        float roughness=grain(t*13.1f,id+73u)+.41f*grain(t*97.3f,id+417u);
        float image=clamp(.763f*bank+1.531f*(random01(id+17u)-.5f),-.923f,.923f);
        float w=grain(t*5.73f,id+771u);
        sum+=position(image)*sparkle*w*sine(r+roughness*.89f);
    }
    return sum;
}
inline float2 world(float raw) {
    float t=raw-.75f;
    float3 track=orbit(t);
    float near=ease(.039f,.241f,track.y);
    float drift=track.x;
    float turn=bell(t,2.915f,.517f);
    float lens=bell(t,5.296f,.191f);
    float edge=bell(t,5.744f,.436f);
    float approach=bell(t,4.844f,.911f);
    float2 direction=position(drift*.73f);
    float wake=ease(-.61f,.432f,t)*ease(7.16f,5.831f,t);
    float ambient=ease(-.41f,.361f,t)*ease(6.313f,4.811f,t);
    // Pitch drops fastest as the projected lunar disc fills the lens. The
    // upper body leads the deep mode by part of a beat and collapses first.
    float bend=bendPath(t,3.117f,.387f),fall=bendPath(t,5.087f,.326f);
    float base=97.74f*t-13.11f*bend-43.71f*fall;
    float focus=173.71f*t-21.13f*bend-86.11f*bendPath(t,4.959f,.296f);
    float rough=.041f*grain(t*13.7f,76u)+.017f*grain(t*34.3f,6617u);
    float strain=.21f*sine(t*.639f+.117f*rough)+.167f*grain(t*2.91f,913u);
    float carrier=base+strain+.091f*sine(t*2.713f);
    float pressure=(.067f+.26f*near+.15f*edge)*(1.f-.58f*lens);
    float2 deep=position(.151f*drift)*sine(carrier);
    deep+=.291f*direction*sine(2.031f*carrier+.073f*rough);
    deep+=.157f*position(-.23f*drift)*sine(3.137f*carrier+1.77f*rough);
    float2 field=.216f*direction*sine(focus+strain+rough);
    field+=.207f*position(-.611f*drift)*sine(focus*1.021f+.791f*strain+.271f*rough);
    field+=.151f*direction*sine(focus*2.393f+1.476f*strain+3.71f*rough);
    float2 color=pressure*deep+(.119f+.181f*turn+.161f*approach)*field;
    // Opposing stresses draw two modes almost into unison at the reversal.
    float tightening=bell(t,2.917f,.253f);
    float tension=bendPath(t,2.719f,.117f);
    float creakA=377.31f*t-62.f*tension+2.94f*rough+.097f*grain(t*17.f,76961u);
    float creakB=265.49f*t+49.f*tension-3.63f*rough;
    float2 ring=direction*sine(creakA)+position(-.37f)*sine(creakB);
    ring+=.361f*position(-.797f)*sine(1.739f*creakA+rough);
    ring+=.263f*position(.713f)*sine(2.917f*creakB-rough);
    color+=(.009f*turn+.013f*tightening)*ring;
    // Countless stress fractures of different sizes sweep across the rings.
    float glints=bell(t,.714f,.627f)+.814f*bell(t,2.713f,.56f)+1.371f*bell(t,4.317f,.511f);
    float bank=-2.61f*track.z;
    color+=ambient*(.013f+.054f*glints)*ice(t,151.f,1.f,bank,911u);
    color+=ambient*(.034f+.051f*turn)*ice(t,21.f,2.33f,-bank,517u);
    color+=ambient*(.013f+.049f*glints)*ice(t,299.f,.587f,-bank,95771u);
    color+=ambient*(.021f+.031f*glints+.017f*turn)*scrape(t,.813f,7637u);
    color+=ambient*.0103f*scatter(t,bank);
    // Compression just before conjunction. A cavity opens as the moon crosses centre.
    // Sound returns as the trailing limb pulls away.
    float bite=bell(t,5.296f,.087f);
    float after=bell(t,5.593f,.253f); // Trailing edge clears the vertical axis.
    float pulse=139.f*t-91.f*bendPath(t,5.313f,.064f);
    color+=position(drift*.44f)*(.034f*bite+.127f*after)*sine(pulse+.047f*rough);
    float before=bell(t,5.027f,.307f);
    float friction=(.036f*approach+.113f*before+.067f*after)*(1.f-.7f*bite);
    color+=friction*scrape(t*.451f,-.893f,7163u);
    float resonance=focus*1.51f+1.83f*strain+3.19f*rough;
    color+=(.021f*approach+.039f*before+.013f*edge)*direction*sine(resonance);
    color+=(.023f*approach+.037f*edge)*position(-.621f*drift)*sine(carrier*3.61f+1.37f*strain+2.47f*rough);
    float crunch=.027f*turn+.077f*before+.134f*after+.107f*edge;
    color+=crunch*(position(-.79f)*shear(t*193.f,717u)+position(.783f)*shear(t*367.f,113u));
    return .849f*color*wake;
}
kernel void perform(device short2 *out [[buffer(0)]],constant uint &mode [[buffer(1)]],uint index [[thread_position_in_grid]]) {
    int i=int(index);
    float t=float(index)/SR;
    float2 s;
    if(mode==0u)s=music(i);
    else if(mode==1u)s=world(t);
    else s=.632f*bow(i-960,D4,1.5f,.378f,.013f,.919f,7257u);
    float fade=ease(.0f,.004f,t)*ease(7.987f,7.633f,t);
    float2 stereo=s*fade;
    // Leave headroom for numerical differences on other GPUs. The guard
    // is transparent through the whole measured range of the three takes.
    float2 amplitude=abs(stereo);
    float2 excess=max(amplitude-.87f,0.f);
    stereo=sign(stereo)*(min(amplitude,.87f)+excess/(1.f+8.33f*excess));
    out[index]=short2(round(32767.f*stereo));
}
