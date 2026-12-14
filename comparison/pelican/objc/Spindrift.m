// The breaker is centred on one point in the harbour, independent of
// the camera. Columns leave the wall at staggered times. The sheet,
// rim of foam and the airborne droplets share the same launch geometry.
typedef struct {
    float x,z,launch,speed,drift,force,s,u;
} Jet;
static float focusOfWave(float t){
    return travel(3)-travel(t)-.496f;
}
static Jet launch(float s,int row,float t){
    float bands=.89f*peak(s+.331f,.421f)+.568f*peak(s-.39f,.28f);
    float f=step(1.03f,.62f,A(s));
    float n=noise(7.27f*s+row*3.4f)+.398f*noise(16.95f*s+row*11.31f);
    float force=sat((bands*.818f+.22f)*f);
    float start=2.951f+.056f*row+.101f*A(s+.283f)+.058f*noise(7*s+6*row);
    float speed=(5.41f+5.62f*bands+2.36f*(n-.587f))*powf(sat(f),.349f)*(1-.182f*row);
    Jet a={focusOfWave(t)+s*(3.131f+.13f*row),-3.67f+.321f*row,start,speed,
        s*1.57f-1.15f+.561f*(n-.83f),force,s,n};
    return a;
}
static V waterAt(Jet j,float t,float u,int row){
    float age=MX(0,t-j.launch),q=age*u;
    float height=MX(0,j.speed*age-10.64f*age*age);
    float ripple=noise(5.41f*u-4.73f*age+36.3f*j.s)-.5f;
    float x=j.x+q*(j.drift-.55f*u)+ripple*.081f*u-.281f*sq(sq(u))*age;
    float z=j.z-.62f*q*u-.172f*S(PI*u)+ripple*.12f;
    return v(x,.126f+height*(1-.6f*step(.334f,.78f,age))*(1-sq(1-u))+.421f*step(.703f,.265f,age)*u,z);
}
static void breaker(Sculpture *sc,float t){
    // Incoming crest, which steepens and breaks just before the burst.
    float z=-3.46f-MX(0,2.955f-t)*8.21f;
    float rise=pulse(2.43f,3.014f,3.143f,3.71f,t);
    Grid sea=[sc patch:144 by:28];
    F(i,145){
        float s=i/72.f-1;
        float swell=(1.437f+.49f*noise(s*8)+.137f*noise(s*53))*rise*step(1,.29f,A(s));
        F(j,29){
            float u=j/28.f;
            float f=step(0,.641f,u)*step(.995f,.684f,u);
            float high=tide-.059f+f*swell;
            V p=v(focusOfWave(t)+s*3.93f,high,z+(u-.68f)*3.41f+.49f*f+.49f*(noise(6*s-.91f*t)-.5f));
            float lace=(noise2(32*s,7*u)+.286f*noise2(89*s,12*u));
            V c=mix(rgb(0x116989),rgb(0x57cdc4),f*.831f);
            c=mix(c,rgb(0xfff2c9),step(.776f,.985f,f+lace*.421f-.158f));
            put(sc,sea,i,j,p,c,Sea);
        }
    }[sc finish:sea closed:NO];
    if(t<2.94f)return;
    F(layer,3){
        Grid sheet=[sc patch:268 by:36];
        F(i,269){
            float s=i/134.f-1;
            Jet l=launch(s,layer,t);
            float age=t-l.launch;
            F(j,37){
                float u=j/36.f;
                V p=waterAt(l,t,u,layer);
                if(age<0)p.y=tide-.156f;
                float a=noise2(83.13f*s+u*.967f,3.61f*u-3.18f*t);
                float b=noise2(152.7f*s-u*.14f,16*u-4.33f*t);
                float c=noise2(27.9f*s,3*u-1.04f*t);
                float lace=.46f*a+.28f*b+.26f*c;
                float foam=step(.618f,.871f,lace+.265f*sq(u)+.163f*step(.68f,.955f,u));
                V glass=mix(rgb(0x0a627e),rgb(0x66c6c4),.24f+lace*.74f);
                V mist=mix(rgb(0x86d8d1),rgb(0xb6eddb),a);
                V color=mix(glass,mist,.42f*layer*step(.2f,.95f,u));
                color=mix(color,v(233,248,225)+v(39,9,-4)*u,foam);
                color=mix(color,v(255,225,156),.28f*pow4(u));
                put(sc,sheet,i,j,p,color,Sea);
            }
        }[sc finish:sheet closed:NO];
    }
}
static inline void spray(Buffer buf,Lens cam,V p,float rx,float ry,V color,float alpha,float softness){
    if(p.y<.13f||alpha<.006f)return;
    V pt=project(cam,p);
    float scale=cam.d/pt.z;
    rx*=scale;ry*=scale;
    alpha*=MN(1,rx*ry*1.62f);
    rx=MX(.88f,rx);ry=MX(.88f,ry);
    int x0=MX(0,floorf(pt.x-rx)),x1=MN(buf.w-1,ceilf(pt.x+rx)),y0=MX(0,floorf(pt.y-ry)),y1=MN(buf.h-1,ceilf(pt.y+ry));
    if(x1<x0||y1<y0)return;
    for(int y=y0;y<=y1;y++){
        float yy=sq((y-pt.y)/ry);
        Pixel *row=buf.pix+y*buf.w;
        for(int x=x0;x<=x1;x++){
            float d2=yy+sq((x-pt.x)/rx);
            if(d2>=1||row[x].z<pt.z-.011f)continue;
            float amount=alpha*sat((1-d2)*softness);
            row[x].pix=pack(mix(unpack(row[x].pix),color,amount));
        }
    }
}
static void spindrift(Buffer buf,Lens cam,float t){
    if(t<2.93f)return;
    F(i,2200){
        int k=31*i+444;float s=h(k)*2-1;Jet j=launch(s,i%3,t);
        float age=t-j.launch;
        float alpha=pulse(-.013f,.087f,.44f,.837f,age)*step(1.015f,.799f,A(s));
        if(alpha<.002f)continue;
        float u=1-.583f*sq(h(k+1));
        V point=waterAt(j,t,u,i%3);
        point+=v((h(k+2)-.5f)*.396f,(h(k+3)-.415f)*.33f,h(k+4)*.382f);
        float r=(.015f+.117f*sq(h(k+7)))*(.56f+.66f*j.force);
        V glow=mix(v(153,217,212),v(271,255,222),u*.76f+h(k+12)*.21f);
        spray(buf,cam,point,r*1.16f,r,glow,.76f*alpha,1.6f);
        if(i<211)spray(buf,cam,point+Y*.16f,.436f,.341f,glow,.094f*alpha,1);
    }
    // Individual, wind-blown droplets with ballistic rise and fall.
    F(i,8050){
        int k=73*i+3882;
        float s=h(k)*2-1;
        Jet l=launch(s,i%3,t);
        float vel=l.speed*(.699f+.52f*h(k+1))+.957f;
        float age=t-l.launch-.09f*h(k+2);
        if(age<=0)continue;
        float speed=(h(k+3)-.51f)*(3.23f+l.force*6.74f);
        V point=v(l.x+age*(l.drift+speed)-.597f*age*age,.376f+vel*age-10.64f*age*age,l.z+age*(h(k+5)-.371f)*2.43f);
        if(point.y<.217f||point.y>6.8f)continue;
        float r=.0035f+.021f*pow4(h(k+6));
        float strength=pulse(0,.061f,.57f+h(k+11)*.42f,1.12f,age)*step(6.5f,4.81f,point.y);
        V c=mix(rgb(0xbef7f1),v(307,273,192),.39f+h(k+10)*.7f);
        float bokeh=(i%9==0?.012f:0)+.003f;
        if(i%14==0)spray(buf,cam,point,r*3.48f+bokeh,r*3.67f+bokeh,c,.27f*strength,1);
        spray(buf,cam,point,r+bokeh,r*(1.21f+.113f*A(vel-21.28f*age))+bokeh,c,strength*(i%9==0?.51f:.941f),2.37f);
    }
}
static void surf(Buffer buf,Lens cam,float t,Sculpture *sc){
    if(t<2.43f||t>4.42f)return;
    [sc clear];
    breaker(sc,t);distant(sc,cam,buf);spindrift(buf,cam,t);
}
