#pragma once
#include "journey.hpp"

inline void screw(Stage& g,V p,float r,Basis b,M metal,float angle){
    g.ball(p,{r,r,.51f*r},metal,b,15);
    g.panel(p+b.z*(.489f*r),b*xy(angle,.663f*r),b*xy(angle+pi/2,.104f*r),smoke);
}
void Shot::cabin(){
    auto& s=g;
    M wall(0x204452,OAK),black(0x101524,LEATHER),copper(0xbf7735,BRASS);
    // A real hole, shared by all 48 projected mattes. Profile sections
    // are spun about the optical axis, with a rolled brass inside lip.
    auto turned=[&](float r0,float z0,float r1,float z1,M m,int n=180){
        s.patch(n,1,m,[&](float u,float v,V& col){
            float a=u*tau,r=mix(r0,r1,v);
            return port+xy(a,r)+Z*mix(z0,z1,v);
        },true);
    };
    turned(hole,0,hole,.009f,bronze);
    turned(hole,.009f,.106f,.012f,gilt);
    turned(.106f,.012f,.113f,.011f,black);
    turned(.113f,.011f,.116f,.013f,gilt);
    turned(.116f,.013f,.138f,.008f,copper);
    turned(.138f,.008f,.143f,.003f,gilt);
    turned(.143f,.003f,.144f,-.003f,bronze);
    turned(.142f,-.002f,.149f,-.002f,black);
    turned(.146f,-.003f,1.28f,-.003f,wall);
    for(float r:{.1025f,.107f,.115f,.1177f,.134f,.139f,.144f}){
        float k=r<.12f?.012f:r>.143f?.002f:.008f;
        s.ring(port+Z*k,Z,r,r<.104f?.00182f:.00124f,r<.12f?brightGold:gilt,160,9);
    }
    for(int i=0;i<24;i++){
        float a=tau*i/24+pi/24;
        V p=port+xy(a,.126f)+Z*.011f;
        if(i%3==0){
            s.rod(p-Z*.003f,p+Z*.003f,.0064f,bronze,8);
            s.rod(p+Z*.003f,p+Z*.0061f,.0053f,gilt,6);
            screw(s,p+Z*.006f,.0034f,{},brightGold,a*6.71f);
        }else screw(s,p,.0037f,{},brightGold,a*5.91f);
    }
    for(int side:{-1,1}){
        V p=port+X*(side*.146f);
        s.box(p+Z*.001f,{.036f,.059f,.013f},bronze);
        s.box(p+Z*.006f,{.029f,.054f,.009f},copper);
        for(float h:{-.021f,.021f})screw(s,p+Z*.011f+Y*h,.004f,{},brightGold,side*h*273);
        for(int i=-1;i<=1;i++){
            float h=.016f*i;
            V c=p+Y*h+Z*.0205f;
            s.rod(c-Y*.00755f,c+Y*.00755f,.0093f,i?gilt:bronze,18);
            s.ring(c+Y*.006f,Y,.0091f,.0008f,brightGold,16);
        }
        if(side>0){
            s.rod(p+Z*.0205f,p+Z*.033f,.004f,brightGold);
            s.rod(p+Z*.033f,p+V(.046f,-.023f,.035f),.0045f,gilt);
            s.spindle(p+V(.017f,-.0085f,.034f),p+V(.063f,-.032f,.036f),.0077f,.0084f,board,Y);
        }
    }
    for(int i=-6;i<=6;i++){
        float x=port.x+.084f*i+.027f;
        float gap=sqrtf(max(0.f,sq(.147f)-sq(x-port.x)));
        for(int side:{-1,1}){
            V a={x,port.y+side*gap,port.z-.0029f};
            V b=a+Y*side*.574f;
            s.rod(a,b,.00132f,black,6);
            s.rod(a+X*.0021f,b+X*.0021f,.00123f,M(0x396471,OAK),6);
        }
    }
    for(float h:{.117f,.145f,.507f}){
        s.box({0,h,port.z-.0002f},{1.56f,.023f,.022f},M(0x1b303f,OAK));
        s.rod({-.74f,h+.009f,port.z+.011f},{.74f,h+.009f,port.z+.011f},.0028f,gilt);
    }
    // The porthole chain catches blue moonlight.
    for(int j=0;j<38;j++){
        float u=j/37.f;
        V p=port+V(.187f+.074f*u,-.156f+.391f*u,.018f+.01f*sin(pi*u));
        s.tube(16,6,j%3?bronze:gilt,[&](float t,float& rad,V&){
            rad=.00121f;
            return p+ry(j%2?1.09f:-.41f)*V(.00473f*cosf(tau*t),.00777f*sinf(tau*t),0);
        });
    }
}

