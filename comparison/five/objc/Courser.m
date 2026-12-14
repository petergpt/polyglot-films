// Courser. A linear-light filament painter, articulated skeleton and track-space wake.
#import "Studio.h"

typedef struct {P a,b,c,d;} Curve;
typedef struct {P root, knuckle, knee, ankle, foot;float turn;} Limb;
typedef struct {float phase,x,y,turn;} Key;
typedef struct {float *v;int w,h;} Plane;
static Plane light[7];
static float S, T, tilt, stride, beat, nod, excite;
static P shift, spine, poll, skull;
static uint32_t stream;
static float (*pulse)(P);
finline float random1(void){return rnd(stream++);}
finline P point(float x,float y){return (rot((p(x,y)-p(935,395))*p(1+.019f*stride,1),spine)+shift);}
finline P head(float x,float y){return rot(p(x-1448,y-174),skull)+poll;}
finline Curve curve(P a,P b,P c,P d){return (Curve){a,b,c,d};}
#define trunk(x,y,a,b,c,d,e,f) curve(point(x,y),point(a,b),point(c,d),point(e,f))
#define facial(x,y,a,b,c,d,e,f) curve(head(x,y),head(a,b),head(c,d),head(e,f))
finline P on(Curve c,float v){return bez(c.a,c.b,c.c,c.d,v);}
finline Curve blend(Curve a,Curve b,float v){return curve(mix(a.a,b.a,v),mix(a.b,b.b,v),mix(a.c,b.c,v),mix(a.d,b.d,v));}
finline float dash(float t,float a,float b){
    float v=sat((t-a)/(b-a));
    return (b-a)*(v*v*v-.5f*v*v*v*v)+fmaxf(0,t-b);
}
finline float phaseAt(float t){return .27f+1.42f*t+.20f*dash(t,2.57,3.43);}
finline float road(float phase){return 1690*phase+339*dash(phase,3.89,5.26);}
finline float change(float phase){return ss(3.89,5.26,phase);}
finline float heat(P v){return 1;}
finline float radiance(P v){return 1+1.75*bell((v.x-1186+1440*(T-3)+.24*(v.y-285))/245.f)+.22*excite;}
finline void pen(P a,float amp){
    int x=(int)a.x,y=(int)a.y;
    Plane g=light[0]; if((unsigned)x>=(unsigned)(g.w-1)||(unsigned)y>=(unsigned)(g.h-1)) return;
    float u=a.x-x,v=a.y-y;
    float *cell=g.v+y*g.w+x;
    cell[0]+=amp*(1-u)*(1-v);cell[1]+=amp*u*(1-v);
    cell[g.w]+=amp*(1-u)*v;cell[g.w+1]+=amp*u*v;
}
finline void ray(P a,P b,float amp){
    P d=(b-a)*S; a=a*S-.5f;
    float distance=sqrtf(len2(d)+.00001f);
    int n=(int)ceilf(distance*1.04f);
    P step=d/n;
    float val=amp*S*distance/n;
    a+=step*.5f;
    for(int i=0;i<n;i++,a+=step)pen(a,val);
}
static void fiber(Curve c,float a,float fuzz,float wave){
    float phase=TAU*random1(),speed=.6f+random1();
    float freq=13+17*random1();
    int steps=(int)(.05f*(len(c.a-c.b)+len(c.b-c.c)+len(c.c-c.d)))+11;
    P last=c.a;
    for(int j=1;j<=steps;j++){
        float u=j/(float)steps;
        P at=on(c,u);
        if(fuzz){
            float envelope=4*u*(1-u);
            float curl=phase+u*freq;
            at+=fuzz*envelope*p(cosf(curl-T*1.38f),sinf(curl*.87f-T*2.f));
        }
        float flow=.75+.25*sinf(phase+u*8+T*speed*4);
        float intensity=a*flow*pulse(at);
        if(wave) intensity*=1+wave*sq(sq(sat(cosf(u*12+phase*.14-T*12))));
        ray(last,at,intensity);
        last=at;
    }
}
// Each pair of Beziers describes the range of motion of a bundle of filaments.
static void threads(Curve a,Curve b,int n,float gain,float turbulence){
    float ph=random1()*TAU;
    for(int i=0;i<n;i++){
        float q=(i+random1())/n;
        float wave=sin(q*19+ph);
        float intensity=gain*(.19f+1.51f*sq(sq(random1())))*(.7+.3*wave);
        Curve c=blend(a,b,q);
        float c1=turbulence*(random1()-.5);
        c.b+=dir(ph+i)*c1*3;c.c-=dir(ph+i*.43f)*c1*2;
        fiber(c,intensity,turbulence*(random1()-.15),.2);
    }
}
static void edge(Curve c,float g){fiber(c,g,.02f,.23);}
static void ellipse(P center,float x,float y,P orientation,float power){
    P last=center+orientation*x;
    for(int i=1;i<=44;i++){
        P u=dir(TAU*i/44);
        P a=center+rot(u*p(x,y),orientation);
        ray(last,a,power*(.85+.15*u.x));last=a;
    }
}
static void veil(P a,P b,P c,float leak){
    if(b.y<a.y){P t=a;a=b;b=t;}
    if(c.y<a.y){P t=a;a=c;c=t;}
    if(c.y<b.y){P t=b;b=c;c=t;}
    Plane g=light[0];
    int end=mini(g.h,(int)ceilf(c.y*S-.5f));
    for(int y=maxi(0,(int)ceilf(a.y*S-.5f));y<end;y++){
        float Y=(y+.5)/S;
        float x0=mix(a.x,c.x,(Y-a.y)/(c.y-a.y));
        float x1=Y<b.y?mix(a.x,b.x,(Y-a.y)/(b.y-a.y)):mix(b.x,c.x,(Y-b.y)/(c.y-b.y));
        int l=maxi(0,(int)ceilf(fminf(x0,x1)*S-.5f)),r=mini(g.w,(int)ceilf(fmaxf(x0,x1)*S-.5f));
        for(int x=l;x<r;x++)g.v[y*g.w+x]*=leak;
    }
}
static void occlude(Curve a,Curve b,float trans){
    P u=a.a,v=b.a;
    for(int i=1;i<=24;i++){
        P s=on(a,i/24.f),t=on(b,i/24.f);
        veil(u,v,s,trans);veil(s,v,t,trans);u=s;v=t;
    }
}

