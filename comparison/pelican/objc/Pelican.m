// THE APRICOT COAST   /   an original animation in Objective-C
#import <Foundation/Foundation.h>
#include <math.h>
#include <unistd.h>
#include <stdint.h>
#include <stdio.h>
#define PI 3.14159265358979323846f
#define TAU (PI*2)
#define F(i,n) for(int i=0;i<(n);i++)
#define S sinf
#define C cosf
#define A fabsf
#define MN fminf
#define MX fmaxf
typedef float V __attribute__((ext_vector_type(3)));
typedef uint8_t u8;
typedef uint32_t u32;
static inline V v(float x,float y,float z){return (V){x,y,z};}
static const V X={1,0,0},Y={0,1,0},Z={0,0,1};
static inline float dot(V a,V b){V t=a*b; return t.x+t.y+t.z;}
static inline V cross(V a,V b){return a.yzx*b.zxy-a.zxy*b.yzx;}
static inline float mag(V a){return sqrtf(dot(a,a));}
static inline V unit(V a){return a/sqrtf(dot(a,a)+1e-16f);}
static inline float sat(float a){return MN(1,MX(0,a));}
static inline float lin(float x,float y,float k){return x+(y-x)*k;}
static inline V mix(V a,V b,float u){return a+(b-a)*u;}
static inline V rgb(int hex){return v(hex>>16,(hex>>8)&255,hex&255);}
static inline float lift(float x){return x*x*(3.f-2.f*x);}
static inline float step(float a,float b,float x){return lift(sat((x-a)/(b-a)));}
static inline float sq(float x){return x*x;}
static inline float frac(float x){return x-floorf(x);}
static inline float pulse(float a,float b,float c,float d,float t){return step(a,b,t)*step(d,c,t);}
static inline float peak(float x,float w){return expf(-sq(x/w));}
static inline u32 scramble(u32 a){a^=a>>16;a*=0x7feb352du; a^=a>>15;a*=0x846ca68bu;return a^(a>>16);}
static inline float h(int i){return (scramble(i)>>8)*0x1p-24f;}
static inline float noise(float f){int i=floorf(f);return lin(h(i),h(i+1),lift(f-i));}
static inline float noise2(float f,float g){int i=floorf(f),j=floorf(g);float x=lift(f-i), y=lift(g-j);u32 a=i+1234567u*j;return lin(lin(h(a),h(a+1),x),lin(h(a+1234567u),h(a+1234568u),x),y);}
static inline V around(V a,V k,float t){return a*C(t)+cross(k,a)*S(t)+k*dot(a,k)*(1-C(t));}
static inline V rz(V p,float t){return v(p.x*C(t)-p.y*S(t),p.x*S(t)+p.y*C(t),p.z);}
static inline V ry(V p,float t){return v(p.x*C(t)+p.z*S(t),p.y,p.z*C(t)-p.x*S(t));}
static inline V bez(V a,V b,V c,V d,float u){float m=1-u;return (a*m+b*(3*u))*m*m+(c*(3*m)+d*u)*u*u;}
static inline V cat(V a,V b,V c,V d,float u){return b+.5f*u*(c-a+u*(2*a-5*b+4*c-d+u*(3*b-a-3*c+d)));}
static inline V smoothV(V *p,int n,float u){
    float a=sat(u)*(n-1);int i=MN(n-2,floorf(a));return cat(p[i?i-1:i],p[i],p[i+1],p[i<n-2?i+2:i+1],a-i);
}
#define path(p,t) smoothV(p,sizeof(p)/sizeof(V),t)
static inline u32 pack(V c){return (u32)MN(255,MX(0,c.x))|((u32)MN(255,MX(0,c.y))<<8)|((u32)MN(255,MX(0,c.z))<<16);}
static inline V unpack(u32 c){return v(c&255,(c>>8)&255,(c>>16)&255);}
enum {Down=0,Flight,Silk,Porcelain,Beak,Chromium,Lacquer,Leather,Tyre,Glass,Eye,Bronze,Unlit,Stone,Sea};
typedef struct {V p,n,col;int mat;V uv;} Vertex;
typedef struct {int a,b,c;} Face;
typedef struct {V p,c,uv;} Shaded;
typedef struct {int start,n,m;} Grid;
typedef struct {V p,c;float r;} Stop;
typedef struct {V p,r,u,f; float d,cx,cy;} Lens;

