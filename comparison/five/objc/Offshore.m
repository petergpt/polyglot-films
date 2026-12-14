// Offshore Wind. A thick overturning sheet above a projected short-wave field.
#import "Studio.h"

typedef struct {
    float time,heave,horizon,raise,breakage,crest,tip,impact;
    P centre,radius,sun;
    int w,h;
    float sx,sy;
    C *screen;
} Surf;
static Surf m;
finline float fb(float x,float y){
    float a=noise(x,y);
    float u=x*1.796f-y*1.22f,v=x*1.22f+y*1.796f;
    float b=noise(u,v);
    return a*.545f+b*.267f+.13f*noise(x*4.3f,y*4.3f)+.058f*noise(u*4.3f,v*4.3f);
}
finline float turbulence(float x,float y){
    return fabsf(noise(x,y)-.5f)+.5f*fabsf(noise(y*2.3,x*2.3)-.5f)+.25f*fabsf(noise(x*4.7,y*4.7)-.5f);
}
finline float shimmer(float x,float y){
    return .48f*noise(x,y)+.32f*noise(x*2.17f,y*2.2f)+.20f*noise(x*5.11f,y*5.15f);
}
finline C ivory(float l,float b){
    C c=mix(rgb(25,75,88),rgb(169,203,205),ss(.08,.69,l));
    c=mix(c,rgb(244,249,237),ss(.47,.97,l));
    return c+(rgb(38,10,-26)*b+rgb(14,8,0))*ss(.11,.76,l);
}
finline P crestPoint(float u,float depth){
    P at = m.centre;
    if(u<0)return at+p(u*m.radius.x,-m.radius.y*depth+49*u*u);
    if(u<PI*.5)return at+m.radius*p(sinf(u),-cosf(u))*depth;
    float fall=u-PI*.5f;
    return at+m.radius*p(depth+.132f*fall-.086f*fall*fall,fall);
}
finline float topHeight(float x){
    float v=(x-m.centre.x)/m.radius.x;
    return m.crest+(v<0?49*v*v:m.radius.y*(1-sqrtf(fmaxf(0,1-v*v))));
}
finline float backHeight(float x){
    float a=m.centre.x;
    float r=ss(a-269,a+990,x);
    return mix(m.crest+52,m.horizon+14,r)+53*ss(a+490,a+1090,x);
}
finline float surfaceMotion(float x,float y,float t){
    return 6*sinf(x*.019f+y*.014f-t*2.11f)+3*cosf(x*.039f-y*.011f+t*3.31f);
}

static C sky(P p0){
    P q=p0-m.sun;
    float X=p0.x,Y=p0.y,t=m.time;
    float a=1/(1+len2(q)*.000003f);
    float l=ss(-112,m.horizon,Y);
    C col=mix(rgb(46,80,117),rgb(219,162,109),l);
    float haze=.76f*fb(X*.002f+t*.033f,Y*.009f)+.24f*fb(X*.008f+t*.061f,Y*.031f);
    C clouds=mix(rgb(55,86,116),rgb(208,158,118),l);
    col=mix(col,clouds,.87f*ss(.49,.72,haze)*ss(1.08,.58,l));
    float streak=fb(X*.006f+t*.05f,Y*.055f);
    col+=rgb(27,12,8)*ss(.59,.73,streak);
    col+=rgb(71,36,19)*a+rgb(62,31,18)*sq(sq(a));
    col+=rgb(134,122,99)*ss(72,69,len(q));
    col+=rgb(34,24,13)*bell(q.y/8)*bell(q.x/240);
    return col;
}

static C distantSea(P pos){
    float x=pos.x,y=pos.y,t=m.time;
    float k=(y-m.horizon)*.027f;
    float n=noise(x*.018f+t*.35f,y*.38f+t);
    float f=noise(x*.077f+t*.53f,y*.89f-t*2);
    float light=bell((x-m.sun.x)/260.f);
    return rgb(20,61,75)+rgb(61,65,62)*expf(-k)+rgb(62,62,47)*ss(.38,.88,n)+
        rgb(203,133,66)*light*(.25+.88*ss(.77,.93,.68*n+.32*f));
}