static P solve(P a,P b,float e,float f,float sign){
    P d=b-a;
    float m=len(d);
    float x=clip(.5f*(m*m+e*e-f*f)/m,0,m);
    float y=sqrtf(fmaxf(0,e*e-x*x))*ss(-11,15,e+f-m);
    return a+(x*d+sign*y*perp(d))/m;
}
static float spline(float a,float b,float c,float d,float u){
    return .5f*((2*b)+(-a+c)*u+(2*a-5*b+4*c-d)*u*u+(-a+3*b-3*c+d)*u*u*u);
}
static float phaseOffset[4]={0,.127f,.322f,.46f};
static float ground[4]={797,818,797,818};
static float touchdown(int i,float phase){
    static const float x[4]={853,937,1377,1480};
    return x[i]+(i>=2?41:22)*change(phase);
}
static Limb pose(int i){
    BOOL fore=i>=2;
    float alpha=fract(beat-phaseOffset[i]),contact=beat-alpha;
    float ext=change(contact);
    float origin=touchdown(i,contact);
    float G=ground[i],lift=ground[i]-818;
    float stance=fore?.197f:.192f;
    float after=origin-(road(contact+stance)-road(contact));
    float goal=touchdown(i,contact+1);
    float lag=(i&1)?35:-47;
    float reach=change(beat);
    Key rear[]={
        {0,origin,G,0},{stance,after,G,.15},
        {.285f,376+lag-64*reach,756+lift,.93},
        {.377f,292+lag-43*reach,632+lift,1.28},
        {.468f,361+lag-28*reach,617+lift,1.35},
        {.608f,569+lag,662+lift,1.22},
        {.762f,789+lag,687+lift,.65},
        {.897f,goal+39,G-85,.17},
        {.95f,goal+42,G-39,-.10},
        {1,goal,G,0},
        {1+stance,goal-stance*(1690+339*ext),G,.15}};
    Key front[]={
        {0,origin,G,0},{stance,after,G,.14},
        {.272f,948+lag-45*reach,726+lift,.97},
        {.365f,939+lag-30*reach,633+lift,1.69},
        {.496f,1078+lag,603+lift,1.88},
        {.588f,1230+lag,613+lift,1.63},
        {.713f,1437+lag+39*reach,624+lift,.63},
        {.827f,1563+lag+42*reach,613+lift,-.46},
        {.906f,goal+111,G-113,-.50},
        {.96f,goal+58,G-42,-.14},
        {1,goal,G,0},
        {1+stance,goal-stance*(1690+339*ext),G,.14}};
    Key *k=fore?front:rear;
    P foot;float q;
    if(alpha<stance){
        foot=p(origin-road(beat)+road(contact),G);
        q=.15f*ss(stance-.041,stance,alpha);
    }else{
        int j=1;
        while(alpha>k[j+1].phase)j++;
        float u=(alpha-k[j].phase)/(k[j+1].phase-k[j].phase);
#define knot(field) spline(k[j-1].field,k[j].field,k[j+1].field,k[j+2].field,u)
        float du=k[j+1].phase-k[j].phase;
        foot=p(knot(x),knot(y));q=knot(turn);
        float d0=(k[j+1].x-k[j-1].x)*du/(k[j+1].phase-k[j-1].phase);
        float d1=(k[j+2].x-k[j].x)*du/(k[j+2].phase-k[j].phase);
        if(j==1)d0=-(1690+339*change(contact+stance))*du;
        if(k[j+1].phase==1.f)d1=-(1690+339*change(contact+1))*du;
        foot.x=mix(k[j].x,k[j+1].x,u*u*(3-2*u))+u*sq(1-u)*d0-u*u*(1-u)*d1;
#undef knot
    }
    P ankle=foot-rot(p(23,69),dir(q));
    P root=fore?point(1232+(i&1?9:-13),397):point(692+(i&1?13:-9),355);
    P joint,knee;
    if(fore){
        float fold=ss(.226,.473,alpha)*(1-ss(.51,.765,alpha));
        root+=p(31,21)*bell((alpha-.813f)/.133f);
        float m=len(ankle-root);
        float arm=112;
        float distal=clip(281-149*fold,m-arm+1,m+arm-4);
        joint=solve(root,ankle,arm,distal,1);
        knee=solve(joint,ankle,155,129,-1);
    } else {
        float horizontal=.855*sinf((alpha-.524f)*TAU)+.05f;
        horizontal+=.37*bell((alpha-.165)/.134)+.46*bell((alpha-.586)/.119)+.19*bell((alpha-.978)/.11)+.19*bell((alpha+.022)/.11);
        float angle=asinf(clip(horizontal,-.86,.91));
        knee=ankle-p(sinf(angle),cosf(angle))*137;
        if(len(knee-root)>329)knee=mix(knee,root+unit(knee-root)*329,.72f);
        joint=solve(root,knee,150,183,-1);
    }
    return (Limb){root,joint,knee,ankle,foot,q};
}
static void tendon(P a,P b,float w,float v,float waist,float power,int count,float bow){
    P axis=unit(b-a),side=perp(axis);
    P c=mix(a,b,.33f),d=mix(a,b,.72f);
    Curve left=curve(a+side*w,c+side*(w*waist+bow),d+side*(v*waist+bow),b+side*v);
    Curve right=curve(a-side*w,c-side*(w*waist-bow),d-side*(v*waist-bow),b-side*v);
    occlude(left,right,.155f);
    threads(left,right,count,power*.51,.94);
    edge(left,.61*power);edge(right,.68*power);
    for(int i=0;i<3;i++){
        float t=i?.93:.07f;
        Curve f=blend(left,right,t);f.b+=side*3.2f*(i-1);f.c-=side*4.f*(i-1);
        fiber(f,power*(i?.49:.83),.51,.54);
    }
}
static void hoof(Limb l,float power){
    P f=l.foot,o=dir(l.turn);
#define H(x,y) (f+rot(p(x,y),o))
    Curve outer=curve(H(-27,-4),H(-26,-18),H(-29,-35),H(-17,-35));
    Curve inner=curve(H(25,-1),H(17,-11),H(12,-31),H(4,-35));
    threads(outer,inner,14,power*.83,.5);
    edge(outer,power*1.22);edge(inner,power*1.37);
    edge(curve(H(-17,-35),H(-10,-39),H(1,-39),H(4,-35)),power*1.4);
    for(int j=0;j<5;j++){
        float k=j*1.7;
        edge(curve(H(-27,-4-k),H(-15,-k),H(8,-k),H(25-k*.7,-1-k)),power*(j?.4:2.38));
    }
#undef H
}
// A continuous outer sheath crosses the hinge points. Individual strands wind
// about the limb, following a centripetal spline through its moving cross sections.
static void sheath(Limb l,BOOL fore,float power){
    P a=l.root,b=l.knuckle,c=l.knee,d=l.ankle,e=l.foot-rot(p(9,29),dir(l.turn));
    P axis=unit(c-b);
    P start=fore?point(1124,276):point(661,273);
    P line[9]={start,mix(a,start,.39f),a,b,mix(b,c,.48f),c,mix(c,d,.48f),d,e};
    float w[9]={22,fore?73:86,fore?76:99,fore?47:65,fore?31:36,20,11,16,13};
    P normal[9];
    for(int j=0;j<9;j++){
        P p0=j?unit(line[j]-line[j-1]):unit(line[1]-line[0]);
        P p1=j<8?unit(line[j+1]-line[j]):unit(line[8]-line[7]);
        normal[j]=perp(unit(p0+p1));
    }
    for(int i=0;i<44;i++){
        P q[9];
        float f=cosf(PI*(i+random1())/44);
        float w0=TAU*random1();
        for(int j=0;j<9;j++){
            float s=f*(.96+.03*random1())+.14*cosf(w0+j*1.12f);
            q[j]=line[j]+normal[j]*w[j]*s;
            if(j==1)q[j]+=p(-25*f,-28*f);
            if(j==3&&!fore)q[j]-=axis*20;
        }
        float gain=(.15f+.54f*sq(sq(random1())))*power;
        for(int j=0;j<8;j++){
            P d0=q[j+1]-q[j];
            float arm=len(d0)*.32f;
            P m0=j?unit(q[j+1]-q[j-1]):unit(d0);
            P m1=j<7?unit(q[j+2]-q[j]):unit(d0);
            Curve arc=curve(q[j],q[j]+m0*arm,q[j+1]-m1*arm,q[j+1]);
            float scale=j<4?.92f:.69f;
            fiber(arc,gain*scale,.31,.09f);
        }
    }
}

