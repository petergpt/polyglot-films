// 07 | The grill. Each ingredient has its own landing time, bounce,
// rigid-body tilt and radial movement. The lens stays with the top bun.
#define SAMPLES 5
#define VIGNETTE .162f
#define HALATION .11f
typedef struct {float t;v4 place[8];} tray7;
inline float jump7(int id,float t){
    if(id==0)return 0.f;
    float v=sat((t-.079f*id+.055f)/.371f);
    float bounce=fmax(0.f,sin((t-.079f*id-.316f)*37.f))*exp(-19.f*fmax(0.f,t-.079f*id-.316f));
    return 1.f-v*v+(v>=1.f?.079f*bounce:0.f);
}
inline tray7 stage7(float t){
    tray7 a;a.t=t;
    for(int j=0;j<8;j++){
        float fall=jump7(j,t);
        float y=j==0?-.556f:j==1?-.411f:j==2?-.291f:j==3?-.042f:j==4?.126f:j==5?.201f:j==6?.302f:.347f;
        float dx=(h1(j+22)-.5f)*1.13f;
        a.place[j]=W(dx*fall,y+fall*(.224f*j+.103f),fall*(h1(j+18)-.5f)*.35f,fall);
    }
    return a;
}
inline v3 layer7(v3 p,tray7 a,int id){
    v4 o=a.place[id];
    v3 q=rz(p-o.xyz,(.17f*sin(3.78f*id)+.073f)*o.w);
    return ry(q,.71f*id-1.26f*o.w);
}
inline float round7(float r,float y,float radius,float ht,float e){
    return sdBox2(V(r,y),V(radius-e,ht-e))-e;
}
inline float veil7(v3 q,float t,int id){
    float r=length(q.xz),a=atan2(q.z,q.x);
    float w=.836f+.087f*sin(9.f*a)+.047f*cos(17.f*a)+.021f*cos(a*47.f);
    float pleat=.024f*sin(a*11.f+1.77f*t)+.019f*sin(18.f*a+13.f*r)+.017f*cos(24.f*a-21.f*r)+.016f*sin(35.f*a+7.f*r)+.011f*sin(63.f*a+33.f*r);
    float edge=blur(.44f,.884f,r);
    return sx(fabs(q.y-pleat*edge)-.015f, r-w,.022f)*.471f;
}
inline float meat7(v3 q){
    float r=length(q.xz);
    float lump=.012f*cos(q.x*22.f)*sin(q.z*31.f)+.016f*sin(26.f*q.y+43.f*q.x)*cos(28.f*q.z)
              +.0053f*sin(91.f*q.x)*cos(66.f*q.z-90.f*q.y);
    return (round7(r,q.y,.789f,.106f,.065f)+lump*(.21f+.71f*inv(.076f,.111f,q.y)))*.69f;
}
inline float cheese7(v3 q){
    q=ry(q,.719f);
    float rad=length(q.xz),a=atan2(q.z,q.x);
    float edge=sdBox2(q.xz,V(.676f,.661f))-.031f;
    float droop=blur(.729f,.975f,rad);
    float cut=.126f-.216f*droop+.0072f*sin(q.x*9.4f)*sin(10.f*q.z);
    float d=sx(fabs(q.y-cut)-.022f,edge,.031f);
    return d*.598f;
}
inline v2 map7(v3 p,tray7 a) {
    v2 best=V(p.y+.669f,0);
    for(int id=0;id<8;id++){
        v4 place=a.place[id];
        float floorD=fabs(p.y-place.y)-(.35f*place.w+(id==7?.493f:.163f));
        if(floorD>best.x || (floorD>.18f && id!=7)){best.x=fmin(best.x,floorD);continue;}
        v3 q=layer7(p,a,id);
        float d=2.f,tag=0.f;
        if(id==0){
            d=round7(length(q.xz),q.y,.777f,.116f,.088f);
            tag=1.f;
        }else if(id==7){
            float r=length(q.xz);
            d=(length(V(r,.792f*q.y/.486f))-.809f)*.641f;
            d=sx(d,-q.y-.011f,.093f)+.004f*cos(q.x*15.2f)*sin(q.z*13.6f);
            tag=7.f;
        }else if(id==1 || id==6){
            d=veil7(q,a.t,id);tag=id==1?2.f:8.f;
        }else if(id==2 || id==3){
            float patty=meat7(q),cheese=cheese7(q);
            d=fmin(patty,cheese);tag=(id==2?3.f:5.f)+(cheese<patty?1.f:0.f);
        }else if(id==4){
            for(int k=0;k<4;k++){
                v2 z=q.xz-dir(k*1.57f)*.371f;
                float gap=fabs(length(z)-(.329f+.064f*sin(4.f*k)));
                d=fmin(d,sdBox2(V(gap,q.y+.017f*cos(11.f*z.x)),V(.039f,.026f))-.012f);
            }
            tag=9.f;
        }else {
            for(int k=0;k<3;k++){
                v2 z=q.xz-dir(k*2.094f)*.389f;
                d=fmin(d,round7(length(z),q.y-.015f*k+.027f*sin(8.f*z.x),.406f,.056f,.031f));
            }
            tag=10.f;
        }
        if(d<best.x)best=V(d,tag);
    }
    return best;
}
inline v3 norm7(v3 p,tray7 a){
    v2 e=V(.0014f,-.0014f);
    return normalize(e.xyy*map7(p+e.xyy,a).x+e.yyx*map7(p+e.yyx,a).x+
                     e.yxy*map7(p+e.yxy,a).x+e.xxx*map7(p+e.xxx,a).x);
}
inline v3 grill7(v3 p,v3 n,v3 d,int mat,tray7 a) {
    int id=mat==1?0:mat==7?7:mat==2?1:mat==8?6:mat==9?4:mat==10?5:mat<=4?2:3;
    v3 q=layer7(p,a,id);
    float micro=n3(q*209.f),grain=fb3(q*28.f),wash=fb3(q*5.4f),fine=n3(q*82.f);
    v3 bump=C(n3(q*91.f),micro,n3(q*94.f+8.f))-.5f;
    v3 base=C(.061f,.021f,.008f);
    float amp=.07f,gloss=.013f,rough=.21f,occlusion=1.f;
    if(mat==1||mat==7){
        float top=mat==7?blur(-.071f,.34f,q.y):inv(-.11f,.021f,q.y);
        float toast=blur(.08f,.91f,.57f*top+.74f*wash+.13f*grain);
        base=mix(C(1.67f,.91f,.311f),C(.586f,.11f,.012f),toast);
        base*=.396f+.51f*grain+.21f*micro;
        amp=.129f;gloss=.04f;
        if(mat==7){
            // Oval sesame seeds in irregular rings on the top bun.
            v4 c=cells(q.xz*11.9f,.96f);
            v2 u=rot(c.xy,c.z*13.81f);
            float r=length(u*V(2.95f,7.31f));
            float seed=inv(.817f,1.07f,r)*blur(.09f,.241f,q.y)*blur(.17f,.22f,c.z);
            base*=1.f-.38f*expo((r-1.f)*3.41f)*blur(.15f,.24f,q.y);
            base=mix(base,C(1.41f,.845f,.515f)*(.69f+.44f*micro),seed);
            n=normalize(n+seed*C(c.x,.13f,c.y)*1.82f);
        }
    }else if(mat==3||mat==5){
        float charred=blur(.189f,.87f,grain+.11f*sin(q.x*26.f)+.21f*(fine-.49f));
        base=mix(C(.012f,.003f,.0011f),C(.305f,.068f,.018f),charred);
        base*=.39f+.89f*micro;
        gloss=.001f+.089f*pow4(fine)+.021f*grain;rough=.073f;amp=.963f;
        base+=C(.91f,.46f,.154f)*blur(.891f,.97f,fine)*.41f;
    }else if(mat==4||mat==6){
        base=C(1.17f,.285f,.004f)*(.93f+.13f*grain);
        gloss=.035f;rough=.144f;amp=.014f;
    }else if(mat==2||mat==8){
        float vein=expo(sin(23.f*atan2(q.x,q.z)+3.f*grain)*5.9f);
        base=mix(C(.019f,.119f,.003f),C(.222f,.653f,.015f),.63f*grain+.28f*vein+.17f*micro);
        base+=C(.129f,.174f,.009f)*blur(.65f,.86f,length(q.xz));
        amp=.241f;gloss=.026f;
    }else if(mat==9){
        float ring=pow4(sin(length(q.xz)*69.f+5.f*grain));
        base=mix(C(.538f,.085f,.249f),C(1.23f,.743f,.981f),.36f+.57f*ring);
        gloss=.051f;
    }else{
        base=C(1.47f,.027f,.007f)*(.53f+.81f*grain);gloss=.05f;
        if(n.y>.48f)base+=C(.414f,.13f,.003f)*wash;
    }
    for(int i=0;i<4;i++){
        float dist=.013f+.0086f*i*i*i;
        float h=map7(p+n*dist,a).x;
        occlusion*=.39f+.61f*sat(h*1.56f/dist);
    }
    n=normalize(n+amp*bump);
    v3 key=normalize(C(-.53f,.69f,.65f));
    v3 back=normalize(C(.766f,.39f,-.64f));
    v3 r=refl(d,n);
    float diffuse=sat(dot(n,key));
    float rim=sat(dot(n,back));
    float fall=pow4(sat(1.f+dot(d,n)));
    v3 color=base*(C(1,.87f,.72f)*(.155f+diffuse*.89f)+C(1,.46f,.089f)*rim*.89f+C(.11f,.092f,.091f)*sat(.51f+n.y));
    color+=gloss*(boxes(r,rough)*C(1,.82f,.59f)+C(5.21f,2.31f,.58f)*phong(r,back,39.f));
    color+=C(1.37f,.52f,.139f)*fall*rim*.672f;
    return color*(.083f+.917f*occlusion);
}
inline v3 art(v2 uv,float t,float px,v2 lens){
    tray7 tray=stage7(t);
    float high=tray.place[7].y-.347f;
    float zoom=5.17f/(1.f+.687f*high);
    float az=-.25f+.63f*t;
    v3 target=C(.0f,-.003f+.493f*high,0);
    v3 eye=target+ry(C(0,.84f+.43f*sin(t*PI),4.86f),az);
    v3 d=camera(eye,target,uv,zoom);
    v3 aperture=(v3)(lens*.018f,0.f); eye+=aperture;d=normalize(d-aperture/4.61f);
    float depth=2.86f;
    int mat=0;
    for(int i=0;i<112;i++){
        v3 p=eye+d*depth;
        v2 h=map7(p,tray);
        if(h.x<.00072f){mat=(int)h.y;break;}
        if(depth>7.1f || (length(p.xz)>2.f && depth>4.8f))break;
        depth+=h.x*.83f;
    }
    float glow=expo(length(uv-V(.91f,.046f))*.92f);
    v3 color=C(.005f,.00077f,.00036f)+C(.128f,.028f,.0063f)*glow;
    for(int i=0;i<3;i++){
        v2 f=uv*(1.69f+1.37f*i)+V(3.16f*i,.12f*t);
        v2 b=h22(floor(f));
        color+=C(.989f,.379f,.062f)*pow4(b.x)*bokeh(f2(f)-.37f-.26f*b,.165f*b.x+.062f,.092f)*.27f;
    }
    if(mat!=0){
        v3 p=eye+d*depth;
        color=grill7(p,norm7(p,tray),d,mat,tray);
    }else{
        float dist=(-.666f-eye.y)/d.y;
        if(dist>0.f){
            v3 p=eye+dist*d;
            float wood=fb(p.xz*V(3.1f,57.f));
            v3 table=C(.151f,.043f,.009f)*(.267f+.77f*wood)*(.14f+.86f*blur(.52f,1.136f,length(p.xz)));
            table+=C(.063f,.03f,.009f)*pow4(wood);
            color=mix(table,color,blur(5.69f,8.401f,dist));
        }
    }
    for(int i=0;i<3;i++){
        v2 q=uv*(3.61f+3.f*i)-V(.3f,.89f)*t*(1.91f+.81f*i);
        v2 rng=h22(floor(q)+i*61.f);
        v2 rel=f2(q)-.16f-.68f*rng;
        color+=C(.89f,.236f,.04f)*pow4(pow4(rng.x))*expo(length(rel*V(1,.56f))*23.7f)*(mat==0?.97f:.021f);
    }
    return color;
}