static inline V project(Lens l,V a){
    V q=a-l.p; float z=dot(q,l.f), k=l.d/z;
    return v(l.cx+dot(q,l.r)*k,l.cy-dot(q,l.u)*k,z);
}
static inline V ray(Lens l,float x,float y){return l.f+(l.r*(x-l.cx)+l.u*(l.cy-y))/l.d;}
static inline V lightPos(V p);
static V key,side,upKey;
static inline void lightSetup(void){
    key=unit(v(.455,.365,-.837));side=unit(cross(key,Y));upKey=cross(side,key);
}
#define SM 1024
static inline V lightPos(V p){
    p.y-=2.26; return v(SM*.5f+dot(p,side)*(SM/7.6f),SM*.5f+dot(p,upKey)*(SM/7.6f),8-dot(p,key));
}
typedef struct{ float z;u32 pix;} Pixel;
typedef struct {int w,h;Pixel *pix;u32 mark;} Buffer;
static void shadowFace(float *buf,V a,V b,V c){
    float det=(b.x-a.x)*(c.y-a.y)-(b.y-a.y)*(c.x-a.x);
    if(A(det)<1e-6)return;
    int x0=MX(0,ceilf(MN(a.x,MN(b.x,c.x)))),x1=MN(SM-1,MX(a.x,MX(b.x,c.x)));
    int y0=MX(0,ceilf(MN(a.y,MN(b.y,c.y)))),y1=MN(SM-1,MX(a.y,MX(b.y,c.y)));
    V r=b-a,s=c-a;
    V dx=v(s.y,-r.y,r.z*s.y-s.z*r.y)/det,dy=v(-s.x,r.x,s.z*r.x-r.z*s.x)/det;
    for(int y=y0;y<=y1;y++){
        V k=(V){0,0,a.z}+dx*(x0-a.x)+dy*(y-a.y);
        float *d=buf+y*SM;
        for(int x=x0;x<=x1;x++,k+=dx) if(k.x>=0&&k.y>=0&&k.x+k.y<=1) d[x]=MN(d[x],k.z);
    }
}
static inline float softShadow(float *buf,V p,float radius){
    V a=lightPos(p);
    if(a.x<radius+1||a.y<radius+1||a.x>=SM-2-radius||a.y>=SM-2-radius)return 0;
    static const float offsets[][2]={{.03f,.05f},{.22f,.19f},{-.37f,.07f},{.27f,-.31f},{.18f,.55f},{-.51f,-.35f},{.6f,.16f},{-.26f,.63f},{-.16f,-.72f},{.74f,-.32f},{-.76f,.27f},{.34f,.77f},{.28f,-.86f},{-.91f,-.22f},{.9f,.41f},{-.61f,-.77f}};
    float sum=0;
    F(i,16){int x=a.x+.5f+offsets[i][0]*radius,y=a.y+.5f+offsets[i][1]*radius;
        sum+=sat((a.z-buf[y*SM+x]-.013f)*60.f);}
    return sum*(1.f/16);
}
static inline V fibres(V col,V st,float density){
    float edge=A(st.y),x=st.x;
    if(st.z>0){
        // Lines of growth. Their scale is in world units and the phase
        // lives on each individual vane, even when the whole wing bends.
        float turns=x-.38f*S(.91f*x+.6f*edge)-(.73f+.27f*edge)*edge*st.z;
        float grain=S(TAU*turns)+.38f*S(19.84f*turns);
        float strength=MN(1,density*.000169f);
        return col+v(1,.95,.92)*((2.79f*grain*strength+.81f*S(.74f*turns))*
          (.34f+.66f*edge)+6.63f*peak(edge,.049f));
    }
    if(st.z<0){
        float stripe=st.y+5.1f*x+.397f*S(x*17+st.y*.4f);
        float grain=S(stripe)+.33f*S(2.7f*stripe);
        return col+v(1,1,.72f)*grain*3.1f;
    }
    return col;
}
static void drawFace(Buffer f,Shaded a,Shaded b,Shaded c){
    if(a.p.z<.1||b.p.z<.1||c.p.z<.1)return;
    V r=b.p-a.p,s=c.p-a.p;
    float det=r.x*s.y-r.y*s.x;
    if(A(det)<1e-7f)return;
    int y0=MX(0,ceilf(MN(a.p.y,MN(b.p.y,c.p.y)))),y1=MN(f.h-1,MX(a.p.y,MX(b.p.y,c.p.y)));
    int x0=MX(0,ceilf(MN(a.p.x,MN(b.p.x,c.p.x)))),x1=MN(f.w-1,MX(a.p.x,MX(b.p.x,c.p.x)));
    if(x1<x0||y1<y0)return;
    V dx=v(s.y,-r.y,r.z*s.y-s.z*r.y)/det,dy=v(-s.x,r.x,s.z*r.x-r.z*s.x)/det;
    V bcol=b.c-a.c,ccol=c.c-a.c;
    for(int y=y0;y<=y1;y++){
        int x=x0,end=x1;
        if(x1-x0>18){
            float lo=1e7,hi=-1e7;
            V u=a.p,vv=b.p,w=c.p;
            F(j,3){
                if((u.y-y)*(vv.y-y)<=0&&u.y!=vv.y){
                    float xx=u.x+(vv.x-u.x)*(y-u.y)/(vv.y-u.y);lo=MN(lo,xx);hi=MX(hi,xx);}
                V t=u;u=vv;vv=w;w=t;
            }
            x=MX(x,floorf(lo));end=MN(end,ceilf(hi));
        }
        V k=(V){0,0,a.p.z}+dx*(x-a.p.x)+dy*(y-a.p.y);
        Pixel *row=f.pix+y*f.w;
        for(;x<=end;x++,k+=dx){
            if(k.x>=-.000005f&&k.y>=-.000005f&&k.x+k.y<=1.000005f&&k.z<row[x].z){
                // Different spoke positions within one short shutter.
                if(a.uv.z<=-2.f&&(int)(-a.uv.z)-2!=((x&1)+((y&1)<<1)))continue;
                V col=a.c+bcol*k.x+ccol*k.y;
                if(a.uv.z!=0&&a.uv.z> -2)col=fibres(col,a.uv+(b.uv-a.uv)*k.x+(c.uv-a.uv)*k.y,f.w);
                row[x]=(Pixel){k.z,pack(col)|f.mark};
            }
        }
    }
}
static inline float pow4(float t){t=t*t;return t*t;}
static inline float pow16(float t){return pow4(pow4(t));}
static V shade(Vertex a,Lens cam,float *shadow){
    if(a.mat==Unlit||a.mat==Sea)return a.col;
    V pos=a.p,n=a.n,view=unit(cam.p-pos);
    float eye=dot(n,view);if(eye<0){eye=-eye;n=-n;}
    float rim=1-eye,r2=rim*rim,top=n.y;
    float raw=dot(n,key),sh=softShadow(shadow,pos+n*.012f,2.1f),sun=(1-sh)*step(-.24f,.94f,raw);
    V half=unit(key+view);
    float spec=MX(0,dot(n,half)),ph=pow16(spec);
    V refl=n*(2*eye)-view;
    float horiz=step(-.13f,.19f,refl.y);
    V amb=mix(v(.69,.53,.47),v(.71,.82,.96),.5f+.5f*top);
    amb=mix(amb,v(.75,.9,1.04),step(.32,1,top)*.78f);
    V warm=v(1,.742,.395),highlight=v(1,.906,.69),light=amb*(1-.17f*sh)+warm*sun*.63f;
    V c=a.col*light;
    switch(a.mat){
        case Down:case Flight:case Silk:case Porcelain:{
            float dark=a.mat==Flight;
            float amount=(.14f+.7f*(1-sh))*r2*step(-.4f,.48f,raw);
            float bounce=sat(.07f+dot(n,v(-.32f,.17f,.69f)));
            V milk=amb+v(.282,.258,.213)*bounce+v(.013,.033,.059);
            c=a.col*(milk*(1-.177f*sh)+warm*.5f*sun)+v(26,24,19)*(1-sh)*step(.06f,.96f,raw);
            c+=v(15,13,10)*(1-dark)*step(.54f,1.f,sat(dot(n,v(.59f,.02f,.79f))));
            c+=highlight*amount*(dark?121:114)+v(44,56,61)*r2*(.6f-.34f*sh);
            c+=highlight*ph*(a.mat==Silk?58:28)*(1-sh);
            if(dark)c+=v(14,21,32)*sq(sat(top));
            break;
        }
        case Beak:{
            c=a.col*(v(.963,.879,.782)+v(.11,.19,.23)*top+warm*.4f*sun)*(1-.21f*sh);
            c+=highlight*(44*ph+53*pow4(ph))*(1-sh)+v(95,39,4)*r2*.7f+v(39,45,38)*pow4(rim);
            break;
        }
        case Bronze:case Chromium:{
            V sky=mix(v(63,111,151),v(255,241,204),sat(1.18f-refl.y));
            V earth=mix(v(135,78,53),v(255,191,128),step(-.48f,-1,refl.y));
            V metal=mix(earth,sky,horiz);
            metal=mix(metal,v(29,34,45),(.72f*peak(refl.y+.08f,.105f)+.46f*peak(refl.y-.5f,.15f))*(.8f+.2f*refl.x));
            c=a.col*(.15f+metal*(.0042f-.0013f*sh));
            c+=v(255,228,162)*(ph*ph*3.f+.43f*pow4(rim))*(1-.76f*sh)+v(74,80,93)*step(.75f,.9f,refl.y);
            break;
        }
        case Lacquer:case Leather:case Glass:case Eye:case Tyre:{
            float glossy=a.mat==Lacquer||a.mat==Eye||a.mat==Glass;
            c=a.col*(light+v(.14,.095,.08));
            if(a.mat==Eye)c=a.col*(.97f-.12f*sh);
            float rimSpec=(.09f+.76f*r2)*(.21f+.79f*horiz);
            c+=v(162,213,252)*(glossy?.53f:.23f)*(rimSpec+.48f*peak(refl.y-.63f,.08f));
            c+=highlight*(ph*ph*(glossy?245.f:64.f)+peak(refl.y-.1f,.062f)*(glossy?68:19))*(1-.8f*sh);
            break;
        }
    }
    // Roll the bright side through amber ivory.
    F(i,3)if(c[i]>229)c[i]=229+26*(c[i]-229)/(c[i]-203);
    return c;
}

