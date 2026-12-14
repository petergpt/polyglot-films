// Courser. Fine luminous fibres follow a four-beat gallop.
#include "pen.h"
static float now,cycle,extension,lean,lift,headAngle;
static const float ground=806;
static const C copper={1,.247f,.056f},peach={1,.448f,.139f};
static unsigned yarn;
static float ramp(float u,float a,float b){
    if(u<a)return 0;
    if(u>b)return u-(a+b)*.5f;
    float f=(u-a)/(b-a);
    return f*f*f*(b-a)*(1-.5f*f);
}
static float track(float u){return 1740*u+489*ramp(u,4.36f,5.64f);}
static float flash(P p){
    return expf(-sq((now-2.85f-.00065f*(1260-p.x))/.214f));
}
static P body(P p){
    P q=p-p2(929,365);
    q.x*=.98f+.033f*extension;
    return rot(q,lean)+p2(924+13*sinf(TAU*cycle+.3f),365+lift);
}
static P head(P p){
    return body(rot(p-p2(1398,178),headAngle)+p2(1398+23*extension,202+11*extension+10*sinf(TAU*cycle-1.1f)));
}
static Arc morph(Arc a,Arc b,float f){
    return arc(lerp(a.a,b.a,f),lerp(a.b,b.b,f),lerp(a.c,b.c,f),lerp(a.d,b.d,f));
}
static Arc transform(Arc a,P (*fn)(P)){
    return arc(fn(a.a),fn(a.b),fn(a.c),fn(a.d));
}
static void filament(Arc a,Arc b,int count,float val,float width){
    unsigned key=yarn++*107513u;
    float len=mag(a.b-a.a)+mag(a.c-a.b)+mag(a.d-a.c);
    int n=clamp((len+48)*S*.091f,11,56);
    repeat(i,count){
        unsigned k=key+i*14201u;
        float f=rnd(k),w=width*(.41f+1.04f*rnd(k+1));
        if(i%4==0)f=.5f-.5f*cosf(f*PI);
        Arc q=morph(a,b,f);
        float jitter=2.9f*fminf(1,len/135);
        q.b+=p2(rnd(k+3)-.5f,rnd(k+5)-.5f)*jitter*3;
        q.c+=p2(rnd(k+6)-.5f,rnd(k+14)-.5f)*jitter*4;
        float phase=rnd(k+7)*TAU;
        float power=val*(.29f+pow4(rnd(k+4))*1.91f);
        C tint=mix(copper,peach,sq(rnd(k+2)));
        float start=(i%4==0?0:.084f*rnd(k+9)),end=(i%4==0?1:1-.088f*rnd(k+8));
        P prev=cubic(q,start);
        for(int j=1;j<=n;j++){
            float u=j/(float)n;
            float t=blend(start,end,u);
            float taper=sat(11*u)*sat(11*(1-u)+.54f);
            P pt=cubic(q,t);
            float a=phase+t*15;
            pt+=p2(sinf(a),cosf(a*.87f))*(jitter*.31f*sinf(t*PI));
            float intensity=.68f+.32f*sinf(phase+t*6.3f);
            ray(prev,pt,w,tint,power*taper*intensity*(1+1.42f*flash(pt)));
            prev=pt;
        }
    }
}
static void muscle(Arc a,Arc b,int n,float v){
    filament(transform(a,body),transform(b,body),n,v,1.08f);
}
static void visage(Arc a,Arc b,int n,float v){
    filament(transform(a,head),transform(b,head),n,v,.97f);
}
static void strand(P a,P b,P c,P d,float wide,float power){
    Arc top=arc(a,b,c,d);
    P off=perp(unit(d-a))*wide;
    filament(top,arc(a+off*.42f,b+off,c+off,d+off*.28f),9,power,.89f);
}
// Each hoof travels at the opposite camera speed for the complete loaded interval.
// The rest of the cycle uses a tangentially continuous swing path.
typedef struct {float u,x,y,angle,fold;} Step;
static const Step fore[]={
    {0,0,0,-.14f,.024f},{.18f,0,0,.12f,.04f},{.313f,-259,93,.94f,.12f},
    {.457f,-221,191,1.41f,.55f},{.600f,-88,230,1.39f,.93f},
    {.721f,149,224,.74f,.76f},{.844f,344,162,-.27f,.17f},
    {.924f,326,72,-.36f,.03f},{1,0,0,-.14f,.024f}
};
static const Step hind[]={
    {0,0,0,-.04f,.13f},{.18f,0,0,.28f,.07f},{.323f,-322,92,.98f,.03f},
    {.47f,-314,176,1.58f,.10f},{.594f,-231,207,1.25f,.32f},
    {.713f,-49,202,.69f,.63f},{.826f,160,167,.34f,.53f},
    {.918f,238,84,-.11f,.34f},{1,0,0,-.04f,.13f}
};
static Q poseKey(int i,const Step *a,int front,int side,float t0){
    float x=a[i].x*(.891f+.175f*extension);
    if(i==0||i==8||i==1){
        float t=t0+(i==8);
        float stride=track(t+.5f)-track(t-.5f);
        x=(front?.118f:.081f)*stride;
        if(i==1)x-=track(t+.18f)-track(t);
    }
    return (Q){x+side*31,a[i].y,a[i].angle,a[i].fold};
}
static Q swing(float u,const Step *a,int front,int side,float t0){
    Q y[9],m[9];
    repeat(j,9)y[j]=poseKey(j,a,front,side,t0);
    for(int j=1;j<8;j++)m[j]=(y[j+1]-y[j-1])/(a[j+1].u-a[j-1].u);
    m[0]=m[8]=(Q){0,0,.57f,0};
    m[1].y=0;
    int ends[]={0,1,8};
    repeat(j,3){int k=ends[j];float v=t0+a[k].u;m[k].x=-1740-489*ss(4.36f,5.64f,v);}
    int k=0;while(k<7&&u>a[k+1].u)k++;
    float d=a[k+1].u-a[k].u,f=(u-a[k].u)/d;
    Q p=y[k]+(y[k+1]-y[k])*smooth(f)+d*f*(1-f)*((1-f)*m[k]-f*m[k+1]);
    if(u<=.18f)p.x=y[0].x-track(t0+u)+track(t0);
    return p;
}
static P bendJoint(P a,P b,float l,float r,float sign){
    P e=unit(b-a);
    float z=mag(b-a);
    float s=fmaxf(1,(z+1.1f)/(l+r));l*=s;r*=s;
    float k=clamp((l*l-r*r+z*z)/(2*fmaxf(z,.1f)),-l,l);
    return a+e*k+perp(e)*(sign*sqrtf(fmaxf(0,l*l-k*k)));
}
static void bone(P a,P b,P n,P m,float wa,float wb,float value,float bias){
    P mid=perp(unit(b-a));
    P c=lerp(a,b,.32f)+mid*(bias*wa),d=lerp(a,b,.72f)-mid*(bias*wb);
    Arc left=arc(a+n*wa,c+mid*wa,d+mid*wb,b+m*wb);
    Arc right=arc(a-n*wa,c-mid*wa,d-mid*wb,b-m*wb);
    filament(left,right,42+(int)(wa*.66f),value*.51f,1.05f);
    filament(left,morph(left,right,.095f),10,value*.92f,.94f);
    filament(right,morph(right,left,.115f),11,value*.87f,.96f);
    filament(morph(left,right,.36f),morph(left,right,.55f),8,value*.82f,.86f);
}
// Carry warp threads through a bend and round its outside edge.
static void binding(P a,P b,P c,P n,float w,float alpha){
    P u=unit(b-a),v=unit(c-b);
    float l=fminf(1.79f*w+16,.67f*mag(b-a)),r=fminf(1.79f*w+16,.67f*mag(c-b));
    P p=b-u*l,q=b+v*r;
    Arc left=arc(p+perp(u)*w,b+n*w-u*l*.27f,b+n*w+v*r*.27f,q+perp(v)*w);
    Arc right=arc(p-perp(u)*w,b-n*w-u*l*.27f,b-n*w+v*r*.27f,q-perp(v)*w);
    filament(left,right,22+(int)(w*.55f),alpha,.98f);
    filament(left,morph(left,right,.12f),8,alpha*1.1f,.83f);
    filament(right,morph(right,left,.12f),8,alpha*1.1f,.83f);
}
static P hoofPoint(P p,float a,float x,float y){return p+rot(p2(x,y),a);}
static void leg(int front,int side,float origin){
    float u=frac(cycle-origin),t0=cycle-u;
    Q pose=swing(u,front?fore:hind,front,side,t0);
    float root=front?1201:709;
    float value=side>0?.79f:.42f;
    float angle=pose.z;
    P hoof=p2(root+pose.x,ground-pose.y+side*3);
    P fetlock=hoofPoint(hoof,angle,-24,-63);
    P joint=body(p2(root+(front?9:0),front?355:326));
    joint.x+=pose.x*(front?.136f:.053f);
    float reach=front?(341-160*pose.w):(308+22*ss(40,290,-pose.x)-89*pose.w);
    P elbow=bendJoint(joint,fetlock,front?146:178,reach,front?1:-1);
    P knee=bendJoint(elbow,fetlock,front?180:184,front?163:161,front?-1:1);
    P n0=perp(unit(elbow-joint)),n1=perp(unit(knee-joint)),n2=perp(unit(fetlock-elbow)),n3=perp(unit(hoof-knee));
    P n4=rot(p2(-1,0),angle);
    float thick=front?65:92;
    if(front){
        P shoulder=body(p2(1113,248));
        bone(shoulder,joint,perp(unit(joint-shoulder)),n0,34,thick,value*.54f,.04f);
    }
    bone(joint,elbow,n0,n1,thick,front?37:53,value*.71f,.13f);
    bone(elbow,knee,n1,n2,front?36:52,front?20:24,value*.93f,front?-.12f:.15f);
    bone(knee,fetlock,n2,n3,front?17:19,14,value,.075f);
    bone(fetlock,hoofPoint(hoof,angle,-9,-27),n3,n4,15,14,value*.95f,.06f);
    binding(joint,elbow,knee,n1,front?35:48,value*.77f);
    binding(elbow,knee,fetlock,n2,front?20:23,value*.74f);
    binding(knee,fetlock,hoof,n3,16,value*.93f);
    strand(elbow-n1*32,lerp(elbow,knee,.35f)-n2*31,knee-n2*17,knee-n2*11,5,value);
    strand(elbow+n1*28,knee+n2*19,lerp(knee,fetlock,.8f)+n2*16,fetlock+n3*11,4,value*.88f);
    if(front){
        P root=body(p2(1167,283));
        filament(arc(root,joint+p2(76,-13),elbow-n1*49,knee-n2*13),
                 arc(root+p2(-24,0),joint+p2(-45,16),elbow+n1*18,knee+n2*12),55,value*.52f,1.08f);
        binding(root,joint,elbow,perp(unit(elbow-root)),50,value*.49f);
    }
    if(!front){
        P top=body(p2(606,285));
        filament(arc(top,joint+p2(-161,103),elbow+p2(-99,26),knee+p2(-6,-16)),
                 arc(top+p2(92,-23),joint+p2(25,16),elbow+p2(-20,4),knee+p2(4,-39)),111,value*.50f,1.08f);
    }
    P a=hoofPoint(hoof,angle,-27,-31),b=hoofPoint(hoof,angle,8,-27);
    P c=hoofPoint(hoof,angle,24,-3),d=hoofPoint(hoof,angle,-26,-5);
    filament(arc(a,lerp(a,d,.35f),d,d),arc(b,b,c,c),29,value*1.4f,1.36f);
    ray(d,c,2.7f,peach,value*1.85f);
    halo(knee,p2(51,51),copper,value*.33f);
    halo(fetlock,p2(32,31),peach,value*.31f);
}
static void shoulderAndBarrel(void){
    muscle(curve(568,327,588,143,826,311,969,261),curve(583,383,691,450,807,544,1101,509),301,.31f);
    muscle(curve(934,260,1099,231,1145,190,1214,265),curve(963,522,1170,549,1298,439,1274,339),255,.34f);
    muscle(curve(587,311,585,157,822,294,915,272),curve(572,374,630,209,759,266,839,395),122,.38f);
    muscle(curve(568,352,582,202,697,198,764,245),curve(587,357,619,247,714,231,823,329),72,.60f);
    muscle(curve(643,237,820,199,841,326,1119,219),curve(643,255,840,267,847,386,1132,239),94,.55f);
    muscle(curve(698,281,864,389,928,342,1112,284),curve(721,383,907,436,981,413,1165,449),133,.33f);
    muscle(curve(706,275,792,280,840,354,902,460),curve(730,267,800,302,794,401,861,451),39,.39f);
    muscle(curve(803,407,939,435,1035,520,1158,437),curve(789,443,954,544,1068,551,1168,463),81,.48f);
    muscle(curve(825,457,976,546,1120,547,1200,444),curve(844,442,1002,539,1091,527,1211,416),29,.64f);
    muscle(curve(1195,248,1089,282,1033,354,1139,475),curve(1186,258,1170,352,1154,354,1160,438),65,.55f);
    muscle(curve(1139,270,1194,277,1287,316,1275,415),curve(1112,294,1181,323,1245,379,1211,445),91,.45f);
    muscle(curve(1119,241,1072,293,1003,370,1132,453),curve(1087,262,1038,332,1034,387,1116,419),40,.39f);
}
static void face(void){
    P wither=body(p2(1096,231)),crest=head(p2(1414,117)),jaw=head(p2(1419,249));
    P throat=body(p2(1259,396));
    Arc outer=arc(wither,body(p2(1211,179)),head(p2(1301,88)),crest);
    Arc inner=arc(throat,body(p2(1282,307)),head(p2(1344,239)),jaw);
    filament(outer,inner,212,.44f,1);
    filament(outer,morph(outer,inner,.166f),55,.67f,1.04f);
    filament(inner,morph(outer,inner,.92f),43,.58f,1.15f);
    filament(arc(body(p2(1145,431)),body(p2(1217,280)),head(p2(1256,199)),crest),
             arc(body(p2(1183,270)),body(p2(1257,263)),head(p2(1239,160)),crest),69,.48f,.97f);
    // Ears, brow, angular bridge, jaw and muzzle.
    visage(curve(1405,123,1416,85,1458,68,1458,56),curve(1438,132,1447,100,1465,89,1458,56),35,.54f);
    visage(curve(1376,133,1387,166,1361,235,1426,258),curve(1449,111,1535,139,1587,214,1622,250),163,.37f);
    visage(curve(1391,148,1451,96,1519,135,1538,175),curve(1416,162,1468,131,1505,156,1559,207),52,.55f);
    visage(curve(1507,143,1541,185,1589,200,1633,254),curve(1469,182,1526,204,1542,267,1590,295),91,.84f);
    visage(curve(1449,202,1512,212,1548,279,1586,295),curve(1412,249,1471,242,1536,294,1589,302),75,.51f);
    visage(curve(1393,150,1343,234,1411,308,1486,224),curve(1448,175,1382,179,1416,257,1479,218),103,.48f);
    visage(curve(1390,133,1367,115,1374,60,1351,54),curve(1423,132,1412,79,1381,59,1351,54),44,.85f);
    visage(curve(1388,119,1382,97,1377,68,1354,55),curve(1401,109,1406,92,1374,67,1354,55),13,.73f);
    visage(curve(1561,274,1585,325,1634,305,1641,270),curve(1600,226,1623,232,1645,245,1641,270),48,.80f);
    visage(curve(1565,286,1585,295,1602,300,1637,285),curve(1562,295,1599,312,1634,307,1637,280),19,.83f);
    P eye=head(p2(1482,167));
    ellipse(eye,p2(15,10),rgb(.025f,.008f,.004f),1,0);
    visage(curve(1461,172,1475,151,1494,151,1504,168),curve(1457,174,1478,159,1494,158,1501,169),16,.88f);
    gem(eye+p2(2,-2),4.25f,peach,3.45f);gem(eye+p2(3,-3),2.7f,grey(1),3.1f);
    P nose=head(p2(1612,255));
    ellipse(nose,p2(11,7.8f),rgb(.016f,.005f,.002f),.93f,0);
    visage(curve(1591,253,1609,229,1638,245,1619,263),curve(1590,260,1609,238,1627,244,1619,263),15,.78f);
    drawArc(transform(curve(1574,280,1591,288,1614,292,1639,284),head),3,rgb(.06f,.018f,.006f),.96f,9,0);
}
static void locks(int mane){
    int count=mane?337:418;
    repeat(i,count){
        unsigned k=i*25741+(mane?839:0);
        float band=rnd(k),wave=rnd(k+3)*TAU,twist=rnd(k+11)*2-1;
        float len=mane?(.39f+.61f*rnd(k+1))*(231+125*band):231+234*rnd(k+1);
        float amp=mane?26:62;
        float f=mane?band:.1f*band;
        Arc base=arc(body(p2(1094,236)),body(p2(1210,182)),head(p2(1298,94)),head(p2(1416,116)));
        P root=mane?cubic(base,f):body(p2(596+29*band+21*rnd(k+33),264+33*band+19*(rnd(k+34)-.5f)));
        float width=.45f+1.21f*rnd(k+9);
        float intensity=.044f+.64f*pow4(rnd(k+2));
        C colour=mix(copper,peach,rnd(k+17));
        P last=root;
        for(int j=1;j<=36;j++){
            float z=j/36.f;
            float drag=TAU*(cycle-.56f*z);
            float flutter=sinf(drag+1.4f*band)+.56f*sinf(8.6f*z-now*14+3.3f*band+twist);
            float rough=sinf(17*z+wave-12*now)+.5f*sinf(31*z+wave);
            float rise=mane?(-38*sinf(z*PI)+z*(46-28*band)):(z*(141+63*band)-50*sinf(z*PI));
            float angle=(mane?(.35f+1.1f*z):1)*flutter*amp;
            P pt=root+p2(-z*len-.06f*z*len*sinf(drag+wave),rise+z*(angle+twist*amp*(1.55f-.3f*z)+5*rough));
            float taper=sat(3.1f*(1-z));
            float val=intensity*(.65f+.32f*sinf(9*z+wave))*taper*(.53f+.47f*ss(0,.22f,z));
            float boost=flash(pt);
            ray(last,pt,width,colour+boost*rgb(.16f,.09f,.19f),val*(1+4.12f*boost));
            if(j>22&&i%31==0&&j%6==0)gem(pt,1.29f,colour,val*4);
            last=pt;
        }
    }
}
static void impact(int front,int side,float origin){
    float u=frac(cycle-origin),t0=cycle-u;
    if(u>.62f)return;
    float root=front?1201:709;
    float x=root+poseKey(0,front?fore:hind,front,side,t0).x-(track(cycle)-track(t0));
    float y=ground+3*side;
    float dt=u/(1.56f+.28f*extension);
    C tone=side>0?peach:copper;
    halo(p2(x,y),p2(97,43),tone,1.38f*expf(-10*u));
    ellipse(p2(x,y),p2(42+u*127,2.7f),tone,.65f*expf(-8*u),1);
    repeat(i,112){
        unsigned k=i*211+(front?31:9)+17*side+(unsigned)(int)t0*73u;
        float a=dt-.067f*rnd(k+1);
        if(a<=0)continue;
        float vx=1721*(rnd(k)-.78f),vy=166+649*rnd(k+2);
        float dx=vx*a,h=a*(vy-1410*a);
        if(h<0)continue;
        P p=p2(x+dx+26*(rnd(k+5)-.5f),y-h);
        P v=p2(vx-1641,-vy+2820*a);
        float b=2.27f*sat(1-u*1.52f)*(.19f+.8f*rnd(k+7));
        ray(p,p+v*(.0028f+.0061f*rnd(k+6)),.58f+1.44f*rnd(k+8),tone,b);
        gem(p,.68f+1.6f*rnd(k+9),peach,b);
    }
}
static void night(Film bg){
    float travel=track(cycle);
    each(bg){
        float X=(x+.5f)*I,Y=(y+.5f)*I;
        float horizon=705;
        float u=X+travel*.019f;
        float a=oct(u*.0018f,Y*.005f);
        float b=oct(u*.0032f,Y*.011f+.7f*a);
        float k=ss(-50,650,Y);
        float light=expf(-sq((u-1494)*.0011f));
        C c=mix(rgb(.013f,.022f,.054f),rgb(.113f,.258f,.337f),k);
        c+=rgb(.19f,.245f,.27f)*k*light;
        c*=.59f+.36f*a+.43f*b;
        c+=rgb(.065f,.057f,.060f)*light*b;
        for(int i=0;i<3;i++){
            float q=X+travel*(.027f+.048f*i);
            float h=542+i*74-88*oct(q*.0037f+31*i,16.13f*i+8)
                -43*noise(q*.0019f+12*i,.8f)-12*noise(q*.038f,i+.4f)+43*sinf(q*.003f+i);
            float fog=ss(h,738,Y)*(.26f+.68f*b);
            C ridge=rgb(.055f,.114f,.168f)*(1.42f-.46f*i)+rgb(.065f,.143f,.185f)*fog;
            c=mix(c,ridge,ss(h-1.45f,h+1.3f,Y));
        }
        if(Y>horizon){
            C sky=c;
            float z=Y-horizon;
            float v=X+travel*clamp(.48f+z*.0043f,0,1.47f);
            float r=oct(v*.004f,Y*.093f);
            float veil=ss(110,0,z);
            c=rgb(.008f,.018f,.032f)+rgb(.068f,.114f,.162f)*(.28f+.86f*r+.31f*veil);
            c*=.61f+.83f*r;
            c+=rgb(.10f,.16f,.20f)*ss(.75f,.92f,r);
            c=mix(sky,c,ss(0,36,z));
        }
        pixel(bg,x,y)=c;
    }
}
static void render(float t){
    now=t;cycle=1.56f*t+.28f*ramp(t,2.57f,3.43f)+.33f;
    extension=ss(2.62f,3.36f,t);yarn=0;
    float a=TAU*cycle;
    lift=25*cosf(a-2.02f)+7*cosf(2*a-.7f);
    lean=-.058f*sinf(a+.22f);
    headAngle=.068f*sinf(a-1.7f)-.06f*extension;
    Film bg=film(W,H);
    night(bg);
    Film dest=frame;
    frame=bg;
    repeat(i,279){
        unsigned k=371*i;
        float x=1920*frac(rnd(k)-track(cycle)*.000008f);
        float y=519*rnd(k+1),r=.43f+1.07f*rnd(k+2);
        gem(p2(x,y),r,rgb(.62f,.79f,1),(.15f+.38f*rnd(k+9))*ss(540,0,y));
    }
    frame=dest;
    locks(0);
    leg(0,-1,0);leg(1,-1,.332f);
    shoulderAndBarrel();
    locks(1);face();
    leg(0,1,.135f);leg(1,1,.483f);
    impact(0,-1,0);impact(0,1,.135f);impact(1,-1,.332f);impact(1,1,.483f);
    // Contact reflections are gathered along rippling horizontal facets.
    float travel=track(cycle);
    for(int y=(int)(ground*S);y<H;y++)for(int x=0;x<W;x++){
        float Y=(y+.5f)*I-ground,X=(x+.5f)*I;
        float m=noise((X+travel)*.007f,Y*.088f);
        float q=noise((X+travel)*.018f,Y*.32f);
        float a=noise(X*.0042f+travel*.0042f,Y*.26f-t*.26f);
        float dx=(m+.64f*q-.82f)*(.3f*Y+13);
        float dy=Y*(2.26f+.81f*(q-.5f)+.62f*(a-.5f))+(m-.5f)*23;
        float v=ss(.26f,.59f,q*.56f+.44f*a)*(.67f-.41f*sat(Y*.004f));
        C r=fetch(frame,(X+dx)*S,(ground-fmaxf(.6f,dy))*S);
        pixel(frame,x,y)+=r*v;
    }
    Film layer[7];layer[0]=frame;
    for(int j=1;j<7;j++)layer[j]=halfFilm(layer[j-1]);
    each(frame){
        C c=pixel(frame,x,y);
        C tight=level(layer[2],x,y,4),near=level(layer[4],x,y,16);
        C far=level(layer[6],x,y,64);
        c=(c*.69f+tight*.19f+near*.28f+far*.36f);
        C linear=c/(c+.85f);
        linear=linear*rgb(1.38f,1.12f,1.01f);
        C back=pixel(bg,x,y);
        C out=linear+back*(1-.6f*sat(linear.x));
        P v=(p2(x,y)*I-p2(924,489))/p2(1454,983);
        out*=1-.41f*dot(v,v);
        pixel(frame,x,y)=out+(rand2(x,y)-.5f)*.016f;
    }
    for(int j=1;j<7;j++)release(layer[j]);
    release(bg);
}
