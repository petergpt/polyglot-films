#import "Botany.h"
// 13. Two contact hairs, one narrow escape. The same moving lobes carry
// the sensory hairs, glistening glands, paired combs and the fly's footing.
typedef struct { V root,H,U,W;float snap,scale; } VTleaf;
static VTleaf VTattitude(V p,V h,V up,float scale,float close){
    VTleaf a={p,unit(h),unit(up),unit(cross(h,up)),close,scale};
    a.U=unit(cross(a.W,a.H));
    return a;
}
static V VTlobe(VTleaf a,int side,float s,float u,V*inward){
    float curveY=.71f*sqrtf(sat(1-s*s));
    float angle=mix(1.047f+.244f*side,.041f,a.snap);
    angle+=.091f*s*s*(1-a.snap)+.026f*sinf(5*s+side)*sq(1-a.snap);
    V v=a.U*cosf(angle)+a.W*(side*sinf(angle));
    V n=a.U*sinf(angle)-a.W*(side*cosf(angle));
    float belly=.119f+.057f*a.snap;
    float bulge=belly*sinf(Pi*u);
    float undulate=.0049f*sinf(65*s+side+.88f*u)*sq(sinf(Pi*u));
    V mid=a.root+a.scale*(a.H*(.843f*s)+a.U*(.097f*sq(s)));
    if(inward)*inward=unit(n+v*(belly*Pi*cosf(Pi*u)));
    return mid+a.scale*curveY*(v*u-n*(bulge+undulate));
}
static Texture VTcells(void){
    enum {w=992,h=376};
    static V atlas[w*h];
    static bool made=false;
    if(!made){
        for(int j=0;j<h;j++)for(int i=0;i<w;i++){
            float x=(float)i/w,u=(float)j/h;
            float phase=x*22+u*(x-.5f)*3+.091f*sinf(x*71+u*5.6f)+.13f*noise(96*x,17*u);
            float rib=pow8(sat(1-1.5f*fabsf(fract(phase)-.5f)));
            float capillary=.18f*pow4(sat(1-5.6f*fabsf(fract(23*u+fract(phase)*1.4f)-.5f)));
            float fresh=.91f+.29f*fbm(11*x,7*u)+.11f*noise(x*97,u*72);
            float p=128*x,q=51*u;
            int ix=floorf(p),iy=floorf(q);
            RNG seed=hashbits(ix+449*iy);
            float r=fract(p)-range(&seed,.24f,.76f),s=fract(q)-range(&seed,.23f,.74f);
            float gland=curve(.053f,.006f,r*r+s*s);
            float spec=curve(.022f,.0f,sq(r-.087f)+sq(s-.079f));
            atlas[i+j*w]=W*(fresh-capillary-.57f*gland+1.4f*spec+.28f*rib);
        }
        made=true;
    }
    return (Texture){w,h,atlas};
}
static void VThalf(Film*f,VTleaf a,int side,bool close,float factor){
    int nx=close?192:28,ny=close?45:8;
    V P[(nx+1)*(ny+1)],N[(nx+1)*(ny+1)];Vertex M[(nx+1)*(ny+1)];
    for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
        float x=-cosf(Pi*i/nx),u=(float)j/ny;
        int idx=i+j*(nx+1);
        P[idx]=VTlobe(a,side,x,u,N+idx);
    }
    Texture cells=VTcells();
    for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
        int idx=i+j*(nx+1);
        float x=-cosf(Pi*i/nx),u=(float)j/ny;
        V p=P[idx],n=meshNormal(P,nx,ny,i,j);
        if(dp(n,N[idx])<0)n=-n;
        V eye=unit(f->eye-p);
        float facing=dp(n,eye);
        float inner=curve(-.043f,.013f,facing);
        float light=dp(n,f->sun);
        float trans=.42f+.46f*fabsf(light)+.19f*u;
        float edge=bump(.92f,.092f,u)+.41f*pow8(fabsf(x));
        float hot=sat(.047f+.96f*u+.17f*sin(14*x+u*6));
        V core=blend(rgb(0x610220),rgb(0xed113b),hot);
        core=blend(core,rgb(0xdb784c),curve(.66f,.86f,u));
        core=blend(core,rgb(0x99cd32),curve(.81f+.016f*sinf(x*113),.94f,u));
        V outer=blend(rgb(0x0f391c),rgb(0x69a42a),.23f+.64f*u+.13f*cosf(55*x));
        outer*=.71f+.56f*sq(sinf(39*x+u*2))+.21f*edge;
        V col=blend(outer,core,inner)*trans;
        col+=rgb(0xb9f04c)*.34f*edge;
        V normal=facing>0?n:-n;
        float spec=pow8(sat(dp(normal,unit(eye+f->sun))));
        col+=rgb(0xffe6ae)*(.22f*pow4(spec)+.038f*pow4(1-fabsf(facing)));
        col*=factor*(.51f+.49f*curve(-.02f,.32f,u));
        M[idx]=textured(f,p,col,.5f+.5f*x,u);
    }
    grid(f,M,nx,ny,close?&cells:NULL);
    RNG s=3191+side;
    V olive=rgb(0x729c21)*factor;
    V yellow=rgb(0xf2dc61)*factor;
    V red=rgb(0xc5352b)*factor;
    V root=VTlobe(a,side,-1,1,NULL);
    for(int j=1;j<=88;j++){
        V p=VTlobe(a,side,-cosf(Pi*j/88),1,NULL);
        rod(f,root,p,.011f*a.scale,.011f*a.scale,olive*.8f,olive);
        root=p;
    }
    for(int i=0;i<25;i++){
        float angle=Pi*(i+.47f+.19f*side)/25;
        float x=-cosf(angle);
        V n;V p=VTlobe(a,side,x,1,&n);
        V out=unit(p-VTlobe(a,side,x,.94f,NULL));
        V dir=unit(out*sqrtf(sat(1-sq(x)))+a.H*x*.82f);
        float r=a.scale*(.153f+.101f*sinf(angle))*range(&s,.84f,1.18f);
        V tip=p+(dir*.93f+n*(.67f+.11f*a.snap))*r;
        V b=p+dir*r*.46f+n*r*.021f;
        V c=p+dir*r*.77f+n*r*.247f;
        V prev=p;
        for(int j=1;j<=8;j++){
            float t=j/8.f;
            V now=bez(p,b,c,tip,t);
            V color=blend(olive,yellow,curve(.03f,.53f,t));
            color=blend(color,red,curve(.39f,.92f,t));
            float width=a.scale*.018f*(1.15f-t);
            if(close)stalk(f,prev,now,width+.0019f*a.scale,width,color*.86f,color,8);
            else rod(f,prev,now,width+.002f*a.scale,width,color,color);
            prev=now;
        }
        if(close){
            bead(f,p,.023f*a.scale,olive,.32f);
            if(i%5==2)bead(f,blend(p,b,.51f)+n*.023f*a.scale,.017f*a.scale,yellow,.68f);
        }
    }
    if(!close)return;
    for(int j=-1;j<=1;j++){
        V n;V p=VTlobe(a,side,.324f*j,j==0?.441f:.37f,&n);
        float hit=side==-1?bump(.436f+j*.129f,.112f,f->time):0;
        float bend=.115f*hit;
        V end=p+n*(.114f-.057f*hit)+a.H*(.022f*j+bend);
        rod(f,p,blend(p,end,.46f)-a.H*bend*.21f,.009f,.006f,rgb(0x5b1533),rgb(0x811124));
        rod(f,blend(p,end,.46f)-a.H*bend*.21f,end,.006f,.0012f,rgb(0x811124),rgb(0xffbd3f));
        bead(f,end,.0033f,rgb(0xffd391),.36f);
    }
    for(int j=0;j<2231;j++){
        float x=range(&s,-.99f,.99f),u=range(&s,.08f,.93f);
        V n,p=VTlobe(a,side,x,u,&n);
        float r=range(&s,.0006f,.0029f);
        float lustre=pow8(sat(.65f+.35f*cosf(j+7.1f*f->time)));
        V col=blend(rgb(0x801031),rgb(0xff9471),lustre);
        bead(f,p+n*.0014f,r,col,.71f);
    }
}

