#import "Botany.h"
// 14. A dry whirlwind in a saguaro stand. Ribbed columns bend around
// circular elbows. The moving sand is integrated through a hollow vortex.
static float DZsand(float x,float z){
    return .41f*(fbm(x*.33f+2.1f,z*.33f)-.57f)+.87f*(noise(x*.08f,z*.098f)-.53f)+.16f*sq(sinf(.61f*x+.467f*z));
}
static V DZfog(V c,float z,float altitude){
    V mist=blend(rgb(0xef8659),rgb(0xffc088),curve(8,0,altitude));
    return blend(c,mist,.66f*curve(7,103,z));
}
static void DZmesa(Film*f,V base,float radius,float height,float squash,float phase){
    enum {nx=143,ny=53};
    V P[(nx+1)*2];Vertex M[(nx+1)*2];
    for(int j=0;j<=ny;j++){
        float u=j/(float)ny;
        for(int i=0;i<=nx;i++){
            float angle=Tau*i/nx;
            V d=polar(angle)*v(1,1,squash);
            float x=d.x*3+phase,z=d.z*5;
            float rib=fbm(x,z);
            float shelf=1+.58f*curve(.47f,.11f,u)+.09f*curve(.57f,.43f,u)+.06f*curve(.93f,.81f,u);
            shelf+=.29f*(rib-.5f)+.102f*noise(x*5,u*3)+.033f*noise(32*u+phase,x);
            shelf*=1-.07f*curve(.87f,.98f,u);
            float cut=curve(.23f,.16f,rib)*.29f;
            V p=base+d*(radius*shelf)+Y*((u-.12f)*height*(1-cut-.051f*noise(5*x,5*z)));
            P[i+nx+1]=p;
            V n=j>0&&i>0?unit(cross(p-P[i],p-P[i+nx])):unit(d);
            float back=dp(n,f->sun);
            float shade=.26f+.68f*sat(back)+.19f*sat(1-fabsf(back));
            float strip=.6f*noise(1.1f*x,19*u+phase)+.4f*noise(x*12,43*u);
            V rock=blend(rgb(0x8c392e),rgb(0xff9b52),sat(strip*.98f+.127f*sinf(91*u)));
            rock*=shade*(.68f+.77f*strip);
            if(u>.94f)rock*=1.36f;
            M[i+nx+1]=vertex(f,p,DZfog(rock,len(f->eye-p),p.y));
        }
        if(j)grid(f,M,nx,1,NULL);
        memcpy(P,P+nx+1,(nx+1)*sizeof(V));memcpy(M,M+nx+1,(nx+1)*sizeof(Vertex));
    }
    V top=base+Y*height*.85f;
    for(int i=0;i<nx;i++)tri(f,M[i],M[i+1],vertex(f,top,DZfog(rgb(0xb8602d),len(top-f->eye),height)));
}
static V DZarm(V root,V d,float length,float bend,float angle,float s){
    float h=length*s;
    float k=lo(h/hi(bend,.001f),angle);
    return root+d*(bend*(cosf(angle-k)-cosf(angle)))+Y*(bend*(sinf(angle)-sinf(angle-k))+hi(0,h-angle*bend));
}
static void DZspire(Film*f,V root,V d,float height,float radius,float curveR,float angle,float tone,bool near){
    int ribs=near?18:10,nx=ribs*(near?4:2),ny=near?46:15;
    Vertex M[2*(nx+1)];
    RNG seed=hashbits((int)(height*1743.f));
    V moss=rgb(0x38694b)*tone;
    V gold=rgb(0xe6a53d);
    for(int j=0;j<=ny;j++){
        float t=(float)j/ny;
        V center=DZarm(root,d,height,curveR,angle,t);
        V next=DZarm(root,d,height,curveR,angle,lo(1,t+.01f));
        V axis=j==ny?Y:unit(next-center);
        V span=unit(cross(Y,d)),other=cross(span,axis);
        float round=sat((t-.917f)/.083f);
        float w=radius*sqrtf(sat(1-round*round))*(.87f+.11f*sinf(2.7f*t));
        V cap=blend(moss,rgb(0x7aa12f)*tone,round);
        for(int i=0;i<=nx;i++){
            float phi=Tau*i/nx;
            V n=span*cosf(phi)+other*sinf(phi);
            V ortho=-span*sinf(phi)+other*cosf(phi);
            float rib=cosf(phi*ribs);
            V p=center+n*w*(1+.061f*rib+.009f*sinf(42*t+phi));
            V N=unit(n+ortho*(.76f*sinf(phi*ribs))+axis*.76f*round);
            float sun=sat(dp(f->sun,N)),edge=pow4(1-fabsf(dp(N,unit(f->eye-p))));
            float fleck=noise(31*i,39*t);
            V color=cap*(.16f+.46f*sun+.11f*rib+.24f*fleck);
            color+=gold*(.47f*sun*(.43f+.57f*fleck)+.22f*edge*(.5f+.49f*rib));
            color=blend(color,rgb(0x971f15),.021f*fleck);
            color*=.53f+.47f*curve(0,.25f,t);
            M[i+nx+1]=vertex(f,p,DZfog(color,len(f->eye-p),p.y));
            if(near&&i%4==0&&i<nx&&j<ny-2&&dice(i+113*j)>.087f){
                float r=radius*.042f;
                V spine=blend(rgb(0xa9773a),rgb(0xffed9c),sat(.41f+sun));
                bead(f,p,r,spine*.69f,.11f);
                for(int k=0;k<8;k++){
                    float a=Tau*k/8;
                    V dir=unit(n*.56f+ortho*cosf(a)+axis*sinf(a));
                    float length=range(&seed,.108f,.236f)*radius;
                    rod(f,p,p+dir*length,.332f*r,.037f*r,spine*.42f,spine*(.59f+1.24f*sun+.81f*edge));
                }
            }
        }
        if(j)grid(f,M,nx,1,NULL);
        memcpy(M,M+nx+1,(nx+1)*sizeof(Vertex));
    }
}
static void DZcast(Film*f,V root,V d,float h,float r,float radius,float angle){
    V prev=B;
    for(int i=0;i<=37;i++){
        V p=DZarm(root,d,h,radius,angle,i/37.f);
        V foot=p-f->sun*(hi(0,p.y-root.y-.063f)/f->sun.y);
        if(foot.z>f->eye.z-.76f)return;
        foot.y=DZsand(foot.x,foot.z)+.023f;
        // The camera pans off axis. A distant lateral shadow can cross its
        // near plane while still passing the world-z test above. Stop the
        // cast in camera space before projecting its radius.
        if(dp(foot-f->eye,f->front)<=.76f)return;
        V c=project(f,foot);
        float w=f->f*r/c.z;
        float soft=sat(p.y*.14f);
        if(i){
            V a=prev,b=c;a.z=b.z=.1f;
            strand(f,a,b,w*.98f,w*.94f,W,W,.81f-.16f*soft);
            strand(f,a,b,w*1.13f,w*1.17f,W,W,.16f);
        }
        prev=c;
    }
}
static void DZstone(Film*f,V p,float r,V c,float seed){
    V d=polar(seed*31),u=polar(seed*31+Pi*.5f);
    V tip=p+(Y*.59f+d*.23f)*r;
    Vertex mid=vertex(f,tip,c*1.29f),last={0};
    for(int j=0;j<=7;j++){
        float a=Tau*j/7;
        V n=cosf(a)*d+.71f*sinf(a)*u;
        V loc=p+n*(r*(.81f+.21f*cosf(seed*17+a*3)))-Y*r*.29f;
        V normal=unit(n+Y*.66f);
        float light=.33f+.63f*sat(dp(normal,f->sun));
        Vertex around=vertex(f,loc,c*light);
        if(j)tri(f,mid,last,around);
        last=around;
    }
}
static void DZplant(Film*f,float x,float z,float height,float phase,bool near,bool shadow){
    V root=v(x,DZsand(x,z)-.159f,z);
    float r=height*.061f;
    V p=project(f,root+Y*height*.5f);
    if(!visible(f,p,height*f->f/p.z))return;
    if(shadow)DZcast(f,root,polar(phase),height,r,0,0);
    else DZspire(f,root,polar(phase),height,r,0,0,1,near);
    int count=near?(phase>3.2f?3:2):(phase<1.3f?0:phase<2.6f?1:phase<5.1f?2:3);
    for(int j=0;j<count;j++){
        float angle=phase+j*2.57f;
        float h=height*(.21f+.23f*dice(j+117*(int)(phase*61)));
        float width=height*(.127f+.068f*dice(j+(int)(phase*117)));
        float length=height*(.35f+.29f*dice(j+(int)(phase*901)));
        if(near){
            length=height*(.417f+.118f*(j==1)+.053f*cosf(j+phase));
            if(phase>3.3f&&j==2)length*=.79f;
        }
        V base=root+Y*h;
        if(shadow)DZcast(f,base,polar(angle),length,r*.74f,width,1.61f);
        else DZspire(f,base,polar(angle),length,r*.74f,width,1.61f,.94f,near);
    }
}
static void DZlash(Film*f,V root,float scale,float t,int count){
    RNG s=132;
    for(int i=0;i<count;i++){
        float phase=range(&s,0,Tau),length=scale*range(&s,.48f,1.21f);
        V d=polar(phase);
        float flex=.068f+.16f*bump(.59f,.59f,t)+.041f*sinf(14*t+i);
        V green=rgb(0x425120)*range(&s,.61f,1.31f),prev=root;
        for(int j=1;j<=27;j++){
            float u=j/27.f;
            float sway=flex*u*u+.034f*u*sinf(7*u-15*t+i);
            V tip=root+(Y*(u-.16f*u*u)+d*(.39f*u+.26f*u*u)+X*sway)*length;
            rod(f,prev,tip,.0061f*scale,.0051f*scale,green*.52f,green);
            for(int k=0;k<(j<21?3:9);k++){
                float a=range(&s,0,Tau);
                V dir=polar(a),p=blend(prev,tip,randf(&s));
                float r=scale*range(&s,.011f,.032f);
                if(j<21){
                    V side=dir*r+Y*r*.28f;
                    blade(f,p,p+side,p+side*.57f,cross(dir,Y)*r*.33f,green*.51f,green,rgb(0xac951c));
                    if(k==0)rod(f,p,p+side*1.61f-Y*.023f*scale,r*.066f,0,rgb(0x947032),rgb(0xffda6a));
                }else{
                    V orange=blend(rgb(0xff3411),rgb(0xff780a),randf(&s))*1.24f;
                    V flower=p+dir*r*.86f+Y*r;
                    rod(f,p,flower,r*.21f,r*.34f,rgb(0x9d230f),orange);
                    rod(f,flower,flower+(flower-p)*.59f,r*.043f,r*.038f,orange,rgb(0xffcf37));
                }
            }
            prev=tip;
        }
    }
}
static V DZwhirl(float t,float y){
    float z=-16.89f+1.45f*sinf(t*2.9f);
    float x=-8.51f+17.3f*t+.53f*sinf(t*11);
    float lift=y*.069f;
    return v(x+lift*(1.85f+.89f*sinf(6*t+.71f*y))+.34f*sinf(11*t+.43f*y),y,z+.62f*sinf(.58f*y+7*t));
}
static float DZwidth(float y,float t){
    float broad=.6f+.48f*bump(.53f,.69f,t);
    return broad*(.849f+.18f*y+.016f*y*y+4.13f*curve(1.86f,-.13f,y));
}
@interface Cactus : Greenhouse
@end
@implementation Cactus
-(void)sky:(float)t{
    Film*f=&F;
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        V d=unit(ray(f,x+.5f,y+.5f));
        float sky=curve(.052f,.462f,d.y);
        V c=blend(rgb(0xff9951),rgb(0x133450),sky);
        c=blend(c,rgb(0x161e34),.56f*curve(.31f,.79f,d.y));
        float high=hi(.141f,d.y+.13f);
        float u=d.x/high,w=-d.z/high;
        float n=fbm(u*1.83f-.41f*t,w*3.14f+.158f*t);
        float density=curve(.41f,.69f,n);
        V cloud=blend(rgb(0xe57a41),rgb(0x42283e),curve(.42f,.71f,n+.17f*sky));
        c=blend(c,cloud,density*(.36f+.53f*sky));
        float r2=sq(d.x-f->sun.x)+sq(d.y-f->sun.y)+sq(d.z-f->sun.z);
        float flare=1/(1+24*r2);
        c+=rgb(0xff992f)*flare*(1.13f-.67f*density);
        c+=rgb(0xffe1a2)*(2.1f*pow4(flare)+8.1f*curve(.00171f,.00156f,r2))*(1-.41f*density);
        f->image[y*f->w+x]=q(c,221);
    }
}
-(void)mesa:(float)t{
    Film*f=&F;
    RNG s=591;
    for(int i=0;i<17;i++){
        V origin=v(range(&s,-79,79),-.51f,range(&s,-89,-66));
        DZmesa(f,origin,range(&s,4,15),range(&s,5.6f,14.2f),.73f,range(&s,0,41));
    }
    DZmesa(f,v(-22,0,-47),9.4f,18.2f,.72f,18.7f);
    DZmesa(f,v(-12.1f,0,-43),2.1f,15.4f,.62f,12.9f);
    DZmesa(f,v(-9.7f,0,-38),2.5f,9.7f,.62f,3.3f);
    DZmesa(f,v(29,0,-46),11.8f,16.9f,.52f,4.7f);
    DZmesa(f,v(17,0,-41),3.8f,11.1f,.83f,43.f);
    DZmesa(f,v(10.8f,0,-39),1.41f,8.86f,.52f,7.31f);
    DZmesa(f,v(-36,0,-31),9.73f,13.1f,.42f,3.1f);
}
-(void)floor:(float)t{
    Film*f=&F;
    int nx=333,ny=227;
    Vertex M[(nx+1)*2];V P[(nx+1)*2];
    for(int j=0;j<=ny;j++){
        float z=5-75*sq(j/(float)ny);
        for(int i=0;i<=nx;i++){
            float x=(.98f*(7.35f-z)+1.4f)*(i*2.f/nx-1);
            V p=v(x,DZsand(x,z),z);
            P[i+nx+1]=p;
            V n=i&&j?unit(cross(p-P[i+nx],p-P[i])):Y;
            float n0=noise(x*3,3*z);
            float fleck=dice(i+j*917);
            V c=blend(rgb(0x76402d),rgb(0xf19855),sat(.24f+.81f*n0+.39f*p.y));
            c*=.24f+.35f*fleck+.67f*sat(dp(f->sun,n));
            V shade=DZwhirl(t,0)-p;
            float mask=curve(7,1.14f,len(shade-f->sun*clampf(dp(shade,f->sun),0,21)));
            c*=1-.42f*mask;
            M[i+nx+1]=vertex(f,p,DZfog(c,len(f->eye-p),p.y));
        }
        if(j)grid(f,M,nx,1,NULL);
        memcpy(M,M+nx+1,(nx+1)*sizeof(Vertex));memcpy(P,P+nx+1,(nx+1)*sizeof(V));
    }
    RNG s=13395;
    for(int i=0;i<5244;i++){
        float z=range(&s,-23,4.7f),x=bilateral(&s)*(7.91f-z);
        float r=.016f+.27f*pow8(randf(&s));
        V p=v(x,DZsand(x,z),z);
        float tone=range(&s,.27f,1.13f);
        V c=blend(rgb(0x653025),rgb(0xd7753e),tone);
        DZstone(f,p,r,c,tone);
        if(i%7==1){
            for(int j=0;j<11;j++){
                V dir=polar(Tau*j/11);
                float size=.08f+.28f*dice(4443*i+j);
                V tip=p+(dir*.59f+Y*(.17f+dice(i+j))+X*.14f*sinf(i+t*17))*size;
                blade(f,p,tip,blend(p,tip,.54f)+Y*size*.23f,cross(dir,Y)*size*.078f,rgb(0x221318),rgb(0x806127),rgb(0xf6b346));
            }
        }
    }
}
-(void)column:(float)t{
    Film*f=&F;
    V base=DZwhirl(t,0);
    Q spine[1024];
    for(int i=0;i<1024;i++){
        float h=i/39.f-3.f;
        spine[i]=q(DZwhirl(t,h),DZwidth(hi(0,h),t));
    }
    // Bound each eye ray with a transverse disk and stratify in depth.
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        Q*d=f->image+y*f->w+x;
        V dir=ray(f,x+.5f,y+.5f);
        float depth=(base.z-f->eye.z)/dir.z;
        V mid=f->eye+dir*depth;
        if(mid.y< -1.34f||mid.y>21.5f)continue;
        V center=DZwhirl(t,mid.y);
        float w=DZwidth(hi(0,mid.y),t);
        if(fabsf(mid.x-center.x)>w*1.64f+1.32f||d->w<depth-1.61f*w)continue;
        float offset=(center.z-f->eye.z)/dir.z;
        float step=2.51f*w/17;
        float start=offset-1.26f*w+step*dice(y*f->w+x);
        V color=B;float light=1;
        for(int i=0;i<17;i++){
            float z=start+i*step;
            if(z>d->w||light<.01f)break;
            V p=f->eye+dir*z;
            float h=p.y;
            if(h<-.41f||h>19.5f)continue;
            float idx=(h+3)*39;int ix=idx;
            Q c=spine[ix]+(spine[ix+1]-spine[ix])*(idx-ix);
            V axis=c.xyz;
            float radius=c.w;
            V delta=(p-axis)/radius;
            float r2=sq(delta.x)+sq(delta.z);
            if(r2>1.97f)continue;
            float r=sqrtf(r2);
            float twist=atan2f(delta.x,delta.z)+t*13.4f-h*.93f;
            float puff=noise(3.7f*delta.x+twist,4*delta.z+h*1.24f-t*9.7f);
            float ripple=noise(9.1f*delta.z+h*3.08f-t*21,9.3f*delta.x+4*twist);
            float curl=.15f*sinf(4*twist+h*.11f)+.06f*cosf(twist*11+h);
            float level=r+curl+.54f*(puff-.5f)+.19f*(ripple-.5f);
            float skirt=curve(1.62f,-.19f,h);
            float core=curve(.19f,.49f,level)+skirt*.57f;
            float density=curve(1.2f,.48f,level)*core*(.23f+.77f*puff);
            density*=curve(18.9f,9.1f,h)*curve(-.41f,.181f,h);
            float opacity=1-1/(1+step*density*(1.97f-.072f*h));
            float edge=.51f+.48f*delta.x-.18f*delta.z+.37f*(puff-.5f);
            V pigment=blend(rgb(0x803421),rgb(0xff993f),sat(edge));
            pigment+=rgb(0xffe08b)*pow4(sat(.064f+edge))*(.39f+.29f*ripple);
            pigment*=.69f+.84f*ripple;
            color+=pigment*(opacity*light);
            light*=1-opacity;
        }
        d->xyz=light*d->xyz+color;
    }
    RNG s=12988;
    for(int i=0;i<11350;i++){
        float h=15*fract(randf(&s)+t*range(&s,.41f,.87f));
        float a=range(&s,0,Tau)-t*range(&s,10,22)+h*.94f;
        float r=DZwidth(h,t)*range(&s,.51f,1.18f);
        V p=DZwhirl(t,h)+r*polar(a);
        float radius=.003f+.026f*pow4(randf(&s));
        V c=blend(rgb(0x663320),rgb(0xffc256),randf(&s));
        dot3(f,p,radius,c,.91f*curve(15,7,h));
    }
}
-(void)picture:(int)scene at:(float)t{
    [super picture:scene at:t];Film*f=&F;
    V eye=v(-.46f+1.28f*t,1.17f+.39f*t,7.9f-1.68f*t);
    V target=eye+v(-.077f+.17f*t,.122f+.063f*sinf(Pi*t),-1);
    aim(f,eye,target,50.8f,6.1f,.00161f);
    f->sun=unit(v(.381f,.26f,-.87f));f->bloom=.13f;
    f->saturation=1.13f;f->vignette=.881f;
    [self sky:t];
    [self mesa:t];
    [self floor:t];
    Film shadow=*f;
    shadow.image=f->scratch;
    fill(&shadow,B);
    for(int pass=0;pass<2;pass++){
    Film*ctx=pass?f:&shadow;
    RNG s=921;
    for(int j=0;j<137;j++){
        float x=range(&s,-25,25),z=range(&s,-36,-6);
        float h=range(&s,.68f,3.48f),phase=range(&s,0,Tau);
        DZplant(ctx,x,z,h,phase,false,!pass);
    }
    DZplant(ctx,-3.61f,.17f,5.12f,.26f,true,!pass);
    DZplant(ctx,4.92f,-1.76f,4.67f,3.73f,true,!pass);
    DZplant(ctx,-2.23f,-3.46f,2.76f,1.05f,true,!pass);
    DZplant(ctx,-5.13f,2.11f,2.63f,5.09f,true,!pass);
    if(!pass){
        for(int i=0;i<f->w*f->h;i++){
            f->image[i].xyz*=W-v(.71f,.67f,.53f)*f->scratch[i].x;
        }
    }
    }
    DZlash(f,v(2.91f,DZsand(2.91f,2.47f),2.47f),1.62f,t,19);
    DZlash(f,v(-2.61f,DZsand(-2.61f,1.4f),1.4f),1.021f,t,11);
    DZlash(f,v(.83f,DZsand(.83f,-3.7f),-3.7f),1.33f,t,16);
    [self column:t];
}
@end
