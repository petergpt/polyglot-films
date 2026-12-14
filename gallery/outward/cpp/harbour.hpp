#pragma once
#include "journey.hpp"

// The pop-up folds are drawn at the workbench in mm, then set down
// inside the open envelope. Each section is pulled by the one below.
struct PopUp{
    Shot& shot;
    Stage& g;
    float f,fan,upright,alive;
    M white{0xffefd2,PAPER},shade{0xd3b888,PAPER},dark{0x162d42,PAPER},
      red{0xca1927,PAPER},redEdge{0x821324,PAPER},sea{0x1a5e79,PAPER},deep{0x10364c,PAPER};
    M window;
    PopUp(Shot& s):shot(s),g(s.g),f(s.f),fan(smooth(65,79,f)),
       upright(smooth(69,88,f)),alive(s.answer),
       window(mix(rgb(0x442625),warm(3.4f),smooth(76,88,f)),LAMP){}
    void seaCards(){
        // Fold crests are cut out of overlapping sheets of dyed stock.
        for(int j=0;j<4;j++){
            float radius=78-j*7.5f,z0=j==0?-23.f:j==1?12.f:j==2?21.f:30.f;
            float mov=sin(f*.157f+j*.8f);
            float h=j==0?14.f:11.8f-j*1.37f;
            float a=1.31f*(1-smooth(64+2*j,80+1.5f*j,f))+.071f*mov;
            auto p=[&](float u,float v){
                float x=radius*(2*u-1);
                float wave=(6.5f+.44f*j)*u+.12f*mov+j*.21f;
                float curl=sq(frac(wave));
                float brim=h*(.526f+.612f*curl+.173f*sinf(wave*tau));
                float s=v*brim*(.42f+.68f*arch(0,1,u));
                return V(x,s*cosf(a)+.45f,z0+s*sinf(a)+2.73f*sinf(tau*u*3+j*.31f));
            };
            M color=j==1?deep:j==2?sea:j==3?M(0x168a92,PAPER):M(0x2d7786,PAPER);
            g.patch(146,2,color,[&](float u,float v,V& c){
                c*=.58f+.44f*v;
                return p(u,v);
            });
            g.patch(146,1,white,[&](float u,float v,V& c){
                return p(u,.793f+.207f*v)+V(0,.026f,.162f);
            });
            g.patch(68,1,color,[&](float u,float v,V& c){
                return p(u,0)+Z*(4*v);
            });
        }
        // The wave at the foot of the tower catches foil along its curl.
        for(int side:{-1,1}){
            float x=side*47;
            float phase=.058f*f+side*.54f;
            float z=18+side*4.f;
            float sw=sin(phase)*2;
            auto rim=[&](float t){return bez(V(x+side*17,0,z),V(x+side*4,14+sw,z-2),
                           V(x-side*12,19+sw,z),V(x-side*10,11+sw,z),t);};
            g.patch(21,3,sea,[&](float u,float v,V& c){
                V q=rim(u);
                c*=.48f+.58f*v;
                return mix(V(x+side*19-35*side*u,.4f,z+1.7f),q,v);
            });
            g.tube(19,5,white,[&](float t,float& r,V&){r=.31f+.68f*t;return rim(t);});
            for(int i=0;i<2;i++){
                V k=V(x-side*(12+2*i),14+sw+3*i,z+.31f);
                g.ball(k,{.68f,1.72f,.35f},white,rz(-.65f*side),10);
            }
        }
    }
    static constexpr int panels=16;
    V point(float a,float y,float edge=0){
        float r=22.1f-.126f*y;
        return polar(a,r+edge)+Y*y;
    }
    void band(float bottom,float top,M m,float fold){
        for(int j=0;j<panels;j++){
            float a=tau*(j-.5f)/panels,b=tau*(j+.5f)/panels;
            auto p=[&](float theta,float y,int layer){
                float buckle=layer*(1-upright)*fold;
                return point(theta,y,buckle);
            };
            float middle=.5f*(bottom+top);
            M tone=m*(j%2?.962f:1.f);
            g.quad(p(a,bottom,0),p(b,bottom,0),p(b,middle,1),p(a,middle,1),tone);
            g.quad(p(a,middle,1),p(b,middle,1),p(b,top,0),p(a,top,0),tone*.967f);
        }
    }
    void tower(){
        band(5,14,deep,4);
        band(14,27,white,6);
        band(27,41,red,7);
        band(41,54,white,5);
        band(54,66,white,6);
        band(66,70,red,1.8f);
        for(float y:{14.f,27.f,41.f,54.f,66.f}){
            float r=22.15f-.126f*y;
            g.ring(Y*y,Y,r,y==54?.182f:.352f,y==54?shade:y==14?dark:redEdge,16,5);
        }
        for(int i:{2,4,6}){
            float a=tau*i/panels;
            V radial=polar(a),side=cross(Y,radial);
            Basis b={side,unit(Y-radial*.126f),unit(radial+Y*.126f)};
            bool door=i==4;
            for(float y:{19.f,48.f,60.f}){
                V centre=point(a,y,.017f);
                bool big=door&&y==19;
                float w=big?7.4f:4.62f,h=big?13.6f:6.9f;
                auto at=[&](float x,float y,float z){return centre+b*V(x,y,z);};
                g.box(at(0,0,-.2f),{w+1.35f,h+1.12f,.65f},shade,b);
                g.box(at(0,0,.242f),{w,h,.56f},dark,b);
                if(big){
                    g.box(at(0,0,.643f),{w*.69f,h*.85f,.26f},red,b);
                    g.orb(at(1.57f,-.43f,1.01f),.366f,brightGold,8);
                    g.box(at(0,7.2f,1.4f),{w+1.27f,.64f,3.3f},dark,b);
                }else{
                    g.box(at(0,0,.619f),{w*.66f,h*.72f,.18f},window,b);
                    g.box(at(0,0,.751f),{w*.82f,.54f,.33f},dark,b);
                    g.box(at(0,0,.783f),{.412f,h*.84f,.36f},dark,b);
                    g.box(at(0,-h*.5f,.92f),{w+1.22f,.71f,1.9f},redEdge,b);
                }
            }
        }
        // Corbels, an annular gallery and a folded paper lantern room.
        for(int j=0;j<12;j++){
            float a=tau*j/12;
            V n=polar(a);
            g.tri(n*13.91f+Y*64,n*19+Y*72,n*12+Y*72,dark);
        }
        g.cone(Y*69,Y*72,14.6f,20,dark,24);
        g.rod(Y*72,Y*73,20,sea,24);
        g.ring(Y*72.8f,Y,20,.61f,brightGold,24);
        g.rod(Y*73,Y*78,12.89f,red,16);
        for(int j=0;j<18;j++){
            V v=polar(tau*j/18,18.45f);
            g.rod(Y*73+v,Y*80.66f+v,.429f,dark,7,false);
        }
        for(float y:{76.7f,80.32f})g.ring(Y*y,Y,18.45f,.446f,dark,36);
        g.ring(Y*80.73f,Y,18.45f,.366f,gilt,36);
        g.cone(Y*77.4f,Y*80.5f,13.47f,11.36f,dark,24);
        g.rod(Y*80.5f,Y*82,11.67f,brightGold,24);
        for(int j=0;j<10;j++){
            float a=(j+.5f)*tau/10;
            V v=polar(a,11.78f);
            g.rod(Y*81+v,Y*100+v,.832f,dark,7);
            g.rod(Y*82+v,Y*99+v,.42f,gilt,6);
        }
        g.cone(Y*81.6f,Y*99.6f,8.4f,8.4f,M(mix(rgb(0x82512d),shine(4.66f),alive),LAMP),22);
        for(float y:{83.f,85.5f,88.f,90.5f,93.f,95.5f,98.f}){
            g.ring(Y*y,Y,8.45f,.418f,M(mix(rgb(0xac8663),warm(1.9f),alive),LAMP),24,7);
        }
        g.rod(Y*99,Y*101,13.2f,dark,24);
        g.ring(Y*100.7f,Y,13.2f,.762f,gilt,24);
        for(int j=0;j<16;j++){
            float a=tau*(j-.5f)/16,b=tau*(j+.5f)/16;
            V p=Y*101+polar(a,17.92f),q=Y*101+polar(b,17.92f);
            g.tri(p,q,Y*116.8f,red*(j%2?.844f:1.04f));
            g.rod(p,Y*116.72f,.197f,redEdge,5,false);
        }
        g.ring(Y*101,Y,17.94f,.777f,redEdge,16,6);
        g.ring(Y*101.41f,Y,17.54f,.235f,brightGold,16,6);
        g.rod(Y*115,Y*122,.55f,gilt,8);
        g.orb(Y*117.15f,1.685f,brightGold,14);
        g.orb(Y*122.4f,.765f,brightGold,10);
    }
    void cove(){
        RNG rng(3075);
        for(int j=0;j<24;j++){
            float a=tau*j/24;
            V centre=polar(a);
            centre=centre*V(24,0,11);
            float h=rng.f(5,15),r=rng.f(7.3f,11.37f);
            V top=centre+Y*h+V(rng.s()*3,0,rng.s()*3);
            V col=mix(rgb(0x324551),rgb(0x945037),rng.f());
            for(int i=0;i<6;i++){
                auto p=[&](int u){return centre+polar(u*tau/6,r)+Y*.34f;};
                g.tri(p(i),p(i+1),top,M(col*rng.f(.74f,1.17f),PAPER));
            }
        }
        Pose b{{-37,5,-3},ry(-.25f)};
        g.box(b(0,7,0),{22,14,14},white,b.b);
        for(int s:{-1,1}){
            g.tri(b(-11,14,s*7),b(11,14,s*7),b(0,21,s*7),white);
            g.quad(b(0,21,-9),b(13*s,13,-9),b(13*s,13,9),b(0,21,9),red);
            g.rod(b(0,21,9),b(s*13,13,9),.588f,redEdge,6);
            g.box(b(6*s,8,7.2f),{4.6f,5,.66f},dark,b.b);
            g.box(b(6*s,8,7.68f),{3.1f,3.71f,.34f},window,b.b);
        }
        g.box(b(-6,18,-3),{3.7f,10,3.6f},white,b.b);
        g.box(b(-6,23,-3),{4.4f,1.5f,4.1f},red,b.b);
        for(int i=0;i<5;i++){
            float base=4.5f+1.29f*i;
            g.box({0,base,29-1.61f*i},{9.1f,1.31f,2.07f},i%2?shade:white);
        }
        // Smaller, offset folds form a pair of lonely wind-shaped pines.
        for(int i=0;i<3;i++){
            V c=i==0?V(36,0,-6):i==1?V(47,0,-11):V(-59,0,-16);
            float h=i==0?25.f:i==1?18.f:23.f;
            g.rod(c,c+Y*h,.73f,board,6);
            for(int j=0;j<3;j++){
                V base=c+Y*h*(.337f+.18f*j);
                for(float angle:{.276f,1.844f}){
                    V side=polar(angle,h*(.27f-.046f*j));
                    g.tri(base-side,base+side,base+Y*(h*.43f)-X*3.5f,M(j%2?0x13534c:0x11605d,PAPER));
                }
            }
        }
    }
    float height(float y)const{
        // Successive cardboard risers take the weight one by one. Integrate
        // the rise of each fold so the top never disappears below the base.
        float a=min(y,14.f)*smooth(66,77,f)
              +clamp(y-14,0,56)*smooth(70,85,f)
              +clamp(y-70,0,11)*smooth(73,85,f)
              +clamp(y-81,0,20)*smooth(75,87,f)
              +max(0.f,y-101)*smooth(77,89,f);
        float bounce=.047f*arch(84,93,f)-.017f*arch(93,103,f);
        return a*(1+bounce)+.003f*y+.29f-1.8f*(1-smooth(66,74,f));
    }
    void gull(){
        // One last paper fold takes flight, then settles by the cottage.
        float span=smooth(84,100,f);
        if(span<=0)return;
        float t=smooth(81,146,f);
        float fly=arch(84,141,f);
        float flight=powf(max(.0001f,fly),1.17f);
        float reach=span*(1-.62f*smooth(129,142,f));
        V a(46,5,-8),b(-43,28,-6);
        V p=mix(a,b,t)+V(37*sinf(t*tau),109*flight,-31*flight);
        float flap=.25f+.722f*sinf((f-87)*.631f)+.066f*sinf(f*.178f);
        float yaw=-.487f+.88f*smooth(94,114,f)-.75f*smooth(126,144,f);
        Pose bird{p,ry(yaw)*rz(mix(.36f,.07f,t))};
        auto pt=[&](float x,float y,float z){return bird(V(x,y,z)*(.871f*span));};
        M blue(0x84a5b0,PAPER),pearl(0xfff5df,PAPER);
        V beak=pt(-8,.99f,0),chest=pt(-2,-1.48f,0),back=pt(-3,.724f,0);
        for(int side:{-1,1}){
            V shoulder=pt(-2,0,side*1.43f);
            V tail=pt(7.3f,.42f,side*1.83f);
            float height=.87f+reach*6.53f*sinf(flap);
            V joint=pt(-.94f,height,side*(1.97f+reach*6.4f*cosf(flap)));
            V end=pt(2.46f+4.7f*(1-reach),height-1.9f+reach*4.54f*sinf(flap+.48f),
                      side*(1.29f+reach*(6.8f*cosf(flap)+5.76f*cosf(flap+.48f))));
            V aft=pt(3.69f,height*.684f,side*(1.52f+reach*5.47f*cosf(flap)));
            g.tri(beak,back,shoulder,white);
            g.tri(beak,chest,shoulder,pearl);
            g.tri(chest,shoulder,tail,blue);
            g.tri(shoulder,joint,aft,pearl);
            g.tri(shoulder,aft,tail,white);
            g.tri(joint,aft,end,pearl);
        }
    }
    void draw(){
        int first=g.at();
        seaCards();cove();tower();gull();
        for(int i=first;i<int(g.at());i++){
            auto& v=g.ver[i];V p=v.p;
            float x=.071f+.929f*fan;
            float z=.042f+.958f*smooth(66,81,f);
            float y=height(p.y+.5f)-height(p.y-.5f);
            V q={p.x*x,height(p.y),p.z*z-33*(1-fan)};
            v.p=shot.island(q*.001f);
            v.n=shot.island.b*norm(v.n/V(x,y,z));
        }
    }
};

