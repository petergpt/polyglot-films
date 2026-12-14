#include "world.hpp"
namespace swath {
M earth(0x74562d,STONE),leaf(0x969141,LEAF),straw(0xedaf49,LEAF),wheat(0xeec76a,PAPER),wood(0x733a1c,OAK),grip(0x43291a,LEATHER),iron(0x454850,STEEL),steel(0xc0c6ce,STEEL),yolk(0xf8ce69,BRASS),paint(0xe8d4a1,WALL),roof(0xad4933,WALL),green(0x304529,LEAF);
float terrain(float x,float z){
    float q=smooth(-2.13f,-12.41f,z);
    return q*(1.01f+.326f*sinf(.519f*x+.43f*z)+.431f*cosf(.42f*z-.29f*x));
}
void windmill(Stage& g,Pose p,float t){
    g.cone(p.p,p(0,4.039f,0),1.34f,.738f,paint,13);
    g.cone(p(0,3.971f,0),p(0,4.971f,0),1.04f,.17f,roof,19);
    g.rod(p(0,3.711f,0),p(0,3.824f,0),.837f,wood,14);
    for(int i=0;i<8;i++){
        Pose a=p.moved(O,ry(i*tau/8));
        for(int j=0;j<3;j++){
            float y=.719f+1.127f*j,z=1.36f-.14f*y;
            g.box(a(0,y,z),{.273f,.452f,.096f},wood,a.b);
            g.box(a(0,y,z+.054f),{.033f,.472f,.029f},paint,a.b);
            g.box(a(0,y,z+.056f),{.291f,.034f,.029f},paint,a.b);
        }
    }
    Pose cap=p.moved({0,3.597f,1.341f},rz(-.13f-2.13f*t));
    g.rod(cap(0,0,-1.64f),cap.p,.167f,wood,10);
    g.rod(cap.p,cap(0,0,.341f),.251f,roof,15);
    for(int i=0;i<4;i++){
        Pose a=cap.moved(O,rz(i*pi/2));
        g.rod(a.p,a(0,3.157f,0),.074f,wood,8);
        g.box(a(.356f,1.918f,0),{.608f,2.43f,.087f},paint,a.b);
        for(int j=0;j<12;j++){
            g.box(a(.332f,.711f+.219f*j,.048f),{.732f,.041f,.032f},j%3?wood:roof,a.b);
        }
        g.box(a(.634f,1.916f,0),{.071f,2.46f,.081f},wood,a.b);
        g.box(a(.183f,1.916f,.05f),{.034f,2.46f,.041f},wood,a.b);
    }
}
void lanes(Stage& g,float t){
    g.patch(81,67,earth,[&](float u,float v,V& c){
        float x=(u-.5f)*47,z=-22.f+v*25;
        float k=fbm(.24f*x,.26f*z,3);
        c=mix(earth.c,mix(rgb(0x885116),rgb(0xc9a44d),k),smooth(-1,-4,z));
        return V(x,terrain(x,z),z);
    });
    hills(g,{0,.154f,-26},81,2,5.761f,V(.221f,.381f,.421f),V(.87f,.747f,.424f),291,.08f);
    hills(g,{0,-.361f,-17},51,1,3.851f,V(.231f,.371f,.249f),V(.404f,.357f,.126f),874,.21f);
    float millX=6.217f,millZ=-12.811f;
    uint start=g.at();
    V foot(millX,terrain(millX,millZ)-.47f,millZ);
    windmill(g,{foot,ry(-.51f)},t);
    for(uint i=start;i<g.at();i++)g.ver[i].p=foot+(g.ver[i].p-foot)*.733f;
    RNG r(3103);
    for(int i=0;i<79;i++){
        float x=r.f(-15.39f,15.59f),z=r.f(-15.1f,-6.43f);
        if(abs(x-millX)<1.21f)continue;
        V p(x,terrain(x,z)-.131f,z);
        float s=r.f(.46f,1.59f);
        if(i%5==0){
            g.box(p+Y*.519f,{1.536f,1.011f,1.181f},paint);
            for(int j:{-1,1}){
                g.box(p+V(.431f*j,1.124f,0),{1.041f,.127f,1.337f},roof,rz(-.41f*j));
                g.box(p+V(.389f*j,.63f,.595f),{.263f,.334f,.052f},wood);
            }
            g.box(p+V(.417f,1.364f,.171f),{.214f,.718f,.193f},roof);
            g.tri(p+V(-.843f,.972f,.591f),p+V(.843f,.972f,.591f),p+V(0,1.32f,.591f),paint);
            g.box(p+V(0,.41f,.601f),{.324f,.742f,.079f},wood);
            for(int s:{-1,1})for(int k:{-1,1}){
                g.box(p+V(.389f*s+.166f*k,.63f,.613f),{.084f,.351f,.067f},green);
            }
        }else{
            g.rod(p,p+Y*s,.057f,wood,5);
            g.ball(p+Y*s,{.162f*s,.879f*s,.164f*s},green*r.f(.614f,1.723f),rz(.047f*sinf(i+t*4)),9);
        }
    }
    for(int side:{-1,1})for(int j=0;j<22;j++){
        V p(side*(.931f+.096f*j),0,-1.114f-.33f*j);
        p.y=terrain(p.x,p.z);
        g.rod(p,p+Y*.681f,.044f,wood,7);
        if(j)for(float h:{.244f,.558f}){
            V q=p+V(-.096f*side,0,.33f);q.y=terrain(q.x,q.z);
            g.bar(p+Y*h,q+Y*h,.07f,.052f,wood,X);
        }
    }
}
float direction(float t){
    return 2.552f+.201f*smooth(0,.154f,t)-2.102f*smooth(.17f,.67f,t)+.721f*smooth(.716f,1,t);
}
float groundContact(float a,float r){
    float v=(r-.971f)/.782f;
    float offset=.427f*v+.081f*v*v;
    float u=clamp((2.753f-a-offset)/2.102f);
    if(r<.971f||r>1.753f||a+offset>2.753f||a+offset<.651f)return 2.f;
    // Invert the eased sweep for each individual stalk's angular crossing.
    float inverse=.5f-sinf(asinf(1-2*u)/3.f);
    return .17f+.5f*inverse;
}
void grain(Stage& g,float t){
    RNG r(842);
    for(int j=0;j<7481;j++){
        RNG r(113*j+3731);
        float a=r.f(.161f,2.72f),rad=r.f(.979f,1.789f);
        bool front=j<881;
        V p=front?polar(a,rad):V(r.f(-6.8f,6.81f),0,r.f(-8.31f,1.81f));
        if(!front&&abs(p.x)<1.51f&&p.z>-.96f)continue;
        p.y=terrain(p.x,p.z);
        if(!g.visible(p+Y*.427f,1.18f))continue;
        float h=r.f(.439f,.754f)+.107f*noise(p.x*3,p.z*5);
        if(front)h*=.861f;
        float wind=.141f*sin(12.391f*t-2.17f*p.x+3.913f*p.z)+.049f*sin(21*t+4*p.z+12*p.x);
        float angle=r.f()*tau;
        V d=unit(Y+X*(.18f+wind)+polar(angle,r.f(.041f,.231f)));
        V q=p+Y*.109f;
        float born=front?groundContact(a,rad):2.f;
        float age=t-born;
        V blade=polar(a-pi*.5f);
        float fall=smooth(0,.12f+.034f*r.f(),age);
        V spin=unit(blade+polar(a,r.f(-.11f,.37f)));
        V base=q+spin*(fall*r.f(.016f,.196f))+Y*(.126f*arch(0,.097f,age)-.068f*fall);
        V stalk=unit(mix(d,spin+Y*.011f,fall));
        V tip=base+stalk*(h-.109f);
        V axis=unit(cross(stalk,Z));
        M head=wheat*r.f(.561f,1.191f),body=mix(leaf.c,straw.c,r.f(.236f,.9f));
        body.s=LEAF;
        V A=X*(front?.0047f:.0081f);
        V b=(front?.0031f:.0061f)*axis;
        if(front){
            V B=Z*.005f;
            g.quad(p-A,p+A,q+A,q-A,body);
            g.quad(p-B,p+B,q+B,q-B,body);
        }
        else base=p;
        g.quad(base-A,base+A,tip+b,tip-b,body);
        V seed=unit(stalk+X*.161f+Z*(.12f*sinf(j)));
        V mid=tip+seed*.042f;
        V end=tip+seed*.098f;
        if(front){
            for(int i=0;i<2;i++){
                V lo=mix(base,tip,.256f+i*.239f),f=polar(angle+i*pi);
                V hi=lo+stalk*.109f+f*(.139f+.047f*wind);
                g.tri(lo,lo+stalk*.094f+f*.061f,hi,body);
            }
            for(int k=0;k<9;k++){
                float sign=(k%2?1:-1);
                V q=tip+seed*(.0098f*k);
                V tip2=q+seed*.024f+axis*(.014f*sign);
                V side=axis*.0067f;
                g.quad(q,q+side*sign+seed*.003f,tip2,q+seed*.022f-side*sign,head*(.651f+.031f*k));
                g.tri(tip2-side*.22f,tip2+side*.22f,tip2+seed*.041f+axis*(.009f*sign),wheat);
            }
            if(age>0&&age<.339f){
                float life=age/.339f;
                V chaff=q+life*V(.51f*r.f()+.314f,3.24f*(1-life)*r.f(.77f,1.49f),r.f(-.47f,.41f));
                V sliver=xy(31*life+j,.024f)*arch(0,1,life);
                g.tri(chaff, chaff+sliver+Y*.004f,chaff+sliver*.26f+X*.005f,wheat);
                g.glow(chaff,.0056f,V(.914f,.677f,.19f)*arch(0,1,life));
            }
        }else{
            V spread=axis*.027f;
            g.quad(tip,mid-spread,end,mid+spread,head);
            g.tri(end-spread*.19f,mid+spread,end+seed*.058f,head);
        }
    }
    for(int i=0;i<1461;i++){
        V p(r.f(-1.65f,1.65f),.003f,-1.41f+2.451f*r.f());
        float a=r.f(-.54f,.41f),h=r.f(.037f,.137f);
        V straw=polar(a,r.f(.017f,.21f));
        M ochre=wheat*r.f(.31f,.79f);
        if(i%3){
            V q=p+straw*.09f+Y*h;
            g.tri(p-X*.006f,p+X*.006f,q,ochre);
        }else{
            V q=p+straw;
            g.quad(p-Z*.003f,p+Z*.003f,q+Z*.003f+Y*.019f,q-Z*.003f+Y*.019f,ochre);
        }
    }
    for(int j=0;j<152;j++){
        V p(r.f(-3.f,3.f),0,r.f(-3.43f,1.663f));
        if(abs(p.x)<1.44f)continue;
        V top=p+V(.128f+.083f*sin(p.z*2+9*t),r.f(.621f,.96f),-.046f);
        g.rod(p,top,.0041f,green,5,false);
        M red(0xeb3012,LEAF);
        Basis a=rx(.479f+.377f*sinf(12*t+p.z))*rz(.117f*cosf(5*t+j));
        g.orb(top,.016f,grip,7);
        for(int i=0;i<5;i++){
            float q=i*tau/5;
            V leaf=top+a*polar(q,.025f);
            g.ball(leaf,{.025f,.008f,.029f},red,a*ry(-q)*rz(.51f),7);
        }
    }
}
void harvest(Stage& g,float t){
    float angle=direction(t),cut=smooth(.17f,.67f,t),lift=smooth(.704f,.996f,t);
    V ray=polar(angle),across=polar(angle+pi*.5f);
    V root=V(-.113f+.216f*cut,.828f+.077f*lift,-.031f);
    Basis axes{across,Y,-ray};
    Costume c;c.dress=SHIRT;c.hairdo=CROPPED;c.skin=M(0xb7683f,SKIN);c.hair=M(0x572617,HAIR);c.beard=true;
    c.build=1.149f;c.shoulder=.194f;c.sleeve=.414f;c.belt=grip;c.cloth=M(0xefe4c8,WOOL);c.lapel=M(0xddd0b0,WOOL);
    c.pants=M(0x174939,WOOL);c.shoe=grip;c.thread=yolk;
    Rig r;r.root={root,axes};r.pelvis=ry(.881f*(angle-1.57f));
    r.chest=rx(-.277f+.176f*lift);r.lunge={0,-.037f*(1-lift),-.091f+.066f*lift};
    r.head=rx(-.136f+.118f*lift)*ry(.197f-.054f*lift);
    r.foot={Pose{V(.301f,-.004f,.159f),ry(-2.61f)},Pose{V(-.279f,-.004f,-.091f),ry(2.84f)}};
    r.kneehint={X+Z,Z-X*.781f};
    float bladeHeight=.109f+.371f*lift+.114f*(1-smooth(.011f,.17f,t));
    V end=ray*.971f+Y*bladeHeight;
    V shaft=ray*.063f+across*.354f+Y*(1.197f+.082f*lift);
    V back=mix(shaft,end,.097f),fore=mix(shaft,end,.472f);
    V h0=fore-across*.306f+Y*.146f,h1=back;
    V dir0=unit(ray-Y*.391f),dir1=unit(ray+Y*.181f);
    V n0=unit(-Y-ray*.39f),n1=-across;
    r.hand[0]={h0-.079f*dir0-.027f*n0,dir0,n0,.961f};
    r.hand[1]={h1-.078f*dir1-.026f*n1,dir1,n1,.951f};
    r.elbowhint={-across-Y*.771f-ray,across-Y*.471f-ray*.811f};
    Tailor farmer(g);
    farmer.legs(r,c);
    uint start=g.at();
    farmer.bodice(r,c);
    for(uint k=start;k<g.at();k++){
        Vertex& v=g.ver[k];
        float y=r.bottom().local(v.p-r.hip()).y;
        if(y<.071f)v.c=c.pants.c;
    }
    farmer.arms(r,c);farmer.head(r,c);
    g.lathe({r.hip(),r.bottom()},{{-.063f,.131f,.104f},{-.043f,.169f,.131f},{-.006f,.177f,.139f},{.037f,.168f,.133f},{.089f,.166f,.129f}},c.pants,24);
    g.ball(r.hip()+r.bottom()*V(0,-.023f,0),{.153f,.084f,.122f},c.pants,r.bottom(),16);
    // A worn bib and patch pocket follow the torso bend.
    auto apron=[&](float x,float u){
        V a=r.hip()+r.bottom()*V(x,.111f,-.137f+.41f*x*x);
        V b=r.bust()(x,.154f,-.152f+.51f*x*x);
        return mix(a,b,u)-r.top().z*(.041f*sinf(pi*u));
    };
    g.patch(15,11,c.pants,[&](float u,float v,V& c){
        float x=(u-.5f)*.239f;c*=.91f+.091f*sinf(61*u+3*v);
        return apron(x,v);
    });
    g.patch(13,9,c.pants*1.26f,[&](float u,float v,V& c){
        float x=(u-.5f)*.151f;
        return apron(x,.29f+.457f*v+.069f*abs(2*u-1))-r.top().z*.017f;
    });
    for(int s:{-1,1}){
        V a=r.bust()(.117f*s,.284f,-.061f),b=r.hip()+r.bottom()*V(.107f*s,.111f,-.117f);
        V mid=apron(.104f*s,.93f);
        V front=r.bust()(.113f*s,.222f,-.138f);
        g.bar(a,front,.041f,.023f,grip,r.top().x);
        g.bar(front,mid,.041f,.023f,grip,r.top().x);
        g.bar(mid,b,.043f,.026f,grip,r.top().x);
        g.bar(a,r.bust()(.127f*s,.242f,.069f),.039f,.023f,grip,r.top().x);
        g.orb(mid-r.top().z*.016f,.014f,yolk,9);
        g.orb(front-r.top().z*.017f,.009f,yolk,9);
    }
    Pose h=r.skull();
    for(int s:{-1,1})g.ball(h(.022f*s,-.052f,-.092f),{.024f,.008f,.012f},c.hair,h.b*rz(-.25f*s),10);
    M strawHat(0xd19333,PAPER);
    g.lathe(h,{{.031f,.235f,.24f},{.047f,.177f,.191f},{.053f,.121f,.124f},{.076f,.119f,.131f},{.141f,.11f,.118f},{.157f,.093f,.094f},{.164f,.01f,.01f}},strawHat,37);
    g.ring(h(0,.032f,0),h.b.y,.237f,.005f,strawHat*.67f,42,6);
    g.rod(h(0,.12f,0),h(0,.164f,0),.086f,strawHat,26);
    g.lathe(h,{{.059f,.124f,.133f},{.087f,.118f,.132f}},roof,32);
    g.ring(r.bust()(0,.296f,.002f),r.top().y,.087f,.021f,M(0xbd2b1a,WOOL),26);
    // Handle, offset grip and forged tang.
    g.rod(shaft,end,.024f,wood,15);
    g.rod(shaft,mix(shaft,end,.176f),.027f,grip,14);
    g.rod(fore,h0-across*.079f,.018f,iron,13);
    g.rod(h0+across*.073f-Y*.034f,h0-across*.077f+Y*.039f,.024f,grip,11);
    g.rod(end,mix(end,shaft,.117f),.032f,iron,13);
    g.orb(end,.046f,iron,11);
    g.rod(end,polar(angle+.079f,.982f)+Y*(bladeHeight+.035f),.031f,iron,12);
    auto edge=[&](float u,float v){
        float a=angle-.427f*u-.081f*u*u;
        float r=.971f+.782f*u;
        return polar(a+v*.094f*(1-u*u),r)+Y*(bladeHeight+.043f*v+.013f*u+lift*(u*.27f-.212f*arch(0,1,u)));
    };
    g.patch(31,5,steel,[&](float u,float v,V& c){
        if(v>.561f)c=iron.c;
        return edge(u,v);
    });
    g.tube(31,6,steel,[&](float u,float& r,V& col){r=.0061f;return edge(u,0);});
    g.tube(23,7,iron,[&](float u,float& r,V& col){r=.013f*(1-u)+.003f;return edge(u,1);});
    float glint=arch(.51f,.971f,t);g.glow(edge(.113f+.831f*glint,0),.077f,V(1.96f,1.391f,.571f)*p3(glint));
}
void film(Stage& g){
    float t=g.time;
    g.cam.eye={-.361f+.638f*t,.891f+.541f*arch(.061f,.938f,t)-.067f*smooth(.724f,1,t),3.46f-.246f*t+.114f*smooth(.457f,.823f,t)};
    g.cam.look={-.089f+.174f*t,.932f-.148f*arch(.07f,.77f,t)-.091f*arch(.481f,1,t),.05f};
    g.cam.fov=36.41f+1.41f*sin(pi*t);g.cam.set(g.w,g.h);
    auto& l=g.light;
    V sun=norm(V(-.52f,.681f,-.44f));l.sun=sun;l.key={2.531f,1.921f,1.214f};
    l.sky={.413f,.511f,.677f};l.bounce={.511f,.311f,.126f};l.rim={.731f,.501f,.312f};
    l.fog=.047f;l.fogstart=3.61f;l.haze={.764f,.713f,.531f};
    l.shadowSpan=4.71f;l.shadowResolution=987;l.center={0,.69f,.121f};l.penumbra=1.1f;
    l.exposure=.791f;l.saturation=1.086f;l.focus=3.24f-.253f*t;l.aperture=11.171f;l.bloom=.163f;
    g.backdrop=[=](V d,float u,float v){
        V col=atmosphere(d,V(.94f,1.012f,.911f),V(.087f,.49f,.813f),sun,V(3.7f,3.1f,2.61f),.342f,.991f,t*.396f);
        return col;
    };
    lanes(g,t);grain(g,t);harvest(g,t);
    for(int i=0;i<19;i++){
        float s=smooth(.333f+.0141f*i,1.07f,t);
        if(s<.001f)continue;
        float wing=sinf(69*t+i*4);
        V a(-1.741f+rs(i)*.481f+3.281f*s,.371f+3.183f*s+.396f*rs(i+57),-1.23f-3.416f*s-1.411f*rnd(i+733));
        M feathers(0x16223b,VELVET);
        g.spindle(a-X*.102f,a+X*.086f,.032f,.026f,feathers,Y,10);
        g.orb(a+X*.074f+Y*.016f,.029f,feathers,7);
        for(int s:{-1,1})g.tri(a-X*.021f,a-X*.123f,a+V(-.171f,.024f,.049f*s),feathers);
        for(int j:{-1,1}){
            V b=a+V(-.018f,.077f*wing,.117f*j),c=a+V(-.113f,.127f*wing+.057f*sinf(69*t+i*4-.991f),.228f*j);
            g.quad(a-X*.06f,a+X*.043f,b+X*.046f,b-X*.036f,feathers);
            g.tri(b-X*.036f,b+X*.046f,c,feathers);
        }
    }
    for(int i=0;i<234;i++){
        V p(-2.17f+rs(i)*3.f+2.461f*t,1.921f*rnd(i+226)+.226f*sin(9*t+i),-3+4.341f*rnd(i+983));
        g.glow(p,.0028f+.006f*rnd(i+451),V(.947f,.741f,.31f));
    }
}
}
