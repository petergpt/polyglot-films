// run undertow W H
// run plume 768 48
// run shorebreak W H
// Low sun, surface chop, a rolling barrel and its airborne veil.
#define V(x,y) float2(x,y)
#define C(x,y,z) float3(x,y,z)
constant float3 MINT=float3(.72f,1.14f,1.04f);
constant float3 JADE=float3(.039f,.591f,.437f);
constant float3 INK=float3(.009f,.082f,.117f);
constant float3 BRINE=float3(.007f,.19f,.234f);
constant float3 LIGHT=float3(1.52f,.989f,.454f);
constant float3 SPUME=float3(1.057f,1.13f,1.18f);
float bank(float2 p){
    float a=.513f,v=.0f;
    for(int i=0;i<5;i++){
        v+=a*noise(p);p=rot(p,1.164f)*2.013f+5.72f;a*=.513f;
    }
    return v;
}
float froth(float2 p){
    float val=.0f,amp=.492f;
    for(int i=0;i<4;i++){
        float f=noise(p);
        val+=amp*(1.f-abs(2.f*f-1.f));
        p=rot(p,1.033f)*2.35f+3.74f;
        amp*=.55f;
    }
    return val;
}
float2 lens(float2 p,float t){
    return rot(p,.012f*sin(2.14f*t+.3f)+.006f*sin(3.91f*t))+
      V(.013f*sin(1.15f*t),.012f*sin(2.19f*t)+.007f*cos(3.5f*t+.5f)+.021f*gauss((t-4.15f)*5.6f));
}
float3 skyBand(float2 p,float t){
    float h=p.y;
    float2 z=p-V(.612f,-.081f);
    float radial=length(z);
    float3 zenith=C(.116f,.267f,.394f);
    float3 light=C(.989f,.669f,.386f);
    float3 c=mix(zenith,C(.369f,.637f,.669f),E(-.57f,-.092f,h));
    c=mix(c,light,.844f*E(-.26f,.06f,h));
    float2 drift=p*V(3.f,11.f)+V(.067f*t,.01f*t);
    float n=bank(drift);
    float cloud=E(.91f,.31f,n)*E(.021f,-.23f,p.y);
    c=mix(c,C(.274f,.304f,.412f)+.22f*n,.62f*cloud);
    c+=C(.713f,.377f,.156f)*exp(-radial*4.5f)*(.85f+.38f*n);
    c+=C(1.249f,.749f,.354f)*exp(-radial*17.f);
    c+=C(2.15f,1.81f,1.33f)*E(.039f,.037f,radial);
    c+=C(.291f,.172f,.052f)*gauss(z.y/.003f)*gauss(z.x/.319f);
    float2 hi=V(6.f*p.x,41.f*p.y);
    c+=.128f*LIGHT*E(.49f,.72f,fb(hi+V(.196f*t,0.f)));
    return c;
}
struct Sea{float y;float2 slope;float wrinkle;};
Sea water(float2 xz,float t){
    float y=0.f;float2 slope=0.f;float crest=0.f;
    float2 dir=normalize(V(.386f,.78f));
    float freq=2.4f,amp=.091f;
    float2 q=xz;
    for(int i=0;i<8;i++){
        float phase=dot(dir,q)*freq+t*sqrt(freq*6.24f)+4.821f*i;
        float u=sin(phase),v=cos(phase);
        y+=amp*(u+.132f*(2.f*u*u-1.f));
        slope+=amp*freq*dir*v*(1.f+.528f*u);
        q+=dir*v*amp*.64f;
        crest+=max(.0f,u)*amp;
        freq*=1.84f;amp*=.477f;
        dir=rot(dir,2.344f);
    }
    return {y,slope,crest};
}
struct Look{float3 color; float z; float foam;};
Look seaColor(float2 p,float t,float px){
    float2 ray=V(p.x,1.f);
    float h=p.y-.015f;
    float z=.24f/max(.006f,h);
    float far=E(.119f,.009f,h);
    float lo=.07f,hi=min(51.f,z*1.84f);
    // Advance until the ray meets the first visible crest; refine that interval.
    float at=lo;
    for(int j=0;j<24;j++){
        float2 xz=ray*at;
        Sea wave=water(xz,t);
        float gap=.24f-h*at-wave.y;
        if(gap<=0.f){hi=at;break;}
        lo=at;at+=max(.014f,gap/(.46f+h));
        if(at>hi)break;
    }
    for(int j=0;j<7;j++){
        float m=.5f*(lo+hi);
        if(.24f-h*m>water(m*ray,t).y)lo=m;else hi=m;
    }
    z=hi;float2 q=ray*z;
    Sea w=water(q,t);
    float2 d=V(.0019f,0.f);
    float2 uv=q*V(17.4f,34.f)+V(.49f*t,1.114f*t);
    float rip=fb(uv);
    float2 chop=V(fb(uv+.14f)-rip,fb(uv-.135f)-rip);
    float3 N=normalize(C(-w.slope.x-1.63f*chop.x,1.f,-w.slope.y-1.62f*chop.y));
    float3 R=reflect(normalize(C(p.x,-h,1.f)),N);
    float3 sun=normalize(C(.612f,.096f,1.f));
    float s=max(.0f,dot(R,sun));
    float fres=.076f+.924f*pow(1.f-saturate(-dot(N,normalize(C(p.x,-h,1.f)))),4.35f);
    float3 c=mix(C(.008f,.069f,.103f),C(.018f,.296f,.327f),.52f+.42f*R.y);
    float3 sky=mix(C(.119f,.314f,.427f),C(.77f,.641f,.423f),E(.35f,.0f,R.y));
    c=mix(c,sky,fres+.19f*E(-.13f,.18f,R.y));
    c*=.423f+.577f*E(-.27f,.571f,p.x);
    c+=LIGHT*(.49f*pow(s,18.f)+2.97f*pow(s,501.f)+1.27f*pow(s,98.f))*E(.027f,.63f,p.x);
    c+=MINT*E(.136f,.188f,w.wrinkle)*(.53f+.32f*rip);
    float haze=noise(p*V(98.f,1693.f)+V(.37f*t,3.72f*t));
    float3 remote=C(.146f,.278f,.31f)*(.41f+.56f*haze)+LIGHT*(.36f+pow(haze,4.f))*gauss((p.x-.612f)*10.f);
    c=mix(c,remote,far);
    float roll=E(.091f,.17f,w.wrinkle)*E(.29f,.85f,froth(uv*1.99f));
    return {c,z,roll};
}
struct Curl{float2 center,rad;float angle,growth,finish;};
Curl profile(float t){
    float g=E(-.47f,2.04f,t);
    float fall=E(3.69f,5.64f,t);
    float2 c=V(-.405f+.072f*t+.357f*fall,.094f-.076f*g+.056f*fall);
    float2 r=V(.223f+.184f*g-.016f*fall,.149f+.159f*g-.201f*fall);
    float a=-.56f+1.632f*E(.03f,2.07f,t)+1.273f*pow(saturate((t-2.046f)/1.934f),3.12f);
    return {c,r,a,g,fall};
}
float2 rim(Curl m,float a){return m.center+m.rad*V(sin(a),-cos(a));}
float2 polar(float2 p,Curl m){
    // Successive sections of the tube diminish into an off-axis vanishing point.
    float2 o=V(.37f,.266f);
    float2 w=(p-m.center)/m.rad-o;
    float k=1.f-dot(o,o);
    float v=dot(w,o);
    float r=(v+sqrt(v*v+dot(w,w)*k)) / k;
    float2 u=w/max(.0001f,r)+o;
    float a=atan2(u.x,-u.y);
    return V(r,a);
}
float2 flowDetail(float2 p,float r,float a,float t){
    float2 q=V(1.69f*r,.16f*a-.06f*t);
    float swell=.49f-.51f*cos(a*1.38f);
    float2 f=V(bank(q*6.8f),bank(q.yx*13.7f+7.4f));
    float2 stria=V(r*54.f,a*2.41f-2.8f*t)+3.f*f;
    float ridge=fb(stria+V(1.f,.57f)*fb(p*12.f+t));
    float dapple=fb(stria*V(2.17f,1.69f)+ridge*2.4f-t);
    ridge=.73f*ridge+.27f*dapple;
    float air=froth(stria*V(.61f,2.52f)+V(swell*2.f,0.f));
    return V(ridge,air);
}
float3 wallLight(float2 p,Curl m,float2 rt,float t){
    float r=rt.x,a=rt.y;
    float2 f=flowDetail(p,r,a,t);float glint=f.x;
    float tinge=fb(p*V(6.f,12.f)+V(-.41f*t,t*.73f));
    float beam=E(-.91f,.44f,p.x);
    float height=E(.18f,-.27f,p.y);
    float transparency=E(.21f,1.f,r)*(.26f+.7f*height);
    float3 c=mix(C(.004f,.033f,.059f),BRINE,E(.05f,.79f,r)*(.26f+.67f*height));
    c=mix(c,JADE,saturate(transparency*(.63f+beam*.73f)));
    c+=C(.403f,.531f,.192f)*pow(beam,1.72f)*height*E(.43f,1.09f,r);
    c*=.46f+.72f*glint+.27f*tinge;
    float2 veins=V(r*167.f,a*6.f-4.81f*t)+float2(f*8.6f);
    float threads=E(.67f,.917f,noise(veins+tinge*1.6f));
    c+=C(.318f,.536f,.469f)*threads*E(.28f,.99f,r)*(.28f+.51f*height);
    float streak=pow(saturate((glint-.406f)*2.3f),2.f);
    c+=MINT*(.21f*streak+.14f*pow(f.y,3.f))*E(.27f,1.06f,r);
    c+=JADE*.26f*gauss((r-.911f)*18.f)*height;
    c*=.39f+.61f*E(.018f,.509f,r);
    return c;
}
float3 breaker(float2 p,float3 bg,float t,float px,thread float& low){
    Curl m=profile(t);
    float2 tip=rim(m,m.angle);
    float2 wind=V(.38f*t,-.24f*t);
    float smoothN=bank(p*V(6.3f,10.9f)+wind*1.08f);
    float chaff=bank(p*V(43.f,69.f)+wind*12.f);
    float crestNoise=.033f*(smoothN-.51f)+.016f*(chaff-.48f);
    float2 z=p+V(crestNoise*.59f,crestNoise);
    z.y+=.026f*sin(13.f*p.x-2.f*t)*gauss((p.y+.23f)*8.f)+.016f*sin(33.f*p.x-1.94f*t)*gauss((p.y+.21f)*6.f);
    float2 rt=polar(z,m);
    float r=rt.x,a=rt.y;
    float crest=m.center.y-m.rad.y*1.203f;
    float left=max(.0f,m.center.x-p.x);
    float back=crest+.078f*left+.178f*left*left-.024f*sin(8.f*left+1.436f*t)*E(.0f,.31f,left);
    float2 d=p-tip;
    float drop=E(.71f,1.817f,m.angle);
    float behind=E(-.03f,.34f,p.x-m.center.x);
    // Fine rings projected down the wall run tangent to the local curl.
    float hp=E(m.center.x-.155f,m.center.x+.46f,p.x);
    float shoulder=m.center.y-m.rad.y*(.746f-.669f*hp);
    shoulder+=.014f*sin(16.6f*p.x-2.f*t)-.147f*m.finish*gauss((p.x-.742f)*6.46f);
    float fade=E(.56f+.493f*m.finish,.326f+.46f*m.finish,p.x);
    float3 c=bg;
    float2 vault=m.center+m.rad*V(.146f,.151f);
    float cave=exp(-sq((p-vault)/m.rad*V(1.47f,2.06f)));
    if(p.y>shoulder-.062f){
        float h=p.y-shoulder;
        float n=bank(V(p.x*19.f-2.8f*t,h*5.6f-.918f*t));
        float w=E(-.003f,.005f,h-crestNoise)*fade;
        float3 base=mix(INK,JADE,.61f*E(.192f,.0f,h)+.21f);
        base+=MINT*pow(n,4.f)*.439f;
        base+=LIGHT*.22f*E(.084f,.477f,p.x)*E(.124f,.0f,h);
        base*=.61f+.59f*n;
        base=mix(base,C(.005f,.029f,.051f),saturate(cave*1.37f));
        base*=.65f+.35f*hp;
        c=mix(c,base,w);
    }
    float crestD=r-1.163f;
    float scooped=E(-.27f,.99f,m.angle);
    float inset=.812f*scooped*gauss((r-.634f)*5.74f);
    float exit=.637f*E(.607f,.291f,r)+1.53f*E(.37f,.075f,r);
    float cutoff=a-m.angle+inset-exit-.17f*scooped*E(1.01f,.81f,r);
    float edge=crestD*m.rad.y;
    if(z.y<m.center.y)edge=mix(back-z.y,edge,E(-.234f,.022f,p.x-m.center.x));
    if(z.x<m.center.x&&z.y>m.center.y)edge=-.11f;
    if(a< -2.61f&&p.y>m.center.y)edge=-.13f;
    float body=-smoothMin(-edge,-cutoff*m.rad.y,.091f);
    if(z.y>m.center.y&&z.x<m.center.x)body=-.1f;
    float2 q=tip+V(0.f,0.f);
    float tube=length((z-q)/m.rad)-.134f-.087f*(chaff-.39f);
    body=smoothMin(body,tube*m.rad.y,.031f);
    if(body<.132f){
        float3 aqua=wallLight(p,m,rt,t);
        float3 sea=wallLight(p,m,V(r,min(a,m.angle)),t);
        float shadow=E(.88f,.57f,r)*E(-.78f,.42f,a);
        sea*=1.f-.39f*shadow;
        float arc=gauss((r-1.126f)/.137f);
        arc=mix(gauss((z.y-back)*22.f),arc,E(-.23f,.025f,p.x-m.center.x));
        float bright=arc*(.56f+.49f*smoothN)+.54f*gauss(length((p-tip)/m.rad)*5.7f);
        float2 trails=V(39.f*r,4.23f*(a-1.33f*t));
        float white=E(.48f,.69f,froth(trails+3.8f*chaff)+.128f*(chaff-.5f));
        float frothy=saturate(bright*(.34f+.64f*white));
        sea=mix(sea,SPUME*(.79f+.28f*chaff),frothy);
        sea+=LIGHT*.167f*bright*(.5f+behind);
        float inward=E(.0f,-.051f,body);
        float3 glass=mix(sea,aqua,inward*E(.89f,.52f,r)*.88f);
        float pearls=E(.739f,.943f,noise(p*V(829.f,601.f)+wind*92.f));
        glass+=SPUME*.37f*pearls*E(.48f,.97f,r)*E(.34f,.6f,chaff);
        float soft=E(.915f,.52f,r)*E(-.645f,.3f,a);
        float blade=.031f*soft+px;
        float opacity=E(blade,-blade,body);
        float farSide=E(m.center.x-.129f,m.center.x+.163f,p.x);
        float under=E(m.center.y-.201f,m.center.y+.072f,p.y);
        float centre=E(.892f,.438f,r);
        float backMix=farSide*max(centre,under*E(.85f,.45f,r));
        opacity*=1.f-saturate(backMix*1.59f);
        opacity*=1.f-E(m.center.y-.043f,m.center.y+.069f,p.y)*E(.72f,.39f,r);
        c=mix(c,glass,opacity);
        // Wind-blown sheets of atomised salt water travel back over the ridge.
        float lift=E(back+.112f,back-.005f,p.y)*E(2.58f,-.41f,m.angle);
        float cover=E(.18f,-.032f,p.x-tip.x);
        float fog=gauss((p.y-back+.014f)*18.1f)*lift*cover*E(.113f,.071f,body);
        c=mix(c,SPUME,.59f*fog*E(.28f,.76f,smoothN*.65f+chaff*.35f));
    }
    float curlTip=m.angle;
    float2 skid=V(p.x-tip.x,p.y-tip.y);
    float drops=E(.91f,1.48f,curlTip)*E(4.46f,3.88f,t);
    if(drops>.0f&&skid.y>-.029f){
        float2 strands=V(skid.x*131.f,skid.y*12.f-5.48f*t);
        float n=bank(strands+skid.y*41.f);
        float w=gauss((skid.x-.008f)/.064f)*E(.213f,.015f,skid.y)*drops;
        c=mix(c,MINT*1.16f,w*E(.28f,.683f,n)*.84f);
    }
    float waterline=.127f+.037f*sin(p.x*4.4f+1.07f*t)+.078f*m.finish+.029f*(smoothN-.51f);
    low=E(waterline-.068f,waterline+.038f,p.y);
    return c;
}
float3 crash(float2 p,float t,float3 base,float salt,float px){
    if(t<3.487f)return base;
    float life=t-3.695f;
    float x=.204f+.221f*life;
    float2 q=p-V(.068f*t,.054f*life);
    float2 adv=V(-1.61f*life,.731f*life);
    float wave=gauss((p.x-.214f-.215f*life)/.401f);
    float a=E(-.09f,.44f,life)*(.26f+.113f*wave+.129f*E(.68f,2.19f,life));
    float up=E(-.164f,.25f,life)*.63f*wave;
    float cover=E(x+.059f,x-.393f,p.x);
    float2 uv=V(q.x,q.y+.097f*life+.027f*sin(9.2f*p.x-3.5f*life));
    float n=bank(uv*6.14f+adv);
    float n2=bank(uv*18.75f+V(.72f,-.56f)*life+1.2f*n);
    float n3=bank(uv*58.1f+adv*2.81f+2.45f*n2);
    float veil=bank(uv*V(193.f,58.f)+4.8f*n3+adv*5.01f);
    float swirl=n*.58f+n2*.31f+n3*.11f;
    float peak=.185f+.065f*E(.78f,1.93f,life)-a*(cover+.32f*wave)*(.41f+1.15f*swirl);
    peak-=up*.224f*(.58f+.62f*n2);
    peak+=.133f*(n2-.521f)+.031f*(n3-.48f);
    float front=.186f+max(0.f,life)*.216f+.234f*(n-.49f);
    float crest=p.y-peak;
    float edge=E(-.019f,.016f,crest+.024f*(n3-.476f));
    float side=E(x+.161f,x-.026f,p.x+.144f*(n-.5f));
    float width=E(front+.087f,front-.132f,p.y)*side*E(-.043f,.096f,life);
    float mantle=E(.37f,.51f,n2+.085f*salt);
    float3 dark=C(.083f,.233f,.273f);
    float3 foam=mix(dark,SPUME,E(.19f,.688f,n*.31f+n2*.27f+n3*.28f+veil*.14f));
    foam+=MINT*.28f*mantle*salt;
    foam+=LIGHT*.26f*E(.16f,.0f,crest)*(.56f+.51f*n3);
    foam*=(.59f+.36f*E(.47f,.03f,crest))*(.82f+.39f*veil);
    float mist=E(.136f,.0f,abs(crest))*E(.37f,.56f,n3)*.52f*E(-.031f,.153f,life);
    base=mix(base,SPUME,mist*width);
    base=mix(base,foam,edge*width);
    return base;
}
kernel void undertow(ARGS){
    float t=s.t,px=1.f/s.h;float2 p=lens(pos(ij,s),t);
    float3 bg=skyBand(p,t);
    float low=0.f;
    // Lay down the uninterrupted seascape first, including the strip behind the
    // advancing shoulder. Only the near chop is composited over the barrel.
    float depth=E(.013f,.021f,p.y);
    Look sea={float3(0.f),0.f,0.f};
    if(depth>.0f)sea=seaColor(p,t,px);
    float3 c=breaker(p,mix(bg,sea.color,depth),t,px,low);
    float salt=0.f;
    if(depth>.0f){
        float cover=low;
        cover+=sea.foam*.54f*E(.075f,.173f,p.y);
        c=mix(c,sea.color,saturate(cover*depth));
        salt=sea.foam;
    }
    c=crash(p,t,c,salt,px);
    int i=ij.x+ij.y*s.w;A[i]=float4(c,0.f);B[i]=0.f;
}
kernel void plume(ARGS){
    float2 id=float2(ij);
    float t=s.t;
    float2 random=hash2(id+37.7f);
    float period=.36f+.51f*random.x;
    float time=t/period+random.y;
    float age=fract(time)*period;
    float3 r=float3(hash2(id+floor(time)*1.47f),hash(id-floor(time)*4.1f));
    Curl m=profile(t-age);
    float2 point,v;
    float intensity;
    if(ij.y<5){
        float2 src=rim(m,m.angle);
        point=src+(src-m.center)*(.138f*r.x-.033f);
        v=V(-.043f+.221f*(r.x-.5f),.029f+.427f*r.z);
        intensity=.191f*E(4.04f,3.59f,t)*E(.372f,.047f,age)*E(.11f,1.11f,t);
    }else if(ij.y<28){
        float a=m.angle-1.271f*r.y;
        float2 src=rim(m,a);
        point=src+(src-m.center)*(.122f+.094f*r.x);
        v=V(-.243f-.681f*r.x,-.169f-.313f*r.z);
        intensity=(.107f+.48f*r.z)*E(4.86f,3.86f,t)*E(.61f,.029f,age);
    }else{
        if(t-age<3.69f)return;
        float life=t-age-3.69f;
        point=V(.131f+.339f*life-.501f*r.y,.115f+.136f*life);
        v=V((r.x-.359f)*.831f,-.34f-1.171f*r.z);
        intensity=.189f+.77f*r.x;
    }
    point+=age*v+V(0.f,.819f*age*age);
    intensity*=E(1.f,.61f,age/period)*E(.0f,.12f,age/period);
    float2 coord=point-(lens(point,t)-point);
    float2 drag=.0029f*(v+V(.0f,1.64f*age))*s.h;
    float2 pixel=coord*s.h+.5f*V(s.w,s.h);
    device atomic_uint *salt=(device atomic_uint *)B;
    int count=clamp(int(length(drag))+1,1,9);
    for(int j=0;j<count;j++){
        int2 at=int2(pixel+drag*((j+.5f)/count));
        if(at.x>=0&&at.x<s.w&&at.y>=0&&at.y<s.h){
            atomic_fetch_add_explicit(salt+4*(at.x+s.w*at.y),uint(8192.f*intensity*min(1.f,s.h/856.f)),memory_order_relaxed);
        }
    }
}
kernel void shorebreak(ARGS){
    int i=ij.y*s.w+ij.x;
    float2 p=pos(ij,s);float3 c=A[i].rgb;
    float spray=float(((device uint*)B)[4*i])/8192.f;
    float2 arm=V(1.f,0.f);
    float3 glow=0.f;
    for(int j=0;j<21;j++){
        float2 u=float2(ij)+arm*(.0021f+.0027f*j)*s.h;
        glow+=max(0.f,readAt(A,u,s).rgb-.823f);
        arm=rot(arm,2.39996f);
    }
    c=mix(c,SPUME+.264f*LIGHT,1.f-exp(-spray));
    c+=.013f*glow;
    c*=1.161f-.359f*sq(p);
    c=c/(.94f+.341f*c);
    c=pow(max(.0f,c),float3(.873f));
    c+=.016f*(hash(float2(ij))-.5f);
    writeRGB(rgb,i,c);
}
