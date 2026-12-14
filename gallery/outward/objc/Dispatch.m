#import <Foundation/Foundation.h>
#import "Optics.h"

// The Courier Orchid. World 8 of Air Mail.
// The same lens and model transforms feed the shot and the compositing track.
typedef struct { V p,x,y,z; } Basis;
typedef struct {
    Basis bloom,mail;
    V drop,aperture;
    float bead,radius,angle,scale;
} Stage;

static V point(Basis a,float u,float k,float h){return a.p+a.x*u+a.y*k+a.z*h;}
static Basis frameAt(V p,V n,float a){
    V side=unit(cross(Y,n));
    side=turn(side,n,a);
    return (Basis){p,side,unit(cross(n,side)),n};
}
static float retreat(float k){
    // Cubic camera rails. Velocity is in world units per frame.
    static const float knots[][3]={
        {0,.271f,.0072f},{11,.398f,.016f},{22,.686f,.046f},
        {29,1.167f,.104f},{36,2.177f,.191f},{45,3.923f,.142f},
        {57,4.924f,.047f},{78,5.873f,.038f},{104,6.562f,.021f},
        {143,7.328f,.017f}};
    int i=0;while(k>knots[i+1][0]&&i<8)i++;
    const float *a=knots[i],*b=knots[i+1];
    float dt=b[0]-a[0],u=sat((k-a[0])/dt);
    return mix(a[1],b[1],smooth(u))+dt*u*(1-u)*(a[2]*(1-u)-b[2]*u);
}
static Basis bloomAt(float k){
    float open=curve(35,76,k),gust=bump(73,32,k);
    V p=v(.04f*sinf(k*.083f)-.157f*gust,.047f*cosf(.10f*k)+.038f*open,-.024f*sinf(k*.05f));
    V n=unit(v(.159f*sinf(k*.064f)+.11f*gust,.134f+.231f*open+.052f*cosf(k*.13f),1));
    return frameAt(p,n,-.14f+.22f*open-.133f*gust);
}
static float arcSize(float k){
    return .134f*(1-.41f*curve(35,46,k))*(1-curve(47,57,k));
}
static Stage set(Film*f,float k){
    Stage s={0};
    Basis flower=bloomAt(k);
    s.bloom=flower;
    float angle=.169f*cosf(.04f*k)+.114f*curve(17,69,k);
    float elevation=-.037f+.245f*curve(12,52,k)+.091f*sinf(.048f*k);
    V view=unit(v(sinf(angle),elevation,cosf(angle)));
    float wind=bump(75,28,k);
    V heart=point(flower,0,.007f,.271f+.018f*sinf(k*.129f));
    Basis resting=frameAt(heart,unit(flower.z+Y*.034f),-.161f+.068f*sinf(k*.103f));
    s.bead=arcSize(k);
    s.drop=point(resting,0,-.011f,.042f+.82f*s.bead);
    float drift=curve(48,110,k);
    V target=blend(s.drop,point(flower,.037f+.175f*drift,.061f+.139f*drift,.224f),curve(23,51,k));
    float d=retreat(k);
    aim(f,target+view*d,target,26.7f+2.97f*curve(39,113,k),d,.017f);
    roll(f,.094f*sinf(.043f*k)+.043f*wind);
    s.aperture=project(f,s.drop);
    if(k<=23)s.aperture=v(f->cx,f->cy,d);
    s.radius=s.bead*f->f/sqrtf(hi(.001f,sq(s.aperture.z)-sq(s.bead)));
    float diameter=2.036f*s.radius/f->h+.003f;
    // Roll smoothly off the full-height hold while leaving the aperture covered.
    float ease=sat((1.024f-diameter)/.364f);
    s.scale=diameter<.66f?diameter:1-.34f*smooth(ease)+.364f*ease*ease*(1-ease);
    s.angle=-6.3f*curve(21,46,k);
    float launch=curve(63,95,k);
    float fly=curve(67,101,k);
    float sweep=curve(105,143,k);
    float x=.119f-.203f*wind+.109f*cosf((k-86)*.115f)+.335f*sweep;
    float y=.076f+.066f*sinf((k-77)*.129f)+.047f*wind+.083f*sweep;
    float z=mix(d,.434f*d,fly)+.094f*sin(k*.16f)-.16f*sweep;
    V airborne=f->eye+f->front*z+(f->side*x+f->up*y)*(.531f*z);
    V position=blend(heart,airborne,launch);
    position+=flower.z*(.286f*bump(73,19,k))+.079f*flower.y*bump(63,12,k);
    V airborneN=unit(-f->front+f->side*(.38f*sinf(.22f*k)-.23f)+f->up*(.24f*sinf(.28f*k)));
    V normal=unit(blend(resting.z,airborneN,curve(58,81,k)));
    normal=turn(normal,f->side,.91f*bump(75,13,k));
    float rotation=mix(-.161f+.068f*sinf(k*.103f),.13f+.17f*sinf(k*.112f)-.43f*sweep,curve(58,87,k));
    s.mail=frameAt(position,normal,rotation);
    f->focus=mix(s.aperture.z,project(f,heart).z,curve(31,46,k));
    f->focus=mix(f->focus,project(f,position).z,curve(51,71,k));
    f->iris=f->h*(.032f-.011f*curve(25,55,k)+.011f*fly);
    f->maxBlur=.051f*f->h;
    f->time=k;f->sun=unit(v(-.67f,.71f,.36f));f->gain=W;
    f->bloom=.099f;f->exposure=.964f;f->vignette=.93f;f->grain=2.71f;f->saturation=1.095f;
    return s;
}
static void track(void){
    Film camera={.w=1920,.h=1080};
    puts("0.5 0.5 1 0");
    for(int n=1;n<48;n++){
        Stage s=set(&camera,n);
        printf("%.12g %.12g %.12g %.12g\n",s.aperture.x/1920.,s.aperture.y/1080.,s.scale,s.angle);
    }
}

