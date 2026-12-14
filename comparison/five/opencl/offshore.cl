// Offshore Wind
// A travelling cross-section of the barrel sweeps along an oblique crest. The
// sheet actually doubles back over itself. Project it with an integer depth
// buffer, then interpolate the visible face for transmission and reflections.
// dispatch horizon 0 0
// dispatch vertices 896 289
// dispatch facets 896 289
// dispatch breakers 512 136
// dispatch suds 512 156
// dispatch sea 0 0
// dispatch emulsion 0 0

#define NX 896
#define NY 289
#define NGRID (NX*NY)
#define XMIN -3.18f
#define XRANGE 11.65f
#define TKEY 524288u
float2 curve(float2 a,float2 b,float2 c,float2 d,float s){
    float f=1.f-s;return f*f*f*a+3.f*s*f*(f*b+s*c)+s*s*s*d;
}
float elapsed(float v,float t){float along=fmax(0.f,v+.855f);
    return t-.309f*along-.087f*along*along-.059f*sin(2.7f*v);}
float lift(float v,float t){
    float a=elapsed(v,t);
    float amp=.38f+.88f*ss(-1.62f,1.28f,a)-.12f*ss(2.25f,3.71f,a)-.92f*ss(3.68f,5.48f,a);
    return amp*(1.f+.054f*sin(v*2.57f+t*.67f)+.034f*sin(v*4.1f-t)+.063f*noise(V2(v*3.38f,.52f*t)))*ss(7.96f,2.06f,v);
}
float2 section(float s,float a){
    float curl=ss(.32f,2.52f,a);
    float plunge=sq(sat((a-2.01f)/2.026f));
    float2 tip=V2(.80f+.60f*ss(1.68f,3.81f,a),.825f-.99f*plunge);
    float2 pos;
    if(s<.32f) pos=curve(V2(1.72f,-.045f),V2(.48f,.02f),V2(-.02f,.26f),V2(.00f,.562f),s/.32f);
    else if(s<.52f) pos=curve(V2(.00f,.562f),V2(.009f,.795f),V2(.174f,.947f),V2(.491f,.945f),(s-.32f)*5.f);
    else if(s<.68f) pos=curve(V2(.491f,.945f),V2(.718f,.949f),tip+V2(-.068f,.19f*plunge+.057f),tip,(s-.52f)/.16f);
    else if(s<.73f) pos=curve(tip,tip+V2(.053f,-.074f),tip+V2(.138f,.002f),tip+V2(.14f,.088f),(s-.68f)*20.f);
    else if(s<.86f) pos=curve(tip+V2(.14f,.088f),tip+V2(.125f,.29f),V2(.673f,1.111f),V2(.12f,1.064f),(s-.73f)/.13f);
    else pos=curve(V2(.12f,1.064f),V2(-.735f,.994f),V2(-1.52f,.1f),V2(-2.86f,-.03f),(s-.86f)/.14f);
    float2 calm=V2(1.72f-3.39f*s, .5f-.5f*cos(PI*fmin(1.f,s/.719f)));
    if(s>.719f) calm.y=1.f-ss(.719f,1.f,s)*1.04f;
    return mix(calm,pos,curl);
}
float3 observer(float t){return V3(.043f*sin(1.96f*t),.211f+.043f*sin(2.38f*t)+.022f*sin(5.34f*t+.3f),.051f*sin(1.63f*t+.7f));}
float skyline(float t){return -.027f+.011f*sin(2.39f*t+.4f);}
float2 projectWave(float3 q,float t){
    float3 r=q-observer(t);
    return V2(r.x,-r.y)/fmax(.3f,r.z)+V2(0,skyline(t));
}
float3 waterPoint(float v,float s,float t){
    float age=elapsed(v,t),H=lift(v,t);
    float2 shape=section(s,age);
    float foam=ss(.516f,.71f,s)*ss(.94f,.7f,s);
    float2 tex=V2(1.78f*v+.31f*sin(s*5.f),s*6.88f-t*1.29f);
    float detail=fbm(tex)-.5f;
    float h=shape.y*H;
    float u=shape.x-(.59f-.175f*t);
    u+=.094f*sin(v*1.78f-.352f*t)+.18f*detail+.023f*sin(v*10.f+t*1.39f+3.f*s);
    h+=.071f*detail+.018f*sin(v*7.7f+s*12.3f-1.1f*t);
    float torn=foam*(.21f+.26f*ss(2.6f,3.74f,age));
    h+=torn*(fbm(tex*4.5f)-.54f);
    u+=torn*.56f*(noise(tex*9.12f)-.5f);
    // As the falling sheet touches the sea it folds into a rolling, aerated front.
    float after=fmax(age-3.76f,0.f);
    float mixin=ss(0.f,.58f,after)*ss(.08f,.48f,s);
    float f=sat((s-.18f)/.82f);
    float2 rolling=V2(v*2.23f,s*4.1f+1.13f*t);
    float lump=fbm(rolling+.46f*detail)-.5f;
    float churn=fbm(rolling*3.12f+lump*.98f)-.5f;
    float aerated=.5f+.5f*sin(TAU*f+3.9f);
    float height=(.64f-.38f*ss(.3f,2.4f,after))*aerated;
    float crest=height+.325f*lump+.117f*churn;
    h=mix(h,crest,mixin);
    float rush=(.21f+.79f*sqrt(after))*(.69f+.18f*sin(3.2f*v));
    float front=1.16f+.42f*sin(TAU*f-1.04f)+.21f*lump+.066f*churn;
    u=mix(u,front,mixin);
    float3 q=V3(-.91f+.7416f*v+.6708f*u,h,3.95f+.6708f*v-.7416f*u);
    q.z-=mixin*rush;
    q.x-=mixin*.23f*rush;
    q.z=fmax(.95f,q.z);
    return q;
}
void paintFace(global uint* zbuffer,int W,int H,float2 a,float2 b,float2 c,float za,float zb,float zc,uint face){
    float2 corners=fmin(a,fmin(b,c)),end=fmax(a,fmax(b,c));
    int x0=max(0,(int)floor(corners.x)),y0=max(0,(int)floor(corners.y));
    int x1=min(W-1,(int)ceil(end.x)),y1=min(H-1,(int)ceil(end.y));
    if(x0>x1 || y0>y1)return;
    float2 u=b-a,v=c-a;float det=dot(u,perp(v));
    if(fabs(det)<1.e-9f)return;
    float2 ui=perp(v)/det,vi=-perp(u)/det;
    for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
        float2 q=V2(x+.5f,y+.5f)-a;
        float s=dot(q,ui),r=dot(q,vi);
        if(s>=-.00001f && r>=-.00001f && s+r<=1.00001f){
            float d=za+(zb-za)*s+(zc-za)*r;
            uint key=convert_uint_sat(clamp(704.f*d,0.f,8190.f))*TKEY+face;
            atomic_min(zbuffer+4*(y*W+x),key);
        }
    }
}
STAGE(horizon){
    PIXEL;
    ((global uint*)A)[4*idx]=0xffffffffu;
    B[idx]=0.f;
}
STAGE(vertices){
    int i=get_global_id(0),j=get_global_id(1),k=i+NX*j;
    float v=XMIN+XRANGE*i/(NX-1),s=(float)j/(NY-1);
    float3 q=waterPoint(v,s,t);
    float2 pos=projectWave(q,t)*H+.5f*V2(W,H);
    scratch[k]=V4(q,v);
    scratch[k+NGRID]=V4(pos,s,elapsed(v,t));
}
STAGE(facets){
    int i=get_global_id(0),j=get_global_id(1),k=i+NX*j;
    float3 a=scratch[k+(i<NX-1)].xyz-scratch[k-(i>0)].xyz;
    float3 b=scratch[k+NX*(j<NY-1)].xyz-scratch[k-NX*(j>0)].xyz;
    float3 n=normalize(cross(b,a));
    scratch[k+2*NGRID]=V4(n,0);
    if(i>=NX-1 || j>=NY-1)return;
    global float4* pt=scratch+NGRID;
    float4 p=pt[k],r=pt[k+1],s=pt[k+NX],f=pt[k+NX+1];
    float zp=scratch[k].z,zr=scratch[k+1].z,zs=scratch[k+NX].z,zf=scratch[k+NX+1].z;
    paintFace((global uint*)A,W,H,p.xy,r.xy,s.xy,zp,zr,zs,k*2);
    paintFace((global uint*)A,W,H,f.xy,s.xy,r.xy,zf,zs,zr,k*2+1);
}
float3 sunVector(){return normalize(V3(.668f,.14f,1.f));}
float3 goldenSky(float3 ray,float t){
    float3 sun=sunVector();
    float h=sat(ray.y);
    float r=length(ray-sun);
    float glow=gaussian(r/.47f);
    float3 c=mix(V3(.95f,.742f,.525f),V3(.23f,.43f,.57f),ss(.009f,.465f,h));
    c+=glow*V3(.29,.156,.026);
    float2 cloudUV=ray.xz/fmax(.034f,ray.y+.076f);
    float puff=fbm(cloudUV*V2(1.86f,3.18f)+V2(.055f*t,2.75f));
    float haze=ss(.42f,.69f,puff)*ss(.065f,.23f,h);
    c=mix(c,mix(V3(.239,.39,.48),V3(1.065,.853,.659),ss(.41f,.029f,h)+.58f*glow),haze*.68f);
    c+=V3(.57f,.45f,.28f)*gaussian(r/.129f);
    c+=V3(.71f,1.02f,1.36f)*ss(.034f,.031f,r);
    return c;
}
float surfaceHeight(float2 q,float t){
    return .039f*sin(q.x*5.2f+q.y*8.83f+3.54f*t)+.022f*sin(q.y*12.23f+t*3.22f-q.x*7.2f)+.075f*(fbm(q*V2(3.3f,6.1f)+V2(.05f,.76f)*t)-.5f);
}
float3 breakwater(float2 p,float t,float* range){
    float3 ray=normalize(V3(p.x,skyline(t)-p.y,1.f)),cam=observer(t);
    *range=200.f;
    if(ray.y>0.f)return goldenSky(ray,t);
    float d=cam.y/fmax(.001f,-ray.y);
    float limit=d*1.46f;
    float lo=d*.52f,hi=limit;
    for(int i=1;i<=19;i++){
        float near=d*(.52f+i*.05f);
        float3 point=cam+near*ray;
        if(point.y<surfaceHeight(point.xz,t)){hi=near;break;}
        lo=near;
    }
    for(int i=0;i<7;i++){
        float mid=(lo+hi)*.5f;
        float3 q=cam+mid*ray;
        if(q.y>surfaceHeight(q.xz,t))lo=mid;else hi=mid;
    }
    d=(lo+hi)*.5f;
    float3 pt=cam+d*ray;
    *range=pt.z;
    float2 q=pt.xz;
    float e=.0033f;
    float h=surfaceHeight(q,t);
    float dx=(surfaceHeight(q+V2(e,0),t)-h)/e;
    float dz=(surfaceHeight(q+V2(0,e),t)-h)/e;
    float2 flow=q*V2(18.f,34.f)+V2(.53f*t,2.4f*t);
    float f=fbm(flow)-.5f;
    float ripples=fbm(flow*V2(1.55f,1.63f)+.95f*f)-.5f;
    float tiny=noise(flow*V2(5.35f,9.88f))-.5f;
    float3 N=normalize(V3(-dx+.58f*f+.43f*ripples+.092f*tiny,1.f,-dz+.61f*f+.47f*ripples+.12f*tiny));
    float3 r=ray-2.f*dot(N,ray)*N;
    r.y=fabs(r.y);
    float3 ocean=V3(.021,.145,.175)+V3(.025,.138,.12)*(f+.41f);
    float f0=.183f+.57f*pow(sat(1.f+dot(N,ray)),4.f);
    float3 glint=goldenSky(r,t);
    float shadow=ss(-.16f,.58f,p.x);
    float bodyShading=.42f+.58f*shadow;
    float3 col=mix(ocean,glint*bodyShading,f0);
    col+=V3(2.0,1.45,.69)*gaussian(length(r-sunVector())/.078f)*shadow;
    float sparkle=gaussian((p.x-.66f-.26f*f)/.17f);
    col+=sparkle*pow(sat(.57f+f+.38f*dz),6.f)*V3(1.35,.84,.32);
    float bank=ss(-.1f,.33f,t-3.75f-1.46f*ss(-.48f,.66f,p.x)-1.07f/fmax(.23f,d)+.24f*noise(flow*.13f));
    float white=fbm(flow*.41f+V2(f,ripples)*.81f);
    float foam=ss(.348f,.646f,white+.25f*ripples+.16f*tiny+.19f*f);
    float eddy=ss(.681f,.771f,white+.095f*tiny);
    col+=V3(.16,.28,.32)*eddy;
    col=mix(col,V3(.86,.973,.968)*(.74f+.26f*f+.19f*tiny+.21f*sat(dz)),bank*foam);
    col=mix(col,V3(.48,.564,.536),ss(11.f,70.f,d)*.7f);
    return col;
}
float3 shadeSheet(float3 Q,float3 N,float v,float s,float age,float t){
    float3 eye=normalize(observer(t)-Q);
    if(dot(eye,N)<0.f)N=-N;
    float h=lift(v,t),rising=ss(.44f,2.37f,age);
    float2 flow=V2(v*2.41f+.55f*sin(s*4.91f),s*6.3f-1.27f*t);
    float facet=fbm(flow*V2(14.f,4.31f))-.5f;
    float2 streak=V2(v*14.7f+.65f*sin(s*18.f+t*.82f),s*6.3f-1.36f*t);
    float streaks=fbm(streak+facet*.28f);
    float lace=noise(flow*47.f)-.5f;
    float froth=fbm(flow*V2(3.9f,8.11f)+2.05f*streaks);
    float3 n=normalize(N+V3(.44f*facet+.064f*lace,.22f*(streaks-.5f),.24f*facet));
    float shaft=ss(.45f,.76f,streaks+.41f*facet);
    float hollow=rising*ss(.603f,.473f,s)*ss(.095f,.303f,s)*ss(3.05f,-.27f,v);
    float trans=ss(.028f,.615f,s)*(.65f+.35f*streaks);
    float behind=ss(-1.31f,3.32f,v);
    float sparkle=ss(.22f,.68f,s)*ss(1.03f,.73f,s);
    float3 deep=V3(.005,.071,.097);
    float3 jade=mix(V3(.012,.366,.302),V3(.182,.795,.566),trans);
    jade=mix(jade,V3(.562,.854,.502),behind*.76f);
    float light=clamp((.31f+.88f*trans+.43f*facet+.22f*streaks)*(1.f-.78f*hollow),.018f,1.17f);
    float3 c=mix(deep,jade,light);
    c+=V3(.027f,.242f,.176f)*shaft*ss(.51f,.198f,s);
    c+=V3(.092f,.231f,.077f)*ss(.152f,.612f,s)*ss(.712f,.58f,s)*(.23f+streaks);
    float3 r=2.f*dot(n,eye)*n-eye;r.y=fabs(r.y);
    float reflection=pow(1.f-sat(dot(n,eye)),2.f);
    c+=V3(.116,.232,.218)*(1.f-hollow)*facet;
    c=mix(c,goldenSky(r,t),(.043f+.39f*reflection)*(1.f-.62f*hollow));
    c+=V3(.037,.21,.184)*gaussian((s-.188f)/.089f)*(.31f+.73f*streaks);
    c+=V3(.71,.87,.76)*pow(sat(.33f+.72f*facet+.52f*streaks),8.f)*(.34f+.46f*reflection);
    float shade=.67f+.36f*sat(n.y)+.12f*facet;
    float wetTop=ss(.79f,.93f,s);
    float foamLine=.07f+.082f*lace+.115f*facet;
    float white=ss(.095f,.028f,fabs(s-.71f)-foamLine*(.52f+.34f*rising));
    white*=ss(.25f,.66f,froth+.08f*streaks);
    white=fmax(white,ss(.737f,.848f,froth+facet*.32f)*(.3f+.62f*ss(.27f,.68f,s)));
    float3 backlit=V3(.78,.926,.991)*shade+V3(.22,.123,.047)*behind;
    c=mix(c,backlit,white);
    c=mix(c,V3(.127,.417,.392),wetTop*.67f);
    float boil=ss(3.63f,4.20f,age)*ss(.13f,.41f,s);
    float2 churning=V2(v*4.33f,s*14.3f+3.72f*t);
    float lobe=fbm(churning+.73f*facet);
    float foamgrain=fbm(churning*6.f+lobe*1.31f);
    float bubbles=noise(churning*21.f+2.f*foamgrain);
    float shadeFoam=.53f+.096f*n.y+.21f*lobe+.26f*foamgrain+.096f*bubbles;
    float3 whitewater=mix(V3(.125,.386,.431),V3(1.08,1.024,.947),sat((shadeFoam-.24f)*1.23f));
    float frosted=ss(.618f,.746f,foamgrain+.31f*(bubbles-.5f));
    float surface=ss(.571f,.68f,s)*ss(.92f,.804f,s)*ss(-.11f,1.04f,age);
    c=mix(c,whitewater,ss(.13f,.82f,boil)*.96f);
    c=mix(c,whitewater*(.67f+.48f*streaks),surface*.50f);
    float2 textureMap=V2(Q.x*18.f+1.77f*sin(Q.y*3.f-t*2.15f)-2.3f*t,Q.y*21.f+4.36f*t)+Q.z*.72f;
    float swirl=fbm(textureMap*.44f+1.33f*facet);
    float glob=fbm(textureMap*2.42f+1.7f*swirl);
    float salt=fbm(textureMap*8.1f+3.6f*glob);
    float bodylight=.28f*swirl+.45f*glob+.27f*salt;
    float3 lather=mix(V3(.171,.417,.459),V3(1.1,1.037,.961),ss(.216f,.688f,bodylight+.092f*Q.y-.044f));
    c=mix(c,lather,.90f*boil+.44f*surface*(1.f-boil));
    c+=V3(.22,.19,.18)*frosted*fmax(boil,surface);
    return c;
}
void foamPuff(global float4* B,int W,int H,float2 p,float radius,float weight,int layer){
    float2 center=p*H+.5f*V2(W,H);float R=fmax(.85f,radius*H);
    int x0=max(0,(int)floor(center.x-R)),x1=min(W-1,(int)ceil(center.x+R));
    int y0=max(0,(int)floor(center.y-R)),y1=min(H-1,(int)ceil(center.y+R));
    for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
        float2 q=V2(x+.5f,y+.5f)-center;
        float m=sat(1.f-dot(q,q)/(R*R));
        uint amp=convert_uint_sat_rte(280.f*weight*m*m);
        if(amp)atomic_add((volatile global uint*)B+4*(y*W+x)+layer,amp);
    }
}
STAGE(breakers){
    int x=get_global_id(0),y=get_global_id(1);
    int n=x+512*y;
    float v=-2.76f+7.74f*(x+hash(n+31))/512.f;
    float a=elapsed(v,t);
    float j=hash(n+132),k=hash(n+35),c=hash(n+519);
    if(y<52){
        float time=.99f*fpart(1.09f*t+hash(n+103));
        float3 pos=waterPoint(v,.812f-.042f*c,t-time);
        float vis=ss(-.79f,1.21f,a)*ss(4.42f,3.57f,a);
        pos.x+=time*(-1.01f+.34f*k);
        pos.y+=time*(.32f+1.38f*j-1.68f*time);
        pos.z+=.32f*time;
        float size=y%3==0?.0028f+.039f*pow(c,3.f):.0014f+.0051f*c;
        foamPuff(B,W,H,projectWave(pos,t),size/pos.z,.42f*vis*ss(.89f,.45f,time),0);
    }else if(y<93){
        // Tearing filaments at the lower edge of the lip.
        float age=.38f*fpart(1.91f*t+hash(n+623));
        float3 pos=waterPoint(v,.675f+.048f*j,t-age);
        pos.x+=age*(.42f*k-.25f);
        pos.y-=age*(.164f+.63f*c+.72f*age);
        pos.z-=age*.33f;
        float vis=ss(1.22f,2.31f,a)*ss(4.07f,3.58f,a)*ss(.32f,.043f,age)*ss(-.03f,.051f,pos.y);
        float size=.0017f+.0082f*pow(k,6.f);
        foamPuff(B,W,H,projectWave(pos,t),size/pos.z,1.57f*vis,2);
    }else{
        if(a<3.53f)return;
        float since=a-3.725f;
        float emit=hash(n+387);
        float age=since-1.67f*emit;
        if(age<0.f || age>1.46f)return;
        float3 pos=waterPoint(v,.682f,t-age);
        pos.y=.057f+.087f*emit;
        float speed=(.74f+2.57f*pow(k,1.34f))*(1.f-.46f*emit);
        pos.y+=age*(speed-3.31f*age);
        if(pos.y<0.f)return;
        pos.x+=age*(1.24f*j-.51f);
        pos.z-=age*(.22f+1.26f*c);
        pos.z=fmax(.81f,pos.z);
        float size=y%5==0?.006f+.021f*c:.003f+.008f*j;
        float vis=ss(.0f,.06f,age)*ss(1.51f,.86f,age)*ss(0.f,.077f,pos.y);
        foamPuff(B,W,H,projectWave(pos,t),size/pos.z,vis*(y%5==0?.69f:1.58f),1);
    }
}
// The final bore carries patches of bubbles on its tumbling surface.
STAGE(suds){
    int x=get_global_id(0),y=get_global_id(1);
    uint key=x+512*y+9171;
    float v=-2.51f+5.61f*(x+hash(key+51))/512.f;
    float age=elapsed(v,t);
    if(age<3.78f)return;
    float k=hash(key+22),j=hash(key+109),r=hash(key+783);
    float s=.49f+.39f*fpart((y+k)/156.f-.176f*t);
    float3 q=waterPoint(v,s,t);
    float fade=ss(3.78f,4.15f,age)*ss(.49f,.561f,s)*ss(.88f,.84f,s)*ss(-.012f,.064f,q.y);
    if(fade<.001f || q.z<.91f)return;
    float time=fpart(.95f*t+hash(key+5210));
    q.y+=.13f*r*time*(1.f-time)*3.96f;
    q.x+=(j-.5f)*.11f*time;
    float radius=(.0032f+.026f*pow(j,4.f))*(.46f+.63f*k);
    float amount=fade*ss(0.f,.10f,time)*ss(1.f,.71f,time);
    foamPuff(B,W,H,projectWave(q,t),radius/q.z,.95f*amount,3);
}
STAGE(sea){
    PIXEL;
    uint key=((global uint*)A)[idx*4];
    float distance;
    float3 c=breakwater(p,t,&distance);
    float4 cloud=convert_float4(as_uint4(B[idx]))/280.f;
    float3 mist=V3(.93,.981,.951)+V3(.21,.13,.08)*ss(-.6f,.3f,p.x);
    c=mix(c,mist,1.f-exp(-1.05f*cloud.x));
    if(key!=0xffffffffu){
        uint face=key%TKEY;
        int k=face/2;
        int a=k+(face&1)*(NX+1),b=(face&1)?k+NX:k+1,d=(face&1)?k+1:k+NX;
        float4 U=scratch[NGRID+a],V=scratch[NGRID+b],J=scratch[NGRID+d];
        float2 va=V.xy-U.xy,vb=J.xy-U.xy,q=uv-U.xy;
        float inv=1.f/dot(va,perp(vb));
        float i=dot(q,perp(vb))*inv,j=-dot(q,perp(va))*inv;
        float4 attr=U+(V-U)*i+(J-U)*j;
        float4 pos=(1.f-i-j)*scratch[a]+i*scratch[b]+j*scratch[d];
        float3 normal=normalize((1.f-i-j)*scratch[2*NGRID+a].xyz+i*scratch[2*NGRID+b].xyz+j*scratch[2*NGRID+d].xyz);
        float3 sheet=shadeSheet(pos.xyz,normal,pos.w,attr.z,attr.w,t);
        c=mix(c,sheet,ss(-.021f,.053f,pos.y)*ss(-.55f,.19f,distance-pos.z));
    }
    float plume=1.f-exp(-cloud.y-cloud.z);
    float2 surfaceUV=p*V2(14.f,15.f)+V2(-1.2f*t,-2.1f*t);
    float rough=fbm(surfaceUV*2.f);
    float3 foam=mix(V3(.249,.487,.532),V3(1.16,1.11,1.04),.27f+.76f*rough);
    c=mix(c,foam,sat(plume));
    float bubbly=1.f-exp(-.93f*cloud.w);
    float flash=fbm(surfaceUV*8.43f+2.84f*rough);
    float3 bubbles=mix(V3(.41,.663,.694),V3(1.15,1.104,1.016),ss(.231f,.739f,.39f*rough+.61f*flash));
    c=mix(c,bubbles,bubbly);
    A[idx]=V4(c,1.f);
}
STAGE(emulsion){
    PIXEL;
    float3 col=A[idx].xyz;
    float3 neighbours=A[indexAt(x+1,y,W,H)].xyz+A[indexAt(x-1,y,W,H)].xyz+A[indexAt(x,y+1,W,H)].xyz+A[indexAt(x,y-1,W,H)].xyz;
    col=mix(col,.25f*neighbours,.31f);
    float3 glow=0.f;
    for(int i=1;i<=14;i++){
        float2 d=rot(V2(.0028f*i*H,0.f),2.399963f*i);
        glow+=fmax(sampleAt(A,uv+d,W,H).xyz-.81f,0.f);
    }
    col+=.026f*glow;
    col=col/(1.f+.54f*fmax(col-.74f,0.f));
    col*=1.046f-.218f*norm2(p);
    finishPixel(rgb,idx,col);
}
