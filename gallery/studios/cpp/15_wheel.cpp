#include "world.hpp"
namespace wheel {
M red(0x934431,CERAMIC),slip(0xb87051,CERAMIC),wet(0x543022,CERAMIC),skin(0x8c472d,SKIN),nail(0xc37f61,WAX),apron(0x133942,WOOL),shirt(0xdfd2ac,WOOL),wood(0x54301b,OAK),black(0x201925,STEEL),gold(0xbf7f34,BRASS),porcelain(0xd6c79d,ENAMEL);
float spline(const array<float,11>& a,float u){
    float w=clamp(u)*10.f;
    int i=min(9,int(w));
    return hermite(a[max(0,i-1)],a[i],a[i+1],a[min(10,i+2)],w-i);
}
struct Throw{
    float t,draw,collar,finish,theta,H,wall;
    array<float,11> radial;
    Throw(float time):t(time){
        draw=smooth(-.054f,.576f,t);
        collar=smooth(.367f,.757f,t);
        finish=smooth(.661f,.891f,t);
        theta=tau*(t*6.971f-1.82f*t*t);
        H=.103f+.097f*draw+.051f*collar+.013f*finish;
        constexpr array<float,11> low{.091f,.098f,.109f,.116f,.121f,.124f,.124f,.12f,.113f,.103f,.098f};
        constexpr array<float,11> jug{.071f,.073f,.079f,.086f,.089f,.091f,.091f,.091f,.091f,.088f,.086f};
        constexpr array<float,11> high{.056f,.068f,.089f,.106f,.111f,.103f,.082f,.054f,.044f,.044f,.054f};
        for(int i=0;i<=10;i++){
            radial[i]=mix(mix(low[i],jug[i],draw),high[i],collar);
            if(i>8)radial[i]+=finish*(i==10?.018f:.005f);
        }
        // Incompressible clay. Solve for the wall thickness with an annular
        // section integral and a fixed mass reserved for the floor.
        float a=.003f,b=.057f;
        for(int it=0;it<18;it++){
            float h=(a+b)*.5f;
            float volume=0;
            for(int j=0;j<96;j++){
                float v=(j+.5f)/96;
                float r=spline(radial,v);
                float inside=v*H<.011f?0.f:max(0.f,r-h);
                volume+=(r*r-inside*inside)*(pi*H/96);
            }
            if(volume<.001383f)a=h;else b=h;
        }
        wall=(a+b)*.5f;
    }
    float R(float y)const{return spline(radial,y/H);}
    V point(int s,float y,float a,float extra=0)const{
        V d(cosf(a)*s,0,sinf(a));
        return Y*y+d*(R(y)+extra);
    }
    void shape(Stage& g)const{
        auto side=[&](float u,float v,bool inner,V& c){
            float raw=tau*u,a=raw+theta;
            float y=inner?mix(.011f,H,v):v*H;
            float ring=y*836.f-raw*2.f+.111f*sin(raw*3.f);
            float groove=(.000358f*sin(ring)+.000294f*sin(y*457.f+raw)) * arch(.0f,1.03f,v);
            float uneven=.00094f*sinf(raw*3.f+v*1.351f)*(1-.713f*finish);
            float r=R(y)+groove+uneven-wall*int(inner);
            y+=.0011f*p3(v)*sinf(3*raw+1.24f)*(1-.737f*finish);
            float lines=sinf(y*121.f+sin(11*raw)*.084f);
            c*=.961f+.047f*lines+.049f*cosf(ring)+.055f*noise(17*u,193*v);
            float trace=smooth(.737f,.89f,noise(17*cosf(raw)+11*sinf(raw),63*v+raw*.29f));
            c*=1+.141f*trace;
            if(inner)c*=.27f+.56f*v;
            if(v>.951f)c*=1.079f;
            return polar(a,r)+Y*y;
        };
        g.patch(151,214,red,[&](float u,float v,V& c){return side(u,v,false,c);},true);
        g.patch(104,74,red,[&](float u,float v,V& c){return side(u,v,true,c);},true);
        g.patch(139,15,slip,[&](float u,float v,V& c){
            float a=tau*u+theta;
            V color;
            V b=side(u,1,false,color);
            return b+polar(a,.5f*wall*(cosf(pi*v)-1)) +Y*(.41f*wall*sinf(pi*v));
        },true);
        g.rod(O,Y*.0112f,R(.011f)-.5f*wall,wet,77);
        // The slurry rotates with the dark wood wheel head.
        g.rod(-Y*.038f,O,.274f,black,87);
        g.rod(-Y*.007f,Y*.0002f,.269f,wood,81);
        g.patch(106,52,wet,[&](float u,float v,V& c){
            float a=tau*u;
            float r=.049f+.197f*v+.017f*v*noise(7*cosf(a),7*sinf(a));
            float ring=sinf(514*r+2*a);
            float puddle=noise(7*cosf(a),7*sinf(a)+v*4.f);
            c*=.87f+.12f*ring+.27f*puddle;
            return polar(a+theta,r)+Y*(.00187f+.00032f*ring+.00051f*puddle);
        },true);
        for(int i=0;i<7;i++)g.ring(Y*.0004f,Y,.094f+.022f*i,.0021f,slip*.89f,74,6);
        for(int i=0;i<216;i++){
            float a=theta+tau*rnd(i+217),r=R(0)+rnd(i+67)*(.246f-R(0));
            float k=.0007f+.002f*p3(rnd(i+3321));
            V q=polar(a,r)+Y*.0027f;
            g.ball(q,{k*.83f,k*.47f,k*1.662f},i%3?red:slip,ry(-a),7);
        }
        for(int i=0;i<63;i++){
            float u=frac(rnd(i+91)+t*2.63f);
            float a=tau*rnd(i+97)+theta-u*.81f;
            V p=polar(a,.177f+.22f*u)+Y*(.047f*arch(0,1,u)-.147f*u*u);
            g.orb(p,.00068f+.00062f*rnd(i),slip,7);
        }
    }
};
struct Potter{
    const Throw& clay;
    int sign;
    float t,lift,topY,theta;
    V leave,heel;
    float digitY(float j)const{return topY-.01841f*j-.001f*sq(j-1.29f);}
    float rootA(float j)const{return theta-.031f*j;}
    V joint(float j)const{
        float y=digitY(j);
        return clay.point(sign,y,rootA(j),.017f)+leave;
    }
    Potter(const Throw& vase,int side):clay(vase),sign(side){
        t=clay.t;
        lift=smooth(side>0?.861f:.792f,side>0?1.02f:.971f,t);
        topY=side>0?clay.H-.013f-.027f*arch(.03f,.647f,t):.083f+.061f*clay.draw+.047f*clay.collar-.037f*clay.finish;
        theta=(side>0?-.131f:.041f)+.07f*sin(t*8.3f+side)-.16f*lift;
        leave=V(sign*.094f,.061f,-.146f)*lift;
        V root=joint(1.5f);
        heel=root+V(.054f*sign,.004f,-.078f);
    }
    V normal(float a)const{return V(cosf(a)*sign,0,sinf(a));}
    V finger(int j,float v,float& a)const{
        float y=digitY(j)+.0031f*sin(pi*v)+.001f*sign*sinf(t*16.f+v*.4f+j);
        float L=j==0?.076f:j==1?.082f:j==2?.073f:.059f;
        float thickness=j==3?.0071f:.00792f;
        float r=clay.R(y)+thickness;
        float travel=v*L/r;
        a=rootA(j)+travel;
        float clearance=.0081f*sq(1-v)+.0013f*sin(pi*v);
        V p=clay.point(sign,y,a,thickness+clearance);
        V stretch=normal(a)*sq(v)*.021f;
        return p+leave+stretch*lift;
    }
    void fingers(Stage& g)const{
        for(int j=0;j<4;j++){
            float w=j==3?.00858f:.01004f;
            g.tube(38,16,skin,[&](float v,float& r,V& c){
                float a;
                float knuckle=arch(.29f,.59f,v)+.76f*arch(.657f,.872f,v);
                float pad=arch(.783f,1.01f,v);
                r=w*(1.117f-.256f*v+.079f*knuckle+.106f*pad);
                c=mix(c,slip.c*.771f,.56f*smooth(.026f,.728f,v));
                c*=1+.061f*knuckle;
                return finger(j,v,a);
            },Y);
            float a;
            V tip=finger(j,1.f,a),joint=finger(j,.873f,a);
            V last=finger(j,.803f,a),d=unit(tip-last);
            V outer=unit(reject(normal(a),d));
            V tangent=cross(d,outer);
            float radius=.858f*w;
            g.ball(tip,{radius*.986f,radius*.962f,radius},M(mix(skin.c,slip.c*.771f,.56f),SKIN),{tangent,d,outer},16);
            g.ball(joint+d*.0047f+outer*(w*.943f),{.556f*w,.629f*w,.151f*w},nail*.784f,{tangent,d,outer},16);
            // Small knuckle creases stop short of the pads.
            for(float u:{.389f,.441f,.724f}){
                float k;
                V p=finger(j,u,k);
                V n=normal(k);
                V e=turn(n,unit(d),.741f),f=turn(n,unit(d),-.741f);
                g.curve(p+e*(w*.839f),p+n*(w*1.361f),p+f*(w*.841f),.000223f,skin*.85f,9,5);
            }
        }
        V a=heel+V(-.016f*sign,.021f,.014f);
        V b=joint(0)+V(.024f*sign,.011f,-.018f);
        V c=joint(0)+V(-.015f*sign,.052f,-.024f);
        V tip;
        if(sign>0){
            c=V(clay.R(clay.H)+.014f,clay.H+.039f,-.052f)+leave;
            tip=V(clay.R(clay.H)-.007f,clay.H+.009f,-.023f)+leave;
        }else{
            tip=clay.point(sign,min(clay.H-.006f,topY+.021f),-.032f,.008f)+leave;
        }
        g.tube(21,16,skin,[&](float v,float& r,V& col){
            r=.021f-.0101f*v+.0037f*arch(.44f,.727f,v);
            col=mix(skin.c,slip.c,.79f*smooth(.24f,.84f,v));
            return bez(a,b,c,tip,v);
        });
        g.orb(tip,.0111f,M(mix(skin.c,slip.c*.91f,.661f),SKIN),18);
        V pad=unit(tip-c),n=unit(reject(Y,pad));
        g.ball(tip-pad*.0051f+n*.0109f,{.0067f,.0084f,.00166f},nail*.791f,{cross(pad,n),pad,n},16);
    }
    void palm(Stage& g,V shoulder)const{
        V elbow=Rig::joint(shoulder,heel,V(sign*.957f,-1,.056f),.289f,.273f);
        V axis=unit(heel-elbow); Basis end=upframe(axis,Y);
        g.patch(42,31,skin,[&](float u,float value,V& c){
            float v=smooth(.151f,1.f,value);
            float join=smooth(.011f,.377f,value);
            float a=u*tau;
            float j=1.5f-1.674f*cosf(a);
            V root=joint(clamp(j,0,3));
            V at=heel+Y*(.031f*cosf(a));
            V q=mix(at,root,v)+Y*(.0041f*arch(0,1,v)*cosf(a));
            float w=.022f+.0051f*sinf(v*pi)-.009f*smooth(.627f,1,v);
            V palm=unit(V(.767f*sign,.019f,.682f));
            q+=palm*(w*sinf(a));
            q+=X*(sign*(.0064f*arch(0,1,v)+.001f*cosf(4*a)));
            c=mix(c,slip.c,.221f*sq(v));
            V wrist=heel-axis*(.031f-.117f*value)+end.x*(.032f*cosf(a))+end.z*(sign*.025f*sinf(a));
            return mix(wrist,q,join);
        },true);
        for(int j=0;j<4;j++){
            g.orb(joint(j),j==3?.0101f:.0122f,skin,15);
        }
        // Webbing at the base of each finger and the broad pad at the thumb.
        V thumb=heel+V(-.016f*sign,.019f,.017f);
        g.curve(thumb,joint(0)+V(.017f*sign,.015f,-.026f),joint(0)-V(.002f*sign,.001f,.005f),.016f,skin,11,14,.011f);
        for(int j=0;j<3;j++){
            V a=joint(j),b=joint(j+1);
            V q=mix(a,b,.47f);
            V away=unit(V(.68f*sign,0,-1));
            g.spindle(q+away*.036f,q-away*.012f,.012f,.011f,skin,Y,21);
        }
        fingers(g);
    }
    void arm(Stage& g,V shoulder)const{
        V elbow=Rig::joint(shoulder,heel,V(sign*.957f,-1,.056f),.289f,.273f);
        V axis=unit(heel-elbow);
        Pose a{elbow,upframe(heel-elbow,Y)};
        float l=len(heel-elbow);
        g.lathe(a,{{0,.039f,.041f},{.081f,.044f,.042f},{.162f,.038f,.036f},{l-.049f,.034f,.029f},{l-.031f,.032f,.025f}},skin,42);
        g.orb(elbow,.043f,skin,16);
        Tailor suit(g);
        suit.sleeve(shoulder,elbow,.062f,.056f,shirt,X,.019f,.4f);
        g.orb(elbow,.074f,shirt,17);
        suit.sleeve(elbow,elbow+axis*.11f,.058f,.041f,shirt,X,.007f,.7f);
        g.rod(elbow+axis*.087f,elbow+axis*.117f,.059f,shirt,21);
        if(sign<0){
            g.ring(heel-axis*.059f,axis,.036f,.0036f,gold,23);
            g.ring(heel-axis*.071f,axis,.037f,.0014f,gold,25);
        }
    }
};
void room(Stage& g,float t){
    for(int i=0;i<16;i++){
        g.box({(i-7.5f)*.136f,-.121f,-.06f},{.134f,.089f,.916f},wood*(.611f+.671f*rnd(i+267)));
    }
    g.rod(-Y*.127f,-Y*.021f,.231f,black,49);
    g.ring(-Y*.039f,Y,.311f,.029f,porcelain,73);
    g.rod(-Y*.081f,-Y*.041f,.313f,wet,61);
    g.box({0,.516f,-1.91f},{4.1f,2.131f,.11f},M(0x653322,WALL));
    for(int j=0;j<4;j++){
        float y=j*.276f-.089f;
        g.box({0,y,-1.503f},{3.94f,.041f,.351f},wood);
        for(int k=-7;k<=7;k++){
            float x=k*.261f;
            M glaze=(k+j)%4==0?porcelain:((k+j)%4==1?red:M(0x1b6967,ENAMEL));
            float h=.116f+.114f*rnd(j*93+k+75);
            g.lathe({V(x,y+.019f,-1.451f),{}},{{0,.047f,.047f},{h*.229f,.071f,.071f},{h*.48f,.09f,.09f},{h*.71f,.087f,.087f},{h*.914f,.04f,.04f},{h,.044f,.044f}},glaze,16);
        }
    }
    g.box({-.926f,.562f,-.813f},{.042f,1.44f,1.123f},M(V(2.843f,1.363f,.627f),LAMP));
    for(int j=0;j<5;j++)g.box({-.89f,.563f,-1.307f+j*.262f},{.084f,1.481f,.044f},wood);
    for(int j=0;j<3;j++)g.box({-.881f,.019f+.417f*j,-.814f},{.084f,.032f,1.139f},wood);
    for(int j=0;j<221;j++){
        V p(.613f*rs(j+431)+t*.19f,.664f*rnd(j+191)+.161f*sin(t*3.17f+j),-.34f+.54f*rs(j+501));
        g.glow(p,.000517f+.0014f*rnd(j+137),V(1.081f,.577f,.243f));
    }
}
void film(Stage& g){
    float t=g.time;
    Throw vase(t);
    g.cam.eye={-.173f+.341f*t,.223f+.153f*t,.573f+.11f*t};
    g.cam.look={.014f*(-.5f+t),.071f+.071f*smooth(0,.79f,t),0};
    g.cam.fov=26.63f+.41f*t;g.cam.set(g.w,g.h);
    auto& l=g.light;l.sun=norm({-.821f,.393f,-.287f});l.key={1.774f,1.146f,.818f};
    l.sky={.269f,.338f,.527f};l.bounce={.312f,.213f,.181f};l.rim={.48f,.287f,.144f};
    l.fog=.147f;l.fogstart=.627f;l.haze={.239f,.083f,.044f};l.shadowSpan=.834f;l.shadowResolution=798;
    l.shadowBias=.000143f;l.center={0,.131f,0};l.penumbra=2.637f;l.exposure=.816f;l.saturation=.987f;
    l.focus=.556f+.119f*t;l.aperture=7.82f;l.vignette=.273f;l.bloom=.141f;
    g.lamp(V(-.36f,.41f,.27f),V(.287f,.244f,.198f),.211f);
    g.lamp(V(.323f,.141f,-.391f),V(.074f,.136f,.211f),.311f);
    g.backdrop=[](V d,float u,float v){return V(.081f,.027f,.013f);};
    room(g,t);vase.shape(g);
    Rig r;r.root={{0,-.087f,-.513f},ry(pi)};r.chest=rx(-.287f-.163f*sin(t*pi));
    Costume c;c.hairdo=BLANK;c.cloth=apron;c.lapel=shirt;c.dress=COAT;c.build=1.22f;c.hip=.178f;c.waist=.159f;c.shoulder=.207f;
    Tailor tailor(g);tailor.bodice(r,c);
    Pose bib=r.bust();
    auto cloth=[&](float u,float v){
        float x=(u-.5f)*(.364f-.069f*v);
        return bib(x,-.183f+.411f*v,-.209f+.041f*sq(x/.165f)+.007f*sinf(v*6+u*23));
    };
    g.patch(32,28,apron,[&](float u,float v,V& col){
        col*=.89f+.178f*cosf(33*u+v*2.7f);
        if(v>.957f)col*=1.62f;
        if(noise(51*u,57*v)>.73f&&noise(13*u,11*v)>.62f)col=mix(col,slip.c,.477f);
        return cloth(u,v);
    });
    g.patch(23,8,apron*1.41f,[&](float u,float v,V& col){
        if(v>.867f)col*=2;
        return cloth(.267f+.466f*u,.181f+.424f*v)-bib.b.z*.013f;
    });
    array<V,16> contacts{};int index=0;
    for(int sign:{-1,1}){
        Potter hand(vase,sign);
        V shoulder=r.shoulder(-sign*c.shoulder);
        hand.arm(g,shoulder);
        hand.palm(g,shoulder);
        for(int j=0;j<4;j++)for(float u:{.65f,.97f}){
            float a;contacts[index++]=hand.finger(j,u,a);
        }
    }
    g.shader=[=](V p,V n,V view,Surface type,V col,float u,float v){
        if(dot(n,view)<0)n=-n;
        if(type==CERAMIC||type==SKIN||type==WAX){
            V q=n*(2*dot(n,view))-view;
            float window=smooth(.844f,.917f,dot(q,norm(V(-.771f,.42f,.326f))));
            float rim=smooth(.912f,.994f,dot(q,norm(V(.63f,.31f,-.74f))));
            float scan=.35f+.65f*smooth(.026f,.111f,abs(frac(q.z*4.7f+q.y*.6f)-.5f));
            float rough=type==CERAMIC?.39f:type==WAX?.214f:.071f;
            float mud=noise(p.x*617.f+p.z*137.f,p.y*579.f);
            col*=.942f+.109f*mud;
            if(type==CERAMIC&&p.y>.014f){
                float dist=.019f;
                for(int i=0;i<16;i++)dist=min(dist,len2(p-contacts[i]));
                col*=1-.671f*expf(-dist*3417.f);
                rough*=1-.697f*expf(-dist*2776.f);
            }
            if(type==SKIN){
                float d=noise(u*31+13.f,v*34.2f);
                float streak=.87f-.096f*noise(13*u,28*v);
                float wet=smooth(streak,streak+.09f,d)*.44f;
                col=mix(col,col*V(1.53f,1.4f,1.29f),wet);
                rough+=.219f*wet;
            }
            col+=(V(1.053f,.719f,.541f)*(scan*window)+V(.791f,.913f,1.076f)*rim)*(rough*(.61f+.63f*mud));
        }
        return col;
    };
}
}