// Fine fibres in the vellum and slashes printed around its perimeter.
static V paper(float x,float y){
    float u=x-.5f,v=y-.5f;
    float a=fabsf(u),b=fabsf(v);
    float grit=noise(x*310,y*181),weave=noise(138*x,639*y);
    float grain=.913f+.079f*grit+.069f*weave+.017f*sinf(612*y);
    float top=v-.113f+1.221f*a;
    float bottom=v+.131f-1.09f*a;
    V cream=rgb(0xffe5ad);
    V col=blend(rgb(0xbda17e),rgb(0xfce7be),curve(.1f,.52f,b));
    if(bottom>0)col=blend(rgb(0xffeac5),rgb(0xf1d19c),b);
    col*=1-.33f*bump(0,.023f,bottom);
    col*=1-.41f*bump(.035f,.047f,top);
    if(top<0)col=cream*(.92f+.24f*(.5f-y)+.09f*x);
    col=blend(col,rgb(0x9f7242),.69f*bump(0,.011f,top));
    float c=hi(.5f-a,.001f),d=hi(.5f-b,.001f);
    float edge=lo(c,d*.584f);
    if(edge<.048f&&edge>.009f){
        float stripe=(x-y*.32f)*9.5f;
        if(c<d*.584f)stripe=(y-x*.67f)*6.5f;
        float on=curve(.038f,.082f,fract(stripe))*curve(.694f,.646f,fract(stripe));
        V ink=fract(stripe*.5f)<.5f?rgb(0xd1171f):rgb(0x10408d);
        col=blend(col,ink,on);
    }
    float wax=sqrtf(sq(u-.012f)+sq((v-.052f)*.594f));
    col*=1-.59f*curve(.159f,.098f,wax);
    return col*grain;
}
static V airmailPoint(Basis a,float x,float y,float k){
    float motion=curve(55,89,k);
    float height=.032f*sq(x)+.014f*y*y+.019f*motion*x*y;
    height+=.084f*sq(x)*sinf(3*x+k*.239f)*motion;
    return point(a,.357f*x,.203f*y,height);
}
static void envelope(Film*f,Basis a,float k,Texture*print){
    enum{nx=44,ny=24};
    Vertex M[(nx+1)*(ny+1)];V P[(nx+1)*(ny+1)];
    for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++)P[i+j*(nx+1)]=airmailPoint(a,2.f*i/nx-1,1-2.f*j/ny,k);
    for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
        int idx=i+j*(nx+1);
        V n=meshNormal(P,nx,ny,i,j);
        float edge=sat(.51f+fabsf(dp(n,f->sun)));
        V col=W*(.74f+.33f*edge+.18f*curve(51,83,k));
        M[idx]=textured(f,P[idx],col,i/(float)nx,j/(float)ny);
        if((j==0||j==ny)&&i){
            V b=P[idx-1],c=P[idx];
            rod(f,b,c,.0015f,.0015f,rgb(0xa76c39),rgb(0xfcdfaa));
        }
    }
    grid(f,M,nx,ny,print);
    // Pressed red wax is an uneven annular lip around a broad, smooth centre.
    enum{na=83,nr=21};
    Vertex wax[(na+1)*(nr+1)];
    V loc[(na+1)*(nr+1)];
    for(int j=0;j<=nr;j++)for(int i=0;i<=na;i++){
        float t=Tau*i/na,r=(float)j/nr;
        float radius=.084f*r*(1+.041f*sinf(5*t)+.023f*cosf(8*t)+.031f*sinf(3*t));
        float lip=bump(.805f,.32f,r);
        float h=.026f+.014f*lip-.024f*pow8(r)+.0026f*sinf(t*13)*lip;
        loc[i+j*(na+1)]=point(a,cosf(t)*radius,-.011f+sinf(t)*radius,h);
    }
    for(int j=0;j<=nr;j++)for(int i=0;i<=na;i++){
        int idx=i+j*(na+1);
        V p=loc[idx],n=meshNormal(loc,na,nr,i,j);
        if(dp(n,a.z)<0)n=-n;
        float light=dp(n,f->sun);
        float gleam=pow8(sat(dp(n,unit(f->sun+unit(f->eye-p)))));
        V col=blend(rgb(0xa00917),rgb(0xff1513),sat(.48f+.76f*light));
        col+=rgb(0xff814c)*(.33f*gleam)+rgb(0xffedd2)*(.76f*pow4(gleam));
        wax[idx]=vertex(f,p,col);
    }
    grid(f,wax,na,nr,NULL);
}

