#import "Botany.h"
// 06. The curve of the growing tip is integrated by arclength so that releasing
// curvature moves the developing leaves without stretching the stem.
enum {FN=248};
typedef struct {V p,tangent,normal;float radius;} Knot;
static float FFstart(float t){
    float x=sat((t+.073f)/1.035f);
    return .343f+.657f*smooth(x);
}
static void FFsolve(Knot *K,float t,float seed,float scale,V base,V xp){
    float reveal=FFstart(t);
    float length=3.42f,pitch=.038f,tip=.037f;
    float a=sqrtf(sq(tip)+2*length*pitch*(1-reveal));
    V p=base;
    for(int j=0;j<=FN;j++){
        float u=(float)j/FN;
        float angle=hi(0,(a-sqrtf(sq(tip)+2*pitch*length*(1-u)))/pitch);
        angle+=-.25f+.66f*u*u*reveal+.11f*sinf(seed+4.41f*u+t*5.72f)+.34f*curve(.69f,1,u);
        V tangent=Y*cosf(angle)+xp*sinf(angle),normal=xp*cosf(angle)-Y*sinf(angle);
        if(j>0)p+=unit(tangent+K[j-1].tangent)*(scale*length/FN);
        float radius=scale*(.017f+.026f*(1-u)+.018f*curve(-.1f,.07f,u-reveal))*curve(1.035f,.954f,u);
        K[j]=(Knot){p,tangent,normal,radius};
    }
}