typedef struct {V p,d,n,s;} VTbug;
static V VTat(VTbug a,float x,float y,float z){return a.p+a.d*x+a.n*y+a.s*z;}
static void VTbody(Film*f,VTbug a,V r,int type){
    enum {nx=48,ny=39};
    Vertex M[(nx+1)*(ny+1)];
    RNG seed=8219;
    for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
        float x=cosf(Pi*j/ny),h=sinf(Pi*j/ny),b=Tau*i/nx;
        V normal=unit(a.d*x/r.x+a.n*(h*cosf(b))/r.y+a.s*(h*sinf(b))/r.z);
        V p=VTat(a,x*r.x,h*cosf(b)*r.y,h*sinf(b)*r.z);
        V eye=unit(f->eye-p);
        float facing=sat(dp(normal,eye));
        float spec=pow8(sat(dp(normal,unit(f->sun+eye))));
        float key=sat(dp(normal,f->sun));
        float rim=pow4(1-facing);
        V oil=blend(rgb(0x113687),rgb(0x00bf73),sat(.47f+.49f*cosf(7*facing+3*x+b)));
        V color=oil*(.14f+.78f*key+.13f*facing);
        if(type==0)color*=.24f+.72f*curve(-.96f,-.71f,sinf(x*15.8f));
        if(type==1)color*=.44f+.56f*curve(-.84f,-.28f,sinf(b*9));
        if(type==2)color=rgb(0x17132a)*(.44f+key);
        if(type==3)color=rgb(0xb01f21)*(.16f+.81f*key+.27f*rim)*range(&seed,.39f,1.48f);
        color+=rgb(0xb4f9ff)*(.28f*rim+.17f*spec+1.13f*pow8(spec));
        M[i+j*(nx+1)]=vertex(f,p,color);
    }
    grid(f,M,nx,ny,NULL);
    if(type==3)return;
    for(int j=0;j<727;j++){
        float x=bilateral(&seed),h=sqrtf(sat(1-x*x)),b=Tau*randf(&seed);
        V p=VTat(a,x*r.x,h*cosf(b)*r.y,h*sinf(b)*r.z);
        V n=unit(p-a.p);float len=range(&seed,.002f,.011f);
        rod(f,p,p+(n-.61f*a.d)*len,.00081f,.00027f,rgb(0x050612),rgb(0x213a54));
    }
}
static void VTwing(Film*f,VTbug a,int side,float theta,float sweep){
    enum {nx=7,ny=22};
    Vertex M[(nx+1)*(ny+1)];
    V shoulder=VTat(a,.014f,.033f,.028f*side);
    V lateral=a.s*(side*cosf(theta))+a.n*sinf(theta);
    V forward=-a.d*cosf(sweep)+lateral*sinf(sweep);
    V span=a.d*sinf(sweep)+lateral*cosf(sweep);
    for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
        float u=j/(float)ny,k=2.f*i/nx-1;
        float w=.053f*powf(sat(sinf(Pi*u*u)),.48f);
        V p=shoulder+forward*u*.216f+span*w*k+a.n*(.014f*sinf(Pi*u)-w*.28f*k*k);
        V col=blend(rgb(0x56cddc),rgb(0xfca79b),.46f+.44f*cosf(21*u+3*k+theta));
        M[i+j*(nx+1)]=vertex(f,p,col*(.43f+.41f*k*k)+W*.22f);
    }
    grid(f,M,nx,ny,NULL);
    for(int j=1;j<=ny;j++){
        for(int i=0;i<=nx;i++){
            if(i%2&&i<nx)continue;
            V p=M[i+(j-1)*(nx+1)].p,t=M[i+j*(nx+1)].p;
            p.z-=.0004f;t.z-=.0004f;
            V c=rgb(0x232130);
            strand(f,p,t,.61f,.48f,c,c,.94f);
            if(j%7==2&&i<nx-1)strand(f,p,M[i+2+j*(nx+1)].p,.43f,.43f,c,c,.78f);
        }
    }
}
@interface Trap : Greenhouse{
    VTleaf mouth;
    V air;
}
@end
@implementation Trap
-(void)fly:(float)t{
    Film*f=&F;
    float arrival=1-curve(.019f,.293f,t);
    float launch=curve(.588f,.695f,t),exit=curve(.798f,1.06f,t);
    float walking=curve(.273f,.577f,t);
    float airborne=sat(arrival+launch);
    float anchor=mix(-.339f,.325f,walking);
    V n;
    V ground=VTlobe(mouth,-1,anchor,.382f+.038f*sinf(t*27),&n);
    V pos=ground+n*(.106f+.004f*sinf(101*t));
    V approach=v(-.73f+.28f*sinf(18*t),.562f+.104f*cosf(31*t),.113f+.19f*sinf(t*19));
    V escape=v(.377f+.142f*sin(24*t)+1.77f*exit,.951f+.038f*cosf(39*t)+.12f*exit,.052f+.16f*sinf(t*19)+.37f*exit);
    pos=blend(blend(pos,approach,arrival),escape,launch);
    air=pos;
    f->focus=mix(project(f,air).z-.013f,f->focus,curve(.869f,.982f,t));
    V h=unit(mouth.H+.19f*mouth.W+.13f*sinf(t*31)*Y);
    V up=unit(blend(n,Y,airborne));
    V side=unit(cross(h,up));up=unit(cross(side,h));
    VTbug a={pos,h,up,side};
    V ink=rgb(0x09081a);
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        Q*d=f->image+y*f->w+x;
        V delta=pos-world(f,x+.5f,y+.5f,d->w);
        float along=dp(delta,f->sun);
        float r=len(delta-f->sun*along);
        d->xyz*=1-.64f*curve(.143f+.17f*along,.019f,r)*curve(.39f,.053f,along)*curve(.01f,.041f,along);
    }
    for(int k=-1;k<=1;k+=2){
        for(int j=-1;j<=1;j++){
            float phi=Tau*t*14.1f+Pi*(j+(k==1));
            float lift=.032f*sat(sinf(phi))*(1-airborne);
            float protract=.023f*cosf(phi)*(1-airborne);
            V thigh=VTat(a,.025f*j,-.021f,.019f*k);
            V knee=VTat(a,.068f*j+protract,-.017f+lift,.065f*k);
            V ankle=VTat(a,.093f*j-protract-.033f*airborne,-.091f+lift+.016f*airborne,.095f*k);
            V toe=VTat(a,.123f*j-protract-.059f*airborne,-.108f+lift+.037f*airborne,.113f*k);
            rod(f,thigh,knee,.0067f,.0053f,ink*2,ink);
            rod(f,knee,ankle,.0049f,.0026f,ink,ink*3);
            rod(f,ankle,toe,.0026f,.0013f,ink,ink);
            bead(f,knee,.0049f,ink,.18f);
            for(int i=0;i<9;i++){
                V p=blend(knee,ankle,i/9.f);
                line(f,p,p+side*.007f*k-up*.007f,.00074f,ink);
            }
        }
    }
    VTbug rear=a;rear.p=VTat(a,-.082f,0,0);
    VTbug head=a;head.p=VTat(a,.068f,.004f,0);
    VTbody(f,rear,v(.073f,.048f,.044f),0);
    VTbody(f,a,v(.061f,.054f,.058f),1);
    VTbody(f,head,v(.039f,.038f,.051f),2);
    for(int k=-1;k<=1;k+=2){
        VTbug eye=head;eye.p=VTat(head,.012f,.007f,.032f*k);
        VTbody(f,eye,v(.032f,.035f,.027f),3);
        V joint=VTat(head,.062f,.022f,.027f*k);
        rod(f,VTat(head,.029f,.013f,.011f*k),joint,.0036f,.0019f,ink,ink);
        rod(f,joint,joint+h*.026f-up*.009f,.0021f,.00073f,ink,ink);
    }
    V tip=VTat(head,.044f,-.093f+.068f*airborne,0);
    rod(f,head.p,tip,.009f,.0031f,ink,ink*2);
    bead(f,tip,.0054f,ink,.12f);
    memcpy(f->scratch,f->image,sizeof(Q)*f->w*f->h);
    float wing=hi(airborne,curve(.54f,.59f,t));
    float theta=.139f+(.11f+wing*.93f)*sinf(134*t);
    for(int k=-1;k<=1;k+=2)VTwing(f,a,k,theta,.37f+.89f*wing);
    for(int i=0;i<f->w*f->h;i++){
        Q*d=f->image+i;Q c=f->scratch[i];
        if(c.w>d->w)d->xyz=blend(c.xyz,d->xyz,gray(d->xyz)<.11f?.95f:.31f);
    }
}
-(void)bog:(float)t{
    Film*f=&F;
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        float u=(float)x/f->w,d=(float)y/f->h;
        float n=fbm(u*4.3f,d*4.3f);
        V c=blend(rgb(0x0a1121),rgb(0x59365c),n);
        c+=rgb(0xf06fa2)*.19f*pow4(sat(1.1f-sq(u-.1f)-sq(d-.3f)));
        f->image[y*f->w+x]=q(c,13);
    }
    RNG s=3138;
    for(int j=0;j<630;j++){
        V a=v(range(&s,-4,4),range(&s,-3.16f,-1.53f),range(&s,-4.3f,1.09f));
        V d=polar(range(&s,0,Tau)),span=cross(d,Y);
        float h=range(&s,.56f,1.68f),r=range(&s,.12f,.54f);
        V green=blend(rgb(0x021d23),rgb(0x297544),randf(&s));
        V forward=d*.69f+Y*(h+.141f*sinf(t*6+j));
        broadLeaf(f,a,forward,span*r,Y*.619f,green*.74f,9,.26f);
        if(j%23==9){
            VTleaf b=VTattitude(a+forward,d,Y+span*.51f,r*1.75f,.12f+.081f*cosf(j+t*5));
            VThalf(f,b,1,false,.46f);VThalf(f,b,-1,false,.46f);
        }
    }
}
-(void)picture:(int)scene at:(float)t{
    [super picture:scene at:t];Film*f=&F;
    float snap=curve(.618f,.721f,t);
    float recoil=.07f*sinf((t-.719f)*61)*bump(.72f,.21f,t)*snap;
    float push=curve(.06f,.47f,t)*(1-curve(.553f,.81f,t));
    V pivot=v(.016f*sinf(t*8),.031f*cosf(t*12)-.071f*snap,.012f);
    V h=unit(v(.99f,.131f+.071f*sinf(6*t)+recoil,.14f));
    V up=unit(v(.061f,1,.071f+.141f*snap));
    mouth=VTattitude(pivot,h,up,1,snap-recoil*.38f);
    float raise=curve(.542f,.682f,t);
    V target=pivot+Y*(.236f+.393f*raise-.084f*curve(.84f,1,t))+X*(.033f+.131f*snap);
    target+=X*((.47f*curve(.279f,.57f,t)-.236f)*push)+Y*(.082f*push);
    V angle=unit(v(.387f-.53f*t,.931f-.707f*snap,1));
    V eye=target+angle*(3.71f-1.71f*push+.141f*snap);
    aim(f,eye,target,24.4f,len(eye-target)-.052f,.039f);
    roll(f,-.081f+.177f*t+.026f*recoil);
    f->sun=unit(v(-.617f,.749f,.47f));
    f->saturation=1.19f;
    f->bloom=.081f;
    f->vignette=1;
    [self bog:t];
    float iris=f->iris;
    f->iris=f->h*.106f;
    lens(f);
    f->iris=iris;
    for(int i=0;i<f->w*f->h;i++)f->image[i].w=40;
    V stem=VTlobe(mouth,-1,-1,0,NULL);
    V base=stem+v(.68f,-1.73f,-.53f);
    broadLeaf(f,base,stem-base,X*.43f,Z*.571f,rgb(0x46831f),19,.21f);
    twig(f,base,base+Y*.38f,stem-Y*.314f,stem,.086f,.049f,rgb(0x143815),rgb(0x67a431),15);
    V joint=stem;
    for(int i=1;i<=42;i++){
        float u=i/42.f;
        V p=VTlobe(mouth,1,2*u-1,0,NULL);
        float w=mix(.031f,.0069f,u);
        V color=blend(rgb(0x405b18),rgb(0x7a2b17),curve(.07f,.38f,u));
        stalk(f,joint-mouth.U*w*.44f,p-mouth.U*w*.44f,w+.0004f,w,color,color,9);
        joint=p;
    }
    for(int k=-1;k<=1;k+=2)VThalf(f,mouth,k,true,1);
    [self fly:t];
    pocketLight(f,.058f,.87f);
    memcpy(f->scratch,f->image,sizeof(Q)*f->w*f->h);
    RNG s=32561;
    for(int i=0;i<284;i++){
        int side=i%2?1:-1;
        float x=range(&s,-.941f,.941f);
        float u=range(&s,.084f,.98f);
        V n,p=VTlobe(mouth,side,x,u,&n);
        float r=.0024f+.014f*pow8(randf(&s));
        p+=n*r*(dp(n,f->eye-p)>0?.51f:-.51f);
        dew(f,p,r,rgb(0xfff3d9),rgb(0xff8146));
    }
}
-(void)optical{
    Film*f=&F;
    RNG s=7912;
    for(int j=0;j<388;j++){
        V p=v(range(&s,-2.8f,2.8f),range(&s,-1.4f,1.8f),range(&s,-4.6f,-1.46f));
        p+=X*.31f*f->time+.067f*Y*sinf(j+6*f->time);
        float r=range(&s,.005f,.037f);
        float twinkle=pow8(sat(.76f+.26f*sinf(j+8*f->time)));
        V color=blend(rgb(0xffa6d5),rgb(0x73ffc9),randf(&s));
        glint(f,p,r,color*twinkle*.84f);
    }
}
@end
