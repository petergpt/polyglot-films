// Offshore Wind. A folded mesh viewed along the crest of a breaking wave.
#include "pen.h"
typedef C V;
static inline float dot3(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}
static inline V unit3(V v){return v/sqrtf(fmaxf(.000001f,dot3(v,v)));}
static inline V cross3(V a,V b){return rgb(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);}
static float T,horizon,eye,range;
static const float F=1190, sunX=1592;
static V sun;
static inline P project(V w){
    return p2(960,horizon)+p2(w.x,eye-w.y)*(F/fmaxf(.35f,w.z));
}
static inline V world(float s,P q){return rgb(.671f*s+.7415f*q.x,q.y,range+.7415f*s-.671f*q.x);}
static inline float arrives(float s){
    return 3.74f+.17f*fmaxf(0,s+4.32f)+.012f*sq(fmaxf(s+1,0))+.062f*sinf(s*1.79f)+.042f*cosf(4.25f*s);
}
typedef struct {Arc seg[4];float s,height,roll,smash,phase;} Section;
static Section profile(float s,float t){
    float delay=.054f*(s+3.6f);
    float age=t-delay;
    float face=ss(.17f,2.29f,age);
    float hit=arrives(s);
    float over=ss(.77f,hit-1.15f,t-delay*.53f);
    float fall=powf(sat((t-(1.35f+delay))/(hit-1.35f-delay)),2.28f);
    float past=ss(-.02f,1.74f,t-hit);
    float amp=.42f+ss(22,4,s)*(1.17f+1.32f*face);
    amp*=.68f+.32f*ss(-6,0,s);
    amp+=.31f*(1-face)*ss(4,-3,s);
    amp+=.15f*sinf(s*.57f-.54f*t)+.083f*cosf(1.1f*s+t);
    float H=amp*(1-.88f*past);
    float e=2.99f*over+.07f+.37f*past;
    float gy=H*(1-.2f*(1-over)-fall)-.04f*fall;
    P a=p2(-11,.08f),b=p2(-1.12f,H-.22f),tip=p2(e,gy);
    P inner=p2(.19f-.94f*over,.52f*H);
    P end=p2(3.35f,-.19f);
    Section p;
    p.s=s;p.height=H;p.roll=over;p.smash=past;p.phase=t-hit;
    p.seg[0]=arc(a,p2(-7,0),p2(-3.39f,H-.75f),b);
    p.seg[1]=arc(b,p2(.06f,H+.27f),p2(e+.07f,gy+.17f+fall*H*.84f),tip);
    p.seg[2]=arc(tip,p2(e+.15f-.9f*over,gy-.27f+fall*H*.55f),p2(-1.25f*over+.09f,H*(.68f+.31f*over)),inner);
    p.seg[3]=arc(inner,p2(inner.x+.2f,.11f*H),p2(1.2f,-.07f),end);
    return p;
}
static inline P shape(const Section *p,float v){
    if(v>=4){
        float k=v-4;
        float u=3.35f+4.87f*k/(1-.96f*k);
        return p2(u,-.19f*expf(-.43f*(u-3.35f)));
    }
    int j=(int)v;
    return cubic(p->seg[j],v-j);
}
// Advected surface coordinates keep detail attached even as the lip folds over.
static inline V surface(const Section *p,float v,float t){
    float s=p->s;
    P q=shape(p,v);
    float w=ss(3.2f,4.08f,v);
    float lip=expf(-sq((v-1.69f)/.66f));
    float a=oct(2.13f*s+.38f*t,3.5f*v+1.04f*t);
    float b=oct(8.23f*s+.88f*t,10.5f*v+2.05f*t);
    float swell=.055f*sinf(2*s+1.8f*t+v*1.36f)+.049f*cosf(2.71f*s-2*t-1.1f*v);
    float rip=.13f*(a-.5f)+.072f*(b-.5f);
    q.y+=(swell+rip)*(1-w)*(.5f+.79f*lip);
    q.x+=((a-.5f)*.17f+swell)*(1-w);
    float spent=ss(-.07f,.67f,p->phase)*ss(4.48f,3.76f,v);
    q.y+=spent*(.16f+.51f*(a-.5f)+.32f*(b-.5f)+.18f*sinf(v*10+p->phase*6.4f+2.9f*s));
    V pos=world(s,q);
    if(w>0){
        float x=pos.x,z=pos.z;
        float low=.114f*sinf(.94f*x+2.32f*z+1.89f*t)+.105f*cosf(2.55f*x-.85f*z+2.29f*t);
        low+=.053f*sinf(x*2.64f+z*6.8f+2.47f*t)+.024f*sinf(7*x-4.1f*z-3.77f*t);
        float ch=.18f*(oct(3*x+t*.75f,z*4+t)-.5f)+.064f*(oct(12*x-1.9f*t,z*11+1.45f*t)-.5f);
        pos.y+=w*(low+ch);
    }
    return pos;
}
typedef struct {V p,n;P screen;float s,v,iz;} Node;
typedef struct {V n;float s,v,iz;} Sample;
static Sample *ocean;
static void facet(Node a,Node b,Node c){
    if(a.p.z<.49f||b.p.z<.49f||c.p.z<.49f)return;
    P u=b.screen-a.screen,w=c.screen-a.screen;
    float k=det(u,w);
    if(fabsf(k)<1e-7f)return;
    int x0=fmaxf(0,fminf(a.screen.x,fminf(b.screen.x,c.screen.x)));
    int x1=fminf(W,ceilf(fmaxf(a.screen.x,fmaxf(b.screen.x,c.screen.x))));
    int y0=fmaxf(0,fminf(a.screen.y,fminf(b.screen.y,c.screen.y)));
    int y1=fminf(H,ceilf(fmaxf(a.screen.y,fmaxf(b.screen.y,c.screen.y))));
    if(x0>=x1||y0>=y1)return;
    u/=k;w/=k;
    for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){
        P d=p2(x+.5f,y+.5f)-a.screen;
        float j=det(d,w),l=det(u,d);
        if(j<-.00001f||l<-.00001f||j+l>1.00001f)continue;
        float i=(1-j-l)*a.iz;j*=b.iz;l*=c.iz;
        float z=i+j+l;
        Sample *m=&ocean[y*W+x];
        if(m->iz>=z)continue;
        m->iz=z;
        m->n=(i*a.n+j*b.n+l*c.n)/z;
        m->s=(i*a.s+j*b.s+l*c.s)/z;
        m->v=(i*a.v+j*b.v+l*c.v)/z;
    }
}
static void mesh(void){
    int nx=364+398*S,ny=259+222*S;
    Node *rows=calloc(4*ny,sizeof(Node));
    for(int i=0;i<nx;i++){
        float r=i/(nx-1.f);
        float s=-9+17*r/(1-.868f*r*r);
        Section sec=profile(s,T);
        Node *a=rows+ny*(i%4);
        for(int j=0;j<ny;j++){
            float f=j/(ny-1.f);
            float v=f<.12f?f/.12f:(f<.6f?1+(f-.12f)*6.25f:4+(f-.6f)*2.5f);
            V p=surface(&sec,v,T);
            a[j]=(Node){p,{0,1,0},project(p)*S,s,v,1/fmaxf(.1f,p.z)};
        }
        if(i<2)continue;
        Node *b=rows+ny*((i-1)%4),*c=rows+ny*((i-2)%4);
        repeat(j,ny){
            V ds=a[j].p-c[j].p,dv=b[j<ny-1?j+1:j].p-b[j>0?j-1:j].p;
            b[j].n=unit3(cross3(ds,dv));
        }
        if(i>2)for(int j=1;j<ny;j++){
            facet(c[j-1],c[j],b[j]);facet(c[j-1],b[j],b[j-1]);
        }
    }
    free(rows);
}
static C air(P p){
    float y=ss(37,horizon+42,p.y);
    P d=p-p2(sunX,horizon-124);
    float r=mag(d);
    float a=oct((p.x+T*8)*.0026f,p.y*.009f);
    float b=oct((p.x+T*11)*.0076f,p.y*.026f+2*a);
    float haze=sat(a*.69f+b*.36f);
    C c=mix(rgb(.145f,.329f,.472f),rgb(1.05f,.769f,.516f),y);
    c=mix(c,rgb(.91f,.745f,.641f),.36f*ss(.49f,.79f,haze));
    c+=rgb(.89f,.523f,.235f)*(1.1f/(1+sq(r*.0061f))+.23f*expf(-sq(d.y/79))*ss(720,15,r));
    c+=rgb(1,.93f,.68f)*(ss(55,52,r)*1.53f+.48f*expf(-sq(r/58)));
    return c;
}
static C shade(P p,Sample m){
    float z=1/m.iz;
    V eyeRay=unit3(rgb((p.x-960)/F,(horizon-p.y)/F,1));
    
    float v=m.v,s=m.s;
    float bottom=ss(3.36f,4.24f,v);
    float u=s*1.51f;
    float w=v*3.51f+bottom*(v-4)*8;
    float a=oct(2.1f*u+.54f*T,1.89f*w+1.19f*T);
    float b=oct(9.24f*u+1.73f*T,6.1f*w+3.03f*T+a*1.13f);
    float k=oct(24*u+3*T,21*w+4*T+1.74f*b);
    float shore=ss(4.1f,4.45f,v);
    float energy=(.17f+.32f*bottom)*(.68f+.72f*a);
    V n=unit3(m.n+rgb(a+b-1,k+.64f*b-.82f,b-k)*energy);
    if(dot3(eyeRay,n)>0)n=-n;
    float f=-dot3(eyeRay,n);
    V bounce=eyeRay+2*f*n;
    float reflection=sat(.056f+.68f*pow4(1-f));
    float sh=ss(-.13f,.55f,bounce.y);
    float under=ss(1.86f,2.38f,v)*ss(3.92f,2.83f,v);
    float gap=T-arrives(s);
    float curl=ss(-2.98f,-1.33f,gap);
    float dark=under*curl*(.97f-.37f*ss(-1,7,s));
    float glow=ss(.88f,1.57f,v)*ss(3.69f,2.16f,v);
    C deep=rgb(.009f,.086f,.134f);
    C jade=rgb(.032f,.607f,.466f);
    C top=rgb(.57f,.918f,.692f);
    float sunlit=ss(-9,9,s);
    float glitter=sat(dot3(bounce,sun));
    float flare=powf(glitter,178);
    float spill=.21f+.79f*sunlit;
    float light=.59f+.27f*a+.13f*b+.28f*n.y;
    C c=mix(deep,rgb(.024f,.427f,.389f),ss(4.29f,2.19f,v));
    c=mix(c,jade,glow*(.76f+.24f*sunlit));
    c=mix(c,top,sat(sq(glow)*(.24f+.48f*sunlit)+.24f*ss(1.97f,1.42f,v)));
    c*=light*(1-.72f*dark);
    c+=rgb(.037f,.216f,.153f)*sq(glow)*(1-dark)*a;
    C sky=mix(rgb(.088f,.25f,.32f),rgb(.57f,.782f,.796f),sh);
    sky+=rgb(.87f,.557f,.251f)*powf(glitter,16)*spill;
    c=mix(c,sky,reflection*(1-.77f*dark));
    c+=rgb(.067f,.098f,.108f)*sh*bottom;
    c+=rgb(1.4f,1.01f,.63f)*(flare+.94f*powf(glitter,990))*spill*(1-.88f*dark);
    float thread=oct(6.84f*u+.37f*T,.68f*w+.43f*T+.48f*a);
    c+=rgb(.18f,.32f,.23f)*ss(.56f,.94f,thread)*(.16f+.73f*glow)*(1-bottom);
    float filament=oct(18*u+.77f*T,1.95f*w+T+.55f*b);
    float rim=ss(.56f,.86f,filament)*(.28f+.71f*a);
    c+=rgb(.152f,.24f,.213f)*rim*(1-bottom)*(.28f+.72f*ss(.45f,2,v));
    c+=rgb(.034f,.214f,.119f)*ss(3.34f,2.07f,v)*ss(.12f,.87f,a)*(1-bottom);
    float crest=ss(1.09f,1.71f,v)*ss(2.19f,1.88f,v);
    float white=ss(.72f,.91f,.26f*a+.31f*b+.32f*k+.236f*crest+.083f*curl+.047f*ss(-1.3f,.21f,gap));
    white*=.07f+.93f*crest;
    c=mix(c,rgb(.899f,.951f,.897f)*(.71f+.53f*k),white);
    float foam=ss(.48f,.82f,b+.25f*(k-.5f))*ss(.52f,.81f,a)*shore;
    c=mix(c,rgb(.70f,.825f,.821f),foam*.61f);
    // The falling sheet aerates, then leaves a lace of churn along the
    // advancing front. The outer edge spreads onto the short wind chop.
    if(gap>-.34f){
        float broken=ss(-.27f,.54f,gap);
        float edge=4.09f+.147f*sat(gap*.89f)+.14f*(a-.5f)+.125f*(b-.5f);
        float body=ss(edge+.097f,edge-.091f,v)*ss(.52f,1.42f,v);
        float shorefoam=sat(.33f+(a+b+k-1.2f)*.7f);
        float density=body*broken*(.97f-.19f*shorefoam);
        float churn=ss(.17f,.87f,.25f*a+.28f*b+.34f*k+.19f*thread+.13f*filament);
        C froth=mix(rgb(.16f,.376f,.424f),rgb(.93f,.958f,.929f),churn);
        c=mix(c,froth,density);
        float fringe=ss(.083f,.0f,fabsf(v-edge))*ss(.23f,.8f,shorefoam);
        c+=rgb(.31f,.43f,.39f)*fringe*broken;
    }
    c=mix(c,rgb(.79f,.755f,.601f),ss(13,69,z)*.86f);
    return c;
}
// Project an agitated surface of overlapping lobes in front of the impact.
// Depth smoothing gives connected aerated water without a hard sphere outline.
static float *froth;
static void lobe(V c,float r){
    if(c.z<.63f||r<.003f)return;
    P p=project(c)*S;
    float sz=r*F*S/c.z;
    int x0=fmaxf(0,p.x-sz),x1=fminf(W,ceilf(p.x+sz));
    int y0=fmaxf(0,p.y-sz),y1=fminf(H,ceilf(p.y+sz));
    if(x1<=x0||y1<=y0)return;
    for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){
        P d=(p2(x+.5f,y+.5f)-p)/sz;
        float h=1-dot(d,d);
        if(h<0)continue;
        float front=c.z-r*sqrtf(h);
        float *b=&froth[y*W+x];
        if(*b>0){
            float k=.13f*r+.021f,a=fmaxf(0,k-fabsf(*b-front));
            front=fminf(*b,front)-.25f*a*a/k;
        }
        *b=front;
    }
}
static inline float depthFoam(int x,int y,float z){
    if(x<0||y<0||x>=W||y>=H)return z+.09f;
    float f=froth[y*W+x];
    return f>0?f:z+.09f;
}
static void churn(void){
    if(T<3.54f)return;
    froth=calloc((size_t)W*H,sizeof(float));
    // Broad advancing rollers break up into progressively finer foam.
    repeat(i,927){
        unsigned key=i*19711u;
        float s=-6.92f+21*rnd(key+2);
        float age=T-arrives(s);
        if(age<=-.07f)continue;
        float E=ss(-.06f,.46f,age);
        float angle=rnd(key+3)*TAU+age*(2.32f+1.22f*rnd(key+9));
        float fall=1-.31f*ss(.89f,2.2f,age);
        float tumble=E*fall;
        float tide=.17f*noise(1.21f*s,.94f*T)+.105f*sinf(2.18f*s+age*1.91f);
        float drive=.13f+.53f*rnd(key+6);
        float u=3.12f+age*drive+.21f*sinf(angle)+.41f*sq(rnd(key+22));
        float h=-.141f+tumble*(.235f+.252f*cosf(angle)+tide+.53f*rnd(key+5));
        float r=(.061f+.19f*rnd(key+7))*tumble;
        V center=world(s,p2(u,h));
        lobe(center,r);
        repeat(j,16){
            unsigned k=key+j*341u;
            V d=unit3(rgb(rnd(k+9)-.5f,rnd(k+10)-.5f,rnd(k+11)-.55f));
            float roll=age*4.12f;
            P turn=rot(p2(d.y,d.z),roll);
            d.y=turn.x;d.z=turn.y;
            V core=center+r*(.67f+.59f*rnd(k+12))*d;
            lobe(core,r*(.12f+.38f*rnd(k+13)));
            if(j%3)continue;
            repeat(hh,8){
                unsigned key2=k*761u+hh*283u;
                V v=unit3(rgb(rnd(key2+4)-.5f,rnd(key2+5)-.5f,rnd(key2+6)-.55f));
                lobe(core+v*r*.48f,r*(.048f+.14f*rnd(key2+8)));
            }
        }
    }
    each(frame){
        P p=(p2(x,y)+.5f)*I;
        float n0=oct(p.x*.019f-T*1.82f,p.y*.021f+T*1.41f);
        float n1=oct(p.x*.024f+T*.99f,p.y*.016f-T*1.58f);
        float n2=oct(p.x*.101f-T*4.1f,p.y*.09f-T*3.08f);
        int mx=clamp(x+S*(52*(n0-.5f)+28*(n2-.5f)),0,W-1);
        int my=clamp(y+S*(76*(n1-.5f)+33*(n2-.5f)),0,H-1);
        float z=froth[my*W+mx];
        if(z<=0||ocean[y*W+x].iz*z>1.006f)continue;
        float a=oct(.017f*p.x+1.8f*T,.021f*p.y-.86f*T+z*.66f);
        float b=oct(.068f*p.x+3.12f*T,.095f*p.y+1.94f*T+z*1.76f);
        float k=oct(.23f*p.x+4*T+a,.26f*p.y+z*4.3f+b);
        float dx=depthFoam(mx+1,my,z)-depthFoam(mx-1,my,z);
        float dy=depthFoam(mx,my+1,z)-depthFoam(mx,my-1,z);
        V n=unit3(rgb(dx,-dy,2*z*I/F));
        float light=sat(dot3(n,unit3(rgb(.66f,.72f,.45f))));
        float f=ss(-.05f,1.12f,.33f*light+.39f*a+.27f*b+.25f*k+.31f*n0-.175f);
        C c=mix(rgb(.20f,.394f,.45f),rgb(.99f,1,.962f),f);
        float salt=ss(.62f,.84f,k);
        c+=rgb(.19f,.185f,.15f)*salt;
        c+=rgb(.14f,.087f,.035f)*light*ss(.34f,.93f,p.x/1920);
        pixel(frame,x,y)=mix(pixel(frame,x,y),c,.91f+.09f*n2);
    }
}
static inline int visibleSpray(V p,P sp){
    int x=sp.x*S,y=sp.y*S;
    if(p.z<.38f||x<0||y<0||x>=W||y>=H)return 0;
    float f=froth?froth[y*W+x]:0;
    return (f<.01f||p.z<f+.08f)&&p.z*ocean[y*W+x].iz<1.014f;
}
static void spindrift(void){
    repeat(i,15200){
        unsigned k=i*383u+3761u;
        int fall=i%3==0;
        float life=fall?.46f:.89f;
        float age=life*frac(T/life+rnd(k+2));
        float birth=T-age;
        float s=-7.3f+24.8f*rnd(k+3);
        float b=birth-arrives(s);
        if(b>.18f)continue;
        float amp=(.28f+.72f*ss(-3.58f,-1.66f,b))*ss(.18f,-.28f,b);
        Section sec=profile(s,birth);
        float u=fall?(1.954f+.052f*rnd(k+6)):(1.11f+.50f*rnd(k+6));
        V root=surface(&sec,u,birth);
        V v=fall?rgb(.23f+1.25f*rnd(k+7),.37f-2.84f*ss(-1.8f,0,b)+1.16f*rnd(k+8),-1.39f*rnd(k+9)):
                 rgb(-1.41f-3.26f*rnd(k+7),.54f+2.26f*rnd(k+8),.69f+1.12f*rnd(k+9));
        V p=root+v*age;
        p.y-=(fall?4.1f:2.56f)*age*age;
        P pix=project(p);
        if(!visibleSpray(p,pix)||p.y<-.04f)continue;
        float radius=(.003f+.013f*pow4(rnd(k+10)))*F/p.z;
        float strength=ss(life,.033f,age)*amp*ss(.001f,.061f,age);
        C c=mix(rgb(.63f,.821f,.861f),rgb(1.33f,1.18f,.826f),rnd(k+13));
        P d=project(p+.012f*v)-pix;
        line(pix,pix+d,fmaxf(.48f,radius),c,.73f*strength);
        if(i%7==1){
            P a=p2(49+age*197,28+age*84)*sat(8/p.z);
            halo(pix,a,c,.097f*strength*sat(7/p.z));
        }
    }
}
static void impactMist(void){
    if(T<3.61f)return;
    repeat(i,36730){
        unsigned k=i*6983+937;
        float s=-6.7f+21.4f*rnd(k+1);
        float age=T-arrives(s)-.86f*sq(rnd(k+3));
        if(age<0||age>1.57f)continue;
        float a=TAU*rnd(k+4),w=rnd(k+5);
        float depth=.14f+.68f*rnd(k+6);
        V base=world(s,p2(3.08f+depth,.16f));
        V velocity=rgb(-.09f+1.42f*cosf(a),1.87f+3.58f*w,-.81f+1.27f*sinf(a));
        V pos=base+age*velocity;
        pos.y-=4.93f*age*age;
        if(pos.y<0)continue;
        P q=project(pos);
        if(!visibleSpray(pos,q))continue;
        P v=project(pos+.0031f*(velocity-rgb(0,9.86f*age,0)))-q;
        float r=fminf(3.31f,(.0017f+.0052f*cube(rnd(k+8)))*F/pos.z);
        C c=mix(rgb(.62f,.833f,.906f),rgb(1.37f,1.24f,.892f),rnd(k+7));
        float sat0=ss(.005f,.167f,age)*ss(1.52f,.8f,age)*sat(8/pos.z);
        line(q,q+v,r,c,.47f*sat0);
        if(i%8==0)halo(q,p2(64,52)*sat(6/pos.z),c,.027f*sat0);
        if(i%6==1)halo(q,p2(6,6),c,.34f*sat0);
    }
}
static void finishSea(void){
    Film low=halfFilm(frame);
    each(low){
        C c=pixel(low,x,y);
        pixel(low,x,y)=c*ss(.69f,1.2f,luma(c));
    }
    Film b=halfFilm(low),c=halfFilm(b),d=halfFilm(c),e=halfFilm(d);
    each(frame){
        P p=(p2(x,y)+.5f)*I;
        C flare=level(e,x,y,32)*.082f+level(c,x,y,8)*.061f;
        C a=pixel(frame,x,y)+flare;
        repeat(i,3)if(a[i]>.78f)a[i]=.78f+.235f*(1-expf(-4.1f*(a[i]-.78f)));
        a*=1-.16f*(sq((p.x-982)/1262)+sq((p.y-537)/831));
        a+=.01f*(rand2(x,y)-.5f);
        pixel(frame,x,y)=a;
    }
    release(low);release(b);release(c);release(d);release(e);
}
static void render(float t){
    T=t;eye=.76f+.063f*sinf(2.46f*t)+.027f*cosf(t*3.31f);
    horizon=568+13*sinf(1.53f*t)-6*sinf(3.35f*t);range=10.5f-.45f*t+1.43f*ss(3.51f,6.46f,t);eye+=.235f*ss(3.76f,5.6f,t);
    sun=unit3(rgb((sunX-960)/F,124/F,1));
    ocean=calloc((size_t)W*H,sizeof(Sample));
    mesh();
    each(frame){
        P p=(p2(x,y)+.5f)*I;
        Sample q=ocean[y*W+x];
        pixel(frame,x,y)=q.iz>0?shade(p,q):air(p);
    }
    froth=NULL;
    churn();spindrift();impactMist();finishSea();
    free(froth);free(ocean);
}