static void drawLimb(int i){
    Limb l=pose(i);
    BOOL fore=i>=2;
    float g=(i&1)?1.05f:.51f;
    P a=l.root,b=l.knuckle,c=l.knee,d=l.ankle,u=l.foot;
    P upper=unit(b-a),lower=unit(c-b);
    P next=u-rot(p(9,30),dir(l.turn));
    if(!(i&1))tendon(a-upper*13,b+upper*5,fore?52:74,fore?41:50,.91f,.38*g,fore?67:92,fore?-7:15);
    tendon(b-lower*27,c+lower,fore?38:41,fore?18:20,.96,.89*g,fore?36:41,fore?-6:4);
    P straight=unit(d-c);
    tendon(c-straight*3,d+straight*4,17,13,.64f,1.23f*g,18,-2);
    tendon(d-unit(next-d)*7,next,15,14,.59f,g,14,-2);
    ellipse(c,20,16,straight,.44*g);ellipse(d,17,14,straight,.53*g);
    for(int j=0;j<11;j++){
        float q=j/10.f-.5f;
        Curve t=curve(a+perp(upper)*q*117,b+perp(upper)*q*92,b+perp(lower)*q*70,c+perp(lower)*q*38);
        fiber(t,g*.51,.77,.72);
    }
    if(!fore){
        Curve rump=curve(point(569,324),point(545,408),mix(c,b,.73)+p(-76,-44),mix(c,b,.52)+p(-21,-17));
        Curve belly=curve(point(738,263),point(795,291),b+p(85,-36),b+p(29,23));
        Curve middle=curve(point(641,268),a+p(-64,-24),mix(a,b,.68)+p(-58,46),mix(b,c,.68));
        threads(rump,middle,55,.53*g,3.4);
        threads(middle,belly,61,.57*g,3.1);
        edge(rump,g*1.5);edge(belly,g*.62);
        for(int j=0;j<13;j++){
            float v=j/12.f;
            Curve cut=curve(point(617+j*6,274+21*v),point(671+j*5,324),b+p(-68+j*5,23),mix(c,b,.36));
            fiber(cut,.67*g,.52,.41);
        }
    } else {
        Curve shoulder=curve(point(1098,258),point(1023,320),b+p(-77,-26),b+p(-22,36));
        Curve brisket=curve(point(1197,276),point(1326,330),a+p(101,74),b+p(44,17));
        Curve middle=curve(point(1127,263),point(1128,315),a+p(16,-21),b);
        threads(shoulder,middle,54,.59*g,2.3);
        threads(middle,brisket,50,.77*g,2.9);
        edge(shoulder,.78*g);edge(brisket,1.39*g);
    }
    sheath(l,fore,g);
    hoof(l,g);
}

