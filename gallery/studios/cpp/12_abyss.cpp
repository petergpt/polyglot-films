#include "world.hpp"
namespace abyss {
M brass=M(0xdb9132,BRASS),copper=M(0x9d471c,BRASS),boots=M(0x292234,LEATHER),collar=M(0x213149,STEEL);
M glass=M(0x093b4e,GLASS),stone=M(0x1b3843,STONE);
V rose(1.12f,.082f,.304f),pearl(1.71f,.69f,.48f),ice(.147f,1.21f,1.54f);
struct Medusa {
    Pose p;
    float t,power,scale;
    float beat(float u)const{return .5f+.5f*sinf(tau*(3.21f*t-.14f*u)+.41f);}
    // The radial canals ride an undulating bell. The contraction reaches its
    // scalloped edge several frames after it reaches the crown.
    V bell(float u,float v)const{
        float a=u*tau,k=beat(v);
        float wave=sinf(16*a+.68f*sinf(4*a+t*5)+.33f*cosf(8*t));
        float radius=sinf(v*1.691f)*(.521f-.126f*sq(v)*k);
        radius+=.013f*sq(v)*wave+.027f*p3(v)*sinf(4*a+5*t);
        float y=(1-cosf((1-v)*pi/2))*(.41f+.119f*k)+.138f*sinf(v*pi);
        y+=.029f*p3(v)*wave+.031f*p3(v)*sinf(a*8-t*5);
        return p((polar(a,radius)+Y*y)*scale);
    }
    void water(Stage& frame)const{
        // Render the translucent dome into a tight second depth buffer. The
        // reef and the trailing filaments remain visible through its surface.
        Stage mask(1,1);
        mask.patch(158,42,M(1),[&](float u,float v,V& c){return bell(u,v);},true);
        int left=frame.w,top=frame.h,right=0,bot=0;
        for(auto& v:mask.ver){
            V uv=frame.cam.project(v.p);
            left=min(left,int(uv.x)-3);top=min(top,int(uv.y)-3);
            right=max(right,int(uv.x)+3);bot=max(bot,int(uv.y)+3);
        }
        left=max(left,0);right=min(right,frame.w);top=max(top,0);bot=min(bot,frame.h);
        if(left>=right||top>=bot)return;
        mask.cam=frame.cam;mask.cam.cx-=left;mask.cam.cy-=top;
        mask.w=right-left;mask.h=bot-top;
        mask.buf.resize(mask.w*mask.h);
        mask.fill();mask.hdr.resize(mask.buf.size());
        for(int j=0;j<mask.h;j++)for(int i=0;i<mask.w;i++){
            int r=j*mask.w+i,k=(top+j)*frame.w+left+i;
            auto hit=mask.buf[r];
            if(hit.iz<=frame.buf[k].iz)continue;
            auto tri=mask.faces[hit.tri];
            auto A=mask.ver[tri.a],B=mask.ver[tri.b],C=mask.ver[tri.c];
            float a=hit.a/hit.iz,b=hit.b/hit.iz,c=1-a-b;
            V n=norm(A.n*a+B.n*b+C.n*c);
            float u=A.u*a+B.u*b+C.u*c,v=A.v*a+B.v*b+C.v*c;
            V eye=-norm(mask.cam.ray(i+.5f,j+.5f));
            if(dot(n,eye)<0)n=-n;
            float edge=sq(1-clamp(dot(n,eye)));
            V np=mask.cam.b.local(n);
            int x=int(clamp(left+i+np.x*.008f*frame.h,0,frame.w-1));
            int y=int(clamp(top+j-np.y*.008f*frame.h,0,frame.h-1));
            V src=frame.hdr[frame.w*y+x];
            float ribs=p5(sq(cosf(16*pi*u+.17f*sinf(v*4+t*3))));
            float web=noise(172*u,51*v),dots=smooth(.81f,.957f,web);
            float fracWave=frac(1.36f*v+sin(t*5)*.18f-2*t);
            float sheen=p5(1-abs(.5f-fracWave)*2);
            float light=p4(clamp(dot(n,norm(V(-.33f,1,.49f)))));
            V body=mix(ice,rose,smooth(.061f,.94f,v))*(.21f+.51f*ribs+.23f*sheen);
            V col=src*V(.61f,.56f,.74f)+body*(.48f+.32f*web)+pearl*(.29f*dots+edge*.72f)+ice*(.28f*light+.11f*sheen);
            mask.hdr[r]=col;
        }
        for(int y=top;y<bot;y++)for(int x=left;x<right;x++){
            int k=y*frame.w+x;
            int r=(y-top)*mask.w+x-left;
            if(mask.buf[r].iz>frame.buf[k].iz){
                frame.hdr[k]=mask.hdr[r]*(.83f+.41f*power);
                frame.buf[k].iz=mask.buf[r].iz;
            }
        }
    }
    void swim(Stage& g,bool hero)const{
        M red(rose*(.641f+.28f*power),FIRE),gold(pearl,LAMP),cyan(ice,LAMP);
        if(!hero){
            g.patch(28,11,red,[&](float u,float v,V& col){
                col=mix(ice,rose,smooth(.02f,.985f,v))*(.41f+.43f*sq(cosf(8*pi*u)));
                return bell(u,v);
            },true);
        }
        if(hero){
            for(int f=0;f<8;f++){
                float a=tau*f/8+t*1.03f;
                V q=p.p+p.b*(polar(a,.128f)+Y*.198f);
                g.ball(q,{.059f,.063f,.129f},M(mix(rose,pearl,.429f),LAMP),p.b*ry(1.57f-a)*rx(.61f),17);
                g.glow(q,.239f,rose*.35f);
            }
            for(int j=0;j<16;j++){
                g.tube(21,5,j%2?cyan:gold,[&](float u,float& r,V& col){
                    r=(.0017f+.003f*u);
                    col*=.50f+.54f*sq(cosf(tau*3*(u-1.16f*t)));
                    return bell((j+.008f*sinf(9*u+t*5))/16.f,u);
                });
            }
            for(int j=0;j<2;j++)g.tube(177,6,j?gold:red,[&](float u,float& r,V& col){
                r=(j?.004f:.009f);return bell(u,1-.036f*j);
            },Y);
            for(int j=0;j<214;j++){
                float v=.31f+.66f*sqrtf(rnd(j+119));
                V q=bell(rnd(j+1337),v);
                V hue=mix(ice,pearl,v);
                g.glow(q,.0036f+.011f*rnd(j),hue*(.44f+.68f*sq(sin(t*14+j))));
            }
        }
        // Long stinging threads and ruffled oral arms react at different rates.
        int count=hero?39:9;
        for(int j=0;j<count;j++){
            float u=j/float(count),a=tau*u,L=.573f+.951f*rnd(j+45),k=rs(j+613);
            V root=bell(u,1);
            auto line=[&](float q){
                float phase=q*(6+3*k)-10*t;
                V h=X*(.063f*sinf(phase+j)+.162f*sinf(phase)+q*.331f)+Z*(.176f*sin(phase+a));
                return mix(root,p.p,smooth(0,1,q)*.23f)+scale*(q*h-Y*(L*q)+polar(a+7*q,.022f*sinf(23*q-8*t)));
            };
            g.tube(hero?46:12,hero?5:4,j%4?red:cyan,[&](float v,float& r,V& col){
                r=scale*(.0013f+.0049f*(1-v));
                col*=.297f+.43f*sq(cosf(v*11-t*7))+.41f*(1-v);
                if(hero)col+=ice*(1.427f*smooth(.177f,.037f,abs(v-.342f*(t-.61f)*9.3f)))*arch(.566f,.987f,t);
                return line(v);
            });
            if(hero&&j%3==0){
                for(int k=0;k<9;k++){
                    float v=frac(k/9.f+t*.68f+.052f*j);
                    g.glow(line(v),.017f,pearl*arch(0,1,v));
                }
            }
        }
        if(hero)for(int j=0;j<7;j++){
            float a=tau*j/7;
            g.patch(6,81,red,[&](float u,float v,V& col){
                float phase=7*v-9*t+a;
                float width=(.021f+.043f*sinf(v*pi))*(1-v*v);
                float angle=v*17+a-t*3.f;
                V q=polar(a+.77f*sinf(phase),.071f+.146f*v)+V(.39f*v*v,.231f-v*(1.09f+.43f*rnd(j+41)),0);
                V edge=polar(angle,(u-.5f)*width*2.1f)+Y*(.029f*sinf(113*v+u*6-9*t));
                col=mix(rose,pearl,.5f+.48f*sin(5*u+4*v))*(.42f+.53f*p3(.5f+.5f*sin(88*v-7*t)));
                float flash=smooth(.22f,.017f,abs(v-3.02f*(t-.57f)))*arch(.551f,.969f,t);
                col=mix(col,ice,.84f*flash);
                return p(q+edge);
            });
        }
    }
};
void seafloor(Stage& g,float t){
    RNG r(446);
    g.patch(62,39,stone,[&](float u,float v,V& c){
        float x=u*14-7,z=v*13-10;
        return V(x,-.914f+.637f*noise(x*.751f,z*.924f),z);
    });
    for(int k=0;k<68;k++){
        float x=r.f(-5,4),z=r.f(-6,1.f),s=r.f(.019f,.86f);
        float y=-.581f+s*.639f*abs(x);
        g.ball({x,y,z},{.699f*s,.81f*s,.638f*s},stone*r.f(.57f,1.26f),rx(r.s())*rz(r.s()),11);
    }
    g.ball({-.891f,-.215f,.021f},{1.127f,.242f,.746f},stone,{},23);
    for(int i=0;i<196;i++){
        float x=r.f(-5.6f,5.3f),z=r.f(-6.8f,1.63f);
        if(abs(x)<1.7f&&z>-2.2f)continue;
        float h=r.f(.36f,3.7f),a=r.f()*tau,f=r.f(.69f,1.87f);
        V foot(x,-.56f,z);
        g.patch(2,19,M(r.chance(.61f)?0x0a5258:0x1d8c76,LEAF)*r.f(.27f,1.41f),[&](float u,float v,V& c){
            V stem=foot+X*(.22f*v+.147f*sinf(8*v-3*t+a)*v)+Y*(v*h)+Z*(.177f*v*cosf(5*v-6*t+a));
            if(u==.5f)c*=1.86f;
            V width=polar(a+f*v*6-1.77f*t,(u-.5f)*(.047f+.19f*arch(0,1,v)));
            return stem+width+(u==.5f?V(.01f,0,.017f):O);
        });
    }
    for(int i=0;i<76;i++){
        V center(-1.81f+.621f*r.s(),-.031f,.67f*r.s());
        if(i%2)center.x=2.017f+r.s()*.556f;
        float k=r.f(.271f,.718f);
        g.tube(8,6,M(0xad5132,PAPER)*r.f(.61f,1.6f),[&](float u,float& rad,V& c){
            rad=.026f-.021f*u;
            c*=.35f+1.89f*u;
            return center+V(u*.112f*sinf(5*t+3*u+i),k*u,.091f*sin(2*t+u*4+i));
        });
    }
    for(int j=0;j<12;j++){
        float x=-1.286f-.447f*r.f();
        V p(x,-.519f,.799f+.261f*r.f());
        float h=r.f(.721f,1.691f),a=r.s();
        g.patch(3,22,M(j%2?0x126655:0x088063,LEAF),[&](float u,float v,V& col){
            float bend=-.443f*v+.102f*v*sinf(6*t-v*6+j);
            if(u<.5f)col*=.614f;
            return p+Y*(h*v)+X*bend+polar(a+v*4.2f-t*.71f,(u-.5f)*.289f*powf(max(0.f,sinf(pi*v)),.39f));
        });
    }
    for(int i=0;i<54;i++){
        V p(-3.15f+4.87f*t+1.9f*r.s(),2.4f+.39f*r.s()+.33f*sin(5*t+i),-2.6f+1.8f*r.s());
        if(i%3==0)p=V(2.39f,1.87f,-6.71f)-p+Y*1.93f;
        float size=r.f(.042f,.139f);
        M fish(0x217885,LEATHER);
        g.ball(p,{size,size*.321f,size*.221f},fish,ry(.09f*sin(21*t+i)),9);
        V tail=p-X*(size*1.58f)+Z*(.296f*size*sin(41*t+i));
        g.tri(tail+Y*(size*.38f),tail-Y*(size*.38f),p-X*(size*.64f),fish);
    }
}
void helmet(Stage& g,Pose h,V lure,float t){
    g.ball(h.p,{.174f,.197f,.184f},brass,h.b,42);
    for(int j=-1;j<=1;j++){
        Pose a=h.moved(O,ry(j*1.356f));
        V d=-a.b.z;
        float radius=j==0?.138f:.085f;
        V c=a(0,0,j==0?-.155f:-.174f);
        g.rod(c-d*.038f,c+d*.026f,radius,brass,27);
        g.rod(c+d*.024f,c+d*.032f,radius*.901f,collar,29);
        g.ball(c+d*.032f,{.815f*radius,.815f*radius,.023f},glass,a.b,34);
        g.ring(c+d*.041f,d,.874f*radius,.008f,copper,27);
        if(j){
            for(float k:{-.03f,0.f,.03f}){
                float height=sqrtf(sq(radius*.80f)-sq(k));
                V q=c+d*.061f+a.b.x*k;
                g.rod(q-a.b.y*height,q+a.b.y*height,.0056f,brass,8);
                q=c+d*.061f+a.b.y*k;
                g.rod(q-a.b.x*height,q+a.b.x*height,.0041f,brass,8);
            }
        }
        for(int k=0;k<10;k++)g.orb(c+d*.034f+a.b*xy(tau*k/10,radius*.96f),.0061f,brass,9);
    }
    V q=h(0,.167f,-.085f);
    g.rod(q,q-h.b.z*.059f,.039f,copper,14);
    g.orb(q-h.b.z*.061f,.032f,M(V(2.48f,1.24f,.52f),LAMP),13);
    g.glow(q-h.b.z*.081f,.082f,V(1.071f,.387f,.139f));
    g.rod(h(0,.056f,.124f),h(0,.056f,.251f),.038f,collar,12);
    g.curve(h(0,.056f,.251f),h(0,.041f,.514f),h(0,.812f,.836f),V(-2.39f,4.39f,-.135f),.023f,boots,42,8);
}
void film(Stage& g){
    float t=g.time,reach=smooth(.021f,.541f,t),flight=smooth(.624f,1,t);
    float brush=arch(.44f,.839f,t),power=p3(brush);
    g.cam.eye={.797f-.81f*t,.852f+.471f*t,3.363f-1.027f*t};
    g.cam.look={-.091f+.18f*t,1.018f+.426f*reach+.556f*flight,-.029f};
    g.cam.fov=35.48f+3.24f*flight;g.cam.roll=.049f-.088f*t;g.cam.set(g.w,g.h);
    auto& l=g.light;
    l.sun=norm({.257f,.73f,-.372f});l.key={.531f,1.637f,2.31f};
    l.sky={.071f,.237f,.31f};l.bounce={.076f,.081f,.102f};l.rim={.171f,.741f,1.018f};
    l.haze={.008f,.117f,.194f};l.fog=.367f;l.fogstart=2.48f-.48f*t;l.exposure=.91f;l.bloom=.371f;
    l.shadowSpan=3.83f;l.shadowResolution=779;l.center=V(-.41f,1,0);l.saturation=1.082f;
    l.focus=3.316f-1.096f*t;l.aperture=8.67f;
    g.backdrop=[](V d,float u,float v){return mix(V(.004f,.029f,.088f),V(.026f,.43f,.53f),smooth(-.31f,.54f,d.y));};
    seafloor(g,t);
    Rig r;
    Costume c;c.dress=PARKA;c.build=1.33f;c.waist=.147f;c.hip=.18f;c.shoulder=.198f;c.hairdo=BLANK;c.cloth=M(0xb66831,WOOL);c.lapel=collar;
    c.pants=M(0xa65826,WOOL);c.gloves=true;c.glove=boots;c.belt=boots;c.inner=collar;c.shoe=boots;c.skin=c.cloth;
    r.root={{-.801f,.896f,.036f},ry(-1.752f)};
    r.lunge={0,-.011f,-.027f*reach};r.chest=rx(-.046f-.132f*reach+.189f*flight);
    r.head=ry(-.23f)*rx(-.319f+.352f*reach+.671f*flight);
    r.foot={Pose{V(-1.113f,.003f,-.097f),ry(-1.43f)},Pose{V(-.589f,.004f,.206f),ry(-1.837f)}};
    r.kneehint={X-Z*.31f,X+Z*.29f};
    V a=r.shoulder(c.shoulder);
    float angle=-.946f+1.114f*reach+.716f*flight;
    V dir=unit(V(cosf(angle),sinf(angle),.021f));
    r.hand[1]={a+dir*(.418f+.133f*reach-.054f*flight),dir,unit(Y*.53f-Z),.38f-.328f*reach+.214f*flight,1.51f};
    r.hand[0]={r.shoulder(-c.shoulder)+V(.324f,-.369f,-.107f),V(.373f,-1,-.061f),Z,.46f};
    r.elbowhint={-X-Z,-Y+Z*.24f};
    Tailor wardrobe(g);wardrobe.actor(r,c);
    Pose h=r.skull().moved({0,.039f,0});
    Medusa med{{O,rz(.137f-.214f*t)*rx(-.131f)},t,power,1.047f};
    V tip=r.hand[1].wrist+dir*.157f;
    V contact=V(-.043f,1.475f,.224f);
    contact=mix(contact,tip,pulse(.31f,.513f,.601f,.673f,t));
    med.p.p=contact-med.bell(.444f,1)+V(.518f*(1-reach)+.301f*flight,-.694f*(1-reach)+.791f*flight,-.233f*(1-reach)-.19f*flight);
    med.p.p+=V(.027f*sinf(t*15),.05f*sin(17*t),0)*(1-pulse(.413f,.519f,.607f,.653f,t));
    helmet(g,h,med.p.p,t);
    g.ring(r.bust()(0,.286f,-.016f),r.top().y,.181f,.04f,brass,34,9);
    g.ring(r.bust()(0,.266f,-.016f),r.top().y,.197f,.023f,copper,34,9);
    for(int s:{-1,1}){
        V a=r.bust()(.111f*s,.259f,-.117f),b=r.hip()+r.bottom()*V(.086f*s,.094f,-.119f);
        g.bar(a,b,.047f,.044f,boots,r.top().x);
        g.bar(mix(a,b,.55f),b,.063f,.067f,c.cloth,r.top().x);
        V tank=r.bust()(.082f*s,.061f,.201f);
        g.rod(tank-r.top().y*.21f,tank+r.top().y*.21f,.077f,brass,19);
        g.ball(tank+r.top().y*.214f,V(.076f),copper,r.top(),12);
        for(float q:{-.139f,.107f})g.ring(tank+r.top().y*q,r.top().y,.083f,.011f,boots,18);
        V wrist=r.hand[s==1?1:0].wrist,axis=unit(wrist-r.elbow(s==1?1:0,c.shoulder));
        g.rod(wrist-.039f*axis,wrist,.074f,brass,18);
    }
    g.box(r.bust()(0,.127f,-.166f),{.234f,.117f,.093f},boots,r.top());
    g.rod(r.bust()(0,.13f,-.201f),r.bust()(0,.13f,-.232f),.051f,brass,21);
    for(int i=0;i<15;i++){
        float a=tau*i/15;
        V q=r.hip()+r.bottom()*V(.206f*cosf(a),.103f,.168f*sinf(a));
        g.box(q,{.078f,.086f,.038f},i%3?collar:brass,r.bottom()*ry(pi*.5f-a));
        g.orb(q+r.bottom()*polar(a,.018f),.009f,brass,7);
    }
    for(int i=0;i<2;i++){
        Pose p=r.foot[i];
        g.lathe(p,{{.02f,.076f,.159f,0,-.064f},{.049f,.079f,.156f,0,-.062f},{.072f,.077f,.124f,0,-.036f},{.124f,.078f,.086f},{.164f,.081f,.084f}},boots,17);
        g.lathe(p,{{.008f,.077f,.158f,0,-.064f},{.021f,.08f,.162f,0,-.062f},{.034f,.08f,.161f,0,-.062f}},brass,17);
        g.ring(p(0,.161f,0),Y,.082f,.008f,brass,18);
        V w=r.hand[i].wrist,axis=unit(w-r.elbow(i,c.shoulder));
        g.rod(w-.043f*axis,w-.036f*axis,.081f,copper,21);
        g.rod(w-.009f*axis,w+.001f*axis,.082f,brass,21);
    }
    g.lamp(h(.62f,.451f,.117f),V(.597f,.399f,.186f),.46f);
    med.swim(g,true);
    for(int i=0;i<7;i++){
        float x=-3.12f+.997f*i+.427f*rs(i+19),y=1.011f+rs(i+16)*.931f+1.296f*t,z=-1.61f-rnd(i+131)*3.1f;
        Medusa small{{V(x,y,z),rz(.027f+.243f*rs(i+121))},t+.526f*i,0,.271f+.335f*rnd(i+43)};
        small.swim(g,false);
    }
    g.lamp(med.p.p+Y*.094f,V(1.052f,.21f,.427f)*(.841f+1.931f*power),.484f);
    g.lamp(h(.166f,.157f,-.55f),V(.338f,.251f,.093f),.324f);
    g.glow(med.p.p,.937f,rose*(.042f+.112f*power));
    g.glow(med.bell(.444f,1),.113f,pearl*power*.591f);
    for(int j=0;j<56;j++){
        float u=j/56.f;
        float fly=smooth(.479f,.749f,t);
        float spread=abs(frac(u-.444f+.5f)-.5f);
        float k=smooth(.14f,.016f,abs(.512f*fly-spread))*arch(.479f,.77f,t);
        g.glow(med.bell(u,1),.063f,ice*(.426f*k));
    }
    for(int i=0;i<1834;i++){
        RNG rng(i*71+1782);
        V q(rng.f(-3.91f,3.91f)+.211f*sinf(8*t+i),frac(rng.f()+t*rng.f(.176f,.497f))*4,rng.f(-4,1.911f));
        g.glow(q,rng.f(.0013f,.008f),ice*rng.f(.013f,.417f));
    }
    for(int i=0;i<39;i++){
        float v=frac(t*1.936f+rnd(i+317));
        V q=h(.101f,.117f,.139f)+V(-.27f*v+.103f*sinf(v*12+i)*v,1.476f*v,.118f*rs(i+37)*v);
        float s=.004f+.018f*rnd(i+6);
        g.ball(q,{s*1.17f,s*.81f,s},glass,rz(.613f*sin(v*19+i)),10);
        g.glow(q+Y*s*.71f,s*.44f,ice*.77f);
    }
    g.shader=[=](V p,V n,V view,Surface s,V col,float u,float v){
        if(s==GLASS){
            if(dot(n,view)<0)n=-n;
            V reflect=n*(2*dot(n,view))-view;
            V d=unit(med.p.p-p);
            float k=len2(d-reflect);
            V lens=h.b.local(p-h.p);
            float st=.66f+.28f*cosf(lens.y*643.f+t*7.f+cosf(lens.x*116.f)*3.9f);
            float rim=smooth(.017f,.003f,abs(reflect.y-.62f));
            float ribs=smooth(.015f,.002f,abs(frac(3.f*reflect.x)-.37f));
            float threads=st+.24f*(ribs+rim);
            col+=V(.24f,.52f,.781f)*(.31f*rim+.36f*smooth(.147f,.87f,reflect.y));
            k*=1.86f;
            col+=rose*(.31f+.91f*power)*threads*smooth(.36f,.019f,k)+ice*(.106f+.217f*power)*threads*smooth(.11f,.019f,k);
        }else if(s==WOOL||s==STONE||s==BRASS){
            float x=p.x*4.21f-p.y*.61f+t*.58f,y=p.z*4.83f-p.y*.2f;
            float wave=noise(x,y)+noise(y-t*.7f,x+.61f);
            col*=.851f+.521f*sq(smooth(.112f,.021f,abs(wave-.93f)));
        }
        return col;
    };
    g.post=[=](Stage& f){
        med.water(f);
        // Suspended plankton scatter light from the broken surface above.
        for(int y=0;y<f.h;y++){
            float v=float(y)/f.h;
            for(int x=0;x<f.w;x++){
                int k=y*f.w+x;
                float u=(x*.999f/f.w-.591f)/(1+v*.41f)+.23f*v+.064f*t;
                float strength=smooth(.68f,.04f,f.buf[k].iz);
                float shaft=noise(u*23+3,t*.66f)+.5f*noise(u*77,4.16f+t);
                f.hdr[k]+=V(.031f,.283f,.285f)*(strength*sq(1-v)*smooth(.438f,1.35f,shaft));
            }
        }
    };
}
}
