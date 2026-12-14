// Monsoon Matinee
// Street architecture, ray-marched auto, water and airborne spray are separately lit.
// The road samples both the fixed facade and the dynamically moving headlamp.
// dispatch street 0 0
// dispatch throwWater 576 96
// dispatch asphalt 0 0
// dispatch defocus 0 0
// dispatch rainLight 0 0
#define HZ .067f
#define EYE .506f
#define LENS .978f
#define GOLD V3(1.19f,.628f,.153f)
#define ICE V3(.245f,.756f,.928f)
#define SUN V3(1.62f,1.12f,.56f)
#define BLUEBLACK V3(.026f,.043f,.072f)
float cover(float d,float px){return ss(.59f*px,-.59f*px,d);}
float sc(float x,float period){return x-period*floor(x/period+.5f);}
float under(float x,float a,float b){return ss(a-.002f,a+.002f,x)*ss(b+.002f,b-.002f,x);}
float lamp(float2 p,float radius,float aa){
    float d=length(p);
    return 1.11f*cover(d-radius,aa)+.35f*gaussian(d/(2.9f*radius))+.063f*gaussian(d/(10.f*radius));
}
float stripe(float d,float r,float aa){return cover(fabs(d)-r,aa);}
float neon(float d,float r,float aa){return stripe(d,r,aa)+.42f*gaussian(d/(3.18f*r))+.114f*gaussian(d/(9.13f*r));}
float2 mirrorX(float2 p){return V2(fabs(p.x),p.y);}
float3 decoPoster(float2 p,int k,float px){
    float d=length(p-V2(-.014f,-.031f));
    float3 c=mix(V3(.188,.053,.071),V3(.894,.268,.102),ss(.126f,-.088f,p.y));
    if(k&1)c=mix(V3(.043,.082,.157),V3(.043,.561,.627),ss(.091f,-.077f,p.y));
    c=mix(c,V3(1.01,.774,.325),cover(d-.026f,px));
    float2 a=rot(p-V2(-.011f,.006f),.14f);
    float2 b=rot(p-V2(.022f,.003f),-.22f);
    float face=length((a+V2(0,.023f))*V2(1.17f,1.f))-.013f;
    float groom=fmin(face,box(a-V2(-.001f,.025f),V2(.014f,.037f))-.008f);
    float lady=fmin(length((b+V2(0,.014f))*V2(1.17f,1.f))-.010f,box(b-V2(.001f,.022f),V2(.009f,.024f))-.007f);
    lady=fmin(lady,fmax(fabs(b.x)-.58f*(b.y+.006f),.017f-b.y));
    c=mix(c,V3(.09,.014,.062),cover(groom,px));
    c=mix(c,k&1?V3(.96,.395,.181):V3(.121,.116,.212),cover(lady,px));
    return c;
}
float3 theater(float2 p,float t,float3 sky,float px){
    // One-point perspective compressed around a projecting rounded marquee.
    if(p.x<.052f)return sky;
    float z=1.f+.782f*(p.x-.518f);
    float2 q=V2(p.x-.518f,p.y-HZ)/z;
    px/=z;
    if(q.x<-.535f||q.y>.059f)return sky;
    float2 u=mirrorX(q);
    float stone=fbm(q*V2(11.4f,3.7f))-.5f;
    float3 wall=V3(.276,.259,.275)+V3(.16,.161,.178)*stone;
    wall+=V3(.084,.146,.208)*ss(-.22f,-.55f,q.y);
    float roof=-.46f-.017f*floor(3.f*ss(.48f,.195f,u.x));
    float d=fmax(q.y-roof,-.515f-q.x);
    float3 c=sky;
    if(q.x>-.512f && q.y>roof){
        c=wall+.071f*ss(-.529f,-.328f,q.y);
        float pattern=sc(u.x-.218f,.102f);
        float frame=box(V2(pattern,q.y+.371f),V2(.027f,.061f))-.011f;
        c=mix(c,V3(.051,.079,.121),cover(frame,px));
        float glass=cover(frame+.008f,px);
        float tint=rand2((int)floor((u.x-.169f)/.102f),3);
        c=mix(c,mix(V3(.023,.091,.161),GOLD*.77f,tint),glass);
        c=mix(c,V3(.148,.132,.145),glass*fmax(stripe(sc(pattern,.017f),.00155f,px),stripe(sc(q.y,.037f),.0017f,px)));
        c+=V3(.145,.122,.115)*stripe(frame,.003f,px);
        c+=GOLD*.25f*stripe(q.y-roof-.009f,.006f,px);
        c+=ICE*.68f*neon(q.y-roof-.022f,.0016f,px);
        c*=1.f-.33f*stripe(q.y-roof-.043f,.0034f,px);
        c*=1.f-.45f*stripe(sc(q.y,.046f),.00042f,px)*(1.f-glass);
    }
    // Stepped tower with grooved pilasters, rising neon and a sunburst.
    float tower=.117f+.022f*ss(-.555f,-.541f,q.y)+.032f*ss(-.493f,-.482f,q.y);
    if(u.x<tower && q.y>-.745f){
        float groove=sc(u.x,.016f);
        c=V3(.221,.203,.216)+.069f*sin(groove*392.7f)+.11f*stone;
        c+=V3(.091,.167,.239)*ss(-.38f,-.637f,q.y);
        c+=GOLD*.41f*ss(.13f,.018f,u.x);
        c=mix(c,BLUEBLACK,ss(.081f,.078f,u.x));
        c+=GOLD*.38f*neon(u.x-.095f,.0034f,px);
        c+=V3(.064,.808,.807)*neon(u.x-.078f,.00189f,px);
        c+=V3(.071,.591,.776)*neon(u.x-.152f,.0021f,px);
        float2 fan=V2(q.x,q.y+.332f);
        float a=atan2(fan.x,-fan.y),r=length(fan);
        if(u.x<.078f){
            float delta=sc(q.x,.021f);
            c+=GOLD*.66f*neon(delta,.00176f,px)*ss(-.431f,-.457f,q.y);
            if(fan.y<.0f){
                c+=GOLD*.7f*stripe(r-.066f,.0022f,px);
                c+=GOLD*.83f*stripe(r-.058f,.0011f,px);
                c+=GOLD*stripe(sc(a,.1653f)*r,.0012f,px)*ss(.057f,.053f,r)*ss(.015f,.021f,r);
                c+=SUN*.69f*lamp(fan,.014f,px);
            }
        }
    }
    if(q.x>-.497f && q.y>-.213f){
        c=V3(.058,.047,.066)+wall*.31f;
        float col=sc(q.x,.122f);
        float3 shade=GOLD*(.27f+.61f*ss(.03f,-.157f,q.y));
        if(u.x<.223f){
            float w=sc(q.x,.065f);
            c=V3(.097,.06,.051)+.56f*shade;
            c+=GOLD*.36f*ss(.030f,.003f,fabs(w));
            c=mix(c,V3(.094,.052,.049),stripe(w,.0048f,px));
            c+=GOLD*.53f*stripe(w-.0048f,.00105f,px);
            c+=GOLD*.42f*stripe(q.y+.046f,.0016f,px);
            c*=1.f-.77f*ss(.012f,.024f,q.y);
            c+=GOLD*.73f*stripe(q.y-.037f,.0016f,px);
            c+=GOLD*.25f*stripe(sc(q.y,.012f),.001f,px)*ss(.034f,.037f,q.y);
        }else{
            int k=(int)floor((u.x-.22f)/.124f);
            float2 slot=V2(sc(u.x-.281f,.124f),q.y+.049f);
            float picture=box(slot,V2(.044f,.067f));
            c=mix(c,decoPoster(slot,k,px),cover(picture,px));
            c+=GOLD*.87f*neon(picture-.0025f,.00175f,px);
            c+=GOLD*lamp(slot+V2(.0f,.083f),.0039f,px);
        }
        if(fabs(u.x-.221f)<.017f){
            c=V3(.259,.165,.145)+GOLD*gaussian((u.x-.231f)/.007f)*.76f;
            c+=GOLD*.58f*stripe(sc(q.y,.021f),.001f,px);
        }
        c*=.52f+.48f*ss(-.146f,-.018f,q.y);
    }
    // Bent painted enamel and the lit soffit underneath.
    float curve=.051f*exp(-sq(q.x/.319f));
    float2 m=V2(q.x,q.y+curve);
    float outside=box(m+V2(.0f,.205f),V2(.493f,.045f))-.026f;
    if(m.y>-.196f && m.y<-.086f && u.x<.497f){
        float h=ss(-.173f,-.077f,m.y);
        c=mix(V3(.795,.376,.106),V3(.288,.153,.088),h);
        c*=.69f+.31f*cos(339.f*m.y);
        float2 tile=V2(sc(m.x,.042f),sc(m.y+.120f,.021f));
        c+=SUN*lamp(tile,.003f,px)*.87f;
        c+=GOLD*.64f*neon(m.y+.091f,.00143f,px);
    }
    if(outside<.0f){
        c=V3(.158,.028,.035)+V3(.25,.084,.031)*sin(PI*ss(-.271f,-.135f,m.y));
        c+=V3(.109,.028,.017)*stone;
        c+=GOLD*.59f*stripe(outside+.005f,.0029f,px);
        c*=1.f-.62f*stripe(outside+.012f,.003f,px);
        float2 center=m+V2(0,.205f);
        float led=fabs(center.y);
        c+=GOLD*.65f*neon(led-.0325f,.00155f,px);
        float motif=fabs(fabs(center.x)*.59f+fabs(center.y)-.032f);
        c+=GOLD*.95f*stripe(motif,.0019f,px);
        if(u.x<.100f){
            c+=GOLD*.80f*stripe(motif-.011f,.0014f,px);
            c+=SUN*lamp(center,.009f,px);
        }
        if(u.x>.073f){
            c+=GOLD*(.25f+.47f*ss(.08f,.22f,u.x))*stripe(led-.0095f,.00125f,px);
            float f=sc(m.x,.071f);
            c+=GOLD*.71f*stripe(fabs(f)+led-.012f,.00134f,px);
        }
    }
    if(u.x<.526f){
        int i=(int)floor(m.x/.017f+.5f);
        float dist=fabs(m.y+.205f)-.051f+.003f*ss(.493f,.525f,u.x);
        float chase=.5f+.5f*cos(1.0472f*i-10.31f*t+3.14159f*step(-.205f,m.y));
        c+=SUN*lamp(V2(sc(m.x,.017f),dist),.0044f,px)*(.256f+1.97f*chase*chase);
        c+=GOLD*.17f*gaussian(dist/.031f);
    }
    return c;
}
float3 market(float2 p,float t,float3 sky,float px){
    float z=(-.03f-p.x);
    if(z<.105f)return sky;
    float2 q=V2(-log(z), (p.y-HZ)/z);
    float w=px/z;
    float3 c=sky;
    int i=(int)floor(q.x/.63f);float r=hash((uint)i+44);
    float roof=-.927f-.54f*r;
    if(q.y>roof && q.y<.115f){
        float2 b=V2(sc(q.x,.151f),sc(q.y+.124f,.284f));
        float window=box(b,V2(.039f,.074f));
        c=mix(V3(.029,.065,.127),V3(.137,.161,.185),r);
        c+=V3(.053,.075,.102)*fbm(q*7.f);
        c=mix(c,V3(.017,.043,.088),cover(window,w));
        if(rand2((int)floor(q.x/.151f+.5f),(int)floor((q.y+.124f)/.284f+.5f))>.56f)
            c+=GOLD*.78f*cover(window+.012f,w)*(1.f-.92f*stripe(b.x,.0038f,w));
        c+=V3(.076,.107,.111)*stripe(window,.004f,w);
        c*=1.f-.72f*stripe(sc(q.y,.284f),.023f,w);
        float rail=stripe(sc(q.x,.022f),.003f,w)*stripe(sc(q.y-.088f,.284f),.039f,w);
        c=mix(c,V3(.027,.036,.058),rail);
    }
    // Dark stalls with coloured cloth roofs, hanging wires and goods.
    float unit=.466f;
    float x=sc(q.x,unit); i=(int)floor(q.x/unit+.5f);
    r=hash((uint)i+753);
    float front=-.326f-.081f*r+.04f*sq(x/.233f);
    if(q.y>front-.19f && q.y<.116f){
        c=V3(.044,.042,.068)+V3(.272,.102,.029)*noise(q*V2(11.f,7.f));
        c*=.66f+.34f*sin(127.f*q.x);
        float2 fruit=V2(sc(q.x+.009f*floor(q.y/.029f),.035f),sc(q.y,.029f));
        float display=ss(.63f,.352f,r);
        float2 goods=V2(sc(q.x,.048f),q.y+.043f-.024f*noise(V2(floor(q.x/.048f),.7f)));
        if(display>.5f && goods.y>-.033f && goods.y<.074f){
            float bottle=box(goods,V2(.014f,.051f))-.003f;
            c=mix(c,V3(.047,.127,.118),cover(bottle,w));
            c+=GOLD*.42f*stripe(bottle,.0013f,w);
            c+=GOLD*.44f*stripe(goods.x-.009f,.0027f,w)*stripe(goods.y,.042f,w);
        }
        if(fabs(q.y-.006f)<.054f && fabs(x)<.19f && display<.5f){
            c+=mix(V3(.331,.067,.036),V3(.726,.395,.033),noise(q*42.f))*cover(length(fruit)-.017f,w)*(.56f+.46f*ss(.016f,-.011f,fruit.y));
        }
        c+=GOLD*.33f*stripe(q.y-.035f,.0038f,w);
        if(q.y>.048f)c=V3(.036,.049,.072)+GOLD*.25f*stripe(sc(q.y,.033f),.003f,w);
        c=mix(c,BLUEBLACK,stripe(fabs(x)-.211f,.009f,w));
        float2 bulb=V2(sc(x,.124f),q.y+.244f+.031f*cos(x*14.f));
        c=mix(c,V3(.041,.021,.029),stripe(bulb.x,.002f,w)*step(bulb.y,0.f));
        c+=GOLD*lamp(bulb,.010f,w);
        if(q.y<front+.045f+.011f*cos(89.f*q.x)){
            float3 cloth=mix(V3(.035,.231,.238),V3(.782,.171,.056),r);
            if(i==0)cloth=V3(.099,.295,.358);
            c=cloth*(.61f+.39f*ss(-.017f,.013f,sin(q.x*42.3f)))+.066f*noise(q*V2(30,6));
            c*=.3f+.7f*ss(front,front-.013f,q.y);
            c+=GOLD*.21f*stripe(front-.003f-q.y,.0041f,w);
        }
    }
    return mix(c,sky,ss(.34f,.07f,z)*.55f);
}
float3 background(float2 p,float t,float px){
    float3 sky=mix(V3(.054,.099,.22),V3(.415,.623,.742),ss(-.58f,.094f,p.y));
    sky+=V3(.169,.201,.218)*(fbm(p*V2(5.3f,9.96f)+.035f*t)-.56f);
    float tower=.049f*floor((p.x+.39f)/.049f);
    float skyline=-.158f+.124f*rand2((int)round(tower*40.f),2);
    if(p.y>skyline){
        sky=mix(sky,V3(.145,.237,.371),.56f);
        float2 pane=V2(sc(p.x,.013f),sc(p.y,.023f));
        sky+=GOLD*.48f*cover(box(pane,V2(.002f,.003f)),px)*ss(.53f,.82f,noise(floor(p*V2(77,44))));
    }
    float3 c=market(p,t,sky,px);
    c=theater(p,t,c,px);
    for(int i=0;i<4;i++){
        float h=-.297f-.047f*i-.621f*sq(p.x+.157f)+.042f*sin(p.x*4.36f+i*.32f);
        float mask=stripe(h-p.y,.00092f,px)*ss(.303f,.296f,p.x);
        c=mix(c,V3(.022,.045,.071),mask*.91f);
    }
    if(p.x<.298f && p.x>.267f && p.y<-.329f){
        c=mix(c,V3(.031,.056,.081),stripe(p.x-.294f,.003f,px));
    }
    for(int j=0;j<3;j++){
        float2 root=V2(-.294f+.067f*j,.112f);
        float u=1.f-.198f*j;
        float2 crown=root+V2(.021f,-.413f)*u;
        c=mix(c,V3(.051,.084,.108),cover(seg(p,root,crown)-.0038f*u,px));
        for(int i=0;i<8;i++){
            float r=rand2(i,j);
            float2 v=rot((p-crown)/u,-.43f+.52f*r+.14f*sin(3.33f*t+r*7.f));
            v.x*=i&1?-1.f:1.f;
            float k=v.x/(.053f+.061f*r);
            float line=v.y-(.068f*k*k-.101f*k+.078f*k*(r-.31f));
            float width=.015f*ss(0.f,.31f,k)*ss(1.f,.56f,k)*(.73f+.33f*sin(709.f*v.x+146.f*v.y));
            if(k>0.f && k<1.f)c=mix(c,V3(.034,.081,.104),cover(fabs(line)-width,px/u));
        }
    }
    return c;
}