@interface Sculpture : NSObject {
@public
    Vertex *nodes;Face *indices;Shaded *projected;
    int count,nfaces,cap,fcap;
}
-(void)clear;
-(Grid)patch:(int)n by:(int)m;
-(void)finish:(Grid)g closed:(BOOL)loop;
-(void)plot:(Buffer)buf lens:(Lens)cam shadow:(float *)sm;
@end
@implementation Sculpture
-(instancetype)init{if((self=[super init])){count=nfaces=cap=fcap=0;nodes=NULL;indices=NULL;projected=NULL;}return self;}
-(void)dealloc{free(nodes);free(indices);free(projected);}
-(void)clear{count=nfaces=0;}
-(Grid)patch:(int)n by:(int)m{
    Grid g={count,n,m};
    count+= (n+1)*(m+1);
    if(count>cap){cap=MX(count+65536,cap*2);nodes=realloc(nodes,sizeof(Vertex)*cap);projected=realloc(projected,sizeof(Shaded)*cap);}
    if(nfaces+2*n*m>fcap){fcap=MX(nfaces+2*n*m+65536,fcap*2);indices=realloc(indices,sizeof(Face)*fcap);}
    return g;
}
-(void)finish:(Grid)g closed:(BOOL)loop{
    int stride=g.m+1;
    F(i,g.n+1)F(j,stride){
        int k=g.start+i*stride+j;
        Vertex *a=nodes+k;
        V u=(i<g.n?a[stride].p:a->p)-(i?a[-stride].p:a->p);
        V w=(j<g.m?a[1].p:loop?a[1-g.m].p:a->p)-(j?a[-1].p:loop?a[g.m-1].p:a->p);
        a->n=unit(cross(u,w));
        if(dot(a->n,a->n)<.1f&&i>0)a->n=a[-stride].n;
        if(i<g.n&&j<g.m){
            indices[nfaces++]=(Face){k,k+1,k+stride};
            indices[nfaces++]=(Face){k+stride,k+1,k+stride+1};
        }
    }
}
-(void)plot:(Buffer)buf lens:(Lens)cam shadow:(float *)sm{
    buf.mark=0x01000000u;
    Shaded *sv=projected;F(i,SM*SM)sm[i]=100;
    F(i,count)sv[i].p=lightPos(nodes[i].p);
    F(i,nfaces){
        Face k=indices[i];if(nodes[k.a].uv.z<-2)continue;shadowFace(sm,sv[k.a].p,sv[k.b].p,sv[k.c].p);
    }
    F(i,count){sv[i].p=project(cam,nodes[i].p);sv[i].c=shade(nodes[i],cam,sm);sv[i].uv=nodes[i].uv;}
    F(i,nfaces){
        Face k=indices[i];drawFace(buf,sv[k.a],sv[k.b],sv[k.c]);
    }

}
@end

