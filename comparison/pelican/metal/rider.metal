#include <metal_stdlib>
using namespace metal;

// THE LAST FERRY
// Distances are metres. +X is down the promenade. +Z is the bicycle's right.
constant float pi=3.14159265359, tau=6.28318530718;
constant float3 X=float3(1,0,0),Y=float3(0,1,0),Z=float3(0,0,1);
struct Frame {float w,h,t,dt;int tap,samples;};
// Centre-weighted short shutter and subpixel camera gate. The nominal frame time is the midpoint.
float clockPhase(Frame p){return float(p.tap)-.5*float(p.samples-1);}
float sampleClock(Frame p){ return p.t+clockPhase(p)*min(min(.000376,p.dt*.009024),p.t*.25); }
float2 gate(Frame p){return .803*(fract(.5+float2(.754877666,.569840291)*clockPhase(p))-.5);}
float spow(float f, float n){ return copysign(pow(abs(f),n),f); }
float sq(float f){return f*f;}
float pulse(float a,float b,float c,float d,float t){return smoothstep(a,b,t)*(1.-smoothstep(c,d,t));}
float hash(float p){ return fract(sin(p*12.9898+3.7)*4375.545); }
float hash2(float2 p){
    float3 t=fract(p.xyx*float3(.1031,.1030,.0973)); t+=dot(t,t.yzx+33.33);
    return fract((t.x+t.y)*t.z);
}
float noise(float2 p){
    float2 a=floor(p), b=fract(p); b=b*b*(3.-2.*b);
    return mix(mix(hash2(a),hash2(a+float2(1,0)),b.x),mix(hash2(a+float2(0,1)),hash2(a+1.),b.x),b.y);
}
float fbm(float2 p){
    float n=0.; float a=.54;
    for(int j=0;j<4;j++){n+=noise(p)*a;p=float2(1.58*p.x-1.26*p.y,1.26*p.x+1.58*p.y)+8.42;a*=.49;}
    return n;
}
float3 unit(float3 x){return x*rsqrt(max(1.e-16,dot(x,x)));}
float3 turn(float3 p, float a){return float3(p.x*cos(a)-p.y*sin(a),p.y*cos(a)+p.x*sin(a),p.z);}
float3 yaw(float3 p,float a){return float3(p.x*cos(a)-p.z*sin(a),p.y,p.z*cos(a)+p.x*sin(a));}
float3 roll(float3 p,float a){return float3(p.x,p.y*cos(a)-p.z*sin(a),p.z*cos(a)+p.y*sin(a));}
float4 bern(float v){float r=1.-v;return float4(r*r*r,3.*v*r*r,3.*v*v*r,v*v*v);}
float3 curve(float3 a,float3 b,float3 c,float3 d,float v){float4 w=bern(v);return a*w.x+b*w.y+c*w.z+d*w.w;}
float3 deriv(float3 a,float3 b,float3 c,float3 d,float v){return (b-a)*sq(1.-v)+2.*v*(1.-v)*(c-b)+(d-c)*v*v;}
float3 radial(float a){return float3(cos(a),sin(a),0);}

enum Shape : uint { BULB,CABLE,HOOP,QUILL,POUCH,UPPER,ARC,TRUNK };
enum Material : uint {
    SATIN, LACQUER, RUBBER, CHROME, BRASS, LEATHER, TYRE, IVORY, DRIVE, PAINT,
    DOWN, COVERT, INK, BEAK, SKIN, IRIS, GLASS, LIGHT, TUFT, LIP, WATER, FOAM, CRYSTAL
};
struct Patch {
    uint4 grid;             // segments, rings, vertex offset, index offset
    float4 tint;            // pigment and material
    float3 a,b,c,d;
    float4 ax,bx,m,n;
    uint kind;
};
struct Point {float3 p; float3 out;};
struct Corner { float4 q; float4 n; float4 color; };
struct Assembly {
    device Patch *parts;
    uint np,nv,ni;
    float detail;
    void add(Patch p, uint x,uint y, float3 tint, uint mat){
        x=max(3u,uint(round(float(x)*detail)));
        y=max(1u,uint(round(float(y)*detail)));
        p.grid=uint4(x,y,nv,ni);p.tint=float4(tint,float(mat));
        if(np<32000)parts[np]=p;
        np++;nv+=(x+1)*(y+1);ni+=x*y*6;
    }
    void egg(float3 o,float3 i,float3 j,float3 k,float3 c,uint mat,uint res=24,float power=1.,float taper=0.){
        Patch p={};p.kind=BULB;p.a=o;p.b=i;p.c=j;p.d=k;p.m=float4(power,taper,0.,0.);
        add(p,res,res/2,c,mat);
    }
    void blob(float3 o,float3 r,float3 c,uint mat,uint res=24,float power=1.){
        egg(o,r.x*X,r.y*Y,r.z*Z,c,mat,res,power);
    }
    void orb(float3 o,float r,float3 c,uint mat,uint res=18){
        blob(o,float3(r),c,mat,res);
    }
    void cable(float3 a,float3 b,float3 c,float3 d,float4 r,float3 tint,uint mat=SATIN,uint n=16,uint h=12,float3 ref=Z,float squash=1.){
        Patch p={};p.kind=CABLE;p.a=a;p.b=b;p.c=c;p.d=d;p.ax=float4(ref,squash);p.m=r;
        add(p,n,h,tint,mat);
    }
    void line(float3 a,float3 b,float r,float3 tint,uint mat=SATIN,uint n=12){
        float3 axis=abs(unit(b-a).z)>.93 ? Y:Z;
        cable(a,mix(a,b,.333333),mix(a,b,.666667),b,float4(r),tint,mat,n,1,axis);
    }
    void arc(float3 o,float3 u,float3 v,float R,float r,float rz,float lo,float hi,float3 tint,uint mat=SATIN,uint n=96,uint m=10){
        Patch p={};p.kind=HOOP;p.a=o;p.b=u;p.c=v;p.d=unit(cross(u,v));p.m=float4(R,r,rz,lo);p.n.x=hi;
        add(p,m,n,tint,mat);
    }
    void ring(float3 o,float R,float r,float rz,float3 tint,uint mat=SATIN,uint n=96,uint m=10){
        arc(o,X,Y,R,r,rz,0.,tau,tint,mat,n,m);
    }
    // width vectors describe the shaft's local fan at each end. Length and camber are independent.
    void feather(float3 a,float3 b,float3 c,float3 d,float3 left,float3 right,float thick,float3 tint,uint mat,float shape=0.,float asym=0.,uint n=14,uint h=16){
        Patch p={};p.kind=QUILL;p.a=a;p.b=b;p.c=c;p.d=d;
        p.ax=float4(left,thick);p.bx=float4(right,asym);p.m.x=shape;
        add(p,n,h,tint,mat);
    }
    void jaw(float3 a,float3 b,float3 c,float3 d,float3 across,float3 up,float4 widths,float4 depths,float3 tint,uint mat,bool top){
        Patch p={};p.kind=top?UPPER:POUCH;p.a=a;p.b=b;p.c=c;p.d=d;
        p.ax=float4(across,0.);p.bx=float4(up,0.);p.m=widths;p.n=depths;
        add(p,60,68,tint,mat);
    }
};
// The pulse travels along the wall. The upper lip overtakes the swell and falls toward the road.
float3 crestPoint(float x,float v,float t,float n){
    float age=t-2.979-.023*x+.018*sin(x*5.41+n);
    float birth=smoothstep(-.087,.049,age);
    float near=exp(-sq(x*.671));
    float rise=max(0.,6.592*age-6.78*age*age);
    float arc=rise*(.396+.971*near);
    float profile=.744+.141*sin(x*5.18+n)+.119*sin(x*9.42+2.16)+.065*sin(x*29.+t*4.);
    float height=.158+birth*(.279+arc*profile)*exp(-sq(x*.397));
    float turn=smoothstep(.31,.78,age);
    float chop=sin(11.2*x+2.61*v+4.26*n)*.063+sin(31.66*x+7.13*v)*.022;
    float drift=-.839-2.67*(t-3.)+.023*n;
    float3 out;
    out.x=drift+x*(.86+.18*v)+.269*rise*v*v*(x*.36+chop*1.31);
    out.y=.039+height*v+chop*v*v-.197*turn*v*v;
    out.z=-2.494+.504*sqrt(v)+.412*turn*pow(v,4.)-.206*n+.051*chop;
    return out;
}

// A continuous loft from the saddle through the shoulder and into the head.
// Profiles are cubic sections (height, back, breast, half-breadth).
float4 section(float4 a,float4 b,float4 c,float4 d,float v){
    float4 w=bern(v);
    return a*w.x+b*w.y+c*w.z+d*w.w;
}
Point trunk(float3 o,float3 head,float u,float v){
    float4 r;
    float t=v*4.;
    if(t<1.)r=section(float4(-.462,-.001,.001,.001),float4(-.462,-.489,.357,.301),
        float4(-.29,-.796,.706,.425),float4(-.073,-.809,.772,.43),t);
    else if(t<2.)r=section(float4(-.073,-.809,.772,.43),float4(.142,-.822,.838,.435),
        float4(.383,-.597,.747,.352),float4(.405,-.183,.718,.287),t-1.);
    else if(t<3.)r=section(float4(.405,-.183,.718,.287),float4(.416,.024,.703,.254),
        float4(.461,.249,.674,.231),float4(.571,.292,.703,.221),t-2.);
    else r=section(float4(.571,.292,.703,.221),float4(.663,.328,.727,.21),
        float4(.749,.349,.723,.181),float4(.79,.425,.673,.141),t-3.);
    float a=tau*u,rx=(r.z-r.y)*.5,mid=(r.z+r.y)*.5;
    float3 c=o+float3(mid,r.x,0.);
    c+=(head-o-float3(.568,.735,0.))*smoothstep(.322,.972,v);
    float taper=1.+.087*cos(a)*smoothstep(.236,.616,v);
    float3 radial=float3(rx*cos(a),0.,r.w*sin(a)*taper);
    return {c+radial,radial};
}

