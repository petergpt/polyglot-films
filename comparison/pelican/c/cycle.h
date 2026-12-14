// The Rosso touring frame. All lengths share world units with the rider.
// The two circles of the chain share external tangents, with integral pitch.
#define RED rgb(0xcf101b)
#define REDHI rgb(0xf12320)
#define WINE rgb(0x811a1a)
#define GOLD rgb(0xffbd5b)
#define BRASS rgb(0xc6813f)
#define SILVER rgb(0xd7dce0)
#define INK rgb(0x19212a)
#define LEATHER rgb(0x8b3920)
#define WHITEWALL rgb(0xffdfae)
#define WR .62f
#define GEAR (.183f)
#define COG (GEAR*21.f/40.f)
#define BB V(-.168,.62,0)
#define REAR V(-1.064,.62,0)
#define FRONT V(1.064,.62,0)
#define SEAT V(-.425,1.217,0)
#define STEER V(.747,1.258,0)
#define TUBE V(.815,1.047,0)
static inline P roll(f a){return X*cosf(a)-Y*sinf(a);}
static inline P pedal(int s){return BB+roll(phase)*(.267f*s)+Z*(.293f*s);}
static inline f foot_tilt(int s){return .053f-.135f*s*sinf(phase+.38f)+.065f*excite;}
static void collar(P a,P b,f t,f span,f radius,P c,int m){
    P d=unit(b-a)*.5f*span,o=tint(a,b,t);
    rod(o-d,o+d,radius,c,m,18);
}
static void wheel(P hub,int front){
    f spin=travel/WR;
    Matrix base=model;
    model=pivot(base,hub,Z,-spin);
    // Moulded rubber, inset cord, buttercream sidewalls and aluminium channel.
    arc(hub,X,Y,.566,0,TAU,.054,.051,INK,RUBBER,152,20);
    for(int s=-1;s<=1;s+=2){
        arc(hub+s*.043f*Z,X,Y,.567,0,TAU,.032,.011,WHITEWALL,SATIN,146,12);
        tor(hub+s*.051f*Z,X,Y,.584,.00265f,rgb(0xb47238),HIDE,144,5);
        tor(hub+s*.037f*Z,X,Y,.537,.007,rgb(0x402f25),RUBBER,132,7);
    }
    tor(hub,X,Y,.524,.023,SILVER,STEEL,132,12);
    tor(hub,X,Y,.505,.009,BRASS,GILT,126,7);
    for(int s=-1;s<=1;s+=2)tor(hub+Z*(s*.024f),X,Y,.522,.006,RED,PAINT,132,6);
    int n=12;
    loop(i,n)for(int s=-1;s<=1;s+=2){
        f a=TAU*(i+(s>0?.5f:0))/n;
        P from=hub+Z*(.060f*s)+roll(a+((i&1)?.5f:-.5f))*.064f,to=hub+roll(a)*.509f;
        cone(from,to,.0036,.003,rgb(0x818f94),STEEL,5,0);
        cone(tint(from,to,.927f),to,.0046,.007,SILVER,STEEL,5,0);
        if(s>0&&i==(front?1:5)){
            P reflect=tint(from,to,.795f);
            P axis=unit(to-from),lateral=unit(cross(Z,axis)),upward=cross(axis,lateral);
            ell(reflect,axis*.017f,lateral*.040f,upward*.010f,GOLD,GILT,12);
            ell(reflect+Z*.005f,axis*.013f,lateral*.036f,upward*.009f,rgb(0xf88818),BEAK,12);
        }
    }
    P valve=hub+.502f*roll(.14f);rod(valve,valve-.050f*roll(.14f),.008,INK,RUBBER,7);
    ball(valve-.046f*roll(.14f),.0105f,GOLD,GILT,7);
    model=base;
    rod(hub-Z*.137f,hub+Z*.137f,.042,SILVER,STEEL,22);
    for(int s=-1;s<=1;s+=2){
        P dir=Z*s;
        rod(hub+dir*.044f,hub+dir*.068f,.073,SILVER,STEEL,26);
        tor(hub+dir*.064f,X,Y,.062,.011,GOLD,GILT,28,9);
        rod(hub+dir*.102f,hub+dir*.13f,.053,RED,PAINT,21);
        rod(hub+dir*.128f,hub+dir*.158f,.031,SILVER,STEEL,6);
        ball(hub+dir*.155f,.0195f,GOLD,GILT,10);
    }
    // Roll-formed mud guards with a raised brass bead.
    f a=front?.90f:.32f,b=front?2.89f:3.19f;
    arc(hub,X,Y,.679f,a,b,.019,.069,RED,PAINT,80,16);
    arc(hub+.060f*Z,X,Y,.683,a,b,.006,.006,GOLD,GILT,64,5);
    for(int s=-1;s<=1;s+=2){
        P dir=Z*s,p=hub+.112f*dir,q=hub+.671f*roll(-(front?1.05f:2.951f))+.050f*dir;
        rod(p,q,.009,SILVER,STEEL,7);ball(q,.016,GOLD,GILT,8);
    }
    if(!front){
        P lamp=hub+V(-.69,.068,0);
        egg(lamp,V(.034,.054,.040),GOLD,GILT,14);
        egg(lamp-X*.018f,V(.033,.043,.037),REDHI,PAINT,14);
    }
}
static void grips(void){
    P low=V(.722,1.35,0),high=V(.807,1.525,0),bar=V(.921,1.51,0);
    rod(TUBE,low,.032,SILVER,STEEL,18);
    rod(TUBE,STEER,.0615,RED,PAINT,22);
    collar(STEER,TUBE,.09,.029,.066,GOLD,GILT);
    collar(STEER,TUBE,.91,.028,.066,GOLD,GILT);
    collar(STEER,TUBE,.18,.006,.064,WHITEWALL,HIDE);
    collar(STEER,TUBE,.82,.006,.064,WHITEWALL,HIDE);
    collar(TUBE,low,.855,.041,.047,INK,STEEL);
    pipe3(low,low+V(-.011,.137,0),high-V(.122,0,0),bar,.027,.025,SILVER,STEEL,16,11);
    rod(bar-Z*.056f,bar+Z*.056f,.045,BRASS,GILT,17);
    for(int s=-1;s<=1;s+=2){
        P dir=s*Z;
        P p=bar+dir*.294f,q=p+V(-.143,.108,.0)+dir*.077f;
        pipe3(bar,bar+dir*.164f,p+V(.075,.031,0),q,.025,.024,SILVER,STEEL,18,10);
        P r=q+V(-.205,.023,0)+dir*.049f;
        rod(q,r,.0365,LEATHER,HIDE,16);
        loop(i,8)collar(q,r,.08f+i*.112f,.006,.038,rgb(0x632d1d),HIDE);
        collar(q,r,.005,.032,.040,GOLD,GILT);
        collar(q,r,.99,.019,.039,GOLD,GILT);
        ball(r,.032,BRASS,GILT,12);
        // Bowed lever, cable loops, brake bosses.
        P boss=q+dir*.03f-X*.024f;
        P toe=boss-X*.14f-Y*.041f+dir*.042f;
        pipe3(boss,boss-Y*.057f+dir*.024f,toe+X*.058f,toe,.011,.008,SILVER,STEEL,9,7);
        ball(toe,.012,SILVER,STEEL,7);
        P stop=s>0?V(.913,1.124,.079):V(-.464,1.126,-.073);
        pipe3(q,q+V(.452,-.083,0),s>0?V(1.20,1.37,.079):V(.59,1.083,-.175),stop,.005,.006,INK,RUBBER,28,6);
        ball(stop,.017,BRASS,GILT,10);
    }
    P bell=V(.886,1.572,.219);
    egg(bell,V(.061,.047,.061),GOLD,GILT,20);
    tor(bell-Y*.008f,X,Z,.058,.008,rgb(0x632d1d),GILT,24,7);
    ball(bell+.046f*Y,.01,INK,STEEL,8);
    // Chrome forward lamp with shell and fluted brass trim.
    P lamp=V(1.10,1.399,0),ax=unit(V(1,-.18,0));
    rod(V(.879,1.52,0),lamp,.019,BRASS,GILT,10);
    ell(lamp,ax*.115f,unit(cross(Z,ax))*.095f,.093f*Z,RED,PAINT,24);
    tor(lamp+ax*.06f,Z,cross(ax,Z),.082f,.014,GOLD,GILT,27,10);
    ell(lamp+ax*.073f,ax*.05f,unit(cross(Z,ax))*.076f,.076f*Z,rgb(0xffdfa2),GLASS,24);
}
static void seat(void){
    P o=V(-.515,1.45,0);
    rod(BB,o,.032,SILVER,STEEL,16);
    rod(BB,SEAT,.052,RED,PAINT,23);
    collar(BB,SEAT,.956,.025,.056,GOLD,GILT);
    collar(BB,SEAT,.902,.017,.054,WHITEWALL,HIDE);
    collar(BB,SEAT,.82,.008,.054,GOLD,GILT);
    for(int s=-1;s<=1;s+=2){
        P a=V(-.673,1.326,.097)*V(1,1,s),b=V(-.328,1.39,.045)*V(1,1,s);
        rod(a,b,.013,SILVER,STEEL,10);
        rod(V(-.498,1.34,0),a,.014,SILVER,STEEL,11);
        loop(i,4)tor(a+Y*(.022f*i),X,Z,.045,.0105,GOLD,GILT,13,5);
    }
    Ring rs[]={
        {o-.266f*X,.007f*Y,.01f*Z,LEATHER},
        {o+V(-.231,.006,0),.053f*Y,.163f*Z,LEATHER},
        {o-.105f*X,.068f*Y,.216f*Z,LEATHER},
        {o+V(.066,-.02,0),.057f*Y,.145f*Z,LEATHER},
        {o+V(.212,-.015,0),.045f*Y,.081f*Z,LEATHER},
        {o+V(.281,-.017,0),.01f*Y,.015f*Z,LEATHER}
    };
    shell(rs,LEN(rs),4,22,HIDE);
    for(int i=1;i<8;i++){Ring r=segment(rs,LEN(rs),i*.567f);ball(r.o+r.b,.011,GOLD,GILT,8);}
}
static void drive(void){
    P rear=REAR+Z*.153f,front=BB+Z*.153f;
    rod(BB-Z*.156f,BB+Z*.164f,.0785,RED,PAINT,24);
    rod(rear-Z*.015f,rear+Z*.012f,COG*.949f,rgb(0x465166),STEEL,32);
    tor(rear+Z*.014f,X,Y,.071,.008,GOLD,GILT,36,7);
    rod(front-Z*.018f,front+Z*.025f,.071,BRASS,GILT,23);
    arc(front,X,Y,.163f,0,TAU,.0155,.012,SILVER,STEEL,54,9);
    tor(front+Z*.012f,X,Y,.151,.006,GOLD,GILT,48,6);
    loop(i,40){
        P teeth=roll(phase+i*TAU/40);
        P p=front+.174f*teeth;
        box(p,.008f*teeth,.008f*cross(Z,teeth),.012f*Z,GOLD,GILT);
    }
    loop(i,5){
        P d=roll(phase+i*TAU/5+.29f),to=front+.160f*d;
        cone(front+.041f*d,to,.022,.012,SILVER,STEEL,8,0);
        ball(to+Z*.012f,.0105f,BRASS,GILT,9);
    }
    // A moving pin chain, including each return curve.
    f u=asinf((GEAR-COG)/(front.x-rear.x)),a=PI*.5f+u,b=PI*.5f-u;
    P ft=front+roll(-a)*GEAR,rt=rear+roll(-PI+b)*COG;
    f len=length(ft-rt),run=2*(len+a*GEAR+b*COG);
    int count=96;
    P chain[97];
    loop(i,count){
        f x=frac(i/(f)count+phase*GEAR/run)*run;
        if(x<len)chain[i]=tint(rt,ft,x/len);
        else if((x-=len)<2*a*GEAR)chain[i]=front+roll(-a+x/GEAR)*GEAR;
        else if((x-=2*a*GEAR)<len)chain[i]=tint(front+roll(a)*GEAR,rear+roll(PI-b)*COG,x/len);
        else chain[i]=rear+roll(PI-b+(x-len)/COG)*COG;
    }
    chain[count]=chain[0];
    loop(i,count){
        P p=chain[i],q=chain[i+1],d=unit(q-p);
        cone(p-.003f*d,q+.003f*d,.0108,.0108,(i&1)?INK:rgb(0x726255),STEEL,7,0);
        rod(p,p+.0135f*Z,.0062,GOLD,GILT,8);
        if(i<3)cone(p+Z*.012f,q+Z*.012f,.008,.008,BRASS,GILT,7,0);
    }
    for(int s=-1;s<=1;s+=2){
        P o=pedal(s),boss=BB+Z*(s*.201f),post=o-Z*(s*.092f);
        rod(boss,post,.0265,SILVER,STEEL,10);
        ball(post,.031,BRASS,GILT,12);
        rod(boss-Z*(s*.044f),boss+Z*(s*.016f),.045,SILVER,STEEL,14);
        rod(boss,boss+Z*(s*.022f),.028,GOLD,GILT,6);
        rod(post,o+Z*(s*.111f),.016,SILVER,STEEL,9);
        Matrix before=model;model=pivot(model,o,Z,foot_tilt(s));
        box(o,X*.108f,Y*.020f,Z*.103f,INK,RUBBER);
        box(o+Z*(s*.104f),X*.105f,Y*.012f,Z*.005f,GOLD,GILT);
        loop(k,4)box(o+X*(.052f*(k-1.5f))+Y*.021f,.008f*X,.005f*Y,.092f*Z,SILVER,STEEL);
        model=before;
    }
}
static void cycle(void){
    wheel(REAR,0);wheel(FRONT,1);
    seat();
    P d=STEER-SEAT;
    rod(SEAT,STEER,.044,REDHI,PAINT,21);
    pipe3(SEAT+.036f*Z,SEAT+d*.24f+.044f*Z,SEAT+d*.74f+.044f*Z,STEER+.036f*Z,.005,.005,GOLD,GILT,8,5);
    rod(BB,TUBE,.056,RED,PAINT,22);
    loop(i,2){
        f t=i?.818f:.15f;collar(BB,TUBE,t,.020,.058,GOLD,GILT);
        collar(BB,TUBE,t+.032f,.006,.058,WHITEWALL,HIDE);
        collar(SEAT,STEER,t,.015,.046,GOLD,GILT);
    }
    for(int s=-1;s<=1;s+=2){
        P o=REAR+.095f*s*Z;
        cone(o,SEAT,.018,.027,RED,PAINT,11,1);
        cone(o,BB+.068f*s*Z,.022,.029,RED,PAINT,11,1);
        collar(o,SEAT,.74,.03,.027,GOLD,GILT);
        P p=FRONT+.097f*s*Z,q=TUBE+.055f*s*Z;
        pipe3(q,q+V(.054,-.192,.046*s),p+V(-.131,.072,0),p,.039,.023,REDHI,PAINT,17,13);
        ball(q,.044,GOLD,GILT,14);
    }
    grips();drive();
}