inline void lantern(Stage& g,V p,float f){
    auto c=[&](float y){return p+Y*y;};
    M base(0x214148,ENAMEL),bell(0xa86129,BRASS),wick(0x201727,LEATHER);
    g.lathe({p,{}},{{0,.042f,.042f},{.002f,.048f,.048f},{.006f,.048f,.048f},{.009f,.044f,.044f},
        {.011f,.038f,.038f},{.013f,.034f,.034f},{.016f,.035f,.035f},{.019f,.038f,.038f},
        {.028f,.037f,.037f},{.039f,.032f,.032f},{.045f,.021f,.021f},{.049f,.017f,.017f},
        {.052f,.015f,.015f},{.053f,.004f,.004f}},base,56);
    for(auto [h,r]:{std::pair{.004f,.047f},{.009f,.044f},{.014f,.035f},{.019f,.038f},
             {.034f,.035f},{.045f,.021f},{.05f,.017f}}){
        g.ring(c(h),Y,r,.00223f,gilt,44,10);
    }
    g.cone(c(.049f),c(.073f),.016f,.022f,bell,48);
    for(float h:{.053f,.067f,.073f})g.ring(c(h),Y,h<.063f?.0175f:.022f,.00226f,brightGold,42);
    for(int i=0;i<30;i++){
        V v=polar(tau*i/30,.0199f);
        g.spindle(c(.057f)+v*.938f,c(.064f)+v*1.015f,.00159f,.0009f,wick,cross(v,Y),8);
    }
    g.rod(c(.059f),c(.059f)+X*.035f,.0022f,gilt);
    g.rod(c(.059f)+X*.034f,c(.059f)+X*.039f,.009f,gilt,28);
    g.ring(c(.059f)+X*.039f,X,.0068f,.00061f,brightGold,29,7);
    g.rod(c(.059f)+X*.039f,c(.059f)+X*.0395f,.0062f,bronze,28);
    screw(g,c(.059f)+X*.0397f,.0032f,ry(pi/2),gilt,.835f);
    for(int i=0;i<21;i++){
        V v=ry(pi/2)*xy(tau*i/21,.009f);
        g.rod(c(.059f)+v+X*.034f,c(.059f)+v+X*.039f,.00074f,brightGold,5,false);
    }
    g.cone(c(.072f),c(.08f),.018f,.009f,brightGold,36);
    g.rod(c(.08f),c(.086f),.0045f,wick);
    float pulse=(1+.039f*sinf(f*1.11f)+.043f*sinf(f*.472f))*(1-.17f*smooth(74,98,f));
    float reach=.042f*pulse;
    g.patch(36,33,M(shine(5),FIRE),[&](float u,float v,V& col){
        float r=.0094f*powf(max(0.f,sinf(v*pi)),.729f)*(1.19f-v*.82f);
        float heat=.58f+.42f*sq(sinf(u*2*pi));
        col=mix(V(1.3f,.19f,.009f),V(10,5.3f,.932f),smooth(.0f,.32f,v))*heat;
        col*=1-.58f*smooth(.51f,.95f,v);
        return c(.082f+v*reach)+polar(u*tau,r)+X*(.0031f*v*v*sinf(.451f*f+4*v));
    },true);
    for(int i=0;i<4;i++){
        float a=pi*.25f+pi*.5f*i;
        g.tube(29,8,gilt,[&](float u,float& w,V& tint){
            w=.00126f;
            return c(.069f+.105f*u)+polar(a,.022f+.0115f*arch(-.035f,.955f,u)-.005f*u);
        });
    }
    // Fine hot edges of a glass chimney, leaving the middle fully clear.
    for(float h:{.073f,.157f,.166f,.171f})g.ring(c(h),Y,h<.16f?.022f:.020f,.00131f,gilt,36);
    for(float a:{.053f,.143f,.212f,2.421f,2.765f,2.92f,3.01f}){
        g.tube(27,4,M(shine(a>.1f&&a<2.5f?1.11f:2.22f),LAMP),[&](float u,float& w,V& tint){
            w=(a<.2f||a>2.99f?.00039f:.00026f)*sinf(pi*u);
            return c(.078f+.081f*u)+polar(a,.022f+.0126f*arch(-.051f,.967f,u)-.004f*u);
        });
    }
    g.lathe({p,{}},{{.161f,.024f,.024f},{.164f,.026f,.026f},{.172f,.023f,.023f},
       {.179f,.013f,.013f},{.186f,.012f,.012f},{.19f,.003f,.003f}},bell,40);
    g.orb(c(.189f),.0047f,gilt,16);
    g.ring(c(.206f),Z,.015f,.0019f,gilt);
    g.lamp(c(.096f),warm(.0119f*pulse),.058f);
    g.glow(c(.099f),.081f,warm(.273f*pulse));
    g.glow(c(.101f),.029f,warm(1.28f*pulse));
}

