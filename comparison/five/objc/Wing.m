// Rain on a Butterfly. Two samples of structural colour per point on the cuticle.
#import "Studio.h"

typedef unsigned char Band __attribute__((ext_vector_type(8)));
typedef float Dual __attribute__((ext_vector_type(8)));
static Band *pyramid[5];
static int tw,th;
static float density;

finline Dual fromBand(Band w){return __builtin_convertvector(w,Dual);}
finline Band band(C a,C b,float l,float r){
    return (Band){channel(a.x),channel(a.y),channel(a.z),channel(l),channel(b.x),channel(b.y),channel(b.z),channel(r)};
}
finline C spectrum(float a){
    C c=rgb(21,27,77);
    c=mix(c,rgb(24,87,211),ss(-.4,.22,a));
    c=mix(c,rgb(15,195,222),ss(.14,.48,a));
    c=mix(c,rgb(9,182,95),ss(.43,.72,a));
    c=mix(c,rgb(143,172,54),ss(.68,1.06,a));
    c=mix(c,rgb(253,160,40),ss(.90,1.21,a));
    c=mix(c,rgb(171,57,19),ss(1.27,1.61,a));
    return c;
}

__attribute__((objc_root_class))
@interface Lamina
+ (void)weave:(Frame)f;
@end
@implementation Lamina
+ (void)weave:(Frame)f{
    if(pyramid[0])return;
    density=f.w>=1280?1.5f:1;
    tw=3072*density;th=2176*density;
    for(int i=0;i<5;i++)pyramid[i]=calloc((tw>>i)*(th>>i),sizeof(Band));
    for(int j=21;j>=-23;j--)for(int i=-25;i<=25;i++){
        uint32_t k=31478u+j*263u+i*4553u;
        float X=i*86+(j&1)*43 + 12*(rnd(k)-.5f) + 32*sinf(.43f*j);
        float Y=j*72+ 12*(rnd(k+6)-.5f) + 43*sinf(X*.0032+j*.26f) + 13*sinf(X*.008-j*.1f);
        if(X<-1700||X>1700||Y<-1200||Y>1320) continue;
        float W=52+9*rnd(k+1), H=159+34*rnd(k+9);
        float angle=.14*sinf(X*.004+Y*.009)+.16*(rnd(k+2)-.5);
        float curl=4*(rnd(k+3)-.5)+6*sinf(X*.009-Y*.004);
        float phase=rnd(k+11)*TAU;
        float count=3+floorf(4*rnd(k+12));
        float teeth=4+6*rnd(k+13);
        float variable=.6*noise(.008*X,.008*Y)+.4*rnd(k+14);
        float a=X*.002-Y*.0033+.75*sinf(Y*.006f+X*.002f);
        float patch=1.3f*bell((X-1.1f*Y-387.f+132*sinf(Y*.008))/240) + .95f*bell((X-.65f*Y+967.f)/184);
        float hue=.28f+.22*sinf(a)+.43*(variable-.5)+patch*.76;
        float ambient=.46f+.53f*variable + .21*rnd(k+15);
        float ribbon=(X-.68*Y-605+115*sinf(Y*.008))*.0052f;
        ambient*=1-.78f*bell(ribbon/.52f);
        float scaleDark=ss(.01,.117,rnd(k+16));
        ambient*=.18+.82*scaleDark;
        C A=spectrum(hue-.17)*ambient, B=spectrum(hue+.399)*ambient;
        C ink=mix(rgb(6,11,21),rgb(33,13,5),ss(.7,1.3,hue));
        float spacing=13+rnd(k+20)*4;
        int minx=maxi(0,(1536+X-104)*density),maxx=mini(tw,(1537+X+104)*density);
        int miny=maxi(0,(1088+Y-H)*density),maxy=mini(th,(1089+Y+39)*density);
        for(int y=miny;y<maxy;y++){
            float v=(y+.5)/density-1088-Y;
            float s=1+v/H;
            float width=W*(.45+.55*ss(.04,.77,s));
            float xc=1536+X+v*angle+curl*s*(1-s)*3;
            float row=cosf(v*2.54+phase);
            for(int x=minx;x<maxx;x++){
                float u=((x+.5)/density-xc)/width;
                float edge=fabsf(u);
                if(edge>.9999)continue;
                float ridgeIndex=u*spacing +.17f*sinf(v*.025f+u*5+phase);
                float tooth=fract(.5f*count*u+phase+.07f*sinf(16*u+phase));
                float end=9.f-27.f*u*u-26*sq(sq(sq(u))) -teeth*sq(2*tooth-1)+1.8*cosf(13*u);
                float d=fminf(end-v, (1-edge)*width);
                Band *where=pyramid[0]+y*tw+x;
                if(d<-14) continue;
                if(d<0) {
                    float attenuation=.18+.82*ss(0,14,-d);
                    *where=__builtin_convertvector(fromBand(*where)*attenuation,Band);
                    continue;
                }
                float pitch=fract(ridgeIndex);
                float ridge=bell((pitch-.61)/.183);
                float valley=bell((pitch-.26)/.167);
                float nano=.5f+.5f*cosf(v*2.08f+ridgeIndex*.46);
                float random=rnd((int)floorf(ridgeIndex)+k);
                float scratch=.65+.35*noise(ridgeIndex*.4+phase,v*.074);
                float albedo=(.74+.53*ridge-.35*valley+.093*nano+.04*row)*(.87+.2*random);
                float dome=1.f-.45*u*u-.13*u+.08*cosf(v*.067+phase);
                float rib=(.38+.62*ss(0,6,d))*(.17+.83*ss(.36,.91,s));
                float outline= .73*bell((d-1.5)/.84) + .18*bell((d-3.4)/.74);
                float relief=dome*albedo*rib*scratch;
                float glint=sq(ridge)*dome*scratch*ambient*(.4+.6*random)*(.54+.46*nano);
                float l=outline*ambient*.43+glint*.23;
                C lift=ink+rgb(219,234,224)*l;
                *where=band(lift+A*relief,lift+B*relief,180*glint+60*outline,255*random);
            }
        }
    }
    for(int i=1;i<5;i++){
        int w=tw>>i,h=th>>i;
        for(int y=0;y<h;y++)for(int x=0;x<w;x++){
            Band *a=pyramid[i-1]+2*(2*y*w+x);
            Dual m=fromBand(a[0])+fromBand(a[1])+fromBand(a[2*w])+fromBand(a[2*w+1]);
            pyramid[i][y*w+x]=__builtin_convertvector(m*.25f+.5f,Band);
        }
    }
}
@end
finline Dual sample(P pt,int level){
    int w=tw>>level;
    pt=pt*(density/(1<<level))-.5f;
    int x=(int)pt.x,y=(int)pt.y;
    float a=pt.x-x,b=pt.y-y;
    Band *row=pyramid[level]+y*w+x;
    Dual u=fromBand(row[0]),v=fromBand(row[1]),s=fromBand(row[w]),t=fromBand(row[w+1]);
    Dual top=mix(u,v,a),btm=mix(s,t,a);
    return mix(top,btm,b);
}

