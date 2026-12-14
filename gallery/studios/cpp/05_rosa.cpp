#include "reflect.inl"
namespace rosa {
M plaster=M(0xffddb1,WALL),tile=M(0x127572,CERAMIC),gold=M(0xd09733,BRASS),stone=M(0xf4e4cc,STONE),coral=M(0xd61e27,SILK),rose=M(0x8a051d,VELVET);
void archway(Stage& g,Pose p){
    float R=1.021f,H=1.982f;
    V mid=p(0,H,0);
    for(int i=0;i<31;i++){
        float a=(i+.5f)*pi/31;
        V r=p.b*xy(a);
        g.box(mid+r*(R+.153f),{.323f,.122f,.31f},i%2?stone:M(0xc56f37,STONE),p.b*rz(a));
        V q=mid+r*(R+.402f);
        g.box(q,{.143f,.134f,.287f},tile,p.b*rz(a));
        g.ball(q+p.b.z*.157f,{.031f,.031f,.017f},gold,p.b,8);
    }
    for(int j=0;j<3;j++){
        float k=R+(j==0?0:j==1?.307f:.449f);
        g.tube(35,6,j==1?gold:plaster,[&](float u,float& r,V& col){
            r=.029f;
            return mid+p.b*(xy(pi*u,k)+Z*.167f);
        });
    }
    for(int side:{-1,1}){
        Pose a=p.moved({side*1.156f,0,0});
        g.lathe(a,{{0,.252f,.252f},{.144f,.243f,.243f},{.211f,.172f,.172f},{.36f,.149f,.149f},{1.698f,.116f,.116f},{1.75f,.123f,.123f},{1.83f,.203f,.203f},{1.948f,.215f,.215f}},plaster,16);
        g.box(a(0,1.954f,0),{.475f,.104f,.454f},stone,p.b);
        for(int i=0;i<4;i++)
            g.ring(a(0,.21f+i*.081f,0),Y,.166f,.019f,i%2?gold:tile,15,5);
        for(float h:{1.68f,1.774f,1.83f})g.ring(a(0,h,0),Y,h>1.79f?.20f:.14f,.027f,gold,16);
        g.box(a(0,.09f,0),{.53f,.18f,.53f},tile,p.b);
    }
}
void court(Stage& g,float t){
    for(int i=-3;i<=3;i++){
        archway(g,{{i*2.408f,0,-4.93f},{}});
        float x0=i*2.408f;
        g.patch(41,3,plaster,[&](float u,float v,V& col){
            float x=(u-.5f)*2.408f;
            float top=1.982f+sqrtf(max(0.f,1.314f*1.314f-x*x));
            return V(x0+x,mix(top,5.31f,v),-4.966f);
        });
        g.box({x0,3.52f,-4.844f},{2.408f,.084f,.218f},stone);
        g.box({x0,3.918f,-4.844f},{2.408f,.084f,.218f},stone);
        g.box({x0,3.722f,-4.86f},{2.408f,.338f,.134f},tile);
        for(int j=0;j<10;j++){
            V p(x0-1.084f+j*.2408f,3.72f,-4.768f);
            for(float a:{0.f,pi*.25f})g.box(p,{.183f,.183f,.025f},gold,rz(a));
            g.box(p+Z*.021f,{.123f,.123f,.019f},M(0x125059,CERAMIC),rz(pi*.25f));
            g.orb(p+Z*.031f,.032f,stone,7);
        }
        for(int j=0;j<6;j++){
            V p(x0-1.004f+j*.4013f,4.3f,-4.821f);
            g.box(p,{.114f,.708f,.211f},plaster);
            g.box(p-Y*.24f,{.19f,.081f,.213f},gold);
            g.box(p+Y*.26f,{.19f,.053f,.213f},tile);
        }
    }
    for(int side:{-1,1})for(int i=0;i<3;i++)archway(g,{{side*3.666f,0,i*2.408f-3.548f},ry(-side*pi*.5f)});
    RNG rng(542);
    hills(g,{0,-3.27f,-27.3f},72,4.2f,5.8f,rgb(0x68888a),rgb(0x76a2a2),721,.56f,181);
    for(int i=0;i<11;i++){
        float x=rng.f(-11,11);
        float h=rng.f(1.86f,4.66f);
        V p={x,0,rng.f(-12,-7)};
        g.cone(p,p+Y*h,.096f,.069f,M(0x693927,OAK),9);
        for(int j=0;j<16;j++){
            float a=tau*j/16+rs(j)*.41f;
            float extent=rng.f(.93f,2.44f);
            float slope=rng.f(-.88f,.72f);
            V dir=polar(a),side=polar(a+pi*.5f);
            auto point=[&](float u){return p+Y*h+dir*(u*extent)+Y*((1.36f+slope)*u-1.73f*u*u)+X*(.114f*u*sin(4*t+a));};
            g.curve(point(0),p+Y*(h+.88f)+dir*(extent*.56f),point(1),.019f,M(0x605c24,OAK),8,4);
            for(int k=1;k<13;k++){
                float u=k/13.f;
                V q=point(u);
                for(int sign:{-1,1}){
                    V e=q+side*(.291f*sin(u*pi)*sign)+dir*.145f-Y*(.156f+.19f*u);
                    g.tri(q,point(u+.095f),e,M(mix(rgb(0x23694a),rgb(0x134432),rng.f()),LEAF));
                }
            }
        }
    }
    for(int i=0;i<140;i++){
        float x=rng.f(-8,8),y=rng.f(.04f,.417f);
        V p={x,y,rng.f(-5.51f,-5.33f)};
        g.ball(p-Y*.119f,{.22f,.29f,.27f},M(0x224b2d,LEAF),{},7);
        for(int j=0;j<5;j++){
            V q=p+polar(j*1.32f,.11f)+Y*.139f;
            g.orb(q,rng.f(.037f,.076f),M(0xd62358,LEAF)*rng.f(.49f,1.22f),7);
        }
    }
    for(int j=0;j<6;j++)for(int side:{-1,1}){
        V p=V(side*(2.69f+.432f*rnd(j)),0,-4.f+j*1.46f);
        g.lathe({p,{}},{{0,.132f,.132f},{.11f,.141f,.141f},{.32f,.241f,.241f},{.47f,.217f,.217f},{.56f,.102f,.102f},{.592f,.124f,.124f}},tile,15);
        for(float h:{.22f,.49f,.575f})g.ring(p+Y*h,Y,h<.3f?.197f:h>.55f?.115f:.2f,.012f,gold);
    }
}
void skirts(Stage& g,const Rig& dancer,float phase,float flare,float t){
    const float waist=dancer.hip().y+.105f;
    auto pattern=[&](float u,float v,float layer){
        float a=tau*u;
        float twist=phase+a-v*v*(1.41f*flare+.23f);
        float fold=.062f*sinf(12*a+4*v+t*8)+.028f*sinf(27*a+v*7-4*t);
        float r=.142f+.119f*v+.205f*sq(v)+.594f*v*flare+fold*v+layer;
        float drape=.392f*flare*(.85f+.28f*sinf(3*a+9*t)+.179f*sinf(5*a-7*t))+.055f*(.64f+.42f*cosf(a*7+3*t));
        float y=waist-v*.988f+sq(v)*drape;
        return V(cosf(twist)*r,y,sinf(twist)*r*(.827f+.173f*v)) + V(dancer.hip().x,0,dancer.hip().z);
    };
    g.patch(148,24,coral,[&](float u,float v,V& col){
        col=mix(rgb(0x630519),rgb(0xde181b),v);
        return pattern(u,v,.0f);
    },true);
    for(int j=0;j<6;j++){
        float root=.304f+.107f*j;
        g.patch(232,8,j%2?coral:rose,[&](float u,float v,V& col){
            float a=tau*u;
            float curl=sinf(27*a+3*v+j*.91f+4*t)+.34f*sin(52*a+4*v);
            float q=root+.132f*v;
            float flounce=(.056f+.013f*curl+.018f*j);
            V p=pattern(u,q,.012f+flounce*v);
            p.y+=v*(.019f*curl+.024f*sinf(pi*v));
            if(v>.96f)col=rgb(j%2?0xffcf64:0xff692b);
            col*=.85f+.156f*curl+.09f*j;
            return p;
        },true);
    }
    // An ivory lining catches light between the outer folds.
    g.patch(161,8,M(0xff9d54,SILK),[&](float u,float v,V& col){
        V p=pattern(u,.53f+.478f*v,-.018f);p.y-=v*(.014f+.012f*sin(24*tau*u));
        return p;
    },true);
}
// The fingers and the thenar web form one skin. In wrist space a millimetre
// field blends the metacarpal arch and soft pads into the articulated bones.
// Vertices sit at the mean crossing of each pierced cell, with normals from
// the field. Keeping this grid in the moving hand avoids a swimming contour.
struct Carving {
    static constexpr float step=1.92f;
    static constexpr int nx=85,ny=132,nz=87,row=nx,plane=nx*ny,size=plane*nz;
    static constexpr V start={-72,-62,-62};
    vector<float> field=vector<float>(size,1000);
    vector<uint> id=vector<uint>(size,~0u);
    static float join(float a,float b,float radius){
        float t=max(radius-abs(a-b),0.f);
        return min(a,b)-t*t*(.25f/radius);
    }
    template<class Fn> void sweep(V low,V high,float blend,Fn distance){
        V lo=(low-start-V(6))/step,hi=(high-start+V(6))/step;
        for(int z=max(0,int(lo.z));z<min(nz,int(hi.z)+1);z++)
            for(int y=max(0,int(lo.y));y<min(ny,int(hi.y)+1);y++)
                for(int x=max(0,int(lo.x));x<min(nx,int(hi.x)+1);x++){
                    int k=x+y*row+z*plane;
                    V q=start+V(x,y,z)*step;
                    field[k]=join(field[k],distance(q),blend);
                }
    }
    void link(V a,V b,float ra,float rb,float blend){
        V d=b-a,along=d/len2(d),pad=V(max(ra,rb)+.54f*blend);
        sweep(vmin(a,b)-pad,vmax(a,b)+pad,blend,[=](V q){
            float t=clamp(dot(q-a,along));
            return len(q-a-d*t)-mix(ra,rb,t);
        });
    }
    void pad(V centre,V extent,float blend){
        V inv={1/extent.x,1/extent.y,1/extent.z};
        float scale=min(extent.x,min(extent.z,extent.y));
        sweep(centre-extent-V(blend),centre+extent+V(blend),blend,[=](V p){
            return (len((p-centre)*inv)-1)*scale;
        });
    }
    void mesh(Stage& g,Pose frame,M skin){
        constexpr int jump[]={1,row,plane};
        constexpr int corners[]={0,1,row,row+1,plane,plane+1,plane+row,plane+row+1};
        // At the saddle between two fingers a grid face can meet the
        // contour four times. Separate the two corners at the narrowest
        // contact to give every edge exactly two incident triangles.
        for(int pass=0;pass<3;pass++){
            bool changed=false;
            for(int k=1;k<size-plane-row-1;k++){
                if(abs(field[k])>step)continue;
                for(int j=0;j<3;j++){
                    int a=k+jump[j],b=k+jump[(j+1)%3],c=a+b-k;
                    bool negative=field[k]<0;
                    if((field[a]<0)==negative||(field[b]<0)==negative||(field[c]<0)!=negative)continue;
                    int p=negative?k:a,q=negative?c:b;
                    field[field[p]>field[q]?p:q]=.035f;
                    changed=true;
                }
            }
            if(!changed)break;
        }
        for(int z=1;z<nz-2;z++)for(int y=1;y<ny-2;y++)for(int x=1;x<nx-2;x++){
            int k=x+y*row+z*plane;
            bool inside=field[k]<0;
            if((field[k+1]<0)==inside&&(field[k+row]<0)==inside
                &&(field[k+plane]<0)==inside&&(field[k+row+1]<0)==inside
                &&(field[k+plane+1]<0)==inside&&(field[k+plane+row]<0)==inside
                &&(field[k+plane+row+1]<0)==inside)continue;
            V crossing,gradient;
            int count=0;
            for(int a=0;a<3;a++){
                int bit=1<<a;
                for(int j=0;j<8;j++)if(!(j&bit)){
                    int p=k+corners[j];
                    float v=field[p],w=field[p+jump[a]];
                    gradient[a]+=w-v;
                    if((v<0)==(w<0))continue;
                    V q(j&1,(j>>1)&1,(j>>2)&1);
                    q[a]=v/(v-w);crossing+=q;count++;
                }
            }
            if(!count)continue;
            V p=start+(V(x,y,z)+crossing/float(count))*step;
            V n=norm(gradient);
            // A little warmth on fingertips and in the palm crease.
            float pulse=smooth(92,146,p.y);
            float crease=expf(-sq((p.y-69+.006f*sq(p.x-7))/2.13f))*smooth(.14f,.79f,n.z)*arch(-27,26,p.x);
            V shade=skin.c*V(1+.046f*pulse,1-.097f*pulse,1-.031f*pulse)*(1-.084f*crease);
            id[k]=g.add(frame(p*.001f),frame.b*n,shade);
            for(int a=0;a<3;a++)if((field[k+jump[a]]<0)!=inside){
                int h=jump[(a+1)%3],v=jump[(a+2)%3];
                if(id[k-h]==~0u||id[k-v]==~0u||id[k-h-v]==~0u)continue;
                g.quad(id[k],id[k-h],id[k-h-v],id[k-v],skin.s);
            }
        }
    }
};

struct PortDeBras{
    Stage& g;
    const Rig& r;
    const Costume& c;
    int i;
    float sign,t,high,ending,phrase,turn,flex,sway;
    V shoulder,elbow,wrist,upper,fore,hinge,bend,outer,inside,radial;
    Pose palm;
    PortDeBras(Stage& stage,const Rig& actor,const Costume& suit,int index)
        :g(stage),r(actor),c(suit),i(index),sign(i?1:-1),t(stage.time){
        shoulder=r.shoulder(sign*c.shoulder);elbow=r.elbow(i,c.shoulder);wrist=r.hand[i].wrist;
        upper=unit(elbow-shoulder);fore=unit(wrist-elbow);
        hinge=unit(cross(upper,fore));
        bend=unit(cross(hinge,fore));outer=unit(cross(fore,bend))*sign;

        // Pronation, flexion and thumb-side deviation each keep their own
        // rhythm. The wrists turn first and the fingertips answer in sequence.
        high=smooth(.025f+.081f*i,.359f+.097f*i,t)*(1-smooth(.681f+.041f*i,.902f,t));
        ending=smooth(.734f,.961f,t);
        phrase=2*tau*(t-.50f);
        auto dance=[&](float start,float raised,float finish){
            return mix(mix(start,finish,smooth(.49f,.67f,t)),raised,high);
        };
        turn=dance(i?-.084f:-2.72f,i?-1.26f+.483f*cosf(phrase*1.23f+.62f):-.782f+.945f*cosf(phrase*1.32f),i?-.138f:.102f);
        flex=dance(i?.246f:.316f,i?.161f+.176f*cosf(phrase*.86f+.46f):.293f+.185f*cosf(phrase*1.11f-.34f),i?-.957f:.526f);
        sway=dance(i?-.123f:-.113f,i?.063f+.157f*sinf(phrase):-.053f+.076f*sinf(phrase),i?.051f:.192f);
        float accent=sinf(phrase*1.61f+.7f*i);
        turn+=.116f*accent*(1-high);
        turn-=arch(.012f,.373f,t)*(i?.762f:.391f);
        turn+=.19f*arch(.638f,.961f,t);
        turn+=(i?-.18f:.234f)*arch(.385f,.617f,t);
        float flourish=arch(.672f,.938f,t);
        turn+=flourish*(i?.487f:.313f);
        flex+=flourish*(i?.337f:.197f);
        sway-=flourish*(i?.253f:.217f);
        flex+=.124f*sinf(phrase*1.35f+i*1.2f)*(1-high);
        // At each revolution she lets the leading wrist fall back
        // before the other hand opens above it.
        auto release=[&](float centre,float duration){
            return sq(arch(centre-duration,centre+duration,t));
        };
        if(!i){
            flex-=.959f*release(.416f,.089f)+.509f*release(.56f,.058f)+1.035f*release(.65f,.077f);
            sway-=.187f*release(.671f,.055f);
        }else{
            flex-=.328f*release(.36f,.076f);
            sway-=.326f*release(.573f,.084f);
            flex-=.239f*release(.599f,.064f);
        }
        inside=bend*cosf(turn)+outer*sinf(turn);
        radial=outer*cosf(turn)-bend*sinf(turn);
        V lifted=fore*cosf(flex)+inside*sinf(flex);
        V back=inside*cosf(flex)-fore*sinf(flex);
        V reach=lifted*cosf(sway)+radial*sinf(sway);
        V side=radial*cosf(sway)-lifted*sinf(sway);
        palm={wrist,{side,reach,back}};
    }
    // Measured from the wrist crease down the radius and ulna.
    static float width(float d){return .0229f+.074f*d;}
    static float depth(float d){return .0185f+.088f*d;}
    void arm(){
        // A single swept sleeve of skin. The inner elbow compresses into
        // the bend, the outer elbow rolls over the point of the ulna.
        float l0=len(elbow-shoulder),l1=len(wrist-elbow);
        g.patch(48,124,c.skin,[&](float u,float v,V& col){
            float a=tau*u,x=cosf(a),z=sinf(a);
            float s=mix(-l0-.058f,l1-.025f,v);
            float q=s+l0;
            constexpr float r=.068f;
            float h=s<-r?0:s>r?s:sq(s+r)/(4*r);
            V centre=elbow+upper*s+(fore-upper)*h;
            V tangent=unit(mix(upper,fore,clamp(.5f+.5f*s/r)));
            V inward=cross(hinge,tangent);
            V axis=inward*x+hinge*z;
            float delt=expf(-sq((q-.048f)/.061f));
            float cap=q>=0?1:sqrtf(max(.0001f,1-sq(q/.058f)));
            float girth=.0327f+.0142f*smooth(-.021f,-.217f,s)+.012f*delt;
            float bicep=expf(-sq((s+.143f)/.083f));
            girth+=.0052f*sq(max(0.f,x))*bicep+.0027f*sq(min(0.f,x))*bicep;
            float point=expf(-sq(s/.047f));
            girth+=.0121f*point*sq(min(x,0.f));
            girth+=.0038f*point*z*z;
            girth+=.0023f*expf(-sq((s+.009f)/.022f))*p4(min(x,0.f));
            float fold=expf(-sq((s-.011f-.008f*sign*z)/.012f))*p4(max(0.f,x));
            girth-=.0042f*fold;
            girth+=.0056f*expf(-sq((s-.069f)/.055f))*(.87f+.33f*sign*z);
            girth+=.0022f*expf(-sq((s-.102f)/.071f))*sq(max(0.f,x));
            float d=l1-s;
            float radius=1/sqrtf(sq(dot(axis,radial)/width(d))+sq(dot(axis,inside)/depth(d))+.001f);
            girth=mix(girth,radius,smooth(.093f,.219f,s));
            girth-=.0008f*smooth(.031f,.025f,d);
            col*=1-.134f*fold-.042f*point+.016f*bicep;
            return centre+axis*(girth*cap);
        },true);
    }
    void bracelets(){
        // The oval of each bangle follows the actual forearm, even at
        // full wrist flexion. A broader centre band sits between two wires.
        for(int j=0;j<3;j++){
            float distance=.0273f+.0109f*j;
            float wire=j==1?.00351f:.00273f;
            V anchor=wrist-fore*distance;
            g.patch(54,12,gold,[&](float u,float v,V& col){
                float a=tau*u,b=tau*v;
                V direction=radial*cosf(a)+inside*sinf(a);
                V centre=anchor+radial*(width(distance)*cosf(a))+inside*(depth(distance)*sinf(a));
                if(j==1)col*=.84f+.173f*cosf(a*18);
                return centre+direction*(wire+.00045f+wire*cosf(b))+fore*(wire*sinf(b));
            },true);
        }
    }
    void digit(Carving& hand,V p,V a,V b,V d,float length,float width,bool thumb=false){
        float q=thumb?.55f:.462f,h=thumb?.55f:.752f;
        V p1=p+a*(q*length),p2=p1+b*((h-q)*length),p3=p2+d*((1-h)*length);
        hand.link(p,p1,width*1.077f,width*.913f,thumb?5.9f:5.24f);
        if(!thumb)hand.link(p1,p2,width*.901f,width*.785f,1.94f);
        hand.link(p2,p3,width*(thumb?.873f:.79f),width*.683f,1.59f);
        V outward=unit(reject(thumb?V(.89f,0,-.46f):-Z,d));
        V across=unit(cross(d,outward));
        float rad=width*.001f;
        V nail=palm((p3-d*(.273f*width)+outward*(.653f*width))*.001f);
        g.ball(nail,{rad*.458f,rad*.651f,rad*.1f},c.skin.tint({1.19f,1.264f,1.73f}),palm.b*Basis{across,d,outward},15);
    }
    void hand(){
        Carving model;
        Basis b=palm.b;
        V forward=b.local(fore),side=b.local(radial),face=b.local(inside);
        model.sweep({-43,-53,-55},{43,31,55},3,[=](V p){
            float s=dot(p,forward),d=clamp(-s,0,40)*.001f;
            float x=dot(p,side)*.001f/width(d),z=dot(p,face)*.001f/depth(d);
            float stop=max(max(0.f,s-2)/21,(-s-25.f)/24);
            return (sqrtf(x*x+z*z+stop*stop)-1)*19;
        });
        // The carpal heel widens into the metacarpal arch. The back of
        // the hand is convex, the palm hollowed between two soft pads.
        model.sweep({-48,-16,-31},{48,106,33},8,[](V p){
            float y=clamp(p.y,14,71);
            float width=25.2f+11.98f*smooth(9,62,y);
            float x=p.x/width;
            float thick=16.4f-3.89f*smooth(28,75,y);
            float z=(p.z-4.46f*x*x+1.4f)/thick;
            float h=76.9f-6.86f*sq(x-.15f);
            float dy=max(0.f,max(14-p.y,p.y-h))/17;
            float d=sqrtf(sq(x)+sq(z)+sq(dy)-.45f*sq(clamp(x,-1,1)*clamp(z,-1,1)));
            return (d-1)*14.35f;
        });
        model.pad({-19,39,5},{13.2f,35,12.36f},6.21f);
        model.pad({16,28,6.7f},{15.1f,28.2f,14.2f},6.14f);
        float flourish=arch(.672f,.938f,t);
        float lift=.5f+.5f*sinf(phrase*1.32f+1.55f*i+.1f);
        float scoop=.5f+.5f*cosf(phrase*1.41f+.93f*i-.33f);
        V thumbBase(16,22,6);
        V joint(37.1f+2.32f*lift,46.5f+2*scoop,13.1f+4.81f*scoop);
        model.link(thumbBase,joint,16.1f,10.9f,6.84f);
        model.link({25.4f,71,1},joint+V(2,6,1),6.64f,7.93f,5.74f);
        V lead=unit(V(.28f+.168f*lift,.88f,.279f+.267f*scoop));
        V end=unit(V(.015f-.172f*scoop,.93f,.189f+.226f*lift));
        digit(model,joint,lead,lead,end,43,10.13f,true);
        constexpr float lengths[]={63.8f,69.7f,62.2f,50.6f};
        constexpr float widths[]={8.76f,9.02f,8.52f,7.81f};
        constexpr float offset[]={26.4f,8.96f,-8.78f,-25.43f};
        constexpr float y[]={82.5f,85.11f,81.4f,73.7f};
        constexpr float z[]={2.2f,-.39f,-.1f,3.19f};
        constexpr float splay[]={.169f,.048f,-.05f,-.184f};
        constexpr float slope[]={-.108f,.035f,.131f,-.023f};
        constexpr float mid[]={.253f,.377f,.419f,.329f};
        constexpr float last[]={.142f,.169f,.224f,.158f};
        for(int j=0;j<4;j++){
            V root(offset[j],y[j],z[j]);
            float wave=.5f+.5f*sinf(phrase*1.46f+.93f*i-.456f*j);
            float a=splay[j]*(.674f+.53f*lift-.162f*ending);
            float press=arch(.36f,.652f,t);
            float m=slope[j]-.068f+.166f*wave-.129f*ending*i;
            constexpr float drop[]={-.037f,.039f,.098f,-.068f};
            m+=drop[j]*(press+.94f*flourish);
            float open=i?sq(arch(.55f,.66f,t)):sq(arch(.362f,.468f,t))+sq(arch(.591f,.718f,t));
            m-=.152f*open*(j==2?1.f:.532f);
            m-=.151f*(j==2)*sq(arch(.516f,.584f,t));
            m+=.108f*ending*i*(j==2?1:j==3?.89f:j==1?.35f:0);
            m-=.126f*ending*(1-i)*(j==2?1:j==3?.65f:j==1?.35f:0);
            float k=mid[j]*(.687f+.479f*wave+.174f*scoop-.16f*ending*i);
            k+=press*(.054f+.033f*(j%3))-.12f*open;
            float f=last[j]*(.83f+.42f*wave);
            V lance=X*sinf(a)+Y*cosf(a);
            auto bend=[&](float r){return lance*cosf(r)+Z*sinf(r);};
            model.link({offset[j]*.617f,46,-2},root,widths[j]*1.27f,widths[j]*1.101f,7.05f);
            digit(model,root,bend(m),bend(m+k),bend(m+k+f),lengths[j],widths[j]);
        }
        model.mesh(g,palm,c.skin);
    }
    void build(){arm();bracelets();hand();}
};

void film(Stage& g){
    float t=g.time;
    float spin=smooth(.09f,.904f,t);
    float flare=smooth(.103f,.43f,t)*(1-smooth(.64f,.984f,t));
    float lift=arch(.05f,.971f,t);
    float theta=-pi-.47f+2.18f*tau*spin+.064f*sin(7*t);
    g.cam.eye={1.31f-2.6f*t,.514f+.42f*t,3.621f+.35f*sin(pi*t)};
    g.cam.look={.038f-.11f*t,1.01f+.052f*lift,0};g.cam.fov=38.8f;
    g.cam.set(g.w,g.h);
    auto& l=g.light;l.sun=norm({.63f,.69f,-.86f});l.key={2.11f,1.24f,.63f};
    l.sky={.238f,.41f,.51f};l.bounce={.37f,.22f,.13f};l.rim={.72f,.41f,.243f};
    l.exposure=.88f;l.fog=.029f;l.fogstart=4;l.haze={.31f,.57f,.52f};l.zglow={.61f,.34f,.13f};
    l.focus=3.77f;l.aperture=9;l.bloom=.27f;l.saturation=1.13f;l.shadowSpan=5.6f;l.shadowResolution=896;
    l.center=Y*.84f;
    g.lamp({-.84f,2.7f,1.77f},V(1.94f,.951f,.68f),1.13f);
    g.backdrop=[](V d,float u,float v){
        return mix(rgb(0xb4e2d6)*.86f,rgb(0x117f94),smooth(.0f,.34f,abs(d.y)));
    };
    court(g,t);
    Rig r;
    r.root={{.046f*cosf(theta),.909f+.021f*lift,-.046f*sinf(theta)},ry(theta)};
    r.chest=rz(.113f*sinf(7*t))*rx(.091f+.067f*lift)*ry(.16f*cosf(9*t));
    r.head=ry(-.81f*sinf(theta+pi))*rx(.096f-.243f*t)*rz(-.116f);
    r.blink=arch(.067f,.098f,t)+arch(.812f,.85f,t);
    r.smile=.46f;
    Costume c;c.dress=CORSET;c.hairdo=BUN;c.barearms=true;
    c.cloth=rose;c.lapel=coral;c.hair=M(0x211824,HAIR);c.belt=M(0x60111c,LEATHER);
    c.waist=.107f;c.shoulder=.159f;c.hip=.153f;c.build=.914f;
    c.skin=M(0xd58354,SKIN);c.pants=M(0x9a3430,SILK);c.shoe=M(0xa31525,LACQUER);c.boots=false;
    for(int i=0;i<2;i++){
        float sign=i?1:-1;
        if(i==0)r.foot[i]={r.root.b*(Z*.028f),r.root.b};
        else r.foot[i]={r.root.b*V(.157f+.017f*flare,.012f+.321f*flare,.083f+.394f*flare),r.root.b*ry(-.38f)*rx(-.85f*flare)};
        r.kneehint[i]=r.root.b*V(.28f*sign,0,-1);
        float high=smooth(.017f+.157f*i,.41f+.127f*i,t)*(1-smooth(.63f+.101f*i,.951f+.037f*i,t));
        float ending=smooth(.789f,1,t);
        float polarAngle=mix(i?.75f:-.17f,1.58f-.058f*sign,high);
        polarAngle=mix(polarAngle,i?-.15f:1.36f,ending);
        V local=unit(V(sign*cosf(polarAngle),sinf(polarAngle),-.24f+.14f*cosf(7*t+i)+.19f*sign*high));
        V dir=r.top()*local;
        r.hand[i].wrist=r.shoulder(c.shoulder*sign)+dir*(.536f-.051f*high);
        r.elbowhint[i]=r.top()*V(.81f*sign,-.24f,.19f);
    }
    Tailor dress(g);dress.legs(r,c);dress.bodice(r,c);dress.head(r,c);
    for(int i=0;i<2;i++){
        float sign=i?1:-1;
        PortDeBras(g,r,c,i).build();
        V shoulder=r.shoulder(sign*c.shoulder);
        for(int j=0;j<15;j++){
            float a=tau*j/15;
            V q=shoulder+r.top()*V(.033f*sign,.059f*cosf(a),.066f*sinf(a));
            g.ball(q,{.039f,.031f,.022f},j%2?coral:rose,r.top()*rx(a),9);
        }
    }
    Pose skull=r.skull();
    for(int i=0;i<14;i++){
        float a=tau*i/14;
        g.ball(skull(-.071f+.042f*cosf(a),.068f+.035f*sinf(a),-.042f),{.031f,.017f,.021f},i%2?rose:coral,skull.b*rz(a+.7f),11);
    }
    skirts(g,r,theta,flare,t);
    RNG rng(92074);
    // Rose petals are picked up by the rotating skirt and settle separately.
    for(int i=0;i<246;i++){
        float q=clamp((t-rng.f(.0f,.45f))/rng.f(.36f,.76f));
        float a=rng.f(0,tau)+q*rng.f(1.75f,5.16f);
        float radius=rng.f(.64f,2.18f)+q*.425f;
        V p=polar(a,radius)+Y*(.008f+sin(q*pi)*rng.f(.19f,1.99f));
        Basis b=ry(a+q*14)*rx(2*pi*q+rs(i)*.09f)*rz(4*pi*q);
        g.ball(p,{.027f,.005f,.017f},i%4?coral:rose,b,7);
    }
    reflectWorld(g);
    g.post=[=](Stage& f){
        waterPlane(f,[&](V p,V ray,auto offset){
            float r=sqrtf(p.x*p.x+p.z*p.z);
            float wave=sinf(44*r-22*t)*expf(-.8f*r);
            float ripple=noise(p.x*7,p.z*61+3*t)-.5f;
            V refl=offset(.7f*wave,(wave*.49f+ripple)*(1.62f+3.2f*flare));
            float seam=abs(frac(r*1.81f)-.5f);
            V aqua=mix(rgb(0x104046),rgb(0x258c88),.5f+.24f*wave+.33f*ripple);
            aqua=mix(aqua,rgb(0xc78230),.69f*smooth(.485f,.497f,seam));
            float F=.34f+.49f*p3(1-clamp(-norm(ray).y));
            return mix(aqua,refl,F)*(.51f+.49f*smooth(.07f,.49f,r));
        });
    };
}
}
