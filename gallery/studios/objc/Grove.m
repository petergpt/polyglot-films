#import "Botany.h"
// 04. A crane flight into a coastal redwood grove. A light-space atlas holds
// gaps in the crowns and the nearest wood. Integrating its visibility along
// the line of sight puts the sunlight inside the mist rather than on the lens.
typedef struct {V p;float height,radius,phase,tilt;} Tree;
typedef struct {float depth,hole;} Sunpixel;
enum {Sunside=1248, TreeN=324};
@interface Redwoods : Greenhouse {
    Texture bark;
    Tree grove[TreeN];
    Sunpixel *atlas;
    V rightKey,upKey,lightDir;
    float skyShift,pressure;
}
@end

static V trunk(Tree tree,float t){
    V bend=v(sinf(tree.phase)*t,0,cosf(tree.phase)*t)*tree.tilt;
    return tree.p+bend+Y*(t*tree.height)+X*(.14f*sinf(6*t+tree.phase)*t);
}
static float terrain(float x,float z){
    return -.23f+.41f*sinf(x*.55f+z*.16f)+.14f*sinf(z*.98f)+.21f*sinf(x*2.2f)*cosf(z*1.31f)+.067f*fabsf(x);
}
static float radiusAt(Tree a,float u,float angle){
    float flutes=.072f*sinf(9*angle+a.phase)+.061f*sinf(17*angle-u*4+a.phase);
    float roots=pow4(sat(1-u*7))*(.12f+1.19f*pow4(cosf(angle*3+a.phase))+.19f*sin(8*angle));
    return a.radius*(.98f-.78f*u+.13f*cosf(u*2.8f)+flutes+roots);
}
static float lightAt(Sunpixel *atlas,float x,float y,float z){
    int i=x,j=y;
    if(i<0||j<0||i>=Sunside-1||j>=Sunside-1)return .31f;
    Sunpixel *a=atlas+i+j*Sunside;
    float wx=x-i,wy=y-j;
    float p=mix(a->hole,a[1].hole,wx);
    float h=mix(a[Sunside].hole,a[Sunside+1].hole,wx);
    return mix(p,h,wy)*(z<a->depth-.13f?.026f:1);
}
@implementation Redwoods
-(instancetype)initWidth:(int)width height:(int)height{
    self=[super initWidth:width height:height];
    RNG s=621;
    lightDir=unit(v(.29f,1.02f,-1.f));
    rightKey=unit(cross(lightDir,Y))*23;
    upKey=unit(cross(rightKey,lightDir))*23;
    bark=(Texture){847,984,calloc(847*984,sizeof(V))};
    for(int y=0;y<bark.h;y++)for(int x=0;x<bark.w;x++){
        float s=(float)x/bark.w,t=(float)y/bark.h;
        float pinch=noise(s*8,t*7)-.5f;
        float u=s+.063f*pinch+.029f*noise(21*s,17*t)+.014f*noise(81*s,t*52)+.0055f*noise(138*s,t*176);
        float ridge=fbm(u*29,t*3.3f);
        float streak=noise(u*276,t*35);
        float wood=powf(sat(.29f+ridge*1.13f-.361f*pow4(sinf(u*172))),2.01f);
        float fibre=.22f*streak+.33f*noise(u*135,7*t)+.18f*noise(u*516,t*109);
        float moss=curve(.58f,.74f,fbm(19*u,t*57)+.16f*noise(u*333,t*472));
        bark.data[x+y*bark.w]=blend(W*(wood*fibre*3.41f+.029f),v(.47f,1.32f,.74f),moss);
    }
    for(int i=0;i<TreeN;i++){
        float x=range(&s,-35,35),z=range(&s,-48,7),r=range(&s,.21f,1.09f);
        if(fabsf(x)<5.1f&&z>-16)z-=15.5f;
        if(i<11){
            static const V near[]={{-3.91f,1.43f,-1.92f},{3.66f,1.19f,-3.81f},{-5.91f,1.91f,-10.84f},{4.61f,1.24f,-11.67f},{-.90f,.94f,-14.72f},{-.84f,.42f,-23.3f},{-2.9f,.36f,-14.91f},{5.24f,.49f,-8.7f},{-2.76f,.64f,-7.38f},{-8.6f,1.1f,-17.1f},{7.54f,1.16f,-18.7f}};
            x=near[i].x;z=near[i].z;r=near[i].y;
        }
        if(i==67||i==22||i==40||i==72)x+=11.4f;
        grove[i]=(Tree){v(x,terrain(x,z)-.29f,z),range(&s,20.f,42.f)+9*r,r,randf(&s)*Tau,range(&s,.26f,2.9f)};
    }
    atlas=calloc(Sunside*Sunside,sizeof(Sunpixel));
    for(int j=0;j<Sunside;j++)for(int i=0;i<Sunside;i++){
        float u=(i-Sunside*.5f)/23,v0=(j-Sunside*.5f)/23;
        float pattern=.51f*noise(u*.21f,v0*.22f)+.25f*noise(u*.62f,v0*.55f)+.13f*noise(u*1.4f,v0*1.42f)+.11f*noise(u*4,v0*4);
        float window=curve(.41f,.569f,pattern);
        atlas[j*Sunside+i]=(Sunpixel){-8000,.011f+window*.96f};
    }
    for(int i=0;i<TreeN;i++){
        Tree a=grove[i];
        for(float t=0;t<1;t+=.009f){
            V p=trunk(a,t);
            float x=dp(rightKey,p)+Sunside*.5f,y=dp(upKey,p)+Sunside*.5f,z=dp(lightDir,p);
            float r=hi(3.8f,a.radius*(1.08f-t*.89f)*22);
            int x0=hi(0,x-r),x1=lo(Sunside-1,x+r),y0=hi(0,y-r),y1=lo(Sunside-1,y+r);
            for(int l=y0;l<=y1;l++)for(int k=x0;k<=x1;k++){
                if(sq(k-x)+sq(l-y)>r*r)continue;
                Sunpixel *m=atlas+l*Sunside+k;m->depth=hi(m->depth,z);
            }
        }
    }
    return self;
}
-(void)dealloc{free(atlas);free(bark.data);}
-(void)undergrowth:(Tree)a ordinal:(int)i time:(float)t{
    Film*f=&F;
    RNG s=4775u+i*56u;
    for(int j=0;j<12;j++){
        RNG branch=4973u*i+328929u*j+44991;
        float h=range(&s,.052f,.46f),az=range(&s,0,Tau);
        V e=trunk(a,h),dir=polar(az),side=polar(az+Pi*.5f);
        float r=radiusAt(a,h,az);
        V from=e+dir*(r*.89f),to=from+dir*range(&s,.26f,1.27f)+Y*range(&s,-.35f,.56f);
        V camera=project(f,from);
        if(camera.z<1.4f||!visible(f,camera,f->f*1.8f/camera.z))continue;
        V gold=blend(rgb(0x525f0f),rgb(0xdf790a),randf(&branch));
        V trunkcol=rgb(0x342416)*.48f;
        rod(f,from,to,.109f,.042f,trunkcol*.55f,trunkcol*1.5f);
        if(j%3!=0)continue;
        for(int l=0;l<5;l++){
            float len=range(&branch,.35f,.87f);
            V sub=to+(dir*.66f+side*bilateral(&branch)+Y*range(&branch,-.24f,.71f))*len;
            rod(f,to,sub,.046f,.014f,trunkcol,trunkcol);
            for(int k=0;k<7;k++){
                float u=.09f+.91f*k/7.f;
                V P=blend(to,sub,u);
                V U=unit(dir*.59f+side*(k%2?1.f:-1.f)+Y*(.63f+.28f*sinf(k+t*8))) ;
                V head=P+U*(.24f+.072f*pressure)+dir*.16f;
                rod(f,P,head,.014f,.007f,trunkcol,trunkcol);
                for(int v0=0;v0<12;v0++){
                    float angle=2.40f*v0;
                    V forward=unit(polar(angle+az)+Y*(.22f+.45f*sinf(6*t+angle+az)));
                    V leaf=head+polar(angle)*(.16f*randf(&branch))+Y*range(&branch,-.14f,.14f);
                    float scale=range(&branch,.056f,.13f);
                    V hue=gold*range(&branch,.51f,1.59f);
                    blade(f,leaf,leaf+forward*scale,leaf+forward*(.41f*scale)+Y*(.076f*scale),polar(angle+az+1.57f)*scale*.34f,hue*.36f,hue,hue*1.3f);
                }
            }
        }
    }
    // Hanging bead-like moss and flakes of old bark break the trunk silhouette.
    for(int j=0;j<141;j++){
        float h=range(&s,.016f,.399f),angle=range(&s,0,Tau);
        float r=radiusAt(a,h,angle);
        V n=polar(angle),p=trunk(a,h)+n*r;
        V screen=project(f,p);
        if(!visible(f,screen,.23f*f->h)||screen.z<.81f)continue;
        V tangent=polar(angle+Pi*.5f);
        RNG m=j*8182u+i*151;
        V moss=blend(rgb(0x405123),rgb(0x98b74c),randf(&m));
        for(int k=0;k<7;k++){
            V root=p+tangent*range(&m,-.084f,.084f)+Y*range(&m,-.23f,.08f);
            V mid=root+n*range(&m,.019f,.12f)-Y*.063f;
            V tip=mid-Y*range(&m,.06f,.32f)+X*(.04f*sinf(t*6+k*.132f));
            float w=range(&m,.007f,.031f);
            float lum=range(&m,.23f,.63f);
            if(j%3==0){
                rod(f,root,mid,w,w*.36f,moss*lum*.41f,moss*lum);
                rod(f,mid,tip,.37f*w,.0016f,moss*lum,moss*lum*.5f);
            }else{
                V col=rgb(0x583324)*lum;
                blade(f,root,tip,mid,tangent*w,col*.35f,col,col*1.6f);
            }
        }
    }
}

