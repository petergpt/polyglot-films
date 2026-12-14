#line 1 "rider.cl"
#define RAD .598f
#define RED C(e41b25)
#define WHITE C(fff6e2)
#define DARK C(202434)
#define GOLD C(f8ae43)
#define CHR C(dde5ec)
#define BEAK C(ff8f18)
#define SEAT V(-.444f,1.295f,0)
#define CHAIN V(-.104f,.541f,0)
#define REAR V(-1.23f,RAD,0)
#define FRONT V(1.199f,RAD,0)
inline Scene lens(int w,int h,int f,int total,int smap){
    Scene g={0};g.dims=(int4)(w,h,smap,f);
    float t=g.t=6.f*f/total;
    g.gust=sm(2.96,3.39,t)*(1-sm(4.15,4.89,t));
    g.alert=sm(2.96,3.24,t)*(1-sm(3.48,4.38,t));
    g.spread=sm(3.105,3.65,t)*(1-sm(4.04,4.96,t));
    g.ruffle=sm(2.91,3.29,t)*(1-sm(4.02,5.26,t));
    g.pride=sm(4.42,5.26,t);
    g.pedal=1.31f-TAU*(.86f*t-.115f*sm(3.04,4.18,t));
    g.spin=2.f*g.pedal;
    g.dist=RAD*(2.62f-g.spin);
    g.thrust=sin(2*g.pedal);
    float open=1.f-sm(-.56,2.98,t),zoom=sm(2.81,3.67,t)*(1.f-sm(4.10,5.31,t));
    g.yaw=.47f*open+.04f+.047f*zoom-.09f*sm(4.05,6.6,t);
    float3 target=V(.126f+.084f*open-.265f*zoom,1.616f+.268f*zoom+.065f*g.pride,0);
    float dist=7.75f+.70f*zoom;
    g.eye=target+dist*V(sin(g.yaw),.049f+.021f*open+.02f*zoom,cos(g.yaw));
    g.aim=unit(target-g.eye);g.right=unit(cross(g.aim,Y));g.up=cross(g.right,g.aim);
    g.focal=h*dist/(3.56f+.194f*open+.734f*zoom+.12f*g.pride);
    g.sun=unit(V(.63,.61,-.53));g.su=unit(cross(Y,g.sun));g.sv=cross(g.sun,g.su);
    return g;
}
// Hand-built enamel roadster. Gear ratio 40:20, chain on an external tangent.
#define PLUM C(572730)
#define TAN C(b55524)
#define PEDAL .266f
inline void wheel(Pen *p,Scene g,int front){
    float3 a=front?FRONT:REAR;
    float rot=g.spin+.31f*front;
    loop(p,RUBBER,C(211f27),a,X,Y,.553f,.045f,.048f,0,TAU,22,192);
    loop(p,STEEL,C(9cabba),a,X,Y,.502f,.018f,.033f,0,TAU,12,160);
    ring(p,STEEL,C(424454),a,.481f,.006f,8,160);
    bar(p,STEEL,CHR,a-.09f*Z,a+.09f*Z,.052f,20);
    for(int i=-1;i<=1;i+=2){
        float3 side=i*Z;
        loop(p,LINEN,C(fbe4b2),a+.029f*side,X,Y,.543f,.021f,.019f,0,TAU,14,170);
        ring(p,RUBBER,C(272632),a+.047f*side,.552f,.002f,6,170);
        ring(p,BRASS,GOLD,a+.034f*side,.503f,.0035f,6,170);
        ring(p,STEEL,CHR,a+.067f*side,.051f,.01f,10,42);
        gem(p,STEEL,C(647080),a+.092f*side,.041f,14);
        gem(p,BRASS,GOLD,a+.129f*side,.021f,10);
    }
    // Split the shutter for thin rotating parts. Geometry moves within
    // the exposure and each time owns one of the four spatial samples.
    for(int i=0;i<20;i++)for(int k=0;k<4;k++){
        float t=TAU*i/20.f+rot-(k-1.5f)*(.0011f+.0056f*sm(320,1360,g.dims.y));
        float sign=(i&1)?1.f:-1.f;
        float3 v=polar(t);
        float3 u=polar(t+sign*((i&2)?1.17f:-1.17f));
        float3 d=a+.491f*v;
        float3 start=a+.049f*u+.065f*Z*sign;
        bar(p,SPOKE,C(dce9ee),start,d,.0037f,7);
        p->s[p->ns-1].idx.w=k+1;
        bar(p,STEEL,C(8f9ca5),mix(d,start,.013f),mix(d,start,.061f),.006f,7);
        p->s[p->ns-1].idx.w=k+1;
    }
    float3 valve=a+.483f*polar(rot+.13f);
    bar(p,BRASS,GOLD,valve,valve-.046f*polar(rot+.13f),.009f,8);
    gem(p,RUBBER,DARK,valve-.046f*polar(rot+.13f),.011f,8);
    // Rolled edges on the mudguards and double wire stays.
    float from=front?.72f:.505f,to=front?2.94f:3.35f;
    loop(p,LACQUER,RED,a,X,Y,.639f,.016f,.074f,from,to,16,98);
    for(int i=-1;i<=1;i+=2){
        float3 side=i*Z;
        loop(p,LACQUER,C(9b1220),a+.067f*side,X,Y,.634f,.010f,.013f,from,to,8,98);
        loop(p,BRASS,GOLD,a+.068f*side,X,Y,.642f,.004f,.006f,from,to,7,98);
        float3 tie=a+.637f*polar(to-.115f)+.069f*side;
        bar(p,STEEL,CHR,a+.086f*side,tie,.0065f,8);
        gem(p,BRASS,GOLD,tie,.013f,9);
    }
    ell(p,BRASS,GOLD,a+.639f*polar(from),V(.014,.018,.075),14);
    ell(p,BRASS,GOLD,a+.639f*polar(to),V(.014,.018,.075),14);
    if(!front){
        float3 back=a+.652f*polar(2.908f);
        gem(p,STEEL,C(5d4140),back,.049f,16);
        ell(p,GLASS,C(fe1925),back-.029f*X,V(.037,.042,.054),16);
    }
}
inline void ferrule(Pen *p,float3 a,float3 b,float at,float width,float r,int m,float3 color){
    float3 v=unit(b-a),q=mix(a,b,at);
    bar(p,m,color,q-v*.5f*width,q+v*.5f*width,r,18);
}
inline void bicycle(Pen *p,Scene g){
    wheel(p,g,0);wheel(p,g,1);
    float3 crank=CHAIN;
    float3 lug=mix(crank,SEAT,.767f),head=V(.879,1.319,0),base=V(.991,.976,0);
    float3 upper=mix(base,head,.808f),lower=mix(base,head,.11f);
    float3 crown=base-.022f*Y;
    for(int i=-1;i<=1;i+=2){
        float3 side=Z*i,r=REAR+.092f*side;
        bar(p,LACQUER,RED,r,crank+.063f*side,.023f,14);
        bar(p,LACQUER,RED,r,lug+.018f*side,.0195f,14);
        gem(p,LACQUER,RED,r,.041f,16);
        float3 d=FRONT+.091f*side;
        path(p,LACQUER,RED,d,d+V(-.135,.036,0),crown+V(.047,-.101,0)+.086f*side,crown+.078f*side,
             Z,(float4)(.015f,.023f,.030f,.035f),(float4)(.018f,.037f,.041f,.047f),14,16);
        gem(p,LACQUER,RED,d,.043f,16);
        gem(p,BRASS,GOLD,d+.039f*side,.015f,10);
        gem(p,BRASS,GOLD,r+.039f*side,.017f,10);
        tube(p,STEEL,CHR,crown+.083f*side,crown+.101f*side+.105f*Y,base+.04f*Y,base,.026f,10,10);
    }
    bar(p,LACQUER,RED,crank,lug,.042f,20);
    bar(p,LACQUER,RED,crank,lower,.048f,22);
    tube(p,LACQUER,RED,lug,lug+V(.57,-.025,0),upper-V(.38,.017,0),upper,.038f,18,22);
    bar(p,LACQUER,RED,base,head,.061f,24);
    for(int i=0;i<2;i++){
        float at=.052f+.886f*i;
        ferrule(p,crank,lower,at,.029f,.05f,BRASS,GOLD);
        ferrule(p,crank,lower,at+.026f*(1-2*i),.008f,.0495f,ENAMEL,WHITE);
        ferrule(p,base,head,(float)i,.037f,.070f,STEEL,CHR);
        ferrule(p,base,head,.079f+.842f*i,.021f,.064f,BRASS,GOLD);
    }
    ferrule(p,crank,lug,.815f,.087f,.044f,ENAMEL,C(ffe9ae));
    ferrule(p,crank,lug,.936f,.028f,.048f,BRASS,GOLD);
    gem(p,LACQUER,RED,lower,.066f,18);
    gem(p,LACQUER,RED,upper,.066f,18);
    gem(p,LACQUER,RED,lug,.057f,18);
    ell(p,LACQUER,RED,crown,V(.066,.041,.12),20);
    bar(p,STEEL,CHR,lug,SEAT,.032f,18);
    // Twin saddle rails and a burnished leather saddle.
    for(int i=-1;i<=1;i+=2){
        float3 s=.084f*i*Z;
        tube(p,STEEL,CHR,SEAT+.163f*X+s,SEAT+V(.09,-.094,0)+s,SEAT+V(-.182,-.111,0)+s,SEAT-.222f*X+s,.013f,9,15);
        for(int j=0;j<3;j++)loop(p,STEEL,CHR,SEAT+V(-.15,-.056+j*.021,0)+s,Z,X,.042f,.008f,.008f,0,TAU,6,18);
    }
    oval(p,LEATHER,PLUM,SEAT,X*.302f,Y*.056f,Z*.157f,.64f,-.56f,28);
    oval(p,LEATHER,TAN,SEAT+.025f*Y,X*.306f,Y*.045f,Z*.162f,.65f,-.55f,28);
    for(int i=0;i<4;i++)gem(p,BRASS,GOLD,SEAT+V(-.201+.057*i,.006,.166-.008*i),.012f,9);
    // Polished swan-neck and swept, stitched handles.
    float3 stem=head+V(.056,.151,0);
    tube(p,STEEL,CHR,head,head+V(-.053,.144,0),stem-.107f*X,stem,.031f,16,20);
    gem(p,BRASS,GOLD,stem,.049f,18);
    for(int i=-1;i<=1;i+=2){
        float3 s=Z*i;
        float3 grip=stem+V(-.148,.042,0)+.396f*s;
        float3 end=grip+V(-.189,-.039,0)+.052f*s;
        tube(p,STEEL,CHR,stem,stem+.353f*s,stem+.096f*Y+.36f*s,grip,.021f,14,22);
        bar(p,LEATHER,TAN,grip,end,.036f,14);
        ferrule(p,grip,end,.04f,.023f,.039f,BRASS,GOLD);
        ferrule(p,grip,end,.92f,.011f,.038f,BRASS,GOLD);
        gem(p,LEATHER,PLUM,end,.036f,14);
        for(int j=0;j<7;j++)ferrule(p,grip,end,.16f+.105f*j,.003f,.037f,LEATHER,C(803027));
        float3 clampPos=grip+.048f*X;
        tube(p,STEEL,CHR,clampPos,clampPos-.09f*Y,grip-.12f*Y,end+V(.02,-.071,0),.011f,10,14);
        tube(p,RUBBER,DARK,clampPos,clampPos+V(.345,-.061,0),base+V(.112,.109,0)+.29f*s,crown+.09f*s,.006f,7,30);
    }
    float3 bellPos=stem+V(.003,.047,.259);
    bar(p,STEEL,CHR,bellPos-.041f*Y,bellPos+.028f*Y,.018f,10);
    ell(p,BRASS,GOLD,bellPos+.051f*Y,V(.067,.057,.067),22);
    loop(p,RUBBER,DARK,bellPos+.031f*Y,X,Z,.064f,.004f,.008f,0,TAU,6,32);
    gem(p,STEEL,CHR,bellPos+.109f*Y,.014f,10);
    float3 lamp=V(1.171,1.305,0);
    tube(p,STEEL,CHR,base,base+.121f*X,lamp-V(.084,.179,0),lamp,.018f,10,16);
    oval(p,LACQUER,C(c20e20),lamp-.059f*X,X*.132f,Y*.101f,Z*.101f,1,.38f,24);
    loop(p,BRASS,GOLD,lamp,Y,Z,.094f,.016f,.022f,0,TAU,12,46);
    ell(p,GLASS,C(fff2c4),lamp+.019f*X,V(.039,.089,.089),24);
}
inline float3 linkAt(float k,float3 r,float3 f,float3 u,float3 v,float len,float reach){
    const float big=.2062f,small=big*.5f;
    if(k<len)return mix(r+u*small,f+u*big,k/len);
    k-=len;
    if(k<reach)return f+big*turn(u,Z,-k/big);
    k-=reach;
    if(k<len)return mix(f+v*big,r+v*small,k/len);
    return r+small*turn(v,Z,-(k-len)/small);
}
inline void drivetrain(Pen *p,Scene g){
    float3 f=CHAIN+.155f*Z,r=REAR+.155f*Z;
    float big=.2062f,small=big*.5f;
    float3 tangentLine=unit(f-r),up=cross(Z,tangentLine);
    float angle=asin(small/distance(f,r));
    float3 u=turn(up,Z,angle),v=turn(-up,Z,-angle);
    float len=sqrt(sq(distance(f,r))-sq(small)),reach=big*(PI+2.f*angle);
    float perimeter=2*len+reach+small*(PI-2*angle),pitch=perimeter/100.f;
    bar(p,STEEL,CHR,CHAIN-.157f*Z,f,.068f,24);
    ring(p,BRASS,GOLD,r,small-.011f,.013f,9,58);
    ring(p,STEEL,CHR,f,big-.022f,.021f,12,84);
    ring(p,BRASS,GOLD,f+.016f*Z,big-.02f,.006f,7,88);
    for(int j=0;j<6;j++){
        float3 d=polar(j*TAU/6.f+g.pedal);
        float3 b=polar(j*TAU/6.f+g.spin);
        tube(p,STEEL,CHR,f,f+d*.06f,f+d*.16f-.051f*cross(d,Z),f+d*.187f,.016f,8,9);
        gem(p,BRASS,GOLD,f+.014f*Z+.157f*d,.0115f,8);
        bar(p,STEEL,CHR,r,r+.09f*b,.016f,7);
    }
    gem(p,STEEL,CHR,r,.047f,16);
    for(int j=0;j<100;j++){
        float ofs=fract1(-g.pedal*big/pitch*.5f)*2.f;
        float t=(j+ofs)*pitch;
        float3 a=linkAt(t>=perimeter?t-perimeter:t,r,f,u,v,len,reach);
        t+=pitch;
        float3 b=linkAt(t>=perimeter?t-perimeter:t,r,f,u,v,len,reach);
        bar(p,STEEL,C(463939),a,b,.0115f,6);
        bar(p,STEEL,(j&1)?C(807979):C(dfc399),a+.011f*Z,b+.011f*Z,.009f,6);
        gem(p,BRASS,C(fff1b1),a+.02f*Z,.0065f,6);
    }
    for(int i=-1;i<=1;i+=2){
        float3 side=i*Z;
        float3 arm=CHAIN+.203f*side,spindle=arm+PEDAL*i*polar(g.pedal);
        bar(p,STEEL,CHR,arm,spindle,.027f,12);
        gem(p,STEEL,CHR,spindle,.028f,12);
        gem(p,STEEL,CHR,arm,.047f,16);
        gem(p,BRASS,GOLD,arm+.04f*side,.018f,12);
        bar(p,STEEL,CHR,spindle-.02f*side,spindle+.222f*side,.019f,11);
        float3 platform=spindle+.117f*side;
        oval(p,RUBBER,DARK,platform,X*.084f,Y*.025f,Z*.103f,.33f,0,16);
        oval(p,BRASS,GOLD,platform+.103f*side,X*.077f,Y*.016f,Z*.007f,.39f,0,14);
        for(int j=-1;j<=1;j++)gem(p,RUBBER,DARK,platform+.11f*side+j*.052f*X,.008f,7);
    }
}
// The riding pose is solved before any feathers are placed. Position and
// orientation of the bill, eyelids, neck and crest share one moving skull.
typedef struct { float3 B,H,U,W,R,F,N,S; float blink,look,gape; } Pose;
inline Pose performance(Scene g){
    Pose b;
    float t=g.t,step=g.pedal,surprise=g.alert;
    float turnhead=bell((t-1.14f)/.48f);
    float proud=g.pride,brace=g.gust;
    float after=g.ruffle*sin(17.6f*t);
    b.B=V(-.43-.019*cos(2*step)-.068*surprise,1.919+.013*g.thrust+.021*brace,.030*cos(step)+.045*brace);
    float lean=.056f+.018f*g.thrust-.065f*brace+.015f*after;
    b.U=polar(lean);b.W=cross(Z,b.U);b.R=Z;
    b.H=V(.492+.036*cos(2*step+.4)-.156*surprise+.025*proud,
          2.781+.026*sin(2*step+.35)+.048*turnhead-.155*surprise+.112*proud+.054*g.spread+.019*after,
          .047*cos(step-.3)+.082*turnhead+.056*brace);
    float heading=.075f+.179f*turnhead-.091f*surprise+.062f*brace;
    float pitch=-.116f+.024f*sin(2*step-.42f)+.206f*proud-.063f*surprise+.035f*after+.04f*turnhead;
    float roll=.018f*sin(step)+.055f*turnhead-.122f*surprise;
    float3 fwd=X*cos(heading)+Z*sin(heading);
    b.F=fwd*cos(pitch)+Y*sin(pitch);
    b.N=turn(Y*cos(pitch)-fwd*sin(pitch),b.F,roll);b.S=cross(b.F,b.N);
    float wink=max(bell((t-1.61f)/.056f),max(bell((t-3.178f)/.091f),bell((t-4.758f)/.057f)));
    b.blink=sat(1.14f*wink);
    b.look=turnhead;b.gape=sm(3.14,3.56,t)*(1.f-sm(3.59,4.09,t));
    return b;
}
inline float3 facePos(Pose b,float x,float y,float z){return b.H+x*b.F+y*b.N+z*b.S;}
inline void feet(Pen *p,Scene g,Pose b,int i){
    float3 s=i*Z;
    float3 pos=polar(g.pedal)*i;
    float3 pedal=CHAIN+pos*PEDAL+.32f*s;
    float3 root=b.B+V(.085,-.256,0)+.294f*s;
    float3 knee=V(.025+.17*pos.x,1.327+.079*pos.y,0)+.308f*s;
    float3 heel=pedal+V(-.107,.095-.028*pos.x,0);
    float3 d=heel-knee;
    float l=length(d),a=(l*l+sq(.481f)-sq(.524f))/(2*l);
    float3 ankle=knee+a*d/l+unit(V(d.y,-d.x,0))*sqrt(max(.001f,sq(.481f)-a*a));
    float3 saffron=i>0?C(ff9816):C(d84f0c);
    float3 glow=i>0?C(ffb825):C(eb7817);
    float3 burnt=i>0?C(c83c10):C(8c301a);
    path(p,DOWN,WHITE,root,root+V(.188,-.106,0),knee+V(.021,.051,0),knee,Z,
        (float4)(.22,.27,.166,.116),(float4)(.24,.317,.185,.11),22,14);
    gem(p,DOWN,WHITE,knee,.119f,18);
    for(int j=0;j<7;j++){
        float3 r=polar(j*.35f+.31f);
        float3 n=r.x*X+r.y*s;
        float3 q=knee+n*.082f;
        plume(p,FEATHER,C(f8e7ce),q+.157f*Y-.066f*X,q+n*.097f+.108f*Y,q+n*.058f,q-(.058f+.083f*hash(318+j))*Y-.078f*X,n,.045f,.015f,-.243f,.21f,8,9);
    }
    path(p,SKIN,saffron,knee,mix(knee,ankle,.327f)+.015f*Y,mix(knee,ankle,.714f),ankle,Z,
         (float4)(.081,.064,.051,.058),(float4)(.078,.072,.056,.057),14,10);
    gem(p,SKIN,burnt,ankle,.069f,14);
    gem(p,SKIN,saffron,ankle+.012f*s,.067f,16);
    path(p,SKIN,saffron,ankle,mix(ankle,heel,.266f)-.024f*Y,mix(ankle,heel,.79f),heel,Z,
         (float4)(.06,.045,.041,.072),(float4)(.058,.048,.044,.062),14,12);
    for(int j=0;j<5;j++){
        float t=.739f+.0417f*j;
        float3 c=curve(ankle,mix(ankle,heel,.266f)-.024f*Y,mix(ankle,heel,.79f),heel,t);
        float3 side=unit(cross(heel-ankle,Z));
        loop(p,SKIN,mix(glow,saffron,.599f),c,Z,side,bez((float4)(.06,.045,.041,.072),t),.0021f,.0042f,0,TAU,6,16);
    }
    oval(p,SKIN,saffron,heel,X*.104f,Y*.061f,Z*.087f,.84f,0,16);
    oval(p,SKIN,saffron,pedal+Y*.056f,X*.136f,Y*.037f,Z*.106f,.83f,0,20);
    path(p,SKIN,saffron,heel,heel-.064f*X,heel-.144f*X-.009f*Y,heel-.185f*X-.061f*Y,
         Z,(float4)(.046,.032,.020,.006),(float4)(.04,.032,.019,.005),10,10);
    float3 last=O;
    for(int j=-1;j<=1;j++){
        float spread=fabs((float)j);
        float3 tip=pedal+V(.283-.068*spread-.031*j*i,.008+.032*pos.x-.019*spread-.009*j*i,.174*j);
        float3 joint=heel+.013f*X+j*.039f*Z;
        float3 outer=tip;
        path(p,SKIN,glow,joint,mix(joint,tip,.37f)+.017f*Y,tip+V(-.027,.097,0),tip,Z,
            (float4)(.042,.041,.029,.015),(float4)(.033,.03,.026,.015),10,12);
        gem(p,SKIN,glow,tip,.015f,9);
        tube(p,SKIN,C(b75718),tip,tip+.012f*X,tip+.024f*X-.003f*Y,tip+.024f*X-.018f*Y,.007f,7,5);
        if(j!=-1){
            Surface web={0};web.a.xyz=heel+.013f*X;web.b.xyz=last;web.c.xyz=outer;web.d.xyz=Y;web.e.xy=Q(j-1,j);
            plot(p,web,WEB,SKIN,saffron,16,12);
        }
        last=outer;
    }
}
inline void bill(Pen *p,Scene g,Pose b){
    float3 x=b.F,n=b.N,z=b.S;
    float elasticity=.011f*sin(2*g.pedal-.8f)+.025f*sin(g.t*19.f)*g.ruffle;
    float gape=b.gape*.118f;
    float3 a=facePos(b,.155f,-.077f,0),d=facePos(b,1.757f,-.122f,0);
    float3 q=a+.36f*x+.021f*n,c=d-.412f*x+.047f*n;
    Surface shell={0};shell.a.xyz=a;shell.b.xyz=q;shell.c.xyz=c;shell.d.xyz=d;
    shell.e=(float4)(z,1);shell.f=(float4)(.263,.345,.169,.033);
    shell.g=(float4)(.127,.15,.074,.038);
    plot(p,shell,MUZZLE,BILL,C(ffb71e),38,54);
    float3 bottom=d-n*(.041f+gape)-.047f*x;
    Surface bag={0};
    bag.a.xyz=a-.047f*n-.255f*x;bag.b.xyz=q-.025f*n-.24f*x;
    bag.c.xyz=c-.037f*n-.82f*gape*n;bag.d.xyz=bottom;
    bag.e=(float4)(z,-1);bag.f=(float4)(.233,.457,.132,.032);
    bag.g=(float4)(.185,.749+elasticity+1.3*gape,.089,.021);
    plot(p,bag,MUZZLE,POUCH,C(ff7d24),48,52);
    path(p,SKIN,C(84301c),a-.016f*n,q-.016f*n,c-.013f*n,d-.018f*n,z,
        (float4)(.263,.344,.165,.02),(float4)(.019,.017,.014,.009),14,36);
    path(p,SKIN,C(c7331d),bag.a.xyz+.002f*n,bag.b.xyz,bag.c.xyz,bottom,z,
        (float4)(.233,.457,.137,.021),(float4)(.014,.013,.012,.01),12,36);
    for(int i=-1;i<=1;i+=2){
        float3 side=i*z;
        float3 pa=bag.a.xyz+bag.f.x*side,pb=bag.b.xyz+bag.f.y*side;
        float3 pc=bag.c.xyz+bag.f.z*side,pd=bottom+bag.f.w*side;
        path(p,BILL,C(ffb528),pa,pb,pc,pd,z,(float4)(.03,.026,.014,.011),(float4)(.023,.025,.014,.012),10,26);
        // Slender nares and the yellow culmen.
        float3 nostril=curve(a,q,c,d,.207f)+side*.208f+n*.096f;
        oval(p,SKIN,C(b45610),nostril,x*.081f,n*.012f,z*.033f,1,.2f,18);
        oval(p,SKIN,C(6a280e),nostril+n*.008f,x*.057f,n*.009f,z*.024f,1,.22f,16);
    }
    path(p,BILL,C(ffe885),a+.122f*n,q+.149f*n,c+.077f*n,d+.03f*n,z,(float4)(.04,.029,.027,.018),(float4)(.009,.013,.006,.006),10,32);
    // Coral nail sweeping down beyond the lower mandible.
    path(p,BILL,C(f05516),d-.114f*x+.017f*n,d+.026f*x+.043f*n,d+.118f*x-.026f*n,d+.025f*x-.124f*n,z,
         (float4)(.066,.052,.038,.006),(float4)(.031,.065,.043,.003),16,18);
}
inline void eye(Pen *p,Scene g,Pose b,int i){
    float3 out=unit(.407f*b.F+.191f*b.N+i*.966f*b.S);
    float3 x=unit(cross(b.N,out))*i,y=unit(cross(out,x))*i;
    float3 center=facePos(b,.158f,.085f,i*.309f);
    float wide=1.f+.107f*g.alert-.067f*g.pride;
    float open=(1.f-.978f*b.blink)*wide;
    float3 corner=center+.139f*x-.121f*y-.038f*out;
    plume(p,SKIN,C(f48b13),center-.136f*x-.015f*y,center+.069f*out-.025f*y,corner+.056f*out,corner+.109f*x,out,.115f,.024f,.16f,.01f,16,21);
    oval(p,SKIN,C(ffbf34),center,x*.168f,y*.144f,out*.064f,1,.061f,32);
    float3 anchor=center+.023f*out;
    oval(p,SKIN,C(592820),anchor,x*.135f,y*(.121f*open+.006f),out*.059f,1,.037f,44);
    if(open>.045f){
        float3 pale=center+.037f*out;
        oval(p,IRIS,C(fff2cb),pale,x*.126f,y*.115f*open,out*.059f,1,0,52);
        p->s[p->ns-1].g=(float4)(.191f-.309f*b.look+.061f*g.alert,.043f+.126f*g.pride-.178f*g.alert,
                                  .805f,.521f+.069f*b.look-.107f*g.alert);
    }
    float raised=.011f*g.alert+.012f*b.look;
    float3 brow=center+.017f*out+y*(.096f*open+.018f+raised);
    path(p,DOWN,WHITE,brow-.194f*x-.091f*y-.065f*out,brow-.058f*x+.087f*y-.014f*out,
        brow+.089f*x+.049f*y+.021f*out,brow+.14f*x-.079f*y-.021f*out,out,
        (float4)(.012,.056,.059,.016),(float4)(.012,.048,.04,.017),16,32);
    float3 lid=center+.06f*out+.013f*Y;
    float lift=.148f*open-.047f*b.blink;
    path(p,SKIN,C(4a1f1a),lid-.143f*x+.036f*y-.022f*out,lid-.109f*x+lift*y+.002f*out,
         lid+.117f*x+lift*y+.006f*out,lid+.127f*x-.009f*y-.017f*out,out,
         (float4)(.005,.012,.013,.007),(float4)(.008,.012,.012,.006),11,31);
}
// The two wrists rise at different times. Each remex follows the wrist, then
// flexes and spreads with an independent delay and a curling trailing edge.
inline float fan(Scene g,float lag){return sm(3.041f+lag,3.556f+lag,g.t)*(1.f-sm(4.011f+lag,4.814f+lag,g.t));}
inline void wing(Pen *p,Scene g,Pose b,int i){
    float3 side=i*Z;
    int far=i<0;
    float bias=far?-.053f:.017f;
    float ext=fan(g,bias);
    float whiff=sin(g.t*13.6f+1.2f*i);
    float dip=bell((g.t-3.927f-.052f*i)/.149f);
    float flutter=.048f*whiff*ext-(far?-.046f:.126f)*dip;
    float3 base=b.B;
    float3 shoulder=base+V(.426,.175,0)+side*.35f;
    float3 hinge=base+V(-.226,.184,0)+side*.49f;
    float3 wrist=mix(hinge,base+(far?V(.015,.978,-1.298):V(-.523,.748,1.234))+Y*flutter,ext);
    float3 elbow=mix(base+V(.194,.194,0)+.495f*side,base+(far?V(.239,.558,-.93):V(-.081,.417,.861)),ext);
    float3 mid=(shoulder+wrist)*.5f+.046f*side;
    float3 arm=unit(shoulder-wrist);
    float3 up=unit(cross(arm,side))*-i;
    float3 out=unit(cross(arm,up))*i;
    float3 joint=base+V(-.028,.068,0)+side*.418f;
    oval(p,DOWN,C(fff7e9),mix(joint,mid,ext),arm*(.623f*(1-ext)+.546f*distance(shoulder,wrist)*ext),up*(.36f-.204f*ext),out*(.21f-.063f*ext),1,.19f,42);
    path(p,DOWN,C(fff2dd),shoulder,elbow,elbow,wrist,Y,(float4)(.126,.136,.133,.113),(float4)(.121,.13,.119,.107),24,22);
    float3 last=O;
    for(int j=0;j<11;j++){
        float v=j*.1f;
        float w=fan(g,bias+.088f+.115f*v);
        float shift=sin(17.5f*g.t+v*4.23f+.62f*i);
        float3 root=wrist+V(.081-.197*v,.081-.374*v,0)+side*(.025f+.09f*v);
        float3 fold=base+V(-1.604+.536*v+.038*sin(8*v),.145-.546*v+.028*cos(11*v),0)+side*(.36f+.075f*v);
        float3 full;
        if(far)full=base+V(.406-2.091*v,1.915+.331*sin(PI*v)-.641*v,-1.629-.334*v);
        else full=base+V(-1.12-1.146*sin(2.057*v),1.402+.13*sin(PI*v)-1.478*v,1.324+.411*v+.172*sin(PI*v));
        float3 tip=mix(fold,full,w)+dip*V(.126,.006,.177)+w*V(.085*(hash(38+j)-.5),.115*(hash(57+j)-.5),0)+Y*(.021f*shift+.043f*shift*g.ruffle+flutter*1.58f)+side*.091f*shift*w;
        last=tip;
        float3 n=unit(side+V(-.217,.058-.216*v,0));
        float3 c1=mix(root,tip,.282f)+Y*(.116f-.111f*v)+side*(.096f+.084f*ext);
        float3 c2=mix(root,tip,.726f)+Y*(.071f-.153f*v)+side*.05f;
        if(far){c1+=w*.122f*X;c2-=w*.093f*X;}
        float width=.067f+.009f*(1.f-v)+w*(.031f+.007f*sin(PI*v));
        float3 ink=mix(C(111924),C(36455b),.28f+.41f*hash(324+j));
        float3 st=curve(root,c1,c2,tip,.23f)-.139f*side;
        float3 m1=mix(mix(c1,c2,.23f),mix(c2,tip,.23f),.23f)-.051f*side;
        float3 m2=mix(c2,tip,.23f);
        plume(p,QUILL,ink,st,m1,m2,tip,n,width,.018f,-.335f,(-.29f+.168f*shift)*i,18,30);
        float3 tip2=curve(root,c1,c2,tip,.573f-.036f*v+.051f*hash(322+j))+.058f*side;
        float3 root2=mix(root,elbow,.137f)+.089f*side+Y*(.036f-.048f*v);
        float3 h1=mix(root2,tip2,.318f)+.103f*side+.084f*Y;
        float3 h2=mix(root2,tip2,.74f)+.102f*side+.036f*Y;
        plume(p,FEATHER,mix(C(d6dde3),C(fffaee),hash(j+7)),root2,h1,h2,tip2,n,width*(1.47f+.22f*w),.028f,.086f,.243f*i,14,20);
        float3 tip3=curve(root2,h1,h2,tip2,.735f-.135f*hash(j+209))+.049f*side;
        float3 root3=mix(root2,elbow,.435f)+.088f*side;
        plume(p,FEATHER,C(fff7e8),root3,mix(root3,tip3,.4f)+.092f*side+.055f*Y,mix(root3,tip3,.76f)+.068f*side,tip3,n,width*(1.36f+.19f*w),.032f,.09f,.09f*i,12,15);
    }
    // Secondaries and a smaller stack of overlapping inner coverts.
    for(int j=0;j<12;j++){
        float v=(float)j/11;
        float w=fan(g,bias+.23f-.17f*v);
        float3 root=mix(wrist,shoulder,.11f+.792f*v)+side*.086f;
        float3 n=unit(side+V(-.129+.22*v,-.29,0));
        float3 low=base+V(-1.03+.995*v,-.353+.091*v-.079*sin(PI*v),0)+side*(.436f+.151f*v);
        float3 high=base+(far?V(-1.553+1.53*v,1.189-1.06*v,-1.794+1.161*v):V(-2.04+1.842*v,-.202-.101*sin(PI*v),1.63-.951*v));
        float3 tip=mix(low,high,w)+V(-.08*hash(25+j),.058*(hash(99+j)-.5),0)+side*.023f*sin(10.5f*g.t+v*4.f)+.022f*Y*sin(13*g.t+v*5.2f);
        if(j==0)tip=mix(tip,last,.415f);
        float3 e=mix(root,tip,.361f)+side*.187f+.09f*Y;
        float3 f=mix(root,tip,.786f)+side*.137f;
        float3 color=mix(C(cdd5e0),C(fff8e9),.52f+.43f*hash(63+j));
        plume(p,FEATHER,color,root,e,f,tip,n,.114f+.043f*w,.029f,.119f,.159f*i,14,21);
        float3 r=mix(root,shoulder,.358f)+side*.126f;
        float3 d=curve(root,e,f,tip,.715f+.077f*hash(2+j))+.034f*side;
        plume(p,FEATHER,C(fff5e7),r,mix(r,d,.341f)+side*.131f+.112f*Y,mix(r,d,.76f)+side*.093f,d,n,.094f+.044f*w,.031f,.163f,.183f*i,12,18);
        float3 q=mix(r,d,.748f)+side*.127f;
        float3 s=mix(r,shoulder,.149f)+side*.073f;
        plume(p,FEATHER,C(fff9e9),s,mix(s,q,.33f)+side*.098f+.109f*Y,mix(s,q,.73f)+side*.061f+.04f*Y,q,n,.082f+.032f*w,.033f,.11f,.14f*i,12,14);
    }
    // Scapulars run over the elbow into the inner fan.
    for(int row=0;row<2;row++)for(int j=0;j<11;j++){
        float a=(j+.5f*row)/10.5f;
        float noise0=hash(9*j+211*row+60);
        float arch=sin(PI*a);
        float3 n=unit(.141f*X+side+.376f*Y);
        float3 start=mix(shoulder,wrist,.85f*a);
        float3 finish=mix(shoulder,wrist,.185f+.817f*a);
        float3 r=start+(.108f+.085f*arch+.022f*row)*Y+side*(.038f+.083f*arch);
        float3 d=finish+side*(.316f+.096f*arch-.124f*row)+V(-.181-.182*noise0,-.168+.146*row+.118*a+.093*(noise0-.5),0);
        float3 c1=mix(r,d,.397f)+.036f*Y+side*.146f;
        float3 c2=mix(r,d,.741f)+.033f*Y+side*.09f;
        plume(p,FEATHER,mix(C(f0e7d2),WHITE,.357f+.641f*noise0),r,c1,c2,d,n,.092f-.011f*row,.038f,-.137f,.167f*i,14,17);
    }
    // Long leading-edge plumes bend over the shoulder and elbow.
    for(int j=0;j<9;j++){
        float a=j*.125f,l=hash(731+j);
        float3 n=unit(side+Y*(.713f-.875f*a)+.221f*X);
        float3 r=mix(shoulder,wrist,.052f+.137f*a);
        float3 d=mix(shoulder,wrist,.711f+.163f*a+.087f*l);
        r+=side*(.065f+.114f*a+.089f*ext)+up*(.077f-.077f*a);
        d+=side*(.074f+.155f*a+.119f*ext)+up*(.157f-.351f*a);
        float3 c1=mix(r,d,.322f)+(.088f+.086f*ext)*side+(.157f-.137f*a)*up;
        float3 c2=mix(r,d,.731f)+(.116f+.065f*ext)*side+(.128f-.166f*a)*up;
        plume(p,FEATHER,mix(C(f1e8d4),WHITE,.491f+.434f*l),r,c1,c2,d,n,.076f+.019f*l,.033f,-.176f,.163f*i,16,23);
    }
}
inline void tail(Pen *p,Scene g,Pose b){
    for(int j=-6;j<=6;j++){
        float v=j/6.f;
        float3 a=b.B-.777f*X+.201f*v*Z;
        float3 d=b.B+V(-1.359+.289*v*v,.062+.144*g.ruffle+.049*sin(g.t*8.4+v),.337*v);
        plume(p,FEATHER,mix(C(c6cacc),WHITE,.465f+.532f*hash(32+j)),a,mix(a,d,.34f)+.127f*Y,mix(a,d,.75f)+.09f*Y,d,Y,.126f,.044f,-.06f,v*.55f,12,20);
    }
}
inline void ruff(Pen *p,Scene g,Pose b,int i){
    float3 side=i*b.S;
    // A few broken, swept-back tufts at the nape, not a continuous collar.
    for(int j=0;j<15;j++){
        float a=(j+.33f*hash(301+j))/15.f;
        float lift=hash(643+j);
        float3 n=unit(side+(.33f-.7f*a)*X);
        float3 r=b.H+V(-.193+.194*a,-.046-.133*a,0)+side*(.124f+.064f*a);
        float3 d=b.B+V(-.044+.692*a-.114*lift,.54-.11*a-.223*lift,0)+side*(.227f+.162f*sin(PI*a*.865f));
        d.x-=g.ruffle*.071f*sin(17*g.t+4*a);
        float3 c1=mix(r,d,.42f)+side*(.158f+.029f*a)-.064f*X;
        float3 c2=mix(r,d,.77f)+side*(.102f+.048f*lift)-.081f*X;
        plume(p,FEATHER,mix(C(f3e4cf),WHITE,.551f+.391f*lift),r,c1,c2,d,n,.049f,.021f,-.373f,.225f,14,18);
    }
    for(int j=0;j<13;j++){
        float u=(float)j/12,l=hash(115+j);
        float3 n=unit(side+.23f*Y);
        float3 r=b.H+V(-.077-.119*u,.164-.306*u,0)+side*(.223f+.05f*u);
        float3 d=b.H+V(-.385-.176*l-.088*g.ruffle,.143-.614*u+.114*l+.037*sin(g.t*14+l),0)+side*(.113f+.132f*u);
        plume(p,FEATHER,mix(C(f6ddbd),WHITE,.448f+.522f*l),r,mix(r,d,.32f)+side*.111f+.029f*Y,mix(r,d,.73f)+.09f*side+.027f*Y,d,n,.054f,.023f,-.316f,.191f,12,15);
    }
    for(int j=0;j<11;j++){
        float a=j*.1f;
        float3 n=unit(.967f*X+side*a-.158f*Y);
        float3 root=b.B+V(.865-.16*a,.349-.063*a,0)+.215f*a*side;
        float3 d=b.B+V(.875-.266*a,-.123-.218*hash(315+j),0)+.376f*a*side;
        plume(p,FEATHER,WHITE,root,mix(root,d,.4f)+.142f*n,mix(root,d,.744f)+.071f*n,d,n,.061f,.022f,-.345f,.166f,11,16);
    }
}
inline void pelican(Pen *p,Scene g){
    Pose b=performance(g);
    feet(p,g,b,-1);feet(p,g,b,1);
    oval(p,DOWN,WHITE,b.B,b.U*1.016f,b.W*.659f,b.R*.584f,1,.168f,64);
    float3 start=b.B+V(.397,-.035,0),c1=start+V(.402,.491,0),end=b.H-.072f*b.F+.001f*Y,c2=b.H+V(-.714,-.22,0);
    path(p,DOWN,WHITE,start,c1,c2,end,Z,(float4)(.465,.43,.238,.298),(float4)(.496,.396,.247,.311),48,38);
    oval(p,DOWN,WHITE,b.H,b.F*.434f,b.N*.38f,b.S*.369f,1,-.02f,60);
    tail(p,g,b);
    wing(p,g,b,-1);wing(p,g,b,1);
    ruff(p,g,b,-1);ruff(p,g,b,1);
    bill(p,g,b);
    for(int i=-1;i<=1;i+=2)eye(p,g,b,i);
    // Tousled crown swept in the direction of the slipstream.
    for(int i=0;i<13;i++){
        float r=hash(i+85),l=hash(i+30),u=((float)i-6.f)/6.f;
        float wiggle=.031f*sin(12.4f*g.t+4*r)+g.ruffle*(.082f*l+.046f*sin(29*g.t+u*5.f));
        float3 root=facePos(b,.06f-.214f*r,.281f-.088f*u*u,.171f*u);
        float3 tip=facePos(b,-.25f-.346f*l-.064f*g.gust,.238f-.17f*u*u+.108f*r+wiggle,.216f*u);
        plume(p,FEATHER,mix(C(f5d599),C(fff6df),r),root,root+.151f*b.N-.112f*b.F,
              tip+.204f*b.F-.13f*wiggle*b.N,tip,b.N+.3f*u*b.S,.058f+.016f*r,.043f,-.32f,-.27f*u,12,18);
    }
}
kernel void model(global Scene *out,global Surface *s,int w,int h,int f,int total,int smap){
    Scene g=lens(w,h,f,total,smap);
    Pen pen={s,0,0,0};
    bicycle(&pen,g);
    drivetrain(&pen,g);
    pelican(&pen,g);
    g.counts=(int4)(pen.ns,pen.nv,pen.nf,0);
    *out=g;
}
