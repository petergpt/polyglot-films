#include "world.hpp"
namespace orient{
M iron=M(0x263132,STEEL),tank=M(0x173c39,LACQUER),red=M(0x9a211c,ENAMEL),gold=M(0xce8e3c,BRASS),pane=M(V(1.21f,.386f,.079f),LAMP),fog=M(0x9aa6ba,STONE),snow=M(0xe8edfc,SNOW),timber=M(0x5a3121,OAK);
void platform(Stage& g,float t){
    RNG rng(17822);
    g.box({3.73f,-.394f,-23},{7.41f,.737f,57},fog);
    g.box({4.26f,1.83f,-19},{.31f,4.47f,51},M(0x715448,STONE));
    g.box({-6.1f,-.38f,-23},{6.02f,.741f,57},snow);
    g.panel({0,-.97f,-23},X*9,Z*33,M(0x332835,STONE));
    for(int i=0;i<54;i++){
        float z=5.36f-i*.963f;
        g.box({.257f,-.039f,z},{.51f,.082f,.949f},snow);
        g.box({2.24f,-.031f,z},{3.39f,.051f,.944f},M(0x8b7466,STONE)*rng.f(.61f,1.11f));
        g.box({.56f,.0001f,z},{.064f,.012f,.969f},M(0xcf973a,WALL));
        g.box({-1.54f,-.868f,z},{2.61f,.132f,.246f},timber);
        if(i%3==0){
            g.box({4.06f,1.64f,z},{.09f,2.34f,1.97f},pane);
            for(int k=-3;k<=3;k++)g.box({3.98f,1.64f,z+.309f*k},{.096f,2.36f,.032f},iron);
            g.box({3.984f,1.64f,z},{.084f,.061f,2.154f},iron);
        }
    }
    for(int side:{-1,1})g.box({-1.54f+.792f*side,-.752f,-23},{.103f,.107f,57},iron);
    for(int i=0;i<14;i++){
        float z=1.97f-i*4.023f;
        for(int side:{-1,1}){
            float x=side==1?2.556f:-4.27f;
            Pose a{{x,0,z},{}};
            g.rod(a.p,a(0,3.41f,0),.089f,iron,14);
            for(float y:{.124f,.613f,2.729f,3.04f,3.27f}){
                g.rod(a(0,y-.075f,0),a(0,y+.072f,0),.134f,tank,15);
                g.rod(a(0,y-.011f,0),a(0,y+.012f,0),.137f,gold,15);
            }
            g.curve(a(0,2.243f,0),a(0,3.314f,0),a(0,3.337f,-1.065f),.043f,iron);
            g.curve(a(0,2.676f,0),a(-.34f*side,3.17f,0),a(-.684f*side,3.167f,0),.036f,iron);
            V lamp=a(.358f*side,2.551f,0);
            g.rod(lamp,lamp+Y*.513f,.018f,gold);
            g.rod(lamp+Y*.51f,a(0,3.067f,0),.023f,gold);
            g.cone(lamp-Y*.226f,lamp+Y*.143f,.117f,.211f,M(V(3.13f,1.61f,.49f),LAMP),6);
            g.cone(lamp+Y*.142f,lamp+Y*.279f,.227f,.061f,iron,6);
            g.cone(lamp-Y*.295f,lamp-Y*.219f,.037f,.129f,iron,6);
            for(int k=0;k<6;k++)g.rod(lamp-Y*.223f+polar(k*tau/6,.121f),lamp+Y*.145f+polar(k*tau/6,.214f),.016f,iron,6);
            g.glow(lamp,.541f,V(.77f,.31f,.11f));
            if(side==1&&i>0){
                V p=a(.582f,.191f,-.94f);
                for(int j=0;j<6;j++)g.box(p+V(.079f*j,.266f,0),{.071f,.052f,1.61f},timber);
                for(int j=0;j<5;j++)g.box(p+V(.46f+.016f*j,.34f+.111f*j,0),{.052f,.099f,1.61f},timber);
                for(float dz:{-.59f,.59f}){
                    g.bar(p+V(0,-.19f,dz),p+V(.447f,.242f,dz),.055f,.052f,iron,Z);
                    g.bar(p+V(.473f,-.19f,dz),p+V(0,.245f,dz),.055f,.052f,iron,Z);
                }
            }
        }
        V center(-.8f,3.33f,z);
        g.tube(24,7,iron,[&](float u,float& r,V& col){
            r=.095f;return center+V(3.167f*cosf(pi*u),1.73f*sinf(pi*u),0);
        });
        g.rod(center-X*3.18f,center+X*3.18f,.041f,iron);
        for(int j=-4;j<=4;j++){
            V q=center+X*(j*.651f);
            g.rod(q,q+Y*(1.708f*sqrtf(1-sq(j*.205f))),.027f,iron,6);
        }
        g.box({3.487f,3.422f,z},{3.754f,.156f,4.031f},tank);
        g.box({-5.441f,3.422f,z},{4.28f,.156f,4.031f},tank);
    }
    for(int j=-5;j<=5;j++){
        float a=(j+5)*pi/10;
        g.box({-.79f+3.162f*cosf(a),3.36f+1.74f*sin(a),-22.1f},{.062f,.078f,51},iron);
    }
}
void train(Stage& g,float t,float position){
    Pose p{{-1.577f,0,position},{}};
    // Boiler, smokebox, swept cowcatcher and flywheel rods.
    g.rod(p(0,.997f,-5.821f),p(0,.997f,-.144f),.911f,tank,39);
    g.rod(p(0,.997f,-.84f),p(0,.997f,-.031f),.929f,iron,39);
    g.rod(p(0,.997f,-.043f),p(0,.997f,.019f),.892f,iron,41);
    g.ring(p(0,.997f,.028f),Z,.839f,.044f,gold,47,7);
    for(int j=0;j<26;j++){
        g.orb(p(0,.997f,.033f)+xy(j*tau/26,.774f),.026f,gold,7);
    }
    g.orb(p(0,.997f,.063f),.122f,red);
    for(int j=0;j<7;j++)g.ring(p(0,.997f,-.77f-j*.77f),Z,.917f,.036f,gold,37,6);
    for(int side:{-1,1}){
        g.rod(p(side*.211f,.913f,.074f),p(side*.603f,.913f,.074f),.024f,M(0x9aabbd,STEEL),7);
        g.rod(p(side*.612f,.787f,.074f),p(side*.612f,1.093f,.074f),.041f,gold,7);
        for(int i=0;i<13;i++){
            float z0=i/13.f,z1=(i+1)/13.f;
            g.rod(p(side*1.01f,.694f,mix(-5.59f,-.207f,z0)),p(side*1.01f,.694f,mix(-5.59f,-.207f,z1)),.035f,gold,12,false);
            g.rod(p(side*.871f,1.297f,mix(-5.36f,-.059f,z0)),p(side*.871f,1.297f,mix(-5.36f,-.059f,z1)),.037f,iron,12,false);
        }
        for(int j=0;j<8;j++){
            float z=-.291f-.694f*j;
            g.rod(p(side*.78f,.694f,z),p(side*1.032f,.694f,z),.021f,gold,8);
            g.rod(p(side*.78f,1.297f,z),p(side*.926f,1.297f,z),.017f,iron,8);
            g.orb(p(side*.924f,1.297f,z),.031f,gold,8);
        }

    }
    g.box(p(0,.064f,-3.72f),{2.128f,.241f,7.61f},iron);
    g.box(p(0,.016f,.17f),{2.349f,.281f,.312f},red);
    for(int j=-6;j<=6;j++){
        float x=j*.177f;
        g.bar(p(x,-.083f,.179f),p(x,-.557f,.721f-.33f*abs(x)),.069f,.064f,iron);
    }
    g.lathe(p.moved({0,1.81f,-.794f}),{{0,.357f,.357f},{.116f,.323f,.323f},{.174f,.227f,.227f},{.497f,.251f,.251f},{.733f,.408f,.408f},{.79f,.411f,.411f}},iron,21);
    g.ring(p(0,2.541f,-.794f),Y,.397f,.044f,gold,25);
    for(float z:{-2.27f,-3.814f}){
        g.rod(p(0,1.719f,z),p(0,2.033f,z),.364f,tank);
        g.orb(p(0,2.043f,z),.361f,tank,19);
        g.ring(p(0,1.932f,z),Y,.369f,.033f,gold);
    }
    V lamp=p(0,1.682f,.132f);
    g.rod(lamp-Z*.12f,lamp+Z*.111f,.196f,gold,19);
    g.rod(lamp+Z*.107f,lamp+Z*.163f,.166f,M(V(8.79f,4.61f,1.317f),LAMP),19);
    g.glow(lamp+Z*.203f,.851f,V(1.09f,.499f,.12f));
    if(position<3){
        g.lamp(lamp+Z*.336f,V(4.481f,1.931f,.39f)*smooth(3,2.3f,position),.67f);
        for(int j=0;j<18;j++){
            float k=j/18.f;
            g.glow(lamp+Z*(.22f+k*3),.132f+.584f*k,V(.091f,.031f,.006f)*(1-k));
        }
    }
    for(int side:{-1,1}){
        V q=p(.857f*side,.279f,.131f);
        g.rod(q,q+Z*.201f,.091f,gold,10);
        g.orb(q+Z*.206f,.081f,M(V(4,1.14f,.093f),LAMP),8);
        for(int i=0;i<4;i++){
            V o=p(.916f*side,-.237f,-.821f-i*1.329f);
            V f=o+X*(side*.108f);
            float r=.471f,a=-position/r;
            g.ring(o,X,r-.041f,.054f,iron,28);
            g.ring(f,X,r-.052f,.026f,red,26);
            g.rod(o,f,.119f,gold,12);
            for(int k=0;k<12;k++){
                float angle=a+k*tau/12;
                g.rod(f,f+V(0,r*sinf(angle),r*cosf(angle)),.027f,red,6,false);
            }
            V joint=f+V(.083f*side,.184f*sinf(a),.184f*cosf(a));
            g.orb(joint,.064f,iron);
            if(i!=3)g.bar(joint,joint-Z*1.329f,.061f,.091f,M(0x9aabbd,STEEL));
        }
    }
    g.box(p(0,1.221f,-6.45f),{2.251f,2.16f,1.741f},tank);
    g.box(p(0,2.344f,-6.45f),{2.612f,.153f,2.15f},iron);
    for(int i=0;i<2;i++){
        V q=p(1.137f,1.631f,-6.033f-i*.81f);
        g.panel(q,Y*.436f,Z*.331f,pane);
        g.panel(q+X*.012f,Y*.018f,Z*.332f,iron);
    }
    // The engine driver leans from an open sash and returns the wave.
    float wave=smooth(.751f,.839f,t);
    Pose driver{{-.236f,1.627f,position-6.035f},ry(-1.594f)};
    M uniform(0x0b213a,WOOL),face(0xd48b54,SKIN);
    g.lathe(driver,{{-.574f,.147f,.107f,0,.357f},{-.409f,.177f,.121f,0,.232f},{-.219f,.207f,.127f,0,.131f},{-.103f,.213f,.112f,0,.074f},{-.045f,.171f,.103f,0,.048f},{.011f,.083f,.059f,0,.015f}},uniform,19);
    g.rod(driver(0,-.041f,.008f),driver(0,.083f,-.049f),.059f,face,14);
    g.ring(driver(0,-.036f,0),Y,.094f,.021f,red);
    g.ball(driver(0,.09f,-.059f),{.092f,.124f,.1f},face,driver.b,19);
    g.ball(driver(0,.065f,-.153f),{.016f,.023f,.019f},face,driver.b,10);
    g.ball(driver(0,.168f,-.031f),{.121f,.087f,.128f},uniform,driver.b,19);
    g.ball(driver(0,.144f,-.087f),{.118f,.017f,.131f},iron,driver.b,16);
    g.orb(driver(0,.176f,-.157f),.024f,gold,10);
    for(int s:{-1,1}){
        g.ball(driver(.038f*s,.09f,-.149f),{.013f,.008f,.007f},iron,driver.b,8);
        g.ball(driver(.089f*s,.072f,-.038f),{.016f,.024f,.016f},face,driver.b,9);
        g.ball(driver(.021f*s,.033f,-.148f),{.031f,.012f,.014f},iron,driver.b*rz(-.317f*s),9);
    }
    g.box(p(1.247f,1.199f,-6.036f),{.271f,.094f,.737f},iron);
    g.box(p(1.269f,1.244f,-6.036f),{.289f,.022f,.769f},gold);
    V b=driver(-.151f,-.094f,.045f),el=driver(-.238f,-.205f,-.182f);
    V wrist=driver(-.217f+.061f*sinf(51*t),-.214f+.316f*wave,-.33f+.073f*wave);
    g.spindle(b,el,.073f,.077f,uniform);
    g.rod(el,wrist,.05f,uniform);
    g.rod(mix(el,wrist,.884f),wrist,.051f,gold);
    g.orb(el,.062f,uniform);
    Tailor driverHands(g);
    driverHands.palm({wrist,unit(Y*wave+Z*(.091f+.39f*sin(51*t))+X*(1-wave)),X+Z*.51f,.09f,1.59f},-1,face);
    V rest=driver(.185f,-.332f,-.017f);
    g.spindle(driver(.164f,-.019f,.082f),rest-Y*.054f,.077f,.072f,uniform);
    g.orb(rest,.065f,uniform);
    g.rod(rest,rest-Z*.217f,.057f,uniform);
    driverHands.palm({rest-Z*.22f,-Z,-Y,.21f,.14f},1,face);
    if(position>2)g.lamp(driver(.441f,.21f,-.621f),V(.669f,.431f,.287f)*smooth(2,2.9f,position),.41f);
    for(int car=0;car<3;car++){
        V c=p(0,.982f,-12.021f-car*9.029f);
        g.box(c,{2.363f,2.363f,8.668f},M(0x741e28,LACQUER));
        g.box(c+Y*1.221f,{2.586f,.192f,8.923f},iron);
        for(int j=0;j<9;j++){
            V q=c+V(1.191f,.421f,3.73f-.916f*j);
            g.panel(q,Y*.517f,Z*.35f,pane);
            g.panel(q+X*.012f,Y*.02f,Z*.35f,gold);
            g.panel(q+X*.013f,Y*.513f,Z*.014f,timber);
            g.rod(q-Y*.679f+Z*.46f,q-Y*.679f-Z*.46f,.031f,gold,6,false);
        }
    }
    for(int j=0;j<98;j++){
        float q=frac(rnd(j+71)+t*1.59f);
        V loc=p(rs(j+327)*(.11f+.642f*q),2.58f+q*2.251f,-.794f-6.218f*q);
        g.mist(loc,.206f+q*.781f,mix(V(.11f,.147f,.214f),V(.447f,.511f,.63f),rnd(j+513)),.271f*(1-q),.921f);
    }
    for(int j=0;j<61;j++){
        float q=frac(rnd(j)+t*3.147f);
        V loc=p(1.045f+q*(.711f+.248f*rs(j+41)),-.081f+q*(.976f+.341f*rs(j+211)),-.568f-q*3.133f-.37f*rs(j+78));
        g.mist(loc,.267f+q*.61f,V(.335f,.423f,.577f),.181f*(1-q));
    }
}
void film(Stage& g){
    float t=g.time;
    float position=-19+32.29f*t-5.35f*sq(t);
    float wave=smooth(.31f,.587f,t),drop=smooth(.896f,1,t);
    g.cam.eye={.914f+1.041f*t,1.33f+.222f*t,3.42f-.231f*t};
    g.cam.look=V(.706f-.377f*t,1.014f+.221f*t,-.636f);
    g.cam.fov=33.47f+2.19f*t;g.cam.set(g.w,g.h);
    auto& l=g.light;l.sun=norm({-.36f,.67f,-.764f});l.key={.39f,.51f,.883f};
    l.sky={.193f,.263f,.46f};l.bounce={.119f,.131f,.17f};l.rim={.313f,.436f,.718f};
    l.haze={.103f,.153f,.24f};l.fog=.071f;l.fogstart=3.14f;l.center={.44f,1,0};
    l.focus=3.85f-.27f*t;l.aperture=6.71f;l.shadowSpan=5.3f;l.shadowResolution=520;
    l.exposure=.93f;l.bloom=.31f;l.saturation=1.08f;
    g.backdrop=[](V d,float u,float v){return mix(V(.151f,.239f,.36f),V(.047f,.087f,.19f),smooth(-.07f,.27f,d.y));};
    g.lamp({2.011f,2.438f,.742f},V(1.561f,.556f,.172f),.52f);
    g.lamp({.171f,2.88f,-1.986f},V(.831f,.766f,.49f),.41f);
    platform(g,t);train(g,t,position);
    Costume c;c.hairdo=WOOLCAP;c.dress=COAT;c.lapel=M(0xd5321a,WOOL);c.cloth=M(0x16395a,WOOL);
    c.belt=M(0x502316,LEATHER);c.pants=M(0x2a1e2b,WOOL);c.shoe=c.belt;c.gloves=true;c.glove=M(0xb17434,LEATHER);c.inner=M(0xf5e9d3,WOOL);
    Rig r;r.root={{1.25f,.898f,.011f},ry(.365f+.846f*wave)};
    r.foot={Pose{{1.064f,0,-.042f},ry(.659f)},Pose{{1.417f,0,.119f},ry(.686f)}};
    r.head=ry(.251f+.457f*smooth(.48f,.86f,t))*rx(.113f*sin(pi*t));
    r.chest=rx(-.047f*wave)*ry(.077f*sin(12*t));
    r.kneehint={-Z-X,-Z-X*.34f};
    float s=wave-.078f*drop;
    float angle=.197f+2.49f*s;
    V a=r.shoulder(-c.shoulder);
    V aim=unit(V(-sin(angle),-cos(angle),-.171f+.216f*s));
    V wrist=a+aim*(.528f-.046f*s)+Z*(.033f*sinf(t*29)*s);
    V hand=unit(V(-sinf(angle)+.32f*s,-cosf(angle),.036f+s*.613f*sinf(31*t)));
    r.hand[0]={wrist,hand,-X-Z*.42f,.119f-.068f*wave,.784f};
    V arm=r.shoulder(c.shoulder);
    r.hand[1]={arm+V(.153f,-.531f,.041f),unit(V(.141f,-1,.011f)),-Z,.851f};
    r.elbowhint={Z*.87f-X*.467f,X+Z*.84f};
    Tailor dress(g);dress.actor(r,c);dress.skirt(r,c,.307f,.694f,.09f,.199f,.111f,false);
    for(int i=0;i<2;i++){
        V p=r.hand[i].wrist,axis=unit(p-r.elbow(i,c.shoulder));
        g.rod(p-.034f*axis,p,.067f,c.lapel,19);
        g.rod(p-.016f*axis,p-.008f*axis,.068f,gold,19);
    }
    V neck=r.bust()(0,.294f,0);
    g.ring(neck,r.top().y,.103f,.043f,c.lapel,26,9);
    clothStrip(g,neck+r.top().z*.087f,V(.13f+.42f*wave,-.442f+.214f*wave,.291f+.174f*wave),Y,.131f,c.lapel,M(0xf5e9d3,WOOL),t,.73f,.387f);
    V grip=r.hand[1].wrist-Y*.078f-Z*.021f;
    Pose suitcase{grip-Y*.299f,ry(.274f+.141f*wave)};
    g.box(suitcase.p,{.174f,.393f,.557f},M(0x7a391f,LEATHER),suitcase.b);
    for(int side:{-1,1}){
        g.box(suitcase(0,0,.183f*side),{.188f,.409f,.036f},c.belt,suitcase.b);
        g.box(suitcase(.093f,.141f,.183f*side),{.022f,.068f,.042f},gold,suitcase.b);
        g.rod(suitcase(0,.198f,.081f*side),suitcase(0,.298f,.081f*side),.012f,gold,7);
    }
    g.rod(suitcase(0,.299f,-.087f),suitcase(0,.299f,.087f),.019f,c.belt);
    for(int i=0;i<1494;i++){
        RNG rng(97*i+351);
        float x=rng.f(-5.3f,2.f)+.423f*sinf(i+4*t);
        V p(x,frac(rng.f()-t*rng.f(.49f,.886f))*4.6f,rng.f(-13,3)+.43f*t);
        g.glow(p,rng.f(.002f,.012f),V(1.28f,1.431f,1.69f)*rng.f(.33f,.93f)*smooth(.66f,1.24f,g.cam.depth(p)),.79f,-Y*.017f);
    }
}
}
