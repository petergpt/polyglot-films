// The Rose Court. A dance for the ankle, the wrist and the lagging hem.
#import "Loom.h"

typedef struct {
    float t,angle,hip,thorax,gaze,speed,rise,flare,release,lift,echo,lean,tilt,step;
    C waist,neck,face;
} Dance;
static Dance d;
static float turns(float t){
    float u=sat((t-1.5f)/3);
    float q=.16f;
    float s=u<q?.5f*u*u/q:u>1-q?(1-q)-.5f*sq(1-u)/q:u-.5f*q;
    return 2*TAU*s/(1-q);
}
static void choreography(float t){
    d.t=t;
    d.angle=turns(t);
    d.speed=sat((turns(t+.005f)-turns(t-.005f))/.04985f);
    d.rise=ss(.01f,1.51f,t);
    d.release=ss(4.39f,5.86f,t);
    float k=fmaxf(0,t-4.53);
    d.echo=expf(-2.6f*k)*sinf(10.4f*k);
    d.flare=ss(1.49f,2.38f,t)*(1-ss(4.253f,5.69f,t));
    d.flare+=.088f*bell((t-2.37f)/.24f)-.038f*d.echo*ss(4.92,5.44,t);
    d.hip=d.angle-.138f*d.speed+.056f*d.echo;
    d.thorax=d.angle+.09f*d.speed+.058f*sinf(t*1.65f)*(1-d.speed);
    d.gaze=d.angle-.64f*sinf(d.angle)+.093f*sinf(3.1f*t)*(1-d.speed)-.10f*(1-d.rise);
    d.lift=ss(1.02f,1.84f,t)*(1-ss(4.44f,5.36f,t));
    d.step=16*d.lift-5*d.speed*cosf(d.angle*2)-7*d.echo;
    d.lean=.048f*cosf(2*t+.5f)+.064f*sinf(d.angle);
    d.tilt=-.084f*sinf(3.18f*t)+.047f*cosf(d.angle);
    C offset=spin(V(14+25*(1-d.lift),0,-6),d.hip);
    d.waist=V(0,431-d.step+3*cosf(4*t),0)+offset;
    d.neck=d.waist+V(155*d.lean,-171,7)+spin(V(0,0,4),d.thorax);
    d.face=d.neck+V(d.lean*26,-49,1)+spin(V(0,0,11),d.gaze);
}
finline C torso(float x,float y,float z){
    return d.waist+lean(spin(V(x,y,z),d.thorax),d.lean);
}
finline C pelvis(float x,float y,float z){
    return d.waist+spin(V(x,y,z),d.hip);
}
finline C skull(float x,float y,float z){
    return d.face+lean(spin(V(x,y,z),d.gaze),d.tilt);
}
static void leg(int side){
    C hip=pelvis(31*side,35,0);
    float lead=d.lift;
    C ball=V(0,FLOOR-5,0);
    float angle=d.hip-.27;
    float toeLift=lead*.88;
    if(side>0){
        float outward=.5+.5*cosf(d.angle*1.3f);
        C heel=V(122-47*lead,-lead*(43+41*outward),-33-54*lead);
        ball+=spin(heel,d.hip);
        angle=d.hip+.66f+.29*lead;
        toeLift=1.31*lead;
    }
    C axis=V(sinf(angle),0,cosf(angle));
    C ankle=ball-axis*(49*cosf(toeLift))+V(0,-30-24*sinf(toeLift),0);
    C knee=.535f*ankle+.465f*hip+spin(V(5*side,2,19+(side>0?lead*61:0)),d.hip);
    Knot limb[]={
        section(hip,27),section(mix(hip,knee,.37f),32),section(mix(hip,knee,.83f),21),
        section(knee,18),section(mix(knee,ankle,.17f),21),
        section(mix(knee,ankle,.35f),24),section(mix(knee,ankle,.66f),16),
        section(mix(knee,ankle,.93f),11.7f),section(ankle,11)
    };
    rope(limb,9,SKIN,(C).87,27);
    C heel=ankle-axis*8+V(0,13,-1);
    C toe=ball+axis*14;
    Knot shoes[]={
        section(heel-axis*5,1.2),section(heel,11),section(ankle,13),section(mix(ankle,ball,.31f),13),
        section(mix(ankle,ball,.71f),14),section(ball-V(0,5,0),11.5),section(toe-V(0,4,0),8),
        section(toe+axis*5,1)
    };
    rope(shoes,8,SATIN,(C).63,23);
    C sole=ball+V(0,4,0);
    filament(sole-axis*19,sole+axis*15,2,FLAT,hex(0x4c111b));
    armlet(knee,ankle,.92f,14,2.7);
    armlet(knee,ankle,.96f,13,2.2);
}
static void legs(){leg(-1);leg(1);}