static inline void put(Sculpture *mesh,Grid g,int i,int j,V p,V col,int mat){
    mesh->nodes[g.start+i*(g.m+1)+j]=(Vertex){p,{0},col,mat};
}
static void oval(Sculpture *mesh,V pos,V ex,V ey,V ez,V col,int mat,int n){
    int m=n*2;Grid g=[mesh patch:n by:m];
    F(i,n+1){
        float la=PI*(i/(float)n-.5f)*.99985f,cl=C(la),sl=S(la);
        F(j,m+1){
            float a=TAU*(float)j/m;
            V q=v(cl*C(a),sl,cl*S(a));
            put(mesh,g,i,j,pos+ex*q.x+ey*q.y+ez*q.z,col,mat);
        }
    }
    [mesh finish:g closed:YES];
}
static void egg(Sculpture *mesh,V p,V radii,V col,int mat,int n){
    oval(mesh,p,X*radii.x,Y*radii.y,Z*radii.z,col,mat,n);
}
static void tube(Sculpture *mesh,Stop *s,int n,int m,V up,int mat){
    Grid g=[mesh patch:n-1 by:m];
    F(i,n){
        V d=unit(s[i<n-1?i+1:i].p-s[i?i-1:i].p);
        V e=unit(cross(up,d));
        if(dot(e,e)<.1f)e=unit(cross(A(d.x)>.65?Y:X,d));
        up=unit(cross(d,e));
        F(j,m+1){
            float t=TAU*j/m;
            put(mesh,g,i,j,s[i].p+(up*C(t)+e*S(t))*s[i].r,s[i].c,mat);
        }
    }
    [mesh finish:g closed:YES];
}
static void curve(Sculpture *mesh,V a,V b,V c,V d,float r,float q,V col,int mat,int n,int m){
    Stop s[n+1];F(i,n+1){float t=(float)i/n;s[i]=(Stop){bez(a,b,c,d,t),col,lin(r,q,t)};}
    tube(mesh,s,n+1,m,Z,mat);
}
static void rod(Sculpture *mesh,V a,V b,float r,V col,int mat,int m){
    V d=unit(b-a);float k=MN(r*.2f,mag(b-a)*.15f);
    Stop s[]={{a-d*.0002f,col,.001f*r},{a,col,r*.88f},{a+d*k,col,r},{b-d*k,col,r},{b,col,r*.88f},{b+d*.0002f,col,.001f*r}};
    tube(mesh,s,6,m,Z,mat);
}
static void wire(Sculpture *mesh,V a,V b,float r,V col,int mat,int m){
    Stop s[]={{a,col,r},{b,col,r}};tube(mesh,s,2,m,Z,mat);
}
static void torus(Sculpture *mesh,V pos,V axis,float R,float r,V col,int mat,int n,int m){
    V a=unit(cross(axis,A(axis.x)>.7f?Y:X)),b=cross(axis,a);
    Grid g=[mesh patch:n by:m];
    F(i,n+1){
        float t=TAU*i/n;V radial=a*C(t)+b*S(t);
        F(j,m+1){
            float u=TAU*j/m;
            put(mesh,g,i,j,pos+radial*(R+r*C(u))+axis*(r*S(u)),col,mat);
        }
    }
    [mesh finish:g closed:YES];
}

