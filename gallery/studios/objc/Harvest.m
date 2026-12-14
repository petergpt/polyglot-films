#import "Botany.h"
// 05. A shaded wind front crossing ripe grain.
// The awns and kernels use the final tangent of each bent, inextensible stem.
static float Hground(float x,float z){
    float distance=curve(2,34,-z);
    return .081f*sinf(x*.41f+z*.35f)+.061f*cosf(x*.74f-z*.25f)+distance*(.88f*sinf(x*.25f+z*.086f)+2.67f+.75f*sinf(z*.32f));
}
static float Hwave(float x,float z,float t){
    float phase=x-z*.31f+.71f*sinf(.29f*x-z*.36f)+.4f*cosf(.63f*z);
    float wave=bump(29.f*t-8.2f,4.8f,phase)+.73f*bump(24*t-15.47f,4.1f,phase);
    return wave+.12f*sinf(t*20+phase*2.07f)+.093f*sinf(5*phase+t*24+.31f*z);
}
static float Hsun(float x,float z,float t){
    float a=x*.81f-z*.41f-15*t+.79f*cosf(z*.47f)+.67f*sinf(x*.63f);
    return curve(-2,-9,a)+.36f*curve(-.4f,3.4f,cosf(a*.61f)*3.f);
}
static V Hworld(V base,V u,float arc,float length,float k){
    float phase=arc*k;
    float y=length*k*(1-1.f/6*sq(phase)+1.f/120*pow4(phase));
    float x=length*k*phase*(.5f-1.f/24*sq(phase)+1.f/720*pow4(phase));
    return base+Y*y+u*x;
}
@interface Barley : Greenhouse
@end
@implementation Barley
-(void)storm:(float)t {
    Film*f=&F;
    V sun=unit(v(-.53f,.141f,-1)),blue=rgb(0x141d37);
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        V ray0=ray(f,x+.5f,y+.5f);float uy=ray0.y/-ray0.z,ux=ray0.x/-ray0.z;
        if(uy<-.025f){f->image[y*f->w+x]=q(rgb(0x281c22),640);continue;}
        V rd=unit(ray0);
        float h=curve(-.05f,.28f,uy);
        float radial=sat(dp(rd,sun));
        float angle=hi(.056f,.8f*uy+.25f);
        float u=ux/angle-.44f*t,v0=1/angle+1.73f*t;
        float n=.57f*fbm(1.7f*u,2.8f*v0)+.27f*fbm(5*u,7*v0)+.11f*fbm(23*u,26*v0)+.05f*noise(u*151,v0*146);
        float thunder=curve(.109f,.249f,uy+.92f*(n-.48f)+.071f*ux-.009f*t);
        V color=blend(rgb(0xffcc8d),rgb(0x839fc2),curve(.07f,.31f,uy))*(.58f+.47f*pow8(radial));
        V cloud=blend(rgb(0x354260),blue,curve(.12f,.32f,uy+.126f*n))*mix(.59f,1.58f,n);
        cloud+=rgb(0x7291bb)*.26f*sq(n);
        cloud+=rgb(0xffdba8)*(.48f+.62f*t)*sat(1.2f-2*n)*pow8(radial)*curve(.36f,.1f,uy);
        color=blend(color,cloud,thunder);
        color+=rgb(0xffab56)*(.046f+.34f*t)*pow8(radial)*(.31f+.69f*n)*(1-thunder*.84f);
        color+=rgb(0xffe292)*pow8(pow8(pow8(radial)))*(1.7f+6.6f*curve(.17f,.68f,t))*(1-thunder*.92f);
        for(int layer=0;layer<4;layer++){
            float u=ux+layer*13.1f+.039f*t/(layer+1);
            float h=.049f-.017f*layer+(.14f-.021f*layer)*fbm(u*5,layer*12.67f)+.021f*sinf(u*6.15f)+.009f*fbm(91*u,layer);
            float edge=curve(h+.001f,h-.002f,uy);
            V ridge=blend(rgb(0x6c6c82),rgb(0x28232e),layer/3.f);
            ridge*=.81f+.41f*noise(u*27,uy*16);
            ridge+=rgb(0xffb362)*pow8(pow4(radial))*(.65f-.15f*layer)*(.73f+.63f*t);
            color=blend(color,ridge,edge);
        }
        f->image[y*f->w+x]=q(color,640);
    }
    // Cypresses mark the skyline of the last wave of grain.
    RNG s=1863;
    for(int j=0;j<170;j++){
        float x=range(&s,-53,51),z=range(&s,-64,-52);
        float r=range(&s,.31f,.94f),height=range(&s,2.1f,5.79f);
        V base=v(x,Hground(x,z),z);
        V c=blend(rgb(0x171e32),rgb(0x655b51),.17f+.27f*dice(j));
        if(j%5!=0)height*=.53f;
        rod(f,base,base+Y*height,.16f,.09f,c,c);
        for(int k=0;k<37;k++){
            float u=range(&s,.21f,1);
            V p=base+Y*(u*height)+polar(k*2.42f)*(r*sinf(Pi*u)*randf(&s)*.69f);
            V tip=p+Y*(r*.61f)+X*(.17f*r*sinf(t*6+j));
            rod(f,p,tip,r*.44f,r*.11f,c,c*1.22f);
        }
    }
}
-(void)spike:(V)base seed:(RNG)s at:(float)t grade:(int)detail scale:(float)scale{
    Film*f=&F;
    float x=base.x,z=base.z;
    V dry=blend(rgb(0xb66618),rgb(0xfaca62),randf(&s));
    float h=range(&s,.84f,1.17f)*mix(1,.54f,curve(.08f,.73f,z)),rough=range(&s,-.15f,.19f);
    float wave=Hwave(x,z,t),sun=Hsun(x,z,t);
    float t0=range(&s,0,Tau);
    float arc=.152f+.85f*wave+rough+.043f*sinf(t0+31*t);
    V u=polar(.29f+bilateral(&s)*.34f+.18f*sinf(.88f*x+.7f*z+14*t));
    V neck=Hworld(base,u,arc,h,1);
    V proj=project(f,neck);
    if(proj.z<.31f||!visible(f,proj,(f->f*.77f)/proj.z))return;
    float headTilt=arc+.087f*sinf(t0+14*t)+.109f;
    V axis=Y*cosf(headTilt)+u*sinf(headTilt);
    V across=turn(tangentTo(axis),axis,t0);
    float distance=curve(4,41,proj.z);
    float len0=range(&s,.116f,.182f)*mix(1,.75f,curve(.18f,.71f,z));
    V top=neck+axis*len0;
    float reflection=pow4(sat(.57f+.44f*wave));
    float light=(.127f+.53f*sun+.54f*reflection)*(.68f+.57f*randf(&s));
    V shade=blend(rgb(0x21192d),dry*.47f,.52f+.26f*wave);
    V gold=blend(blend(shade*.61f,dry*light,sat(.54f+.31f*sun+.26f*reflection)),rgb(0x958065),distance*.74f);
    V amber=gold*.44f;
    V tipColor=blend(gold*1.64f,rgb(0xffdb86)*(sun+.16f),.62f);
    float width=.0049f*scale;
    if(detail>1){
        V root=Hworld(base,u,arc,h,.19f),before=root;
        for(int k=1;k<=5;k++){
            float q=.19f+.81f*k/5.f;
            V here=Hworld(base,u,arc,h,q);
            rod(f,before,here,width,width*.89f,amber*(.039f+q*q*.96f),amber*(.09f+.88f*q*q));
            before=here;
        }
        V p=Hworld(base,u,arc,h,.71f);
        V flagTip=p+axis*.217f+across*.23f;
        V mid=p+Y*.169f+across*.084f;
        V chaff=blend(gold,rgb(0x735d12),.47f);
        blade(f,p,flagTip,mid,tangentTo(across)*.019f,chaff*.09f,chaff*.48f,chaff*.66f);
    }else{
        V low=Hworld(base,u,arc,h,.51f);
        rod(f,low,neck,width*2,width*1.8f,amber*.13f,amber);
    }
    if(detail<2){
        float r=.018f*scale;
        rod(f,neck,top,r,r*.59f,amber,gold);
        rod(f,top,top+axis*.139f,r*.73f,r*.06f,gold,tipColor*.83f);
        return;
    }
    V H=unit(f->eye-neck+f->sun*proj.z);
    rod(f,neck,top,.010f,.006f,gold*.42f,gold);
    int n=detail>2?19:11;
    for(int j=0;j<n;j++){
        float h1=(float)j/n;
        V centre=blend(neck,top,h1);
        V edge=across*(j%2==0?1.f:-1.f);
        edge=turn(edge,axis,.22f*sinf(t0+j*1.67f));
        float pitch=range(&s,.36f,.55f);
        V out=unit(axis+edge*pitch);
        V surface=centre+out*.025f;
        V end=centre+out*range(&s,.035f,.044f);
        float R=.007f*scale*(1.07f-.21f*h1);
        float glint=sq(sat(.55f+.58f*dp(H,edge)));
        V color=gold*(.51f+.43f*h1+.28f*randf(&s))+.43f*tipColor*glint;
        if(detail>2){
            rod(f,centre,surface,R*.42f,R,amber,color);
            rod(f,surface,end,R,R*.16f,color,color*1.2f);
            V vein=surface+unit(cross(axis,edge))*R*.88f;
            rod(f,vein-axis*.012f,vein+axis*.005f,R*.097f,R*.149f,amber,color*1.75f);
        }else rod(f,centre,end,R*1.31f,R*.29f,color*.68f,color);
        V bristle=end+(axis+edge*range(&s,.08f,.25f))*range(&s,.098f,.21f)+u*(.036f*wave);
        V awn=tipColor*(.68f+.74f*glint);
        rod(f,end,bristle,R*.18f,.00027f,color,awn);
    }
}
-(void)picture:(int)scene at:(float)t{
    [super picture:scene at:t];Film*f=&F;
    float sail=curve(.10f,.92f,t);
    V eye=v(-.36f+1.29f*t,1.306f+1.76f*sail,1.65f-1.41f*t);
    V aimdir=v(.018f+.13f*sinf(4*t),.008f-.109f*sail,-1);
    aim(f,eye,eye+aimdir,33.4f+13.7f*sail,mix(1.59f,7.f,curve(.21f,.91f,t)),.0056f-.0048f*sail);
    f->sun=unit(v(-.53f,.141f,-1));
    f->bloom=.149f;f->exposure=.91f;f->saturation=1.06f;
    [self storm:t];
    enum {nx=125,ny=165};Vertex ground[(nx+1)*(ny+1)];
    for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
        float z=2-70*sq((float)j/ny);
        float x=(2.f*i/nx-1)*(6.f-1.49f*z);
        V p=v(x,Hground(x,z)+mix(.49f,.88f,curve(1,11,-z))-.21f*Hwave(x,z,t),z);
        V c=blend(rgb(0x322418),rgb(0x976434),curve(1,24,-z))*(.5f+.58f*Hsun(x,z,t));
        ground[i+j*(nx+1)]=vertex(f,p,c);
    }
    grid(f,ground,nx,ny,NULL);
    RNG s=4362;
    for(float z=.81f;z>-61;){
        float step=z>-3.5f?.082f:z>-10?.13f:z>-23?.23f:.38f;
        int detail=z>-2.8f?3:z>-7.2f?2:z>-16?1:0;
        float range0=hi(2.8f,3.04f-z);
        for(float x=-range0;x<=range0;x+=step){
            float X0=x+step*bilateral(&s)*.71f,Z0=z+step*bilateral(&s)*.7f;
            V p=v(X0,Hground(X0,Z0),Z0);
            [self spike:p seed:(s*3989u) at:t grade:detail scale:hi(1,step/.11f)];
        }
        z-=step;
    }
}
@end