// The shaded inside wall uses streamwise coordinates around the hollow.
static C wall(P at,float skyline,float crestEdge,float D){
    float t=m.time,x=at.x,y=at.y;
    P q=(at-m.centre)/m.radius;
    float r=sqrtf(len2(q)+.54f*(1-m.raise));
    float u=(q.y-.31f*q.x)/(.56f+.32f*r);
    float pass=x-181*t;
    float z=surfaceMotion(x,y,t);
    float field=fb((x+z-133*t)*.005f,(y+z+99*t)*.014f);
    float fine=shimmer((x+z-126*t)*.071f,(y+z+112*t)*.048f);
    field+=.155*(fine-.5f);
    float radial=mix(y*.69f,236*r,m.raise)+51*field+42*t;
    float flow=151*u+47*t;
    float bands=shimmer(radial*.051f,flow*.012f);
    float d=.43*noise(radial*.126,flow*.018)+.57*noise((x+y*.63+z)*.061,(y-111*t)*.007);
    float body=(y-skyline)/(m.horizon+152-skyline);
    float shell=sat(1.5-r);
    float shadow=ss(.28,.98,shell)*ss(-.78,-.16,q.y)*ss(-.55,1.93,t);
    float slope=ss(.22,1.87,q.x);
    float light=ss(.96,.052,body);
    float clear=.52*ss(.25,.96,r)+.47*light+.23*slope;
    clear+=.58f*(field-.5f)+.43f*(bands-.5f)+.29f*(d-.5f);
    float column=shimmer((x-73*t+.33*y+21*z*.15f)*.012f,(y+67*t)*.0038);
    clear+=.82f*(column-.5f)*ss(.41,1,r)+.13f*ss(-.1,.38,body)*(1-m.raise);
    clear+=.18f*bell((q.x+.47+q.y*.42)/.17)*light;
    clear-=shadow*.47f+ss(.22,.91,q.y)*.28f;
    C c=mix(rgb(3,21,32),rgb(1,102,107),ss(.04,.64,clear));
    c=mix(c,rgb(20,194,152),ss(.50,.87,clear));
    c=mix(c,rgb(164,232,161),ss(.85,1.22,clear));
    float gold=ss(m.centre.x+330,m.sun.x+91,x)*(.83+.17*field);
    c+=rgb(87,83,27)*gold*light;
    float veins=ss(.58,.88,turbulence((radial+18*field)*.092,flow*.028));
    float striae=ss(.56,.86,d)*ss(.21,.82,bands);
    c+=rgb(47,83,77)*(veins+striae)*(.38+light)*(.41+r*.43f);
    float curl=ss(.14,.85,body)*ss(1.6,.68,body);
    float wake=fb((pass+29*field)*.012,(y+.138*pass+41*bands)*.033);
    c+=rgb(46,76,79)*wake*curl*ss(.1,1.1,r);
    float fizz=ss(.627,.89,wake+.215*(d-.5)+.19*(fine-.5))*curl*ss(.25,.83,r);
    c=mix(c,ivory(.62+field*.32,.44),fizz*.84f);
    float brim=crestEdge-8+17*field+12*d+17*(fine-.5);
    float foamy=ss(brim+5,brim-14,y);
    c=mix(c,ivory(.63+.38*d,.85),foamy);
    return c;
}

