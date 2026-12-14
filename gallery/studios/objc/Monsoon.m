#import "Botany.h"
// 08. The hanging bracts of a lobster-claw heliconia flex under a downpour.
// Rain events on the recurved tips produce little radial fans of droplets.
@interface Monsoon : Greenhouse {
    float gust,flash,rain;
    V tips[14],bractRoot[14],splashes[14][6];
    Q pearls[3904];
    int nDew;
    Texture bladeTex;
}
@end

static V Mspine(V a,V b,V c,float s,float gust){
    return bez2(a,b,c,s)+Y*(s*s*.13f*gust);
}
static V Mbract(V base,V axis,float length,float s){
    return base+(axis*(s+.079f*sinf(Pi*s))+Y*(.047f-.473f*s+.58f*pow4(s)))*length;
}
static V Mstem(float h,float t,float wave) {
    return bez(v(-.37f,1.56f,.09f),v(-.54f,1.12f,-.019f),v(.04f,.39f,.19f),v(.032f,-1.01f,.08f),h)+v(.15f*wave,.029f*sinf(t*10+5*h),.14f*cosf(h*7+t*3))*h;
}
@implementation Monsoon
-(instancetype)initWidth:(int)width height:(int)height{
    self=[super initWidth:width height:height];
    bladeTex=(Texture){763,617,calloc(763*617,sizeof(V))};
    for(int y=0;y<bladeTex.h;y++)for(int x=0;x<bladeTex.w;x++){
        float s=(float)x/bladeTex.w,k=2.f*y/bladeTex.h-1;
        float u=s-.103f*fabsf(k)+.013f*sq(k)+.003f*noise(22*s,k*5);
        float r=pow8(sinf(Pi*61*u));
        float n=noise(191*u,3.2f*k);
        float primary=powf(sat(1-fabsf(k)),63);
        float fine=pow8(sinf(Pi*294*u));
        V c=W*(.612f+.27f*n+.18f*noise(u*31,k*3)+.29f*r-.085f*fine);
        c+=v(.92f,.67f,.21f)*(primary+.13f*r);
        bladeTex.data[y*bladeTex.w+x]=c;
    }
    return self;
}
-(void)dealloc{free(bladeTex.data);}
-(void)banana:(V)base bend:(V)b end:(V)c width:(float)width seed:(RNG)key front:(BOOL)front {
    Film*f=&F;
    RNG s=key*3973u+71;
    float t=f->time;
    V direction=unit(c-base),across=unit(cross(direction,Y));
    if(len(across)<.1f)across=X;
    float roll0=range(&s,-.51f,.54f)+.49f;
    V crosswise=turn(across,direction,roll0);
    float agitation=gust*(.24f+.26f*dice(key));
    V a0=base;
    V b0=b+X*(agitation*.21f);
    V c0=c+v(agitation,.091f*sinf(key+t*11)-.057f*gust,.12f*gust);
    V tint=blend(rgb(0x0d5530),rgb(0x319057),randf(&s));
    float smear=front?.087f:.043f;
    enum {nx=18,ny=111};V G[(nx+1)*(ny+1)];Vertex M[(nx+1)*(ny+1)];
    float holes[ny+1];
    for(int y=0;y<=ny;y++){
        float u=(float)y/ny;
        V p=Mspine(a0,b0,c0,u,agitation*sinf(7*t+key));
        float w=width*powf(sat(sinf(Pi*powf(u,1.31f))),.643f);
        float wave=sinf(15*u+key+9*t);
        float edge=1-.016f*sq(sinf(39*u));
        float slit=pow8(sinf(u*54+key))*curve(.14f,.42f,u)*curve(.92f,.72f,u);
        holes[y]=.56f*pow4(slit);
        for(int x=0;x<=nx;x++){
            float k=2.f*x/nx-1;
            float fold=.48f*sq(k)+.036f*wave*k+.063f*sinf(36*u-key+2*k)*k*k;
            V pp=p+crosswise*(w*k*edge)-Y*(w*fold);
            pp+=Y*(.017f*sinf(u*63+key)*fabsf(k)*w);
            pp+=Y*(.13f*slit*pow4(k)*w);
            G[y*(nx+1)+x]=pp;
        }
    }
    for(int y=0;y<=ny;y++)for(int x=0;x<=nx;x++){
        int idx=y*(nx+1)+x;
        V p=G[idx],N=meshNormal(G,nx,ny,x,y),view=unit(f->eye-p);
        if(dp(view,N)<0)N=-N;
        float light=sat(dp(N,f->sun)*.76f+.17f);
        float shine=sat(dp(N,unit(view+f->sun)));
        float glow=pow4(1-sat(dp(view,N)));
        float u=(float)y/ny,k=(float)x/nx;
        V col=tint*(smear+light*.27f+.37f*pow4(sat(1-u)));
        float blue=pow8(shine);
        col+=rgb(0x85dcca)*(.037f*glow+.26f*sq(blue)+.54f*pow8(blue));
        col+=rgb(0x8edace)*(.021f+.25f*blue)*flash;
        if(x==0||x==nx)col+=rgb(0x61bc7b)*.16f;
        M[idx]=textured(f,p,col,u,k);
    }
    for(int j=0;j<ny;j++)for(int i=0;i<nx;i++){
        if(((float)i/nx<holes[j]||((float)i/nx>1-.74f*holes[j]))&&holes[j]>.14f)continue;
        Vertex *p=M+j*(nx+1)+i;
        ttri(f,p[0],p[1],p[nx+1],&bladeTex);
        ttri(f,p[1],p[nx+1],p[nx+2],&bladeTex);
    }
    for(int y=1;y<=ny;y++){
        V a=G[(y-1)*(nx+1)+nx/2],b=G[y*(nx+1)+nx/2];
        float scale=1.f-(float)y/ny;
        rod(f,a,b,width*.031f*scale,width*.029f*scale,tint*.56f,tint*.72f);
    }
    if(front)for(int j=0;j<114;j++){
        int y=range(&s,12,ny-2),x=range(&s,2,nx-1);
        V p=G[y*(nx+1)+x];
        float r=(.003f+.019f*pow4(randf(&s)))*width;
        if(nDew<3904)pearls[nDew++]=q(p+Y*r*.34f,r);
    }
}
-(void)bract:(int)i at:(float)t{
    Film*f=&F;
    float h=.193f+.0649f*i;
    float side=i%2==0?1:-1;
    float angle=(side>0?-.021f:Pi+.26f)+.34f*sinf(i*2.51f)+.13f*gust;
    float bounce=.033f*sinf(9*t+.62f*i)-.055f*gust-.029f*sinf(i+t*23)*rain;
    V axis=unit(polar(angle)+Y*bounce);
    V radial=cross(axis,Y);
    V base=Mstem(h,t,gust);
    float size=(.72f-.012f*i)*curve(1.19f,.74f,h)*(.93f+.21f*dice(i*529+6));
    float scale=(1-.023f*i)*(.91f+.17f*dice(1371*i));
    enum {nx=37,ny=54};
    V G[(nx+1)*(ny+1)];Vertex M[(nx+1)*(ny+1)];
    for(int j=0;j<=ny;j++){
        float s=(float)j/ny;
        V mid=Mbract(base,axis,size,s);
        V tangent=unit(Mbract(base,axis,size,s+.02f)-Mbract(base,axis,size,s-.02f));
        V normal=unit(cross(radial,tangent));
        float width=scale*(.016f*(1-s)+.134f*powf(sat(sinf(Pi*powf(s,1.61f))),.69f));
        for(int x=0;x<=nx;x++){
            float a=Tau*x/nx;
            float sh=cosf(a);
            float flute=1+.028f*sinf(11*a+i)+.037f*sinf(6*a-s*1.3f);
            V p=mid+(radial*(sinf(a)*.68f)+normal*(sh*1.09f))*width*flute;
            p-=Y*(.119f*pow4(sat(sh))*sinf(Pi*s));
            G[j*(nx+1)+x]=p;
        }
    }
    for(int j=0;j<=ny;j++)for(int x=0;x<=nx;x++){
        int idx=j*(nx+1)+x;
        float s=(float)j/ny,a=Tau*x/nx;
        V p=G[idx],N=meshNormal(G,nx,ny,x,j),view=unit(f->eye-p);
        if(dp(N,view)<0)N=-N;
        float light=sat(.41f+.64f*dp(f->sun,N));
        float back=sat(-dp(f->sun,N));
        float strip=.778f+.014f*sinf(18*a+i)-.045f*cosf(a)+.062f*(dice(i*53)-.5f);
        V scarlet=blend(rgb(0x840e16),rgb(0xe73426),curve(.04f,.71f,s));
        V c=blend(scarlet,rgb(0xffc312),curve(strip-.12f,strip+.02f,s));
        c=blend(c,rgb(0x418826),curve(.84f,.968f,s));
        c*=.14f+.92f*light+.19f*back;
        c*=.57f+.34f*noise(a*32,13*s)+.17f*sq(sinf(13*a+i+.1f*s))+.27f*noise(a*11,i+5*s);
        c*=1-.39f*pow8(sat(cosf(a)));
        c+=rgb(0xf08214)*(.029f*pow4(sinf(32*a+.2f*s))+.067f*noise(12*a,4*s));
        float spec=pow8(sat(dp(unit(f->sun+view),N)));
        float rim=pow4(sat(1-dp(view,N)));
        c+=rgb(0xffecd5)*(.13f*spec+.77f*pow8(spec)+.074f*rim);
        c+=rgb(0x9effea)*flash*(.041f+.69f*spec);
        M[idx]=vertex(f,p,c);
    }
    grid(f,M,nx,ny,NULL);
    tips[i]=Mbract(base,axis,size,.966f);
    bractRoot[i]=base;
    for(int k=0;k<6;k++){
        int row=ny*(.24f+.49f*dice(k*784+i*47));
        int col=k%2?4:nx-3;
        splashes[i][k]=G[row*(nx+1)+col];
    }
    RNG s=3919*i+2415;
    for(int j=0;j<82;j++){
        int x=range(&s,1,nx-1),y=range(&s,6,ny-1);
        V p=G[y*(nx+1)+x];
        float r=.0015f+.014f*pow4(randf(&s));
        if(nDew<3904)pearls[nDew++]=q(p,r);
    }
    // Curled sepals emerge from a dark mouth on the upper side.
    V throat=Mbract(base,axis,size,.682f)+Y*.103f*scale;
    for(int j=0;j<4;j++){
        V to=throat+(axis*range(&s,.056f,.156f)+Y*range(&s,.057f,.192f)+radial*range(&s,-.037f,.049f))*scale;
        V mid=blend(throat,to,.62f)-axis*.022f;
        rod(f,throat,mid,.013f*scale,.009f*scale,rgb(0x7e3700),rgb(0xffea73));
        rod(f,mid,to,.011f*scale,.003f*scale,rgb(0xffda6a),rgb(0xf4f898));
    }
}
-(void)storm:(float)t{
    Film*f=&F;RNG s=6581;
    for(int k=0;k<3360;k++){
        float x=range(&s,-4.2f,2.82f),y=range(&s,-2.9f,2.9f),z=range(&s,-4.6f,3.18f);
        float r=range(&s,.0009f,.0024f),speed=range(&s,2.2f,6.3f);
        float h=range(&s,.064f,.157f);
        float gain=curve(.022f,.79f,rain)*(.24f+.73f*randf(&s))+.088f;
        float u=fract(y+t*speed);
        V p=v(x+.43f*t+.31f*u+.24f*gust,2.9f-5.8f*u,z);
        V a=project(f,p),b=project(f,p+v(.27f+.21f*gust,-1.0f,.013f)*h);
        V col=rgb(0xb7dedb)*(.73f+.37f*flash);
        if(a.z>.62f&&gain>.002f){
            float width=hi(.41f,r*f->f/a.z);
            strand(f,a,b,width*.56f,width,col*.61f,col,gain*.17f*curve(.51f,1.38f,a.z));
        }
    }
    for(int j=0;j<13;j++){
        RNG r=2558*j+6;
        for(int k=0;k<4;k++){
            float u=fract(t*(1.91f+.22f*k+.13f*j)+dice(k*63+852*j+19));
            V p=tips[j]+Y*(.008f-.74f*u*u)+X*(.02f*gust+.078f*u);
            float size=range(&r,.003f,.013f)*(1-.38f*u)*(.32f+.68f*rain)*curve(.86f,.58f,u);
            V q=p+Y*(.003f+.055f*u)*rain;
            V c0=rgb(0x368e90)*.24f,c1=rgb(0xe6ffff)*(.39f+.66f*rain);
            rod(f,q,p,size*.51f,size,c0,c1);
            dot3(f,p,size*.54f,c1*2,1);
        }
        for(int g=0;g<6;g++){
            float u=fract(t*(3.48f+.17f*g)+dice(j*971+g*27));
            float phase=range(&r,.34f,.86f);
            V base=splashes[j][g];
            float a0=range(&r,0,Tau);
            for(int k=0;k<7;k++){
                V d=polar(a0+k*2.39f);
                V p=base+d*range(&r,.079f,.26f)*u+Y*(range(&r,.19f,.58f)*u-.55f*u*u);
                dot3(f,p,range(&r,.001f,.0046f),rgb(0xbbeee3)*1.66f,rain*curve(.85f,.19f,u));
            }
        }
    }
}
-(void)picture:(int)scene at:(float)t{
    [super picture:scene at:t];Film*f=&F;
    nDew=0;
    gust=.22f*sinf(7*t)+.25f*sinf(13*t)+bump(.398f,.258f,t)+.57f*bump(.762f,.24f,t);
    rain=.20f+.77f*curve(.085f,.32f,t)-.69f*curve(.66f,1,t);
    flash=.51f*bump(.386f,.051f,t)+.27f*bump(.46f,.03f,t)+.48f*bump(.707f,.087f,t);
    V eye=v(-1.19f+2.27f*t,.93f-.54f*t,4.68f+.14f*sinf(4*t));
    V target=v(-.14f,.102f+.061f*sinf(4*t),0);
    aim(f,eye,target,35.67f,len(eye-target)-.15f,.0151f);
    roll(f,.071f*sinf(4*t));
    f->sun=unit(v(-.52f,.83f,.27f));
    f->bloom=.134f;f->saturation=1.03f;f->vignette=1.24f;
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        float u=(float)x/f->w,h=(float)y/f->h;
        float r=sq(u-.65f)+sq(h+.03f);
        float n=fbm(5*u-t*.14f,4*h);
        V c=blend(rgb(0x011415),rgb(0x0b3e45),n);
        c+=rgb(0x76e5db)*(.19f+.93f*flash)*pow4(sat(1-r))*(.68f+n);
        f->image[y*f->w+x]=q(c,42);
    }
    RNG s=63991;
    for(int i=0;i<74;i++){
        float x=range(&s,-5.9f,5.6f),y=range(&s,-3.88f,4.71f),z=range(&s,-6.9f,-2.8f);
        V base=v(x,y,z),c=base+v(range(&s,-2.17f,2.37f),range(&s,-2.36f,2.11f),range(&s,-1,1.94f));
        [self banana:base bend:blend(base,c,.51f)+Y*1.12f end:c width:range(&s,.31f,.97f) seed:i front:NO];
    }
    lens(f);
    for(int i=0;i<f->w*f->h;i++){
        f->image[i].w=51;
        f->image[i].xyz+=rgb(0x18584c)*(.09f+flash*.83f);
    }
    [self banana:v(-3.1f,-2.86f,-1.38f) bend:v(-2.4f,1.9f,-1.2f) end:v(-.53f,1.2f,-.61f) width:.91f seed:110 front:YES];
    [self banana:v(-3.3f,-1.2f,-.79f) bend:v(-1.52f,-.9f,-.71f) end:v(-1.19f,.64f,-.32f) width:.56f seed:145 front:YES];
    [self banana:v(3.3f,-2.1f,-.82f) bend:v(2.82f,1.97f,-1.81f) end:v(.76f,.41f,-.49f) width:1.19f seed:710 front:YES];
    [self banana:v(-1.f,2.41f,-.56f) bend:v(1.39f,2.57f,-.83f) end:v(2.11f,.06f,-.11f) width:.52f seed:13 front:YES];
    [self banana:v(1.98f,-1.69f,-.55f) bend:v(.71f,.73f,-2.27f) end:v(-.71f,.39f,-.74f) width:.68f seed:91 front:YES];
    [self banana:v(2.97f,-2.73f,.29f) bend:v(1.48f,.58f,.74f) end:v(.36f,-.96f,.39f) width:.63f seed:82 front:YES];
    [self banana:v(-2.83f,-1.61f,1.18f) bend:v(-1.82f,.39f,.78f) end:v(-.63f,-.38f-1.51f*curve(.01f,.41f,t),.41f) width:.62f seed:66 front:YES];
    [self banana:v(-3.45f,-1.39f,-.76f) bend:v(-1.91f,2.2f,.19f) end:v(-1.42f,1.86f,-.34f) width:.81f seed:392 front:YES];
    [self banana:v(2.41f,2.36f,.03f) bend:v(2.26f,.34f,1.f) end:v(1.47f,-.67f,.42f) width:.61f seed:207 front:YES];
    [self banana:v(2.35f,-2.18f,1.14f) bend:v(1.48f,-1.13f,.78f) end:v(.63f,-.74f,.41f) width:.74f seed:51 front:YES];
    [self banana:v(-2.33f,-1.64f,-.47f) bend:v(-1.43f,-.91f,.38f) end:v(-.43f,-.84f,.33f) width:.74f seed:87 front:YES];
    V first=Mstem(0,t,gust);
    twig(f,v(-1.76f,2.7f,.01f),v(-.78f,2.68f,.07f),first+v(.103f,.29f,-.067f),first,.048f,.041f,rgb(0x285324),rgb(0x419237),27);
    for(int i=0;i<75;i++){
        float u=i/75.f;
        if(u>.972f)break;V a=Mstem(u,t,gust),b=Mstem(u+1.f/75,t,gust);
        V col=blend(rgb(0x419237),rgb(0xbd1007),curve(.01f,.27f,u));
        stalk(f,a,b,.041f-.029f*u,.041f-.029f*u,col,col,16);
    }
    for(int i=0;i<13;i++)[self bract:i at:t];
    memcpy(f->scratch,f->image,sizeof(Q)*f->w*f->h);
    for(int j=0;j<nDew;j++)
        dew(f,pearls[j].xyz,pearls[j].w,rgb(0xe2fffb)*(.65f+.66f*flash),rgb(0x92dac7));
    pocketLight(f,.14f,.70f);
}
-(void)optical{
    [self storm:F.time];
}
@end
