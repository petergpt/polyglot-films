import static java.lang.Math.*;

/** The cyclopean stern of a twin pusher. Positive Z points towards the bow. */
abstract class Carrier extends Parcel {
    static final int MIDNIGHT=0x0c2b43,AZURITE=0x13547d,ALLOY=0x849ca8,CREAM=0xffebba,
          POST=0xd43821,BURNISH=0xe6a44f,IRON=0x253447,BRIGHT=0xffe0a3;
    void carrier(T g,int frame,double opening,double throwZ){
        double spin=TAU*frame/24., depart=sm(52,79,frame);
        T axial=g.ry(-PI/2);
        // Pressure skin around an open tunnel. Inside is a telescoping tray.
        lathe(axial,MIDNIGHT,ENAMEL,64,.31,3.381,1.142,3.978,3.14,4.097,6.33,3.94,
              10.53,3.36,13.48,2.483,15.73,1.522,16.91,.083);
        lathe(axial,CREAM,PAINT,64,1.51,4.014,3.18,4.141,6.311,4.001,11.73,3.121);
        for(double z:new double[]{1.54,2.04,3.16,5.81,9.91}){
            ring(axial.to(z,0,0),z<2.4?4.01:z<4.6?4.12:z<7?4.01:3.43,.073,BURNISH,METAL,61,6);
        }
        for(int j=0;j<20;j++){
            T rib=axial.rx(j*TAU/20);
            strut(rib,v(1.28,3.99,0),v(3.131,4.17,0),.046,IRON,METAL);
            strut(rib,v(3.13,4.17,0),v(6.34,4.053,0),.041,BURNISH,METAL);
            box(rib.to(2.636,4.073,0).rz(.071),.769,.159,.869,POST,PAINT);
            box(rib.to(2.633,4.168,0).rz(.071),.47,.022,.162,CREAM);
        }
        lathe(axial,IRON,MATTE,56,.042,2.589,3.98,2.598);
        cyl(axial.to(4.37,0,0),.82,2.661,0x0b1923,MATTE,48);
        for(int i=0;i<5;i++){
            T lip=axial.to(.57+i*.731,0,0);
            ring(lip,2.52,.116,MIDNIGHT,METAL,53,7);
            if(i%2==0)ring(lip.to(-.122,0,0),2.491,.028,GOLD,EMIT,47,5);
        }
        for(int j=0;j<10;j++){
            T roller=axial.rx(j*TAU/10);
            box(roller.to(2.06,2.412,0),3.688,.143,.164,BURNISH,METAL);
        }
        // Twin rams deliver the parcel to the rim and retract as the lock turns.
        T sled=g.to(0,0,lerp(throwZ+.764,2.335,sm(57,66,frame)));
        box(sled,3.549,1.571,.33,MIDNIGHT,METAL);
        for(int sign:new int[]{-1,1}){
            T piston=sled.to(1.211*sign,0,1.611).ry(-PI/2);
            cyl(piston.to(.481,0,0),3.833,.193,ALLOY,CHROME,16);
            box(sled.to(1.347*sign,0,-.193),.379,1.577,.123,BRASS,METAL);
            for(int i=0;i<4;i++){
                box(sled.to(.69*sign,.256*i-.364,-.22),.928,.127,.141,ALLOY,METAL);
                box(sled.to(.69*sign,.256*i-.364,-.294),.668,.041,.027,i==1?AMBER:IRON,i==1?EMIT:METAL);
            }
        }
        T top=g.to(0,3.79,6.31).ry(-PI/2);
        ball(top,4.02,1.836,1.993,AZURITE,GLASS);
        for(int j=-3;j<=3;j++){
            double r=sqrt(1-sq(j*.913/4.012));
            ring(top.to(.913*j,0,0),1.98*r,.073,BURNISH,METAL,26,6);
        }
        strut(top,v(.7,1.46,0),v(.96,2.81,0),.071,ALLOY,METAL);
        bulb(top.to(.96,2.84,0),.123,POST,.63+.43*sin(spin*3));
        for(int sign:new int[]{-1,1}){
            T wing=axial.to(6.063,.67,1.783*sign);
            foil(wing,12.81*sign,8.691,2.016,2.417,1.171,.137,CREAM,ENAMEL,16);
            strut(wing,v(-1.408,-3.191,1.09*sign),v(-1.751,.714,8.97*sign),.133,MIDNIGHT,METAL);
            strut(wing,v(-2.51,-2.716,1.05*sign),v(-2.627,.61,9.63*sign),.085,BURNISH,METAL);
            strut(wing,v(-2.312,-1.421,2.7*sign),v(-1.653,-.49,8.09*sign),.091,POST,PAINT);
            T tip=wing.to(-2.387,1.109,12.47*sign);
            ball(tip,1.381,.437,.485,POST,ENAMEL,10,15);
            bulb(tip.to(-1.131,0,.292*sign),.173,sign<0?EMERALD:RED,.97);
            foil(tip.rx(-sign*1.326),sign*2.7,2.166,.761,1.254,0,.093,POST,ENAMEL,9);
            foil(tip.rx(-sign*1.326).to(-.914,0,1.971*sign),.312*sign,1.23,1.091,.141,0,.121,CREAM,PAINT,4);
            T tail=axial.to(5.176,3.08,2.062*sign).rx(-sign*1.279);
            foil(tail,sign*4.591,6.723,1.833,1.85,0,.084,MIDNIGHT,PAINT,9);
            foil(tail.to(-1.716,0,4.119*sign),sign*.557,2.731,2.042,.27,0,.096,POST,PAINT,5);
            T fbase=tail.to(-.73,0,1.081*sign);
            ball(fbase,1.864,.28,.92,AZURITE,METAL,9,13);
            T spine=g.to(4.13*sign,.59,1.32);
            for(int i=0;i<9;i++){
                T unit=spine.to(.24*sign,.015*i,.45*i);
                box(unit,.491,.95,.33,i%3==0?POST:STEEL,METAL);
            }
            T motor=g.to(8.742*sign,1.14,1.21).ry(-PI/2).rz(-.467*depart);
            power(motor,sign,spin);
            T rack=g.to(2.88*sign,-3.148,2.269).ry(-PI/2);
            lathe(rack,POST,ENAMEL,18,-.941,.169,-.296,.71,2.16,.801,3.28,.463,4.73,.081);
            ring(rack.to(-.221,0,0),.714,.067,CREAM,METAL,21,5);
            bulb(rack.to(-.886,0,0),.126,AMBER,.74+.31*cos(spin*2));
        }
        // Clockwork lens housing with a rotating lock and stationary index marks.
        T lock=g.rz(.197*sm(12,31,frame)-.597*sm(31,47,frame)+.233*sm(47,58,frame));
        bezel(lock,frame,opening);
    }
    void bezel(T g,int f,double op){
        T s=g.ry(-PI/2);
        lathe(s,MIDNIGHT,ENAMEL,92,-.397,2.592,-.557,2.843,-.531,3.104,-.391,3.36,.496,3.757,.918,3.818);
        ring(s.to(-.406,0,0),2.577,.124,BURNISH,METAL,109,12);
        ring(s.to(-.527,0,0),2.741,.046,BRIGHT,METAL,114,8);
        ring(s.to(-.486,0,0),3.241,.073,BURNISH,METAL,106,7);
        ring(s.to(-.147,0,0),3.54,.115,IRON,METAL,107,7);
        ring(s.to(.566,0,0),3.798,.113,POST,ENAMEL,100,7);
        ring(s.to(.064,0,0),2.584,.091,ALLOY,CHROME,113,9);
        for(int j=0;j<32;j++){
            T unit=s.rx(j*TAU/32);
            T face=unit.to(-.568,2.979,0);
            if(j%4==0){
                cyl(face,.147,.243,0x264563,METAL,8);
                ring(face.to(-.095,0,0),.194,.022,ALLOY,METAL,17,6);
                cyl(face.to(-.1,0,0),.097,.153,IRON,METAL,8);
                cyl(face.to(-.176,0,0),.057,.091,BURNISH,METAL,8);
                box(face.to(-.207,0,0).rx(.711+j),.027,.039,.147,MIDNIGHT,MATTE);
                T clip=unit.to(-.171,3.573,0).rz(.347);
                box(clip,.707,.174,.418,POST,PAINT);
                box(clip.to(-.036,.089,0),.229,.025,.379,CREAM,PAINT);
            }else{
                cyl(face,.112,.066,ALLOY,CHROME,10);
                bead(face.to(-.052,0,0),.042,0x71818b,METAL);
                box(face.to(0,-.117,0),.058,.097,.026,BURNISH,METAL);
                box(face.to(0,.129,0),.058,.087,.023,BURNISH,METAL);
                if(j%4==2){
                    int c=f<43?AMBER:EMERALD;
                    T lamp=unit.to(-.371,3.391,0);
                    box(lamp,.089,.153,.371,IRON,METAL);
                    box(lamp.to(-.057,0,0),.038,.089,.28,c,EMIT);
                    flash(lamp.p(-.079,0,0),.411,c,.743);
                }
            }
            for(int k=0;k<4;k++){
                T tick=unit.rx(k*TAU/128).to(-.523,2.829,0);
                box(tick,.101,k==0?.121:.068,.021,0xfdd68d,METAL);
            }
        }
        // Twelve curved steel leaves slide inwards, meet, then expose the tray.
        if(op>=.9999)return;
        int leaves=12;
        double inner=2.617*op,rotation=.92*(1-op);
        for(int j=0;j<leaves;j++){
            double theta=j*TAU/leaves+rotation;
            for(int k=0;k<12;k++){
                double a=theta+k*TAU/(leaves*12),b=theta+(k+1)*TAU/(leaves*12);
                double slew=.56*(1-op);
                V p=v(inner*cos(a),inner*sin(a),-.141);
                V q=v(inner*cos(b),inner*sin(b),-.141);
                V r=v(2.881*cos(b+slew),2.881*sin(b+slew),-.121);
                V u=v(2.881*cos(a+slew),2.881*sin(a+slew),-.121);
                face(g,p,q,r,u,mix(0x224159,0x57768b,.68*k/12.),METAL);
                wire(g,p.add(0,0,-.021),q.add(0,0,-.021),.051,BURNISH);
                if(k==0)wire(g,p.add(0,0,-.023),u.add(0,0,-.023),.037,MIDNIGHT);
            }
        }
    }
    void power(T s,int hand,double spin){
        lathe(s,POST,ENAMEL,35,-.816,1.553,.813,1.739,1.214,1.716,3.153,1.37,5.37,1.14,6.238,.124);
        ring(s.to(-.715,0,0),1.56,.177,BURNISH,METAL,42,8);
        ring(s.to(1.217,0,0),1.714,.107,CREAM,METAL,42,7);
        ring(s.to(.845,0,0),1.728,.066,CREAM,METAL,42,7);
        cyl(s.to(-.794,0,0),.316,1.392,IRON,METAL,31);
        for(int j=0;j<11;j++){
            T head=s.rx(TAU*j/11);
            T shaft=head.to(-1.114,.845,0).rz(PI/2);
            cyl(shaft,1.196,.243,ALLOY,METAL,10);
            for(int k=0;k<4;k++)cyl(shaft.to(.117+.106*k,0,0),.049,.273,INK,METAL,9);
            strut(head,v(-1.383,1.36,0),v(-1.421,.33,.472),.048,BURNISH,METAL);
            box(head.to(-.262,1.643,0),.597,.131,.219,MIDNIGHT,METAL);
        }
        cyl(s.to(-1.514,0,0),.861,.467,MIDNIGHT,METAL,26);
        T axle=s.to(-1.924,0,0);
        ring(axle,3.697,.148,MIDNIGHT,ENAMEL,64,8);
        ring(axle.to(-.114,0,0),3.713,.052,BRASS,METAL,64,6);
        for(int j=0;j<6;j++){
            T stick=s.rx(j*TAU/6);
            strut(stick,v(.21,1.336,0),v(-1.897,3.647,0),.097,ALLOY,METAL);
        }
        T rot=axle.rx(hand*spin*1.737);
        for(int i=0;i<5;i++){
            T blade=rot.rx(i*TAU/5).rx(.082);
            foil(blade,3.553,.532,.374,.072,.071,.154,0x27374a,METAL,6);
            foil(blade.to(-.052,.043,2.877),.292,.491,.429,.007,.021,.152,GOLD,PAINT,3);
            if(!inLight){
                for(int k=1;k<6;k++){
                    T ghost=blade.rx(-.083*k*hand);
                    opacity=.182*(1-.119*k);
                    face(ghost,v(-.22,0,.55),v(.24,0,.58),v(.078,.08,3.514),v(-.217,.12,3.491),MIDNIGHT,MATTE);
                    face(ghost,v(-.21,0,2.973),v(.141,0,2.966),v(.127,.081,3.283),v(-.231,.09,3.257),GOLD,PAINT);
                }
                opacity=1;
            }
        }
        ball(axle.to(-.142,0,0),.852,.658,.658,POST,ENAMEL,11,23);
        ring(axle.to(-.592,0,0),.571,.051,BRIGHT,METAL,31,6);
        bead(axle.to(-.927,0,0),.153,GOLD,METAL);
    }
}