// The chain pitch sets the ratio. Position is measured in the frame
// of the bicycle, with the right dropout towards the camera.
static const float axle=.879f, wheelRad=.882f, crankLen=.396f;
static const V BB={-.16f,.879f,0},saddle={-.525f,2.053f,0};
static const V red={213,19,28},wine={94,15,23},gold={229,163,69},chrome={200,209,213},cream={249,221,170},rubber={24,25,33},hide={105,43,25};
static inline V xy(float a){return v(C(a),S(a),0);}
static inline V hub(int side){return v(1.52f*side,axle,0);}
static inline float cadence(float t){return .714f*TAU*t+.06f*S(3.2f*t)-.56f*step(2.95f,3.92f,t)+.29f*step(4.12f,5.6f,t);}
static float travel(float t){return cadence(t)*wheelRad*1.5f;}
static V pedal(float t,int side){return BB+xy(.78f-cadence(t))*crankLen*(float)side+Z*(side*.268f);}
static float pedAngle(float t,int side){float p=.78f-cadence(t);return -.05f-.19f*side*S(p-.65f);}
static V pedalLocal(float t,int side,float x,float y,float z){return pedal(t,side)+rz(v(x,y,z),pedAngle(t,side));}
static void box(Sculpture *sc,V center,V x,V y,V z,V color,int mat){
    V d[3]={x,y,z};
    F(k,3)for(int s=-1;s<=1;s+=2){
        Grid g=[sc patch:1 by:1];
        F(i,2)F(j,2)put(sc,g,i,j,center+d[k]*(float)s+d[(k+1)%3]*(float)(i*2-1)+d[(k+2)%3]*(float)(j*2-1),color,mat);
        [sc finish:g closed:NO];
    }
}
static void stripe(Sculpture *sc,V a,V b,float r,float t,float len,V c,int mat){
    V d=unit(b-a),p=mix(a,b,t);
    rod(sc,p-d*(len*.5f),p+d*(len*.5f),r,c,mat,16);
}