typedef struct {float t,baseMip,tilt,drift,roll;} Light;
finline P flutter(P at,Light L){
    float a=sinf(at.x*.003+at.y*.001+L.t*2.2f);
    float b=cosf(at.y*.0045-at.x*.0005f-L.t*2.f);
    P d=at-p(960,540);
    float tilt=.0033*d.x-.0019*d.y+L.t*2.18;
    P warp=p(.056f*d.x*sinf(tilt),14*cosf((.914*d.x-.406*d.y)*.003+L.t*1.7f));
    return p(L.drift+7*a+3*b,L.roll+8*b-3*a)-rot(warp,p(.914f,-.406f));
}
finline C wing(P at,float lens,Light L){
    P d=at-p(960,540);
    float tilt=.0033*d.x-.0019*d.y+L.t*2.18;
    float turn=sinf(tilt);
    d-=flutter(at,L);
    P uv=rot(d,p(.914f,.406f));
    uv.x+=29*sinf(uv.y*.004f);

    float depth=fabsf(.9f*d.y-.39f*d.x+150*turn);
    float softness=3.58*ss(175,760,depth)*(1-.93*lens);
    float zoom=fmaxf(softness,L.baseMip*(1-lens*.47f));
    int level=(int)zoom;
    P q=uv+p(1536,1088);
    q.x=clip(q.x,18,3054);q.y=clip(q.y,18,2158);
    Dual a=sample(q,level),b=sample(q,level+1);
    Dual m=mix(a,b,zoom-level);
    float phase=.67*turn+.54*L.tilt+.28*cosf(uv.y*.007+L.t*2.8)+.45*(m[7]/255-.5);
    C c=mix(rgb(m[0],m[1],m[2]),rgb(m[4],m[5],m[6]),ss(-.75,.75,phase));
    float glare=bell((phase-.47)/.27f);
    c*=.84+.34*ss(-1.2,.76,phase);
    c+=rgb(.69,.82,.98)*m[3]*glare*(.36+1.2*sq(m[7]/255));
    return c;
}

