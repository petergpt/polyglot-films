#import "Botany.h"
// 11. A snowdrop straightens, then its flower nods on a slender pedicel.
// Snow perched along the upper side breaks loose when the neck curves.
typedef struct {
    V root,heading,across,base,stem,axis,bow;
    float azimuth,height,length,bend,incline,grow,open,scale,phase;
} THframe;

static float THground(float x,float z){
    float dry=fbm(2.1f*x+8,2.7f*z+1)-.52f;
    float fleck=noise(38*x+13,32*z+7)-.5f;
    return .035f+.21f*dry+.015f*fleck+.088f*sq(z*.54f)+.032f*sinf(x*3.71f-z*3);
}
static V THstem(THframe a,float u){
    return a.root+a.stem*a.height*u+a.heading*a.scale*(.144f*u*(u-1));
}
static V THneck(THframe a,float u){
    float r=a.length/a.bend;
    float v=a.incline,b=v+a.bend*u;
    return a.base+r*(Y*(sinf(b)-sinf(v))+a.heading*(cosf(v)-cosf(b)));
}
static THframe THplant(float t,V root,float scale,float az,float phase){
    float g=curve(-.157f,.839f,t+phase);
    float bend=curve(.196f,.699f,t+phase);
    float open=curve(.49f,.967f,t+phase);
    float rock=.13f*sinf(30*t+phase*11.f)*bump(.731f,.45f,t+phase);
    float sway=.048f*sinf(t*11+phase*3)-.081f*cosf(7*t-1.1f*az);
    float inc=.103f+sway;
    V H=polar(az+.146f*sinf(t*7.41f+phase*8));
    THframe a={.root=root,.heading=H,.across=cross(Y,H),.incline=inc,.grow=g,.open=open,.phase=phase,.scale=scale,.azimuth=az};
    a.height=scale*(.177f+.688f*g);
    a.length=scale*(.13f+.253f*g);
    a.bend=.22f+bend*(2.7f+.12f*sinf(12*t+az))+rock;
    a.stem=Y*cosf(inc)+H*sinf(inc);
    a.base=THstem(a,1);
    a.axis=Y*cosf(inc+a.bend)+H*sinf(inc+a.bend);
    a.bow=unit(cross(a.across,a.axis));
    return a;
}
static V THorigin(THframe a){return THneck(a,1)+a.axis*(.075f*a.scale);}
static V THbladePoint(THframe a,int index,float u,float k){
    int row=index>=3;
    float size=a.scale*(.72f+.28f*a.grow);
    float ang=index*2.094395f+1.047198f*row+.41f;
    V D=cosf(ang)*a.bow+sinf(ang)*a.across;
    V S=-sinf(ang)*a.bow+cosf(ang)*a.across;
    float open=a.open;
    float w=size*(row?.039f:.072f)*powf(sat(sinf(Pi*powf(u,1.29f))),row?.31f:.58f);
    float r=size*(row?.021f+.009f*u+.013f*open*u:.016f+.028f*sinf(2.9f*u)+.167f*open*u+.044f*open*u*u);
    float len=size*(row?.152f:.274f-.047f*open);
    float notch=row?.019f*pow8(u)*bump(0,.69f,k)*a.scale:0;
    float crease=w*.042f*sinf(5*Pi*k+u)*sq(sinf(u*Pi));
    return THorigin(a)+D*(r-.43f*w*sq(k)+crease)+a.axis*(len*u-notch)+S*w*k;
}
static void THbell(Film*f,THframe a,float heat,bool close){
    V origin=THorigin(a);
    V stem=THneck(a,1);
    V green=blend(rgb(0x56864c),rgb(0x82b428),heat);
    V gold=rgb(0xf7be47);
    float scale=a.scale;
    stalk(f,stem,origin,.017f*scale,.021f*scale,green*.51f,green*.78f,11);
    bead(f,blend(stem,origin,.54f),.035f*scale,green,.18f);
    if(close){
        for(int j=0;j<6;j++){
            float angle=Tau*j/6;
            V p=origin+a.axis*.118f*scale+(a.bow*cosf(angle)+a.across*sinf(angle))*.013f*scale;
            rod(f,origin,p,.0021f*scale,.0033f*scale,green,gold);
            stalk(f,p,p+a.axis*.037f*scale,.006f*scale,.0046f*scale,gold,gold*.58f,7);
        }
    }
    int nx=close?26:5,ny=close?32:8;
    V P[(nx+1)*(ny+1)];Vertex M[(nx+1)*(ny+1)];
    for(int i=0;i<6;i++){
        bool inner=i>=3;
        for(int y=0;y<=ny;y++)for(int x=0;x<=nx;x++)
            P[x+y*(nx+1)]=THbladePoint(a,i,(float)y/ny,2.f*x/nx-1);
        for(int y=0;y<=ny;y++)for(int x=0;x<=nx;x++){
            int j=x+y*(nx+1);
            float u=(float)y/ny,k=2.f*x/nx-1;
            V p=P[j],n=meshNormal(P,nx,ny,x,y);
            V eye=unit(f->eye-p);
            float rim=pow4(1-fabsf(dp(n,eye))),trans=fabsf(dp(f->sun,n));
            float fold=.38f+.51f*curve(-.87f,.85f,k)+.17f*u;
            float ribs=.079f*sinf(16.f*k+.3f*u)*sq(sinf(Pi*u));
            float warmth=heat*(.49f+.51f*trans)*(.72f+.38f*u);
            V c=blend(rgb(0xbedafa),rgb(0xfff8c9)*1.52f,warmth);
            c*=.47f+.63f*fold+.19f*trans+ribs;
            c+=rgb(0xfff5d6)*(.27f+.9f*heat)*rim;
            if(inner){
                float band=bump(.742f+.12f*fabsf(k),.14f,u);
                c=blend(c,green,.88f*band);
                c*=.51f+.25f*u;
            }
            c=blend(green*.44f,c,curve(-.18f,.25f,u));
            if(close&&(x==0||x==nx))c+=rgb(0xffeccd)*(.47f+.38f*heat);
            M[j]=vertex(f,p,c);
        }
        grid(f,M,nx,ny,NULL);
    }
}
static void THleaf(Film*f,THframe a,float az,float size,float slant,float heat,bool close){
    V D=polar(az),S=cross(D,Y);
    float length=a.scale*size*(.52f+.48f*a.grow);
    int nx=close?24:3,ny=close?15:6;
    Vertex M[(nx+1)*(ny+1)];
    for(int y=0;y<=ny;y++){
        float u=(float)y/ny;
        float bend=slant*(.3f+.64f*u)+.088f*sinf(f->time*13+az+3*u);
        float r=length*(.076f+.025f*sinf(Pi*u))*sqrtf(sat(1-pow8(u)));
        V mid=a.root+D*(.031f+length*u*sinf(bend))+Y*(length*u*cosf(bend));
        V n=D*cosf(bend)-Y*sinf(bend);
        V span=turn(S,unit(mid-a.root),.47f*u);
        float sun=heat*curve(.13f,.77f,u)*fabsf(dp(f->sun,n));
        for(int i=0;i<=nx;i++){
            float k=2.f*i/nx-1;
            V p=mid+span*r*k+n*r*(.44f*k*k+.13f*fabsf(k));
            V c=blend(rgb(0x1e5261),rgb(0x84b430),sun);
            c*=.45f+.87f*u+.23f*k-.21f*bump(0,.36f,k)+.12f*sinf(k*27);
            if(i==0||i==nx)c+=blend(rgb(0x62939d),rgb(0xcfed59),heat)*(.43f+.39f*sun);
            M[i+y*(nx+1)]=vertex(f,p,c);
        }
    }
    grid(f,M,nx,ny,NULL);
}
static void THshoot(Film*f,THframe a,float heat,bool close){
    float sc=a.scale;
    V green=blend(rgb(0x2a6751),rgb(0x66932f),heat);
    V p=a.root;
    for(int j=1;j<=14;j++){
        V end=THstem(a,j/14.f);
        stalk(f,p,end,.018f*sc,.018f*sc,green*.91f,green,close?14:6);
        p=end;
    }
    for(int j=1;j<=21;j++){
        V end=THneck(a,j/21.f);
        stalk(f,p,end,.0092f*sc,.0089f*sc,green*1.12f,green*1.18f,close?14:5);
        p=end;
    }
    V root=THstem(a,.85f);
    broadLeaf(f,root,Y*(.242f*sc)+a.heading*(sc*.17f),a.across*(sc*.025f),Y*.129f*sc,green*1.15f,10,.21f);
    broadLeaf(f,root,Y*(.241f*sc)+a.heading*(sc*.048f),a.across*(sc*.018f),-a.heading*.061f*sc,green*.99f,7,.19f);
    THleaf(f,a,.37f+a.phase,.711f,.72f,heat,close);
    THleaf(f,a,2.94f+a.phase,.827f,.44f,heat,close);
    THleaf(f,a,1.6f+a.phase,.492f,.92f,heat,close);
    THbell(f,a,heat,close);
}