// The angle of each radial seam depends on distance from the waistband.
// The tails of the folds continue to precess after the torso stops.
finline C cloth(float u,float a,float v,int tier){
    float flare=d.flare;
    float swing=.531f*d.speed+.39f*d.echo;
    float flow=.7f*flare+.37f*d.echo;
    float phase=a-.114f*u+flow*.091f*sinf(2*a)+.27f*d.angle;
    float rip1=sinf(9*phase+1.7f*u+.66f*sinf(4*a));
    float rip2=cosf(17*phase-1.63f*u+.42f*sinf(9*a+.4f*tier));
    float rip3=sinf(31*phase+.76f*u+1.28f*v+.7f*sinf(6*phase));
    float wave=.66f*rip1+.37f*rip2+.24f*rip3;
    float swirl=3*a+.78f*d.angle+2.1f*u+.63f*sinf(2*a);
    float slope=.411f+.838f*flare+.041f*sinf(1.75f*d.t+4*a+u*2);
    slope+=.041f*d.echo*sinf(5*phase+1.5f);
    float outside=4+13*v*v+7*wave*v*v+(7+20*u)*wave;
    outside*=ss(-.08,.236,u);
    float r=48+411*u*sinf(slope)+outside*cosf(slope);
    float y=1+356*u*cosf(slope)-outside*sinf(slope);
    y+=sq(u)*flare*(28*sinf(swirl)+12*cosf(5*a+2.9f*d.t)+14*sinf(2*a+1.3f*d.t));
    y+=v*v*(6+9*wave)+5*sq(u)*sinf(7*a+2*d.t);
    y+=14*sq(u)*d.echo;
    float phi=d.hip+a-(u*u+.23f*u)*swing+.052f*flow*sinf(4*a+u*4);
    y+=.091f*flare*cosf(phi)*r;
    float tilt=d.lean+.032f*flow;
    return d.waist+V(sinf(phi)*r+tilt*u*25,y,cosf(phi)*r*.982f);
}
static void skirt(){
    enum { count=462 };
    const float steps[]={0,.086,.18,.31,.48,.61,.72,.772,.798,.814,.868,.916,.956,.995,1};
    const int layers=sizeof(steps)/sizeof(*steps);
    C ring[15][count+1];
    Node old[count+1],fresh[count+1];
    for(int j=0;j<=29;j++){
        float u=j/29.f;
        for(int i=0;i<=count;i++){
            float a=TAU*i/count;
            C pt=cloth(u,a,0,0);
            pt.xz=d.waist.xz+(pt.xz-d.waist.xz)*(.84f+d.flare*.119f);
            pt.y+=(d.flare*16.3f-11.f)*ss(.03,.32,u);
            fresh[i]=node(pt,V(82,2,20)*(.74f+.21f*cosf(9*a)));
        }
        if(j)stitch(old,fresh,count);
        memcpy(old,fresh,sizeof(old));
    }
    for(int tier=0;tier<5;tier++){
        float low=tier==0?0:.194f*tier-.035f;
        float high=tier==4?1:.194f*(tier+1);
        for(int j=0;j<layers;j++)for(int i=0;i<=count;i++){
            float a=TAU*i/count,v=steps[j];
            float u=mix(low,high,v);
            ring[j][i]=cloth(u,a,v,tier);
        }
        for(int j=0;j<layers;j++){
            float v=steps[j];
            for(int i=0;i<=count;i++){
                float a=TAU*i/count;
                C q=ring[j][i];
                C tangent=ring[j][i==count?1:i+1]-ring[j][i==0?count-1:i-1];
                C radial=ring[mini(layers-1,j+1)][i]-ring[maxi(0,j-1)][i];
                C n=norm(cross(tangent,radial));
                float ambient=(tier==0?.77+.23*ss(0,.23,v):.47+.54*ss(.11,.42,v));
                float fleck=.903+.106*sinf(13*a+4*v+.83*tier);
                C color=silk(n,ambient*fleck);
                if(j==8||j>10){
                    color=gilt(n,(j==11?.62f:j==14?.77f:1.07f)*(.8+.2*ambient));
                }else if(j==9||j==7)color*=.63f;
                if(j==10&&i%7==0)color=gilt(n,1);
                fresh[i]=node(q,color);
            }
            if(j)stitch(old,fresh,count);
            memcpy(old,fresh,sizeof(old));
        }
    }
}
static void bodice(){
    int n=125;
    Node strips[2][n+1];
    float form[][3]={{-180,15,14},{-169,22,16},{-157,63,25},{-150,79,33},{-137,81,39},
        {-117,78,43},{-98,77,50},{-85,74,48},{-62,65,42},{-28,54,34},{-12,51,34},{2,51,36},{25,59,43},{48,66,52}};
    for(int j=0;j<14;j++){
        Node *row=strips[j&1];
        for(int i=0;i<=n;i++){
            float a=i*TAU/n;
            float y=form[j][0],w=form[j][1],b=form[j][2];
            float z=cosf(a),x=sinf(a);
            C q=torso(x*w,y,z*b);
            C normal=spin(norm(V(x,(j<4?-.86f:0),z)),d.thorax);
            row[i]=node(q,skin(normal,1));
        }
        if(j)stitch(strips[1-(j&1)],row,n);
    }
    Knot neck[]={section(d.neck+V(0,31,0),24),section(d.neck,16),section(d.neck+V(0,-16,0),17.3),section(d.face+V(0,23,0),16)};
    rope(neck,4,SKIN,(C).87,31);
    for(int j=0;j<=23;j++){
        float v=j/23.f;
        Node *row=strips[j&1];
        for(int i=0;i<=n;i++){
            float a=i*TAU/n,z=cosf(a),x=sinf(a);
            float top=-144+13*sq(z)+16*bell(x/.21f)*ss(0,.88,z);
            top+=23*ss(.33,-1,z);
            float y=mix(top,22.f,v);
            float w=53+29*ss(-7,-107,y)+6*ss(-8,21,y);
            float b=38+17*ss(-26,-90,y)+7*ss(-8,21,y);
            float fold=2.6*cosf(17*a+v*.76)*sin(PI*v);
            float chest=bell((y+106)/24)*ss(.04,.86,z);
            C q=torso(x*(w+fold),y,z*(b+fold+chest*6));
            C normal=lean(spin(norm(V(x+.104*cosf(18*a),-.17f,z+.082*sinf(18*a))),d.thorax),d.lean);
            C shade0=silk(normal,.90f+.08f*cosf(12*a+v*1.4));
            if(j==0||j==19||j==21)shade0=gilt(normal,1);
            else if(j==20)shade0=silk(normal,.48f);
            row[i]=node(q,shade0);
        }
        if(j)stitch(strips[1-(j&1)],row,n);
    }
    // The girdle follows the rib cage and seals the gathering at the top tier.
    for(int j=0;j<=5;j++){
        float width=54.5f+j*.61f;
        float height=-12+j*3.11f;
        Node *row=strips[j&1];
        for(int i=0;i<=n;i++){
            float a=TAU*i/n;
            float h=height+1.42f*cosf(a*7);
            C pt=torso(width*sinf(a),h,49*cosf(a));
            C normal=spin(V(sinf(a),-.17,cosf(a)),d.thorax);
            C gold=gilt(normal,.91f+.15f*sinf(17*a));
            row[i]=node(pt,(j==0||j==5)?gold:silk(normal,.55f));
        }
        if(j)stitch(strips[1-(j&1)],row,n);
    }
    for(int i=0;i<30;i++){
        float a=TAU*i/30;
        C at=torso(57*sinf(a),-4+1.47f*cosf(a*7),49*cosf(a));
        pearl(at,i%3==0?2.81f:1.43f,GOLD,1.14f);
    }
    C pin=torso(0,-4,49.6);
    pearl(pin,6.36,GOLD,1.13);pearl(pin+spin(V(0,0,4),d.thorax),4.27,SATIN,1.02);
    for(int j=-26;j<=26;j++){
        float a=j/26.f;
        C q=torso(51*a,-145-14*sq(a),34*sqrtf(1-.53f*a*a)+4);
        pearl(q,1.82,GOLD,1.1);
    }
    C charm=torso(0,-139,45);pearl(charm,5.8,GOLD,1.22);pearl(charm+spin(V(0,0,4),d.thorax),3.4,SATIN,1.3);
}