static C underside(P at,float angular,float radial,float normal,float ragged){
    float t=m.time;
    float x=at.x,y=at.y;
    float a=angular*331;
    float n=99*radial;
    float wave=t*226;
    float f=fb(a*.009f-t*1.3f,n*.021f+t*.61);
    float e=shimmer((a-wave+71*f)*.018f,(n+18*f-46*t)*.081f);
    float bands=fb((a-wave)*.026f,(n+11*f-38*t)*.17f);
    float g=.54f*noise((a-wave*.88f)*.061f,(n+17*e-46*t)*.54f)
        +.46f*noise((a-wave)*.088f,(n+11*f-45*t)*1.18f);
    float wriggle=(e-.5)*.092+(g-.5)*.066;
    float high=ss(.05f,.89f,normal)+.51*(f-.5)+.85*(bands-.5)+.26*(g-.5);
    float alpha=ss(0,.98,angular);
    float bottom=ss(.57,1.1,angular);
    C liquid=mix(rgb(2,48,58),rgb(8,150,130),ss(-.25,.62,high));
    liquid=mix(liquid,rgb(81,210,162),ss(.51,.97,high));
    liquid=mix(liquid,rgb(211,234,172),ss(.93,1.31,high));
    liquid+=rgb(26,45,42)*ss(.49,1,bands);
    float v=clip(normal+wriggle,0,1);
    float froth=ss(.43,.89,v+(e-.5)*.52+(bands-.5)*.8+.16f*alpha);
    froth+=.81*ss(.53,.89,e)*ss(.3,.83,g)*bottom;
    float leading=ss(155,-14,ragged+82*(f-.5)+26*(e-.5)+31*(g-.5));
    froth=ss(.13,1,sat(froth+leading));
    float foam=.47+.39*v+.26*(f-.47)+.42*(e-.5)+.44*(g-.5)+.13*bottom;
    foam+=.081*sinf(y*.11+x*.014+t*3)*e;
    C crest=ivory(foam,.53+.33*bottom);
    float shine=ss(.63,.98,g)*ss(.57,.79,bands);
    C out=mix(liquid,crest,froth)+rgb(103,131,116)*shine;
    return out;
}
static C imageOfWave(P at){
    float x=at.x,y=at.y,t=m.time;
    P q=(at-m.centre)/m.radius;
    float rough=fb((x-119*t)*.012,(y+46*t)*.021);
    float grain=noise((x-84*t)*.48f,(y+74*t)*.43f);
    float top=topHeight(x);
    float shoulder=backHeight(x);
    float main=fminf(1,sat(m.tip/(PI*.5f)));
    float mask=sinf(main*PI*.5);

    float variation=(rough-.5)*62+9*(grain-.5);
    top+=variation*(.4+.56*ss(-.4f,.78f,q.x));
    shoulder+=19*sinf((x-95*t)*.007f)+variation*1.2;
    top=mix(top,shoulder+184,ss(mask-.03f,mask+.412f,q.x));
    float d0=top-shoulder;
    float surface=fminf(top,shoulder)-9*sq(sat(1-fabsf(d0)/36));
    float sea=m.horizon-11+9*noise(x*.017+t*1.21,41);
    if(y<surface){
        if(y<sea-7)return sky(at);
        if(y<sea+5)return mix(sky(at),distantSea(at),ss(sea-7,sea+5,y));
        return distantSea(at);
    }
    float theta=0,edge=0;
    if(q.x<=0){
        theta=q.x;
        edge=(y-top)/m.radius.y;
    } else if(q.y<0){
        theta=atan2f(q.x,-q.y);
        edge=1-len(q)+(variation/m.radius.y)*.63f;
    } else {
        theta=PI*.5f+q.y;
        edge=1+.132f*q.y-.086f*q.y*q.y-q.x+variation/m.radius.x;
    }
    float ragged=(m.tip-theta)*m.radius.y+variation*.97f;
    float thick=.247f+.062*ss(.27,1.6,theta)+.046*sinf(theta*4-3*t)+.33*ss(.65,-.91,theta);
    thick+=.127*ss(99,-41,ragged)+.06*(rough-.5f)+.03*(grain-.5f);
    float normal=1-edge/thick;
    ragged-=124*sq(normal-.48f);
    ragged+=37*(rough-.25f)+12*(grain-.5f);
    float alpha=ss(-.12,.18,normal)*ss(1.18,.95,normal)*ss(-.58,.35,theta)*ss(-19,11,ragged);
    if(alpha>.998f)return underside(at,theta,edge,normal,ragged);
    float seam=surface;
    C behind=wall(at,surface,seam,y-surface);
    if(alpha>.008f){
        C sheet=underside(at,theta,edge,normal,ragged);
        behind=mix(behind,sheet,alpha);
    }
    if(y>sea&&x>m.centre.x+722){
        C seaColor=distantSea(at);
        behind=mix(behind,seaColor,ss(728,1060,x-m.centre.x)*ss(sea,sea+31,y));
    }
    return behind;
}

