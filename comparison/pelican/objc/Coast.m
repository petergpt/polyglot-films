static Lens camera(float t,int w,int h){
    float gust=pulse(2.72f,3.62f,4.02f,5.23f,t);
    float yaw=(.53f-.507f*step(-.42f,2.88f,t)+.047f*gust-.051f*step(3.1f,5.8f,t));
    float dist=9.33f+.43f*step(0,3,t)+.95f*gust;
    float tilt=.10f-.065f*step(0,2.97f,t)+.045f*gust;
    V target=v(.057f+.065f*step(0,2.5,t)-.13f*gust,2.23f+.175f*gust+.045f*step(4.12f,5.06f,t),0);
    float height=5.23f+.18f*step(2.6f,0,t)+.60f*gust;
    V f=ry(v(0,-S(tilt),-C(tilt)),yaw),r=ry(X,yaw),u=cross(r,f);
    Lens l={target-f*dist,r,u,f,h*dist/height,w*.5f-.5f,h*.5f-.5f};return l;
}
// The Apricot Coast is laid out in world space. A shaded strip of
// limestone, a harbour in the middle distance and two tiers of headland.
static const float wallFront=-2.27f,wallBack=-2.925f,capHeight=.481f,tide=-.345f;
typedef struct {float az,glint,halo,distance,high[3],depth[3],world[3],rim[3];} Column;
static inline V sky(float x,float y,float sunX,float t,float halo){
    V c=mix(v(255,161,104),v(254,209,154),step(-.039f,.061f,y));
    c=mix(c,v(82,178,188),step(.015f,.194f,y));
    c=mix(c,v(31,102,154),step(.126f,.301f,y));
    float d2=sq(sunX)+sq(y-.083f);
    float bloom=1.f/(1+36*d2),fire=1.f/(1+285*d2);
    c=mix(c,v(255,186,94),.73f*bloom);
    float cloud=0;
    if(y>.001f&&y<.35f){
        float u=x*7.35f+.039f*t;
        float layers=noise2(u,34*y-16)+.44f*noise2(u*2.5f+11,71*y);
        float thin=step(.808f,1.18f,layers);
        float band=step(.013f,.058f,y)*step(.207f,.048f,y);
        float streaks=step(.745f,.938f,noise2(x*12+.018f*t,183*y+19));
        cloud=thin*.63f+streaks*.35f*band;
        V lit=mix(v(246,165,141),v(255,239,200),.86f*step(.85f,1.22f,layers));
        lit=mix(lit,v(255,224,165),bloom);
        c=mix(c,lit,cloud*step(.276f,.129f,y)*.85f);
    }
    c+=v(97,77,37)*fire+v(48,28,13)*halo*step(.19f,.013f,y);
    c=mix(c,v(330,288,209),step(.00095f,.000875f,d2));
    c+=v(4,15,29)*(1.f/(1+2100*d2));
    return c;
}
static inline float coastHeight(float x,int k){
    if(k==0){ // A rocky outcrop.
        float d=A(x+2.23f);
        return -.69f+(.184f*noise(1.89f*x)+.53f*noise(x*.74f)+.49f*noise(.361f*x)+.065f*noise(6*x)+1.68f)*step(9.23f,4.1f,d)+.38f*step(9.8f,0,d)+.23f*step(8.8f,2,d)*noise(17*x);
    }
    if(k==1){ // A long curved cape with steep drops.
        float island=MX(step(-31,-57,x),step(74,91,x));
        return -.72f+island*(2.77f+4.9f*noise(x*.047f)+1.53f*noise(.145f*x)+.65f*noise(x*.304f)+.252f*noise(1.82f*x));
    }
    return -4.3f+9.4f*noise(.016f*x+8.21f)+3.77f*noise(.034f*x)+2.31f*noise(.083f*x)+.82f*noise(.26f*x);
}
static inline Column horizon(float t,Lens cam,float x){
    V dir=ray(cam,x,cam.cy);
    float az=atan2f(dir.x,-dir.z);
    float sx=az-.348f;
    Column c={.az=az,.glint=1.f/(1.f+149*sq(sx)),.halo=1.f/(1.f+37*sq(sx)),.distance=1.f/(-dir.z)};
    F(i,3){
        float z=(float[]){-36,-63,-205}[i];
        float depth=(cam.p.z-z)*c.distance;
        float world=travel(t)+cam.p.x+dir.x*depth;
        c.world[i]=world;
        c.high[i]=(coastHeight(world,i)-cam.p.y)/depth;
        c.depth[i]=depth;
        c.rim[i]=(tide-cam.p.y)/depth;
    }
    return c;
}
static inline V cliff(Column *c,int i,float elev){
    float x=c->world[i],y=(elev-c->rim[i])*(c->depth[i]);
    float high=(c->high[i]-c->rim[i])*c->depth[i],t=y/high;
    float slices=.54f*noise2(.71f*x-.4f*y,.81f*y)+.30f*noise(x*2.1f-y*.97f)+.17f*noise2(x*3.27f+y*.79f,y*5.73f);
    float sun=step(.48f,.82f,slices);
    V shade;
    if(i==2){
        shade=mix(v(135,144,155),v(255,196,157),sun*.38f);
        shade=mix(shade,v(250,188,143),.49f+.39f*c->halo);
    }else if(i==1){
        shade=mix(rgb(0x51678a),rgb(0xd59a82),sun*.34f);
        shade=mix(shade,v(243,170,140),.27f+.55f*c->halo);
        shade=mix(shade,v(91,107,128),step(.74f,.99f,t)*.33f);
    }else{
        float ledge=step(.71f,.79f,t+noise(x*.45f)*.157f);
        shade=mix(rgb(0x354961),rgb(0xd08363),sun*.69f);
        V olive=mix(rgb(0x24454b),rgb(0x968242),sun*.94f);
        shade=mix(shade,olive,ledge);
        shade=mix(shade,v(255,172,109),.14f+.38f*c->halo);
    }
    return mix(shade,v(255,209,160),step(1.41f,-.39f,y)*.34f);
}
static inline V ocean(Column *c,float az,float x,float z,float distance,float t){
    float u=x+.39f*z;
    float rip=noise2(.94f*u-.47f*t,2.71f*z+.93f*t);
    float small=lin(noise2(3.11f*u-1.29f*t,9.51f*z+2.8f*t),.51f,step(14,51,distance));
    float swell=noise2(.335f*x+t*.08f,1.316f*z+1.17f*t);
    float foam=.31f*small+.52f*rip+.38f*swell;
    float sun=1/(1+sq(az-.348f)*51);
    float haze=step(14,133,distance);
    V col=mix(rgb(0x124c70),rgb(0x29acb9),step(.25f,.96f,foam));
    col=mix(col,rgb(0x6590a8),.59f*step(7,36,distance));
    col=mix(col,v(255,193,142),sun*.831f);
    col=mix(col,v(193,195,187),haze*.65f);
    float spec=step(.784f,.965f,foam);
    col+=v(53,78,74)*spec;
    if(distance>c->depth[0]*.55f&&distance<c->depth[0]&&c->high[0]>c->rim[0]){
        float d=c->depth[0]-distance;
        col=mix(col,v(22,58,71),step(9.f+9*foam,1.3f,d)*.56f*step(0,.035f,c->high[0]-c->rim[0]));
        col=mix(col,v(218,237,216),step(2.15f,.02f,d)*step(.39f,.77f,foam)*step(0,.017f,c->high[0]-c->rim[0]));
    }
    float da=A(az-.348f);
    float sparkle=step(.307f+1.82f*da,.848f+2.4f*da,foam);
    col+=v(235,198,127)*sparkle+v(112,70,23)*c->glint*.62f;
    col+=v(119,99,71)*step(.881f,.985f,small)*step(.5f,.78f,swell);
    return col;
}
static inline V masonry(V p,float t,float across,BOOL upper,BOOL vertical){
    float x=p.x+t;
    float y=vertical?p.y:p.z;
    float row=vertical?(capHeight-y)*5.1f:(y-wallFront)*1.707f;
    if(upper)row=.351f;
    float k=floorf(row),sy=frac(row);
    float course=x*(vertical||upper?.84f:.647f)+k*.5f;
    float brick=floorf(course),sx=frac(course),jitter=h((u32)(int)brick+(int)k*143543);
    float nx=noise2(.861f*x,5.27f*y),fine=noise2(6.33f*x,29.6f*y);
    float grain=.58f*nx+.24f*jitter+.18f*fine;
    V color;
    if(vertical){
        color=mix(rgb(0x695968),rgb(0xc19784),grain);
        if(p.y>.31f)color=mix(rgb(0x75565b),rgb(0xd5a689),grain);
        color*=.74f+.26f*step(-.05f,.19f,p.y);
    }else if(upper){
        color=mix(rgb(0xe89552),rgb(0xffe3a5),grain+.22f);
        color+=v(46,35,22)*step(.061f,0,wallFront-p.z);
    }else{
        color=mix(rgb(0xd29a72),rgb(0xffdb98),grain);
        color+=v(41,35,23)*peak(p.x-.455f*(p.z+2.11f),1.45f);
    }
    float seam=(1-step(.007f,.060f,MN(sx,1-sx)))*.163f;
    if(!upper)seam+=.29f*(1-step(.002f,.021f,MN(sy,1-sy)));
    color*=1-seam;
    color+=v(29,23,18)*(peak(sx-.032f,.023f)+(upper?0:peak(sy-.033f,.012f)));
    return color;
}
#import "Harbour.m"
#import "Spindrift.m"
@interface Coast : NSObject
-(void)paint:(Buffer)buf lens:(Lens)cam time:(float)t depth:(float *)sm geometry:(Sculpture *)sc;
@end
@implementation Coast
-(void)paint:(Buffer)buf lens:(Lens)cam time:(float)t depth:(float *)sm geometry:(Sculpture *)sc{
    Column *cols=malloc(sizeof(Column)*buf.w);
    F(x,buf.w)cols[x]=horizon(t,cam,x);
    float dx=travel(t);
    F(y,buf.h){
        V left=ray(cam,0,y),stride=cam.r/cam.d;
        float vY=left.y;
        float roadDepth=vY<-.0001f?-cam.p.y/vY:1e6f;
        float capDepth=vY<-.0001f?(capHeight-cam.p.y)/vY:1e6f;
        float waterDepth=vY<-.0001f?(tide-cam.p.y)/vY:1e6f;
        Pixel *row=buf.pix+y*buf.w;
        F(x,buf.w){
            if(row[x].z<49)continue;
            V d=left+stride*(float)x;
            Column *h=cols+x;
            V color;
            if(cam.p.z+d.z*roadDepth>=wallFront){
                row[x].z=roadDepth;V pt=cam.p+d*roadDepth;
                color=masonry(pt,dx,0,NO,NO);
                float cast=softShadow(sm,pt,8.7f);
                float wall=step(-.947f,-1.30f,pt.z);
                float shade=MX(wall,cast);
                color=mix(color,color*v(.449,.548,.731)+v(8,11,23),shade);
                float contact=0;
                for(int e=-1;e<=1;e+=2){
                    float x=pt.x-e*1.52f;
                    contact+=peak(x,.374f)*peak(pt.z,.139f)*.55f+peak(x,.566f)*peak(pt.z,.51f)*.19f;
                }
                color*=1.f-contact;
            }else if(cam.p.z+d.z*capDepth>=wallFront){
                row[x].z=(wallFront-cam.p.z)/d.z;V pt=cam.p+d*row[x].z;
                color=masonry(pt,dx,0,NO,YES);
                color+=v(95,72,29)*step(capHeight-.029f,capHeight,pt.y);
            }else if(cam.p.z+d.z*capDepth>=wallBack){
                row[x].z=capDepth;V pt=cam.p+d*capDepth;
                color=masonry(pt,dx,0,YES,NO);
            }else{
                int layer=-1;
                F(j,3)if(vY<=h->high[j]&&vY>h->rim[j]){layer=j;break;}
                if(layer>=0){color=cliff(h,layer,vY);row[x].z=h->depth[layer];}
                else if(vY>-.0001f)color=sky(h->az,vY,h->az-.348f,t,h->halo);
                else{
                    row[x].z=waterDepth;V pt=cam.p+d*waterDepth;
                    color=ocean(h,h->az,pt.x+dx,pt.z,waterDepth,t);
                }
            }
            row[x].pix=pack(color);
        }
    }
    free(cols);harbour(buf,cam,t,sc);surf(buf,cam,t,sc);
}
@end