static void arms(int side){
    float t=d.t;
    float raise=ss(side==1?.04f:.20f,side==1?1.38f:1.51f,t);
    float out=side==1?ss(1.69f,2.24f,t)*(1-ss(2.67f,3.38f,t)):
        ss(2.68f,3.39f,t)*(1-ss(3.94f,4.49f,t));
    float opened=ss(4.48f,5.69f,t);
    float theta=mix(-1.017f+.24f*side,.927f+.073f*side,raise);
    float phi=mix(-1.24f-.31f*side,2.05f+.113f*side,raise);
    float rho=mix(-1.77f-.21f*side,2.66f-.057f*side,raise);
    theta=mix(theta,-.24f+.065*sinf(t*7),out);phi=mix(phi,.12f,out);rho=mix(rho,.54f,out);
    theta=mix(theta,-.318f+side*.105f,opened);
    phi=mix(phi,.18f+side*.076f,opened);rho=mix(rho,.38f+.124f*side,opened);
    rho+=.083f*sinf(t*8+side*2)+.14f*d.echo-.51f*bell((t-5.24f)/.269f);
    C shoulder=torso(68*side,-146,0);
    C e1=norm(V(side*cosf(theta),-sinf(theta),.049f+.097f*out));
    C e2=norm(V(side*cosf(phi),-sinf(phi),.067f+.18f*out+.13f*opened));
    C e3=norm(V(side*cosf(rho),-sinf(rho),.043f+.09f*out+.21f*opened));
    C elbow=shoulder+spin(e1*111,d.thorax);
    C wrist=elbow+spin(e2*98,d.thorax);
    C back=spin(V(0,0,1),d.thorax);
    C palmDir=spin(e3,d.thorax);
    C tip=wrist+palmDir*27;
    Knot joints[]={
        section(shoulder,17),section(mix(shoulder,elbow,.17f),18.5),section(mix(shoulder,elbow,.42f)+back*1.3f,18),
        section(mix(shoulder,elbow,.73f),14),section(mix(shoulder,elbow,.92f),12),
        section(elbow,11.4),section(mix(elbow,wrist,.17f),13.4),section(mix(elbow,wrist,.33f),13.1),
        section(mix(elbow,wrist,.66f),9.95),section(wrist,7.2),section(mix(wrist,tip,.45f),9.5f),section(tip,8.4)};
    rope(joints,12,SKIN,(C)1,28);
    ellipsoid(elbow,V(11.3f,11.3f,11.3f),0,SKIN,(C)1,18);
    C axis=norm(elbow-shoulder),up=norm(cross(axis,back)),right=norm(cross(axis,up));
    Node scallop[2][81];
    for(int j=0;j<=7;j++){
        float v=j/7.f;
        Node *row=scallop[j&1];
        for(int i=0;i<=80;i++){
            float a=TAU*i/80;
            C n=up*sinf(a)+right*cosf(a);
            float radius=16+11*v+3.9f*sinf(a*7)*v;
            C at=shoulder+axis*(-10+34*v+v*6.2f*cosf(7*a))+n*radius;
            row[i]=node(at,j==7?gilt(n,1):silk(n,.74f+.29f*v));
        }
        if(j)stitch(scallop[1-(j&1)],row,80);
    }
    armlet(elbow,wrist,.91f,9.38f,1.94f);armlet(elbow,wrist,.86f,10.12f,1.78f);
    armlet(elbow,wrist,.78f,10.99f,2.21f);
    armlet(shoulder,elbow,.315f,19.2f,1.53f);
    armlet(shoulder,elbow,.354f,18.84f,1.07f);
    float open=.12+.19*out+.88*ss(4.84f,5.78f,t);
    C edge=norm(cross(palmDir,back))*side;
    C face=norm(cross(edge,palmDir));
    for(int i=0;i<4;i++){
        float q=i-1.5f;
        float spread=q*(.049f+.261f*open);
        float length=27.6f-sq(q)*1.54f-i*1.21f;
        C root=tip+edge*(4.27f*q);
        C dir0=norm(palmDir+spread*edge-face*.037f);
        C j0=root+dir0*(length*.48f);
        C dir1=norm(dir0-.38f*(1-open)*edge-face*(.22f-.21f*open));
        C j1=j0+dir1*(length*.34f);
        C nail=j1+norm(dir1-edge*(1-open)*.49f)*length*.18f;
        Knot finger[]={section(root-palmDir*3,2.62f),section(root,2.39f),section(j0,2.27f),section(j1,1.92f),section(nail,1.45f),section(nail+dir1,.55f)};
        rope(finger,6,SKIN,(C)1,8);
        pearl(nail,1.28,SATIN,.82f);
    }
    C thumbRoot=mix(wrist,tip,.39f);
    C thumb1=thumbRoot+palmDir*11-edge*12+face*4;
    Knot thumb[]={section(thumbRoot,4.3f),section(thumb1,3.4f),section(thumb1+palmDir*12-edge*(open*4),2.46f)};
    rope(thumb,3,SKIN,(C)1,9);
}
finline float widthAt(float y){
    return 39.4f*sqrtf(fmaxf(0,1-sq(y/50.6f)))*(1-.116*ss(8,41,y));
}
finline float shapeAt(float x,float y){
    float z=38*sqrtf(fmaxf(0,1-sq(y/50.6f)-sq(x/(39.4f*(1-.116*ss(8,41,y))))));
    z+=7.3f*ss(9,47,y);
    z+=8.6f*bell(x/4.8f)*bell((y-7)/13.f);
    z+=4.3f*bell(x/5.7f)*bell((y-13)/4.8f);
    z+=3.6f*bell(x/11.f)*bell((y-24)/6.2f);
    z-=2.74f*bell((fabsf(x)-15)/9)*bell((y+2)/5.9f);
    z+=1.4f*bell((fabsf(x)-18)/11)*bell((y-11)/9.f);
    return z;
}
finline C front(float x,float y,float extra){
    return skull(x,y,shapeAt(x,y)+extra);
}
static void features(int sign,float open){
    Node upper[30],lower[30],top[30],bottom[30];
    float s=sign;
    for(int i=0;i<=24;i++){
        float v=i/24.f;
        float x=(6+21*v)*s;
        float y=-.77f-v*2.24f;
        float arc=sinf(PI*v);
        float lid=y+arc*(1.85f-5.44f*open);
        float low=y+arc*(1.92f+.25f*open);
        C eye=V(246,210,166);
        if(fabsf(16-fabsf(x))<3.81f)eye=V(60,26,22);
        if(fabsf(16-fabsf(x))<1.95f)eye=V(15,7,15);
        upper[i]=node(front(x,lid,.77),eye);lower[i]=node(front(x,low,.75),eye);
        top[i]=node(front(x,lid-.82f-1.56f*v,1.38),V(41,14,22));
        bottom[i]=node(front(x,lid+.51f,1.46),V(20,8,13));
    }
    if(open>.031f)stitch(upper,lower,24);
    stitch(top,bottom,24);
    for(int i=0;i<=24;i++){
        float v=i/24.f;
        float x=(5+24*v)*s;
        float y=-11.6f-4.17f*sinf(PI*v*.94f)+v*.73f;
        float w=.47f+2.91f*powf(sinf(v*PI),.52f)*(1.19f-.91f*v);
        upper[i]=node(front(x,y-w*.5,.87),V(48,19,17));
        lower[i]=node(front(x,y+w*.63,.81),V(71,28,22));
    }
    stitch(upper,lower,24);
    for(int j=0;j<4;j++){
        float x=sign*(23.6f+j*.87f),y=-3.5f-j*.21f;
        filament(front(x,y,1.48),front(x+3*s,y-2-j*.42,1.43),.62f,FLAT,V(33,12,20));
    }
    if(open>.46f)pearl(front(17*s,-3.57,1.9f),.81,FLAT,247);
    filament(front(2.6*s,15.2,.14),front(5.9*s,14.7,.34),.81f,FLAT,V(101,34,32));
}
static void expression(){
    int n=97;
    Node surface[2][n+1];
    for(int j=0;j<=65;j++){
        float phi=PI*(j/65.f-.5f);
        float y=50.5f*sinf(phi);
        float w=widthAt(y);
        Node *s=surface[j&1];
        for(int i=0;i<=n;i++){
            float a=i*TAU/n;
            float x=sinf(a)*w;
            float z=shapeAt(x,y);
            C normal=norm(V(shapeAt(x-.55,y)-shapeAt(x+.55,y),shapeAt(x,y-.55)-shapeAt(x,y+.55),1.1));
            if(cosf(a)<0){
                z=-.97f*w*sqrtf(fmaxf(.001f,1-sq(sinf(a))));
                normal=V(sinf(a),sinf(phi),cosf(a));
            }
            C N=lean(spin(normal,d.gaze),d.tilt);
            C c=skin(N,1.035f);
            c=mix(c,V(194,56,51),.34f*bell((fabsf(x)-22)/9.6f)*bell((y-11)/8.4f));
            c=mix(c,V(106,29,40),.45f*bell((fabsf(x)-16)/11)*bell((y+5)/4.8f));
            c*=1-.22f*ss(29,44,y);
            s[i]=node(skull(x,y,z),c);
        }
        if(j)stitch(surface[1-(j&1)],s,n);
    }
    float open=1-ss(.84,1.73,d.t)+ss(4.57,5.19,d.t);
    open*=1-.94f*bell((d.t-.44f)/.065f);
    features(-1,open);features(1,open);
    Node u[41],l[41],k[41];
    for(int i=0;i<=40;i++){
        float f=i/20.f-1,x=f*11.3f;
        float y=24-2.19*sq(f)-.81*d.release;
        float a=1-sq(f);
        u[i]=node(front(x,y-a*(1.78f+1.68f*bell((fabsf(f)-.26f)/.27f)),1.32),V(166,15,31));
        k[i]=node(front(x,y,1.56f),V(88,5,22));
        l[i]=node(front(x,y+a*4.09f,1.27),V(232,47,50));
    }
    stitch(u,k,40);stitch(k,l,40);
    filament(front(-3,25,1.58),front(2,25,1.75),.48,FLAT,V(246,127,104));
    for(int side=-1;side<=1;side+=2){
        C ear=skull(side*36,5,-2);
        ellipsoid(ear,V(5.9f,10.3f,7.2f),d.gaze,SKIN,(C).93f,16);
        C root=skull(side*38,13,2);
        pearl(root,4.1,GOLD,1.09);
        C prev=root;
        float swing=.21f*d.speed*cosf(d.angle)+.064f*sinf(d.t*7);
        for(int i=1;i<=19;i++){
            float a=TAU*i/19.f;
            C pos=root+spin(lean(V(6*sinf(a),10*(1-cosf(a)),2*(1-cosf(a))),swing),d.gaze+.49*side);
            filament(prev,pos,1.28,GOLD,(C)1.12);prev=pos;
            if(i==10)pearl(pos+V(0,2,0),2.63,GOLD,1.19);
        }
    }
    for(int j=0;j<=22;j++){
        float v=j/22.f;
        Node *s=surface[j&1];
        for(int i=0;i<=n;i++){
            float a=i*TAU/n;
            float end=-.56f*powf(fmaxf(0,cosf(a)),.61f)+.23f+.5f*fmaxf(0,-cosf(a));
            end-=.091f*sinf(3*a)*ss(.08,.83,cosf(a));
            float b=mix(-PI*.5f,end,v);
            C n0=V(sinf(a)*cosf(b),sinf(b),cosf(a)*cosf(b));
            C loc=n0*V(42,55,45)+V(0,-2,-4);
            C normal=lean(spin(n0,d.gaze),d.tilt);
            float strand=.76f+.32f*sq(sinf(a*44+1.2f*v))+.12f*cosf(21*a+.7*v);
            s[i]=node(skull(loc.x,loc.y,loc.z),hair(normal,strand));
        }
        if(j)stitch(surface[1-(j&1)],s,n);
    }
    ellipsoid(skull(-14,-22,-45),V(31,29,27),d.gaze,HAIR,(C).81f,40);
    for(int i=0;i<19;i++){
        float a=TAU*i/19;
        pearl(skull(-14+23*sinf(a),-22+23*cosf(a),-59),2.42,GOLD,.99f);
    }
    C rose=skull(-34,-30,-16);
    for(int j=0;j<2;j++)for(int k0=0;k0<8;k0++){
        float a=TAU*k0/8+j*.22f;
        float rad=10-j*6;
        C offset=spin(V(rad*sinf(a),rad*cosf(a),rad*sinf(a)*.71f+j*4),d.gaze);
        ellipsoid(rose+offset,V(6.6,7.2,6.3),d.gaze,SATIN,(C)(1.17f-.21f*j),12);
    }
    pearl(rose+spin(V(-7,-4,6),d.gaze),3.31,GOLD,1.2);
}