finline float waveField(float a,float z,float t){
    float s=.12*cosf(.009f*a+z*.047f+1.94*t)+.09*sinf(.026f*a-.016f*z-t);
    s+=.16*cosf(.021f*a+z*.036f+t*2.64f)+.14*sinf(.012f*a-z*.052f+t*1.31f);
    float swell=noise(.0053*a+.276*t,z*.0121+t*.58);
    float detail=noise(.018f*a-t*.586f,.038f*z-t*1.21f);
    float bits=noise(.049f*a+t*.72f,.056f*z+1.3*t);
    return s + .98*swell+.42f*detail+.178f*bits-.8f;
}
static void ripples(){
    float t=m.time;
    for(int i=0;i<m.w;i++){
        float x=(i+.5f)*m.sx;
        float u=x-960;
        float priorY=m.horizon+8;
        C prev=rgb(22,68,78);
        int n=mini(690,(int)(m.h*.75f));
        float wallEnd=778+28*sinf(x*.005f+t*2.6)+27*(noise(x*.007f,t)-.5)-63*ss(m.centre.x+336,m.centre.x+845,x);
        for(int j=0;j<=n;j++){
            float z=.074f+1.23f*j/n;
            float Y0=m.horizon+428*z;
            float a=u/(.28+z),h=456/(z+.13f);
            float q=waveField(a,h,t);
            float Y=Y0+q*(12+57*z);
            int start=maxi((int)ceilf(priorY/m.sy-.5f),0),end=mini((int)ceilf(Y/m.sy-.5f),m.h);
            if(Y>wallEnd-48&&end>start){
                float gx=(waveField(a+2.23,h,t)-q)*14;
                float gy=(waveField(a,h+2.23,t)-q)*18;
                gy+=.2f*sinf(1.4f*q+t*2);
                float shine=ss(-.46,.75,gy);
                float far=ss(1.2,.35,z);
                float sun=bell((x-m.sun.x+130*gx)/(111+138*z));
                float stripe=shimmer(a*.05f+t*1.3,h*.13-t*1.5);
                float glitter=ss(.48,.84,stripe+.32*gy)*sun;
                float face=ss(-.28,.66,q);
                float left=ss(m.centre.x-630,m.sun.x,x);
                C water=mix(rgb(4,21,34),rgb(19,108,111),face*.87+.13*far);
                C reflection=mix(rgb(42,100,119),rgb(176,169,128),left*far);
                C current=mix(water,reflection,.67*shine);
                current+=rgb(96,60,21)*sun*(.48+.52*stripe)+rgb(206,163,86)*glitter;
                current+=rgb(80,118,115)*ss(.29,.95,gy)*face;
                float Spume=ss(.701,.86,stripe+.21*q+.04f*sinf(4.5f*t+h*.058f));
                current=mix(current,ivory(.42+.42*stripe,0),Spume*.68);
                for(int y=start;y<end;y++){
                    float here=(y+.5f)*m.sy;
                    float k=sat((here-priorY)/(Y-priorY));
                    C color=mix(prev,current,k);
                    float op=ss(wallEnd-27,wallEnd+37,here);
                    C *where=m.screen+i+y*m.w;
                    *where=mix(*where,color,op);
                }
                prev=current;
            }
            priorY=Y;
        }
    }
}
static void project(Frame f){
    for(int i=0;i<f.h;i++)for(int j=0;j<f.w;j++){
        P u=p((j+.5f)*m.sx,(i+.5f)*m.sy);
        C c=m.screen[i*f.w+j];
        float flare=bell(len(u-m.sun)/399)*ss(3.4,6.1,6.1-.88*m.breakage);
        c+=rgb(36,13,5)*flare;
        float v=1.052-.108*sq((u.x-941)/960)-.081*sq((u.y-552)/540);
        c*=v;
        c+=(rnd(i*5431+j)-.5f)*3;
        expose(f.pixels+3*(i*f.w+j),c);
    }
}
static void shape(float t){
    m.time=t;
    m.heave=13*cosf(2.28*t)+7*sinf(3.8*t);
    m.horizon=638+m.heave;
    m.sun=p(1607-5*t,491+m.heave);
    m.raise=ss(-.72,2.42,t);
    m.breakage=ss(3.59,4.8,t);
    m.crest=303-196*m.raise+m.heave+212*ss(3.75,5.72,t);
    m.radius=p(365+96*m.raise,298+61*m.raise);
    m.centre=p(301+t*99+236*ss(3.58,5.92,t),m.crest+m.radius.y);
    m.tip=-.05f+1.53f*ss(.06,2.81,t)+.303f*sq(fmaxf(t-2,0));
    m.impact=m.centre.x+m.radius.x+14;
}
// A compact optical-depth buffer lets droplets blend without compositing order.
typedef struct {float depth,light;} Vapor;
static Vapor *fog;
static void dotMist(P q,float R,float opacity,float tint){
    float s=R/m.sx;
    float X=q.x/m.sx-.5f,Y=q.y/m.sy-.5f;
    if(s<.93f){
        int x=(int)X,y=(int)Y;
        if(x<0||y<0||x>=m.w-1||y>=m.h-1)return;
        float u=X-x,v=Y-y,l=opacity*s*s*1.68f;
        Vapor *a=fog+y*m.w+x;
#define deposit(ptr,val) {float n=(val);(ptr)->depth+=n;(ptr)->light+=n*tint;}
        deposit(a,l*(1-u)*(1-v));deposit(a+1,l*u*(1-v));
        deposit(a+m.w,l*(1-u)*v);deposit(a+m.w+1,l*u*v);
#undef deposit
        return;
    }
    int x0=maxi(0,(int)(X-s)),x1=mini(m.w-1,(int)(X+s+1));
    int y0=maxi(0,(int)(Y-s)),y1=mini(m.h-1,(int)(Y+s+1));
    float inv=1/s;
    for(int y=y0;y<=y1;y++){
        float v=(y-Y)*inv;
        for(int x=x0;x<=x1;x++){
            float u=(x-X)*inv,k=1-u*u-v*v;
            if(k<=0)continue;
            float val=opacity*k*k;
            Vapor *a=fog+y*m.w+x;
            a->depth+=val;a->light+=val*(tint+.155f*(u-v));
        }
    }
}
static void compositeMist(float drift,float lift,float coarseness){
    float t=m.time;
    for(int y=0;y<m.h;y++)for(int x=0;x<m.w;x++){
        int index=y*m.w+x;
        Vapor d=fog[index];
        if(d.depth<.001)continue;
        float X=m.sx*(x+.5),Y=m.sy*(y+.5);
        float u=X+drift*t,v=Y+lift*t;
        float detail=shimmer(.082f*u,.109f*v);
        float texture=fb(.023f*u,.025f*v);
        float fleck=noise(u*.614f,v*.68f);
        float rough=.36*(texture-.5)+.52*(detail-.5)+.38*(fleck-.5);
        float depth=d.depth*fmaxf(.16,1+2.1*rough);
        float opacity=1-expf(-depth);
        float l=d.light/d.depth+rough*coarseness;
        C c=ivory(l,ss(230,1540,X));
        c+=rgb(61,42,27)*ss(.65,.92,fleck)*ss(.43,.94,l);
        m.screen[index]=mix(m.screen[index],c,opacity);
    }
    memset(fog,0,m.w*m.h*sizeof(Vapor));
}
static void spindrift(){
    float now=m.time;
    Surf present=m;
    for(int i=0;i<1260;i++){
        uint32_t k=1+i*173;
        float u=fract(rnd(k)+now*1.32f);
        float age=.7575758*u;
        float seed=rnd(k+1);
        shape(now-age);
        float theta=-1.72f+seed*(1.73f+fminf(1.61,fmaxf(0,m.tip)));
        P source=crestPoint(theta,1.0f-.029f*rnd(k+5));
        float gust=fb(source.x*.006,(now-age)*.92);
        float flight=.81+1.31*gust;
        float height=(140+186*rnd(k+2))*flight;
        P velocity=p(-226-379*rnd(k+3)+133*sinf(theta),-height+290*ss(.62,1.48,theta));
        P q=source+velocity*age+p(-121,662)*sq(age);
        q+=p(-8,27)*sinf(theta*7.1f+4.26f*(now-age))*u;
        float alpha=sq(1-u)*(.19+.91*ss(.19,.73,gust))*(.57+.55*m.raise);
        float power=.78+.26*rnd(k+9);
        float R=(10+32*u)*(1+.54*rnd(k+10));
        if(i%2) dotMist(q,R*1.61,.25f*alpha,power);
        for(int j=0;j<21;j++){
            uint32_t s=k+j*9851;
            float life=.25f+.73f*rnd(s+13);
            float size=(.66+4.83*sq(sq(rnd(s+28))))*life;
            P offset=p(rnd(s+11)-.5,rnd(s+12)-.5);
            P velocityJitter=p(-43*rnd(s+25),-86*rnd(s+26));
            P pos=q+offset*R*2.4f+age*velocityJitter;
            dotMist(pos,size,alpha*(.38f+1.74f*rnd(s+23)),power+.095f);
        }
    }
    m=present;
    for(int i=0;i<1600;i++){
        uint32_t k=5291+i*191;
        float u=fract(rnd(k)+now*2.46f);
        float age=u*.406504f;
        shape(now-age);
        if(m.tip<-.01||m.tip>2.65)continue;
        float theta=m.tip-.42f*rnd(k+1);
        P q=crestPoint(theta,.74+.26*rnd(k+2));
        float a=fminf(theta,PI*.5);
        q+=p(cosf(a),sinf(a))*age*(280+216*rnd(k+3));
        q+=p(-244,682)*sq(age)+p(8*rnd(k+4),16*rnd(k+5));
        float power=.54+.43*rnd(k+7);
        float R=11+21*u;
        float alpha=(1-u)*.48*ss(0,.67,m.tip);
        if(i%7==0)dotMist(q,R,.43*alpha,power);
        for(int j=0;j<5;j++){
            uint32_t s=k+701*j;
            P pos=q+p(rnd(s+11)-.5,rnd(s+12)-.5)*R*2;
            dotMist(pos,.93+5.91*sq(sq(rnd(s+15))),alpha*1.65,power+.06f);
        }
    }
    m=present;
    compositeMist(322,44,.68);
}

