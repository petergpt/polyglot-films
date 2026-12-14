// run night W H
// run silks 160 48
// run ember 128 4
// run diffuse W H
// run wetFilm W H
//
// Light is deposited in an integer film stock so the order of fibres has no effect.
struct Pen { device atomic_uint *ink; int w,h; };
inline void emit(Pen pen,float2 p,float power){
    float2 z=(p+.5f*float2(float(pen.w)/pen.h,1))*pen.h-.5f;
    int2 xy=int2(floor(z));
    if(xy.x<0||xy.y<0||xy.x>=pen.w-1||xy.y>=pen.h-1) return;
    float2 f=fract(z);
    float4 flux=power*16384.f*float4((1.f-f.x)*(1.f-f.y),f.x*(1.f-f.y),(1.f-f.x)*f.y,f.x*f.y);
    int k=(xy.y*pen.w+xy.x)*4;
    atomic_fetch_add_explicit(pen.ink+k,uint(flux.x+.5f),memory_order_relaxed);
    atomic_fetch_add_explicit(pen.ink+k+4,uint(flux.y+.5f),memory_order_relaxed);
    atomic_fetch_add_explicit(pen.ink+k+pen.w*4,uint(flux.z+.5f),memory_order_relaxed);
    atomic_fetch_add_explicit(pen.ink+k+pen.w*4+4,uint(flux.w+.5f),memory_order_relaxed);
}
inline void threadLine(Pen pen,float2 a,float2 b,float power){
    float l=length(a-b)*pen.h;
    int n=clamp(int(ceil(l*1.21f)),1,80);
    float e=power*l/float(n)*pen.h/1080.f;
    for(int j=0;j<n;j++) emit(pen,mix(a,b,(j+.5f)/float(n)),e);
}
float2 cb(float2 a,float2 b,float2 c,float2 d,float t){
    float h=1.f-t;return a*h*h*h+3.f*t*h*(h*b+t*c)+t*t*t*d;
}
#define P(x,y) float2(x,y)
struct Spline{float2 a,b,c,d;};
inline float2 evalCurve(Spline v,float t){return cb(v.a,v.b,v.c,v.d,t);}
struct Motion{float phase,k,t,light;};
Motion horseTime(float t){
    float k=E(2.77f,3.49f,t);
    return {t*1.72f+.07f*max(0.f,t-3.05f)+.066f,k,t,exp(-SQ((t-3.22f)*3.f))};
}
float2 torso(float2 p,Motion m){
    float a=m.phase*TAU;
    float b=.022f*cos(a-1.97f);
    float z=.072f*sin(a-.32f);
    float2 q=p;
    q.y+=b-z*clamp(p.x,-.25f,.28f);
    q.x+=.009f*sin(a+.44f)+.013f*cos(m.t*1.72f);
    float head=E(.21f,.46f,p.x);
    q.y+=head*(.021f*sin(a+.86f)+.018f*m.k-.018f);
    q.x+=head*(.031f*m.k+.016f*sin(a-.47f));
    q.x+=.016f*m.k*p.x;
    return q;
}
float2 hoof(int i,float u, Motion m){
    bool fore=i>=2; bool lead=i%2==1;
    float speed=1.69f+.42f*m.k,reach=.072f*m.k;
    float mid=fore?(lead?.244f:.143f):(lead?-.151f:-.243f);
    float g=.304f;
    float2 a=P(mid+.092f*speed,g), b=P(mid-.092f*speed,g);
    float2 p;
    if(u<.184f)p=mix(a,b,u/.184f);
    else if(fore){
        float2 fold=P(.042f+(lead?.036f:0.f),.114f);
        float2 out=P(lead?.576f+reach:.477f+reach,.184f-.032f*m.k);
        if(u<.53f)p=cb(b,b-P(.098f,.032f),fold-P(.092f,-.012f),fold,(u-.184f)/.346f);
        else if(u<.842f)p=cb(fold,fold+P(.163f,-.023f),out-P(.014f,.091f),out,(u-.53f)/.312f);
        else p=cb(out,out+P(.006f,.079f),a+P(.079f,0.f),a,(u-.842f)/.158f);
    }else{
        float2 kick=P((lead?-.505f:-.568f)-reach,.173f-.028f*m.k);
        float2 lift=P(lead?-.147f:-.21f,.13f);
        float2 sweep=P(a.x+.035f,.263f);
        if(u<.385f)p=cb(b,b+P(-.112f,-.032f),kick+P(.021f,.084f),kick,(u-.184f)/.201f);
        else if(u<.718f)p=cb(kick,kick+P(-.047f,-.106f),lift-P(.157f,.021f),lift,(u-.385f)/.333f);
        else if(u<.93f)p=cb(lift,lift+P(.103f,.019f),sweep-P(.018f,.051f),sweep,(u-.718f)/.212f);
        else p=cb(sweep,sweep+P(.009f,.021f),a+P(.023f,0.f),a,(u-.93f)/.07f);
    }
    p.x+=.013f*cos(m.t*1.72f);
    return p;
}
float contact(int i){return i==0?0.f:i==1?.143f:i==2?.337f:.492f;}
float2 joint(float2 a,float2 b,float r1,float r2,float bend){
    float2 v=b-a; float l=max(.0001f,length(v));
    float z=clamp(.5f*(l+(r1*r1-r2*r2)/l),.1f*l,.9f*l);
    return a+v*(z/l)+perp(v)*bend*(sqrt(max(0.f,r1*r1-z*z)+.000038f)/l);
}
struct Leg{float2 hip,stifle,hock,ankle,heel,toe;float bend;};
Leg limbs(int i,Motion m){
    float u=fract(m.phase-contact(i));
    bool fore=i>=2;float side=(i%2==1?1.f:-1.f);
    float2 foot=hoof(i,u,m);
    float turn=fore?(-1.22f*gauss((u-.446f)*6.3f)+.79f*gauss((u-.824f)*13.f)):(-1.39f*gauss((u-.43f)*6.4f)-.23f*gauss((u-.72f)*10.f));
    float2 toe=foot+rot(P(.016f,.0f),-turn);
    float2 heel=foot+rot(P(-.021f,.0f),-turn);
    float2 an=foot+rot(P(-.025f,-.052f),-turn);
    float2 h=torso(fore?P(.234f+.012f*side,-.099f):P(-.199f+.012f*side,-.115f),m);
    float2 st,ho;
    if(fore){
        float a=clamp((an.x-h.x)*2.53f,-.93f,.96f);
        st=h+rot(P(-.072f,.105f),-a*.84f);
        ho=joint(st,an,.145f,.125f,-.93f);
    }else{
        float2 dir=normalize(an-h);
        ho=mix(h,an,.66f)+perp(dir)*(.025f+.054f*E(.37f,.19f,length(an-h)));
        ho.y=max(ho.y,h.y+.114f);
        st=joint(h,ho,.163f,.153f,-.75f);
    }
    return {h,st,ho,an,heel,toe,turn};
}
float2 legCurve(Leg l,int part,float u,float v,bool fore){
    float w=v*2.f-1.f;
    float2 collar=mix(l.heel,l.toe,.5f)+rot(P(-.006f,-.022f),-l.bend);
    float2 center=mix(l.heel,l.toe,.5f);
    float2 k[6]={l.hip,l.stifle,l.hock,l.ankle,collar,center};
    float radii[6]={fore?.069f:.086f,fore?.033f:.043f,fore?.017f:.018f,.0155f,.017f,.020f};
    int a=part,b=a+1;
    float2 t0=normalize(k[b]-k[max(0,a-1)]);
    float2 t1=normalize(k[min(b+1,5)]-k[a]);
    float2 qa=k[a]-perp(t0)*radii[a]*w;
    float2 qb=k[b]-perp(t1)*radii[b]*w;
    float len=length(qa-qb);
    float2 delta=-perp(normalize(k[b]-k[a]));
    float2 q=cb(qa,qa+len*.26f*t0,qb-len*.237f*t1,qb,u);
    float z=sin(PI*u);
    float bulge=part==0?.012f:part==1?.003f-.019f*u:part==2?-.006f:part==3?-.0032f:.0005f;
    q+=delta*z*(bulge*w+.0027f*sin(5.f*u+8.f*v)*float(part<=2));
    if(part==4) q=mix(q,mix(qa,mix(l.heel,l.toe,v),u),u);
    return q;
}
void hair(Pen pen,int i,int kind, Motion m){
    float3 r=float3(hash2(P(i,kind)+14.37f),h1(i*2.38f+kind));
    float a=(i+.5f)/160.f;
    bool tail=kind==0;
    float2 last=0.f;
    float2 base=tail?P(-.263f+.026f*r.x,-.157f+.032f*r.y):
        cb(P(.168f,-.18f),P(.243f,-.207f),P(.363f,-.346f),P(.462f,-.322f),a);
    float size=tail?.396f+.14f*r.z+.046f*m.k:.094f+.154f*r.x+.069f*a;
    float e=(.062f+.22f*pow(r.x,3.f))*(tail?1.05f:.87f);
    for(int j=0;j<=52;j++){
        float u=float(j)/52.f;
        float wave=m.phase*TAU-u*5.11f-(tail?0.f:base.x*11.f);
        float2 p=torso(base,m);
        p.x-=size*u;
        if(tail){
            p.y+=.103f*u-.042f*sin(PI*u)+(.123f*(a-.5f)-.065f*m.k)*u;
            p.y+=.062f*sin(wave)*u+.026f*sin(1.6f*wave+2.f*a)*u+.016f*sin(wave*2.2f+5.f*r.y)*u;
            p.y+=.041f*u*sin(a*14.f+r.x*2.f);
        }else{
            p.y+=.022f*u-.039f*sin(u*PI)+(.092f*(r.y-.5f)-.023f*m.k)*u;
            p.y+=.024f*sin(wave+a*8.f)*u+.014f*sin(wave*2.f+.45f*r.z)*u;
            p.y-=.016f*sin(14.f*u+5.f*r.z)*u;
        }
        float k=(tail?3.16f:2.90f)+.37f*u;
        float glow=1.f+5.f*gauss((m.t-k)*8.f);
        if(j>0)threadLine(pen,last,p,e*(1.f-u*.55f)*(.38f+.62f*E(.0f,.21f,u))*glow*(.74f+.26f*sin(14.f*u+8.f*r.y)));
        last=p;
    }
}
// Cubic outlines for the barrel, shoulders, neck and head.
kernel void silks(ARGS){
    Pen pen={(device atomic_uint *)B,s.w,s.h};
    Motion m=horseTime(s.t);int i=ij.x,group=ij.y;
    if(group<2){hair(pen,i,group,m);return;}
    float2 r=hash2(float2(ij)+46.12f);
    float random=hash(float2(ij)+.782f);
    if(group<22){
        int leg=(group-2)/5,part=(group-2)%5;
        int count=part==0?53:part==1?36:part==2?27:part==3?18:26;
        if(i>=count) return;
        float a=(i+.5f*r.x)/float(count-1);
        float v=.5f-.5f*cos(PI*a);
        Leg l=limbs(leg,horseTime(s.t+.0017f*sin(v*PI*3.f)));float2 last=0.f;
        if(part==4&&i==0){
            Leg foot=limbs(leg,m);
            threadLine(pen,foot.heel,foot.toe,1.52f);
            threadLine(pen,foot.heel+rot(P(-.004f,-.021f),-l.bend),foot.toe+rot(P(-.006f,-.022f),-l.bend),.55f);
        }
        float energy=(.137f+.23f*r.y*r.y+.246f*pow(abs(2.f*v-1.f),12.f))*(leg%2==0?.57f:1.f);
        if(part==4)energy*=1.81f; if(part==0)energy*=.64f;
        for(int j=0;j<=16;j++){
            float u=float(j)/16.f;
            float2 p=legCurve(l,part,u,v,leg>=2);
            if(j>0)threadLine(pen,last,p,energy*(.74f+.26f*sin(u*9.f+random*13.f))*(part==0?E(.01f,.49f,u):1.f));
            last=p;
        }
        return;
    }
    Spline top,bot; int n=52; float wt=.117f;
    switch(group){
    case 22: // barrel
        top={P(-.289f,-.143f),P(-.212f,-.243f),P(-.044f,-.119f),P(.172f,-.189f)};
        bot={P(-.268f,-.023f),P(-.139f,.036f),P(.06f,.05f),P(.193f,.005f)};
        n=126;break;
    case 23: // gluteus
        top={P(-.282f,-.035f),P(-.366f,-.188f),P(-.218f,-.236f),P(-.103f,-.176f)};
        bot={P(-.19f,.032f),P(-.102f,.042f),P(-.057f,-.088f),P(-.106f,-.149f)};
        n=74;wt=.103f;break;
    case 24: // shoulder
        top={P(.039f,-.153f),P(.192f,-.238f),P(.314f,-.197f),P(.311f,-.082f)};
        bot={P(.109f,.009f),P(.196f,.044f),P(.266f,.018f),P(.299f,-.044f)};
        n=74;break;
    case 25: // neck
        top={P(.12f,-.175f),P(.27f,-.204f),P(.305f,-.35f),P(.464f,-.32f)};
        bot={P(.27f,-.025f),P(.317f,-.013f),P(.331f,-.129f),P(.479f,-.192f)};
        n=100;wt=.121f; break;
    case 26: // nose
        top={P(.43f,-.316f),P(.522f,-.345f),P(.551f,-.243f),P(.634f,-.195f)};
        bot={P(.429f,-.209f),P(.444f,-.158f),P(.531f,-.201f),P(.602f,-.133f)};
        n=53; wt=.171f;break;
    case 27: // muzzle
        top={P(.605f,-.216f),P(.647f,-.192f),P(.66f,-.174f),P(.625f,-.149f)};
        bot={P(.566f,-.155f),P(.61f,-.125f),P(.615f,-.124f),P(.634f,-.153f)};
        n=22;wt=.16f;break;
    case 28:
        top={P(.433f,-.32f),P(.409f,-.334f),P(.416f,-.374f),P(.411f,-.379f)};
        bot={P(.463f,-.31f),P(.452f,-.359f),P(.431f,-.367f),P(.411f,-.379f)};
        n=11;wt=.25f;break;
    case 29:
        top={P(.462f,-.321f),P(.455f,-.359f),P(.475f,-.364f),P(.482f,-.387f)};
        bot={P(.489f,-.315f),P(.498f,-.35f),P(.481f,-.375f),P(.482f,-.387f)};
        n=11;wt=.24f;break;
    case 30: // reflected line at the withers
        top={P(-.235f,-.174f),P(-.075f,-.106f),P(.126f,-.141f),P(.315f,-.26f)};
        bot={P(-.21f,-.125f),P(-.015f,-.073f),P(.133f,-.106f),P(.335f,-.226f)};
        n=23;wt=.157f;break;
    case 31:
        top={P(-.126f,-.168f),P(-.243f,-.173f),P(-.275f,-.083f),P(-.181f,.018f)};
        bot={P(-.126f,-.142f),P(-.174f,-.111f),P(-.202f,-.087f),P(-.145f,-.012f)};
        n=18;wt=.23f;break;
    case 32:
        top={P(.185f,-.199f),P(.201f,-.145f),P(.103f,-.126f),P(.151f,.005f)};
        bot={P(.24f,-.166f),P(.256f,-.102f),P(.17f,-.086f),P(.201f,.01f)};
        n=22;wt=.186f;break;
    case 33:
        top={P(.388f,-.28f),P(.386f,-.183f),P(.46f,-.145f),P(.505f,-.213f)};
        bot={P(.429f,-.285f),P(.411f,-.224f),P(.46f,-.186f),P(.504f,-.238f)};
        n=16;wt=.188f;break;
    case 34: // eye ridge
        top={P(.463f,-.274f),P(.48f,-.289f),P(.502f,-.296f),P(.518f,-.276f)};
        bot={P(.468f,-.268f),P(.48f,-.261f),P(.499f,-.264f),P(.513f,-.272f)};
        n=7;wt=.64f;break;
    case 35:
        top={P(.574f,-.173f),P(.588f,-.162f),P(.62f,-.153f),P(.638f,-.165f)};
        bot={P(.57f,-.17f),P(.589f,-.158f),P(.613f,-.145f),P(.634f,-.163f)};
        n=4;wt=.58f;break;
    case 36:
        top={P(.589f,-.194f),P(.602f,-.208f),P(.627f,-.19f),P(.624f,-.183f)};
        bot={P(.59f,-.193f),P(.608f,-.17f),P(.612f,-.176f),P(.625f,-.18f)};
        n=5;wt=.33f;break;
    case 37:
        top={P(.484f,-.276f),P(.488f,-.283f),P(.498f,-.279f),P(.5f,-.275f)};
        bot={P(.484f,-.276f),P(.488f,-.268f),P(.496f,-.269f),P(.5f,-.275f)};
        n=8;wt=1.1f;break;
    case 38:
        top={P(-.277f,-.166f),P(-.12f,-.218f),P(.036f,.05f),P(.368f,-.229f)};
        bot={P(-.213f,-.174f),P(-.023f,-.195f),P(.08f,.096f),P(.319f,-.15f)};
        n=22;wt=.101f;break;
    case 39:
        top={P(-.268f,-.036f),P(-.119f,.104f),P(.202f,-.046f),P(.433f,-.315f)};
        bot={P(-.247f,-.095f),P(-.129f,.11f),P(.129f,-.005f),P(.376f,-.286f)};
        n=17;wt=.112f;break;
    case 40:
        top={P(.308f,-.192f),P(.434f,-.356f),P(.522f,-.315f),P(.613f,-.176f)};
        bot={P(.282f,-.141f),P(.462f,-.313f),P(.48f,-.296f),P(.61f,-.172f)};
        n=13;wt=.151f;break;
    default:return;
    }
    if(i>=n)return;
    float v=mix(.5f-.5f*cos(PI*(i+.31f*r.y)/float(n-1)),r.x,.107f);
    float power=wt*(.3f+1.8f*r.x*r.x+1.1f*pow(abs(v*2.f-1.f),16.f));
    float2 last=0.f;
    for(int j=0;j<=40;j++){
        float u=float(j)/40.f;
        float2 a=evalCurve(top,u),b=evalCurve(bot,u);
        float vv=v+(.024f*sin(u*7.f+v*23.f+r.y*3.5f)+.071f*sin(u*TAU+v*11.f))*sin(v*PI);
        float2 q=mix(a,b,vv);
        if(group<=25)q.y+=.012f*sin(v*22.f+r.y*TAU+u*5.f)*sin(v*PI);
        float mask=1.f;
        if(group<34||group>37){
            mask*=E(.009f,.02f,length((q-P(.492f,-.276f))*P(.79f,1.5f)));
            mask*=E(.008f,.016f,length(q-P(.609f,-.19f)));
        }
        float energy=power*mask*(.61f+.39f*sin(11.f*u+14.f*random+6.f*v));
        energy*=group<=25?(.17f+.83f*E(.0f,.154f,min(u,1.f-u))):(.55f+.45f*E(.0f,.09f,min(u,1.f-u)));
        energy*=1.f+1.3f*gauss((m.t-3.02f+.36f*q.x)*7.f);
        float2 p=torso(q,m);
        if(j>0)threadLine(pen,last,p,energy);
        last=p;
    }
}
kernel void ember(ARGS){
    Pen pen={(device atomic_uint *)B,s.w,s.h};
    Motion m=horseTime(s.t);
    int i=ij.y;
    float u=fract(m.phase-contact(i)); float3 r=float3(hash2(float2(ij)+1.5f),hash(float2(ij)+16.2f));
    float age=u-.091f*r.y;
    if(age<0.f||age>.57f) return;
    float2 p=hoof(i,.091f*r.y,m);
    float2 v=P(-1.78f-.42f*m.k-1.42f*r.x+1.24f*r.z,-.18f-1.36f*r.z);
    float2 q=p+v*age+P(0.f,3.9f*age*age);
    if(q.y>.306f)return;
    float2 d=(v+P(0.f,7.8f*age))*.007f*(1.f-age);
    threadLine(pen,q,q-d,(.85f+2.9f*r.x*r.x)*exp(-7.f*age));
}
kernel void night(ARGS){
    float2 p=pos(ij,s);float t=s.t;
    float u=p.x+.03f*t;
    float3 c=mix(float3(.003f,.008f,.024f),float3(.089f,.133f,.182f),E(-.55f,.215f,p.y));
    float n=fb(P(u*2.f,p.y*6.f)-1.9f);
    c+=float3(.041f,.073f,.106f)*gauss(length((p-P(.42f,-.05f))*P(.94f,2.43f)));
    c+=float3(.074f,.094f,.121f)*n;
    float2 z=P(u,p.y);
    float2 star=floor(z*71.f),at=fract(z*71.f);
    float2 r=hash2(star+2.9f);
    c+=gauss(19.f*length(at-r))*.45f*E(.89f,.996f,hash(star));
    for(int i=0;i<4;i++){
        float k=float(i);
        float x=p.x+t*(.067f+.068f*k*k);
        float y=.074f+.052f*k-(.29f-.041f*k)*fb(P(2.4f*x,k*3.3f));
        y+=.042f*sin(x*5.82f+1.3f*k);
        c=mix(c,float3(.037f,.071f,.106f)*(1.05f-.253f*k)+.019f*fb(P(x*12.f,p.y*5.f)),E(y-.008f,y+.008f,p.y));
    }
    float fog=fb(P((p.x+.33f*t)*2.6f,p.y*18.f));
    c+=gauss((p.y-.18f)*15.f)*float3(.115f,.163f,.212f)*fog;
    float speed=2.907f*t+.87f*max(0.f,t-3.f);
    float grit=fb(P(7.f*(p.x+speed),452.f*p.y));
    float line=E(.222f,.237f,p.y);
    c=mix(c,float3(.021f,.047f,.068f)*(.23f+grit*grit*2.2f)+.016f*gauss((p.y-.247f)*23.f),line);
    c+=float3(.127f,.179f,.201f)*E(.67f,.85f,grit)*gauss(12.f*(p.y-.307f));
    uint j=ij.y*s.w+ij.x;A[j]=float4(c,0.f);B[j]=0.f;
}
inline float lightAt(device float4* buf,int x,int y,constant Shot& s){
    int i=clamp(y,0,s.h-1)*s.w+clamp(x,0,s.w-1);
    return float(((device uint *)buf)[4*i])/16384.f;
}
kernel void diffuse(ARGS){
    int x=ij.x,y=ij.y;
    float z=lightAt(B,x,y,s),k=float(s.h)/1080.f;
    float3 light=0.f;
    for(int i=-12;i<=12;i++){
        float f=float(i);
        light.x+=lightAt(B,x+int(round(f*k*.39f)),y,s)*gauss(f*.155f)*.088f;
        light.y+=lightAt(B,x+int(round(f*k*1.75f)),y,s)*gauss(f*.137f)*.078f;
        light.z+=lightAt(B,x+int(round(f*k*6.f)),y,s)*gauss(f*.149f)*.086f;
    }
    // Alpha stores the raw line, RGB has three glow radii.
    uint j=ij.y*s.w+ij.x;
    A[j].w=z;
    device float *planes=(device float*)B;
    planes[4*j+1]=light.x; planes[4*j+2]=light.y; planes[4*j+3]=light.z;
}
float4 flux(device float4* sky, device float4* buf, int2 xy,constant Shot& s){
    int x=clamp(xy.x,0,s.w-1),y=clamp(xy.y,0,s.h-1);
    float3 c=0.f;
    float k=float(s.h)/1080.f;
    for(int j=-10;j<=10;j++){
        float f=float(j);
        int3 q=clamp(y+int3(round(float3(.41f,1.73f,6.1f)*f*k)),0,s.h-1);
        c+=float3(buf[x+s.w*q.x].y,buf[x+s.w*q.y].z,buf[x+s.w*q.z].w)*gauss(f*.173f)*.098f;
    }
    return float4(c,sky[x+y*s.w].w);
}
float3 copper(float4 b){
    float sharp=b.w;
    return float3(2.57f,.867f,.259f)*sharp+float3(1.04f,.358f,.088f)*b.x+
           float3(1.06f,.232f,.046f)*b.y+float3(1.16f,.24f,.037f)*b.z;
}
kernel void wetFilm(ARGS){
    float2 p=pos(ij,s);int idx=ij.y*s.w+ij.x;
    float3 c=A[idx].rgb;
    float4 heat=flux(A,B,int2(ij),s);
    float3 fire=copper(heat);
    if(p.y>.298f){
        float y=p.y-.305f;
        float x=p.x+2.907f*s.t+.87f*max(0.f,s.t-3.f);
        float n=noise(P(x*3.f,p.y*387.f)),l=fb(P(x*13.f,p.y*290.f));
        float ripple=(n-.5f)*.53f+(l-.49f)*.57f;
        float2 q=P(p.x+ripple*(.021f+y*.36f),.305f-y*3.6f+ripple*(.055f+y*.94f));
        float4 glint=flux(A,B,int2(q*s.h+.5f*P(s.w,s.h)),s);
        float3 reflectLight=copper(glint);
        fire+=reflectLight*E(.298f,.309f,p.y)*(.31f+.58f*n*n+.22f*l)*E(.64f,.297f,p.y);
        fire+=float3(.24f,.092f,.029f)*l*l*E(.48f,.296f,p.y);
    }
    c=1.f-exp(-1.3f*c-1.05f*fire);
    c=pow(c,float3(.89f,.95f,1.f))*(1.06f-.37f*sq(p));
    c+=.012f*(hash(float2(ij))-.5f);
    writeRGB(rgb,idx,c);
}