static void performer(){
    legs();arms(-1);arms(1);bodice();skirt();expression();
}

// The same masonry seen directly and across the shallow reflecting sheet.
static Painting masonry,reflections;
static float inverted;
finline P wallpoint(C q){
    q.y=FLOOR+(q.y-FLOOR)*inverted;
    return project(q);
}
finline C bay(C centre,C axis,float x,float y){
    return centre+axis*x+V(0,y,0);
}
finline P stone(C o,C axis,float r,float spring,float a){
    return wallpoint(bay(o,axis,r*cosf(a),spring-r*sinf(a)));
}
static void archivolt(C o,C axis,float r,float spring,BOOL sunlit){
    float w=r+(r>500?92:72);
    int ivory=sunlit?0xf4d599:0xd19e77,red=sunlit?0xb75a37:0x8f3e30;
    int dark=sunlit?0x814732:0x56262a;
    P bottom=wallpoint(o+V(0,spring,0)),top=wallpoint(o+V(0,spring-w,0));
    start(wallpoint(bay(o,axis,-w-44,-667)));
    add(wallpoint(bay(o,axis,w+44,-667)));
    add(wallpoint(bay(o,axis,w+44,spring+7)));
    for(int i=0;i<=64;i++)add(stone(o,axis,r,spring,i*PI/64));
    add(wallpoint(bay(o,axis,-w-44,spring+7)));join();
    shade(top,bottom,sunlit?0xe8bd86:0xb67a5a,sunlit?0xa6613d:0x60343a);
    int bands=r>500?29:21;
    for(int i=0;i<bands;i++){
        float a=PI*i/bands,b=PI*(i+1)/bands;
        start(stone(o,axis,r-1,spring,a));
        for(int j=0;j<=6;j++)add(stone(o,axis,w,spring,mix(a,b,j/6.f)));
        for(int j=6;j>=0;j--)add(stone(o,axis,r-1,spring,mix(a,b,j/6.f)));
        join();
        P c=stone(o,axis,r,spring,.5*(a+b)),d0=stone(o,axis,w,spring,.5*(a+b));
        shadeC(c,d0,hex(i%2?red:ivory)*(.86f+.12f*rnd(i)),hex(i%2?red:ivory));
        trace(c,d0,hex(i%2?ivory:red),.67,.29);
    }
    float s=DIST/(DIST-o.z);
    int palette[]={dark,ivory,dark,ivory,red,ivory};
    float radius[]={r-5,r,r+7,w,w+8,w+14};
    float widths[]={11,5,2,7,4.3,2.1};
    for(int j=0;j<6;j++){
        start(stone(o,axis,radius[j],spring,0));
        for(int i=1;i<=88;i++)add(stone(o,axis,radius[j],spring,PI*i/88));
        line(palette[j],widths[j]*s);
    }
    for(int sign=-1;sign<=1;sign+=2){
        P q=wallpoint(bay(o,axis,sign*w*.859,spring-w*.747));
        float v=25*s;
        circle(q,v);fill(dark);circle(q,v*.83);fill(ivory);
        for(int i=0;i<8;i++){
            P at=q+dir(i*TAU/8)*v*.48;
            circle(at,v*.21);fill(red);
        }
        spot(q,v*.21,dark);
    }
}
static void column(float x,float z,BOOL lit){
    P base=wallpoint(V(x,FLOOR,z));
    float sc=DIST/(DIST-z);
    cairo_save(g);cairo_translate(g,base.x,base.y);cairo_scale(g,sc,inverted*sc);
    int dark=lit?0x784532:0x513136,mid=lit?0xcf8f5a:0x865140,bone=lit?0xffe4ab:0xd3996a;
    int aqua=lit?0x17696b:0x205055;
    rect(-32,-366,64,301);blend3(p(-32,-214),p(31,-214),dark,bone,mid,.69);
    for(int i=0;i<6;i++){
        float x0=-24+10*i;
        trace(p(x0,-345),p(x0,-83),hex(i%2?dark:bone),1.1,.37);
    }
    for(int i=0;i<5;i++){
        float w=33+6*i;
        rect(-w,-352-i*11,2*w,13);
        blend3(p(-w,-340),p(w,-340),dark,bone,mid,.68);
        box(-w,-343-i*11,2*w,2,dark);
    }
    for(int i=0;i<7;i++){
        float x0=-44+i*14.5;
        start(p(x0,-353));bend(p(x0-19,-388),p(x0-3,-367),p(x0,-398));
        bend(p(x0+4,-373),p(x0+17,-388),p(x0,-353));fill(i>3?bone:mid);
    }
    rect(-65,-436,130,31);blend3(p(-65,-412),p(62,-412),dark,bone,mid,.66);
    box(-59,-412,118,6,dark);box(-67,-439,134,6,bone);
    for(int i=0;i<8;i++){
        float u=-52+15*i;
        corners(p(u,-431),p(u+7,-423),p(u,-415),p(u-7,-423));fill(aqua);
        spot(p(u,-423),2,bone);
    }
    for(int i=0;i<3;i++){
        int extent=36+i*6;
        rect(-extent,-92+8*i,2*extent,8);
        blend3(p(-extent,-82),p(extent,-83),dark,bone,mid,.75);
    }
    rect(-52,-68,104,53);blend3(p(-52,-32),p(54,-32),0x0b323e,aqua,0x15535b,.76);
    for(int i=-2;i<=2;i++){
        P c=p(i*20,-43);
        for(int l=0;l<4;l++){
            P u=dir(l*PI*.5);
            P v=perp(u);
            corners(c+u*9,c+v*4,c-u*9,c-v*4);wash(bone,.46);
        }
        spot(c,3.1,0xb85c3a);
    }
    box(-55,-21,110,9,dark);box(-59,-14,118,10,mid);
    box(-64,-8,128,9,dark);box(-61,-13,122,3,bone);
    cairo_restore(g);
}
static void bush(P p0,float r,uint32_t seed,int n,BOOL flower){
    for(int i=0;i<n;i++){
        uint32_t k=seed+i*113;
        P v=dir(TAU*rnd(k))*sqrtf(rnd(k+1));
        P at=p0+v*p(r,r*.66*inverted);
        float s=r*(.039f+.071f*rnd(k+2));
        float u=(v.x-v.y)*.26+.62*rnd(k+5);
        C c=mix(V(20,51,43),V(137,157,78),sat(.14f+u));
        if(flower&&rnd(k+6)>.59f){
            c=mix(V(125,16,44),V(241,90,92),sat(.3f+u));
            s*=.83;
        }
        oval(at,s,s*.71);fillC(c,.96);
        oval(at+p(s*.34,-s*.27*inverted),s*.56,s*.33);fillC(c*1.32f,.69);
    }
}
static void pot(float x,float z,float scale,uint32_t seed){
    P foot=wallpoint(V(x,FLOOR,z));
    float s=scale*DIST/(DIST-z);
    cairo_save(g);cairo_translate(g,foot.x,foot.y);cairo_scale(g,s,s*inverted);
    start(p(-36,-6));bend(p(-76,-33),p(-66,-87),p(-55,-101));add(p(55,-101));
    bend(p(75,-71),p(63,-22),p(34,-6));join();
    blend3(p(-66,-50),p(61,-95),0x67292b,0xd87536,0xe2a258,.72);
    for(int j=0;j<3;j++)box(-50-j*3,-17-j*32,100+j*6,4,0x904239);
    box(-41,-9,82,8,0x753137);
    rect(-68,-106,136,14);shade(p(-68,0),p(68,0),0x874030,0xf0a457);
    for(int i=0;i<24;i++){
        start(p(0,-102));bend(p(0,-165),p(-74+7*i,-114),p(-102+9*i,-189-94*rnd(seed+i)));
        rim(0x3a5232,3,.96);
    }
    cairo_restore(g);
    bush(foot+p(-21,-177*inverted)*s,90*s,seed,377,YES);
    bush(foot+p(45,-158*inverted)*s,62*s,seed+119,167,YES);
    bush(foot+p(29,-237*inverted)*s,54*s,seed+153,153,YES);
}
static void courtView(){
    cairo_save(g);
    if(inverted<0){cairo_translate(g,0,857);cairo_scale(g,1,-1);}
    rect(-1,-442,1924,1533);shade(p(0,14),p(0,449),0xa9ccce,0xffdda1);
    for(int j=0;j<3;j++){
        int y=218+j*59;
        start(p(0,641));add(p(0,y));
        for(int i=0;i<=128;i++){
            float x=i*15;
            add(p(x,y-98*noise(x*.004,21+j)+24*noise(x*.022,18+j)));
        }
        add(p(1920,603));join();wash(j==0?0xcb9678:j==1?0x899969:0x526b54,.42);
    }
    for(int i=0;i<39;i++){
        float x=i*52;
        float y=341-106*rnd(712+i);
        rect(x,y,62,428-y);
        shade(p(x,y),p(x,y+95),i%2?0xffdfaa:0xd2a172,0x9a604d);
        for(int k=0;k<3;k++){
            rect(x+8+k*17,y+13,7,18);wash(0x6e4839,.75);
        }
        start(p(x-7,y));add(p(x+33,y-17));add(p(x+67,y));fill(0xad5c43);
    }
    for(int i=0;i<21;i++){
        float x=rnd(144+i)*1920;
        float h=56+116*rnd(97+i);
        start(p(x-20,426));bend(p(x-28,397),p(x-11,385-h),p(x,381-h));
        bend(p(x+13,408-h),p(x+23,382),p(x+18,426));join();fill(0x4d6344);
    }
    for(int i=0;i<26;i++)bush(p(71*i+39,399-28*rnd(i)),74,rnd(i)*7139,112,NO);
    box(0,408,1920,18,0xc67e4d);box(0,407,1920,6,0xfdd79e);
    rect(0,0,1920,433);wash(0xfad3a0,.44);
    gloss(p(1102,79),462,0xffe5b6,.66);
    cairo_restore(g);
    if(inverted>0){
        cairo_save(g);cairo_set_operator(g,CAIRO_OPERATOR_CLEAR);
        rect(-1,427,1923,750);fill(0x040302);cairo_restore(g);
    }
}
static void lantern(P a,float s){
    cairo_save(g);cairo_translate(g,a.x,a.y);cairo_scale(g,s,s*inverted);
    segment(p(0,-104),p(0,-1),0x61452e,2.3);
    start(p(0,-7));add(p(17,14));add(p(14,48));add(p(0,62));add(p(-14,48));add(p(-17,14));join();
    blend3(p(-16,17),p(16,17),0x4c2f28,0xd98234,0x996135,.61);
    for(int i=-1;i<=1;i++)box(i*8-2,13,4,34,0x592f27);
    segment(p(-16,46),p(16,46),0x533129,3.5);
    segment(p(-18,12),p(18,12),0xe19d48,3);
    spot(p(0,62),4,0x7a4128);
    cairo_restore(g);
}
static void walls(Painting surface,float orientation){
    inverted=orientation;
    begin(surface);courtView();
    for(int j=-2;j<=2;j++){
        C o=V(1370*j,0,-4900);
        archivolt(o,V(1,0,0),589,367,YES);
        column(1370*j+685,-4900,YES);column(1370*j-685,-4900,YES);
    }
    for(int side=-1;side<=1;side+=2){
        C faro=V(1780*side,0,0);
        for(int j=4;j>=0;j--){
            float z=-1010*j-361;
            C c=faro+V(0,0,z);
            C axis=V(0,0,-1);
            corners(wallpoint(bay(c,axis,-511,-451)),wallpoint(bay(c,axis,511,-451)),
                    wallpoint(bay(c,axis,511,FLOOR)),wallpoint(bay(c,axis,-511,FLOOR)));
            shade(wallpoint(c+V(0,47,0)),wallpoint(c+V(0,728,0)),0x704333,0x354b46);
            start(wallpoint(bay(c,axis,317,FLOOR)));
            for(int a=0;a<=32;a++)add(stone(c,axis,317,421,a*PI/32));
            add(wallpoint(bay(c,axis,-317,FLOOR)));join();
            repeatPath(hex(0x253734),1);line(0x996740,8.3);
            for(int k=-4;k<=4;k++){
                P u=wallpoint(bay(c,axis,67*k,FLOOR));
                P v=wallpoint(bay(c,axis,67*k,163.f+9*k*k));
                trace(u,v,hex(0xb08047),1.6f,.44f);
            }
            float r=DIST/(DIST-z);
            bush(wallpoint(c+V(0,716,0)),135*r,157+j,198,NO);
            bush(wallpoint(c+V(0,584,0)),92*r,263+j,144,YES);
        }
        BOOL lit=side<0;
        {
            float x=side*794;
            for(int i=5;i>=0;i--){
                float z=258-i*861;
                C o=V(x,0,z-430);
                archivolt(o,V(0,0,-1),367,408,lit);
                P c=wallpoint(o+V(0,144,0));
                if(i%2==0)lantern(c,DIST/(DIST-z-430));
                column(x,z,lit);column(x,z-861,lit);
                if(i%2==0)pot(x*.811f,z-209,.78f+i*.021f,154+side*18+i*101);
            }
        }
        for(int j=0;j<15;j++){
            float u=j/14.f;
            float x=side<0?u*519:1920-u*519;
            P q=p(x,orientation>0?30-71*u+36*sinf(u*7):1476-136*u);
            bush(q,109-28*u,j*311+side*5,234,YES);
        }
    }
    end(surface);
}

