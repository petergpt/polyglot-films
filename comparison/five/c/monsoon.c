// Monsoon Matinee. Blue-hour street, warm Deco cinema and rain.
#include "pen.h"
static const float vx=818,vy=552,fl=1240,lens=.62f;
static const C gold={1.29f,.686f,.24f},bulb={2.22f,1.64f,.79f},cool={.248f,.856f,.863f};
static float t;
#define h(n) hex(0x##n)
static void path(P a,P b,P c,P d,float width,C color,float opacity){
    drawArc(arc(a,b,c,d),width,color,opacity,18,0);
}
static void light(P p,float r,C c,float a){
    halo(p,p2(r*9,r*9),c,.196f*a);
    halo(p,p2(r*3,r*3),c,.47f*a);
    gem(p,r,c,a);
}
static void pole(P a,P b,float r,C c,C lit){
    line(a,b,r,c,1);
    P d=perp(unit(b-a))*r*.24f;
    line(a+d,b+d,r*.18f,lit,.84f);
}
static void braid(P a,P b,float r,int count,float phase){
    for(int j=0;j<=count;j++){
        P p=lerp(a,b,j/(float)count);
        float q=pow8(.5f+.5f*cosf(j*.535f+phase-9.67f*t));
        float size=r*(.81f+.19f*cosf(j*.07f));
        disk(p,size*1.38f,h(5c2a1d),1);
        light(p,size,bulb,.38f+.73f*q);
    }
}
static float curb(float x){
    return vy+18+fabsf(x-vx)*.115f;
}
static void palm(P root,float length,float a){
    P tip=root+rot(p2(0,-length),a);
    C c=h(173348);
    path(root,root+p2(0,-length*.5f),tip+p2(-24,54),tip,length*.047f,c,.9f);
    for(int j=0;j<14;j++){
        float k=j*TAU/14;
        float u=length*(.31f+.29f*rnd(7*j));
        P v=dir(k+1.7f);
        P end=tip+(v*p2(u,u*.42f)+p2(0,length*.16f));
        Arc arc1=arc(tip,tip+v*u*.34f-p2(0,u*.32f),end-p2(0,u*.33f),end);
        drawArc(arc1,length*.011f,c,.91f,18,0);
        for(int m=0;m<26;m++){
            float z=.06f+m*.033f;
            P p=cubic(arc1,z);
            P d=v*(length*.115f)+p2(0,length*(.047f+.063f*sinf(z*PI)+.035f*rnd(47*j+m)));
            path(p,p+d*.35f,p+d*.59f,p+d,length*.008f,c,.78f);
        }
    }
}
static void skyline(void){
    each(frame){
        float xx=(x+.5f)*I,yy=(y+.5f)*I;
        float q=oct(.0026f*xx+t*.05f,yy*.0056f);
        C c=mix(h(142544),h(739eb3),ss(-80,602,yy));
        c+=rgb(.056f,.112f,.157f)*q;
        pixel(frame,x,y)=c;
    }
    repeat(layer,3){
        repeat(i,34){
            unsigned k=i*281+layer*937;
            float x=i*63-43+33*rnd(k);
            float w=55+87*rnd(k+2);
            float base=vy+20;
            float y=base-100-307*sq(rnd(k+3))*.74f+layer*36;
            C c=mix(h(667f99),h(213c52),layer*.34f)*(.8f+.23f*rnd(k+6));
            box(x,y,w,base-y,c,1);
            box(x-5,y,w+10,6,c*.74f,1);
            box(x+14,y-18,21,18,c*.8f,1);
            line(p2(x+11,y),p2(x+12,y-61),1.85f,c,.94f);
            line(p2(x+4,y-44),p2(x+22,y-44),1.34f,c,.91f);
            for(int row=0;row<6;row++)for(int j=0;j<5;j++){
                float q=rnd(k+row*11+j*523);
                float top=y+14+31*row;
                if(top+18>vy)continue;
                C glass=mix(c*.62f,h(f6bb72),ss(.76f,1,q));
                box(x+8+j*w*.183f,top,w*.11f,14,glass,.77f);
            }
        }
    }
    halo(p2(782,535),p2(630,510),h(7096ac),.44f);
    palm(p2(862,558),212,.23f);palm(p2(624,564),268,-.13f);
    palm(p2(976,584),325,-.12f);
    repeat(i,22){
        float a=TAU*rnd(i+612);
        float x=812+183*cosf(a),y=537+27*sinf(a);
        light(p2(x,y),1.6f+3*rnd(i*931),i%4?gold:cool,.74f);
    }
    for(int i=0;i<6;i++){
        float y=53+18*i;
        path(p2(303,y-47),p2(607,y+184+8*i),p2(928,y+161),p2(1201,y-65),i==0?3.2f:1.72f,h(0d2236),.72f);
    }
    Arc wire=curve(270,111,474,262,872,357,1142,179);
    drawArc(wire,2.7f,h(14242e),1,42,0);
    repeat(i,39){
        P p=cubic(wire,i/38.f);
        line(p,p+p2(0,12),1.6f,h(1b293a),1);
        light(p+p2(0,13),2.73f,rnd(i+74)>.3f?bulb:h(fe6954),.61f);
    }
}
static void person(P base,float z,int umbrella,int key){
    float g=rnd(key+11);
    z*=.86f+.21f*rnd(key+25);
    C coat=mix(h(102334),h(692b30),rnd(key+3));
    if(key%4==0)coat=h(0c4349);
    if(key%6==0)coat=h(7e4127);
    if(key%7==0)coat=h(50363a);
    float lean=(rnd(key)-.5f)*11+2.7f*sinf(t*.89f+key);
    C skin=h(aa6044);
    float a=t*3.17f+key;
    P neck=base+p2(lean,-85)*z;
    int sign=(key%2)?1:-1;
    for(int i=-1;i<=1;i+=2){
        P foot=base+p2((10+2*sinf(a))*i*z,-2*z);
        line(base+p2(0,-49*z),foot,11*z,h(141f2c),1);
        line(foot,foot+p2(6*z*sign,1*z),6*z,h(101820),1);
    }
    line(neck,base+p2(0,-42*z),29*z,coat,1);
    line(neck+p2(-11*z,6*z),base+p2(-16*z,-45*z),8*z,coat*.71f,1);
    line(neck+p2(13*z,7*z),base+p2(17*z,-56*z),7*z,coat*1.25f,1);
    if(g>.41f)block(base+p2(-14,-64)*z,base+p2(13,-64)*z,base+p2(24,-13)*z,base+p2(-24,-15)*z,coat,1);
    if(g>.41f){
        line(neck+p2(-13,-2)*z,base+p2(11,-58)*z,6.3f*z,coat*1.9f,.71f);
        path(neck+p2(-11,-2)*z,base+p2(12,-60)*z,base+p2(-9,-51)*z,base+p2(12,-23)*z,1.9f*z,gold,.52f);
    } else {
        line(neck+p2(-12,-1)*z,base+p2(-14,-48)*z,2.1f*z,h(a48769),.44f);
        line(base+p2(-13,-42)*z,base+p2(14,-42)*z,2.1f*z,h(171722),.79f);
    }
    line(neck,neck+p2(0,-12)*z,9*z,h(6e392b),1);
    disk(neck+p2(0,-14*z),10*z,skin,.94f);
    ellipse(neck+p2(-1,-19)*z,p2(11,8)*z,h(101926),1,0);
    disk(neck+p2(-4*sign,-15)*z,7.1f*z,h(151622),1);
    if(g>.46f)ellipse(neck+p2(-8*sign,-10)*z,p2(6,11)*z,h(121523),1,0);
    if(!umbrella)return;
    P tip=base+p2(-7+lean*.65f,-133+5*sinf(1.63f*t+key))*z;
    line(base+p2(-9,-60)*z,tip,2*z,h(9ba5a3),1);
    C shade=g>.72f?h(a54724):g>.41f?h(0a5d65):h(2c2840);
    repeat(j,8){
        float b=(j-4)/4.f,c=(j-3)/4.f;
        P r=tip+p2(b*53,24)*z,l=tip+p2(c*53,24)*z;
        P p=tip+p2(b*39,10*b*b)*z,q=tip+p2(c*39,10*c*c)*z;
        C col=shade*(1.19f-.42f*b+.13f*sinf(j*6.71f));
        tri(tip,p,q,col,col,col,1);
        quad(p,q,l,r,col,col,col*.63f,col*.72f,1);
        ellipse((r+l)*.5f,p2(6.9f,3.7f)*z,col*.71f,1,0);
    }
    path(tip+p2(-51,23)*z,tip+p2(-36,-5)*z,tip+p2(29,-7)*z,tip+p2(52,23)*z,1.5f*z,h(c9c8ad),.72f);
}
static void stall(float x,float y,float w,float z,int id){
    float f=x+w,far=y-w*.115f,top=y-323*z;
    C wall=mix(h(1a3049),h(1e4561),rnd(id));
    block(p2(x,top-194*z),p2(f,top-11*z),p2(f,far),p2(x,y),wall,1);
    for(int j=0;j<5;j++){
        float a=x+w*(j+.07f)*.2f,b=a+w*.136f;
        float m=top-130*z+j*18*z;
        C pane=rnd(j+id)>.61f?gold*.63f:h(091b31);
        box(a,m,w*.133f,72*z,pane,1);
        line(p2((a+b)/2,m),p2((a+b)/2,m+72*z),4*z,h(0c2334),1);
        line(p2(a-5,m),p2(b+5,m),6*z,h(72929b),.5f);
        line(p2(a-3,m+73*z),p2(b+4,m+73*z),7*z,h(080f21),1);
        for(int u=0;u<3;u++){
            float h0=m+48*z+9*z*u;
            line(p2(a-4,h0),p2(b+4,h0),3*z,h(132d3c),1);
        }
    }
    block(p2(x,top+17*z),p2(f,top+45*z),p2(f,far),p2(x,y),h(0a1828),1);
    repeat(j,8){
        float a=x+w*j/8.f;
        float v=top+54*z+28*z*j/8.f;
        C lamp=mix(h(763516),h(f89a38),rnd(id*3+j));
        box(a,v,w*.126f,183*z,lamp,.61f);
        box(a+2*z,v+10*z,w*.099f,164*z,h(221627),.61f);
        line(p2(a,v),p2(a,y-j*4*z),3*z,h(111b29),1);
        light(p2(a+8*z,v+90*z),4.4f*z,gold,.69f);
    }
    repeat(j,4){
        float a=x+w*(j+.48f)/4,v=top+(111+j*4)*z;
        line(p2(a,v-65*z),p2(a,v),1.3f*z,h(111723),1);
        ellipse(p2(a,v+7*z),p2(10,16)*z,h(f49b37),1,0);
        light(p2(a,v+9*z),9*z,bulb,1);
    }
    C shade=id%2?h(922738):h(02556a);
    repeat(j,17){
        float q0=j/17.f,q1=(j+1)/17.f;
        P a=p2(x-33*z+w*q0,top+q0*64*z),b=p2(x-33*z+w*q1,top+q1*64*z);
        P c=p2(x-17*z+(w+44*z)*q1,top+(95+q1*31)*z);
        P d=p2(x-17*z+(w+44*z)*q0,top+(95+q0*31)*z);
        C s=j%3==0?h(b49272):shade;
        quad(a,b,c,d,s*.57f,s*.93f,s*1.23f,s*.67f,1);
        ellipse((c+d)*.5f,p2(.52f*mag(c-d),11*z),s*.87f,1,0);
        line(c,d,2*z,h(ffbf83),.51f);
    }
    repeat(j,3){
        float xx=x+j*w*.34f,yy=y-j*.033f*w;
        box(xx,yy-72*z,w*.34f,73*z,h(44251f),1);
        box(xx,yy-66*z,w*.30f,43*z,h(1e1720),1);
        repeat(k,4)line(p2(xx,yy-(63-16*k)*z),p2(xx+w*.33f,yy-(63-16*k)*z),3*z,h(855035),.8f);
        repeat(k,77){
            unsigned key=id*311+j*403+k*1783;
            float q=rnd(key+3);
            float u=xx+w*.327f*q;
            float hh=yy-z*(74+(39*rnd(key+5))*sinf(q*PI));
            C c=(j%3==0?h(aa3729):j==1?h(e79222):h(5e842c))*(.61f+.47f*rnd(key+1));
            disk(p2(u,hh),z*(3+5*rnd(key)),c,.99f);
            gem(p2(u+2*z,hh-3*z),1.6f*z,h(f6ca72),.43f);
        }
    }
    pole(p2(f+13*z,top+94*z),p2(f+13*z,far),6*z,h(142537),h(a17c60));
    person(p2(x+.36f*w,y-12*z),z*1.36f,0,38+id);
    person(p2(f-14*z,far-2*z),z*1.21f,1,67+id);
}
static void market(void){
    box(0,0,345,540,h(10192d),1);
    block(p2(0,-12),p2(477,85),p2(544,518),p2(0,514),h(17283b),1);
    block(p2(264,-74),p2(588,207),p2(588,574),p2(324,603),h(1b334d),1);
    for(int j=0;j<3;j++){
        P a=p2(0,32+98*j),b=p2(499,198+37*j);
        line(a,b,13,h(1b4153),1);
        for(int k=0;k<9;k++){
            P p=lerp(a,b,k*.108f);
            C c=rnd(k+16*j)>.49f?h(6e4946):h(0a192b);
            box(p.x,p.y+9,37,55,c,1);
            line(p+p2(18,11),p+p2(18,56),3,h(0e1b27),.91f);
        }
    }
    for(int i=0;i<3;i++){
        float y=36+103*i;
        P a=p2(-19,y+21),b=p2(446,y+96-i*34);
        line(a,b,8.7f,h(071425),1);
        line(a-p2(0,6),b-p2(0,6),1.6f,h(8c8584),.74f);
        for(int k=0;k<27;k++){
            P v=lerp(a,b,k/26.f);
            line(v,v-p2(0,28),2.13f,h(0a1e2b),1);
        }
        line(a-p2(0,28),b-p2(0,28),3.8f,h(0c2334),1);
    }
    palm(p2(514,580),348,.13f);
    stall(569,604,125,.415f,19);stall(428,616,171,.604f,13);
    stall(211,642,237,.902f,6);stall(-143,674,392,1.23f,3);
    // A rain-dark signal pole and a sodium street lamp.
    pole(p2(162,685),p2(175,165),12,h(111c2a),h(6e8286));
    path(p2(174,229),p2(188,159),p2(241,175),p2(255,195),7,h(122a39),1);
    ellipse(p2(254,199),p2(25,10),h(172031),1,0);
    ellipse(p2(254,205),p2(18,6),bulb,1,0);
    halo(p2(254,207),p2(152,138),gold,.51f);
    halo(p2(254,272),p2(104,176),gold,.19f);
    person(p2(349,646),1.42f,1,102);
}
// Fluted pilasters and the rising fanlight above the corner canopy.
static void fan(P c,float r){
    for(int i=0;i<26;i++){
        float a=PI+i*PI/26.f,b=a+PI/26;
        P l=c+dir(a)*r,m=c+dir(b)*r;
        C cc=i%2?h(883d23):h(b85f27);
        tri(c,l,m,h(efb755),cc*.7f,cc*1.06f,1);
        line(l,m,r*.036f,h(562824),1);
        line(c,l,r*.014f,gold,.96f);
        light(c+(l-c)*.90f,r*.012f,bulb,.46f);
    }
    for(int j=1;j<4;j++){
        for(int i=0;i<40;i++){
            float a=PI+i*PI/40.f,b=a+PI/40;
            line(c+dir(a)*r*j*.247f,c+dir(b)*r*j*.247f,r*.017f,h(762b1c),1);
        }
    }
    disk(c,r*.21f,h(6d2821),1);
    light(c,r*.119f,gold,.76f);
}
static P edge(int side,float u,float y){
    float x=side?1650+443*u:935+715*u;
    float a=side?269+73*u:420-151*u;
    float z=side?133-25*u:58+75*u;
    return p2(x,a+z*y);
}
static void marquee(int side){
    int count=side?39:69;
    P a=edge(side,0,0),b=edge(side,1,0),c=edge(side,1,1),d=edge(side,0,1);
    quad(a,b,c,d,h(2c1f2d),h(864121),h(5b1d22),h(38172b),1);
    P p=edge(side,0,1),q=edge(side,1,1);
    P l=p+p2(183,32),m=q+p2(112,58);
    quad(p,q,m,l,h(7d4025),h(98431e),h(3d1821),h(2b1828),1);
    for(int j=1;j<=4;j++){
        braid(lerp(p,l,.19f*j),lerp(q,m,.19f*j),2.36f+1.6f*side,count-19,-1.51f*j+side*1.14f);
    }
    for(int i=0;i<3;i++){
        float y=i==0?.00f:i==1?.14f:.98f;
        line(edge(side,0,y),edge(side,1,y),i==1?3.3f:6.7f,h(280f21),1);
        line(edge(side,0,y),edge(side,1,y),i==1?2.2f:3.8f,gold,.91f);
    }
    for(int i=0;i<2;i++){
        float u=.22f+i*.5f;
        line(edge(side,0,u),edge(side,1,u),4,h(ec8d32),1);
    }
    repeat(j,count){
        float u=(j+.42f)/count;
        float r=(side?4.9f:2.2f+2.72f*u);
        float k=pow8(.5f+.5f*cosf(j*.43f-9.45f*t+side*count*.68f));
        P p=edge(side,u,.48f);
        if(j%4==0){
            P q=p2(0,r*3.78f),v=p2(r*3.14f,-r*.57f);
            block(p-q,p+v,p+q,p-v,h(4b1620),1);
            line(p-q,p+v,r*.43f,gold,1);line(p-q,p-v,r*.43f,gold,1);
            line(p+q,p+v,r*.43f,gold,1);line(p+q,p-v,r*.43f,gold,1);
            light(p,r*1.19f,bulb,.53f+.63f*k);
        }
        repeat(row,2){
            P l=edge(side,u,row?.86f:.075f);
            disk(l,r*1.51f,h(401522),1);
            light(l,r,bulb,.33f+.94f*k);
        }
    }
}
static void theatre(void){
    block(p2(952,249),p2(1996,-110),p2(1996,677),p2(952,594),h(382d3b),1);
    for(int j=0;j<32;j++){
        float x=965+j*33,y=252-.335f*(x-952);
        C c=mix(h(362136),h(714040),rnd(j+332));
        box(x,y,34,542-y,c,1);
        box(x+4,y+7,11,456-y,h(1f293e),.61f);
        line(p2(x,y),p2(x,508),3,h(b78154),.65f);
    }
    line(p2(949,249),p2(1989,-103),9,h(32182b),1);
    line(p2(949,243),p2(1989,-109),5,cool,.95f);
    for(int j=0;j<5;j++){
        float x=1155+48*j,y=137-36*j,w=567-96*j;
        box(x,y,w,426-y,h(1e2537),1);
        box(x+9,y+8,w-18,421-y,h(693435),1);
        box(x+14,y+14,w-28,417-y,h(12364a),1);
        line(p2(x,y),p2(x+w,y),4,gold,.74f);
        line(p2(x+5,y),p2(x+5,405),2.5f,cool,1);
        line(p2(x+w-5,y),p2(x+w-5,398),2.5f,cool,1);
    }
    for(int i=-5;i<=5;i++){
        float x=1440+i*24,y=16+abs(i)*12;
        box(x-6,y,12,279-y,h(041923),1);
        box(x-3,y,6,270-y,cool,.73f);
        halo(p2(x,161),p2(62,262),cool,.121f);
    }
    fan(p2(1442,306),189);
    for(int i=0;i<4;i++){
        float x=1782+45*i;
        box(x,-22,16,381,h(161426),1);
        line(p2(x+6,0),p2(x+6,351),4,gold,.78f);
    }
    for(int j=0;j<25;j++){
        float x=1030+j*39,base=curb(x);
        C col=rnd(39*j+11)>.34f?h(cb6827):h(35414a);
        box(x,390,39,base-390,col,1);
        box(x+7,435,26,base-452,h(201922),.68f);
        box(x+9,461,21,54,gold,.56f);
        box(x+8,526,24,53,h(613524),.79f);
        box(x+3,494,3,base-495,h(ebbd82),.7f);
        line(p2(x+16,452),p2(x+32,564),2,gold,.23f);
        if(j%4==0){
            box(x-19,390,35,base-390,h(472228),1);
            box(x-11,390,18,base-390,h(ae5f41),1);
            box(x-19,base-19,40,19,h(290f20),1);
            light(p2(x-3,513),7,bulb,.77f);
        }
    }
    // Terrace, handrails and the ticket queue.
    for(int i=0;i<4;i++){
        P a=p2(1012,curb(1012)-14+i*6),b=p2(1960,curb(1960)-26+i*12);
        line(a,b,9+i*3,h(221528),1);line(a,b,2+i*.53f,h(b88259),.87f);
    }
    for(int j=0;j<8;j++){
        float x=1052+j*109;
        person(p2(x,curb(x)-11),.63f+j*.084f,j%3==1,j+146);
    }
    for(int j=0;j<10;j++){
        float x=1090+92*j,y=curb(x)-6,z=31+j*4;
        pole(p2(x,y),p2(x,y-z),4.8f,h(130e1a),gold);disk(p2(x,y-z),5.4f,gold,.92f);
        path(p2(x,y-z),p2(x+32,y-z+22),p2(x+65,y-z+24),p2(x+92,y-z+6),4,h(76201c),1);
    }
    marquee(0);marquee(1);
    halo(p2(1519,389),p2(684,214),gold,.119f);
}
static void street(void){
    skyline();market();theatre();
    for(int j=0;j<4;j++){
        float x=659+97*j+14*sinf(j*26);
        person(p2(x,curb(x)),.42f+.115f*j,j%2,242+j);
    }
}
typedef struct {float x,z,yaw;} Pose;
static Pose cab;
static float roadAngle,leanCab,suspension;
static int mirrored;
static P lamp;
static float accel(float u,float start,float end){
    if(u<=start)return 0;
    if(u>=end)return u-(end+start)*.5f;
    float a=(u-start)/(end-start);
    return (end-start)*cube(a)*(1-.5f*a);
}
static P drive(float q){
    q-=.30f*accel(q,4.0f,4.28f);
    return p2(.74f-.107f*q-.54f*ss(2.46f,4.34f,q)-2.71f*accel(q,3.39f,4.45f),
              3.79f+3.12f*(4-q)+1.65f*accel(q,4.1f,5.4f)+1.10f*accel(q,4.49f,5.17f));
}
static P camera(float x,float y,float z){
    if(mirrored)y=-y;
    return p2(vx,vy)+p2(x,lens-y)*(fl/fmaxf(.52f,z));
}
static P chassis(float x,float y,float z){
    P p=rot(p2(x,z),-cab.yaw);
    return camera(cab.x+p.x,y,cab.z+p.y);
}
static P skin(float x,float y,float z){
    return chassis(x+leanCab*(y-.43f),y+suspension-.02f*z,z);
}
static P tire(float x,float z,float angle,float off,float turn,float r){
    P p=rot(p2(off,r*cosf(angle)),-turn);
    return chassis(x+p.x,.238f+sinf(angle)*r,z+p.y);
}
static void wheel(float x,float z,float turn,int front){
    float width=front?.084f:.098f;
    int n=48;
    for(int i=0;i<n;i++){
        float a=TAU*i/n,b=TAU*(i+1)/n;
        float g=sat(-sinf(a)*.74f-.48f*cosf(a));
        C c=mix(h(070b13),h(2a3942),g);
        P a0=tire(x,z,a,-width,turn,.242f),a1=tire(x,z,a,width,turn,.242f);
        P b0=tire(x,z,b,-width,turn,.242f),b1=tire(x,z,b,width,turn,.242f);
        block(a0,a1,b1,b0,c,1);
        if(cosf(a)<0&&i%2)line(a0,a1,fl/cab.z*.006f,h(03060c),.88f);
    }
    P center=tire(x,z,0,width,turn,0);
    for(int j=0;j<5;j++){
        float r[]={.24f,.174f,.145f,.117f,.067f};
        C color[]={h(0a0d12),h(596269),h(1a2530),h(6a6e66),h(172029)};
        for(int i=0;i<n;i++){
            float a=TAU*i/n,b=TAU*(i+1)/n;
            P l=tire(x,z,a,width,turn,r[j]),m=tire(x,z,b,width,turn,r[j]);
            C c=color[j]*(.98f-.29f*sinf(a));
            tri(center,l,m,c,c,c,1);
        }
    }
    repeat(i,7){
        float a=i*TAU/7.f+drive(t).y/.24f;
        line(tire(x,z,a,width+.003f,turn,.05f),tire(x,z,a,width+.003f,turn,.122f),fl/cab.z*.008f,h(d7cd9d),.74f);
    }
}
static P bow(float u,float y,float d){
    return skin(.616f*u,y,d+.313f*pow4(u)+.065f*u*u);
}
static void strip(float y0,float y1,float d0,float d1,C top,C base){
    repeat(i,42){
        float u=i/21.f-1,k=u+1/21.f;
        P a=bow(u,y0,d0),b=bow(k,y0,d0),c=bow(k,y1,d1),d=bow(u,y1,d1);
        float f=.98f-.18f*u*u+.19f*u+.11f*cosf(u*3.67f);
        float glint=expf(-sq((u-.45f)*11))+.66f*expf(-sq((u+.62f)*15));
        C gleam=rgb(.18f,.192f,.197f)*glint;
        quad(a,b,c,d,top*f+gleam,top*f+gleam,base*f+gleam*.5f,base*f+gleam*.5f,1);
    }
}
static void panel(float x,float z0,float z1,float y0,float y1,C top,C base){
    quad(skin(x,y0,z0),skin(x,y0,z1),skin(x,y1,z1),skin(x,y1,z0),top,top*.69f,base*.77f,base,1);
}
static void driver(float scale){
    P head=skin(-.022f,1.261f,.521f);
    P a=skin(-.23f,.92f,.536f),b=skin(.212f,.92f,.536f);
    P l=skin(-.151f,1.17f,.564f),r=skin(.151f,1.17f,.563f);
    quad(l,r,b,a,h(714c31),h(bfa76a),h(645030),h(3c2927),1);
    ellipse(head,p2(.096f,.116f)*scale,h(8e4828),1,0);
    ellipse(head+p2(0,mirrored?.071f:-.071f)*scale,p2(.101f,.067f)*scale,h(12151c),1,0);
    float sy=mirrored?-1.f:1.f;
    P n=head+p2(-.029f,.013f*sy)*scale;
    line(n+p2(.002f,-.019f*sy)*scale,n+p2(-.011f,.029f*sy)*scale,scale*.012f,h(a36036),.92f);
    for(int side=-1;side<=1;side+=2){
        P e=n+p2(side*.034f,-.015f*sy)*scale;
        line(e-p2(.017f,0)*scale,e+p2(.014f,.003f*sy)*scale,.008f*scale,h(271c1b),1);
        disk(e+p2(-.003f,.012f*sy)*scale,.0058f*scale,h(1e1d1d),1);
    }
    path(n+p2(-.034f,.051f*sy)*scale,n+p2(-.012f,.032f*sy)*scale,n+p2(.009f,.036f*sy)*scale,n+p2(.043f,.057f*sy)*scale,.013f*scale,h(311d17),1);
    line(head+p2(.075f,-.047f*sy)*scale,head+p2(.079f,.012f*sy)*scale,.013f*scale,h(221812),1);
    line(l,skin(-.218f,.979f,.25f),.053f*scale,h(4c3b2d),1);
    line(r,skin(.236f,.982f,.265f),.056f*scale,h(ac7651),1);
    line(skin(-.218f,.979f,.25f),skin(.236f,.982f,.265f),.025f*scale,h(12191c),1);
}
static void rickshaw(int reflection){
    mirrored=reflection;
    if(t>5.49f)return;
    float z=fl/fmaxf(.8f,cab.z);
    float turn=roadAngle-cab.yaw;
    C yellow=h(f2ad1a),black=h(0a111b),edge0=h(5d8190);
    wheel(-.532f,1.824f,0,0);wheel(.557f,1.824f,0,0);
    // Rear bulkhead, bench, near side and open passenger entrance.
    panel(-.63f,.36f,2.06f,1.49f,.39f,h(1c2531),black);
    block(skin(-.62f,1.48f,.48f),skin(.62f,1.48f,.48f),skin(.62f,1.5f,2.08f),skin(-.62f,1.5f,2.08f),h(3a2a21),1);
    block(skin(-.63f,.32f,.42f),skin(.63f,.32f,.42f),skin(.63f,.32f,2.01f),skin(-.63f,.32f,2.01f),h(161e24),1);
    block(skin(-.63f,1.56f,2.02f),skin(.63f,1.56f,2.02f),skin(.63f,.44f,2.02f),skin(-.63f,.44f,2.02f),h(101221),1);
    panel(.58f,1.23f,1.87f,.79f,.61f,h(853322),h(1a1420));
    panel(.628f,.38f,2.15f,.61f,.34f,h(1f2b33),h(080c14));
    panel(.645f,1.64f,2.16f,1.63f,.55f,h(172330),h(0c1118));
    panel(.661f,1.72f,2.09f,1.48f,.98f,h(2b5968),h(182438));
    panel(.648f,.71f,1.59f,.64f,.493f,h(19232a),h(35474b));
    panel(.648f,.29f,2.19f,.464f,.442f,h(aaa283),h(7b7766));
    panel(.655f,1.65f,2.18f,.779f,.734f,yellow,h(bb6a16));
    panel(.644f,1.972f,2.12f,.702f,.543f,h(9f2117),h(520d12));
    for(int i=0;i<3;i++){
        float q=.40f+i*.625f;
        pole(skin(.635f,.576f,q),skin(.607f,1.543f,q+.091f),z*.026f,h(141a1e),h(b19763));
    }
    // Passenger canopy side with sewn seams.
    panel(.624f,.586f,2.121f,1.735f,1.451f,h(f8b121),h(a85d0c));
    line(skin(.629f,1.724f,.581f),skin(.629f,1.724f,2.121f),z*.027f,yellow,1);
    for(int i=0;i<4;i++){
        float d=.723f+i*.409f;
        line(skin(.628f,1.727f,d),skin(.628f,1.463f,d-.047f),z*.008f,h(996211),.7f);
    }
    wheel(0,0,turn,1);
    // Fork and rounded yellow front mudguard.
    for(int s=-1;s<=1;s+=2)pole(tire(0,0,0,s*.106f,turn,0),skin(s*.106f,.697f,.007f),.034f*z,black,edge0);
    for(int i=0;i<24;i++){
        float a=.16f+2.49f*i/24,b=a+2.49f/24;
        P a1=tire(0,0,a,-.126f,turn,.282f),a2=tire(0,0,a,.126f,turn,.282f);
        P b1=tire(0,0,b,-.126f,turn,.282f),b2=tire(0,0,b,.126f,turn,.282f);
        C c=mix(h(7a420e),h(fcb924),sinf(a));
        quad(a1,a2,b2,b1,c*.8f,c,c,c*.8f,1);
        line(a2,b2,.015f*z,h(ffcf5f),.9f);
    }
    // Front apron, bonnet and curved windshield.
    strip(.38f,.465f,.17f,.09f,h(0a1116),h(192631));
    strip(.445f,.526f,.121f,.018f,h(0b1116),h(131825));
    strip(.526f,.859f,.018f,-.019f,h(161b23),h(0c1520));
    strip(.858f,.989f,-.019f,.054f,h(965611),h(f5b516));
    strip(.986f,1.528f,.056f,.312f,h(192739),h(152134));
    driver(z*(cab.z/(cab.z+.54f)));
    strip(.858f,.989f,-.019f,.054f,h(965611),h(f5b516));
    repeat(i,26){
        float u=(i-13)/14.f,k=u+1/14.f;
        P a=bow(u,1.007f,.054f),b=bow(k,1.007f,.054f),c=bow(k,1.476f,.29f),d=bow(u,1.476f,.29f);
        C tint=mix(h(26526b),h(62878b),sq(cosf(u*6)));
        quad(a,b,c,d,h(11334a),h(163d56),tint,tint,.43f);
    }
    // Wiper, glass drops and canopy valance.
    repeat(i,183){
        unsigned j=i*3937;
        float u=(rnd(j+3)-.5f)*1.74f,y=1.026f+.43f*frac(rnd(j)+t*.24f);
        P p=bow(u,y,.06f+(y-1)*.487f);
        line(p,p+p2(0,.017f*z),.0034f*z,h(b3d1d1),.39f);
    }
    float swing=.32f+.51f*sinf(5.81f*t);
    P w=bow(.26f,1.013f,.042f),s=bow(swing-.34f,1.286f,.165f);
    pole(w,s,z*.011f,black,h(8b9e99));
    P blade=unit(perp(s-w))*(.201f*z);
    line(s-blade,s+blade,z*.015f,black,1);
    for(int side=-1;side<=1;side+=2){
        pole(bow(.908f*side,1.006f,.057f),bow(.908f*side,1.492f,.298f),.061f*z,black,h(69858e));
        P v=skin(.772f*side,1.28f,.244f);
        pole(bow(side,1.053f,.059f),v,.017f*z,h(17191e),h(9e9260));
        ellipse(v,p2(.063f,.099f)*z,h(0a121a),1,0);
        ellipse(v+p2(.006f,-.001f)*z,p2(.047f,.078f)*z,h(516c75),1,0);
        P p=bow(.81f*side,.731f,-.022f);
        ellipse(p,p2(.067f,.041f)*z,h(642419),1,0);
        light(p,.034f*z,gold,side==1?.79f:.31f);
    }
    strip(1.463f,1.511f,.262f,.224f,h(291d1a),h(704415));
    strip(1.51f,1.694f,.224f,.248f,h(e0880e),h(fbc429));
    strip(1.693f,1.766f,.249f,.34f,h(fac432),h(ffdd63));
    strip(1.52f,1.531f,.219f,.221f,h(ffdc59),h(8c530e));
    // A wet seam catches the lamps along the roof and door.
    for(int side=-1;side<=1;side+=2){
        P a=skin(.616f*side,.92f,.426f);
        P b=skin(.616f*side,1.47f,.674f);
        P c=skin(.632f*side,1.69f,.665f);
        line(a,b,z*.019f,h(111820),1);
        if(side>0)line(b,c,z*.019f,h(bb770d),1);
    }
    line(skin(.632f,1.473f,.64f),skin(.632f,1.473f,2.11f),z*.012f,h(251f1b),1);
    line(skin(.652f,.424f,.411f),skin(.652f,.424f,2.14f),z*.014f,h(5b6867),1);
    P marker=skin(0,1.738f,.325f);
    line(marker,skin(0,1.71f,.351f),.069f*z,h(211915),1);
    ellipse(marker,p2(.114f,.048f)*z,h(332518),1,0);
    ellipse(marker,p2(.087f,.028f)*z,h(df9718),1,0);
    // Headlamp, indicators, grille strips and trim.
    for(int j=0;j<4;j++){
        float y=.548f+.041f*j;
        for(int u=-1;u<=1;u+=2){
            line(bow(u*.28f,y,-.014f),bow(u*.703f,y,-.02f),.0107f*z,h(676457),.94f);
        }
    }
    P p=skin(0,.755f,-.154f);
    if(!reflection)lamp=p;
    float size=z*.112f;
    disk(p,size*1.37f,h(040b13),1);
    disk(p,size*1.21f,h(93978a),1);
    disk(p,size*1.12f,h(342819),1);
    disk(p,size,h(fff7c8),1);
    light(p,size*.89f,bulb,1.09f);
    halo(p,p2(.51f,.013f)*z,bulb,.36f);
    halo(p,p2(.018f,.28f)*z,bulb,.18f);
}
static void rain(int front){
    int count=front?3010:6170;
    repeat(i,count){
        unsigned k=i*107+131*front;
        float z=rnd(k+2);
        float speed=(front?1279:724)+1030*z;
        float a=t*speed+rnd(k+6)*1500;
        float y=1500*frac(a/1500)-177;
        float x=2460*frac(rnd(k+3)-.137f*t*speed/2460)-270;
        float len=(front?19:11)+z*z*(front?75:31);
        float q=front?1.44f:.75f;
        float l=.071f+.253f*rnd(k+1);
        P p=p2(x,y),r=p+p2(-.137f*len,len);
        C c=mix(h(6b97ac),h(b3ced4),z);
        if(x>897&&y>246&&y<989)c=mix(c,h(ffcd83),.65f);
        line(p,r,q*(.57f+.86f*z),c,l);
    }
}
static void road(void){
    Film normal=frame;
    frame=film(W,H);
    int y0=(int)(vy*S);
    for(int y=y0;y<H;y++)for(int x=0;x<W;x++){
        float a=(x+.5f)*I,b=(y+.5f)*I;
        float v=2*curb(a)-b;
        pixel(frame,x,y)=fetch(normal,x,v*S);
    }
    rickshaw(1);
    Film mirror=frame;frame=normal;mirrored=0;
    P hit=drive(4);
    P origin=camera(hit.x,0,hit.y);
    float dt=t-4;
    float lampX=vx+fl*cab.x/cab.z;
    for(int y=y0;y<H;y++)for(int x=0;x<W;x++){
        float a=(x+.5f)*I,b=(y+.5f)*I;
        float start=curb(a)+3.6f*sinf(a*.061f)+2*noise(a*.19f,t);
        if(b<start)continue;
        float depth=(b-start)/496;
        float m=oct(.017f*a,.117f*b+1.45f*t);
        float n=oct(a*.054f+.83f*t,b*.196f+m*1.54f);
        float g=noise(a*.013f+t*.83f,b*.029f+m*.26f);
        float ring=0;
        if(dt>0){
            P dir=(p2(a,b)-origin)*p2(.82f,2.56f);
            float d=mag(dir)+m*21;
            float q=d-612*dt;
            ring=sinf(q*.079f)*ss(54,-21,q)*ss(-513,-172,q)*ss(2.39f,.13f,dt);
        }
        float amp=(.26f+.77f*ss(0,.83f,depth));
        float u=(m-.5f)*36+(n-.5f)*25+(g-.5f)*49+ring*44;
        float v=(m-.5f)*89+(n-.5f)*53+(g-.5f)*116+ring*65;
        P p=p2(a+u*amp,b+v*amp)*S;
        C c=fetch(mirror,p.x,p.y)*.69f+.18f*fetch(mirror,p.x+4*S,p.y+14*S)+.13f*fetch(mirror,p.x-4*S,p.y-9*S);
        float gloss=.56f+.44f*g;
        c=mix(h(0c2235),c,gloss*(.86f-.07f*depth));
        c+=h(426d88)*(.22f*m+.145f*g);
        c+=h(5489a8)*(.24f*ss(.54f,.81f,n)+.32f*ss(.22f,.84f,ring));
        float beam=expf(-sq((a-lampX+u*1.57f)/(19+129*depth)));
        float fade=ss(vy+fl*lens/cab.z-13,vy+fl*lens/cab.z+58,b);
        c+=bulb*fade*beam*(.16f+.85f*ss(.25f,.78f,m))*(.35f+.47f*n);
        float tireScale=fl/cab.z;
        float contact=vy+lens*tireScale;
        float shade=expf(-sq((a-lampX)/(.76f*tireScale))-sq((b-contact+24)/(.21f*tireScale)));
        float contactShade=expf(-sq((a-lampX)/(.19f*tireScale))-sq((b-contact)/(.039f*tireScale)));
        c*=1-.51f*shade-.31f*contactShade;
        pixel(frame,x,y)=c;
    }
    release(mirror);
    repeat(i,2200){
        unsigned k=i*613;
        float x=1920*rnd(k+179),y=curb(x)+494*rnd(k+5);
        if(y>1108)continue;
        float z=(y-494)/537;
        float a=frac(rnd(k+6)+t*(1.36f+.67f*rnd(k)));
        float r=(2+39*a)*z;
        C color=x<919?h(85aebe):h(d6b789);
        P p=p2(x,y);
        float alpha=.38f*ss(1,.08f,a);
        if(i%2==0){
            path(p-p2(r,0),p-p2(r,3.1f*r*.12f),p+p2(r,-r*.32f),p+p2(r,0),.93f,color,alpha);
            path(p-p2(r,0),p+p2(-r,.29f*r),p+p2(r,.31f*r),p+p2(r,0),.89f,color,alpha*.73f);
        }
        if(a<.43f){
            float e=33*z*sqrtf(a)*ss(.43f,.18f,a);
            P q=p-p2(e*.33f,e);
            line(p,q,1.17f*z,color,.53f*ss(.43f,0,a));
            gem(q,1.24f*z,color,.54f);
        }
        if(i%4==1)halo(p,p2(28,2.5f)*z,color,alpha*.82f);
    }
}
static P sheetPoint(float time,float s,float f,float level,int side,int layer){
    float hit=4+.024f*layer+.29f*f;
    float age=time-hit;
    if(age<0)age=0;
    P car=drive(hit);
    float force=ss(-.16f,.38f,s)*ss(1.17f,.63f,s);
    float wobble=.34f*sinf(s*32+3*layer+3.8f*f)+.28f*sinf(83*s+f*9)+.74f*(noise(21*s+f*5,layer)-.41f);
    float height=1.12f+2.21f*force+.98f*wobble+.049f*layer;
    float dx=side*(1.31f+3.16f*s+1.39f*f+layer*.27f+.27f*wobble);
    float x=car.x-.85f*age+side*.04f+dx*age;
    float z=car.y+(.63f-2.29f*s+f)*age;
    float y=level*age*(height+1.09f*(1-f)-4.91f*age);
    return camera(x,fmaxf(.001f,y),z);
}
static void splash(void){
    if(t<4||t>5.45f)return;
    for(int side=-1;side<=1;side+=2){
        for(int n=0;n<3;n++){
            for(int row=0;row<8;row++)for(int j=0;j<72;j++){
                float s=j/72.f,u=(j+1)/72.f,v=row/8.f,w=(row+1)/8.f;
                float age=t-4-.024f*n-.29f*v;
                if(age<0||age>.85f)continue;
                P p=sheetPoint(t,s,v,1,side,n),q=sheetPoint(t,u,v,1,side,n);
                P b=sheetPoint(t,u,w,1,side,n),a=sheetPoint(t,s,w,1,side,n);
                float strength=ss(.86f,.17f,age)*ss(0,.09f,age);
                float f=noise(s*19+v*4,n+.19f);
                C c=mix(h(3d7793),h(d8eced),f);
                if(side>0)c=mix(c,h(f5cd8b),.44f);
                quad(p,q,b,a,c,.85f*c,.63f*c,.49f*c,(.036f+.19f*f)*strength);
                line(p,q,1.23f,c,.19f*strength);
                if(row==0||j%7==2)line(p,a,1.34f,c,.22f*strength);
                if(!row){
                    P d=sheetPoint(t,s,v,.05f,side,n),e=sheetPoint(t,u,v,.05f,side,n);
                    quad(d,e,q,p,c*.59f,c*.79f,c,c,.073f*strength);
                }
            }
        }
    }
    repeat(i,12600){
        unsigned k=i*683;
        int side=i%2?1:-1;
        float born=4+.341f*sq(rnd(k+9));
        float age=t-born;
        if(age<0||age>1.16f)continue;
        P car=drive(born);
        float vx=side*(.39f+4.59f*rnd(k+1))-.67f;
        float vz=rnd(k+2)*3.39f-2.36f;
        float v=1.13f+3.71f*rnd(k+3);
        float y=age*(v-4.9f*age);
        if(y<0)continue;
        P p=camera(car.x+vx*age,y,car.y+vz*age);
        P q=camera(car.x+vx*(age+.006f),y+.006f*(v-9.8f*age),car.y+vz*(age+.006f));
        C c=mix(h(8baec6),h(ffe1ae),sat(.18f+side*.25f+.57f*rnd(k+4)));
        float a=.135f+.67f*rnd(k+5),r=.55f+2.92f*cube(rnd(k+7));
        line(p,q,r,c,a);gem(p,.76f*r,c,a*.4f);
        if(i%24==0)halo(p,p2(53,52),c,.036f);
    }
}
static void grade(void){
    Film a=halfFilm(frame);
    each(a){
        C c=pixel(a,x,y);
        pixel(a,x,y)=c*ss(.37f,1.07f,luma(c));
    }
    Film b=halfFilm(a),c=halfFilm(b),d=halfFilm(c),e=halfFilm(d),f=halfFilm(e);
    each(frame){
        P p=(p2(x,y)+.5f)*I;
        C glint=level(b,x,y,4)*.127f+level(d,x,y,16)*.19f+level(f,x,y,64)*.28f;
        C col=pixel(frame,x,y)+glint;
        float fall=1-.237f*(sq((p.x-938)/1158)+sq((p.y-540)/750));
        col=col*fall+rgb(.012f,.018f,.031f);
        repeat(i,3)if(col[i]>.68f)col[i]=.68f+.347f*(1-expf(-3.01f*(col[i]-.68f)));
        col+=(rand2(x,y)-.5f)*.032f;
        pixel(frame,x,y)=col;
    }
    release(a);release(b);release(c);release(d);release(e);release(f);
}
static void render(float time){
    t=time;
    P pos=drive(t),v=drive(t-.01f)-drive(t+.01f),dir=drive(t-.18f)-drive(t-.16f);
    roadAngle=atan2f(v.x,v.y);
    cab=(Pose){pos.x,pos.y,atan2f(dir.x,dir.y)};
    leanCab=.016f*sinf(t*4.4f)+.092f*ss(3.73f,4.42f,t);
    suspension=.009f*sinf(9.82f*t)+.008f*cosf(12.3f*t)-.046f*expf(-sq((t-4.08f)*13))+.022f*expf(-sq((t-4.23f)*11));
    mirrored=0;
    street();
    halo(p2(799,490),p2(608,624),h(77a6ca),.193f);
    rain(0);road();rickshaw(0);splash();rain(1);grade();
}
