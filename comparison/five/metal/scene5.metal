// run wall W H
// run pattern 256 127
// run drape 256 126
// run figure W H
// run petals 222 1
// run garden W H
// scratch 1600000
//
// The dancer turns about the ball of her left foot. Positive z points to the lens.
#define V(x,y) float2(x,y)
#define C(x,y,z) float3(x,y,z)
#define LENS 2.088f
#define EYE .932f
#define ZCAM 5.8f
#define HORIZON -.045f
constant float3 CAMERA=C(0.f,EYE,ZCAM);
constant float3 PEARL=C(1.05f,.842f,.518f);
constant float3 GOLD=C(1.26f,.727f,.192f);
constant float3 RUBY=C(.611f,.018f,.064f);
constant float3 BROWN=C(.114f,.036f,.042f);
constant float3 INK=C(.033f,.011f,.021f);
constant float3 STONE=C(.956f,.748f,.507f);
constant float3 BLUE=C(.048f,.275f,.338f);
constant float3 SKY=C(.664f,.937f,1.117f);
constant float3 SKIN=C(.728f,.344f,.196f);
constant float3 SUN=C(-.694f,.63f,.348f);
inline float3 turn(float3 p,float a){float2 q=rot(p.xz,-a);return C(q.x,p.y,q.y);}
inline float2 project(float3 p){return V(0.f,HORIZON)+V(p.x,EYE-p.y)*LENS/(ZCAM-p.z);}
inline float3 rayOf(float2 p){return C(p.x,HORIZON-p.y,-LENS)/LENS;}
inline float wrap(float x,float u){return (fract(x/u+.5f)-.5f)*u;}
inline float ink(float d,float px){return E(.62f*px,-.62f*px,d);}
inline float3 tint(float3 base,float3 add,float d,float px){return mix(base,add,ink(d,px));}
struct Dance{float t,spin,flare,twist,reach,open,tilt,front;float3 shift;};
Dance pose(float t){
    float u=clamp(t-1.5f,0.f,3.f);
    float q=.335f;
    float distance=(SQ(u)-SQ(max(0.f,u-q))-SQ(max(0.f,u-3.f+q)))/(2.f*q*(3.f-q));
    float a=4.f*PI*distance;
    float speed=E(1.5f,1.93f,t)*E(4.5f,4.08f,t);
    float f=E(1.49f,2.29f,t)*E(5.639f,4.227f,t);
    f*=.957f+.043f*cos(a*1.51f+.44f);
    f+=.043f*gauss((t-5.661f)*7.2f);
    float twist=.13f*sin(a+.387f)*speed+.195f*sin(4.7f*t)*E(1.64f,.0f,t)-.083f*E(4.7f,5.55f,t);
    float raise=E(.12f,1.41f,t);
    float open=E(4.54f,5.78f,t);
    float tilt=.036f*sin(3.59f*t)-.08f*(1.f-raise)+.036f*open;
    float3 shift=turn(C(.024f+.009f*speed,.006f*raise+.015f*speed-.014f*open,.0f),a);
    return {t,a,f,twist,raise,open,tilt,speed,shift};
}
float3 torso(Dance m,float3 p){
    float a=m.spin+m.twist;
    float2 u=rot(V(p.x,p.y-1.017f),m.tilt);
    return m.shift+turn(C(u.x,u.y+1.017f,p.z),a);
}
struct Vertex{float4 at;float4 N;float4 uv;};
struct Cloth{float3 p;float m;};
// Tier 0 is the satin underskirt. Each of the six shorter skirts overlaps the next.
Cloth fabric(Dance m,int group,float a,float v){
    float t=m.t;
    if(group==7){
        float h=1.017f+.379f*v;
        float edge=.029f*cos(a*2.f+.19f)-.036f*gauss(abs(sin(a))*5.68f);
        h+=v*v*v*edge;
        float rx=.134f-.019f*gauss((v-.203f)*6.14f)+.045f*E(.27f,.824f,v);
        float rz=.097f-.014f*gauss((v-.16f)*5.34f)+.039f*gauss((v-.74f)*5.61f);
        float bust=.018f*gauss((abs(sin(a))-.39f)*5.6f)*gauss((v-.743f)*5.31f)*E(.08f,.49f,cos(a));
        float3 p=torso(m,C(rx*sin(a),h,rz*cos(a)+bust));
        return {p,7.f};
    }
    float f=m.flare;
    float s=group==0?v:(float(group-1)+v*1.227f)/6.219f;
    float lower=group==0?.0f:v;
    float sweep=m.spin+a-.86f*f*s-.116f*f*sin(3.2f*t+2.7f*s);
    float swing=E(4.29f,4.61f,t)*exp(-2.24f*max(.0f,t-4.61f));
    sweep+=.48f*swing*s*sin((t-4.35f)*5.9f);
    float fold=sin(14.f*a+3.1f*s-.87f*t)+.41f*sin(23.f*a+5.f*s+1.09f*t);
    float lace=sin(24.f*a+3.f*s+1.1f*sin(a*5.f)-.66f*t);
    float slow=sin(5.f*a-1.76f*t+s*2.11f)+.38f*cos(8.f*a-2.31f*t);
    float bell=.213f+.905f*f+.22f*s;
    float r=.131f+.927f*s*sin(bell)+.032f*sin(PI*s);
    float h=1.033f-.946f*s*cos(bell-.092f*s);
    r+=s*(.024f*fold+.024f*slow)+.019f*s*s*swing*cos(6.f*a-3.1f*t);
    h+=s*(.017f*fold+.071f*f*slow+.012f*sin(9.f*a-3.8f*t));
    float frill=(.022f+.049f*lower+.021f*lace*lower)*(.66f+.49f*s);
    if(group>0){
        r+=frill*cos(bell);
        h+=frill*sin(bell)+(.013f*lace+.009f*fold)*lower*lower;
    }
    float3 p=m.shift+C(sin(sweep)*r,h,cos(sweep)*r);
    p.x+=.046f*s*sin(3.91f*t-2.43f*s)*(.241f+f);
    return {p,float(group)};
}
kernel void pattern(ARGS){
    Dance m=pose(s.t);
    int u=ij.x,y=ij.y,g=y/16;
    float v=(y-g*16)/float(g==7?14:15);
    float a=u*TAU/256.f;
    Cloth pt=fabric(m,g,a,v);
    float3 T=fabric(m,g,a+.004f,v).p-fabric(m,g,a-.004f,v).p;
    float3 Bn=fabric(m,g,a,v+.006f).p-fabric(m,g,a,v-.006f).p;
    float3 normal=normalize(cross(T,Bn))*(g==7?1.f:-1.f);
    device Vertex *verts=(device Vertex *)D;
    verts[256*y+u]={float4(pt.p,pt.m),float4(normal,v),float4(a,v,project(pt.p))};
}
inline uint3 corners(uint tri){
    int q=int(tri>>1),u=q%256,y=q/256;
    int v=y*256+(u+1)%256;
    return (tri&1)?uint3(q+256,v,v+256):uint3(q,v,q+256);
}
inline float3 barycentric(float2 p,float2 a,float2 b,float2 c){
    float2 u=b-a,v=c-a,k=p-a;
    float det=u.x*v.y-u.y*v.x;
    float r=(k.x*v.y-k.y*v.x)/det;
    float s=(u.x*k.y-u.y*k.x)/det;
    return C(1.f-r-s,r,s);
}
constant float2 JITTER[4]={V(.375f,.125f),V(.875f,.375f),V(.125f,.625f),V(.625f,.875f)};
kernel void drape(ARGS){
    if(ij.y%16==15)return;
    device Vertex *verts=(device Vertex*)D;
    device atomic_uint *depth=(device atomic_uint *)B;
    for(uint k=0;k<2;k++){
        uint id=2*(ij.x+256*ij.y)+k;
        uint3 ix=corners(id);
        Vertex a=verts[ix.x],b=verts[ix.y],c=verts[ix.z];
        float2 origin=.5f*V(s.w,s.h);
        float2 p=a.uv.zw*s.h+origin,q=b.uv.zw*s.h+origin,r=c.uv.zw*s.h+origin;
        int2 lo=max(int2(floor(min(p,min(q,r)))),int2(0));
        int2 hi=min(int2(ceil(max(p,max(q,r)))),int2(s.w,s.h));
        if(abs(dot(q-p,perp(r-p)))<1.e-7f)continue;
        for(int y=lo.y;y<hi.y;y++)for(int x=lo.x;x<hi.x;x++){
            int pixel=4*(y*s.w+x);
            for(int j=0;j<4;j++){
                float3 t=barycentric(V(x,y)+JITTER[j],p,q,r);
                if(min3(t.x,t.y,t.z)<-.000001f)continue;
                float z=dot(t,C(a.at.z,b.at.z,c.at.z));
                uint key=(uint(clamp((z+2.f)*15200.f,1.f,65532.f))<<16u)|id;
                atomic_fetch_max_explicit(depth+pixel+j,key,memory_order_relaxed);
            }
        }
    }
}
struct Sample{float z;float3 col;};
inline void surface(thread Sample& s,float z,float3 color){if(z>s.z){s.z=z;s.col=color;}}
float3 lit(float3 color,float3 n,float gloss){
    float sun=dot(n,SUN);
    float fres=pow(1.f-saturate(n.z),2.85f);
    float spec=pow(saturate(dot(n,normalize(SUN+C(0.f,0.f,1.f)))),23.f);
    float3 c=color*(C(.452f,.376f,.414f)+C(.83f,.876f,.733f)*saturate(sun*.79f+.25f));
    return c+.29f*gloss*spec*PEARL+fres*(color*.14f+C(.048f,.024f,.017f));
}
struct Sphere{float3 local,n;float z;bool on;};
Sphere egg(float3 ray,float3 center,float3 r,float a){
    float3 o=turn(CAMERA-center,-a)/r;
    float3 d=turn(ray,-a)/r;
    float A=dot(d,d),B=dot(o,d),C0=dot(o,o)-1.f;
    float disc=B*B-A*C0;
    if(disc<.0f)return {float3(0.f),float3(0.f),-9.f,false};
    float u=(-B-sqrt(max(0.f,disc)))/A;
    float3 pt=o+d*u;
    return {pt,turn(normalize(pt/r),a),ZCAM-u,true};
}
void bead(thread Sample& h,float3 ray,float3 at,float3 radius,float angle,float3 dye,float gloss=.21f){
    Sphere v=egg(ray,at,radius,angle);
    if(v.on)surface(h,v.z,lit(dye,v.n,gloss));
}
// Tapered links with spherical caps, intersected in world coordinates.
void link(thread Sample& h,float3 ray,float3 a,float3 b,float r0,float r1,float3 dye,float gloss=.19f){
    float3 u=b-a;
    float l=max(length(u),.00001f);u/=l;
    float3 w=CAMERA-a;
    float wv=dot(w,u),rv=dot(ray,u);
    float3 dp=ray-rv*u,op=w-wv*u;
    float f=(r1-r0)/l,r=r0+wv*f;
    float qa=dot(dp,dp)-rv*rv*f*f;
    float qb=dot(dp,op)-rv*f*r;
    float qc=dot(op,op)-r*r;
    float det=qb*qb-qa*qc;
    float t=det>=0.f?(-qb-sqrt(max(.0f,det)))/qa:1.e6f;
    float x=wv+t*rv;
    if(t<.0f||t>99.f||x<.0f||x>l){
        float3 p=dot(w,ray)/dot(ray,ray)*ray;
        bool end=dot(w-p,u)>.5f*l;
        float3 c=end?b:a;
        float radius=end?r1:r0;
        bead(h,ray,c,float3(radius),.0f,dye,gloss);
        return;
    }
    float3 n=normalize((w+t*ray-x*u)-(r0+f*x)*u*f);
    float soften=E(.16f,.0f,min(x,l-x)/l);
    n=normalize(n+f*u*soften);
    surface(h,ZCAM-t,lit(dye,n,gloss));
}
float3 facePaint(float3 q,float3 n,float t){
    float2 p=q.xy;
    float x=abs(p.x),y=p.y;
    float2 z=V(x,y);
    float hairline=.688f-.439f*pow(x,2.f)+.13f*sin(p.x*3.71f);
    float3 c=SKIN*(1.044f+.114f*y);
    c=mix(c,C(.767f,.178f,.124f),.52f*exp(-sq((z-V(.53f,-.136f))*V(3.84f,6.16f))));
    float2 e=z-V(.397f,.054f);
    e.y-=.083f*e.x;
    float lid=.011f+.041f*(1.f-SQ(e.x/.214f));
    float brow=.242f-.084f*SQ((x-.398f)/.26f)+.129f*(x-.39f);
    float eye=max(abs(e.x)-.222f,abs(e.y)-lid);
    c=tint(c,C(.972f,.785f,.621f),eye,.024f);
    c=tint(c,INK,max(eye,length(e)-.073f),.017f);
    c=tint(c,PEARL,length(e-V(-.03f,.019f))-.015f,.013f);
    c=tint(c,INK,max(abs(e.x)-.25f,abs(e.y-lid)-.018f),.031f);
    c=tint(c,C(.146f,.039f,.029f),max(abs(y-brow)-.026f,abs(x-.403f)-.236f),.034f);
    c=mix(c,BROWN,.62f*exp(-sq((p-V(.047f,-.177f))*V(8.f,13.f))));
    c+=PEARL*.166f*exp(-sq((p-V(-.038f,-.073f))*V(13.f,4.19f)));
    float lipY=y+.399f-.067f*SQ(x/.243f);
    float lipstick=abs(lipY)-.069f*(1.f-SQ(x/.257f))+.022f*gauss(x*21.f);
    c=tint(c,C(.708f,.025f,.062f),lipstick,.026f);
    c=tint(c,BROWN,max(abs(lipY)-.008f,x-.21f),.016f);
    float dark=max(y-hairline,.344f-q.z);
    float sheen=.816f+.26f*sin(45.f*(p.x-.243f*y)+.2f*sin(t));
    float3 hair=C(.106f,.035f,.021f)*sheen;
    c=mix(c,hair,E(-.039f,.012f,dark));
    return lit(c,n,dark>0.f?.314f:.125f);
}
void portrait(thread Sample& h,float3 ray,Dance m){
    float a=m.spin+m.twist-.49f*sin(m.spin)*m.front-.102f*(1.f-m.open);
    float3 base=torso(m,C(0.f,1.595f,.01f));
    Sphere head=egg(ray,base,C(.092f,.123f,.103f),a);
    if(head.on)surface(h,head.z,facePaint(head.local,head.n,m.t));
    float3 hair=C(.083f,.024f,.014f);
    bead(h,ray,base+turn(C(.0f,.034f,-.037f),a),C(.096f,.106f,.096f),a,hair,.29f);
    bead(h,ray,base+turn(C(.0f,.071f,-.131f),a),C(.068f,.071f,.081f),a,hair,.34f);
    bead(h,ray,base+turn(C(-.008f,-.014f,.097f),a),C(.011f,.017f,.013f),a,SKIN,.1f);
    for(int i=-1;i<=1;i+=2){
        float3 ear=base+turn(C(.09f*i,-.008f,.0f),a);
        bead(h,ray,ear,C(.012f,.022f,.014f),a,SKIN);
        float3 pin=ear+turn(C(.012f*i,-.02f,.011f),a);
        float3 gem=pin+turn(C(.012f*i,-.048f,.012f*sin(6.f*m.t)),a);
        link(h,ray,pin,gem,.0031f,.004f,GOLD,.83f);
        bead(h,ray,gem,C(.011f,.019f,.014f),a,PEARL,.77f);
    }
    float3 rose=base+turn(C(.087f,.079f,-.016f),a);
    for(int i=0;i<7;i++){
        float angle=i*TAU/7.f;
        float3 u=turn(C(.009f,.025f*cos(angle),.025f*sin(angle)),a);
        bead(h,ray,rose+u,float3(.021f),a,RUBY*(1.12f+.32f*sin(7.1f*i)),.063f);
    }
    bead(h,ray,rose+turn(C(.028f,.0f,.0f),a),float3(.015f),a,GOLD,.46f);
}
float3 armDir(float side,float theta,float forward){
    return C(side*cos(theta)*cos(forward),sin(theta)*cos(forward),sin(forward));
}
void arms(thread Sample& h,float3 ray,Dance m,float side){
    float t=m.t;
    float lift=m.reach, finish=m.open;
    float dance=.5f+.5f*sin(3.47f*t+.9f);
    float high=side>0.f?.917f+.143f*dance:.152f+.586f*dance;
    float reach=side>0.f?1.883f+.123f*dance:.32f+1.017f*dance;
    float u=mix(-1.208f,high,lift);
    float fore=mix(-.971f,reach,lift);
    u=mix(u,side>0.f?.072f:-.085f,finish);
    fore=mix(fore,side>0.f?.239f:.239f,finish);
    float shoulder=.029f*sin(t*4.f)*m.front;
    float yaw=.12f+.21f*m.front+.084f*sin(3.74f*t+side);
    float3 root=C(.155f*side,1.386f+shoulder*side,.0f);
    float3 elbow=root+.278f*armDir(side,u,yaw);
    float3 wrist=elbow+.261f*armDir(side,fore,.073f+.197f*m.front);
    float bloom=E(5.025f,5.851f,t);
    float hand=mix(fore+.41f*sin(3.71f*t+.663f*side),-.37f+.99f*bloom,finish);
    float3 palm=wrist+.079f*armDir(side,hand,.152f);
    float3 A=torso(m,root),B=torso(m,elbow),W=torso(m,wrist),P=torso(m,palm);
    link(h,ray,A,B,.052f,.032f,SKIN);
    link(h,ray,B,mix(B,W,.38f),.033f,.035f,SKIN);
    link(h,ray,mix(B,W,.38f),W,.035f,.021f,SKIN);
    link(h,ray,W,P,.021f,.026f,SKIN);
    for(int i=0;i<3;i++){
        float x=.817f+.061f*i;
        link(h,ray,mix(B,W,x),mix(B,W,x+.024f),.028f,.028f,GOLD,.97f);
    }
    float3 tangent=C(-side*sin(hand),cos(hand),.0f);
    float open=.689f-.56f*E(4.38f,5.13f,t)+1.42f*bloom;
    for(int i=0;i<5;i++){
        float k=float(i)-1.9f;
        float length=i==4?.057f:.083f-.0074f*abs(k);
        float3 origin=palm+tangent*.011f*k;
        if(i==4)origin=mix(palm,wrist,.37f)+tangent*.018f;
        float3 tip=origin+armDir(side,hand+open*k*(i==4?.346f:.129f),.084f-.094f*k)*length;
        float3 mid=mix(origin,tip,.54f)+tangent*(.006f+.014f*E(.36f,.0f,open));
        link(h,ray,torso(m,origin),torso(m,mid),.0074f,.0062f,SKIN);
        link(h,ray,torso(m,mid),torso(m,tip),.0062f,.004f,SKIN);
    }
}
void feet(thread Sample& hit,float3 ray,Dance m,float side){
    bool planted=side<0.f;
    float lift=E(.91f,1.61f,m.t)*E(5.16f,4.51f,m.t);
    float3 hip=C(.071f*side,.947f,.0f)+turn(m.shift,-m.spin);
    float3 toe=planted?C(0.f,.018f,.0f):mix(C(.264f,.018f,.053f),C(.137f,.184f,-.11f),lift);
    float3 ankle=toe+C(-.014f,.075f+.052f*lift,-.103f+.064f*lift);
    float3 knee=mix(hip,ankle,.485f)+C(side*.048f*lift,0.f,.091f+.101f*lift*float(!planted));
    float3 heel=toe+C(-.018f,.032f+.078f*lift,-.135f+.056f*lift);
    toe=turn(toe,m.spin);ankle=turn(ankle,m.spin);
    hip=turn(hip,m.spin);knee=turn(knee,m.spin);heel=turn(heel,m.spin);
    link(hit,ray,hip,knee,.079f,.049f,SKIN);
    float3 calf=mix(knee,ankle,.343f)+turn(C(.0f,.0f,-.016f),m.spin);
    link(hit,ray,knee,calf,.049f,.052f,SKIN);
    link(hit,ray,calf,ankle,.052f,.025f,SKIN);
    link(hit,ray,ankle,heel,.026f,.029f,SKIN);
    float3 walk=toe+C(.0f,.011f,.0f);
    link(hit,ray,heel,walk,.022f,.031f,C(.341f,.009f,.028f));
    link(hit,ray,mix(heel,walk,.16f),mix(heel,walk,.88f),.024f,.029f,RUBY*.84f,.47f);
    link(hit,ray,mix(ankle,calf,.0f),mix(ankle,calf,.047f),.028f,.028f,GOLD,.82f);
    link(hit,ray,ankle,mix(walk,heel,.28f),.011f,.015f,GOLD*.69f,.51f);
    bead(hit,ray,walk,C(.036f,.031f,.052f),m.spin,RUBY*.72f,.39f);
}
float3 clothLight(float3 n,float g,float v,float a,float3 at,Dance m){
    float side=n.z;
    if(side<.0f)n=-n;
    float light=dot(SUN,n);
    float grain=cos(a*113.f+sin(5.f*a));
    float3 dye=C(.712f,.011f,.041f)*(.973f+.073f*grain);
    float gloss=.187f;
    if(g<.5f)dye=C(.353f,.014f,.038f);
    if(g>.5f&&g<6.5f){
        dye*=.55f+.47f*E(.071f,.544f,v);
        dye+=C(.093f,.018f,.027f)*gauss((v-.846f)*9.f);
        dye+=C(.133f,.079f,.033f)*gauss((v-.681f-.061f*cos(51.f*a))/.023f);
        float trim=max(E(.856f,.888f,v)*E(.928f,.903f,v),E(.938f,.957f,v));
        trim=max(trim,E(.92f,.978f,cos(97.f*a))*gauss((v-.807f)*38.f));
        dye=mix(dye,GOLD*(.971f+.111f*cos(97.f*a)),trim);
        gloss+=.52f*trim;
    }
    if(g>6.5f){
        float seam=E(.97f,.992f,cos(11.f*a+1.37f*v));
        dye*=1.f-.334f*seam;
        float trim=max(E(.926f,.973f,v),E(.256f,.237f,v));
        float gold=max(E(.04f,.0f,abs(v-.055f)),E(.032f,.0f,abs(v-.226f)));
        float medallion=E(.88f,.975f,cos(31.f*a))*gauss((v-.137f)*21.f);
        dye=mix(dye,C(.268f,.011f,.032f),trim);
        dye=mix(dye,GOLD,max(gold,medallion));
        dye=mix(dye,GOLD,E(.964f,.984f,v));
    }
    float3 c=lit(dye,n,gloss);
    c+=C(.241f,.016f,.014f)*pow(1.f-abs(side),3.11f);
    c*=.77f+.25f*E(.11f,.69f,at.y);
    if(g<.5f&&at.y>.38f)c*=.662f;
    return c;
}
float3 fabricPixel(uint key,device Vertex* vertices,float2 p,Sample h,Dance m){
    if(key==0)return h.col;
    float z=(key>>16u)/15200.f-2.f;
    if(z<h.z)return h.col;
    uint3 ids=corners(key&65535u);
    Vertex a=vertices[ids.x],b=vertices[ids.y],c=vertices[ids.z];
    float3 w=barycentric(p,a.uv.zw,b.uv.zw,c.uv.zw);
    float4 normal=w.x*a.N+w.y*b.N+w.z*c.N;
    float3 point=w.x*a.at.xyz+w.y*b.at.xyz+w.z*c.at.xyz;
    float aa=a.uv.x;
    float angle=aa+w.y*(b.uv.x-aa<-3.f?b.uv.x-aa+TAU:b.uv.x-aa)+w.z*(c.uv.x-aa<-3.f?c.uv.x-aa+TAU:c.uv.x-aa);
    return clothLight(normalize(normal.xyz),a.at.w,normal.w,angle,point,m);
}
Sample dancer(float2 p,Dance m,float3 bg){
    float3 ray=rayOf(p);

    Sample h={-8.f,bg};
    if(abs(p.x)<.45f&&p.y<.349f){
        if(p.y>-.107f&&abs(p.x)<.199f){
            feet(h,ray,m,-1.f);feet(h,ray,m,1.f);
        }
        if(p.y<.123f){
            if(abs(p.x)<.154f){
                float3 sternum=torso(m,C(.0f,1.329f,.0f));
                bead(h,ray,sternum,C(.168f,.12f,.093f),m.spin+m.twist,SKIN,.08f);
                link(h,ray,torso(m,C(-.152f,1.381f,.0f)),torso(m,C(.152f,1.381f,.0f)),.054f,.054f,SKIN);
                link(h,ray,torso(m,C(0.f,1.39f,0.f)),torso(m,C(0.f,1.522f,.0f)),.062f,.042f,SKIN);
                if(p.y<-.176f)portrait(h,ray,m);
                if(p.y<-.146f&&p.y>-.248f){
                    float3 last=torso(m,C(-.068f,1.456f,.031f));
                    for(int j=1;j<=8;j++){
                        float x=float(j)/4.f-1.f;
                        float3 now=torso(m,C(.068f*x,1.408f+.048f*x*x,.079f-.048f*x*x));
                        link(h,ray,last,now,.0027f,.0027f,GOLD,.8f);
                        last=now;
                    }
                    bead(h,ray,torso(m,C(0.f,1.394f,.092f)),C(.009f,.019f,.009f),m.spin,PEARL,.94f);
                }
            }
            arms(h,ray,m,-1.f);arms(h,ray,m,1.f);
        }
    }
    return h;
}
kernel void figure(ARGS){
    float2 p=pos(ij,s);
    int i=ij.y*s.w+ij.x;
    Dance m=pose(s.t);
    float3 col=0.f;
    float z=-8.f;
    uint4 indices=((device uint4*)B)[i];
    for(int j=0;j<4;j++){
        float2 subpixel=p+(JITTER[j]-.5f)/s.h;
        Sample h=dancer(subpixel,m,A[i].rgb);
        col+=fabricPixel(indices[j],(device Vertex*)D,subpixel,h,m)*.25f;
        z=max(z,max(h.z,float(indices[j]>>16)/15200.f-2.f));
    }
    A[i]=float4(col,z);B[i]=0.f;
}
float shadeStone(float2 p,float t){
    float2 k=V(p.x+.041f*sin(t*1.821f+p.y),p.y+.036f*cos(t*1.42f+p.x));
    float n=fb(k*2.42f);
    return .71f+.29f*E(.333f,.509f,n)+.034f*noise(p*73.f);
}
float3 enamel(float2 p,float aa){
    float2 id=floor(p);
    float2 q=fract(p)-.5f;
    float3 turquoise=C(.031f,.418f,.434f);
    float3 dye=mix(C(.071f,.166f,.272f),BLUE,.383f+.47f*hash(id));
    float a=atan2(q.y,q.x);
    float d=length(q);
    float ray=.339f+.085f*cos(8.f*a);
    dye=tint(dye,turquoise,d-ray,aa);
    dye=tint(dye,STONE,abs(d-ray)-.029f,aa);
    dye=tint(dye,PEARL,abs(d-.139f)-.036f,aa);
    dye=tint(dye,BLUE*.71f,d-.091f,aa);
    dye=tint(dye,STONE,.466f-max(abs(q.x),abs(q.y)),aa);
    return dye;
}
float3 column(float2 p,float width,float aa,float t,float shade){
    float z=p.x/width;
    float3 c=STONE*(.81f+.093f*sin(p.y*4.f));
    float x=abs(p.x);
    if(p.y<.419f||p.y>1.693f){
        float h=p.y<.419f?p.y:1.954f-p.y;
        c=STONE*(.84f+.073f*cos(70.f*h));
        c=tint(c,C(.462f,.19f,.095f),abs(h-.098f)-.029f,aa);
        c=tint(c,PEARL,abs(h-.158f)-.017f,aa);
        c=tint(c,GOLD*.694f,abs(h-.304f)-.03f,aa);
        c=tint(c,C(.719f,.473f,.301f),abs(h-.37f)-.018f,aa);
        if(p.y>1.693f){
            float motif=cos(46.f*p.x+1.78f*sin(28.f*p.y));
            c*=.874f+.143f*motif;
        }
    }else{
        c*=.856f+.105f*cos(16.f*asin(clamp(z,-1.f,1.f)));
        c*=1.f-.19f*E(1.39f,1.78f,p.y);
    }
    return c*shade*(.767f-.29f*z+.089f*sqrt(max(0.f,1.f-z*z)));
}
struct Arch{float3 c;float mask;};
Arch arcade(float2 p,float aa,float t,float shade){
    float repeat=3.33f;
    float2 q=V(wrap(p.x,repeat),p.y-1.902f);
    float archID=floor(p.x/repeat+.5f);
    float3 cream=C(1.024f,.842f,.585f);
    float3 clay=C(.658f,.235f,.126f);
    float3 c=cream;
    float visible=0.f;
    float radius=1.483f;
    float wall=shade*shadeStone(p,t);
    float k=length(q);
    if(q.y>=.0f){
        float a=atan2(q.y,q.x);
        float stripe=a*21.f/PI;
        float block=floor(stripe);
        float seam=abs(fract(stripe)-.5f);
        c=cream*(.9f+.021f*sin(23.f*p.y)+.042f*noise(p*13.f));
        float star=length(q)-1.553f;
        float3 brick=mix(clay,cream,fmod(block,2.f));
        brick*=.884f+.133f*hash(V(archID,block));
        brick=tint(brick,STONE*.618f,.473f-seam,aa*3.2f);
        c=tint(c,brick,k-1.745f,aa);
        c=tint(c,C(.486f,.217f,.112f),abs(k-1.755f)-.024f,aa);
        c=tint(c,PEARL,abs(k-1.805f)-.025f,aa);
        c=tint(c,BROWN,abs(k-1.46f)-.035f,aa);
        c=tint(c,C(.585f,.289f,.152f),abs(k-1.418f)-.04f,aa);
        c=tint(c,C(.328f,.176f,.115f),k-1.388f,aa);
        c*=.73f+.262f*E(1.38f,1.573f,k);
        float2 filigree=V(wrap(p.x,.30f),wrap(p.y,.31f));
        if(k>1.84f)c*=.872f+.129f*E(.056f,.118f,length(filigree));
        visible=E(1.318f-aa,1.318f+aa,k);
        c*=wall;
    }else{
        float colX=wrap(p.x+repeat*.5f,repeat);
        float wide=.132f+.133f*E(1.64f,1.876f,p.y)+.085f*E(.432f,.171f,p.y);
        float d=abs(colX)-wide;
        c=column(V(colX,p.y),wide,aa,t,wall);
        visible=ink(d,aa);
    }
    if(p.y>3.601f){
        c=tint(c,clay,abs(p.y-3.689f)-.042f,aa);
        c=tint(c,STONE*.62f,abs(p.y-3.799f)-.041f,aa);
        if(p.y>3.877f)c=enamel(p*V(4.9f,4.9f),aa*4.9f);
    }
    return {c,visible};
}
float3 gardens(float3 ray,float h,float t,float px,bool mirrored){
    float3 bg=mix(C(.368f,.817f,1.039f),C(1.221f,.961f,.671f),E(.199f,-.035f,ray.y));
    float2 q=ray.xy*25.f+V(.0f,h);
    float2 tree=V(wrap(q.x-1.63f,3.3f),q.y-1.28f);
    float leafy=fb(q*3.86f+V(.071f*t,.0f));
    float trunk=length(tree*V(1.f,.329f))-.455f-.249f*leafy;
    bg=tint(bg,mix(C(.045f,.211f,.141f),C(.361f,.564f,.234f),leafy),trunk,.101f);
    float3 wall=C(.617f,.394f,.252f)*(.86f+.143f*leafy);
    if(q.y<.819f)bg=wall;
    for(int i=0;i<3;i++){
        float distance=21.46f-4.03f*i;
        float2 p=ray.xy*distance+V(.0f,h);
        float aa=px*distance/LENS;
        Arch a=arcade(p,aa,t,.49f+.237f*i);
        if(i<2){
            a.c=mix(a.c,SKY,.31f-.11f*i);
            if(abs(p.x)<1.69f)a.mask*=.0f;
        }
        if(p.y>.0f)bg=mix(bg,a.c,a.mask);
        if(i==2&&p.y<.29f&&p.y>.0f)bg=enamel(p*V(3.45f,3.45f),aa*3.45f)*.711f;
    }
    if(abs(ray.x)*13.4f>2.91f){
        float z=13.7f;
        float2 sidewall=V(z*abs(ray.x),h+ray.y*z);
        float value=fb(sidewall*3.1f);
        bg=mix(C(.251f,.147f,.103f),C(.846f,.541f,.318f),value);
        bg*=.48f+.437f*E(4.f,1.f,sidewall.y);
        if(sidewall.y<1.071f)bg=enamel(sidewall*2.9f,px*z/LENS*2.9f)*.52f;
        float2 edge=V(wrap(sidewall.x-3.874f,2.16f),sidewall.y-1.24f);
        float arc=max(length(V(edge.x,max(edge.y-.478f,0.f)))-.534f,-edge.y-1.158f);
        bg=tint(bg,C(.149f,.083f,.054f),arc,px*z);
    }
    for(int j=0;j<2;j++){
        float side=sign(ray.x);
        float distance=(5.82f-2.91f*j)/max(.0001f,abs(ray.x));
        if(distance<13.4f){
            float2 p=V(distance-8.192f,h+distance*ray.y);
            float aa=px*distance/LENS;
            float shade=side>0.f?.934f:.646f;
            if(p.y>.0f){
                if(j==0){
                    bg=mix(C(.342f,.147f,.084f),C(.845f,.579f,.336f),.5f+.43f*fb(p*1.5f));
                    if(p.y<1.183f)bg=enamel(p*4.37f,aa*4.37f)*.61f;
                }
                Arch a=arcade(p,aa,t,shade*(.65f+.41f*j));
                bg=mix(bg,a.c,a.mask);
            }
        }
    }
    float d=8.856f;
    float2 v=V(abs(ray.x)*d,h+d*ray.y);
    float2 pot=v-V(2.423f,.318f);
    float aa=px*d/LENS;
    float terracotta=max(abs(pot.x)-(.259f+.217f*pot.y),abs(pot.y)-.306f);
    bg=tint(bg,C(.548f,.176f,.089f)*(.93f+.339f*cos(6.9f*pot.x+.515f)),terracotta,aa);
    bg=tint(bg,STONE*.931f,rect(pot-V(.0f,.226f),V(.359f,.039f)),aa);
    bg=tint(bg,BLUE*.736f,rect(pot-V(.0f,.108f),V(.288f,.031f)),aa);
    float2 bed=v-V(2.433f,.987f);
    if(length(bed)<.785f){
        float2 g=bed*V(14.6f,18.9f)+V(.127f*sin(t*2.16f+bed.y*3.81f),.01f*t);
        float foliage=fb(g);
        float3 leaf=mix(C(.033f,.126f,.086f),C(.343f,.526f,.174f),E(.29f,.711f,foliage));
        float edge=length(bed)-.421f-.244f*(foliage-.214f);
        bg=tint(bg,leaf,edge,aa);
        if(edge<.024f){
            float2 roseCell=g*.484f;
            float2 petal=fract(roseCell)-.5f;
            float bloom=hash(floor(roseCell));
            float lip=.189f+.029f*cos(4.9f*atan2(petal.y,petal.x));
            if(bloom>.719f)bg=tint(bg,C(.899f,.096f,.174f)*(.688f+foliage),length(petal)-lip,aa*3.f);
        }
    }
    float2 overhead=V(ray.x,ray.y)*9.31f;
    float clutter=fb(overhead*5.87f+.077f*V(sin(t*1.99f),cos(t*2.16f)));
    float cover=abs(overhead.x)+1.25f*overhead.y+2.4f*clutter-6.883f;
    if(cover>-.13f){
        float3 verdure=mix(C(.029f,.098f,.06f),C(.387f,.546f,.193f),E(.42f,.721f,clutter));
        bg=mix(bg,verdure,E(-.12f,.12f,cover));
    }
    float angle=abs(ray.x+.142f)+abs(ray.y-.217f);
    bg+=PEARL*.298f*exp(-angle*3.71f);
    return bg;
}
float rings(float2 p,float t){
    float wave=0.f;
    for(int i=0;i<6;i++){
        float when=i==0?.09f:i==1?1.301f:i==2?1.85f:i==3?2.945f:i==4?4.471f:5.161f;
        float2 point=i==5?V(.264f,.052f):V(.0f,.0f);
        float age=t-when;
        float radius=length(p-point);
        float x=radius-1.14f*age;
        wave+=E(.0f,.137f,age)*E(2.41f,.0f,age)*gauss(x*3.49f)*sin(36.f*x);
    }
    return wave;
}
float2 ripple(float2 p,float t){
    float r=rings(p,t);
    float w=fb(p*V(6.67f,12.41f)+V(.61f*t,.39f*t));
    return .019f*r*normalize(p+V(.0f,.00001f))+.013f*V(w-.5f,(noise(p*V(13.f,3.9f)-t)-.5f)*.48f);
}
float3 pavement(float2 p,float aa,float t){
    float2 q=rot(p,.785398f);
    float2 tile=fract(q/.672f+.5f)-.5f;
    float2 id=floor(q/.672f+.5f);
    float rough=fb(q*4.36f)+.167f*noise(q*62.f);
    float3 c=mix(C(.778f,.609f,.491f),C(.979f,.816f,.621f),.622f*rough+.251f*hash(id));
    float boundary=max(abs(tile.x),abs(tile.y));
    c=tint(c,C(.581f,.433f,.312f),abs(boundary-.49f)-.008f,aa);
    c=tint(c,C(.509f,.325f,.241f),abs(boundary-.437f)-.008f,aa);
    float2 corner=abs(tile)-.5f;
    c=tint(c,BLUE*.57f,abs(corner.x)+abs(corner.y)-.137f,aa);
    c=tint(c,PEARL,length(corner)-.044f,aa);
    float medallion=length(p);
    if(medallion<2.14f&&medallion>1.788f){
        float theta=atan2(p.y,p.x);
        float2 ribbon=V(theta*35.f/PI,(medallion-1.74f)*4.87f);
        c=enamel(ribbon,aa*3.29f);
    }
    c=tint(c,BLUE,abs(abs(medallion-1.964f)-.183f)-.016f,aa);
    float shade=shadeStone(p,t);
    float dapple=fb(p*V(1.29f,1.66f)+V(.04f*sin(1.84f*t),.022f*cos(2.1f*t)));
    shade*=.844f+.279f*E(.323f,.586f,dapple);
    float sunbeam=E(-1.46f,.71f,p.x+.61f*p.y+.674f);
    shade*=.632f+.437f*sunbeam;
    float columns=abs(wrap(p.y-1.23f*p.x,3.33f));
    shade*=1.f-.223f*E(.281f,.103f,columns)*E(.071f,1.9f,p.x);
    float shadow=exp(-sq((p-V(.526f,-.29f))*V(1.28f,1.61f)));
    shadow+=.76f*exp(-sq(p*V(5.2f,6.1f)));
    return c*shade*(1.f-.649f*min(shadow,1.f));
}
kernel void wall(ARGS){
    int i=ij.y*s.w+ij.x;
    float2 p=pos(ij,s);float3 ray=rayOf(p);
    float px=1.f/s.h,t=s.t;
    float3 c=gardens(ray,EYE,t,px,false);
    if(ray.y<-.0f){
        float dist=-EYE/ray.y;
        if(dist<13.44f){
            float2 ground=(CAMERA+ray*dist).xz;
            float2 wiggle=ripple(ground,t);
            float3 mirror=ray;
            mirror.y=-ray.y;mirror.xy+=wiggle*.61f;
            float3 under=gardens(mirror,-EYE,t,px,true);
            float3 tile=pavement(ground,px*dist/LENS,t);
            float f=E(5.f,13.f,dist);
            c=mix(tile,under,.386f+.29f*f);
            float r=rings(ground,t);
            c+=PEARL*(.21f*r+.436f*pow(max(.0f,r),4.f));
            c+=C(.039f,.084f,.104f)*(.68f+.29f*noise(ground*45.f));
            c*=1.f-.61f*gauss(length(ground)*8.28f);
        }
    }
    A[i]=float4(c,0.f);B[i]=0.f;
}
kernel void garden(ARGS){
    int i=ij.y*s.w+ij.x;
    float2 p=pos(ij,s);
    float3 c=A[i].rgb;float t=s.t;
    if(A[i].w< -1.46f&&p.y<.164f){
        float radius=.0038f*E(.164f,.012f,p.y)*s.h;
        float2 v=V(.0f,radius);
        float3 soft=c;float sum=1.f;
        for(int j=0;j<23;j++){
            float4 x=readAt(A,float2(ij)+v*sqrt((j+.5f)/23.f),s);
            if(x.w< -1.93f){soft+=x.rgb;sum+=1.f;}
            v=rot(v,2.39996f);
        }
        c=mix(soft/sum,C(1.021f,.84f,.643f),.114f*E(.151f,-.021f,p.y));
    }
    float floorY=HORIZON+LENS*EYE/ZCAM;
    if(p.y>floorY-.012f&&A[i].w< -1.46f){
        float3 ray=rayOf(p);
        float2 ground=(CAMERA-ray*EYE/ray.y).xz;
        float2 shift=ripple(ground,t);
        float2 reflected=V(p.x,floorY*2.f-p.y)+shift;
        float2 at=reflected*s.h+.5f*V(s.w,s.h)-.5f;
        float4 v=readAt(A,at,s);
        float strength=E(-1.47f,-1.13f,v.w)*E(.593f,.29f,p.y)*.76f;
        c=mix(c,v.rgb*.91f,strength);
        c+=PEARL*.274f*pow(max(0.f,rings(ground,t)),4.f);
    }
    float haze=gauss((p.x+.46f-.483f*p.y)*3.39f);
    float shaft=(.62f+.38f*fb(V((p.x-.483f*p.y)*38.1f+.11f*t,3.39f+p.y*.17f)));
    c+=PEARL*.302f*shaft*haze*E(.396f,-.372f,p.y);
    float3 light=0.f;float2 arm=V(0.f,1.f);
    for(int k=0;k<16;k++){
        light+=max(.0f,readAt(A,float2(ij)+arm*(.0019f+.0021f*k)*s.h,s).rgb-.76f);
        arm=rot(arm,2.39996f);
    }
    uint4 parts=((device uint4*)B)[i];
    float3 cover=0.f;
    for(int j=0;j<4;j++){
        uint k=parts[j];
        cover+=k==0?c:C((k>>16u)&255u,(k>>8u)&255u,k&255u)/255.f;
    }
    c=.25f*cover;
    c+=light*.023f;
    c*=1.116f-.29f*sq(p);
    c=c/(.94f+.297f*c);
    c=pow(max(.0f,c),float3(.879f));
    c+=.012f*(hash(float2(ij))-.5f);
    writeRGB(rgb,i,c);
}
// Stratified launch times and areas let the floor slowly empty into the vortex.
kernel void petals(ARGS){
    int id=ij.x;
    float t=s.t;
    float2 r=hash2(V(id,16.51f)),q=hash2(V(id,84.17f)),h=hash2(V(id,6.21f));
    float start=1.16f+.963f*r.y;
    float landing=4.799f+1.061f*q.x;
    float age=saturate((t-start)/(landing-start));
    float f=E(.0f,.448f,age)*E(1.f,.639f,age);
    float rise=max(.0f,sin(age*PI));
    float turn=E(.0f,1.f,age);
    float theta=TAU*(r.x+(.797f+.74f*q.y)*turn);
    float radius=.441f+1.729f*pow(h.y,.824f);
    radius+=.21f*rise*sin(6.21f*t+11.21f*r.y);
    float lift=(.457f+1.503f*q.y)*rise+.113f*f*sin(6.419f*t+11.34f*r.x);
    float height=lift+.012f;
    float3 p=C(radius*sin(theta),height,radius*cos(theta));
    float2 center=project(p);
    if(abs(center.x)>.989f||abs(center.y)>.561f)return;
    float angle=TAU*h.x+f*(.633f+2.91f*q.x)*t;
    float size=(.017f+.024f*pow(h.x,.682f))*s.h*LENS/(ZCAM-p.z);
    float tilt=E(.0f,.221f,rise);
    float skew=mix(.131f,.212f+.779f*abs(cos(6.631f*t+q.x*26.3f)),tilt);
    float3 dye=mix(C(.473f,.016f,.062f),C(1.046f,.271f,.281f),q.x);
    float2 at=center*s.h+.5f*V(s.w,s.h);
    int limit=int(ceil(size))+2;
    device atomic_uint *seeds=(device atomic_uint*)B;
    int2 lo=max(int2(0),int2(at)-limit);
    int2 hi=min(int2(s.w,s.h),int2(at)+limit+1);
    for(int y=lo.y;y<hi.y;y++)for(int x=lo.x;x<hi.x;x++){
        int i=y*s.w+x;if(A[i].w>p.z)continue;
        for(int k=0;k<4;k++){
            float2 coord=(V(x,y)+JITTER[k]-at)/size;
            float2 uv=rot(coord,-angle*tilt);
            uv.y/=skew;
            uv.x+=.158f*uv.y*uv.y;
            uv.y*=1.04f+.19f*uv.x;
            float contour=length(uv*V(1.08f,1.39f))+.063f*cos(atan2(uv.y,uv.x)*3.f+q.x);
            if(contour>1.f)continue;
            float shine=.294f*gauss((uv.y+.317f)*2.434f)+.16f*uv.x;
            float3 tint=saturate(dye*(.73f+.187f*h.y+shine)+PEARL*.119f*gauss((contour-.971f)*19.f));
            uint3 color=uint3(tint*255.f);
            uint z=uint(clamp((p.z+3.f)*41.f,1.f,254.f));
            uint key=(z<<24u)|(color.x<<16u)|(color.y<<8u)|color.z;
            atomic_fetch_max_explicit(seeds+4*i+k,key,memory_order_relaxed);
        }
    }
}
