// The Rose Court
// Two rotations, an articulated figure, a pleated base skirt and four separate
// curling flounces. All coordinates in the choreography are metres.
// dispatch clean 0 0
// dispatch silk 768 297
// dispatch stitch 768 297
// dispatch portrait 0 0
// dispatch grading 0 0
#define WD 768
#define HT 297
#define VERT (WD*HT)
#define FKEY 524288u
#define EYEH 1.138f
#define D 5.78f
#define FOCAL 2.256f
#define GROUND .317f
#define HORIZ (GROUND-EYEH*FOCAL/D)
#define SCARLET V3(.759f,.021f,.059f)
#define OLDGOLD V3(1.042f,.657f,.171f)
#define BARK V3(.102f,.038f,.041f)
float strokeR(float f,float r,float px){return ss(r+px*.54f,r-px*.54f,fabs(f));}
float wrapR(float x,float period){return x-period*floor(x/period+.5f);}
float2 dressProject(float3 q){
    return V2(q.x,EYEH-q.y)*(FOCAL/(D+q.z))+V2(0.f,HORIZ);
}
float3 turn(float3 p,float a){p.xz=rot(p.xz,a);return p;}
float softenStart(float u,float dur){
    float a=sat(u/dur);
    return dur*a*a*a*(1.f-.5f*a)+fmax(0.f,u-dur);
}
float waltz(float t){
    float u=clamp(t-1.5f,0.f,3.f);
    float h=(softenStart(u,.42f)-softenStart(u-2.58f,.42f))/2.58f;
    return 2.f*TAU*h;
}
float tension(float t){return ss(1.522f,2.184f,t)*ss(5.293f,4.263f,t);}
float elevation(float t){
    float spin=tension(t);
    return .029f*spin-.031f*gaussian((t-1.37f)/.26f)-.024f*gaussian((t-4.63f)/.20f)+.005f*sin(t*5.07f);
}
float3 centerOfMass(float t){
    float spin=tension(t);
    return V3(-.085f+.061f*spin+.012f*sin(t*3.2f),.923f+elevation(t),.093f+.023f*sin(1.48f*t));
}
float3 bodice(float3 hip,float y,float t){
    float f=(y-hip.y)/.51f;
    return V3(hip.x+f*(.012f+.018f*cos(2.5f*t)),y,hip.z-.037f*f-.019f*sin(f*PI));
}
// Base panel and four physically distinct gathered tiers.
float3 skirtPoint(float a,float v,int tier,float t){
    float3 hip=centerOfMass(t);
    float delay=tier<0?.0f:.047f*tier;
    float clock=t-delay;
    float spin=tension(clock);
    float settle=fmax(clock-4.45f,0.f);
    float recoil=sin(9.18f*settle)*exp(-2.32f*settle);
    float s=tier<0?v:(.184f+.184f*tier+.252f*v);
    float tSpin=waltz(t);
    float lag=(.74f*spin+.33f*recoil)*s;
    float beta=a+tSpin-lag;
    float g=a-.42f*s+.16f*spin*s;
    float fluting=.047f*sin(12.f*g+.37f*sin(3.f*a))+.019f*cos(23.f*g+2.24f*s)+.013f*sin(7.f*a-6.f*s+.71f*t);
    float scallop=sin(4.f*a+1.63f*t-.87f*s)+.44f*cos(7.f*a+6.f*s-1.31f*t);
    float radial=mix(.132f+.315f*pow(s,1.27f),.13f+1.063f*pow(s,.87f),spin);
    radial+=fluting*s*(1.f-.49f*spin)+(.026f*spin+.027f*recoil)*s*scallop;
    radial+=.067f*ss(.021f,.144f,s)*ss(.78f,.213f,s)*(1.f-spin);
    float drop=mix(.862f*s,.34f*sqrt(s)+.079f*s,spin);
    drop+=spin*(.064f*scallop+.39f*fluting)*s+.029f*recoil*s;
    if(tier>=0){
        float rip=sin(25.f*a+1.87f*tier-1.63f*v)+.44f*sin(44.f*a+.53f*tier+.85f*v);
        float undercut=.099f*sin(1.77f*v)+.037f*v*rip;
        radial+=undercut*(1.f-.36f*spin)+.04f*spin*v;
        drop+=.014f*(float)tier*.42f-.037f*sin(PI*v)+.020f*rip*v;
        drop-=.035f*spin*v;
        if(tier==3)drop-=.037f*v;
    }
    float3 top=bodice(hip,hip.y+.128f,t);
    float3 q=V3(mix(top.x,hip.x,s)+cos(beta)*radial,top.y-drop,mix(top.z,hip.z,s)+sin(beta)*radial);
    q.x+=.041f*recoil*s;
    q.y=fmax(.067f,q.y);
    
    // Pivots at the planted toe. The lower hem trails by the material angle above.
    q.xz+=turn(V3(mix(top.x,hip.x,s),0,mix(top.z,hip.z,s)),tSpin).xz-V2(mix(top.x,hip.x,s),mix(top.z,hip.z,s));
    return q;
}
typedef struct {float3 xyz,right,up;float size;} Petal;
Petal petal(int k,float t){
    float r=hash(k+773),q=hash(k+332),j=hash(k+7741),b=hash(k+741);
    float start=1.19f+1.048f*j;
    float u=sat((t-start)/(2.56f+1.21f*r));
    float flight=ss(0.f,.32f,u)*ss(1.f,.524f,u);
    float angle=TAU*b+(.78f+.58f*q)*TAU*ss(.0f,1.f,u);
    float R=.57f+1.12f*q+.24f*sin(2.8f*u+j*5.8f)+.29f*u+.29f*flight;
    float y=.014f+flight*(.19f+1.45f*r+.17f*sin(t*4.6f+b*TAU))+.19f*sin(PI*u);
    float pitch=1.46f+sin(PI*u)*sin(5.81f*t+q*TAU)*1.91f;
    float spin=1.69f*b*TAU+ss(.02f,.98f,u)*(14.86f+1.2f*j);
    Petal P;
    P.xyz=V3(R*cos(angle),y,.114f+R*sin(angle));
    P.right=turn(V3(1,0,0),spin);
    P.up=turn(V3(0,cos(pitch),sin(pitch)),spin);
    P.size=.018f+.027f*hash(k+53);
    return P;
}
STAGE(clean){
    PIXEL;
    ((global uint4*)A)[idx]=(uint4)(0xffffffffu);
}
STAGE(silk){
    int i=get_global_id(0),j=get_global_id(1),k=i+WD*j;
    int tier=j/45-1;
    float3 q;
    float u,v;
    if(j<225){
        u=(float)i/(WD-1);v=(float)(j%45)/44.f;
        q=skirtPoint(u*TAU,v,tier,t);
    }else{
        int id=i/16+48*((j-225)/12);
        u=(float)(i%16)/15.f;v=(float)((j-225)%12)/11.f;
        Petal pet=petal(id,t);
        float width=sqrt(fmax(.0001f,1.f-sq(2.f*v-1.f)))*(.48f+.42f*v);
        float x=(u*2.f-1.f)*width;
        float y=v*2.f-1.f-.18f*gaussian(x/.23f)*pow(v,3.f);
        float3 N=cross(pet.right,pet.up);
        q=pet.xyz+pet.size*(x*pet.right+y*pet.up+.46f*(x*x-.41f*y*y)*N);
        if(id>=119)q=V3(6.f,0,0);
        tier=id+8;
    }
    float2 screen=dressProject(q)*H+.5f*V2(W,H);
    scratch[k]=V4(q,(float)tier);
    scratch[k+VERT]=V4(screen,u,v);
}
void drawPanel(global uint* buf,int W,int H,float2 a,float2 b,float2 c,float za,float zb,float zc,uint face,int back){
    float2 low=fmin(a,fmin(b,c)),hi=fmax(a,fmax(b,c));
    int x0=max(0,(int)floor(low.x)),x1=min(W-1,(int)ceil(hi.x));
    int y0=max(0,(int)floor(low.y)),y1=min(H-1,(int)ceil(hi.y));
    if(x1<x0 || y1<y0)return;
    float2 e=b-a,f=c-a;float det=dot(e,perp(f));
    if(fabs(det)<1.e-10f)return;
    float2 m=perp(f)/det,n=-perp(e)/det;
    for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
        for(int pass=back?3:0;pass<(back?4:3);pass++){
            float2 o=pass==0?V2(.168,.239):pass==1?V2(.477,.817):pass==2?V2(.84,.476):V2(.50,.50);
            float2 d=V2(x,y)+o-a;
            float u=dot(d,m),v=dot(d,n);
            if(u>=-.00001f && v>=-.00001f && u+v<=1.00001f){
                float depth=za+(zb-za)*u+(zc-za)*v;
                uint key=convert_uint_sat(clamp(1333.f*(depth+3.f),0.f,8190.f))*FKEY+face;
                atomic_min(buf+4*(y*W+x)+pass,key);
            }
        }
    }
}
STAGE(stitch){
    int i=get_global_id(0),j=get_global_id(1),k=i+WD*j;
    int a=j<225?i:i%16,b=j<225?j%45:(j-225)%12;
    int m=j<225?WD:16,n=j<225?45:12;
    float3 U=scratch[k+(a<m-1)].xyz-scratch[k-(a>0)].xyz;
    float3 V=scratch[k+WD*(b<n-1)].xyz-scratch[k-WD*(b>0)].xyz;
    scratch[k+2*VERT]=V4(normalize(cross(U,V)),0.f);
    if(a==m-1 || b==n-1)return;
    int v[4]={k,k+1,k+WD,k+WD+1};
    float2 P[4],Q[4];float Z[4];
    for(int m=0;m<4;m++){
        int h=v[m];float3 q=scratch[h].xyz;
        P[m]=scratch[h+VERT].xy;
        q.y=-q.y;Q[m]=dressProject(q)*H+.5f*V2(W,H);
        Z[m]=q.z;
    }
    drawPanel((global uint*)A,W,H,P[0],P[1],P[2],Z[0],Z[1],Z[2],k*2,0);
    drawPanel((global uint*)A,W,H,P[3],P[2],P[1],Z[3],Z[2],Z[1],k*2+1,0);
    drawPanel((global uint*)A,W,H,Q[0],Q[1],Q[2],Z[0],Z[1],Z[2],k*2,1);
    drawPanel((global uint*)A,W,H,Q[3],Q[2],Q[1],Z[3],Z[2],Z[1],k*2+1,1);
}
float3 courtyardSun(){return normalize(V3(-.79f,.98f,-.36f));}
float3 clothColor(uint key,global float4* data,float2 uv,float t,int mirror,int W,int H){
    uint face=key%FKEY;
    int k=face/2,a=k+(face&1)*(WD+1),b=(face&1)?k+WD:k+1,d=(face&1)?k+1:k+WD;
    float4 U=data[VERT+a],V=data[VERT+b],J=data[VERT+d];
    if(mirror){
        float3 q=data[a].xyz;q.y=-q.y;U.xy=dressProject(q)*H+.5f*V2(W,H);
        q=data[b].xyz;q.y=-q.y;V.xy=dressProject(q)*H+.5f*V2(W,H);
        q=data[d].xyz;q.y=-q.y;J.xy=dressProject(q)*H+.5f*V2(W,H);
    }
    float2 va=V.xy-U.xy,vb=J.xy-U.xy,q=uv-U.xy;
    float inv=1.f/dot(va,perp(vb));
    float i=dot(q,perp(vb))*inv,j=-dot(q,perp(va))*inv;
    float4 attr=U+(V-U)*i+(J-U)*j;
    float4 pos=(1.f-i-j)*data[a]+i*data[b]+j*data[d];
    float3 n=normalize((1.f-i-j)*data[2*VERT+a].xyz+i*data[2*VERT+b].xyz+j*data[2*VERT+d].xyz);
    float3 eye=normalize(V3(0,mirror?-EYEH:EYEH,-D)-pos.xyz);
    if(dot(eye,n)<0.f)n=-n;
    int tier=(int)round(data[a].w);
    float u=attr.z,v=attr.w;
    float3 sun=courtyardSun();
    float diffuse=sat(.18f+.81f*dot(n,sun));
    float rim=pow(sat(1.f-dot(n,eye)),2.8f);
    float spec=pow(sat(dot(n,normalize(eye+sun))),21.f);
    if(tier>=8){
        float3 dye=mix(V3(.664,.022,.081),V3(1.108,.231,.316),hash(tier+724));
        return dye*(.61f+.48f*diffuse+.18f*v)+V3(.26,.086,.073)*rim;
    }
    float twist=TAU*u;
    float occl=tier<0?.56f:mix(.61f,1.f,ss(.02f,.61f,v));
    float3 satin=mix(V3(.199,.008,.044),V3(.913,.047,.073),diffuse*.83f+.14f);
    satin*=occl*(.93f+.07f*sin(29.f*twist+.7f*v));
    satin+=V3(.248f,.024f,.026f)*rim+V3(.332,.137,.091)*spec;
    if(tier>=0){
        float gold=ss(.943f,.956f,v);
        gold=fmax(gold,strokeR(v-.901f,.012f,.007f));
        float filigree=strokeR(v-.829f-.038f*sin(96.f*twist),.007f,.014f);
        float3 edging=OLDGOLD*(.64f+.54f*diffuse)+V3(.54,.42,.19)*(spec+rim*.44f);
        satin=mix(satin,edging,fmax(gold,.66f*filigree));
    }
    return satin;
}
float3 garden(float2 p,float t){
    float2 u=p+V2(.002f*sin(t*2.4f+p.y*8),0);
    float foliage=fbm(u*V2(12.f,8.5f))+.18f*noise(u*83.f);
    float crowns=ss(.328f,.733f,foliage+.48f*(fabs(p.x)-.15f)+.43f*(p.y+.14f));
    float3 sky=mix(V3(.79,.882,.847),V3(1.143,.942,.687),ss(-.47f,-.081f,p.y));
    float3 trees=mix(V3(.111,.264,.17),V3(.739,.812,.447),ss(.27f,.879f,foliage));
    float oranges=ss(.759f,.92f,noise(u*V2(48.4f,48.f)));
    trees+=V3(.49,.213,.022)*oranges;
    return mix(sky,trees,crowns*.84f);
}
float3 arcade(float2 p,float t,int mirror,float px){
    float3 c=garden(p,t);
    if(!mirror && p.y>HORIZ+.025f){
        float depth=FOCAL*EYEH/(p.y-HORIZ)-D;
        float3 patio=mix(V3(.736,.575,.39),V3(1.113,.914,.671),ss(.22f,.71f,noise(V2(p.x*17.f,depth*.82f))));
        patio*=.87f+.12f*sin(depth*2.77f+.12f);
        c=mix(c,patio,ss(27.f,20.f,depth));
    }
    for(int k=3;k>=0;k--){
        float Z=4.94f+k*3.78f;
        float sc=(Z+D)/FOCAL;
        float x=p.x*sc;
        float y=(EYEH-(p.y-HORIZ)*sc)*(mirror?-1.f:1.f);
        if(y<0.f)continue;
        float cell=wrapR(x,2.264f);
        float col=1.132f-fabs(cell);
        float2 arch=V2(cell,y-1.607f);
        float r=length(arch);
        float a=atan2(cell,arch.y);
        float edge=(y>1.607f?r:fabs(cell))-.901f;
        float mm=sc*px;
        float light=.59f+.36f*ss(.82f,-.63f,cell);
        float mottled=fbm(V2(x*1.7f,y*2.2f)+3.5f*k)-.5f;
        float grain=noise(V2(65.f*x,65.f*y))-.5f;
        float3 cream=V3(1.06,.877,.624)+.116f*mottled+.043f*grain;
        float3 red=V3(.665,.221,.149)+.154f*mottled+.041f*grain;
        float3 stone=V3(.92,.718,.486)+.139f*mottled;
        float3 bone=cream*light;
        float3 shading=V3(.224,.097,.066);
        float mask=0.f;
        if(y>1.569f){
            mask=ss(-mm,mm,edge);
            float sector=a*10.50f;
            float three=step(1.f,sector-2.f*floor(.50f*sector));
            float3 block=mix(cream,red,three);
            block*=.97f-.32f*strokeR(wrapR(sector,1.f),.009f,mm*8.f);
            bone=mix(block,stone,ss(.197f,.207f,edge));
            bone*=.68f+.38f*ss(.93f,-.51f,cell)+.094f*sin(9.1f*cell);
            bone=mix(bone,shading,strokeR(edge-.029f,.017f,mm)*.87f);
            bone=mix(bone,OLDGOLD,strokeR(edge-.043f,.0065f,mm));
            bone=mix(bone,shading,strokeR(edge-.20f,.011f,mm)*.87f);
            bone+=cream*(.33f*strokeR(edge-.229f,.015f,mm));
            if(edge>.23f && y<2.749f){
                float2 pattern=V2(wrapR(cell,.138f),wrapR(y,.138f));
                float star=fmin(fabs(length(pattern)-.044f),fabs(fabs(pattern.x)+fabs(pattern.y)-.062f));
                bone+=V3(.157,.147,.118)*strokeR(star,.004f,mm);
            }
            if(y>2.765f){
                bone=stone+.081f*cos((y-2.73f)*97.f);
                bone=mix(bone,shading,strokeR(y-2.773f,.023f,mm));
                bone+=OLDGOLD*.41f*strokeR(y-2.815f,.008f,mm);
            }
        }else{
            float capital=ss(1.36f,1.572f,y)+ss(.286f,.051f,y);
            float cap=.105f+.086f*capital+.025f*strokeR(y-1.427f,.023f,.014f)+.043f*step(1.516f,y);
            float radius=col/cap;
            mask=ss(cap+mm,cap-mm,col);
            float nx=cell>0.f?-radius:radius;
            float sunlight=.64f+.34f*sqrt(sat(1.f-radius*radius))-.36f*nx;
            bone=cream*sunlight*(.976f+.031f*sin(nx*26.6f));
            if(y<.178f || y>1.495f)bone*=.77f+.24f*cos(83.2f*y);
            float ornament=fmax(strokeR(y-1.435f,.014f,mm),strokeR(y-.231f,.019f,mm));
            bone=mix(bone,OLDGOLD*sunlight,ornament);
            bone=mix(bone,shading,strokeR(y-.047f,.041f,mm)*.65f);
            bone+=cream*.22f*strokeR(y-1.532f,.009f,mm);
        }
        bone=mix(bone,V3(.991,.849,.676),k*.133f);
        c=mix(c,bone,mask);
    }
    return c;
}
float2 circleWake(float2 q,float t){
    float2 d=q;float r=length(d);float n=0.f;
    for(int i=0;i<6;i++){
        float start=i==0?.19f:i==1?1.376f:i==2?2.171f:i==3?2.96f:i==4?3.758f:4.58f;
        float age=t-start;
        if(age>0.f){
            float e=r-1.06f*age;
            n+=cos(e*66.f)*gaussian(e/(.123f+.135f*age))*exp(-.63f*age)*ss(0.f,.081f,age);
        }
    }
    return q/(r+.001f)*n;
}
float3 tiles(float2 q,float t,float px){
    float2 tile=rot(q,.784f);
    int i=(int)floor(tile.x/.615f),j=(int)floor(tile.y/.615f);
    float2 l=(fpart2(tile/.615f)-.5f)*.615f;
    float cloud=fbm(q*1.68f)-.5f;
    float edge=.3075f-fmax(fabs(l.x),fabs(l.y));
    float3 marble=mix(V3(.987,.858,.713),V3(.822,.676,.536),((i+j)&1)?.64f:.08f);
    marble+=.09f*cloud+.047f*(rand2(i,j)-.5f);
    marble*=1.f-.39f*strokeR(edge,.005f,px);
    marble=mix(marble,V3(.227,.34,.321),.53f*strokeR(edge-.026f,.005f,px));
    float corner=length(fabs(l)-.309f);
    marble=mix(marble,V3(.095,.335,.323),ss(.090f,.077f,corner));
    marble=mix(marble,OLDGOLD,strokeR(corner-.073f,.006f,px));
    float shaft=.53f+.44f*ss(-.064f,.19f,.29f-fabs(wrapR(q.x+.82f*q.y+.6f,2.993f)));
    float leaves=fbm(q*V2(1.95f,2.13f)+V2(.03f*t,.06f*t));
    float sun=ss(.31f,.67f,leaves)*ss(.42f,1.7f,fabs(q.x));
    marble*=.704f+.217f*shaft+.33f*sun;
    float sunbeam=ss(.89f,.23f,fabs(wrapR(q.x+.43f*q.y-.33f,2.21f)));
    marble*=mix(V3(.691,.778,.853),V3(1.103,1.042,.988),sunbeam);
    float2 rel=q-V2(.19f,.23f);
    float shadow=gaussian(length(rel*V2(.86f,1.28f))/(.56f+.69f*tension(t)));
    marble*=1.f-.51f*shadow-.37f*gaussian(length(q)/.204f);
    float cast=gaussian(length((q-V2(.886f,.46f))*V2(.88f,1.46f))/(.288f+.358f*tension(t)));
    marble*=1.f-.33f*cast;
    return marble;
}
float3 court(float2 p,float t,float px,float2* bend,int* wet){
    *wet=0;*bend=0.f;
    if(p.y<HORIZ+.012f)return arcade(p,t,0,px);
    float z=FOCAL*EYEH/(p.y-HORIZ)-D;
    float2 q=V2(p.x*(D+z)/FOCAL,z);
    if(z>4.929f)return arcade(p,t,0,px);
    *wet=1;
    float2 n=circleWake(q,t)+.063f*V2(sin(16.8f*q.x-6.2f*q.y+1.96f*t),sin(28.12f*q.y+1.8f*t-3.5f*q.x));
    n+=.129f*V2(noise(q*V2(8.4f,16.3f)+t*.22f)-.5f,noise(q*V2(13.f,21.2f)-.19f*t)-.5f);
    *bend=n*V2(.017f,.046f);
    float3 reflection=arcade(p+*bend,t,1,px);
    float3 paving=tiles(q,t,px*(D+z)/FOCAL);
    float3 c=mix(paving,reflection,.34f+.21f*ss(.27f,.79f,length(n)));
    c+=V3(.26,.219,.143)*ss(.31f,.81f,n.y);
    c+=V3(.173,.194,.183)*n.y;
    return c;
}
// Anatomy is traced in a co-rotating coordinate frame. The planted toe is the
// origin of the frame. Elbows, wrist angles and finger spread have independent timing.
typedef struct {float3 shoulder,elbow,wrist,direction,across,palmNormal;float spread;} Arm;
typedef struct {float3 top,knee,ankle,ball,heel,toe;} Leg;
typedef struct {
    float3 hip,shoulders,head;
    float bodyAngle,headAngle,tilt,nod,lift,spin;
    Arm right,left;
    Leg planted,freeLeg;
} Pose;
float3 along(float side,float a,float depth){
    return V3(side*cos(a)*cos(depth),sin(a)*cos(depth),sin(depth));
}
Arm armMotion(float side,float3 shoulders,float t){
    float lift=ss(.058f+(side<0.f?.13f:0.f),1.365f,t);
    float spin=ss(1.31f,2.25f,t)*ss(4.61f,3.93f,t);
    float ending=ss(3.974f,4.96f,t);
    float open=ss(4.86f,5.81f,t);
    float sweep=.5f+.5f*sin((t-1.5f)*2.32f+side*1.42f);
    float a=mix(-1.16f,.546f,lift);
    float b=mix(-1.638f,2.179f,lift);
    float c=mix(-1.479f,2.66f,lift);
    a=mix(a,-.159f+.599f*sweep,spin);
    b=mix(b,.17f+1.68f*sweep,spin);
    c=mix(c,.39f+1.695f*sweep,spin);
    a=mix(a,-.146f+side*.193f+.17f*open,ending);
    b=mix(b,.304f+side*.21f-.11f*open,ending);
    c=mix(c,-.572f+1.025f*open+side*.254f,ending);
    a+=.056f*sin(t*3.21f+side);
    b+=.093f*sin(t*4.09f+1.4f*side);
    c+=.114f*sin(4.33f*t+side);
    float reach=-.29f+.24f*sin(3.1f*t+.77f*side);
    Arm arm;
    arm.shoulder=shoulders+V3(side*.163f,-.021f+.011f*lift+.018f*side*sin(2.f*t),0);
    arm.elbow=arm.shoulder+.294f*along(side,a,-.073f+.112f*sin(t*2.34f+side));
    arm.wrist=arm.elbow+.254f*along(side,b,reach);
    arm.direction=along(side,c,.58f*reach);
    arm.across=normalize(V3(-side*sin(c),cos(c),0));
    arm.palmNormal=normalize(cross(arm.direction,arm.across))*side;
    arm.spread=.13f+.21f*lift+.852f*open-.246f*spin;
    return arm;
}
Leg legMotion(float side,float3 hip,float t){
    float f=ss(1.11f,1.86f,t)*ss(4.95f,4.165f,t);
    Leg leg;
    leg.top=hip+V3(side*.084f,-.021f,0);
    if(side>.0f){
        leg.ball=V3(.0f,.023f,.0f);
        leg.toe=V3(.022f,.024f,-.069f);
        leg.heel=V3(-.034f,.064f+.063f*f,.144f-.04f*f);
        leg.ankle=leg.heel+V3(.006f,.058f,-.014f);
    }else{
        float reach=.29f+.074f*sin(4.24f*t);
        leg.ball=mix(V3(-.265f,.023f,.116f),V3(-.179f,.221f,reach),f);
        leg.toe=leg.ball+mix(V3(-.038f,.002f,-.056f),V3(-.023f,-.059f,-.029f),f);
        leg.heel=leg.ball+mix(V3(.045f,.044f,.13f),V3(.024f,.138f,.041f),f);
        leg.ankle=leg.heel+V3(0,.052f,-.016f);
    }
    float3 d=leg.ankle-leg.top;
    float3 k=V3(side*.012f,0,-1.f);
    float3 toFront=normalize(k-d*(dot(d,k)/dot(d,d)));
    leg.knee=mix(leg.top,leg.ankle,.52f)+toFront*sqrt(fmax(.001f,.419f*.419f-dot(d,d)*.25f));
    return leg;
}
Pose dance(float t){
    Pose P;
    P.hip=centerOfMass(t);P.spin=tension(t);P.bodyAngle=waltz(t);
    P.shoulders=bodice(P.hip,P.hip.y+.453f,t);
    P.lift=ss(.08f,1.45f,t);
    P.head=P.shoulders+V3(.011f*sin(3.1f*t),.221f,-.015f-.020f*ss(5.f,5.89f,t));
    P.headAngle=-.31f*ss(1.302f,.70f,t)-.52f*sin(P.bodyAngle)+.143f*sin(2.58f*t)*P.spin;
    P.nod=-.092f*(1.f-P.lift)+.058f*P.lift-.086f*ss(4.8f,5.8f,t);
    P.tilt=-.087f*cos(2.07f*t);
    P.right=armMotion(1.f,P.shoulders,t);P.left=armMotion(-1.f,P.shoulders,t);
    P.planted=legMotion(1.f,P.hip,t);P.freeLeg=legMotion(-1.f,P.hip,t);
    return P;
}
float distEgg(float3 p,float3 r){
    float k=length(p/r);
    return k*(k-1.f)/fmax(.000001f,length(p/(r*r)));
}
float tube(float3 p,float3 a,float3 b,float R,float r){
    float3 d=b-a;float u=sat(dot(p-a,d)/fmax(.000001f,dot(d,d)));
    return length(p-a-u*d)-mix(R,r,u);
}
void testHit(float2* pair,float d,int id){if(d<pair->x)*pair=V2(d,(float)id);}
float3 headCoordinates(float3 p,Pose pose){
    p=turn(p-pose.head,-pose.headAngle);
    p.xy=rot(p.xy,-pose.tilt);
    p.yz=rot(p.yz,-pose.nod);
    return p;
}
float2 faceModel(float3 q){
    float2 h=V2(10,0);
    float3 p=q;p.x=fabs(q.x);
    float jaw=ss(.004f,-.122f,p.y);
    float skull=distEgg(p,V3(.088f-.029f*jaw,.122f,.096f-.010f*jaw));
    float nose=tube(p,V3(.0f,.014f,-.088f),V3(.0f,-.027f,-.111f),.0085f,.0109f);
    float chin=distEgg(p-V3(0,-.085f,-.028f),V3(.036f,.032f,.042f));
    float skin=smin(smin(skull,nose,.012f),chin,.013f);
    skin=smin(skin,distEgg(p-V3(.087f,-.012f,.004f),V3(.016f,.028f,.013f)),.006f);
    testHit(&h,skin,1);
    float3 hair=q-V3(0,.019f,.017f);
    float cap=distEgg(hair,V3(.101f,.124f,.113f));
    float hairline=.061f-.066f*sq(p.x/.096f)-.52f*(p.z+.098f)+.005f*sin(61.f*p.x);
    cap=fmax(cap,hairline-p.y);
    testHit(&h,cap,2);
    testHit(&h,distEgg(q-V3(0,.084f,.123f),V3(.074f,.072f,.065f)),2);
    // Pinned flower and swinging gold drops.
    float3 rose=q-V3(-.084f,.072f,-.017f);
    float theta=atan2(rose.y,rose.z);
    float radial=.034f+.006f*cos(5.f*theta)+.003f*sin(8.f*theta);
    testHit(&h,distEgg(rose,V3(.022f,radial,radial)),7);
    testHit(&h,length(rose-V3(-.021f,0,0))-.009f,3);
    testHit(&h,tube(p,V3(.094f,-.024f,.0f),V3(.099f,-.056f,.001f),.004f,.0022f),3);
    testHit(&h,distEgg(p-V3(.10f,-.061f,.0f),V3(.008f,.012f,.008f)),3);
    return h;
}
float2 handModel(float3 p,Arm arm){
    float3 offset=p-arm.wrist;
    float3 q=V3(dot(offset,arm.across),dot(offset,arm.direction),dot(offset,arm.palmNormal));
    float skin=distEgg(q-V3(0,.044f,0),V3(.032f,.052f,.017f));
    float thumb=tube(q,V3(-.022f,.031f,.002f),V3(-.045f-.010f*arm.spread,.068f,-.006f),.011f,.007f);
    skin=smin(skin,thumb,.004f);
    for(int i=0;i<4;i++){
        float x=(i-1.5f)*.015f;
        float len=.074f-.012f*fabs(i-1.f);
        float3 a=V3(x,.071f,0);
        float3 b=a+V3(x*.57f*arm.spread,len*.58f,-.006f);
        float3 c=b+V3(x*.51f*arm.spread,len*(.291f+.117f*arm.spread),-.031f+.026f*arm.spread);
        float finger=fmin(tube(q,a,b,.0084f,.0068f),tube(q,b,c,.0068f,.0051f));
        skin=smin(skin,finger,.0027f);
    }
    return V2(skin,1.f);
}
void armShape(float3 p,Arm arm,float2* h){
    float upper=tube(p,arm.shoulder,arm.elbow,.049f,.033f);
    float lower=tube(p,arm.elbow,arm.wrist,.034f,.0186f);
    lower=smin(lower,tube(p,mix(arm.elbow,arm.wrist,.106f),mix(arm.elbow,arm.wrist,.526f),.036f,.027f),.011f);
    float skin=smin(upper,lower,.020f);
    skin=smin(skin,length(p-arm.shoulder)-.062f,.018f);
    float nearHand=length(p-arm.wrist);
    if(nearHand<.208f)skin=smin(skin,handModel(p,arm).x,.012f);
    else skin=fmin(skin,nearHand-.169f);
    testHit(h,skin,1);
    float3 axis=normalize(arm.elbow-arm.wrist);
    float v=dot(p-arm.wrist,axis);
    float radius=length(p-arm.wrist-axis*v);
    float ring=fmin(fabs(v-.019f),fabs(v-.034f));
    testHit(h,length(V2(radius-.024f,ring))-.0045f,3);
    float sleeve=tube(p,arm.shoulder,mix(arm.shoulder,arm.elbow,.239f),.064f,.055f);
    testHit(h,sleeve,4);
    float3 d=normalize(arm.elbow-arm.shoulder);
    float j=dot(p-arm.shoulder,d);
    float thick=length(p-arm.shoulder-d*j);
    float flower=.0042f*sin(11.f*atan2(p.z-arm.shoulder.z,p.y-arm.shoulder.y));
    testHit(h,length(V2(thick-.054f-flower,j-.080f))-.006f,3);
    testHit(h,length(V2(thick-.058f-flower,j-.058f))-.0027f,3);
}
void legShape(float3 q,Leg leg,float2* h){
    float thigh=tube(q,leg.top,leg.knee,.078f,.052f);
    float shin=tube(q,leg.knee,leg.ankle,.055f,.032f);
    float calf=tube(q,mix(leg.knee,leg.ankle,.226f),mix(leg.knee,leg.ankle,.534f),.058f,.046f);
    shin=smin(shin,calf,.014f);
    float legSkin=smin(thigh,shin,.014f);
    legSkin=smin(legSkin,tube(q,leg.ankle,leg.ball,.034f,.032f),.018f);
    testHit(h,legSkin,1);
    float shoe=tube(q,leg.toe,leg.ball,.031f,.043f);
    shoe=smin(shoe,tube(q,leg.ball,leg.heel,.043f,.036f),.009f);
    shoe=fmax(shoe,.004f-q.y);
    testHit(h,shoe,5);
    float3 heelLower=leg.heel+V3(.0f,-.061f,.006f);
    testHit(h,tube(q,leg.heel,heelLower,.016f,.008f),5);
    float3 a=mix(leg.ankle,leg.knee,.059f);
    testHit(h,length(V2(length((q-a).xz)-.034f,q.y-a.y))-.005f,3);
}
float2 figure(float3 q,Pose pose){
    float2 h=V2(9.f,0.f);
    float nearHead=length(q-pose.head)-.217f;
    if(nearHead<.067f)h=faceModel(headCoordinates(q,pose));else h.x=nearHead;
    armShape(q,pose.left,&h);armShape(q,pose.right,&h);
    if(q.y<1.166f){
        legShape(q,pose.planted,&h);legShape(q,pose.freeLeg,&h);
    }else h.x=fmin(h.x,q.y-1.066f);
    float3 hip=pose.hip,shoulder=pose.shoulders;
    float3 neck=V3(shoulder.x,shoulder.y-.01f,shoulder.z);
    float skin=tube(q,pose.head-V3(0,.051f,0),neck,.046f,.053f);
    skin=smin(skin,tube(q,pose.left.shoulder,pose.right.shoulder,.063f,.063f),.039f);
    if((int)h.y==1)h.x=smin(h.x,skin,.017f);
    else testHit(&h,skin,1);
    float2 jewel=q.xz-shoulder.xz;
    float strand=length(jewel*V2(.84f,1.f))-.052f;
    float level=q.y-shoulder.y-.053f-.46f*jewel.y;
    testHit(&h,length(V2(strand,level))-.0036f,3);
    testHit(&h,distEgg(q-shoulder-V3(0,.016f,-.067f),V3(.008f,.015f,.007f)),3);
    float f=sat((q.y-hip.y)/.474f);
    float3 axis=mix(hip,shoulder,f);
    axis.z-=.019f*sin(PI*f);
    float2 relative=q.xz-axis.xz;
    float R=.124f+.037f*ss(.384f,.028f,f)+.037f*ss(.361f,.82f,f);
    float girth=.101f+.034f*ss(.372f,.021f,f)+.034f*gaussian((f-.774f)/.151f);
    float silhouette=length(relative*V2(1.f,R/girth))-R;
    float top=shoulder.y-.026f-.058f*gaussian(relative.x/.068f)*ss(.0f,-.118f,relative.y)+.016f*(relative.x/.15f)*(pose.right.shoulder.y-pose.left.shoulder.y)/.036f;
    float torso=fmax(silhouette,fmax(q.y-top,hip.y-.058f-q.y));
    testHit(&h,torso,4);
    float neckline=length(V2(silhouette-.001f,q.y-top))-.007f;
    testHit(&h,neckline,3);
    float middle=hip.y+.131f;
    testHit(&h,fmax(fabs(q.y-middle)-.027f,silhouette-.014f),6);
    float3 clasp=V3(q.x-axis.x,q.y-middle,q.z-axis.z+.116f);
    testHit(&h,distEgg(clasp,V3(.025f,.026f,.010f)),3);
    testHit(&h,distEgg(clasp+V3(0,0,.007f),V3(.014f,.016f,.010f)),7);
    return h;
}
float3 dancerNormal(float3 q,Pose pose){
    float3 k=V3(1,-1,0)*.00089f;
    return normalize(k.xyy*figure(q+k.xyy,pose).x+k.yyx*figure(q+k.yyx,pose).x+k.yxy*figure(q+k.yxy,pose).x+k.xxx*figure(q+k.xxx,pose).x);
}
float3 makeup(float3 q,float3 skin,float t){
    float2 face=V2(fabs(q.x),q.y);
    float3 c=skin;
    float cheek=gaussian(length((face-V2(.053f,-.026f))*V2(1,1.7f))/.024f);
    c=mix(c,V3(.91,.281,.226),.36f*cheek);
    float lipX=q.x/.022f;
    float lipLine=q.y+.056f-.0058f*lipX*lipX;
    float thickness=.0054f*sqrt(sat(1.f-lipX*lipX));
    float shape=ss(thickness+.0014f,thickness-.0005f,fabs(lipLine))*ss(1.f,.949f,fabs(lipX));
    c=mix(c,V3(.671,.019,.082),shape);
    c=mix(c,V3(.241,.008,.023),strokeR(lipLine,.00055f,.0009f)*shape);
    c+=V3(.39,.137,.156)*gaussian(length((face-V2(.005f,-.059f))*V2(.6f,1.84f))/.0027f);
    float nostril=length((face-V2(.0067f,-.033f))*V2(.83f,1.63f));
    c=mix(c,BARK,.71f*ss(.0039f,.002f,nostril));
    float brow=face.y-.028f-.007f*(1.f-sq((face.x-.038f)/.027f))+.036f*(face.x-.038f);
    c=mix(c,BARK,strokeR(brow,.003f,.0018f)*ss(.027f,.023f,fabs(face.x-.038f)));
    float blink=1.f-.94f*(gaussian((t-.74f)/.061f)+gaussian((t-3.19f)/.053f)+gaussian((t-5.14f)/.064f));
    float2 e=face-V2(.035f,.004f);
    e.y-=.088f*e.x;
    float halfHeight=blink*.00581f*sqrt(sat(1.f-sq(e.x/.0188f)));
    float white=ss(halfHeight+.0011f,halfHeight-.0008f,fabs(e.y))*ss(.0191f,.0175f,fabs(e.x));
    float3 eye=V3(.791,.669,.536);
    float iris=length(e);
    eye=mix(eye,V3(.187,.071,.029),ss(.0084f,.0072f,iris));
    eye=mix(eye,V3(.045,.016,.018),ss(.0054f,.0044f,iris));
    eye+=V3(.86,.831,.728)*gaussian(length(e-V2(-.002f,.003f))/.0023f);
    c=mix(c,eye,white);
    float upper=e.y-halfHeight-.0012f;
    float lash=strokeR(upper,.0017f,.0017f)*ss(.022f,.019f,fabs(e.x));
    c=mix(c,BARK,lash);
    c=mix(c,V3(.349,.086,.053),.21f*gaussian(length((e-V2(0,.014f))*V2(.58f,1.16f))/.009f));
    return mix(skin,c,ss(-.023f,-.063f,q.z));
}
float3 paintDancer(float3 q,Pose pose,float3 normal,float3 eye,int id,float t){
    float3 n=turn(normal,pose.bodyAngle);
    float3 sun=courtyardSun();
    float diffuse=sat(.32f+.68f*dot(n,sun));
    float fresnel=pow(sat(1.f-dot(eye,n)),2.16f);
    float spec=pow(sat(dot(n,normalize(sun+eye))),32.f);
    float3 a=headCoordinates(q,pose);
    float3 c=SCARLET;
    if(id==1){
        float3 complexion=V3(.856,.518,.343);
        float face=length(a);
        c=face<.169f?makeup(a,complexion,t):complexion;
        float shadow=ss(.013f,.06f,length(q-pose.head)-.102f);
        c*=1.f-.31f*(1.f-shadow)*ss(pose.head.y-.085f,pose.head.y-.157f,q.y);
        if(q.y<pose.hip.y)c*=.74f+.26f*ss(.64f,.34f,q.y);
        c=c*mix(V3(.641,.476,.431),V3(1.263,1.178,1.103),diffuse)+V3(.131,.079,.042)*spec;
        c+=V3(.133,.089,.051)*fresnel;
        float3 chest=q-pose.shoulders;
        float chain=chest.y-.023f-.628f*fabs(chest.x);
        if(chest.z<-.026f && fabs(chest.x)<.078f && chest.y<.078f)
            c=mix(c,OLDGOLD*(.81f+.37f*diffuse),strokeR(chain,.0027f,.0011f));
    }else if(id==2){
        float strands=.5f+.5f*cos(191.f*atan2(a.x,a.z)+31.f*a.y);
        c=V3(.069,.022,.026)+V3(.141,.071,.034)*diffuse*(.33f+.61f*strands)+V3(.274,.157,.096)*spec;
        c+=V3(.141,.068,.023)*fresnel;
    }else if(id==3){
        c=OLDGOLD*(.618f+.518f*diffuse)+V3(.94,.73,.366)*(spec+.42f*fresnel);
    }else if(id==4){
        c=mix(V3(.231,.007,.035),SCARLET,diffuse);
        float2 relative=q.xz-pose.hip.xz;
        float g=atan2(relative.x,relative.y);
        float chamber=ss(pose.hip.y+.155f,pose.hip.y+.211f,q.y)*ss(pose.hip.y+.429f,pose.hip.y+.388f,q.y);
        float seam=strokeR(sin(g*5.f-.39f*(q.y-pose.hip.y)),.062f,.033f);
        c+=V3(.247,.107,.026)*chamber*seam;
        c+=V3(.312,.101,.047)*spec+V3(.251,.041,.022)*fresnel;
    }else if(id==5){
        c=V3(.527,.007,.027)*(.52f+.62f*diffuse)+V3(.55,.25,.105)*spec;
    }else if(id==6){
        float f=fabs(q.y-pose.hip.y-.131f);
        float stripe=strokeR(f-.020f,.0045f,.0024f);
        c=mix(V3(.358,.017,.024),OLDGOLD,stripe)*(.643f+.56f*diffuse);
    }else{
        c=V3(.868,.022,.083)*(.74f+.36f*diffuse);
    }
    return c;
}
float4 traceDancer(float2 p,Pose pose,float t,int mirror){
    float3 wp=V3(0,mirror?-EYEH:EYEH,-D);
    float3 rd=normalize(V3(p.x,(HORIZ-p.y)*(mirror?-1.f:1.f),FOCAL));
    float3 ro=turn(wp,-pose.bodyAngle),d=turn(rd,-pose.bodyAngle);
    float3 l=(V3(-.947f,-.01f,-.81f)-ro)/d;
    float3 r=(V3(.947f,2.154f,.806f)-ro)/d;
    float3 lo=fmin(l,r),hi=fmax(l,r);
    float start=fmax(lo.x,fmax(lo.y,lo.z)),stop=fmin(hi.x,fmin(hi.y,hi.z));
    float z=start;
    if(start<stop && start>=0.f){
        for(int i=0;i<91 && z<stop;i++){
            float3 q=ro+d*z;
            float2 hit=figure(q,pose);
            if(hit.x<.00049f){
                float3 n=dancerNormal(q,pose);
                float3 c=paintDancer(q,pose,n,-rd,(int)hit.y,t);
                return V4(c,wp.z+z*rd.z);
            }
            z+=.743f*hit.x;
        }
    }
    return V4(0,0,0,50);
}
float zFrom(uint key){return key==0xffffffffu?60.f:(float)(key/FKEY)/1333.f-3.f;}
STAGE(portrait){
    PIXEL;
    Pose pose=dance(t);
    uint4 keys=((global uint4*)A)[idx];
    float2 bend;int wet;
    float3 c=court(p,t,1.f/H,&bend,&wet);
    if(wet){
        int rx=clamp(x+(int)round(bend.x*H),0,W-1);
        int ry=clamp(y+(int)round(bend.y*H),0,H-1);
        uint back=((global uint4*)A)[ry*W+rx].w;
        float2 v=V2(rx+.5f,ry+.5f);
        float2 q=(v-.5f*V2(W,H))/H;
        float4 body=traceDancer(q,pose,t,1);
        if(zFrom(back)<body.w)c=mix(c,clothColor(back,scratch,v,t,1,W,H),.64f);
        else if(body.w<40.f)c=mix(c,body.xyz,.63f);
    }
    float4 body=V4(0,0,0,50);
    float3 col=0.f;
    float weight=0.f;
    for(int j=0;j<3;j++){
        uint key=keys[j];
        float2 offset=j==0?V2(-.332f,-.261f):j==1?V2(-.023f,.317f):V2(.34f,-.024f);
        if(fabs(p.x)<.453f && p.y<.348f)body=traceDancer(p+offset/(float)H,pose,t,0);
        if(zFrom(key)<body.w){ col+=clothColor(key,scratch,uv+offset,t,0,W,H);weight+=1.f; }
        else if(body.w<40.f){col+=body.xyz;weight+=1.f;}
        else col+=c;
    }
    B[idx]=V4(col/3.f,weight/3.f);
}
STAGE(grading){
    PIXEL;
    float4 initial=B[idx];
    float3 col=initial.xyz,blur=0.f,glow=0.f;
    float div=0.f;
    for(int j=1;j<=19;j++){
        float2 d=rot(V2(sqrt(j/19.f),0.f),2.399963f*j);
        float4 q=sampleAt(B,uv+d*.0041f*H,W,H);
        blur+=q.xyz*(1.f-q.w);div+=1.f-q.w;
        glow+=fmax(sampleAt(B,uv+.022f*d*H,W,H).xyz-.794f,0.f);
    }
    if(div>.01f)col=mix(col,blur/div,(1.f-initial.w)*.88f);
    col+=.012f*glow;
    float dust=gaussian(length((p+V2(.482f,.292f))*V2(.99f,.82f))/.433f);
    col+=V3(.142f,.109f,.057f)*dust*(1.f-initial.w);
    col*=1.026f-.29f*norm2(p);
    finishPixel(rgb,idx,col);
}