@interface Thaw : Greenhouse {
    THframe stage[4];
    float sun;
    V golden;
}
@end
@implementation Thaw
-(void)morning:(float)t{
    Film*f=&F;
    V sunPos=project(f,golden);
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        float u=(x-sunPos.x)/f->h,d=(y-sunPos.y)/f->h;
        float r2=u*u+d*d;
        float n=noise(22.f*x/f->w+t,8.f*y/f->h);
        V c=blend(rgb(0x27405c),rgb(0xaccfe0),.28f+n*.49f);
        c+=rgb(0xff8353)*sun*(.28f+1.65f/(1+9*r2));
        c+=rgb(0xffdb93)*(sun+.09f)*(3.1f/(1+58*r2)+9*curve(.017f,.011f,r2));
        f->image[y*f->w+x]=q(c,41);
    }
    RNG s=1142;
    for(int j=0;j<176;j++){
        float x=range(&s,-19,19),z=range(&s,-23,-3),r=range(&s,.022f,.61f);
        V base=v(x,-.43f,z),apex=base+v(range(&s,-1,2),8,0);
        V b=project(f,base);
        float edge=1/(1+18*sq((b.x-sunPos.x)/f->h));
        V tree=blend(rgb(0x20384f),rgb(0x987659),.62f*sun)*range(&s,.08f,.78f);
        tree+=rgb(0xff8860)*edge*(sun*.83f+.041f);
        rod(f,base,apex,r,.45f*r,tree,tree*1.21f);
        for(int k=0;k<14;k++){
            V p=blend(base,apex,range(&s,.06f,.61f));
            V branch=p+v(bilateral(&s)*1.6f,range(&s,.43f,1.78f),bilateral(&s));
            rod(f,p,branch,r*.129f,r*.035f,tree,tree*1.39f);
            rod(f,p+Y*r*.092f,branch+Y*r*.048f,r*.063f,r*.013f,tree+rgb(0x93aacc),tree+rgb(0x94b7bf));
        }
    }
    RNG s2=81293;
    for(int i=0;i<141;i++){
        V p=v(range(&s2,-3.7f,3.7f),range(&s2,-.053f,.291f),range(&s2,-4.4f,-1.f));
        float sc=range(&s2,.27f,.85f);
        THframe a=THplant(t,p,sc,range(&s2,0,Tau),range(&s2,.19f,2.2f));
        THshoot(f,a,sun*.57f,false);
    }
    // Expose the distant grove separately, preserving edge sharpness on the ivory flowers.
    float iris=f->iris;f->iris=f->h*.067f;
    lens(f);f->iris=iris;
    for(int i=0;i<f->w*f->h;i++)f->image[i].w=41;
}
-(void)snowfield:(float)t{
    Film*f=&F;
    int nx=308,ny=217;
    V P[2*(nx+1)];Vertex M[2*(nx+1)];
    for(int j=0;j<=ny;j++){
        float z=-2.65f+j*(5.28f/ny);
        for(int i=0;i<=nx;i++){
            float x=-2.9f+i*(5.78f/nx);
            float h=THground(x,z);
            float well=0;
            for(int k=0;k<4;k++){
                V p=stage[k].root;
                float r2=sq(p.x-x)+sq(p.z-z);
                well+=.078f*sq(sat(1-31*r2));
            }
            V p=v(x,h-well,z);P[i+nx+1]=p;
            V n=j&&i?unit(cross(p-P[i],p-P[i+nx])):Y;
            float shade=.46f+.53f*dp(n,f->sun);
            float lit=1;
            for(int k=0;k<4;k++){
                V base=stage[k].root,delta=p-base;
                float along=-dp(delta,f->sun);
                float r=hi(.011f,.032f+.19f*along);
                float dist=len((delta+f->sun*along)*v(1,0,1));
                lit*=1-.69f*curve(1.41f,.43f,along)*curve(-.02f,.05f,along)*curve(r,.011f,dist);
            }
            float fleck=dice(i+379*j);
            V c=rgb(0x93b6df)*(.35f+.41f*n.y+.28f*fleck);
            c+=rgb(0xffcc98)*sun*lit*(.14f+shade*1.46f+.26f*fleck);
            c*=1-6*well;
            M[i+nx+1]=vertex(f,p,c);
        }
        if(j)grid(f,M,nx,1,NULL);
        memcpy(P,P+nx+1,(nx+1)*sizeof(V));memcpy(M,M+nx+1,(nx+1)*sizeof(Vertex));
    }
    RNG s=6732;
    for(int i=0;i<26039;i++){
        float x=range(&s,-2,2),z=range(&s,-1.8f,1.62f);
        V p=v(x,THground(x,z)+range(&s,-.003f,.005f),z);
        float r=range(&s,.0012f,.0083f);
        float lum=range(&s,.56f,1.4f);
        float twinkle=pow8(sat(cosf(t*12+range(&s,0,Tau))))*pow8(randf(&s));
        V c=blend(rgb(0xb5dcff),rgb(0xffebd8),sun*.66f);
        dot3(f,p,r,c*(lum+twinkle*6),.71f);
    }
}
-(void)powder:(float)t index:(int)j{
    Film*f=&F;
    THframe plant=stage[j];
    RNG s=2131+j*83;
    for(int i=0;i<940;i++){
        float drop=range(&s,.245f,.567f)-plant.phase;
        float q=hi(t-drop,0);
        THframe a=THplant(t-q,plant.root,plant.scale,plant.azimuth,plant.phase);
        V from;
        float u=randf(&s),k=bilateral(&s);
        if(i%4==0)from=THneck(a,.23f+.73f*u)+Y*.009f*a.scale;
        else from=THbladePoint(a,1+i%2,u,k)+Y*.007f*a.scale;
        from+=v(bilateral(&s),randf(&s),bilateral(&s))*(.017f*a.scale);
        float r=range(&s,.0009f,.0067f);
        V v0=v(bilateral(&s),range(&s,.16f,1.55f),bilateral(&s))+a.heading*.87f;
        V p=from+v0*q-Y*(17*q*q);
        V c=blend(rgb(0xabdcff),rgb(0xfff4d3),.71f*sun)*range(&s,.84f,1.96f);
        if(p.y<0)continue;
        dot3(f,p,r*a.scale,c,.93f);
    }
}
-(void)picture:(int)scene at:(float)t{
    [super picture:scene at:t];Film*f=&F;
    float g=curve(.017f,.81f,t);
    sun=curve(.11f,.81f,t);
    V p0=v(.019f,-.039f,.042f),p1=v(-.63f,-.06f,-.45f),p2=v(1.224f,-.05f,-.57f),p3=v(-.986f,-.049f,.486f);
    float a0=.267f,a1=2.788f,a2=2.226f,a3=.388f;
    stage[0]=THplant(t,p0,1.095f,a0,0);
    stage[1]=THplant(t,p1,.918f,a1,.39f);
    stage[2]=THplant(t,p2,.79f,a2,.13f);
    stage[3]=THplant(t,p3,.612f,a3,.524f);
    float peak=bump(.324f,.436f,t);
    V look=v(.025f+.112f*t,.367f+.194f*g+.23f*peak,.061f);
    V eye=v(.464f-.757f*t,.389f-.071f*g,3.117f-.32f*sinf(Pi*t));
    aim(f,eye,look,21.41f+6.3f*g+5.23f*peak,len(eye-look)-.049f,.044f);
    roll(f,.023f*sinf(t*5));
    golden=v(-2.71f,1.73f+2.68f*t,-14.4f);
    f->sun=unit(golden);
    f->bloom=.094f+.043f*sun;
    f->vignette=.76f;
    f->exposure=.78f+.15f*sun;
    f->saturation=1.09f;
    [self morning:t];
    [self snowfield:t];
    for(int j=0;j<4;j++){
        THshoot(f,stage[j],sun,true);
        [self powder:t index:j];
    }
    pocketLight(f,.081f,.97f);
}
-(void)optical{
    Film*f=&F;
    float t=f->time;
    RNG s=815;
    for(int i=0;i<1320;i++){
        float z=range(&s,-2.44f,2.3f);
        float x=range(&s,-2.83f,2.83f)+.427f*t+.17f*sinf(t*6+i);
        float y=2.11f*fract(randf(&s)-t*range(&s,.53f,1.33f));
        V p=v(x,y,z);
        float r=range(&s,.0014f,.0071f);
        V c=blend(rgb(0xc2e8ff),rgb(0xfff4cc),sun)*range(&s,.91f,2.13f);
        if(y<THground(x,z))continue;
        V proj=project(f,p);
        float screenR=r*f->f/proj.z;
        float circle=sqrtf(sq(screenR)+sq(coc(f,proj.z))*.44f);
        shine(f,proj,circle,c*sq(screenR/circle),.33f);
    }
    V pos=project(f,golden);pos.z=.001f;
    float rad=.49f*f->h;
    shine(f,pos,rad,rgb(0xffb470)*sun*.128f,1.01f);
    s=3416;
    for(int i=0;i<1792;i++){
        float x=range(&s,-3.3f,3.3f),z=range(&s,-4.4f,1.8f);
        V p=v(x,THground(x,z)+range(&s,.011f,.096f),z);
        float r=range(&s,.0011f,.0067f);
        float twinkle=pow8(sat(cosf(f->time*17+range(&s,0,Tau))));
        glint(f,p,r,blend(rgb(0xb1d7ff),rgb(0xffedae),sun)*twinkle*16);
    }
}
@end