typedef struct {P o;float radius;P deformation;float wave;} Drop;
typedef struct {float d;P n;float radius;} Field;
finline Field shell(P at,Drop drop){
    P p0=at-drop.o;
    float l=sqrtf(.00001f+len2(p0));
    P n=p0/l;
    P second=rot(n,n),third=rot(n,second);
    float outward=dot(second,drop.deformation)+third.y*drop.wave;
    float gradient=2*dot(perp(second),drop.deformation)+3*third.x*drop.wave;
    n-=perp(n)*gradient*(.35+.65*ss(.36,.95,l/drop.radius));
    return (Field){l*(1-outward)-drop.radius,unit(n),drop.radius};
}
finline Field bridge(Field a,Field b,float width){
    float t=sat(.5f+.5f*(a.d-b.d)/width);
    return (Field){mix(a.d,b.d,t)-width*t*(1-t),mix(a.n,b.n,t),mix(a.radius,b.radius,t)};
}
finline P trail(float t){return p(266+219*t+13*sinf(t*2.7f),214+104*t+23*sinf(t*2.f+.4f));}
finline C through(P at,C base,Field s,Light L,float aa){
    float r=s.radius, rInv=1/r;
    float d=s.d*rInv;
    P n=s.n;
    float sun=dot(n,p(-.61,-.7924));
    float shade=ss(.08,.47,-sun);
    float caustic=bell((d-.107)/.092)*sq(sq(sat(-sun)));
    caustic+=.37*bell((d-.157)/.037)*sq(sat(-sun));
    C c=base*(1-(.28+.42*shade)*bell(d/(.069+.235*shade)))+rgb(104,159,141)*caustic;
    if(s.d>aa)return c;
    float u=sat(1+d);
    float h=sqrtf(fmaxf(0,1-u*u*len2(n)));
    P inward=n*r*u;
    float lens=.435+.153*sq(u)+.132*sq(sq(u))+.17*bell((h-.21)*6);
    P target=at-inward*lens;
    C submerged=(r>24)?wing(target,1,L):base;
    if(r>24 && u>.55){
        P delta=n*(2.38f*sq(u));
        float fringe=ss(.55,.86,u);
        submerged.x=mix(submerged.x,wing(target+delta,1,L).x,fringe);
        submerged.z=mix(submerged.z,wing(target-delta,1,L).z,fringe);
    }
    float margin=ss(.87,.992,u);
    float white=ss(.19,.94,sun)*ss(.02,.63,u);
    float dark=ss(.35,1,-sun)*ss(.02,.63,u);
    submerged=submerged*rgb(.98,1.086,1.097)*(.75+.39*h-.38*margin-.2*white);
    // A narrow, inverted image of the surrounding lamina under the meniscus.
    if(r>22&&u>.71){
        C internal=wing(at-inward*(.4+4.9*(u-.69)),.48,L);
        submerged=mix(submerged,internal*rgb(.57,.79,.83),ss(.71,.957,u)*.71);
    }
    C liquid=submerged+rgb(11,18,25)*(1-.7*h)+rgb(68,132,142)*sq(dark)*bell((u-.674)/.186);
    float radial=bell((u-.964)*104);
    liquid+=rgb(103,159,186)*radial*(.28+.72*sq(sun));
    float fresnel=.076+.84*sq(sq(1-h));
    P refl=n*2*u*h;
    float z=2*h*h-1;
    float sky=ss(.13,-.45,refl.y+.15*refl.x);
    C world=mix(rgb(3,10,19),rgb(111,167,205),sky);
    float gap=ss(.22,.267,refl.x+.84+refl.y*.18)*ss(1.3,.94,refl.x-.25*refl.y);
    float crown=ss(.12,.25,z)*ss(.95,.74,z)*sky*gap;
    world+=rgb(148,164,165)*crown;
    liquid=mix(liquid,world,fresnel);
    // Broad cool skylight, the broken bright window and sharp contacts of point lights.
    P g=rot(n*u,dir(-.654f+.034f*L.tilt+.018f*L.drift));
    float a=g.x+.055;
    float b=g.y+.52+.71*a*a;
    float reflect=bell(a/.436)*bell(b/.171);
    float slit=ss(.28,.255,fabsf(a)) * ss(.043,.026,fabsf(b))
        *(.42+.58*ss(.009,.023,fabsf(a+.064f)))*(.46+.54*ss(.02,.052,fabsf(a-.143f)));
    float hot=bell((a+.192)/.08)*bell((b-.004)/.052);
    float spots=bell((a+.343)/.033)*bell((b-.085)/.029)+.63*bell((a+.278)/.021)*bell((b-.133)/.022);
    liquid+=rgb(153,193,233)*(.39*reflect+.61*slit)+rgb(246,249,255)*(hot*1.71+spots*1.38);
    float inner=bell((u-.842)*43)*sq(sat(-sun));
    float rim=bell((u-.989)*72.f);
    liquid+=rgb(141,217,242)*(inner*.68+rim*(.44+.51*white));
    liquid+=rgb(249,231,189)*bell((g.x-.11)*11)*bell((g.y-.805)*27);
    return mix(c,liquid,ss(.5*aa,-.5*aa,s.d));
}

