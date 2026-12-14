// 14 | A star tip pipes one continuous ridge of raspberry cream.
// Spiral angle is both the path parameter and the tool head position.
#define SAMPLES 6
#define SHUTTER .53f
#define VIGNETTE .099f
#define HALATION .067f
#define TURNS14 3.22f
inline float written14(float t){
    float f=sat(t/.746f);
    return .123f+.877f*(f+.137f*sin(f*PI));
}
inline v3 spiral14(float u){
    float a=u*TAU*TURNS14-.467f;
    float r=.421f*(1.f-u)+.036f;
    return C(r*cos(a),-.076f+.543f*u+.073f*u*u,r*sin(a));
}
inline float size14(float u){return .159f-.029f*u;}
inline v2 swirl14(v3 p,float t){
    float raw=atan2(p.z,p.x)+.467f;
    float maxU=written14(t);
    float r=length(p.xz);
    float best=4.f,stage=0.f;
    for(int j=0;j<=4;j++){
        float u=clamp((raw+j*TAU)/(TURNS14*TAU),.0f,maxU);
        v3 center=spiral14(u);
        float neck=atan2(p.y-center.y,r-length(center.xz));
        float edge=.0121f*cos(neck*9.f+1.38f*u)+.0048f*cos(neck*18.f+2.76f*u);
        float tip=1.f-.28f*blur(.958f,1.f,u);
        float tube=length(p-center)-size14(u)*tip-edge;
        if(tube<best){best=tube;stage=u;}
    }
    float core=fmax(r-.426f+.647f*p.y,fmax(-.039f-p.y,p.y-(.572f*maxU-.092f-.135f*inv(.146f,.37f,maxU))));
    best=fmin(best,core);
    return V(best*.662f,stage);
}
inline v3 nozzle14(float t){
    return spiral14(written14(t))+C(.38f*blur(.731f,.839f,t),.088f+1.37f*blur(.715f,.813f,t),0.f);
}
inline v3 raspberry14(float t){
    float u=blur(.783f,.914f,t);
    return C(.011f+.101f*(1.f-u),1.735f-1.037f*u+.007f*sin(41.f*t)*u,.028f);
}
inline float aggregate14(v3 p){
    p=rz(rx(p,.167f),-.127f)*.913f;
    float a=atan2(p.z,p.x);
    float d=2.f;
    float k=rint((p.y+.117f)/.056f);
    for(int j=-1;j<=1;j++){
        float row=clamp(k+j,0.f,4.f);
        float count=12.f-row;
        float b=TAU/count;
        float c=(rint(a/b-.42f*row)+.42f*row)*b;
        float r=.107f-.0041f*row*row+.012f*cos(c*3.3f+row);
        v3 q=C(r*cos(c),-.109f+.056f*row+.006f*cos(3.f*c+2.f*row),r*sin(c));
        d=fmin(d,length(p-q)-(.041f+.004f*sin(5.7f*c+row)));
    }
    return fmin(d,length(p*C(1,.711f,1))-.081f);
}
inline v2 cake14(v3 p,float t) {
    float a=atan2(p.z,p.x),r=length(p.xz);
    float flank=r-.574f-.242f*(p.y+.216f)-.012f*cos(54.f*a);
    float wrapper=sx(fabs(p.y+.482f)-.277f,flank,.014f)*.719f;
    float sponge=length(C(p.x,(p.y+.236f)*2.388f,p.z))-.597f;
    sponge=fmax(.417f*sponge,p.y*-.63f-.156f);
    float body=fmin(sponge,wrapper);
    v2 best=V(body,wrapper<sponge?1.f:2.f);
    if(p.y>-.293f){
        v2 cream=swirl14(p,t);
        if(cream.x<best.x)best=V(cream.x,3);
        v3 q=p-nozzle14(t);
        float nozzle=sx(length(q.xz)-.097f-.262f*q.y,-q.y,.015f);
        if(nozzle<best.x)best=V(nozzle,4);
        float berry=aggregate14(p-raspberry14(t));
        if(berry<best.x)best=V(berry,5);
    }
    if(p.y+.76f<best.x)best=V(p.y+.76f,0);
    return best;
}
inline v3 n14(v3 p,float t){
    v2 e=V(.00081f,-.00081f);
    return normalize(e.xyy*cake14(p+e.xyy,t).x+e.yyx*cake14(p+e.yyx,t).x+
                     e.yxy*cake14(p+e.yxy,t).x+e.xxx*cake14(p+e.xxx,t).x);
}
inline v3 icing14(v3 p,v3 n,v3 d,int mat,float t){
    float a=atan2(p.z,p.x);
    float grain=fb3(p*47.f),fine=n3(p*252.f);
    v3 base=C(.059f,.46f,.486f);
    float gloss=.021f,rough=.117f;
    v3 key=normalize(C(-.57f,.679f,.633f));
    v3 rim=normalize(C(.733f,.35f,-.647f));
    if(mat==1){
        float crease=cos(54.f*a);
        base=C(.0117f,.314f,.336f)*(.61f+.18f*crease+.14f*grain+.083f*fine);
        base=mix(base,C(1.49f,.786f,.162f),expo((p.y+.239f)*147.f)+.54f*expo((p.y+.716f)*164.f));
        gloss=.017f;
    }else if(mat==2){
        base=C(.167f,.037f,.008f)*(.281f+.871f*grain+.38f*fine);
        n=normalize(n+.381f*(C(n3(p*127.f),n3(p*97.f),fine)-.5f));
        gloss=.007f;
    }else if(mat==3){
        float phase=swirl14(p,t).y;
        v3 q=spiral14(phase);
        float angle=atan2(p.y-q.y,length(p.xz)-length(q.xz));
        float ribbon=blur(-.6f,1.f,sin(angle*3.f+4.31f*phase+.181f*grain));
        base=mix(C(1.456f,.465f,.541f),C(1.566f,.846f,.793f),ribbon);
        float ridge=pow4(sat(cos(angle*9.f+1.38f*phase)));
        base*=.86f+.08f*grain+.075f*fine+.076f*ridge;
        n=normalize(n+C(0,.015f*(fine-.5f),0));
        gloss=.017f;rough=.196f;
    }else if(mat==4){
        v3 up=p-nozzle14(t);
        float engrave=expo((up.y-.097f)*91.f)+expo((up.y-.148f)*117.f);
        v3 r=refl(d,n);
        float band=panel(r,normalize(C(.43f,.23f,.66f)),.097f,1.88f,.093f);
        return (C(.076f,.083f,.101f)+boxes(r,.138f)*C(.357f,.413f,.451f)+C(.211f,.191f,.191f)*sat(-r.y)+C(1.8f,1.83f,1.97f)*band)*(1.f-.61f*engrave);
    }else if(mat==5){
        base=mix(C(.181f,.0007f,.012f),C(.938f,.003f,.041f),grain+.17f*fine);
        gloss=.019f;rough=.21f;
        base*=.731f+.362f*fine+.171f*grain;
        n=normalize(n+C(n3(p*133.f),n3(p*173.f),fine)*.153f);
    }
    float ao=1.f;
    for(int i=1;i<5;i++){
        float dist=.015f*i*i;
        ao*=.411f+.589f*sat(cake14(p+n*dist,t).x*1.58f/dist);
    }
    float highlight=phong(refl(d,n),key,136.f);
    float edge=pow4(1.f-sat(-dot(n,d)));
    v3 col=base*(C(1,.92f,.827f)*(.267f+.762f*sat(dot(n,key)))+C(.357f,.56f,.681f)*sat(dot(n,rim)));
    col+=boxes(refl(d,n),rough)*gloss+C(1,.894f,.819f)*highlight*gloss*6.5f;
    col+=C(.921f,.62f,.38f)*edge*(.072f+.29f*sat(dot(n,rim)));
    return col*(.193f+.807f*ao);
}
inline v3 art(v2 uv,float t,float px,v2 lens){
    v3 target=C(-.063f+.059f*t,.021f+.094f*sin(PI*t)-.019f*t,0);
    v3 eye=target+ry(C(0,1.99f-.784f*t,4.312f),-.51f+.988f*t);
    v3 d=camera(eye,target,uv,7.21f-2.94f*blur(.153f,.94f,t));
    v3 off=(v3)(lens*.019f,0.f);eye+=off;d=normalize(d-off/4.382f);
    float distance=3.10f;
    int id=0;
    for(int j=0;j<108;j++){
        v3 q=eye+d*distance;
        v2 hit=cake14(q,t);
        if(hit.x<.00071f){id=(int)hit.y;break;}
        if(distance>6.04f)break;
        distance+=hit.x*.83f;
    }
    v3 sky=mix(C(.026f,.304f,.345f),C(.566f,1.031f,1.026f),blur(-.79f,1.171f,uv.y+.29f*uv.x));
    v3 col=sky;
    float floorDistance=(-.76f-eye.y)/d.y;
    if(floorDistance>0.f){
        v3 p=eye+d*floorDistance;
        float shadow=length((p.xz-V(.227f,-.197f))*V(.759f,1.f));
        v3 table=C(.062f,.471f,.509f)*(.37f+.63f*blur(.17f,.878f,shadow));
        table*=.54f+.46f*blur(.312f,.551f,length(p.xz));
        float stripe=blur(-.024f,.041f,sin(2.057f*p.x+.838f*p.z-.2f));
        table+=C(.247f,.48f,.491f)*stripe*.341f*blur(.47f,1.08f,shadow);
        col=mix(table,sky,blur(5.31f,7.966f,floorDistance));
    }
    if(id>0){
        v3 p=eye+distance*d;
        col=icing14(p,n14(p,t),d,id,t);
    }
    // Sugar pearls fall after the star tip clears the matching coil.
    for(int j=0;j<77;j++){
        v3 rng=h13(j+142);
        float u=.028f+.872f*rng.x;
        float land=.669f+.224f*rng.y;
        float left=1.f-blur(land-.169f,land,t);
        if(left>.99f)continue;
        v3 pt=spiral14(u);
        float theta=1.57f*rng.z;
        float h=size14(u)+.005f+.011f*cos(9.f*theta+1.38f*u);
        pt.xz+=normalize(pt.xz)*h*cos(theta);
        pt.y+=h*sin(theta)+left*1.87f;
        pt.x+=.76f*left*(rng.y-.5f);
        float radius=.009f+.019f*pow4(h1(j+541));
        v2 hit=sphere(eye-pt,d,radius);
        if(hit.x>0.f && hit.x<distance){
            distance=hit.x;
            v3 n=normalize(eye+distance*d-pt);
            v3 base=j%3==0?C(.941f,.351f,.066f):j%3==1?C(.091f,.526f,.471f):C(1.31f,1.261f,1.04f);
            col=base*(.31f+sat(dot(n,normalize(C(-.61f,.74f,.82f)))))+boxes(refl(d,n),.068f)*.166f;
        }
    }
    return col*.844f;
}