inline void Shot::popUp(){
    PopUp tower(*this);tower.draw();
    float gain=answer;
    if(gain<.001f)return;
    V p=beacon;
    p.y=island.p.y+tower.height(91)*.001f;
    float sweep=-1.584f+.071f*(f-74)+.297f*sinf(.121f*(f-83));
    V aim=unit(V(sinf(sweep),.181f+.153f*sinf(.087f*f),cosf(sweep)));
    V toEye=unit(g.cam.eye-p);
    float ahead=gauss((1-dot(toEye,aim))/.059f);
    g.lamp(p,shine((.00078f+.00037f*ahead)*gain),.026f);
    g.glow(p,.032f,shine(.145f*gain));
    g.glow(p,.014f,shine(.61f*gain));
    g.post=[=](Stage& scene){
        V center=scene.cam.project(p);
        float scale=scene.h/1080.f;
        for(int j=0;j<scene.h;j++)for(int i=0;i<scene.w;i++){
            int k=j*scene.w+i;
            V r=unit(scene.cam.ray(i+.5f,j+.5f));
            float d=dot(aim,r),iv=1/max(.019f,1-d*d);
            V bias=scene.cam.eye-p;
            float q=(dot(bias,aim)-d*dot(bias,r))*iv;
            float z=q*d-dot(bias,r);
            if(q>0&&z>0&&z*scene.buf[k].iz<1.058f){
                V h=bias+r*z-aim*q;
                float thick=.0081f+.127f*q;
                float mask=smooth(1.058f,.974f,z*scene.buf[k].iz);
                float fall=mask*gauss(len(h)/thick)*gauss(q/.16f);
                scene.hdr[k]+=shine(gain*.574f*fall);
            }
            float dx=(i-center.x)/scale,dy=(j-center.y)/scale;
            float flare=gauss(dx/210)*gauss(dy/3.1f)+.29f*gauss(hypotf(dx,dy)/81);
            scene.hdr[k]+=shine(gain*(ahead*flare*.685f+.064f*gauss(hypotf(dx,dy)/134)));
        }
    };
}