-(void)fir:(int)i at:(float)t {
    Tree a=grove[i];Film*f=&F;
    float Rxz=len((a.p+Z*3.f)*v(1,0,1));
    if(a.p.z>f->eye.z+3&&Rxz>9)return;
    int nx=Rxz<11?58:Rxz<22?22:10,ny=Rxz<15?54:24;
    Vertex wood[59*55];
    float dye=.67f+.42f*dice(i*71);
    V trunkcol=blend(rgb(0x583021),rgb(0x994f2d),dice(31+i));
    for(int j=0;j<=ny;j++){
        float h=sq((float)j/ny);
        V P=trunk(a,h);
        for(int k=0;k<=nx;k++){
            float frac=(float)k/nx;
            float ang=Tau*frac+h*.2f;
            V N=polar(ang),p=P+N*radiusAt(a,h,ang);
            float key=sat(dp(N,lightDir)+.14f);
            float shade=.39f+.51f*key+.38f*key*key;
            V col=trunkcol*shade*dye;
            float growth=curve(.28f,0,h+.08f*sinf(6*ang));
            col=blend(col,rgb(0x26411d)*(.31f+.66f*key),growth*.36f);
            wood[j*(nx+1)+k]=textured(f,p,col,frac,h);
        }
    }
    grid(f,wood,nx,ny,Rxz<26?&bark:NULL);
    RNG s=647u+i*27419u;
    int count=Rxz<15?54:Rxz<26?31:17;
    for(int g=0;g<count;g++){
        RNG b=35735*g+i*178833u;
        float h=range(&s,.32f,.985f);
        float ang=range(&s,0,Tau);
        float L=range(&s,1.39f,4.4f)*(1-.33f*h);
        V dir=polar(ang),side=polar(ang+Pi*.5f);
        V p=trunk(a,h)+dir*(a.radius*(.76f-h*.56f));
        V tip=p+dir*L+Y*(range(&s,-.26f,1.37f)+.067f*pressure*sinf(ang+t*3));
        V mid=blend(p,tip,.49f)-Y*.29f;
        float gap=len((mid-lightDir*dp(mid,lightDir)));
        if(gap<2.4f)continue;
        V proj=project(f,mid);
        if(!visible(f,proj,f->f*(L+1)/hi(1,proj.z)))continue;
        V dark=trunkcol*.32f;
        rod(f,p,mid,.08f,.057f,dark,dark*.52f);
        rod(f,mid,tip,.056f,.011f,dark*.52f,dark);
        V green=blend(rgb(0x10311d),rgb(0x376932),randf(&b));
        int branches=Rxz<21?23:11;
        for(int k=0;k<branches;k++){
            float scale=.31f+.67f*k/branches;
            V p0=blend(p,tip,scale);
            p0.y-=.289f*(1-fabsf(2*scale-1));
            V bend=side*range(&b,-.75f,.75f)*(1.3f-scale*.61f);
            V end=p0+dir*range(&b,.24f,.71f)+bend-Y*range(&b,.08f,.52f);
            V col=green*range(&b,.26f,1.25f);
            float r=range(&b,.043f,.112f);
            rod(f,p0,end,r*.67f,r*.43f,col*.31f,col);
            if(Rxz<22){
                for(int j=0;j<8;j++){
                    V o=blend(p0,end,randf(&b));
                    V q=o+side*range(&b,-.21f,.24f)+dir*.097f-Y*range(&b,.083f,.39f);
                    rod(f,o,q,r*.24f,.004f,col*.47f,col*1.13f);
                    if(Rxz<12){
                        V h0=blend(o,q,.41f);
                        V light=col*1.32f;
                        rod(f,h0,q+side*.066f,r*.12f,.001f,col,light);
                        rod(f,h0,q-side*.073f,r*.12f,.001f,col,light);
                    }
                }
            }
        }
    }
    if(Rxz<17)[self undergrowth:a ordinal:i time:t];
    if(Rxz<13)for(int j=0;j<14;j++){
        float ang=Tau*j/14;
        V n=polar(ang);
        V from=a.p+n*(a.radius*.63f)+Y*range(&s,1.6f,3.1f);
        V to=a.p+n*(a.radius*range(&s,1.9f,3.4f));
        to.y=terrain(to.x,to.z)-.05f;
        V col=trunkcol*.42f;
        enum {NS=19,NH=13};Vertex root[(NS+1)*(NH+1)];
        V side=polar(ang+Pi*.5f);
        for(int l=0;l<=NH;l++){
            float v0=(float)l/NH;
            V core=bez(from,from-Y*1.6f,to-n*.69f+Y*.15f,to,v0);
            float r=a.radius*(.31f*(1-v0)+.063f);
            V up=unit(n*(1-v0)+Y*v0);
            for(int g=0;g<=NS;g++){
                float u=(float)g/NS;
                V normal=side*cosf(Tau*u)+up*sinf(Tau*u);
                V vertexP=core+normal*(r*(1.f+.21f*sinf(57*u+v0)));
                V color=blend(col,rgb(0x34551d)*.42f,sat(dp(Y,normal)*.79f));
                color*=.83f+.52f*dp(normal,lightDir);
                root[g+l*(NS+1)]=textured(f,vertexP,color,.3f*u,.32f*v0);
            }
        }
        grid(f,root,NS,NH,&bark);
    }
}
-(void)ground:(float)t{
    Film*f=&F;
    enum {nx=85,ny=123};
    Vertex m[(nx+1)*(ny+1)];
    for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
        float x=(i-.5f*nx)*.33f,z=-j*.37f+5;
        float y=terrain(x,z);
        float n=fbm(x*2,z*2);
        V c=blend(rgb(0x201813),rgb(0x576421),curve(.23f,.92f,n));
        m[i+j*(nx+1)]=vertex(f,v(x,y,z),c*.54f);
    }
    grid(f,m,nx,ny,NULL);
    RNG s=1306;
    for(int i=0;i<810;i++){
        float x=range(&s,-11,11),z=range(&s,-16,3.1f),size=range(&s,.21f,1.13f);
        V base=v(x,terrain(x,z)-.14f,z);
        RNG b=i*69797;
        V p=project(f,base);
        if(!visible(f,p,f->f*1.7f/hi(.01f,p.z)))continue;
        V green=blend(rgb(0x264520),rgb(0x91ad38),randf(&b));
        float distance=len(base-v(0,2,1));int fronds=distance<7?9:6;
        for(int j=0;j<fronds;j++){
            float az=Tau*j/fronds+range(&b,-.43f,.43f),r=size*range(&b,.54f,1.1f);
            V u=polar(az),side=polar(az+Pi*.5f);
            V tip=base+(u+Y*range(&b,.29f,.92f))*r+X*(.18f*pressure+.07f*sinf(8*t+az))*size;
            V mid=blend(base,tip,.36f)+Y*(size*.71f);
            V col=green*range(&b,.23f,1.18f);
            if(distance<8.6f){
                int cnt=distance<4.7f?17:9;
                V old=base;
                for(int k=1;k<=cnt;k++){
                    float b0=(float)k/cnt;
                    V here=bez2(base,mid,tip,b0);
                    rod(f,old,here,size*.009f,size*.005f,col*.35f,col);
                    V wide=side*size*(.038f+.14f*sinf(Pi*b0));
                    for(int d=-1;d<=1;d+=2){
                        V edge=here+wide*(float)d+(here-old)*.77f;
                        V q=blend(here,edge,.53f)+Y*(size*.021f);
                        blade(f,here,edge,q,(here-old)*.31f,col*.34f,col,col*1.51f);
                    }
                    old=here;
                }
            }else blade(f,base,tip,mid,side*(.094f*r),col*.23f,col,col);
        }
    }
}
-(void)volume:(float)t {
    Film*f=&F;
    V key=lightDir;
    float a0=Sunside*.5f+dp(rightKey,f->eye),b0=Sunside*.5f+dp(upKey,f->eye),d0=dp(key,f->eye);
    int step=f->h>640?3:2;
    int nw=(f->w+step-1)/step+1,nh=(f->h+step-1)/step+1;
    float *volume=malloc(nw*nh*sizeof(float));
    for(int j=0;j<nh;j++)for(int i=0;i<nw;i++){
        int x=lo(f->w-1,i*step),y=lo(f->h-1,j*step);
        V rd=ray(f,x+.5f,y+.5f);
        float z=lo(f->image[y*f->w+x].w,47);
        float a=dp(rightKey,rd),b=dp(upKey,rd),d=dp(key,rd);
        float acc=0;
        const int samples=31;
        float phase=dice(1177*y+x);
        for(int k=0;k<samples;k++){
            float r=(k+phase)/samples;
            float dist=z*r*r;
            float u=a0+a*dist+skyShift,v0=b0+b*dist;
            float visibility=lightAt(atlas,u,v0,d0+d*dist);
            acc+=visibility*r*2/(1+.074f*dist+sq(dist*.045f));
        }
        volume[i+j*nw]=acc*z/samples;
    }
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        V rd=ray(f,x+.5f,y+.5f);
        Q*px=f->image+y*f->w+x;
        float z=lo(px->w,63),dist=z*len(rd);
        V p=f->eye+rd*z;
        float visibility=lightAt(atlas,a0+dp(rightKey,rd)*z+skyShift,b0+dp(upKey,rd)*z,dp(key,p));
        float haze=1.f/(1+.023f*dist+.0016f*dist*dist);
        float g=sat(dp(key,unit(rd)));
        float direct=pow4(g);
        V color=px->xyz*(v(.62f,.71f,.87f)+v(3.52f,2.91f,1.16f)*visibility);
        if(z<19&&px->x>.92f*px->y){
            float u=(p.x+p.z*.73f)*53+.77f*sinf(p.y*6.1f);
            float high=noise(u*1.81f,p.y*31)+.51f*noise((p.x-p.z)*111,p.y*62);
            float detail=noise(u+noise(p.x*9,p.y*2)*4,p.y*7.2f);
            color*=.39f+.61f*high+.51f*detail;
            color+=rgb(0x844523)*(.113f*pow4(detail)*high);
        }
        V fog=blend(rgb(0x386865),rgb(0xdcb374),sat(.15f*direct+.58f*pow8(direct)));
        if(px->w>8900)color=rgb(0xb3dcd9)*.45f+rgb(0xffda79)*sq(direct);
        color=blend(fog,color,haze);
        float *m=volume+x/step+(y/step)*nw;
        float u=(float)(x%step)/step,w=(float)(y%step)/step;
        float shaft=mix(mix(m[0],m[1],u),mix(m[nw],m[nw+1],u),w);
        color+=rgb(0xffc169)*(shaft*(.032f+.063f*direct+.19f*pow8(direct)));
        color+=rgb(0xf6c584)*(.007f/(1.022f-g))*curve(1,16,dist);
        if(px->w>8900)color+=rgb(0xffefb4)*pow8(pow8(pow8(g)))*4;
        px->xyz=color;
    }
    free(volume);
}
-(void)picture:(int)scene at:(float)t{
    [super picture:scene at:t];Film*f=&F;
    V eye=bez(v(-.79f,1.27f,3.1f),v(-.06f,1.39f,.39f),v(1.29f,3.31f,-3.96f),v(.53f,6.3f,-6.21f),t);
    V direction=v(-.082f+.39f*curve(.15f,1.f,t),.16f+1.47f*curve(.110f,1.25f,t),-.97f);
    aim(f,eye,eye+direction,62,7.2f+5.6f*t,.00052f);
    roll(f,.038f*sinf(4.13f*t));
    f->sun=lightDir;f->bloom=.225f;f->exposure=1.19f;f->vignette=1.27f;f->saturation=1.12f;
    skyShift=2.91f*sinf(6*t)+.72f*sinf(t*11);
    pressure=curve(.05f,.37f,t)-curve(.45f,.77f,t);
    fill(f,rgb(0x68a2a3));
    [self ground:t];
    for(int i=0;i<TreeN;i++)[self fir:i at:t];
    RNG s=556;
    for(int i=0;i<384;i++){
        float x=range(&s,-11.6f,5.72f),y=range(&s,1.19f,21.1f),z=range(&s,-18.3f,.41f);
        float u=range(&s,.32f,1.33f),az=range(&s,0,Tau);
        float w=range(&s,.052f,.137f);
        V p=v(x+(3.73f*t+.61f*pressure)*u+sinf(t*9+az)*.39f,y-3.4f*t*u+.56f*cosf(az+5*t),z+.61f*cosf(az+t*7));
        V proj=project(f,p);
        if(proj.z<.62f||!visible(f,proj,f->f*w*2/proj.z))continue;
        V dir=driftAxis(az+13*t*u,az,1.29f),side=turn(tangentTo(dir),dir,az+t*17);
        V col=blend(rgb(0xdd4311),rgb(0xffce24),dice(i))*1.56f;
        maple(f,p,dir,side,w,col*.93f,true);
    }
    [self volume:t];
    for(int i=0;i<2100;i++){
        float x=range(&s,-8,7),y=range(&s,.24f,14.2f),z=range(&s,-19,1.3f);
        V p=v(x+t*.69f,y+.18f*sinf(7*t+i),z);
        V s0=project(f,p);
        if(s0.z>.55f&&visible(f,s0,2)){
            float light=lightAt(atlas,Sunside*.5f+dp(rightKey,p)+skyShift,Sunside*.5f+dp(upKey,p),dp(lightDir,p));
            glint(f,p,.007f,rgb(0xffdf7f)*(.061f+3.64f*light));
        }
    }
}
@end
