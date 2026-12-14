#include "reflect.inl"
namespace turnpike {
M rubber=M(0x13141c,LEATHER),iron=M(0x293348,STEEL),chromium=M(0xa0a7ae,STEEL),carbon=M(0x161a2a,LACQUER),paint=M(0xdb1831,ENAMEL),lamp=M(V(4.81f,.063f,.028f),LAMP),teal=M(V(.021f,2.21f,3.66f),LAMP),amber=M(V(5.8f,1.443f,.037f),LAMP),concrete=M(0x20253a,STONE);
void wheel(Stage& g,Pose p,float phase,bool rear){
    float width=rear?.118f:.081f;
    g.patch(78,19,rubber,[&](float u,float v,V& col){
        float a=tau*u,b=tau*v;
        float radius=.266f+.067f*cosf(b);
        return p(width*sinf(b),cosf(a)*radius,sinf(a)*radius);
    },true);
    for(int i=0;i<68;i++){
        float a=i*tau/68+phase;
        V mid=p(0,.332f*cosf(a),.332f*sinf(a));
        for(int side:{-1,1}){
            V end=p(side*width*.814f,.304f*cosf(a+.112f),.304f*sinf(a+.112f));
            g.curve(mid,p(width*.41f*side,.335f*cosf(a+.069f),.335f*sinf(a+.069f)),end,.0031f,M(0x171722,LEATHER),5,4);
        }
    }
    g.rod(p(-.071f,0,0),p(.071f,0,0),.212f,carbon,42);
    g.rod(p(-.111f,0,0),p(.111f,0,0),.071f,iron,18);
    for(int side:{-1,1}){
        V face=p(.079f*side,0,0);
        g.ring(face,p.b.x,.228f,.009f,paint,49,5);
        g.ring(face,p.b.x,.199f,.013f,chromium,49,5);
        g.ring(face,p.b.x,.159f,.011f,iron,39,5);
        for(int i=0;i<13;i++){
            float a=i*tau/13+phase;
            g.rod(p(.087f*side,.053f*cosf(a),.053f*sinf(a)),p(.081f*side,.197f*cosf(a+.19f),.197f*sinf(a+.19f)),.012f,iron,6,false);
        }
        g.rod(p(.121f*side,0,0),p(.153f*side,0,0),.031f,chromium,8);
    }
}
void motor(Stage& g,Pose p,float phase){
    for(int end:{-1,1})wheel(g,p.moved({0,.333f,.71f*end}),phase,end==1);
    for(int s:{-1,1}){
        auto u=[&](float x,float y,float z){return p(s*x,y,z);};
        V shoulder=u(.113f,.883f,-.514f),axle=u(.108f,.333f,-.71f);
        g.rod(shoulder,axle,.033f,chromium);
        g.rod(shoulder,mix(axle,shoulder,.451f),.046f,M(0xd79225,BRASS));
        g.bar(u(.137f,.335f,.706f),u(.137f,.391f,-.069f),.071f,.091f,iron,p.b.x);
        g.rod(u(.137f,.37f,.53f),u(.137f,.674f,.069f),.031f,chromium,10);
        V a=u(.127f,.349f,.512f),b=u(.127f,.67f,.113f);
        g.tube(82,6,paint,[&](float v,float& r,V& col){
            r=.009f;return mix(a,b,v)+p.b*V(.041f*cosf(tau*9*v),.031f*sinf(tau*9*v),.024f*sinf(tau*9*v));
        });
        g.rod(u(.101f,.814f,.711f),u(.162f,.577f,-.011f),.026f,chromium);
        g.rod(u(.085f,.825f,.681f),u(.104f,.69f,.00f),.033f,iron);
        g.rod(u(.102f,.351f,.133f),u(.318f,.351f,.133f),.021f,iron);
        g.curve(u(.067f,.45f,-.369f),u(.126f,.067f,-.661f),u(.239f,.133f,.244f),u(.24f,.292f,.445f),.037f,chromium,21,9);
        g.cone(u(.24f,.286f,.423f),u(.242f,.473f,.823f),.071f,.092f,iron,18);
        g.rod(u(.242f,.473f,.823f),u(.242f,.489f,.853f),.096f,chromium,24);
        g.rod(u(.242f,.484f,.846f),u(.242f,.495f,.863f),.073f,M(0x07070b,WOOL),18);
        g.ring(u(.242f,.499f,.867f),p.b*V(0,.34f,.8f),.059f,.006f,paint,21,6);
        g.box(u(.207f,.796f,.669f),{.053f,.036f,.046f},amber,p.b);
        g.curve(u(.189f,.832f,.54f),u(.159f,.839f,.76f),u(.011f,.798f,.824f),.018f,lamp,11,7);
        g.curve(u(.192f,.751f,-.311f),u(.219f,.648f,.181f),u(.153f,.789f,.47f),.026f,paint,14,8);
        g.rod(u(.073f,.936f,-.496f),u(.397f,.933f,-.419f),.019f,chromium);
        g.rod(u(.264f,.935f,-.451f),u(.411f,.934f,-.415f),.026f,rubber);
        g.rod(u(.269f,.953f,-.57f),u(.337f,1.069f,-.581f),.011f,iron,7);
        g.ball(u(.362f,1.106f,-.563f),{.074f,.048f,.024f},chromium,p.b*ry(-s*.376f),14);
    }
    g.box(p(0,.464f,-.155f),{.351f,.306f,.415f},iron,p.b);
    for(int i=0;i<9;i++)g.box(p(0,.356f+.03f*i,-.141f),{.387f,.016f,.407f},chromium,p.b);
    g.ball(p(0,.767f,-.271f),{.241f,.177f,.289f},paint,p.b*rx(-.183f),24);
    g.ball(p(0,.911f,-.611f),{.237f,.201f,.212f},carbon,p.b*rx(.267f),24);
    g.ball(p(0,1.029f,-.656f),{.197f,.111f,.149f},M(0x2a5878,GLASS),p.b*rx(.33f),24);
    g.ball(p(0,.742f,.178f),{.192f,.079f,.321f},rubber,p.b*rx(-.058f),24);
    g.ball(p(0,.767f,.559f),{.194f,.068f,.294f},paint,p.b*rx(-.108f),24);
    g.ball(p(0,.79f,.798f),{.146f,.036f,.063f},lamp,p.b,18);
    g.glow(p(0,.79f,.859f),.24f,V(.684f,.007f,.001f));
    g.lamp(p(0,.78f,.961f),V(.016f,.0002f,.0001f),.174f);
    // Split rear mudguard.
    g.patch(10,26,carbon,[&](float u,float v,V& col){
        float a=-.68f+1.21f*v;
        return p((2*u-1)*.136f,.333f+.382f*cosf(a)-.031f*sq(2*u-1),.71f+.382f*sinf(a));
    });
}
void rider(Stage& g,Pose p,float t,float lean){
    Rig r;r.root=p.moved({0,.887f,.164f},rz(lean*.34f));
    r.lunge=V(0,-.078f,-.183f);
    r.chest=rx(-.918f+.044f*sinf(t*11))*rz(.16f*lean);
    r.head=rx(.817f)*ry(lean*.88f);
    Costume c;c.hairdo=BLANK;c.dress=LEOTARD;c.gloves=true;c.cuffs=false;c.boots=true;
    c.cloth=M(0x1b2035,LEATHER);c.pants=M(0x17192a,LEATHER);c.shoe=rubber;c.glove=carbon;
    c.skin=carbon;c.belt=iron;c.shoulder=.202f;c.build=1.051f;
    for(int i=0;i<2;i++){
        float s=i?1:-1;
        r.foot[i]=p.moved({s*.25f,.374f,.177f},rx(-.209f));
        r.kneehint[i]=p.b*V(.461f*s,.28f,-1);
        r.hand[i]={p(.331f*s,.964f,-.353f),p.b*V(0,-.13f,-1),-p.b.y,.92f};
        r.elbowhint[i]=p.b*V(1.06f*s,-.221f,.791f);
    }
    Tailor tailor(g);tailor.actor(r,c);
    g.ball(r.hip(),{.171f,.145f,.156f},c.pants,r.root.b*rx(-.48f),23);
    Pose b=r.bust();
    g.ball(b(0,.076f,.091f),{.168f,.226f,.077f},carbon,b.b,21);
    for(int j=0;j<5;j++){
        float y=-.031f+j*.063f;
        g.curve(b(-.136f,y,.112f),b(0,y-.051f,.224f),b(.136f,y,.112f),.011f,j==4?lamp:iron,17,7);
    }
    for(int i=0;i<2;i++){
        float sign=i?1:-1;
        V shoulder=r.shoulder(c.shoulder*sign),elbow=r.elbow(i,c.shoulder);
        g.spindle(shoulder+unit(shoulder-elbow)*.039f,elbow,.087f,.081f,paint,b.b.x,15);
        for(float u:{.251f,.348f})g.rod(mix(shoulder,elbow,u),mix(shoulder,elbow,u+.039f),.091f,teal,13);
    }
    Pose h=r.skull();
    g.ball(h.p,{.138f,.151f,.169f},paint,h.b,28);
    g.ball(h(0,.017f,-.077f),{.142f,.081f,.133f},M(0x092636,GLASS),h.b,26);
    g.ball(h(0,-.076f,-.06f),{.122f,.084f,.136f},carbon,h.b,26);
    g.patch(20,7,carbon,[&](float u,float v,V& col){
        float a=(u-.41f)*pi;
        if(v<.16f||v>.84f)col=rgb(0xf4e0c3);
        return h((v-.5f)*.103f,.154f*cosf(a),.171f*sinf(a));
    });
    g.curve(h(-.1f,-.041f,.116f),h(0,-.083f,.187f),h(.1f,-.041f,.116f),.007f,lamp,15);
}
void motorway(Stage& g,float t,float distance){
    RNG rng(162);
    for(int side:{-1,1}){
        for(int i=-22;i<=4;i++){
            float z=i*6.14f+distance;
            V base(4.31f*side,0,z);
            g.box(base+Y*.347f,{.312f,.696f,6.147f},concrete);
            g.box(base+Y*.741f,{.379f,.076f,6.142f},iron);
            g.box(base+V(-.166f*side,.493f,0),{.019f,.063f,5.87f},i%3==0?amber:teal);
            for(int j=0;j<8;j++){
                V q=base+V(-.174f*side,.173f,j*.768f-2.73f);
                g.box(q,{.048f,.081f,.27f},amber);
            }
            if(i%2==0){
                g.bar(base,base+V(-1.36f*side,4.124f,0),.178f,.211f,iron);
                g.bar(base+V(-.241f*side,.7f,0),base+V(-1.36f*side,4.124f,3.71f),.102f,.113f,iron);
                for(int j=0;j<5;j++){
                    V q=base+V(-(1.71f+j*.58f)*side,4.214f,0);
                    g.box(q,{.17f,.152f,.281f},concrete);
                }
                g.rod(base+V(-.361f*side,.77f,0),base+V(-1.499f*side,4.039f,0),.047f,side==1?teal:lamp,9);
                g.rod(base+V(-1.36f*side,4.124f,0),base+V(-4.31f*side,4.124f,0),.114f,iron);
                g.rod(base+V(-1.36f*side,4.016f,.03f),base+V(-4.31f*side,4.016f,.03f),.039f,side==1?teal:lamp);
            }
        }
    }
    for(int i=0;i<126;i++){
        int side=i%2==0?1:-1;
        V p=V(side*rng.f(6.7f,33.4f),0,rng.f(-147,21)+distance*.716f);
        float h=rng.f(4.05f,24.1f),w=rng.f(2.17f,6.4f);
        V colour=rng.chance(.38f)?V(2.71f,.057f,.443f):rng.chance(.58f)?V(.046f,.837f,1.442f):V(1.99f,.614f,.106f);
        g.box(p+Y*(h*.5f),{w,h,w},M(0x122036,MATTE));
        g.box(p+Y*h,{w+.061f,.097f,w+.061f},M(colour,LAMP));
        for(int j=0;j<43;j++){
            V win=V(rng.s()*.43f*w,rng.f(.52f,h-.29f),w*.502f);
            M glow=M(colour*rng.f(.13f,.691f),LAMP);
            g.panel(p+win,X*(w*.069f),Y*.088f,glow);
            g.panel(p+V(-side*win.z,win.y,win.x),Z*(w*.069f),Y*.088f,glow);
        }
        if(i%3==0){
            g.box(p+V(-side*w*.51f,h*.61f,w*.409f),{.18f,h*.61f,.43f},M(colour*1.13f,LAMP));
        }
    }
}
void film(Stage& g){
    float t=g.time;
    float distance=47*t+18*sq(t);
    float bend=sinf(tau*(t-.071f));
    float lane=-.88f+1.9f*smooth(.04f,.55f,t)-1.62f*smooth(.594f,.973f,t);
    float roll=-.36f*cosf(tau*t*1.45f)*arch(-.18f,1.08f,t);
    auto lift=[roll](float width){return sqrtf(sq(.067f*cosf(roll))+sq(width*sinf(roll)))-.067f*cosf(roll);};
    float front=lift(.081f),rear=lift(.118f);
    float pitch=(front-rear)/(1.42f*cosf(roll));
    Pose bike{{lane,.5f*(front+rear),0},ry(-.156f*sinf(tau*t))*rz(roll)*rx(pitch)};
    g.cam.eye=V(lane-1.53f+2.99f*t,.44f+.31f*t+.097f*sinf(10*t),2.46f+.53f*sin(t*pi));
    g.cam.look=V(lane*.71f+.22f*bend,.74f,-.31f);
    g.cam.fov=39.6f+3.3f*t;g.cam.roll=.113f*roll;
    g.cam.set(g.w,g.h);
    auto& l=g.light;
    l.sun=norm({.66f,.63f,-.59f});l.key={.11f,1.12f,1.61f};l.sky={.163f,.17f,.314f};l.bounce={.21f,.039f,.091f};
    l.rim={.098f,.633f,1.122f};l.haze={.047f,.081f,.163f};l.fog=.052f;l.fogstart=2.7f;
    l.center=bike(0,.67f,0);l.shadowResolution=608;l.shadowSpan=4.21f;
    l.focus=2.72f;l.aperture=5.6f;l.bloom=.308f;l.saturation=1.14f;l.grain=1.63f;l.exposure=.93f;
    g.lamp(bike(-1.001f,1.51f,.304f),V(1.81f,.019f,.132f),.61f);
    g.lamp(bike(1.06f,.681f,.46f),V(.031f,.468f,.893f),.64f);
    g.lamp(bike(.05f,2.07f,-.34f),V(.27f,.39f,.51f)*(.73f+.29f*cosf(distance*.519f)),.671f);
    g.backdrop=[=](V d,float u,float v){
        V sky=mix(V(.082f,.139f,.236f),V(.013f,.012f,.041f),smooth(0,.64f,abs(d.y)));
        sky+=V(.177f,.051f,.141f)*expf(-23*abs(d.y));
        return sky;
    };
    motorway(g,t,distance);
    motor(g,bike,-distance/.333f);rider(g,bike,t,roll);
    reflectWorld(g);
    RNG rng(3911);
    for(int i=0;i<1711;i++){
        V p(rng.f(-4,4),frac(rng.f()-t*6.396f)*3.48f,frac(rng.f()+distance/11)*11-8.41f);
        g.glow(p,rng.f(.0007f,.0024f),V(.088f,.231f,.341f)*rng.f(),.731f,V(0,-.088f,.164f));
    }
    for(int i=0;i<617;i++){
        V p=bike(rng.s()*.1f,.09f,.931f);
        float age=frac(rng.f()+t*12.2f);
        p+=V(age*rng.s()*.454f,age*rng.f(.211f,.741f)-sq(age)*.694f,age*1.91f);
        if(p.y>0)g.glow(p,rng.f(.001f,.006f),V(.62f,.191f,.121f)*(1-age),.68f,Z*.031f);
    }
    g.post=[=](Stage& f){
        waterPlane(f,[&](V p,V ray,auto offset){
            float z=p.z-distance;
            float a=noise(p.x*19,z*7),b=noise(p.x*116,z*33);
            float ny=(a-.5f)*29+(b-.5f)*4.14f;
            float dx=(a-.5f)*4.11f;
            float blur=5.21f*noise(p.x*11,z*8)+1.6f;
            V refl=.54f*offset(dx,ny)+.23f*offset(dx+.86f,ny+blur)+.23f*offset(dx-.73f,ny-blur);
            float wet=.31f+.39f*sq(1-clamp(-norm(ray).y));
            float edge=abs(abs(p.x)-3.72f);
            V asphalt=V(.016f,.021f,.036f)*(.53f+b*.85f);
            if(edge<.071f)asphalt+=V(.841f,.296f,.072f);
            if(abs(p.x)<.083f&&frac(.161f*z)<.49f)asphalt+=V(.477f,.551f,.636f);
            float s=expf(-sq((p.x-lane)*2.67f)-sq(p.z*.951f));
            V tail=V(.238f,.006f,.013f)*expf(-sq((p.x-lane)*4.7f)-sq(p.z-1.16f));
            V local=bike.b.local(p-bike.p);
            float contact=expf(-sq(local.x*8.f)-sq((abs(local.z)-.71f)*7.5f));
            return (asphalt+refl*wet+tail)*(.98f-.58f*s)*(1-.81f*contact);
        });
    };
}
}
