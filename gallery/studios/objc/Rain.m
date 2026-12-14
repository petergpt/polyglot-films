#import "Studio.h"
// 03. A hanging drop acts as a miniature lens. Its contact point follows the
// underside of a leaf before surface tension loses to the weight of the water.
static const float poolY=-.536f;
static const float release=.614f,freeFall=28.01f,freeRadius=.165f;
static const float stemLength=.74f+.95f;
// A localised gravity wave followed by a smaller capillary return. The pair
// stores elevation and its radial derivative, both in world coordinates.
INL U PEprofile(float d,float w,float h){
    float q=d/w;
    if(fabsf(q)>3.8f)return uv(0,0);
    float e=h*expf(-q*q);
    return uv(e,-2*q*e/w);
}
INL U PEwaves(float r,float age){
    if(age<=0)return uv(0,0);
    float grown=curve(0,.032f,age);
    float front=4.86f*age+.073f*curve(0,.021f,age);
    float amplitude=grown/(1.f+3.7f*age);
    float width=.065f+.174f*age;
    U wave=PEprofile(r-front,width,.023f);
    wave+=PEprofile(r-front+.112f+.187f*age,width*1.15f,-.019f);
    wave+=PEprofile(r-3.53f*age,width*.97f,.017f)*curve(.038f,.106f,age);
    wave+=PEprofile(r-2.62f*age,width*1.17f,-.010f)*curve(.069f,.163f,age);
    // The collapsing crown and central jet make a second, weaker disturbance.
    float rebound=age-.124f;
    if(rebound>0){
        wave+=PEprofile(r-rebound*3.62f,.086f,.014f)*curve(0,.064f,rebound);
        wave+=PEprofile(r-rebound*3.62f+.141f,.113f,-.009f)*curve(.037f,.09f,rebound);
    }
    return wave*amplitude;
}
INL V PEmirror(V eye,V n){return n*(2*dp(n,eye))-eye;}

static V PEpoint(float s,float k,float t){
    float load=curve(.1f,.57f,t)-curve(.55f,.65f,t);
    float dt=hi(0,t-.615f);
    float sag=-.10f*load+.058f*sinf(dt*66)*expf(-dt*8);
    float wave=.016f*sinf(t*9+s*5);
    float width=.679f*powf(hi(.000001f,sinf(Pi*powf(s,.69f))),.74f);
    width*=.989f+.009f*(sinf(Tau*(29*s+.2f*k))-.6f*cosf(Tau*(58*s+.4f*k)));
    float rib=.033f*pow4(sat(1-fabsf(k)*3));
    V spine=bez(v(-2.95f,1.56f,-.56f),v(-1.49f,1.46f,-.14f),v(-.29f,.62f,-.03f),v(.54f,.448f,.057f),s);
    return spine+Y*(sag*s*s+wave)+v(.069f*k,.074f*sq(k)-.42f*k+rib+.018f*sinf(s*49.f-k),k)*width;
}
static V PEbackdrop(float x,float y,float t) {
    float u=x-.047f*t,h=y-.063f*t;
    float n=fbm(3*u,4*h),n2=noise(11*u+1,11*h+3);
    V c=blend(rgb(0x01212f),rgb(0x138675),sat(1.72f*(n-.27f)+h*.19f));
    float sun=sat(1-sq((u-.68f)*1.08f)-sq((h-.16f)*1.17f));
    c+=rgb(0x89ce83)*sq(sun)*(.23f+.65f*n2);
    c+=rgb(0xffdf8a)*pow8(sun)*n2*n;
    return c;
}
static V PEgarden(float x,float y){
    V c=PEbackdrop(x,y,.4f)*.58f;
    for(int j=0;j<5;j++){
        static const V flowers[]={{.18f,.41f,.135f},{.81f,.36f,.098f},{.742f,.63f,.141f},{.33f,.76f,.125f},{.49f,.403f,.24f}};
        V d=flowers[j];float u=(x-d.x)/d.z,v0=(y-d.y)/d.z;
        float angle=atan2f(v0,u),r=sqrtf(u*u+v0*v0);
        if(v0>0&&fabsf(u-.068f*v0-.068f*sinf(v0*2))<.035f)c=rgb(0x456904);
        if(r>1.07f)continue;
        float petal=1-sq(sinf((angle+j)*8.5f));
        float inside=curve(.99f,.952f,r-.064f*sinf(angle*5+j)+.47f*sq(1-petal));
        V col=blend(rgb(0xff912f),rgb(0xfffbdf),curve(.13f,.63f,r))*(.71f+.54f*petal+.34f*r);
        c=blend(c,col,inside);
        if(r<.293f)c=rgb(0xff9607)*(.5f+.73f*noise(x*190,y*216)+.61f*r);
    }
    return c;
}