static void rotatePart(Sculpture *sc,int first,V pivot,V axis,float angle){
    float c=C(angle),s=S(angle);
    for(int i=first;i<sc->count;i++){
        Vertex *a=sc->nodes+i;
        V d=a->p-pivot;
        a->p=pivot+d*c+cross(axis,d)*s+axis*(dot(axis,d)*(1-c));
        V n=a->n;
        a->n=n*c+cross(axis,n)*s+axis*(dot(axis,n)*(1-c));
    }
}
static const V headTube={.875f,1.921f,0},crown={.963f,1.682f,0};
static void steer(Sculpture *sc,int start,float angle){
    rotatePart(sc,start,crown,unit(headTube-crown),angle);
}
static void balance(Sculpture *sc,float t){
    float lean=.014f*C(cadence(t)-.87f)+.071f*pulse(3.011f,3.44f,3.73f,4.83f,t)*S(7.29f*(t-3.118f));
    rotatePart(sc,0,(V){0,0,0},X,lean);
}
@interface Roadster : NSObject
-(void)build:(Sculpture *)sc at:(float)t;
@end
@implementation Roadster
-(void)wheel:(Sculpture *)sc center:(V)p angle:(float)ang{
    // A high profile tubular, with concentric gum and cotton sidewalls.
    torus(sc,p,Z,.827,.055,rubber,Tyre,160,20);
    F(i,2){
        int e=2*i-1;
        torus(sc,p+Z*(.042f*e),Z,.809,.012f,rgb(0xe7b572),Leather,144,8);
        torus(sc,p+Z*(.049f*e),Z,.839,.0045f,rgb(0xfed491),Leather,144,6);
        torus(sc,p+Z*(.02f*e),Z,.778,.009f,rgb(0xf9d092),Bronze,144,7);
    }
    torus(sc,p,Z,.774,.023,chrome,Chromium,152,12);
    rod(sc,p-Z*.106f,p+Z*.106f,.043f,chrome,Chromium,20);
    for(int e=-1;e<=1;e+=2){
        V a=p+Z*(e*.078f);rod(sc,a-Z*.009f,a+Z*.009f,.082f,chrome,Chromium,20);
        torus(sc,a+Z*(e*.008f),Z,.058,.006f,gold,Bronze,32,6);
        F(sample,4)F(i,14){
            int start=sc->count;
            float phase=ang+(i+(e>0?.5f:0))*TAU/14+(float[]){-.0066f,.0022f,.0066f,-.0022f}[sample];
            V tip=p+xy(phase)*.765f,base=a+xy(phase+(i%2?1.f:-1.f))*.067f;
            wire(sc,base,tip,.0039f,rgb(0xa8b3c1),Chromium,6);
            wire(sc,mix(base,tip,.951),tip,.006f,gold,Bronze,6);
            for(int j=start;j<sc->count;j++)sc->nodes[j].uv.z=-2-sample;
        }
    }
    V valve=xy(ang+TAU/56);
    rod(sc,p+valve*.701f,p+valve*.76f,.0095f,gold,Bronze,7);
    rod(sc,p+valve*.69f,p+valve*.708f,.012f,rubber,Tyre,7);
    F(i,92){
        float a=ang+TAU*i/92;V p0=p+xy(a)*.88f;
        wire(sc,p0-Z*.013f,p+xy(a+.011f)*.872f+Z*.03f,.003f,rgb(0x32323b),Tyre,4);
    }
}
-(void)drive:(Sculpture *)sc at:(float)t{
    // Tangents and circular wrap arcs give the pins one continuous path.
    V a=hub(-1)+Z*.140f,b=BB+Z*.140f;
    float R=.30f,r=.20f,ang=.78f-cadence(t);
    float distance=b.x-a.x,alpha=acosf((r-R)/distance);
    float straight=sqrtf(sq(distance)-sq(R-r)),bArc=2*alpha*R,aArc=(TAU-2*alpha)*r;
    float length=2*straight+bArc+aArc;
    for(int side=-1;side<=1;side+=2){
        BOOL big=side==1;
        V p=big?b:a;float rad=big?R:r,k=big?ang:ang*1.5f;
        int teeth=big?36:24;
        torus(sc,p,Z,rad-.018f,.022f,big?gold:chrome,Bronze,80,9);
        F(i,teeth){
            V d=xy(k+TAU*i/teeth);
            box(sc,p+d*(rad-.003f),d*.025f,cross(Z,d)*.009f,Z*.011f,gold,Bronze);
        }
        F(i,6){
            V d=xy(k+TAU*i/6);
            rod(sc,p,p+d*(rad-.02f),big?.024f:.019f,big?chrome:gold,Chromium,8);
            egg(sc,p+d*(rad-.04f)+Z*.018f,(V){.014f,.014f,.009f},gold,Bronze,4);
        }
        rod(sc,p-Z*.03f,p+Z*.032f,big?.083f:.068f,gold,Bronze,22);
    }
    int links=82;
    V pts[links+1];
    F(i,links+1){
        float s=length*frac(i/(float)links+cadence(t)*R/length);
        V point;
        if(s<straight)point=mix(a+xy(alpha)*r,b+xy(alpha)*R,s/straight);
        else if((s-=straight)<bArc)point=b+xy(alpha-s/R)*R;
        else if((s-=bArc)<straight)point=mix(b+xy(-alpha)*R,a+xy(-alpha)*r,s/straight);
        else point=a+xy(-alpha-(s-straight)/r)*r;
        pts[i]=point;
    }
    F(i,links){
        V p=pts[i],q=pts[i+1];
        wire(sc,p,q,.017f,rgb(0x46382b),Tyre,6);
        wire(sc,p+Z*.013f,q+Z*.013f,.010f,i%2?rgb(0xc48747):chrome,Bronze,6);
        wire(sc,p,p+Z*.027f,.011f,chrome,Chromium,7);
    }
    rod(sc,BB-Z*.19f,BB+Z*.193f,.055f,chrome,Chromium,16);
    for(int side=-1;side<=1;side+=2){
        V start=BB+Z*(side*.191f),pt=pedal(t,side);
        V end=pt-Z*(side*.077f);
        rod(sc,start,end,.035f,chrome,Chromium,14);
        rod(sc,start-Z*.023f,start+Z*.023f,.052f,chrome,Chromium,16);
        rod(sc,end-Z*.03f,end+Z*.03f,.044f,gold,Bronze,14);
        rod(sc,end,pt+Z*(side*.10f),.019f,chrome,Chromium,10);
        float tilt=pedAngle(t,side);V ex=rz(X,tilt),ey=rz(Y,tilt);
        for(int k=-1;k<=1;k+=2){
            box(sc,pt+ex*(k*.076f),ex*.027f,ey*.032f,Z*.116f,rgb(0x302929),Tyre);
            box(sc,pt+Z*(k*.113f),ex*.106f,ey*.027f,Z*.009f,gold,Bronze);
            box(sc,pt+Z*(k*.124f),ex*.064f,ey*.016f,Z*.005f,rgb(0xf3981c),Lacquer);
        }
    }
}
-(void)saddle:(Sculpture *)sc{
    V p=saddle;
    rod(sc,p-Y*.197f,p-Y*.089f,.045f,chrome,Chromium,16);
    for(int e=-1;e<=1;e+=2){
        curve(sc,p+v(-.20,-.064,.14*e),p+v(-.075,-.24,.04*e),p+v(.12,-.16,.04*e),p+v(.28,-.079,.04*e),.016,.016,chrome,Chromium,17,7);
        V spring=p+v(-.163,-.116,.141*e);
        F(i,3)torus(sc,spring+Y*(i*.023f),Y,.045f,.009f,gold,Bronze,16,5);
    }
    Grid g=[sc patch:24 by:22];
    F(i,25)F(j,23){
        float t=i/24.f,a=TAU*j/22;
        float w=(.073f+.131f*step(.69f,.27f,t))*sqrtf(MX(.0001f,1-pow4(2*t-1)));
        V q=p+v(-.282f+.633f*t,-.041f+.045f*C(a)*sqrtf(MX(.001f,1-pow4(2*t-1)))+.034f*sq(2*t-1),w*S(a));
        put(sc,g,i,j,q,mix(hide,rgb(0xa14324),step(-.2f,.25f,C(a))),Leather);
    }[sc finish:g closed:YES];
    F(i,4)for(int e=-1;e<=1;e+=2)egg(sc,p+v(-.204+.048*i,-.029,(.183+.006*i)*e),(V){.011,.013,.013},gold,Bronze,5);
}
-(void)frame:(Sculpture *)sc steering:(float)angle{
    V seat=v(-.49,1.82,0),head=headTube,foot=crown,top=head+unit(head-foot)*.064f;
    V rear=hub(-1),front=hub(1),bb=BB;
    V pipes[][2]={{bb,seat},{seat,head},{bb,foot},{foot,top}};
    F(i,4){
        V p=pipes[i][0],q=pipes[i][1];
        float r=i==3?.071f:(i==2?.055f:.046f);
        rod(sc,p,q,r,red,Lacquer,22);
        F(j,2){
            V start=j?q:p,end=j?p:q;
            rod(sc,start,start+unit(end-start)*.091f,r+.012f,red,Lacquer,18);
            rod(sc,start+unit(end-start)*.083f,start+unit(end-start)*.098f,r+.016f,gold,Bronze,18);
        }
        if(i<3)F(k,2){
            V perp=unit(cross(q-p,Z));
            wire(sc,mix(p,q,.11f)+Z*(r-.001f)+perp*(k?.012f:-.012f),mix(p,q,.89f)+Z*(r-.001f)+perp*(k?.012f:-.012f),.0028,cream,Lacquer,5);
        }
    }
    stripe(sc,bb,foot,.056,.44,.422,rgb(0xf6d194),Lacquer);
    F(i,2){
        stripe(sc,bb,foot,.058,.272+i*.336,.014,gold,Bronze);
        stripe(sc,bb,foot,.058,.254+i*.372,.006,gold,Bronze);
    }
    rod(sc,bb-Z*.097f,bb+Z*.097f,.094f,red,Lacquer,24);
    rod(sc,seat,seat+unit(seat-bb)*.112f,.049f,chrome,Chromium,18);
    torus(sc,seat+Y*.048f,unit(seat-bb),.048,.012,gold,Bronze,24,8);
    for(int e=-1;e<=1;e+=2){
        V back=rear+Z*(e*.111f),ahead=front+Z*(e*.114f);
        curve(sc,bb+Z*(e*.057f),bb+v(-.3,0,.11*e),back+X*.42f,back,.031,.022,red,Lacquer,20,10);
        curve(sc,seat+Z*(e*.033f),seat+v(-.20,-.084,.128*e),back+v(.279,.29,0),back,.03,.021,red,Lacquer,20,10);
        int start=sc->count;
        curve(sc,foot+Z*(.11f*e),foot+v(.18,-.34,.148*e),ahead+v(-.33,.037,-.013*e),ahead,.048,.025,red,Lacquer,26,13);
        curve(sc,foot+Z*(e*.153f),foot+v(.183,-.34,.185*e),ahead+v(-.33,.037,.008*e),ahead+Z*(e*.026f),.004,.005,cream,Leather,26,6);
        steer(sc,start,angle);
        F(k,2){
            int hubStart=sc->count;V p=k?ahead:back;
            rod(sc,p-Z*.024f,p+Z*.024f,.052f,red,Lacquer,16);
            rod(sc,p+Z*(e*.019f),p+Z*(e*.044f),.034f,gold,Bronze,6);
            rod(sc,p+Z*(e*.045f),p+Z*(e*.048f),.021f,chrome,Chromium,8);
            if(k)steer(sc,hubStart,angle);
        }
    }
    int barStart=sc->count;
    rod(sc,foot-Z*.124f,foot+Z*.124f,.048f,red,Lacquer,16);
    torus(sc,foot+Y*.038f,unit(head-foot),.066,.013,gold,Bronze,21,7);
    V stem=top+v(-.036,.147,0),bar=stem+v(.20,.058,0);
    rod(sc,top,stem,.039f,chrome,Chromium,14);
    rod(sc,stem,bar,.037f,chrome,Chromium,14);
    rod(sc,bar-Z*.077f,bar+Z*.077f,.061f,red,Lacquer,14);
    torus(sc,top,unit(head-foot),.064,.012,gold,Bronze,25,8);
    for(int e=-1;e<=1;e+=2){
        V grip=bar+v(-.072,.17,.399*e),end=grip+v(-.206,-.021,.064*e);
        curve(sc,bar,bar+v(.09,0,.20*e),grip+v(.18,.01,-.066*e),grip,.027,.027,chrome,Chromium,24,10);
        rod(sc,grip,end,.039f,hide,Leather,16);
        F(k,6)torus(sc,mix(grip,end,.07f+k*.17f),unit(grip-end),.038,.003,rgb(0xbb7841),Leather,18,6);
        rod(sc,end,end+unit(end-grip)*.015f,.041f,gold,Bronze,14);
        rod(sc,grip,grip+unit(grip-end)*.021f,.043f,gold,Bronze,14);
        curve(sc,grip+v(.04,-.02,-.01*e),grip+v(.13,-.17,0),end+v(.13,-.09,0),end+v(.032,-.085,0),.014,.009,chrome,Chromium,14,7);
        curve(sc,grip+v(.047,-.03,0),bar+v(.43,.04,.4*e),bar+v(.29,-.29,.08*e),foot+v(-.043,.076,.055*e),.006,.007,rubber,Tyre,28,6);
    }
    V bell=bar+v(.006,.088,.187);
    rod(sc,bell-Y*.055f,bell,.023f,chrome,Chromium,12);
    egg(sc,bell,(V){.071,.055,.071},gold,Bronze,14);
    torus(sc,bell-Y*.018f,Y,.069,.005,rubber,Tyre,28,6);
    egg(sc,bell+Y*.056f,(V){.018,.012,.018},chrome,Chromium,6);
    steer(sc,barStart,angle);
}
-(void)build:(Sculpture *)sc at:(float)t{
    float correction=.029f*S(cadence(t)-1.68f)+.103f*pulse(3.08f,3.33f,3.84f,4.53f,t)*S(7.29f*(t-3.044f));
    [self wheel:sc center:hub(-1) angle:-cadence(t)*1.5f];
    int start=sc->count;
    [self wheel:sc center:hub(1) angle:-cadence(t)*1.5f];
    steer(sc,start,correction);
    [self frame:sc steering:correction];[self drive:sc at:t];[self saddle:sc];
}
@end