Point evalPatch(thread const Patch &p,float u,float v){
    float a=tau*u,ca=cos(a),sa=sin(a),q=pi*(v-.5);
    float3 mid,dir,side,out;
    if(p.kind==TRUNK)return trunk(p.a,p.b,u,v);
    if(p.kind==ARC){
        float3 wave=crestPoint((u-.5)*6.94,v,p.a.x,p.a.y);
        return {wave,Z};
    }
    if(p.kind==BULB){
        float h=spow(sin(q),p.m.x);
        float w=pow(max(.0000001,cos(q)),p.m.x)*(1.+p.m.y*h);
        out=p.c*h+w*(p.b*spow(ca,p.m.x)+p.d*spow(sa,p.m.x));
        return {p.a+out,out};
    }
    if(p.kind==HOOP){
        float aa=mix(p.m.w,p.n.x,v);
        mid=cos(aa)*p.b+sin(aa)*p.c;
        out=p.m.y*ca*mid+p.m.z*sa*p.d;
        return {p.a+p.m.x*mid+out,out};
    }
    mid=curve(p.a,p.b,p.c,p.d,v);
    dir=unit(deriv(p.a,p.b,p.c,p.d,v));
    if(p.kind==UPPER||p.kind==POUCH){
        float width=dot(p.m,bern(v)),depth=dot(p.n,bern(v));
        float y=sa;
        float s=sin(pi*v);
        if(p.kind==POUCH){
            y=sa<0.? -pow(-sa,.72)*(1.+.014*sin(14.*a+v*4.)*s):sa*.075;
            width*=1.-.06*sa;
        } else {
            y=sa>0. ? pow(sa,1.86)+.135*pow(sa,29.):sa*.115;
        }
        out=ca*width*p.ax.xyz+y*depth*p.bx.xyz;
        return {mid+out,out};
    }
    if(p.kind==QUILL){
        side=mix(p.ax.xyz,p.bx.xyz,v);
        side-=dot(side,dir)*dir;
        float3 up=unit(cross(dir,side));
        float w=pow(max(.000001,sin(pi*v)),mix(.52,.34,p.m.x))*(1.19-.45*v+p.m.x*(1.1*v-.47));
        float rib=p.bx.w;
        float edge=ca*(1.+rib*ca)*w;
        out=side*edge+up*p.ax.w*(sa*w*(.74+.46*pow(abs(sa),8.))+.52*w*ca*ca);
        return {mid+out,side*ca+up*p.ax.w*sa};
    }
    float3 ii=unit(cross(dir,p.ax.xyz));
    float3 jj=unit(cross(ii,dir));
    out=dot(p.m,bern(v))*(ii*ca+jj*sa*p.ax.w);
    return {mid+out,out};
}
kernel void tessellate(device const Patch *parts [[buffer(1)]], device Corner *vv [[buffer(3)]],device uint *ii [[buffer(4)]],
    uint id [[threadgroup_position_in_grid]], uint j [[thread_index_in_threadgroup]]){
    Patch p=parts[id];
    uint m=p.grid.x,n=p.grid.y;
    uint stride=m+1;
    for(uint k=j;k<stride*(n+1);k+=64){
        uint a=k%stride,b=k/stride;
        float u=float(a)/m,v=float(b)/n;
        Point x=evalPatch(p,u,v);
        float du=.0015,dv=.0015;
        float t=clamp(v,.0006,.9994);
        float3 U=evalPatch(p,u+du,t).p-evalPatch(p,u-du,t).p;
        float3 V=evalPatch(p,u,min(t+dv,1.)).p-evalPatch(p,u,max(t-dv,0.)).p;
        float3 N=unit(cross(V,U)*65536.);
        if(dot(N,x.out)<0.)N=-N;
        uint z=p.grid.z+k;
        vv[z]={float4(x.p,u),float4(N,v),p.tint};
        if(a==m||b==n)continue;
        uint i=p.grid.w+6*(a+b*m);
        ii[i]=z;ii[i+1]=z+stride;ii[i+2]=z+1;
        ii[i+3]=z+1;ii[i+4]=z+stride;ii[i+5]=z+stride+1;
    }
}

// Cadence and motion. Wheels and chain advance on the same unwrapped angle.
constant float wheelR=.395, chainR=.091, sprocketR=.0364;
constant float3 crank=float3(-.102,.434,0.), rear=float3(-.748,wheelR,0.), front=float3(.715,wheelR,0.);
float cycle(float t){
    return .76+tau*(t*.957-.092*smoothstep(3.,3.65,t)+.055*smoothstep(4.02,5.37,t))+.021*sin(2.*tau*t*.957);
}
float road(float t){return cycle(t)*(chainR/sprocketR)*wheelR;}
float3 pedal(float t,float side){return crank+side*(.211*radial(-cycle(t))+.154*Z);}
struct Camera{float3 o,r,u,f;float focal,wh,focus;};
Camera camera(Frame p){
    p.t=sampleClock(p);
    float open=smoothstep(0.,4.85,p.t);
    float crest=pulse(2.56,3.65,4.,5.48,p.t);
    float dist=6.32+.98*open+crest*1.66;
    float span=3.138+.035*open+.589*crest;
    float angle=.55*(1.-open)+.032*open+.069*crest;
    float3 aim=float3(.067-.085*crest,1.339+.352*crest,0.);
    float3 pos=aim+yaw(Z,-angle)*dist-Y*(.127+.173*open+.123*crest);
    float3 f=unit(aim-pos),r=unit(cross(f,Y)),u=cross(r,f);
    return {pos,r,u,f,dist/span,p.w/p.h,dist};
}
constant float3 key=float3(.576,.386,-.739);
float3 sunSpace(float3 p){
    float3 d=unit(key),r=unit(cross(Y,d)),u=cross(d,r);
    p-=float3(0,1.45,0);
    return float3(dot(p,r)/2.45,dot(p,u)/2.45,.5-dot(p,d)/9.);
}

constant float3 red=float3(.88,.078,.061), gold=float3(.96,.66,.27),silver=float3(.74,.84,.89),iron=float3(.17,.19,.211), tar=float3(.116,.115,.124);
constant float3 leather=float3(.40,.155,.067), cream=float3(.997,.831,.584);
constant float3 pearl=float3(.997,.978,.919),blacktip=float3(.119,.162,.219);
void wheel(thread Assembly &s,float3 hub,float t,bool aft){
    float spin=-cycle(t)*chainR/sprocketR;
    // Rolled steel rims, two-tone balloon tyres, longitudinal tread & polished shoulders.
    s.ring(hub,.364,.031,.030,tar,TYRE,152,24);
    s.ring(hub,.331,.0125,.0195,silver,CHROME,152,14);
    for(float z=-1.;z<=1.;z+=2.){
        s.ring(hub+z*.024*Z,.352,.0134,.0065,cream,IVORY,152,12);
        s.ring(hub+z*.030*Z,.359,.0015,.0014,leather,SATIN,152,6);
        s.ring(hub+z*.019*Z,.331,.0025,.002,gold,BRASS,136,6);
        s.ring(hub+z*.035*Z,.032,.005,.006,silver,CHROME,44,12);
        s.blob(hub+z*.035*Z,float3(.030,.030,.0055),iron,CHROME,28,.65);
        s.line(hub+z*.059*Z,hub+z*.08*Z,.0173,silver,CHROME,6);
        s.orb(hub+z*.080*Z,.0137,gold,BRASS);
    }
    for(int j=0;j<32;j++){
        float a=spin+j*tau/32.;
        float z=(j%2==0?1.:-1.);
        float3 u=radial(a+((j&2)?1.12:-1.12)),v=radial(a);
        float3 h=hub+.0325*u+.033*z*Z, b=hub+v*.323;
        s.line(h,b,.00148,float3(.631,.687,.696),CHROME,6);
        s.line(b-v*.012,b,.0037,gold,BRASS,7);
    }
    // Amber marker on a pair of spokes carries the true rotation through the repeating lace.
    float3 marker=radial(spin+(aft?2.91:1.092));
    float3 rider=hub+.232*marker;
    s.egg(rider,.021*marker,.041*cross(Z,marker),.007*Z,silver,CHROME,18,.55);
    s.egg(rider+.002*Z,.017*marker,.035*cross(Z,marker),.007*Z,float3(.947,.411,.065),LACQUER,20,.62);
    float3 va=radial(spin+pi/32.);
    s.line(hub+.289*va,hub+.321*va,.0048,iron,RUBBER,8);
    s.line(hub+.284*va,hub+.295*va,.0053,gold,BRASS,8);
    s.line(hub-.070*Z,hub+.070*Z,.0198,silver,CHROME,24);
    // Lacquered mudguard and raised gilt seam, with a rounded profile and wire stays.
    float start=aft?.94:.756,end=aft?3.32:2.94;
    s.arc(hub,X,Y,.422,.009,.041,start,end,red,LACQUER,90,18);
    s.arc(hub,X,Y,.431,.0019,.004,start,end,gold,BRASS,88,7);
    for(float z=-1.;z<=1.;z+=2.){
        s.arc(hub+z*.040*Z,X,Y,.421,.0025,.0025,start,end,silver,CHROME,88,6);
        float a=aft?2.937:2.647;
        s.line(hub+z*.056*Z,hub+.42*radial(a)+z*.034*Z,.0044,silver,CHROME,8);
    }
    if(aft){
        float3 o=hub+.436*radial(3.11);
        s.blob(o,float3(.021,.041,.025),iron,CHROME);
        s.blob(o-.012*X,float3(.018,.034,.022),float3(.982,.094,.053),LACQUER);
    }
}
float3 chainPoint(float d){
    float3 l=crank-rear;
    float angle=atan2(l.y,l.x);
    float delta=asin((chainR-sprocketR)/length(l)),run=length(l)*cos(delta);
    float upper=angle+delta+pi*.5,lower=angle-delta-pi*.5;
    float turnA=(upper-lower)*chainR, turnB=tau*sprocketR-(upper-lower)*sprocketR;
    d=fract(d/(2.*run+turnA+turnB))*(2.*run+turnA+turnB);
    if(d<run)return rear+sprocketR*radial(upper)+d*radial(upper-.5*pi);
    d-=run;
    if(d<turnA)return crank+chainR*radial(upper-d/chainR);
    d-=turnA;
    if(d<run)return crank+chainR*radial(lower)+d*radial(lower-.5*pi);
    return rear+sprocketR*radial(lower-(d-run)/sprocketR);
}
void transmission(thread Assembly &s,float t){
    float spin=cycle(t);
    // 40:16. Each roller has two alternating plates and a polished rivet.
    float l=length(crank-rear),da=asin((chainR-sprocketR)/l);
    float pitch=(2.*l*cos(da)+(pi+2.*da)*chainR+(pi-2.*da)*sprocketR)/118.;
    float3 plane=Z*.054;
    for(int j=0;j<118;j++){
        float d=j*pitch+spin*chainR;
        float3 u=chainPoint(d)+plane,v=chainPoint(d+pitch)+plane;
        s.line(u,v,.0052,j%2?iron:tar,DRIVE,7);
        s.line(u+Z*.005,v+Z*.005,.0031,j%2?iron:silver*.75,DRIVE,6);
        s.orb(u+Z*.008,.00259,gold,BRASS,8);
    }
    s.ring(rear+plane,.030,.0057,.006,gold,BRASS,44,9);
    s.ring(crank+plane,.082,.008,.0047,silver,CHROME,84,12);
    s.ring(crank+plane+.004*Z,.081,.0029,.0015,gold,BRASS,84,8);
    for(int j=0;j<5;j++){
        float3 dir=radial(-spin+j*tau/5.);
        s.egg(crank+plane+.049*dir,.041*dir,.011*cross(Z,dir),.005*Z,silver,CHROME,18,.68);
        s.orb(crank+plane+.069*dir+.005*Z,.0047,iron,CHROME,10);
    }
    s.line(crank-.085*Z,crank+.085*Z,.0237,silver,CHROME,26);
    for(float side=-1.;side<=1.;side+=2.){
        float3 ax=side*radial(-spin),pin=crank+side*.081*Z;
        float3 b=pedal(t,side),h=pin+.211*ax;
        s.egg((pin+h)*.5,.119*ax,.015*cross(Z,ax),.010*Z,silver,CHROME,24,.62);
        s.orb(pin+side*.012*Z,.0109,gold,BRASS,12);
        s.line(h,b+side*.073*Z,.009,silver,CHROME,16);
        s.blob(b,float3(.06,.014,.066),tar,RUBBER,18,.30);
        s.blob(b+side*.065*Z,float3(.061,.013,.0048),silver,CHROME,18,.36);
        s.blob(b+side*.069*Z,float3(.033,.007,.0029),float3(1.,.503,.067),LACQUER,16,.3);
        s.orb(b+side*.074*Z,.0067,iron,CHROME,10);
    }
}
void bicycle(thread Assembly &s,float t){
    wheel(s,front,t,false);wheel(s,rear,t,true);
    float3 seat= float3(-.265,.968,0.), head=float3(.448,1.007,0.), fork=float3(.508,.836,0.);
    float3 postaxis=unit(seat-crank),steer=unit(head-fork);
    // Brazed lugs and ferrules.
    s.line(crank,seat+.017*postaxis,.0284,red,LACQUER,22);
    s.line(crank,fork,.0323,red,LACQUER,22);
    s.line(seat,head,.0252,red,LACQUER,22);
    s.line(fork-.020*steer,head+.012*steer,.038,red,LACQUER,24);
    s.line(fork-.031*steer,fork-.012*steer,.042,silver,CHROME,20);
    s.line(head+.003*steer,head+.027*steer,.042,gold,BRASS,22);
    s.line(head+.026*steer,head+.054*steer,.034,silver,CHROME,22);
    s.line(seat+.011*postaxis,seat+.042*postaxis,.033,gold,BRASS,22);
    s.line(seat+.038*postaxis,seat+.16*postaxis,.020,silver,CHROME,22);
    s.line(crank-.036*Z,crank+.036*Z,.044,red,LACQUER,24);
    for(float side=-1.;side<=1.;side+=2.){
        float3 r=rear+side*.053*Z,v=front+side*.050*Z;
        s.line(r,crank+side*.025*Z,.0147,red,LACQUER,14);
        s.line(r,seat+side*.018*Z,.0123,red,LACQUER,14);
        s.cable(fork+side*.02*Z,fork+.042*Y+side*.066*Z,v-.165*X+.044*Y,v,float4(.026,.026,.017,.012),red,LACQUER,18,27,Z);
        s.orb(v,.02,silver,CHROME,14);
        s.orb(r,.02,red,LACQUER,14);
        s.line(seat+X*.07+side*.025*Z,head-X*.052+side*.025*Z,.00172,gold,BRASS,7);
        float3 dv=unit(fork-crank);
        s.line(crank+.078*dv+side*.0321*Z,fork-.08*dv+side*.0321*Z,.00185,gold,BRASS,7);
        s.line(fork-.12*dv,fork-.112*dv,.033,gold,BRASS,18);
    }
    // Sprung leather saddle with twin rails & copper studs.
    float3 o=float3(-.302,1.151,0);
    for(float z=-1.;z<=1.;z+=2.){
        float3 rail=o-.044*Y+.069*z*Z;
        s.cable(rail-.108*X,rail-.10*Y-.135*X,rail-.054*Y+.064*X,rail+.139*X-Z*.048*z,float4(.006),silver,CHROME,9,18);
        for(int j=0;j<4;j++)s.arc(rail-.087*X-.012*j*Y,X,Z,.025,.004,.004,0,tau,silver,CHROME,16,6);
        for(int j=0;j<5;j++)s.orb(o+X*(-.128+j*.039)+z*Z*(.115-.0031*j*j),.0065,gold,BRASS,10);
    }
    s.egg(o,.123*Z,.175*X,.045*Y,leather,LEATHER,36,.66,-.42);
    s.blob(o+.129*X,float3(.096,.034,.061),leather,LEATHER,22,.69);
    // Swept bars, bell, brake cable, textured grips.
    float3 bar=head+.195*steer+.075*X;
    s.cable(head,head+.233*steer,bar-.083*X,bar,float4(.022,.022,.021,.023),silver,CHROME,20,23);
    s.line(bar-.036*Z,bar+.036*Z,.032,gold,BRASS,20);
    for(float side=-1.;side<=1.;side+=2.){
        float3 handle=bar-.074*X+.081*Y+side*.290*Z;
        s.cable(bar,bar+.326*Z*side-.015*Y,handle+.144*X,handle,float4(.013),silver,CHROME,16,25,Y);
        float3 k=unit(float3(-1.,.156,side*.164));
        s.line(handle,handle+.155*k,.020,leather,LEATHER,18);
        for(int j=0;j<=8;j++)s.line(handle+.0188*j*k,handle+(.0188*j+.0048)*k,.0209,j==0||j==8?gold:leather*.82,j==0||j==8?BRASS:LEATHER,16);
        s.orb(handle+.153*k,.0197,gold,BRASS,16);
        s.cable(handle+.007*X,handle-.055*Y-.012*X,handle+.085*k-.070*Y,handle+.12*k-.075*Y,float4(.008,.007,.004,.007),silver,CHROME,10,12,Z);
        s.cable(handle,bar+.217*X-.148*Y+.26*side*Z,head+.162*X-.223*Y-.05*side*Z,fork+.056*side*Z,float4(.0032),tar,RUBBER,8,26,Y);
    }
    float3 bell=bar+.163*Z+.045*Y;
    s.line(bell-.045*Y,bell,.015,iron,CHROME);
    s.blob(bell,float3(.037,.025,.037),gold,BRASS,28,.82);
    s.orb(bell+.026*Y,.006,iron,CHROME,14);
    transmission(s,t);
}

