#import "Studio.h"
// 02. The fruit of a dandelion. Each parachute has separately curved bristles.
// An asymmetric gust travels across the receptacle and releases the ripe seeds.
@interface Wishes : Greenhouse {
    float wind,travel;
    V flower,solar;
    V motes[920],hues[920];
    float glows[920],radii[920];
    int moteCount;
}
@end

@implementation Wishes
-(void)sunset:(float)t {
    Film*f=&F;
    solar=project(f,v(5.86f,1.86f,-9.25f));
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        float u=(x+.5f)/f->w,h=(y+.5f)/f->h;
        float r=(x+.5f-solar.x)/f->h,d=(y+.5f-solar.y)/f->h;
        float dist=sqrtf(sq(r)+sq(d));
        float cloud=fbm(6.8f*u-.19f*t,9.5f*h);
        float haze=curve(.7f,.1f,h+.061f*cloud);
        V c=blend(rgb(0x11313e),rgb(0x8a5044),haze);
        c=blend(c,rgb(0x4d3952),curve(.34f,-.19f,h)*.62f);
        c+=rgb(0xf16f1b)*(.066f/(.056f+dist*dist))*(.29f+cloud);
        c+=rgb(0xffd37e)*(.012f/(.015f+sq(dist)));
        c+=rgb(0xffda8d)*(4.2f*curve(.087f,.077f,dist));
        c*=.81f+.32f*noise(7*u+1.2f*t,26*h);
        float hill=.438f+.085f*sinf(5*u+2.4f)+.05f*noise(u*16,2)+.07f*noise(u*51,1);
        c=blend(c,blend(rgb(0x0b1720),rgb(0x372125),sat(1.2f-h))+.23f*c,curve(hill-.015f,hill+.015f,h));
        c+=v(.25f,.087f,.028f)*sq(sat(1-dist));
        c*=1-.62f*curve(.55f,1.1f,h);
        f->image[y*f->w+x]=q(c,41);
    }
    RNG s=138;
    for(int i=0;i<460;i++){
        float x=range(&s,-6.4f,6.4f),z=range(&s,-8.2f,-2.4f),height=range(&s,.52f,2.9f);
        float shift=.19f*sinf(x*3+z+t*7)+wind*range(&s,.26f,.75f)+range(&s,-.6f,.29f);
        V a=v(x,-2.92f,z),b=a+Y*height+X*shift;
        float r=range(&s,.004f,.029f);
        V c=blend(rgb(0x32202e),rgb(0x173337),randf(&s))*range(&s,.16f,1.2f);
        rod(f,a,b,r,.37f*r,c,c*1.5f);
        V top=b+v(shift*.34f,height*.115f,0);
        V head=blend(rgb(0x91714f),rgb(0xd58135),randf(&s))*(.14f+pow4(randf(&s))*.79f);
        rod(f,b,top,r*2.46f,.7f*r,head,head*1.55f);
    }
    moteCount=0;
    for(int i=0;i<807;i++){
        float x=range(&s,-5.3f,4.5f),y=range(&s,-2.33f,1.2f),z=range(&s,-8.5f,-1.9f);
        float phase=range(&s,0,Tau),gain=range(&s,1.9f,12.6f);
        V p=v(x+.2f*wind+.061f*sinf(phase+gain*t),y+.068f*sinf(t*3+phase),z);
        V spot=project(f,p);
        float r=fabsf(coc(f,spot.z))*range(&s,.24f,1.14f);
        float shine=pow4(sat(.4f+.61f*sinf(phase+t*gain)));
        float power=pow4(randf(&s))*(.11f+.74f*shine);
        if(!visible(f,spot,r)||power<.002f)continue;
        motes[moteCount]=spot;hues[moteCount]=blend(rgb(0xffb451),rgb(0xffdea3),dice(i));
        radii[moteCount]=r;
        glows[moteCount++]=power;
    }
}
-(void)seed:(int)i at:(float)t axis:(V)radial depth:(float)offset{
    Film*f=&F;
    RNG s=2234+i*121;
    float start=.27f+.41f*(.81f-.66f*radial.x-.35f*radial.y)+range(&s,-.095f,.24f);
    if(i%8==0)start+=.28f;
    if(i%15==0)start-=.12f;
    start=hi(.09f,start);
    if(randf(&s)<.32f||radial.y<-.55f)start=2;
    float dt=hi(0,t-start);
    float gust=wind*(.7f+.30f*randf(&s));
    float az=range(&s,0,Tau),rate=range(&s,8,19);
    V dir=unit(radial+X*.083f*gust+Y*.042f*sinf(t*8+az));
    V fruit=flower+radial*(.134f+offset);
    float length=range(&s,.54f,.61f);
    float skirt=range(&s,.118f,.173f);
    if(dt>0){
        float fall=range(&s,-1.4f,.35f);
        float escape=(1-expf(-dt*9.8f));
        float speed=range(&s,3.8f,7.8f);
        float altitude=range(&s,-.7f,.85f);
        float lateral=range(&s,-.7f,1.9f);
        float lift=.092f*escape+dt*altitude+sq(dt)*fall;
        V air=unit(v(.31f+.58f*sinf(az+dt*rate),1,.33f*cosf(az+dt*12)));
        V axis=unit(cross(dir,air));
        dir=turn(dir,axis,acosf(clampf(dp(dir,air),-1,1))*escape);
        fruit+=X*(dt*speed*(.32f+.75f*escape))+Y*(lift+escape*.087f*sinf(az+13*dt));
        fruit+=Z*(lateral*dt)+radial*.24f*escape;
        // The first loosening bristles resist the gust before the fruit comes free.
        fruit+=radial*(.16f*escape);
        az+=dt*11;
    }
    V root=fruit+dir*.163f;
    V crown=root+dir*length;
    V mid=blend(root,crown,.52f)+v(.046f*gust,.021f*sinf(i*4+t*11),0);
    V pc=project(f,crown);
    if(!visible(f,pc,.35f*f->h))return;
    V tangent=unit(cross(dir,fabsf(dir.z)<.95f?Z:X)),bitangent=cross(dir,tangent);
    float edge=1.f-fabsf(dp(dir,f->front));
    float flare=pow4(sat(1.05f-fabsf(pc.x-solar.x)/f->h));
    float light=.29f+.19f*edge+.19f*curve(0,.14f,dt)+1.91f*flare;
    V straw=blend(rgb(0x7b381a),rgb(0xcb8244),dice(i*1129));
    rod(f,fruit,fruit+dir*.09f,.0067f,.012f,straw*.062f,straw*.19f);
    rod(f,fruit+dir*.09f,root,.012f,.0036f,straw*.19f,straw*.45f);
    V silk=blend(rgb(0xffbd81),rgb(0xffecd3),dice(i*232))*light;
    for(int j=0;j<4;j++){
        float u=j*.25f,v0=u+.25f;
        V a=bez2(root,mid,crown,u),b=bez2(root,mid,crown,v0);
        V first=project(f,a),last=project(f,b);
        float rr=hi(.56f,.0025f*f->f/pc.z);
        V tint=blend(silk,rgb(0xffeebc),.28f);
        if(dt>0)strand(f,first,last,rr*1.5f,rr*1.51f,rgb(0x773f26)*.24f,rgb(0xdfb184)*.54f,.37f);
        strand(f,first,last,rr,rr,tint*(.56f+.59f*u),tint*(.56f+.59f*v0),.96f);
    }
    int strands=49;
    for(int j=0;j<strands;j++){
        RNG grain=45143+i*991+j*13;
        float theta=az+Tau*(j+bilateral(&grain)*.32f)/strands;
        V span=tangent*cosf(theta)+bitangent*sinf(theta);
        float radius=skirt*range(&grain,.81f,1.14f);
        float angle=range(&grain,.36f,.80f)+.125f*sinf(theta*3+t*5);
        V tip=crown+(span+dir*angle)*radius;
        tip+=v(.033f*gust,.017f*sinf(2*theta+t*rate),.013f*cosf(3*theta-t*7));
        V bend=crown+(span*.42f+dir*(angle*.85f+.24f))*radius;
        V A=project(f,crown),C=project(f,tip);
        float gain=range(&grain,.44f,2.07f)+.55f*sat(dp(span,X));
        V c0=silk*(gain*.67f),c1=silk*gain;
        float w=f->f*range(&grain,.00046f,.00097f)/pc.z;
        // A narrow tent kernel keeps the backlit, finer-than-a-pixel hairs visible.
        float width=hi(.42f,w);
        float opacity=clampf(w/.24f,.72f,1);
        for(int k=1;k<=3;k++){
            V end=k==3?C:project(f,bez2(crown,bend,tip,k/3.f));
            strand(f,A,end,width,width*.89f,c0,c1,opacity);
            A=end;c0=c1;
        }
    }
}
-(void)picture:(int)scene at:(float)t{
    [super picture:scene at:t];Film*f=&F;
    wind=.16f+.15f*sinf(9*t)+.67f*curve(.09f,.4f,t)-.57f*curve(.5f,.91f,t)+.105f*sinf(t*17);
    travel=curve(.21f,1.11f,t);
    flower=v(-.18f+.29f*wind,.11f-.063f*wind,.034f*sinf(6*t));
    V eye=v(.103f+.27f*t,.12f+.24f*t,mix(5.06f,5.83f,t));
    V target=v(.58f+.42f*travel,.081f+.386f*travel,0);
    aim(f,eye,target,29.6f,len(eye-flower)-.27f-.29f*travel,.062f);
    f->bloom=.138f;f->vignette=.96f;f->saturation=.93f;
    f->sun=unit(v(.69f,.39f,-1));
    [self sunset:t];
    lens(f);
    for(int i=0;i<f->w*f->h;i++)f->image[i].w=100.f;
    for(int i=0;i<moteCount;i++)
        shine(f,motes[i],radii[i],hues[i]*glows[i]*.68f,.37f);
    f->iris=f->h*.0037f;

    twig(f,v(-.81f,-1.84f,.11f),v(-.68f,-1.22f,.11f),flower-v(.04f+.33f*wind,.72f,0),flower,.032f,.024f,rgb(0x3a310d)*.28f,rgb(0x5f5627)*.37f,30);
    bead(f,flower,.17f,rgb(0x774c33)*.38f,.002f);
    for(int j=0;j<20;j++){
        float a=Tau*j/20;
        V p=flower+polar(a)*.09f-Y*.117f;
        V edge=polar(a)*(.17f+.025f*sinf(j*7));
        rod(f,p,p+edge-Y*.168f,.017f,.001f,rgb(0x492813)*.53f,rgb(0xad784d)*.42f);
    }
    const int n=159;
    for(int i=0;i<n;i++){
        float y=1-1.861f*(i+.5f)/n;
        float a=2.3999632f*i+.18f*sinf(1.38f*i);
        V u=polar(a)*sqrtf(1-y*y)+Y*y;
        V D=turn(u,Z,-.22f*wind+.18f);
        [self seed:i at:t axis:D depth:.014f*dice(i+122)];
    }
}
-(void)optical{
    Film*f=&F;

    RNG s=27855;
    for(int i=0;i<322;i++){
        float t=f->time;
        V p=v(range(&s,-3.4f,3.0f),range(&s,-1.33f,1.15f),range(&s,-2.5f,1.07f));
        p+=v(.94f*t+.63f*travel,.13f*sinf(t*8+i),0);
        float phase=range(&s,0,Tau);
        float a=pow4(sat(.54f+.46f*sinf(t*8+phase)));
        glint(f,p,range(&s,.001f,.007f),rgb(0xffc584)*(a*5.f));
    }
}
@end
