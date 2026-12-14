// A jointed internal skeleton carries smooth anatomical volumes, individual
// digits and a separate wardrobe. Local forward is -Z, positive Y is up.
#pragma once
#include "stage.hpp"
enum Headpiece { BUN, WAVE, CROPPED, WOOLCAP, WRAP, BALD, BLANK, PLAIT, HOOD, TOPHAT };
enum Dress { TUNIC, KIMONO, TAILS, PARKA, GOWN, SUIT, SHIRT, TANK, COAT, ROBE, CORSET, LEOTARD };
struct Costume{
    M skin=M(0xb65d39,SKIN),hair=M(0x211722,HAIR),cloth=M(0xa62b39,WOOL),lapel=M(0xf4a857,SILK),belt=M(0x352637,LEATHER),pants=M(0x302940,WOOL),shoe=M(0x312429,LEATHER),thread=M(0xffbe5b,BRASS),inner=M(0xf6dbc5,SILK);
    Headpiece hairdo=BUN;
    Dress dress=TUNIC;
    float build=1,shoulder=.181f,waist=.125f,hip=.16f,sleeve=1,wind=0;
    bool gloves=false,beard=false,cuffs=true,boots=true,legs=true,barearms=false,showHand=true,showHead=true;
    M glove=M(0x523345,LEATHER);
};
struct Palm{
    V wrist,dir,n;float grip=0,spread=.22f;
    V knuckles()const{return wrist+unit(dir)*.085f;}
};
struct Rig{
    Pose root={{0,.913f,0},{}};
    Basis chest,head,pelvis;
    V lunge=O;
    V gaze=O;
    array<Pose,2> foot={Pose{V(-.133f,0,.06f),ry(.15f)},Pose{V(.144f,0,-.08f),ry(-.18f)}};
    array<V,2> kneehint={V(-.15f,0,-1),V(.15f,0,-1)};
    array<V,2> elbowhint={V(-.42f,-1,.5f),V(.42f,-1,.5f)};
    array<Palm,2> hand={Palm{V(-.25f,.87f,-.14f),V(0,-1,-.25f),X},Palm{V(.25f,.87f,-.14f),V(0,-1,-.25f),-X}};
    float blink=0,smile=.2f;
    V hip()const{return root.p;}
    Basis top()const{return root.b*chest;}
    Basis bottom()const{return root.b*pelvis;}
    Pose bust()const{return {root.p+root.b*(Y*.24f+lunge),top()};}
    V shoulder(float s)const{return bust()(s,.24f,0);}
    Pose skull()const{
        Basis b=top()*head;
        return {bust()(0,.34f,-.01f)+b.y*.1f-b.z*.021f,b};
    }
    static V joint(V a,V b,V hint,float upper,float lower){
        V d=b-a;float L=max(.0001f,len(d));d/=L;
        float s=clamp((sq(L)+sq(upper)-sq(lower))/(2*L),.025f,min(upper,L));
        if(L>upper+lower)return mix(a,b,upper/(upper+lower));
        V pole=unit(reject(hint,d),perp(d));
        return a+d*s+pole*sqrtf(max(0.f,sq(upper)-sq(s)));
    }
    V elbow(int i,float width=.181f)const{return joint(shoulder(width*(i?1:-1)),hand[i].wrist,elbowhint[i],.305f,.264f);}
};
struct Tailor{
    Stage& g;
    float t;
    Tailor(Stage& f):g(f),t(f.time){}
    void palm(Palm p,int sign,M skin,bool gloves=false){
        // The local Y axis points down the fingers. +Z points into the palm.
        V d=unit(p.dir,-Y),side=unit(cross(d,p.n),perp(d)),n=cross(side,d);
        V s=side*float(sign);
        Basis basis{side,d,n};
        float w=gloves?1.12f:1;
        g.ball(p.wrist+d*.047f,{.039f*w,.055f*w,.0195f*w},skin,basis,14);
        g.ball(p.wrist+d*.077f,{.043f*w,.022f*w,.018f*w},skin,basis,12);
        g.orb(p.wrist,.025f*w,skin,10);
        for(int j=0;j<4;j++){
            float shift=(1.5f-j)*.0195f;
            float curl=p.grip*(1+.07f*(j-1));
            float length=(j==1?.081f:j==0?.075f:j==2?.073f:.059f);
            V along=unit(d+s*(shift*6*p.spread));
            V q=p.wrist+d*(.084f-(j==3?.009f:0))+s*shift;
            float radius=(.0104f-(j==3?.0018f:0))*w;
            for(int k=0;k<3;k++){
                float a=(k==0?1.22f:k==1?2.58f:3.52f)*curl+.055f*k;
                V v=(along*cosf(a)+n*sinf(a));
                V end=q+v*(length*(k==0?.47f:k==1?.31f:.22f));
                g.cone(q,end,radius,radius*.90f,skin,7,false);
                g.orb(q,radius,skin,7);
                q=end;
                radius*=.9f;
                if(k==2){
                    g.orb(q,radius,skin,8);
                    if(!gloves){
                        V outside=unit(along*sinf(a)-n*cosf(a));
                        g.ball(q-v*.003f+outside*(radius*.87f),{.0054f,.0062f,.0015f},skin.tint({1.2f,1.45f,1.48f}),{s,v,outside},7);
                    }
                }
            }
        }
        V a=p.wrist+d*.03f+s*.022f+n*.008f;
        V b=a+s*(.026f-.015f*p.grip)+n*(.015f+.024f*p.grip)+d*.018f;
        V c=b+d*.033f+s*(.016f-.037f*p.grip)+n*(.010f-.008f*p.grip);
        V e=c+d*.024f-s*(.002f+.02f*p.grip)-n*.003f;
        g.spindle(a-s*.014f,b+d*.012f,.020f*w,.016f*w,skin,n,10);
        g.cone(b,c,.014f*w,.0108f*w,skin,8);g.orb(c,.011f*w,skin,8);
        g.cone(c,e,.011f*w,.009f*w,skin,8);g.orb(e,.009f*w,skin,8);
    }
    void head(const Rig& r,const Costume& c){
        if(c.hairdo==BLANK||!c.showHead)return;
        Pose p=r.skull();
        Basis f=p.b;
        auto hair=c.hair,skin=c.skin;
        bool robust=c.build>1.08f;
        // Tapered jaw, cheeks and brow. The skull is deeper behind the ears.
        g.lathe(p,{{-.113f,.012f,.019f,0,-.048f},{-.105f,.035f,.042f,0,-.036f},{-.091f,robust?.063f:.049f,.06f,0,-.023f},{-.062f,.066f,.078f,0,-.01f},{-.022f,.079f,.085f,0,-.005f},{.011f,.077f,.09f,0,.002f},{.055f,.078f,.088f,0,.004f},{.087f,.066f,.074f,0,.006f},{.109f,.04f,.045f,0,.006f},{.118f,.012f,.015f}},skin,34);
        g.ball(p(0,-.019f,-.087f),{.011f,.031f,.013f},skin,f*rx(.33f),14);
        g.ball(p(0,-.037f,-.099f),{.0135f,.0095f,.0105f},skin,f,14);
        for(int s:{-1,1}){
            float x=s;
            g.ball(p(.011f*x,-.04f,-.092f),{.008f,.006f,.008f},skin,f,8);
            g.ball(p(.077f*x,-.022f,.008f),{.014f,.026f,.016f},skin,f*rx(-.2f),14);
            g.ball(p(.084f*x,-.022f,.005f),{.008f,.017f,.011f},skin*.59f,f,10);
            g.ball(p(.078f*x,-.039f,.002f),{.010f,.009f,.008f},skin,f,10);
            Basis e=f*ry(-x*.36f);
            V eye=p(x*.0335f,-.005f,-.079f);
            float open=1-.94f*r.blink;
            g.ball(eye,{.018f,.009f*open,.0068f},M(0xe5c6a9,WAX),e,14);
            if(open>.2f){
                V iris=eye-e.z*.0055f+e.x*r.gaze.x+e.y*r.gaze.y;
                g.ball(iris,{.0071f,.0083f*open,.003f},M(0x3d251c,IRIS),e,14);
                g.ball(iris-e.z*.0022f,{.004f,.0051f*open,.0014f},M(0x110e17,IRIS),e,10);
                g.orb(iris-e.z*.0035f+e.y*.003f-e.x*.002f,.0014f,M(V(.88f),LAMP),8);
            }
            g.curve(eye-e.x*.018f,eye+e.y*(.017f*open)-e.z*.008f,eye+e.x*.018f,.0023f,hair,9,6,.0014f);
            g.curve(p(.012f*x,.014f,-.087f),p(.034f*x,.024f,-.084f),p(.057f*x,.016f,-.063f),robust?.0055f:.0038f,hair,9,6,.0019f);
            if(c.hairdo==BUN||c.hairdo==PLAIT){
                g.ring(p(.082f*x,-.05f,-.002f),f.x,.011f,.0022f,c.thread,13,5);
                g.orb(p(.082f*x,-.063f,-.002f),.0057f,c.thread,8);
            }
        }
        M lips(skin.c*V(.81f,.38f,.34f),SKIN);
        g.curve(p(-.024f,-.067f+r.smile*.008f,-.083f),p(0,-.064f,-.094f),p(.024f,-.067f+r.smile*.008f,-.083f),.0036f,lips,12,7);
        g.ball(p(0,-.07f,-.086f),{.016f,.004f,.0046f},lips*1.4f,f,12);
        if(c.beard){
            for(int i=0;i<54;i++){
                float angle=mix(-1.45f,1.45f,i/53.f),x=sinf(angle),z=cosf(angle);
                V a=p(.073f*x,-.063f+.019f*abs(x),-.085f*z);
                V b=p(.067f*x,-.102f+.035f*abs(x),-.108f*z);
                V d=p(.053f*x,-.157f+.036f*abs(x)+.006f*rs(i),-.081f*z);
                g.curve(a,b,d,.009f,hair*(1+.27f*rs(i+553)),8,6,.0017f);
            }
        }
        if(c.hairdo==BALD)return;
        // Hair cap follows the skull. Locks follow a slightly different flow.
        auto lock=[&](float x,float v,float r0){
            float cut=.30f-.66f*(sinf(x)+1);
            cut+=.06f*sinf(5*x+.7f);
            float a=mix(cut,pi*.5f,v);
            float k=(1+.036f*sinf(17*x+v*2.5f))*cosf(a);
            return p((.087f+r0)*cosf(x)*k,.008f+(.113f+r0)*sinf(a),.012f+(.108f+r0)*sinf(x)*k);
        };
        g.patch(42,11,hair,[&](float u,float v,V& col){col*=.78f+.4f*sq(sinf(u*tau*9+v*4));return lock(u*tau,v,.001f);},true);
        for(int i=0;i<34;i++){
            float a=i*tau/34;
            g.tube(9,5,hair*(.8f+.4f*rnd(i)),[&](float u,float& radius,V&){
                radius=.003f+.004f*arch(0,1,u);
                return lock(a+.29f*sq(u),u,.002f);
            });
        }
        if(c.hairdo==BUN||c.hairdo==PLAIT){
            g.ball(p(0,.026f,.086f),{.079f,.091f,.074f},hair,f,24);
            for(int i=0;i<23;i++){
                float a=tau*i/23;
                V st=lock(a,.26f,.003f),en=p(.029f*cosf(a),.092f+.013f*sinf(a),.115f);
                V mid=p(.123f*cosf(a),.096f+.039f*sinf(a),.12f);
                g.curve(st,mid,en,.008f,hair*(.89f+.23f*rnd(i+337)),8,7,.003f);
            }
            if(c.hairdo==BUN){
                V knot=p(0,.108f,.10f);
                g.ball(knot,{.065f,.056f,.068f},hair,f,24);
                for(int i=0;i<17;i++){
                    float a=tau*i/17;
                    g.tube(14,5,hair*(.9f+.34f*rnd(i+91)),[&](float u,float& R,V&){
                        R=.005f;
                        return knot+f*(polar(a+.6f*u,.067f*sinf(u*pi))+Y*(cosf(u*pi)*.054f));
                    });
                }
                g.ring(knot-f.y*.033f,f.y,.054f,.005f,c.lapel,25,7);
                g.rod(knot-f.x*.099f-f.y*.031f,knot+f.x*.109f+f.y*.032f,.0042f,c.thread,9);
                for(int s:{-1,1})g.orb(knot+(f.x*.106f+f.y*.031f)*s,.009f,c.thread,9);
                for(int i=0;i<7;i++){
                    float a=tau*i/7;
                    g.ball(knot+f*V(.082f+cosf(a)*.014f,.028f+sinf(a)*.014f,.006f),{.013f,.007f,.009f},c.lapel,f*rz(a),10);
                }
            }else{
                for(int i=0;i<14;i++){
                    float q=i/13.f;
                    V a=p(.012f*(i%2?1:-1)+c.wind*q*q*(.09f+.034f*sinf(10*t-7*q)),.016f-.345f*q,.125f+.048f*sin(q*pi));
                    g.ball(a,{.034f-.019f*q,.028f,.031f-.018f*q},i==12?c.lapel:hair,f*rz(i%2?.4f:-.4f),11);
                }
            }
        }
        if(c.hairdo==WAVE){
            for(int i=0;i<38;i++){
                float a=tau*rnd(435+i);
                V q=lock(a,.15f+.58f*rnd(22+i),.006f);
                g.ball(q,V(.019f+.018f*rnd(i)),hair*(.76f+.44f*rnd(i+39)),f,11);
            }
        }
        if(c.hairdo==WOOLCAP){
            g.ball(p(0,.058f,.013f),{.094f,.108f,.114f},c.lapel,f,24);
            g.lathe(p,{{.009f,.094f,.114f,0,.015f},{.018f,.1f,.121f,0,.015f},{.054f,.097f,.118f,0,.015f},{.061f,.091f,.112f,0,.015f}},c.lapel*.79f,28);
            for(int i=0;i<42;i++){
                float a=tau*i/42;
                g.rod(p(.097f*cosf(a),.017f,.014f+.118f*sinf(a)),p(.094f*cosf(a),.055f,.014f+.116f*sinf(a)),.003f,c.lapel,5,false);
            }
            g.orb(p(0,.163f,.024f),.033f,c.inner,12);
        }
        if(c.hairdo==WRAP||c.hairdo==HOOD){
            g.ball(p(0,.049f,.045f),{.113f,.121f,.117f},c.lapel,f,24);
            for(int i=0;i<7;i++){
                g.tube(28,8,c.lapel*(.9f+.13f*rnd(i+23)),[&](float u,float& R,V&){
                    float a=tau*u;R=.019f;
                    float k=1-.21f*sq(i/6.f);
                    return p(.101f*k*cosf(a),.016f+.017f*i+.022f*cosf(a+i*.51f),.023f+.114f*k*sinf(a));
                });
            }
            for(int s:{-1,1})g.ball(p(.082f*s,-.039f,.055f),{.038f,.119f,.071f},c.lapel,f*rz(.12f*s),16);
        }
        if(c.hairdo==TOPHAT){
            g.ball(p(0,.043f,0),{.146f,.01f,.157f},c.cloth,f,24);
            g.cone(p(0,.043f,0),p(0,.19f,0),.101f,.113f,c.cloth,22);
            g.rod(p(0,.046f,0),p(0,.083f,0),.105f,c.lapel,24);
        }
    }
    void shoe(Pose p,const Costume& c){
        M leather=c.shoe;
        g.ball(p(0,.042f,-.055f),{.055f,.042f,.135f},leather,p.b,18);
        g.ball(p(0,.079f,-.005f),{.051f,.061f,.079f},leather,p.b*rx(-.30f),14);
        g.lathe(p,{{.006f,.051f,.13f,0,-.055f},{.017f,.057f,.136f,0,-.055f},{.032f,.055f,.136f,0,-.055f}},c.belt*.68f,20);
        g.box(p(0,.012f,.033f),{.087f,.024f,.077f},c.belt*.55f,p.b);
        if(c.boots){
            g.lathe(p,{{.055f,.052f,.062f},{.112f,.049f,.054f},{.147f,.053f,.054f},{.154f,.05f,.053f}},leather,16);
            for(int k=0;k<4;k++){
                g.rod(p(-.035f,.067f+.013f*k,-.101f+.012f*k),p(.035f,.075f+.013f*k,-.094f+.012f*k),.0033f,c.belt,6);
            }
        }
    }
    void trouser(V a,V b,float r0,float r1,M m,Basis base,bool calf,float width){
        auto f=upframe(b-a,base.x);
        g.patch(18,13,m,[&](float u,float v,V& col){
            float q=u*tau;
            float wrinkles=cosf(q*7-.82f*sinf(v*7))+.54f*sinf(q*11+v*2.3f);
            float fold=cosf(v*38+2*sinf(q+v*3))*smooth(.48f,1,v);
            float radius=mix(r0,r1,v)+.009f*sinf(v*pi)+width*(.0021f*wrinkles+.004f*fold);
            if(calf)radius+=.009f*arch(.11f,.76f,v);
            col*=1+.04f*wrinkles+.08f*fold;
            return mix(a,b,v)+f.x*(cosf(q)*radius)+f.z*(sinf(q)*radius*1.09f);
        },true);
    }
    void legs(const Rig& r,const Costume& c){
        for(int i=0;i<2;i++){
            float s=i?1:-1;
            V hip=r.hip()+r.bottom().x*(.085f*s),ankle=r.foot[i](0,.094f,0);
            V knee=Rig::joint(hip,ankle,r.kneehint[i],.423f,.423f);
            float w=c.build;
            g.orb(hip,.086f*w,c.pants,12);
            trouser(hip+unit(hip-knee)*.042f,knee,.077f*w,.058f*w,c.pants,r.bottom(),false,w);
            g.ball(knee,{.059f*w,.061f*w,.064f*w},c.pants,upframe(ankle-hip,r.bottom().x),14);
            trouser(knee,ankle,.058f*w,.046f*w,c.pants,r.foot[i].b,true,w);
            shoe(r.foot[i],c);
        }
    }
    void bodice(const Rig& r,const Costume& c){
        V hip=r.hip();
        auto lo=r.bottom(),hi=r.top();
        Pose b=r.bust();
        float w=c.build;
        bool layer=c.dress==PARKA||c.dress==COAT||c.dress==ROBE;
        float bulk=layer?.024f:0.f;
        V neck=b(0,.339f,-.008f),crown=r.skull()(0,-.041f,.014f);
        g.cone(b(0,.26f,0),crown,.057f*w,.046f*w,c.skin,20);
        g.orb(crown,.047f*w,c.skin,15);
        float hem=c.dress==COAT||c.dress==PARKA?-.155f:c.dress==TUNIC?-.091f:-.054f;
        g.patch(36,21,c.cloth,[&](float u,float v,V& col){
            float a=u*tau;
            float y=mix(hem,.545f,v);
            float q=smooth(.045f,.42f,y);
            V center=mix(hip+lo.y*y,b(0,y-.24f,0),q);
            V A=unit(mix(lo.x,hi.x,q)),D=unit(mix(lo.z,hi.z,q));
            float width=mix(c.hip,c.waist,smooth(.005f,.179f,y));
            width=mix(width,c.shoulder*.98f,smooth(.185f,.43f,y));
            width=mix(width,.055f,smooth(.474f,.555f,y));
            float depth=.112f-.023f*arch(.01f,.31f,y)+.008f*arch(.283f,.475f,y)-.047f*smooth(.451f,.56f,y);
            float side=cosf(a),front=sinf(a);
            float crumple=(.0031f+.002f*layer)*sinf(a*13+1.6f*sinf(y*12+2.5f*a))+.0021f*cosf(a*21+y*15);
            float squeeze=sin(q*pi)*.0049f*cosf(y*61+3*sinf(a));
            col*=1+crumple*13+squeeze*9;
            float bow=layer?.028f*smooth(.07f,-.15f,y):0;
            return center+A*(side*(width+bulk+crumple+squeeze+bow))+D*(front*(depth*w+bulk+crumple+squeeze+bow));
        },true);
        if(c.dress!=LEOTARD&&c.dress!=TANK){
            g.lathe({neck,hi},{{-.063f,.088f,.09f},{-.035f,.09f,.086f},{-.013f,.079f,.074f},{-.009f,.065f,.066f}},c.inner,24);
            if(c.dress!=GOWN&&c.dress!=CORSET){
                g.lathe({hip,lo},{{.072f,c.hip+bulk,.109f*w+bulk},{.077f,c.hip+bulk+.004f,.112f*w+bulk},{.133f,c.waist+bulk+.018f,.106f*w+bulk},{.14f,c.waist+bulk+.012f,.102f*w+bulk}},c.belt,25);
                g.box(hip-lo.z*(.111f*w+bulk)+lo.y*.104f,{.061f,.041f,.014f},c.thread,lo);
            }
        }
        if(c.dress==KIMONO||c.dress==ROBE){
            g.lathe({hip,lo},{{.063f,.163f,.115f},{.084f,.165f,.116f},{.185f,.155f,.114f},{.196f,.15f,.109f}},c.lapel,32);
            g.lathe({hip,lo},{{.115f,.168f,.12f},{.139f,.165f,.119f}},c.belt,32);
            for(int s:{-1,1}){
                g.ball(hip+lo*V(.07f*s,.126f,.14f),{.088f,.069f,.041f},c.lapel,lo*rz(.22f*s),18);
                g.box(hip+lo*V(.033f*s,.018f,.136f),{.069f,.17f,.019f},c.lapel,lo*rz(.31f*s));
            }
            g.ball(hip+lo*V(0,.126f,.164f),{.041f,.048f,.031f},c.belt,lo,16);
            g.curve(b(.068f,.296f,-.047f),b(.104f,.168f,-.100f),b(.009f,.086f,-.116f),hip+lo*V(-.056f,.167f,-.092f),.016f,c.inner,14,7);
        }
        if(c.dress==TAILS||c.dress==COAT||c.dress==SHIRT||c.dress==PARKA||c.dress==SUIT){
            bool suit=c.dress==TAILS;
            for(int s:{-1,1}){
                V a=b(s*.091f,.266f,-.074f-bulk),d=b(0,.048f,-.131f*w-bulk),f=b(.115f*s,.196f,-.111f*w-bulk);
                g.tri(a,d,f,c.lapel);
                g.tri(a,f,b(.149f*s,.244f,-.069f-bulk),c.lapel);
                if(suit)g.ball(b(.029f*s,.272f,-.109f),{.034f,.018f,.013f},c.belt,hi*rz(.22f*s),9);
            }
            for(int j=0;j<4;j++)g.orb(b(0,.141f-.055f*j,-.12f*w-bulk),.009f,c.thread,8);
        }
    }
    void sleeve(V a,V b,float r0,float r1,M m,V right,float bulk,float twist){
        Basis f=upframe(b-a,right);
        g.patch(18,12,m,[&](float u,float v,V& col){
            float q=tau*u;
            float crease=sin(q*7+1.4f*sinf(4*v+twist))+.65f*sinf(q*13+5*v);
            float wrinkle=sinf(q*2+v*36)*sqrty(v);
            float r=mix(r0,r1,v)+.01f*sinf(v*pi)+.0023f*crease+.0036f*wrinkle+bulk;
            col*=1+.053f*crease+.11f*wrinkle;
            return mix(a,b,v)+f.x*(r*cosf(q))+f.z*(r*1.025f*sinf(q));
        },true);
    }
    static float sqrty(float v){return smooth(.28f,1,v);}
    void arms(const Rig& r,const Costume& c){
        float w=c.build;
        bool kimono=c.dress==KIMONO||c.dress==ROBE;
        float bulk=(c.dress==PARKA||c.dress==COAT)?.022f:kimono?.013f:0;
        for(int i=0;i<2;i++){
            float sign=i?1:-1;
            V a=r.shoulder(c.shoulder*sign),b=r.elbow(i,c.shoulder),d=r.hand[i].wrist;
            V f=unit(d-b),h=unit(b-a);
            V right=r.top().x;
            if(c.barearms||c.sleeve<1){
                g.ball(a,{.06f*w,.066f*w,.069f*w},c.skin,r.top(),16);
                g.lathe({a,upframe(b-a,right)},{{0,.058f*w,.062f*w},{.042f,.067f*w,.071f*w},{.12f,.055f*w,.058f*w},{.174f,.052f*w,.057f*w},{len(b-a)-.044f,.043f*w,.046f*w},{len(b-a),.037f*w,.038f*w}},c.skin,18);
                g.orb(b,.041f*w,c.skin,14);
                g.lathe({b,upframe(d-b,right)},{{0,.039f*w,.039f*w},{.061f,.045f*w,.043f*w},{.11f,.041f*w,.039f*w},{len(d-b)-.037f,.029f*w,.025f*w},{len(d-b),.026f*w,.023f*w}},c.skin,16);
                if(c.barearms||c.sleeve<=0){
                    if(c.showHand)palm(r.hand[i],i?1:-1,c.gloves?c.glove:c.skin,c.gloves);
                    continue;
                }
            }
            g.ball(a,{.069f*w+bulk,.071f*w+bulk,.075f*w+bulk},c.cloth,r.top(),18);
            V stop=mix(a,b,min(1.f,2*c.sleeve));
            sleeve(a-h*.018f,stop,.069f*w,.056f*w,c.cloth,right,bulk,sign);
            if(c.sleeve>.5f){
                g.orb(b,.059f*w+bulk,c.cloth,14);
                stop=mix(b,d,2*c.sleeve-1); if(kimono){g.cone(d-f*.06f,d,.032f,.025f,c.skin,14);stop-=f*.043f;}
                sleeve(b-f*.012f,stop,.058f*w,(kimono?.052f:.036f)*w,c.cloth,right,bulk,.3f*sign);
                if(kimono){
                    // Hanging sleeve. The weighted lower edge follows the
                    // forearm with a small delayed wave.
                    stop-=f*.027f; V ax=unit(stop-b),fall=unit(reject(-Y,ax),Z);
                    V side=unit(cross(ax,fall));
                    g.patch(22,13,c.cloth,[&](float u,float v,V& col){
                        float a=tau*u;
                        float q=cosf(a),height=.084f+(.142f+.043f*sinf(v*pi)+.015f*cosf(4*v+t*6))*smooth(.22f,-1,q);
                        float bend=.015f*sinf(9*t+4*v+2*u)+.023f*sinf(a*3-2*t)*smooth(.3f,-.63f,q);
                        col*=1+.10f*sinf(a*6+v*5);
                        if(v>.88f||v<.055f)col=c.lapel.c;
                        return mix(b,stop,v)+side*(sinf(a)*(.068f+.021f*v)+bend)-fall*(q*height)+ax*(.009f*sinf(a*5)-.028f*sq(q));
                    },true);
                    g.rod(stop-f*.016f,stop,.065f*w,c.inner,20);
                }
                if(c.cuffs&&!kimono){
                    float r=.042f*w+bulk;
                    g.rod(stop-f*.046f,stop+f*.002f,r,c.lapel,16);
                    g.rod(stop-f*.011f,stop-f*.004f,r+.001f,c.thread,16);
                }
            }else g.rod(stop-h*.026f,stop,.061f*w+bulk,c.lapel,14);
            if(c.showHand)palm(r.hand[i],i?1:-1,c.gloves?c.glove:c.skin,c.gloves);
        }
    }
    void skirt(const Rig& r,const Costume& c,float radius,float length,float flare,float wind,float turn,bool trim=true){
        // Set each pleat by its material coordinate. The hem lags rotation.
        Pose base{r.hip(),r.bottom()};
        g.patch(108,24,c.cloth,[&](float u,float v,V& col){
            float a=tau*u,b=a+turn*v*v*.45f;
            float f=arch(0,1,v),growth=mix(v,v*v,flare);
            float fold=sinf(16*a+.5f*sin(a*3+v*6)+v*1.7f)+.4f*cosf(31*a+v*4);
            float k=mix(.148f,radius,growth)+.022f*arch(0,.39f,v);
            k+=fold*(.005f+.044f*v*v)*min(1.f,radius/.5f);
            float lift=flare*(.11f*sinf(4*a+4*t)+.025f*fold+.19f*cosf(2*a-6*t))*v*v;
            col*=1+.068f*fold;
            if(trim&&((v>.934f)||(v>.81f&&v<.86f)))col=mix(col,c.lapel.c,.94f);
            float z=wind*v*v*(.15f+.07f*sinf(7*t+2*a-5*v));
            return base(cosf(b)*k+wind*v*v*.085f,.098f-length*v+lift,sinf(b)*(.73f+.27f*v)*k+z);
        },true);
    }
    void actor(const Rig& r,const Costume& c){
        if(c.legs)legs(r,c);
        bodice(r,c);arms(r,c);head(r,c);
    }
};
inline void clothStrip(Stage& g,V origin,V vector,V lift,float width,M cloth,M trim,float t,float twist=1,float amount=1){
    V axis=unit(vector),face=unit(reject(lift,axis),perp(axis)),side=cross(axis,face);
    // Waves travel from the tied end to the loose one.
    g.patch(48,10,cloth,[&](float u,float v,V& col){
        float phase=10*u-11*t;
        float angle=twist*(.83f*sinf(5*u-7*t)+.37f*cosf(13*u-11*t));
        V spread=face*cosf(angle)+side*sinf(angle);
        V q=origin+vector*u+face*(amount*(.12f*sin(phase)+.035f*sin(phase*1.81f))*u)+side*(.086f*u*sinf(phase*.87f+1));
        if(v==0||v==1||u>.939f)col=trim.c;
        return q+spread*((v-.5f)*width)+side*(.013f*sinf(7*v+4*u+phase));
    });
}
