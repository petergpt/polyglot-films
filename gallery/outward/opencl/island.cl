// Blue shallows, a volcanic headland, distant sail and two windblown palms.
// These are painted into ray directions. All the foreground sits in 3D.
#define SUN normalize(C(.397f,.636f,-.761f))
#define GOLD C(1.f,.683f,.337f)
#define AIR C(.873f,.966f,1.06f)
#define MANGO C(1.f,.372f,.012f)
#define JADE C(.0018f,.179f,.141f)
#define INK C(.006f,.016f,.022f)
#define BROWN C(.13f,.028f,.006f)
#define INF 10000.f
inline v3 room(v3 d,float f){
    float sky=blur(-.057f,.154f,d.y);
    float sh=sin(d.z*6.41f+d.x*7.41f);
    v3 ground=mix(C(.218f,.069f,.012f),C(.813f,.407f,.073f),sat(-d.y+.3f*sh));
    ground=mix(ground,C(.014f,.49f,.527f),blur(-.41f,-.124f,d.y));
    v3 air=mix(C(1.53f,1.55f,1.41f),C(.064f,.507f,.914f),blur(-.03f,.347f,d.y));
    v3 c=mix(ground,air,sky);
    c*=.756f+.347f*sh;
    c+=C(1.f,.89f,.637f)*(phong(d,SUN,32.f)*4.f+phong(d,SUN,1480.f)*84.f);
    return c+boxes(d,.075f)*.397f;
}
inline v3 sail(v2 uv,v3 under,float f){
    v2 k=rot(uv-V(.74f-.00225f*f,-.041f+.007f*sin(.118f*f)),.014f+.081f*sin(.139f*f));
    if(length(k)>.294f)return under;
    float a=sdSeg2(k,V(0,0),V(0,.223f))-.002f;
    float sailA=sx(fmax(k.x-.001f,.034f-k.y),-k.x-.647f*(.216f-k.y)+.018f*sin(17.32f*k.y),.004f);
    float sailB=sx(fmax(.012f-k.x,.039f-k.y),k.x-.605f*(.192f-k.y),.006f);
    float hull=sdBox2(k+V(0,.006f),V(.135f-.73f*fabs(k.y),.009f))-.003f;
    float reflection=expo((k.y+.051f)*25.f)*expo(k.x*7.08f);
    float fleck=n2(V(k.y*151.f,k.x*8.f+.127f*f));
    under=mix(under,C(.758f,.472f,.167f),reflection*fleck*.403f);
    under+=C(.784f,.981f,.846f)*expo((k.y+.0167f)*191.f)*expo((k.x-.025f)*5.1f)*fleck;
    v3 c=mix(under,C(.091f,.192f,.265f),inv(-.005f,.005f,fmin(a,hull)));
    c=mix(c,C(1.465f,1.24f,.829f),inv(-.004f,.007f,sailA));
    c=mix(c,C(1.829f,.188f,.047f),inv(-.004f,.007f,sailB));
    return c;
}
inline v3 frond(v2 p,float f,v3 c,int i){
    float hand=i==0?1.f:-1.f;
    v2 k=V(p.x*hand+(i==0?2.01f:2.743f),p.y-(i==0?.114f:.313f));
    if(k.x<-.09f||k.x>1.583f)return c;
    float u=k.x;
    k.y-=.511f*(1.f-sq((u-.44f)/.962f))+.114f*sin(f*.039f+5.f*i-1.3f*u)*u;
    float taper=sqrt(sat(1.f-sq((u-.428f)/1.05f)));
    float stalk=inv(.0f,.014f,fabs(k.y)-.014f*taper)*inv(1.4f,1.479f,u);
    int j=k.y>0.f?1:-1;
    float lean=.375f+.189f*u+.152f*sin(2.6f*u-f*.032f);
    float root=u-fabs(k.y)*lean-.238f*k.y*k.y;
    float idx=floor(root*10.5f);
    float seed=h1((int)idx+512*i+j*30);
    float reach=(.444f+.323f*seed)*sqrt(sat(1.f-sq((root-.181f)/1.078f)))*(j>0?.733f:1.f);
    float v=fabs(k.y)/fmax(.004f,reach);
    float strand=fabs(frac(root*10.5f)-.5f+.11f*sin(v*5.f)-.149f*seed+.214f*v*seed);
    float w=(.366f+.219f*seed)*sat(1.f-v*v);
    float leaf=inv(w-.104f,w+.137f,strand)*inv(.94f,1.017f,v);
    leaf*=inv(1.25f,1.376f,root)*blur(-.236f,.01f,root);
    v3 color=mix(C(.008f,.041f,.029f),C(.151f,.376f,.027f),seed*sat(.537f+v));
    color+=C(.416f,.532f,.033f)*expo((v-.68f)*3.4f)*seed*strand;
    return mix(c,color*.663f,fmax(stalk,leaf));
}
inline v3 shore(v3 ray,float f){
    float time=.041667f*f;
    v2 q=4.153f*ray.xy/fmax(.07f,-ray.z);
    float x=q.x,y=q.y;
    v2 sun=V(1.195f,.246f);
    float dist=length(q-sun);
    v3 sky=mix(C(.692f,.884f,.993f),C(.011f,.232f,.752f),blur(-.148f,.467f,y));
    float cloud=fb(q*V(2.9f,10.8f)+V(time*.021f,1.18f));
    sky+=C(.962f,.811f,.571f)*blur(.44f,.72f,cloud)*blur(.023f,.364f,y);
    sky+=C(1.2f,.811f,.328f)*(11.f*inv(.092f,.109f,dist)+1.931f*expo(dist*5.19f)+.241f*expo(dist*2.3f));
    float ridge=fb(V(x*3.81f,6.f))*.152f+.026f*fb(V(x*29.81f,3.f));
    float island=.462f*expo((x+1.37f)*1.924f)+.132f*expo((x+1.f)*5.66f)+ridge-.126f;
    island+=.318f*expo((x-1.94f)*3.34f);
    v3 hills=mix(C(.006f,.055f,.065f),C(.133f,.286f,.258f),sat(ridge*5.61f+2.6f*y-.236f));
    hills+=C(.004f,.065f,.033f)*fb(q*23.f);
    sky=mix(sky,hills,inv(-.008f,.009f,y-island));
    float edge=.153f*expo((x+1.372f)*1.85f)+.105f*ridge-.016f;
    sky=mix(sky,C(.004f,.081f,.047f)+C(.106f,.264f,.045f)*n2(q*41.f),inv(-.007f,.009f,y-edge)*blur(.018f,.086f,edge));
    sky+=C(1.f,.79f,.57f)*expo((y-.015f)*143.f)*blur(.019f,.073f,edge);
    float h=fmax(0.f,-y);
    v2 wave=V(x,9.31f*y)/(h+.625f);
    float turbulence=fb(wave*2.444f+V(.372f,-.611f)*time);
    float chop=n2(wave*6.87f+V(.644f,.825f)*time+2.51f*turbulence);
    v3 sea=mix(C(.004f,.052f,.141f),C(.0018f,.362f,.371f),blur(.025f,.57f,h));
    sea=mix(sea,C(.004f,.121f,.194f),blur(.712f,1.3f,h));
    float reef=fb(V(x*1.713f,y*7.191f)+.271f*chop);
    sea*=.13f+.663f*turbulence+.326f*chop+.417f*reef;
    sea+=C(.003f,.16f,.083f)*blur(.316f,.767f,turbulence*.73f+.417f*reef)*blur(.119f,.244f,h);
    sea+=C(.31f,.671f,.716f)*blur(.718f,1.06f,chop+.225f*turbulence)*(.086f+.245f*reef);
    float sheen=expo((x-sun.x-.112f*chop)*3.72f);
    sea+=C(1.f,.782f,.425f)*(sheen*.067f+(.42f*sheen+.025f)*blur(.79f,1.1f,chop+.19f*turbulence));
    for(int i=0;i<2;i++){
        v2 a=q*V(5.62f,11.5f)*(1.f+1.8f*i)+V(2.47f*i,.211f*time);
        v2 id=floor(a);
        v2 r=h22(id+7.63f*i);
        v2 uv=f2(a)-.269f-.471f*r;
        float sparkle=pow4(pow4(sat(.511f+.49f*sin(17.f*r.y+time*(1.371f+r.x*.849f)))));
        float roll=bokeh(uv*V(.967f,1.016f),.033f+.177f*r.x,.077f);
        sea+=C(1.f,.883f,.621f)*sparkle*roll*(.119f+5.794f*sheen);
    }
    v3 result=mix(sky,sea,inv(-.006f,.005f,y));
    result=sail(q,result,f);
    for(int i=0;i<2;i++)result=frond(q,f,result,i);
    return result;
}
