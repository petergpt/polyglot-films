#import "Botany.h"
// 07. A lakeside orchard in the morning. A moving layer of cherry blossom
// clears to reveal a mountain, a tide of pink trees, a five-storey temple.
static V ORrose(RNG*s){
    return blend(rgb(0xea5b89),rgb(0xffede4),.31f+.69f*randf(s));
}
static void ORpanel(Film*f,V a,V b,V c,V d,V bottom,V top){
    quad(f,vertex(f,a,bottom),vertex(f,b,bottom),vertex(f,c,top),vertex(f,d,top));
}
static void ORtile(Film*f,V base,V n,V along,float r,float h,float eave){
    V dark=rgb(0x180e20),gold=rgb(0xffbb4a),lacquer=rgb(0xac3517);
    V center=base+Y*h;
    enum {nx=80,ny=11};Vertex roof[(nx+1)*(ny+1)];
    for(int i=0;i<=nx;i++)for(int j=0;j<=ny;j++){
        float a=(float)i/nx*2-1,t=(float)j/ny;
        float edge=r*(1.51f-.81f*t);
        V P=center+n*edge+along*(a*edge)+Y*(sq(t)*eave+.37f*pow4(a)*(1-t)+.038f*(i%2));
        float light=sat(dp(n,f->sun))+.15f;
        V col=blend(rgb(0x19192d),rgb(0x645764),sq(t)*.49f+light*.54f);
        if(i%2)col*=.75f;
        if(j==0)col=gold*(.52f+.48f*light);
        roof[i+j*(nx+1)]=vertex(f,P,col);
    }
    grid(f,roof,nx,ny,NULL);
    for(int i=0;i<=nx;i+=2){
        float a=(float)i/nx*2-1;
        V p=center+n*r*1.50f+along*r*(a*1.50f)+Y*.37f*pow4(a);
        V beam=center+n*r*.74f+along*r*(a*.74f)-Y*.35f;
        rod(f,beam,p,.051f,.029f,dark,lacquer*.56f);
        dot3(f,p,.044f,i%6==0?gold:dark,1);
        if(i==0||i==nx){
            V end=p+unit(p-center)*.18f+Y*.14f;
            rod(f,p,end,.064f,.027f,dark,gold);
            bead(f,p-Y*.22f,.061f,gold,.24f);
            line(f,p,p-Y*.22f,.021f,gold*.56f);
        }
    }
}
static V ORshoot(float a,float t){
    V c=bez(v(-4.25f,4.61f,2.61f),v(-3.4f,4.86f,2.84f),v(-1.68f,3.81f,2.22f),v(-.014f,4.051f,2.36f),a);
    float gust=bump(.43f,.33f,t);
    c.y+=.047f*sinf(4*a+t*8.7f)-.088f*sinf(t*13+a)*gust;
    c.x+=.093f*gust*a;
    c.y+=.159f*curve(.37f,.84f,t);
    return c;
}
static void ORpetal(Film*f,V root,V a,V side,V n,float r,V color,bool macro){
    V pink=rgb(0xe74778)*.71f;
    if(!macro){
        V tip=root+(a+n*.44f)*r;
        blade(f,root,tip,blend(root,tip,.56f)-n*.047f*r,side*(.47f*r),pink,color,color);
        return;
    }
    enum {nx=6,ny=6};Vertex P[(nx+1)*(ny+1)];
    float val=sat(dp(n,f->sun));
    for(int i=0;i<=nx;i++)for(int j=0;j<=ny;j++){
        float u=(float)i/nx*2-1,h=(float)j/ny;
        float w=.55f*powf(sat(sinf(Pi*powf(h,1.57f))),.56f)+.25f*curve(.86f,1,h);
        float s=h-.079f*pow4(1-fabsf(u))*pow8(h);
        V p=root+(a*s+side*(u*w)+n*(.51f*sq(h)+.084f*sq(u)*w))*r;
        V c=blend(pink,color,curve(.046f,.76f,h));
        c*=.67f+.25f*val+.11f*sq(u)+.22f*h;
        if(i%2==0)c*=1.08f;
        P[i+j*(nx+1)]=vertex(f,p,c);
    }
    grid(f,P,nx,ny,NULL);
}
static void ORflower(Film*f,V core,V normal,float r,RNG seed,bool high){
    V dir=tangentTo(normal),side=cross(dir,normal);
    float turn=randf(&seed)*Tau;
    V base=ORrose(&seed);
    for(int j=0;j<5;j++){
        float angle=turn+Tau*j/5;
        V s=dir*cosf(angle)+side*sinf(angle);
        V c=blend(base,rgb(0xffefe7),range(&seed,.19f,.84f));
        ORpetal(f,core,s,cross(s,normal),normal,r*range(&seed,.87f,1.12f),c,high);
    }
    if(!high)return;
    V col=rgb(0xffd55b);
    for(int j=0;j<13;j++){
        float a=Tau*j/13;
        V p=core+(normal*range(&seed,.19f,.46f)+(dir*cosf(a)+side*sinf(a))*.25f)*r;
        rod(f,core,p,r*.017f,r*.007f,rgb(0xb52850),rgb(0xfbd196));
        dot3(f,p,r*.03f,col,.95f);
    }
}

