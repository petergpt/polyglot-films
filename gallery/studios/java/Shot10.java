import static java.lang.Math.*;

/** A loop in the electric upper atmosphere. */
final class Shot10 extends Weather {
    static final int AMETHYST=0x9f77ec,ARC=0x87c7ff,PLASMA=0xff9a2f,CELL=0x72344f,BASALT=0x252438;
    double phase,strike,charge,discharge;
    V antenna,emitter,left,rightProbe;
    @Override boolean loop(){return true;}
    @Override void scene(){
        phase=TAU*t;
        strike=bell(t,.287,.022)+.47*bell(t,.336,.018);
        charge=sm(.244,.384,t)*sm(.771,.636,t);
        discharge=bell(t,.696,.037);
        coarseCloud=true;
        double yaw=.381*sin(phase),range=38.5+2.56*cos(phase);
        view(v(sin(yaw)*range,2.91+3.3*sin(phase+.6),-cos(yaw)*range),
             v(-4.71*sin(phase),1.59,0),64.5,.051*sin(phase+.838),v(-.32,.38,-.871));
        palette(0x1c0f34,0xea7c50,0xf9ae7f,0xbc87ea,0x6448bb,0x502959,245);
        fill=.59+.24*strike;key=.93;bounce=.61;contrast=1.105;chroma=1.14;vignette=.68;bloom=.46;
        backdrop();
        T orb=I.to(.63*sin(phase+.81),.39*sin(phase*2),0).rz(.034*sin(phase)).ry(.17*sin(phase));
        antenna=orb.p(0,12.28,0);emitter=orb.p(0,-9.31,0);
        left=v(-17.4+1.56*cos(phase),3.41+1.89*sin(phase),7.3+1.15*sin(phase));
        rightProbe=v(17.61+1.28*sin(phase),-2.31+2.74*sin(phase+.34),7.1+3.27*cos(phase));
        relay(left,0);relay(rightProbe,1);
        collector(orb);
        arcs(orb);
        scud();
    }
    @Override int sky(double x,double y,double z,int px,int py){
        double u=251*x+152*z+14*cos(phase),v=268*y+13*z+11*sin(phase);
        double anchor=fb(.27*u,.36*v);
        double a=fb(u+22*anchor,v+9*anchor)+.22*fb(3.6*u,4.7*v);
        double b=fb(.99*u+21*anchor+9,.89*v+4*anchor+8);
        double height=y-.037*sin(x*6+phase);
        double density=sm(.014,.4,abs(height+.03));
        double rim=sm(.26,.91,anchor+a*.41-b*.29);
        double fold=fb(311*x+4*cos(phase),638*y+.31*u+31*sin(phase));
        int c=blend(hdr(0xfb744b,1),hdr(0x341951,1),sm(.009,.211,abs(height+.07*anchor)));
        int clouds=mix(0x150e29,0x633665,sat(1.07*a-.06));
        clouds=mix(clouds,0xc66aa7,sat(a*.79+1.62*(a-b)-.31));
        c=blend(c,hdr(clouds,.62+rim*.21+.31*(fold-.5)),sat(.29+1.04*density+.98*(a-.71)+.68*(fold-.51)));
        double accent=sm(.52,.82,a+.32*(fold-.5))*sm(.291,.027,abs(height+.01));
        c=add(c,0x955c90,accent*.33);
        double light=bell(x,-.43,.48)*strike+bell(x,.38,.39)*discharge;
        c=add(c,0xa8c7ff,light*.52*sm(.72,.21,a));
        return add(c,0xff8e43,.31*bell(height,-.009,.09)*rim);
    }
    V shape(double a,double angle,double lift){
        double y=4.56+5.73*cos(a);
        double radius=6.71*sin(a)*(.924+.168*cos(a))*(1+.013*sin(phase*2))+lift;
        return v(radius*cos(angle),y,radius*sin(angle));
    }
    void collector(T g){
        int n=24;
        for(int i=0;i<n;i++){
            double theta=i*TAU/n;
            P[] last=new P[9];
            V wire=null;
            for(int j=0;j<=35;j++){
                double a=.088+(PI-.22)*j/35.;
                P prev=null,old=null;
                for(int k=0;k<=8;k++){
                    double q=k/8.,phi=theta+q*TAU/n;
                    double h=.129*sin(PI*q)*sin(a);
                    V p=g.p(shape(a,phi,h));
                    double rr=phi-.19*cos(PI*q);
                    V normal=g.n(sin(a)*cos(rr),cos(a),sin(a)*sin(rr));
                    double hot=bell(a,PI*(t-.256)*2.73,.36)*charge;
                    double core=bell(a,1.9,.91)*sin(PI*q);
                    double texture=.84+.19*fb(a*38,phi*149)+.11*cos(38*a+2*phi);
                    int color=(i%4==0)?0x9b3949:CELL;
                    if(i%6==1)color=0x482952;
                    P pt=point(p,normal,shade(color,texture),SILK);
                    double light=(.28+.52*charge)*core+.69*hot;
                    pt.r+=212*light;pt.g+=96*light;pt.b+=25*light;
                    if(j>0&&k>0)quad(old,last[k],pt,prev);
                    old=last[k];last[k]=prev=pt;
                }
                V w=g.p(shape(a,theta,.036));
                if(j>0)line(wire,w,i%3==0?.084:.038,i%3==0?0xffbb5c:0x432642,.85+.92*charge);
                wire=w;
            }
        }
        for(double a:new double[]{.29,.51,1.27,1.86,2.41,2.65,2.78}){
            V p=shape(a,0,.141);
            T ring=g.to(0,p.y,0).rz(PI/2);
            ring(ring,p.x,.071,BRASS,METAL,84,5);
            if(a>2.34||a<.63)ring(ring.to(.12,0,0),p.x,.028,PLASMA,EMIT,88,5);
        }
        for(int i=0;i<12;i++){
            double theta=i*TAU/12;
            T radial=g.ry(-theta);
            V attach=shape(2.41,theta,.17);
            strut(g,attach,v(1.943*cos(theta),-4.58,1.943*sin(theta)),.043,BRASS,METAL);
            wire(g,shape(1.86,theta,.17),v(1.82*cos(theta+.31),-4.36,1.82*sin(theta+.31)),.028,0xf7c783);
            T tor=radial.to(attach.x*cos(theta)+attach.z*sin(theta),attach.y,0);
            box(tor,.347,.53,.58,BASALT,METAL);
            bulb(tor.to(.21,.038,0),.103,PLASMA,.61+charge);
            T bat=radial.to(1.84,-5.58,0);
            box(bat,.27,1.91,.89,i%2==0?BRASS:CHARCOAL,METAL);
            for(int j=0;j<3;j++)box(bat.to(.19,-.57+.48*j,0),.13,.141,.54,mix(AMETHYST,PLASMA,charge),EMIT);
        }
        T pole=g.rz(PI/2);
        lathe(pole,BRASS,METAL,40,9.67,1.68,10.19,1.52,10.41,.56,11.26,.23,12.25,.07);
        for(int j=0;j<5;j++)ring(pole.to(10.49+.166*j,0,0),.73-.077*j,.084,STEEL,CHROME,24,6);
        bulb(pole.to(12.28,0,0),.18,ARC,.99+strike*5);
        lathe(pole,BASALT,ENAMEL,32,-9.25,.23,-8.61,.78,-7.87,.84,-7.01,1.58,-6.17,1.81,-4.28,1.83,-3.83,.67,-2.87,.42,-1.11,.75);
        for(int j=0;j<8;j++)ring(pole.to(-8.39+.171*j,0,0),.86+.091*j,.064,j%2==0?ARC:STEEL,j%2==0?EMIT:METAL,39,6);
        bulb(pole.to(-9.31,0,0),.216,ARC,1.28+3.87*discharge);
        T turn=g.to(0,-4.19,0).ry(phase);
        ring(turn.rz(PI/2),2.3,.227,BRASS,METAL,53,9);
        for(int i=0;i<5;i++){
            T boom=turn.ry(i*TAU/5);
            beam(boom,v(1.76,.04,0),v(6.87,-.29,0),.244,.24,STEEL,METAL);
            strut(boom,v(1.76,-1.67,0),v(6.79,-.29,0),.082,BRASS,METAL);
            wire(boom,v(1.41,2.47,0),v(6.81,-.31,0),.026,0xe6b057);
            T motor=boom.to(6.84,-.28,0).rz(PI/2);
            ring(motor,1.044,.107,BRASS,METAL,28,7);
            ring(motor.to(.08,0,0),.96,.041,AMETHYST,EMIT,31,5);
            cyl(motor,.71,.38,CHARCOAL,METAL,16);
            prop(motor.to(.27,0,0),.946,4,phase*7+i,GOLD);
            flash(motor.o,1.79,AMETHYST,.45+.59*charge);
            T conductor=boom.to(4.71,-.42,0);
            for(int j=0;j<5;j++)box(conductor.to(.19*j,0,0),.077,.39,.53,BRASS,METAL);
        }
        T cage=g.to(0,-2.27,0);
        ball(cage,1.16,1.16,1.16,0x543876,GLASS,13,23);
        for(int i=0;i<3;i++)ring(cage.ry(i*PI/3+phase),1.28,.034,GOLD,EMIT,26,5);
        flash(cage.p(0,0,-1.16),2.14,ARC,1.22*charge);
    }
    void lightning(V a,V b,double width,int seed,double energy,int steps,boolean fork){
        if(energy<.014)return;
        double len=a.sub(b).len();
        V axis=b.sub(a).unit(),deflect=axis.cross(forward).unit(),depthAxis=deflect.cross(axis);
        V previous=a;
        for(int j=1;j<=steps;j++){
            double f=j/(double)steps,amplitude=sin(PI*f)*len;
            V p=a.lerp(b,f);
            int id=seed*241+j;
            double warp=(noise(seed+f*6,.14+.54*sin(phase*4))-.5)*.29+.103*(rnd(id)-.5)+.024*sin(id+phase*19);
            p=p.ma(deflect,warp*amplitude).ma(depthAxis,amplitude*.087*(rnd(id+681)-.5));
            opacity=min(1,energy);
            additive=true;
            line(previous,p,width,0xe5edff,2.39);
            line(previous,p,width*2,ARC,.32);
            if(fork)for(int sub=0;sub<4;sub++){
                V glow=p.lerp(previous,sub*.25);
                sprite(glow,width*6,width*6,ARC,.172*energy,0,id);
            }
            if(j%2==0)sprite(p,len*.083,len*.074,ARC,.225*energy,3,id);
            if(fork&&j%7==2&&j<steps-4)
                lightning(p,p.add(len*.37*(rnd(id)-.5),-len*(.03+.22*rnd(id+71)),len*.16),width*.44,id,.55*energy,13,false);
            previous=p;
        }
        additive=false;opacity=1;
    }
    void relay(V origin,int id){
        T q=I.at(origin).rz(.12*sin(phase+id)).rz(-PI/2);
        double energy=id==0?strike:discharge;
        lathe(q,BASALT,ENAMEL,24,.086,.17,.61,.33,1.32,.84,2.17,.97,3.5,.63,5,.125);
        for(int j=0;j<7;j++)ring(q.to(1.08+.24*j,0,0),.87+.26*sin(j*.47),.073,j%2==1?BRASS:ARC,j%2==1?METAL:EMIT,26,6);
        T body=q.to(2.61,0,0).rx(phase*(id==0?-1:1));
        ring(body,2.34,.101,BRASS,METAL,41,6);
        for(int j=0;j<6;j++){
            T blade=body.rx(j*TAU/6);
            strut(blade,O,v(0,2.63,0),.079,STEEL,METAL);
            box(blade.to(.11,2.32,.28),.31,.48,.71,BRONZE,PAINT);
            bulb(blade.to(.053,2.67,0),.091,PLASMA,.77);
        }
        ring(q.to(3.71,0,0),.67,.091,BRASS,METAL);
        bulb(q,.274,ARC,.93+2*energy);
        flare(q.o,4.31,ARC,energy*1.74);
    }
    static final int BRONZE=0x925332;
    void arcs(T g){
        lightning(antenna,left,.099,17,strike,54,true);
        lightning(v(34,31,62),v(23,-21,61),.213,13,strike*.7,58,true);
        lightning(emitter,rightProbe,.132,173,discharge,54,true);
        lightning(v(-27,11,59),v(-33,-21,61),.172,110,discharge*.48,43,true);
        flare(antenna,6.8,ARC,1.62*strike);
        flare(emitter,6.8,ARC,1.52*discharge);
    }
    void scud(){
        for(int i=0;i<118;i++){
            double x=119*rnd(731+i)-59+4*sin(phase+i),z=73*rnd(611+i)+8;
            double y=-9.4-21*rnd(i+173)+1.91*cos(phase+i*.5);
            int c=mix(0x281534,0xcc5b63,rnd(i+881));
            double r=5.71+9.3*rnd(27+i);
            puff(v(x,y,z),r,r*.72,c,.41,i);
            if(i%2==1)puff(v(x+1.3,y+1.47,z),r*.76,r*.64,mix(c,0xffc777,.49),.26,i+88);
        }
        for(int i=0;i<450;i++){
            double f=fract(rnd(i+551)+t*2);
            V p=v(58*rnd(i*214+1)-29+3*f,14-29*f,36*rnd(74+i)-23);
            opacity=.22*sin(PI*f);
            line(p,p.add(.12,-.59,0),.017,0xde9ce8);
        }
        opacity=1;
    }
}