// A calm rolling cadence, the jolt, a catch of breath and a very deliberate chin lift.
struct Bird {
    float t,a,lean,shock,gust,proud,wobble,lift,bob,cant,turnHead,beakOpen,blink;
    float3 body,head;
    float3 axis(float3 v){return yaw(turn(v,cant),turnHead);}
    float3 h(float3 p){return head+axis(p);}
};
Bird acting(float t){
    Bird b={};
    b.t=t;b.a=cycle(t);
    b.shock=pulse(3.025,3.215,3.26,3.78,t);
    b.gust=pulse(2.997,3.195,3.43,4.59,t);
    b.proud=smoothstep(4.38,5.29,t);
    b.lift=pulse(3.095,3.665,3.984,4.983,t);
    b.wobble=b.gust*sin((t-3.035)*12.6)*exp(-.7*max(t-3.1,0.));
    b.bob=.0105*sin(2.*b.a+.28)+.0045*sin(4.17*t);
    b.lean=.031*sin(b.a-.4)+.127*b.wobble;
    b.body=float3(-.332-.048*b.shock+.019*b.proud+.014*cos(b.a),1.614+b.bob+.034*b.lift-.031*b.shock,.6*b.lean);
    b.head=float3(.236+.022*sin(b.a-.93)+.023*sin(t*2.2)-.166*b.shock-.049*b.lift+.026*b.proud,
        2.351+b.bob+.008*sin(t*4.4)+.060*b.proud-.073*b.shock+.072*b.lift,
        b.lean*1.87+.017*cos(3.22*t));
    b.cant=-.022+.022*sin(2.*b.a-.42)+.029*sin(3.6*t)-.081*pulse(1.94,2.57,2.83,3.145,t)
        +.114*b.shock-.072*b.wobble-.063*b.lift+.164*b.proud;
    b.turnHead=.021+.102*pulse(.0,.645,1.166,1.99,t)-.111*pulse(2.48,2.97,3.13,3.76,t)+.084*b.lift;
    b.beakOpen=.012+.104*pulse(3.14,3.329,3.49,3.933,t)+.024*pulse(4.55,4.77,4.82,5.04,t);
    b.blink=1.-.969*(pulse(.942,1.013,1.037,1.115,t)+pulse(3.035,3.124,3.193,3.28,t)+pulse(4.67,4.75,4.79,4.918,t));
    return b;
}
constant float3 ochre=float3(.96,.493,.088),apricot=float3(1.,.664,.19),sunset=float3(.89,.272,.087),coral=float3(.808,.156,.111);
void leg(thread Assembly &s,thread Bird &b,float side){
    float3 foot=pedal(b.t,side);
    float pitch=-.082+.15*side*sin(b.a-.8)+.08*b.wobble;
    float3 toe=yaw(turn(X,pitch),side*.233),up=roll(turn(Y,pitch),side*.285);
    float3 root=foot+Y*.048-toe*.105;
    float3 hip=b.body+float3(.299,-.338,.164*side);
    float3 axis=unit(root-hip);
    float L=distance(root,hip);
    float3 hock=hip+axis*(.52*L)+unit(cross(axis,Z))*sqrt(max(.009,.558*.558-.25*L*L));
    hock.z=.185*side+b.lean*.12;
    float3 f=unit(hock-hip),g=unit(root-hock);
    s.cable(hip,mix(hip,hock,.45)+.016*X,mix(hip,hock,.85),hock,float4(.07,.046,.024,.036),ochre,SKIN,20,20);
    s.orb(hock,.038,ochre,SKIN,22);
    s.cable(hock,hock+g*.086,mix(hock,root,.86),root,float4(.031,.026,.021,.032),ochre,SKIN,18,16);
    for(int i=0;i<12;i++){
        float3 pt=mix(hock,root,.058+i*.075);
        float r=.0308-.0056*sin((i+.55)*pi/12.);
        s.line(pt,pt+.004*g,r,ochre*.887,SKIN,14);
    }
    // Short, downy feathers taper from body to the bare part of the leg.
    float3 u=unit(cross(f,Z)),v=unit(cross(f,u));
    float3 top=mix(hip,hock,.066)-.003*Y;
    s.egg(top,.142*u,.225*f,.123*v,pearl*.978,DOWN,34,1.,-.32);
    for(int i=0;i<15;i++){
        float a=i*tau/15.;float3 face=u*cos(a)+v*sin(a),around=v*cos(a)-u*sin(a);
        float3 begin=top+.119*face;
        s.feather(begin-.054*f,begin+.064*f+.016*face,top+.19*f+.077*face,
            top+(.206+.049*hash(885.+i))*f+.051*face,around*.052,around*.04,.016,pearl*(.93+.07*hash(73.+i)),COVERT,.14,0.,10,10);
    }
    s.blob(root,float3(.046,.033,.038),ochre,SKIN,18);
    s.egg(foot+Y*.037,toe*.112,up*.026,unit(cross(toe,up))*.078,ochre,SKIN,28,.82);
    // Four toes. The low sails of skin share their edges with the neighbouring toes.
    for(int k=0;k<4;k++){
        float polar=(k-1.5)/1.5;
        float3 v0=root+.017*toe-.005*up+polar*Z*.025;
        float3 v1=root+(.261-.048*sq(polar))*toe+polar*.127*unit(cross(toe,up))-.044*up;
        float3 mid=mix(v0,v1,.51)+.022*up;
        s.cable(v0,mid,v1+.057*up,v1,float4(.024,.019,.017,.011),apricot*.974,SKIN,14,14,Z,.834);
        s.cable(v1,v1+.011*toe,v1+.015*toe-.013*up,v1+.014*toe-.022*up,float4(.009,.007,.004,.0001),float3(.532,.305,.136),SKIN,10,8,Z);
        if(k<3){
            float3 off=Z*.027;
            s.feather(v0+.008*Z,mid-.031*toe+.016*Z,v1-.042*toe+.038*up+off,v1-.011*toe+off+.004*up,
                Z*.032,unit(cross(toe,up))*.082,.011,sunset,SKIN,.94,0,16,16);
        }
    }
}
void bill(thread Assembly &s,thread Bird &b){
    float3 along=b.axis(X),up=b.axis(Y),across=b.axis(Z);
    float open=b.beakOpen;
    float3 a=b.h(float3(.136,-.022,0)),d=b.h(float3(1.356,-.123,0));
    float3 p=b.h(float3(.387,-.083,0)),q=b.h(float3(1.093,-.139,0));
    // Rounded maxilla with a longitudinal culmen and the downcurved nail at its end.
    s.jaw(a,p,q,d,across,up,float4(.219,.186,.093,.039),float4(.141,.118,.077,.031),apricot,BEAK,true);
    float3 e=d-up*(open+.013);
    float3 p1=p-up*(.018+.196*open),q1=q-up*(.016+.77*open);
    float sway=.007*sin(2.*b.a-1.44)+b.gust*.028*sin(18.*b.t)+.017*b.shock;
    float4 bag=float4(.081,.443+sway,.161+sway,.004);
    s.jaw(a-.007*up,p1,q1,e,across,up,float4(.204,.225,.107,.037),bag,ochre,SKIN,false);
    s.jaw(a-.007*up,p1-.011*up,q1-.008*up,e,across,up,float4(.208,.205,.087,.037),float4(.018,.016,.015,.006),float3(.253,.055,.047),LIP,true);
    for(float side=-1.;side<=1.;side+=2.){
        float3 v=side*across;
        s.cable(a+.212*v-.003*up,p+.192*v-.013*up,q+.096*v-.010*up,d+.035*v-.005*up,
            float4(.021,.011,.008,.008),float3(.412,.076,.033),LIP,14,42,across);
        s.cable(a+.204*v-.016*up,p1+.224*v-.009*up,q1+.107*v,e+.031*v,
            float4(.019,.014,.010,.005),sunset,BEAK,12,38,across);
        s.cable(a+.217*v+.005*up,p+.190*v+.001*up,q+.094*v+.003*up,d+.034*v,
            float4(.019,.014,.009,.004),float3(1.,.741,.246),BEAK,12,42,across);
        s.egg(b.h(float3(.401,.004,.139*side)),.036*along,.005*up,.009*v,float3(.455,.167,.063),LIP,18);
    }
    s.cable(d-.037*along+.011*up,d+.043*along+.021*up,d+.064*along-.048*up,d+.011*along-.081*up,
            float4(.029,.039,.028,.0004),coral,BEAK,26,23,across,1.16);
}
void eyes(thread Assembly &s,thread Bird &b,float side){
    float3 across=b.axis(Z)*side,along=b.axis(X),up=b.axis(Y);
    float3 base=b.h(float3(.123,.051,.229*side));
    float3 out=unit(across+.358*along+.154*up);
    float3 h=unit(along-.358*across),v=unit(cross(out,h))*side;
    float alert=.013*b.shock+.011*b.lift;
    // Malar patch and orange scalloped eyering.
    s.egg(base+.045*h-.022*v-.016*out,.145*h,.104*v,.042*out,ochre,SKIN,42,.96);
    s.egg(base-.023*out,.113*h,.111*v,.050*out,float3(1.,.768,.379),SKIN,42);
    float g=b.blink;
    float3 iris=float3(.129,.704,.729);
    float3 e=base+.024*out;
    s.egg(e,.088*h,.088*v*(.43+.57*g),.026*out,sunset,SKIN,40);
    s.egg(e+.008*out,.083*h,.078*v*g,.024*out,float3(.125,.084,.096),GLASS,44);
    s.egg(e+.015*out,.076*h,.071*v*g,.025*out,float3(1.,.944,.744),IVORY,42);
    float aim=.016+.007*sin(2.1*b.t)+.003*b.proud-.036*pulse(2.76,3.15,3.48,4.074,b.t);
    float3 o=e+.023*out+h*aim+v*g*(-.006+.011*b.gust-.007*b.proud-.006*sin(2.4*b.t));
    s.egg(o,.055*h,.056*v*g,.029*out,float3(.041,.056,.092),GLASS,42);
    s.egg(o+.006*out,.049*h,.050*v*g,.028*out,iris,IRIS,42);
    s.egg(o+.015*out,.036*h,.038*v*g,.025*out,float3(.024,.032,.062),GLASS,40);
    s.egg(o+.039*out+.012*h+.020*v*g,.012*h,.012*v*g,.004*out,float3(1.,.99,.947),LIGHT,18);
    s.egg(o+.039*out-.019*h-.011*v*g,.0042*h,.0042*v*g,.002*out,float3(.809,.964,1.),LIGHT,12);
    float3 brow=base+v*(.085+alert)-.013*h+.016*out;
    s.cable(brow-.128*h-.055*v,brow-.067*h+.061*v,brow+.037*h+(.063-.022*b.proud)*v,
        brow+.11*h-.021*v,float4(.002,.031,.023,.004),pearl,TUFT,16,22,out);
    float3 ridge=e+.026*out;
    s.cable(ridge-.085*h,ridge-.057*h+.107*g*v,ridge+.065*h+.097*g*v,ridge+.084*h,
        float4(.006,.007,.006,.002),float3(.242,.111,.059),LIP,12,22,out);
}
void skull(thread Assembly &s,thread Bird &b){
    float3 f=b.axis(X),up=b.axis(Y),z=b.axis(Z);
    s.egg(b.head,.303*f,.274*up,.265*z,pearl,DOWN,64);
    s.egg(b.head-.076*up-.048*f,.273*f,.218*up,.235*z,pearl,DOWN,52);
    // Loose crown feathers, paler near the cheeks, thrown back individually by the sea breeze.
    for(int j=0;j<41;j++){
        float r=hash(74.+j),m=hash(37.+j);
        float angle=1.29*(float(j%14)/13.-.5)*2.;
        float height=float(j/14);
        float3 n=cos(angle)*up+sin(angle)*z,lat=cos(angle)*z-sin(angle)*up;
        float puff=b.gust*(.061+.042*sin(21.*b.t-19.*r+angle));
        float3 root=b.head+n*(.214+.023*height)-f*(.009+.037*height);
        float3 tip=root-f*(.208+.081*r+.014*height)+n*(puff-.02-.066*height+.041*m)+.035*up;
        float3 c=mix(root,tip,.35)+n*(.083-.014*height),d=mix(root,tip,.70)+n*(.035+.022*m);
        s.feather(root,c,d,tip,.060*lat,.047*lat,.018,
          mix(pearl,float3(.996,.794,.389),(.34+.32*m)*max(0.,cos(angle*1.07))),TUFT,.03,0.,12,15);
    }
    // A fringe of fine silk at the crown hides the roots of the wind-swept plumes.
    for(int i=0;i<119;i++){
        float a=hash(308.+i),d=hash(74.+i),e=hash(439.+i);
        float phi=(i/118.-.5)*3.112;
        float latitude=.098+.373*a;
        float3 radial=unit(cos(phi)*up+sin(phi)*z);
        float3 tan=unit(cos(phi)*z-sin(phi)*up);
        float3 n=unit(radial*cos(latitude)-f*sin(latitude));
        float3 root=b.head+.241*n;
        float3 slope=unit(-f*cos(latitude)-radial*sin(latitude));
        float lift=.024*b.gust*(1.+sin(19.*b.t+7.*a));
        float3 tip=root+(.089+.067*e)*slope+(.013+.029*d+lift)*n-.029*up;
        s.feather(root,mix(root,tip,.334)+.027*n,mix(root,tip,.771)+.014*n,tip,
            .024*tan,.014*tan,.0054,pearl*(.949+.051*d),TUFT,.12,.051,9,10);
    }
    eyes(s,b,1.);eyes(s,b,-1.);bill(s,b);
}