static void tail(){
    P dock=point(574,322);
    float lift=excite*67+42*stride;
    float swish=beat*TAU;
    for(int i=0;i<247;i++){
        float v=random1(),z=random1(),phase=TAU*random1();
        float longness=.52f+.47f*sqrtf(random1());
        float power=(.17+.95*sq(sq(random1())))*(.6+.4*cosf(phase));
        if(i%19==0)power*=3.6f;
        P last=dock+p(4*random1(),27*v-11);
        for(int j=1;j<=51;j++){
            float u=j/51.f;
            float q=u*longness;
            float fall=228*powf(q,1.42f)-lift*q;
            float sway=sin(5.13f*q-swish*.72f+v*2.3f);
            float splash=sin(14*q-T*9.6f+phase);
            P a=dock+p(-476*q+24*q*sway+q*8*splash,
                20*(v-.5f)-41*sinf(q*PI)+fall+q*(64*sway+147*(v-.5f)+57*(z-.5f)+21*splash));
            float hot=pulse(a)*(1+.66*bell((q-(T-3.33)*2.65)/.31));
            ray(last,a,hot*power*(1-.8*powf(u,4))*(.9+.23*sinf(14*u+phase)));
            last=a;
        }
    }
}
static void mane(){
    Curve crest=curve(point(991,278),point(1160,254),head(1291,130),head(1473,163));
    for(int i=0;i<289;i++){
        float u=random1(),layer=random1(),phase=TAU*random1();
        float amp=31+39*layer+21*excite;
        P source=on(crest,u)+p(0,random1()*28);
        float length=(76+199*sqrtf(random1()))*(.67+.45*sin(u*PI))*(1+.17*stride);
        float power=(.14+1.13*sq(sq(random1())))*(.55+.45*layer);
        if(i%17==0)power*=2.24;
        P last=source;
        for(int j=1;j<=31;j++){
            float q=j/31.f;
            float wave=sinf(TAU*beat*.72f+u*8-q*7.2f);
            P a=source+p(-length*powf(q,1.23f)+q*7*sinf(phase+q*13-T*5),
                -amp*sinf(q*2.6f)+(layer-.55f)*q*88+q*34*wave+q*14*sinf(q*8.4+phase-T*6));
            ray(last,a,power*pulse(a)*(1-.9*sq(sq(q))));
            last=a;
        }
    }
}
static void body(){
    Curve top=trunk(552,367,552,249,650,226,742,262);
    Curve bottom=trunk(552,367,527,502,645,454,742,467);
    Curve spine1=trunk(742,262,921,327,989,266,1115,251);
    Curve floor1=trunk(742,467,827,476,958,573,1115,523);
    Curve upper=curve(point(1115,251),point(1237,232),head(1315,139),head(1473,161));
    Curve lower=curve(point(1115,523),point(1336,555),point(1267,367),head(1451,264));
    occlude(top,bottom,.106f);occlude(spine1,floor1,.066f);occlude(upper,lower,.1f);
    threads(top,bottom,107,.58,2.6);
    edge(top,2.91);edge(bottom,.73);
    Curve mid=trunk(742,351,927,481,971,412,1115,299);
    Curve rib=trunk(742,428,901,460,998,535,1115,471);
    threads(spine1,mid,66,.66,4.9);
    threads(mid,rib,45,.43,5.7);
    threads(rib,floor1,61,.59,2.74);
    edge(spine1,2.44);edge(floor1,2.17);
    for(int i=0;i<35;i++){
        float t=i/34.f;
        Curve side=trunk(707-79*t,302+39*t,795+40*t,347-32*t,913+49*t,551-96*t,1129+26*t,484-125*t);
        fiber(side,.42+1.17*sq(sq(random1())),1.36,.66f);
    }
    for(int i=0;i<24;i++){
        float t=i/23.f;
        Curve sweep=trunk(595+7*t,315+87*t,759,136+175*t,787,524-137*t,1179,256+112*t);
        fiber(sweep,.37+1.2*sq(sq(random1())),1.78,.49f);
    }
    Curve high=curve(point(1069,324),point(1265,260),head(1284,171),head(1486,210));
    Curve low=curve(point(1098,465),point(1180,399),head(1326,254),head(1488,215));
    threads(upper,high,85,.72,3.1);
    threads(high,low,69,.59,3.75);
    threads(low,lower,88,.61,3.04);
    edge(upper,1.97);edge(lower,1.67);
    for(int i=0;i<29;i++){
        float v=i/29.f;
        Curve lowBelly=trunk(777+29*v,473-65*v,1005,548-39*v,1135,584-28*v,1238,450+4*v);
        fiber(lowBelly,.32+.32*random1(),1.42,.35);
    }
    Curve strand=curve(point(1197,479),point(1288,353),head(1311,233),head(1457,212));
    for(int j=0;j<9;j++)fiber(blend(strand,low,j/24.f),.77,1.11,.84);
}
static void ear(float v,float gain){
    P a=head(1435+v,171),tip=head(1449+v*2.02f,92+v*.37f);
    Curve side=curve(a,head(1420+v,133),tip+rot(p(-15,20),skull),tip);
    Curve inside=curve(head(1464+v,173),head(1493+v,144),tip+rot(p(5,16),skull),tip);
    threads(side,inside,13,gain*.77,.85);
    edge(side,gain*1.77);edge(inside,gain*2.4);
    edge(blend(side,inside,.44),gain*.77);
}
static void face(){
    ear(37,.82);
    Curve brow=facial(1408,166,1461,136,1523,168,1549,209);
    Curve jaw=facial(1408,166,1377,232,1415,318,1511,300);
    Curve nose=facial(1549,209,1570,244,1642,302,1657,322);
    Curve chin=facial(1511,300,1552,321,1561,363,1603,378);
    Curve end=facial(1657,322,1684,344,1655,386,1629,377);
    Curve lip=facial(1603,378,1614,386,1627,386,1629,377);
    occlude(brow,jaw,.044);occlude(nose,chin,.78);
    Curve ridge=facial(1408,166,1449,194,1489,197,1540,216);
    Curve cheek=facial(1408,166,1410,303,1475,292,1522,283);
    threads(brow,ridge,41,.73,1.45);threads(ridge,cheek,32,.52,1.74);threads(cheek,jaw,20,.88,.99);
    edge(brow,2.81);edge(jaw,2.31);edge(cheek,.97);
    Curve bone=facial(1536,231,1551,251,1604,284,1642,327);
    Curve stripe=facial(1529,277,1553,290,1593,353,1614,364);
    threads(nose,bone,30,.88,1.18);
    threads(bone,stripe,32,.47,.98);
    threads(stripe,chin,19,.91,1.13);
    for(int j=0;j<18;j++){
        float z=j/17.f;
        fiber(facial(1435+19*z,191+51*z,1539+8*z,232+31*z,1545+13*z,292+36*z,1615-4*z,319+47*z),.48+.21*random1(),1.6,.28);
    }
    edge(nose,2.26);edge(chin,1.39);
    threads(end,lip,38,.75,.79);
    edge(end,1.87);edge(lip,1.53);
    edge(facial(1578,340,1588,361,1636,377,1658,362),2.73);
    edge(facial(1573,342,1599,383,1637,385,1655,363),.95);
    for(int i=0;i<27;i++){
        float t=i/26.f;
        fiber(facial(1419+18*t,177+15*t,1376+39*t,275+23*t,1491+23*t,254+41*t,1578+21*t,297+44*t),.37+random1()*.62,.92,.55);
        fiber(facial(1452+18*t,174+46*t,1522,192+59*t,1578,268+36*t,1642-24*t,315+27*t),.24+random1()*.47,.88,.31);
    }
    Curve eyeTop=facial(1487,217,1500,198,1522,202,1528,218);
    Curve eyeBase=facial(1487,217,1499,236,1518,233,1528,218);
    occlude(eyeTop,eyeBase,.04);
    edge(eyeTop,2.36);edge(eyeBase,1.07);
    edge(facial(1477,214,1495,183,1525,193,1537,211),1.43);
    ellipse(head(1509,216),9,7,skull,2.82);
    ray(head(1506,214),head(1513,215),6.8);
    ray(head(1512,217),head(1512,221),4.33);
    Curve nares=facial(1612,329,1615,300,1656,333,1642,349);
    Curve rim=facial(1612,329,1616,337,1634,342,1642,349);
    occlude(nares,rim,.045f);edge(nares,2.17);edge(rim,.85);
    edge(facial(1604,330,1607,297,1657,316,1648,346),1.24);
    ear(0,1.13);
    for(int j=0;j<33;j++){
        float s=j/33.f;
        fiber(facial(1498,174,1505,149-23*s,1442,118-16*s,1346+59*s,161+12*sinf(11*s+T*6)),.39+random1()*.64,2.33,.41);
    }
}

