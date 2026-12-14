#include "world.hpp"
namespace lantern {
M gold=M(0xe79839,BRASS),red=M(0x882426,LACQUER),wood=M(0x492337,OAK);
inline void paper(Stage& g,Pose frame,float scale,float power,int quality){
    auto pt=[&](float x,float y,float z){return frame(V(x,y,z)*scale);};
    Basis b=frame.b;
    V warm=rgb(0xff9b3b)*power;
    if(quality==0){
        g.ball(frame.p,V(.15f,.213f,.15f)*scale,M(warm,LAMP),b,6,4);
        return;
    }
    int sides=quality==2?42:10,rows=quality==2?26:7;
    auto radius=[](float v){return .109f+.049f*sinf(pi*powf(v,.74f))+.024f*v;};
    g.patch(sides,rows,M(warm,LAMP),[&](float u,float v,V& col){
        float a=tau*u;
        float r=radius(v)+.0028f*sinf(a*7+v*8)+.0022f*cosf(a*3-v*4);
        float k=1+.068f*noise(20*u,v*27)+.045f*sinf(a*9-v*15);
        col=mix(rgb(0xffc050),rgb(0xff5223),smooth(.1f,.93f,v))*(power*(.98f-.57f*v)*k);
        return pt(r*cosf(a),v*.42f-.21f,r*sinf(a));
    },true);
    V top=pt(0,.21f,0),foot=pt(0,-.21f,0);
    g.rod(top,top+b.y*.002f,.132f*scale,M(warm*.72f,LAMP),sides);
    g.ring(foot,b.y,.11f*scale,.006f*scale,M(0x9c4322,OAK),sides,5);
    if(quality==2){
        g.ring(top,b.y,.133f*scale,.0023f*scale,M(warm*.25f,LAMP),32,5);
        for(int j=0;j<8;j++){
            float a=j*tau/8;
            g.tube(12,4,M(warm*.58f,LAMP),[&](float v,float& r,V& C){
                r=.00125f*scale;
                float q=radius(v)+.0028f*sinf(a*7+v*8)+.0022f*cosf(a*3-v*4)+.0009f;
                return pt(q*cosf(a),v*.42f-.21f,q*sinf(a));
            });
        }
        g.rod(foot-b.x*.109f*scale,foot+b.x*.109f*scale,.0025f*scale,wood,6);
        g.rod(foot-b.z*.109f*scale,foot+b.z*.109f*scale,.0025f*scale,wood,6);
        g.orb(foot+b.y*.008f*scale,.013f*scale,M(V(11,4,1),LAMP));
        g.glow(foot,.069f*scale,V(.56f,.141f,.021f));
    }
    g.glow(frame.p,.35f*scale,warm*.13f);
}
inline void tower(Stage& g,V origin,float scale,int floors,uint seed){
    RNG rng(seed);
    M timber=M(0x512334,OAK),tiles=M(0x22283d,ENAMEL);
    float y=0;
    for(int f=0;f<floors;f++){
        float w=scale*(1-.09f*f),h=.82f*w;
        V p=origin+Y*y;
        g.box(p+Y*(h*.41f),{w*1.40f,h,w*1.4f},timber);
        g.box(p+Y*(h*.04f),{w*1.88f,.078f*w,w*1.88f},wood);
        for(int face=0;face<4;face++){
            Basis a=ry(face*pi/2);
            V front=p+a.z*(.711f*w);
            for(int i=-3;i<=3;i++){
                V k=front+a.x*(w*.183f*i);
                if(rng.chance(.83f)){
                    M glass(rgb(0xff913c)*rng.f(.45f,2.7f),LAMP);
                    g.panel(k+Y*(h*.45f),a.x*(w*.073f),Y*(h*.23f),glass);
                    g.panel(k+Y*(h*.45f)+a.z*.002f,a.x*(w*.073f),Y*(h*.013f),wood);
                }
            }
            for(int i=-1;i<=1;i++)
                g.box(front+a.x*(w*.77f*i)+a.z*(w*.069f)+Y*(h*.45f),{.058f*w,h,.058f*w},red,a);
            g.patch(14,5,tiles,[&](float u,float v,V& col){
                float q=u*2-1;
                float s=(1-v)*1.21f+.072f;
                float hgt=.64f+.57f*sq(v)+.29f*p4(q)*p3(1-v);
                col*=.80f+.33f*sq(cosf(u*pi*7));
                return p+a*V(q*s,hgt,s)*w;
            });
            g.tube(14,5,M(0xad743e,BRASS),[&](float u,float& r,V& col){
                float q=u*2-1;
                r=.022f*w;
                return p+a*V(q*1.284f,.636f+.29f*p4(q),1.284f)*w;
            });
            if(floors>=3)g.orb(p+a*V(1.28f,.86f,1.28f)*w,.045f*w,M(V(3,.76f,.12f),LAMP),6);
        }
        y+=w*1.01f;
    }
    V top=origin+Y*y;
    g.cone(top,top+Y*.87f*scale,.063f*scale,.005f*scale,gold,8);
    for(int i=0;i<3;i++)g.orb(top+Y*((.2f+i*.16f)*scale),(.082f-.015f*i)*scale,gold,7);
}
inline void branch(Stage& g,V a,V direction,float size,uint seed,float t,int steps){
    RNG rng(seed);
    V d=unit(direction)+V(.017f*sinf(t*6+seed),.012f*sinf(t*9+seed),0);
    V b=a+d*size;
    g.cone(a,b,.042f*size,.028f*size,M(0x20182d,OAK),8,false);
    if(steps){
        V side=unit(cross(d,Z),X);
        branch(g,b,d+side*rng.f(-.28f,.26f),size*.77f,seed*3+1,t,steps-1);
        branch(g,mix(a,b,.55f),side*rng.s()+d*.21f+Y*.19f+Z*.28f,size*.60f,seed*3+2,t,steps-1);
        if(steps>1)branch(g,mix(a,b,.87f),d*.71f-side*.61f+Z*.13f,size*.65f,seed*3+3,t,steps-1);
    }
    if(steps<2)for(int j=0;j<9;j++){
        V p=mix(a,b,rng.f())+V(rng.s(),rng.s(),rng.s())*.052f;
        float scale=rng.f(.62f,1.2f);
        Basis f=rx(rng.s()*.9f)*ry(rng.s()*1.2f);
        V tint=mix(rgb(0xb34e65),rgb(0xffd1b8),rng.f());
        for(int k=0;k<5;k++){
            float s=k*tau/5;
            V v=f*xy(s,.019f*scale),side=f*xy(s+pi*.5f,.0115f*scale);
            g.quad(p,p+v*.62f+side,p+v*1.5f+f.z*.008f,p+v*.62f-side,M(tint,LEAF));
        }
    }
}
// The two hands have different tasks. The guide follows the paper with
// the finger pads. The bearer supports the wooden hoop, palm turned up.
// All bones are posed relative to the wrist, even after leaving the lamp.
struct Gesture {
    Stage& g;
    const Rig& rig;
    const Costume& c;
    bool guide;
    int index;
    float sign,t;
    V wrist,tip,side,in,fore;
    Gesture(Stage& stage,const Rig& body,const Costume& suit,int i)
       :g(stage),rig(body),c(suit),guide(i==0),index(i),sign(i?1:-1),t(g.time){
        Palm hand=rig.hand[i];
        wrist=hand.wrist;
        tip=unit(hand.dir);
        side=unit(cross(tip,hand.n))*sign;
        in=cross(side,tip)*sign;
        fore=unit(wrist-rig.elbow(i,c.shoulder));
    }
    V at(float s,float d,float n)const{return wrist+side*s+tip*d+in*n;}
    void palm()const{
        M skin=c.skin;
        g.rod(wrist-fore*.079f,wrist-fore*.042f,.063f,c.inner,23);
        g.ring(wrist-fore*.044f,fore,.063f,.0041f,c.lapel,23);
        g.rod(wrist-fore*.044f,wrist-fore*.041f,.052f,c.belt*.49f,20);
        // A rectangular oval through the wrist flattens under the knuckles.
        // Give the thumb mound and the ulnar heel their own contours.
        g.patch(82,63,skin,[&](float u,float v,V& color){
            float a=tau*u;
            auto square=[](float q){return copysignf(powf(abs(q),.733f),q);};
            float x=square(cosf(a)),z=square(sinf(a));
            float peaks=.5f+.5f*cosf(pi*(4.131f*x-1.031f));
            float h=.098f-.012f*smooth(-.032f,-.94f,x)-.006f*smooth(.24f,.916f,x);
            h+=.0031f*peaks-.006f*smooth(.877f,1,abs(x));
            float d=mix(-.062f,h,v);
            float rotate=smooth(-.031f,.036f,d);
            V axis=unit(mix(fore,tip,rotate));
            V s=unit(reject(side,axis),side),n=cross(s,axis)*sign;
            V center=mix(wrist+fore*d,wrist+tip*d,rotate);
            float w=.0266f+.008f*smooth(.012f,-.06f,d)+.0164f*smooth(-.008f,.059f,d)-.005f*smooth(.084f,.105f,d);
            float thick=.0204f+.0071f*smooth(.028f,-.02f,d)+.0059f*smooth(.002f,-.058f,d)+.0027f*arch(.001f,.064f,d)-.008f*smooth(.047f,.099f,d);
            float heel=arch(.013f,.076f,d);
            float knuckle=smooth(.061f,.093f,d)*peaks;
            float pad=smooth(-.26f,.87f,x)*arch(.001f,.077f,d);
            float trough=arch(.033f,.086f,d)*sq(1-abs(x));
            float shift=(guide?.0101f:.0058f)*pad+.0022f*heel;
            float thumbLine=expf(-sq((x-.045f-.59f*sq((d-.026f)/.046f))/.142f))*arch(.018f,.073f,d);
            float palmLine=expf(-sq((d-.073f+.006f*sq(x+.21f))/.0021f))*arch(-.98f,.82f,x);
            float curve=(thumbLine+.67f*palmLine)*smooth(.04f,.29f,z);
            float front=thick*z+.0097f*pad-.0064f*trough*max(0.f,z)-.0021f*knuckle*max(0.f,-z);
            float ridge=arch(.013f,.088f,d)*smooth(.0f,-.6f,z)*peaks;
            front-=.0014f*ridge+.0011f*curve;
            float end=.0031f*(1-z*z)*smooth(h-.019f,h,d);
            color*=.972f+.089f*knuckle-.083f*trough-.12f*curve+.049f*ridge;
            return center+s*(w*x+shift)+n*front+axis*end;
        },true);
        g.ball(at(.026f,.04f,.0061f),{.0197f,.032f,.0156f},skin,{side,tip,in},26);
        g.ball(at(-.021f,.047f,.004f),{.014f,.031f,.0136f},skin,{side,tip,in},22);
    }
    // A rounded hinge replaces the sharp corner at each joint while
    // keeping the lengths of all three phalanges fixed throughout the shot.
    static float hinge(float x,float w){
        if(x<=-w)return 0;
        if(x>=w)return x;
        return sq(w+x)/(4*w);
    }
    void digit(V p,V a,V b,V d,float length,float radius,V flank,bool thumb=false)const{
        float l0=length*(thumb?.405f:.461f),l1=length*(thumb?.708f:.744f);
        auto curve=[&](float s){
            return p+a*s+(b-a)*hinge(s-l0,.0054f)+(d-b)*hinge(s-l1,.0048f);
        };
        V end=curve(length);
        M skin=c.skin;
        g.tube(31,13,skin,[&](float u,float& r,V& color){
            float s=u*length;
            float k=expf(-sq((s-l0)/.0047f))+.77f*expf(-sq((s-l1)/.0036f));
            float padding=.051f*arch(.817f,1,u)+.077f*arch(.102f,.344f,u);
            float base=thumb?.272f:.069f;
            r=radius*(1.025f-.324f*u+.081f*k+padding+base*(1-smooth(.047f,.56f,u)));
            color*=1-.081f*k+.057f*arch(.73f,1,u);
            return curve(s);
        },flank);
        g.orb(p,radius*(thumb?1.116f:1.039f),skin,14);
        g.orb(end,radius*.706f,skin,14);
        V dorsal=unit(reject(thumb?side*.69f-in*.59f:-in,d));
        V left=unit(cross(d,dorsal));
        g.ball(end-d*(.37f*radius)+dorsal*(radius*.669f),{.464f*radius,.634f*radius,.134f*radius},skin.tint({1.21f,1.377f,1.491f}),{left,d,dorsal},12);
    }
    void finger(int j)const{
        constexpr float mcp[]={.092f,.096f,.092f,.083f};
        constexpr float length[]={.061f,.068f,.062f,.050f};
        constexpr float radius[]={.00922f,.00961f,.00891f,.00808f};
        // Initial abduction and pitch put the pads on two different radii.
        constexpr float upperFan[]={.149f,.059f,-.101f,-.33f};
        constexpr float lowerFan[]={.143f,.046f,-.066f,-.145f};
        constexpr float upperPitch[]={.426f,.191f,.054f,-.031f};
        constexpr float lowerPitch[]={-.06f,.081f,.302f,.478f};
        constexpr float openFan[]={.196f,.034f,-.073f,-.206f};
        constexpr float closedFan[]={.077f,.016f,-.041f,-.114f};
        constexpr float proximal[]={.091f,.166f,.236f,.331f};
        constexpr float middle[]={.376f,.523f,.671f,.734f};
        constexpr float distal[]={.209f,.252f,.323f,.394f};
        float x=(1.5f-j)*.0194f;
        V start=at(x,mcp[j],.0014f*abs(1.15f-j));
        float letGo=guide?.533f:.511f;
        float lag=.009f*(3-j);
        float reach=smooth(letGo,letGo+.089f,t+lag*.5f);
        float relax=smooth(letGo+.041f,letGo+.218f,t+lag);
        float settle=smooth(.768f,.982f,t+lag);
        float abduction=mix(guide?upperFan[j]:lowerFan[j],openFan[j],reach);
        abduction=mix(abduction,closedFan[j],relax);
        float holdM=guide?.153f+.034f*j:.249f+.056f*j;
        float holdD=guide?.085f+.017f*j:.115f+.047f*j;
        float bend=atan2f(.283f*sinf(holdM)+.256f*sinf(holdM+holdD),.461f+.283f*cosf(holdM)+.256f*cosf(holdM+holdD));
        float base=(guide?upperPitch[j]:lowerPitch[j])-bend;
        float p=mix(base,-.074f+.064f*j,reach);
        float q=mix(holdM,.131f+.047f*j,reach);
        float f=mix(holdD,.094f+.04f*j,reach);
        p=mix(p,proximal[j],relax)-.061f*settle;
        q=mix(q,middle[j],relax)-.103f*settle;
        f=mix(f,distal[j],relax)-.046f*settle;
        V forward=tip*cosf(abduction)+side*sinf(abduction);
        auto direction=[&](float a){return forward*cosf(a)+in*sinf(a);};
        V first=direction(p);
        g.ball(start-first*.001f,{radius[j]*1.082f,.014f,radius[j]*1.051f},c.skin,upframe(first,side),16);
        digit(start,first,direction(p+q),direction(p+q+f),length[j],radius[j],side);
    }
    void thumb()const{
        float release=smooth(guide?.52f:.49f,guide?.697f:.617f,t);
        float rest=smooth(.601f,.884f,t);
        V base=at(guide?.028f:.023f,.023f,guide?.0005f:.004f);
        V raised=at(guide?.059f:.046f,.051f,guide?.009f:.014f);
        V saddle=guide?at(.054f,.051f,.004f):at(.047f,.052f,.016f);
        g.spindle(at(.008f,.008f,.003f),raised,.018f,.016f,c.skin,in,17);
        V fst=unit(saddle-base);
        V second=unit(guide?side*.718f+tip*.669f+in*.225f:side*.867f+tip*.421f+in*.213f);
        V last=unit(guide?side*.296f+tip*.868f+in*.321f:side*.181f+tip*.94f-in*.103f);
        second=unit(mix(second,side*.713f+tip*.613f+in*.279f,release));
        last=unit(mix(last,side*.184f+tip*.823f+in*.436f,release));
        second=unit(mix(second,side*.638f+tip*.541f+in*.411f,rest));
        last=unit(mix(last,-side*.193f+tip*.911f+in*.443f,rest));
        digit(base,fst,second,last,.085f,.01243f,in,true);
        V joint=base+fst*.035f;
        // Curved web joining thumb and index. Its hollow edge is exposed
        // when the lower wrist turns palm-up.
        g.patch(19,14,c.skin,[&](float u,float v,V& col){
            V a=at(.031f,.036f,.001f);
            V b=at(.027f,.092f,.002f);
            V edge=bez(b,at(.033f,.056f,.002f),joint+second*.015f,u);
            float w=sin(pi*v)*sin(pi*u);
            return mix(a,edge,v)+in*(.004f+.0061f*w);
        });
    }
    void build()const{palm();thumb();for(int j=0;j<4;j++)finger(j);}
};
void film(Stage& g){
    float t=g.time;
    float rise=smooth(.06f,.56f,t),release=smooth(.50f,.87f,t),floatOff=sq(clamp((t-.49f)/.51f));
    V lantern=V(-.437f-.109f*rise-.44f*floatOff,1.448f+.461f*rise+.87f*floatOff,-.114f-.025f*rise-.58f*floatOff);
    float tilt=.035f*sinf(t*9)+.075f*floatOff;
    Pose frame{lantern,rz(tilt)*ry(.21f*t)};
    g.cam.eye=V(-2.17f+.653f*t,1.351f+.267f*t,3.187f-.151f*t);
    g.cam.look=V(-.435f-.064f*t,1.23f+.226f*rise+.665f*floatOff,-.17f-.25f*t);
    g.cam.fov=31.5f-1.8f*sin(t*pi);g.cam.set(g.w,g.h);
    auto& l=g.light;
    l.sun=norm({-.69f,.36f,-.91f});l.key={.82f,.39f,.39f};
    l.sky={.24f,.25f,.59f};l.bounce={.23f,.075f,.098f};l.rim={.86f,.39f,.4f};
    l.fog=.051f;l.fogstart=3.2f;l.haze={.167f,.068f,.153f};l.zglow={.35f,.082f,.018f};
    l.exposure=1.01f;l.bloom=.31f;l.saturation=1.06f;l.focus=3.7f;l.aperture=10;l.ao=.85f;
    l.center=V(-.2f,1.29f,0);
    g.backdrop=[t](V d,float u,float v){
        V dusk=atmosphere(d,rgb(0xcb7267)*.52f,rgb(0x071741)*.37f,norm({-.8f,.06f,-1}),V(1,.14f,.04f),.31f,.24f,.23f*t,.94f,0);
        float q=noise(d.x*9+t*.18f,48*d.y+5);
        return dusk*(.77f+.25f*q)+V(.1f,.012f,.074f)*sinf(pi*clamp(d.y*2.6f));
    };
    hills(g,{0,-2.3f,-56},151,5,13,rgb(0x453353)*1.38f,rgb(0xfd7463)*.52f,871,.7f,340);
    hills(g,{0,-2.5f,-37},110,6,8,rgb(0x31274b)*.81f,rgb(0xd66369)*.5f,452,.8f,310);
    hills(g,{0,-3.4f,-21},73,5,5,rgb(0x23223f)*.8f,rgb(0x9f4671)*.56f,39,.85f,242);

    RNG rng(23817);
    for(int j=0;j<320;j++){
        V p(rng.f(-13,21),rng.f(-5.1f,-2.3f),rng.f(-26,-6));
        float w=rng.f(.34f,1.2f);
        g.box(p,{w,2.2f,w},M(0x282236,OAK));
        g.box(p+Y*1.17f,{w*1.31f,.16f,w*1.31f},M(0x172236,ENAMEL),ry(rng.s()*.2f));
        for(int i=-1;i<=1;i++){
            V q=p+V(i*w*.27f,.81f,w*.52f);
            g.panel(q,X*(.07f*w),Y*.12f,M(rgb(0xff9746)*rng.f(.12f,3.f),LAMP));
        }
    }
    tower(g,V(-.85f,-3.8f,-9),1.22f,6,81);
    tower(g,V(8.5f,-3.2f,-12),1.15f,5,77);
    tower(g,V(4.27f,-3.74f,-5.98f),.99f,3,19);
    tower(g,V(1.8f,-3.99f,-18.2f),1.41f,6,77);
    for(int i=0;i<875;i++){
        float z=rng.f(-31,-4);
        V p(rng.f(-19,31),rng.f(-4,9.4f),z);
        float speed=rng.f(.55f,1.62f);
        p+=V(-.32f*t+.09f*sinf(i+4*t),t*speed,-t*.18f);
        float k=rng.f(.23f,.85f);
        float intensity=rng.f(1.56f,5.03f);
        if(g.visible(p,.45f))paper(g,{p,rz(.18f*sin(i+4*t))},k,intensity,z<-11?0:1);
    }
    for(int j=0;j<200;j++){
        V p(rng.f(-5,8),rng.f(-2.9f,4.6f)+t*rng.f(.15f,.71f),rng.f(-7,.6f));
        g.glow(p,rng.f(.004f,.025f),V(4.1f,1.1f,.2f)*sq(sin(t*6+j)));
    }
    // Curved lacquered parapet, bronze caps and finials.
    auto floor=[](float x){return -.063f*x*x;};
    for(int i=-19;i<=19;i++){
        float x=.206f*i;
        g.box({x,floor(x)-.032f,0},{.204f,.061f,1.5f},wood*rng.f(.77f,1.29f),rz(-.126f*x));
    }
    for(float z:{-.72f,.85f}){
        if(z>.8f) continue;
        for(int k=0;k<3;k++){
            g.tube(36,k==2?11:10,k==2?red:red*.57f,[&](float u,float& r,V& col){
                float x=8*u-4; r=k==2?.053f:.034f;
                return V(x,floor(x)+.09f+.275f*k,z);
            });
        }
        for(int i=-10;i<=10;i++){
            float x=i*.34f+.144f;
            Pose p{{x,floor(x),z},{}};
            if(i%5==3||i%5==-3){
                g.box(p(0,.40f,0),{.143f,.84f,.145f},red);
                g.box(p(0,.79f,0),{.171f,.084f,.17f},gold);
                g.cone(p(0,.83f,0),p(0,.9f,0),.101f,.045f,gold,12);
                g.orb(p(0,.932f,0),.065f,gold);
            }else{
                g.box(p(0,.317f,0),{.059f,.644f,.069f},red);
                g.box(p(0,.519f,0),{.091f,.041f,.086f},gold);
            }
        }
    }
    branch(g,V(-3.72f,2.68f,.54f),V(.96f,-.28f,.2f),.78f,27,t,4);
    branch(g,V(1.80f,2.81f,.16f),V(-.95f,-.32f,.3f),.54f,31,t,4);
    for(int i=0;i<92;i++){
        V p=V(rng.f(-2.78f,2.23f),rng.f(.31f,3.73f),rng.f(-1.58f,1.8f));
        p+=V(t*1.23f+.13f*sinf(t*9+i),-t*rng.f(.62f,1.7f),.13f*sinf(7*t+i));
        g.ball(p,V(.017f,.007f,.003f)*rng.f(.55f,1.43f),M(0xffbac2,LEAF),ry(i+7*t)*rz(t*9+i),7);
    }
    paper(g,frame,1,2.48f+.082f*sinf(t*31),2);
    g.lamp(lantern,V(.19f,.057f,.016f),.274f);
    g.lamp({1.26f,1.94f,.44f},V(.26f,.083f,.048f),.46f);

    Costume c;
    c.hairdo=BUN;c.dress=KIMONO;c.build=.98f;c.shoulder=.17f;c.legs=false;
    c.skin=M(0xdd895d,SKIN);c.cloth=M(0x932135,BROCADE);c.lapel=M(0xffb437,STRIPE);c.belt=M(0x273559,SILK);c.hair=M(0x201426,HAIR);c.inner=M(0xfad192,SILK);
    Rig r; r.root={{.052f+.039f*release,.907f+.03f*rise,0},ry(1.398f-.036f*rise)};
    r.chest=rx(-.077f+.109f*rise+.039f*release)*ry(.06f);
    r.lunge={0,-.007f,-.092f+.067f*release};
    r.head=ry(.088f+.096f*rise)*rx(-.22f+.47f*rise+.35f*floatOff+.044f*sin(7*t));
    r.blink=arch(.16f,.194f,t)+arch(.644f,.67f,t);
    Pose held{V(-.437f-.109f*rise,1.448f+.461f*rise,-.114f-.025f*rise),frame.b};
    float r0=smooth(.497f,.913f,t),r1=smooth(.512f,.807f,t);
    V near=held(.084f,-.173f,.177f);
    V far=held(.074f,-.294f,-.083f);
    float turn=smooth(.513f,.712f,t),open=smooth(.532f,.841f,t);
    r.hand[0]={mix(near,V(-.407f,1.369f,.172f),r0),
                mix(unit(held.b*V(-.191f,.981f,-.012f)),unit(V(-.671f,.724f,.233f)),open),
                mix(held.b*V(.003f,-.014f,-.991f),V(-.427f,.13f,-.893f),open)};
    r.hand[1]={mix(far,V(-.382f,1.141f,-.418f),r1)-X*(.051f*arch(.512f,.807f,t)),
                mix(unit(held.b*V(-.981f,.413f,.058f)),unit(V(-.946f,.28f,-.16f)),turn),
                mix(held.b*V(.348f,.786f,.619f),V(.031f,.341f,.938f),turn)};
    r.elbowhint={V(-.626f,-1.21f,.513f),V(.192f,-1.32f,-.321f)};
    c.showHand=false;
    Tailor actor(g);actor.actor(r,c);actor.skirt(r,c,.26f,1.021f,.2f,.39f,-.14f);
    Gesture(g,r,c,0).build();Gesture(g,r,c,1).build();
    // Long embroidered streamers tied into the knot.
    Pose p=r.skull();
    clothStrip(g,p(.037f,.115f,.132f),V(.41f,-.29f,.19f),Y,.042f,c.cloth,c.lapel,t,.86f,.41f);
    clothStrip(g,p(.016f,.098f,.136f),V(.374f,-.366f,.15f),Y,.029f,c.belt,c.lapel,t+.1f,.71f,.32f);
}
}
