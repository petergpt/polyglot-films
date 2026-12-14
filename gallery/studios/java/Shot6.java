import static java.lang.Math.*;

/** A centimetre-scale pollination craft among the anthers. One unit here is one centimetre. */
final class Shot6 extends Weather {
    static final int JADE=0x0cd8ad,AZURE=0x0d5d92,BALTIC=0x075168,BRONZE=0xae6824;
    double touch,flare,pulse,liftOff;
    T receptacle;
    @Override void scene(){
        touch=sm(.11,.425,t)*sm(.88,.623,t);liftOff=sm(.646,1,t);
        flare=sm(.469,.539,t);pulse=bell(t,.536,.054);
        double drift=sin(9*t),phase=sin(PI*t);
        double hover=1-touch;
        V p=v(-1.12+.88*sm(.04,.42,t)+.92*liftOff,
                .697+hover*(.86+.268*sin(15*t))+liftOff*.13,.018+.31*drift*hover);
        T body=I.at(p).ry(.02+.26*sin(4*t)-.73*liftOff).rz(-.14*touch+.127*drift*hover).rx(.16*drift*hover);
        receptacle=I.to(.55,-.683-.071*touch,0).ry(.035*sin(7*t)).rz(.026*sin(11*t));
        V focus=v(-.97+.99*t,.97+.05*drift-.19*touch+.24*liftOff,0);
        view(v(2.95-4.27*t,3.31+.76*phase,-8.28+1.14*phase),focus,
             54.6+2.4*liftOff,(-10+16*t)*D,v(.43,.78,.33));
        palette(0x3278a3,0xffe4bd,0xffde9a,0xc5f5ff,0x83bcab,0x326650,161);
        fill=.643;bounce=.44;key=.91;chroma=1.12;contrast=1.12;vignette=.56;grain=1.23;bloom=.32;
        backdrop();bokeh();
        casts(v(.39,.17,0),4.6,()->{
            blossom(receptacle);
            mechanism(body);
        });
        wings(body);
        pollen();
    }
    @Override int sky(double x,double y,double z,int px,int py){
        double a=18*x+4*z+1.2*t,b=23*y+2*z;
        double n=noise(a,b)*.29+noise(a*.61,b*.57)*.33+noise(a*.22,b*.21)*.59;
        double d=sm(-.91,-.04,y)*.25;
        int bg=mix(0x001e21,0x317053,sm(.32,.98,n+d*.58));
        bg=mix(bg,0xaecc74,sm(.79,1.34,n+d));
        return add(hdr(bg,.94),0x737e4f,sm(.78,.05,abs(y+.17))*.39);
    }
    void bokeh(){
        for(int i=0;i<155;i++){
            double d=10+24*rnd(i+681);
            V p=v(d*(rnd(i+314)-.52),-d*(.01+.87*rnd(i+738))+.39*sin(t*3+i),d);
            double r=(.006+.043*rnd(i*14+15))*d;
            int c=i%3==1?0xffe9ad:i%3==2?0x70ddb8:0xd6ff8a;
            sprite(p,r,r,c,.058+.25*rnd(i+551),2,i);
            if(i%6==0)sprite(p,2*r,2*r,c,.22,0,i);
        }
    }
    V petal(double u,double v,double length,double bend){
        double a=pow(max(.001,sin(PI*max(0,min(1,u)))),.66)*(.66+.52*u);
        double d=length*u+.062;
        double r=.291*length*a;
        double h=bend*sq(u)-.31*u+.171*sq(v)*a+.015*cos(v*29+u*3)*a;
        return v(d,h,v*r);
    }
    void blossom(T g){
        T stem=g.to(0,-1.3,0).rz(PI/2);
        cyl(stem,2.57,.091,0x4f7127,VELVET,11);
        ball(g,.71,.39,.71,0xe9672f,VELVET,15,24);
        for(int i=0;i<22;i++){
            double k=rnd(913+i);
            double len=i<14?2.48+.34*k:1.64+.36*k;
            double bend=i<14?.57+.36*k:1.13+.26*k;
            bend+=.055*sin(9*t+i)-.075*flare;
            T leaf=g.ry(i*TAU/(i<14?14:8)+k*.13).to(0,i<14?0:.21,0);
            P[] last=new P[17];
            for(int j=0;j<=25;j++){
                double u=j/25.;
                P old=null,prev=null;
                for(int m=0;m<=16;m++){
                    double a=m/8.-1;
                    V local=petal(u,a,len,bend);
                    V dr=petal(u+.001,a,len,bend).sub(local),dw=petal(u,a+.001,len,bend).sub(local);
                    V n=leaf.n(dw.cross(dr));
                    int c=mix(0xfb6456,0xffe1bd,sm(.11,.72,u));
                    c=mix(c,0xec3e83,.83*sm(.64,1,u+.13*abs(a))+.12*sq(a));
                    c=shade(c,.831+.15*rnd(i*841+m)+.08*cos(m*3.51));
                    P p=point(leaf.p(local),n,c,SILK);
                    if(j>0&&m>0)quad(old,last[m],p,prev);
                    old=last[m];last[m]=prev=p;
                }
            }
            if(i%3!=2){
                double u=.446+.31*rnd(11+i);
                V dew=petal(u,.18,len,bend);
                T drip=leaf.to(dew).to(0,.043,0);
                dewDrop(drip,.037+.064*rnd(i*613+8));
            }
        }
        for(int i=0;i<96;i++){
            double theta=i*2.399963,r=.66*sqrt(i/96.);
            T f=g.ry(theta);
            V a=f.p(.43*r,.15,0),b=f.p(r,.72+.27*rnd(i+114)-.13*r-.061*touch+.106*pulse,0);
            int color=i%3==0?0xffa61f:0xffc343;
            rod(a,b,.014,0xffb923,SILK,5);
            ball(f.at(b),.054,.083,.041,color,i%4==0?EMIT:SILK,5,8);
        }
        if(!inLight)flare(g.p(0,.91,0),1.16,GOLD,1.87*pulse);
    }
    void dewDrop(T q,double r){
        P[] row=new P[24];
        for(int j=0;j<=13;j++){
            double a=PI*j/13;
            P prev=null,old=null;
            for(int k=0;k<24;k++){
                double b=TAU*k/23;
                V n=q.n(sin(a)*cos(b),cos(a),sin(a)*sin(b));
                V p=q.o.add(n.mul(r));
                V dir=eye.sub(p).unit();
                double e=abs(n.dot(dir));
                double g=pow(max(0,2*e*n.dot(sun)-dir.dot(sun)),19);
                double f=sat(.68-.74*n.y);
                int c=mix(0x783149,0xffdda0,f);
                c=mix(0x6fbfc1,c,sm(0,.46,e));
                P pt=raw(p,R(c)+373*g,G(c)+370*g,B(c)+383*g);
                if(j>0&&k>0)quad(old,row[k],pt,prev);
                old=row[k];prev=row[k]=pt;
            }
        }
        flash(q.o.ma(sun,.97*r),.97*r,0xffefce,.78);
    }
    void mechanism(T s){
        ball(s,.61,.37,.344,BALTIC,ENAMEL,18,26);
        ball(s.to(-.13,.116,0),.47,.307,.307,JADE,METAL,18,24);
        for(int j=-1;j<=1;j++)ring(s.to(.26*j,0,0),.36-.023*abs(j),.028,BRASS,METAL,29,6);
        // Linked tail sections, each a shell around a brass bearing.
        T tail=s.to(-.475,.012,0);
        for(int i=0;i<11;i++){
            double radius=.193-.0088*i;
            double bend=.044*sin(10*t+i*.43)+.013-abs(i-5)*.006;
            tail=tail.ry(.043*sin(i*.39+8*t)).rz(bend);
            ball(tail.to(-.122,0,0),.191,radius,radius,i%3==0?AZURE:JADE,ENAMEL,9,15);
            ring(tail.to(-.238,0,0),radius*.78,.014,BRASS,METAL,17,5);
            cyl(tail.to(-.245,0,0),.045,.728*radius,INK,PAINT,14);
            tail=tail.to(-.257,0,0);
        }
        for(int j:new int[]{-1,1}){
            foil(tail.to(0,0,.033*j).ry(-.43*j),.189*j,.19,.064,.166,.038,.109,GOLD,METAL,5);
        }
        bulb(tail.to(-.124,0,0),.078,ELECTRIC,.69+1.21*flare);
        T head=s.to(.559,-.023,0).rz(-.181*touch+.061*sin(8*t));
        ball(head,.289,.292,.344,0x112e33,ENAMEL,13,23);
        for(int sign:new int[]{-1,1}){
            T cog=s.to(-.101,.056,.34*sign).ry(-PI*.5*sign);
            cyl(cog,.091,.257,INK,PAINT,24);
            ring(cog.to(.055,0,0),.231,.023,GOLD,METAL);
            cyl(cog.to(.079,0,0),.052,.107,BRASS,ENAMEL,24);
            for(int j=0;j<10;j++){
                T tooth=cog.rx(j*TAU/10+t*5);
                box(tooth.to(.071,.151,0),.033,.121,.04,BRASS,METAL);
            }
            bulb(cog.to(.116,0,0),.056,ELECTRIC,.74+pulse);
            T ocular=head.to(.105,.089,.191*sign);
            ball(ocular,.242,.24,.233,0x17465e,GLASS,20,25);
            // Rows of tiny convex facets, staggered by half a column.
            for(int row=-8;row<=8;row++){
                double lat=row*.159;
                for(int k=-8;k<=15;k++){
                    double ang=(k+(row%2)*.5)*.184;
                    V n=v(cos(lat)*cos(ang),sin(lat),sign*cos(lat)*sin(ang));
                    if(n.x<-.90||n.z*sign<-.59)continue;
                    V a=ocular.p(n.mul(.239,.238,.231));
                    int col=mix(0x052a5f,0x21c8af,sat((n.y+1)*.44+.21*rnd(row*72+k)));
                    ball(I.at(a),.023,.023,.023,col,ENAMEL,4,6);
                }
            }
            V ant=head.p(.37,.287,sign*.16);
            flash(ocular.p(.138,.151,.094*sign),.097,0x8be4ff,.91);
            for(int j=0;j<2;j++){
                T bearing=s.to(j==0?.13:-.19,.303,.177*sign).ry(-sign*PI/2);
                cyl(bearing,.112,.083,BRASS,METAL,13);
                bead(bearing.to(.063,0,0),.049,ALUM,CHROME);
            }
            rod(head.p(.163,.21,sign*.099),ant,.018,BRASS,METAL,7);
            V tip=ant.add(.138,.161+.058*sin(14*t+sign),.059*sign);
            rod(ant,tip,.011,INK,METAL,6);bulb(I.at(tip),.021,GOLD,.77);
            for(int k=0;k<3;k++){
                double x=.255-.242*k;
                V root=s.p(x,-.192,.199*sign);
                int petalIndex=k==2?18:18+sign;
                double petalSeed=rnd(913+petalIndex);
                double bend=1.13+.26*petalSeed+.055*sin(9*t+petalIndex)-.075*flare;
                T leaf=receptacle.ry(petalIndex*TAU/8+petalSeed*.13).to(0,.21,0);
                V contact=leaf.p(petal(.243+.148*k,-sign*(k==2?.82:-.25),1.64+.36*petalSeed,bend)).add(0,.034,0);
                V foot=s.p(.66-.51*k,-.48-.047*sin(t*19+k),sign*.265).lerp(contact,touch);
                V axis=foot.sub(root).unit();
                double length=foot.sub(root).len(),femur=.524,tibia=.551;
                double along=(length*length+sq(femur)-sq(tibia))/(2*length);
                V bendAxis=v(.11-.21*k,.16,.34*sign);
                V pole=bendAxis.ma(axis,-axis.dot(bendAxis)).unit();
                V knee=root.ma(axis,along).ma(pole,sqrt(max(0,femur*femur-along*along)));
                rod(root,knee,.035,BRONZE,METAL,7);rod(knee,foot,.019,CHARCOAL,METAL,6);
                bead(I.at(knee),.049,GOLD,METAL);bead(I.at(foot),.035,CHARCOAL,PAINT);
            }
        }
        V mouth=head.p(.237,-.19,0);
        V target=head.p(.33,-.39,0).lerp(receptacle.p(0,.88,0),touch);
        rod(mouth,target,.015,BRASS,METAL,6);bead(I.at(target),.03,AMBER,EMIT);
    }
    static final int ELECTRIC=0x32e3ff;
    V wing(double u,double f,int type,int side){
        double bell=pow(max(.001,sin(u*PI)),.58);
        double span=u*(type==0?3.01:2.64);
        double sweep=(type==0?.37:-1.04)*u-.35*sq(u);
        double w=(type==0?.34:.451)*(.74+.41*u)*bell;
        double y=.054*bell*(1-f*f)+.14*u*u*sin(49*t-6*u+.75*type);
        return v(sweep+f*w,y,side*span);
    }
    void wings(T body){
        for(int side:new int[]{1,-1})for(int type:new int[]{0,1}){
            double beat=(.49-.36*touch)*sin(49*t+.97*type)+.153+.19*touch;
            T g=body.to(type==0?.13:-.19,.304,side*.189).rx(-side*beat);
            P[] last=new P[13];
            for(int j=0;j<=36;j++){
                double u=j/36.;
                P before=null,old=null;
                for(int k=0;k<=12;k++){
                    double f=k/6.-1;
                    V a=g.p(wing(u,f,type,side));
                    double shift=.5+.5*sin(8*u+f*3.1+beat*4.8+t*8);
                    int c=mix(0x52d3d0,0xc8aaff,shift);
                    P p=glow(a,c,1.17+.27*cos(12*u+beat*8));
                    opacity=.24+.19*shift;
                    if(j>0&&k>0)quad(old,last[k],p,before);
                    old=last[k];last[k]=before=p;
                }
            }
            opacity=1;
            for(int k=0;k<7;k++){
                V lastP=null;
                for(int j=0;j<=29;j++){
                    double f=k/3.-1,u=j/29.;
                    V a=g.p(wing(u,f,type,side));
                    if(j>0)line(lastP,a,k==0||k==6?.018:.008,k==0||k==6?0xe9c580:0x72b8bc,.91);
                    lastP=a;
                }
            }
            for(int j=1;j<17;j++)for(int k=0;k<6;k++){
                double a=k/3.-1,u=(j+(k%2)*.32)/17;
                V p=g.p(wing(u,a,type,side)),q=g.p(wing((j+((k+1)%2)*.32)/17,a+.3333,type,side));
                line(p,q,.006,0x82d7cb);
            }
            V tip=g.p(wing(.898,.72,type,side));
            ball(g.at(tip),.061,.028,.104,0x924920,METAL,6,9);
            flash(tip,.31,0xfbe4aa,.26+.52*sq(cos(beat*4)));
        }
    }
    void pollen(){
        for(int j=0;j<319;j++){
            double age=t-.49-rnd(j+128)*.099;
            if(age<0)continue;
            double theta=TAU*rnd(j+419);
            double r=(.23+age*4.83)*(.14+.86*rnd(j+71));
            V p=receptacle.p(r*cos(theta+3*age),.75+age*(2+4.76*rnd(j*17+1))-3*age*age,r*sin(theta+3*age));
            double size=.013+.021*rnd(j+541);
            sprite(p,size*2,size*2,0xffcc68,1.36*sm(.58,.26,age),0,j);
            if(j%9==0)sprite(p,.173,.173,0xffda43,.38*sm(.56,.24,age),3,j);
        }
    }
}
