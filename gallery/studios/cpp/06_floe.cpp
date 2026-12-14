#include "reflect.inl"
namespace floe {
M steel=M(0xb5d2d9,STEEL),carbon=M(0x142039,LACQUER),race=M(0xf44719,SILK),white=M(0xe1f5fd,ENAMEL),glass=M(0x05545b,GLASS);
inline V aurora(V direction,float t,bool stars){
    float y=abs(direction.y),x=direction.x/(.71f+abs(direction.z)*.31f);
    V sky=mix(rgb(0x184774),rgb(0x090d32),smooth(.012f,.343f,y));
    float wave=.111f+.057f*sinf(3.94f*x-2.11f*t)+.026f*sinf(9*x+3*t)+.018f*sinf(16*x-4*t);
    float k=x+.172f*y;
    float a=fbm(7.11f*k+1.8f*t,2*y-2*t,5);
    float b=noise(235*k+.93f*t,y*6);
    float c=noise(77*k+3*t,y*2.2f);
    float stripe=.071f+.62f*sq(c)+.21f*b;
    float h=y-wave-.139f*a;
    float glow=expf(-16.f*abs(h))*(.39f+.91f*a);
    float tail=expf(-max(0.f,h)*6.8f)*smooth(-.012f,.032f,h);
    V tint=mix(V(.031f,.878f,.479f),V(.279f,.078f,.709f),smooth(.014f,.18f,h));
    sky+=tint*(glow*.66f+tail*stripe*1.76f);
    sky+=V(.081f,.244f,.356f)*expf(-22*abs(y-.063f-.26f*noise(2*x,.36f+t)));
    V moon=norm(V(.55f,.266f,-1));
    float e=len2(direction-moon);
    sky+=V(.41f,.78f,.98f)*(.124f*expf(-e*32)+2.51f*smooth(.00101f,.00076f,e));
    if(stars){
        float sx=(x+1)*342,sy=y*342;
        uint n=uint(floorf(sx))+999*uint(floorf(sy));
        float q=rnd(n);
        if(q>.953f)sky+=V(smooth(.038f,.0001f,sq(frac(sx)-.5f)+sq(frac(sy)-.5f))*(.19f+2.18f*rnd(n+793)));
    }
    return sky;
}
inline V foot(float t,int i){
    float q=frac(3.39f*t+.5f*i+.109f);
    float s=i?1:-1;
    float drive=smooth(.02f,.64f,q)*(1-smooth(.65f,.964f,q));
    float lift=arch(.54f,.993f,q);
    float stride=.15f-.724f*drive-.084f*lift;
    return {stride,.061f+.138f*lift*lift,s*(.093f+.26f*drive)+.111f*sin(tau*(q+.06f))*s};
}
void skates(Stage& g,Pose p){
    for(float z:{-.126f,.027f}){
        g.box(p(0,-.014f,z),{.048f,.037f,.045f},carbon,p.b);
        g.rod(p(0,-.048f,z),p(0,.004f,z),.013f,steel,9);
    }
    g.box(p(0,-.046f,-.03f),{.019f,.019f,.374f},race,p.b);
    g.box(p(0,-.055f,-.031f),{.005f,.013f,.387f},steel,p.b);
    g.box(p(0,.036f,-.143f),{.049f,.009f,.06f},white,p.b);
}
// In the near forest the branch tips sag under the snow. Each ring
// turns about the trunk so the backlit gaps travel past one another.
void spruce(Stage& g,V p,float h,float span,uint seed,bool near){
    RNG r(seed);
    V lean=polar(r.f()*tau,h*r.f(.013f,.064f));
    auto stem=[&](float u){return p+Y*(u*h)+lean*(u*u);};
    M ink=near?M(0x081123,MATTE):M(0x071020,STAR);
    M fir=near?M(0x102339,MATTE)*r.f(.65f,1.42f):ink;
    M frost=near?M(0x305777,MATTE)*r.f(.45f,1.15f):ink;
    float low=r.f(.075f,.23f),full=r.f(.62f,.92f);
    int whorls=near?9+r.i(4):7;
    int branches=near?5:4;
    g.cone(p,stem(1),.015f*h,.002f,ink,5,false);
    g.cone(stem(low),stem(.97f),span*.42f,.003f,fir,6,false);
    float phase=r.f()*tau;
    for(int i=0;i<whorls;i++){
        float u=float(i)/whorls;
        float start=mix(low,.98f,u);
        float width=span*(1-sq(u)*full-u*(1-full))*(1-.5f*u);
        float a=phase+i*2.39996f;
        for(int j=0;j<branches;j++){
            float t=start+r.s()*.029f;
            V d=polar(a+tau*j/branches+r.s()*.27f,width*r.f(.71f,1.19f));
            V side=cross(d,Y);
            float sag=min(t*h*.75f,h*.04f+len(d)*r.f(.22f,.49f));
            V crown=stem(min(1.f,t+.12f-.047f*u));
            V heel=stem(max(.02f,t-sag/h*.83f));
            V tip=stem(t)+d-Y*sag;
            V mid=stem(t)+d*.68f-Y*(sag*.48f);
            M underside=ink*r.f(.73f,1.32f);
            g.tri(crown,tip,heel,underside);
            if(!near)continue;
            V outer=mid+side*.25f-Y*(sag*.44f);
            V inner=mid-side*.37f-Y*(sag*.49f);
            g.tri(mid,inner,tip,fir);
            g.tri(mid,outer,tip,ink);
            g.tri(crown,inner,mid,fir);
            g.tri(crown,outer,mid,ink);
            g.tri(heel,inner,tip,underside);
            for(int k=0;k<3;k++){
                float q=.31f+.19f*k;
                V n=mix(heel,tip,q);
                V drape=n+d*.29f+side*r.f(-.35f,.35f)-Y*(sag*r.f(.13f,.59f));
                drape.y=max(.008f,drape.y);
                g.tri(n,mix(crown,tip,q+.19f),drape,ink);
            }
            if(r.chance(.62f)){
                V v=mid+Y*(.084f*sag);
                g.tri(crown,v,inner+Y*(.08f*sag),frost*r.f(.53f,1.f));
                g.tri(v,tip,inner+Y*(.08f*sag),frost*.69f);
            }
        }
    }
}

// The lake has a chapel, an old customs house, a stilt fishery and a few
// more recent holiday homes. Pose origins sit at the foot of each building.
// Windows and cornices belong to the same 3D model as their ice images.
struct Waterfront {
    Stage& g;
    float track;
    M sill{0x436985,MATTE},snow{0x689cbb,MATTE},ice{0x335d7d,MATTE};
    M dark{0x0b1424,MATTE},slate{0x1f354b,MATTE},trim{0x325677,MATTE};
    M red{0x43202c,MATTE},oak{0x31202e,MATTE},cream{0x374e6b,MATTE};
    M amber{V(1.31f,.433f,.092f),LAMP},honey{V(1.49f,.654f,.166f),LAMP};
    M ember{V(.66f,.141f,.031f),LAMP};
    Pose lot(float x,float z,float yaw){
        return {{x-track,.0004f,z},ry(yaw)};
    }
    void block(Pose p,float x,float y,float z,V size,M m){
        g.box(p(x,y,z),size,m,p.b);
    }
    void pane(Pose f,float x,float y,float w,float h,int nx,int ny,M light,bool arch=false){
        auto panel=[&](float x,float y,float z,float w,float h,M c){
            g.panel(f(x,y,z),f.b.x*(w*.5f),Y*(h*.5f),c);
        };
        panel(x,y,.011f,w+.048f,h+.052f,dark);
        panel(x,y,.014f,w,h,light);
        if(arch){
            for(int i=0;i<9;i++){
                float a=pi*i/9,b=pi*(i+1)/9;
                for(int k=0;k<2;k++){
                    V o=f(x,y+h*.5f,.011f+.003f*k);
                    float rad=w*.5f+(k?0:.024f);
                    g.tri(o,o+f.b*xy(a,rad),o+f.b*xy(b,rad),k?light:dark);
                }
            }
            panel(x,y+h*.5f,.019f,w,.016f,oak);
        }
        for(int j=1;j<nx;j++) panel(x+w*(j/float(nx)-.5f),y,.018f,.014f,h,oak);
        for(int j=1;j<ny;j++) panel(x,y+h*(j/float(ny)-.5f),.019f,w,.014f,oak);
        block(f,x,y-h*.5f-.024f,.017f,{w+.069f,.023f,.054f},sill);
    }
    void wall(Pose p,float w,float d,float h,M m){
        block(p,0,h*.5f,0,{w,h,d},m*.65f);
        g.patch(6,7,m,[&](float u,float v,V& col){
            col*=.67f+.33f*sinf(pi*v)+.12f*u;
            return p((u-.5f)*w,v*h,d*.5f+.001f);
        });
        block(p,0,.058f,0,{w+.049f,.116f,d+.049f},slate);
        block(p,0,.119f,0,{w+.087f,.021f,d+.077f},sill);
        for(int s:{-1,1})
            block(p,s*(w*.5f-.019f),h*.5f,d*.5f,{.043f,h,.033f},dark);
        for(float i=.098f;i<w-.04f;i+=.098f)
            g.panel(p(i-w*.5f,h*.5f,d*.5f+.006f),p.b.x*.006f,Y*(h*.49f),m*1.48f);
    }
    // Snow pack goes from a thin blue ridge into a deeper cornice. Patch
    // coordinates are attached to the roof, even as the camera moves past.
    void cap(V a,V b,V c,V d,M m){
        g.patch(14,6,m,[&](float u,float v,V& col){
            float f=noise(6.2f*u+v*.68f,1.45f*v);
            col*=(.77f+.25f*f+.25f*v+.12f*sq(v));
            return mix(mix(a,b,u),mix(c,d,u),v);
        });
    }
    void ridge(Pose p,float w,float d,float h,float rise,M m,float peak=0){
        for(int side:{-1,1})
            g.tri(p(-w*.5f,h-.001f,d*.5f*side),p(w*.5f,h-.001f,d*.5f*side),
                  p(peak,h+rise,d*.5f*side),m*.87f);
        for(int s:{-1,1}){
            float dx=s*w*.5f-peak,k=.085f/abs(dx);
            V a=p(peak,h+rise,0), b=p(peak+dx*(1+k),h-rise*k,0);
            V axis=p.b.z*(d*.5f+.076f);
            V edge=(b-a)*.5f;
            V mid=(a+b)*.5f;
            g.block(mid,edge,Y*.038f,axis,dark);
            M edgeIce=s==1?ice:sill;
            g.block(mid+Y*.04f,edge,Y*.021f,axis+p.b.z*.007f,edgeIce);
            V high=a+Y*.063f,low=b+Y*.063f;
            cap(low-axis,low+axis,high-axis,high+axis,edgeIce);
            g.panel(mid+Y*.062f+p.b.z*(d*.5f+.084f),edge,Y*.009f,snow*.84f);
            g.panel(low+p.b.x*(.002f*s),axis,Y*.009f,snow*.82f);
            // The end of the roof catches little icicles.
            for(int j=0;j<22;j++){
                uint seed=j+4121*s+uint(d*704);
                V e=low-Y*.066f+axis*rs(seed+88)+p.b.x*(.003f*s);
                g.tri(e-p.b.z*.009f,e+p.b.z*.009f,e-Y*(.023f+.074f*sq(rnd(seed))),sill*.82f);
            }
        }
    }
    // A roof with hips at both ends. A zero ridge makes a spire.
    void hip(Pose p,float w,float d,float h,float rise,float ridge){
        block(p,0,h,0,{w,.073f,d},dark);
        for(int s:{-1,1}){
            V a=p(-w*.5f,h+.02f,d*.5f*s),b=p(w*.5f,h+.02f,d*.5f*s);
            V c=p(ridge*.5f,h+rise,0),e=p(-ridge*.5f,h+rise,0);
            if(ridge>0)cap(a,b,e,c,s==1?ice:trim);
            else g.tri(a,b,c,ice);
            g.tri(p(s*w*.5f,h+.02f,-d*.5f),p(s*w*.5f,h+.02f,d*.5f),p(s*ridge*.5f,h+rise,0),s==1?slate:sill);
            block(p,0,h+.023f,s*d*.5f,{w,.027f,.033f},snow);
        }
    }
    void chimney(Pose p,float x,float z,float top,float w=.134f){
        block(p,x,top-.291f,z,{w,.582f,w},slate);
        block(p,x,top-.023f,z,{w+.03f,.069f,w+.027f},dark);
        block(p,x,top+.017f,z,{w+.042f,.026f,w+.05f},snow);
    }
    void jetty(Pose p,float w,float d){
        int posts=2+int(w/.59f);
        for(int i=0;i<posts;i++){
            float q=(i/float(posts-1)-.5f)*w;
            block(p,q,.137f,0,{.052f,.274f,.055f},dark);
            block(p,q,.28f,0,{.071f,.024f,.072f},snow);
        }
        block(p,0,.121f,-d*.5f-.004f,{w+.098f,.051f,d},oak);
        block(p,0,.155f,-d*.5f-.004f,{w+.112f,.016f,d},ice);
    }
    void cabin(Pose p,float w,float d,float h,float rise,M m,int type){
        if(!g.visible(p.p,2.6f))return;
        wall(p,w,d,h,m);
        Pose f=p.moved({0,0,d*.5f});
        if(type==0){
            hip(p,w+.147f,d+.131f,h,rise,w*.47f);
            pane(f,.082f,h*.55f,.377f,h*.37f,3,1,m.c.x>m.c.z?amber*.77f:honey*.68f);
            block(f,-w*.33f,h*.40f,.015f,{.167f,h*.8f,.031f},dark);
            chimney(p,-w*.32f,-.12f,h+rise+.18f,.099f);
        }else if(type==1){
            ridge(p,w,d,h,rise,m,w*.18f);
            pane(f,w*.21f,h*.58f,.118f,.143f,1,1,ember);
            block(f,-w*.137f,h*.442f,.012f,{w*.39f,h*.89f,.028f},dark);
            block(f,-w*.137f,h*.442f,.03f,{.019f,h*.89f,.018f},trim);
        }else{
            ridge(p,w,d,h,rise,m);
            pane(f,0,h+.12f,.126f,.156f,1,1,honey);
            pane(f,-w*.17f,h*.57f,w*.24f,h*.41f,2,2,amber);
            block(f,w*.197f,h*.47f,.003f,{w*.206f,h*.71f,.022f},dark);
            pane(f.moved({0,0,.016f}),w*.197f,h*.6f,w*.115f,h*.239f,1,1,ember);
            g.bar(f(-w*.31f,h+.037f,.013f),f(w*.31f,h+.037f,.013f),.037f,.039f,dark,Y);
            chimney(p,-w*.25f,.114f,h+rise*.96f,.112f);
        }
        for(int s:{-1,1}){
            Pose side=p.moved({s*w*.5f,0,0},ry(s*pi*.5f));
            pane(side,0,h*.53f,.169f,h*.39f,2,1,type==2?amber*.47f:slate);
        }
    }
    void lodge(Pose p,bool manor){
        if(!g.visible(p.p,3.2f))return;
        float w=manor?2.12f:1.69f,h=manor?1.114f:1.007f;
        M colour=manor?cream:red;
        wall(p,w,.89f,h,colour);
        Pose f=p.moved({0,0,.445f});
        if(manor){
            hip(p,w+.23f,1.16f,h,.462f,w*.63f);
            for(int s:{-1,1}){
                Pose dormer=p.moved({.55f*s,h+.051f,.34f});
                wall(dormer,.276f,.32f,.208f,oak);
                ridge(dormer,.276f,.32f,.208f,.146f,oak);
                pane(dormer.moved({0,0,.16f}),0,.131f,.143f,.131f,2,1,s>0?ember:slate);
                chimney(p,.87f*s,-.103f,1.72f,.16f);
            }
        }else{
            ridge(p,w,.89f,h,.55f,oak);
            pane(f,0,h+.178f,.206f,.164f,2,1,honey);
            chimney(p,.576f,-.11f,1.498f);
        }
        for(int j=0;j<5;j++){
            float x=(j-2)*w*.192f;
            pane(f,x,.842f,.148f,.198f,2,2,(j==1||j==4)?slate:(manor?amber:ember));
            if(j==2)continue;
            pane(f,x,.377f,.17f,.234f,2,2,j==3?ember:j==0&&!manor?slate:honey*.77f);
        }
        for(int s:{-1,1}){
            Pose side=p.moved({s*w*.5f,0,0},ry(s*pi*.5f));
            for(int j:{-1,1}){
                pane(side,j*.216f,.841f,.165f,.201f,2,1,j*s<0?slate:ember);
                pane(side,j*.216f,.378f,.186f,.204f,2,1,j>0?amber*.72f:slate);
            }
        }
        block(f,0,.302f,.014f,{.21f,.436f,.031f},dark);
        pane(f.moved({0,0,.031f}),0,.412f,.115f,.17f,1,1,ember);
        block(f,0,.611f,.133f,{w+.15f,.071f,.379f},dark);
        g.box(f(0,.66f,.121f),{w+.175f,.046f,.414f},sill,p.b*rx(.22f));
        block(f,0,.114f,.154f,{w+.084f,.097f,.371f},slate);
        for(int i=0;i<6;i++)
            block(f,(i*.2f-.5f)*w,.367f,.269f,{.036f,.442f,.04f},dark);
        jetty(f.moved({0,0,.451f}),w+.052f,.415f);
    }
    void chapel(Pose p){
        if(!g.visible(p.p,3.6f))return;
        wall(p,1.704f,.843f,.806f,red);
        ridge(p.moved(O,ry(-pi*.5f)),.843f,1.704f,.806f,.523f,red);
        for(int i=0;i<4;i++)
            pane(p.moved({0,0,.422f}),-.232f+.279f*i,.45f,.115f,.298f,1,2,i==2?amber*.66f:honey*.75f,true);
        Pose apse=p.moved({.963f,0,-.043f});
        wall(apse,.461f,.65f,.558f,oak);
        hip(apse,.567f,.734f,.561f,.341f,.148f);
        pane(apse.moved({0,0,.325f}),.043f,.326f,.103f,.148f,1,1,ember,true);
        Pose b=p.moved({-.649f,0,.269f});
        wall(b,.558f,.57f,1.334f,slate);
        block(b,0,1.208f,0,{.619f,.084f,.628f},dark);
        hip(b,.742f,.761f,1.272f,.233f,.121f);
        block(b,0,1.542f,0,{.359f,.43f,.359f},oak);
        for(int j=0;j<4;j++){
            Pose f=b.moved(O,ry(j*pi*.5f));
            for(int s:{-1,1})
                pane(f.moved({0,0,.18f}),s*.072f,1.579f,.071f,.153f,1,1,ember,true);
            if(j)continue;
            V centre=f(0,.994f,.295f);
            g.rod(centre,centre+f.b.z*.019f,.151f,dark,20);
            g.rod(centre+f.b.z*.017f,centre+f.b.z*.027f,.116f,honey*.82f,20);
            g.bar(f(0,.994f,.333f),f(.064f,1.041f,.333f),.015f,.017f,oak);
            g.bar(f(0,.994f,.333f),f(-.013f,1.084f,.333f),.015f,.017f,oak);
        }
        hip(b,.514f,.514f,1.735f,.417f,0);
        g.rod(b(0,2.102f,0),b(0,2.271f,0),.012f,dark,5);
        g.orb(b(0,2.189f,0),.029f,honey*.53f,7);
        Pose door=b.moved({0,0,.363f});
        wall(door,.381f,.212f,.467f,oak);
        ridge(door,.381f,.212f,.467f,.218f,oak);
        pane(door.moved({0,0,.106f}),0,.263f,.15f,.218f,2,1,ember,true);
        for(int i=0;i<3;i++)
            block(door,0,.029f+.037f*i,.227f-.053f*i,{.464f,.045f,.116f},sill);
    }
    void fishery(Pose p){
        if(!g.visible(p.p,3.12f))return;
        jetty(p.moved({.131f,0,.926f}),2.377f,1.559f);
        Pose loft=p.moved({0,.154f,0});
        wall(loft,1.426f,1.014f,.62f,red);
        ridge(loft,1.426f,1.014f,.62f,.424f,red,.143f);
        Pose f=loft.moved({0,0,.507f});
        block(f,-.158f,.255f,.027f,{.836f,.512f,.046f},dark);
        for(int j=0;j<2;j++){
            float x=j*.398f-.357f;
            block(f,x,.241f,.059f,{.379f,.477f,.026f},oak);
            float sign=j?-1:1;
            g.bar(f(x-.158f*sign,.048f,.087f),f(x+.158f*sign,.271f,.087f),.027f,.024f,trim);
            block(f,x,.038f,.085f,{.353f,.028f,.019f},trim);
            pane(f.moved({0,0,.073f}),x,.366f,.287f,.101f,2,1,j?amber:ember);
        }
        pane(f,.474f,.343f,.181f,.237f,2,2,honey);
        pane(f,.111f,.725f,.235f,.125f,3,1,slate);
        Pose side=loft.moved({.713f,0,0},ry(pi*.5f));
        pane(side,0,.337f,.727f,.183f,5,1,amber*.87f);
        Pose annex=p.moved({.982f,.153f,-.073f});
        wall(annex,.576f,.776f,.423f,slate);
        g.box(annex(0,.509f,0),{.73f,.072f,.872f},sill,annex.b*rz(-.267f));
        g.tri(annex(-.288f,.415f,.388f),annex(.288f,.415f,.388f),annex(-.288f,.586f,.388f),slate);
        pane(annex.moved({0,0,.389f}),.019f,.241f,.261f,.129f,2,1,ember);
        for(int j=0;j<2;j++){
            float x=j?1.117f:-.921f;
            block(p,x,.388f,.859f,{.037f,.627f,.038f},dark);
            block(p,x,.693f,.86f,{.043f,.035f,.216f},slate);
            block(p,x,.614f,.942f,{.064f,.102f,.071f},amber);
            block(p,x,.559f,.942f,{.098f,.017f,.085f},slate);
            block(p,x,.665f,.942f,{.101f,.023f,.101f},dark);
        }
    }
    void signalHouse(Pose p){
        if(!g.visible(p.p,2.91f))return;
        wall(p,1.68f,.81f,.531f,slate);
        hip(p,1.894f,1.002f,.548f,.303f,1.107f);
        Pose f=p.moved({0,0,.405f});
        pane(f,-.123f,.305f,.434f,.171f,3,1,amber);
        pane(f,.468f,.305f,.375f,.171f,3,1,honey*.83f);
        chimney(p,.548f,-.089f,1.062f,.118f);
        Pose tower=p.moved({-.579f,0,.149f});
        wall(tower,.516f,.652f,.979f,oak);
        block(tower,0,.942f,0,{.657f,.059f,.767f},dark);
        block(tower,0,.981f,0,{.709f,.019f,.8f},sill);
        for(int j=0;j<4;j++){
            Pose a=tower.moved(O,ry(j*pi*.5f));
            float reach=j%2?.232f:.286f;
            float w=j%2?.575f:.467f;
            block(a,0,1.109f,reach,{w,.237f,.021f},dark);
            pane(a.moved({0,0,reach+.012f}),0,1.112f,w-.04f,.166f,4,1,j?amber*.77f:honey);
        }
        hip(tower,.682f,.836f,1.239f,.181f,.139f);
        block(tower,0,1.548f,0,{.019f,.435f,.021f},dark);
        g.tri(tower(0,1.748f,0),tower(-.271f,1.696f,.043f),tower(0,1.636f,0),red);
        block(tower,0,.327f,.326f,{.214f,.427f,.049f},dark);
        pane(tower.moved({0,0,.354f}),0,.427f,.131f,.127f,2,1,ember);
        pane(tower.moved({0,0,.326f}),0,.741f,.119f,.093f,1,1,slate);
        jetty(p.moved({-.042f,0,.849f}),2.28f,.478f);
        for(int j=0;j<2;j++)block(p,.498f,.189f+j*.101f,.752f,{.786f,.028f,.027f},oak);
        for(int i=0;i<4;i++)block(p,.13f+i*.256f,.219f,.757f,{.036f,.252f,.035f},slate);
    }
    void build(){
        cabin(lot(-13.55f,-9.13f,.36f),1.38f,.82f,.638f,.317f,red,0);
        cabin(lot(-11.82f,-9.63f,-.37f),.81f,.72f,.452f,.282f,slate,1);
        cabin(lot(-7.17f,-9.64f,.298f),1.856f,1.076f,.541f,.358f,red,0);
        cabin(lot(-6.776f,-8.927f,.298f),.904f,.689f,.74f,.435f,cream,2);
        cabin(lot(-4.9f,-9.46f,-.31f),.86f,.661f,.506f,.63f,oak,2);
        cabin(lot(-.62f,-9.62f,.53f),1.051f,.93f,.553f,.319f,slate,1);
        signalHouse(lot(2.36f,-9.67f,.22f));
        cabin(lot(6.822f,-9.43f,.179f),1.122f,.852f,.691f,.717f,red,2);
        cabin(lot(8.362f,-9.82f,-.23f),.911f,.78f,.445f,.312f,oak,1);
        lodge(lot(12.88f,-9.32f,-.326f),true);
        cabin(lot(17.59f,-9.86f,.386f),1.593f,.87f,.514f,.37f,slate,0);
        chapel(lot(22.19f,-9.49f,-.253f));
        cabin(lot(24.28f,-9.879f,-.52f),.844f,.623f,.422f,.217f,oak,1);
        fishery(lot(28.324f,-9.08f,-.341f));
        cabin(lot(31.07f,-9.94f,.688f),.867f,.755f,.517f,.59f,slate,2);
        lodge(lot(34.97f,-9.71f,.375f),false);
        cabin(lot(36.9f,-9.49f,-.072f),.811f,.78f,.458f,.263f,red,1);
        cabin(lot(40.166f,-9.62f,-.216f),1.772f,.876f,.624f,.32f,oak,0);
        cabin(lot(43.64f,-9.85f,.389f),1.035f,.867f,.671f,.832f,red,2);
        // The hummocks break the dark tree line into small tongues of snow.
        for(int j=0;j<112;j++){
            V p(-16.f+.588f*j-track,.014f,-10.17f+.11f*rs(33+j));
            if(!g.visible(p,1.3f))continue;
            float w=.485f+.337f*rnd(199+j),h=.092f+.225f*rnd(9198+j);
            V a=p-X*w,b=p+X*w,c=p+V(.33f*rs(543+j),h,-.34f);
            g.tri(a,b,c,trim*(.43f+.62f*rnd(253+j)));
            g.tri(a,c,mix(c,a,.62f)+Y*h*.113f,sill);
        }
        // Small groups growing at the water's edge, some obscuring buildings.
        int j=0;
        for(float x:{-10.36f,-10.01f,-5.85f,-2.34f,.58f,4.32f,4.65f,5.749f,9.62f,10.11f,11.83f,
                     14.29f,15.79f,16.12f,18.74f,20.59f,23.82f,25.22f,26.53f,26.87f,
                     29.98f,32.57f,32.858f,33.97f,37.76f,38.93f,41.43f,41.85f}){
            j++;
            V p(x-track,.005f,-8.76f+.334f*rs(227+j));
            if(!g.visible(p,2.6f))continue;
            float h=.613f+1.426f*rnd(877+j);
            spruce(g,p,h,h*(.133f+.11f*rnd(29+j)),8730+113*j,true);
        }
    }
};

void film(Stage& g){
    float t=g.time,beat=tau*(3.39f*t+.109f);
    float x=29*t+5*t*t;
    g.cam.eye={1.31f-1.74f*t,.291f+.142f*t,2.363f+.46f*sq(cosf(pi*t))};
    g.cam.look={.303f-.271f*t,.682f-.038f*t,-.22f};g.cam.fov=37.1f+3.9f*sin(pi*t);
    g.cam.roll=.027f*cosf(beat);g.cam.set(g.w,g.h);
    auto& l=g.light;
    l.sun=norm({.44f,.32f,-.851f});l.key={.77f,1.49f,1.92f};
    l.sky={.092f,.21f,.34f};l.bounce={.121f,.169f,.312f};l.rim={.119f,.972f,.931f};
    l.fog=.034f;l.fogstart=2.23f;l.haze={.028f,.079f,.173f};
    l.center={0,.57f,0};l.shadowSpan=3.09f;l.shadowResolution=768;
    l.exposure=.996f;l.bloom=.27f;l.saturation=1.17f;l.ao=.5f;
    g.backdrop=[=](V d,float u,float v){return aurora(d,t,true);};
    g.lamp({-.71f,1.11f,1.06f},V(.298f,.096f,.058f),.53f);
    g.lamp({1.02f,.64f,.98f},V(.163f,.205f,.291f),.427f);
    // Track the ice. Trees move in the opposite direction and pass at depth.
    RNG rng(116);
    for(int i=0;i<490;i++){
        float z=rng.f(-33,-11.8f),xx=rng.f(-104,102)-x;
        float h=rng.f(.71f,2.47f);
        float r=rng.f(.23f,.58f);
        V p(xx,0,z);
        if(!g.visible(p,h))continue;
        spruce(g,p,h,r,77904+613*i,false);
    }
    uint lower=g.at();
    hills(g,{-x*.31f,-7.34f,-68},229,4.8f,13.03f,rgb(0x040f28),rgb(0x132744),743,.64f,364);
    hills(g,{-x*.24f,-7.84f,-93},281,6.2f,16.34f,rgb(0x264362),rgb(0x304879),478,.96f,504);
    for(uint i=lower;i<g.at();i++)g.ver[i].p.y=max(.001f,g.ver[i].p.y);
    Waterfront{g,x}.build();
    for(int i=0;i<231;i++){
        V p(-37+i*.396f+.131f*rs(215+i)-x,0,-11.65f-.817f*rnd(i+363));
        float h=.845f+1.521f*rnd(i+701);
        if(!g.visible(p,h))continue;
        spruce(g,p,h,.293f+.157f*rnd(i+1202),851+607*i,true);
    }
    for(int i=0;i<63;i++){
        V p(-39+i*1.54f-x,.16f+rnd(i+41)*.293f,-18);
        g.orb(p,rng.f(.023f,.062f),M(V(2.1f,1.16f,.39f),LAMP),6);
    }
    Costume c;c.dress=LEOTARD;c.hairdo=BLANK;c.cuffs=false;c.build=.998f;
    c.cloth=M(0xd42c12,SILK);c.pants=M(0x102647,SILK);c.belt=carbon;c.inner=c.cloth;
    c.lapel=race;c.boots=false;c.shoe=carbon;c.gloves=true;c.glove=M(0x20212e,LEATHER);
    Rig r;
    float shift=.116f*sinf(beat+1.77f);
    float low=.061f*arch(.242f,.726f,t);
    r.root={{-.038f,.716f+.036f*cosf(beat*2)-low,shift},ry(-pi*.5f)};
    r.chest=rx(-1.048f-.071f*sinf(beat*2)-low)*ry(.246f*sinf(beat))*rz(.173f*cosf(beat));
    r.lunge={shift*.35f,-.102f,-.196f};
    r.head=rx(.91f+.067f*cosf(beat*2))*ry(-.167f+.11f*sinf(beat));
    for(int i=0;i<2;i++){
        float sign=i?1:-1,q=frac(beat/tau+.5f*i);
        float skating=arch(.54f,.993f,q);
        r.foot[i]={foot(t,i),ry(-pi*.5f-sign*(.043f+.279f*sq(sinf(q*pi))))*rx(-.36f*skating)};
        r.kneehint[i]=X+Z*sign*.47f;
        skates(g,r.foot[i]);
        float stroke=-sign*cosf(beat-.48f);
        float push=.71f*stroke-.221f;
        V direction=unit(V(push,-.63f+.427f*sq(stroke),.16f*sign));
        V target=r.shoulder(sign*c.shoulder)+direction*(.511f-.113f*smooth(-.29f,.257f,stroke));
        V wrist=target+Y*(.215f*sq(max(0.f,stroke)))+X*(.045f*stroke);
        r.hand[i]={wrist,unit(V(stroke,-.29f+.4f*stroke,.12f*sign)),-Z*sign,.43f};
        r.elbowhint[i]=-X-Y*.51f+Z*sign*.36f;
    }
    Tailor tailor(g);tailor.actor(r,c);
    g.ball(r.hip()+Y*.029f,{.174f,.143f,.154f},c.pants,r.bottom()*rx(-.61f),24);
    // The sewn side chevrons follow the flexing torso.
    for(int sign:{-1,1}){
        V a=r.hip()+r.root.b.x*(.143f*sign);
        V b=r.bust()(.139f*sign,.032f,.077f);
        V d=r.shoulder(.149f*sign)+r.top().z*.096f;
        g.curve(a,b,d,.011f,white,12,7);
    }
    // One-piece aerodynamic hood and slightly convex visor.
    Pose head=r.skull();
    g.ball(head.p,{.11f,.139f,.122f},carbon,head.b,28);
    g.ball(head(0,.052f,.052f),{.12f,.113f,.187f},white,head.b*rx(-.02f),26);
    g.ball(head(0,-.005f,-.059f),{.121f,.067f,.099f},glass,head.b*rx(.11f),32);
    g.ball(head(0,-.067f,-.066f),{.093f,.068f,.080f},race,head.b,22);
    for(int i=0;i<2;i++){
        float sign=i?1:-1;
        g.rod(head(.112f*sign,.004f,.022f),head(.124f*sign,.004f,.022f),.04f,carbon,15);
        g.rod(head(.12f*sign,.004f,.022f),head(.129f*sign,.004f,.022f),.028f,race,15);
        g.curve(head(.064f*sign,.111f,-.061f),head(.129f*sign,.131f,.071f),head(.051f*sign,.083f,.205f),.011f,carbon,12,6,.006f);
        V shoulder=r.shoulder(sign*c.shoulder),elbow=r.elbow(i,c.shoulder);
        for(int k=0;k<3;k++){
            float q=.33f+.112f*k;
            g.rod(mix(shoulder,elbow,q),mix(shoulder,elbow,q+.062f),.076f,k==1?carbon:white,17);
        }
    }
    g.shader=[=](V p,V n,V view,Surface m,V col,float u,float v){
        if(m==GLASS){
            V refl=n*(2*dot(n,view))-view;
            return col*.37f+aurora(refl,t,false)*1.36f;
        }
        return col;
    };
    reflectWorld(g);
    g.post=[=](Stage& f){
        waterPlane(f,[&](V p,V ray,auto offset){
            float q=p.x+x;
            float cracks=noise(q*1.14f,p.z*43.3f)-.5f;
            float scar=noise(q*5.8f,p.z*128.31f);
            V refl=offset(.56f*cracks,cracks*3.f+2.1f*(scar-.5f));
            // Uncovered rays see the sky reflected across the tangent plane.
            float F=.301f+.57f*sq(1-clamp(-norm(ray).y));
            V base=mix(rgb(0x081735),rgb(0x2b668c),.43f+.28f*cracks+.17f*scar);
            float cuts=smooth(.84f,.993f,scar)+smooth(.943f,.999f,noise(q*.73f,p.z*417.f));
            V ice=mix(base,refl,F)+V(.091f,.214f,.33f)*cuts;
            float shadow=expf(-sq(p.x*1.37f)-sq((p.z-shift)*4));
            return ice*(1-.39f*shadow);
        });
    };
    for(int i=0;i<638;i++){
        int footID=i%2;
        RNG spray(453729+i*48);
        float age=.489f*frac(spray.f()+t*12.27f),past=t-age*.167f;
        float q=frac(3.39f*past+.5f*footID+.109f);
        V source=foot(past,footID);
        float force=pulse(.14f,.43f,.64f,.7f,q);
        if(!force)continue;
        V p=source+V(-age*(5.47f+1.7f*t),age*spray.f(.16f,1.21f)-age*age*2.76f,age*spray.s()*.66f)-Y*.04f;
        if(p.y<.002f)continue;
        g.glow(p,spray.f(.001f,.0054f),V(.57f,1.34f,1.91f)*(force*spray.f()),.62f,-X*(.014f+.081f*age));
    }
}
}
