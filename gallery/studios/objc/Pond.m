#import "Studio.h"
// 01. A water lily stirs, opens and shakes its pollen into the air.
// A reflected camera supplies points on the water. A field of travelling
// ripples perturbs the reflected image and concentrates the sunlight.
@interface Lotus : Greenhouse {
    Texture threads;
    V pivot;
    float wake,light;
    Q mist[1024],droplets[2048];
    V mistCol[1024];
    int mistCount,dropCount;
}
@end
@implementation Lotus
-(instancetype)initWidth:(int)width height:(int)height {
    self=[super initWidth:width height:height];
    threads=(Texture){512,704,calloc(512*704,sizeof(V))};
    for(int j=0;j<threads.h;j++)for(int i=0;i<threads.w;i++){
        float u=2.f*i/threads.w-1,t=(float)j/threads.h;
        float a=u*(1.f-.19f*t)+.020f*sinf(5*t+u*5)+noise(u*22,t*5)*.011f;
        float vascular=pow8(cosf(32*a+noise(a*5,t*2)*4))*curve(.96f,.21f,t);
        float b=(noise(120*a,6*t)-.5f)*.30f+(noise(50*a,3*t)-.5f)*.21f;
        b+=.054f*bilateral(&(RNG){93892u+j*threads.w+i});
        b+=.081f*sinf(134*a+sin(32*a)+noise(a*24,t*11));
        float seam=pow4(sat(1-fabsf(u)*11));
        V c=W*(1+b)-v(.055f,.22f,.113f)*(vascular+seam);
        threads.data[i+j*threads.w]=c;
    }
    return self;
}
-(void)dealloc{free(threads.data);}
-(void)flower:(Film*)f at:(float)t reflected:(int)reflected {
    RNG s=1209;
    V D=unit(f->eye-pivot);
    for(int j=0;j<6;j++){
        int count=13-j;
        float layer=j*.2f;
        for(int i=0;i<count;i++){
            float az=Tau*((float)i/count+.184f*j)+bilateral(&s)*.039f;
            float p0=layer*.25f-.13f+randf(&s)*.12f,p1=.55f+layer*.28f+randf(&s)*.10f;
            float unroll=curve(p0,p1,t);
            float pos=unroll+.033f*curve(p1-.20f,p1,t)*sinf(t*14+4*az);
            float length=range(&s,.96f,1.05f);
            float width=range(&s,.93f,1.07f);
            float tilt=bilateral(&s)*.09f;
            float tone=range(&s,.8f,1.18f);
            V r=polar(az),u=polar(az+Pi*.5f);
            V a=v(.226f-.089f*layer,.057f+.12f*layer,0);
            V b=blend(v(.647f-.361f*layer,.201f+.14f*layer,0),v(.77f-.42f*layer,.03f+.22f*layer,0),pos);
            V c=blend(v(.677f-.369f*layer,.983f-.41f*layer,0),v(1.19f-.65f*layer,.11f+.37f*layer,0),pos);
            V d=blend(v(.188f-.120f*layer,1.441f-.63f*layer,0),v(1.726f-1.095f*layer,.316f+.55f*layer,0),pos);
            d.y+=tilt+.033f*sinf(az+10*t+3*layer);
            int nx=reflected?10:20,ny=reflected?20:32;
            V P[21*33];
            Vertex M[21*33];
            for(int y=0;y<=ny;y++){
                float h=(float)y/ny;
                V mid=bez(a,b,c,d,h);
                float w=powf(hi(.00001f,sinf(Pi*powf(h,.895f))),.755f);
                float breadth=width*w*mix(.197f-.081f*layer,.395f-.182f*layer,pos);
                float rot=.09f*h*sinf(az*1.5f+1.99f*h+t*5);
                for(int x=0;x<=nx;x++){
                    float k=(float)x/nx*2-1;
                    float edge=k*k*w;
                    float rib=.015f*sinf(k*12+1.5f*h)*w;
                    float curl=edge*(.113f-.043f*layer);
                    float radial=mid.x-curl*(1.1f-.55f*pos)-.041f*k*w;
                    float dy=mid.y+curl*pos+k*.045f*w+rib*pos;
                    P[x+(nx+1)*y]=pivot+(r*radial+Y*dy+u*(k*breadth+rot*mid.x))*length;
                }
            }
            for(int y=0;y<=ny;y++)for(int x=0;x<=nx;x++){
                int idx=x+(nx+1)*y;
                V p=P[idx],n=meshNormal(P,nx,ny,x,y);if(dp(D,n)<0)n=-n;
                float h=(float)y/ny,k=(float)x/nx;
                float lit=dp(n,f->sun),angle=fabsf(dp(D,n));
                float transmitted=sat(-lit)*.68f+.21f*sat(dp(f->sun,r));
                float shade=sat(.35f+lit*.6f);
                float edge=sq(k*2-1);
                float exposed=curve(.04f,.86f,h+.10f*edge);
                float tint=curve(.18f,1.13f,h+edge*.19f+(1.f-pos)*.23f+.13f*(1-layer));
                V col=blend(rgb(0xffd288),rgb(0xfff1db),curve(.0f,.56f,h+edge*.19f));
                col=blend(col,blend(rgb(0xf14283),rgb(0xc71368),curve(.79f,1,h)),sat(tint*tone));
                V deep=blend(rgb(0x8f2540),rgb(0x501832),tint);
                V scatter=col*v(1.4f,1.055f,.91f)*(transmitted*light);
                float val=.215f+.29f*shade+.215f*layer;
                V gloss=pow8(sat(dp(n,unit(f->sun+D))))*pow4(1-angle)*rgb(0xffe9da)*.4f;
                col=blend(deep,col*val+scatter+gloss,.12f+.88f*exposed);
                col*=.74f+.24f*pos+.023f*sinf(az*7);
                col+=rgb(0xff256b)*pow4(1-angle)*.093f*exposed;
                if(y==ny || x==0 || x==nx)col+=rgb(0xffb58e)*(.24f*exposed*light);
                if(reflected==1)p.y=-p.y;
                M[idx]=textured(f,p,col,k,h);
            }
            grid(f,M,nx,ny,reflected?NULL:&threads);
            if(!reflected){
                for(int g=0;g<7;g++){
                    RNG dew=5382+j*11824+i*71+g*7;
                    int y=range(&dew,8,ny-2),x=range(&dew,2,nx-1);
                    V p=P[y*(nx+1)+x],normal=meshNormal(P,nx,ny,x,y);
                    if(dp(normal,D)<0)normal=-normal;
                    float size=.001f+.010f*pow4(randf(&dew));
                    
                    droplets[dropCount++]=q(p+normal*size*.32f,size*1.31f);
                }
            }
        }
    }
    if(reflected)return;
    V stemTip=pivot+Y*.19f;
    stalk(f,pivot-Y*.117f,stemTip,.066f,.163f,rgb(0x175436),rgb(0x466d25),19);
    bead(f,pivot+Y*.099f,.157f,rgb(0x375d22),0);

    for(int i=0;i<580;i++){
        float a=i*2.399963f,r=sqrtf((i+.5f)/580);
        float opening=curve(.34f,.86f,t+r*.099f);
        V u=polar(a);
        V base=pivot+Y*.275f+u*.173f*r;
        V tip=pivot+Y*(.518f+range(&s,-.017f,.018f)-sq(r)*.026f)+u*r*(.208f+.196f*opening);
        tip+=polar(a+.37f+sinf(t*14+i)*.41f)*.013f;
        V col=blend(rgb(0xdf4708),rgb(0xffc33a),randf(&s))*mix(.47f,1.18f,opening);
        V dir=unit(tip-base+u*(.29f*opening));
        rod(f,base,tip,.008f,.004f,rgb(0xe25508)*.22f,col);
        V end=tip+dir*range(&s,.014f,.057f);
        rod(f,tip,end,.009f,.006f,col,col*1.55f);
        bead(f,end,.0072f,col*1.4f,.18f);
    }
    for(int i=0;i<225;i++){
        float u=t-range(&s,.44f,.77f);
        float a=range(&s,0,Tau),r=range(&s,.025f,.39f);
        V wind=v(-1.1f,range(&s,.57f,1.84f),-.93f)+polar(a)*1.19f;
        float intensity=randf(&s);if(u<0)continue;
        V p=pivot+polar(a)*r+Y*.524f+wind*u+v(-.99f,.12f*sinf(u*14+i),.3f)*sq(u);
        dot3(f,p,.0025f,rgb(0xffc558)*(1+intensity*3),curve(.5f,.17f,u));
    }
}
-(void)pad:(V)center radius:(float)radius angle:(float)angle color:(V)base{
    Film*f=&F;
    int nx=100,ny=12;
    Vertex pad[101*13];RNG s=682u+(int)(radius*2234);
    for(int x=0;x<=nx;x++){
        float a=angle+.163f+(Tau-.326f)*x/nx;
        V dir=polar(a);
        float rr=(1+.023f*sinf(6*a)+.008f*sinf(18*a)+.013f*sinf(9*a)+randf(&s)*.007f);
        float water=.015f*sinf(a*4+f->time*4+angle);
        for(int y=0;y<=ny;y++){
            float t=(float)y/ny;
            V p=center+dir*(t*radius*rr)+Y*((.013f+water)*t+.035f*pow8(t)*sat(.5f+.5f*sinf(a*13+angle)));
            float ridge=pow8(cosf((a-angle)*11));
            V c=base*(.5f+.45f*t+.17f*sinf(a*5+t*3)+.35f*ridge+.13f*randf(&s));
            c+=rgb(0x5ca5a1)*(.017f+.056f*sat(dp(dir,f->sun))+.085f*pow4(t));
            c*=.55f+.22f*fbm(7*p.x,7*p.z)+.15f*randf(&s);
            if(y==ny)c*=1.58f;
            pad[x+y*(nx+1)]=vertex(f,p,c);
        }
    }
    grid(f,pad,nx,ny,NULL);
    for(int i=0;i<97;i++){
        float a=angle+range(&s,.25f,Tau-.25f),r=range(&s,.22f,.91f);
        V p=center+polar(a)*(radius*r)+Y*.033f;
        float R=.002f+.021f*pow8(randf(&s));
        droplets[dropCount++]=q(p,R);
        
    }
}
-(void)water:(float)t{
    Film*f=&F;
    
    float orbit=mix(-.29f,.24f,t);
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        V rd=ray(f,x+.5f,y+.5f);
        float z=hi(0,-f->eye.y/lo(-.001f,rd.y));
        V p=f->eye+rd*z;
        float r=sqrtf(sq(p.x)+sq(p.z)),d=47*r-16*t;
        float n=noise(3.6f*p.x+1.2f*t,p.z*14.f+t);
        float n2=noise(1.4f*p.x+.5f*t,p.z*4.2f+t*.37f);
        float w=.49f*sinf(14*p.z+9*p.x+7*n+t*6.55f)+.22f*sinf(d)*curve(4,1,r);
        float ripple=sinf(p.z*34+p.x*6+4*n2-10*t)*.38f+.8f*(n-.5f)+w;
        float bright=sat(1.f-1.37f*fabsf(rd.x+.26f+.2f*orbit+(.5f-n2)*.3f));
        float edge=curve(.17f,.54f,-rd.y);
        V base=blend(rgb(0x0d4142),rgb(0x183539),edge);
        V c=base*(.63f+.55f*n2+.4f*ripple)+rgb(0x39887d)*sq(n2)*.31f;
        c+=rgb(0xffc973)*((.16f*pow4(bright)+.06f)*curve(.48f,.10f,-rd.y)*light);
        c+=rgb(0xffd99b)*pow8(bright)*pow8(sat(.47f+.64f*ripple))*(6*light);
        c+=rgb(0x81cbb9)*sq(sat(.69f+.81f*ripple))*.065f;
        float k=(float)f->h*.014f;
        int xx=clampf(x+k*(n-.5f)*.62f,0,f->w-1),yy=clampf(y+k*ripple,0,f->h-1);
        Q ref=f->scratch[yy*f->w+xx];
        if(ref.w<9000)c=blend(c,ref.xyz*v(.85f,.80f,.70f),.53f-.23f*edge);
        f->image[y*f->w+x]=q(c*(.35f+.65f*curve(.22f,1.4f,r)),z);
    }
    RNG s=238;
    for(int i=0;i<605;i++){
        float x=range(&s,-3.2f,3.9f),z=range(&s,-9.8f,-1.1f);
        float t0=range(&s,0,Tau),w=range(&s,.003f,.054f),a=range(&s,.01f,1.1f);
        float fade=pow4(sat(.59f+.42f*sinf(t0+t*(3+7*a))));
        V p=project(f,v(x+.11f*sinf(t*4+t0),.06f,z+t*.19f));
        float radius=w*f->f/p.z;
        float gold=curve(.46f,0,fabsf(p.x/f->w-.29f));
        V col=blend(rgb(0x9dffe5)*.31f,rgb(0xffcd85)*1.45f,gold);
        if(visible(f,p,.05f*f->h)){
            float spread=.90f*fabsf(coc(f,p.z));
            float aperture=sqrtf(radius*radius+spread*spread+.1f);
            mist[mistCount]=q(p,aperture);
            mistCol[mistCount++]=col*(fade*a*light*2.7f*sat(2*sq(radius/aperture)));
        }
    }
    [self pad:v(-1.21f,.019f,.32f) radius:1.19f angle:3.7f color:rgb(0x306b37)];
    [self pad:v(1.72f,.018f,-.11f) radius:.93f angle:1.24f color:rgb(0x237050)];
    [self pad:v(-2.3f,.017f,-1.28f) radius:.77f angle:.12f color:rgb(0x2e7348)];
    [self pad:v(2.4f,.017f,-1.83f) radius:1.25f angle:2.91f color:rgb(0x195639)];
    [self pad:v(.6f,.021f,-2.78f) radius:1.0f angle:1.64f color:rgb(0x296547)];
}
-(void)picture:(int)scene at:(float)t{
    [super picture:scene at:t];
    Film*f=&F;
    wake=curve(.02f,.96f,t);mistCount=dropCount=0;
    light=.67f+.81f*curve(.10f,.88f,t);
    pivot=v(.032f*sinf(5*t),.086f+.014f*sinf(t*9),.04f*sinf(t*5));
    float elevation=.197f+.438f*wake;
    float da=-.29f+.54f*t;
    V aimpoint=Y*mix(.80f,.395f,wake);
    V dir=polar(Pi*.5f+da)*cosf(elevation)+Y*sinf(elevation);
    V eye=aimpoint+dir*mix(4.67f,6.43f,curve(.02f,.77f,t));
    aim(f,eye,aimpoint,25.f,len(eye-(pivot+Y*.47f+dir*(.37f-.31f*wake))),.035f);
    f->sun=unit(v(-.53f,.45f+.54f*t,-.77f));
    f->bloom=.11f;f->vignette=.86f;f->gain=v(1,.99f,.96f);f->saturation=1.095f;
    Film reflected=*f;reflected.image=f->scratch;
    fill(&reflected,B);
    [self flower:&reflected at:t reflected:YES];
    [self water:t];
    [self flower:f at:t reflected:NO];
    Film source=*f;
    source.image=f->scratch;
    aim(&source,pivot+f->sun*20,pivot,13.3f,0,0);
    fill(&source,B);
    [self flower:&source at:t reflected:2];
    flutterShadow(f,&source,.0028f,.79f);
    pocketLight(f,.097f,.59f);
    memcpy(f->scratch,f->image,f->w*f->h*sizeof(Q));
    for(int g=0;g<dropCount;g++){
        V p=droplets[g].xyz;
        dew(f,p,droplets[g].w,rgb(0xffefdc)*1.05f,p.y>.16f?rgb(0xff6877):rgb(0x79c43f));
    }
 }
-(void)optical{
    for(int i=0;i<mistCount;i++)if(mist[i].w>.4f)
        shine(&F,mist[i].xyz,mist[i].w,mistCol[i],.30f);
}
@end
