#include "world.hpp"
namespace encore{
M velvet=M(0x79182a,VELVET),black=M(0x151524,WOOL),oak=M(0x552319,OAK),gold=M(0xcc8335,BRASS),ivory=M(0xffedcb,PAPER),silk=M(0xd2a866,SILK),white=M(V(3.5f,1.88f,.61f),LAMP);
void score(Stage& g,Pose q,bool detailed){
    g.rod(q.p-V(0,1.11f,0),q.p,.017f,black);
    for(int j=0;j<3;j++)g.rod(q.p-Y*.831f,q.p-Y*.959f+polar(j*tau/3,.173f),.012f,black);
    Pose p=q.moved({0,.04f,0},rx(-.96f));
    g.box(p.p,{.55f,.344f,.021f},oak,p.b);
    g.box(p(0,-.17f,.024f),{.57f,.025f,.085f},gold,p.b);
    for(int s:{-1,1}){
        Pose page=p.moved({s*.126f,0,.024f},ry(s*.067f));
        g.box(page.p,{.249f,.298f,.014f},ivory,page.b);
        RNG rng(s==1?197:48);
        if(detailed)for(int j=0;j<8;j++){
            float y=.111f-.032f*j;
            for(int k=0;k<5;k++)g.panel(page(0,y+.0039f*k,.0075f),page.b.x*.102f,page.b.y*.00049f,black);
            for(int k=0;k<13;k++){
                float x=-.095f+.015f*k,yy=y+.004f*rng.i(5);
                g.panel(page(x,yy,.0081f),page.b.x*.0038f,page.b.y*.0026f,black);
                g.panel(page(x+.0029f,yy+.0051f,.0081f),page.b.x*.00071f,page.b.y*.0074f,black);
            }
        }
    }
}
void musician(Stage& g,Pose p,int seed,float beat,float cutoff,bool horn){
    RNG rng(seed);
    float phase=beat-.24f+rng.s()*.16f;
    float tilt=(.071f*sinf(phase+.18f)+.03f*rs(seed+2))*(1-cutoff);
    auto tux=M(mix(rgb(0x29222b),rgb(0x171724),rng.f()),WOOL);
    auto flesh=M(mix(rgb(0x764127),rgb(0xeeb287),rng.f()),SKIN);
    auto hair=M(mix(rgb(0x24181c),rgb(0x895734),rng.f()),HAIR);
    // Each player is seated on a distinct bentwood chair.
    V seat=p(0,-.508f,-.018f);
    // A small worn shadow where each seat meets the riser.
    auto contact=[&](V centre,float radius,float strength){
        g.patch(22,4,M(0x241112,MATTE),[&](float u,float v,V& col){
            col=mix(V(.014f,.005f,.004f),V(.099f,.024f,.008f),smooth(.34f,1,v)*strength);
            return centre+polar(tau*u,radius*v);
        },true);
    };
    contact(p(0,-1.006f,.066f),.357f,.67f);
    g.box(seat,{.421f,.063f,.413f},velvet,p.b);
    g.box(seat-p.b.y*.046f,{.437f,.048f,.43f},oak,p.b);
    for(int side:{-1,1}){
        V post=seat+p.b*V(side*.175f,0,-.176f);
        g.rod(post-Y*.55f,post+Y*.419f,.02f,oak,8);
        g.rod(post+p.b.z*.343f-Y*.55f,post+p.b.z*.343f,.02f,oak,8);
        V hip=p(side*.079f,-.409f,0);
        V knee=p(side*.168f,-.439f,.416f);
        V ankle=p(side*.187f,-.944f,.413f+.128f*rng.f());
        g.cone(hip,knee,.093f,.078f,tux,10);
        g.orb(knee,.079f,tux,9);
        contact(ankle+p.b.z*.071f-Y*.061f,.134f,.86f);
        g.cone(knee,ankle,.078f,.053f,tux,9);
        g.ball(ankle+p.b.z*.071f,{.064f,.065f,.138f},black,p.b,10);
    }
    g.box(p(0,-.25f,-.196f),{.373f,.279f,.048f},velvet,p.b);
    g.ball(p(0,-.407f,.011f),{.171f,.071f,.121f},tux,p.b,12);
    p=p.moved({0,0,0},rz(tilt));
    g.lathe(p,{{-.45f,.17f,.105f},{-.26f,.14f,.113f},{-.086f,.204f,.107f},{-.023f,.14f,.089f},{.01f,.077f,.06f}},tux,13);
    g.tri(p(-.082f,-.02f,.102f),p(.082f,-.02f,.102f),p(0,-.276f,.14f),ivory);
    g.ball(p(0,-.037f,.117f),{.047f,.017f,.022f},black,p.b,8);
    Pose h=p.moved({0,.115f,0},rz(-.16f+tilt)*rx(.124f+.072f*cosf(phase)));
    g.ball(h.p,{.087f,.118f,.097f},flesh,h.b,12);
    g.ball(h(0,.034f,-.036f),{.099f,.101f,.111f},hair,h.b,12);
    for(int side:{-1,1}){
        g.ball(h(side*.036f,.004f,.088f),{.016f,.0056f,.008f},black,h.b,7);
        g.ball(h(side*.081f,-.024f,.004f),{.016f,.026f,.014f},flesh,h.b,7);
    }
    g.ball(h(0,-.015f,.093f),{.014f,.021f,.026f},flesh,h.b,8);
    if(rng.chance(.47f))g.ball(h(.012f,.123f,-.035f),{.061f,.062f,.071f},hair,h.b,9);
    auto limb=[&](float sign,V hand,V elbow){
        V a=p(.166f*sign,-.074f,0);
        g.spindle(a+unit(a-elbow)*.056f,elbow+unit(elbow-a)*.056f,.066f,.071f,tux,X,9);
        g.cone(elbow,hand,.054f,.036f,tux,8);
        g.orb(elbow,.056f,tux,8);g.orb(hand,.039f,flesh,8);
    };
    if(!horn){
        M resin=M(0xad4e16,LACQUER);
        // Instrument runs along local X. The bow slides across its bridge.
        Pose violin=p.moved({.053f,-.061f,.217f},ry(-.707f)*rz(-.117f)*rx(.204f));
        for(float x:{-.058f,.11f}){
            g.ball(violin(x,0,0),{.113f,.042f,x<0?.11f:.093f},resin,violin.b,12);
            g.ball(violin(x,.032f,0),{.092f,.016f,.083f},resin*1.29f,violin.b,10);
        }
        g.box(violin(.256f,.029f,0),{.402f,.032f,.043f},black,violin.b);
        g.orb(violin(.461f,.024f,0),.029f,resin,8);
        g.box(violin(.017f,.049f,0),{.016f,.051f,.068f},ivory,violin.b);
        g.rod(violin(-.109f,.056f,0),violin(.44f,.062f,0),.0028f,ivory,5);
        V line=unit(violin.b.z-violin.b.y*.44f);
        float pos=.302f+.154f*sinf(phase)*(1-cutoff);
        V touch=violin(.023f,.086f,0);
        V grip=touch+line*pos;
        V tip=touch-line*(.704f-pos);
        g.rod(grip,tip,.005f,ivory,6);
        g.curve(grip+Y*.017f,(grip+tip)*.5f-Y*.006f,tip+Y*.017f,.008f,oak,8,5);
        limb(-1,grip,p(-.275f,-.326f,.267f));limb(1,violin(.311f,.01f,0),p(.312f,-.298f,.235f));
    }else{
        V mouth=h(0,-.054f,.105f),a=mouth+p.b.z*.343f;
        V bell=a+p.b.z*.258f+p.b.y*(.121f*arch(0,1,cutoff));
        g.rod(mouth,a,.018f,gold);
        g.lathe({a,upframe(bell-a,p.b.x)},{{0,.022f,.022f},{.118f,.031f,.031f},{.182f,.051f,.051f},{.227f,.079f,.079f},{.245f,.084f,.084f}},gold,16);
        g.ring(bell,unit(bell-a),.089f,.009f,gold,16,5);
        g.cone(bell-p.b.z*.119f,bell-p.b.z*.059f,.011f,.071f,black,10);
        for(int i=0;i<3;i++)g.rod(a-p.b.z*(i*.043f)-p.b.y*.08f,a-p.b.z*(i*.043f)+p.b.y*.056f,.013f,gold,8);
        for(int s:{-1,1})limb(s,a+p.b.x*(s*.058f),p(s*.231f,-.24f,.216f));
    }
}
void auditorium(Stage& g,float t){
    RNG rng(28107);
    g.panel({0,-.17f,-4},X*10,Z*6.5f,oak);
    for(int j=0;j<3;j++){
        // Curved risers follow the same arc as the three orchestral rows.
        for(int k=-21;k<=21;k++){
            float x=k*.306f,z=-2.24f-1.19f*j+.056f*x*x;
            V base(x,j*.274f,z);
            g.box(base-Y*.193f,{.307f,.412f,1.421f},oak*rng.f(.63f,.98f));
            g.box(base+V(0,-.014f,.722f),{.312f,.027f,.032f},gold*.63f);
            g.box(base+V(0,-.101f,.72f),{.315f,.095f,.033f},velvet);
        }
    }
    for(int j=0;j<41;j++){
        float x=(j-20)*.271f;
        g.panel({x,-.024f,.55f},X*.134f,Z*2.85f,oak*rng.f(.37f,.66f));
    }
    // Three ranks of organ pipes, flanked by draped velvet and brass boxes.
    g.panel({0,4,-9},X*14,Y*7,black);
    for(int i=-24;i<=24;i++){
        float x=i*.212f,y=3.05f+1.7f*abs(cosf(x*1.1f))+.129f*rs(i+54);
        g.rod({x,.43f,-8},{x,y,-8},.101f,gold*.79f,12);
        g.rod({x,.74f,-8},{x,1.59f,-8},.107f,oak,10);
        g.panel({x,1.91f,-7.892f},X*.06f,Y*.067f,black);
        g.box({x,1.83f,-7.88f},{.152f,.033f,.028f},gold);
        g.rod({x,y-.1f,-8},{x,y-.041f,-8},.11f,gold);
    }
    for(int s:{-1,1}){
        g.patch(128,8,velvet,[&](float u,float v,V& col){
            float drape=sinf(u*tau*15);
            col*=.71f+.28f*drape;
            return V(s*(2.1f+7*u-.65f*v),8*v-.31f,-7.41f+.18f*drape+u*.55f);
        });
        g.rod({2.4f*s,0,-6.89f},{2.4f*s,8,-6.89f},.247f,gold,18);
        for(int j=0;j<4;j++){
            g.rod({2.4f*s,1.89f+j*.17f,-6.89f},{2.4f*s,1.957f+j*.17f,-6.89f},.277f,gold);
        }
        for(int j=0;j<6;j++){
            float z=-6.49f+j*1.83f;
            V p(4.49f*s,2.51f,z);
            g.box(p,{1.3f,.66f,1.82f},velvet);
            g.box(p+Y*.342f,{1.44f,.096f,1.862f},gold);
            g.box(p-Y*.342f,{1.44f,.049f,1.862f},gold);
            for(int i=0;i<8;i++){
                V q=p+V(-.67f*s,0,.23f*i-.82f);
                g.rod(q-Y*.333f,q+Y*.328f,.034f,gold,8);
            }
            g.rod(p+Z*.86f+Y*.34f,p+Z*.86f+Y*3,.144f,gold);
            for(int i=0;i<4;i++){
                V q=p+V(-.63f*s,.47f,.43f*i-.73f);
                g.orb(q,.058f,white,8);g.glow(q,.18f,V(2,.78f,.09f));
            }
        }
        for(int tier=0;tier<2;tier++){
            V base(1.29f*s,2.39f+tier*.36f,-7.18f);
            for(int i=0;i<9;i++){
                V q=base+X*(i-4)*.22f+Y*(.31f*sq((i-4)/4.f));
                g.orb(q,.054f,white,7);g.glow(q,.19f,V(1.2f,.49f,.18f));
            }
        }
    }
    V centre(0,3.55f,-5.3f);
    for(int j=0;j<3;j++){
        float radius=.84f-j*.246f;
        V mid=centre-Y*(j*.198f);
        g.ring(mid,Y,radius,.046f,gold,48);
        for(int i=0;i<22;i++){
            V p=mid+polar(i*tau/22,radius);
            g.spindle(p+Y*.042f,p-Y*rng.f(.155f,.324f),.038f,.033f,white,X,8);
            g.glow(p,.21f,V(.48f,.16f,.039f));
            g.curve(p,p-Y*.169f+polar((i+.5f)*tau/22,.065f),mid+polar((i+1)*tau/22,radius),.009f,gold,6,4);
        }
    }
    for(int i=0;i<1204;i++){
        V p(rng.f(-3,3),rng.f(.25f,3.6f)+t*rng.f(-.3f,.24f),rng.f(-5,1.38f));
        p.x+=.21f*sin(4*t+i);
        float b=sq(sinf(4*t+i))*.71f;
        g.glow(p,rng.f(.001f,.005f),V(2,.77f,.25f)*b);
    }
}
void film(Stage& g){
    float t=g.time;
    float finish=smooth(.803f,.92f,t),prep=arch(0,.165f,t),hit=arch(.74f,.90f,t);
    float beat=tau*(4.45f*t+1.52f*sq(t))-.68f;
    float phase=beat-.87f;
    float cue=cosf(phase),swing=sinf(phase),sub=cosf(beat*.5f);
    float big=.66f+.31f*sub+.22f*t;
    g.cam.eye=V(1.177f-2.001f*t,1.77f+.22f*sinf(pi*t),1.91f-.13f*t);
    g.cam.look=V(.011f+.09f*t,1.437f+.053f*t,-.312f);
    g.cam.fov=40.1f+1.8f*finish;g.cam.set(g.w,g.h);
    auto& l=g.light;
    l.sun=norm({-.63f,.73f,-.58f});l.key={2.47f,1.39f,.593f};
    l.sky={.169f,.221f,.334f};l.bounce={.104f,.046f,.038f};l.rim={.74f,.45f,.247f};
    l.center={0,1.2f,-.25f};l.shadowSpan=4;l.shadowResolution=768;l.penumbra=1.12f;
    l.fog=.036f;l.fogstart=2.6f;l.haze={.146f,.06f,.035f};l.exposure=1.05f;l.saturation=1.12f;
    l.focus=2.28f-.452f*t;l.aperture=11.4f;l.bloom=.34f;
    g.lamp({1.94f,2.81f,-2.53f},V(3.61f,1.81f,.94f),.64f);
    g.lamp({-1.89f,2.92f,-2.15f},V(1.97f,1.43f,.85f),.5f);
    g.lamp({-.78f,2.04f,.29f},V(.034f,.051f,.109f),.23f);
    auditorium(g,t);
    for(int j=0;j<3;j++)for(int i=-4-j;i<=4+j;i++){
        float x=i*.91f+.345f*(j==1),z=-2.24f-1.19f*j+.056f*x*x;
        V p(x,1.02f+j*.274f,z);
        Basis b=zframe(V(-x*.84f+.35f*rs(i+j*93),0,-z));
        if(!g.visible(p,1.11f))continue;
        musician(g,{p,b},(i+8)*42+j,beat,finish,j==2);
        if(i%2==0&&j<2)score(g,{p-b.y*.241f+b.z*.53f,b*ry(pi)},false);
    }
    g.rod({0,-.17f,0},O,.947f,oak,52);g.ring({0,.004f,0},Y,.877f,.013f,gold,52);
    score(g,{{0,1.068f,-.61f},{}},true);
    Costume c;c.hairdo=CROPPED;c.dress=TAILS;c.hair=M(0xa99d91,HAIR);
    c.cloth=M(0x192137,VELVET);c.belt=M(0x090d19,SILK);c.lapel=M(0xedeadf,SILK);c.thread=M(0xe5b361,BRASS);c.skin=M(0xbc7046,SKIN);
    c.pants=M(0x11131a,WOOL);c.shoe=black;c.shoulder=.196f;
    Rig r;
    float lean=(.51f+.49f*cue)*(1-finish);
    r.root={{.057f*sub*(1-finish),.898f-.031f*lean,0},ry(-.13f*swing*(1-finish))};
    r.chest=rx(-.087f-.127f*lean+.12f*finish)*rz(-.078f*swing*(1-finish));
    r.lunge={0,-.021f*lean,-.019f-.053f*lean};
    r.head=ry(.28f*sub*(1-finish))*rx(-.056f*cue+.11f*finish);
    V a=r.shoulder(c.shoulder);
    V d=unit(V(.91f+.57f*swing,.119f-.98f*cue*big+.51f*hit,-.79f+.21f*swing));
    V dir=unit(mix(d,V(.965f,-.06f,-.56f),finish));
    V wrist=a+dir*(.488f+.065f*finish);
    V baton=unit(mix(V(-.26f+.98f*swing,.42f-.99f*cue*big+.35f*hit,-.695f),V(.86f,.35f,-.28f),finish));
    r.hand[1]={wrist,unit(dir+baton*.48f),-X,.74f,.12f};
    V other=unit(V(-.76f-.42f*sub,.49f*sub-.33f*cue+.29f*prep-.022f,-.62f));
    other=unit(mix(other,{-1,.12f,-.36f},finish));
    r.hand[0]={r.shoulder(-c.shoulder)+other*(.46f+.08f*finish),unit(other+Y*(.28f+.22f*sub)),X+Y*.44f,.11f+.18f*lean,.78f};
    r.elbowhint={-X-Y+Z*.51f,X-Y+Z*.47f};
    Tailor a1(g);a1.actor(r,c);
    Pose head=r.skull();
    for(int i=0;i<32;i++){
        float th=2*pi*i/32;
        V u=head.b*polar(th);
        V v=head.b*polar(th+.76f);
        g.curve(head(0,.071f,.012f)+u*.059f,head(0,.155f,.042f)+v*.077f,
          head(0,.085f,.052f)+v*.093f,head(0,-.018f,.054f)+v*.072f,.015f,c.hair*(.64f+.48f*rnd(i)),11,7,.003f);
    }
    V handle=wrist+r.hand[1].dir*.084f-X*.023f;
    g.spindle(handle-baton*.086f,handle+baton*.061f,.016f,.016f,gold);
    g.cone(handle,handle+baton*.437f,.008f,.003f,M(V(1.24f,1.1f,.83f),LAMP),12);
    for(int s:{-1,1}){
        Pose p={r.hip(),r.bottom()};
        g.patch(10,12,c.cloth,[&](float u,float v,V& col){
            return p(s*(.016f+.121f*u+.029f*v),.129f-.526f*v,.143f+.039f*v+.054f*v*v*sin(beat+u)-.049f*sq(u));
        });
        g.orb(p(.077f*s,.117f,.122f),.011f,black,10);
    }
}
}
