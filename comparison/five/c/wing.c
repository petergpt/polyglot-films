// Rain on a Butterfly. Light reflected off rows of shingles, through spherical caps.
#include "camera.h"

typedef struct {float row,dx,bend,lean,tip,width,length,phase,ridge,light,tint; unsigned seed;} Scale;
static Scale plates[30][30];
static float timeWing,flex1,flex2;
static void moult(void){
    for(int r=-13;r<17;r++)for(int j=-15;j<15;j++){
        unsigned id=hash(172662u*r+71293u*j);
        Scale *s=&plates[r+13][j+15];
        s->row=r*106;
        s->dx=(j+.5f*(r&1))*141 + 12*(rnd(id)-.5f);
        s->bend=14*(rnd(id+21)-.5f);
        s->lean=16*(rnd(id+3)-.5f);
        s->tip=2.5f+rnd(id+16)*2.6f;
        s->width=80+10*rnd(id+9);
        s->length=202+36*rnd(id+22);
        s->phase=rnd(id+15)*TAU;
        s->ridge=21.5f+5*rnd(id+5);
        s->light=rnd(id+13);
        s->tint=rnd(id+14);
        s->seed=id;
    }
}
static inline P wingMap(float x,float y){
    x-=960;y-=540;
    float a=x*.929f+y*.37f,b=y*.929f-x*.37f;
    float u=a+52*sinf(.0032f*b+.0013f*a+flex1*.24f)+.000037f*a*a+8*flex1;
    float v=b+57*sinf(.003f*a-.0007f*b+flex2*.35f)+.000066f*b*b+13*flex2;
    return p2(u,v);
}
static inline C pigment(float x,float y){
    P co=wingMap(x,y);float u=co.x,v=co.y;
    int row=(int)floorf(v/106);
    float gap=80,s=0,h=0,d=0,edge=0;
    Scale *a=NULL;
    // Oldest row lies on top. Track the distance from the projecting rim
    // to shade the scale immediately below.
    for(int r=row-2;r<=row;r++){
        int ix=(int)floorf(u/141-.5f*(r&1)+.5f);
        for(int pass=0;pass<2;pass++){
            int j=ix+(pass?(u>141*(ix+.5f*(r&1))?1:-1):0);
            Scale *q=&plates[r+13][j+15];
            float l=(v-q->row)/q->length;
            float dx=u-q->dx-q->lean*(l-.5f)-q->bend*l*(l-1)*4;
            float width=q->width*(.81f+.21f*l-.53f*sq(l-.74f));
            float b=dx/width;
            if(fabsf(b)>1.34f)continue;
            float rim=q->length-34*b*b-32*pow4(b*b)-7*pow4(b)
                +q->tip*sinf(15*b+q->phase)+1.7f*sinf(40*b+q->phase)+.95f*sinf(135*b);
            float dist=fminf(width-fabsf(dx),rim-(v-q->row));
            if(dist>0){s=b;h=l;a=q;d=dist;edge=rim-(v-q->row);goto found;}
            gap=fminf(gap,-dist+(l<.4f?35:0));
        }
    }
found:
    if(!a)return rgb(.008f,.022f,.037f);
    float lane=s*a->ridge*.5f+.08f*sinf(4*h+a->phase)+.057f*sinf(22*s+5*h);
    float phase=frac(lane);
    float lr=rnd(a->seed+47*(int)floorf(lane));
    float barb=cosf(TAU*(phase+.033f*sinf(v*.42f+a->phase)));
    float rail=pow4(.5f+.5f*barb);
    float detail=ss(6.35f,1.37f,I);
    float small=ss(3.25f,.95f,I);
    float bar=(.5f+.5f*sinf(2.46f*v+4*s+2*sinf(lane*.35f+v*.086f)+lr*1.4f));
    float gloss=ss(.14f,.68f,h);
    float sh=ss(-.4f,3,gap)*(.22f+.78f*ss(-1,34,gap));
    float rim=ss(3.1f,.1f,d);
    float wave=.52f*sinf(.0042f*u+.0033f*v+timeWing*1.54f+.2f)
        +.28f*cosf(v*.006f-u*.002f-timeWing*1.85f)+.18f*flex1;
    float bend=.5f*sq(s-.1f)+.6f*sq(h-.72f);
    float tilt=wave+.22f*s+.5f*(a->tint-.5f)+.07f*sinf(11*h+a->phase)-bend;
    float band=cosf(.0058f*u-.0023f*v+.8f*sinf(v*.006f)+.6f*sinf(u*.003f));
    float chroma=tilt*.75f+.39f*band+.27f*sinf(.0035f*v+1.4f);
    float gold=ss(.51f,.8f,chroma+.26f*(a->tint-.5f));
    float aqua=ss(-.58f,-.015f,chroma);
    float green=ss(-.03f,.46f,chroma);
    C c=mix(rgb(.18f,.24f,.81f),rgb(.015f,.69f,1.20f),aqua);
    c=mix(c,rgb(.055f,1.04f,.69f),green);
    c=mix(c,rgb(1.44f,.74f,.10f),gold);
    float ink=ss(.83f,1.07f,-band+.2f*(.5f-a->light));
    float lilac=ss(.55f,.92f,-chroma);
    c=mix(c,rgb(.42f,.16f,.82f),lilac);
    c=mix(c,rgb(.09f,.155f,.255f)+.18f*c,ink*.79f);
    float shimmer=.65f+.25f*cosf(tilt*5.3f+.28f)+.1f*cosf(tilt*12.4f);
    float stripe=.49f+.49f*rail+.19f*barb+.205f*(bar-.5f)*small;
    float lamella=blend(.62f,stripe,detail);
    float shine=sat(1-fabsf(tilt+.09f*(lr-.5f)+.16f*cosf(7*h+a->phase)-.15f)*4.6f);
    float speck=rand2((int)floorf(lane*4+u*.11f),(int)floorf(v*.62f));
    float deflect=(.81f+.34f*lr)*(.84f+.24f*a->light);
    float fringe=ss(19,0,edge);
    float enamel=(.22f+.78f*gloss)*(.75f+.25f*ss(1,.4f,fabsf(s)));
    C base=c*(lamella*deflect*(.42f+.68f*shimmer)*enamel);
    base+=rgb(.84f,.98f,1.12f)*pow4(shine)*(.15f+.54f*rail*detail)*(.5f+.5f*lr);
    base+=rgb(.75f,.81f,.76f)*pow8(speck)*(.22f+.38f*rail)*shine*small;
    base+=(c*.47f+rgb(.18f,.23f,.21f))*fringe*(.2f+.65f*rail);
    base=mix(base,base*.33f+rgb(.45f,.66f,.63f)*(.43f+.44f*lr),rim*.52f);
    base*=sh*(.29f+.71f*ss(-.2f,2.3f,d))*(.925f+.16f*speck);
    base+=rgb(.008f,.019f,.04f)+.025f*c;
    return base;
}