// Colour along the lip of the orchid changes at forked veins. Some veins
// end in islands of nectar colour amid the pale margins.
static V petalPigment(float x,float u,int type){
    float k=2*x-1;
    float line=fbm(5*x+18,5*u);
    float folds=21*k+2.41f*u+.34f*sinf(u*9+k*3);
    float flow=sin(folds)+.46f*cosf(58*k-.76f*u);
    float marrow=curve(.21f,.017f,fabsf(k-.043f*sinf(11*u)));
    float blush=.83f*u+.17f*line+.017f*flow+.19f*sq(k);
    float ripple=.49f*noise(54*x,4*u)+.51f*noise(x*11,19*u);
    float border=type?.523f:.887f;
    float cream=curve(border-.084f,border+.016f,blush+.21f*(ripple-.5f));
    V red=blend(rgb(0x650731),rgb(0xf71627),sat(.14f+.62f*u+.47f*line+.077f*flow));
    red+=rgb(0xff6516)*sq(marrow)*.58f;
    V pearl=blend(rgb(0xffad73),rgb(0xfff0ce),sat(.19f+.71f*u+.21f*line));
    V tint=blend(red,pearl,cream);
    float gland=fbm(34*x,21*u);
    float island=curve(.671f,.754f,gland)*curve(.94f,.78f,u);
    tint=blend(tint,rgb(0x9d0b22),cream*island);
    tint*=.81f+.32f*line+.087f*flow+.07f*ripple+.061f*noise(375*x,262*u);
    float secondary=pow8(sat(.31f+.64f*cosf(47*u+17*fabsf(k)+flow)));
    tint+=rgb(0xffaf67)*(.11f*secondary+.17f*pow8(fabsf(k)));
    return tint;
}
static V direction(Basis a,float theta){return a.x*cosf(theta)+a.y*sinf(theta);}
static void corolla(Film*f,Basis a,float k,Texture*skin){
    enum{nx=33,ny=69};
    Vertex M[(nx+1)*(ny+1)];V P[(nx+1)*(ny+1)];

    for(int tier=0;tier<3;tier++)for(int l=0;l<7;l++){
        RNG s=6512+tier*223+l*103;
        float theta=Tau*(l+.43f*tier)/7+range(&s,-.042f,.042f);
        float surge=bump(71,27,k);
        float start=range(&s,34,44)+tier*3;
        float free=curve(start,start+31,k);
        float length=range(&s,1.46f,1.74f)-tier*.251f;
        float r=range(&s,.369f,.54f)-tier*.042f;
        float lean=range(&s,-.193f,.144f);
        float drift=range(&s,.071f,.21f);
        float flex=.29f*sinf(k*.126f+theta)*(1+.72f*surge);
        V D=direction(a,theta);
        V spine=a.p+D*.124f+a.z*(-.12f+tier*.057f);
        for(int j=0;j<=ny;j++){
            float u=j/(float)ny;
            float unfurl=curve(start+8*u,start+26+3*u,k);
            float theta0=theta+u*drift+.39f*u*(1-unfurl);
            D=direction(a,theta0);
            V S=cross(a.z,D);
            float arch=.16f+tier*.209f+lean;
            float rolled=arch+2.77f*u*u+.12f*cosf(4*u);
            float flattened=arch-1.18f*u+.17f*sinf(theta+4.61f*u)+flex*u;
            float slope=mix(rolled,flattened,unfurl);
            V axis=D*cosf(slope)+a.z*sinf(slope);
            float twist=(.23f*cosf(theta+4.3f*u)+.101f*sinf(k*.136f+theta))*u;
            V aside=turn(S,axis,twist);
            V normal=unit(cross(axis,aside));
            if(j)spine+=axis*(length/ny);
            float w=r*powf(sat(sinf(Pi*powf(u,.867f))),.71f);
            float flutter=.72f+.41f*unfurl;
            for(int i=0;i<=nx;i++){
                float x=2.f*i/nx-1;
                float silk=.083f*pow4(x)*sinf(u*29+theta+1.6f*x+flex);
                float cupped=.36f*sq(x)-.041f*bump(0,.277f,x)+silk;
                float finger=.018f*cosf(19*x+4*u)*sq(sinf(Pi*u));
                V p=spine+aside*(x*w*(1+.047f*sinf(27*u+7*x+theta)));
                p+=normal*(w*(cupped+finger)*flutter);
                P[i+j*(nx+1)]=p;
            }
        }
        for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
            int idx=i+j*(nx+1);
            float u=j/(float)ny,x=i/(float)nx;
            V p=P[idx],n=meshNormal(P,nx,ny,i,j);
            V eye=unit(f->eye-p);
            float key=fabsf(dp(n,f->sun));
            float edge=pow4(1-fabsf(dp(n,eye)));
            float spec=pow8(sat(fabsf(dp(n,unit(f->sun+eye)))));
            float facet=.39f+.83f*key+.17f*u;
            float shade=.37f+.56f*curve(0,.61f,u)+.06f*tier;
            V color=W*(shade*facet*(.82f+.19f*free))+rgb(0xff9181)*(.37f*edge+.31f*spec);
            if(i==0||i==nx)color*=1.55f;
            M[idx]=textured(f,p,color,x,u);
        }
        grid(f,M,nx,ny,&skin[tier==1?1:0]);
    }
}
// Constant-length arcs carry the speckled inner ribbons and their anthers.
// A travelling change of curvature springs them open around the wax.
typedef struct {V p,d,s,n;float free;} Curl;
static Curl scroll(Basis a,float k,int i,int count,int tier,float u){
    float seed=dice(721*i+6631*tier);
    float theta=Tau*(i+.38f*tier)/count+.026f*sinf(i*16.f);
    float start=37.f+16*seed+3.f*tier;
    float open=curve(start,start+24.f,k);
    float length=.591f-.026f*tier+.112f*dice(i*71+tier);
    float b=.984f+.062f*sinf(theta+.11f*k);
    float initial=1.241f+.077f*tier;
    float alpha=mix(initial,.419f+.19f*sinf(k*.154f+theta),open);
    float bend=mix(2.04f+.35f*seed,-.713f-.92f*seed,open);
    float arc=.5f*bend*u;
    float chord=length*u*(fabsf(arc)<.0001f?1:sinf(arc)/arc);
    float radius=cosf(alpha+arc)*chord;
    float height=sinf(alpha+arc)*chord;
    float angle=theta+u*(.73f-.53f*open)*b;
    V D=direction(a,angle),S=cross(a.z,D);
    V tangent=D*cosf(alpha+bend*u)+a.z*sinf(alpha+bend*u);
    float rh=.47f+.024f*tier+radius;
    V p=a.p+rh*D+a.z*(.032f+.037f*tier+height);
    V dir=unit(tangent+S*rh*(.73f-.53f*open)/length);
    V normal=unit(cross(dir,S));
    return (Curl){p,dir,unit(cross(normal,dir)),normal,open};
}
static void corona(Film*f,Basis a,float k){
    enum{nx=12,ny=61};
    Vertex m[(nx+1)*(ny+1)];
    RNG seed=3417;
    for(int tier=0;tier<=1;tier++){
        int count=tier?24:11;
        for(int i=0;i<count;i++){
            float width=tier?.018f+.012f*dice(i):.053f+.023f*dice(i);
            float phase=range(&seed,.0f,.87f);
            for(int j=0;j<=ny;j++){
                float u=j/(float)ny;
                Curl c=scroll(a,k,i,count,tier,u);
                float wave=.04f*sinf(8*u+phase+k*.14f);
                float w=width*(.42f+.51f*sinf(Pi*u)+.18f*cosf(4*Pi*u));
                V base=blend(rgb(0x751235),rgb(0xffefc8),curve(.018f,.51f,u));
                float band=curve(.41f,.84f,cosf(36*u+phase))*curve(.28f,.57f,u)*curve(.914f,.82f,u);
                base=blend(base,rgb(tier?0xad1833:0xec1c32),band*(tier?.91f:.53f));
                for(int x=0;x<=nx;x++){
                    float v=2.f*x/nx-1;
                    V p=c.p+(c.s*v+c.n*(.42f*sq(v)+wave*v))*w;
                    V n=unit(c.n-c.s*.84f*v);
                    float l=.49f+.76f*fabsf(dp(n,f->sun))+.167f*sq(v);
                    float grain=noise(v*7,u*26+phase);
                    V col=base*l*(.64f+.39f*u+.23f*grain)+rgb(0xffc885)*.24f*bump(0,.41f,v);
                    col+=rgb(0xff5012)*(.17f*pow8(v)+.15f*bump(0,.071f,v));
                    m[j*(nx+1)+x]=vertex(f,p,col);
                }
            }
            grid(f,m,nx,ny,NULL);
            Curl end=scroll(a,k,i,count,tier,1);
            V P=end.p;
            float r=tier?.024f:.034f;
            V gold=rgb(0xffab09)*(1.18f+end.free*.38f);
            bead(f,P,r,gold,.19f);
            for(int j=0;j<44;j++){
                V n=unit(v(bilateral(&seed),bilateral(&seed),bilateral(&seed)));
                V p=P+n*r*.93f+end.s*bilateral(&seed)*.023f;
                float size=range(&seed,.0021f,.0073f);
                bead(f,p,size,gold*range(&seed,.42f,1.46f),.104f);
            }
            // Extruded pollen cells break the smooth shell of each anther.
            RNG grainSeed=5029*i+19*tier;
            for(int j=0;j<223;j++){
                float phi=2.399963f*j,h=2*((j+.5f)/223)-1;
                V n=direction(a,phi)*sqrtf(sat(1-h*h))+a.z*h;
                V p=P+n*r*range(&grainSeed,.95f,1.029f);
                bead(f,p,r*range(&grainSeed,.035f,.098f),gold*range(&grainSeed,.71f,1.81f),.21f);
            }
        }
    }
}
static void jungle(Film*f,float k){
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        float u=(float)x/f->w,t=(float)y/f->h;
        float n=fbm(u*4+.009f*k,t*3+.03f*sinf(k*.06f));
        V c=blend(rgb(0x061920),rgb(0x088879),curve(.28f,.76f,n));
        float sun=pow4(sat(1.11f-sq(.24f-u)*1.91f-sq(.09f-t)));
        c+=rgb(0xabe761)*sun*(.17f+.59f*n);
        c+=rgb(0xffe192)*sq(sun)*pow4(n)*2.18f;
        f->image[y*f->w+x]=q(c,47);
    }
    RNG s=17382;
    for(int i=0;i<372;i++){
        V root=v(range(&s,-8.4f,8.4f),range(&s,-5.46f,4.3f),range(&s,-14,-1.76f));
        float phi=range(&s,0,Tau);
        V d=unit(v(cosf(phi),sinf(phi),.41f*bilateral(&s)));
        V aside=unit(cross(d,Z));
        float size=range(&s,.47f,2.77f),width=size*range(&s,.096f,.19f);
        V tint=blend(rgb(0x012020),rgb(0x379542),pow4(randf(&s)));
        tint+=rgb(0x0a573d)*.27f;
        Vertex prev[3]={{0}};
        for(int j=0;j<=18;j++){
            float u=j/18.f;
            V mid=root+d*size*u+Y*size*(.19f*sinf(Pi*u)+.063f*u*u*sinf(k*.047f+i));
            float w=width*powf(sat(sinf(Pi*u)),.56f);
            Vertex cur[3];
            cur[0]=vertex(f,mid-aside*w,tint*.73f);
            cur[1]=vertex(f,mid+Z*.29f*w,tint*(1.27f+.18f*sinf(j*8+i)));
            cur[2]=vertex(f,mid+aside*w,tint*(.57f+.28f*u));
            if(j)for(int q=0;q<2;q++)quad(f,prev[q],prev[q+1],cur[q+1],cur[q]);
            memcpy(prev,cur,sizeof(prev));
        }
    }
}
static void base(Film*f,Basis a,float k){
    V foot=a.p-a.z*.131f;
    twig(f,v(-.46f,-3.26f,-1.4f),foot-Y*2.51f-a.z*.91f,foot+.28f*X-.43f*Y-.37f*a.z,foot,.117f,.078f,rgb(0x0d481c),rgb(0x345e0b),36);
    bead(f,a.p,.241f,rgb(0x812022),.07f);
    RNG s=73;
    for(int j=0;j<460;j++){
        float angle=2.399963f*j,h=1-(j+.5f)/460;
        V n=direction(a,angle)*sqrtf(sat(1-h*h))+a.z*h;
        V hue=blend(rgb(0x901229),rgb(0xffc528),sq(dice(j)));
        bead(f,a.p+n*.239f,.014f,hue,.12f);
    }
    for(int j=0;j<1103;j++){
        float angle=Tau*randf(&s),r=range(&s,.263f,.493f);
        V d=direction(a,angle);
        float h=range(&s,.126f,.183f)+.037f*cosf(11*angle+.1f*k);
        V p=a.p+d*r+a.z*h;
        V hue=blend(rgb(0xbf2d15),rgb(0xffbb18),randf(&s));
        V tip=p+a.z*range(&s,.009f,.07f)+d*.026f;
        rod(f,p-a.z*.14f,tip,.0071f,.0043f,hue*.27f,hue);
        bead(f,tip,range(&s,.0037f,.0134f),hue,.11f);
    }
}
// The wind parts the leaves above the flower. A moving strip of sunlight
// grazes the pollen cloud and briefly crosses the lower petals.
static void canopyLight(Film*f){
    float k=f->time,depth=retreat(k);
    float gust=curve(38,62,k)*(.29f+.71f*bump(80,58,k));
    if(gust<=0)return;
    float displacement=.081f*sinf(.061f*k+.17f);
    V warm=rgb(0xffd078);
    for(int y=0;y<f->h;y++){
        float t=y/(float)f->h;
        for(int x=0;x<f->w;x++){
            float u=x/(float)f->w;
            Q*px=f->image+x+y*f->w;
            float far=curve(depth-.45f,depth+1.21f,px->w);
            float d=(u-.364f-.531f*t+displacement)/(1+.43f*t);
            float streak=.71f*bump(0,.142f,d)+.37f*bump(-.109f,.049f,d)+.19f*bump(.164f,.034f,d);
            float haze=.117f*streak*(.27f+.73f*sq(1-t))+.061f*pow4(sat(1-t*t-1.4f*sq(u-.24f)));
            px->xyz+=warm*(haze*gust*(.09f+.91f*far));
        }
    }
}
// The petals transmit warm light in their own shadows. A second view from
// the sun makes each anther and the envelope itself shade the layers below.
static void sunThroughPetals(Film*f, Stage s, Texture*skin, Texture*paper){
    int size=(int)clampf(.78f*f->h,312,1160);
    Film source={.w=size,.h=size,.sun=f->sun,.time=f->time};
    source.image=malloc(sizeof(Q)*size*size);
    fill(&source,B);
    V centre=s.bloom.p;
    aim(&source,centre+f->sun*14,centre,17.72f,14,0);
    corolla(&source,s.bloom,f->time,skin);
    corona(&source,s.bloom,f->time);
    envelope(&source,s.mail,f->time,paper);
    flutterShadow(f,&source,.0047f,.97f);
    free(source.image);
}
static void pollen(Film*f,float k){
    float gust=curve(57,77,k);
    if(gust==0)return;
    for(int i=0;i<7741;i++){
        RNG s=i*2833+12941;
        int tier=i&1,count=tier?24:11,which=(i/2)%count;
        float release=58+12*dice(721*which+6631*tier)+range(&s,0,13);
        float dt=(k-release)/24;
        if(dt<=0)continue;
        Curl c=scroll(bloomAt(release),release,which,count,tier,1);
        float phase=range(&s,0,Tau);
        float speed=range(&s,.36f,1.68f);
        float swirl=.36f*dt+.17f*dt*dt;
        V p=c.p+(c.d*.42f+c.n*.174f)*speed*dt;
        p+=v(1.09f*dt+.27f*dt*dt,.79f*dt+.45f*sinf(.94f*dt),.93f*dt)*speed;
        p+=v(cosf(phase+dt*4.56f),sinf(phase+dt*4.56f),sinf(phase))*swirl;
        p+=v(bilateral(&s),bilateral(&s),bilateral(&s))*(.037f+.32f*dt);
        float r=.0011f+.0089f*pow4(randf(&s));
        float brightness=range(&s,.78f,3.17f);
        V col=blend(rgb(0xff8205),rgb(0xffea89),randf(&s))*brightness;
        V at=project(f,p);
        if(at.z<.31f)continue;
        // Integrate each sunlit grain across its own circle of confusion. A
        // fading grain stops intercepting the light as it leaves the beam.
        float live=curve(0,.093f,dt)*curve(2.94f,1.46f,dt)*curve(.31f,1.56f,at.z);
        if(live<=0)continue;
        float rad=r*f->f/at.z;
        float blur=coc(f,at.z);
        float radius=sqrtf(sq(rad)+sq(.81f*blur)+.36f);
        if(!visible(f,at,radius+1))continue;
        float weight=sq(rad/radius)*live;
        float glisten=pow8(sat(cosf(12*dt+phase)));
        if(weight<.00045f)continue;
        shine(f,at,radius,col*weight*(.98f+3.3f*glisten),.47f);
        if(glisten>.17f){
            shine(f,at,radius*2.37f,col*weight*.46f*glisten,1);
        }
    }
}

