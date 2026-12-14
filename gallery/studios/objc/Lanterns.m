#import "Botany.h"
// 09. A speck of amber arrives at the cap, igniting a wave of light through
// the colony. The luminous gills and the spores agree on the time of arrival.
typedef struct {V p;float h,r,phase,distance,lean;} Fungus;
static float mossY(float x,float z){
    return .069f*sinf(2.93f*x+z*1.42f)+.071f*sinf(2.3f*z)+.042f*sinf(7*x+z)*cosf(3*z)+.039f*sq(x);
}
static float revealAt(float dist,float t){
    float dt=t-.318f-.143f*dist;
    return curve(-.001f,.073f,dt)*(.51f+.72f*bump(.137f,.147f,dt));
}
static V spineL(Fungus a,float u,float t){
    float g=revealAt(a.distance,t);
    return a.p+v(a.lean*u+.083f*sinf(u*5+a.phase)*u,a.h*u*(1+g*.056f),.084f*sinf(u*3+a.phase)*u);
}
static V capL(Fungus a,float angle,float u,float t,bool under){
    V centre=spineL(a,1,t);
    float z=.061f*sinf(5*angle+a.phase)+.018f*sinf(19*angle+4*u);
    float buckle=.046f*sinf(angle*7+a.phase)+.114f*cosf(angle*2+a.phase);
    float pulse=revealAt(a.distance,t);
    float r=a.r*(1+.066f*pulse)*(1+z);
    float deep=.616f+.177f*sinf(a.phase);
    float y=-deep*powf(sat(u),1.81f+.41f*sinf(2*a.phase));
    if(under){
        float gill=-.33f-.26f*u*u-.054f*pow4(sinf(38*angle+.5f*u));
        y=mix(lo(gill,y-.048f),y,curve(.83f,1,u));
    }
    return centre+(polar(angle)*(u*r)+Y*a.r*(y+buckle*u+.21f*sq(1-u)+.038f*sq(u)*pulse));
}
static V sparkL(float t,V p){
    float h=sat(t/.321f);
    return bez(v(-1.40f,1.032f,.31f),v(-.87f,1.93f,.35f),v(.41f,1.66f,.29f),p,h)+v(.09f*sinf(t*32),.12f*cosf(t*23),.25f*sinf(21*t))*sq(1-h);
}
enum {LN=72};
@interface Mycelium : Greenhouse{
    Fungus colony[LN];
    V keyspot;
    V spark;
}
@end
@implementation Mycelium
-(instancetype)initWidth:(int)width height:(int)height{
    self=[super initWidth:width height:height];
    RNG s=690;
    for(int i=0;i<LN;i++){
        float x=range(&s,-6.3f,6.3f),z=range(&s,-6.5f,-1.13f);
        float r=range(&s,.106f,.42f),h=r*range(&s,1.28f,2.61f);
        if(i<11){
            static const Q key[]={{0,.04f,.593f,1.294f},{-.689f,-.16f,.376f,.79f},{.614f,.38f,.269f,.572f},{-1.41f,-.45f,.361f,1.01f},{1.38f,-.56f,.48f,1.25f},{-.37f,.46f,.112f,.27f},{1.087f,.777f,.147f,.321f},{-1.161f,.28f,.216f,.61f},{.47f,-.46f,.174f,.47f},{-2.31f,-.71f,.55f,1.19f},{1.77f,-.05f,.22f,.74f}};
            x=key[i].x;z=key[i].y;r=key[i].z;h=key[i].w;
        }
        if(i>10&&fabsf(x)<1.94f)z-=.74f;
        colony[i]=(Fungus){v(x,mossY(x,z)-.051f,z),h,r,range(&s,0,Tau),sqrtf(x*x+z*z),range(&s,-.13f,.15f)};
    }
    keyspot=capL(colony[0],0,0,.319f,false);
    return self;
}
-(void)distance:(float)t{
    Film*f=&F;
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        float u=(float)x/f->w,d=(float)y/f->h;
        float a=fbm(7*u+1.33f*t,d*2);
        float stripe=sq(noise(18*u-.33f*d+t*.42f,2.81f));
        V c=blend(rgb(0x08061b),rgb(0x202345),a);
        c+=rgb(0x263d8d)*(.13f+.64f*stripe)*pow4(sat(1-.97f*d));
        f->image[y*f->w+x]=q(c*.77f,46);
    }
    RNG s=723;
    for(int i=0;i<71;i++){
        V p=v(range(&s,-12,12),-.41f,range(&s,-12.1f,-5.7f));
        float r=range(&s,.066f,.74f);
        V col=blend(rgb(0x09091d),rgb(0x231536),randf(&s));
        rod(f,p,p+v(range(&s,-1,1),9,0),r,r*.81f,col,col*1.31f);
    }
    for(int j=0;j<480;j++){
        V p=v(range(&s,-8,8),range(&s,.17f,4.77f),range(&s,-9.8f,-3.36f));
        float a=pow4(.52f+.47f*sinf(j*3+t*7));
        float r=range(&s,.02f,.19f);
        V c=blend(rgb(0x544dc2),rgb(0xc847c4),randf(&s));
        shine(f,project(f,p),r*f->f/project(f,p).z,c*(.11f+.17f*a),.59f);
    }
    lens(f);
    for(int i=0;i<f->w*f->h;i++)f->image[i].w=52;
}
-(void)floor:(float)t {
    Film*f=&F;
    enum {nx=82,ny=74};Vertex G[(nx+1)*(ny+1)];
    for(int i=0;i<=nx;i++)for(int j=0;j<=ny;j++){
        float x=(i-nx*.5f)*.149f,z=-j*.147f+2.37f;
        V p=v(x,mossY(x,z),z);
        V color=rgb(0x100e2a)+rgb(0x065654)*.23f*revealAt(len(p),t);
        G[i+j*(nx+1)]=vertex(f,p,color);
    }
    grid(f,G,nx,ny,NULL);
    RNG s=102;
    for(int j=0;j<10681;j++){
        float x=range(&s,-4.1f,4.1f),z=range(&s,-2.31f,2.57f);
        V p=v(x,mossY(x,z),z);
        float h=range(&s,.020f,.164f);
        float illumination=revealAt(len(p),t);
        V dye=blend(rgb(0x14213c),rgb(0x0c5852),randf(&s));
        V green=dye*(.54f+.47f*illumination);
        V view=project(f,p);
        if(!visible(f,view,.11f*f->h))continue;
        V tint=rgb(0x34dbb5)*(illumination*bump(.29f,.36f,noise(x*2,z*2)));
        RNG w=3811*j;
        for(int g=0;g<5;g++){
            float a=randf(&w)*Tau;
            V end=p+Y*h*range(&w,.37f,1.23f)+polar(a)*range(&w,.02f,.067f);
            V along=polar(a+Pi*.5f)*.012f;
            blade(f,p,end,blend(p,end,.47f)+Y*.013f,along,green*.2f,green,green+tint*.27f);
        }
        if(j%9==0){
            float phase=dice(391*j)*Tau;
            V head=p+Y*h*1.3f+v(.028f*sinf(t*8+j),0,.014f*cosf(5*t+j));
            line(f,p,head,.0022f,green);
            for(int k=0;k<7;k++){
                V berry=head+polar(phase+k*2.4f)*.013f+Y*(.0027f*k);
                V col=blend(rgb(0x41256e),rgb(0x13807c),dice(j*91))*powf(.72f+illumination,.79f);
                bead(f,berry,.008f,col,.17f);
            }
        }
        if(j%23==0){
            V spore=p+Y*(2*h)+X*(.043f*sinf(t*6+x*7));
            line(f,p,spore,.001f,green);
            dot3(f,spore,.004f,green+tint*1.51f,1);
        }
    }
    // Small glowing traces lead the wave out through the moss.
    for(int j=0;j<43;j++){
        float angle=j*2.4f;
        V prev=v(0,.052f,0);
        for(int k=1;k<=93;k++){
            float r=k*.048f;
            V p=polar(angle+.065f*sinf(angle*5+.24f*k))*r;
            p.y=mossY(p.x,p.z)+.058f;
            float g=bump(.319f+r*.143f,.125f,t);
            V c=rgb(0x18ecca)*g*.47f;
            if(g>.006f)rod(f,prev,p,.0016f,.0016f,c*.83f,c);
            prev=p;
        }
    }
}
-(void)lamp:(int)index at:(float)t{
    Film*f=&F;Fungus a=colony[index];
    V view=project(f,spineL(a,1,t));
    if(!visible(f,view,a.h*f->f/view.z))return;
    int nx=index<11?152:48,ny=index<11?29:12;
    float dt=t-.318f-.143f*a.distance;
    float pulse=revealAt(a.distance,t);
    V glow=blend(rgb(0x11eeec),rgb(0x526fff),dice(index*353));
    if(index%6==3)glow=rgb(0xb260ff);
    float amplitude=.041f+.64f*pulse+.027f*sinf(t*6+a.phase);
    enum {ns=24,nh=19};
    Vertex stipe[(ns+1)*(nh+1)];
    for(int j=0;j<=nh;j++){
        float h=(float)j/nh;
        V p=spineL(a,h,t);
        float width=a.r*(.078f+.12f*pow8(1-h)+.15f*pow8(h));
        for(int i=0;i<=ns;i++){
            float angle=Tau*i/ns;
            V n=polar(angle);
            V irradiance=glow*(amplitude*(.085f+.34f*pow4(h)+.19f*pow4(1-h)));
            float edge=pow4(1-fabsf(dp(n,f->front)));
            V c=rgb(0x2c2853)*(.32f+.63f*sat(dp(n,f->sun)))+irradiance*(.41f+.97f*edge);
            c*=.71f+.24f*sq(sinf(5.5f*angle+.71f*h+a.phase));
            stipe[i+j*(ns+1)]=vertex(f,p+n*width,c);
        }
    }
    grid(f,stipe,ns,nh,NULL);
    Vertex M[153*30];
    for(int side=0;side<2;side++){
        for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
            float angle=Tau*i/nx,u=(float)j/ny;
            V p=capL(a,angle,u,t,side==1);
            V N=unit(Y+polar(angle)*u*1.62f),dir=unit(f->eye-p);
            float key=pow8(sat(dp(N,unit(dir+f->sun))));
            float trim=pow8(sat(1-fabsf(dp(N,dir))));
            float veins=pow4(sat(cosf(38*angle+.83f*u+.34f*sinf(16*angle))));
            float ripple=bump(.087f*u,.056f,dt);
            V base=blend(rgb(0x302351),rgb(0x493080),.5f+.42f*sinf(11*angle+u*2));
            V c=base*(.23f+.32f*key+.31f*sq(u))*(.81f+.37f*noise(19*angle,11*u));
            c+=glow*(.083f+amplitude)*(.037f+.12f*u+.11f*veins*sq(u)+.55f*pow8(u));
            c+=glow*(ripple*(.64f+.24f*veins)+.14f*trim);
            c+=rgb(0xb882ff)*(.24f*key+.53f*pow4(key));
            if(side==1){
                float rib=pow4(sat(.5f+.5f*cosf(38*angle+.81f*u)));
                c=glow*(.088f+.58f*amplitude)*(.39f+3.84f*sq(rib)+.61f*pow4(u));
                c+=rgb(0xff86d9)*pow8(1-u)*.82f;
            }
            if(j==ny)c+=glow*(.32f+amplitude);
            if(index==0)c+=rgb(0xff6423)*(.005f/(.005f+dp(p-spark,p-spark)))*curve(.46f,.34f,t);
            M[i+j*(nx+1)]=vertex(f,p,c);
        }
        grid(f,M,nx,ny,NULL);
    }
    RNG s=index*5713+17;
    for(int j=0;j<(index<11?217:54);j++){
        float angle=randf(&s)*Tau,u=sqrtf(randf(&s))*.97f;
        float r=a.r*range(&s,.004f,.027f);
        V p=capL(a,angle,u,t,false)+Y*.001f;
        V color=blend(rgb(0x8cdafa),glow,.61f);
        dot3(f,p,r,color*(amplitude*.64f+.23f+2*pow8(randf(&s))),.88f);
    }
    for(int i=0;i<42&&index<11;i++){
        float ang=Tau*i/42;
        V p=capL(a,ang,.97f,t,false);
        V q=p-Y*a.r*(.031f+.096f*dice(i+831));
        rod(f,p,q,a.r*.002f,a.r*.001f,glow*amplitude,glow*.31f);
        dot3(f,q,a.r*.007f,glow*(.31f+1.42f*amplitude),.96f);
    }
}
-(void)picture:(int)scene at:(float)t{
    [super picture:scene at:t];Film*f=&F;
    float reveal=curve(.16f,.98f,t);
    V eye=v(-1.04f+1.86f*t,1.79f-1.56f*reveal,3.82f+.33f*t);
    V target=v(-.14f+.26f*t,.903f-.18f*reveal,0);
    aim(f,eye,target,27.f+1.43f*t,len(target-eye)-.14f,.053f);
    f->sun=unit(v(-.57f,.48f,-.62f));
    f->bloom=.35f;f->vignette=1.23f;f->saturation=1.15f;
    spark=sparkL(t,keyspot);
    [self distance:t];
    f->iris=.018f*f->h;
    [self floor:t];
    for(int i=0;i<LN;i++)[self lamp:i at:t];
}
-(void)optical{
    Film*f=&F;float t=f->time;
    V p=project(f,spark);
    float a=curve(.44f,.32f,t);
    if(a>0){
        p.z-=.071f;
        V gold=rgb(0xff8b20);
        float r=f->h*(.015f+.025f*bump(.32f,.049f,t));
        shine(f,p,r,gold*(6*a),.91f);
        shine(f,p,3.4f*r,gold*(.45f*a),1);
        shine(f,p,9.2f*r,gold*(.051f*a),1);
        for(int i=0;i<82;i++){
            float u=dice(i)*.093f;
            V trace=sparkL(t-u,keyspot)+polar(i*2.4f)*u*.49f+Y*(u*sinf(i)*.62f);
            glint(f,trace,.004f,gold*(4*a*(1-u/.093f)));
        }
    }
    RNG s=674;
    for(int i=0;i<680;i++){
        V p=v(range(&s,-3.6f,3.61f),range(&s,.11f,2.5f),range(&s,-3.29f,1.82f));
        float phase=range(&s,0,Tau);
        p+=v(.084f*sinf(t*5+phase),.34f*t,.051f*cosf(3*t+phase));
        float strength=pow4(sat(.46f+.55f*sinf(t*9+phase)));
        glint(f,p,range(&s,.0019f,.0062f),rgb(0x83ffff)*(1.96f*strength));
    }
    for(int j=0;j<11;j++){
        Fungus a=colony[j];
        float age=t-.318f-a.distance*.143f;
        float pulse=revealAt(a.distance,t);
        V color=blend(rgb(0x00dff9),rgb(0x922dff),dice(j*757));
        V pt=project(f,spineL(a,.75f,t));
        pt.z-=a.r*.91f;
        float r=f->f*a.r/pt.z;
        shine(f,pt,r*1.56f,color*(.008f+.068f*pulse),1.f);
        for(int i=0;i<441;i++){
            RNG grain=i*2119+j*155;
            float u=age-range(&grain,.04f,.34f);
            float theta=randf(&grain)*Tau;
            if(u<0)continue;
            V p=capL(a,theta,randf(&grain),t,false);
            V dir=polar(theta);
            float speed=range(&grain,.49f,3.49f);
            p+=Y*(u*speed)+dir*(u*.55f)+X*(u*.61f*sinf(7*u+theta))+.19f*Y*sinf(3*theta+14*u)*u;
            float light=curve(0,.043f,u)*curve(.59f,.161f,u);
            V c=blend(color,rgb(0xffb541),pow4(randf(&grain)));
            glint(f,p,range(&grain,.00088f,.0044f),c*(light*4.95f));
        }
    }
}
@end
