#import "Botany.h"
// 15. A maple leaf leaves the bough. The portrait, the
// reflection and the material underneath the stream use one world frame.
typedef struct {V center,D,S,N,base;float tilt,fall,water;} MAframe;
static const float letGo=.166f,land=.677f;
static V MAtip(float t){return v(-.341f+.109f*sinf(18*t),1.941f+.038f*cosf(23*t),-.113f+.033f*sinf(17*t));}
static void MAaxes(float t,V*d,V*s,V*n){
    float fall=sat((t-letGo)/(land-letGo)),water=hi(0,t-land);
    float flat=curve(.35f,.951f,fall);
    float pitch=-.136f-.057f*cosf(19*t);
    pitch=mix(pitch,-Pi*.5f,flat)+.47f*sinf(fall*14.92f)*sq(sinf(Pi*fall));
    float roll=.71f*sinf(10.16f*fall)*sq(sinf(Pi*fall));
    float spin=.163f+.21f*sinf(13*t)+fall*6.04f+1.77f*curve(0,.33f,water);
    *n=turn(turn(Z,X,pitch),Y,roll);
    *d=turn(turn(turn(-Y,X,pitch),Y,roll),*n,spin);
    *s=unit(cross(*n,*d));
}
static MAframe MApose(float t){
    float u=sat((t-letGo)/(land-letGo));
    float q=hi(t-land,0);
    V d,s,n;MAaxes(t,&d,&s,&n);
    V center=MAtip(t)+d*.273f;
    if(t>letGo){
        V ang,A,N;MAaxes(letGo,&ang,&A,&N);
        V departure=MAtip(letGo)+ang*.273f;
        float flutter=sq(sinf(Pi*u));
        V delta=v(.642f*u+.35f*flutter*sinf(8.18f*u),0,-.17f*u+.38f*flutter*sin(11.71f*u));
        center=departure+delta;
        center.y=mix(departure.y,.021f,u*u*(2-u));
        center+=v(1.31f*q+.146f*sinf(9*q),.011f*sinf(41*q)*expf(-13*q),-.19f*q+.264f*(1-cosf(q*7.3f)));
    }
    return (MAframe){center,d,s,n,center-.116f*d,.21f*sinf(t*14),u,q};
}
static float MAwidth(float u,float k,int blade){
    float a=fract(u*(12.71f-1.21f*abs(blade))+.133f*k+.174f*blade);
    float tooth=curve(.026f,.961f,a);
    float sharp=1-.16f*curve(.96f,.999f,a);
    float width=powf(sat(sinf(Pi*powf(u,.831f))),.78f);
    return width*(.887f+.159f*tooth*sharp);
}
static V MApalm(MAframe a,int l,float u,float k){
    float angle=l*.616f+.043f*sinf(7*l);
    V d=a.D*cosf(angle)+a.S*sinf(angle);
    V s=a.S*cosf(angle)-a.D*sinf(angle);
    float length=.516f-.061f*abs(l)-.011f*l*l;
    float width=(.099f-.012f*abs(l))*MAwidth(u,k,l);
    float bend=(.008f+.023f*sq(u)+.009f*sq(k))*(.91f+.36f*cosf(3*l));
    bend+=.013f*sinf(u*4.5f+l)*u+.008f*sinf(k*7+u*3)*sq(u);
    bend+=sq(u)*a.tilt*.23f*(1-curve(.72f,.92f,a.fall));
    float crease=.007f*bump(0,.35f,k)*sinf(Pi*u);
    return a.base+d*(length*u)+s*(k*width+.021f*sq(u)*sinf(l*13))+a.N*(bend+crease);
}
static Texture MAskin(void){
    enum{w=362,h=501};static V T[w*h];
    static bool made=false;
    if(!made){
        for(int j=0;j<h;j++)for(int i=0;i<w;i++){
            float k=i*2.f/w-1,u=j/(float)h;
            float main=curve(.058f,.002f,fabsf(k));
            float sec=u*11.72f-1.53f*fabsf(k)+.146f*sq(k)+.27f*(k<0);
            float z=fabsf(fract(sec)-.5f);
            float rib=curve(.048f,.011f,z)*(1-.54f*fabsf(k));
            float cap=curve(.074f,.016f,fabsf(fract(8.7f*fabsf(k)-z*3.8f)-.5f));
            float n=fbm(9.76f*k+31,18.9f*u);
            float grit=noise(k*54+6,u*116);
            V pigment=blend(rgb(0x540925),rgb(0xff2905),sat(.29f+.56f*u+1.09f*(n-.5f)));
            pigment=blend(pigment,rgb(0xff910d),.76f*pow4(fabsf(k))*curve(.36f,.94f,n));
            pigment*=.51f+.41f*grit+.34f*n;
            pigment+=rgb(0xff8b33)*(.27f*rib+.079f*cap+.37f*main);
            if(grit<.137f&&n<.46f)pigment*=.31f;
            T[i+j*w]=pigment;
        }
        made=true;
    }
    return (Texture){w,h,T};
}
static void MAsubject(Film*f,MAframe a,bool reflection){
    int nx=reflection?11:34,ny=reflection?34:126;
    V P[(nx+1)*(ny+1)];Vertex M[(nx+1)*(ny+1)];
    Texture texture=MAskin();
    V stem=a.base-.157f*a.D;
    twig(f,stem,stem+a.D*.043f-a.S*.017f,a.base-.046f*a.D+a.N*.024f,a.base+a.N*.013f,.0051f,.009f,rgb(0x602118),rgb(0xee8b38),14);
    for(int l=-3;l<=3;l++){
        for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
            float u=(float)j/ny,k=2.f*i/nx-1;
            P[i+j*(nx+1)]=MApalm(a,l,u,k);
        }
        for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
            int idx=i+j*(nx+1);
            float u=(float)j/ny,k=2.f*i/nx-1;
            V p=P[idx],n=meshNormal(P,nx,ny,i,j);
            float glow=.76f*fabsf(dp(n,f->sun))+.38f*pow4(1-fabsf(dp(n,unit(f->eye-p))));
            float warm=.57f+.63f*glow+.29f*k+.12f*sinf(l*11);
            V c=W*warm*(.66f+.47f*u);
            if(i==0||i==nx)c*=1.58f;
            M[idx]=textured(f,p,c,.5f+.5f*k,u);
        }
        grid(f,M,nx,ny,&texture);
        if(reflection)continue;
        V prev=MApalm(a,l,0,0)+a.N*.004f;
        for(int j=1;j<=27;j++){
            float u=j/27.f;
            V p=MApalm(a,l,u,0)+a.N*.0018f;
            V c=blend(rgb(0xffba55),rgb(0xff5c09),u);
            float r=.0029f*(1-.78f*u);
            rod(f,prev,p,r+.00017f,r,c*.87f,c);
            prev=p;
        }
    }
}
static void MApebble(Film*f,V center,float size,float phase,V tone){
    enum{nx=12,ny=8};Vertex M[(nx+1)*(ny+1)];
    V d=polar(phase),s=cross(Y,d);
    float ratio=.59f+.29f*sinf(16*phase);
    for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
        float a=Tau*i/nx,b=Pi*(j/(float)ny-.5f);
        V n=cosf(b)*(d*cosf(a)+s*sinf(a))+Y*sinf(b);
        float r=size*(.89f+.17f*noise(7*n.x+phase,3*n.z));
        V p=center+(d*dp(n,d)+ratio*s*dp(n,s)+Y*(n.y*.52f))*r;
        float light=.22f+.52f*sat(dp(n,f->sun)+.21f)+.39f*sat(n.y);
        float band=.23f*sin(phase+4*a)+4*b;
        V c=tone*(light*(.81f+.31f*dice(i+87*j))+.32f*bump(.189f,.29f,band));
        M[i+j*(nx+1)]=vertex(f,p,c);
    }
    grid(f,M,nx,ny,NULL);
}
static void MAautumn(Film*f,float t){
    V sky=f->sun;
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        V d=unit(ray(f,x+.5f,y+.5f));
        float high=curve(-.15f,.53f,d.y);
        float warm=pow8(sat(dp(d,sky)));
        V c=blend(rgb(0x07404a),rgb(0xffcc71),high);
        c+=rgb(0xffad38)*warm*.44f;
        c+=rgb(0xfff4c1)*pow8(pow8(warm))*4.7f;
        f->image[y*f->w+x]=q(c,29);
    }
    RNG s=5254;
    for(int j=0;j<61;j++){
        float x=range(&s,-9,9),z=range(&s,-11,-2.3f);
        float r=range(&s,.029f,.327f);
        V base=v(x,-.31f,z),top=base+v(bilateral(&s)*1.7f,8,bilateral(&s)*1.1f);
        V bark=blend(rgb(0x102d37),rgb(0x94643a),randf(&s))*.61f;
        rod(f,base,top,r,r*.31f,bark,bark*.49f);
        for(int k=0;k<12;k++){
            V root=blend(base,top,range(&s,.17f,.85f));
            V end=root+v(bilateral(&s)*1.63f,range(&s,.59f,1.9f),bilateral(&s));
            rod(f,root,end,r*.22f,r*.043f,bark,bark);
            for(int i=0;i<34;i++){
                V p=blend(root,end,randf(&s));
                p+=v(bilateral(&s)*.62f,bilateral(&s)*.51f,bilateral(&s)*.38f);
                p+=X*(.12f*sinf(7*t+p.z+p.y));
                float size=range(&s,.076f,.271f);
                V c=blend(rgb(0x8e160b),rgb(0xffb814),randf(&s));
                c*=range(&s,.31f,1.71f);
                V d=unit(v(sinf(i+j*17+t*2),-.36f+cosf(31*i+t*3),.19f*cosf(2.f*k+j)));
                V span=tangentTo(d);
                V stem=p-d*.37f*size;
                for(int r=-2;r<=2;r++){
                    float a=r*.617f;
                    V direction=cosf(a)*d+sinf(a)*span;
                    V ortho=cosf(a)*span-sinf(a)*d;
                    float len=size*(1-.19f*abs(r));
                    blade(f,stem,stem+direction*len,stem+.51f*len*direction,ortho*.27f*len,c*.37f,c,c*1.36f);
                }
            }
        }
    }
}
static void MAtwig(Film*f,float t){
    V tip=MAtip(t);
    V root=v(-1.63f,2.8f,-.28f);
    V joint=v(-.77f,2.14f,-.23f);
    V dark=rgb(0x281317),warm=rgb(0x833413);
    twig(f,root,root+X*.56f,joint+Y*.41f,joint,.071f,.027f,dark,warm,13);
    twig(f,joint,joint+X*.261f,tip-X*.126f+Y*.017f,tip,.028f,.0087f,warm,warm*.42f,17);
    RNG s=1247;
    for(int i=0;i<24;i++){
        float u=randf(&s);
        V p=bez(root,root+X*.56f,joint+Y*.41f,joint,u);
        V dir=polar(range(&s,0,Tau));
        V q=p+dir*range(&s,.18f,.58f)-Y*.14f;
        rod(f,p,q,.012f,.0041f,warm,dark);
        V axis=unit(dir-Y*(.66f+.29f*sinf(t*17+i)));
        float radius=range(&s,.17f,.39f);
        maple(f,q+axis*(.83f*radius),axis,tangentTo(axis),radius,blend(rgb(0xab1305),rgb(0xff690c),randf(&s)),true);
    }
}
static void MAbed(Film*f,float t){
    fill(f,rgb(0x06494d));
    RNG s=4189;
    for(int j=0;j<3201;j++){
        float x=range(&s,-2.44f,3.75f),z=range(&s,-4.61f,1.51f);
        float r=range(&s,.033f,.184f);
        V p=v(x,-.283f+range(&s,-.033f,.038f),z);
        V c=blend(rgb(0x064046),rgb(0x729887),randf(&s));
        if(j%11==0)c=rgb(0x9d753c);
        float phi=Tau*randf(&s);
        V ray=project(f,p);
        if(ray.z<.41f||!visible(f,ray,r*f->f/ray.z))continue;
        MApebble(f,p,r,phi,c);
    }
}
// Soft projected shadows on the surface and gravel. Evaluate the seven
// blade envelopes in the moving leaf frame to keep the shadow attached.
static float MAshadow(V point,MAframe leaf,float feather){
    V delta=point-leaf.base;
    if(dp(delta,delta)>.361f)return 0;
    float x=dp(leaf.D,delta),y=dp(leaf.S,delta),shade=0;
    for(int l=-3;l<=3;l++){
        float a=l*.616f+.043f*sinf(7*l);
        float q=(x*cosf(a)+y*sinf(a))/(.516f-.061f*abs(l)-.011f*l*l);
        if(q<0||q>1)continue;
        float r=fabsf(y*cosf(a)-x*sinf(a)-.021f*sq(q)*sinf(l*13));
        float width=(.099f-.012f*abs(l))*powf(sat(sinf(Pi*powf(q,.831f))),.78f);
        shade=hi(shade,curve(width+feather,width-feather,r));
    }
    return shade;
}
@interface Stream : Greenhouse {
    MAframe leaf;
    V impact;
}
@end
@implementation Stream
-(void)water:(float)t{
    Film*f=&F;
    float age=hi(0,t-land);
    Film reflection=*f;
    reflection.eye.y=-f->eye.y;reflection.front.y=-f->front.y;
    reflection.side.y=-f->side.y;reflection.up.y=-f->up.y;
    reflection.image=malloc(sizeof(Q)*f->w*f->h);
    MAautumn(&reflection,t);
    MAtwig(&reflection,t);
    MAsubject(&reflection,leaf,true);
    Film bed=*f;bed.image=f->scratch;
    MAbed(&bed,t);
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        V d=ray(f,x+.5f,y+.5f);
        if(d.y>=-.014f)continue;
        float depth=-f->eye.y/d.y;
        if(depth>=f->image[y*f->w+x].w)continue;
        V p=f->eye+d*depth;
        float u=p.x-.541f*t,w=p.z+.21f*t;
        float low=noise(u*4.18f,w*7.63f);
        float freq=sinf(14*u+17*w+6.41f*t+3*low);
        float band=cosf(23*w-8*u-9*t+4*low);
        float micro=noise(41*u,54*w)-.5f;
        float dx=impact.x-p.x,dz=impact.z-p.z;
        float r=sqrtf(.0001f+dx*dx+dz*dz);
        float wave=r-4.19f*age;
        float wake=.19f*sinf(49*wave)*bump(.09f,.42f,wave)*curve(0,.036f,age)*(1-age*1.87f);
        float h=.054f*freq+.027f*band+.041f*micro;
        float k=.081f*band+.036f*freq+.079f*micro;
        h+=wake*dx/r;k+=wake*dz/r;
        V normal=unit(v(h,1,k)),eye=unit(-d);
        float incident=sat(dp(normal,eye));
        V reflected=normal*(2*incident)-eye;
        float sun=pow8(sat(dp(reflected,f->sun)));
        float shimmer=pow8(pow8(sun));
        float shift=lo(1.9f,1.61f/depth);
        int rx=clampf(x+h*f->f*shift,0,f->w-1),ry=clampf(y-k*f->f*shift,0,f->h-1);
        int bx=clampf(x-.47f*h*f->f*shift,0,f->w-1),by=clampf(y+.34f*k*f->f*shift,0,f->h-1);
        V refl=reflection.image[rx+ry*f->w].xyz;
        V floor=bed.image[bx+by*f->w].xyz;
        float caustic=pow4(sat(1-.73f*fabsf(freq+band+micro)));
        float fresnel=.106f+.61f*pow4(1-incident);
        V c=floor*v(.49f,.91f,1.13f)*(.641f+.79f*caustic);
        c+=rgb(0x034949)*.28f;
        c=blend(c,refl,fresnel);
        c+=rgb(0xffcd58)*(.19f*sun+3.9f*shimmer);
        if(leaf.center.y<.48f){
            float relief=curve(.48f,.053f,leaf.center.y);
            V shadeP=p+f->sun*((leaf.center.y+.049f)/f->sun.y);
            V floorP=p+f->sun*((leaf.center.y+.211f)/f->sun.y);
            float contact=MAshadow(shadeP,leaf,.027f);
            float shadow=MAshadow(floorP,leaf,.089f);
            c*=W-v(.82f,.74f,.61f)*(.78f*contact+.31f*shadow)*relief;
            float arc=len((p-leaf.center)*v(1,0,1));
            c+=rgb(0xffca72)*relief*.051f*bump(.389f,.094f,arc)*sin(67*arc-31*age);
        }
        c+=rgb(0xffcf78)*fabsf(wake)*1.17f;
        f->image[y*f->w+x]=q(c,depth);
    }
    free(reflection.image);
}
-(void)drift:(float)t{
    Film*f=&F;
    RNG s=1176;
    for(int i=0;i<218;i++){
        float u=fract(randf(&s)+t*range(&s,.27f,.78f));
        float phase=range(&s,0,Tau);
        float z=range(&s,-5.12f,-1.72f);
        float x=range(&s,-4.27f,4.61f)+t*.43f+.41f*sinf(11*t+phase);
        V p=v(x,3.64f*(1-u),z);
        V d=driftAxis(8*t+phase,phase,1.6f);
        V c=blend(rgb(0xffd113),rgb(0xdd1809),randf(&s));
        float r=range(&s,.037f,.19f);
        maple(f,p,d,tangentTo(d),r,c,false);
    }
    for(int i=0;i<22;i++){
        V p=v(range(&s,-2.03f,2.84f)+t*.52f,.024f,range(&s,-3.57f,.72f));
        float angle=range(&s,0,Tau)+t;
        float r=range(&s,.048f,.129f);
        V c=blend(rgb(0xcb7411),rgb(0xd6ab49),randf(&s))*.84f;
        if(fabsf(p.z)<.54f)continue;
        maple(f,p,polar(angle),polar(angle+Pi*.5f),r,c,true);
    }
}
-(void)picture:(int)scene at:(float)t{
    [super picture:scene at:t];Film*f=&F;
    leaf=MApose(t);impact=MApose(land).center;
    float plunge=curve(.247f,.826f,t);
    V look=leaf.center+v(.081f*sinf(t*8),.039f-.058f*plunge,0);
    float pitch=.083f+.879f*plunge;
    V side=v(-.069f+.251f*sin(5*t),sinf(pitch),cosf(pitch));
    V eye=look+side*(2.27f+.43f*sinf(Pi*t));
    aim(f,eye,look,26.23f-.98f*plunge,len(eye-leaf.center),.043f-.024f*plunge);
    roll(f,.103f*sinf(t*5));
    f->sun=unit(v(-.417f,.581f,-.829f));
    f->bloom=.128f;f->saturation=1.11f;f->vignette=.89f;
    MAautumn(f,t);
    [self water:t];
    MAtwig(f,t);
    [self drift:t];
    MAsubject(f,leaf,false);
    memcpy(f->scratch,f->image,sizeof(Q)*f->w*f->h);
    RNG s=7212;
    for(int j=0;j<67;j++){
        float u=range(&s,.13f,.88f),k=range(&s,-.61f,.61f);
        int l=(j%7)-3;
        V p=MApalm(leaf,l,u,k);
        float radius=.0017f+.0091f*pow4(randf(&s));
        dew(f,p+leaf.N*radius*.31f,radius,rgb(0xffedc2),rgb(0xff690d));
    }
    if(leaf.water>.001f&&leaf.water<.197f){
        for(int i=0;i<117;i++){
            float a=range(&s,0,Tau),u=leaf.water;
            float d=range(&s,.089f,.254f)+u*range(&s,.39f,1.34f);
            float h=u*range(&s,.67f,2.17f)-u*u*14;
            float size=range(&s,.0011f,.0084f);
            if(h<0)continue;
            V p=impact+polar(a)*d+Y*h;
            dew(f,p,size,rgb(0xfafff3),rgb(0x479d9c));
        }
    }
}
-(void)optical{
    Film*f=&F;RNG s=938;
    for(int j=0;j<1301;j++){
        V p=v(range(&s,-2.63f,3.11f)+f->time*.41f,range(&s,.07f,3.19f),range(&s,-4.1f,-.63f));
        float r=range(&s,.0016f,.0159f);
        float glow=pow4(sat(.61f+.42f*sinf(9*f->time+j)));
        glint(f,p,r,rgb(0xffaf43)*glow*3.17f);
    }
}
@end