#import "Bird.m"
#import "Coast.m"
#import "Print.m"

// One set of reusable scene, projection and frame buffers for any interval.
// The harbour and the incoming breaker borrow them after the rider pass.
static int strip(int w,int ht,int first,int n,int total){
    if(!n)return 0;
    const int W=w*2,H=ht*2;
    Buffer buf={W,H,malloc((size_t)W*H*sizeof(Pixel))};
    float *sm=malloc(sizeof(float)*SM*SM);
    u8 *rgbOut=malloc((size_t)w*ht*3);
    if(!buf.pix||!sm||!rgbOut){free(buf.pix);free(sm);free(rgbOut);return 1;}
    Sculpture *sc=[Sculpture new];
    Roadster *bike=[Roadster new];
    Gulliver *pelican=[Gulliver new];
    Coast *coast=[Coast new];
    int code=0;
    F(i,n){
        @autoreleasepool{
            float t=6.f*(i+first)/total;
            F(j,W*H)buf.pix[j]=(Pixel){1000,0};
            Lens cam=camera(t,W,H);
            [sc clear];[bike build:sc at:t];[pelican ride:sc at:t];
            balance(sc,t);
            [sc plot:buf lens:cam shadow:sm];
            [coast paint:buf lens:cam time:t depth:sm geometry:sc];
            resolve(buf,w,ht);
            printFrame((Buffer){w,ht,buf.pix},rgbOut);
            if(fwrite(rgbOut,3*w,ht,stdout)!=ht){code=1;break;}
        }
    }
    free(buf.pix);free(sm);free(rgbOut);
    return code;
}
int main(int argc,char **argv){
    if(argc!=7||atoi(argv[1])!=6)return 2;
    int w=atoi(argv[2]),height=atoi(argv[3]),first=atoi(argv[4]),n=atoi(argv[5]),all=atoi(argv[6]);
    if(w<1||height<1||first<0||n<0||all<=0||n>all-first)return 2;
    lightSetup();
    @autoreleasepool{return strip(w,height,first,n,all);}
}
