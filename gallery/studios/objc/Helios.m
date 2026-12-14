#import "Botany.h"
// 10. A pollinator crosses a spiral of hundreds of small flowers.
// The visitor is sculpted in its own moving frame, with individual hairs,
// jointed legs and thin transmissive wings. Nothing is a stored image.
typedef struct {V p,t,u,n;} BeeFrame;
static V HBpoint(BeeFrame a,float x,float y,float z){return a.p+a.t*x+a.u*y+a.n*z;}
static V HBshape(BeeFrame a,V radii,float ang,float lat){
    float r=sqrtf(sat(1-lat*lat));
    return HBpoint(a,radii.x*lat,radii.y*cosf(ang)*r,radii.z*sinf(ang)*r);
}
static V HBhair(float lat,int part){
    V ochre=rgb(0xf2a531),black=rgb(0x19111b);
    if(part==0){
        float band=curve(-.33f,.21f,sinf(12.7f*lat+.67f));
        return blend(black,ochre,band*curve(-.94f,-.63f,lat));
    }
    if(part==1)return blend(ochre,rgb(0x6a3717),.31f*pow8(sat(1-lat*lat)));
    if(part==2)return rgb(0x2e1c1a);
    return rgb(0x161224);
}
// A staggered array of facets follows the eye through its turn.
static Texture HBeye(void){
    enum {w=256,h=192};
    static V tex[w*h];
    static bool made=false;
    if(!made){
        for(int j=0;j<h;j++)for(int i=0;i<w;i++){
            float u=i/(float)w*44,y=j/(float)h*24;
            int yy=floorf(y),xx=floorf(u+.5f*(yy&1));
            float x=fract(u+.5f*(yy&1))-.5f,z=fract(y)-.5f;
            float r=hi(fabsf(x),.5f*fabsf(x)+.908f*fabsf(z));
            float scatter=dice(xx+yy*791);
            tex[i+j*w]=W*((.64f+.62f*scatter)*(1-.43f*curve(.39f,.52f,r))+.21f*bump(-.21f,.3f,x));
        }
        made=true;
    }
    return (Texture){w,h,tex};
}
static void HBbody(Film*f,BeeFrame a,V radii,int part){
    enum{nx=43,ny=51};
    Vertex M[(nx+1)*(ny+1)];
    RNG s=4361+529*part;
    for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
        float angle=Tau*i/nx,lat=-cosf(Pi*j/ny);
        V p=HBshape(a,radii,angle,lat);
        V n=unit(p-a.p),eye=unit(f->eye-p);
        float spec=pow8(sat(dp(n,unit(eye+f->sun))));
        float edge=pow4(1-sat(dp(eye,n)));
        V base=HBhair(lat,part);
        V color=base*(.09f+.44f*sat(dp(n,f->sun)+.33f));
        color+=rgb(0xf7c995)*(.043f*spec+.073f*edge);
        if(part==3){
            color=base*(.36f+.67f*sat(dp(n,f->sun)));
            color+=rgb(0x71b5d4)*(.48f*edge+.20f*spec+.38f*pow4(spec));
            color+=rgb(0xfffce4)*3.f*pow4(pow8(spec));
            color*=.73f+.32f*randf(&s);
        }
        M[i+j*(nx+1)]=textured(f,p,color,(float)i/nx,(float)j/ny);
    }
    Texture eye=HBeye();grid(f,M,nx,ny,part==3?&eye:NULL);
    if(part==3)return;
    for(int i=0;i<(part==2?1408:6084);i++){
        float angle=range(&s,0,Tau),lat=range(&s,-1,1);
        V p=HBshape(a,radii,angle,lat),n=unit(p-a.p);
        float h=range(&s,.0018f,.0062f)*(part==1?1.84f:part==2?.52f:1.f);
        float r=range(&s,.00017f,.00049f);
        V col=HBhair(lat+.031f*sinf(i*1.33f),part);
        float lum=.32f+.66f*sat(dp(f->sun,n)+.28f)+range(&s,-.31f,.28f);
        V root=col*(lum*.57f);
        V tip=col*lum+rgb(0xffedb1)*pow4(1-fabsf(dp(n,f->front)))*.24f;
        if(i%6==0)tip=blend(tip,rgb(0xffce45),.14f);
        rod(f,p,p+(n-a.t*.56f)*h,r,r*.36f,root,tip);
        if(i%27==0&&part==1)bead(f,p+(n-a.t*.5f)*h,.00087f+.00052f*dice(i),rgb(0xffc626)*1.4f,.22f);
    }
}
static V HBwingPoint(BeeFrame a,int side,float u,float k,float alpha,float sweep,float size){
    float w=.031f*powf(sat(sinf(Pi*powf(u,1.35f))),.58f)*size;
    V front=-a.t*cosf(sweep)+(a.u*side*cosf(alpha)+a.n*sinf(alpha))*sinf(sweep);
    V ortho=a.t*sinf(sweep)+(a.u*side*cosf(alpha)+a.n*sinf(alpha))*cosf(sweep);
    V p=HBpoint(a,.008f,.024f*side,.029f);
    return p+front*(.156f*u*size)+ortho*(w*k)+a.n*(.009f*sinf(Pi*u)-.006f*sq(k));
}
static void HBwing(Film*f,BeeFrame a,int side,float alpha,float sweep,float size){
    enum{nx=8,ny=21};
    Vertex P[(nx+1)*(ny+1)];
    V vein=rgb(0x715a46)*.48f;
    for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
        float u=(float)j/ny,k=2.f*i/nx-1;
        V p=HBwingPoint(a,side,u,k,alpha,sweep,size);
        float shift=.5f+.47f*sinf(11*u+4*k+alpha*6.1f);
        V dye=blend(rgb(0xa4d0d2),rgb(0xffdeb9),shift);
        V color=dye*(.44f+.56f*sq(k))+.21f*W;
        P[j*(nx+1)+i]=vertex(f,p,color);
    }
    grid(f,P,nx,ny,NULL);
    for(int y=0;y<ny;y++){
        int idx=y*(nx+1);
        for(int j=0;j<=nx;j+=2){
            V p=P[idx+j].p,q0=P[idx+j+nx+1].p;
            p.z-=.0004f;q0.z-=.0004f;
            float r=(j==0||j==nx)?.00061f:.00029f;
            strand(f,p,q0,r*f->f/p.z,r*f->f/q0.z,vein,vein,.96f);
        }
        if(y%5==2){
            int j=2*((y/5)%3);
            V p=P[idx+j].p,q0=P[idx+j+nx+1+2].p;
            p.z-=.0004f;q0.z-=.0004f;
            strand(f,p,q0,.45f,.45f,vein,vein,.82f);
        }
    }
}
static V HBcenter(float t){return v(.14f*sinf(5*t),.06f+.052f*sinf(t*13),-.02f*cosf(7*t));}
static float HBheight(float r){return .029f+.103f*(1-r*r)+.048f*pow4(r);}
@interface Helios : Greenhouse {
    V center,N,A,rising;
    BeeFrame bee;
    float takeoff,lift;
}
@end
@implementation Helios
-(void)visitor:(float)t {
    Film*f=&F;
    V ink=rgb(0x1b1320),honey=rgb(0xd98414);
    float u=curve(-.13f,.587f,t);
    float x=-.282f+.53f*u,y=.075f-.147f*sinf(4.59f*u);
    float h=HBheight(sqrtf(x*x+y*y)/.62f);
    V head=unit(A+rising*(-.37f*cosf(7.21f*u))+.077f*N*sinf(t*36));
    float dt=hi(0,t-.544f);
    lift=curve(.521f,.674f,t);
    takeoff=dt;
    V pos=center+A*x+rising*y+N*(h+.092f+.004f*sinf(t*116));
    pos+=v(11.9f*dt*dt+5.38f*dt,.29f*sinf(dt*12)+2.37f*dt,.59f*sinf(dt*12)+1.81f*dt);
    V normal=unit(blend(N,Y,lift));
    V flight=unit(v(1,.26f+.33f*cosf(dt*13),.41f*sinf(dt*11)));
    head=unit(blend(head,flight,lift));
    V side=unit(cross(normal,head));normal=unit(cross(head,side));
    BeeFrame b={pos,head,side,normal};bee=b;
    if(dt<.12f){
        for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
            Q*d=f->image+y*f->w+x;
            V offset=pos-world(f,x+.5f,y+.5f,d->w);
            float reach=dp(offset,f->sun);
            V delta=offset-f->sun*reach;
            float along=dp(delta,head);
            float dist=len(delta-head*clampf(along,-.105f,.038f));
            float darkness=curve(.084f+.21f*reach,.021f,dist)*curve(.49f,.11f,reach)*curve(0,.024f,reach);
            d->xyz*=W-v(.74f,.69f,.52f)*darkness;
        }
    }
    for(int limb=-1;limb<=1;limb+=2){
        for(int k=-1;k<=1;k++){
            float phase=Tau*(t*8.5f+.5f*((k+2+(limb==1))%2));
            float step=.013f*sinf(phase)*(1-lift);
            float raised=.022f*sat(cosf(phase))*(1-lift);
            V base=HBpoint(b,.029f*k,.018f*limb,-.018f);
            V knee=HBpoint(b,.036f*k-step,.042f*limb,-.017f+raised);
            V heel=HBpoint(b,.055f*k+step-.037f*lift,.061f*limb,-.054f+raised);
            V toe=HBpoint(b,.084f*k+step-.038f*lift,.068f*limb,-.075f+raised+.044f*lift);
            rod(f,base,knee,.0061f,.0044f,ink,ink*2.4f);
            rod(f,knee,heel,k<0?.0083f:.0046f,.003f,ink,ink);
            rod(f,heel,toe,.0031f,.00157f,ink,ink);
            bead(f,knee,.0039f,ink,.13f);
            if(k==-1){
                V packet=blend(knee,heel,.61f)+side*.004f*limb;
                bead(f,packet,.0078f,honey,.08f);
                for(int j=0;j<96;j++){
                    V d=unit(v(dice(j*7)-.5f,dice(j*7+1)-.5f,dice(j*7+2)-.5f));
                    bead(f,packet+d*.0079f,.00147f,honey*(.89f+dice(j*7+3)),.11f);
                }
            }
            for(int j=0;j<11;j++){
                V p=blend(knee,heel,j/11.f);
                line(f,p,p+side*(.004f*limb)-normal*.006f,.00059f,ink);
            }
        }
    }
    BeeFrame abdomen=b;abdomen.p=HBpoint(b,-.083f,0,.004f-.008f*sinf(t*23));
    BeeFrame thorax=b;BeeFrame face=b;
    face.p=HBpoint(b,.061f,0,-.0076f-.004f*sinf(t*42));
    HBbody(f,abdomen,v(.071f,.039f,.035f),0);
    HBbody(f,thorax,v(.051f,.041f,.043f),1);
    HBbody(f,face,v(.031f,.034f,.036f),2);
    for(int limb=-1;limb<=1;limb+=2){
        BeeFrame eye=face;
        eye.p=HBpoint(face,.011f,.023f*limb,.004f);
        HBbody(f,eye,v(.0184f,.014f,.022f),3);
        V antenna=HBpoint(face,.022f,.008f*limb,.019f);
        V joint=HBpoint(face,.051f,.019f*limb,.031f+.008f*sinf(37*t+limb));
        V end=HBpoint(face,.084f,.031f*limb,-.013f+.0091f*sinf(43*t));
        rod(f,antenna,joint,.0023f,.0019f,ink,ink);
        rod(f,joint,end,.0019f,.0013f,ink,ink);
        bead(f,end,.00186f,ink,.19f);
    }
    rod(f,HBpoint(face,.02f,0,-.012f),HBpoint(face,.044f,0,-.066f+.051f*lift),.0025f,.001f,ink,ink);
    memcpy(f->scratch,f->image,sizeof(Q)*f->w*f->h);
    float opening=curve(.397f,.56f,t);
    float alpha=.21f+.14f*sinf(28*t)+opening*.91f*sinf(t*124.f);
    float sweep=.33f+.11f*sinf(14*t)+opening*.92f;
    for(int j=-1;j<=1;j+=2){
        HBwing(f,b,j,alpha-.117f,sweep-.28f,.74f);
        HBwing(f,b,j,alpha,sweep,1.f);
    }
    for(int i=0;i<F.w*F.h;i++){
        Q*px=f->image+i;Q prev=f->scratch[i];
        if(px->w<prev.w){
            float v=gray(px->xyz);
            px->xyz=blend(prev.xyz,px->xyz,v<.1f?.89f:.31f);
        }
    }
}
-(void)disk:(float)t {
    Film*f=&F;
    const int count=1669;
    enum {nx=80,ny=19};
    Vertex cap[(nx+1)*(ny+1)];
    for(int i=0;i<=nx;i++)for(int j=0;j<=ny;j++){
        float a=Tau*i/nx,h=(float)j/ny;
        V dir=A*cosf(a)+rising*sinf(a);
        V p=center+dir*h*.643f+N*HBheight(h);
        cap[i+j*(nx+1)]=vertex(f,p,rgb(0x35140a)*.28f);
    }
    grid(f,cap,nx,ny,NULL);
    RNG s=3529;
    for(int i=0;i<count;i++){
        float a=i*2.3999632f,rho=sqrtf((i+.5f)/count);
        V dir=A*cosf(a)+rising*sinf(a),perp=cross(N,dir);
        V base=center+dir*(.621f*rho)+N*HBheight(rho);
        float opening=curve(.03f,.23f,t+.49f*rho);
        
        float h=range(&s,.015f,.032f)+.010f*opening;
        float r=range(&s,.0111f,.0167f);
        V top=base+N*h;
        float tone=range(&s,.52f,1.06f);
        V earth=blend(rgb(0x422412),rgb(0x6b2b0a),rho);
        V shell=blend(rgb(0x667322),earth,curve(.15f,.54f,rho))*tone;
        V inner=blend(shell*.21f,rgb(0xff9102),curve(.54f,.91f,rho)*opening);
        V cap=top+N*.0063f;
        V p=project(f,base);
        if(!visible(f,p,f->f*.097f/p.z))continue;
        rod(f,base,top,r*.89f,r*.62f,shell*.32f,shell*.77f);
        bead(f,top,r*.681f,shell,.057f);
        for(int j=0;j<5;j++){
            float phase=1.256637f*j;
            V lateral=dir*cosf(phase)+perp*sinf(phase);
            V start=top+lateral*r*.53f-N*.002f;
            V tip=top+lateral*r*(.62f+.39f*opening)+N*(.002f+.009f*opening);
            V side=cross(lateral,N)*(.53f*r);
            V pigment=blend(shell,inner*(1.37f+.42f*dice(j+258*i)),.37f+.42f*opening);
            blade(f,start,tip,blend(start,tip,.61f),side,shell*.38f,pigment,pigment*1.28f);
        }
        if(rho>.51f&&opening>.036f){
            for(int j=0;j<3;j++){
                V end=cap+N*(.0051f*opening)+dir*(j-1)*.004f;
                V c=blend(inner,rgb(0xffaf13),.37f)*tone;
                rod(f,cap,end,.0018f,.0011f,shell,c);
                bead(f,end,.0024f,c,.14f);
            }
        }
    }
}
-(void)rays:(float)t {
    Film*f=&F;
    RNG s=93313;
    enum {nx=12,ny=22};
    V P[(nx+1)*(ny+1)];Vertex M[(nx+1)*(ny+1)];
    for(int layer=0;layer<3;layer++){
        int count=38-4*layer;
        for(int i=0;i<count;i++){
            float angle=Tau*(i+.47f*layer)/count+.016f*bilateral(&s);
            V dir=A*cosf(angle)+rising*sinf(angle),side=cross(N,dir);
            float length=range(&s,.61f,.767f)-.071f*layer;
            float width=range(&s,.081f,.153f);
            float wave=range(&s,.073f,.18f)*sinf(2.76f*angle+11*t)*cosf(18*t+angle);
            float tone=range(&s,.78f,1.06f);
            float bend=range(&s,-.093f,.18f)-.17f+.087f*layer;
            float twist=range(&s,-.39f,.43f)+.17f*sinf(t*11+i);
            for(int j=0;j<=ny;j++)for(int x=0;x<=nx;x++){
                float u=(float)j/ny,k=2.f*x/nx-1;
                float w=width*powf(sat(sinf(Pi*powf(u,.68f))),.62f);
                float liftOffset=.038f*(layer-1)+u*u*(bend+wave)+.081f*sinf(u*Pi)+k*k*w*.18f;
                liftOffset+=k*twist*w+.0072f*sinf(13*k+.54f*u)*sinf(Pi*u);
                V p=center+dir*(.529f+length*u)+side*(k*w+.083f*u*u)+N*liftOffset;
                P[x+j*(nx+1)]=p;
            }
            for(int j=0;j<=ny;j++)for(int x=0;x<=nx;x++){
                float u=(float)j/ny,k=2.f*x/nx-1;
                int idx=x+j*(nx+1);
                V p=P[idx],n=meshNormal(P,nx,ny,x,j);
                if(dp(n,N)<0)n=-n;
                V gold=blend(rgb(0xe05b03),rgb(0xffc20a),curve(.11f,.64f,u));
                V color=gold*tone*(.46f+.54f*sat(dp(n,f->sun)+.21f)+.13f*sq(k)+.039f*noise(k*9,u*5));
                color+=rgb(0xffda58)*pow4(u)*.31f;
                if(x==0||x==nx)color+=rgb(0xffc122)*.23f;
                M[idx]=vertex(f,p,color);
            }
            grid(f,M,nx,ny,NULL);
        }
    }
    twig(f,v(0,-2.42f,-.54f),v(-.22f,-1.55f,-.19f),center-N*.35f-Y*.76f,center-N*.052f,.061f,.077f,rgb(0x36532b),rgb(0x67a637),16);
    for(int i=0;i<24;i++){
        V dir=A*cosf(Tau*i/24)+rising*sinf(Tau*i/24);
        broadLeaf(f,center-N*.069f,dir*.84f-N*.091f,cross(N,dir)*.18f,-N*.27f,rgb(0x367122),7,.063f);
    }
}
-(void)sky:(float)t{
    Film*f=&F;
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        float u=(float)x/f->w,d=(float)y/f->h;
        float n=fbm(u*4-.43f*t,d*6);
        float high=curve(.53f,.82f,n);
        V c=blend(rgb(0x0e6fac),rgb(0xa6dee9),sat(.76f*sq(d)+.12f*n));
        c=blend(c,rgb(0xfff4d0),.72f*high);
        c+=rgb(0xffedc0)*.29f*pow4(sat(1.12f-sq(u-.18f)-sq(d-.13f)));
        f->image[y*f->w+x]=q(c,25);
    }
    
    RNG s=412;
    for(int j=0;j<104;j++){
        float x=range(&s,-10,10),y=range(&s,-2.6f,-.96f),z=range(&s,-13,-3);
        V p=v(x+.19f*sinf(6*t+j),y,z);
        float r=range(&s,.26f,.72f),az=range(&s,-.78f,.63f);
        V right=X*cosf(az)+Z*sinf(az);
        V front=cross(right,Y);
        V stem=p-Y*3;
        rod(f,stem,p,.063f,.038f,rgb(0x082a19),rgb(0x3a6127));
        for(int k=0;k<28;k++){
            V dir=right*cosf(Tau*k/28)+Y*sinf(Tau*k/28);
            V head=p+dir*r;
            V dye=blend(rgb(0xed9702),rgb(0xffdf43),dice(k*71+j));
            blade(f,p,head,p+dir*r*.66f,cross(dir,front)*r*.112f,dye*.42f,dye,dye);
        }
        bead(f,p+front*.003f,r*.48f,rgb(0x642e16),.017f);
        for(int k=0;k<14;k++){
            V dir=polar(k*2.3999f);
            V base=blend(stem,p,dice(k*49231+j)*.79f);
            blade(f,base,base+dir*r*1.1f,base+dir*r*.53f+Y*.24f,cross(dir,Y)*r*.43f,rgb(0x153719),rgb(0x366a21),rgb(0x5e9228));
        }
    }
}
-(void)picture:(int)scene at:(float)t{
    [super picture:scene at:t];Film*f=&F;
    center=HBcenter(t);
    N=unit(v(-.29f+.61f*curve(.21f,.98f,t),.15f+.12f*cosf(7*t),.96f));
    A=unit(cross(Y,N));rising=unit(cross(N,A));
    float liftBack=curve(.21f,.90f,t);
    V target=center+A*mix(-.24f,.12f,curve(.03f,.58f,t))+rising*(.036f*cosf(8*t))+N*(.175f*(1-liftBack));
    float walk=curve(-.13f,.587f,t),x=-.282f+.53f*walk,y=.075f-.147f*sinf(4.59f*walk);
    V spot=center+A*(x+.006f)+rising*y+N*(HBheight(sqrtf(x*x+y*y)/.62f)+.091f);
    target=blend(spot,target,curve(.21f,.55f,t));
    V ray0=unit(N*.71f+rising*.62f+A*.39f);
    V eye=target+unit(blend(ray0,v(.075f,-.13f,1),curve(.13f,.76f,t)))*mix(.879f,5.41f,liftBack);
    aim(f,eye,target,26.81f+4.7f*liftBack,len(eye-target),.031f-.019f*liftBack);
    roll(f,.14f*cosf(t*5));
    f->sun=unit(v(-.73f,.59f,.71f));
    f->vignette=.87f;f->bloom=.089f;f->saturation=1.06f;
    [self sky:t];
    [self rays:t];
    [self disk:t];
    pocketLight(f,.033f,.77f);
    if(t<.95f)[self visitor:t];
    // Pollen scattered by the first wing beats drifts in the wake.
    for(int i=0;i<590;i++){
        RNG s=96253+i*71;
        float dt=t-range(&s,.521f,.59f);
        if(dt<=0||dt>.36f)continue;
        float a=range(&s,0,Tau),r=range(&s,.011f,.19f);
        V base=center+A*.236f+rising*.199f+N*.161f;
        V p=base+(A*cosf(a)+rising*sinf(a))*(r+dt*range(&s,.51f,1.92f));
        p+=N*(dt*range(&s,.71f,2.19f))+X*dt*2.49f-Y*(5.59f*dt*dt);
        dot3(f,p,range(&s,.00069f,.0043f),rgb(0xffba1e)*range(&s,.88f,2.17f),curve(.36f,.23f,dt));
    }
}
@end