// The first strike kicks a sheet of water forward. Later collapses traverse
// the shoulder, driving a train of rolling plumes and trailing spray.
finline float onset(float x){
    float d=x-1133;
    return 3.726f+fmaxf(-d*.00069f,d*.00619f);
}
static void bore(){
    if(m.time<3.726)return;
    float t=m.time;
    for(int i=0;i<970;i++){
        uint32_t k=i*6767u+240;
        float X=1870*rnd(k)-140;
        float age=t-onset(X);
        if(age<=0)continue;
        float reach=ss(0,.63f,age);
        float plunge=ss(.05,.93,age);
        float fade=ss(1.24,2.78,age);
        float layer=rnd(k+1);
        float h=-154+676*layer;
        float strength=.764+.26*noise(X*.004f,4)+.17*noise(X*.013f,1);
        float z=layer*TAU+7.4f*rnd(k+7);
        float roll=age*(2.6f+2*rnd(k+6));
        float baseY=792+m.heave +142*ss(.38,2.19,age);
        float Y=baseY-(h*strength*(1-.096*fade)+90)*reach+42*sinf(roll+z)*plunge;
        X+=plunge*(64*cosf(roll+z)-65*layer);
        float radius=(40+117*rnd(k+2))*ss(0,.29,age);
        float brightness=.39+.22*layer+.16*rnd(k+3)+.129*sinf(z+roll);
        if(radius<1.4)continue;
        dotMist(p(X,Y),radius,2.7,brightness);
        for(int j=0;j<8;j++){
            uint32_t s=k+301*j;
            float phi=TAU*rnd(s+90)+roll*(.17+.83*rnd(s+4));
            P v=dir(phi);
            P pt=p(X,Y)+v*radius*(.36+.46*rnd(s+8));
            float r=radius*(.26+.32*rnd(s+9));
            float br=brightness+.21*(v.x-v.y);
            dotMist(pt,r,1.47,br);
        }
    }
    for(int y=0;y<m.h;y++)for(int x=0;x<m.w;x++){
        int idx=y*m.w+x;
        float X=(x+.5)*m.sx,Y=(y+.5)*m.sy;
        float age=t-onset(X);
        if(age<-.64f)continue;
        float d=fb((X+89*t)*.0084f,(Y+201*t)*.011f);
        float rise=sinf(X*.008-Y*.002+t*3);
        float u=(X+107*t+89*d+29*rise)*.017f;
        float v=(Y+207*t+52*d-27*rise)*.013f;
        float swirl=fb(u,v);
        P offset=p((swirl-.5)*123,(d-.5)*119)+p(-12,14)*sinf(8*swirl+13*d);
        int x0=mini(m.w-1,maxi(0,x+(int)(offset.x/m.sx)));
        int y0=mini(m.h-1,maxi(0,y+(int)(offset.y/m.sy)));
        Vapor v0=fog[y0*m.w+x0];
        if(v0.depth<.002)continue;
        float medium=shimmer((u+swirl)*4,(v+swirl)*4);
        float sand=shimmer(X*.42f+48*t,Y*.39f-27*t);
        float grit=noise(X*.89f+16*t,Y*.93f+171*t);
        float shadow=ss(354,948,Y);
        float hollow=.18*ss(.32,.87,medium)*ss(.22,.61,d);
        float l=v0.light/v0.depth-.18*shadow+.39*(swirl-.51)+.32*(medium-.5)+.26*(sand-.5)+.105*(grit-.5);
        l+=.17*ss(.47,.9,d)+.073*ss(1246,1461,X)-.13*ss(.52,.27,d);
        float shine=ss(.54,.84,sand)*ss(.54,.86,grit);
        C c=ivory(l-hollow*.3,ss(248,1280,X)) + rgb(81,58,46)*shine;
        float opacity=1-expf(-v0.depth*(.66+1.5*medium+.7*sand));
        float ripple=ss(756+36*rise,1032,Y)*ss(2.64,.23,age);
        float rim=Y-777-ss(.1f,2.25f,age)*303-52*rise;
        float rush=bell((rim+51*(swirl-.5)+31*(medium-.5))/86)*ss(.19,.64,age);
        float r=ss(.29,.78,medium+.21*rise);
        c+=rgb(106,149,142)*rush*(.16+.69*r+.46*grit);
        opacity*=1-.93*ripple;
        m.screen[idx]=mix(m.screen[idx],c,opacity);
    }
    memset(fog,0,m.w*m.h*sizeof(Vapor));
}