@interface Pearl : Greenhouse {
    Texture garden,venation;
    float rise,hit;
    V source,endPoint,drop;
    float R;
}
@end
@implementation Pearl
-(instancetype)initWidth:(int)width height:(int)height{
    self=[super initWidth:width height:height];
    garden=(Texture){384,384,calloc(384*384,sizeof(V))};
    venation=(Texture){904,512,calloc(904*512,sizeof(V))};
    for(int y=0;y<garden.h;y++)for(int x=0;x<garden.w;x++)
        garden.data[y*garden.w+x]=PEgarden((float)x/garden.w,(float)y/garden.h);
    for(int y=0;y<venation.h;y++)for(int x=0;x<venation.w;x++){
        float s=(float)x/venation.w,k=(float)y/venation.h*2-1;
        float n=fbm(s*23,k*7),sk=s-.125f*fabsf(k)+.04f*sq(k)+.038f*n;
        float primary=powf(sat(1-fabsf(k)),38);
        float bone=powf(fabsf(sinf(58*sk)),38)*curve(.99f,.22f,fabsf(k));
        float thread=pow8(sinf(98*k+136*sk+6*noise(s*80,k*14)));
        float grain=noise(s*383,k*89);
        V c=W*(.75f+.41f*n+.19f*grain-.08f*thread-.07f*bone);
        c+=v(1.98f,1.14f,.32f)*(primary+.53f*bone+.13f*thread+.06f*grain);
        venation.data[x+y*venation.w]=c;
    }
    return self;
}
-(void)dealloc{free(garden.data);free(venation.data);}
-(void)leaf:(float)t{
    Film*f=&F;
    enum {nx=28,ny=203};
    V A[(nx+1)*(ny+1)];Vertex M[(nx+1)*(ny+1)];
    for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++)A[j*(nx+1)+i]=PEpoint((float)j/ny,2.f*i/nx-1,t);
    for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
        float s=(float)j/ny,k=2.f*i/nx-1;
        int idx=j*(nx+1)+i;
        V p=A[idx],N=meshNormal(A,nx,ny,i,j);
        V eye=unit(f->eye-p);if(dp(eye,N)<0)N=-N;
        float diffuse=sat(.24f+dp(N,f->sun));
        float rim=pow4(1-sat(dp(eye,N)));
        float spec=pow8(dp(N,unit(f->sun+eye)));
        V c=blend(rgb(0x073616),rgb(0x87a311),sat(.16f+.28f*sinf(11*s-2*k)+.28f*k+.21f*diffuse));
        c*=.42f+.55f*diffuse+.47f*noise(p.x*2+t*.27f,p.z*2);
        c+=rgb(0xdbfabc)*(.22f*rim+.31f*spec);
        c+=rgb(0x89d513)*sq(sq(k))*.17f;
        if(i==0||i==nx)c+=rgb(0xdded41)*.71f;
        M[idx]=textured(f,p,c,s,(k+1)*.5f);
    }
    grid(f,M,nx,ny,&venation);
    RNG seed=6718;
    memcpy(f->scratch,f->image,sizeof(Q)*f->w*f->h);
    for(int i=0;i<490;i++){
        float s=range(&seed,.12f,.967f),k=range(&seed,-.992f,.99f);
        float w=randf(&seed),r=.002f+.026f*pow8(w)*(.38f+.62f*sat((1-s)*3));
        V p=PEpoint(s,k,t)+unit(v(.24f,1,.52f))*r*.33f;
        dew(f,p,r,rgb(0xe3fff0)*.83f,rgb(0x8bad1f));
    }
}
-(void)forest:(float)t{
    Film*f=&F;
    float dy=.36f*curve(.49f,.82f,t);
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        float u=(float)x/f->w,v0=(float)y/f->h;
        V c=PEbackdrop(u+.38f*rise,v0+dy,t);
        f->image[y*f->w+x]=q(c*.56f,62);
    }
    RNG s=225;
    for(int i=0;i<315;i++){
        float x=range(&s,-.04f,1.56f)-.33f*rise+.032f*sinf(4*t+i),y=range(&s,-.10f,1.38f)-dy+.02f*sinf(9*t+i);
        float radius=f->h*range(&s,.009f,.066f),a=range(&s,.01f,.42f);
        V col=blend(rgb(0x83ffcf),rgb(0xfffa9d),randf(&s));
        float gain=pow4(sat(.6f+.46f*sinf(i+6*t)));
        shine(f,v(x*f->w,y*f->h,10),radius,col*(gain*a),.38f);
    }
    for(int i=0;i<124;i++){
        float x=range(&s,-.11f,1.45f)-.26f*rise;
        float y=range(&s,-1.05f,1.33f);
        y=fract((y+t*2.81f)*.714f)*1.4f-.21f;
        V a=v(x*f->w,y*f->h,4.1f);
        V c=rgb(0xbbf4f1)*.65f;
        strand(f,a,a+v(-4,47,0)*(f->h/640.f),1.4f,.58f,c,c,.057f);
    }
}
-(void)pool:(float)t{
    Film*f=&F;
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        V ray0=ray(f,x+.5f,y+.5f);
        if(ray0.y>-.04f)continue;
        float d=(poolY-f->eye.y)/ray0.y;
        V p=f->eye+ray0*d;float far=curve(6.3f,2.8f,-p.z);
        if(far<.00001f||d<=0)continue;
        V delta=p-endPoint;delta.y=0;
        float age=t-hit;
        V reflectedShift=B;
        if(age>0&&dp(delta,delta)<sq(4.86f*age+.68f)){
            float r=len(delta);
            // Small depth changes bend the apparent wavefront. Solve the
            // displaced intersection along this camera ray before shading.
            float bend=.034f*(noise(p.x*3.3f-.57f*t,p.z*2.2f+1.7f*t)-.5f);
            float radialView=dp(ray0,delta)/hi(.001f,r);
            U level=PEwaves(r+bend,age);
            float travel=level.x/(lo(-.18f,ray0.y-radialView*level.y));
            d+=travel;
            p+=ray0*travel;
            delta=p-endPoint;delta.y=0;
            r=len(delta);
            level=PEwaves(r+bend,age);
            V slope=delta*(level.y/hi(.001f,r));
            // Reflect the garden and the sun gap from the deformed normal.
            // No pigment or additive light is attached to a wave radius.
            V eye=unit(-ray0);
            float chop=noise(6*p.x+t*1.7f,22*p.z+3*t);
            V normal=unit(v(.13f*(chop-.5f),1,.064f*sinf(27*p.z+8*chop+4*t)));
            reflectedShift=PEmirror(eye,unit(normal-slope))-PEmirror(eye,normal);
        }
        float x0=p.x+.55f*reflectedShift.x;
        float z0=p.z+.187f*reflectedShift.y;
        float n=fbm(4.8f*x0+1.7f*t,z0*16+3*t);
        float shimmer=sinf(32*z0+n*9+3*t);
        float ny=.57f+.42f*n+.51f*shimmer+.78f*reflectedShift.y;
        float edge=curve(-2.43f,1.f,p.z);
        V c=blend(rgb(0x135f56),rgb(0x032c32),edge)*(.51f+.52f*ny);
        c+=rgb(0x8bfbd3)*(.11f*pow8(.52f)+.18f*pow8(sat(.14f+.52f*ny)));
        float sunEdge=p.x-.82f-.66f*n-.27f*shimmer+2.79f*reflectedShift.x;
        float reflection=pow8(sat(.92f-fabsf(sunEdge)*.53f));
        c+=rgb(0xffdf7a)*reflection*(.21f+.78f*pow4(sat(ny*.73f)));
        if(t>.38f&&t<hit+.03f){
            V reflected=drop;
            reflected.y=poolY*2-drop.y;
            float scale=dp(reflected-f->eye,f->front);
            V deltaFromRay=f->eye+scale*ray0-reflected;
            float d2=len(deltaFromRay+X*((n-.56f)*.227f));
            c+=rgb(0x83ddb9)*curve(.22f,.132f,d2)*(.080f+.10f*n+.097f*shimmer)*curve(hit+.03f,hit,t);
        }
        Q*pix=f->image+y*f->w+x;
        *pix=q(blend(pix->xyz,c,far),mix(pix->w,d,far));
    }
}
-(void)tear:(V)centre radius:(float)radius elongation:(float)stretch timescale:(float)dt{
    Film*f=&F;
    V p=project(f,centre);
    float r=f->f*radius/p.z;
    int x0=hi(0,p.x-r*1.22f),x1=lo(f->w-1,p.x+r*1.22f);
    int y0=hi(0,p.y-r*(1.05f+stretch)),y1=lo(f->h-1,p.y+r*1.08f);
    for(int y=y0;y<=y1;y++){
        float sy=(p.y-y-.5f)/r;
        
        float ny=sy-hi(0,sy-.31f)*(stretch/(stretch+.69f));
        float z0=1.f-ny*ny;
        if(z0<=0)continue;
        float taper=1.f-curve(.14f,1.06f,ny)*sat(stretch*1.18f)*.72f;
        for(int x=x0;x<=x1;x++){
            float nx=(x+.5f-p.x)/r;
            nx/=taper;
            float rr=z0-nx*nx;
            if(rr<=0)continue;
            float nz=sqrtf(rr);
            V ray0=unit(v(nx,ny,nz));
            float depth=p.z-nz*radius;
            Q*pix=f->image+y*f->w+x;
            if(depth>=pix->w)continue;
            float ref=.48f+.31f*(1-nz)+.053f*sinf(dt*12.2f);
            float x0=.19f-ref*nx+.57f*rise-.18f*tanhf((dt-.44f)*16.f)+.084f*sinf(dt*13);
            float y0=.416f+ref*ny+.086f*sinf(dt*6)+.70f*hi(0,dt-.61f);
            V c=sample(&garden,uv(x0,y0))*.60f;
            c+=sample(&garden,uv(x0+.006f,y0+.003f))*.11f;
            c*=.41f+.63f*curve(.24f,.73f,nz-ny*.21f);
            c*=.69f+.36f*nz;
            c+=rgb(0x315113)*sat(.73f+ny*1.29f)*sat(.84f-1.29f*nx)*sat(.62f+ny)*.57f;
            float fresnel=pow4(1-nz);
            float key=sat(dp(ray0,unit(v(-.31f,.62f,.71f))));
            float spot=sat(dp(ray0,unit(v(-.36f,.46f,.72f))));
            float arc=pow8(sat(1-sq((nz-.32f)*2.77f)))*curve(-.1f,-.80f,ny);
            c=blend(c,rgb(0x12382c),sat(.66f*sq(sat(ny))+.59f*pow4(1-nz)));
            c+=rgb(0x8df8c9)*(.52f*arc+.39f*fresnel+.21f*pow8(key));
            c+=rgb(0xe7ffeb)*(1.83f*pow4(pow8(key))+.41f*pow8(pow8(spot)));
            c+=rgb(0xffe589)*arc*(.19f+.67f*pow8(sat(.87f+nx*.22f)));
            c+=rgb(0x5dda42)*sat(1-sq((ny-.735f)*6.7f))*(.065f+.38f*sq(nx));
            c+=rgb(0xcaf7fe)*pow8(sat(.81f+nx*sinf(ny+1.28f)*.21f))*.26f;
            c+=rgb(0xfaffee)*pow8(sat(1-44*(sq(nx+.51f)+sq(ny-.31f))))*3.8f;
            c+=rgb(0xf3ffdf)*pow8(sat(1-89*(sq(nx+.42f)+sq(ny-.247f))))*1.94f;
            c+=rgb(0xd3f9ed)*pow4(sat(1-fabsf(1-ny*ny-nx*nx)*8))*.63f;
            place(pix,depth,c,sat(rr*r*.48f));
        }
    }
}
-(void)splash:(float)t {
    Film*f=&F;float u=t-hit;
    if(u<0)return;
    memcpy(f->scratch,f->image,f->w*f->h*sizeof(Q));
    RNG s=561;
    float burst=curve(0,.037f,u)*curve(.13f,.033f,u);
    enum {nx=132,ny=8};
    Vertex rim[(nx+1)*(ny+1)];
    for(int x=0;x<=nx;x++){
        float a=Tau*x/nx;
        V dir=polar(a);
        float top=.21f*burst*(.61f+.55f*pow4(sinf(6*a))+.07f*sinf(13*a));
        for(int y=0;y<=ny;y++){
            float h=(float)y/ny;
            float foot=.116f*curve(0,.021f,u)+1.22f*u;
            float origin=PEwaves(foot,u).x;
            V p=endPoint+dir*(foot+sq(h)*.062f*burst)+Y*(top*h+origin*(1-h));
            float spec=pow8(sat(.73f+.32f*sinf(6*a+2*h)))+.26f*pow8(sinf(21*a));
            V samplePoint=project(f,p+Y*(-top*h));
            float scale=f->h/1080.f;
            V water=f->scratch[(int)clampf(samplePoint.y+39*scale*sinf(a*7+h),0,f->h-1)*f->w+(int)clampf(samplePoint.x+34*scale*cosf(a*11+h),0,f->w-1)].xyz;
            V color=water*(.72f+1.3f*sq(sinf(a*11+h*3)))+rgb(0xc9fff6)*(spec*h*.49f+.127f*pow4(h));
            V pool=f->scratch[(int)clampf(samplePoint.y,0,f->h-1)*f->w+(int)clampf(samplePoint.x,0,f->w-1)].xyz;
            color=blend(pool,color,curve(.0f,.42f,burst)*curve(0,.27f,h));
            rim[x+(nx+1)*y]=vertex(f,p,color);
        }
    }
    if(burst>.01f)grid(f,rim,nx,ny,NULL);
    for(int i=0;i<51;i++){
        V dir=polar(range(&s,0,Tau));
        float d=range(&s,1.15f,5.38f),height=range(&s,2.3f,6.26f);
        float r=range(&s,.004f,.027f);
        float h=height*u-34.f*u*u;
        if(h<0)continue;
        float launched=curve(0,.017f,u);
        V p=endPoint+dir*(.131f*launched+d*u)+Y*h;
        r*=launched*curve(0,.021f,h);
        dew(f,p,r,rgb(0xd8fffc),rgb(0x7cc097));
    }
    float rebound=bump(.139f,.100f,u);
    if(rebound>.019f){
        V a=endPoint+Y*.266f*rebound;
        enum {NS=42, NM=29};
        Vertex stem[(NM+1)*(NS+1)];
        for(int i=0;i<=NS;i++)for(int j=0;j<=NM;j++){
            float theta=Tau*i/NS;
            float k=(float)j/NM;
            float rad=(.022f+.010f*sq(k)+.132f*pow8(1-k)+.061f*pow4(1-k))*sqrtf(rebound);
            V P=blend(endPoint,a,k)+polar(theta)*rad;
            float glimmer=pow8(sat(.41f+.54f*cosf(theta*3+.28f*k)))+.23f*pow8(sinf(theta*7+k*3));
            V col=blend(rgb(0x062631),rgb(0x367e67),sat(.87f*sinf(3*theta-2*k)+.11f));
            col+=rgb(0xa1f9e4)*(glimmer+.29f*pow8(sinf(k*3.4f)));
            V at=project(f,P);
            V reflected=project(f,P+polar(theta)*(.061f*sinf(6*theta+4*k)*k)+Z*.21f*k);
            V surface=f->scratch[(int)clampf(at.y,0,f->h-1)*f->w+(int)clampf(at.x,0,f->w-1)].xyz;
            V refracted=f->scratch[(int)clampf(reflected.y,0,f->h-1)*f->w+(int)clampf(reflected.x,0,f->w-1)].xyz;
            col=blend(surface,blend(refracted,col,.78f),curve(.014f,.33f,k));
            stem[i+j*(NS+1)]=vertex(f,P,col);
        }
        grid(f,stem,NS,NM,NULL);
        dew(f,a,.043f*sqrtf(rebound),rgb(0xe9ffe8),rgb(0x54a797));
    }
}
-(void)picture:(int)scene at:(float)t{
    [super picture:scene at:t];Film*f=&F;
    // Contact is the first instant the falling sphere touches the plane.
    // Its lower pole lies one free radius below its centre after release.
    V separation=PEpoint(1,.991f,release);
    float gap=separation.y-(stemLength+1)*freeRadius-poolY;
    hit=release+sqrtf(hi(0,gap)/freeFall);
    rise=curve(.018f,.478f,t);
    float lower=curve(.39f,.86f,t),tension=curve(.43f,.609f,t);
    float dt=hi(0,t-release);
    float slide=mix(.46f,1.f,rise);
    endPoint=separation;endPoint.y=poolY;
    source=PEpoint(slide,.991f,lo(release,t));
    R=.102f+.065f*rise+.013f*sinf(t*16);
    R=mix(R,freeRadius,curve(.51f,release,t));
    drop=source-Y*(R*(.74f+.95f*tension)+freeFall*dt*dt);
    V target=source-Y*(.18f+.04f*rise);
    target.x-=.04f+.11f*rise;
    target.y+=.067f-.57f*lower;
    V eye=target+v(.27f-.38f*t,.32f+.87f*lower,2.98f);
    aim(f,eye,target,18.7f-2.5f*rise+11.6f*lower,len(eye-drop)-.084f,.017f);
    f->focus=mix(f->focus,len(eye-endPoint),curve(.674f,.815f,t));
    f->sun=unit(v(-.46f,1,-.15f));
    f->bloom=.084f;f->saturation=1.02f;f->vignette=.95f;
    [self forest:t];[self pool:t];
    [self leaf:t];
    if(t<hit+.057f){
        float snap=curve(.662f,.611f,t);
        float stretch=tension*.71f*snap;
        [self tear:drop radius:R elongation:stretch timescale:t];
    }
    if(dt>0&&dt<.192f){
        V small=source-Y*(.040f+hi(0,dt-.012f)*hi(0,dt-.012f)*27.f);
        memcpy(f->scratch,f->image,f->h*f->w*sizeof(Q));
        dew(f,small,.028f*curve(.188f,.15f,dt),rgb(0xe3fff2),rgb(0x55a372));
    }
    [self splash:t];
}
@end
