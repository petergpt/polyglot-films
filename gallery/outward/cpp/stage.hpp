// A small, single-threaded deferred rasteriser. Clip-space geometry is kept
// separate from the workshop model so the same mesh casts its own shadow.
#pragma once
#include "form.hpp"
struct Camera{
    V eye=V(0,1.5f,4),look=Y;
    Basis b;
    float fov=40,roll=0,near=.04f,focal=1,cx=0,cy=0;
    void set(int w,int h){
        cx=w*.5f;cy=h*.5f;
        b=zframe(eye-look,Y)*rz(roll);
        focal=cy/tanf(.5f*rad(fov));
    }
    V project(V p)const{
        V q=b.local(p-eye);
        float z=1/max(-q.z,near*.01f);
        return {cx+q.x*z*focal,cy-q.y*z*focal,z};
    }
    V ray(float x,float y)const{return -b.z+(b.x*(x-cx)+b.y*(cy-y))/focal;}
    float depth(V p)const{return dot(b.z,eye-p);}
};
struct Hit{float iz,a,b;uint tri;};
struct Lamp{V p,c;float radius=.1f;};
struct Sprite{
    V p,c,axis;
    float radius,softness,alpha;
    bool additive;
};
struct Gaffer{
    V sun=norm(V(-1,.55f,-.6f)),key=V(1.7f,1.2f,.85f),sky=V(.28f,.4f,.62f),bounce=V(.24f,.16f,.12f);
    V rim=V(.15f,.2f,.3f),center=Y;
    float shadowSpan=5,shadowBias=.0012f,shadowStrength=.88f,penumbra=1.45f;
    int shadowResolution=1408;
    vector<Lamp> lights;
    V haze=V(.44f,.52f,.73f),zglow=V(0);
    float fog=.012f,fogstart=2,exposure=1,saturation=1,contrast=1,bloom=.24f,grain=1.3f,vignette=.32f;
    float focus=0,aperture=0,ao=.66f;
};
struct Shadows{
    int n;
    float scale;
    Basis light;
    V center;
    vector<float> tex;
    vector<V> points;
    V project(V p)const{
        V q=light.local(p-center);
        return {q.x*scale+n*.5f,q.y*scale+n*.5f,q.z};
    }
    void init(const Gaffer& g){
        n=g.shadowResolution;
        if(!n)return;
        scale=n/g.shadowSpan;
        light=zframe(g.sun);
        center=g.center;
        tex.assign(n*n,-1.e9f);
    }
    inline float value(V p,const Gaffer& g,float ndl)const{
        if(!n)return 1;
        V uv=project(p);
        float reach=min(min(uv.x,uv.y),min(n-uv.x,n-uv.y));
        if(reach<4)return 1;
        float bias=(.65f+2.4f*(1-clamp(ndl)))/scale+g.shadowBias;
        float sum=0;
        float k=min(2.8f,g.penumbra);
        for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){
            auto x=uv.x-.5f+i*k,y=uv.y-.5f+j*k;
            int a=int(x),b=int(y);
            float f=x-a,t=y-b,z=uv.z+bias;
            const float* q=&tex[b*n+a];
            float s1=mix(float(z<q[0]),float(z<q[1]),f);
            float s2=mix(float(z<q[n]),float(z<q[n+1]),f);
            sum+=mix(s1,s2,t);
        }
        return 1.f-g.shadowStrength*(sum/9.f)*clamp((reach-4.f)*.016f);
    }
};
struct Timing{
    using Clock=std::chrono::steady_clock;
    Clock::time_point last=Clock::now();
    bool enabled=(std::getenv("STAGE_TIMINGS")!=nullptr);
    void lap(const char* label){
        if(!enabled)return;
        auto now=Clock::now();
        double ms=std::chrono::duration<double,std::milli>(now-last).count();
        std::fprintf(stderr," %s %.1f",label,ms);last=now;
    }
};
struct Stage:Model{
    int w,h; float time; int number=0;
    Camera cam;
    Gaffer light;
    Shadows sh;
    vector<V> proj;
    vector<Hit> buf;
    vector<V> hdr;
    vector<uint8_t> print;
    vector<Sprite> dust;
    using Backdrop=std::function<V(V,float,float)>;
    using Shader=std::function<V(V,V,V,Surface,V,float,float)>;
    using Lens=std::function<void(Stage&)>;
    Backdrop backdrop;
    Shader shader;
    Lens post;
    Timing watch;
    float pixelScale()const{return h/1080.f;}
    explicit Stage(int width,int height):w(width),h(height),buf(w*h),hdr(w*h),print(w*h*3){}
    void begin(float t,int id){
        time=t; number=id;
        clear();cam={};light={};dust.clear();backdrop=nullptr;shader=nullptr;post=nullptr;
        watch.last=Timing::Clock::now();
    }
    void glow(V p,float radius,V intensity,float soft=.83f,V axis=O){
        dust.push_back({p,intensity,axis,radius,soft,1,true});
    }
    void mist(V p,float radius,V color,float alpha,float soft=1,V axis=O){
        dust.push_back({p,color,axis,radius,soft,alpha,false});
    }
    void lamp(V p,V c,float radius=.1f){light.lights.push_back({p,c,radius});}
    bool visible(V p,float radius)const{
        V q=cam.b.local(p-cam.eye);
        return -q.z+radius>cam.near && abs(q.x)*cam.focal<cam.cx*(-q.z)+radius*(cam.focal+cam.cx) && abs(q.y)*cam.focal<cam.cy*(-q.z)+radius*(cam.focal+cam.cy);
    }
    template<bool shadow> void scan(V A,V B,V C,uint id){
        float x0=min(A.x,min(B.x,C.x)),y0=min(A.y,min(B.y,C.y));
        int width=shadow?sh.n:w,height=shadow?sh.n:h;
        if(x0>=width||y0>=height)return;
        float x1=max(A.x,max(B.x,C.x)),y1=max(A.y,max(B.y,C.y));
        if(x1<0||y1<0)return;
        int l=max(0,int(ceilf(x0-.5f))),r=min(width-1,int(floorf(x1-.5f)));
        int d=max(0,int(ceilf(y0-.5f))),u=min(height-1,int(floorf(y1-.5f)));
        if(l>r||d>u)return;
        float a=A.x-C.x,b=A.y-C.y,c=B.x-C.x,e=B.y-C.y;
        float det=a*e-b*c;
        if(abs(det)<1e-9f)return;
        float inv=1.f/det;
        float ax=e*inv,ay=-c*inv,bx=-b*inv,by=a*inv;
        float origx=l+.5f-C.x;
        for(int j=d;j<=u;j++){
            float oy=j+.5f-C.y;
            float sa=origx*ax+oy*ay,sb=origx*bx+oy*by;
            int from=0,last=r-l;
            if(last>26){
                // Clip spans to the three projected edge equations. This matters
                // for the outer wall when the lens is very close to the rim.
                float firstX=0,lastX=float(last);
                auto limit=[&](float q,float step){
                    if(step>1.e-12f)firstX=max(firstX,(-.00002f-q)/step);
                    else if(step<-1.e-12f)lastX=min(lastX,(-.00002f-q)/step);
                    else if(q<-.00002f)lastX=-1;
                };
                limit(sa,ax);limit(sb,bx);limit(1-sa-sb,-ax-bx);
                if(firstX>lastX)continue;
                from=int(firstX);last=int(lastX);
            }
            int pos=j*width+l+from;
            for(int i=from;i<=last;i++,pos++){
                float qa=sa+ax*i,qb=sb+bx*i;
                if(qa<-.000012f||qb<-.000012f||qa+qb>1.000012f)continue;
                float z=C.z+qa*(A.z-C.z)+qb*(B.z-C.z);
                if constexpr(shadow){
                    sh.tex[pos]=max(sh.tex[pos],z);
                }else{
                    if(z>buf[pos].iz)
                        buf[pos]={z,qa*A.z,qb*B.z,id};
                }
            }
        }
    }
    void shadowPass(){
        sh.init(light);if(!sh.n)return;
        sh.points.resize(ver.size());
        for(uint i=0;i<ver.size();i++)sh.points[i]=sh.project(ver[i].p);
        for(auto f:faces){
            if(f.m==LAMP||f.m==FIRE||f.m==MATTE||f.m==STAR)continue;
            scan<true>(sh.points[f.a],sh.points[f.b],sh.points[f.c],0);
        }
    }
    void clipNear(Tri f){
        uint ids[]={f.a,f.b,f.c},out[5];
        int n=0;
        for(int i=0;i<3;i++){
            uint a=ids[i],b=ids[(i+1)%3];
            float z=cam.depth(ver[a].p),q=cam.depth(ver[b].p);
            if(z>=cam.near)out[n++]=a;
            if((z>=cam.near)!=(q>=cam.near)){
                float t=(cam.near-z)/(q-z);
                Vertex A=ver[a],B=ver[b];
                auto p=mix(A.p,B.p,t);out[n++]=add(p,mix(A.n,B.n,t),mix(A.c,B.c,t),mix(A.u,B.u,t),mix(A.v,B.v,t));
                proj.push_back(cam.project(p));
            }
        }
        for(int k=2;k<n;k++){
            uint id=faces.size();
            tri(out[0],out[k-1],out[k],f.m);
            scan<false>(proj[out[0]],proj[out[k-1]],proj[out[k]],id);
        }
    }
    void fill(){
        std::fill(buf.begin(),buf.end(),Hit{});
        proj.resize(ver.size());
        for(uint i=0;i<ver.size();i++)
            proj[i]=cam.depth(ver[i].p)>=cam.near?cam.project(ver[i].p):V(0,0,-1);
        uint num=faces.size();
        for(uint id=0;id<num;id++){
            auto f=faces[id];
            V a=proj[f.a],b=proj[f.b],c=proj[f.c];
            if(min(a.z,min(b.z,c.z))<0){
                if(max(a.z,max(b.z,c.z))>0)clipNear(f);
                continue;
            }
            scan<false>(a,b,c,id);
        }
    }
    float occlusion(int px,int py,V n,float iz)const{
        if(light.ao==0)return 1;
        float rate=cam.focal*iz;
        float r=min(.009f*rate,.031f*h);
        if(r<1.45f)return 1;
        V nb=cam.b.local(n);
        constexpr float offsets[][2]={{.15f,.12f},{-.23f,.1f},{.06f,-.32f},{.38f,.03f},{-.20f,.44f},{-.40f,-.40f},{.62f,-.33f},{.45f,.76f},{-.86f,.25f},{-.10f,-.98f}};
        float sum=0;
        for(auto& uv:offsets){
            int x=int(px+.5f+r*uv[0]),y=int(py+.5f+r*uv[1]);
            if(uint(x)>=uint(w)||uint(y)>=uint(h))continue;
            float v=buf[y*w+x].iz;
            float dz=(v-iz)*cam.focal;
            if(v<=0||abs(dz)>1.4f*r*v)continue;
            float z=dz/v;
            V e=V(x-px+z*(cam.cx-px)/cam.focal,py-y+z*(py-cam.cy)/cam.focal,z);
            float q=dot(e,nb);
            if(q>.3f)sum+=max(0.f,q/sqrtf(len2(e))-.12f)*clamp(1-abs(z)/r);
        }
        return 1-clamp(sum*.188f*light.ao,0,.72f);
    }
    inline V lightSurface(V p,V normal,V eye,V base,Surface s,float u,float v,float ao)const{
        if(s==LAMP||s==MATTE||s==STAR||s==FIRE)return base;
        auto& g=light;
        V n=dot(normal,eye)<0?-normal:normal;
        float nv=clamp(dot(n,eye));
        float rough=.50f,spec=.15f,metal=0,wrap=.025f,back=0,edge=.12f;
        float fp=cam.focal/max(.01f,cam.depth(p));
        float micro=clamp(fp*.003f);
        switch(s){
            case SILK: case BROCADE: case STRIPE:{
                rough=.41f;spec=.3f;edge=.48f;
                float k=sin(tau*(u*103.f+.45f*noise(u*62,v*41)));
                base*=1+.07f*micro*k;
                if(s==BROCADE){
                    // Scattered chrysanthemum and wave embroidery on satin.
                    float a=u*6.4f,b=v*4.1f;
                    int row=int(b);
                    a+=row*.35f;
                    float x=frac(a)-.5f,y=(frac(b)-.5f)*1.24f;
                    float q=sqrtf(x*x+y*y);
                    float angle=atan2f(y,x)+row*.74f+floorf(a);
                    float petal=.14f+.115f*sq(cosf(angle*2.5f));
                    float flower=smooth(petal+.025f,petal-.019f,q);
                    flower*=.39f+.47f*smooth(.05f,.0f,abs(q-petal+.029f));
                    float filigree=smooth(.028f,.0f,abs(q-.044f));
                    float arcs=smooth(.025f,.0f,abs(q-.41f))*smooth(.7f,.21f,abs(y));
                    float mask=clamp(flower+filigree+.37f*arcs);
                    V dye=((row+int(a))%3==0)?rgb(0xffdcc1):rgb(0xfeaa40);
                    base=mix(base,dye,.84f*mask);
                    spec+=mask*.44f;
                }
                if(s==STRIPE){
                    float pattern=abs(frac(u*16+v*7)-.5f);
                    base=mix(base,rgb(0xffbd56),smooth(.46f,.5f,pattern)*.48f);
                }
                break;
            }
            case WOOL: case VELVET:{
                rough=.82f;edge=s==VELVET?.46f:.27f;spec=.07f;
                base*=.85f+.3f*noise(u*95,v*120);break;
            }
            case LEATHER:{rough=.36f;spec=.21f;break;}
            case SKIN:{rough=.56f;spec=.157f;wrap=.346f;back=.173f;edge=.143f;
                float fine=noise(2089*p.x+1050*p.y,1911*p.z-510*p.y);
                float freckles=noise(239*u+320*v,v*114+u*74);
                float speck=smooth(.786f,.935f,freckles);
                base*=(.963f+.077f*fine)*(1-.094f*speck);
                break;
            }
            case HAIR:{rough=.44f;spec=.10f;edge=.21f;break;}
            case BRASS: case STEEL:{rough=s==BRASS?.31f:.24f;spec=1.00f;metal=.89f;edge=.8f;break;}
            case OAK:{
                float a=p.x*31+p.y*14.6f+p.z*21.5f;
                float b=(u+.03f*noise(a,4*v))*53;
                float cell=noise(b,v*4);
                base*=.77f+.39f*cell+.09f*noise(6*b,15*v);
                rough=.53f;spec=.14f;break;
            }
            case TEAK:{
                float x=p.x*11+31,z=p.z*97+17;
                float warp=noise(x*1.6f,z*.31f);
                float a=z+warp*.94f+noise(x*.53f,z*.37f)*1.28f;
                float band=noise(x*.68f,a*2.6f),grain=noise(x*3.2f,a*9.4f);
                float pores=noise(16*x,29*a);
                float line=sq(clamp((grain-.47f)*2.4f));
                float sheen=sq(clamp((pores-.39f)*1.93f));
                base*=.60f+.42f*band+.27f*grain+.089f*pores+.079f*line;
                base+=V(.031f,.012f,.009f)*(sheen*micro*smooth(.56f,1,grain));
                rough=.32f+.19f*band+.045f*pores;spec=.36f;edge=.46f;
                break;
            }
            case STONE:case WALL:{
                float a=p.x*2+p.y*1.3f,b=p.z*2-p.y*1.15f;
                float q=noise(a*1.8f,b*1.8f)-.5f,r=noise(a*14,b*14)-.5f;
                base*=1+.25f*q+.28f*micro*r;
                n=norm(n+V(r,q,r-q)*(.115f*micro));
                rough=.81f;spec=.095f;break;
            }
            case LEAF:{rough=.58f;spec=.24f;wrap=.16f;back=.6f;edge=.2f;break;}
            case PAPER: case HALF:{
                rough=.71f;spec=.075f;wrap=.205f;back=.24f;edge=.16f;
                float fibre=noise(1061*p.x+2524*p.y,2076*p.z-1222*p.y);
                base*=.958f+.087f*fibre;break;
            }
            case SNOW:{rough=.53f;spec=.35f;wrap=.11f;edge=.25f;break;}
            case ICE: case GLASS: case IRIS: case WATER:{
                rough=.16f;spec=.95f;edge=.94f;break;
            }
            case ENAMEL:case LACQUER:case CERAMIC:{rough=.22f;spec=.7f;edge=.27f;break;}
            case WAX:{rough=.46f;spec=.34f;wrap=.22f;back=.22f;break;}
            default:break;
        }
        float nkey=dot(n,g.sun);
        float key=max(0.f,(nkey+wrap)/(1+wrap))+back*max(0.f,-nkey);
        float shadow=(key>.001f)?sh.value(p+n*(.0006f*g.shadowSpan),g,nkey):0;
        float r2=rough*rough;
        float fall=2.f/(r2*r2+.001f);
        V tint=mix(W,base,metal);
        float fres=p4(1-nv);
        V ambient=mix(g.bounce,g.sky,.5f+.5f*n.y);
        V direct=g.key*(shadow*key);
        auto lobe=[&](V d){
            float ndh=clamp(dot(n,norm(d+eye)));
            float a=(1-ndh)*fall;
            return sq(1/(1+a));
        };
        V highlight=(nkey>.001f)?g.key*(shadow*lobe(g.sun)):O;
        for(auto& l:g.lights){
            V d=l.p-p;float q=len2(d);
            float x=1/(q+sq(l.radius));
            if(x<.004f)continue;
            d=d/sqrtf(q+1.e-9f);
            float nd=dot(n,d);
            float wrap2=max(0.f,(nd+wrap)/(1+wrap))+back*max(0.f,-nd);
            direct+=l.c*(x*wrap2);
            if(nd>0)highlight+=l.c*(x*lobe(d));
        }
        V color=base*(ambient+direct)*ao;
        color+=highlight*tint*((.32f+1.3f*(1-rough)+.5f*fres)*spec*ao);
        color+=g.rim*((.11f+edge)*p3(1-nv)*ao)*mix(W,tint,.85f);
        if(metal>.2f||s==GLASS||s==WATER||s==ENAMEL||s==ICE||s==IRIS||s==LACQUER){
            V r=n*(2*nv)-eye;
            float t=smooth(-.06f-rough*.3f,.08f+rough*.4f,r.y);
            V sky=mix(g.bounce*.53f,g.sky*1.85f,t);
            sky+=g.key*(.75f*expf(-sq((r.y-.18f+.18f*r.x)/(.05f+rough*.18f)))*smooth(-.7f,.9f,r.z));
            float strength=(.11f+fres*.63f)*spec+metal*.58f;
            color=color*(1-.48f*metal)+tint*sky*(strength*ao);
        }
        if(s==SKIN)color+=base*V(.22f,.048f,.025f)*(1-nv)*brightest(g.key)*max(0.f,-nkey);
        return color;
    }
    void shade(){
        auto& g=light;
        float scale=1.f/h;
        for(int j=0;j<h;j++){
            V row=cam.ray(.5f,j+.5f),inc=cam.b.x/cam.focal;
            for(int i=0;i<w;i++){
                int k=j*w+i;
                V ray=row+inc*i;
                Hit hit=buf[k];
                if(hit.iz<=0){
                    hdr[k]=backdrop?backdrop(norm(ray),float(i)/w,float(j)/h):g.haze;
                    continue;
                }
                Tri f=faces[hit.tri];
                auto &a=ver[f.a],&b=ver[f.b],&c=ver[f.c];
                float iz=hit.iz,depth=1/iz,wa=hit.a*depth,wb=hit.b*depth,wc=1-wa-wb;
                V col=a.c*wa+b.c*wb+c.c*wc;
                V p=cam.eye+ray*depth;
                V view=-norm(ray);
                if((f.m!=MATTE&&f.m!=LAMP&&f.m!=FIRE&&f.m!=STAR)||shader){
                    V n=a.n*wa+b.n*wb+c.n*wc;
                    if(len2(n)<.00001f)n=cross(b.p-a.p,c.p-a.p);
                    n=norm(n);
                    float u=a.u*wa+b.u*wb+c.u*wc,v=a.v*wa+b.v*wb+c.v*wc;
                    float ao=occlusion(i,j,n*(dot(n,view)<0?-1.f:1.f),iz);
                    col=lightSurface(p,n,view,col,f.m,u,v,ao);
                    if(shader)col=shader(p,n,view,f.m,col,u,v);
                }
                if(g.fog>0&&f.m!=STAR){
                    float factor=min(1.f,expf(-g.fog*max(0.f,depth-g.fogstart)));
                    V fog=g.haze;
                    if(g.zglow.x>0)fog+=g.zglow*p5(clamp(-dot(view,g.sun)));
                    col=mix(fog,col,factor);
                }
                hdr[k]=col;
            }
        }
    }
    void sprites(){
        for(auto& d:dust){
            if(cam.depth(d.p)<cam.near)continue;
            V p=cam.project(d.p);
            float radius=max(.7f,d.radius*p.z*cam.focal);
            if(radius<.5f)continue;
            V dir=cam.project(d.p+d.axis)-p;
            float line=sqrtf(dir.x*dir.x+dir.y*dir.y);
            int x0=max(0,int(min(p.x,p.x+dir.x)-radius)),x1=min(w-1,int(max(p.x,p.x+dir.x)+radius));
            int y0=max(0,int(min(p.y,p.y+dir.y)-radius)),y1=min(h-1,int(max(p.y,p.y+dir.y)+radius));
            float invrad=1/(radius*radius),invline=line>0?1/(line*line):0;
            float opacity=clamp(d.radius*p.z*cam.focal/.68f);
            for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
                float a=x+.5f-p.x,b=y+.5f-p.y,t=clamp((a*dir.x+b*dir.y)*invline);
                float f=(sq(a-dir.x*t)+sq(b-dir.y*t))*invrad;
                if(f>1)continue;
                int k=y*w+x;
                if(buf[k].iz>(p.z+t*dir.z)/(max(.16f,1-d.radius*p.z)))continue;
                float fall=clamp((1-f)/max(.01f,d.softness));
                float value=fall*fall*opacity;
                if(d.additive)hdr[k]+=d.c*value;
                else hdr[k]=mix(hdr[k],d.c,d.alpha*value);
            }
        }
    }
    // A separable near-Gaussian pyramid. HDR light spills over silhouettes
    // before film response, with optional defocus calculated in dioptres.
    struct Plane{
        int w,h; vector<V> img;
        V sample(float x,float y)const{
            x=clamp(x,0,w-1.001f);y=clamp(y,0,h-1.001f);
            int i=int(x),j=int(y);x-=i;y-=j;
            auto p=&img[j*w+i];
            return mix(mix(p[0],p[1],x),mix(p[w],p[w+1],x),y);
        }
        void half(int width,int height,const vector<V>& data,bool bright=false){
            w=max(2,width/2);h=max(2,height/2);img.resize(w*h);
            for(int j=0;j<h;j++)for(int i=0;i<w;i++){
                int x=min(width-2,2*i),y=min(height-2,2*j);
                const V* p=&data[y*width+x];
                V c=(p[0]+p[1]+p[width]+p[width+1])*.25f;
                if(bright)c=vmax(O,vmin(V(16),c-V(.48f)));
                img[j*w+i]=c;
            }
        }
        void blur(int reps=1){
            vector<V> t(w*h);
            for(int k=0;k<reps;k++){
                for(int j=0;j<h;j++)for(int i=0;i<w;i++){
                    int p=j*w;
                    t[p+i]=(img[p+max(0,i-1)]+img[p+i]*2+img[p+min(w-1,i+1)])*.25f;
                }
                for(int j=0;j<h;j++)for(int i=0;i<w;i++){
                    img[j*w+i]=(t[max(0,j-1)*w+i]+t[j*w+i]*2+t[min(h-1,j+1)*w+i])*.25f;
                }
            }
        }
    };
    void optics(){
        Plane b[5];
        bool dof=light.focus>0&&light.aperture>0;
        if(dof){
            b[0].half(w,h,hdr);
            for(int i=1;i<4;i++)b[i].half(b[i-1].w,b[i-1].h,b[i-1].img);
            for(int i=0;i<4;i++)b[i].blur();
            float focus=1/light.focus,A=light.aperture*h/1080.f;
            for(int j=0;j<h;j++)for(int i=0;i<w;i++){
                int k=j*w+i;
                float radius=A*abs(focus-buf[k].iz);
                if(radius<=.22f)continue;
                float s=clamp(log2f(max(.5f,radius)),0,3);
                int lo=min(2,int(s));float f=1.f/(2<<lo);
                V result=b[lo].sample((i+.5f)*f-.5f,(j+.5f)*f-.5f);
                if(s>=1.e-4f)result=mix(result,b[lo+1].sample((i+.5f)*f*.5f-.5f,(j+.5f)*f*.5f-.5f),s-lo);
                hdr[k]=mix(hdr[k],result,clamp((radius-.22f)/1.45f));
            }
        }
        if(light.bloom<=.0001f)return;
        b[0].half(w,h,hdr,true);
        for(int i=1;i<5;i++)b[i].half(b[i-1].w,b[i-1].h,b[i-1].img);
        b[1].blur(1);b[3].blur(2);b[4].blur(4);
        for(int j=0;j<h;j++)for(int i=0;i<w;i++){
            int k=j*w+i;
            float x=i+.5f,y=j+.5f;
            V c=b[1].sample(x*.25f-.5f,y*.25f-.5f)*.56f+b[3].sample(x*.0625f-.5f,y*.0625f-.5f)*.38f+b[4].sample(x*.03125f-.5f,y*.03125f-.5f)*.44f;
            hdr[k]+=c*light.bloom;
        }
    }
    static inline V film(V c){
        V x=vmax(O,c);
        return x*(x*2.51f+V(.03f))/(x*(x*2.43f+V(.59f))+V(.14f));
    }
    // Subpixel edge smoothing, then grain. Each frame is deterministic.
    void finish(){
        auto& g=light;
        float xscale=2.f/w,yscale=2.f/h;
        for(int j=0;j<h;j++)for(int i=0;i<w;i++){
            int k=j*w+i;
            float r=(sq((i+.5f)*xscale-1)+sq((j+.5f)*yscale-1)*.68f)*.6f;
            V x=film(hdr[k]*(g.exposure*(1-g.vignette*r)));
            x=sat(x,g.saturation);
            x=vclamp(x);
            hdr[k]=V(sqrtf(x.x),sqrtf(x.y),sqrtf(x.z));
        }
        uint grainSeed=hash(uint(time*65536));
        for(int j=0;j<h;j++)for(int i=0;i<w;i++){
            int k=j*w+i;
            V p=hdr[k];
            if(i>0&&j>0&&i<w-1&&j<h-1){
                V l=hdr[k-1],r=hdr[k+1],u=hdr[k-w],d=hdr[k+w];
                float yl=lum(l),yr=lum(r),yu=lum(u),yd=lum(d),yp=lum(p);
                float dx=abs(yl+yr-2*yp),dy=abs(yu+yd-2*yp);
                float total=max(dx,dy);
                if(total>.074f){
                    float blend=.21f*clamp((total-.074f)*4);
                    V near=(l+r)*.5f,vert=(u+d)*.5f;
                    V mean=mix(near,vert,clamp(.5f+(dx-dy)*2));
                    p=mix(p,mean,blend);
                }
            }
            float grain=g.grain*(rs(k+grainSeed)+rs(2*k^grainSeed));
            p=(p-V(.44f))*(255*g.contrast)+V(.44f*255+.5f+grain);
            print[3*k]=uint8_t(clamp(p.x,0,255));print[3*k+1]=uint8_t(clamp(p.y,0,255));print[3*k+2]=uint8_t(clamp(p.z,0,255));
        }
    }
    void expose(){
        if(watch.enabled)std::fprintf(stderr,"\n%zu vertices, %zu faces",ver.size(),faces.size());
        watch.lap("model");
        cam.set(w,h);light.sun=unit(light.sun);
        shadowPass();watch.lap("shadow");
        fill();watch.lap("visibility");
        shade();watch.lap("light");
        sprites();if(post)post(*this);watch.lap("fx");
        optics();watch.lap("optics");
        finish();watch.lap("film");
        if(watch.enabled)std::fprintf(stderr,"\n");

    }
};