@interface Fiddlehead : Greenhouse {
    Knot main[FN+1];
    float release;
    V green,glowCol;
    Q drops[350];
    int dewCount;
}
@end
@implementation Fiddlehead
-(void)atmosphere:(float)t {
    Film*f=&F;
    float incline=.3f+.13f*t;
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        float u=(float)x/f->w,h=(float)y/f->h;
        float n=fbm(3*u+t*.25f,h*1.9f);
        float fog=pow4(sat(1-sq(u-.71f)-sq(h+.16f)-.18f*n));
        float shafts=noise((u+h*incline+t*.043f)*11.7f,2)+sq(noise((u+h*incline+.07f*t)*29,7));
        V c=blend(rgb(0x091512),rgb(0x34283d),sat(n+.13f-h*.34f));
        c+=rgb(0x9082b1)*sq(n)*.113f+rgb(0xf0a1bd)*fog*shafts*.29f;
        c+=rgb(0x388063)*.041f*sq(noise(8*u,6*h));
        f->image[y*f->w+x]=q(c,62);
    }
    RNG s=326;
    for(int i=0;i<228;i++){
        float u=range(&s,-.14f,1.18f)+.094f*t;
        float h=range(&s,-.24f,1.09f)+.072f*t;
        float r=range(&s,.014f,.085f)*f->h;
        float glow=.066f*pow8(sat(.59f+.41f*sinf(7*t+i)))+.21f*pow8(randf(&s));
        V c=blend(rgb(0xffad58),rgb(0xaf85cb),randf(&s));
        shine(f,v(u*f->w,h*f->h,12),r,c*glow,.77f);
    }
}
-(void)frond:(Knot*)K scale:(float)scale xp:(V)xp tint:(V)tint hero:(BOOL)hero phase:(float)phase {
    Film*f=&F;float t=f->time;
    V transverse=cross(xp,Y);
    enum {nr=14};
    Vertex M[(FN+1)*(nr+1)];
    for(int j=0;j<=FN;j++){
        float h=(float)j/FN;
        Knot k=K[j];
        for(int i=0;i<=nr;i++){
            float angle=Tau*i/nr;
            V n=transverse*cosf(angle)+k.normal*sinf(angle);
            float light=sat(.35f+.77f*dp(n,f->sun));
            float sheen=pow8(sat(dp(n,unit(unit(f->eye-k.p)+f->sun))));
            float fiber=.78f+.19f*sinf(angle*5+phase)+.23f*dice(j*17+i);
            V color=tint*(.36f+1.2f*light)*fiber;
            color+=glowCol*sq(sat(dp(-n,f->sun)))*(.18f+.13f*h);
            color+=v(.13f,.31f,.017f)*(sheen+.19f*pow4(sinf(angle*2)));
            color=blend(color,rgb(0xd7cc39)*(.66f+.38f*light),curve(.8f,1.f,h)*.61f);
            M[i+j*(nr+1)]=vertex(f,k.p+n*k.radius,color*(hero?1.f:.49f));
        }
    }
    grid(f,M,nr,FN,NULL);
    RNG s=852;
    if(hero||phase<2.1f)for(int j=1;j<=FN;j++){
        Knot k=K[j];
        float u=(float)j/FN;
        int n=hero?24:13;
        for(int i=0;i<n;i++){
            float angle=range(&s,0,Tau);
            V dir=transverse*cosf(angle)+k.normal*sinf(angle);
            V root=k.p+dir*k.radius;
            float w=range(&s,.00048f,.00141f);
            float h=range(&s,.004f,.017f)+.021f*curve(-.072f,.28f,u-release);
            V mid=root+dir*h*.69f+k.tangent*range(&s,-.32f,.20f)*h;
            V tip=root+dir*h+k.tangent*h*range(&s,-1.77f,.67f)+cross(k.tangent,dir)*h*range(&s,-.4f,.91f);
            V col=blend(rgb(0x9d5c19),rgb(0xffd882),randf(&s))*.72f;
            if(i%6==0){
                V tangent=unit(cross(k.tangent,dir));
                blade(f,root,tip,mid,tangent*.0041f,col*.31f,col,col*.94f);
            }else{
                V p0=root;
                for(int frame=1;frame<=4;frame++){
                    float h=frame*.25f;
                    V p=bez2(root,mid,tip,h);
                    rod(f,p0,p,w*(1-.62f*h),w*(1-.7f*h),col*(.56f+.67f*h),col*(.63f+.72f*h));
                    p0=p;
                }
            }
        }
        if(hero&&dice(j+911)<.25f){
            V p=k.p+unit(f->eye-k.p)*(k.radius+.0021f);
            drops[dewCount++]=q(p,range(&s,.002f,.009f));
        }
    }
    int pairs=27;
    for(int j=0;j<pairs*2;j++){
        float h=.195f+.786f*(j+.5f)/(pairs*2);
        Knot k=K[(int)(h*FN)];
        float opening=curve(-.043f,.164f,release-h);
        float dist=(.091f+powf(sat(sinf(Pi*powf(h,.61f))),.89f))*scale;
        int side=(j%2)?1:-1;
        float a=phase+1.303f*j;
        V lateral=transverse*(float)side;
        V axis=unit(lateral*(.52f+.52f*opening)+k.tangent*(.76f-.49f*opening)+k.normal*(.09f+.26f*sinf(a+3*t)));
        V perp=unit(cross(axis,k.normal));
        if(dp(perp,k.tangent)<0)perp=-perp;
        float length=dist*(.104f+.839f*opening)*(.91f+.14f*dice(j));
        V foot=k.p+axis*(.24f*k.radius);
        V bend=foot+axis*(length*.43f)+k.tangent*(.19f*length);
        V tip=foot+axis*length+k.tangent*(.22f*length*opening)+k.normal*(.13f*length*sinf(a+t*7));
        V color=blend(tint,rgb(0xd7cc28),.067f+.38f*sq(h));
        color*=(.68f+.36f*dice(j*3191))*(side<0?.81f:1.01f);
        color*=hero?1.f:.41f;
        int pinnae=hero?19:10;
        V p0=foot;
        for(int m=1;m<=pinnae;m++){
            float r=(float)m/pinnae;
            V now=bez2(foot,bend,tip,r);
            V tangent=unit(now-p0);
            float width=dist*(.003f+.0061f*(1-r));
            rod(f,p0,now,width,width*.95f,color*.57f,color*.87f);
            for(int d=-1;d<=1;d+=2){
                V local=unit(tangent*(.49f+.49f*r)+perp*(float)d);
                float swing=.39f+.13f*sinf(4*t+a+5*r);
                float w=length*(.044f+.103f*sinf(Pi*powf(r,.68f)));
                V end=now+local*w+k.normal*(w*swing);
                V side0=tangent*(.021f*length);
                V mid=blend(now,end,.51f)+k.normal*(w*.19f);
                float shine=pow4(sat(1.06f-fabsf(dp(local,f->sun))));
                V dye=color*(.31f+.34f*r+.49f*shine)*(d<0?.87f:1.17f);
                if(hero){
                    V A=now,C=end;
                    Vertex mesh[3*8];
                    for(int row=0;row<=7;row++){
                        float u=row/7.f;
                        V pt=bez2(A,mid,C,u);
                        V span=side0*((.18f+.84f*sinf(Pi*u))*(1+.2f*sinf(21*u)));
                        V g=blend(dye*.34f,dye*1.47f,u)*(.87f+.18f*noise(29*u,7*r));
                        mesh[3*row]=vertex(f,pt-span,g*.59f);
                        mesh[3*row+1]=vertex(f,pt+k.normal*(.008f*length),g*1.36f);
                        mesh[3*row+2]=vertex(f,pt+span,g*.88f);
                    }
                    grid(f,mesh,2,7,NULL);
                    if(length>.18f){
                        for(int n0=0;n0<7;n0++)
                            strand(f,mesh[3*n0+1].p,mesh[3*n0+4].p,.41f,.26f,dye*1.95f,dye*1.47f,.77f);
                    }
                    if(m%10==0&&d==1)drops[dewCount++]=q(mid+k.normal*.001f,.007f*length);
                }else blade(f,now,end,mid,side0*1.8f,dye*.42f,dye,dye);
            }
            p0=now;
        }
    }
}
-(void)picture:(int)scene at:(float)t{
    [super picture:scene at:t];Film*f=&F;
    release=FFstart(t);dewCount=0;
    green=rgb(0x468919);glowCol=rgb(0xe6b91f);
    V xp=X;
    FFsolve(main,t,2,1,B,xp);
    float unwind=curve(.04f,.98f,t);
    V target=blend(v(.16f,1.229f,0),v(-.036f,2.311f,0),unwind);
    target+=Y*(.216f*sinf(unwind*Pi)+.066f*bump(.199f,.26f,t));
    float yaw=.12f+1.17f*unwind;
    V eye=target+v(-sinf(yaw),.12f-.17f*unwind,cosf(yaw))*(3.29f+.89f*unwind);
    aim(f,eye,target,23.96f+13.56f*unwind,len(eye-target)-.083f,.040f);
    roll(f,-.25f-.23f*unwind);
    f->sun=unit(v(.24f,.74f,-1));
    f->bloom=.127f;f->vignette=1.13f;f->saturation=.98f;
    [self atmosphere:t];
    RNG s=409;
    for(int j=0;j<18;j++){
        Knot k[FN+1];
        float a=range(&s,-.54f,1.52f),h=range(&s,.43f,1.23f),phase=range(&s,0,6);
        V point=v(range(&s,-2.83f,4.61f),-.24f,range(&s,-3.94f,-1.12f));
        V axis=polar(a);
        FFsolve(k,.53f+.16f*t,phase,h,point,axis);
        [self frond:k scale:h xp:axis tint:rgb(0x1b563a)*.37f hero:NO phase:phase];
    }
    lens(f);
    for(int i=0;i<f->w*f->h;i++){f->image[i].w=72;f->image[i].xyz*=.57f;}
    for(int i=0;i<3;i++){
        Knot second[FN+1]; float u=(float)i/2;
        V plane=polar(.26f+.17f*i);
        V pt=i==0?v(1.5f,-.21f,-1.32f):i==1?v(.51f,-.72f,-1.82f):v(1.2f,-.97f,-.82f);
        FFsolve(second,-.14f+.705f*t+.059f*u,.6f+u*4,1.026f-.181f*u,pt,plane);
        [self frond:second scale:1 xp:plane tint:rgb(0x347d44) hero:NO phase:i];
    }
    f->iris=f->h*.0124f;
    lens(f);
    for(int i=0;i<f->w*f->h;i++){f->image[i].w=72;}
    f->iris=f->h*.0061f;
    [self frond:main scale:1 xp:xp tint:green hero:YES phase:2];
    pocketLight(f,.065f,.5f);
    memcpy(f->scratch,f->image,sizeof(Q)*f->w*f->h);
    for(int i=0;i<dewCount;i++)
        dew(f,drops[i].xyz,drops[i].w,rgb(0xffe7bd),rgb(0xb9e451));
    for(int i=0;i<410;i++){
        float x=range(&s,-2,2),y=range(&s,.15f,3.7f),z=range(&s,-1.79f,.98f);
        V p=v(x-.32f*t,y+.67f*t+.07f*sinf(7*t+i),z);
        float a=pow4(sat(.49f+.51f*sinf(t*6.3f+i)));
        glint(f,p,range(&s,.001f,.005f),rgb(0xffc655)*(2.1f*a));
    }
}
@end
