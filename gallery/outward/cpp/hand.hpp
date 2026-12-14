#pragma once
#include "sculpt.hpp"

// Wrist coordinates, in millimetres. Positive x is the thumb side, y
// runs along the metacarpals, z points through the heel of the palm.
struct Keeper{
    Stage& g;
    float f,extend,relax,contact;
    V target;
    Pose wrist;
    M skin{0xb37356,SKIN};
    Carving cast;
    struct Digit{V root,joint,tip,end,normal;float r;};
    array<Digit,5> finger;
    Keeper(Stage& scene,float time,V target):g(scene),f(time),target(target){
        extend=pulse(39,57,63,83,f);
        relax=smooth(67,102,f);
        contact=pulse(57,61,62,67,f);
        V axis=unit(V(-.94f,-.302f-.151f*extend-.033f*relax,-.298f+.136f*extend-.038f*relax));
        V inward=unit(reject(V(-.06f,-1,.071f+.023f*extend+.049f*relax),axis));
        V side=unit(cross(axis,inward));
        wrist.b={side,axis,inward};
        shape();
    }
    void pin(){
        // Solve at the fingertip, down to the soft pad and its small
        // compression on the seal. All five digits follow this same wrist.
        float reach=smooth(40,60,f);
        float draw=smooth(62,79,f);
        V rest=target+V(.248f,.121f,.053f)*(1-reach);
        rest+=V(.112f*draw-.033f*relax,.052f*smooth(62,71,f)-.05559f*smooth(71,97,f),.040f*draw-.023f*relax);
        rest+=Y*(.0068f-.00102f*contact+.019f*arch(44,60,f)+.00006f*relax*sinf(f*.127f));
        rest+=V(.00074f*contact,0,.0016f*contact);
        wrist.p=rest-wrist.b*(finger[0].end*.001f);
    }
    void shape(){
        cast.sweep({-43,-52,-43},{43,31,43},3,[](V p){
            float y=clamp(-p.y,0,39);
            float x=p.x/(26.4f+.066f*y),z=p.z/(19.14f+.092f*y);
            float stop=max(max(0.f,p.y-1)/23,(-p.y-25.f)/23);
            return (sqrtf(x*x+z*z+stop*stop)-1)*20;
        });
        cast.sweep({-48,-16,-31},{48,106,33},8,[](V p){
            float y=clamp(p.y,14,71);
            float width=27.4f+12.35f*smooth(9,62,y);
            float x=p.x/width;
            float thick=17.3f-4.13f*smooth(28,75,y);
            float z=(p.z-3.7f*x*x+1.4f)/thick;
            float h=78.9f-6.86f*sq(x-.15f);
            float dy=max(0.f,max(14-p.y,p.y-h))/17;
            float d=sqrtf(sq(x)+sq(z)+sq(dy)-.45f*sq(clamp(x,-1,1)*clamp(z,-1,1)));
            return (d-1)*14.35f;
        });
        cast.pad({-21,39,5},{13.3f,34,13.5f},6.21f);
        cast.pad({17,29,6.7f},{16.1f,29.2f,14.2f},6.14f);
        V joint(45.4f+1.3f*extend,48.1f-1.8f*extend,13.1f+4.14f*extend);
        cast.link({17,22,6},joint,16.9f,11.7f,6.14f);
        cast.link({26.2f,71,1},joint+V(2,6,1),7.11f,8.17f,5.5f);
        V lead=unit(V(.514f-.061f*extend,.807f,.528f-.092f*extend));
        V end=unit(V(-.092f-.046f*extend,.938f,.552f-.155f*extend));
        V mid=joint+lead*25;
        finger[4]={joint,mid,mid,mid+end*20,V(.749f,0,-.661f),11.5f};
        constexpr float lengths[]={68.7f,73.8f,66.1f,52.6f};
        constexpr float widths[]={9.48f,9.79f,9.07f,8.4f};
        constexpr float offset[]={28.1f,9.37f,-9.13f,-27.5f};
        constexpr float y[]={87.8f,90.9f,85.7f,78.5f};
        constexpr float z[]={2.3f,-.45f,.18f,3.9f};
        constexpr float fan[]={.081f,-.046f,-.114f,-.218f};
        constexpr float slope[]={.023f,-.508f,-.491f,-.524f};
        constexpr float inter[]={.377f,.974f,1.128f,1.281f};
        constexpr float last[]={.251f,.519f,.625f,.553f};
        for(int j=0;j<4;j++){
            V root(offset[j],y[j],z[j]);
            float phase=smooth(63+j*1.8f,91+j*1.4f,f);
            float act=pulse(39,56+j,63,83+j,f);
            float ab=fan[j]+.021f*cosf(.123f*f+j)+.058f*act*(j==0);
            V ray=X*sinf(ab)+Y*cosf(ab);
            auto dir=[&](float r){return ray*cosf(r)+Z*sinf(r);};
            float a=mix(-.171f+.053f*j,slope[j],act)+phase*(j==0?.202f:.016f);
            float b=mix(.487f+j*.102f,inter[j],act)-.117f*phase;
            float d=mix(.219f+j*.069f,last[j],act)-.079f*phase;
            float n=lengths[j],w=widths[j];
            if(j>0){
                // Pads approach the desk one by one, keeping the other
                // joints bent. The first two fingers settle on the card.
                auto height=[&](float angle){
                    V tip=root+n*(dir(angle)*.462f+dir(angle+b)*.288f+dir(angle+b+d)*.25f);
                    return wrist.p.y*1000+(wrist.b*tip).y-w*.69f;
                };
                float under=height(a);
                float limit=(10.1f+3.4f*j)*extend;
                float goal=mix(max(limit,under),.08f+2.205f*(j==1),smooth(91,97+j,f));
                float lo=-.82f,hi=.526f;
                for(int k=0;k<15;k++){
                    float mid=.5f*(lo+hi);
                    if(height(mid)<goal)hi=mid;else lo=mid;
                }
                a=.5f*(lo+hi);
            }
            V q=root+dir(a)*(.462f*n),r=q+dir(a+b)*(.288f*n),s=r+dir(a+b+d)*(.25f*n);
            finger[j]={root,q,r,s,-Z,w};
            if(!j)pin();
            cast.link({offset[j]*.627f,46,-3},root,w*1.28f,w*1.107f,7.05f);
            cast.link({offset[j]*.506f,20,-10},root-Z*6,3.2f,4.35f,4.98f);
        }
        for(int j=0;j<5;j++){
            auto d=finger[j];
            float w=d.r;
            cast.link(d.root,d.joint,w*1.091f,w*.936f,j==4?6.1f:5.34f);
            if(j!=4)cast.link(d.joint,d.tip,w*.91f,w*.784f,2.21f);
            cast.link(d.tip,d.end,w*(j==4?.881f:.799f),w*.69f,1.62f);
        }
    }
    void details(){
        auto point=[&](V p){return wrist(p*.001f);};
        M nailBed(0xc68772,SKIN),ivory(0xffdab4,SKIN);
        for(int j=0;j<5;j++){
            auto d=finger[j];
            V fore=unit(d.end-d.tip),out=unit(reject(d.normal,fore));
            V along=unit(cross(fore,out));
            float w=d.r;
            // Fitted, convex nail with a pale grown edge and a cuticle.
            g.patch(23,19,nailBed,[&](float u,float v,V& c){
                float h=(v-.5f)*1.347f;
                float x=(u*2-1)*.503f*sqrtf(max(0.f,1-p4(2*v-1)));
                float q=-.303f+h;
                V guide=d.end+w*(along*x+fore*q);
                float low=0,high=1.19f*w;
                for(int i=0;i<11;i++){
                    float height=.5f*(low+high);
                    if(cast.sample(guide+out*height)>0)high=height;else low=height;
                }
                float lift=.07f+.19f*arch(0,1,u)*arch(0,1,v);
                c=mix(nailBed.c,ivory.c,.66f*smooth(.78f,.91f,v-.043f*sq(x)));
                c*=.76f+.26f*smooth(.0f,.17f,v);
                return point(guide+out*(high+lift));
            });
            if(j==2){
                V axis=unit(d.joint-d.root);
                V k=point(mix(d.root,d.joint,.431f));
                g.rod(k-wrist.b*axis*.0032f,k+wrist.b*axis*.0032f,.01023f,gilt,38,false);
                for(float t:{-.00287f,.00287f})g.ring(k+wrist.b*axis*t,wrist.b*axis,.01023f,.00059f,brightGold,33);
            }
        }
    }
    void sleeve(){
        M cloth(0x193445,WOOL),edge(0xa2763d,SILK);
        auto p=[&](float x,float y,float z){return wrist(x,y,z);};
        g.patch(84,27,cloth,[&](float u,float v,V& c){
            float a=tau*u;
            float rib=.0011f*cosf(a*38)+.0018f*sinf(6*a+v*2);
            float r=.034f+.0036f*arch(0,.25f,v)+rib+.007f*v;
            c*=.78f+.24f*cosf(a*38);
            return p(cosf(a)*r,-.014f-.156f*v,sinf(a)*r*.92f);
        },true);
        g.patch(84,7,cloth,[&](float u,float v,V& c){
            float a=tau*u;
            float r=.034f+.0011f*cosf(a*38)+.0018f*sinf(6*a)-.008f*v;
            c*=.78f+.21f*cosf(a*38)-.47f*v;
            return p(cosf(a)*r,-.014f-.006f*v,sinf(a)*r*.92f);
        },true);
        for(float h:{-.018f,-.027f,-.032f}){
            float v=(-h-.014f)/.156f;
            g.patch(114,2,edge,[&](float u,float b,V& c){
                float a=tau*u;
                float r=.03482f+.0036f*arch(0,.25f,v)+.007f*v+.00073f*cosf(a*38)+.0018f*sinf(6*a+v*2);
                return p(cosf(a)*r,h+.0018f*(b-.5f),sinf(a)*r*.92f);
            },true);
        }
    }
    void refine(V& p,V n,V& c){
        // A transverse pair of fine wrinkles follows each joint. The
        // flesh rolls slightly on the outside and compresses on flexion.
        float ridge=0,line=0,warmth=0;
        for(int j=0;j<5;j++){
            auto d=finger[j];
            auto flex=[&](V joint,V axis,float r,float gain){
                V offset=p-joint;
                if(len2(offset)>sq(1.53f*r))return;
                axis=unit(axis);
                V up=unit(reject(d.normal,axis));
                V side=cross(up,axis);
                float face=dot(n,up);
                float x=dot(offset,side)/r;
                float y=dot(offset,axis)+1.53f*x*x-.42f;
                float visible=gain*(.29f+.71f*smooth(-.38f,.82f,face));
                float crease=gauss(y/.91f)+.62f*gauss((y-2.28f)/.78f);
                float pad=gauss((y+1.39f)/1.29f)+.58f*gauss((y-1.25f)/.71f);
                line+=visible*crease;
                ridge+=visible*pad;
                warmth+=visible*gauss(y/4.1f);
            };
            if(j!=4){
                flex(d.root,Y+d.joint*.004f,d.r*1.21f,.63f);
                flex(d.joint,d.tip-d.root,d.r,1.04f);
            }
            flex(d.tip,d.end-(j==4?d.root:d.joint),d.r*.88f,.79f);
        }
        p+=n*(.172f*ridge-.157f*line);
        c*=V(1+.016f*warmth,1-.043f*warmth,1-.057f*warmth)*(1-.164f*line+.045f*ridge);
        V published=wrist(p*.001f);
        if(published.y<.0095f){
            // Small contact flats at the seal and the two resting fingers.
            V card=ry(-.133f)*(published-V(0,0,.052f));
            bool stock=abs(card.x)<.0905f&&abs(card.z)<.051f;
            float floor=stock?.00235f:0.f;
            if(hypotf(card.x,card.z-.0085f)<.012f&&f<65)floor=.00512f;
            if(published.y<floor+.0008f){
                float t=clamp((published.y-floor)/.0008f);
                float y=floor+.0008f*t*t*(2-t);
                p+=wrist.b.local(Y)*((y-published.y)*1000);
                c*=V(1,.97f+.03f*t,.95f+.05f*t);
            }
        }
    }
    void draw(){
        cast.mesh(g,wrist,skin,[&](V& p,V n,V& c){refine(p,n,c);});
        details();
        sleeve();
    }
};
inline void Shot::hand(){
    V target=V(0,.0015f,.052f)+island.b*V(0,.0041f,.0085f);
    Keeper keeper(g,f,target);
    keeper.draw();
}
