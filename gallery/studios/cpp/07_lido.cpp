#include "reflect.inl"
namespace lido {
M porcelain=M(0xfff4d5,CERAMIC),turquoise=M(0x049693,CERAMIC),navy=M(0x193562,ENAMEL),coral=M(0xf54a2c,SILK),butter=M(0xffc737,WOOL),canvas=M(0xfbe6c9,WOOL),steel=M(0x738c96,STEEL);
const float board=4.16f,start=.206f,span=.556f;
inline V path(float q){
    float sec=1.44f*q;
    return V(2.37f*sec,board+.933f+3.19f*sec-4.905f*sec*sec,0);
}
void parasol(Stage& g,V p,M cloth){
    g.rod(p,p+Y*1.974f,.023f,porcelain);
    g.cone(p,p+Y*.18f,.164f,.056f,porcelain);
    for(int j=0;j<12;j++){
        float a=j*tau/12;
        g.patch(5,4,j%2?cloth:canvas,[&](float u,float v,V& col){
            float tilt=.339f*sq(v)+.106f*p5(v)*sinf(u*pi);
            return p+polar(a+u*tau/12,v*.94f)+Y*(2-tilt);
        });
        g.rod(p+Y*1.51f,p+polar(a,.676f)+Y*1.793f,.011f,steel,6);
    }
    g.orb(p+Y*2,.053f,porcelain,8);
}
void hotel(Stage& g,V p,float h,float w,M color){
    g.box(p+Y*h*.5f,{w,h,2.1f},color);
    int rows=int(h/1.64f),cols=int(w/1.18f);
    for(int i=0;i<rows;i++){
        float y=1.02f+i*1.62f;
        for(int j=0;j<cols;j++){
            V centre=p+V((j-(cols-1)*.5f)*1.191f,y,1.057f);
            g.panel(centre,X*.353f,Y*.509f,navy);
            g.panel(centre+Z*.012f,X*.012f,Y*.511f,porcelain);
            g.box(centre+V(0,.524f,.241f),{.838f,.054f,.534f},i%2?coral:turquoise,rx(.12f));
            g.box(centre+V(0,-.521f,.184f),{1.1f,.106f,.452f},porcelain);
            g.box(centre+V(0,-.237f,.408f),{1.03f,.025f,.03f},steel);
            for(int k=-3;k<=3;k++)g.rod(centre+V(k*.154f,-.49f,.404f),centre+V(k*.154f,-.221f,.404f),.011f,porcelain,5,false);
        }
    }
    g.box(p+Y*h,{w+.33f,.178f,2.321f},porcelain);
    g.box(p+V(.333f,h+.292f,0),{w*.47f,.56f,1.64f},color);
}
void deck(Stage& g,float t){
    g.box({1,.12f,-6.21f},{38,.24f,4.53f},canvas);
    g.box({1,.059f,-3.908f},{38,.118f,.192f},turquoise);
    g.box({1,.183f,-3.919f},{38,.121f,.197f},porcelain);
    for(int i=-12;i<15;i++){
        M shade=i%3==0?butter:i%3==1?turquoise:coral;
        V p={i*1.513f,.244f,-4.76f};
        g.box(p+Y*.237f,{.62f,.071f,1.26f},porcelain);
        g.box(p+Y*.267f,{.558f,.046f,1.228f},shade);
        g.box(p+V(0,.54f,-.679f),{.584f,.816f,.047f},shade,rx(-.438f));
        for(int sign:{-1,1}){
            g.bar(p+X*(.259f*sign)-Z*.416f,p+X*(.259f*sign)+Z*.447f+Y*.253f,.036f,.036f,porcelain);
            g.bar(p+X*(.259f*sign)+Z*.446f,p+X*(.259f*sign)-Z*.42f+Y*.253f,.036f,.036f,porcelain);
        }
        if(i%2==0)parasol(g,p-Z*1.38f-X*.751f,shade);
    }
    // Stone quay where the buildings meet the water.
    for(int side:{-1,1}){
        V base=side<0?V(-8.553f,0,-12.106f):V(14.772f,0,-13.132f);
        g.box(base+Y*.119f,{15.996f,.237f,5.188f},M(0xf3d39a,STONE));
        g.box(base+Y*.096f+Z*2.592f,{16,.17f,.117f},M(0x914932,STONE));
        for(int j=0;j<28;j++){
            V p=base+V(-7.81f+j*.57f,.31f,2.524f);
            g.box(p,{.075f,.253f,.079f},porcelain);
            g.box(p+Y*.136f,{.57f,.042f,.04f},steel);
        }
    }
    hotel(g,{-4.7f,.212f,-13.5f},6.81f,6.19f,M(0xf0916b,WALL));
    hotel(g,{12.1f,.203f,-14.9f},8.23f,8.19f,M(0xffce75,WALL));
    hotel(g,{17.6f,.214f,-13.7f},5.43f,4.19f,M(0xe78561,WALL));
    // Sail, pennants and an art deco jumping tower, all solid geometry.
    g.panel({0,.074f,-23.81f},X*48,Z*14.97f,M(0x279cab,MATTE));
    for(int i=0;i<4;i++){
        V p(-6+i*5.6f+.61f*t,.091f,-18.29f+i*.87f);
        float h=1.8f+.9f*rnd(i+24);
        g.ball(p,{.861f,.138f,.28f},porcelain,{},12);
        g.rod(p,p+Y*h,.019f,navy,6);
        g.tri(p+Y*.28f,p+Y*h,p+X*.811f+Y*.264f,coral);
        g.tri(p+Y*.29f,p+Y*(h-.51f),p-X*.576f+Y*.29f,canvas);
    }
    hills(g,{0,-5.9f,-33},103,5,9.91f,rgb(0x5f999b),rgb(0xa7c9c2),881,.74f,241);
    for(int i=-3;i<=7;i++){
        V p=V(2.86f*i+.32f,.231f,-7.522f);
        float h=3.68f+rnd(i+142)*3.71f;
        V end=p+Y*h+X*rs(i+5)*.6f;
        g.cone(p,end,.137f,.086f,M(0x8d5c39,OAK),8);
        for(int j=0;j<19;j++){
            float a=tau*j/19+rs(i)*.2f;
            float d=1.09f+.68f*rnd(i*229+j),rise=.66f+.88f*rs(j+24*i);
            V side=polar(a+pi*.5f);
            auto leaf=[&](float u){
                return end+polar(a,d*u)+Y*(rise*u-1.1f*u*u)+X*(.091f*u*sin(5*t+i+j));
            };
            for(int k=0;k<10;k++){
                float u=k/10.f;
                for(int s:{-1,1})g.tri(leaf(u),leaf(u+.108f),leaf(u+.063f)+side*(s*.167f*sin(pi*u))-Y*.116f,M(k%2?0x236553:0x377d45,LEAF));
            }
        }
    }
    for(int i=-3;i<20;i++){
        float x=i*.874f;
        V p(x,6.67f+1.049f*sq((x-3)*.107f),-8.6f);
        V e(x+.874f,6.67f+1.049f*sq((x+.874f-3)*.107f),-8.6f);
        g.rod(p,e,.015f,navy,6);
        g.tri(p,mix(p,e,.71f),p+V(.296f+.124f*sin(14*t+i),-.502f,.294f*sinf(8*t+i)),i%3==0?turquoise:i%3==1?butter:coral);
    }
    g.box({-2.35f,board*.49f,0},{.66f,board*.98f,1.416f},porcelain);
    for(int j=0;j<2;j++){
        float y=board*(1-.394f*j);
        g.box({-1.735f-j*.42f,y-.169f,0},{3.123f-j*.61f,.294f,1.504f},porcelain);
        g.box({-1.49f-j*.52f,y-.206f,.753f},{2.67f-j*.809f,.068f,.017f},coral);
        for(int s:{-1,1}){
            V a(-3.06f,y+.731f,.67f*s),b(-.716f-j*.709f,y+.731f,.67f*s);
            g.rod(a,b,.022f,steel);
            for(int i=0;i<6;i++){
                V u=mix(a,b,i/5.f);
                g.rod(u,u-Y*.796f,.017f,steel,8);
            }
        }
    }
    float d=t-start;
    float bend=d>0?.08f*sin(64*d)*expf(-10*d):-.111f*arch(.009f,start,t);
    g.patch(40,3,turquoise,[&](float u,float v,V& col){
        return V(-1.56f+1.73f*u,board+bend*u*u,(v-.5f)*.73f);
    });
    for(int s:{-1,1})g.curve({-1.56f,board-.023f,.364f*s},{-.697f,board-.023f,.364f*s},{.17f,board-.023f+bend,.364f*s},.023f,porcelain,26,6);
}
void splash(Stage& g,V impact,float sec){
    if(sec<0)return;
    float q=clamp(sec/.86f);
    for(int j=0;j<3;j++){
        g.patch(148,9,M(j==1?0x57cecd:0xc0faff,WAX),[&](float u,float v,V& col){
            float a=u*tau;
            float stripes=sin(27*a+j)+.72f*cosf(14*a);
            float radius=.067f+.24f*q+(.04f+.047f*j)*v+.178f*v*v;
            float h=arch(0,.53f+.092f*j,sec);
            return impact+polar(a+j*.26f,radius*(1+.14f*stripes))+
                Y*(.005f+v*h*(.56f+.151f*stripes+.086f*sin(46*a+sec*6)));
        },true);
    }
    RNG rng(995);
    for(int i=0;i<1214;i++){
        float delay=rng.f(.0f,.28f);
        float dt=sec-delay;
        float a=rng.f(0,tau);
        float v=rng.f(.44f,2.92f),y=rng.f(.74f,4.55f);
        V d=polar(a,v);
        V p=impact+d*dt+Y*(dt*y-4.9f*dt*dt);
        float r=rng.f(.002f,.023f);
        if(dt<0||p.y<0)continue;
        V dv=d+Y*(y-9.8f*dt);
        g.spindle(p,p+dv*.011f,r,r,M(i%3?0x9bebf0:0xe3fbf9,WATER),X,6);
        g.glow(p,r*.86f,V(1.8f,2.6f,2.8f));
    }
}
void film(Stage& g){
    float t=g.time,q=(t-start)/span;
    float squat=arch(.014f,start,t);
    float sec=(q-.889f)*1.44f;
    V impact=V(3.04f+.28f*smooth(0,.18f,sec),0,0);
    V p=q<0?V(-.122f*squat,board+.923f-.306f*squat,0):path(q);
    float track=smooth(.43f,.814f,t);
    float ytrack=path(min(1.14f,q)+.021f*smooth(0,.16f,q)).y-.66f;
    float h=q<0?board+.96f-.211f*squat:.66f+.5f*(ytrack+sqrtf(ytrack*ytrack+.57f));
    g.cam.eye={p.x*(1-track)+3.19f*track+2.12f-.81f*track,h+.953f+.87f*track,4.36f+1.12f*track};
    g.cam.look=V(mix(p.x+.237f,3.114f,track),h-.036f,-.226f);g.cam.roll=.033f*cosf(t*5.81f);
    g.cam.fov=34.3f+5.2f*arch(.194f,.792f,t)-1.2f*track;
    g.cam.set(g.w,g.h);
    auto& l=g.light;l.sun=norm({-.65f,.79f,.37f});
    l.key={1.37f,1.16f,.857f};l.sky={.37f,.49f,.58f};l.bounce={.198f,.312f,.344f};
    l.rim={.29f,.367f,.31f};l.haze={.48f,.739f,.84f};l.fog=.017f;l.fogstart=5;
    l.center=V(min(3.12f,p.x),h,0);l.shadowSpan=4.9f;l.shadowResolution=704;
    l.exposure=.766f;l.saturation=1.26f;l.vignette=.21f;l.bloom=.093f;l.ao=.667f;
    l.focus=4.6f+1.12f*track;l.aperture=15;
    g.backdrop=[=](V d,float u,float v){
        V sky=mix(rgb(0x9adadf),rgb(0x275d99),smooth(-.159f,.338f,abs(d.y)));
        float c=fbm(d.x*3.5f+.14f*t,abs(d.y)*18.4f+3,5);
        return mix(sky,V(1.23f),smooth(.44f,.72f,c)*.83f);
    };
    deck(g,t);
    g.shader=[](V p,V n,V view,Surface s,V col,float u,float v){
        if(p.z< -3.795f&&p.z>-8.612f&&abs(p.y-.24f)<.003f){
            float chair=(frac(p.x/1.513f+.421f)-.5f)*1.513f;
            float umbrella=(frac((p.x-.62f)/3.026f+.5f)-.5f)*3.026f;
            float a=smooth(.427f,.354f,abs(chair))*smooth(.893f,.731f,abs(p.z+4.915f));
            float b=smooth(.99f,.832f,sqrtf(sq(umbrella)+sq(p.z+6.991f)));
            col*=1-.41f*max(a,b);
            if(p.z> -4.183f)col*=int(floorf(p.x*4))%2==0?V(.031f,.583f,.823f):V(1);
        }
        if(p.y<.111f&&p.z< -8.97f&&s==MATTE){
            float wave=noise(p.x*3,p.z*8);
            col*=.79f+.28f*wave;col+=V(.111f)*smooth(.86f,.94f,wave);
        }
        return col;
    };
    if(p.y>-1.29f){
        Costume c;c.hairdo=CROPPED;c.dress=LEOTARD;c.build=.96f;c.shoulder=.168f;c.legs=false;c.cuffs=false;
        c.cloth=M(0xc91106,SILK);c.skin=M(0xc77743,SKIN);c.hair=M(0x1b2328,HAIR);
        Rig r;
        float rotate=pi*(q<0?0:smooth(-.025f,.84f,q));
        float extension=arch(.09f,.613f,q);
        r.root={p,rz(-rotate)*ry(-pi*.5f)};
        r.chest=rx(-.56f*squat+.23f*extension);
        r.lunge=V(0,-.029f*squat,-.103f*squat);
        r.head=rx(.21f*squat+.174f*extension-.106f*smooth(.5f,.83f,q));
        for(int i=0;i<2;i++){
            float sign=i?1:-1;
            V side=r.root.b.x*sign;
            float armsUp=smooth(.111f,.226f,t);
            V forward=unit(V(.23f*sign,.75f,.64f));
            V from=unit(mix(V(.38f*sign,-.302f,.96f),V(.18f*sign,.93f,-.49f),armsUp));
            V wing=unit(V(sign,0,.213f));
            V pose=unit(mix(mix(from,wing,smooth(-.013f,.214f,q)),V(-.21f*sign,1,-.081f),smooth(.29f,.672f,q)));
            V dir=r.top()*pose;
            r.hand[i]={r.shoulder(sign*c.shoulder)+dir*.565f,dir,-side,.025f,.07f};
            r.elbowhint[i]=side+r.top().z*.31f;
            V hip=p+side*.079f;
            V ankle=q<0?V(-.041f,board+.064f-.111f*squat,.076f*sign):p+r.root.b*V(.059f*sign,-.839f,.032f+.072f*extension);
            V knee=Rig::joint(hip,ankle,-r.root.b.z,.424f,.419f);
            Tailor cut(g);
            cut.trouser(hip,knee,.077f,.052f,navy,r.root.b,false,.34f);
            g.orb(hip,.082f,navy,12);g.orb(knee,.055f,navy,12);
            cut.trouser(knee,ankle,.051f,.026f,navy,r.root.b,true,.32f);
            g.rod(mix(knee,ankle,.698f),mix(knee,ankle,.779f),.051f,porcelain);
            Basis foot=r.root.b*rx(-1.31f*smooth(-.009f,.132f,q));
            g.ball(ankle+foot*V(0,-.023f,-.058f),{.044f,.041f,.117f},c.skin,foot,14);
        }
        Tailor tailor(g);tailor.actor(r,c);
        for(int s:{-1,1}){
            V hip=p+r.root.b*V(.146f*s,.051f,0);
            V shoulder=r.shoulder(s*.162f);
            g.curve(hip,r.bust()(.131f*s,0,.014f),shoulder,.0104f,porcelain,13,6);
            V elbow=r.elbow(s==1,c.shoulder);
            for(int k=0;k<2;k++)g.rod(mix(shoulder,elbow,.377f+.113f*k),mix(shoulder,elbow,.437f+.113f*k),.076f,porcelain,12);
        }
        g.ball(r.hip(),{.164f,.126f,.123f},navy,r.root.b,19);
        Pose head=r.skull();
        g.ball(head(0,.04f,.018f),{.104f,.103f,.13f},coral,head.b,22);
        for(int i:{-1,1}){
            g.ball(head(.036f*i,-.004f,-.093f),{.035f,.026f,.018f},navy,head.b*ry(-i*.286f),12);
            g.rod(head(.063f*i,.002f,-.087f),head(.094f*i,.011f,.039f),.006f,navy);
        }
    }
    splash(g,impact,sec);
    g.faces.erase(std::remove_if(g.faces.begin(),g.faces.end(),[&](const Tri& face){
        return max(g.ver[face.a].p.y,max(g.ver[face.b].p.y,g.ver[face.c].p.y))<-.001f;
    }),g.faces.end());
    for(auto& v:g.ver)v.p.y=max(0.f,v.p.y);
    reflectWorld(g);
    g.post=[=](Stage& f){
        waterPlane(f,[&](V p,V ray,auto offset){
            float radius=len(p-impact);
            if(p.z< -8.59f)return offset(0,0);
            float wave=sec>0?sin(28*radius-54*sec)*expf(-2.37f*abs(radius-2.17f*sec))*.81f:0;
            float ripple=noise(p.x*4+t,p.z*14+2*t)-.5f;
            float n=noise(p.x*7-2*t,p.z*3+4*t);
            float caustic=smooth(.081f,.0f,abs(n+ripple*.21f-.55f));
            V base=mix(rgb(0x07949d),rgb(0x57dbdf),.51f+ripple*.51f+.39f*wave);
            V surface=offset(6*ripple+4*wave,11*ripple+8*wave);
            float fres=.128f+.594f*sq(1-clamp(-norm(ray).y));
            return mix(base,surface,fres)+V(.21f,.42f,.39f)*(caustic*.51f+max(0.f,wave));
        });
    };
}
}
