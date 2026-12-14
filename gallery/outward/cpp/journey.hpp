#pragma once
#include "stage.hpp"

constexpr V port(-.107f,.324f,-.247f);
constexpr float hole=.101f;
constexpr float cardWidth=.181f,cardDepth=.102f;
const M gilt(0xd69438,BRASS),brightGold(0xf8ba4b,BRASS),bronze(0x784322,BRASS),
        navy(0x183046,LACQUER),smoke(0x152333,STEEL),board(0x683525,TEAK),
        cream(0xffedce,PAPER),coral(0xcf2435,PAPER),ink(0x134567,PAPER);
inline V warm(float t){return V(1,.46f,.146f)*t;}
inline V shine(float t){return V(1,.703f,.36f)*t;}
inline float gauss(float a){return expf(-a*a);}
inline Camera camera(float f,int w,int h){
    Camera c;
    float m=smooth(22,57,f),b=smooth(55,156,f);
    float x=port.x+.155f*m-.144f*b;
    float y=port.y-.076f*smooth(24,55,f)-.129f*b;
    float z=-.136f+.469f*(smooth(-10,54,f)-smooth(-10,54,0))+.099f*smooth(24,162,f);
    float off=.015f*pulse(38,57,65,93,f);
    float height=.013f+.081f*smooth(58,95,f);
    float q=smooth(24,55,f);
    float tilt=atan2f(y-height,sqrtf(sq(x-off)+sq(z-.052f)))*q;
    float pan=atan2f(x-off,max(.15f,z-.052f))*q;
    c.eye={x,y,z};
    c.look=c.eye-V(sinf(pan)*cosf(tilt),sinf(tilt),cosf(pan)*cosf(tilt));
    c.near=.0035f;c.fov=47-11*smooth(15,52,f)-2.3f*b;
    c.set(w,h);
    return c;
}

struct Track{
    float x=.5f,y=.5f,s=1;
    explicit Track(int f){
        if(f<15)return;
        Camera c=camera(f,1600,900);
        V mid=c.project(port);
        x=mid.x/1600;y=mid.y/900;
        float right=0,bottom=-10,top=1;
        for(int j=0;j<128;j++){
            V a=c.project(port+xy(j*tau/128,hole));
            right=max(right,abs(a.x/1600-x));
            top=min(top,a.y/900);
            bottom=max(bottom,a.y/900);
        }
        float extent=max(2*right,bottom-top)+.017f;
        float scale=mix(1.f,min(1.f,extent),smooth(14,23,f));
        s=f<=28?scale:min(scale,.684f-.00175f*(f-28));
        if(f>=24){
            x=mid.x/1600;
            y=max((bottom+top)*.5f,bottom-.5f*s+.007f);
        }
    }
};

struct Flight{
    Pose deck;
    float scale=1,flap=0,release=0,contact=0;
    explicit Flight(float f){
        float w=smooth(24,47,f),drift=smooth(46,55,f);
        float x=port.x+.123f*w-.016f*drift;
        float y=port.y-.3225f*smooth(24,54,f);
        float z=.052f-.49f*sq(max(0.f,(50-f)/30));
        float bounce=.0019f*sq(arch(53,58,f));
        float tilt=pi*.5f*(1-smooth(24,42,f))+.145f*arch(38,53,f);
        float roll=.38f*arch(24,37,f)-.293f*arch(37,54,f);
        float pan=-.28f*arch(24,45,f)+.133f*smooth(33,54,f);
        scale=.710f+.290f*smooth(24,32,f);
        float touch=arch(49,54,f);
        V centre={x,y+bounce+.0055f*touch,z};
        deck={centre,rz(roll)*ry(pan)*rx(tilt)};
        deck.p.y+=.0085f*scale*(1-smooth(24,34,f));
        // The leading corner reaches the wood first. From here the stock
        // pivots about that corner, giving the trailing edge a soft bounce.
        if(f<54){
            float bend=.0064f*arch(24,53,f)*sinf(.42f*f+.2f);
            float lowest=0;
            for(float u:{-.5f,.5f})for(float v:{-.5f,.5f}){
                V corner=deck(V(u*cardWidth,bend-.0015f,v*cardDepth)*scale);
                lowest=min(lowest,corner.y);
            }
            deck.p.y-=lowest;
        }
        contact=pulse(56,61,62,66,f);
        release=smooth(64,80,f);
        flap=2.79f*release+.257f*arch(73,85,f)-.101f*arch(85,98,f);
    }
    V hingePoint(V a)const{
        V anchor(0,.00182f,-cardDepth*.5f);
        return anchor+rx(-flap)*(a-anchor);
    }
};

struct Shot{
    Stage& g;
    float f;
    Flight letter;
    Pose island;
    V beacon;
    float answer;
    Shot(Stage& scene,float frame):g(scene),f(frame),letter(frame),
        island{V(0,.0029f,.052f),ry(.133f)},beacon(island(0,.091f,0)),answer(smooth(84,94,f)){}
    void optics(){
        g.cam=camera(f,g.w,g.h);
        auto& l=g.light;
        l.sun=norm({-.62f,.787f,.236f});l.key=V(1.33f,.826f,.629f)*(1-.27f*smooth(69,97,f));
        l.sky={.132f,.214f,.321f};l.bounce={.108f,.066f,.065f};
        l.rim={.186f,.335f,.523f};
        l.shadowSpan=.635f;l.shadowBias=.000048f;l.penumbra=1.45f;l.shadowStrength=.928f;
        l.center=mix(port,V(0,.026f,.056f),smooth(25,47,f));
        l.shadowResolution=g.w<1024?896:g.w<2400?1344:2016;
        l.fog=.179f;l.fogstart=.34f;l.haze={.023f,.049f,.098f};
        l.bloom=.167f;l.exposure=.705f;l.saturation=1.028f;l.grain=1.04f;
        l.vignette=.567f;l.ao=.86f;
        V mark=f<24?port:mix(letter.deck.p,beacon,smooth(63,93,f));
        l.focus=g.cam.depth(mark);l.aperture=1.85f*smooth(22,32,f)+.47f*smooth(59,92,f);
        g.lamp(port+Z*.067f,V(.0034f,.0081f,.0262f),.111f);
        g.lamp({.118f,.16f,-.048f},V(.001f,.0038f,.0094f),.107f);
        g.backdrop=[time=f](V d,float u,float v){
            float haze=smooth(-.28f,.15f,d.y);
            float fleck=noise(d.x*286+time*.091f,d.y*671);
            float wave=gauss((d.y-.117f-.009f*sinf(12*d.x))/ .039f)*sq(fleck);
            return mix(V(.006f,.012f,.045f),V(.043f,.086f,.252f),haze)+V(.227f,.317f,.528f)*wave;
        };
    }
    void cabin();
    void desk();
    void hand();
    void envelope();
    void popUp();
    void light();
    void perform(){
        optics();cabin();
        if(f>=23)desk();
        if(f>=24)envelope();
        if(f>=39)hand();
        if(f>=65)popUp();
        light();
    }
};