typedef struct {float3 origin;float yaw,rock;} Auto;
Auto motor(float t){
    float dt=t-4.f,b=fmax(0.f,dt+1.f),c=fmin(dt,0.f);
    Auto car;
    car.origin=V3(-.4f-.20f*dt-.42f*b*b,0,3.04f-3.03f*dt+.20f*c*c);
    car.yaw=atan2(.20f+.84f*b,3.03f-.40f*c);
    car.rock=.008f*sin(16.2f*t)+.006f*sin(24.35f*t)+.043f*gaussian((dt-.098f)/.073f)-.017f*gaussian((dt-.23f)/.074f);
    return car;
}
float3 axisToStreet(float3 p,Auto car){p.xz=rot(p.xz,-car.yaw);return p;}
float3 streetToAxis(float3 p,Auto car){p.xz=rot(p.xz,car.yaw);return p;}
float2 camera(float3 P){return LENS*V2(P.x,EYE-P.y)/fmax(.05f,P.z)+V2(0,HZ);}
float B3(float3 p,float3 s){
    float3 q=fabs(p)-s;return length(fmax(q,0.f))+fmin(0.f,fmax(q.x,fmax(q.y,q.z)));
}
float rod(float3 p,float3 a,float3 b,float r){
    float3 d=b-a;return length(p-a-d*sat(dot(p-a,d)/dot(d,d)))-r;
}
float ell(float3 p,float3 scale){return (length(p/scale)-1.f)*fmin(scale.x,fmin(scale.y,scale.z));}
void obj(float2* h,float d,float m){if(d<h->x)*h=V2(d,m);}
float2 body(float3 P,float rock){
    float u=fabs(P.x);float3 q=V3(u,P.yz);
    float2 h=V2(100,0);
    if(P.y<.72f){
        float2 wheel=V2(u,length(q.yz-V2(.263f,0.f)));
        obj(&h,box(wheel-V2(0,.185f),V2(.054f,.044f))-.034f,4.f);
        obj(&h,box(wheel,V2(.085f,.121f))-.016f,5.f);
        float2 rear=V2(u-.58f,length(q.yz-V2(.263f,1.884f)));
        obj(&h,box(rear-V2(0,.182f),V2(.055f,.043f))-.038f,4.f);
        obj(&h,box(rear,V2(.089f,.118f))-.014f,5.f);
        float fender=fmax(fabs(wheel.y-.297f)-.017f,.337f-P.y);
        obj(&h,fmax(fender,u-.117f),1.f);
        obj(&h,rod(q,V3(.111,.264,0),V3(.11,.713,.138),.021f),3.f);
        obj(&h,B3(q-V3(0,.325,1.125),V3(.593,.036,.81))-.031f,2.f);
        obj(&h,B3(q-V3(.628,.334,1.20),V3(.021,.021,.858))-.011f,3.f);
    }
    q.y-=rock;
    // Lower cowl, canvas quarters, chrome belt line.
    float3 a=q-V3(0,.704,.226);
    a.z-=.21f*a.x*a.x;
    a.x+=.118f*fmax(.78f-q.y,0.f);
    obj(&h,B3(a,V3(.453,.216,.18))-.122f,1.f);
    obj(&h,B3(q-V3(.523,.722,.442),V3(.042,.261,.113))-.034f,1.f);
    obj(&h,B3(q-V3(0,.597,1.851),V3(.562,.151,.301))-.117f,1.f);
    obj(&h,B3(q-V3(.629,.819,1.873),V3(.026,.047,.376))-.024f,2.f);
    obj(&h,B3(q-V3(0,1.108,2.225),V3(.58,.464,.072))-.081f,2.f);
    obj(&h,B3(q-V3(.590,1.296,2.147),V3(.041,.362,.111))-.038f,2.f);
    obj(&h,B3(q-V3(0,1.765,1.275),V3(.56,.044,.936))-.127f,6.f);
    obj(&h,B3(q-V3(0,1.628,1.286),V3(.633,.038,1.011))-.050f,6.f);
    obj(&h,B3(q-V3(0,1.731,1.251),V3(.666,.001,1.051))-.022f,2.f);
    obj(&h,rod(q,V3(.532,.936,.097),V3(.56,1.641,.286),.041f),1.f);
    obj(&h,rod(q,V3(.584,1.006,.147),V3(.61,1.656,.298),.016f),3.f);
    obj(&h,rod(q,V3(.624,.34,1.142),V3(.626,1.662,1.17),.019f),3.f);
    obj(&h,rod(q,V3(.635,.868,1.476),V3(.635,1.63,1.521),.021f),3.f);
    obj(&h,rod(q,V3(.632,1.006,1.434),V3(.631,1.046,2.147),.019f),3.f);
    obj(&h,rod(q,V3(.557,.979,.13),V3(.767,1.105,.06),.012f),3.f);
    obj(&h,ell(q-V3(.782,1.149,.05),V3(.091,.118,.041)),1.f);
    // Single central headlight and a pair of amber indicators.
    obj(&h,ell(q-V3(0,.703,-.06),V3(.147,.149,.092)),3.f);
    obj(&h,ell(q-V3(0,.703,-.093),V3(.120,.120,.094)),7.f);
    obj(&h,ell(q-V3(.463,.84,.013),V3(.069,.034,.062)),8.f);
    obj(&h,B3(q-V3(0,.927,-.082),V3(.174,.033,.017))-.009f,3.f);
    obj(&h,B3(q-V3(0,.926,-.101),V3(.161,.024,.013))-.004f,2.f);
    // Bench, driver and handlebars are separate geometry behind the windshield.
    obj(&h,B3(q-V3(0,1.003,1.924),V3(.474,.171,.064))-.076f,9.f);
    obj(&h,B3(q-V3(0,.693,1.665),V3(.478,.04,.272))-.078f,9.f);
    obj(&h,B3(q-V3(0,.742,.907),V3(.194,.06,.147))-.072f,2.f);
    obj(&h,ell(q-V3(0,1.014,.855),V3(.242,.33,.182)),10.f);
    obj(&h,rod(q,V3(.163,1.186,.782),V3(.233,.973,.555),.074f),10.f);
    obj(&h,rod(q,V3(.226,1.002,.587),V3(.267,1.053,.352),.051f),11.f);
    obj(&h,rod(q,V3(.007,1.063,.382),V3(.329,1.033,.384),.027f),3.f);
    obj(&h,ell(q-V3(0,1.383,.737),V3(.135,.178,.137)),11.f);
    obj(&h,ell(q-V3(.009,1.468,.768),V3(.145,.105,.144)),2.f);
    obj(&h,ell(q-V3(0,1.37,.603),V3(.034,.039,.045)),11.f);
    return h;
}
float3 normalAuto(float3 q,float rock){
    float3 k=V3(1,-1,0)*.0018f;
    return normalize(k.xyy*body(q+k.xyy,rock).x+k.yyx*body(q+k.yyx,rock).x+k.yxy*body(q+k.yxy,rock).x+k.xxx*body(q+k.xxx,rock).x);
}
float3 vehicle(float2 p,float t,Auto car,float3 bg,float* hitDistance,float altitude){
    float3 eye=streetToAxis(V3(0,altitude,0)-car.origin,car);
    float3 d=normalize(streetToAxis(V3(p.x,HZ-p.y,LENS),car));
    float3 lo=(V3(-.91f,-.01f,-.36f)-eye)/d,hi=(V3(.91f,2.09f,2.49f)-eye)/d;
    float3 bound=fmin(lo,hi),end=fmax(lo,hi);
    float start=fmax(.038f,fmax(bound.x,fmax(bound.y,bound.z)));
    float stop=fmin(end.x,fmin(end.y,end.z));
    *hitDistance=500.f;
    if(start>=stop)return bg;
    float2 h;float dist=start;
    bool found=false;
    for(int i=0;i<91;i++){
        h=body(eye+dist*d,car.rock);
        if(h.x<.0013f+.00007f*dist){found=true;break;}
        dist+=h.x*.79f;
        if(dist>=stop)break;
    }
    float3 c=bg;
    if(found){
        *hitDistance=dist;
        float3 q=eye+d*dist,normal=normalAuto(q,car.rock);
        float3 R=axisToStreet(d-2.f*dot(normal,d)*normal,car);
        float3 N=axisToStreet(normal,car);
        float key=sat(dot(N,normalize(V3(.82f,.41f,-.48f))));
        float rim=pow(1.f-sat(dot(-d,normal)),2.f);
        float3 reflected=mix(V3(.065,.142,.216),V3(.409,.566,.728),ss(.01f,.80f,R.y));
        float bulbs=gaussian((R.y-.148f)/.054f)*ss(-.4f,.48f,R.x);
        reflected+=GOLD*(1.51f*bulbs+.38f*ss(-.11f,.87f,R.x));
        reflected+=ICE*.68f*gaussian((R.x+.728f)/.097f);
        reflected+=.45f*V3(.65,.748,.834)*gaussian((R.y-.384f)/.017f);
        float wet=fbm(q.xy*V2(78.f,25.f)+q.z*7.f+V2(.0f,-.62f*t));
        int material=(int)h.y;
        float yy=q.y-car.rock;
        float3 tint=V3(.022,.025,.034);
        float gloss=.148f;
        if(material==1){
            if(fabs(yy-.889f)<.024f || fabs(yy-.912f)<.006f)tint=V3(1.06,.612,.057);
            if(yy<.85f && fabs(q.x)<.423f && fabs(q.x)>.23f && q.z<.102f)tint+=V3(.062,.082,.089)*stripe(sc(q.x,.029f),.004f,.003f);
            if(fabs(yy-.557f)<.008f && q.z<.172f)gloss=.79f;
            if(yy<.63f && yy>.496f && q.z<-.011f && fabs(q.x)<.127f)tint=V3(.923,.534,.048);
        }
        if(material==2){gloss=.047f;tint=V3(.026,.028,.038);}
        if(material==3){gloss=.82f;tint=V3(.22,.238,.247);}
        if(material==4){
            tint=V3(.013,.017,.022);gloss=.048f;
            float a=atan2(q.z-(q.z>1.f?1.884f:0.f),q.y-.263f)+car.origin.z/.261f;
            gloss+=.052f*stripe(sc(a,.18f),.036f,.026f);
        }
        if(material==5){
            float2 uv=q.yz-V2(.263f,q.z>1.f?1.884f:0.f);
            float spokes=stripe(sc(atan2(uv.y,uv.x)+car.origin.z/.263f,.7854f),.11f,.054f);
            gloss=.29f+.49f*spokes;tint=V3(.132,.116,.094);
            if(length(uv)<.039f)tint=V3(.37,.277,.18);
        }
        if(material==6){
            tint=V3(1.16,.672,.012);
            if(yy>1.925f)tint=V3(1.f,.579,.032);
            gloss=.111f;
        }
        if(material==9){tint=V3(.10,.05,.041);gloss=.046f;}
        if(material==10){tint=V3(.43,.335,.21);gloss=.021f;}
        if(material==11){tint=V3(.51,.24,.126);gloss=.027f;}
        float shade=.24f+.75f*key+.16f*N.y;
        shade*=.57f+.43f*ss(.0f,.347f,yy);
        if(q.z>.341f && yy<1.58f && fabs(q.x)<.58f)shade*=.51f;
        c=tint*shade+reflected*gloss*(.65f+.51f*wet+1.41f*rim);
        c+=GOLD*.89f*pow(sat(dot(N,normalize(V3(.68,.37,-.96)))),37.f)*(gloss+.08f);
        c+=ICE*.43f*rim*gloss;
        if(material==7)c=V3(2.42,1.94,1.433)+.36f*cos(q.y*327.f);
        if(material==8)c=V3(1.17,.459,.027)+.26f*reflected;
        c=mix(c,V3(.219,.317,.426),ss(1.2f,19.f,dist)*.39f);
    }
    float pane=(.101f+.29f*(eye.y-.984f-car.rock)-eye.z)/(d.z-.29f*d.y);
    float3 q=eye+pane*d;
    q.y-=car.rock;
    if(pane>0.f && pane<*hitDistance && q.y>.972f && q.y<1.601f && fabs(q.x)<.55f){
        *hitDistance=pane;
        float2 u=q.xy-V2(0,.974f);
        float rain=noise(u*V2(123.f,53.f)+V2(0,t*5.f));
        float3 sky=V3(.079,.153,.22)+ICE*.115f*gaussian((u.x+.24f)/.118f);
        sky+=GOLD*.43f*gaussian((u.x-.405f+.34f*u.y)/.041f);
        c=.61f*c+.56f*sky+.064f*rain;
        float sweep=1.485f+1.07f*sin(t*6.73f);
        float2 tip=V2(-.024,.016)+rot(V2(.566f,0),sweep);
        float wiper=fmin(seg(u,V2(-.024,.016),tip),seg(u,mix(V2(-.024,.016),tip,.52f),tip)-.008f);
        c=mix(c,BLUEBLACK,ss(.012f,.006f,wiper));
    }
    return c;
}
STAGE(street){
    PIXEL;
    float3 c=background(p,t,1.f/H);
    float dist;
    Auto car=motor(t);
    float fog=.52f*gaussian((p.x+.012f)/.225f)*ss(-.48f,.084f,p.y);
    c=mix(c,V3(.261,.409,.537),fog);
    c=vehicle(p,t,car,c,&dist,EYE);
    A[idx]=V4(c,dist);B[idx]=0.f;
}
float3 lampCenter(Auto car){return car.origin+axisToStreet(V3(0,.703f+car.rock,-.183f),car);}
float3 puddlePoint(float2 p){
    float ratio=EYE/fmax(.006f,p.y-HZ);
    return V3(ratio*p.x,0,ratio*LENS);
}
float shore(float x){
    float left=HZ+.115f*(-.03f-x),right=HZ+.059f*(1.f+.782f*(x-.518f));
    return HZ+.008f+ss(-.096f,-.171f,x)*(left-HZ-.008f)+ss(.095f,.183f,x)*(right-HZ-.008f);
}
float2 rings(float2 q,float t){
    float2 field=q*V2(2.91f,2.91f);
    int a=(int)floor(field.x),b=(int)floor(field.y);
    float2 val=0.f;
    for(int j=b-1;j<=b+1;j++)for(int i=a-1;i<=a+1;i++){
        float r=rand2(i,j),b0=rand2(i+21,j-9),s=rand2(i+31,j+6);
        float u=fpart(t*(1.06f+.89f*r)+b0*3.66f);
        float2 d=field-V2(i+r,j+s);
        float n=length(d);
        float phase=n-u*.64f;
        val+=d/fmax(.0001f,n)*gaussian(phase/.079f)*cos(phase*51.5f)*ss(.0f,.08f,u)*(1.f-u);
    }
    return val;
}
float2 chop(float2 q,float t){
    float2 a=V2(1.71f,5.76f)*q+V2(.642f,-.43f)*t;
    float2 b=V2(5.78f,13.22f)*q+V2(.94f,.69f)*t;
    float2 f=V2(noise(a+31.f),noise(a))-.5f;
    f+=.67f*(V2(noise(b),noise(b+57.f))-.5f);
    f+=.37f*(V2(noise(b*3.14f),noise(b*2.92f+6.f))-.5f);
    f+=.76f*rings(q,t);
    float age=t-4.f;
    if(age>0.f){
        float2 d=q-motor(4.f).origin.xz;
        float r=length(d);
        float wave=r-age*1.62f;
        f+=2.47f*d/(r+.001f)*gaussian(wave/(.23f+.32f*age))*sin(wave*26.f)*exp(-.61f*age);
        f+=1.54f*(fbm(a*3.1f+t)-.5f)*ss(1.9f,.0f,r)*exp(-.68f*age);
    }
    float2 wake=q-motor(t).origin.xz;
    float edge=fabs(wake.x-.31f*wake.y);
    f+=.88f*gaussian((edge-.15f-.34f*wake.y)/.16f)*sin(26.f*edge-6.f*t)*ss(-.11f,.21f,wake.y)*ss(2.77f,.04f,wake.y);
    return f;
}
void spray(global float4* pixels,int W,int H,float2 a,float2 b,float size,float strength,int channel){
    a=a*H+.5f*V2(W,H);b=b*H+.5f*V2(W,H);
    float width=fmax(.81f,size*H);
    int x0=max((int)floor(fmin(a.x,b.x)-width),0);
    int x1=min((int)ceil(fmax(a.x,b.x)+width),W-1);
    int y0=max((int)floor(fmin(a.y,b.y)-width),0);
    int y1=min((int)ceil(fmax(a.y,b.y)+width),H-1);
    for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
        float d=seg(V2(x+.5f,y+.5f),a,b);
        uint amount=convert_uint_sat_rte(128.f*strength*sat(1.f-d/width));
        if(amount)atomic_add((volatile global uint*)pixels+4*(y*W+x)+channel,amount);
    }
}
STAGE(throwWater){
    int x=get_global_id(0),y=get_global_id(1);
    int key=x+576*y;
    float r=hash(key+34),k=hash(key+2711),f=hash(key+1511);
    float side=(x&1)?1.f:-1.f;
    float g=((x/2)+r)/288.f;
    float launch=4.f+.236f*g+.016f*(k-.5f);
    if(y<15)launch=t-.29f*hash(key+773);
    float age=t-launch;
    if(age<0.f||age>1.14f)return;
    Auto car=motor(launch);
    if(car.origin.z<-.17f)return;
    float lip=ss(0.f,.14f,g)*ss(1.f,.32f,g);
    float speed=(.49f+3.17f*lip+.46f*sin(28.f*g)+.34f*sin(46.f*g))*(.45f+.73f*k);
    float lateral=1.49f+2.02f*lip+1.46f*f+.36f*sin(32.f*g);
    float weight=.44f;
    int plane=0;
    if(y%7==0){
        speed*=1.13f+.34f*f;
        lateral*=1.f+.21f*r;
        plane=1;
        weight=1.06f;
    }
    if(y<15){
        speed=.33f+1.19f*k;
        lateral=.43f+1.14f*r;
        weight=.68f*ss(.28f,.15f,age);
        plane=2;
    }
    float3 v=axisToStreet(V3(side*lateral,speed,-.65f-1.39f*r),car);
    float3 q=car.origin+axisToStreet(V3(side*(.067f+.055f*k),.032f,-.092f*r),car)+age*v;
    if(y<6)q+=axisToStreet(V3(.57f*side,0,1.876f),car);
    q.y-=5.43f*age*age;
    if(q.y<.0f || q.z<.42f)return;
    float2 a=camera(q);
    float2 b=camera(q-(v-V3(0,10.82f*age,0))*(.0011f+.0029f*f));
    float width=(.0020f+.0062f*pow(r,3.f))/q.z;
    weight*=ss(.001f,.034f,q.y)*ss(1.049f,.71f,age);
    spray(B,W,H,a,b,width,weight,plane);
}
STAGE(asphalt){
    PIXEL;
    Auto car=motor(t);
    float2 base=camera(car.origin);
    float3 bulb=lampCenter(car);
    float2 L=camera(bulb);
    float dist=fmax(1.03f,bulb.z);
    float visible=ss(.21f,1.48f,bulb.z)*ss(.19f,-.26f,t-4.86f);
    float4 source=A[idx];
    float4 sprayfield=convert_float4(as_uint4(B[idx]))/128.f;
    float3 c=source.xyz;
    float edge=shore(p.x);
    float2 n=0.f;
    if(p.y>edge-.002f && source.w>100.f){
        float3 point=puddlePoint(p);
        n=chop(point.xz,t);
        float v=ss(.002f,.29f,p.y-HZ);
        float2 flow=n*V2(.047f,.171f)*(.24f+.84f*v);
        float2 mirrored=V2(p.x+flow.x,2.f*edge-p.y+flow.y);
        float4 read=sampleAt(A,mirrored*H+.5f*V2(W,H),W,H);
        float3 refl=read.w>40.f?read.xyz:V3(.171,.263,.318);
        float reflectedDistance;
        float2 reverse=V2(p.x+flow.x,HZ-(p.y-HZ)+flow.y*.57f);
        refl=vehicle(reverse,t,car,refl,&reflectedDistance,-EYE);
        float lanes=sat(.73f+noise(point.xz*V2(.51f,1.9f))*.26f-.31f*v);
        float micro=fbm(point.xz*V2(9.f,31.f)+t*.26f);
        float3 road=V3(.025,.043,.069)+V3(.043,.078,.116)*micro;
        float3 water=road+refl*(.31f+.39f*lanes)*(.69f+.42f*micro);
        float3 beam=V3(1.83f,1.34f,.693f);
        float dx=p.x-L.x+flow.x+.041f*n.y;
        float fall=ss(base.y-.049f,base.y+.022f,p.y);
        float width=.016f+.27f/dist+.066f*v;
        float line=gaussian(dx/(width*.41f))*(.58f+.46f*n.y)+.25f*gaussian(dx/(width*1.59f));
        water+=beam*line*fall*visible*sat(3.51f/dist)*(.51f+.86f*micro);
        water+=GOLD*.31f*gaussian((p.x-.543f+flow.x)/.289f)*(.46f+.89f*micro);
        water+=ICE*.14f*gaussian((p.x+.322f+flow.x)/.24f)*(.32f+.72f*n.x);
        float froth=ss(.63f,1.11f,length(n));
        water+=V3(.129,.218,.276)*froth;
        float shadow=ss(1.03f,.54f,length((point.xz-car.origin.xz)-V2(.18f,.72f)));
        water*=1.f-.43f*shadow;
        c=mix(c,water,ss(edge-.002f,edge+.001f,p.y));
    }
    float radius=.124f/dist;
    float halo=gaussian(length(p-L)/(radius*2.28f))+.191f*gaussian(length(p-L)/(radius*6.1f));
    float flare=gaussian((p.y-L.y)/.005f)*gaussian((p.x-L.x)/.179f);
    c+=V3(1.11,.761,.315)*visible*(.59f*halo+.146f*flare);
    c+=V3(.329,.452,.477)*visible*gaussian((p.x-L.x)/(.058f+fmax(0.f,p.y-L.y)*.84f))*ss(L.y-.07f,L.y+.101f,p.y)*.138f;
    float3 waterTint=mix(V3(.219,.428,.582),V3(.762,.886,.887),ss(-.56f,.407f,p.x));
    float rip=fbm(p*V2(66,92)+V2(-2.9f*t,1.5f*t));
    float3 foam=waterTint*(.34f+.79f*rip)+GOLD*.37f*halo;
    float curtain=1.f-exp(-.74f*sprayfield.x-.68f*sprayfield.z);
    float2 warp=V2(rip-.51f,noise(p*72.f+.52f*t)-.5f)*H;
    float3 glass=sampleAt(A,uv+.071f*warp,W,H).xyz;
    c=mix(c,.81f*foam+.19f*glass,curtain*.92f);
    c+=V3(.524,.664,.733)*(1.f-exp(-1.2f*sprayfield.y))*(.67f+.48f*halo);
    B[idx]=V4(c,1.f);
}
float streaks(float2 p,float t,float pitch,float speed,float r,float px){
    p.x+=.188f*p.y;
    p.y-=speed*t;
    float2 grid=V2(pitch,pitch*3.07f);
    int i=(int)floor(p.x/grid.x),j=(int)floor(p.y/grid.y);
    float2 q=(fpart2(p/grid)-.5f)*grid;
    float a=rand2(i,j),b=rand2(i+73,j-44);
    q.x+=(a-.5f)*pitch*.86f;q.y+=(b-.5f)*pitch*1.12f;
    float L=pitch*(.31f+.53f*rand2(i+810,j+31));
    q.x+=q.y*(b-.54f)*.061f;
    return stripe(q.x,r,px)*ss(L,.0f,fabs(q.y))*(.11f+.88f*b);
}
STAGE(defocus){
    PIXEL;
    float3 sum=0.f;float count=0.f;
    for(int j=-20;j<=20;j++){
        float coeff=gaussian((float)j*.098f);
        sum+=coeff*fmax(sampleAt(B,uv+V2(.0021f*j*H,0),W,H).xyz-.72f,0.f);
        count+=coeff;
    }
    A[idx]=V4(sum/count,1.f);
}
STAGE(rainLight){
    PIXEL;
    float3 c=B[idx].xyz;
    float3 bloom=0.f;
    float3 smooth=0.f;
    float softness=.0012f+.0032f*gaussian((p.x+.022f)/.171f)*ss(.10f,-.06f,p.y);
    float count=0.f;
    for(int j=-20;j<=20;j++){
        float coeff=gaussian((float)j*.098f);
        bloom+=coeff*sampleAt(A,uv+V2(0,.0021f*j*H),W,H).xyz;
        count+=coeff;
    }
    for(int i=1;i<=8;i++){
        float2 d=rot(V2((float)i/8.f,0.f),2.399963f*i);
        smooth+=sampleAt(B,uv+H*softness*d,W,H).xyz;
    }
    c=mix(c,.125f*smooth,.32f);
    c+=.96f*bloom/count;
    float r=streaks(p,t,.018f,1.613f,.00072f,1.f/H)*.19f;
    r+=streaks(p+7.f,t,.032f,2.241f,.00086f,1.f/H)*.282f;
    r+=streaks(p+1.f,t,.063f,2.952f,.00132f,1.f/H)*.37f;
    float3 rain=V3(.59,.729,.847)+.44f*sat(c);
    c+=rain*r;
    float veil=fbm(p*V2(12.8f,3.6f)+V2(.60f*t,-.19f*t));
    c=mix(c,V3(.248,.396,.552),(.033f+.112f*veil)*ss(-.4f,.14f,p.y));
    c+=V3(.11f,.19f,.27f)*gaussian((p.y-.09f)/.097f)*veil*ss(-.247f,-.117f,p.x)*ss(.256f,.102f,p.x);
    c*=1.031f-.26f*norm2(p);
    c=c/(1.f+.76f*fmax(c-.812f,0.f));
    finishPixel(rgb,idx,c);
}
