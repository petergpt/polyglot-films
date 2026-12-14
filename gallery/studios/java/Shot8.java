import static java.lang.Math.*;

/** Liftoff from the equatorial port at the end of the blue hour. */
final class Shot8 extends Weather {
    static final int FROST=0xf3efe4,CHAR=0x171924,ORANGE=0xf55b1e,BEACON=0xff3111,ALLIUM=0x8aa6ec;
    double height,fire,throttle,open;
    final V disc=v(.61,.503,.72).unit();
    @Override void scene(){
        coarseCloud=true;
        open=sm(.05,.295,t);
        fire=sm(.126,.238,t);
        throttle=sm(.172,.403,t);
        height=6.3+147*sq(max(0,t-.224));
        double az=-.415+.715*t;
        double range=58-17*sm(.42,.94,t);
        double shake=.066*fire*(1-sm(.51,.95,t));
        V pos=v(sin(az)*range,4.27+26.9*sm(.21,.94,t),-cos(az)*range);
        view(pos,v(shake*sin(187*t),height+19+shake*cos(225*t)-5*sm(.5,.91,t),0),
                72.1-21.1*sm(.58,1,t),(.023*sin(6*t)-.206*sm(.41,.93,t)),v(-.75,.34,-.25));
        palette(0x111338,0xe76d4a,0xffb579,0xbfd3ff,0xe16b35,0x8f506a,790);
        hazeStart=44;fill=.56;bounce=.31+.28*fire;key=1.13;bloom=.42;contrast=1.12;chroma=1.10;vignette=.63;
        backdrop();stars();
        if(t<.87)port();
        T vehicle=I.to(0,height,0).rz(PI*.5-.021*throttle);
        casts(vehicle.p(20,0,0),25,()->rocket(vehicle));
        cloud();
    }
    @Override int sky(double x,double y,double z,int px,int py){
        double u=x*.72+z*.39;
        int c=blend(hdr(0x101032,1),hdr(0x70467b,1),sm(.86,.05,y));
        c=blend(c,hdr(0xf88851,1),sm(.31,-.041,y));
        double f=fb(u*169+9*t,342*y)+.2*fb(u*451,y*830);
        c=add(c,0xdeb6ed,sm(.43,.81,f)*sm(.87,.11,y)*.29);
        double a=x*disc.x+y*disc.y+z*disc.z;
        double r=.136;
        double d2=2*(1-a);
        if(d2<r*r){
            double d=sqrt(r*r-d2);
            V n=v(x-disc.x,y-disc.y,z-disc.z).ma(disc,-d).unit();
            double grain=fb(71*n.x,79*n.y)+.29*fb(n.x*376,n.y*376);
            double s=sat(-.79*n.x+.34*n.y-.181*n.z);
            double hills=fb(n.x*38-n.z*5,37*n.y-n.z*37);
            double rill=fb(n.x*251+291,n.y*154+91*n.z);
            grain+=(hills-.51)*.94+(rill-.5)*.31;
            int moon=blend(hdr(0x4a3c6d,1),hdr(0xffb58f,.49+.58*grain),sm(-.1,.46,s));
            c=blend(c,moon,sm(r*r,r*r-.00031,d2));
        }
        return add(c,0xfe8887,.071/(1+d2*21));
    }
    void stars(){
        for(int i=0;i<1603;i++){
            V dir=v(2*rnd(11*i)-1,1.36*rnd(i+41)+.13,rnd(i+871)+.14).unit();
            if(dir.dot(disc)>.9908)continue;
            double r=.41+1.08*rnd(441+i);
            sprite(eye.ma(dir,870),r,r,0xd7c3fc,.71*sm(.31,.7,dir.y),0,i);
        }
    }
    void port(){
        for(int i=0;i<83;i++){
            T b=I.to(-241+6.8*i,-12.8,82+81*rnd(i+19));
            double y=26+15*rnd(i+4);
            box(b,6.41,y,9,0x212236,MATTE);
            for(int k=0;k<10;k++){
                line(b.p(-2.9,y*.5-.81*k,-4.57),b.p(2.9,y*.5-.81*k,-4.57),.19,k%3==0?0xe89066:0xe66946,.27+.82*rnd(i*12+k));
            }
            if(i%5==0){
                rod(b.o,b.p(0,y*.98,0),.14,CHAR,MATTE,6);
                flash(b.p(0,y*.98,0),2.41,BEACON,1.34);
            }
        }
        box(I.to(0,-1.7,0),190,2.4,162,0x292033,MATTE);
        box(I.to(0,1.14,0),23,3.35,16,0x303345,METAL);
        for(int s:new int[]{-1,1}){
            for(int j=-1;j<=1;j++){
                T a=I.to(18*s,.64,9*j);
                cyl(a.rz(PI/2),6.6,3.77,ALUM,METAL,19);
                ball(a.to(0,3.28,0),3.77,1.56,3.77,ALUM,METAL,7,18);
                for(int n=0;n<4;n++)ring(a.to(0,n+.3,0).rz(PI/2),3.8,.061,CHAR,METAL,23,5);
            }
            for(int j=0;j<4;j++)rod(v(5*s,2.78,-9.5-j*.66),v(41*s,2.78,-9.5-j*.66),.174,j==0?RED:ALUM,METAL,7);
            for(int j=-8;j<=8;j++){
                T a=I.to(1.24*j,3.38,7.6*s);
                box(a,.082,1.36,.079,STEEL,METAL);
                if(j%3==0)bulb(a.to(0,.79,0),.107,AMBER,1.2);
            }
        }
        // Stage supports close against the skirt, then pivot clear at ignition.
        for(int i=0;i<8;i++){
            T station=I.ry(i*PI*.25);
            T hinge=station.to(4.89,3.22,0).rz(-1.23*sm(.162,.289,t));
            box(station.to(4.91,3.11,0),1.83,.92,1.58,CHAR,METAL);
            beam(hinge,O,v(-2.45,4.35,0),.71,.92,0x543f42,METAL);
            beam(hinge,v(.38,0,0),v(-2.39,3.41,0),.19,.69,ORANGE,METAL);
            box(hinge.to(-2.42,4.32,0),1.18,.53,.92,CHAR,METAL);
            for(int k=0;k<5;k++)box(hinge.to(-.46*k,.77*k+.3,0).rz(.54),.92,.112,1.13,0x8d5126,METAL);
            bulb(station.to(5.99,3.31,0),.118,ORANGE,1.08);
        }
        for(int i=-12;i<=12;i++){
            double x=3.19*i;
            T yard=I.to(x,1.39,-13.12);
            box(yard,.143,2.83,.15,CHAR,METAL);
            for(int k=0;k<3;k++)wire(yard,v(0,k*.67,0),v(3.19,k*.67,0),.11,0x202234);
            if(i%3==0)bulb(yard.to(0,1.42,0),.132,0xff5533,.79);
        }
        tower(-11,3,48,true);
        tower(18.7,12.41,32,false);
        tower(-25,-8,24,false);
        tower(35,-5,18,false);
    }
    void tower(double x,double z,int h,boolean major){
        T g=I.to(x,0,z);
        double side=major?1.94:1.12;
        for(int i:new int[]{-1,1})for(int j:new int[]{-1,1}){
            T tr=g.to(i*side,0,j*side);
            box(tr.to(0,h*.5,0),.31,h,.31,0x332740,METAL);
            if(j==-1&&major)rod(tr.o,tr.p(0,h,0),.17,0xc45235,METAL,7);
            for(int k=0;k<h;k+=4){
                int c=((k/8)%2==0)?0x504050:0x883627;
                if(i<0)beam(tr,v(0,k,0),v(2*side,k+4,0),.18,.16,c,METAL);
                if(j<0)beam(tr,v(0,k+4,0),v(0,k,2*side),.18,.16,c,METAL);
            }
        }
        for(int j=0;j<h;j+=4){
            box(g.to(0,j,0),side*2.39,.29,side*2.4,STEEL,METAL);
            if(major){
                for(int k=0;k<6;k++){
                    box(g.to(-1.62+.68*k,j+.47,-2.25),.06,.91,.06,ALUM,METAL);
                    line(g.p(-2.18,j+.82,-2.25),g.p(2.18,j+.82,-2.25),.092,0xda8458);
                }
                box(g.to(-1.51,j+1.99,0),.55,3.92,1.77,0x67333e,METAL);
            }
            if(j%12==4){
                box(g.to(0,j+.74,0),side*1.87,1.74,side*1.79,0x4a4352,PAINT);
                box(g.to(0,j+1,-side*.93),side*1.76,.48,.13,0xffb546,EMIT);
                flare(g.p(0,j+1,-side*1.13),3,AMBER,.83);
            }
        }
        if(major){
            for(int j=0;j<4;j++){
                double y=12+9*j;
                T arm=g.to(1.71,y,-.57).ry(-1.26*sm(.03+.018*j,.224+.027*j,t));
                box(arm.to(3.5,0,0),7.1,.29,1.78,0x67312c,METAL);
                for(int sign:new int[]{-1,1}){
                    strut(arm,v(-.23,1.21,.74*sign),v(6.98,1.21,.74*sign),.083,GOLD,METAL);
                    for(int k=0;k<7;k++){
                        wire(arm,v(k,0,.74*sign),v(k+1,1.2,.74*sign),.106,0xbf6f44);
                        wire(arm,v(k,1.2,.74*sign),v(k+1,0,.74*sign),.101,0x865846);
                    }
                }
                bulb(arm.to(6.87,1.41,-.73),.15,BEACON,1.41);
                cable(arm.p(.38,-.14,0),arm.p(6.64,-.14,0),v(0,-1.48,0),.112,CHAR,12);
            }
        }
        strut(g,v(0,h-3,0),v(0,h+4.71,0),.16,STEEL,METAL);
        bulb(g.to(0,h+4.71,0),.24,BEACON,1.17+bell(fract(t*5),.41,.12)*1.71);
    }
    void rocket(T s){
        // Vehicle axis is local X and aligns vertically on the pad.
        lathe(s,FROST,ENAMEL,58,1.21,2.09,2.25,2.64,18.5,2.64,19.3,2.53,26.19,2.53,27.04,2.72,34,2.72,37.3,2.27,40.19,1.15,41.8,.17,42,0);
        for(double q:new double[]{3.61,4.23,16.3,17.41,18.71,24.64,26.57}){
            double r=q<18.6?2.66:q>25?2.68:2.55;
            cyl(s.to(q,0,0),q==17.41?1.72:.21,r,CHAR,PAINT,51);
        }
        cylinderMark(s,29.2,2.739,1.08,ORANGE);
        cylinderMark(s,30.11,2.741,.22,CHAR);
        for(int i=0;i<6;i++){
            T q=s.rx(i*TAU/6);
            box(q.to(11.38,2.647,0),12.4,.18,.23,ALUM,METAL);
            box(q.to(16.63,2.76,0),1.91,.22,.49,CHAR,METAL);
            for(int j=0;j<9;j++)box(q.to(20.3+.32*j,2.549,0),.086,.111,.54,0x9fabb9,METAL);
            for(int k=0;k<8;k++)box(q.to(4.73+k*1.31,2.707,.187),.13,.107,.61,0x9f9e9e,METAL);
            if(i%2==1){
                T badge=q.to(32.33,2.73,0).rz(PI/2);
                cyl(badge,.131,1.12,CHAR,ENAMEL,25);
                ring(badge.to(.081,0,0),1.07,.061,ORANGE,METAL,28,6);
                face(badge,v(.112,-.82,0),v(.112,.61,-.41),v(.112,.17,0),v(.112,.61,.41),FROST,PAINT);
            }
        }
        for(int j=0;j<22;j++){
            T band=s.to(24.13,0,0).rx(TAU*j/22);
            box(band.to(0,2.539,.0),.75,.084,.714,j%2==1?CHAR:FROST,PAINT);
        }
        for(int j=0;j<8;j++)ring(s.to(5.44+1.34*j,0,0),2.658,.036,0xc1c2c2,METAL,42,5);
        for(int side:new int[]{-1,1}){
            T q=s.to(0,side*4.03,0);
            lathe(q,0xe5d3b8,PAINT,26,1.09,.94,2.37,1.29,21.81,1.29,23.92,.98,26.02,.25,26.24,0);
            cylinderMark(q,4.06,1.305,1.91,CHAR);cylinderMark(q,20.94,1.31,.91,ORANGE);
            for(int j=0;j<9;j++)ring(q.to(6.06+j*1.64,0,0),1.29,.049,STEEL,METAL,24,5);
            for(int j=-1;j<=1;j++)box(q.to(10.51,j*.41,-1.29),12.17,.09,.112,0xbca894,METAL);
            box(q.to(19,-side*1.34,0),1.67,1.06,.73,CHAR,METAL);
            box(q.to(3.3,-side*1.34,0),1.67,1.06,.73,CHAR,METAL);
            foil(q.to(4,0,0).rx(-side*PI/2),2.75,6.1,1.43,2.44,0,.056,ORANGE,PAINT,7);
            engine(q,side,1.07);
        }
        cyl(s.to(1.17,0,0),.52,2.35,0x4b4f54,METAL);
        for(int j=0;j<5;j++)engine(s.rx(j*TAU/5).to(0,1.31,0),j+12,.79);
    }
    void cylinderMark(T q,double x,double r,double w,int c){curve(q,x-w*.5,r,x+w*.5,r,c,PAINT,52);}
    void engine(T s,int k,double scale){
        T q=s.scale(scale);
        lathe(q,CHAR,METAL,20,-.38,.86,.31,.51,.54,.39,1.47,.49);
        ring(q.to(-.39,0,0),.86,.073,STEEL,METAL,22,6);
        if(inLight||fire<.01)return;
        flare(q.p(-.68,0,0),5.86,0xff7336,fire*1.22);
        double len=(4.2+throttle*17.72)*fire*(.97+.058*sin(147*t+k));
        for(int i=0;i<30;i++){
            double f=i/30.;
            double q0=.59+.56*sq(cos(21*f-9*t));
            V a=q.p(-.51-len*f,.116*sin(82*t+i+k),.16*cos(57*t+i));
            int tint=mix(0xffc676,0xf8390a,sm(.038,.67,f));
            double r=scale*(1.11+.99*f);
            sprite(a,r,r*1.72,tint,fire*q0*(1-f)*1.54,0,i);
            if(i%3==0)sprite(a,r*3,r*3,0xff6222,fire*.078*(1-f),0,i);
        }
    }
    void cloud(){
        for(int j=0;j<158;j++){
            double theta=j*2.4;
            double age=fract(rnd(j+21)+t*.59),y=age*12.34;
            double phase=sm(.31,.049,t);
            if(phase>0)puff(v(-2+sin(theta)*3-age*2.2,24+y,cos(theta)*3.1),.79+1.71*age,1.16+age,0xc4c1d3,.25*phase*sin(PI*age),j);
            double a=t-.154-rnd(j+17)*.64;
            if(a<0||t>.8)continue;
            double r=3.41+53.1*a*rnd(j+4);
            double size=1.39+a*19.37;
            V p=v(cos(theta)*r-5*a,2.88+28*sq(a)+4*rnd(j+111),sin(theta)*r);
            int c=mix(0xffad6e,0x584861,sm(.05,.389,a));
            puff(p,size*1.31,size,c,.87*sm(0,.08,a)*sm(.8,.67,t),j);
        }
        for(int i=0;i<49;i++){
            double age=fract(2.47*t+rnd(i+27));
            double y=height-6.3-43*age;
            if(y<0)continue;
            double r=3.78+6*age;
            V p=v(cos(i*1.68)*r*.74,y,sin(i*1.68)*r*.69);
            int c=mix(0xff8736,0xafa4bb,sm(0,.6,age));
            puff(p,r*.76,r,c,.33*sin(PI*age),i);
        }
        for(int j=0;j<329;j++){
            double a=fract(rnd(j+81)+t*2.65);
            V p=v((rnd(j)-.5)*(3.3+21*a),height-32*a,(rnd(j+17)-.5)*13);
            sprite(p,.071,.173,AMBER,fire*(1-a),0,j);
        }
    }
}