void torso(thread Assembly &s,thread Bird &b){
    float3 o=b.body;
    float3 f=turn(X,.079+.045*b.wobble),u=roll(turn(Y,.079+.045*b.wobble),-.035*sin(b.a)),z=unit(cross(f,u));
    Patch body={};body.a=o;body.b=b.head;body.kind=TRUNK;s.add(body,97,85,pearl,DOWN);
    // Tail converges to the narrow rump and then opens into a little fan.
    for(int k=0;k<15;k++){
        float a=(k-7.)/7.,h=hash(k+904.);
        float3 from=o-.436*f+.112*u+.139*a*z;
        float3 to=o-(.984-.127*a*a+.075*h)*f+(.219+.093*a*a+.053*h+.025*sin(6.*b.t+2.*a)+b.gust*.08)*u+.253*a*z;
        s.feather(from,from-.319*f-.028*u,to+.213*f-.098*u,to,.101*z-.067*a*u,.074*z-.061*a*u,.022,pearl*(.942+.05*h),COVERT,.66,.05,14,19);
    }
    // Looser round the nape, increasingly fine and sparse toward the breast.
    for(int row=0;row<7;row++){
        for(int j=0;j<24;j++){
            float h=hash(103.+row*43+j),k=hash(33.+j*19+row);
            float a=(j+.48*(row%2)+.281*(k-.5)-11.75)/24.;
            if(abs(a)>.436-.024*row+.036*h)continue;
            float start=.988-row*.058+.043*k;
            float len=.142+.062*h+.017*sin(a*15.);
            float end=start-len;
            float u1=.5+a*.937;
            float u2=u1+(.5-k)*.027+.029*sin(9.*a);
            Point root=trunk(o,b.head,u1,start);
            Point top=trunk(o,b.head,u2,end);
            float3 n0=unit(root.out),n1=unit(top.out);
            float3 w0=unit(cross(Y,n0)),w1=unit(cross(Y,n1));
            float breeze=b.gust*(.037+.025*sin(b.t*25.+j+6.*h))*max(0.,cos(a*3.66));
            float3 from=root.p-n0*.026;
            float3 tip=top.p+n1*(.008+.018*h+breeze)-f*breeze;
            float3 bend=trunk(o,b.head,mix(u1,u2,.67),mix(start,end,.691)).p;
            float3 shoulder=mix(root.p,bend,.417)+.027*n0;
            float size=(.049+.023*k)*(1.+.087*row);
            s.feather(from,shoulder,bend+.024*n1,tip,size*w0,.904*size*w1,.009+.005*h,
                mix(pearl,float3(.993,.777,.386),pow(max(0.,cos(a*3.87)),3.)*.41*start),COVERT,.02,0.,14,16);
        }
    }
}
void wing(thread Assembly &s,thread Bird &b,float side){
    float3 z=Z*side;
    float3 o=b.body;
    float far=side<0.?1.:0.;
    float q=b.t-.073*far;
    float spread=pulse(3.079,3.564,3.982,4.994,q);
    float lead=pulse(3.037,3.453,4.020,4.958,q);
    float beat=pulse(3.35,3.629,3.711,4.010,q)-.44*pulse(3.717,4.075,4.123,4.478,q)+.315*pulse(4.088,4.359,4.43,4.703,q);
    float strain=spread*(.018*sin(14.*q)+.036*b.wobble);
    float3 shoulder=o+.329*X+.088*Y+.204*z;
    float3 elbow=o+mix(-.289*X+.146*Y+.321*z,(.007+.154*far)*X+(.465+.072*beat)*Y+.764*z,lead);
    float3 wrist=o+mix(-.166*X+.033*Y+.436*z,(-.288+1.357*far)*X+(.743+.185*beat+strain+.236*far)*Y+1.088*z,spread);
    float3 wind=mix(z,unit(.153*Y+.448*X+.976*z),spread);
    s.cable(shoulder,shoulder+.199*Y,mix(shoulder,elbow,.76)+.113*Y,elbow,float4(.134,.171,.135,.106),pearl,DOWN,40,31,z);
    s.cable(elbow,mix(elbow,wrist,.33)+.083*Y,mix(elbow,wrist,.66)+.107*Y,wrist,float4(.117,.14,.121,.077),pearl,DOWN,36,28,z);
    // Interior coverts roll over the leading edge, masking the articulation even at full extension.
    s.orb(wrist,.075,pearl,DOWN,30);
    if(far>.5&&spread>.018){
        float volume=smoothstep(.091,.57,spread);
        for(int row=0;row<3;row++){
            for(int i=0;i<13;i++){
                float l=i/12.,k=hash(354.+row*15+i),h=row*.5;
                float3 along=mix(elbow,wrist,l);
                float3 begin=along+volume*(.065*Y-.056*X+.021*Z);
                float3 tip=along+volume*((-.375+.489*l+.067*k+.082*h)*X+(.432-.164*h+.106*k)*Y+(.023-.094*l)*Z);
                float3 arch=volume*((.164+.086*h)*Z-.037*X);
                s.feather(begin,mix(begin,tip,.24)+arch,mix(begin,tip,.72)+arch*.695,tip,
                    volume*.119*X,volume*.104*(X+(.23-.58*l)*Y),volume*.019,pearl*(.871+.066*h+.043*k),COVERT,.34,.079,15,18);
            }
        }
    }
    // Coverts curve right around the leading edge. The trailing ends lag slightly under load.
    float volume=smoothstep(.019,.397,spread);
    if(volume>.004){
        for(int k=0;k<2;k++){
            int n=k==0?11:14;
            for(int j=0;j<n;j++){
                float u=(j+.32+.147*sin(float(j)*3.42))/n;
                float a=hash(923.+j+k*97),e=hash(394.+j*16+k);
                float3 arm=k==0?unit(elbow-shoulder):unit(wrist-elbow);
                float3 leading=unit(cross(arm,Z)),near=unit(cross(leading,arm));
                float3 onedge=k==0?curve(shoulder,shoulder+.199*Y,mix(shoulder,elbow,.76)+.113*Y,elbow,u)
                  :curve(elbow,mix(elbow,wrist,.33)+.083*Y,mix(elbow,wrist,.66)+.107*Y,wrist,u);
                float radius=k==0?dot(bern(u),float4(.134,.171,.135,.106)):dot(bern(u),float4(.117,.14,.121,.095));
                float3 lead=leading*radius*volume,front=near*radius*volume;
                float3 root=onedge+.717*lead+.231*front;
                float3 h1=onedge+1.423*lead+.998*front;
                float3 h2=onedge+.153*lead+1.651*front;
                float3 tip=onedge-(1.026+.678*a)*lead+(1.041+.304*e)*front+(.027+.018*a)*arm;
                float width=(.059+.021*a)*volume;
                s.feather(root,h1,h2,tip,arm*width,arm*width*1.08,.013*volume,pearl*(.967+.033*e),COVERT,.126,-.047,14,18);
            }
        }
    }
    if(volume>.01){
        for(int k=0;k<9;k++){
            float a=k/8.,r=hash(458.+k);
            float3 resting=-X*.233+(a-.5)*.149*Y;
            float3 active=mix(-.231*X+(.284*a-.041)*Y,.241*a*X+.255*Y,far);
            float3 base=wrist+.023*Z+volume*mix(.059*X,.026*Y,far);
            float3 tip=wrist+volume*(mix(resting,active,spread)+.121*Z+.029*r*Y);
            float3 arch=volume*(.096+.035*r)*Z;
            float3 across=unit(mix(.49*X+Y,X-.32*Y,far));
            s.feather(base,mix(base,tip,.27)+arch,mix(base,tip,.69)+arch*.71,tip,
                across*.064*volume,across*.052*volume,.016*volume,pearl*(.955+.043*r),COVERT,.142,.026,12,13);
        }
    }
    // Eleven individual primaries. Splayed fingers droop and twist a moment after the wrist.
    for(int i=0;i<11;i++){
        float a=i*.1,r=hash(345.+i);
        float e=pulse(3.118+.078*a,3.644+.085*a,4.032+.031*a,5.014+.061*a,q);
        float ripple=(.036*sin(13.*q-4.*a)+.023*sin(23.*q-7.*a))*e;
        float3 joint=wrist+mix((a-.58)*.296*Y-.056*z,(a-.5)*(.183*X+.158*Y),spread);
        float3 resting=o+(-.866-.312*a-.029*r)*X+(-.139+.346*a)*Y+(.294-.058*a)*z;
        float3 active=o+mix((-1.311-.192*sin(a*pi)+.717*a*a)*X+(.408+.752*a+.187*beat+.124*sin(a*pi))*Y+(1.286+.331*a)*z,
            (.503+1.871*a)*X+(1.353+.246*a+.286*sin(a*pi)+.334*beat)*Y+(1.295+.426*a)*z,far);
        active+=ripple*Y+.057*(r-.5)*X-.045*sq(2.*a-1.)*Y;
        float3 tip=mix(resting,active,e);
        float3 inplane=unit(mix((.216+.738*a)*X+(1.-.693*a)*Y-.212*z,X+(.446-.489*a)*Y-.27*z,far));
        float3 w=unit(mix(Y+.173*z,inplane,e));
        float3 arc=.064*Y+.048*z;
        float3 p=mix(joint,tip,.37)+arc+e*(.057*Y-.103*X);
        float3 c=mix(joint,tip,.786)+arc*.53+e*(.079*Y-.094*X);
        float width=mix(.067,.113,e)*(.919+.117*r);
        s.feather(joint,p,c,tip,w*width,w*(width*.674),.015,
            blacktip*(.977+.264*r),INK,.519,.104,18,30);
    }
    // Secondaries run from the flank to the elbow. Overlap is sculpted with real curved volume.
    for(int i=0;i<13;i++){
        float a=i/12.,r=hash(i+64.);
        float3 top=curve(shoulder,shoulder+.148*Y,elbow,wrist,a);
        float3 endRest=o+(-.224-.674*a-.016*r)*X+(-.299+.216*a*a)*Y+(.275+.061*sin(pi*a)-.038*a)*z;
        float3 endOpen=o+(-.414-.822*a+.529*a*far)*X+(-.13+.755*a+.157*a*beat+.14*far*a)*Y+(.472+.988*a)*z;
        float3 end=mix(endRest,endOpen,spread);
        float3 lateral=unit(mix((-.75+.66*a)*X+.79*Y+.19*z,-.13*X+.652*Y+.664*z,spread));
        s.feather(top,mix(top,end,.263)+.183*z+.071*Y,mix(top,end,.715)+.083*z,end,lateral*.134,lateral*.08,.021,
            i>7?blacktip*1.159:pearl*.944,i>7?INK:COVERT,.456,-.067,14,24);
    }
    // Narrow scapulars turn down the flank where the wing settles.
    for(int j=0;j<32;j++){
        float u=j/31.,a=hash(92.+j),k=hash(558.+j);
        float x=.325-.815*u;
        float3 base=o+x*X+(.081+.162*u+.051*k)*Y+(.249+.033*a)*z;
        float3 end=o+(x-.123-.052*a)*X+(.094+.202*u+.024*k)*Y+(.466-.078*u+.041*sin(pi*u))*z;
        float3 w=-.688*X+.65*Y+.317*z;
        float thickness=1.-smoothstep(.06,.64,spread);
        if(thickness>.004)s.feather(base,mix(base,end,.334)+.134*Y,mix(base,end,.713)+.082*Y+.031*z,
            end,w*.061*thickness,w*.053*thickness,.018*thickness,pearl*(.943+.054*k),COVERT,.31,0.,12,14);
    }
    // Tiers of greater, median and lesser coverts. Shape the resting wing around the breast.
    for(int level=0;level<4;level++){
        int n=13-level;
        for(int j=0;j<n;j++){
            float a=(j+.286*(level%2)+.073*(hash(349.+j)-.5))/(n-.891);
            float k=hash(999.+j+level*37),r=level/3.;
            float3 base=o+(.296-.674*a+.074*r)*X+(.074+.169*a+.073*sin(pi*a)+.135*r)*Y+(.304+.064*sin(pi*a)+.013*r)*z;
            float3 end=o+(.085-.954*a+.168*r-.034*k)*X+mix(-.281+.363*pow(max(.0,a),1.51),.044+.206*a+.034*sin(pi*a),r)*Y
                      +(.361+.108*sin(pi*a)-.068*a+.054*r)*z;
            float3 openBase=curve(shoulder,shoulder+.105*Y,elbow,wrist,a)+(.069+.048*r)*wind;
            float3 openEnd=openBase+(-.715+.434*r-.072*a+.148*far*a-.085*(k-.5))*X+(-.312+.152*r+.114*a+.048*(k-.5))*Y+(.249+.017*a)*z;
            openEnd+=spread*.013*sin(17.*q+17.*a)*Y;
            float3 w=unit(mix(-.99*(1.-a)*X+.56*Y+.141*z,-.38*X+.591*Y+.718*z,spread));
            base=mix(base,openBase,spread);end=mix(end,openEnd,spread);
            float3 arch=(.139+.018*k-.042*spread)*z+(.024+.017*k)*Y;
            s.feather(base,mix(base,end,.384)+arch,mix(base,end,.733)+arch*.853,end,
              w*(.122-r*.022),w*.084,.021,pearl*(.939+.037*r+.027*k),COVERT,.225,-.04,16,22);
        }
    }
}

