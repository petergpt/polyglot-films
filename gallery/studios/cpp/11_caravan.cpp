#include "world.hpp"
namespace caravan {
M sand=M(0xdd7841,STONE),hide=M(0xb96934,WOOL),snout=M(0x743718,LEATHER),hair=M(0x472622,HAIR),navy=M(0x243063,WOOL),bone=M(0xeed290,WOOL),garnet=M(0x922518,WOOL),gold=M(0xeeb65c,BRASS),leather=M(0x652e19,LEATHER);
struct Gait{
    float beat,t;
    float x,y,z;
    V at(float dx,float dy,float dz)const{return {x+dx,y+dy,z+dz};}
    float sway()const{return sinf(tau*beat);}
    float lift()const{return .038f*cosf(tau*2*beat);}
    V body()const{return at(0,1.494f+lift(),.047f*sway());}
    V saddle()const{return body()+V(-.266f,.581f,0);}
    Pose skull()const{return {body()+V(1.351f+.071f*sinf(tau*beat),.746f+.084f*cosf(tau*2*beat-.75f),.024f*sway()),rz(-.108f+.119f*sinf(tau*beat-.56f))};}
    V foot(int fore,int side)const{
        float q=frac(beat+(side<0?.5f:0)+(fore>0?.124f:0));
        float step=q<.623f?(.5f-q/.623f)*.891f:(-.5f+smooth(.623f,1,q))*.891f;
        float bend=arch(.623f,1,q);
        return at(.637f*fore+step,.068f+.179f*bend,.216f*side+.066f*bend*side);
    }
};
void feet(Stage& g,const Gait& f,int fore,int side,bool hero){
    V start=f.body()+V(.592f*fore,.014f,.212f*side);
    V foot=f.foot(fore,side),up=foot+Y*.118f;
    // A camel's hind leg has a prominent stifle above the hock.
    V knee;
    if(fore<0){
        V thigh=start+V(.117f+.16f*(foot.x-start.x),-.38f,.072f*side);
        knee=Rig::joint(thigh,up,V(-1,.04f,.145f*side),.45f,.582f);
        g.spindle(start+Y*.324f,thigh-Y*.155f,.238f,.191f,hide,Z,hero?18:9);
        g.cone(start,thigh,.219f,.126f,hide,15);
        g.orb(thigh,.127f,hide,12);
        g.cone(thigh,knee,.127f,.067f,hide,hero?14:7);
        g.spindle(thigh+Y*.21f,mix(knee,thigh,.051f),.127f,.124f,hide,Z,hero?13:7);
    }else{
        knee=Rig::joint(start,up,V(.45f,-.3f,.22f*side),.704f,.687f);
        V shoulder=mix(start,knee,.473f);
        g.spindle(start+Y*.292f,shoulder-Y*.281f,.19f,.159f,hide,Z,hero?16:8);
        g.cone(shoulder,knee,.128f,.067f,hide,hero?12:7);
    }
    g.orb(knee,.083f,hide,hero?12:8);
    g.tube(10,hero?14:8,hide,[&](float u,float& r,V& col){
        r=mix(.067f,.046f,u)-.013f*arch(.015f,.92f,u)+.009f*arch(.69f,1,u);
        return mix(knee,up,u)+X*(fore*.007f*sinf(pi*u));
    },Z);
    g.orb(up,.063f,hide,hero?10:7);
    g.cone(up,foot-X*.031f,.052f,.064f,hide,9);
    g.ball(foot,{.135f,.074f,.076f},hide*.87f,rz(-.124f),hero?14:8);
    g.ball(foot+X*.042f-Y*.029f,{.133f,.039f,.079f},leather,{},hero?14:8);
    if(hero){
        for(int k=0;k<2;k++){
            V tip=foot+V(.114f,-.019f,.043f*(k?1:-1));
            g.ball(tip,{.053f,.031f,.036f},snout*1.29f,{},9);
        }
    }
}
void camel(Stage& g,const Gait& f,bool hero){
    V p=f.body();
    int q=hero?28:12;
    g.ball(p,{.984f,.424f,.387f},hide,rz(-.011f),q);
    g.ball(p+X*.496f+Y*.024f,{.441f,.484f,.345f},hide,{},q);
    g.ball(p-X*.58f+Y*.007f,{.392f,.439f,.397f},hide,{},q);
    // Curved back with a single felt-covered hump.
    g.ball(p+V(.041f,.326f,0),{.591f,.447f,.37f},hide,rz(.135f),q);
    for(int fore:{-1,1})for(int side:{-1,1})feet(g,f,fore,side,hero);
    V shoulder=p+V(.56f,-.052f,0);
    Pose h=f.skull();
    g.tube(21,hero?24:10,hide,[&](float u,float& r,V& col){
        r=.192f-.091f*smooth(.074f,.78f,u)+.029f*arch(.745f,1,u);
        col*=.93f+.09f*cosf(25*u);
        return bez(shoulder,p+V(1.502f,-.364f,0),h(-.411f,.092f,0),h.p,u);
    },Z);
    g.ball(h.p,{.219f,.167f,.158f},hide,h.b,q);
    g.ball(h(.157f,-.032f,0),{.187f,.107f,.119f},hide,h.b*rz(-.231f),q);
    g.ball(h(.321f,-.101f,0),{.121f,.092f,.112f},snout,h.b,q);
    g.ball(h(.221f,-.147f,0),{.18f,.047f,.086f},hide,h.b,q);
    for(int s:{-1,1}){
        g.ball(h(-.131f,.156f,.104f*s),{.044f,.106f,.049f},hide,h.b*rz(.547f),q/2);
        g.ball(h(.093f,.037f,.136f*s),{.041f,.031f,.027f},hair,h.b,12);
        g.ball(h(.371f,-.084f,.082f*s),{.036f,.019f,.014f},hair,h.b*rz(-.36f),8);
        if(hero){
            g.ball(h(-.132f,.166f,.13f*s),{.027f,.081f,.026f},snout,h.b*rz(.547f),11);
            g.orb(h(.107f,.046f,.158f*s),.0067f,M(0xf7deb3,LAMP),8);
            g.curve(h(.041f,.066f,.132f*s),h(.081f,.104f,.141f*s),h(.141f,.071f,.127f*s),.012f,hair);
            g.curve(h(.254f,-.118f,.102f*s),h(.361f,-.141f,.103f*s),h(.425f,-.128f,.05f*s),.007f,hair);
        }
        g.rod(h(-.133f,.106f,.126f*s),h(.201f,-.116f,.136f*s),.017f,leather,9);
        g.orb(h(.185f,-.107f,.139f*s),.031f,gold,9);
    }
    g.ring(h(.222f,-.066f,0),h.b.x,.124f,.017f,garnet,20);
    g.ring(h(.241f,-.067f,0),h.b.x,.125f,.006f,gold,20);
    for(int i=0;i<(hero?118:22);i++){
        float a=rnd(i+166)*.914f;
        float r=.153f-.064f*a;
        V start=bez(shoulder,p+V(1.502f,-.364f,0),h(-.411f,.092f,0),h.p,a);
        V q=start+V(-r*.46f,.09f,.077f*rs(i+167));
        g.spindle(q,q+V(-.097f,rnd(i+116)*.136f,.011f),.026f,.035f,snout*(.621f+.31f*rnd(i)),Z,7);
    }
    V tail=p-X*.877f+Y*.159f;
    g.curve(tail,tail+V(-.363f,-.214f,.139f*f.sway()),tail+V(-.223f,-.734f,.271f*f.sway()),.033f,hide,12,6,.015f);
    g.ball(tail+V(-.223f,-.734f,.271f*f.sway()),{.061f,.147f,.057f},hair,rz(-.196f),11);
    // Velvet blanket, saddle rolls and individually knotted tassels.
    for(int s:{-1,1}){
        g.patch(21,22,garnet,[&](float u,float v,V& col){
            if(int(u*21+.5f)%4==0)col=bone.c;
            if(v>.24f&&v<.7f)col=(int(v*22)%7<2)?navy.c:garnet.c;
            if(v>.87f)col=(int(u*21+.5f)%2?gold:navy).c;
            return p+V((u-.5f)*1.144f-.092f,.58f-.714f*v-.21f*sq(2*u-1),s*(.274f+.171f*sin(v*1.951f)+.017f*cosf(tau*u*7)));
        });
        for(int j=0;j<(hero?19:7);j++){
            float u=j/float(hero?18:6);
            V q=p+V((u-.5f)*1.134f-.092f,-.12f-.21f*sq(2*u-1),s*.434f);
            g.cone(q,q+V(-.056f+.04f*sin(f.beat*tau+j),-.137f,.037f*s),.009f,.033f,j%2?garnet:bone,6);
        }
        V bag=p+V(-.613f,.105f,.389f*s);
        g.ball(bag,{.236f,.292f,.143f},hero?leather:bone,rz(.141f),hero?17:9);
        g.box(bag+Z*(.11f*s),{.309f,.092f,.044f},snout,rz(.141f));
        g.orb(bag+Z*(.155f*s),.031f,gold,9);
    }
    g.ball(f.saddle()-Y*.061f,{.423f,.161f,.336f},leather,{},q);
    if(!hero)g.ball(f.saddle()+Y*.217f,{.514f,.278f,.361f},navy,{},13);
}
void film(Stage& g){
    float t=g.time,beat=t*4.21f+.08f;
    float travel=(.891f/.623f)*beat;
    g.cam.eye={1.92f-3.84f*t,1.161f+.68f*t,5.881f+.32f*sin(pi*t)};
    g.cam.look=V(.179f,1.482f,-.461f);g.cam.fov=35.3f-.467f*t;g.cam.set(g.w,g.h);
    auto& l=g.light;
    V sun=norm(V(-.287f,.136f,-1));
    l.sun=sun;l.key={3.21f,1.41f,.414f};
    l.sky={.341f,.193f,.201f};l.bounce={.449f,.193f,.087f};l.rim={1.29f,.741f,.23f};
    l.fog=.041f;l.fogstart=6.11f;l.haze={.773f,.216f,.069f};l.zglow={.53f,.142f,.034f};
    l.exposure=.872f;l.bloom=.246f;l.saturation=1.167f;l.shadowSpan=8.6f;l.shadowResolution=1108;
    l.focus=6.286f;l.aperture=7.6f;l.center=Y*1.1f;
    g.backdrop=[=](V d,float u,float v){
        float a=fbm(3.12f*d.x+t*.21f,28*d.y+14,4);
        V sky=mix(rgb(0xff7424)*1.4f,rgb(0x581f49),smooth(.0f,.318f,d.y));
        float e=len2(d-sun);
        sky+=V(5.371f,2.457f,.431f)*(smooth(.0073f,.0069f,e)+.21f*expf(-9.1f*e)+.146f*expf(-49*e));
        return sky*(.691f+.397f*a)+V(.241f,.038f,.071f)*smooth(.35f,.66f,a);
    };
    // Smooth upper ridges and a sharp lee face distinguish dunes from hills.
    g.patch(132,127,sand,[&](float u,float v,V& col){
        float x=(u-.5f)*80,z=-52.f+56.f*v;
        float k=x+travel;
        float ridge=.5f+.5f*cosf(.292f*k+.617f*z+1.63f*sin(.233f*k-.111f*z));
        float y=(2.847f*p3(ridge)+.71f*noise(k*.173f,z*.131f)-.34f)*smooth(-13,-33,z);
        y-=.079f*sq(max(0.f,z-.87f));
        col*=.71f+.353f*ridge;
        return V(x,y,z);
    });
    g.shader=[=](V p,V n,V view,Surface s,V col,float u,float v){
        if(s==STONE){
            float wave=.891f*sin(1.353f*(p.x+travel)+2.15f*p.z);
            float phase=34.f*p.z+8.f*(p.x+travel)+4.3f*wave;
            float ripple=.51f+.492f*sinf(phase+.47f*sin(phase));
            float grains=noise((p.x+travel)*129,p.z*139);
            col*=.873f+.152f*ripple+.111f*grains;
        }
        return col;
    };
    for(int i=0;i<41;i++){
        float z=-10.f-14*rnd(i+42);
        V p(rs(i+213)*24.f-t*8.314f,.139f+rnd(i+337),z);
        g.mist(p,.761f+rnd(i)*.6f,V(1.27f,.511f,.133f),.097f,.97f,X*5.f);
    }
    Gait main{beat,t,0,0,0};
    for(int j=1;j<=5;j++){
        float z=-4.66f-1.55f*j;
        Gait f{beat+.136f*j,t,-4.16f-(j-1)*3.68f,0,z};
        camel(g,f,false);
    }
    camel(g,main,true);
    Costume c;c.dress=ROBE;c.hairdo=WRAP;c.cloth=navy;c.lapel=bone;c.skin=M(0x985438,SKIN);c.beard=true;
    c.thread=gold;c.belt=garnet;c.inner=bone;c.pants=navy;c.shoe=leather;
    Rig r;r.root={main.saddle()-X*.038f+Y*.149f,ry(-1.49f)};
    r.chest=rx(-.092f+.046f*cosf(tau*beat*2)) * rz(.061f*main.sway());
    r.head=rx(-.056f+.091f*cosf(tau*beat*2))*ry(-.285f*arch(.21f,.86f,t));
    for(int i=0;i<2;i++){
        float sign=i?1:-1;
        r.foot[i]={main.body()+V(.091f,.093f,.534f*sign),ry(-1.56f)};
        r.kneehint[i]=X*.72f+Z*sign;
        V palm=main.body()+V(.131f,1.051f+.053f*sin(tau*beat),.167f*sign);
        r.hand[i]={palm-X*.064f,X+Y*.069f,-Z*sign,.806f};
        r.elbowhint[i]=-Y+Z*sign*.364f;
        V bit=main.skull()(.185f,-.107f,.139f*sign);
        g.curve(palm,mix(palm,bit,.53f)-Y*(.29f+.053f*main.sway()),bit,.009f,leather,30,5);
        V loop=r.foot[i](0,.043f,-.108f);
        g.ring(loop,X,.071f,.009f,gold,19,6);
        g.rod(loop+Y*.067f,main.body()+V(.068f,.391f,.497f*sign),.019f,leather,8);
        g.rod(r.foot[i](.031f*sign,.012f,-.101f),r.foot[i](-.037f*sign,.012f,-.101f),.014f,gold,7);
        g.curve(main.saddle(),main.body()+V(.279f,.377f,.581f*sign),r.foot[i].p,.017f,leather,13);
    }
    Tailor attire(g);attire.actor(r,c);
    for(int side:{-1,1}){
        g.patch(33,14,navy,[&](float u,float v,V& col){
            if(v>.891f)col=bone.c*.73f;
            if(v>.937f)col=garnet.c;
            float t=2*u-1;
            V p=main.saddle()-X*.043f;
            V a=p+V(t*.15f,.211f,.119f*side);
            V b=p+V(t*.314f,.143f-.11f*t*t,.509f*side);
            V c=p+V(t*.367f+.076f,-.112f+.11f*t-.072f*t*t,.546f*side);
            return bez(a,b,c,v)+Z*(side*.027f*sinf(28*u+1.436f*v)*v);
        });
    }

    V scarf=r.skull()(0,.024f,.121f);
    g.ring(r.skull()(0,-.071f,.011f),r.skull().b.y,.107f,.039f,bone,26);
    clothStrip(g,scarf,V(-1.267f,.083f,.346f),Y,.211f,bone,gold,t,.73f,.917f);
    clothStrip(g,scarf,V(-.887f,-.282f,.201f),Y,.138f,navy,bone,t+.103f,1.14f,.7f);
    for(int i=0;i<879;i++){
        RNG rng(i*71+83);
        float age=frac(rng.f()+t*4.73f);
        Gait past=main; past.beat-=age*.42f;past.x-=age*.42f*(.891f/.623f);
        int fore=rng.chance(.5f)?1:-1,side=rng.chance(.5f)?1:-1;
        V loc=past.foot(fore,side);
        if(loc.y>.094f)continue;
        loc.y-=.043f;
        V p=loc+V(-age*rng.f(.32f,1.87f),.26f*age*rng.f(),age*rng.s()*.37f);
        if(i<793)g.glow(p,rng.f(.003f,.014f),V(1.107f,.47f,.124f)*(1-age)*.53f);
        else g.mist(p,.09f+.212f*age,V(.73f,.24f,.066f),.141f*(1-age));
    }
}
}
