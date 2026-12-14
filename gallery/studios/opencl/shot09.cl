// 09 | A single toss. The pan starts the motion and catches it.
// Individual prawns, snow peas, sweet peppers, scallion rings and sesame
// seeds follow staggered parabolas. The flames use a separate flow clock.
#define SAMPLES 5
#define SHUTTER .52f
#define HALATION .112f
#define VIGNETTE .179f
inline float prawn9(v3 p){
    float a=atan2(p.y,p.x);
    float u=sat((a+2.185f)/4.52f);
    float k=clamp(a,-2.185f,2.335f);
    v2 center=dir(k)*(.52f+.08f*u);
    float r=.133f+.213f*sin(2.233f*u)+.024f*sin(9.9f*k+.93f);
    float body=length((v3)(p.xy-center,p.z*1.11f))-r;
    // Paired, flared tail fins.
    v2 w=rot(p.xy-V(-.364f,-.364f),.42f);
    float tail=(length(C((w.x+.323f)*3.04f,(fabs(w.y)-.102f)*7.6f,p.z*13.6f))-1.f)*.114f;
    return sm(body*.75f,tail,.039f);
}
inline float veg9(v3 p,int k){
    if(k==0)return prawn9(p);
    if(k==1){
        p.z+=.14f*(p.x*p.x-.5f);
        p.y-=.107f*(1.f-p.x*p.x);
        float shell=length(p*C(1.f,3.51f,8.9f))-1.f;
        float pea=length(C(p.x-.396f*rint(p.x/.396f),p.y,p.z))-.139f;
        return sm(shell*.131f,fmax(pea,fabs(p.x)-.78f),.056f);
    }
    if(k==2||k==3){
        p.y-=.184f*sin(3.71f*p.x)+.56f*p.x*p.x;
        p.yz=rot(p.yz,p.x*.88f);
        return (sdfBox(p,C(.86f,.103f,.046f))-.052f)*.632f;
    }
    if(k==4){
        float r=length(p.xy);
        return sdBox2(V(fabs(r-.699f),p.z),V(.113f,.182f))-.048f;
    }
    float d=length(p*C(1.04f,2.3f,4.11f))-1.f;
    return d*.259f;
}
inline v3 sear9(v3 p,v3 d,int k,float t,float seed){
    v2 e=V(.0021f,-.0021f);
    v3 n=normalize(e.xyy*veg9(p+e.xyy,k)+e.yyx*veg9(p+e.yyx,k)
                   +e.yxy*veg9(p+e.yxy,k)+e.xxx*veg9(p+e.xxx,k));
    float g=fb3(p*C(13.3f,16.8f,11.1f)+seed),f=n3(p*92.f);
    v3 c=C(.72f,.36f,.106f);
    if(k==0){
        float a=atan2(p.y,p.x);
        float band=blur(-.44f,.787f,sin(9.9f*a+.94f*g-.26f));
        float rim=blur(.59f,.86f,length(p.xy));
        float heat=blur(.16f,.93f,band*.48f+g*.53f+.29f*rim+.17f*f);
        c=mix(C(1.02f,.654f,.401f),C(.927f,.044f,.003f),heat);
        c=mix(c,C(.786f,.039f,.008f),inv(-2.29f,-1.84f,a));
        c*=.461f+.63f*g+.187f*f;
    }else if(k==1){
        c=mix(C(.041f,.285f,.006f),C(.513f,.787f,.018f),g*.81f);
        c+=C(.181f,.214f,.006f)*expo((p.y+.17f)*18.f);
    }else if(k==2||k==3) c=(k==2?C(1.451f,.021f,.004f):C(1.418f,.426f,.002f))*(.524f+.97f*g);
    else if(k==4) c=mix(C(.22f,.489f,.029f),C(.92f,1.144f,.39f),blur(.18f,.71f,p.z+.36f));
    float charred=blur(.656f,.831f,g+.128f*f);
    c*=1.f-.814f*charred;
    v3 r=refl(d,n);
    float spec=phong(r,normalize(C(-.46f,.83f,.28f)),43.f);
    float diffuse=sat(dot(n,normalize(C(-.19f,.71f,.62f))));
    float under=sat(-n.y);
    return c*(C(1,.866f,.684f)*(.119f+.78f*diffuse)+C(1,.27f,.049f)*(.178f+under*.846f))
          +boxes(r,.087f)*(.036f+.106f*pow4(1.f-sat(-dot(n,d))))+C(1,.72f,.31f)*spec*1.24f;
}
inline v3 fire9(v2 uv,float t,float seed){
    v2 p=uv;
    p.x+=.09f*sin(5.9f*t)+.12f*sin(3.f*p.y+1.8f*seed+8.f*t);
    float wind=4.72f*t;
    float stage=sin(t*PI);
    float h=p.y+.98f;
    float roots=expo((fabs(p.x+.021f)-1.08f)*2.41f)+.37f*expo((p.x+.4f)*1.71f);
    v2 q=V(p.x*3.68f,h*2.37f-wind)+seed;
    float a=fb(q+V(0,wind*.17f));
    float b=fb(1.13f*q+V(5.28f*a,1.37f*a)-2.53f);
    float curl=fb(q*2.6f+3.6f*b+.851f*a);
    float z=.48f*a+.719f*b+.228f*curl+roots*.412f-.404f-h*(.734f-.243f*stage);
    float flame=blur(.01f,.261f,z);
    float core=blur(.22f,.626f,z);
    v3 color=C(.791f,.047f,.0008f)*flame+C(1.77f,.521f,.012f)*core+C(2.16f,1.71f,.37f)*pow4(core);
    color+=C(.074f,.029f,.586f)*expo((h-.11f)*11.1f)*blur(.041f,.339f,roots);
    return color*(.549f+.681f*curl);
}
inline v3 art(v2 uv,float t,float px,v2 lens){
    float pitch=-.102f*sin(6.1f*t+.31f)+.036f;
    
    float panY=-.496f+.145f*cos(7.9f*t-.481f);
    
    v3 eye=C(.67f-.81f*t,.37f,4.098f);
    v3 ray=camera(eye,C(.012f,-.258f+.371f*sin(t*PI),0),uv,3.519f+.224f*sin(PI*t));
    v3 aperture=(v3)(lens*.029f,0.f);eye+=aperture;ray=normalize(ray-aperture/(3.62f-.396f*sin(t*PI)));
    float depth=9.f;
    v3 col=C(.001f,.0007f,.0011f)+C(.12f,.016f,.002f)*expo(length(uv-V(.61f,-.43f)));
    col+=fire9(uv+.012f*lens,t,1.f)*.811f;
    
    // Carbon steel wok, lip and concave interior.
    v3 o=rz(eye-C(-.176f*cos(6.3f*t),panY,0),-pitch);
    v3 d=rz(ray,-pitch);
    v2 bowl=sphere(o-C(0,1.033f,0),d,1.796f);
    if(bowl.x>0.f && bowl.x<8.f){
        float dd=bowl.x;
        v3 q=o+d*dd;
        int inner=0;
        if(q.y>.003f){inner=1;dd=bowl.y;q=o+dd*d;}
        if(q.y<.003f){
            v3 n=normalize(q-C(0,1.033f,0))*(inner?-1.f:1.f);
            float patina=n3(q*47.f)+n3(q*94.f);
            float edge=expo(q.y*43.6f);
            
            col=C(.011f,.012f,.017f)*(.47f+.56f*patina)+boxes(refl(d,n),.31f)*.037f;
            col+=C(.406f,.079f,.007f)*(.28f+.34f*patina)*sat(-n.y)+C(.881f,.49f,.204f)*edge;
            if(inner) col*=.59f;
            depth=dd;
        }
    }
    // The near rim of the wok is a separately lit rolled edge.
    if(d.y<-.0001f){
        float dd=-o.y/d.y;
        v3 q=o+dd*d;
        float circle=fabs(length(q.xz)-1.469f);
        if(dd<depth && circle<.043f){
            col=C(1,.539f,.166f)*(.056f+.84f*expo(circle*86.f));depth=dd;
        }
    }
    // A metal ferrule and charred wood continue the pan off the right edge.
    v3 A=C(1.322f,-.097f,.108f),axis=normalize(C(1.f,.425f,.094f));
    v3 rel=o-A,across=d-axis*dot(d,axis),off=rel-axis*dot(rel,axis);
    float u=-dot(off,across)/dot(across,across);
    float along=dot(rel+u*d,axis);
    float radius=along<.264f?.091f:.118f;
    float disc=radius*radius-dot(off+u*across,off+u*across);
    if(disc>0.f && along>.001f){
        float hd=u-sqrt(disc/dot(across,across));
        if(hd<depth){
            v3 n=normalize(off+hd*across);
            float grain=n3((rel+hd*d)*C(7,51,81));
            float spec=phong(refl(d,n),normalize(C(.11f,.69f,.88f)),42.f);
            col=C(.074f,.023f,.0053f)*(.36f+grain)+C(.331f,.072f,.012f)*sat(-n.y)+spec*.091f;
            if(along<.309f)col=C(.069f,.041f,.022f)+boxes(refl(d,n),.083f)*C(.531f,.294f,.176f);
            depth=hd;
        }
    }
    for(int i=0;i<42;i++){
        int kind=i<5?0:i<11?1:i<18?2:i<24?3:i<35?4:5;
        v3 rnd=h13(273+i),more=h13(91+i);
        float age=sat((t-.012f-.118f*rnd.z)/(.716f+.18f*more.z));
        float arc=4.f*age*(1.f-age);
        float x=(rnd.x-.53f)*(1.397f+1.049f*arc)+.391f*(age-.5f);
        float y=panY-.164f+arc*(.507f+1.01f*rnd.y);
        float z=(more.x-.51f)*1.504f;
        if(i==0){x=-.41f+.794f*age;y=panY-.098f+arc*1.032f;z=.527f+.47f*arc;}
        if(i==1){x=.39f+.46f*age;y=panY-.142f+arc*1.426f;z=-.146f;}
        if(i==2){x=-.47f-.19f*age;y=panY-.096f+arc*1.35f;z=-.37f;}
        v3 loc=C(x,y,z);
        float size=kind==0?.214f+.11f*more.y:kind==1?.224f:kind==2||kind==3?.266f:kind==4?.083f:.032f;
        if(i==0)size=.36f;
        v2 lensHit=sphere(eye-loc,ray,size*1.193f);
        if(lensHit.x>depth || lensHit.y<0.f)continue;
        float yaw=1.278f*cos(4.3f*age+7.16f*more.x);
        float roll=6.198f*rnd.z+(1.4f+1.82f*more.y)*age;
        float bank=.915f*sin(6.88f*age+3.51f*i);
        if(i==0){yaw=.518f*cos(age*5.f);roll=2.061f*age-.623f;bank=.4f*sin(age*4.f);}
        v3 origin=rx(ry(rz((eye-loc)/size,roll),yaw),bank);
        v3 dirL=rx(ry(rz(ray,roll),yaw),bank);
        float u=lensHit.x/size;
        for(int k=0;k<39;k++){
            v3 p=origin+u*dirL;
            float dist=veg9(p,kind);
            if(dist<.0047f){
                if(u*size<depth){col=sear9(p,dirL,kind,t,rnd.x);depth=u*size;}
                break;
            }
            u+=dist*.811f;
            if(u*size>lensHit.y)break;
        }
    }
    // Fine oil droplets blown upwards by the heat.
    for(int i=0;i<4;i++){
        v2 q=uv*(3.16f+2.77f*i)-V(.11f,1.f)*t*(6.f+1.57f*i);
        v2 rnd=h22(floor(q)+i*13.6f);
        float spark=expo(length((f2(q)-.21f-.58f*rnd)*V(1,.51f))*21.8f);
        col+=C(1,.398f,.039f)*spark*pow4(pow4(rnd.x))*(depth>8.f?.962f:.097f);
    }
    col+=fire9(uv+V(.034f,.19f)+lens*.012f,t,22.f)*blur(.913f,1.69f,fabs(uv.x))*.91f;
    return col*.836f;
}
