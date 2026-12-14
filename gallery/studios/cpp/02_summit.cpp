#include "world.hpp"
namespace summit {
M rock=M(0x3c4054,STONE),snow=M(0xe1f1ff,SNOW),steel=M(0x8195ad,STEEL),amber=M(0xe58b31,ENAMEL),red=M(0xc12918,SILK),dark=M(0x262532,LEATHER);
void range(Stage& g,V origin,float span,float h,int seed){
    int cols=265,rows=64;
    // A ridge and its buttresses, broken up at several spatial scales.
    auto height=[=](float u,float v){
        float a=u*9+seed,b=v*2.95f;
        float flanks=1-abs((v-.46f)*2);
        float rim=(.1f+.85f*fbm(a,.51f,4)+.29f*ridge(a*.8f,seed,4))*flanks;
        float crags=.337f*ridge(a*1.41f+b*.21f,b,6)+.078f*ridge(a*5+b*.21f,b*2.87f,4);
        return rim+crags-.22f*(1-v);
    };
    vector<float> ys((cols+1)*(rows+1));
    for(int j=0;j<=rows;j++)for(int i=0;i<=cols;i++)
        ys[j*(cols+1)+i]=height(float(i)/cols,float(j)/rows);
    uint k=g.at();
    auto at=[&](int i,int j){return ys[max(0,min(cols,i))+max(0,min(rows,j))*(cols+1)];};
    for(int j=0;j<=rows;j++)for(int i=0;i<=cols;i++){
        float u=float(i)/cols,v=float(j)/rows,y=at(i,j);
        float slope=abs(at(i+1,j)-at(i-1,j))+.6f*abs(at(i,j+1)-at(i,j-1));
        float dust=smooth(.09f,.47f,y-slope*3.65f-.17f*rnd(k));
        V c=mix(rgb(0x383f56),rgb(0xe4ebf1),dust);
        g.add(origin+V((u-.5f)*span,y*h,(v-.5f)*h*1.7f),O,c,u,v);
        if(j&&i)g.quad(k-cols-2,k-cols-1,k,k-1,SNOW);
        ++k;
    }
}
void granite(Stage& g,V p,V size,int seed,float fall){
    RNG rng(seed);
    auto top=[&](float a){
        return V(cosf(a)*size.x*(.91f+.11f*noise(a*2,seed)),0,sinf(a)*size.z*(.95f+.09f*cosf(a*5)));
    };
    int N=14;
    uint k=g.at();
    for(int j=0;j<=6;j++){
        for(int i=0;i<=N;i++){
            float a=tau*i/N,v=j/6.f;
            V q=top(a)*(1+.17f*v+.073f*rs(seed+47*j+i%N));
            q.y=-size.y*v+q.x*fall+.063f*rs(seed+17*j+i%N);
            V c=mix(rock.c,rgb(0x84848a),.32f+.31f*rng.s());
            if(j<2&&rng.chance(.38f))c=snow.c;
            g.add(p+q,O,c);
            if(j&&i)g.quad(k-N-2,k-N-1,k,k-1,STONE);
            k++;
        }
    }
    g.patch(52,12,snow,[&](float u,float v,V& color){
        V q=top(tau*u)*v;
        q.y=q.x*fall-.054f-.21f*p5(v)*p5(v)+.057f*noise(p.x+q.x*5,q.z*6)*v+.027f*rs(seed+int(u*52)+int(v*12)*51)*v;
        color*=.78f+.20f*noise(q.x*9,q.z*7);
        return p+q;
    },true);
}
void pack(Stage& g,Pose b,Costume c){
    Pose p=b.moved({0,.014f,.212f});
    g.lathe(p,{{-.27f,.116f,.066f},{-.233f,.169f,.114f},{-.072f,.174f,.12f},{.10f,.18f,.116f},{.218f,.158f,.106f},{.249f,.113f,.077f}},M(0x84452d,WOOL),18);
    g.ball(p(0,.206f,.024f),{.191f,.082f,.13f},M(0x9f5221,WOOL),p.b,18);
    g.ball(p(0,-.06f,.086f),{.145f,.127f,.066f},M(0x71503b,LEATHER),p.b,14);
    g.rod(p(-.251f,.325f,0),p(.251f,.325f,0),.074f,M(0x537272,WOOL),21);
    for(int s:{-1,1}){
        g.ring(p(.132f*s,.325f,0),p.b.x,.072f,.012f,dark);
        g.ring(p(.25f*s,.325f,0),p.b.x,.049f,.005f,M(0x384b4a,WOOL));
        g.rod(p(.124f*s,-.234f,.103f),p(.124f*s,.217f,.122f),.016f,dark);
        g.box(p(.123f*s,.088f,.134f),{.046f,.037f,.02f},steel,p.b);
        g.curve(p(.127f*s,.127f,.006f),b(.152f*s,.392f,.014f),b(.163f*s,.264f,-.123f),b(.088f*s,-.052f,-.112f),.021f,dark,16,8);
        g.curve(b(.088f*s,-.052f,-.112f),b(.19f*s,-.11f,0),p(.127f*s,-.222f,.073f),.019f,dark);
    }
    for(int i=0;i<8;i++)g.ring(p(-.205f+i*.005f,-.042f,.015f),p.b.x,.137f+.006f*sinf(i*7),.009f,M(0xc68139,WOOL),30,6);
}
void axe(Stage& g,V at,V axis,V right){
    Basis f=upframe(axis,right);
    Pose p{at,f};
    g.rod(p(0,-.425f,0),p(0,.318f,0),.017f,amber,14);
    g.rod(p(0,-.419f,0),p(0,-.28f,0),.021f,dark,12);
    g.rod(p(0,-.069f,0),p(0,.103f,0),.023f,dark);
    g.cone(p(0,-.425f,0),p(0,-.48f,0),.022f,.004f,steel);
    g.box(p(0,.317f,0),{.076f,.062f,.04f},steel,f);
    g.tube(12,7,steel,[&](float u,float& r,V& col){
        r=.021f-.018f*u;return p(.018f+.256f*u,.317f-.099f*sq(u),0);
    });
    for(int i=0;i<8;i++){
        float u=.33f+i*.08f;
        V q=p(.018f+.256f*u,.31f-.099f*sq(u),0);
        g.tri(q,q-f.y*.019f-f.x*.01f,q+f.x*.02f,steel);
    }
    g.cone(p(-.115f,.338f,0),p(-.019f,.319f,0),.026f,.018f,steel);
    g.ring(p(0,.236f,0),f.z,.033f,.006f,dark,14);
}
void film(Stage& g){
    float t=g.time;
    float step=smooth(.09f,.57f,t),plant=smooth(.24f,.634f,t),stand=smooth(.37f,.733f,t),raise=smooth(.594f,.932f,t);
    float crouch=arch(0,.23f,t);
    g.cam.eye=V(-1.45f+1.13f*t,1.03f+.79f*t,3.73f+.456f*t);
    g.cam.look=V(.12f+.43f*t,.99f+.44f*step+.067f*raise,-.34f-.43f*t);
    g.cam.fov=36.8f-2.2f*t;g.cam.roll=rad(1.4f-1.4f*t);g.cam.set(g.w,g.h);
    g.shader=[](V p,V n,V view,Surface m,V col,float u,float v){
        if(m==SNOW&&p.z<-8){
            float x=p.x*.88f-p.y*.18f+p.z*.39f,y=p.y*.69f+p.z*.3f;
            float veins=fbm(x*2,y*2+.41f*x,4);
            float fracture=ridge(x*.93f,y*.79f+.45f*veins,3);
            float snowmask=smooth(.0f,.96f,abs(n.y)-.15f+veins);
            col*=.61f+.53f*veins+.31f*snowmask-.28f*fracture;
            col+=rgb(0x65748c)*(.19f*noise(x*18,y*18));
        }
        return col;
    };
    auto& l=g.light;
    V sun=norm(V(.704f,.157f,-1));
    l.sun=sun;l.key=V(2.57f,1.22f,.46f);l.sky={.26f,.43f,.71f};l.bounce={.17f,.237f,.381f};
    l.haze={.31f,.47f,.72f};l.zglow={1.31f,.48f,.089f};l.fog=.011f;l.fogstart=5;
    l.center={0,1.3f,0};l.shadowSpan=4.71f;l.rim={1.27f,.70f,.28f};l.saturation=1.02f;l.exposure=.97f;
    l.bloom=.23f;l.ao=.7f;l.contrast=1.032f;l.vignette=.38f;
    g.backdrop=[=](V d,float u,float v){
        float cloud=fbm(d.x*6+.32f*t,d.y*52+14.4f,6);
        V sky=mix(rgb(0xffb167)*1.09f,rgb(0x1d4069),smooth(.0f,.32f,d.y+.09f*(1-d.x)));
        V c=mix(rgb(0xffab76)*1.38f,rgb(0x253155),smooth(.42f,.78f,cloud));
        sky=mix(sky,c,.85f*smooth(.397f,.596f,cloud));
        float e=len2(sun-d);
        return sky+V(8.6f,4.08f,1.32f)*(.064f*expf(-e*8)+.23f*expf(-e*128)+smooth(.00084f,.00072f,e));
    };
    range(g,{26,-24,-83},268,46.5f,419);
    range(g,{13,-19,-48},157,27.3f,116);
    range(g,{6,-12,-23},84,15.6f,321);
    RNG rng(42);
    // Interlocking outcrops frame the two distinct foot levels.
    uint groundBegin=g.faces.size();
    granite(g,{-.64f,.044f,.07f},{.79f,1.26f,.624f},52,-.02f);
    granite(g,{.41f,.42f,-.09f},{.557f,1.57f,.675f},77,-.035f);
    granite(g,{1.36f,.246f,-.27f},{.544f,1.67f,.49f},15,-.43f);
    granite(g,{-1.69f,-.112f,-.07f},{.813f,1.71f,.632f},62,.29f);
    for(int i=0;i<24;i++){
        float x=rng.f(-2,.94f),q=rng.f(.14f,.37f);
        granite(g,{x,(x>0?.27f:-.04f)-rng.f(.08f,.42f),rng.f(.36f,.74f)},{q,q*3.83f,.61f*q},78+i,rng.s()*.53f);
    }
    uint groundEnd=g.faces.size();
    auto surface=[&](float x,float z){
        float highest=-10;
        for(uint j=groundBegin;j<groundEnd;j++){
            const auto& f=g.faces[j]; if(f.m!=SNOW)continue;
            V p=g.ver[f.a].p,b=g.ver[f.b].p-p,c=g.ver[f.c].p-p;
            float dx=x-p.x,dz=z-p.z;
            float det=b.x*c.z-b.z*c.x;
            if(abs(det)<1.e-8f)continue;
            float u=(dx*c.z-dz*c.x)/det,v=(dz*b.x-dx*b.z)/det;
            if(u>=0&&v>=0&&u+v<=1)highest=max(highest,p.y+u*b.y+v*c.y);
        }
        return highest;
    };
    for(int i=0;i<104;i++){
        float x=rng.f(-1.7f,.89f),z=rng.f(.38f,.56f);
        float y=surface(x,z);
        float r=rng.f(.007f,.052f);
        g.ball({x,y,z},V(r,r*.65f,r*.91f),rng.chance(.42f)?snow:rock,rz(rng.s()),7);
    }
    Costume c;
    c.hairdo=WOOLCAP;c.dress=PARKA;c.build=1.07f;c.waist=.153f;c.shoulder=.195f;
    c.gloves=true;c.beard=true;c.skin=M(0xc7885c,SKIN);c.hair=M(0x372118,HAIR);
    c.cloth=M(0xd15315,WOOL);c.lapel=M(0x721f20,WOOL);c.belt=M(0x3f2c26,LEATHER);
    c.inner=M(0xe9b878,WOOL);c.pants=M(0x28334a,WOOL);c.shoe=M(0x482522,LEATHER);
    Rig r;
    float hip=-.306f+.432f*step+.086f*stand+.069f*crouch;
    float lift=.765f+.299f*step+.193f*stand-.069f*crouch;
    r.root={{hip,lift,.018f-.087f*arch(.11f,.6f,t)},ry(-1.49f+.38f*stand)};
    r.foot[0]={{.325f,.344f,-.184f},ry(-1.28f)};
    r.foot[1]={{-.401f+.491f*plant,-.01f+.386f*plant+.217f*arch(.24f,.634f,t),.194f+.042f*arch(.24f,.634f,t)},ry(-1.59f+.41f*plant)*rx(-.36f*arch(.24f,.6f,t))};
    r.kneehint={X-Z*.24f,X+Z*.33f};
    r.lunge=V(0,-.061f*(1-stand),-.16f*(1-stand));
    r.chest=rx(-.58f+.605f*stand-.162f*crouch)*ry(.16f*sinf(pi*step)-.24f*raise);
    r.head=rx(.25f+.14f*raise+.046f*sin(t*8))*ry(.55f*stand);
    V left=unit(X*(.22f-.66f*stand)-Y*.48f-Z*.2f);
    r.hand[0]={r.shoulder(-c.shoulder)+left*.502f,left,Z,.68f};
    // Plant the axe first, then use it for purchase and raise it to the light.
    V fixed(.452f,.804f,.211f);
    float climb=smooth(.13f,.497f,t);
    V a=r.shoulder(c.shoulder);
    float theta=mix(-1.12f,1.073f,raise);
    V tow=unit(V(cosf(theta),sinf(theta),.31f));
    V wrist=mix(fixed-X*.073f+Y*.025f,a+tow*(.44f+.116f*raise),climb);
    V grip=unit(mix(X,tow,.72f*climb));
    r.hand[1]={wrist,grip,-Z,.93f};
    r.elbowhint={-X*.52f-Z,-X-Y*.3f+Z*.81f};
    Tailor fitter(g);fitter.actor(r,c);
    pack(g,r.bust(),c);
    V centre=wrist+grip*.071f-Z*.027f;
    V axis=unit(mix(Y,V(.14f-.59f*raise,1-.13f*raise,.149f*raise),climb));
    axe(g,centre,axis,X);
    Pose chest=r.bust();
    V collar=chest(0,.304f,0);
    for(int j=0;j<4;j++)g.ring(collar+r.top().y*((j-1.5f)*.014f),r.top().y,.093f+.009f*sin(j*2),.025f,red,26,7);
    clothStrip(g,collar+r.top().z*.08f,V(-1.24f,.19f-.21f*stand,.253f),Y,.12f,red,M(0xff9d3a,WOOL),t*1.61f,1.3f,1.3f);
    clothStrip(g,collar+r.top().z*.08f,V(-.956f,-.145f,.12f),Y,.087f,red,M(0xff9d3a,WOOL),t*1.8f+.02f,.86f,1.31f);
    V anchor=r.hip()+Y*.09f+Z*.165f;
    g.ring(anchor,Z,.05f,.011f,steel,18);
    g.curve(anchor,V(-.27f,.22f,.39f),V(-1.3f,-.08f,.74f),V(-2.81f,-.54f,1.5f),.014f,M(0x9b2314,WOOL),30,7);
    // Spindrift bursts off the ridge and streaks past the lens.
    for(int i=0;i<1955;i++){
        float wind=rng.f(1.9f,5.3f),x=frac(rng.f()-wind*t*.111f)*9-4;
        V p={x,rng.f(-.24f,3.22f)+.16f*sinf(7*t+i)-.39f*t,rng.f(-1.8f,3.1f)};
        if(i<140){float q=frac(rng.f()+2.1f*t);p={.7f-q*2.27f,.349f+q*.33f+.17f*sinf(q*pi+rs(i)),rng.f(.1f,.54f)};}
        float size=rng.f(.001f,.009f);
        if(p.z<2.82f)g.glow(p,size,V(2.08f,1.81f,1.6f)*rng.f(.18f,.93f),.8f,V(-.003f*wind,.002f,0));
    }
}
}
