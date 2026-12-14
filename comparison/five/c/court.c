// The Rose Court. An articulated dancer, layered silk, and a tiled arcade.
#include "pen.h"
#define color(n) hex(0x##n)
typedef C V;
#define v3(a,b,c) rgb(a,b,c)
static inline V cross(V a,V b){return v3(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);}
static inline float dotv(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}
static inline float norm(V a){return sqrtf(dotv(a,a));}
static inline V normal(V a){return a/sqrtf(fmaxf(.000001f,dotv(a,a)));}
static inline V turn(V a,float angle){
    float s=sinf(angle),c=cosf(angle);
    return v3(a.x*c-a.z*s,a.y,a.x*s+a.z*c);
}
static inline V roll(V a,float angle){
    float s=sinf(angle),c=cosf(angle);
    return v3(a.x*c-a.y*s,a.x*s+a.y*c,a.z);
}
static inline V nod(V a,float angle){
    float s=sinf(angle),c=cosf(angle);
    return v3(a.x,a.y*c-a.z*s,a.y*s+a.z*c);
}
static const float focusDistance=2510,eyeHeight=401,horizonY=464;
static float T,yaw,turnAmount,flare,flounce,liftBody,armRise,armOpen,headTwist,headPitch,shoulderTwist;
static V sunDir;
static inline P project(V a,int reflected){
    float k=focusDistance/(focusDistance+a.z);
    return p2(960,horizonY)+p2(a.x,eyeHeight+(reflected?a.y:-a.y))*k;
}
static inline V figure(V a){return turn(a,yaw)+v3(-4,0,0);}
static inline V upper(V a){
    a.y+=liftBody;
    return figure(turn(a,shoulderTwist*ss(403,583,a.y-liftBody)));
}
typedef enum {SKIN,FACE,HAIR,EYE,SHOE,GILT,FABRIC,FRILL,BODICE,ROSE,PETAL,NECK} Material;
typedef struct {V p,n;P uv;} Point;
typedef struct {P xy;float inv;V n;P uv;} Screen;
static Film reflection;
static float *zTest,*zMirror;
static int tier,pass;
static P offset;
static inline C goldThread(float b,float sp){
    return mix(color(a95a14),color(ffe187),b)+rgb(.77f,.61f,.32f)*sp;
}
static C expression(P uv,C base,float light){
    float a=(uv.x-.5f)*TAU;
    float y=uv.y*96;
    float x=34*sinf(a);
    float u=fabsf(x);
    float hairline=72-10*pow4(u/33)+2*sinf(3*a);
    if(fabsf(a)>1.74f||y>hairline||u>32.1f+1.7f*sinf(.08f*y)){
        return color(25171d)*(.76f+.34f*light);
    }
    float flush=expf(-sq((u-18)/10)-sq((y-28)/7));
    base=mix(base,color(c14b3f),flush*.31f);
    float w=ss(.035f,.11f,fabsf(T-1.25f))*ss(.04f,.122f,fabsf(T-4.82f));
    float d=(u-13.4f)/8.75f;
    float edge=1-d*d;
    float center=42.2f+.79f*d;
    float h=y-center;
    if(fabsf(d)<1.54f){
        float brow=51.2f-2.14f*sq(d-.19f)+.87f*d;
        float thick=1.39f-.32f*d;
        float b=ss(thick+.44f,thick-.84f,fabsf(y-brow))*ss(1.34f,1.12f,fabsf(d));
        base=mix(base,color(381a1b),b);
        base=mix(base,color(6e292a),.39f*ss(7,.55f,h)*ss(-1,2,h)*ss(1.25f,.79f,fabsf(d)));
    }
    if(edge>0){
        float top=w*(3.06f*edge)-1.52f*(1-w);
        float bottom=-1.8f*w*edge-1.52f*(1-w);
        if(h<top&&h>bottom){
            base=color(f7e3d3)*(.88f+.12f*light);
            float iris=sq(u-12.99f)+sq(h-.37f);
            if(iris<10.07f)base=color(5b291c);
            if(iris<4.14f)base=color(1a1017);
            if(sq(u-13.95f)+sq(h-1.36f)<.66f)base=grey(1.19f);
        }
        float lash=ss(1.59f,.3f,fabsf(h-top-.33f));
        base=mix(base,color(221421),lash);
        base=mix(base,color(86382b),.65f*ss(.75f,.12f,fabsf(h-bottom)));
    }
    float mouth=u/11.61f;
    if(mouth<1){
        float seam=15.24f+2.28f*mouth*mouth;
        float height=2.22f*(1-mouth*mouth);
        float top=seam+height*(.74f+.33f*expf(-sq((mouth-.26f)*8)));
        float low=seam-1.38f*height;
        if(y<top&&y>low){
            base=mix(color(7d101f),color(c93537),ss(top,low,y));
            base=mix(base,color(580d1c),.86f*ss(.71f,.07f,fabsf(y-seam)));
            if(u<3.5f&&fabsf(y-seam+1.82f)<.48f)base+=rgb(.27f,.14f,.11f);
        }
    }
    base=mix(base,color(642424),.75f*expf(-sq((u-3.78f)/1.89f)-sq((y-26.4f)/1.17f)));
    return base;
}
static inline C shade(V n,P uv,Material m){
    n=normal(n);
    if(n.z>0)n=-n;
    float d=dotv(n,sunDir);
    float l=sat(.49f+.56f*d);
    float rim=pow4(1+n.z);
    float spec=pow8(sat(dotv(n,v3(.46f,.41f,-.788f))));
    if(m==GILT)return goldThread(l,1.09f*spec+.26f*rim);
    if(m==HAIR){
        float streak=pow4(.54f+.46f*cosf(148*uv.x+.7f*sinf(11*uv.y)));
        return mix(color(110f19),color(45201f),l)+rgb(.27f,.16f,.08f)*spec*(.41f+.64f*streak)+rgb(.21f,.13f,.06f)*rim;
    }
    if(m==SKIN||m==NECK||m==FACE){
        C skin=mix(color(883d31),color(ffb577),l);
        skin+=rgb(.26f,.168f,.079f)*(.52f*spec+.39f*rim);
        if(m==NECK)skin*=.79f+.21f*uv.y;
        if(m==FACE)skin=expression(uv,skin,l);
        return skin;
    }
    if(m==SHOE)return mix(color(210f1a),color(7b0e20),l)+rgb(.55f,.35f,.29f)*spec*spec;
    if(m==ROSE||m==PETAL){
        float rose=m==ROSE?.9f:1;
        float vein=.52f+.46f*cosf(18*uv.x+8*uv.y);
        return mix(color(760e23),color(ff3651),l*rose)+rgb(.12f,.04f,.04f)*(vein+.61f*rim);
    }
    float a=uv.x*TAU;
    float q=uv.y;
    float edge=0,velvet=1;
    if(m==FRILL){
        edge=ss(.941f,.956f,q)+ss(.012f,.004f,fabsf(q-.839f));
        edge+=.81f*ss(.016f,.005f,fabsf(q-.729f-.034f*cosf(31*a)));
        velvet=(.51f+.49f*ss(0,.48f,q))*(.82f+.18f*ss(.94f,.69f,q));
    }else if(m==BODICE){
        float y=q*209;
        edge=ss(2.71f,.8f,fabsf(y-190.6f))+ss(2.47f,.63f,fabsf(y-55))+ss(2.47f,.68f,fabsf(y-42));
        float e=fabsf(sinf(8*a+.26f*sinf(y*.095f)));
        float band=ss(57,124,y)*ss(186,159,y);
        edge+=band*(ss(.144f,.053f,e)+.63f*ss(.154f,.04f,fabsf(e-.41f))*ss(.28f,.91f,cosf(y*.36f)));
    }
    float satin=.83f+.13f*sinf(a*17+.87f*q)+.046f*cosf(a*75+q);
    C base=mix(color(430218),color(d11028),l)*satin;
    base+=rgb(.37f,.046f,.025f)*spec+rgb(.29f,.106f,.04f)*rim;
    base*=velvet;
    if(m==FABRIC)base*=.78f;
    return mix(base,goldThread(l,spec+.23f*rim),sat(edge));
}
static inline Screen projectPoint(Point a,int mirror){
    return (Screen){project(a.p,mirror)*S,1/(focusDistance+a.p.z),a.n,a.uv};
}
static void facet(Screen a,Screen b,Screen c,Material m,int reflected){
    P u=b.xy-a.xy,w=c.xy-a.xy;
    float k=det(u,w);
    if(fabsf(k)<1e-7f)return;
    int x0=fmaxf(0,fminf(a.xy.x,fminf(b.xy.x,c.xy.x)));
    int x1=fminf(W,ceilf(fmaxf(a.xy.x,fmaxf(b.xy.x,c.xy.x))));
    int y0=fmaxf(0,fminf(a.xy.y,fminf(b.xy.y,c.xy.y)));
    int y1=fminf(H,ceilf(fmaxf(a.xy.y,fmaxf(b.xy.y,c.xy.y))));
    if(x0>=x1||y0>=y1)return;
    u/=k;w/=k;
    float *z=reflected?zMirror:zTest;
    C *dest=reflected?reflection.p:frame.p;
    for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){
        P delta=p2(x+.5f,y+.5f)-a.xy+offset;
        float j=det(delta,w),l=det(u,delta);
        if(j<-.00001f||l<-.00001f||j+l>1.00001f)continue;
        float i=(1-j-l)*a.inv;j*=b.inv;l*=c.inv;
        float depth=i+j+l;
        int idx=y*W+x;
        if(z[idx]>=depth)continue;
        z[idx]=depth;
        V n=(i*a.n+j*b.n+l*c.n)/depth;
        P uv=(i*a.uv+j*b.uv+l*c.uv)/depth;
        dest[idx]=shade(n,uv,m);
    }
}
typedef V (*Surface)(float u,float v);
static void mesh(Surface fn,int nx,int ny,Material m){
    int stride=nx+1;
    Point *row=malloc(sizeof(Point)*stride*(ny+1));
    for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
        float u=i/(float)nx,v=j/(float)ny;
        Point *p=row+j*stride+i;
        p->p=fn(u,v);p->uv=p2(u,v);
    }
    for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
        Point *v=row+j*stride+i;
        V du=(v+(i<nx))->p-(v-(i>0))->p;
        V dv=(v+(j<ny)*stride)->p-(v-(j>0)*stride)->p;
        v->n=normal(cross(dv,du));
    }
    Screen *r=malloc(sizeof(Screen)*2*stride);
    for(int refl=0;refl<(pass==0?2:1);refl++){
        for(int j=0;j<=ny;j++){
            Screen *a=r+stride*(j&1),*b=r+stride*((j+1)&1);
            for(int i=0;i<=nx;i++)a[i]=projectPoint(row[j*stride+i],refl);
            if(j>0)for(int i=0;i<nx;i++){
                facet(a[i],a[i+1],b[i],m,refl);
                facet(b[i],a[i+1],b[i+1],m,refl);
            }
        }
    }
    free(r);free(row);
}
static V center,radii;
static V oval(float u,float v){
    float a=u*TAU,b=PI*(v-.5f);
    return center+radii*v3(cosf(a)*cosf(b),sinf(b),sinf(a)*cosf(b));
}
static void orb(V p,V r,Material m){
    center=p;radii=r;mesh(oval,20,12,m);
}
static V boneA,boneB,side,front;
static Q widths;
static float flat;
static V flesh(float u,float v){
    float a=u*TAU;
    float r=cube(1-v)*widths.x+3*v*sq(1-v)*widths.y+3*v*v*(1-v)*widths.z+cube(v)*widths.w;
    return mix(boneA,boneB,v)+r*(side*cosf(a)+front*flat*sinf(a));
}
static void taper(V a,V b,float w0,float w1,float w2,float w3,float aspect,Material m){
    boneA=a;boneB=b;
    V dir=normal(b-a);
    side=normal(cross(dir,fabsf(dir.z)<.96f?v3(0,0,1):v3(0,1,0)));
    front=normal(cross(side,dir));
    widths=(Q){w0,w1,w2,w3};flat=aspect;
    mesh(flesh,16,7,m);
}
static void tube(V a,V b,float w,Material m){taper(a,b,w,w,w,w,1,m);}
static void band(V a,V b,float f,float w,float r,Material m){
    V mid=mix(a,b,f),d=normal(b-a)*(.5f*w);
    tube(mid-d,mid+d,r,m);
}
static V bridle(V a,V b,float l1,float l2,V direction){
    V u=normal(b-a),n=normal(direction-u*dotv(u,direction));
    float d=norm(b-a);
    float x=clamp((d*d+l1*l1-l2*l2)/(2*d),0,l1);
    return a+u*x+n*sqrtf(fmaxf(0,l1*l1-x*x));
}
static V faceSpace(V p){
    p=turn(nod(roll(p-v3(0,45,0),-.046f+.066f*sinf(1.74f*T)),headPitch),headTwist)+v3(0,45,0);
    return upper(p+v3(0,634,-10));
}
static V facePoint(float u,float v){
    float angle=TAU*(u-.5f),y=v*96;
    float width=(9+26*sqrtf(ss(-1,37,y)))*(1-.9f*ss(68,103,y));
    float depth=(16+23*sqrtf(ss(-5,37,y)))*(1-.86f*ss(68,103,y));
    float x=width*sinf(angle);
    float z=-depth*cosf(angle)+4;
    if(cosf(angle)>0){
        z-=8.7f*expf(-sq(x/4.6f)-sq((y-31)/11.97f));
        z-=3.4f*expf(-sq(x/9.2f)-sq((y-27)/4.26f));
        z-=3.3f*expf(-sq(x/12.6f)-sq((y-15)/6.1f));
        z-=2.4f*expf(-sq((fabsf(x)-16)/11.1f)-sq((y-28)/8.2f));
        z+=1.9f*expf(-sq((fabsf(x)-13)/8.6f)-sq((y-41)/5.8f));
    }
    return faceSpace(v3(x,y,z));
}
static V hairPoint(float u,float v){
    float a=TAU*(u-.5f);
    float low=73-38*ss(.56f,1.68f,fabsf(a))-31*ss(1.5f,2.4f,fabsf(a));
    float y=blend(low,105,v);
    float f=sqrtf(sat(1-sq((y-55)/50)));
    float r=39.1f*f+.83f*sinf(32*a+4*v)*f;
    return faceSpace(v3(r*sinf(a),y,5-1.11f*r*cosf(a)));
}
static void face(void){
    taper(upper(v3(0,595,0)),upper(v3(0,659,-5)),24,13,17,18,1,NECK);
    mesh(facePoint,118,75,FACE);
    mesh(hairPoint,94,22,HAIR);
    orb(faceSpace(v3(0,78,40)),v3(25,25,24),HAIR);
    orb(faceSpace(v3(0,85,46)),v3(21,18,22),HAIR);
    for(int sign=-1;sign<=1;sign+=2){
        V e=faceSpace(v3(sign*33,37,0));
        orb(e,v3(4.7f,9.7f,5.2f),SKIN);
        V p=faceSpace(v3(sign*35,31,-3));
        orb(p,v3(3,3,3),GILT);
        V last=p;
        for(int i=1;i<=20;i++){
            float a=i*TAU/20;
            V q=p+turn(v3(7*sinf(a),10*(cosf(a)-1),0),yaw+.31f*sign);
            q.x+=2.74f*sinf(T*8.67f)*turnAmount*(1-cosf(a));
            tube(last,q,1.12f,GILT);last=q;
        }
    }
    for(int i=0;i<11;i++){
        float a=i*TAU/11;
        V p=faceSpace(v3(-32+10*cosf(a),77+10*sinf(a),13+4*sinf(2*a)));
        orb(p,v3(8.4f,7.1f,7.1f),ROSE);
    }
    orb(faceSpace(v3(-33,77,11)),v3(7.7f,7.7f,8.1f),GILT);
}
static V bodice(float u,float v){
    float a=TAU*(u-.5f);
    float h=401+209*v;
    float waist=expf(-sq((h-463)/62));
    float chest=expf(-sq((h-561)/39));
    float w=69-24*waist+3.7f*chest;
    float d=49-17*waist+2*chest;
    float x=w*sinf(a),z=-d*cosf(a);
    if(cosf(a)>0)z-=12*expf(-sq((fabsf(x)-27)/30))*chest;
    float neckline=ss(.74f,.99f,v)*(-13*pow4(fmaxf(0,cosf(a)))+6*sq(sinf(a)));
    return upper(v3(x,h+neckline,z));
}
static V shawl(float u,float v){
    float a=TAU*(u-.5f);
    float x=(73-47*powf(v,1.82f))*sinf(a),z=-(45-24*v)*cosf(a);
    return upper(v3(x,579+36*v,z));
}
static void body(void){
    mesh(shawl,66,15,SKIN);
    mesh(bodice,107,69,BODICE);
    V prev=upper(v3(-38,607,-18));
    for(int i=1;i<=31;i++){
        float u=i/31.f;
        V p=upper(v3(76*(u-.5f),607-17*sinf(u*PI),-24-21*sinf(u*PI)));
        tube(prev,p,1.62f,GILT);prev=p;
    }
    V c=upper(v3(0,591,-48));
    orb(c,v3(5.4f,8.7f,4),GILT);orb(c+turn(v3(0,0,-2),yaw),v3(3.1f,5.1f,4.2f),ROSE);
}
// A rounded heel and a tapered instep pivot about the toe contact.
static V toePoint,heelPoint;
static float footAngle;
static V shoe(float u,float v){
    V d=normal(heelPoint-toePoint),axis=turn(v3(1,0,0),footAngle);
    V up=normal(cross(d,axis));
    float a=TAU*u;
    float w=14.13f-5.07f*ss(.22f,.68f,v)+1.68f*ss(.77f,.94f,v);
    float k=sqrtf(ss(0,.15f,v)*ss(1,.90f,v));
    float high=(8.2f+2.23f*ss(.28f,.86f,v)+4.7f*ss(.76f,.98f,v))*k;
    V q=mix(toePoint,heelPoint,v)+axis*(w*k*cosf(a))+up*(high*sinf(a));
    q.y+=3.7f*sinf(v*PI);
    q.y=fmaxf(.19f,q.y);
    return q;
}
static void legs(void){
    for(int s=-1;s<=1;s+=2){
        float kick=s>0?ss(1.3f,2.06f,T)*ss(4.88f,4.21f,T):0;
        V hip=figure(v3(s*34,403+liftBody,1));
        V toe=s<0?v3(-11,.28f,-19):figure(v3(84-18*kick,.36f+92*kick,-58+91*kick));
        float toeAngle=yaw+.2f*s+.39f*kick;
        V heel=toe+turn(v3(0,15+turnAmount*18+46*kick,66-14*turnAmount-39*kick),toeAngle);
        V ankle=mix(toe,heel,.86f)+v3(0,23+15*turnAmount,2);
        V knee=bridle(hip,ankle,196,183,turn(v3(s*(.22f+.89f*kick),0,-1),yaw));
        taper(hip,knee,34,37,20,18,.93f,SKIN);
        orb(knee,v3(18,19,18),SKIN);
        taper(knee,ankle,17,33,13,11,.93f,SKIN);
        orb(ankle,v3(11,12,12),SKIN);
        toePoint=toe;heelPoint=heel;footAngle=toeAngle;
        mesh(shoe,30,18,SHOE);
        V inside=mix(heel,toe,.134f);
        taper(inside,ankle,10.4f,15,13,10,.89f,SHOE);
        orb(inside,v3(10.6f,10.2f,10.6f),SHOE);
        for(int j=-1;j<=1;j+=2){
            V x=ankle+turn(v3(j*9,0,0),toeAngle);
            V y=mix(heel,toe,.57f)+turn(v3(-j*11,4,0),toeAngle);
            tube(x,y,1.59f,GILT);
            V ribbon=mix(toe,heel,.34f)+turn(v3(j*11,8,1),toeAngle);
            tube(ribbon,mix(toe,heel,.24f)+turn(v3(-j*9,9,-2),toeAngle),1.72f,GILT);
        }
        band(ankle,knee,.041f,5.6f,12.3f,GILT);
        if(s>0){
            V tip=toe+turn(v3(0,6,16),toeAngle);
            tube(ankle+v3(4,3,0),tip,2.34f,GILT);
        }
    }
}
static V armDirection(float a,float z,int sign){
    return turn(v3(sign*cosf(a)*cosf(z),sinf(a)*cosf(z),-sinf(z)),yaw+shoulderTwist);
}
// Round the changing elbow angle with a short tangent-continuous bend.
static V shoulder,hinge,palm,elbowAxis;
static V armMesh(float u,float v){
    float s=2*v,a=TAU*u,d=.161f;
    V x=hinge-shoulder,y=palm-hinge;
    V p=s<1?shoulder+x*s:hinge+y*(s-1);
    V axis=s<1?x:y;
    if(fabsf(s-1)<d){
        float f=(s-1+d)/(2*d);
        p=hinge-d*sq(1-f)*x+d*f*f*y;
        axis=mix(x,y,f);
    }
    axis=normal(axis);
    V rz=normal(cross(axis,elbowAxis)),rx=normal(cross(rz,axis));
    float width=20.9f-7.56f*ss(.14f,1,s)+1.77f*expf(-sq((s-1.22f)/.17f))-5.18f*ss(1.32f,1.96f,s);
    return p+width*(rx*cosf(a)+rz*sinf(a)*.92f);
}
static void arm(int sign){
    float progress=ss(.05f+(sign>0?.136f:0),1.58f,T);
    float open=ss(4.16f+(sign>0?.11f:0),5.56f,T);
    float arcA=blend(-1.23f,.646f,progress);
    float arcB=blend(-1.19f,2.386f,ss(.196f+(sign>0?.136f:0),1.72f,T));
    float arcC=blend(-1.14f,2.565f,ss(.36f+(sign>0?.123f:0),1.75f,T));
    float swing=sign*turnAmount*(.072f*sinf(yaw+.77f)+.047f);
    arcA=blend(arcA+swing,-.382f+.12f*sign,open);
    arcB=blend(arcB-swing,.52f-.06f*sign,open);
    arcC=blend(arcC+.165f*sinf(5*T+sign),.19f+sign*.17f,ss(4.35f,5.83f,T));
    V joint=upper(v3(69*sign,592+8*progress,0));
    V elbow=joint+127*armDirection(arcA,.111f+.097f*cosf(T*3.23f+sign),sign);
    V wrist=elbow+115*armDirection(arcB,.23f+.15f*sinf(T*2.6f-sign),sign);
    V dir=armDirection(arcC,.12f+.16f*open,sign);
    orb(joint,v3(21.1f,22.4f,22.3f),SKIN);
    shoulder=joint;hinge=elbow;palm=wrist;
    elbowAxis=turn(v3(0,0,1),yaw+shoulderTwist);
    mesh(armMesh,22,37,SKIN);
    orb(wrist,v3(8.64f,8.64f,8.64f),SKIN);
    // Floating sleeve, two upper cuffs, and bangles near the wrist.
    taper(mix(joint,elbow,.021f),mix(joint,elbow,.24f),23,29,31,21,1,FABRIC);
    band(joint,elbow,.243f,4.37f,21.4f,GILT);
    band(joint,elbow,.056f,2.9f,25,GILT);
    int n=sign>0?5:3;
    for(int j=0;j<n;j++)band(wrist,elbow,.065f+j*.033f,2.3f,10.36f+.54f*j,j==1?ROSE:GILT);
    // Palm rotation, four jointed fingers and an opposable thumb.
    float unfurl=ss(4.75f,5.78f,T);
    V across=normal(cross(turn(v3(0,0,-1),yaw+shoulderTwist),dir))*sign;
    across=normal(across+turn(v3(0,0,.41f*sinf(T*4.6f+sign)),yaw));
    V knuckles=wrist+dir*28;
    taper(wrist,knuckles,8,12,14,12,.63f,SKIN);
    for(int k=0;k<4;k++){
        float f=(k-1.5f)/1.5f;
        V base=knuckles+f*across*8.89f;
        float spread=(.058f+.19f*unfurl)*f;
        float length=28-4*sq(k-1.24f);
        V a=normal(dir+across*spread);
        V b=normal(a+turn(v3(0,0,-1),yaw)*(.51f-.42f*unfurl+.16f*f));
        V middle=base+a*(.53f*length),tip=middle+b*(.47f*length);
        taper(base,middle,3.12f,3.03f,2.9f,2.61f,.85f,SKIN);
        taper(middle,tip,2.69f,2.36f,2.3f,1.63f,.83f,SKIN);
        orb(tip,v3(1.62f,1.63f,1.63f),ROSE);
    }
    V root=wrist+dir*11+across*9;
    V tip=root+18*dir+(6+6*unfurl)*across;
    taper(root,tip,5.4f,5.3f,3.8f,2.71f,.91f,SKIN);
}
static float twirl;
static V hem(float u,float f,float fold,int base){
    float k=yaw+twirl*f;
    float angle=TAU*u+k;
    float a=TAU*u;
    float wave=sinf(12*a-.94f*f+1.3f*flare+.13f*sinf(3*T))+.53f*sinf(21*a+3.85f*f+.41f*T);
    float toss=sinf(4*angle+2*T+f*.44f)+.47f*sinf(9*angle-.8f*T+f);
    float r=45+11*ss(0,.128f,f)+108*powf(f,1.69f)+17*sinf(f*PI)+326*flare*powf(f,1.2f);
    float height=453+liftBody-395*f+201*flare*powf(f,1.14f);
    r+=f*(15+7*flare)*wave+flounce*f*21*toss;
    height+=f*(6+18*flare+15*flounce)*toss;
    float ripple=sinf(27*a+2.22f*tier+.81f*wave-.98f*fold)+.53f*sinf(42*a+4*fold+.3f*T);
    float flutter=sinf(16*a-4.1f*f+2*T)+.58f*sinf(25*a+3*f-T);
    if(!base){
        float vol=ss(0,.93f,fold);
        r+=3+fold*19+vol*(8+5*f)*ripple+5*fold*flutter;
        height+=5+fold*(3+12*flare)+vol*(7+4*flare)*ripple+5*vol*flutter;
    }
    height=fmaxf(7,height);
    return figure(v3(r*sinf(angle-yaw),height,-r*cosf(angle-yaw)));
}
static V underskirt(float u,float v){return hem(u,v,0,1);}
static V frill(float u,float v){return hem(u,.102f+tier*.173f+v*.207f,v,0);}
static void skirt(void){
    twirl=-(.53f+.085f*sinf(2*yaw))*turnAmount-.25f*flounce;
    mesh(underskirt,223,25,FABRIC);
    for(tier=4;tier>=0;tier--)mesh(frill,384,17,FRILL);
}
static V petalOrigin,petalX,petalY,petalZ;
static float petalSize;
static V petal(float u,float v){
    float x=(2*u-1)*sqrtf(sat(1-sq(2*v-1)));
    float y=v*1.54f-.71f;
    float z=.38f*x*x+.27f*sinf(4*v+.8f*x)-.065f*cosf(7*x);
    return petalOrigin+petalSize*(x*petalX+y*petalY+z*petalZ);
}
static void petals(void){
    repeat(i,151){
        unsigned key=i*2671;
        float start=1.24f+1.68f*rnd(key+3);
        float end=4.62f+1.28f*rnd(key+1);
        float f=sat((T-start)/(end-start));
        float a=TAU*rnd(key+9)+TAU*(.68f+.94f*rnd(key+7))*smooth(f);
        float r=161+171*rnd(key+6)+(202+318*rnd(key+2))*ss(.0f,.72f,f);
        float h=6+(176+637*rnd(key+4))*powf(sat(sinf(PI*powf(f,1.064f))),1.44f);
        if(i<24){r=301+604*rnd(key+6);h=4;a=TAU*rnd(key+9);}
        float flutter=sinf(2.74f*a+3.8f*T)*ss(6,83,h);
        petalOrigin=v3(r*cosf(a),h+13*flutter,r*sinf(a));
        // The updraft splits around her shoulders. Near petals travel lower.
        float curtain=265-392*ss(34,209,fabsf(petalOrigin.x));
        float cap=eyeHeight-(curtain-horizonY)*(focusDistance+petalOrigin.z)/focusDistance;
        float delta=petalOrigin.y-cap;
        petalOrigin.y-=ss(12,-124,petalOrigin.z)*.5f*(delta+sqrtf(delta*delta+423));
        float tilt=blend(1.52f,sinf(a*3.41f+T*7.12f),ss(7,53,h));
        petalX=turn(v3(1,0,0),2*a);
        petalY=turn(nod(v3(0,1,0),tilt),2*a);
        petalZ=cross(petalX,petalY);
        petalSize=6.3f+10*rnd(key+12);
        mesh(petal,6,8,PETAL);
    }
}
static float travel(float t){
    if(t<=0)return 0;
    if(t>=3)return 1;
    const float edge=.32f;
    if(t>3-edge)return 1-travel(3-t);
    if(t<edge){
        float a=t/edge;
        return edge*cube(a)*(1-.5f*a)/(3-edge);
    }
    return (t-edge*.5f)/(3-edge);
}
static void performance(void){
    yaw=2*TAU*travel(T-1.5f);
    turnAmount=ss(1.37f,1.93f,T)*ss(4.69f,4.13f,T);
    armRise=ss(.28f,1.76f,T);armOpen=ss(4.48f,5.57f,T);
    float drop=fmaxf(0,T-4.38f);
    flounce=sinf(11.5f*drop)*expf(-2.25f*drop);
    flare=ss(1.42f,2.33f,T)*ss(5.61f,4.11f,T)+.048f*flounce;
    liftBody=11*turnAmount+2.6f*sinf(T*3.53f)+.97f*flounce;
    headTwist=-.27f*(1-armRise)+.26f*turnAmount*sinf(1.03f*yaw)-.17f*ss(4.82f,5.45f,T)*ss(5.95f,5.43f,T);
    headPitch=-.09f+.1f*armRise+.084f*turnAmount*cosf(yaw);
    shoulderTwist=-.145f*(1-armRise)+.083f*turnAmount*sinf(yaw-.7f);
    sunDir=normal(v3(.73f,.83f,-.53f));
    legs();skirt();body();arm(-1);arm(1);face();petals();
}
// Two converging galleries, assembled from carved capitals and voussoirs.
static void frameBox(float x,float y,float w,float r,C c){
    box(x-w/2,y,w,r,c,1);
    box(x-w/2,y,w*.14f,r,c*.69f,1);
    box(x+w*.31f,y,w*.19f,r,c*1.16f,1);
    line(p2(x-w*.48f,y+r),p2(x+w*.48f,y+r),1.81f,color(572f2a),.72f);
}
static void star(P p,float radius,C c,float intensity){
    for(int k=0;k<8;k++){
        P u=dir(k*TAU/8);
        P a=p+radius*u,b=p+rot(u,.41f)*radius*.51f,d=p+rot(u,-.41f)*radius*.51f;
        tri(a,b,d,c,c*.7f,c*.92f,intensity);
    }
    disk(p,radius*.473f,c,intensity);
    disk(p,radius*.19f,c*1.51f,intensity);
}
static void column(float x,float spring,float base,float width,float light){
    C stone=color(fadfb1)*light,teal=color(176570)*light,cornice=color(9a5a31)*light;
    float h=base-spring;
    frameBox(x,spring,width*1.45f,.068f*h,cornice);
    frameBox(x,spring+.058f*h,width*1.53f,.024f*h,teal);
    frameBox(x,spring+.084f*h,width*1.34f,.123f*h,stone*.85f);
    for(int i=-2;i<=2;i++){
        P p=p2(x+i*width*.226f,spring+h*.142f);
        star(p,width*.111f,cornice,.8f);
    }
    float a=spring+h*.195f,b=spring+h*.822f;
    for(int j=0;j<29;j++){
        float u=(j-14)*.0714f;
        float r=.71f+.16f*u+.22f*sqrtf(sat(1-u*u))+.037f*sinf(u*29);
        box(x+(j-14.5f)*width/31,a,width/29+1,b-a+1,stone*r,1);
    }
    frameBox(x,a,width*1.14f,h*.038f,cornice);
    frameBox(x,a+.03f*h,width*1.07f,h*.019f,teal);
    frameBox(x,b-.031f*h,width*1.01f,h*.037f,cornice);
    frameBox(x,b,width*1.22f,.165f*h,teal);
    for(int i=-2;i<=2;i++)for(int j=0;j<3;j++){
        P p=p2(x+i*width*.215f,b+h*(.035f+.045f*j));
        star(p,.084f*width,stone,.85f);
    }
    frameBox(x,base-h*.052f,width*1.38f,h*.052f,stone*.81f);
    frameBox(x,base-h*.019f,width*1.55f,h*.019f,cornice);
}
static P archPoint(P a,P b,float r,float t,float k){
    float m=(1-cosf(t*PI)*k)*.5f;
    return lerp(a,b,m)-p2(0,r*sinf(t*PI)*k);
}
static void arcade(P a,P b,float height,float light,int count){
    C limestone=color(ffda9b)*light,terracotta=color(b65232)*light,stucco=color(f3c785)*light;
    for(int i=0;i<count;i++){
        float t=i/(float)count,t1=(i+1)/(float)count;
        C c=i%2?terracotta:limestone;
        c*=.875f+.15f*rnd(i*87);
        for(int j=0;j<4;j++){
            float k=blend(t,t1,j*.25f),l=blend(t,t1,(j+1)*.25f);
            P p=archPoint(a,b,height,k,1.17f),q=archPoint(a,b,height,l,1.17f);
            P r=archPoint(a,b,height,k,.89f),s=archPoint(a,b,height,l,.89f);
            P g=p2(p.x,-30),h=p2(q.x,-30);
            quad(g,h,q,p,stucco*.81f,stucco*.81f,stucco,stucco,1);
            quad(p,q,s,r,c,c*.97f,c*.81f,c*.87f,1);
            P u=archPoint(a,b,height,k,.824f),v=archPoint(a,b,height,l,.824f);
            quad(r,s,v,u,c*.56f,c*.56f,c*.38f,c*.48f,1);
            line(p,q,4.1f,limestone*1.08f,1);
            line(r,s,2.46f,limestone*.97f,.93f);
            line(u,v,1.75f,color(603829),1);
            if(j==0)line(p,r,1.14f,color(773f32),.6f);
        }
        if(i%2==1){
            P p=archPoint(a,b,height,t+.5f/count,1.097f);
            star(p,8.6f*height/316,limestone,.76f);
        }
    }
}
static void tree(P root,float scale,int index){
    C shade=color(103e40),green=color(566b26),lit=color(a0a33d);
    P crown=root-p2(0,160*scale);
    line(root,crown,13*scale,color(74401b),1);
    for(int j=0;j<9;j++){
        P p=crown+dir(j*TAU/9)*80*scale;
        drawArc(arc(root+p2(0,-49*scale),crown,crown,p),4*scale,color(713a17),1,8,0);
    }
    for(int i=0;i<896;i++){
        unsigned k=index*7103+i*3481;
        float a=TAU*rnd(k+2),r=sqrtf(rnd(k+3));
        P d=dir(a)*r;
        P p=crown+scale*d*p2(123,113);
        float l=.17f*d.x-.3f*d.y+rnd(k+4);
        C c=l<.53f?mix(shade,green,sat(l*.91f)):mix(green,lit,ss(.23f,1.23f,l));
        ellipse(p,p2(7+8*rnd(k+7),3+7*rnd(k+8))*scale,c,1,0);
        if(i%29==0){
            disk(p,7.14f*scale,color(e56a1b),1);
            gem(p+p2(1,-2)*scale,2.6f*scale,color(fed04a),.83f);
        }
    }
    float w=69*scale;
    quad(root+p2(-w,-w),root+p2(w,-w),root+p2(.72f*w,0),root-p2(.72f*w,0),
        color(813923),color(fdab59),color(cd6731),color(9e4828),1);
    frameBox(root.x,root.y-w,2.12f*w,12*scale,color(ad4425));
}
static void courtyard(void){
    each(frame){
        float y0=(y+.5f)*I;
        pixel(frame,x,y)=mix(color(82c8d7),color(ffedc6),ss(-11,415,y0));
    }
    // A distant sunlit ridge seen through the central gate.
    for(int x=0;x<W;x++){
        float a=x*I,v=397-96*oct(a*.0071f,5.68f);
        for(int y=fmaxf(0,v*S);y<(int)(612*S)&&y<H;y++){
            float b=y*I;
            C c=mix(color(b9a57b),color(f3d492),ss(v,483,b));
            if(b>440-37*noise(a*.013f,27))c=color(9d9e62);
            pixel(frame,x,y)=c;
        }
    }
    repeat(i,22){
        float a=578+33*i;
        float y=403+75*rnd(i*281);
        box(a,y,37,193,color(ecd3a5),1);
        box(a,y,7,185,color(b38361),1);
        box(a+11,y+14,10,22,color(664339),.82f);
        box(a-3,y-6,43,6,color(a66341),1);
    }
    box(455,518,1080,149,color(e8bc83),1);
    box(459,502,1092,19,color(c68052),1);
    for(int i=0;i<45;i++)star(p2(426+23*i,535),8.3f,color(994b36),1);
    arcade(p2(563,396),p2(1357,396),443,1.04f,31);
    halo(p2(893,267),p2(548,558),rgb(.99f,.79f,.52f),.23f);
    for(int side=-1;side<=1;side+=2){
        tree(p2(960+side*293,586),.74f,side+4);
        // The forecourts decrease in size toward the shared vanishing point.
        const float layer[]={.97f,.673f,.506f,.405f,.337f,.285f};
        for(int i=4;i>=0;i--){
            float a=layer[i],b=layer[i+1];
            P l=p2(960+side*1202*a,464-171*a),r=p2(960+side*1202*b,464-171*b);
            P edge0=p2(l.x,464+411*a),edge1=p2(r.x,464+411*b);
            quad(l-p2(0,510),r-p2(0,510),edge1,edge0,color(162331),color(283244),color(ac693d),color(242738),1);
            for(int k=0;k<18;k++){
                float u=k/18.f;
                P p=lerp(l,r,u),q=lerp(edge0,edge1,u);
                line(p-p2(0,237),q,4*a,color(9a4836),.21f);
            }
            for(int k=0;k<38;k++){
                P q=lerp(edge0,edge1,rnd(i*931+k*11));
                q.y-=18*a+68*a*rnd(13*k);
                disk(q,(9+16*rnd(71*k))*a,color(245e4e),.82f);
            }
            P pendant=lerp(l,r,.54f);
            float size=21*a;
            line(pendant-p2(0,202*a),pendant-p2(0,38*a),3*a,color(241b21),1);
            ellipse(pendant-p2(0,15*a),p2(.79f,1.5f)*size,color(8e4c22),1,0);
            ellipse(pendant-p2(0,15*a),p2(.47f,1.06f)*size,color(fbae51),1,0);
            halo(pendant,p2(67,108)*a,color(fcc66a),.43f);
            float h=386*(a+b)*.5f;
            arcade(l,r,h,.79f+.07f*i,21);
            column(r.x,r.y,edge1.y,118*b,.96f);
            column(l.x,l.y,edge0.y,118*a,.9f);
        }
        tree(p2(960+side*796,750),1.22f,side+11);
    }
    // Patterned plaster catches broad bands of sunlight from camera-right.
    each(frame){
        float a=(x+.5f)*I,b=(y+.5f)*I;
        float plaster=.929f+.088f*oct(a*.068f,b*.069f)+.072f*rand2(x,y);
        C c=pixel(frame,x,y);
        float shafts=ss(.23f,.9f,noise(a*.0041f+b*.0031f,12.3f));
        c*=plaster;
        c+=rgb(.12f,.075f,.029f)*shafts*ss(0,650,b);
        pixel(frame,x,y)=c;
    }
    halo(p2(1303,182),p2(710,627),rgb(.98f,.836f,.46f),.24f);
}
static inline float floorLevel(float x){return 586+fmaxf(0,fabsf(x-960)-335)*.346f;}
static inline C tile(P p){
    float u=p.x/224,v=p.y/224;
    int i=floorf(u),j=floorf(v);
    float x=fabsf(frac(u)-.5f),y=fabsf(frac(v)-.5f);
    float seam=fmaxf(x,y);
    float ink=ss(.47f,.494f,seam);
    float lattice=ss(.024f,.008f,fabsf(seam-.39f));
    float motif=ss(.195f,.17f,fminf(seam,(x+y)*.704f));
    int parity=(i+j)&1;
    C base=parity?color(e8c999):color(acb998);
    base=mix(base,color(386f72),lattice*.61f+motif*.66f);
    if(x+y<.112f)base=color(d7924b);
    base=mix(base,color(624939),ink*.78f);
    return base*(.87f+.13f*rand2(i,j));
}
static inline float wake(float radius,float t){
    float d=radius-t*548;
    float a=ss(-158,-13,d)*ss(49,3,d);
    return sinf(.084f*d)*a*ss(0,.15f,t)*ss(2.39f,.53f,t);
}
static void glassFloor(Film back){
    for(int y=(int)(581*S);y<H;y++)for(int x=0;x<W;x++){
        P p=(p2(x,y)+.5f)*I;
        float base=floorLevel(p.x);
        if(p.y<base)continue;
        float z=focusDistance*eyeHeight/(p.y-horizonY);
        P ground=p2((p.x-960)*z/focusDistance,z-focusDistance);
        float a=oct(ground.x*.0078f+.73f*T,ground.y*.0069f+.21f*T);
        float b=oct(ground.x*.028f-.51f*T,ground.y*.036f+.32f*T);
        float radius=mag(ground+p2(11,19))+(a-.5f)*9;
        float wav=0;
        repeat(i,6)wav+=wake(radius,T-(1.38f+i*.636f));
        wav+=.5f*wake(radius,T-.21f);
        float displacement=((a-.5f)*17+(b-.5f)*7+wav*16)*(.06f+.94f*ss(11,97,radius));
        P q=p+p2(.35f*displacement,displacement);
        C ref=fetch(back,q.x*S,(2*base-q.y)*S);
        C reflected=fetch(reflection,q.x*S,q.y*S);
        if(luma(reflected)>.001f)ref=reflected;
        C stone=tile(ground);
        float shadow=expf(-sq((ground.x+104)/(191+196*flare))-sq(ground.y/(123+174*flare)));
        float light=ss(-.8f,.93f,.29f+.47f*cosf(ground.x*.0032f-ground.y*.0018f)+.17f*a);
        stone*=.63f+.44f*light-.43f*shadow;
        C col=mix(stone,ref,.512f+.087f*a);
        col=mix(col,color(077785),.14f);
        col*=1-.29f*shadow;
        float foot=expf(-sq((ground.x+11)/31)-sq((ground.y+17)/41));
        col*=1-.69f*foot;
        col+=rgb(.28f,.28f,.226f)*ss(.19f,.88f,wav);
        col+=rgb(.19f,.198f,.164f)*ss(.54f,.88f,b+.16f*a);
        col+=rgb(.55f,.415f,.17f)*ss(.741f,.833f,oct(ground.x*.037f+1.44f*T,ground.y*.031f+.66f*T))*light;
        pixel(frame,x,y)=col;
    }
}
static void render(float time){
    T=time;
    size_t count=(size_t)W*H;
    zTest=calloc(count,sizeof(float));zMirror=calloc(count,sizeof(float));reflection=film(W,H);
    Film main=frame;
    courtyard();
    Film back=film(W,H);memcpy(back.p,frame.p,count*sizeof(C));
    Film dancer=film(W,H),blendDancer=film(W,H);
    float *coverage=calloc(count,sizeof(float));
    static const P samples[4]={{.125f,-.375f},{-.375f,-.125f},{.375f,.125f},{-.125f,.375f}};
    frame=dancer;
    for(pass=0;pass<4;pass++){
        memset(zTest,0,count*sizeof(float));offset=samples[pass];
        performance();
        for(size_t j=0;j<count;j++)if(zTest[j]){
            blendDancer.p[j]+=.25f*dancer.p[j];
            coverage[j]+=.25f;
        }
    }
    frame=main;
    glassFloor(back);
    each(frame){
        C c=pixel(blendDancer,x,y)+pixel(frame,x,y)*(1-coverage[y*W+x]);
        float a=(x+.5f)*I,b=(y+.5f)*I;
        float shade=1-.21f*(sq((a-990)/1244)+sq((b-537)/869));
        pixel(frame,x,y)=c*shade+.014f*(rand2(x,y)-.5f);
    }
    free(zTest);free(zMirror);free(coverage);release(blendDancer);release(reflection);release(back);release(dancer);
}
