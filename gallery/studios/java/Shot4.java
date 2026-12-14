import static java.lang.Math.*;

/** The wet evening crossing. */
final class Shot4 extends Weather {
    static final int PINK=0xff2863,MINT=0x4ed7e6,FIRE=0xff9c41,LEMON=0xffdc84,BODY=0x188d85;
    double move,shake;
    double track(double x){return 4.65-.094*x+3.44*(1-cos(.048*(x+11)));}
    @Override void scene(){
        move=-55+112*t;shake=.048*sin(15*t)*cos(5*t);
        double level=track(move)-4.8;
        view(v(move+13-26*t,level-3.13+8.48*sm(.04,1,t),-10.3-5.2*bell(t,.5,.34)),
             v(move,level+.81,0),60,(-4+8*t+1.5*sin(t*6))*D,v(.41,.7,-.59));
        palette(0x061126,0x225470,0x8beaff,0x9aabdc,0x9d4981,0x25516e,281);
        contrast=1.07;chroma=1.22;fill=.53;bounce=.41;key=.76;bloom=.78;vignette=.56;grain=1.85;
        wantsSun=false;
        backdrop();
        city();
        trackway(7.3);trackway(0);
        double other=76-119*t;
        car(other,7.3,-shake,false);
        car(move,0,shake,true);
        rain();
    }
    @Override int sky(double x,double y,double z,int px,int py){
        double q=fb(x*134+z*181+t*9,y*277+z*72);
        int c=blend(hdr(0x101330,1),hdr(0x437ca1,1),sat(.26-y*.69+q*.41));
        return add(c,0xa63274,.33*sm(.46,.85,q));
    }
    void pane(T s,double x,double y,double w,double h,int c,double gl){
        P a=glow(s.p(x,y,0),c,gl*.59),b=glow(s.p(x+w,y,0),c,gl*.75),
            l=glow(s.p(x+w,y+h,0),c,gl),r=glow(s.p(x,y+h,0),c,gl*1.23);
        quad(a,b,l,r);
    }
    void city(){
        for(int d=0;d<6;d++){
            double z=31+d*39;
            for(int i=-17;i<=17;i++){
                int seed=i*831+d*3177;
                double x=21*i+7*rnd(seed+48);
                double width=11+8*rnd(seed),len=9+17*rnd(seed+3);
                double wall=d==0?-.3+49*rnd(532+seed)-16:-9+(56+d*12)*rnd(seed+284);
                T top=I.to(x,wall,z+8*rnd(seed+7));
                P p=raw(top.o,0);
                if(p.z<-18||p.z>308)continue;
                if(abs(top.o.sub(eye).dot(right))>p.z*.67+width*1.9)continue;
                box(top.to(0,-62,0),width,124,len,mix(0x0d0e22,0x16405b,rnd(seed+78)),MATTE);
                int c=new int[]{MINT,LEMON,0x689ede,0xdb599b,0xabe1de}[floorMod(hash(seed+81),5)];
                int neon=new int[]{0x08e0fc,0xff1b56,0xff643d,0xd04dd4,0xffba42}[floorMod(hash(seed+32),5)];
                for(int side=0;side<2;side++){
                    double width2=side==0?width:len;
                    int sign=x<eye.x?1:-1;
                    T a=side==0?top.to(0,0,-len*.5-.046):top.to((width*.5+.046)*sign,0,0).ry(-PI*.5*sign);
                    int n=(int)(width2/(d<2?1.62:2.77));
                    double ww=width2/n,gap=.18+.31*rnd(seed);
                    int rows=min(42,(int)((wall+64)/2.9));
                    for(int j=0;j<rows;j++){
                        int key=seed+91*j;
                        boolean occupied=rnd(key+127)>.32;
                        double v=.41+.78*rnd(key+42);
                        for(int k=0;k<n;k++){
                            double p0=rnd(key+k*51+side*102);
                            if(p0<.17)continue;
                            int shade=(p0>.81&&occupied)?FIRE:occupied?c:0x213552;
                            double brightness=(p0>.55?v:v*.18)*(side==0?1:.66);
                            pane(a,k*ww-width2*.5+.12,-j*2.9-2.57,ww*(1-gap),1.5,shade,brightness);
                        }
                    }
                    if(d<2){
                        for(int col=0;col<=n;col++){
                            double g=col*ww-width2*.5;
                            box(a.to(g,-27,-.11),.081,54,.18,0x213851,METAL);
                        }
                        for(int j=0;j<rows;j+=2){
                            double yy=-j*2.9-2.75;
                            box(a.to(0,yy,-.19),width2,.163,.47,0x19415c,METAL);
                            if(rnd(seed+789*j)>.68)line(a.p(-width2*.49,yy,-.49),a.p(width2*.49,yy,-.49),.079,neon,1.34);
                        }
                    }
                    if((hash(seed)&3)!=1){
                        double y=-19-35*rnd(seed+12);
                        pane(a,-width2*.5+.04,y,.19,-y,neon,2.11);
                        pane(a,-width2*.5+.39,y,.055,-y,neon,1.34);
                    }
                    if(rnd(seed+2)>.54){
                        for(int n0=0;n0<3;n0++)pane(a,-width2*.5,-.4-n0*.61,width2,.21,neon,1.8);
                    }
                    if(d<2&&side==0&&rnd(seed+2)<.49){
                        T disc=a.to(0,-7,-.17).ry(PI/2);
                        ring(disc,3.55,.097,neon,EMIT,42,5);
                        for(int k=0;k<10;k++){
                            T b=disc.rx(k*TAU/10+t*.97);
                            line(b.p(0,1.72,0),b.p(.07,2.96,.26),.17,neon,1.96);
                        }
                        flash(disc.o,11.2,neon,.76);
                    }
                }
                double topH=4+14*rnd(seed+88);
                box(top.to(.7,1.31,.8),width*.54,2.6,len*.66,0x24405f,METAL);
                wire(top,v(0,2,0),v(0,topH,0),.18,0x241932);
                flash(top.p(0,topH,0),2.81,PINK,.51+bell(fract(t*4+rnd(seed)),.4,.13));
                puff(top.p(-2,topH,7),21,7,c,.061,seed);
            }
        }
        for(int i=0;i<5;i++){
            T b=I.to(0,-13-6*i,14+18*i);
            box(b,670,1.1,9.9,0x27324a,MATTE);
            line(b.p(-273,.43,-4.98),b.p(279,.43,-4.98),.28,MINT,.98);
            for(int k=-28;k<=28;k++){
                int side=k%2==0?1:-1;
                double x=9*k+3*rnd(i+783*k)+side*(54+26*rnd(i*856+k))*t;
                T a=b.to(x,1.26,side*2.1);
                int c=side==1?0xff293a:LEMON;
                box(a,3.9,1.48,2.01,0x292530,ENAMEL);
                line(a.p(-2,0,-1.13),a.p(2,0,-1.13),.19,c,1.65);
                flash(a.p(2.06,0,-1.14),1.22,c,.95);
            }
        }
        for(int i=0;i<18;i++){
            T bridge=I.to(-124+i*16,-12.25-2.9*rnd(i+914),36);
            box(bridge.to(0,-23,0),1,46,1.18,0x243e58,METAL);
            wire(bridge,v(-5,0,-16),v(5,-.17,-6),.038,0xe0c47b);
        }
        // Pockets of reflected colour in the canyon mist.
        for(int i=0;i<62;i++){
            V a=v(367*rnd(11+i)-183,-14+42*rnd(i+18),12+39*rnd(813+i));
            puff(a,8+16*rnd(i),3.38+7*rnd(i+13),i%3==0?0x813a7e:0x3184a6,.12,i);
        }
    }
    void trackway(double z){
        for(double shift:new double[]{-.36,.36}){
            for(int i=-85;i<85;i++){
                double x=i*2;
                V a=v(x,track(x),z+shift),b=v(x+2,track(x+2),z+shift);
                line(a,b,.126,0x0a1221);
                line(a.add(0,.061,0),b.add(0,.061,0),.021,0x61a6bf);
            }
        }
        for(int i=-2;i<2;i++){
            double x=68*i+22;
            T tower=I.to(x,track(x),z+2.9);
            box(tower.to(0,-35,0),1.2,73,1.4,0x304358,METAL);
            box(tower.to(0,1.6,-1.53),1.22,.6,5.52,0x344959,METAL);
            for(int k=0;k<16;k++){
                double a=-3-k*2.8;
                beam(tower,v(-1.46,a,0),v(1.46,a-2.8,0),.22,.19,STEEL,METAL);
                beam(tower,v(1.46,a,0),v(-1.46,a-2.8,0),.22,.19,STEEL,METAL);
            }
            box(tower.to(0,1.08,-2.9),1.04,.94,.82,CHARCOAL,METAL);
            bulb(tower.to(0,2.1,0),.15,AMBER,.92);
            if(z<1)flare(tower.p(.66,1,-2.8),2.96,MINT,1.18);
        }
    }
    void car(double x,double z,double sway,boolean lead){
        double slope=atan((track(x+.8)-track(x-.8))/1.6);
        T grip=I.to(x,track(x),z).rz(slope);
        T car=I.to(x,track(x),z).rx(sway).to(0,-4.8,0).rz(slope*.13);
        int paint=lead?BODY:0xa72641;
        for(int u:new int[]{-1,1}){
            T b=grip.to(0,0,u*.36);
            box(b.to(0,-.36,0),3.26,.28,.37,STEEL,METAL);
            for(int k=-2;k<=2;k++){
                T wheel=b.to(k*.61,.24,0).ry(PI/2);
                cyl(wheel,.23,.249,CHARCOAL,RUBBER,14);
                cyl(wheel,.25,.14,BRASS,METAL,10);
                cyl(wheel,.28,.054,STEEL,METAL,10);
                wire(b,v(k*.61,.24,u*.18),v(k*.61-.17,-.35,u*.18),.078,0x557179);
            }
            for(int j:new int[]{-1,1}){
                V a=car.p(2.56*j,1.54,.72*u),p=grip.p(.84*j,-.39,.36*u);
                rod(a,p,.118,STEEL,METAL,9);
                line(p,car.p(.61*j,1.91,u*.62),.12,0x716247);
            }
        }
        box(car.to(0,-.9,0),11.1,1.16,3.19,paint,ENAMEL);
        box(car.to(0,-1.53,0),10.71,.32,2.97,0x172333,RUBBER);
        box(car.to(0,1.29,0),11.16,.39,3.26,paint,ENAMEL);
        box(car.to(0,1.52,0),11.31,.13,3.48,BRASS,METAL);
        box(car.to(0,1.68,0),9.67,.23,2.99,0x496165,METAL);
        box(car.to(0,.46,0),10.96,1.33,.43,lead?0xb55a18:0xff9362,EMIT);
        for(int j=-2;j<=2;j++){
            T fan=car.to(j*1.68,1.83,0);
            box(fan,1.47,.28,1.39,0x213444,METAL);
            for(int k=-3;k<=3;k++)box(fan.to(k*.17,.171,0),.072,.082,1.18,0x588396,METAL);
        }
        for(int k:new int[]{-1,1}){
            strut(car,v(-4.69,1.85,k*1.16),v(4.69,1.85,k*1.16),.078,0x935643,METAL);
            for(int j=-4;j<=4;j++)box(car.to(j*1.12,1.79,k*1.16),.096,.32,.25,0x1c3438,METAL);
        }
        for(int i=-4;i<=4;i++)box(car.to(i*.97,-1.71,0),.68,.43,1.99,0x213345,METAL);
        for(int sign:new int[]{-1,1}){
            T end=car.to(5.49*sign,0,0).ry(-PI/2*sign);
            box(end.to(0,.34,-.084),3.22,2.18,.17,paint,ENAMEL);
            pane(end.to(0,.0,-.19),-1.32,-.18,2.64,1.28,lead?0xff8c21:0x8bdaf3,.92);
            for(int j=-1;j<=1;j++)box(end.to(.76*j,.45,-.2),.091,1.47,.13,0x14575e,METAL);
            for(int j:new int[]{-1,1}){
                T lamp=end.to(1.11*j,-.71,-.21).ry(PI/2);
                int c=(lead?sign==1:sign<0)?0xffde8d:PINK;
                cyl(lamp,.22,.281,BRASS,METAL,21);
                cyl(lamp.to(.129,0,0),.061,.194,c,EMIT,21);
                flare(lamp.p(.231,0,0),1.95,c,1.43);
            }
            box(end.to(0,-1.27,-.31),3.14,.23,.41,STEEL,METAL);
            T side=car.to(0,0,sign*1.61).ry(sign<0?0:PI);
            for(int i=0;i<10;i++){
                double xx=-5.41+1.086*i;
                T panel=side.to(xx,0,0);
                boolean door=i==1||i==8;
                box(panel.to(.04,.37,0),.125,1.62,.144,paint,PAINT);
                pane(panel.to(.088,-.26,.998),0,0,.953,1.41,lead?0xffa33a:0xe54c53,1.34-.32*rnd(718+i));
                passenger(panel,i,sign,lead,sway);
                opacity=.26;
                pane(panel.to(.08,-.21,-.027),0,0,.97,1.28,lead?0xf79459:0x75ade7,.79+.39*rnd(i*78+sign));
                opacity=1;
                pane(panel.to(.08,.91,-.015),0,0,.952,.146,LEMON,1.45);
                if(i%3==1)flash(panel.p(.53,.91,-.19),1.73,FIRE,.41);
                // Interior and wet reflected skyline bands.
                T glass=panel.to(0,0,-.039);
                for(int j=0;j<8;j++){
                    double f=fract(rnd(i*103+71*j)+x*.032);
                    opacity=.094+.09*rnd(846*i+j);
                    pane(glass,.11+f*.78,-.14,.054,.55+.57*rnd(i+j),j%2==0?0xabcbd2:0x283547,1);
                    opacity=1;
                }
                box(panel.to(.55,.65,-.024),.97,.057,.069,0x59351e,PAINT);
                if(door){
                    box(panel.to(.49,-.6,-.018),.069,1.62,.063,ALUM,METAL);
                    box(panel.to(.112,-.63,-.03),.071,1.72,.069,STEEL,METAL);
                    box(panel.to(.551,-1.56,-.16),.95,.11,.48,BRASS,METAL);
                } else{
                    for(int j=0;j<3;j++)box(panel.to(.56,-.87+.11*j,-.015),.89,.037,.045,0x2ba493,METAL);
                }
            }
            for(int i=-23;i<=23;i++){
                for(double y:new double[]{-.462,-1.161})bead(side.to(i*.229,y,-.055),.021,0xb5b898,METAL);
            }
            for(int j:new int[]{-1,1}){
                T handle=side.to(j*3.78,-.49,-.124);
                rod(handle.p(0,-.26,0),handle.p(0,.26,0),.032,GOLD,METAL,7);
                rod(handle.p(0,.26,0),handle.p(0,.26,.13),.036,BRASS,METAL,7);
                rod(handle.p(0,-.26,0),handle.p(0,-.26,.13),.036,BRASS,METAL,7);
            }
            T crest=side.to(0,-.81,-.084).ry(PI/2);
            cyl(crest,.096,.408,0x854418,METAL,32);
            ring(crest.to(.067,0,0),.382,.021,GOLD,EMIT,29,5);
            for(int j=0;j<4;j++){
                T decal=crest.rx(j*PI*.5+.83);
                face(decal,v(.084,0,0),v(.084,.12,.075),v(.084,.326,0),v(.084,.12,-.075),LEMON,EMIT);
            }
            for(double y:new double[]{-.31,-1.28,1.18})box(side.to(0,y,-.07),11.16,.064,.11,GOLD,METAL);
            line(side.p(-5.49,1.32,-.092),side.p(5.49,1.32,-.092),.06,lead?MINT:PINK,1.9);
            line(side.p(-5.37,-1.52,-.03),side.p(5.37,-1.52,-.03),.053,LEMON,1.33);
        }
        if(lead){
            T contact=grip.to(.66,.025,-.38);
            double power=bell(t,.268,.023)+bell(t,.663,.027)+.59*bell(t,.692,.017);
            flare(contact.o,3.89,AQUA,3.2*power);
            for(int j=0;j<58;j++){
                double age=fract(t*25+rnd(911+j)),a=rnd(651+j);
                opacity=power*(1-age);
                V p=contact.p(-age*(1.2+a*3),age*(1.21*rnd(j*31)-.82)-1.3*age*age,(rnd(491+j)-.5)*age);
                line(p,p.add(.19,.07,0),.026,WHITE,1.8);
            }
            opacity=1;
        }
    }
    // Commuters inside the cabin are modelled as overlapping volumetric forms.
    void passenger(T panel,int i,int side,boolean lead,double sway){
        int k=31*i+37*side+(lead?73:271);
        double seed=rnd(k);
        boolean door=i==1||i==8;
        if(!door){
            box(panel.to(.55,-.19,.49),.84,.35,.53,0x51252c,VELVET);
            if(seed>.16){
                double hh=.19+.22*rnd(539+k);
                T body=panel.to(.49,-.12,.53).rz(.03*sin(8*t+2*k)-.04);
                int coat=new int[]{0x211d2d,0x233849,0x823626,0x584134}[floorMod(hash(k),4)];
                ball(body,.316,hh+.063,.21,coat,VELVET,9,12);
                ball(body.to(0,hh-.056,0),.27,.15,.18,coat,VELVET,7,10);
                T neck=body.to(.018,hh+.065,-.012).ry((seed<.51?-.8:1.04)+.46*sin(k+t*5)).rz(.047*cos(9*t+k));
                cyl(neck.rz(PI*.5),.23,.072,0x785035,VELVET,8);
                ball(neck.to(0,.164,0),.156,.197,.153,0x9a6246,VELVET,8,11);
                ball(neck.to(0,.229,.031),.179,.168,.169,0x251d27,VELVET,8,11);
                for(int dir:new int[]{-1,1}){
                    T shoulder=body.to(.245*dir,hh-.07,.02).rz(dir*.26);
                    ball(shoulder.to(0,-.12,0),.098,.215,.129,coat,VELVET,5,9);
                    ball(neck.to(.063*dir,.169,-.143),.027,.017,.011,INK,MATTE,4,6);
                    ball(neck.to(.151*dir,.153,.0),.024,.042,.039,0xb46749,VELVET,4,6);
                }
                ball(neck.to(0,.118,-.148),.032,.042,.046,0x8b4531,VELVET,5,7);
                ring(neck.to(0,.003,0).rz(PI/2),.139,.047,(i%2==0?0xa02f2e:0x365569),VELVET,16,6);
                if(seed>.66)ball(neck.to(.013,.31,.11),.116,.121,.107,0x281d25,VELVET,6,9);
                if(seed<.4){
                    int hat=i==0?0x8c3f1c:0xa82628;
                    ball(neck.to(0,.278,-.019),.198,.104,.191,hat,VELVET,6,11);
                    ball(neck.to(0,.237,-.117),.194,.033,.159,hat,VELVET,5,10);
                }
                if(i%2==0)box(body.to(.17,.165,-.264).rz(-.08),.15,.25,.054,0x347589,METAL);
            }
        }
        T hold=panel.to(.27,1.05,.22).rz(.12*sin(13*t+.51*i)+sway);
        wire(hold,O,v(0,-.32,0),.026,0x522e23);
        ring(hold.to(0,-.31,0).ry(PI/2),.068,.015,0x65351d,PAINT,14,5);
        if(door)strut(panel,v(.74,-.81,.55),v(.74,1.04,.55),.036,0xd3995a,METAL);
    }
    void rain(){
        for(int j=0;j<5320;j++){
            double x=rnd(831*j)*180-90,y=fract(rnd(j+13)-t*(2.09+rnd(j+48)*.65))*35-14,z=rnd(j+88)*41-15;
            V a=v(x-.13*y,y,z);
            opacity=.12+.35*rnd(j*41);
            line(a,a.add(.095,-.7,.04),.015,j%3==0?0x79bfea:0xb4cefa);
        }
        opacity=1;
    }
}