@implementation Picture
+ (void)paint:(Frame)f{
    [Lamina weave:f];
    float t=f.t;
    Light L={t,clip(log2f(f.sx*density)-.71f,0,3.89f),sinf(3.11*t+.29f),7*sinf(t*1.42f),5*cosf(1.25f*t)};
    const float tc[2]={2,3.5},rr[2]={82,104};
    Drop d[3]={0};
    float volume=139*139*139;
    P core=trail(t);
    P elasticity=p(0,0);
    float wave=0,span[2]={1,1};
    for(int i=0;i<2;i++){
        float dt=t-tc[i],r=rr[i];
        float before=cbrtf(139*139*139+(i?82*82*82:0));
        P axis=unit(trail(tc[i]+.07)-trail(tc[i]-.07));
        P other=trail(tc[i])+axis*(before+r-2)+perp(axis)*(i?13:-11);
        Light when=L;when.t=tc[i];when.drift=7*sinf(when.t*1.42f);when.roll=5*cosf(1.25f*when.t);
        other+=flutter(other,L)-flutter(other,when);
        float capture=ss(-.028,.391,dt);
        float shift=ss(-.011,.27,dt)*(1-ss(.24,.74,dt));
        core+=axis*shift*32;
        volume+=r*r*r*capture;
        other=mix(other,core,ss(0,.47,dt)*.80);
        d[i+1]=(Drop){other,r*cbrtf(fmaxf(.00001,1-capture)),p(.015,-.019)+rot(axis,axis)*capture*.17,.008};
        span[i]=26+82*ss(-.028,.195,dt)*(1-ss(.227,.42,dt));
        if(dt>0){
            float age=dt-.251;
            float wobble=ss(.10,.26,dt)*expf(-3.6*fmaxf(0,age));
            elasticity+=rot(axis,axis)*(.173f*cosf(19.1*age)*wobble);
            wave+=.056*wobble*sinf(26*age);
        }
    }
    d[0]=(Drop){core,cbrtf(volume),p(.015f,.027f)+elasticity+p(.01*cosf(6.5*t),.011*sinf(8*t)),wave+.009*sinf(t*4.5)};
    Drop mist[48];
    for(int i=0;i<48;i++){
        uint32_t seed=3149+519*i;
        P at=p(1920*rnd(seed),1080*rnd(seed+1));
        float radius=3+16*sq(rnd(seed+2));
        if(fabsf(at.y-.466f*at.x-90)<236)radius=0;
        mist[i]=(Drop){at+flutter(at,L),radius,p(.014,.024),.009};
    }
    for(int y=0;y<f.h;y++){
        float Y=(y+.5f)*f.sy;
        int list[48],count=0;
        for(int i=0;i<48;i++)if(mist[i].radius&&fabsf(mist[i].o.y-Y)<mist[i].radius*1.53)list[count++]=i;
        for(int x=0;x<f.w;x++){
            P at=p((x+.5f)*f.sx,Y);
            C c=wing(at,0,L);
            if(len2(at-core)<sq(600)||len2(at-d[1].o)<sq(173)||len2(at-d[2].o)<sq(213)){
                Field s=shell(at,d[0]);
                for(int i=0;i<2;i++) if(d[i+1].radius>4) s=bridge(s,shell(at,d[i+1]),span[i]);
                if(s.d<s.radius*.84)c=through(at,c,s,L,f.sx);
            }
            for(int i=0;i<count;i++){
                Drop dew=mist[list[i]];
                if(fabsf(dew.o.x-at.x)<dew.radius*1.57){
                    C b=through(at,c,shell(at,dew),L,f.sx);
                    c=mix(c,b,.62f);
                }
            }
            float vig=1.06-.21*sq((at.x-945)/950)-.14*sq((at.y-500)/540);
            c=c*vig + rgb(1,3,5)+(rnd(x+y*4243u)-.5f)*2.6f;
            expose(f.pixels+3*(x+y*f.w),c);
        }
    }
}
@end
