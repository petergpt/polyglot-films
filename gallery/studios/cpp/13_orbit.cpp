#include "world.hpp"
namespace orbit {
M shell(0xe5dfcf,ENAMEL),titanium(0xaeb3c1,STEEL),graphite(0x192333,LEATHER),dark(0x101830,STEEL),white(0xedece8,WOOL),cuff(0xbe3528,WOOL),foil(0xe4a235,WAX),gold(0xdca039,BRASS),visor(0xcc7f21,IRIS);
V sunrise=norm(V(-.783f,.611f,.043f));
struct Planet {
    V axis;
    float radius,t;
    V image(V d)const{
        float along=dot(axis,d),k=radius*radius-1+along*along;
        V rim=V(.187f,.584f,1.68f)*(1.34f*expf(-118.f*abs(k))+.126f*expf(-26.f*abs(k)));
        if(k<=0||along<0){
            // Coordinates attach to the celestial sphere during the roll.
            float a=212*d.x/max(.26f,-d.z),b=212*d.y/max(.26f,-d.z);
            int x=int(floorf(a)),y=int(floorf(b));
            uint tile=uint(x)*13u+uint(y)*33749u;
            V night=V(.0012f,.0021f,.0068f);
            if(rnd(tile)>.942f){
                float r=sq(frac(a)-.17f-.66f*rnd(tile+317))+sq(frac(b)-.17f-.66f*rnd(tile+149));
                V color=mix(V(.397f,.618f,1.361f),V(1.103f,.78f,.474f),rnd(tile+467));
                night+=color*(.21f+2.81f*p5(rnd(tile+229)))*expf(-r*89);
            }
            return night+rim;
        }
        float c=sqrtf(k);
        V p=d*(along-c)-axis;
        V n=p/radius;
        float day=dot(n,sunrise);
        float incidence=clamp(-dot(n,d));
        V q=ry(.251f+.101f*t)*n;
        float x=(q.x+.43f*q.z)*6.19f+3.271f,y=(q.y-.17f*q.z)*6.19f+17.4f;
        float coast=fbm(x,y,5)+.076f*noise(33*x,33*y);
        float land=smooth(.528f,.552f,coast);
        float shoal=p3(smooth(.324f,.55f,coast));
        V sea=mix(V(.004f,.043f,.139f),V(.017f,.278f,.373f),shoal);
        V continent=mix(V(.071f,.119f,.061f),V(.337f,.264f,.157f),smooth(.53f,.793f,coast));
        float gx=x+.199f*noise(x*2.313f,y*2.746f);
        float gy=y+.289f*noise(y*2.454f,x*2.328f);
        float swirl=2.76f*expf(-.212f*(sq(gx-7.13f)+sq(gy-22.39f)));
        float cx=gx+swirl*.47f*(gy-22.39f),cy=gy-swirl*.47f*(gx-7.13f);
        float clouds=fbm(cx*2.64f+.061f*t,cy*3.68f,6);
        float curl=smooth(.318f,.77f,clouds);
        float weather=clamp(curl*.831f+.247f*noise(cx*126.f,cy*109.f)*curl);
        V base=mix(sea,continent,land);
        base=mix(base,V(.817f,.877f,.937f)*(.38f+.91f*weather),weather);
        V night=V(.002f,.006f,.024f);
        if(day<.13f&&land>0){
            float port=p3(smooth(.733f,.55f,coast))*smooth(.44f,.81f,noise(13*x,13*y));
            float city=smooth(.546f,.84f,noise(x*496,y*488));
            night+=V(2.411f,.893f,.22f)*(land*port*city*(1-weather));
        }
        V blue=V(.071f,.277f,.692f)*(.18f+.63f*p3(1-incidence));
        V sun=V(1.03f,.846f,.71f)*max(.0f,day)+V(.149f,.224f,.348f);
        V color=mix(night,base*sun+blue,smooth(-.12f,.124f,day));
        float glint=dot(n,norm(sunrise-d));
        color+=V(.873f,.961f,1.211f)*(expf(-287.f*max(0.f,1-glint))*(1-land)*(1-weather));
        return color+rim;
    }
};
void craft(Stage& g,Pose m,float t,float ignite){
    // Hand-sized latch, thermal blanket, radiators and antenna.
    g.box(m.p,{.433f,.451f,.423f},foil,m.b);
    g.patch(24,22,foil,[&](float u,float v,V& col){
        float f=noise(u*31,v*33);
        col*=.66f+.73f*f;
        return m((u-.5f)*.405f,(v-.5f)*.428f,.212f+.011f*f);
    },false,true);
    for(int s:{-1,1}){
        g.box(m(.219f*s,0,0),{.02f,.454f,.433f},titanium,m.b);
        g.box(m(0,.221f*s,0),{.439f,.03f,.443f},titanium,m.b);
        g.box(m(-.237f,.076f*s,0),{.025f,.023f,.317f},dark,m.b);
        g.box(m(.19f*s,0,.216f),{.017f,.451f,.019f},dark,m.b);
        for(int j=0;j<7;j++){
            g.box(m(.112f*s,-.163f+j*.052f,.214f),{.071f,.031f,.015f},dark,m.b);
            g.box(m(.112f*s,-.164f+j*.052f,.222f),{.072f,.007f,.002f},titanium,m.b);
        }
        g.rod(m(.143f*s,-.199f,-.201f),m(.143f*s,.199f,-.201f),.011f,dark,6);
    }
    g.rod(m(0,0,.206f),m(0,0,.282f),.081f,titanium,19);
    g.rod(m(0,0,.272f),m(0,0,.311f),.069f,dark,19);
    g.ball(m(0,0,.307f),{.059f,.059f,.018f},M(0x183851,GLASS),m.b,19);
    g.ring(m(0,0,.302f),m.b.z,.059f,.005f,gold,24);
    for(int i=0;i<3;i++){
        V a=m(.214f,0,0),b=m(.497f+.114f*(i==1),.245f*(i-1),-.071f);
        g.rod(a,b,.009f,titanium,8);
        g.rod(mix(a,b,.91f),b,.013f,gold,9);
    }
    // A hinged array on each side opens from a three-leaf stack.
    for(int side:{-1,1}){
        V pivot=m(0,.251f*side,.141f*side);
        g.rod(m(-.12f,.239f*side,.141f*side),m(.121f,.239f*side,.141f*side),.019f,dark,13);
        for(int row=0;row<3;row++){
            float u=smooth(.493f+.076f*row,.839f+.063f*row,t);
            float angle=(1-u)*1.51f*(row%2?1:-1)+.054f*arch(.787f+.06f*row,.973f+.01f*row,t);
            Basis b=m.b*rx(angle);
            Pose leaf{pivot+b.y*(side*.149f),b};
            g.box(leaf.p,{.481f,.293f,.019f},titanium,b);
            g.box(leaf(0,0,.011f),{.467f,.281f,.006f},dark,b);
            for(int i=0;i<8;i++)for(int j=0;j<5;j++){
                float x=(i-3.5f)*.0569f,y=(j-2)*.0529f;
                M panel(0x1b3171,GLASS);
                g.box(leaf(x,y,.014f),{.0541f,.049f,.006f},panel*(.631f+.353f*rnd(39*row+i+31*j)),b);
                g.box(leaf(x,y,.0172f),{.0021f,.0484f,.0011f},M(0xaba4a7,STEEL),b);
            }
            for(int s:{-1,1}){
                g.rod(leaf(.209f*s,-.149f,0),leaf(.209f*s,.149f,0),.005f,gold,7);
                g.rod(leaf(.139f*s,.149f*side,0),leaf(.222f*s,.149f*side,0),.014f,gold,8);
            }
            pivot=leaf(0,side*.149f,0);
        }
    }
    V a=m(-.249f,0,.091f),axis=-m.b.x;
    g.rod(a-.021f*axis,a+.017f*axis,.074f,dark,14);
    V button=a+.047f*axis-axis*(.021f*ignite);
    V bright=mix(V(1.81f,.087f,.011f),V(.117f,2.141f,.839f),ignite);
    g.rod(a+.011f*axis,button,.049f,M(bright,LAMP),17);
    g.glow(button,.084f,bright*.171f);
    for(int k=0;k<4;k++){
        V lamp=m(-.03f+.021f*k,.164f,.218f);
        g.orb(lamp,.007f,M(bright,LAMP),8);
        g.glow(lamp,.044f,bright*.2f);
    }
}
void gantry(Stage& g,Pose a){
    for(int i=-4;i<8;i++){
        Pose q=a.moved({0,.69f*i,0});
        for(int s:{-1,1}){
            for(int k:{-1,1}){
                g.rod(q(.311f*s,0,.312f*k),q(.311f*s,.69f,.312f*k),.036f,shell,11,false);
                g.rod(q(.311f*s,0,.312f*k),q(.311f*s,.69f,-.312f*k),.024f,titanium,10,false);
                g.rod(q(.311f*s,0,.312f*k),q(-.311f*s,.69f,.312f*k),.017f,shell,8,false);
                g.orb(q(.311f*s,0,.312f*k),.063f,shell,9);
                g.rod(q(.31f*s,0,.312f*k),q(-.31f*s,0,.312f*k),.021f,dark,8);
            }
        }
        g.box(q(0,.325f,0),{.239f,.595f,.369f},foil,q.b);
        g.box(q(0,.341f,.184f),{.241f,.526f,.031f},graphite,q.b);
        for(int j=0;j<6;j++)g.box(q(0,.147f+j*.078f,.211f),{.236f,.012f,.032f},titanium,q.b);
        g.rod(q(.375f,0,.201f),q(.375f,.69f,.201f),.014f,gold,7);
        g.rod(q(.284f,0,.201f),q(.391f,0,.201f),.016f,titanium,9);
    }
}
void spaceSuit(Stage& g,const Rig& r,const Costume& c,float t,V anchor){
    Tailor dress(g);dress.actor(r,c);
    Pose h=r.skull().moved({0,.059f,0});
    g.ball(h.p,{.181f,.189f,.193f},shell,h.b,36);
    g.ball(h(0,-.001f,-.087f),{.168f,.158f,.147f},dark,h.b,39);
    g.ball(h(0,-.001f,-.099f),{.154f,.144f,.148f},visor,h.b,46);
    for(int s:{-1,1}){
        g.rod(h(.126f*s,0,-.014f),h(.186f*s,0,-.014f),.063f,titanium,16);
        g.rod(h(.178f*s,0,-.014f),h(.202f*s,0,-.014f),.052f,shell,16);
        g.orb(h(.201f*s,0,-.014f),.021f,dark,10);
        g.box(h(.131f*s,.091f,-.084f),{.071f,.069f,.117f},titanium,h.b*rz(-.48f*s));
        V l=h(.138f*s,.097f,-.147f);
        g.orb(l,.027f,M(V(1.463f,1.911f,2.118f),LAMP),13);
        g.glow(l,.083f,V(.263f,.483f,.914f));
    }
    for(float y:{.238f,.289f})g.ring(r.bust()(0,y,-.014f),r.top().y,.178f,.023f,dark,31,8);
    Pose pack=r.bust().moved({0,.081f,.242f});
    g.box(pack.p,{.452f,.631f,.193f},shell,pack.b);
    g.box(pack(0,.053f,.111f),{.413f,.416f,.044f},titanium,pack.b);
    g.box(pack(0,.266f,.003f),{.462f,.027f,.207f},cuff,pack.b);
    for(int i=0;i<2;i++){
        int s=i?1:-1;
        V shoulder=r.shoulder(c.shoulder*s);
        V elbow=r.elbow(i,c.shoulder),wrist=r.hand[i].wrist;
        auto band=[&](V a,V b,float u,float radius,float width,M color){
            V k=mix(a,b,u),axis=unit(b-a)*width;
            g.rod(k-axis,k+axis,radius,color,24);
        };
        g.ball(shoulder,V(.119f),shell,r.top(),18);
        band(shoulder,elbow,.163f,.12f,.024f,dark);
        band(shoulder,elbow,.325f,.118f,.021f,cuff);
        band(elbow,wrist,.781f,.087f,.017f,cuff);
        band(elbow,wrist,.973f,.078f,.014f,titanium);
        for(int j=0;j<4;j++)band(elbow,wrist,.147f+.128f*j,.089f-j*.0027f,.008f,white*.76f);
        for(int k=0;k<7;k++)g.box(pack(.226f*s,.182f-k*.047f,.006f),{.011f,.019f,.121f},dark,pack.b);
        V dir=unit(r.hand[i].dir),axis=unit(cross(dir,r.hand[i].n));
        V inside=cross(axis,dir);
        g.ball(wrist+dir*.041f-inside*.024f,{.031f,.028f,.006f},titanium,{axis,dir,inside},12);
        for(int j=-1;j<=1;j++)g.rod(wrist+dir*(.041f+.011f*j)-inside*.03f-axis*.022f,wrist+dir*(.041f+.011f*j)-inside*.03f+axis*.022f,.002f,graphite,6);
        V a=r.hip()+r.bottom().x*(.084f*s),ankle=r.foot[i](0,.094f,0);
        V knee=Rig::joint(a,ankle,r.kneehint[i],.423f,.423f);
        band(a,knee,.47f,.117f,.023f,cuff);
        band(knee,ankle,.518f,.091f,.016f,cuff);
        g.ball(knee,V(.091f),shell,r.top(),15);
        Pose boot=r.foot[i];
        g.ball(boot(0,.091f,-.024f),{.076f,.102f,.154f},white,boot.b,16);
        g.box(boot(0,.036f,-.05f),{.147f,.058f,.279f},graphite,boot.b);
        for(int j=0;j<7;j++)g.box(boot(0,.011f,-.164f+j*.036f),{.148f,.017f,.014f},titanium,boot.b);
        V q=pack(.213f*s,-.236f,0);
        g.rod(q,pack(.246f*s,-.236f,0),.037f,dark,14);
        g.curve(pack(.247f*s,-.236f,0),pack(.371f*s,-.217f,.031f),r.hip()+r.top()*V(.317f*s,-.141f,-.237f),r.bust()(.092f*s,.076f,-.194f),.021f,graphite,24,8);
    }
    Pose unit=r.bust().moved({0,.119f,-.166f});
    g.box(unit.p,{.281f,.171f,.131f},shell,unit.b);
    g.box(unit(0,0,-.071f),{.269f,.127f,.016f},dark,unit.b);
    for(int k=0;k<5;k++){
        V p=unit(-.091f+.047f*k,.004f,-.081f);
        g.rod(p,p-unit.b.z*.027f,.017f,k%2?cuff:shell,9);
    }
    V tether=pack(.161f,-.226f,.114f);
    g.tube(67,8,white,[&](float u,float& r,V& col){
        r=.012f;
        if(int(u*67)%7<2)col=cuff.c;
        return bez(anchor,anchor+V(.82f,-.34f+.24f*sin(t*6),.4f),tether+V(-.494f,-.597f,-.201f),tether,u);
    },Z);
    g.ring(tether,pack.b.z,.036f,.011f,gold,14);
}
void film(Stage& g){
    float t=g.time,arrive=smooth(-.162f,.481f,t),release=smooth(.527f,.996f,t);
    float press=pulse(.237f,.471f,.547f,.737f,t),lit=smooth(.474f,.509f,t);
    g.cam.eye={.39f-.412f*t,1.481f-.478f*t,3.251f-.267f*arch(0,1,t)+.238f*t};
    g.cam.look={-.187f+.27f*t,1.014f+.115f*arrive-.037f*release,0};
    g.cam.fov=37.14f;g.cam.roll=-.216f+.407f*t;g.cam.set(g.w,g.h);
    auto& l=g.light;l.sun=sunrise;l.key={2.37f,2.19f,2.023f};
    l.sky={.081f,.123f,.221f};l.bounce={.067f,.171f,.376f};
    l.rim={.311f,.471f,.811f};l.exposure=.87f;l.fog=0;l.saturation=1.097f;
    l.shadowResolution=1120;l.shadowSpan=3.71f;l.center={-.179f,1.29f,0};l.shadowStrength=.991f;l.penumbra=.86f;
    l.bloom=.217f;l.vignette=.183f;l.grain=1.03f;
    Planet earth{norm(V(.446f,-.853f,-1)),.684f,t};
    g.backdrop=[=](V d,float u,float v){return earth.image(d);};
    for(int i=0;i<84;i++){
        V d=norm(V(.98f*rs(i+7751),.61f*rs(i+17),-1));
        if(dot(d,earth.axis)>sqrtf(1-sq(earth.radius))-.034f)continue;
        g.glow(g.cam.eye+d*81.f,.071f+.08f*rnd(i),V(1.29f,1.41f,1.78f));
        if(i%5==0)g.glow(g.cam.eye+d*81.f,.541f,V(.068f,.081f,.16f));
    }
    Pose frame{{-2.059f,.561f,-.184f},rz(-.153f)};
    gantry(g,frame);
    Pose satellite{{.739f+.11f*release,1.124f+.025f*arrive+.028f*release,.029f-.29f*release},rz(-.284f+.174f*arrive-.359f*release)*ry(.522f-.31f*release)*rx(.084f+.111f*t)};
    craft(g,satellite,t,lit);
    Rig r;r.root={{-.967f+.706f*arrive-.301f*release,.931f+.146f*arrive+.017f*release,-.127f+.191f*arrive+.026f*release},rz(-.297f-.253f*arrive+.247f*release)*ry(-2.114f-.093f*t)};
    r.chest=rx(-.046f*press+.074f*release);
    r.head=rx(-.136f+.109f*press-.058f*release)*ry(-.193f-.071f*release);
    Costume c;c.hairdo=BLANK;c.cloth=white;c.skin=c.cloth;c.pants=white;c.lapel=cuff;c.belt=graphite;c.thread=titanium;
    c.dress=PARKA;c.build=1.302f;c.waist=.161f;c.shoulder=.206f;c.hip=.184f;c.shoe=white;c.gloves=true;c.glove=white;
    for(int i=0;i<2;i++){
        int s=i?1:-1;
        V a=r.hip()+r.bottom().x*(.097f*s);
        float angle=-.329f-.322f*arrive-.147f*release+s*(.318f+.134f*release);
        V dir=rz(angle)*V(0,-1,0);
        r.foot[i]={a+dir*(.789f-.079f*s+.055f*sinf(4*t+i)) + Z*(.12f*s),rz(angle-.361f+.137f*sin(t*7+i))*ry(-1.746f+.241f*s)};
        r.kneehint[i]=r.bottom()*V(.241f*s,-.121f,-1);
    }
    V a=r.shoulder(c.shoulder),b=r.shoulder(-c.shoulder);
    V tip=satellite(-.297f+.021f*lit,0,.091f);
    V finger=unit(V(.936f,-.267f,-.19f));
    V target=tip-finger*.151f;
    V q=a+V(.302f+.116f*arrive,-.205f+.024f*release,.033f+.098f*release);
    r.hand[1]={mix(q,target,press),mix(V(.66f,-.328f+.656f*release,.243f),finger,press),-Z-Y*.117f,.421f-.392f*press,1.271f};
    r.hand[0]={b+V(.219f+.059f*press,-.461f+.032f*press,-.164f),V(-.073f,-.919f,-.147f),Z,.21f};
    r.elbowhint={-X-Y-Z*.27f,-Y+Z*.287f-X*.113f};
    spaceSuit(g,r,c,t,frame(.375f,.183f,.201f));
    g.lamp(r.skull()(.274f,.43f,-.647f),V(.148f,.137f,.117f),.51f);
    g.lamp(tip,mix(V(.021f,.004f,.004f),V(.011f,.049f,.041f),lit),.11f);
    g.shader=[=](V p,V n,V view,Surface s,V col,float u,float v){
        if(dot(n,view)<0)n=-n;
        if(s==IRIS){
            V reflet=n*(2*dot(n,view))-view;
            V world=earth.image(reflet);
            float sun=clamp(dot(reflet,sunrise));
            float edge=p3(1-clamp(dot(n,view)));
            col=V(.174f,.071f,.008f)+sat(world,.12f)*V(1.96f,.99f,.213f)+V(4.5f,3.1f,1.4f)*expf(-34*(1-sun))+V(.24f,.17f,.055f)*edge;
        }
        if(s==WAX){
            float k=noise(u*17,v*17),q=noise(u*38,v*49);
            float fold=.5f+.5f*cosf(8.414f*k+2.341f*q);
            col=col*V(1.25f,.91f,.42f)*(.47f+.87f*fold)+V(.51f,.207f,.017f)*(.14f+.394f*fold+.11f*q);
        }
        if(s==GLASS){
            V reflected=n*(2*dot(n,view))-view;
            float shine=expf(-sq((reflected.x-reflected.y*.42f-.127f)/.106f));
            col+=V(.347f,.495f,1.039f)*shine;
        }
        return col;
    };
}
}
