#include "world.hpp"
namespace forge {
M iron=M(0x303038,STEEL),steel=M(0xa8abb1,STEEL),copper=M(0xac5d2d,BRASS),leather=M(0x482317,LEATHER),soot=M(0x201b20,STONE),beam=M(0x493035,OAK);
void shop(Stage& g,float t){
    RNG rng(1718);
    g.panel({0,0,-1},X*5,Z*5,soot);
    g.panel({0,2.01f,-3.91f},X*5,Y*2.03f,soot);
    for(int i=0;i<12;i++){
        V p(.517f+i*.212f,1.906f,-3.44f);
        g.panel(p,X*.098f,Y*.636f,M(V(.138f,.23f,.28f)*rng.f(.55f,1.47f),LAMP));
        g.rod(p-Y*.67f+X*.091f,p+Y*.66f+X*.091f,.014f,iron);
        g.box(p+Z*.025f,{.24f,.027f,.023f},iron);
    }
    for(int i=0;i<14;i++)for(int j=0;j<25;j++){
        float x=(j-12+.5f*(i%2))*.36f;
        if(i>=7&&j>=7&&j<=11)continue;
        g.box({x,.09f+.19f*i,-3.65f+rng.s()*.014f},{.352f,.181f,.18f},soot*rng.f(.76f,2.61f));
    }
    for(int i=0;i<6;i++)for(int j=0;j<5;j++){
        V p={-1.75f+i*.306f,1.44f+j*.256f,-3.72f};
        g.panel(p,X*.145f,Y*.119f,M(V(.21f,.56f,.64f)*rng.f(.42f,1.42f),LAMP));
    }
    g.box({-1.073f,1.29f,-3.418f},{2.11f,.108f,.421f},beam);
    for(int i=-3;i<=3;i++){
        g.rod({i*1.21f,-.4f,-3.32f},{i*1.21f,4,-3.32f},.11f,beam,9);
        g.box({i*1.21f,2.431f,-2.395f},{.147f,.19f,2.24f},beam);
    }
    g.box({0,2.51f,-1.29f},{9,.169f,.19f},beam);
    for(int i=0;i<14;i++){
        float x=1.394f+i*.116f;
        float y=rng.f(1.39f,2.23f);
        g.rod({x,.19f,-2.22f},{x-.31f,y,-2.31f},.024f,iron,8);
    }
    // Kneeling brick arch around a white-hot bank of coals.
    V furnace(-1.274f,.85f,-1.721f);
    for(int side:{-1,1})for(int j=0;j<7;j++){
        V p=furnace+V(.626f*side,.48f-j*.19f,0);
        g.box(p,{.281f,.182f,.76f},M(0x522829,STONE)*rng.f(.67f,1.13f));
    }
    for(int i=0;i<14;i++){
        float a=(i+.5f)*pi/14;
        V p=furnace+Y*.49f+xy(a,.613f);
        g.box(p,{.293f,.137f,.78f},M(0x70342b,STONE)*rng.f(.76f,1.48f),rz(a));
    }
    g.box(furnace-Y*.33f,{1.52f,1.f,1.12f},soot);
    for(int i=0;i<4;i++)g.box(furnace+V(0,-.13f-.183f*i,.56f),{1.483f,.165f,.051f},M(0x442429,STONE));
    g.box(furnace+V(0,.503f,-.31f),{1.31f,1.216f,.143f},M(0x411313,MATTE));
    g.box(furnace+Y*1.49f,{1.05f,.91f,.57f},soot);
    for(int i=0;i<178;i++){
        float k=sin(27*t+i+2*sin(14*t+i));
        float h=rng.f(.035f,.42f)*(.81f+.19f*k);
        V p=furnace+V(rng.s()*.416f,.182f+h*.5f,rng.s()*.178f);
        V fire=mix(V(3,.14f,.008f),V(6,1.74f,.081f),rng.f());
        g.tube(8,6,M(fire,FIRE),[&](float v,float& radius,V& col){
            radius=(.051f+.013f*sin(7*v))*p3(1-v*.91f);col*=1.18f-.91f*sq(v);
            return p+Y*((1.31f*v-.61f)*h)+X*(.048f*v*sinf(9*v+13*t+i));
        });
        g.glow(p,.117f+rng.f()*.124f,fire*.041f);
    }
    g.glow(furnace+Y*.41f+Z*.3f,.61f,V(.69f,.08f,.009f));
    for(int side:{-1,1})for(int k=0;k<3;k++){
        float x=(1.28f+.32f*k)*side;
        V p(x,2.42f,-.76f-.31f*k);
        for(int i=0;i<19-4*k;i++){
            V q=p-Y*(i*.076f)+X*(sin(5*t+k)*i*.0008f);
            g.ring(q,i%2?Z:X,.041f,.008f,iron,14,5);
        }
    }
    g.box({1.53f,.77f,-1.03f},{1.54f,.12f,.68f},beam);
    for(float x:{.838f,2.201f})for(float z:{-.771f,-1.31f}){
        g.box({x,.363f,z},{.084f,.748f,.088f},beam);
        g.box({x,.636f,z},{.114f,.065f,.111f},iron);
    }
    g.box({1.52f,.264f,-1.017f},{1.483f,.088f,.58f},beam);
    for(int i=0;i<8;i++){
        V a(1.02f+.13f*i,.86f,-1.14f+.08f*rng.s());
        g.rod(a,a+Z*.58f,.019f,steel,8);
        g.box(a,{.09f,.07f,.084f},iron);
    }
    for(int i=0;i<524;i++){
        V p(rng.f(-2,2),frac(rng.f()+t*rng.f(.18f,.56f))*2.73f,rng.f(-2.11f,.031f));
        g.glow(p,rng.f(.002f,.009f),V(1.34f,.31f,.017f)*sq(sin(14*t+i)));
    }
}
void tool(Stage& g,V grip,float swing){
    Pose p{grip,rz(swing)};
    g.rod(p(-.149f,0,0),p(.395f,0,0),.022f,M(0x92522e,OAK),14);
    for(int i=0;i<11;i++)g.rod(p(-.14f+.017f*i,0,0),p(-.126f+.017f*i,0,0),.0251f,leather,10);
    g.box(p(.351f,.009f,0),{.106f,.138f,.105f},iron,p.b);
    g.box(p(.351f,-.082f,0),{.118f,.058f,.121f},steel,p.b);
    g.cone(p(.351f,.071f,0),p(.351f,.132f,0),.056f,.037f,steel,10);
    g.orb(p(.351f,.127f,0),.037f,iron,12);
    for(int s:{-1,1})g.orb(p(.351f,0,.055f*s),.016f,copper,9);
}
void impact(Stage& g,float t,float start,uint seed,V centre){
    if(t<start)return;
    RNG rng(seed);
    for(int i=0;i<834;i++){
        float age=(t-start)*3.01f-.045f*rng.f();
        float lifetime=rng.f(.212f,1.11f);
        if(age<0||age>lifetime){rng.n+=10;continue;}
        float speed=rng.f(1.07f,4.71f);
        float angle=rng.f(0,tau);
        V velocity=polar(angle,speed)+Y*rng.f(.19f,3.51f);
        if(i<116)velocity.y*=1.56f;
        V a=centre+V(rng.s()*.073f,rng.f()*.027f,rng.s()*.04f);
        V distance=velocity*((1-expf(-1.62f*age))*.615f)-Y*sq(age)*4.09f;
        V p=a+distance;
        V v=velocity*expf(-1.62f*age)-Y*(8.18f*age);
        float fade=1-age/lifetime;
        float radius=rng.f(.0012f,.0064f)*(.68f+.32f*fade);
        float trail=rng.f(.005f,.019f);
        V c=mix(V(2.87f,.075f,.002f),V(9.1f,2.54f,.26f),p3(fade))*(.41f+.6f*rng.f());
        g.glow(p,radius,c,.61f,-v*trail);
        g.glow(p,radius*3.71f,c*.039f,.92f,-v*trail);
        rng.n++;
    }
    for(int i=0;i<29;i++){
        float age=t-start;
        if(age>.32f)break;
        float q=age/.32f;
        V p=centre+Y*q*(.27f+.77f*rnd(i))+X*(q*rs(i+12)*.41f)+Z*.11f;
        g.mist(p,.021f+.26f*q,V(.26f,.097f,.036f),.12f*arch(0,1,q));
    }
}
void film(Stage& g){
    float t=g.time;
    const float blow1=46.f/143,blow2=103.f/143;
    float first=.13f+.87f*smooth(0,.20f,t);
    float lift=first*(1-p3(clamp((t-.207f)/(blow1-.207f))));
    lift+=smooth(blow1,.601f,t)*(1-p3(clamp((t-.601f)/(blow2-.601f))));
    lift+=.21f*smooth(blow2,.838f,t)*(1-.55f*smooth(.855f,1,t));
    auto flash=[&](float s){return t>=s?expf(-57*(t-s)):0;};
    float flare=flash(blow1)+flash(blow2);
    float shudder=flare*sinf(157*t);
    g.cam.eye=V(-.75f+1.06f*t,1.161f+.138f*sin(pi*t)+.013f*shudder,1.861f-.146f*t);
    g.cam.look=V(-.032f,1.241f+.224f*lift+.009f*shudder,0);
    g.cam.fov=43.6f;g.cam.roll=.017f*sin(5*t);g.cam.set(g.w,g.h);
    auto& l=g.light;
    l.sun=norm(V(-.34f,.71f,-1));l.key=V(.31f,.67f,.88f);
    l.sky={.063f,.104f,.16f};l.bounce={.082f,.042f,.024f};l.rim={.124f,.193f,.234f};
    l.haze={.046f,.093f,.104f};l.fog=.139f;l.fogstart=1.88f;
    l.focus=1.91f-.15f*t;l.aperture=6.33f;l.exposure=1.04f;l.bloom=.36f;l.saturation=1.12f;
    l.shadowResolution=864;l.shadowSpan=3.56f;l.center={0,1,0};l.ao=.86f;
    shop(g,t);
    V point(0,.952f,.232f);
    g.lamp(point+Y*.045f,V(.124f,.03f,.003f)*(1+.72f*flare),.179f);
    g.lamp({-1.25f,1.36f,-1.25f},V(2.79f,.36f,.014f)*(.88f+.12f*sin(21*t)),.51f);
    g.lamp({.775f,1.94f,-.11f},V(.088f,.122f,.126f),.43f);
    g.lamp({-.26f,1.77f,.624f},V(.109f,.043f,.016f),.45f);
    // Anvil and billet. The centre of the hammer face meets the glowing top.
    Pose base{{0,0,.232f},{}};
    g.rod(base.p,base(0,.542f,0),.327f,beam,31);
    for(int i=0;i<3;i++)g.ring(base(0,.183f*i+.102f,0),Y,.326f,.022f,iron,30);
    g.box(base(0,.595f,0),{.542f,.121f,.368f},iron);
    g.lathe(base,{{.616f,.27f,.18f},{.672f,.22f,.14f},{.743f,.17f,.111f},{.814f,.225f,.126f},{.844f,.26f,.133f}},iron,22);
    g.box(base(0,.861f,0),{.618f,.104f,.272f},iron);
    g.box(base(0,.903f,0),{.612f,.022f,.269f},steel);
    g.cone(base(-.294f,.847f,0),base(-.699f,.881f,0),.079f,.004f,iron,18);
    g.box(base(.371f,.846f,0),{.18f,.073f,.19f},iron);
    float forged=.046f*smooth(blow1,blow1+.017f,t)+.071f*smooth(blow2,blow2+.018f,t);
    for(int i=0;i<20;i++){
        float w=.023f+forged*.05f;
        float x=.214f-(19-i)*w,heat=.82f+.14f*sinf(t*12+i*.25f)-abs(x);
        V color=mix(V(3.23f,.107f,.002f),V(6.1f,1.37f,.11f),heat);
        float thickness=1.f-.52f*smooth(0,1,forged*8.5f)*smooth(-.08f,-.35f,x);
        g.box(base(x,.914f+.019f*thickness,0),{w+.0003f,.038f*thickness,.086f*thickness},M(color*(.74f+.38f*noise(i*2.17f,t*7)),FIRE));
    }
    Costume c;c.hairdo=CROPPED;c.dress=SHIRT;c.sleeve=.317f;c.build=1.21f;c.shoulder=.214f;c.waist=.172f;c.hip=.182f;
    c.hair=M(0x2a1714,HAIR);c.skin=M(0xb9653a,SKIN);c.beard=true;c.gloves=true;c.glove=M(0x62361c,LEATHER);
    c.cloth=M(0x395161,WOOL);c.lapel=M(0xdab997,WOOL);c.belt=leather;c.thread=copper;
    Rig r;
    r.root={{-.025f-.069f*lift,.86f+.056f*lift,-.337f},ry(-pi-.14f+.18f*lift)};
    r.chest=rx(-.397f+.305f*lift)*rz(.119f*lift-.039f);
    r.lunge={0,-.026f*(1-lift),-.071f+.055f*lift};
    r.head=rx(-.184f-.197f*lift+.041f*flare)*ry(.145f);
    r.blink=max(flash(blow1),flash(blow2));
    r.foot={Pose{{.234f,0,-.304f},ry(-2.8f)},Pose{{-.346f,0,-.46f},ry(2.72f)}};
    r.kneehint={Z+X*.38f,Z-X*.37f};
    V grip(-.351f-.132f*lift,1.063f+.524f*lift,.232f-.194f*lift);
    float angle=lift*1.37f;
    V dir=unit(V(.296f,.196f+.37f*lift,1));
    r.hand[1]={grip-dir*.083f-Y*.016f,dir,Y-X*.32f,.91f};
    V tong(.427f,1.041f,.082f);
    r.hand[0]={tong+X*.064f-Z*.053f,unit(-X+.74f*Z),-Y,.87f};
    r.elbowhint={X-Y*.58f-Z*.4f,-X-Y*.64f-Z*.3f};
    Tailor fit(g);fit.actor(r,c);
    Pose b=r.bust();
    g.patch(24,21,leather,[&](float u,float v,V& col){
        float side=2*u-1;
        float x=side*(.144f+.092f*smooth(0,.36f,v));
        col*=.81f+.27f*noise(u*5,v*6);
        return mix(b(x,.22f,-.181f+.040f*side*side),r.root(x,-.286f,-.226f+.044f*side*side),v)+r.top().z*(.009f*cosf(u*17+v*5));
    });
    for(int sign:{-1,1}){
        g.curve(b(.116f*sign,.192f,-.173f),b(.163f*sign,.359f,-.121f),b(.159f*sign,.361f,.092f),b(.125f*sign,.081f,.159f),.023f,leather,16,8);
        g.orb(b(.116f*sign,.195f,-.181f),.012f,copper,10);
    }
    for(int k=0;k<2;k++)for(int sign:{-1,1}){
        V p=b(.112f*sign,.193f-.034f*k,-.162f);
        g.orb(p,.008f,copper,8);
    }
    // Several curved locks give the hairline a swept-back shape.
    Pose head=r.skull();
    for(int i=0;i<17;i++){
        float x=(i-8)*.0087f;
        g.curve(head(x,.033f,-.066f),head(x+.027f,.143f+.01f*rs(i),-.135f),head(x-.021f,.17f,.026f),head(x*.67f,.061f,.095f),.016f,c.hair*(.89f+.19f*rs(i)),13,8,.009f);
    }
    g.curve(head(-.052f,.001f,-.099f),head(0,.041f,-.119f),head(.052f,.001f,-.099f),.006f,copper);
    for(int side:{-1,1}){
        Basis b=head.b*ry(-side*.29f);
        V q=head(.038f*side,-.003f,-.099f);
        g.ring(q,b.z,.029f,.0049f,copper,24,6);
        g.ball(q,{.028f,.028f,.009f},M(0x344353,GLASS),b,22);
        g.rod(q+b.x*(side*.028f),head(.088f*side,.011f,.025f),.006f,leather);
        g.ball(q-b.z*.009f-b.y*.009f,{.017f,.003f,.002f},M(V(1.6f,.33f,.041f)*(1+flare),LAMP),b,11);
    }
    tool(g,grip,angle);
    V joint(.306f,.964f,.196f);
    for(int sign:{-1,1}){
        g.rod(tong+Y*(sign*.031f),joint,.012f,iron);
        g.curve(joint,base(.244f,.966f-sign*.052f,0),base(.183f,.935f-sign*.027f,0),.013f,iron);
    }
    g.orb(joint,.024f,copper);
    g.glow(point+Z*.042f,.292f,V(.83f,.143f,.014f)*(1+flare*2));
    impact(g,t,blow1,7,point);impact(g,t,blow2,921,point);
}
}