inline void compass(Stage& g,Pose p){
    V c=p.p;
    g.cone(c,c+Y*.012f,.039f,.036f,bronze,54);
    g.rod(c+Y*.012f,c+Y*.013f,.0348f,M(0x123344,ENAMEL),54);
    for(float y:{.003f,.008f,.013f,.015f})g.ring(c+Y*y,Y,.037f-.001f*(y>.01f),.0018f,gilt,72,9);
    for(float r:{.031f,.026f,.019f})g.ring(c+Y*.0134f,Y,r,.00036f,gilt,64,5);
    for(int j=0;j<80;j++){
        float a=tau*j/80;
        V side=p.b*polar(a),d=cross(Y,side);
        V foot=c+Y*.0134f+side*.031f;
        g.panel(foot,d*.0004f,side*(j%5?.0014f:.0032f),cream);
        if(j%10==0){
            V tip=c+Y*.01333f;
            g.tri(tip,tip+side*(j%20?.017f:.025f),tip+side*.007f+d*.0047f,gilt);
            g.tri(tip,tip+side*(j%20?.017f:.025f),tip+side*.007f-d*.0047f,cream);
        }
    }
    for(int i:{-1,1}){
        V side=polar(.693f,float(i));
        V k=c+Y*.0159f;
        g.tri(k+cross(Y,side)*.0034f,k-cross(Y,side)*.0034f,k+side*.028f,i>0?coral:brightGold);
    }
    g.orb(c+Y*.016f,.0034f,gilt,16);
    g.ring(c+V(-.029f,.007f,-.033f),Y,.009f,.0021f,gilt);
}

inline void quill(Stage& g,V p){
    M glass(0x092534,GLASS);
    g.lathe({p,{}},{{0,.025f,.025f},{.004f,.027f,.027f},{.026f,.027f,.027f},
        {.032f,.026f,.026f},{.039f,.013f,.013f},{.048f,.012f,.012f}},
        glass,8);
    g.ring(p+Y*.029f,Y,.026f,.00155f,gilt,8);
    g.ring(p+Y*.044f,Y,.013f,.0029f,gilt,14);
    g.rod(p+Y*.043f,p+Y*.044f,.013f,smoke);
    auto point=[&](float v){return p+V(.047f*v+.035f*v*v,.043f+.13f*v,-.045f*v);};
    g.curve(point(0),point(.46f),point(1),.00173f,cream,24,7,.00024f);
    for(int side:{-1,1}){
        RNG rng(7125+side);
        for(int i=0;i<41;i++){
            float v=.242f+.733f*i/40;
            float r=.0198f*arch(.19f,1,v)*(side==1?1.f:.64f)*rng.f(.86f,1.03f);
            float curl=.094f+.052f*rs(718+i);
            auto tip=[&](float q,float k){
                return bez(point(q),point(q)+X*(r*.56f*side)+Y*.003f,
                           point(q)+V(r*side,r*(.67f+curl),-.012f*arch(.15f,1,q)),k);
            };
            M feather(mix(rgb(0x547d90),rgb(0xe4ede3),smooth(.23f,.9f,v)),PAPER);
            g.patch(3,1,feather,[&](float a,float b,V& col){
                col*=.88f+.19f*b;
                return tip(v+.021f*b,a);
            });
        }
    }
}