// The opening is a curved meniscus. A line of sunlight crosses its surface
// as it flattens against the seal. Pixels inside carry straight alpha.
static void aperture(Film*f,Stage s,uint8_t*rgba){
    float k=f->time;
    if(s.bead<=.0001f)return;
    float r=s.radius;
    V center=s.aperture;
    int x0=hi(0,center.x-r-2),x1=lo(f->w-1,center.x+r+2);
    int y0=hi(0,center.y-r-2),y1=lo(f->h-1,center.y+r+2);
    float entry=curve(0,12,k),wipe=curve(35,46,k);
    float beam=mix(-1.38f,1.46f,wipe);
    for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
        float u=(x+.5f-center.x)/r,vv=(center.y-y-.5f)/r;
        float rr=u*u+vv*vv;
        float cover=sat(.5f+r*(1-sqrtf(rr)));
        if(cover<=0)continue;
        float z=sqrtf(sat(1-rr));
        int idx=y*f->w+x;
        Q px=f->image[idx];
        if(px.w<center.z-z*s.bead)continue;
        V n=v(u,vv,z);
        float ridge=pow4(1-z);
        float w=sqrtf(rr);
        float crest=bump(.842f,.118f,w)*pow4(sat(-vv+.11f));
        float glint=pow8(pow8(sat(dp(n,unit(v(-.457f,.61f,.69f))))));
        float spec=pow4(sat(1-39*(sq(u+.43f)+sq(vv-.573f))));
        float catchLight=pow8(sat(1-84*(sq(u+.271f)+sq(vv-.71f))));
        float edge=curve(.751f,.944f,w);
        float diagonal=.831f*u-.556f*vv;
        float close=curve(beam+.106f,beam-.106f,diagonal);
        float streak=bump(beam,.29f,diagonal);
        float rim=bump(.975f,.047f,w);
        float opacity=entry*sat(.032f+.087f*w+edge+.62f*glint+2.8f*spec+1.32f*catchLight+.96f*crest);
        opacity=mix(opacity,1,close);
        if(k>=46||w>.953f)opacity=1;
        V shade=blend(rgb(0x021b24),rgb(0x16776c),.56f+.43f*vv);
        // Near the critical angle, glass folds an inverted, distorted sliver
        // of the surrounding petals into the bright edge of the water.
        if(edge>0){
            float factor=r*(1.07f+.73f*z);
            float sx=center.x-u*factor,sy=center.y+vv*factor;
            float inside=curve(-.43f*r,0,lo(lo(sx,f->w-sx),lo(sy,f->h-sy)));
            int xx=clampf(sx,0,f->w-1),yy=clampf(sy,0,f->h-1);
            V reflection=blend(rgb(0x5ea57d),f->image[xx+yy*f->w].xyz,inside);
            float band=bump(.915f,.141f,w);
            shade=blend(shade,reflection*.64f,band*.92f);
            shade*=1-.76f*bump(.947f,.042f,w);
        }
        shade+=rgb(0xdffff6)*(.66f*glint+.29f*ridge+5.71f*spec+1.87f*catchLight);
        float accent=pow4(sat(.51f*u-.86f*vv+.12f));
        float sky=pow4(sat(.93f*vv-.39f*u+.08f));
        shade+=rgb(0xcdfdff)*(rim*(.19f+1.28f*sky+1.86f*accent)+.69f*crest);
        shade+=rgb(0xffd273)*(.74f*bump(.889f,.045f,w)*accent);
        shade+=rgb(0xffeba9)*(streak*7.37f+.46f*crest);
        shade+=rgb(0xff9918)*.23f*pow4(sat(.66f-vv));
        shade=blend(shade,px.xyz*.61f+shade*.61f,close*(1-rim));
        shade=simd_max(B,shade);
        V b=shade*(shade*2.08f+.20f)/(shade*(shade*2.f+.82f)+.19f);
        V color=v(sqrtf(b.x),sqrtf(b.y),sqrtf(b.z))*255;
        uint8_t*dst=rgba+idx*4;
        float alpha=1-cover*(1-opacity);
        V old=v(dst[0],dst[1],dst[2]);
        V value=simd_clamp((old*(1-cover)+color*cover*opacity)/hi(.0001f,alpha)+.5f,B,W*255);
        dst[0]=value.x;dst[1]=value.y;dst[2]=value.z;dst[3]=(uint8_t)(sat(alpha)*255.f+.5f);
    }
}
@interface Courier : NSObject {
    Film camera;
    Texture pigments[2],stationery;
    uint8_t *rgba;
}
-(id)initWidth:(int)w height:(int)h;
-(void)render:(int)k;
@end
@implementation Courier
-(id)initWidth:(int)w height:(int)h{
    if((self=[super init])){
        camera.w=w;camera.h=h;
        camera.image=calloc(w*h,sizeof(Q));
        camera.scratch=calloc(w*h,sizeof(Q));
        rgba=calloc(w*h,4);
        for(int i=0;i<2;i++){
            int xCount=356,yCount=518;
            pigments[i]=(Texture){xCount,yCount,calloc(xCount*yCount,sizeof(V))};
            for(int y=0;y<yCount;y++)for(int x=0;x<xCount;x++)
                pigments[i].data[x+y*xCount]=petalPigment(x/(float)xCount,y/(float)yCount,i);
        }
        int pw=894,ph=518;
        stationery=(Texture){pw,ph,calloc(pw*ph,sizeof(V))};
        for(int y=0;y<ph;y++)for(int x=0;x<pw;x++)stationery.data[x+pw*y]=paper(x/(float)pw,y/(float)ph);
    }
    return self;
}
-(void)dealloc{
    free(camera.image);free(camera.scratch);free(rgba);
    free(pigments[0].data);free(pigments[1].data);free(stationery.data);
}
-(void)render:(int)k{
    Film*f=&camera;size_t bytes=(size_t)f->w*f->h*4;
    if(k==0){
        memset(rgba,0,bytes);
        if(fwrite(rgba,1,bytes,stdout)!=bytes)exit(2);
        return;
    }
    Stage s=set(f,k);
    jungle(f,k);
    base(f,s.bloom,k);
    corolla(f,s.bloom,k,pigments);
    corona(f,s.bloom,k);
    envelope(f,s.mail,k,&stationery);
    sunThroughPetals(f,s,pigments,&stationery);
    pocketLight(f,.097f,.83f);
    antialias(f);
    lens(f);
    for(int i=0;i<f->w*f->h;i++)f->image[i].w=f->scratch[i].w;
    RNG seed=909;
    float foreground=retreat(k)+1.16f;
    for(int i=0;i<375;i++){
        V p=v(range(&seed,-5.2f,5.2f),range(&seed,-3.76f,4.1f),range(&seed,-9,-1.4f));
        p+=X*(.31f*sinf(.041f*k+i))+Y*(.14f*cosf(.073f*k+i));
        float r=range(&seed,.008f,.091f);
        float glow=pow4(sat(.62f+.47f*sinf(k*.063f+i)))*range(&seed,.11f,1.26f);
        glint(f,p,r,blend(rgb(0x78ffe1),rgb(0xffeda2),randf(&seed))*glow,foreground);
    }
    canopyLight(f);
    pollen(f,k);
    if(k<52){
        V p=s.aperture;p.z-=s.bead;
        p.x-=s.radius*.42f;p.y-=s.radius*.561f;
        float shineAmount=bump(42,8,k);
        shine(f,p,s.radius*1.64f,rgb(0xffda70)*.25f*shineAmount,.96f);
    }
    scan(f,rgba);
    aperture(f,s,rgba);
    if(fwrite(rgba,1,bytes,stdout)!=bytes)exit(2);
}
@end
int main(int argc,char**argv){
    if(argc==2&&!strcmp(argv[1],"track")){track();return 0;}
    if(argc!=5)return 2;
    int w=atoi(argv[1]),h=atoi(argv[2]),first=atoi(argv[3]),count=atoi(argv[4]);
    if(w<32||h<18||w>8192||h>4608||first<0||count<1||first+count>144)return 2;
    @autoreleasepool{
        Courier*shot=[[Courier alloc] initWidth:w height:h];
        for(int i=0;i<count;i++)@autoreleasepool{[shot render:first+i];}
    }
}