void breaker(thread Assembly &s,float t){
    if(t<2.681||t>4.46)return;
    for(int i=0;i<3;i++){
        Patch p={};p.kind=ARC;
        p.a=float3(t,float(i),0.);
        s.add(p,228,42,float3(.153,.594,.663),WATER);
    }
    // Foam is attached to the bending lip, then torn into radial threads.
    float envelope=pulse(2.856,3.104,3.783,4.255,t);
    if(envelope<.001)return;
    for(int k=0;k<193;k++){
        float a=hash(38.+k),b=hash(243.+k),u=hash(514.+k);
        float x=(k/192.-.5)*5.27;
        float3 start=crestPoint(x,.734+.168*a,t,0.)+.029*Z;
        float3 crest=crestPoint(x,1.,t,0.)+.036*Z;
        float3 n=unit(crest-start);
        float3 end=crest+envelope*(.147*a*Y+.051*Z+.043*(b-.5)*X);
        float3 h=mix(start,crest,.718)+.116*n;
        s.cable(start,h,end+.035*Y,end,envelope*float4(.011,.037+.046*a,.039,.004),float3(.757,.919,.95),FOAM,12,11,X);
        for(int j=0;j<4;j++){
            float rv=hash(839.+k*19+j);
            float3 p=mix(start,end,rv)+float3((rv-.4)*.103,.053*sin(k*2.+j),.063*b);
            float r=(.009+.037*u)*(.66+.57*rv);
            s.orb(p,r*envelope,float3(.804,.932,.951),FOAM,12);
        }
    }
    // Ballistic spray. A drop owns its launch instant, radius and initial velocity for the whole shot.
    for(int j=0;j<3370;j++){
        float a=hash(j*7.+33.),b=hash(j*7.+104.),c=hash(j*7.+337.);
        float e=hash(j*7.+234.),f=hash(j*7.+529.),g=hash(j*7.+160.);
        float x=(a-.5)*4.26;
        float born=3.012+.438*e+.016*x;
        float dt=t-born;
        if(dt<0.)continue;
        float3 pos=crestPoint(x,.865+.125*f,born,0.);
        float3 vel=float3(3.16+3.68*(b-.5)+.427*x,1.635+3.102*c+1.556*exp(-sq(x*.71)),.558+1.237*g);
        float3 at=pos+vel*dt-4.96*dt*dt*Y-X*(road(t)-road(born));
        if(at.y<.29||at.x< -4.83||at.z>1.7)continue;
        float3 axis=unit(vel-9.92*dt*Y),tilt=unit(cross(axis,Z));
        float r=(.0024+.0102*sq(f*f)+.0042*sq(g))*envelope*smoothstep(.0,.063,dt);
        float aspect=(1.08+1.152*sq(1.-g))*(.842+.062*length(vel-9.92*dt*Y));
        s.egg(at,r*tilt,aspect*r*axis,cross(tilt,axis)*r,float3(.735,.913,.934),CRYSTAL,14);
    }
}