// Moving contact line in screen space. Slower uphill, faster on the release.
typedef struct {P c;float r,w,az;} Drop;
typedef struct {Drop a,b;float neck;} Pair;
static P path(float t){
    return p2(363+197*t-14*sinf(3.2f*t),228+104*t+26*sinf(2*t-.3f));
}
static P cling(P x,float t,float event){
    return x+p2(9*(sinf(1.43f*t)-sinf(1.43f*event)),14*(cosf(1.81f*t)-cosf(1.81f*event)));
}
static Pair collision(float t){
    const float hit[]={2,3.5f},small[]={95,89},angle[]={-.08f,1.16f};
    Pair drops={{path(t),145,.013f*sinf(t*5),.43f},{{0,0},0,0,0},0};
    for(int i=0;i<2;i++){
        float dt=t-hit[i],f=ss(0,.39f,dt);
        float r=drops.a.r,r2=cbrtf(cube(r)+cube(small[i]));
        P p=cling(path(hit[i])+(r+small[i]-.75f)*dir(angle[i]),t,hit[i]);
        if(dt>=0){
            float kick=dt*8*expf(-dt*3.2f);
            drops.a.c+=kick*dir(angle[i])*38;
            drops.a.w+=.27f*ss(.05f,.26f,dt)*expf(-dt*3.12f)*sinf(dt*26)*(i?-1:1);
            drops.a.az+=.45f*expf(-dt*5)*sinf(dt*18);
            drops.a.r=blend(r,r2,f);
        }
        if(dt>=-.7f && dt<.39f){
            drops.b=(Drop){lerp(p,drops.a.c,f),small[i]*(1-f*f*.31f),-.022f,angle[i]};
            drops.neck=blend(.052f,.64f,ss(-.035f,.24f,dt));
        }
    }
    return drops;
}
static inline float cap(P p,Drop d){
    P n=(p-d.c)/d.r;
    float axis=n.x*cosf(d.az)+n.y*sinf(d.az);
    return 1-dot(n,n)-d.w*(dot(n,n)-2*axis*axis)-.019f*n.y*sinf(5*n.x+timeWing*1.8f);
}
static inline float field(P p,Pair q){
    float x=cap(p,q.a);
    if(q.b.r==0)return x;
    float y=cap(p,q.b)*(q.b.r/q.a.r);
    float z=fmaxf(0,q.neck-fabsf(y-x));
    return fmaxf(x,y)+.25f*z*z/q.neck;
}
static Film levels[5];
static int border;
static inline C sampleWing(P p,float blur){
    P a=p*S+border-.5f;
    int l=(int)clamp(blur,0,3);
    return mix(level(levels[l],a.x,a.y,1<<l),level(levels[l+1],a.x,a.y,2<<l),sat(blur-l));
}
static inline float focus(P p){
    P q=p-path(timeWing);
    float def=fabsf(.36f*q.x+.9f*q.y+64*sinf(.006f*p.x+timeWing));
    float k=sq(def*.0025f)*5*S;
    return clamp(log2f(1+k),0,4);
}
static inline C wet(P p,C bg,Pair q,float df){
    float f=field(p,q),R=q.a.r;
    float r=R;
    if(q.b.r>0){
        float local=ss(-.48f,.48f,cap(p,q.b)*(q.b.r/R)-cap(p,q.a));
        r=blend(R,q.b.r,local);
    }
    f*=R/r;
    float shade=field(p-p2(.20f,.28f)*r,q)*R/r;
    bg*=1-.59f*ss(-.39f,.29f,shade);
    float ca=field(p-p2(.21f,.29f)*r,q)*R/r;
    bg+=rgb(.61f,.86f,.91f)*expf(-sq((ca+.015f)*6.2f))*.17f*ss(-.14f,-.75f,f);
    if(f<-.125f)return bg;
    float w=.62f;
    P g=p2(field(p-p2(w,0),q)-field(p+p2(w,0),q),
           field(p-p2(0,w),q)-field(p+p2(0,w),q))*(R/(4*w));
    float rho=mag(g);
    P d=g/fmaxf(.001f,rho);
    float z=sqrtf(fmaxf(.002f,f));
    float den=1/sqrtf(dot(g,g)+z*z+.035f);
    P norm=g*den;float nz=z*den;
    float h=fmaxf(0,(z-.02f)*.90f+.025f);
    float dist=r*h*.57f/(nz+.31f);
    P target=p-norm*dist+(p2(3.1f,5.6f)*h);
    float softness=ss(.36f,.02f,nz);
    C glass=sampleWing(target,.075f+df*.29f+softness*1.04f);
    glass.r=sampleWing(target+.012f*dist*norm,.07f+df*.29f+softness*1.04f).r;
    glass.b=sampleWing(target-.019f*dist*norm,.07f+df*.29f+softness*1.04f).b;
    float fr=.044f+.85f*pow4(1-nz);
    float lower=ss(-.1f,.77f,d.y+d.x*.45f);
    float glow=ss(.79f,.93f,rho)*ss(1.03f,.95f,rho);
    C env=mix(rgb(.86f,1.14f,1.32f),rgb(.01f,.055f,.115f),ss(-.48f,.03f,norm.y));
    C c=mix((glass-.13f)*1.17f+.14f,env,fr);
    c*=.33f+.67f*ss(.02f,.37f,nz);
    c+=rgb(.35f,.87f,.95f)*lower*ss(.46f,.92f,rho)*(.13f+.32f*pow4(rho));
    c+=rgb(.93f,1.03f,1.06f)*lower*glow*.28f;
    c+=env*glow*(.31f+.22f*sinf(norm.x*16));
    // A source through foliage and its secondary highlights. These are reflections
    // in normal space, so they travel with the changing curvature of the bead.
    P n2=norm+p2(.064f*sinf(.003f*p.y),.036f*cosf(.004f*p.x));
    P k=rot(n2-p2(-.315f,-.49f),.53f);
    float patch=sq(k.x/.338f)+sq(k.y/.146f);
    float glint=ss(1.26f,.72f,patch);
    float leaf=oct(16*norm.x+p.x*.0015f,14*norm.y);
    glint*=.27f+.93f*ss(.27f,.73f,leaf);
    float fleck=ss(.045f,.022f,mag(n2-p2(.055f,-.63f)))+ss(.027f,.016f,mag(n2-p2(.129f,-.62f)));
    c+=rgb(.82f,.93f,1.01f)*(glint+fleck+.47f/(1+2*patch));
    float arc=sq((rho-.87f)/.045f)+sq((d.x+.76f)/.27f);
    c+=rgb(1.13f,1.14f,1.10f)*expf(-arc);
    c+=rgb(.86f,.95f,1.10f)*.15f*expf(-sq((rho-.705f)/.18f))*ss(-.19f,-.89f,d.y);
    float line=expf(-sq((f-.036f)*52));
    c+=rgb(.84f,.93f,1.10f)*line*(.29f+.45f*lower);
    float aa=(I+df*1.6f)/r;
    return mix(bg,c,ss(-aa,aa,f));
}
static void render(float t){
    timeWing=t;flex1=sinf(t*1.43f);flex2=cosf(t*1.81f);
    moult();border=(int)(24*S)+2;
    levels[0]=film(W+border*2,H+border*2);
    each(levels[0]){
        pixel(levels[0],x,y)=pigment((x-border+.5f)*I,(y-border+.5f)*I);
    }
    for(int i=1;i<5;i++)levels[i]=halfFilm(levels[i-1]);
    Pair main=collision(t);
    Pair droplets[85];int n=0;
    for(int i=0;i<2;i++){
        float hit=i?3.5f:2,r=i?89:95;
        if(t>=hit-.7f)continue;
        float prev=i?cbrtf(cube(145)+cube(95)):145;
        P pos=cling(path(hit)+(prev+r-.75f)*dir(i?1.16f:-.08f),t,hit);
        droplets[n++]=(Pair){{pos,r,-.022f,i?1.16f:-.08f},{{0,0},0,0,0},0};
    }
    int staticStart=n;
    for(int i=0;i<83;i++){
        P p=p2(1920*rnd(72*i+2),1080*rnd(371*i+31));
        if(fabsf(p.y-26-p.x*.528f)<297)continue;
        float r=3+pow4(rnd(i+87))*34;
        int crowded=0;
        for(int j=staticStart;j<n;j++){
            if(mag(droplets[j].a.c-cling(p,t,1))<r+droplets[j].a.r+11)crowded++;
        }
        if(crowded)continue;
        droplets[n++]=(Pair){{cling(p,t,1),r,.024f,.3f},{{0,0},0,0,0},0};
    }
    each(frame){
        P p=(p2(x,y)+.5f)*I;
        pixel(frame,x,y)=sampleWing(p,focus(p)*.84f);
    }
    for(int i=0;i<=n;i++){
        Pair q=i<n?droplets[i]:main;
        float size=q.b.r==0?q.a.r*1.68f:535;
        int x0=fmaxf(0,(q.a.c.x-size)*S),x1=fminf(W,(q.a.c.x+size)*S+1);
        int y0=fmaxf(0,(q.a.c.y-size)*S),y1=fminf(H,(q.a.c.y+size)*S+1);
        for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){
            P p=(p2(x,y)+.5f)*I;
            C *bg=&pixel(frame,x,y);
            *bg=wet(p,*bg,q,focus(p));
        }
    }
    // A shallow focal plane softens off-axis highlights and colour together.
    repeat(k,5)release(levels[k]);
    levels[0]=frame;
    for(int i=1;i<5;i++)levels[i]=halfFilm(levels[i-1]);
    each(frame){
        float a=focus((p2(x,y)+.5f)*I)*.74f;
        if(a>.001f){
            int l=(int)a;
            C low=l?level(levels[l],x,y,1<<l):pixel(frame,x,y);
            pixel(frame,x,y)=mix(low,level(levels[l+1],x,y,2<<l),a-l);
        }
        P v=((p2(x,y)+.5f)*I-p2(960,540))/p2(1190,848);
        C c=pixel(frame,x,y);
        c*=1-.32f*dot(v,v);
        c+=rgb(.007f,.008f,.013f);
        c+=(rand2(x*2,y*9)-.5f)*.017f;
        pixel(frame,x,y)=c;
    }
    for(int i=1;i<5;i++)release(levels[i]);
}
