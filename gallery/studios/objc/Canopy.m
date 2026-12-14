#import "Botany.h"
// 12. Into the kelp canopy. Each stipe follows a slow current. Gas bladders
// carry folded, corrugated blades up towards a bright, moving sea surface.
static const float KSsurface=10;
static V KSpoint(V root,float y,float t,float phase){
    float h=sat(y*.11f);
    float swell=.66f*sinf(phase-.67f*y+5.1f*t)+.24f*sinf(y*1.17f-4.31f*t);
    return root+v(h*(.47f+swell)+.11f*sinf(1.53f*y+t*3+phase),y,h*.49f*cosf(phase+3.2f*t-y*.77f));
}
static float KScaustic(V p,float t){
    float a=p.x-.81f*p.z+.11f*p.y;
    float b=p.z+.79f*p.y;
    float band=sinf(a*6.3f+1.44f*cosf(5.4f*b+t*4.82f)+t*3.3f);
    band+=.96f*sinf(5.6f*b+.86f*cosf(3.7f*a-t*3.1f)-t*5.03f);
    return .64f*pow4(sat(1-.98f*fabsf(band)))+.49f*pow4(sat(.49f+.24f*band));
}
static void KSalga(Film*f,V base,float angle,float size,float width,float phase,float light,bool near){
    float t=f->time;
    V right=polar(angle);
    float up=.53f+.19f*sinf(phase+5.84f*t);
    V forward=unit(right+Y*up);
    V s=cross(right,Y);
    V neck=base+forward*.092f*size;
    V start=neck+forward*.119f*size;
    V c=blend(rgb(0x53501a),rgb(0xe29f22),sat(light*.74f));
    V spine=rgb(0x493415)*.67f;
    rod(f,base,neck,.011f*size,.0066f*size,spine,c*.53f);
    rod(f,neck,start,.021f*size,.017f*size,c*.73f,spine);
    bead(f,neck+forward*.042f*size,.043f*size,c*.79f,.087f);
    bead(f,neck+forward*.071f*size,.032f*size,c*.71f,.067f);
    int nx=near?9:3,ny=near?28:10;
    V P[(nx+1)*(ny+1)];Vertex M[(nx+1)*(ny+1)];
    for(int j=0;j<=ny;j++){
        float u=(float)j/ny;
        float wind=phase+u*6.19f-5.68f*t;
        float twist=.83f*sinf(wind*.67f)+.59f*cosf(phase)+.68f*u;
        V axis=unit(forward+Y*(u*.39f+.33f*sinf(wind)));
        V span=turn(s,axis,twist);
        V n=unit(cross(axis,span));
        V mid=start+size*(right*(.913f*u-.092f*u*u)+Y*(u*(.37f+.16f*sinf(wind))+.28f*u*u));
        mid+=size*(s*.089f*sinf(.61f*wind)*u+X*(.127f*u*u));
        mid.y=lo(mid.y,KSsurface-.057f+.018f*sinf(wind));
        float r=width*powf(sat(sinf(Pi*powf(u,.72f))),.62f);
        for(int i=0;i<=nx;i++){
            float k=2.f*i/nx-1;
            float fold=cosf(42*u+phase+3.1f*k+t*4.71f);
            V p=mid+span*(r*k*(1+.112f*fold));
            p+=n*r*(.381f*sq(k)+.269f*fold*k-.17f*fabsf(k));
            P[i+j*(nx+1)]=p;
        }
    }
    for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
        int idx=i+j*(nx+1);
        float u=(float)j/ny,k=2.f*i/nx-1;
        V p=P[idx],n=meshNormal(P,nx,ny,i,j);
        float facing=fabsf(dp(n,f->sun)),rim=pow4(1-fabsf(dp(n,unit(f->eye-p))));
        float striae=.081f*sinf(phase+34*u+fabsf(k)*4-.83f*k);
        float glow=KScaustic(p,t);
        float back=pow4(sat(dp(unit(p-f->eye),f->sun)));
        V olive=blend(rgb(0x383603),rgb(0x8b9128),.72f*u);
        V pigment=blend(olive,rgb(0xf2990d),sat(.19f+.34f*sinf(phase)+.43f*u));
        float lum=light*(.16f+.94f*sq(facing)+striae)*(.62f+.79f*glow+.88f*back);
        pigment=blend(pigment,rgb(0xf9cd67), .33f*pow8(fabsf(k))+.19f*bump(.02f,.34f,k));
        V col=rgb(0x022127)*.48f+pigment*lum;
        col+=rgb(0x99d6a1)*.11f*rim*light;
        M[idx]=vertex(f,p,col);
    }
    grid(f,M,nx,ny,NULL);
}
static void KSstipe(Film*f,V root,float height,float phase,float size,float tint,bool near){
    float t=f->time;
    int n=near?47:29;
    V prev=root;
    RNG s=hashbits((int)(phase*16384));
    V ca=rgb(0x604018)*tint;
    for(int i=0;i<n;i++){
        float h=height*(i+1.f)/n;
        V p=KSpoint(root,h,t,phase);
        float angle=phase+2.5132f*i+bilateral(&s)*.39f;
        float r=size*range(&s,.56f,1.12f);
        float w=r*range(&s,.094f,.179f);
        float light=tint*range(&s,.74f,1.18f)*(.46f+.073f*h);
        V cb=rgb(0x8f6a1c)*(.56f+KScaustic(p,t))*light;
        if(near)stalk(f,prev,p,.024f*size,.025f*size,ca,cb,7);
        else rod(f,prev,p,.023f*size,.024f*size,ca,cb);
        prev=p;ca=cb;
        V q=project(f,p);
        if(q.z<.17f||!visible(f,q,1.83f*r*f->f/q.z))continue;
        KSalga(f,p,angle,r,w,i*4.82f+phase,light,near);
    }
}
static void KSfish(Film*f,V center,V heading,float size,float phase){
    V a=unit(heading),b=unit(cross(a,Y));
    b=turn(b,a,.27f*sinf(phase*.39f));
    V n=unit(cross(b,a));
    float stroke=sinf(phase);
    int nx=26,ny=23;
    Vertex M[(nx+1)*(ny+1)];
    V jet=rgb(0x031528),back=rgb(0x19667b),belly=rgb(0xd5fff3);
    float shimmer=KScaustic(center,f->time);
    float light=.56f+.31f*sinf(phase*.47f)+shimmer*.63f;
    for(int j=0;j<=ny;j++){
        float u=j/(float)ny;
        float radius=size*(.136f*powf(sat(sinf(Pi*powf(u,.732f))),.72f)+.032f*u);
        V c=center+a*((.44f-u)*size)+b*(.12f*size*u*u*sinf(phase-5*u));
        for(int i=0;i<=nx;i++){
            float theta=Tau*i/nx;
            V normal=cosf(theta)*n+sinf(theta)*b;
            V p=c+(n*cosf(theta)+b*.66f*sinf(theta))*radius;
            float spec=pow8(sat(dp(normal,unit(f->sun+unit(f->eye-p)))));
            float stripe=cosf(theta),face=sat(dp(normal,unit(f->eye-p)));
            float edge=pow4(1-face);
            V pigment=blend(rgb(0x28355d),belly,curve(-1.f,-.28f,stripe));
            pigment=blend(pigment,back,curve(-.34f,.22f,stripe));
            if(stripe>.6f)pigment=jet;
            if(u>.17f&&stripe>-.19f)pigment=blend(pigment,jet,.64f*sq(sinf(u*27.4f)));
            if(j==5)pigment*=.49f;
            float silver=bump(-.37f,.24f,stripe);
            float luster=bump(.79f,.26f,face);
            float scale=.89f+.21f*dice(i+299*j);
            V col=pigment*light*scale*(.53f+.32f*face+.82f*sat(dp(normal,f->sun)));
            col+=rgb(0xacf8f1)*(.32f*luster+.91f*silver+.16f*edge)*light*scale;
            col+=rgb(0xd6ffeb)*sq(spec)*1.8f;
            col*=.44f+.56f*curve(1.f,.76f,u);
            M[i+j*(nx+1)]=vertex(f,p,col);
        }
    }
    grid(f,M,nx,ny,NULL);
    V root=center-a*.56f*size+b*(.12f*size*sinf(phase-5));
    V end=root-a*.262f*size+b*(.126f*size*stroke);
    for(int sign=-1;sign<=1;sign+=2){
        V tip=end+n*.192f*size*sign;
        tri(f,vertex(f,root+n*.022f*size*sign,back),vertex(f,tip,jet),vertex(f,blend(root,end,.59f),back));
        V eye=center+a*.307f*size+b*.064f*sign*size+n*.002f*size;
        bead(f,eye,.035f*size,rgb(0x98cbb5),.26f);
        bead(f,eye+.013f*b*size*sign,.028f*size,rgb(0x04141f),.69f);
        V gill=center+a*.122f*size+b*.074f*sign*size-n*.058f*size;
        tri(f,vertex(f,gill,back),vertex(f,gill-Y*.072f*size,back),vertex(f,gill-a*.14f*size+b*.122f*size*sign,jet));
    }
    tri(f,vertex(f,center+n*.124f*size,jet),vertex(f,center+n*.261f*size-a*.142f*size,back),vertex(f,center+n*.102f*size-a*.24f*size,jet));
}
@interface Canopy : Greenhouse
@end
@implementation Canopy
-(void)ceiling:(float)t{
    Film*f=&F;
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        V d=unit(ray(f,x+.5f,y+.5f));
        float radius=(KSsurface-f->eye.y)/hi(.071f,d.y);
        float solar=pow8(sat(dp(d,f->sun)));
        V deep=blend(rgb(0x021634),rgb(0x128d9f),curve(-.27f,1.03f,d.y));
        deep+=rgb(0x28c4b3)*(.13f+.36f*solar);
        V c=deep;
        if(d.y>.17f){
            V p=f->eye+d*radius;
            float u=p.x*.67f,w=p.z*.83f;
            float wide=fbm(1.18f*u+.68f*t,w-.71f*t);
            float grain=noise(9.27f*u+wide+t*1.88f,13.41f*w+wide*3);
            float swell=sinf(w*7+1.83f*wide+1.73f*u+4.6f*t);
            float shape=wide+.18f*grain+.127f*swell;
            float crest=pow4(sat(1-7.2f*fabsf(shape-.644f)));
            float open=curve(.566f,.89f,d.y+.41f*(wide-.5f)+.11f*swell);
            float flare=pow8(sq(solar));
            V sky=blend(rgb(0x036979),rgb(0x91fdf0),sat(shape*.92f-.11f+.36f*open));
            sky+=rgb(0xfeffe1)*((.73f*solar+.43f*open)*crest+2.13f*flare*shape);
            sky+=rgb(0xfffdcf)*sq(sq(flare))*(2.9f+3.7f*crest);
            sky*=.39f+open*.72f+.29f*grain;
            c=blend(deep,sky,curve(.17f,.81f,d.y));
        }
        f->image[y*f->w+x]=q(c,61);
    }
}
-(void)forest:(float)t{
    Film*f=&F;
    RNG s=4132;
    for(int j=0;j<158;j++){
        V root=v(range(&s,-14,14),0,range(&s,-18,-4.34f));
        float h=range(&s,7.41f,9.87f);
        float phase=range(&s,.1f,35.f);
        float scale=range(&s,.63f,1.13f),tint=range(&s,.19f,.53f);
        KSstipe(f,root,h,phase,scale,tint,false);
    }
    for(int j=0;j<40;j++){
        int side=j%2==0?-1:1;
        float z=range(&s,-6,2.61f);
        float x=side*range(&s,1.73f,5.74f);
        V root=v(x,0,z);
        float h=range(&s,8.68f,9.81f),phase=range(&s,0,32.f);
        float scale=range(&s,.81f,1.29f),tint=range(&s,.36f,.94f);
        KSstipe(f,root,h,phase,scale,tint,z>-1);
    }
    KSstipe(f,v(-1.78f,0,1.5f),9.51f,5.16f,1.21f,1.02f,true);
    KSstipe(f,v(1.54f,0,1.8f),9.43f,1.73f,1.32f,.83f,true);
    KSstipe(f,v(-1.9f,0,-.94f),9.81f,9.12f,1.1f,1.06f,true);
    KSstipe(f,v(1.82f,0,-1.42f),9.72f,2.9f,1.19f,.73f,true);
}
-(void)shoal:(float)t{
    Film*f=&F;
    RNG s=89074;
    for(int j=0;j<235;j++){
        bool high=j>119;
        float phase=range(&s,0,Tau);
        float off=range(&s,-3.92f,3.92f);
        float x=(high?(.783f-t)*16:(t-.364f)*18.1f)+off;
        float z=range(&s,-4.12f,-.67f);
        float size=range(&s,.163f,.39f);
        float arc=.72f*x+2.71f*t;
        float y=(high?8.86f:4.91f)+.58f*sinf(arc)+.28f*cosf(3.81f*z)+range(&s,-.86f,.78f)*(1-.039f*off*off);
        if(high){size*=.81f;z-=.37f;y=lo(9.63f,y);}
        if(j%5==0){
            // The near edge of the school cuts across the diver's route.
            x=(high?(.754f-t)*12.4f:(t-.341f)*12.9f)+off*.74f;
            if(high){
                z=-.41f+.49f*sinf(phase);
                y=7.68f+.38f*sinf(.68f*x+2.29f*t)+.53f*cosf(phase);
            }else{
                z=.29f+.53f*sinf(phase);
                y=4.31f+.42f*sinf(.45f*x+1.96f*t)+.67f*cosf(phase);
            }
            size*=1.71f;
        }
        V p=v(x,y,z);
        V forward=v(1,.11f+.32f*cosf(arc),.19f*sinf(phase+7*t))*(high?-1.f:1.f);
        V a=project(f,p);
        if(!visible(f,a,size*f->f/a.z))continue;
        KSfish(f,p,forward,size,t*88.f+phase);
    }
}
-(void)light:(float)t{
    Film*f=&F;
    V sun=project(f,f->eye+f->sun*30);
    float aspect=f->h;
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        Q*d=f->image+y*f->w+x;
        float depth=d->w;
        float dx=x-sun.x,dy=y-sun.y;
        float r2=(dx*dx+dy*dy)/(aspect*aspect);
        float energy=1/(1+3.81f*r2);
        float distance=lo(depth,14);
        if(depth<40){
            float mist=1-1/(1+.034f*sq(distance));
            V fog=blend(rgb(0x052843),rgb(0x15948d),energy*.69f+.18f*(1-(float)y/f->h));
            d->xyz=blend(d->xyz*blend(W,v(.29f,.75f,.89f),sat(depth*.117f)),fog,mist);
        }
        float noise0=dice(x+y*f->w);
        float ray=0;
        for(int j=0;j<12;j++){
            float u=.063f+.925f*(j+noise0)/12;
            int xi=sun.x+dx*u,yi=sun.y+dy*u;
            if(xi<0||yi<0||xi>=f->w||yi>=f->h)continue;
            float z=f->image[xi+f->w*yi].w;
            ray+=curve(2.9f,23.f,z);
        }
        float ang=atan2f(dy,dx);
        float light=.53f+.35f*sinf(ang*27+t)+.13f*sinf(119*ang+5*t);
        float shaft=ray/12*light*energy*curve(.046f,.69f,sqrtf(r2));
        f->scratch[y*f->w+x]=q(B,shaft);

        d->xyz+=rgb(0xfdf4ce)*.091f*sq(energy)*sq(energy);
    }
    for(int y=1;y<f->h-1;y++)for(int x=1;x<f->w-1;x++){
        Q*d=f->image+y*f->w+x;
        Q*s=f->scratch+y*f->w+x;
        float ray=s->w;
        for(int j=-f->w;j<=f->w;j+=f->w)ray+=s[j-1].w+s[j].w+s[j+1].w;
        d->xyz+=rgb(0x79ffda)*ray*.063f*curve(.63f,3.14f,d->w);
    }
}
-(void)picture:(int)scene at:(float)t{
    [super picture:scene at:t];Film*f=&F;
    float climb=.33f*t+.67f*curve(-.08f,1.14f,t);
    V eye=v(-.31f+.57f*t+.11f*sinf(t*6),1.04f+5.6f*climb,3.74f-3.65f*t);
    V target=eye+v(.173f*cosf(t*5.7f),.359f+1.378f*climb,-1);
    aim(f,eye,target,64.3f,2.67f,.0022f);
    roll(f,.071f*sinf(4.97f*t));
    f->sun=unit(v(.218f,.811f,-.62f));
    f->bloom=.119f;
    f->vignette=.91f;
    f->saturation=1.14f;
    [self ceiling:t];
    [self forest:t];
    [self shoal:t];
    [self light:t];
    memcpy(f->scratch,f->image,sizeof(Q)*f->w*f->h);
    RNG s=134;
    for(int j=0;j<469;j++){
        float column=(j%4==0?-.82f:j%4==1?1.32f:j%4==2?-.31f:.72f);
        float depth=(j%4==0?1.21f:j%4==1?-.81f:j%4==2?-3.87f:-2.61f);
        float y=9.96f*fract(randf(&s)+t*range(&s,.92f,1.41f));
        float r=.006f+.039f*pow4(randf(&s));
        float x=column+.15f*y*sinf(.49f*y+depth+t*2.25f)+bilateral(&s)*.061f;
        V p=v(x,y,depth+bilateral(&s)*.21f);
        if(project(f,p).z<.68f)continue;
        dew(f,p,r,rgb(0xe5fff2),rgb(0x055368));
    }
}
-(void)optical{
    Film*f=&F;
    RNG s=838;
    for(int i=0;i<8117;i++){
        V p=v(range(&s,-6,6),range(&s,0,10),range(&s,-9,4));
        p+=v(.41f*f->time,.68f*f->time,.21f*sinf(4*f->time+i));
        float r=range(&s,.00091f,.0067f),power=range(&s,.16f,1.26f);
        if(project(f,p).z<.29f)continue;
        glint(f,p,r,rgb(0x91ebc5)*power);
    }
}
@end