static void sparks(){
    for(int i=0;i<4;i++){
        float elapsed=fract(beat-phaseOffset[i]);
        float start=beat-elapsed;
        float x=touchdown(i,start)-road(beat)+road(start),y=ground[i];
        for(int j=0;j<109;j++){
            uint32_t k=78201+i*2701+37*(int)(start+30)+173*j;
            float age=(elapsed-rnd(k)*.045f)/(1.42+.2f*change(beat));
            float speed=66+782*sq(rnd(k+2));
            float z=age*(speed-1880*age);
            if(age<0||z<0||x<-620)continue;
            float vx=-1127*rnd(k+4)+376*rnd(k+1);
            P tip=p(x+(rnd(k+7)-.5)*61+vx*age,y-z+82*age*(rnd(k+9)-.5));
            float g=(.9+3*sq(rnd(k+3)))*(1-ss(.65,1,age*1880/speed));
            ray(tip,tip-p(vx*.023f,(3760*age-speed)*.016f),g);
            pen(tip*S,g*1.7);
        }
        if(elapsed<.101f){
            for(int j=0;j<18;j++){
                float w=(1-elapsed/.101f);
                ray(p(x-5,y),p(x+(random1()-.5f)*87*w,y-24*random1()*w),1.75f*w);
            }
        }
    }
    for(int i=0;i<230;i++){
        float v=fract(T*.93f+rnd(i+4010));
        P a=p(880-1083*v,289+rnd(i+1088)*206+sin(6*v+i)*40);
        ray(a,a-p(10+17*rnd(i+303),-2),(.1+.91*sq(rnd(i+2202)))*v);
    }
}
static void halo(){
    for(int j=1;j<=6;j++){
        Plane a=light[j-1],b=light[j];
        for(int y=0;y<b.h;y++){
            int y1=mini(a.h-1,y*2+1);
            for(int x=0;x<b.w;x++){
                int k=y*2*a.w+x*2,l=y1*a.w+x*2;
                int d=2*x+1<a.w;
                b.v[y*b.w+x]=.25f*(a.v[k]+a.v[k+d]+a.v[l]+a.v[l+d]);
            }
        }
    }
}
finline float glow(int j,float x,float y){
    Plane a=light[j];
    x=clip(x*S/(1<<j)-.5f,0,a.w-1.001f);y=clip(y*S/(1<<j)-.5f,0,a.h-1.001f);
    if(a.w<2||a.h<2)return a.v[0];
    int i=(int)x,k=(int)y;
    x-=i;y-=k;
    float *q=a.v+i+k*a.w;
    float l=mix(q[0],q[1],x),m=mix(q[a.w],q[a.w+1],x);
    return mix(l,m,y);
}
finline C emission(float s,float h,float b){
    C x=s*rgb(2.12,.57,.171)+h*rgb(.79,.214,.059)+b*rgb(.38,.092,.042);
    return rgb(255,247,219)*(1-rgb(expf(-x.x),expf(-x.y),expf(-x.z)));
}
static float ripple[5][2048];
static float glints[2048];
static void landscape(Frame f){
    float roadX=road(beat);
    for(int x=0;x<2048;x++){
        float u=x+roadX*.021f;
        glints[x]=ss(.38,.69,noise(u*.23f,8))*noise(u*.146f,15);
        for(int i=0;i<5;i++){
            float q=x*(.00118+.00021*i)+roadX*(.000014+i*.000019);
            ripple[i][x]=544+51*i+94*noise(q,i*7+3)-123*noise(2*q,i*7+5)-37*noise(q*6,1+i)+13*noise(q*21,8*i)-6*noise(q*88,11*i);
        }
    }
    for(int y=0;y<f.h;y++){
        float Y=(y+.5)*f.sy;
        for(int x=0;x<f.w;x++){
            float X=(x+.5)*f.sx;
            float hot=glow(0,X,Y),local=glow(2,X,Y),broad=glow(4,X,Y)+1.36*glow(6,X,Y);
            C base;
            if(Y<753){
                float tint=bell((Y-551)/312);
                float billows=noise((X+roadX*.002)*.0023,Y*.012)-.5;
                billows+=.52*(noise((X+roadX*.003)*.007,Y*.047)-.5);
                float m=bell((X+roadX*.004-1290)/619);
                base=rgb(4,8,18)+rgb(29,57,74)*tint*(.64+.61*m+billows*.35);
                for(int j=0;j<5;j++){
                    float line=ripple[j][(int)X];
                    C hill=rgb(4,10,19)+rgb(24,42,48)*(.77-.15*j)+rgb(7,11,14)*ss(line,line+118,Y);
                    base=mix(base,hill,ss(line-1.5,line+1.5,Y));
                }
                float lamp=glints[(int)X];
                float station=bell((Y-704-8*noise(X*.024+roadX*.0005,3))/1.77f);
                base+=rgb(241,136,63)*lamp*lamp*station*ss(.45,.79,noise((X+roadX*.021)*.012,3));
                if(Y<411){
                    float star=rnd(x+3984u*y);
                    base+=rgb(94,139,159)*(sq(sq(sq(sq(star))))*.047+.58*ss(.99933,1,star));
                }
            }else{
                float v=(Y-753)/327;
                float groundX=X+roadX;
                float a=noise(groundX*.009,Y*.134+T*2);
                float k=noise(groundX*.021,Y*.63+T*.7);
                float wave=.67*a+.33*k;
                float amplitude=(.15+.85*ss(0,.52,v));
                float dx=amplitude*(31*(a-.5)+38*(k-.5));
                float dy=amplitude*(73*(a-.5)+36*(k-.5));
                float y0=810-1.73f*(Y-809)+dy;
                float shine=ss(.21,.89,wave);
                float line=expf(-v*8);
                base=rgb(4,11,19)+rgb(35,59,71)*(.45*line+shine*.28f);
                if(Y>=792){
                    float s=(.81-.27*v)*(.21+.86*ss(.24,.63,wave));
                    float e=glow(0,X+dx,y0),h=glow(2,X+dx,y0),b=glow(5,X+dx,y0);
                    base+=emission(e*.76f,h*1.24f,b*2)*s;
                    base+=rgb(201,91,37)*sq(shine)*glow(6,X+dx,661-40*v)*2;
                }
                if(Y<812)base+=rgb(47,56,65)*ss(.76,.9,k);
                base+=rgb(107,51,21)*bell((Y-811)/26)*glow(5,X,804)*(.25+wave);
            }
            float vign=1.02-.23*sq((X-975)/975)-.11*sq((Y-610)/540);
            C out=base*vign+emission(hot,local,broad)+(rnd(x+5419u*y)-.5f)*2.27;
            expose(f.pixels+3*(x+y*f.w),out);
        }
    }
}
static void setTime(float time){
    T=time;stream=17012;
    excite=bell((T-3.23)/.56f);
    beat=phaseAt(T);stride=change(beat);
    float psi=beat*TAU;
    tilt=.044*sinf(psi-.7f);
    spine=dir(tilt);
    shift=p(953+7*cosf(psi)-6*stride,390+24*cosf(psi-1.78)+7*cosf(2*psi-.5));
    poll=point(1448+17*stride,174)+p(7*sinf(psi+.32),13*sinf(psi+1.7));
    nod=.087*cosf(psi+.74)-.039f*stride;
    skull=dir(nod+tilt);
    pulse=radiance;
}
static void drawHorse(){
    tail();
    drawLimb(0);drawLimb(2);
    body();mane();
    drawLimb(1);drawLimb(3);
    face();sparks();
}
@implementation Picture
+ (void)paint:(Frame)f{
    S=1.f/f.sx;
    for(int i=0;i<7;i++){
        int w=(f.w+(1<<i)-1)>>i,h=(f.h+(1<<i)-1)>>i;
        light[i]=(Plane){calloc(w*h,sizeof(float)),w,h};
    }
    int size=f.w*f.h;
    float *integral=calloc(size,sizeof(float));
    // A short shutter adds continuity at the hooves without losing the strands.
    float shutter=.0073f;
    for(int j=-1;j<=1;j++){
        memset(light[0].v,0,size*sizeof(float));
        setTime(f.t+j*shutter);
        drawHorse();
        float exposure=j?.178f:.644f;
        for(int k=0;k<size;k++)integral[k]+=light[0].v[k]*exposure;
    }
    setTime(f.t);
    free(light[0].v);
    light[0].v=integral;
    halo();landscape(f);
    for(int i=0;i<7;i++)free(light[i].v);
}
@end