kernel void arrange(constant Frame &p [[buffer(0)]],device Patch *parts [[buffer(1)]], device uint *cmd [[buffer(2)]]){
    Assembly s={parts,0,0,0,p.w<960?.716:(p.w<1850?.879:1.)};
    float t=sampleClock(p);
    bicycle(s,t);
    Bird b=acting(t);
    leg(s,b,1.);leg(s,b,-1.);
    torso(s,b);wing(s,b,-1.);wing(s,b,1.);skull(s,b);
    breaker(s,t);
    bool overflow=s.np>=32000||s.nv*sizeof(Corner)>96*1024*1024||s.ni>10*1024*1024;
    cmd[0]=overflow?0:s.ni;cmd[1]=1;cmd[2]=cmd[3]=cmd[4]=0;
    cmd[8]=overflow?0:s.np;cmd[9]=cmd[10]=1;cmd[11]=uint(overflow);cmd[12]=s.nv;
}

struct Varying{
    float4 clip [[position]];
    float3 world;
    float3 norm;
    float2 uv;
    float4 paint [[flat]];
};
vertex float4 cast(device const Corner *vv [[buffer(1)]],uint k [[vertex_id]]){
    return float4(sunSpace(vv[k].q.xyz),1.);
}
vertex Varying project(constant Frame &p [[buffer(0)]],device const Corner *vv [[buffer(1)]],uint k [[vertex_id]]){
    Camera c=camera(p);
    Corner v=vv[k];
    float3 delta=v.q.xyz-c.o;
    float l=dot(delta,c.f);
    float4 clip=float4(2.*dot(delta,c.r)*c.focal/c.wh,2.*dot(delta,c.u)*c.focal,.032*l*l,l);
    clip.xy+=gate(p)*float2(2./p.w,-2./p.h)*l;
    return {clip,v.q.xyz,v.n.xyz,float2(v.q.w,v.n.w),v.color};
}
vertex float4 fullscreen(uint k [[vertex_id]]){
    return float4(k==1?3.:-1.,k==2?3.:-1.,1.,1.);
}
float visibility(float3 pos,float3 n,depth2d<float> shade,float softness=1.){
    constexpr sampler cmp(coord::normalized,address::clamp_to_edge,filter::linear,compare_func::less_equal);
    float3 q=sunSpace(pos+n*.00182);
    if(abs(q.x)>.999||abs(q.y)>.999)return 1.;
    float2 tc=q.xy*float2(.5,-.5)+.5;
    float v=0.;
    for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++)
        v+=shade.sample_compare(cmp,tc+float2(i,j)*(.000314*softness),q.z-.000115);
    return v/9.;
}
float3 enamelReflection(float3 r,float blur){
    float h=r.y;
    float3 sky=mix(float3(1.14,.756,.431),float3(.294,.673,.969),smoothstep(.04,.789,h));
    float3 sea=mix(float3(.445,.296,.211),float3(.073,.145,.146),smoothstep(-.51,-.167,h));
    float3 env=mix(sea,sky,smoothstep(.04-blur,.04+blur,h));
    env+=float3(1.,.737,.431)*(.59*exp(-sq((h-.11)/(.034+blur)))+3.2*pow(saturate(dot(unit(key),r)),61.));
    env+=float3(1.41,1.43,1.44)*pow(saturate(dot(r,unit(float3(-.63,.316,.71)))),18.);
    return env;
}
fragment float4 surface(Varying v [[stage_in]],constant Frame &p [[buffer(0)]],depth2d<float> shade [[texture(0)]]){
    Camera c=camera(p);
    float3 P=v.world,N=unit(v.norm),V=unit(c.o-P);
    if(dot(N,V)<-.02)N=-N;
    float d=saturate(dot(V,N)),rim=pow(1.-d,3.);
    float2 uv=v.uv;
    uint mat=uint(v.paint.w+.5);
    float3 pigment=v.paint.xyz;
    if(mat==WATER||mat==FOAM||mat==CRYSTAL){
        if(P.z< -1.42 && P.y<.281){
            float wallH=P.y+(-1.42-P.z)*V.y/max(.01,V.z);
            if(wallH<.281)discard_fragment();
        }
        float t=sampleClock(p);
        float2 q=P.xy+float2(.739+2.74*(t-3.),-.163*t);
        float n=noise(q*29.4)+.45*noise(q*73.);
        float w=fbm(q*float2(6.4,2.72)+float2(.017*t,-.37*t));
        float gleam=pow(1.-d,1.6);
        float back=pow(saturate(.43+.52*N.x+.39*N.y),2.);
        float sheen=pow(saturate(dot(reflect(-V,N),unit(key))),16.);
        float3 light=float3(2.556,1.764,.936);
        float3 sea=mix(float3(.009,.166,.239),float3(.067,.521,.592),w);
        float3 foam=mix(float3(.341,.619,.712),float3(1.109,1.194,1.18),saturate(w+.24*n));
        if(mat==WATER){
            float mist=smoothstep(.649,1.12,uv.y*.87+.141*n+.17*w);
            sea*=.512+.842*uv.y+.353*w+.179*n;
            sea+=float3(.161,.359,.371)*pow(saturate(.21+.72*w+.17*n),2.);
            sea=mix(sea,foam,mist);
            return float4(sea+light*(.296*gleam+.543*sheen+.179*back),-4.);
        }
        if(mat==FOAM){
            return float4(foam*(.818+.142*n+.174*max(.0,N.y))+light*(.173*back+.271*gleam+.204*sheen),-4.);
        }
        float3 drop=mix(float3(.079,.264,.319),float3(1.362,1.126,.714),saturate(.556*gleam+.358*back+.092));
        drop+=light*(.883*gleam+3.76*sheen+.729*back);
        return float4(drop,-4.);
    }
    float3 L=unit(key);
    float sun=visibility(P,N,shade),diff=dot(N,L);
    float3 sky=float3(.202,.355,.517)*(.584+.492*N.y);
    float3 earth=float3(.259,.145,.128)*(.276-.167*N.y);
    float3 bounce=sky+earth;
    float3 frontLight=unit(float3(.74,.55,.386));
    bounce+=float3(.643,.428,.202)*saturate(dot(frontLight,N)*.917+.181);
    float3 R=reflect(-V,N);
    float3 goldlight=float3(2.92,1.502,.572);
    float3 direct=goldlight*sun*pow(saturate(diff*.839+.182),1.63);
    float3 spec=float3(0.);
    float3 body=acting(sampleClock(p)).body;
    float occl=1.-.52*exp(-sq(max(0.,length((P-body)/float3(.706,.46,.42))-1.)*4.));
    if((mat>=DOWN&&mat<=INK)||mat==TUFT){
        float ridge=cos(tau*uv.x);
        float tuft=0.;
        if(mat==COVERT||mat==INK||mat==TUFT){
            float edge=abs(ridge);
            float x=uv.y-.126*edge-.091*edge*edge-.024*sin(3.1*uv.y)*edge;
            float freq=mat==INK?179.:127.;
            float amp=1.-smoothstep(.24,.94,fwidth(x)*freq);
            tuft=(noise(float2(x*freq,edge*2.))-.45)*amp;
            tuft+=.343*(noise(float2(x*freq*.489,edge*1.61))-.45);
            float shaft=1.-smoothstep(.014,.054+fwidth(ridge),edge);
            pigment*=1.-.037*edge*edge+.116*tuft+.062*shaft;
            pigment*=.912+.104*smoothstep(.071,.617,uv.y);
            if(mat==INK)pigment=mix(pearl*.964,pigment,smoothstep(.113,.48,uv.y+.099*edge));
            N=unit(N+tuft*.068*float3(.17,.95,-.08));
            spec+=float3(.035,.045,.073)*shaft;
        }else{
            float grain=noise(uv*float2(437.,158.));
            pigment*=.973+.032*grain+.021*noise(uv*float2(85.,26.));
        }
        bounce*=.806+.212*saturate(diff*.36+.61)+.053*N.y;
        if(mat!=INK)spec+=goldlight*(.062+.154*rim)*sun*pow(saturate(.64-.44*diff),2.);
        spec+=float3(.118,.169,.243)*rim*(mat==INK?.38:.69);
        float side=saturate(.77*N.x+.47*N.y);
        spec+=float3(1.253,.728,.301)*sun*rim*side*(mat==INK?.333:.731);
        if(mat==INK){
            float silk=pow(saturate(dot(N,unit(float3(-.619,.729,.261)))),5.);
            spec+=float3(.062,.101,.172)*(silk+.037)*(.717+.397*tuft);
        }
    }else if(mat==SATIN||mat==CHROME||mat==BRASS||mat==DRIVE||mat==LACQUER||mat==GLASS){
        float gloss=(mat==BRASS||mat==CHROME)?1.:(mat==DRIVE?.72:(mat==SATIN?.13:0.));
        float3 env=enamelReflection(R,.039+(mat==DRIVE?.095:(mat==GLASS?.391:.0)));
        float3 metal=env*pigment*pigment;
        spec+=metal*gloss*1.07;
        spec+=env*(1.-gloss)*(.031+.35*rim)*(mat==GLASS?.57:1.);
        spec+=goldlight*sun*pow(saturate(dot(R,L)),(mat==GLASS?380.:151.))*(mat==SATIN?.16:2.91);
        spec+=float3(1.,.923,.822)*pow(saturate(dot(R,frontLight)),123.)*(mat==LACQUER?.68:.321);
        pigment*=1.-gloss*.758;
        if(mat==LACQUER)pigment*=float3(1.24,1.,.91);
    }else if(mat==TYRE||mat==RUBBER||mat==LEATHER){
        pigment*=.951+.119*noise(uv*float2(58.,293.));
        if(mat==TYRE){
            float tread=abs(fract(uv.y*118.+abs(sin(uv.x*tau))*1.43)-.5);
            pigment*=1.-.309*smoothstep(.373,.401,tread);
        }
        spec+=enamelReflection(R,.36)*(.018+.075*rim)*(mat==LEATHER?1.:.51);
    }else if(mat==SKIN||mat==BEAK||mat==LIP){
        float2 q=uv*float2(41.,8.);
        float g=noise(q)+.29*noise(q*8.);
        pigment*=.943+.098*g;
        if(mat==BEAK){
            pigment=mix(pigment,float3(.992,.301,.049),smoothstep(.562,1.,uv.y)*.615);
            spec+=float3(.666,.41,.158)*pow(saturate(dot(unit(float3(.167,.779,.606)),N)),32.);
        }
        if(mat==SKIN){
            pigment*=float3(1.045,.946+.24*abs(sin(uv.x*tau)),1.);
            float bands=sin(tau*uv.x*14.+3.*uv.y);
            pigment*=1.+.018*bands;
        }
        spec+=float3(.716,.197,.024)*pow(1.-d,1.7)*(.54+.46*sun);
        spec+=goldlight*sun*pow(saturate(dot(L,R)),54.)*.34+float3(.176,.131,.097)*pow(saturate(dot(frontLight,R)),31.);
    }else if(mat==IRIS){
        float grain=noise(uv*float2(129.,12.));
        pigment*=.813+.34*grain;
        spec+=float3(.079,.314,.202)*saturate(-N.y);
    }else if(mat==LIGHT) return float4(3.*pigment,distance(c.o,P)-c.focus);
    float3 lit=pigment*pigment*(direct+bounce)+spec;
    if(mat==LIP)lit*=.809;
    if(mat<DOWN)lit*=.574+.426*occl;
    return float4(lit,distance(c.o,P)-c.focus);
}
constant float3 solar=float3(.136,.089,-.987);
float3 skyColor(float3 d,float t,float px){
    float h=max(0.,d.y),sun=length(d-unit(solar));
    float2 uv=d.xy/max(.19,-d.z);
    float3 azure=mix(float3(1.72,.817,.449),float3(.969,.522,.427),smoothstep(0.,.088,h));
    azure=mix(azure,float3(.059,.375,.634),smoothstep(.05,.236,h));
    azure=mix(azure,float3(.046,.215,.513),smoothstep(.186,.346,h));
    // Broken pearlescent cloud banks with warm peach undersides.
    float2 q=uv*float2(7.2,18.4)+float2(t*.006,3.61);
    float dent=fbm(q*1.29+1.71);
    float n=fbm(q+float2(2.7,1.68)*dent);
    float layer=fbm(q*float2(1.06,2.31)-.21*dent);
    float mass=smoothstep(.50,.646,n*.62+dent*.32+layer*.21)*smoothstep(.03,.107,h);
    float3 cloud=mix(float3(1.24,.591,.445),float3(2.026,1.272,.773),smoothstep(.43,.65,layer));
    float stream=smoothstep(.56,.74,fbm(uv*float2(6.4,91.)+float2(.04*t,3.76)));
    azure=mix(azure,cloud,.398*mass+.127*stream);
    float bank=smoothstep(.47,.63,fbm(q*float2(.84,2.76)+9.46));
    azure=mix(azure,float3(1.96,1.23,.713),.31*bank*(1.-smoothstep(.049,.11,h)));
    float3 glow=float3(1.795,.857,.292);
    azure+=glow*(.41*exp(-sun*4.48)+.83*exp(-sun*16.3)+2.13*exp(-sun*57.1));
    azure+=float3(12.31,9.45,5.16)*(1.-smoothstep(.026,.027+px,sun));
    return azure;
}
float3 hills(float3 bg,float3 cam,float3 d,float px){
    float2 uv=d.xy/max(.1,-d.z);
    float2 p=float2(uv.x+.0034*cam.x+.6,uv.y);
    float x=p.x;
    float rough=.047*noise(float2(x*6.,15.71))+.016*noise(float2(x*16.,7.47))
        +.0046*noise(float2(x*64.,19.6))+.00152*noise(float2(x*154.,3.));
    float top=.012+.031*sin(x*12.)+.045*sin(x*5.4+4.2)+rough;
    float haze=1.-smoothstep(.046,.34,length(d-unit(solar)));
    float3 c=mix(float3(.538,.373,.439),float3(1.418,.731,.429),haze*.777+.14);
    c=mix(c,float3(1.372,.742,.463),.66*(1.-smoothstep(.0,.073,uv.y)));
    bg=mix(bg,c,.69*(1.-smoothstep(top-px*2.,top+px*2.,p.y)));
    float h2=.017+.017*sin(x*13.8)+.066*cos(x*6.-1.27)+rough*.473;
    c=mix(float3(.323,.287,.363),float3(.933,.519,.374),.55*haze+.39*(1.-smoothstep(.009,.046,p.y)));
    bg=mix(bg,c,.732*(1.-smoothstep(h2-.0015,h2+.0015,p.y)));
    return bg;
}
float3 ocean(float3 cam,float3 d,float t,float px){
    float travel=(.064-cam.y)/min(-.0002,d.y);
    float2 pos=cam.xz+d.xz*travel;
    float footprint=travel*travel*px/max(.1,cam.y);
    float near=1.-smoothstep(.21,1.71,footprint);
    float far=1.-smoothstep(.48,10.3,footprint);
    float2 p=pos*float2(1.29,4.08);
    float a=noise(p*.57+float2(.056,-.77)*t),b=noise(p*1.23+float2(.31,-1.26)*t+.71*a);
    float c=noise(p*float2(3.36,4.52)+float2(.42,-2.75)*t+a+b*.37);
    float r=sin(.31*pos.x+pos.y*13.-t*4.16+a*5.74);
    float slope=.51+.237*r+.293*(b-.5)+.341*(c-.5);
    float reflected=pow(saturate(.419+1.04*(slope-.49)),2.);
    float3 sea=mix(float3(.019,.219,.283),float3(.054,.139,.237),smoothstep(6.,36.,travel));
    sea=mix(sea,float3(.053,.361,.483),a*.56*far);
    float3 sky=mix(float3(.272,.524,.611),float3(1.178,.711,.447),smoothstep(8.,43.,travel));
    sea=mix(sea,sky,.41*reflected*far+.09*(1.-near));
    sea+=float3(.136,.247,.242)*smoothstep(.719,.873,slope)*near;
    sea*=1.+((b-.46)*.52+(c-.5)*.19)*near;
    float u=d.x/max(.2,-d.z)-solar.x/(-solar.z);
    float band=exp(-abs(u)*9.8);
    float glitter=exp(-abs(u)*17.3)*smoothstep(.511,.882,slope+.35*(c-.41)+.15*r);
    float3 luster=float3(1.492,.799,.367);
    sea+=luster*((.127+2.02*reflected)*band*far+7.22*glitter*near);
    sea=mix(sea,float3(.579,.45,.412)+luster*band*.72,smoothstep(24.,161.2,travel));
    return sea;
}
float3 jetty(float3 bg,float3 cam,float3 d,float px,int shore){
    float depth=shore==0?43.:58.;
    float l=(depth+cam.z)/(-d.z);
    float2 pt=cam.xy+d.xy*l;
    float x=shore==0?pt.x+46.:53.-pt.x,y=pt.y;
    float h=1.121-.411*x+.51*noise(float2(x*.81,2.51))+.148*noise(float2(x*6.,2.3));
    if(shore==1)h+=3.8*exp(-sq((x-3.13)/2.6));
    float feather=max(.024,px*l*1.7);
    if(y<.03-feather)return bg;
    float3 rock=mix(float3(.102,.163,.213),float3(.291,.248,.252),.21+.27*noise(float2(x*2.,y*.741)));
    rock=mix(rock,float3(.756,.363,.249),shore==1?.397:.103);
    float hit=1.-smoothstep(h-feather,h+feather,y);
    bg=mix(bg,rock,hit*.92);
    if(shore==0&&abs(x)<3.7){
        // The little light at the end of the cape.
        float radius=.544-.037*y;
        float3 paint=mix(float3(.673,.54,.464),float3(1.72,1.048,.579),smoothstep(.019,.226,x));
        if(y>3.03&&y<3.645)paint*=float3(.71,.345,.297);
        if(y>4.56){radius=.515;paint=float3(.231,.164,.162);}
        if(y>4.75){radius=.326;paint=abs(x)>.223?float3(.274,.171,.193):float3(2.32,1.431,.671);}
        if(y>5.17){radius=.53-(y-5.17)*1.19;paint=float3(.548,.183,.117);}
        if(y>5.54&&y<5.923){radius=.047;paint=float3(.19,.121,.14);}
        if(y>3.803&&y<4.064&&abs(x-.137)<.083)paint=float3(.124,.087,.076);
        float tower=(1.-smoothstep(radius-feather,radius+feather,abs(x)))*smoothstep(.993,1.26,y);
        bg=mix(bg,paint,tower*.89);
        float cabin=max(max(abs(x+.952)-.69,y-2.36+abs(x+.952)*.54),1.17-y);
        bg=mix(bg,y>1.981?float3(.263,.141,.127):float3(.616,.51,.446),1.-smoothstep(-feather,feather,cabin));
    }
    return bg;
}
float3 sail(float3 bg,float3 cam,float3 d,float px,float x,float depth,float size,float t){
    float l=(depth+cam.z)/(-d.z);
    float2 q=(cam.xy+l*d.xy-float2(x+.31*t,.082+.019*sin(3.*t+depth)))/size;
    if(abs(q.x)>2.1||abs(q.y-1.7)>2.12)return bg;
    q.x+=q.y*(.073+.021*cos(2.54*t));
    float soft=max(.018,px*l*1.21)/size;
    float h=max(abs(q.x)-1.32-.32*q.y,abs(q.y-.113)-.104-.037*q.x*q.x);
    float3 color=mix(bg,float3(.176,.17,.211),1.-smoothstep(-soft,soft,h));
    float main=max(max(abs(q.y-1.932)-1.599,q.x-.103),-q.x-1.192+.354*q.y+.091*sq(q.y-1.41));
    float jib=max(max(abs(q.y-1.534)-1.217,-q.x+.204),q.x-1.281+.38*q.y);
    color=mix(color,float3(1.994,1.39,.831),1.-smoothstep(-soft,soft,main));
    color=mix(color,float3(1.261,.461,.175),1.-smoothstep(-soft,soft,jib));
    return color;
}
float3 kittiwakes(float3 bg,float3 d,float px,float t){
    float2 uv=d.xy/max(.15,-d.z);
    for(int j=0;j<7;j++){
        float a=hash(674.+j),b=hash(73.+j);
        float u=float(j)/6.;
        float2 p=uv-float2(-.606+.274*u+.005*t,.151+.024*sin(u*4.4)+.037*b+.001*t);
        float span=.0058+.006*a;
        float x=abs(p.x)/span;
        if(x<1.){
            float y=span*(.277*sin(pi*x)+(.097+.34*sin(t*4.6+31.*b))*x);
            float radius=(.079-.047*x)*span;
            float m=1.-smoothstep(radius-px,radius+px,abs(y-p.y));
            bg=mix(bg,float3(.199,.128,.138),.766*m);
        }
    }
    return bg;
}
float3 promenade(float3 g,float3 cam,float3 d,float t,depth2d<float> shade){
    float2 uv=g.xz+float2(road(t),0.);
    float2 cell=uv*float2(.839,2.168);
    cell.x+=floor(cell.y)*.5;
    float2 f=fract(cell);
    float seams=min(min(f.x,1.-f.x)*1.1,min(f.y,1.-f.y)*.453);
    float grain=noise(uv*74.);
    float joint=smoothstep(.0,.009,seams+.002*(grain-.5));
    float stone=noise(uv*3.73)+.361*noise(uv*17.);
    float3 c=mix(float3(.347,.246,.206),float3(.886,.647,.406),.436*hash2(floor(cell))+.391*stone);
    c*=.876+.185*grain;
    c*=.63+.37*joint;
    c+=.119*exp(-sq((seams-.009)/.0027));
    float sunlight=visibility(g,Y,shade,3.17);
    float3 refl=reflect(d,Y);
    float sheen=pow(saturate(dot(refl,unit(solar))),39.);
    float wet=smoothstep(.246,.871,stone);
    float3 sky=float3(.113,.149,.211);
    c=c*(sky+.832*sunlight*float3(1.31,.841,.462))+
       wet*(sky+sheen*sunlight*float3(1.107,.677,.359))*.751;
    float2 rearDelta=(g.xz-rear.xz)/float2(.224,.051);
    float2 frontDelta=(g.xz-front.xz)/float2(.224,.051);
    c*=1.-.79*exp(-min(dot(rearDelta,rearDelta),dot(frontDelta,frontDelta)));
    c*=1.-.261*exp(-sq(g.x/.85)-sq(g.z/.328));
    c*=.744+.256*smoothstep(-1.42,-1.114,g.z);
    return c;
}
float3 wall(float2 q,float t,bool top){
    float u=q.x+road(t);
    float stone=hash(floor(u*.872));
    float2 uv=float2(u,q.y);
    float grain=noise(uv*72.);
    float seam=abs(fract(u*.872+.5)-.5);
    float3 tint=mix(float3(.391,.247,.162),float3(.748,.532,.364),.33*stone+.45*noise(uv*7.)+.19*grain);
    float3 c;
    if(top)c=tint*float3(1.656,1.25,.761)+float3(.496,.279,.138)*grain;
    else{
        float y=q.y;
        c=tint*float3(.403,.373,.478);
        c*=.63+.37*smoothstep(.023,.21,.24-y);
        if(y>.193)c=tint*float3(.546,.492,.524);
        if(y>.255)c=tint*float3(.946,.717,.622);
        if(y>.269)c=tint*float3(1.626,1.136,.743);
        if(y<.036)c*=.55;
        if(y>.062&&y<.16)c=mix(float3(.026,.134,.162),float3(.043,.211,.199),.62*grain+.34*stone);
    }
    return c*(.68+.32*smoothstep(.0,.006,seam));
}
fragment float4 horizon(float4 xy [[position]],constant Frame &p [[buffer(0)]],depth2d<float> shade [[texture(0)]]){
    Camera c=camera(p);
    float t=sampleClock(p);
    float2 q=(xy.xy-gate(p))/float2(p.w,p.h);
    float3 D=unit(c.f*c.focal+c.r*(q.x-.5)*c.wh+c.u*(.5-q.y));
    float px=1./(p.h*c.focal);
    float3 cam=c.o+road(t)*X;
    if(D.y<0.){
        float3 g=c.o-D*c.o.y/D.y;
        if(g.z>=-1.42)return float4(promenade(g,c.o,D,t,shade),-8.);
        float3 frontPt=cam+D*((-1.42-cam.z)/D.z);
        if(frontPt.y<.281)return float4(wall(float2(frontPt.x-road(t),frontPt.y),t,false),-10.8);
        float3 cap=cam+D*((.281-cam.y)/D.y);
        if(cap.z> -1.78)return float4(wall(float2(cap.x-road(t),cap.z),t,true),-10.8);
    }
    float3 color;
    if(D.y>=-.0047){
        color=skyColor(D,t,px);
        color=hills(color,cam,D,px);
        color=kittiwakes(color,D,px,t);
    }else color=ocean(cam,D,t,px);
    color=jetty(color,cam,D,px,0);
    color=jetty(color,cam,D,px,1);
    color=sail(color,cam,D,px,-3.8,27.,.92,t);
    color=sail(color,cam,D,px,25.,18.5,.478,t);

    return float4(color,-16.);
}
float3 film(float3 c){
    c=max(float3(0.),c);
    return pow(saturate(c*(2.51*c+.03)/(c*(2.43*c+.59)+.14)),float3(.45455));
}
// An aperture pass for the blurred coastline and a contact pass for the sharp subject.
// The resolved alpha channel holds distance in metres, negative on the distant plate.
float ahead(texture2d<float> img,int2 q,int2 sz,float z){
    float d=img.read(uint2(clamp(q,int2(0),sz-1))).a;
    return d> -3.?d-z:1.;
}
float occlusion(texture2d<float> img,int2 q,int2 sz,float z,float focal){
    float m=7.2/(focal*float(sz.y));
    float left=ahead(img,q-int2(1,0),sz,z),right=ahead(img,q+int2(1,0),sz,z);
    float up=ahead(img,q-int2(0,1),sz,z),down=ahead(img,q+int2(0,1),sz,z);
    float3 n=unit(float3(abs(left)<abs(right)?-left:right,abs(up)<abs(down)?-up:down,m));
    if(n.z<.17)n=unit(n+float3(0.,0.,.174));
    float sum=0.;
    float2 axis=float2(.956,.294);
    constexpr sampler nearest(coord::pixel, filter::nearest, address::clamp_to_edge);
    for(int j=0;j<28;j++){
        float r=(float(j)+.47)/28.;
        float2 offset=round(axis*(1.487+r*r*.189/m));
        float d=img.sample(nearest,float2(q)+offset+.5).a;
        float3 delta=float3(offset*m,z-d);
        float dist2=dot(delta,delta);
        float weight=saturate(dot(delta,n)*rsqrt(.0000008+dist2)-.086);
        sum+=d< -3.?0.:weight/(1.+105.*dist2);
        axis=float2(-.73736888*axis.x-.6754903*axis.y,.6754903*axis.x-.73736888*axis.y);
    }
    return clamp(1.-sum*.092,.326,1.);
}
kernel void grade(constant Frame &p [[buffer(0)]],device uchar *rgb [[buffer(1)]],device half4 *exposure [[buffer(2)]],texture2d<float> img [[texture(0)]],uint2 xy [[thread_position_in_grid]]){
    float2 res=float2(p.w,p.h),uv=(float2(xy)+.5)/res;
    Camera cam=camera(p);
    constexpr sampler s(coord::normalized,filter::linear,mip_filter::linear,address::clamp_to_edge);
    float4 sample=img.read(xy);
    float3 c=sample.xyz;
    float lod=max(0.,log2(p.h/600.));
    float z=sample.a;
    if(z> -3.) {
        float ao=occlusion(img,int2(xy),int2(res),z,cam.focal);
        c*=pow(float3(ao),float3(1.12,1.035,.86));
    }else if(z< -12.){
        // Preserve colour at the silhouette. Do not borrow a nearby feather for the distance plate.
        float4 soft=img.sample(s,uv,level(lod+1.06));
        c=mix(c,soft.xyz,.85*smoothstep(13.,15.62,-soft.a));
        c*=float3(1.,.905,.867);
    }else if(z<=-6.){
        float2 drift=float2(.015,.015*cam.r.z*(uv.y-.58)/cam.focal);
        float w=1.;
        for(int j=0;j<12;j++){
            float off=(float(j)+.5)/12.-.5;
            float4 tap=img.sample(s,uv+drift*off,level(max(0.,lod-.26)));
            float k=1.-smoothstep(.06,.91,abs(tap.a-z));
            c+=k*tap.xyz;
            w+=k;
        }
        c/=w;
    }
    float3 glow=img.sample(s,uv,level(lod+3.12)).xyz;
    float3 scatter=img.sample(s,uv,level(lod+5.087)).xyz;
    c+=max(float3(0.),glow-.897)*.079+max(float3(0.),scatter-.704)*.087;
    float3 ray=unit(cam.f*cam.focal+cam.r*(uv.x-.5)*cam.wh+cam.u*(.5-uv.y));
    float veil=pow(saturate(dot(unit(solar),ray)),32.);
    c+=float3(.132,.057,.011)*veil*veil;
    c*=.739*(1.11-.683*dot(uv-.5,uv-.5));
    uint index=xy.y*uint(p.w)+xy.x;
    float4 history=p.tap==0?float4(0.):float4(exposure[index]);
    float weight=exp(-.117*sq(clockPhase(p)));
    history+=float4(c,1.)*weight;
    if(p.tap<p.samples-1){exposure[index]=half4(history);return;}
    c=film(history.rgb/history.a);
    c=mix(float3(dot(c,float3(.267,.647,.086))),c,1.061);
    c+=(hash2(float2(xy))-.5)*.0078;
    uint out=3*(xy.y*uint(p.w)+xy.x);
    uchar3 pix=uchar3(saturate(c)*255.+.5);
    rgb[out]=pix.r;rgb[out+1]=pix.g;rgb[out+2]=pix.b;
}