static void petals(){
    float t=d.t;
    enum {count=173};
    for(int i=0;i<count;i++){
        uint32_t k=i*571+8;
        float start=1.27f+1.37f*rnd(k);
        float duration=2.06f+1.67f*rnd(k+1);
        duration=fminf(duration,6.12f-start);
        if(i<19)start=8.5;
        float age=sat((t-start)/duration);
        float flight=sinf(PI*age);
        float progress=age*age*(3-2*age);
        float turn=TAU*rnd(k+2)+progress*(6.3f+4.54f*rnd(k+3));
        float radius=231+294*rnd(k+4)+(148+188*rnd(k+14))*progress;
        float amplitude=368+382*rnd(k+5);
        // Choose each petal's flight path once. Keep the high spirals behind
        // the face and let nearer petals cross at shoulder height.
        if(amplitude>555){
            for(int test=1;test<28;test++){
                float u=test/28.f;
                float phi=TAU*rnd(k+2)+(6.3f+4.54f*rnd(k+3))*u*u*(3-2*u);
                if(cosf(phi)>.93f && amplitude*powf(sinf(PI*u),1.36f)>527){
                    amplitude=403+122*rnd(k+23);break;
                }
            }
        }
        if(i<8)radius=607+230*rnd(k+6);
        C centre=V(radius*sinf(turn),FLOOR-1.5f,cosf(turn)*radius*.89f);
        centre.y-=amplitude*powf(fmaxf(0,flight),1.36f);
        centre.x+=19*flight*sinf(age*TAU*3+1.76*i);
        centre.y+=21*flight*cosf(age*TAU*2+1.76*i);
        float a=TAU*rnd(k+10)+age*17;
        float roll=flight*(.77f*TAU*rnd(k+19)+age*14+cosf(age*TAU*4));
        float s=7.11f+11.7f*rnd(k+8);
        C along=spin(V(cosf(roll),sinf(roll),0),turn+a);
        C across=spin(V(0,0,1),turn+a);
        C normal=norm(cross(along,across));
        float red=.86+.53*rnd(k+9);
        float pink=rnd(k+21);
        Node tip=node(centre-along*s*1.15f,silk(normal,.52*red));
        Node middle=node(centre+normal*1.8f,silk(normal,red)+V(21,14,16)*pink);
        Node boundary[15];
        for(int j=0;j<15;j++){
            float u=j/14.f,b=TAU*u;
            float x=cosf(b),z=sinf(b)*(.67+.17*x);
            float curl=2.7f*(x*x+.77*z*z);
            C q=centre+along*x*s+across*z*s-normal*curl;
            C n=norm(normal+along*x*.7f+across*z);
            C shade0=silk(n,red)+V(33,39,39)*pink*ss(-.61,.62,x);
            boundary[j]=node(q,shade0);
            if(j)triangle(middle,boundary[j-1],boundary[j]);
        }
        triangle(tip,boundary[6],boundary[8]);
    }
}
static float wakeX[8],wavefront[8],waveAmplitude[8];
static void rings(){
    float stamps[]={.36,1.09,1.524,2.225,3.0,3.716,4.475,5.11};
    for(int i=0;i<8;i++){
        float age=d.t-stamps[i];
        wakeX[i]=i==7?118:0;
        wavefront[i]=age*(262+22*sinf(i*3.5));
        waveAmplitude[i]=age>0?ss(0,.19,age)*(1-ss(1.17,3.22,age)):0;
    }
}
finline C floorBelow(Frame f,int px,int py){
    float x=(px+.5)*f.sx,y=(py+.5f)*f.sy;
    float D=(FLOOR-HORIZON)/(y-HORIZON);
    float X=(x-960)*D,Z=DIST*(1-D);
    float t=d.t;
    float n=noise(x*.019f+t*.14,y*.19f+t*.47f);
    float q=noise(x*.0068-t*.13f,y*.046f-t*.36f);
    float shimmer=noise(x*.086f-t*.12,y*.486f+.35f*t);
    P offset=p((q-.5f)*6+(n-.5f)*4,(n-.5f)*15+(shimmer-.5f)*6+(q-.5f)*11);
    float splash=0;
    float R=sqrtf(X*X+Z*Z);
    for(int j=0;j<8;j++)if(waveAmplitude[j]>0){
        float dx=X-wakeX[j],radius=j==7?sqrtf(dx*dx+Z*Z):R;
        float delta=radius-wavefront[j];
        if(fabsf(delta)>146)continue;
        float packet=bell((delta+33)/62.f);
        float high=cosf(.178f*delta+1)*waveAmplitude[j]*packet;
        float r=radius+1;
        offset+=p(9*dx/r,21*Z/r)*high;
        splash+=sq(sat(high))*43-sq(sat(-high))*26;
        splash+=66*waveAmplitude[j]*bell(delta/5.4f)*(.85+.33*n);
    }
    float tile=159;
    float U=(X+offset.x)/tile,V0=(Z+offset.y*.51f)/tile;
    float a=fabsf(fract(U)-.5f),b=fabsf(fract(V0)-.5f);
    float grout=ss(.483,.499,fmaxf(a,b));
    float seed=rnd((int)floorf(U)+349u*(int)floorf(V0)+147);
    C stone=mix(V(181,106,71),V(253,215,153),.52+.42*seed);
    stone=mix(stone,V(112,78,62),.79*grout);
    float corner=(1-a-b);
    float flower=fmaxf(fmaxf(.5f-a,.5f-b),.706f*corner);
    if(flower<.167)stone=flower>.136?V(142,90,56):flower>.103?V(239,204,136):V(27,100,103);
    float edge=fabsf(fabsf(X)-584);
    if(edge<48){
        stone=edge>34?V(21,86,90):edge>26?V(239,179,96):V(153,75,53);
        if(edge<24&&fabsf(fract(Z/62.f)-.5f)*52+edge*.95<22)stone=V(252,198,127);
    }
    float arcade=fabsf(fract((Z-258-1.329*(794-X))/861)-.5f);
    float bright=ss(.496,.332,arcade);
    C wallLight=mix(V(.68,.696,.775),V(1.04,1.021,.957),bright);
    float shadow=bell((X+122)/269)*bell((Z+84)/269)*.68f;
    shadow+=.24f*bell(R/79)+.55*bell(R/28);
    float size=(211+241*d.flare);
    float skirt=bell(sqrtf(sq(X+184)+sq(Z+144))/size);
    shadow+=.21*skirt;
    shadow*=ss(183,-95,Z);
    stone*=wallLight*(1-.61*sat(shadow));
    int u0=maxi(0,mini(f.w-1,(x+offset.x)/f.sx));
    int v0=maxi(0,mini(f.h-1,(y+offset.y)/f.sy));
    C palace=readRGB(reflections,u0,v0);
    C surface=mix(stone,palace,.27f+.19f*ss(1060,480,y));
    float here=y+offset.y;
    if(here>mirror.first){
        int y1=maxi(0,mini(mirror.h-1,(here-mirror.first)*mirror.sy));
        Texel reflectedDancer=mirror.v[u0+y1*mirror.w];
        if(reflectedDancer.hit)surface=mix(surface,texColor(reflectedDancer),.68f-.16f*shimmer);
    }
    surface+=V(.94,.91,.79f)*splash;
    surface+=V(83,66,43)*ss(.74,.916,shimmer)*ss(.5,.8,n);
    return surface;
}
static Layer shutter[2];
static float blurWeight;
static void combine(Frame f){
    int ssf=real.w/f.w;
    rings();
    for(int y=0;y<f.h;y++)for(int x=0;x<f.w;x++){
        float X=(x+.5)*f.sx,Y=(y+.5)*f.sy;
        float a=readA(masonry,x,y);
        C c=readRGB(masonry,x,y);
        if(Y>=425&&a<.999f)c+=floorBelow(f,x,y)*(1-a);
        c+=V(7,2,-4)*(noise(X*.104f,Y*.109f)-.5);
        C accum=0;
        for(int i=0;i<ssf;i++)for(int j=0;j<ssf;j++){
            Texel z=real.v[(y*ssf+i)*real.w+x*ssf+j];
            accum+=z.hit?texColor(z):c;
        }
        C result=accum/(float)(ssf*ssf);
        if(blurWeight>0){
            C side=0;
            for(int k=0;k<2;k++){
                Texel q=shutter[k].v[y*f.w+x];
                side+=q.hit?texColor(q):c;
            }
            result=mix(result,side*.5f,blurWeight);
        }
        float vig=1.034f-.132f*sq((X-963)/974)-.068f*sq((Y-561)/573);
        result*=vig;
        result+=V(27,17,8)*bell((X-1388)/453)*bell((Y-92)/546);
        result+=(rnd(x+4517*y)-.5f)*3.71;
        expose(f.pixels+3*(y*f.w+x),result);
    }
}

@implementation Picture
+ (void)paint:(Frame)f{
    if(!masonry.data){
        masonry=blank(f);reflections=blank(f);
        walls(masonry,1);walls(reflections,-1);
    }
    lamp=norm(V(.57,-.623,.58));
    choreography(f.t);
    blurWeight=.231f*d.speed;
    mirror=(Layer){0};
    if(blurWeight>0)for(int j=0;j<2;j++){
        real=canvas(f.w,f.h,1,0);
        choreography(f.t+(2*j-1)*.0021f);
        performer();
        choreography(f.t+(2*j-1)*.00064f);petals();
        shutter[j]=real;
    }
    choreography(f.t);
    real=canvas(f.w,f.h,2,0);
    mirror=canvas(f.w,f.h,1,472);
    performer();petals();
    combine(f);
    free(real.v);free(mirror.v);
    if(blurWeight>0){free(shutter[0].v);free(shutter[1].v);}
}
@end