@interface Orchard : Greenhouse
@end
@implementation Orchard
-(void)horizon:(float)t {
    Film*f=&F;
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        V ray0=ray(f,x+.5f,y+.5f);
        float u=ray0.x/-ray0.z,alt=ray0.y/-ray0.z;
        float gl=sqrtf(sq(u+.387f)+sq(alt-.134f));
        float air=sat((alt+.024f)*3.1f);
        V color=blend(rgb(0xffd7af),rgb(0x518cc1),air);
        float thin=fbm(u*6-.24f*t,alt*51+t*.16f);
        color=blend(color,rgb(0xffecd8),curve(.51f,.81f,thin)*.76f);
        color+=rgb(0xffbb70)*(.012f/(sq(gl)+.019f));
        color+=rgb(0xffe8b5)*curve(.0345f,.033f,gl)*2.8f;
        float r=fabsf(u+.153f);
        float cone=powf(sat(1-2.89f*r),1.61f);
        float c=.015f+.229f*cone+.016f*(fbm(u*86,1)-.5f);
        c=lo(c,.223f+.002f*noise(u*332,12));
        float h=alt/c;
        if(alt<c){
            float side=sat(1.29f*(-u-.155f)/hi(.017f,r));
            float b=fbm((u+.153f)/hi(.071f,.244f-alt)*13,alt*13);
            float snow=curve(.144f,.157f,alt+.093f*(b-.53f));
            V light=blend(rgb(0x6478a5),rgb(0xc8a5ad),side);
            V ice=blend(rgb(0xb5c5e0),rgb(0xffead7),side);
            color=blend(light,ice,snow)*(.71f+.47f*b);
            color=blend(rgb(0xe2b1be),color,curve(-.03f,.193f,alt));
        }
        float mist=fbm(u*4-.3f*t,alt*85+t*.13f);
        color=blend(color,rgb(0xffdac9),curve(.51f,.76f,mist)*.88f*curve(.15f,.08f,alt));
        for(int i=0;i<3;i++){
            float h=.037f-.021f*i+.019f*sinf(u*14+2*i)+.047f*fbm(u*9+i,2*i+.32f);
            color=blend(color,blend(rgb(0xb18aa6),rgb(0x54466e),i*.41f),curve(h+.0008f,h-.001f,alt));
        }
        f->image[y*f->w+x]=q(color,180);
    }
}
-(void)temple:(V)centre{
    Film*f=&F;
    V dark=rgb(0x170f25),gold=rgb(0xffb548),wood=rgb(0x931f1c);
    V white=rgb(0xffcda4);
    for(int l=0;l<5;l++){
        float r=2.63f-.08f*l;
        for(int j=0;j<4;j++){
            V n=polar(-.152f+Pi*.5f*j),along=polar(-.152f+Pi*.5f*(j+1));
            V p=centre+n*r-Y*(.51f-.095f*l);
            V c=blend(rgb(0x261827),rgb(0x70565b),l*.094f);
            ORpanel(f,p-along*r,p+along*r,p+along*r+Y*.096f,p-along*r+Y*.096f,c*.71f,c);
            line(f,p-along*r+Y*.096f,p+along*r+Y*.096f,.025f,rgb(0x936b60));
        }
    }
    for(int k=0;k<5;k++){
        float r=2.04f-.222f*k;
        float height=2.16f-.098f*k;
        for(int j=0;j<4;j++){
            V n=polar(-.152f+Pi*.5f*j),along=polar(-.152f+Pi*.5f*(j+1));
            float illum=.31f+.68f*sat(dp(n,f->sun)+.26f);
            V p=centre+n*r*.87f;
            V beam=along*r*.867f;
            ORpanel(f,p-beam,p+beam,p+beam+Y*height,p-beam+Y*height,white*illum,dark);
            for(int h=-6;h<=6;h++){
                float u=(float)h/6;
                V base=p+n*.036f+beam*u;
                if(h%3==0){
                    float thick=.079f+.021f*(k==0);
                    rod(f,base,base+Y*height,thick,thick,wood*1.3f,wood*.41f);
                    V a=base+Y*(height-.34f),b=base+Y*(height-.12f)+n*.18f;
                    rod(f,a,b,.11f,.16f,dark,wood);
                    continue;
                }
                float w=r*.041f;
                ORpanel(f,base-along*w+Y*.31f,base+along*w+Y*.31f,base+along*w+Y*(height-.46f),base-along*w+Y*(height-.46f),dark,wood*.36f);
            }
            for(int l=0;l<3;l++){
                V a=centre+n*1.11f*r+Y*(.14f+.18f*l),A=along*(1.12f*r);
                rod(f,a-A,a+A,l?.046f:.088f,l?.046f:.088f,wood*1.41f,wood*1.32f);
                if(!l){
                    ORpanel(f,a-A-Y*.18f,a+A-Y*.18f,a+A,a-A,dark,wood*.43f);
                    for(int n0=-7;n0<=7;n0++){
                        V base=a+A*(n0/7.f);
                        rod(f,base,base+Y*.5f,.034f,.034f,wood,wood);
                        if(n0%7==0)bead(f,base+Y*.51f,.071f,gold,.23f);
                    }
                }
            }
            for(int l=0;l<5;l++){
                V edge=centre+n*.963f*r+Y*(height*(.58f+.037f*l));
                rod(f,edge-along*.969f*r,edge+along*.969f*r,.022f,.022f,dark,wood*.38f);
            }
            ORtile(f,centre,n,along,r,height*.85f,height*.46f);
        }
        centre.y+=height*1.16f;
    }
    rod(f,centre,centre+Y*2.73f,.14f,.031f,dark,gold);
    for(int i=0;i<9;i++)bead(f,centre+Y*(.43f+.197f*i),.189f-.011f*i,i%3?dark:gold,.33f);
    bead(f,centre+Y*2.68f,.112f,gold,.25f);
}
-(void)shore:(float)t {
    Film*f=&F;
    RNG s=845;
    for(int i=0;i<74;i++){
        float z=-58.f+i*.535f;
        V a=v(-49,.676f,z),b=v(49,.676f,z);
        V c=blend(rgb(0x383348),rgb(0x162640),curve(-34,-19,z));
        ORpanel(f,a,b,b+Z*.565f,a+Z*.565f,c,c);
    }
    for(int i=0;i<340;i++){
        RNG ridge=i*89119u;
        float x=range(&ridge,-21.f,21.f),z=range(&ridge,-29.f,-19.25f);
        if(z>-24.f&&fabsf(x-8.91f)<3.36f)continue;
        V p=v(x,.69f,z);
        float h=range(&ridge,.13f,.52f);
        for(int j=0;j<28;j++){
            V tip=polar(j*2.38f)*range(&ridge,.067f,.38f)+Y*h*range(&ridge,.43f,1.29f);
            V col=blend(rgb(0x101f24),rgb(0x374334),randf(&ridge));
            rod(f,p,p+tip,.09f,.023f,col*.51f,col);
        }
    }
    for(int i=0;i<700;i++){
        float x=range(&s,-42,41),z=range(&s,-47,-29.42f);
        V col=blend(rgb(0x40324f),rgb(0x38515f),randf(&s));
        float r=range(&s,.29f,1.17f),h=range(&s,.5f,5.7f);
        V a=v(x,-.15f,z);
        rod(f,a,a+Y*h,r,.029f,col*.80f,col);
    }
    for(int i=0;i<96;i++){
        RNG tree=i*4339u+18153u;
        float x=range(&tree,-26,29),z=range(&tree,-33,-20.75f);
        float h=range(&tree,1.58f,3.13f);
        if(x>5.5f&&x<12.7f&&z>-24.f)z-=8.1f;
        V base=v(x,.721f,z);
        V bark=rgb(0x3a2534);
        V top=base+Y*h;
        rod(f,base,top,.08f,.035f,bark,bark);
        for(int j=0;j<9;j++){
            float a=2.3999f*j;
            V head=top+polar(a)*range(&tree,.22f,1.62f)+Y*range(&tree,-.58f,.82f);
            V stem=base+Y*range(&tree,.12f,.73f)*h;
            rod(f,stem,head,.038f,.008f,bark,bark);
            V col=blend(ORrose(&tree),rgb(0xf78ea2),.34f);
            float r=range(&tree,.34f,.78f);
            V mid=head+Y*.19f;
            V projection=project(f,mid);
            RNG floret=j*31873u+i*91817;
            if(!visible(f,projection,f->h*.081f))continue;
            for(int cluster=0;cluster<18;cluster++){
                V dir=unit(v(bilateral(&floret),bilateral(&floret),bilateral(&floret)));
                V p=mid+dir*range(&floret,.21f,1.07f)*r;
                float s0=.22f+.64f*sat(.57f+dp(dir,f->sun))+.24f*randf(&floret);
                V color=col*s0;
                float rr=r*range(&floret,.22f,.52f);
                dot3(f,p,rr,color*.68f,1);
                for(int k=0;k<14;k++){
                    V sprig=unit(v(bilateral(&floret),bilateral(&floret),bilateral(&floret)));
                    V p0=p+sprig*(rr*range(&floret,.63f,1.18f));
                    float light=.71f+.31f*sat(dp(sprig,f->sun))+.41f*randf(&floret);
                    dot3(f,p0,rr*range(&floret,.17f,.43f),color*light,1);
                }
            }
        }
    }
    V dark=rgb(0x21182c);
    for(int i=-165;i<165;i++){
        float x=.151f*i;
        V a=v(x,.217f,-18.8f+.494f*sinf(x*.57f));
        V b=v(x+.158f,.217f,-18.8f+.494f*sinf((x+.158f)*.57f));
        ORpanel(f,a-Y*.24f,b-Y*.24f,b+Y*.59f,a+Y*.59f,dark,rgb(0x65414a)*.62f);
        rod(f,a+Y*.614f,b+Y*.614f,.037f,.037f,dark,dark);
        for(int g=0;g<4;g++){
            V p=a+Y*(.16f*g)+Z*.051f;
            V stone=rgb(0x503d52)*range(&s,.39f,1.12f);
            ORpanel(f,p-X*.076f,p+X*.076f,p+X*.076f+Y*.139f,p-X*.076f+Y*.139f,stone*.58f,stone);
        }
    }
    [self temple:v(8.91f,1.17f,-24.1f)];
    for(int i=0;i<62;i++){
        V base=v(-23+i*.76f,.85f,-18.5f+.51f*sinf(i*.4f));
        V top=base+Y*.41f;
        rod(f,base,top,.019f,.019f,dark,dark);
        line(f,top,top+X*.77f,.021f,rgb(0xb23426));
    }
}
-(void)reflection:(float)t{
    Film*f=&F;
    memcpy(f->scratch,f->image,f->w*f->h*sizeof(Q));
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        V rd=ray(f,x+.5f,y+.5f);
        if(rd.y>-.01f)continue;
        float z=-f->eye.y/rd.y;
        V p=f->eye+rd*z;
        if(p.z<-18.8f+.494f*sinf(p.x*.57f))continue;
        float chop=noise(p.x*1.7f+1.7f*t,p.z*13+4*t);
        float wave=chop-.5f+.37f*(noise(p.x*3,p.z*29-6*t)-.5f);
        rd.y=-rd.y;
        V sky=project(f,f->eye+rd*37);
        int xx=clampf(sky.x+.007f*f->h*wave,0,f->w-1);
        int yy=clampf(sky.y+.033f*f->h*wave,0,f->h-1);
        V c=f->scratch[yy*f->w+xx].xyz;
        float streak=pow8(sat(1-sq((rd.x+.387f+wave*.062f)*5)));
        c=c*.54f+rgb(0x255981)*(.39f+.68f*chop);
        c+=rgb(0xffd183)*pow8(sat(.13f+1.13f*chop))*streak*2;
        f->image[y*f->w+x]=q(c,z);
    }
}
-(void)bough:(float)t {
    Film*f=&F;RNG s=353;
    for(int i=0;i<47;i++){
        float a=i/47.f,b=(i+1)/47.f;
        V p=ORshoot(a,t),q=ORshoot(b,t);
        V bark=rgb(0x321628);
        stalk(f,p,q,.136f*(1-a)+.009f,.136f*(1-b)+.009f,bark,bark,9);
        if(i%2==1)continue;
        RNG r=137*i+517;
        V branchDir=unit(v(range(&r,.28f,1),range(&r,-.88f,1.4f),range(&r,-1,1)));
        float size=range(&r,.29f,.91f)*(1-.47f*a);
        V sub=p+branchDir*size+X*.057f*sinf(6*t+i);
        V joint=blend(p,sub,.46f)+Y*.077f;
        rod(f,p,joint,.021f,.012f,bark,bark);
        rod(f,joint,sub,.012f,.005f,bark,bark);
        for(int m=0;m<5;m++){
            V u=blend(joint,sub,m*.25f);
            V stem=u+polar(m*2.39f)*range(&r,.061f,.25f)+Y*range(&r,-.21f,.16f);
            rod(f,u,stem,.009f,.002f,bark,rgb(0x964455));
            for(int j=0;j<5;j++){
                float z=range(&r,-1,1),angle=2.39f*j+t*.42f;
                V n=unit(v(cosf(angle),sinf(angle),z+.51f));
                V flower=stem+n*range(&r,.036f,.108f);
                float r0=range(&r,.035f,.08f);
                rod(f,stem,flower,.003f,.002f,rgb(0x883730),rgb(0xcc4055));
                if(visible(f,project(f,flower),f->h*.15f))ORflower(f,flower,n,r0,r+j,true);
            }
        }
    }
    for(int i=0;i<698;i++){
        float x=range(&s,-7.23f,2.88f),y=range(&s,2.21f,8.63f),z=range(&s,-7.61f,3.74f);
        float angle=range(&s,0,Tau),rate=range(&s,.23f,1.2f);
        float gust=curve(.093f,.87f,t);
        V p=v(x+rate*(3.4f*gust+3.1f*t)+.28f*sinf(angle+8*t),y-rate*(2.47f*t+.34f*gust)+.31f*sinf(angle+t*9),z+.55f*gust);
        V proj=project(f,p);if(proj.z<.27f||!visible(f,proj,.11f*f->h))continue;
        V n=driftAxis(angle+rate*15*t,angle,1.38f);
        V a=turn(tangentTo(n),n,t*13+angle);
        V col=blend(rgb(0xf2588c),rgb(0xffe7dd),.34f+.66f*dice(i));
        ORpetal(f,p,a,cross(n,a),n,.027f+.029f*dice(i+332),col,proj.z<6.3f);
    }
    for(int i=0;i<224;i++){
        float launch=range(&s,.147f,.559f);
        float dt=t-launch;
        float a=randf(&s),gain=range(&s,.82f,1.34f);
        float ux=range(&s,.53f,1.f),angle=range(&s,0,Tau);
        float h=range(&s,-.28f,.38f),z=range(&s,-.38f,.39f),drop=range(&s,.64f,2.34f);
        if(dt<0)continue;
        V p=ORshoot(ux,launch)+v(gain*5.86f*dt,h-drop*dt+.22f*sinf(angle+9*dt),z+dt*.42f*cosf(9*dt+angle));
        V n=driftAxis(angle+dt*13,a*6,1.39f),dir=turn(tangentTo(n),n,angle+12*dt);
        V col=blend(rgb(0xff709f),rgb(0xffeae5),dice(i));
        ORpetal(f,p,dir,cross(n,dir),n,(.027f+.034f*a)*curve(0,.06f,dt),col,true);
    }
}
-(void)picture:(int)scene at:(float)t {
    [super picture:scene at:t];Film*f=&F;
    float g=curve(.02f,.98f,t);
    V eye=blend(v(-.537f,3.81f,4.91f),v(1.52f,3.14f,5.85f),g);
    V dir=v(-.039f+.061f*g,.086f+.009f*g,-1);
    aim(f,eye,eye+dir,35.9f+2.56f*g,mix(2.44f,27.1f,curve(.2f,.71f,t)),.0102f-.0087f*curve(.18f,.73f,t));
    f->sun=unit(v(-.61f,.92f,-.2f));
    f->bloom=.093f;f->saturation=1.04f;f->vignette=.61f;f->exposure=.77f;
    [self horizon:t];[self shore:t];[self reflection:t];[self bough:t];
}
@end
