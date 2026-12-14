// 12 | Oven spring. Gas expands the loaf, a curved score tears open,
// and the surface browns while the flour and the centre stay pale.
#define SAMPLES 5
#define HALATION .092f
#define VIGNETTE .169f
inline float oven12(float t){return .71f*blur(.014f,.707f,t)+.29f*blur(.137f,.98f,t);}
inline v3 loaf12(v3 p,float t){
    float rise=oven12(t);
    p.y+=.476f;
    p.x/=1.226f+.191f*rise;
    p.z/=.719f+.147f*rise;
    p.y/=.446f+.521f*rise;
    p.z=-p.z;
    return p;
}
inline v3 score12(v2 p,float t){
    float wave=.136f*(1.1f-p.x*p.x)+.079f*p.x+.035f*sin(4.9f*p.x);
    float v=p.y-wave;
    float g=blur(.187f+.054f*p.x,.72f+.19f*p.x,t);
    float seam=.019f+.138f*g;
    float gap=fabs(v)-seam*sqrt(sat(1.f-sq(p.x*1.179f)));
    float profile=fmax(gap,fabs(p.x)-.854f)+g*(.0181f*sin(61.f*p.x+7.f*p.y)+.0061f*cos(104.f*p.x-28.f*p.y));
    return C(profile,v,g);
}
inline float bread12(v3 p,float t){
    v3 q=loaf12(p,t);
    v3 cut=score12(q.xz,t);
    float aperture=1.f-blur(.014f,.092f,cut.x);
    float depth=.027f+.052f*cut.z;
    float ridge=.109f*cut.z*expo((cut.x+.007f)*15.3f)*blur(-.044f,.036f,cut.y);
    float tear=.018f*cut.z*aperture*sin(38.2f*q.x+5.3f*q.z)*sin(24.7f*q.z);
    float pore=.011f*sin(15.f*q.x+7.3f*q.z)*cos(18.6f*q.z+3.21f*q.y)+.006f*cos(33.3f*q.y)*sin(31.f*q.x);
    q.y+=blur(.014f,.274f,q.y)*(aperture*depth-ridge+tear+pore);
    float r=sqrt(pow(fabs(q.x),2.634f)+pow(fabs(q.z),2.367f)+q.y*q.y);
    return fmax((r-1.f)*.397f,-.66f-p.y);
}
inline v3 face12(v3 p,float t){
    v2 e=V(.001f,-.001f);
    return normalize(e.xyy*bread12(p+e.xyy,t)+e.yyx*bread12(p+e.yyx,t)+
                     e.yxy*bread12(p+e.yxy,t)+e.xxx*bread12(p+e.xxx,t));
}
inline float grain12(v2 uv){
    // Razor-cut wheat ears on the unscored shoulder.
    float x=uv.x;
    float y=uv.y+.428f+.154f*x*x-.068f*uv.x;
    float stem=sdSeg2(V(x,y),V(-.694f,0),V(.623f,0))-.006f;
    for(int j=0;j<7;j++){
        float u=x+.501f-.163f*j+.012f*cos(3.17f*j);
        float s=y>0.f?1.f:-1.f;
        v2 q=rot(V(u,s*y)-V(.069f,.104f),-.826f-.096f*cos(j*1.2f));
        float sliver=(length(q*V(7.61f,31.23f+2.71f*cos(1.83f*j)))-1.f)*.037f;
        stem=fmin(stem,sliver);
    }
    return stem;
}
inline v4 crust12(v3 q,float t){
    v3 cut=score12(q.xz,t);
    v2 uv=q.xz*(1.68f-.741f*q.y);
    float husk=grain12(q.xz);
    float a=fb(uv*21.f),fine=n2(uv*262.f),g=n2(uv*116.f);
    float rough=.038f*(a-.47f)+.014f*(g-.5f);
    float inside=inv(-.021f,.024f,cut.x+rough);
    v4 cell=cells(uv*V(51.f,46.f)+.32f*a,.97f);
    float dent=expo(length(cell.xy)/(.029f+.328f*pow4(cell.z)));
    float blister=expo((length(cell.xy)-.303f)*8.26f);
    float crack=inv(.013f,.064f,cell.w)*blur(.327f,.659f,a)*blur(.21f,.84f,t);
    float mark=inv(-.012f,.008f,husk+.0167f*(g-.5f));
    float height=.0033f*a+.0011f*g+.00044f*fine-.0019f*crack-.0038f*mark+.00081f*blister;
    height+=inside*(.012f*a-.012f*dent+.0021f*g);
    return W(height,inside,mark,dent+.32f*crack);
}
inline v3 toast12(v3 p,v3 n,v3 ray,float t){
    v3 q=loaf12(p,t);
    v4 layer=crust12(q,t);
    float e=.0012f;
    v3 b=C(crust12(q+C(e,0,0),t).x,crust12(q+C(0,e,0),t).x,crust12(q+C(0,0,e),t).x);
    b=(b-layer.x)/e;
    n=normalize(n-.68f*(b-n*dot(b,n)));
    v2 uv=q.xz*(1.68f-.741f*q.y);
    float f=n2(uv*332.f),g=fb(uv*39.67f),a=fb(q.xz*8.12f);
    float bake=blur(.113f,.973f,t);
    float stain=blur(.14f,1.18f,bake+.62f*(a-.44f)+.32f*(g-.5f));
    v3 dark=mix(C(.987f,.536f,.184f),C(.256f,.046f,.006f),stain);
    dark*=.621f+.481f*g+.268f*f;
    float rings=cos(48.f*length(q.xz*V(.739f,1.f))+.71f*a);
    float flour=blur(.485f,.69f,g*.27f+f*.148f+.471f*a+.027f*rings+.039f);
    flour*=.741f+.119f*inv(.183f,.84f,bake);
    v3 base=mix(dark,C(.873f,.775f,.536f),flour);
    base=mix(base,C(.106f,.021f,.003f)*(.61f+.56f*f),layer.z*(.366f+.439f*bake));
    v3 pocket=mix(C(1.39f,.883f,.397f),C(.834f,.287f,.043f),.38f*bake+.38f*a);
    pocket*=.67f+.59f*g+.21f*f;
    base=mix(base,pocket,layer.y);
    base*=1.f-.672f*sat(layer.w);
    v3 l=normalize(C(-.636f,.71f,.48f));
    v3 back=normalize(C(.28f,.49f,-.86f));
    float occ=1.f;
    for(int j=1;j<4;j++){
        float d=.043f*j;
        occ*=.53f+.47f*sat(2.24f*bread12(p+d*n,t)/d);
    }
    float rim=pow4(1.f-sat(-dot(n,ray)));
    v3 diffuse=C(1.f,.774f,.528f)*(.118f+.858f*sat(dot(n,l)))+C(1.56f,.531f,.053f)*sat(dot(n,back));
    v3 color=base*diffuse*occ;
    color+=C(1.54f,.719f,.163f)*rim*.714f*sat(n.y+.29f);
    color+=C(.128f,.057f,.008f)*phong(refl(ray,n),l,22.f)*stain;
    return color*(.27f+.73f*blur(-.663f,-.402f,p.y));
}
inline v3 art(v2 uv,float t,float px,v2 lens){
    float rise=oven12(t);
    float theta=.516f+.509f*t;
    v3 target=C(0,-.389f+.286f*rise,0);
    v3 eye=target+ry(C(0,4.52f*sin(theta),4.52f*cos(theta)),.52f-.84f*t);
    v3 ray=camera(eye,target,uv,4.14f-.29f*rise);
    v3 lensPt=ry(rx((v3)(lens*.026f,0.f),-theta),.52f-.84f*t);
    eye+=lensPt;ray=normalize(ray-lensPt/4.21f);
    float a=2.73f;
    v3 color=C(.031f,.003f,.001f)+C(.73f,.091f,.006f)*expo((uv.y-.799f)*6.4f);
    int hit=0;
    for(int j=0;j<141;j++){
        v3 p=eye+a*ray;
        float h=bread12(p,t);
        if(h<.00084f){hit=1;break;}
        if(p.y<-.664f||a>6.79f)break;
        a+=h*.839f;
    }
    if(hit){
        v3 p=eye+a*ray;
        color=toast12(p,face12(p,t),ray,t);
    }else if(ray.y<0.f){
        float dist=(-.663f-eye.y)/ray.y;
        v3 p=eye+dist*ray;
        float stone=fb(p.xz*12.57f),fine=n2(p.xz*172.f);
        float silhouette=length(p.xz*V(.721f,1.f));
        float dust=blur(.647f,.881f,.32f*stone+.277f*fine+.417f*fb(p.xz*4.56f));
        float heat=blur(1.2f,3.34f,-p.z);
        v3 floorCol=C(.029f,.017f,.012f)*(.35f+.79f*stone+.13f*fine)+C(.249f,.146f,.074f)*dust;
        floorCol*=.098f+.902f*blur(.672f,1.43f,silhouette);
        floorCol+=C(1.11f,.151f,.004f)*heat*heat*(.084f+.82f*fb(p.xz*2.13f-lens*.061f+t*.319f));
        color=mix(floorCol,color,blur(6.74f,11.41f,dist));
    }
    // Rising flour catches the rear lamp. The steam turns over as the crust sets.
    v2 q=uv*V(1.97f,.84f)-V(0,1.33f*t);
    float v=fb(q*2.29f+1.83f*fb(q*3.17f+1.314f*t));
    float steam=blur(.536f,.812f,v)*blur(-.539f,.613f,uv.y)*(.167f+.833f*rise);
    color+=C(.873f,.626f,.386f)*steam*(.127f+.261f*sin(t*PI));
    for(int j=0;j<3;j++){
        v2 z=uv*(5.47f+2.14f*j)+V(.38f,-1.29f)*t*(2.71f+1.13f*j);
        v2 seed=h22(floor(z)+3.67f*j);
        float mote=expo(length(f2(z)-.146f-.708f*seed)*23.55f);
        color+=C(1,.699f,.286f)*mote*pow4(seed.y)*blur(.16f,.63f,t)*(.26f+.88f*blur(-.56f,.81f,uv.y));
    }
    return color;
}