void Shot::desk(){
    g.box({0,-.021f,.116f},{1.1f,.032f,.76f},board);
    for(int i=0;i<11;i++){
        float z=-.207f+i*.061f;
        M wood(mix(rgb(0x673722),rgb(0x512719),rnd(646+i)),TEAK);
        g.box({0,-.007f,z},{1.13f,.0138f,.061f},wood);
        // Rounded lip and the narrow dark groove between the planks.
        g.panel(V(0,-.000062f,z-.03049f),X*.54f,Z*.000204f,wood*.679f);

    }
    lantern(g,{-.164f,0,.021f},f);
    compass(g,{{-.108f,0,.145f},ry(-.23f)});
    quill(g,{.139f,.001f,-.079f});
    // A pair of much-handled logs sit face down beneath the inkwell.
    for(int i=0;i<3;i++){
        Pose book{{.081f,.007f+i*.019f,-.153f},ry(.051f+.196f*rs(i+35))};
        M cover(i==1?0x54262c:0x193844,LEATHER);
        g.box(book.p,{.178f,.014f,.092f},M(0xd7ae78,PAPER),book.b);
        for(int d:{-1,1})g.box(book(0,d*.008f,0),{.182f,.0027f,.095f},cover,book.b);
        g.rod(book(-.092f,0,.045f),book(.092f,0,.045f),.0098f,cover,18);
        g.box(book(0,0,.0548f),{.041f,.0109f,.0008f},M(0x733025,LEATHER),book.b);
        for(int d:{-1,1}){
            g.rod(book(-.02f,d*.0053f,.05531f),book(.02f,d*.0053f,.05531f),.00047f,gilt,5);
            g.rod(book(d*.02f,-.0053f,.05531f),book(d*.02f,.0053f,.05531f),.00047f,gilt,5);
        }
        for(int j=0;j<5;j++){
            V q=book(.086f,.002f,-.043f+j*.017f);
            g.box(q,{.007f,.003f,.018f},M(0xc09060,PAPER),book.b);
        }
        for(float a:{-.079f,-.072f,-.028f,.026f,.069f,.076f}){
            g.ring(book(a,0,.045f),book.b.x,.00984f,.00106f,gilt,18);
        }
    }
    Pose nib{{.048f,.004f,.152f},ry(.184f)};
    g.rod(nib(-.039f,0,0),nib(.101f,0,0),.0049f,navy,22);
    for(float x:{-.037f,-.032f,.061f,.064f,.10f})g.ring(nib(x,0,0),nib.b.x,.0049f,.0008f,gilt,16);
    g.cone(nib(-.061f,0,0),nib(-.038f,0,0),.00036f,.0048f,brightGold,8);
    g.rod(nib(-.059f,.00039f,0),nib(-.045f,.00355f,0),.00039f,smoke,6);
    // A pair of fine wire reading glasses, one temple folded over the other.
    Pose frames{{-.069f,.0063f,-.067f},ry(.35f)*rx(.087f)};
    for(int i:{-1,1}){
        V center=frames(i*.024f,0,0);
        g.tube(54,7,gilt,[&](float u,float& w,V& tint){
            float a=tau*u;
            w=.00102f;
            return center+frames.b*V(cosf(a)*.019f,0,sinf(a)*.017f);
        });
        g.tube(26,5,M(V(.34f,.58f,.82f),LAMP),[&](float u,float& w,V& tint){
            float a=.68f+u*1.75f;
            w=.00022f*sinf(pi*u);
            return center+frames.b*V(cosf(a)*.01731f,.00011f,sinf(a)*.01549f);
        });
        V hinge=frames(i*.044f,0,0);
        g.box(hinge,{.0042f,.0035f,.0033f},gilt,frames.b);
        screw(g,hinge+Y*.0017f,.0012f,rx(-pi/2),brightGold,.6f);
        V bend=frames(-i*.017f,-.002f-i*.001f,i*.0089f);
        g.curve(hinge,frames(i*.041f,-.003f,i*.004f),bend,.00085f,bronze,20);
        g.curve(bend,frames(-i*.034f,-.003f,i*.014f),frames(-i*.031f,-.003f,i*.002f),.00151f,board,13);
    }
    g.curve(frames(-.005f,0,0),frames(0,.0016f,.012f),frames(.005f,0,0),.00091f,brightGold,16);
}
