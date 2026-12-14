// Night Tide | Two stars seen from the surface of a phosphorescent ocean.
#define GLOW .126f
#define EXPOSURE 1.f
#define EDGE .32f
#define COLOR 1.18f
inline float3 redSun(float t){return normalize(float3(-.087f,.123f-.011f*t,-1.f));}
inline float3 blueSun(float t){return normalize(float3(-.348f+.531f*t,.149f-.071f*t,-1.f));}
inline float conjunction9(float t){return ramp(.08f,.166f,distance(blueSun(t),redSun(t)));}
// Directional deep-water modes with a second harmonic to sharpen crests.
inline float4 waves(float2 p,float t,float footprint,int bands){
    float2 direction=normalize(float2(.209f,.986f));
    float k=.813f,amp=.137f;
    float f=.0f,h=.0f;
    float2 slope=.0f;
    for(int i=0;i<bands;i++){
        float phase=dot(p,direction)*k-5.982f*t*sqrt(9.81f*k)+float(i)*13.491f;
        float s=sin(phase),c=cos(phase);
        float a=amp*ramp(3.18f,.73f,k*footprint);
        h+=a*(s+.257f*(s*s-.5f));
        slope+=direction*k*a*c*(1.f+.514f*s);
        if(i<7)f+=a*max(.0f,s)*k;
        float s0=.854f+float(i)*.174f;
        direction=turn(direction,1.901f+sin(s0*4.7f)*.871f);
        if(direction.y<0.f)direction=-direction;
        k*=1.436f;amp*=.622f;
    }
    return float4(h,slope,f);
}
inline float seaHit(float3 o,float3 d,float t){
    if(d.y>0.f)return BIG;
    float v=.0f,last=.0f;
    for(int i=0;i<109;i++){
        float3 p=o+d*v;
        float h=p.y-waves(p.xz,t,.0f,9).x;
        if(h<.0014f){
            for(int j=0;j<6;j++){
                float mid=(last+v)*.5f;
                float3 q=o+d*mid;
                if(q.y<waves(q.xz,t,.0f,12).x)v=mid;else last=mid;
            }
            return v;
        }
        last=v;
        v+=max(.011f+.001f*v,h/(.391f-d.y));
        if(v>236.f)break;
    }
    return .67f/max(.0001f,-d.y);
}
inline float monolith(float x,float where,float wide,float h){
    float k=abs(x-where)/wide;
    return h/(1.f+k*k*k*k);
}
inline float3 headlands(Lattice tex,float3 o,float3 d,float t,float3 beyond,float maxDist=BIG){
    float3 c=beyond;
    if(d.y>.467f || d.z>-.01f)return c;
    for(int i=0;i<3;i++){
        float k=float(i);
        float z=44.f-13.21f*k;
        float r=(-z-o.z)/d.z;
        if(r<0.f || r>maxDist)continue;
        float3 p=o+d*r;
        float x=p.x+.103f*p.y+.129f*fbm(tex,float3(p.x*1.12f,k,31.77f),4);
        float h=0.f;
        if(i==0){
            float valley=ramp(.121f,.45f,abs(x/z+.073f));
            h=(4.72f+4.1f*fbm(tex,float3(x*.174f,5.358f,3.213f),6,.622f))*valley;
            h+=monolith(x,-12.5f,1.7f,3.61f)+monolith(x,9.01f,.743f,4.03f);
        }else if(i==1){
            h=monolith(x,11.41f,2.49f,5.72f)+monolith(x,9.07f,.603f,3.12f);
            h+=monolith(x,-11.53f,1.42f,4.61f)+monolith(x,-13.72f,.687f,4.24f);
            h+=monolith(x,-9.12f,.44f,1.54f);
        }else{
            h=monolith(x,-9.76f,2.073f,4.18f)+monolith(x,9.412f,1.336f,5.69f);
            h+=monolith(x,7.32f,.642f,2.18f)+monolith(x,-7.21f,.362f,2.139f);
        }
        h+=min(.93f,h)*.491f*fbm(tex,float3(x*1.41f,k,4.197f),6,.693f);
        if(p.y>=h || h<.076f)continue;
        float face=fbm(tex,float3(4.71f*p.x,.622f*p.y,k),5,.678f);
        float shoulder=fbm(tex,float3(x*1.237f,k,.37f*p.y),5,.577f);
        float glaze=ramp(-.133f,.616f,face+.73f*shoulder);
        float glow=ramp(1.41f,.039f,h-p.y);
        float3 cliffs=float3(.008f,.004f,.017f)*(.914f+.43f*face);
        float haze=exp(-.71f*k)*(.057f+.139f*exp(-1.03f*p.y));
        float3 scatter=float3(.881f,.232f,.146f)*(.182f+.818f*conjunction9(t));
        float3 copper=float3(.126f,.033f,.017f)*(.47f*glow+.283f*glaze)*(.461f+.539f*face+.32f*glaze);
        c=cliffs+haze*scatter+copper+float3(.044f,.017f,.043f)*ramp(.36f,0.f,p.y);
    }
    return c;
}
inline float3 sky9(Lattice tex,float3 o,float3 d,float t,float px,bool reflect){
    float3 giant=redSun(t),star=blueSun(t);
    float occ=conjunction9(t);
    float g=length(d-giant),s=length(d-star);
    float h=max(.0f,d.y);
    float3 high=float3(.0021f,.003f,.021f)+float3(.093f,.038f,.106f)*exp(-h*6.791f);
    float3 mist=mix(float3(.317f,.039f,.058f),float3(.83f,.197f,.089f),occ)*exp(-h*13.43f);
    float3 c=high+mist;
    c+=float3(.891f,.194f,.042f)*exp(-g*7.931f);
    float3 st=(stars(d,px)+.62f*galaxy(tex,rotZ(d,.631f)))*ramp(.167f,.462f,h);
    c+=st*(.418f-.28f*occ);
    float3 obs=d*5.312f;
    float3 uv=obs*float3(1.3f,8.6f,1.3f)+float3(t*.212f,.0f,.48f);
    float3 curl=vectorF(tex,uv*.228f,4,.714f);
    float cloud=fbm(tex,uv+curl*.961f,reflect?4:7,.647f);
    float wisps=ramp(-.112f,.871f,cloud+.541f*curl.y)*ramp(-.043f,.296f,h);
    float3 shafts=float3(1.231f,.269f,.102f)*(exp(-g*5.4f)+occ*exp(-s*5.1f));
    float3 veil=high*.629f+shafts*(.873f+.311f*signedN(tex,uv*3.62f));
    float r=.106f;
    float big=ramp(r+px,r-px,g);
    float limb=sqrt(saturate(1.f-sq(g/r)));
    float turb=fbm(tex,d*float3(84.f,162.f,21.f),4,.54f);
    float3 fire=mix(float3(1.211f,.083f,.004f),float3(4.911f,1.547f,.251f),limb);
    fire*=float3(.48f+.751f*ramp(.0f,.26f,h),.31f+.984f*ramp(.02f,.25f,h),.17f+1.14f*ramp(.01f,.27f,h));
    float stripe=fbm(tex,d*float3(9.67f,246.f,23.f)+float3(t*.41f,1.f,7.f),5,.693f);
    float stratus=ramp(.076f,.974f,stripe+.56f*cloud)*ramp(.243f,.044f,h);
    fire*=1.f-.631f*stratus;
    c=mix(c,fire*(1.f+.103f*turb),big);
    float other=ramp(.031f+px,.031f-px,s);
    float3 little=float3(1.61f,1.389f,1.121f);
    c+=little*(1.f-big)*(other*8.1f+occ*(.00131f/(s*s+.00011f)+.28f*exp(-8.1f*s)));
    c+=occ*little*.071f*exp(-abs(d.y-star.y)*298.f-s*2.57f);
    c=mix(c,veil,.768f*wisps);
    c=mix(c,veil*.671f,stratus*.348f);
    return headlands(tex,o,d,t,c);
}
inline float3 swell9(Lattice tex,float3 o,float3 d,float t,float px,float jitter){
    float hit=seaHit(o,d,t);
    if(hit>174.f)return sky9(tex,o,d,t,px,false);
    float3 p=o+d*hit;
    float4 surface=waves(p.xz,t,px*hit*.81f,22);
    float2 ripples=curl3(tex,float3(p.xz*17.81f+t*.628f,t*1.87f)).xy;
    float3 n=normalize(float3(-surface.y,1.f,-surface.z)+.051f*float3(ripples.x,0.f,ripples.y)*exp(-.17f*hit));
    float3 bounce=reflect(d,n);
    bounce.y=max(.009f,bounce.y);
    float3 reflected=sky9(tex,p,bounce,t,px*1.53f,true);
    reflected*=.27f+.73f*ramp(-.14f,.041f,reflect(d,n).y);
    float fresnel=.036f+.964f*powr(saturate(1.f+dot(n,d)),4.f);
    float bright=conjunction9(t);
    float3 deep=float3(.004f,.012f,.031f);
    float3 sea=deep*(.273f+.761f*bright);
    float2 q=p.xz+surface.yz*.06f;
    float foam=fbm(tex,float3(q*11.7f,t),4,.669f);
    float glow=ramp(.269f,.623f,surface.w+.12f*foam)*ramp(.164f,1.03f,foam+.681f);
    float backlit=powr(saturate(dot(d,redSun(t))),6.f)*ramp(.0f,.19f,surface.x);
    sea+=float3(.006f,.167f,.181f)*backlit;
    float dust=fbm(tex,float3(q*76.f+surface.yz,t),3,.69f);
    float3 sparkle=float3(.009f,.57f,.81f)*glow*glow*(.137f+.747f*(1.f-bright));
    sparkle*=.664f+1.81f*ramp(.0f,.917f,dust);
    sea=mix(sea,reflected,fresnel)+sparkle;
    float3 mist=mix(float3(.161f,.049f,.093f),float3(.416f,.126f,.057f),bright);
    float3 output=mix(sea,mist,1.f-exp(-.013f*hit));
    return hit>9.f ? headlands(tex,o,d,t,output,hit) : output;
}
SHOT{
    float3 c=0.f;
    for(int i=0;i<9;i++){
        float v=(float(i)+.5f)/9.f;
        float t=saturate(u.phase+(v-.5f)*.38f*min(.007f,u.dt));
        float2 sub=fract(float2(v*4.f,v*7.f+.781f))-.5f;
        float3 o=float3(-.516f+1.13f*t,.648f+.041f*sin(t*11.6f),2.32f-2.77f*t);
        float3 d=normalize(float3(film(float2(xy)+sub,u),-1.135f));
        c+=swell9(tex,o,rotX(d,.021f),t,u.pixelScale,dither(xy));
    }
    hdr.write(float4(c/9.f,1.f),xy);
}