static void impact(){
    float t=m.time;
    if(t<3.69)return;
    for(int i=0;i<1291;i++){
        uint32_t k=i*8329u+171;
        BOOL first=i<419;
        float X=first?1122+82*(rnd(k)-.5f):1832*rnd(k)-157;
        float initial=first?3.706f:onset(X);
        float age=t-initial-.29*sq(rnd(k+1));
        if(age<0||age>1.74)continue;
        float rise=first?1.f:.73f+.27*rnd(k+6);
        float energy=.62+.38*rnd(k+3);
        float theta=first?mix(-.83f,.69f,rnd(k+2)):-.28f+.78*(rnd(k+2)-.5f);
        float speed=(first?1267:1320)*energy*rise;
        float vx=sin(theta)*speed,vy=-cos(theta)*speed;
        float end=2*vy/-1740.f;
        float alpha=ss(end,.34f*end,age)*ss(.01,.075,age);
        if(alpha<.002)continue;
        float flare=age*(first?1.6:1.14);
        P pos=p(X+age*(vx-113*age),784+m.heave+age*(vy+870*age));
        float L=.39+.31*rnd(k+8)+.15*ss(744,388,pos.y);
        float R=7+49*flare;
        if(first||i%3==0)dotMist(pos,R*1.24,.091*alpha,L);
        P local=p(vx,vy+1740*age);
        for(int j=0;j<28;j++){
            uint32_t h=k+973*j;
            P delta=p(rnd(h+14)-.5,rnd(h+15)-.5)*R*1.9;
            P v=pos+delta+local*(.067*(rnd(h+17)-.5));
            float radius=(.68+5.2*sq(sq(rnd(h+23))))*(.74+.86*rnd(h+24));
            dotMist(v,radius,.62*alpha,L+.039*rnd(h+25));
            if(j%4==0)dotMist(v+local*.003f,radius*.67,alpha*.41,L+.071);
        }
    }
    compositeMist(130,215,.62);
}

@implementation Picture
+ (void)paint:(Frame)f{
    m.w=f.w;m.h=f.h;m.sx=f.sx;m.sy=f.sy;m.screen=calloc(f.w*f.h,sizeof(C));
    shape(f.t);
    for(int y=0;y<f.h;y++)for(int x=0;x<f.w;x++){
        P pos=p((x+.5f)*f.sx,(y+.5f)*f.sy);
        C c=imageOfWave(pos);
        m.screen[y*f.w+x]=c;
    }
    ripples();
    fog=calloc(f.w*f.h,sizeof(Vapor));
    spindrift();
    impact();
    bore();
    free(fog);
    project(f);
    free(m.screen);
}
@end
