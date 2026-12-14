#include "world.hpp"
namespace carp{
M cinnabar=M(0xe02e18,SILK),indigo=M(0x1d3a66,SILK),milk=M(0xffeac5,PAPER),gold=M(0xf2a429,BRASS),soot=M(0x182131,LEATHER),oak=M(0x83391e,OAK);
void windsock(Stage& g,V nose,Basis frame,float L,float t,int quality){
    float scale=L/3.27f;
    auto spine=[&](float s){
        float bend=.263f*sinf(9*s-11*t)+.14f*sin(4*s-7*t+.9f);
        return nose+frame*V(3.27f*s,.21f*s*sinf(10*s-9*t)+.147f*sq(s),s*bend)*scale;
    };
    auto sample=[&](float s,float a,float extra=0.f){
        float r=(.357f+.116f*sin(s*4)-.169f*sq(s)+extra);
        float angle=a+.173f*sinf(6*s-5*t);
        return spine(s)+frame*V(0,r*cosf(angle),r*.88f*sinf(angle))*scale;
    };
    g.patch(quality?62:18,quality?91:18,M(0xe0360c,SPHERE),[&](float u,float v,V& col){
        float a=u*tau;
        float belly=smooth(.45f,.88f,-cosf(a));
        col=mix(cinnabar.c,milk.c,belly*.77f);
        if(!quality)col=mix(col,((int(t)%2)==0?V(.037f,.27f,.49f):V(.57f,.31f,.04f)),.91f);
        if(v<.054f||v>.939f)col=indigo.c;
        if(v>.063f&&v<.087f)col=gold.c;
        return sample(v,a);
    },true);
    g.tube(26,7,milk,[&](float u,float& r,V& col){r=.029f*scale;return sample(0,u*tau);});
    g.tube(27,5,gold,[&](float u,float& r,V& col){r=.012f*scale;return sample(.055f,u*tau,.008f);});
    for(int side:{-1,1}){
        V eye=sample(.161f,1.244f*side,.012f);
        Basis b=frame*rx(-.241f*side);
        for(int j=0;j<4;j++){
            float R=(.148f-.032f*j)*scale;
            g.ball(eye+b.z*(j*.014f*scale*side),{R,R,.037f*scale},j==0?indigo:j==1?milk:j==2?gold:soot,b,quality?24:9);
        }
        g.orb(eye+b.z*(.077f*scale*side)-b.x*(.021f*scale)+b.y*.016f*scale,.022f*scale,milk,8);
        auto fin=[&](float s,float v){
            float a=(1.69f+.69f*s)*side;
            V p=sample(.218f+.136f*s,a);
            return p+frame*V(v*(.57f+.19f*s),-.26f*v-.16f*v*s+sinf(9*s+v*5+3*t)*v*.052f,side*v*(.264f+.089f*sinf(8*t)))*scale;
        };
        g.patch(18,8,milk,[&](float u,float v,V& col){
            col=mix(0.51f*gold.c,cinnabar.c,smooth(0,.92f,v));
            if(v>.87f)col=milk.c;
            return fin(u,v);
        });
        for(int i=0;i<6;i++)g.tube(7,4,gold,[&](float v,float& r,V& col){r=.0061f*scale;return fin(i*.2f,v);});
    }
    g.patch(60,5,indigo,[&](float u,float v,V& col){
        float s=.237f+.61f*u;
        V p=sample(s,0);
        float R=.294f*sinf(u*pi);
        if(v>=.8f)col=gold.c;
        return p+frame*V(v*.19f,R*v*(.91f+.113f*cos(u*56)),.076f*v*sin(9*u-11*t))*scale;
    });
    for(int side:{-1,1}){
        g.patch(36,9,cinnabar,[&](float u,float v,V& col){
            V base=sample(.979f,pi*(u-.5f)+pi*(side<0));
            float d=.38f+(.91f-.38f)*sin(pi*u);
            col=mix(indigo.c,cinnabar.c,smooth(.04f,.71f,v));
            if(v>.81f||abs(frac(u*8)-.5f)<.096f)col=gold.c;
            return base+frame*V(d*v+.12f*sin(u*5)*v,side*.443f*v, .324f*sq(v)*sin(7*v-11*t)+.147f*v*sinf(u*tau))*scale;
        });
    }
    if(!quality)return;
    for(int i=0;i<5;i++){
        V p=sample(1,.21f+i*tau/5);
        clothStrip(g,p,frame*V(.875f+.236f*i,.153f*sinf(i*2.f),.077f*cosf(i*3.f)),Y,.063f,i%2?indigo:cinnabar,milk,t+i*.091f,1.33f,.97f);
    }
    for(int i:{-1,1}){
        V q=sample(.07f,2.17f*i);
        g.curve(q,q+frame*V(-.064f,-.37f,.147f*i),q+frame*V(.71f,-.271f,.23f*i),q+frame*V(.847f,-.399f+.086f*sin(11*t),.168f*i),.011f,gold,17,7,.004f);
    }
}
void town(Stage& g,float t){
    RNG rng(8801);
    hills(g,{0,-6,-42},117,11,14,rgb(0x556478),rgb(0xf7b282),31,.96f,250);
    hills(g,{0,-4.51f,-28},91,4.1f,7.02f,rgb(0x4f4f6d),rgb(0xc78e6a),58,.74f,240);
    for(int row=0;row<7;row++)for(int i=-9;i<=9;i++){
        float x=i*2.5f+rng.f(-.5f,.5f);
        V p(x,-1.63f+rng.f(-1,.84f)+row*.213f,-4.81f-row*2.9f+rng.s()*.71f);
        float w=rng.f(1.74f,2.57f),d=rng.f(1.51f,2.42f),h=rng.f(.34f,.991f);
        M stucco(mix(rgb(0xc77549),rgb(0xffd995),rng.f()),WALL);
        g.box(p-Y*2.8f,{w,5.6f,d},stucco);
        M roof(mix(rgb(0x6a2e2e),rgb(0xd94c22),rng.f()),STONE);
        g.tri(p+V(-w*.5f,0,d*.501f),p+V(0,h,d*.501f),p+V(w*.5f,0,d*.501f),stucco);
        for(int s:{-1,1}){
            V a=p+Y*h+Z*d*.54f;
            V b=p+V((w*.544f)*s,-.04f,d*.54f);
            g.quad(a,b,b-Z*d*1.08f,a-Z*d*1.08f,roof);
            if(row<3)for(int n=0;n<7;n++){
                V q=mix(a,b,n/7.f);
                g.rod(q,q-Z*(d*1.08f),.029f,roof*.62f,5,false);
            }
        }
        g.box(p+V(.359f*w,.517f,0),{.253f,1.026f,.312f},stucco*.75f);
        g.box(p+V(.359f*w,1.026f,0),{.329f,.092f,.394f},roof);
        for(int j=-1;j<=1;j++){
            V q=p+V(j*w*.281f,-.54f,d*.505f);
            g.panel(q,X*.15f,Y*.256f,M(rng.chance(.44f)?0x783e29:0x243040,WALL));
            if(row<3)g.box(q-Y*.258f,{.397f,.041f,.128f},milk);
        }
    }
    for(int i=0;i<4;i++){
        V p(i==0?-3.71f:i==1?4.89f:i==2?.11f:8.8f,i==2?.58f:1.185f,-9.2f-i*1.36f);
        g.box(p-Y*1.83f,{1.431f,3.61f,1.45f},M(0xf2bf75,STONE));
        for(int j=-1;j<=1;j++){
            V q=p+V(j*.412f,-.631f,.727f);
            g.panel(q,X*.117f,Y*.278f,M(0x372135,WALL));
            g.ball(q+Y*.272f,{.117f,.124f,.014f},M(0x372135,WALL),{},9);
            g.box(q-Y*.27f,{.278f,.051f,.061f},milk);
            g.box(q+Z*.013f,{.034f,.601f,.043f},oak);
        }
        g.box(p-Y*1.122f,{1.547f,.083f,1.55f},milk);
        g.box(p,{1.61f,.126f,1.593f},milk);
        g.rod(p,p+Y*.61f,.658f,M(0xe3ad67,STONE),18);
        for(int k=0;k<14;k++){
            V q=p+polar(tau*k/14,.662f);
            g.rod(q,q+Y*.666f,.039f,milk,7);
        }
        g.ball(p+Y*.61f,{.737f,.681f,.737f},M(0x1f776d,CERAMIC),{},22);
        g.rod(p+Y*1.217f,p+Y*1.787f,.037f,gold,7);
        g.orb(p+Y*1.66f,.13f,gold,10);
    }
    for(int k=-2;k<=3;k++){
        V p(k*1.43f,.276f,-.95f);
        g.box(p,{1.43f,.553f,.34f},M(0xffcb91,WALL));
        g.box(p+Y*.289f,{1.429f,.076f,.411f},M(0xac4c31,STONE));
    }
    for(int i=-9;i<=9;i++)for(int j=-2;j<=3;j++){
        g.box({i*.438f,-.064f,j*.438f},{.435f,.128f,.435f},M(0x9d4027,STONE)*rng.f(.75f,1.18f));
    }
    // Cornflowers and seed stalks in heavy clay jars along the roof.
    for(float x:{-2.06f,1.83f,2.36f}){
        V p(x,0,-.428f);
        g.lathe({p,{}},{{0,.136f,.136f},{.05f,.149f,.149f},{.292f,.212f,.212f},{.389f,.165f,.165f},{.419f,.204f,.204f}},M(0xd76938,STONE),16);
        g.ring(p+Y*.364f,Y,.183f,.016f,milk);
        for(int i=0;i<46;i++){
            V tip=p+V(rng.s()*.227f+.146f*sin(t*8+i),rng.f(.514f,.971f),rng.s()*.172f);
            g.curve(p+Y*.291f,p+V(.187f,.531f,.084f),tip,.005f,M(0x536624,LEAF),6,4);
            M flower=rng.chance(.47f)?indigo:milk;
            for(int j=0;j<6;j++){
                float a=tau*j/6;
                g.ball(tip+xy(a,.019f),{.021f,.011f,.008f},flower,rz(a),7);
            }
            g.orb(tip,.013f,gold,7);
        }
    }
}
void film(Stage& g){
    float t=g.time,dip=arch(.14f,.79f,t);
    float pull=smooth(.31f,.51f,t)*(1-smooth(.54f,.77f,t));
    float rise=smooth(.58f,.962f,t);
    g.cam.eye={1.51f-1.97f*t,1.73f-.77f*t,4.14f+.31f*t};
    g.cam.look=V(.535f+.347f*t,1.48f-.115f*dip+.47f*rise,-.337f);
    g.cam.fov=41.8f+.71f*rise;g.cam.roll=rad(-2.1f+2.76f*t);g.cam.set(g.w,g.h);
    auto& l=g.light;
    l.sun=norm({-.81f,.36f,.43f});l.key={2.08f,1.19f,.567f};
    l.sky={.243f,.39f,.56f};l.bounce={.559f,.221f,.096f};l.rim={.54f,.239f,.169f};
    l.exposure=.79f;l.saturation=1.083f;l.bloom=.17f;l.ao=.69f;
    l.fog=.036f;l.fogstart=5;l.haze={.71f,.391f,.227f};l.zglow={1.243f,.39f,.133f};
    l.shadowResolution=864;l.shadowSpan=7.66f;l.center={0,1,-.41f};l.aperture=5;l.focus=4.97f;
    g.backdrop=[=](V d,float u,float v){
        float a=fbm(5.82f*d.x+.354f*t,16*d.y+4.15f,5);
        V sky=mix(rgb(0xffc676)*1.8f,rgb(0x2481ab),smooth(-.027f,.43f,d.y));
        float m=smooth(.425f,.62f,a);
        return mix(sky,mix(rgb(0xfcbf91),rgb(0xffffed),smooth(.71f,.39f,a))*1.14f,m);
    };
    town(g,t);
    for(int i=0;i<17;i++){
        float glide=sin(t*33+i*1.4f);
        V body=V(-8.6f+17.1f*t+2.7f*rs(i+323),3.47f+.74f*rs(i+142)+.42f*sin(5*t+i*.39f),-8.f+rs(i+58)*1.3f);
        g.ball(body,{.093f,.029f,.044f},soot,{},6);
        for(int sign:{-1,1}){
            V end=body+V(-.077f,.169f*glide,.17f*sign);
            g.tri(body+X*.044f,end,body-X*.067f,soot);
            g.tri(end,body+V(-.162f,.282f*glide-.039f,.266f*sign),body-X*.067f,soot);
        }
    }
    Rig r;
    r.root={{-1.006f-.071f*pull,.895f-.082f*pull,0},ry(-1.173f+.143f*pull)};
    r.foot={Pose{{-1.287f,0,-.116f},ry(-.642f)},Pose{{-.837f,0,.111f},ry(-1.36f)}};
    r.kneehint={X-Z*.387f,X+Z*.263f};
    r.chest=rx(.069f+.291f*pull)*ry(-.181f*pull);
    r.head=rx(.337f-.12f*dip+.221f*rise)*ry(.061f);
    Costume c;c.dress=SHIRT;c.hairdo=WAVE;c.sleeve=.347f;c.cloth=M(0x184f66,WOOL);
    c.pants=M(0x684234,WOOL);c.shoe=soot;c.lapel=milk;c.hair=M(0x2e1724,HAIR);c.skin=M(0xc77c4c,SKIN);
    V grip=V(-.593f-.248f*pull,1.62f-.16f*dip+.214f*rise,-.232f);
    V reel=V(-.681f-.164f*pull,1.111f-.038f*pull,.331f);
    V guide=unit(V(1,.35f,-.35f));
    r.hand[0]={grip-guide*.083f,guide,Z,.69f};
    r.hand[1]={reel-X*.081f+Z*.026f,X,-Z,.79f};
    r.elbowhint={-Y-Z*.61f,-Y*.71f-X*.23f+Z*.51f};
    Tailor tailor(g);tailor.actor(r,c);
    g.ball(r.hip()+Y*.012f,{.17f,.124f,.154f},c.pants,r.bottom(),22);
    g.rod(reel-Z*.141f,reel+Z*.141f,.017f,oak);
    g.rod(reel-Z*.111f,reel-Z*.033f,.068f,milk);
    for(float z:{-.12f,-.026f})g.rod(reel+Z*z,reel+Z*(z+.016f),.098f,oak,17);
    g.rod(reel-Z*.068f,grip,.0038f,milk,6);
    V nose=V(-.144f+.414f*sin(pi*t),2.064f-.36f*dip+1.17f*rise,-1.18f-.59f*t+.372f*dip);
    Basis frame=rz(.109f+.156f*sinf(8*t)-.216f*rise)*ry(.34f+.31f*sin(5*t))*rx(.124f*sin(8*t));
    V knot=nose+frame*V(-.376f,-.119f,0);
    g.curve(grip,mix(grip,knot,.51f)-Y*.088f,knot,.0048f,milk,18,6);
    for(int j=0;j<3;j++){
        float a=j*tau/3;
        g.rod(knot,nose+frame*V(0,.327f*cosf(a),.287f*sinf(a)),.0046f,milk,6);
    }
    windsock(g,nose,frame,2.996f,t,1);
    for(int j=0;j<5;j++){
        V p=V(-9.13f+4.59f*j+.42f*t,3.61f+1.15f*sinf(t*3+j*7.61f)+.69f*rs(j+5),-14.93f-.53f*j);
        windsock(g,p,rz(.31f*sinf(j+4*t))*ry(.14f),1.38f+.614f*rnd(j+38),t+j,0);
        g.curve(p,p+V(-1.9f,-1.31f,.55f),p+V(-2.68f,-5.26f,.77f),.007f,milk,8,5);
    }
    g.shader=[](V p,V n,V view,Surface s,V col,float u,float v){
        if(s!=SPHERE||v<.245f||v>.958f)return col;
        float a=u*19,b=(v-.244f)*9.7f;
        float row=floorf(b);
        float dx=frac(a+.5f*row)-.5f;
        float arc=frac(b+dx*dx*1.95f);
        float band=smooth(.643f,.688f,arc)*(1-smooth(.923f,.967f,arc));
        float line=smooth(.71f,.79f,arc)*(1-smooth(.84f,.91f,arc));
        V dye=mix(rgb(0x2a375c),rgb(0xffd17a),line);
        return mix(col,dye*(.58f+1.11f*lum(col)),band*.93f);
    };
}
}
