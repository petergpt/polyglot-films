import static java.lang.Math.*;

/** Low-level water drop over a crown fire. */
final class Shot5 extends Weather {
    static final int ORANGE=0xfe5214,RESCUE=0xffc836,BLANKET=0xe2e3d4,BLACK=0x19191c;
    double follow,doors;
    V craft;
    V path(double f){return v(-23+58*f,18.6-4.37*sm(0,.39,f)+7.41*sm(.50,.97,f),-1.26+1.4*sin(5*f));}
    @Override void scene(){
        coarseCloud=true;
        follow=sm(.25,.91,t);
        craft=path(t);
        V fire=v(13.4,2.5,.11);
        V target=craft.add(-1,-.51,0).lerp(fire,.498*follow);
        V viewPos=v(craft.x+11-14*t,24.53-11.38*t,-15.41-4.57*sin(t*PI)).lerp(v(11.5,11.1,-42.7),follow);
        view(viewPos,target,58+8*follow,(-5+9*t+1.2*sin(t*4.3))*D,v(-.32,.28,.88));
        palette(0x271c29,0xb25624,0xffb459,0xe9f6ff,0xff884c,0x8a3523,208);
        hazeStart=23;fill=.74;bounce=.52;key=1.26;contrast=1.13;chroma=1.04;bloom=.45;vignette=.55;grain=2.67;
        backdrop();upper=0x6486a1;horizon=0xeb9951;forest();
        T machine=I.at(craft).ry(-.11+.36*sm(.57,.94,t)).rz(-.079+.27*sm(.39,.86,t)).rx(-.16+.57*sm(.45,.78,t));
        doors=sm(.118,.22,t)*(1-sm(.633,.74,t));
        casts(craft,12.1,()->helicopter(machine));
        flames();
        water();
        ash();
        sunLens(.73);
    }
    @Override int sky(double x,double y,double z,int px,int py){
        double a=x*sun.x+y*sun.y+z*sun.z;
        double f=fb(201*x+61*z+t*52,181*y-77*z-t*19)+fb(41*x+t*13,31*y-t*5)*.61;
        double dark=sm(.46,1.09,f);
        int c=skyBase(max(.0,y*.56),a);
        c=blend(c,hdr(0x32212a,1),.75*dark);
        if(y<-.021){
            double d=-eye.y/y;
            double u=eye.x+x*d,v=eye.z+z*d;
            double q=fb(3*u,4*v)+.26*fb(46*u,33*v);
            int ground=hdr(mix(0x100f12,0x73411c,sat(q-.23)),1.25);
            c=blend(ground,c,sm(38,119,d));
        }
        return c;
    }
    void forest(){
        for(int i=0;i<1200;i++){
            double x=211*rnd(786+i)-106,z=3.2+87*rnd(4921+i);
            double tree=3.71+9.14*rnd(84+i)+z*.07;
            if(x<23&&x>-7&&z<10)tree*=.49;
            P p=raw(v(x,tree*.5,z),0);
            if(p.z<=0||p.x<-128||p.x>W+128)continue;
            double y0=0;
            tree+=2.5*sin(x*.11)*sm(15,82,z)+max(0,z-13)*.20;
            T tr=I.to(x,y0,z).rz(.013*sin(6*t+i)).scale(tree);
            double fire=bell(z,11,19);
            int bark=mix(0x130f13,0x562519,fire*rnd(i));
            rod(tr.o,tr.p(0,1,0),.018*tree,bark,MATTE,4);
            boolean black=i%4==0||z<10;
            for(int j=0;j<6;j++){
                double height=.32+j*.093;
                if(black){
                    for(int side=-1;side<=1;side+=2)
                        wire(tr,v(0,height,0),v(.13*side*(1-.12*j),height+.14,.05*sin(i+j)),.008,bark);
                } else{
                    T b=tr.to(0,height,0).rz(.5*PI);
                    double r=.157-.014*j;
                    curve(b,0,r*.8,.238,0,mix(0x111615,0x37251d,rnd(149+i+j)),MATTE,6);
                    if(z<32)for(int k=0;k<9;k++){
                        T crown=tr.to(0,height,0).ry(k*TAU/9+i+j*.31).rz(-.13-.36*rnd(i*k+112*j));
                        double span=r*(.66+.77*rnd(i*313+j*23+k));
                        face(crown,v(0,.07,0),v(.42*r,0,-.04),v(span,-.077,0),v(.42*r,0,.04),0x27191a,MATTE);
                    }
                }
            }
            if(i%17==0)puff(tr.p(.16,.82,-.11),tree*.95,tree*.59,0x6d4334,.22,i);
        }
    }
    void helicopter(T s){
        // Enclosed cockpit, broad rescue cabin, external reservoirs and service hatch.
        ball(s,4.84,1.53,1.46,RESCUE,ENAMEL,32,24);
        box(s.to(-.21,-.11,0),4.69,2.39,2.94,RESCUE,PAINT);
        ball(s.to(2.33,.19,0),2.62,1.396,1.417,0x163242,GLASS,27,29);
        ball(s.to(3.08,-.62,0),1.79,.65,1.21,0xd54218,ENAMEL,18,21);
        for(int sign:new int[]{-1,1}){
            T side=s.to(0,0,1.465*sign);
            box(side.to(0,-.51,0),4.59,.45,.071,RED,ENAMEL);
            for(int j=0;j<5;j++){
                T stripe=side.to(-1.82+.22*j,-.51,sign*.055).rz(-.44);
                box(stripe,.104,.483,.042,BLANKET,PAINT);
            }
            T insignia=side.to(.33,-.53,sign*.069).ry(-PI/2*sign);
            cyl(insignia,.12,.314,0x27363d,ENAMEL,24);
            ring(insignia.to(.061,0,0),.31,.027,BLANKET,METAL,22,5);
            for(int j:new int[]{-1,1}){
                T pinion=insignia.rx(.4*sign*j);
                face(pinion,v(.08,0,0),v(.08,.11,j*.083),v(.08,.013,j*.279),v(.08,-.081,j*.11),IVORY,METAL);
            }
            box(side.to(0,-.16,0),4.59,.11,.078,IVORY,METAL);
            for(int j=0;j<3;j++){
                T window=side.to(-1.47+j*1.39,.59,0);
                box(window,1.24,1.079,.123,CHARCOAL,RUBBER);
                box(window.to(0,0,.079*sign),1.094,.93,.068,GLAZE,GLASS);
                box(window.to(.31,-.852,.12*sign),.31,.083,.12,CHARCOAL,METAL);
            }
            for(int j=0;j<14;j++)bead(side.to(-2.07+.31*j,-.91,.05*sign),.025,STEEL,METAL);
            // Cockpit contour drawn on the same ellipsoid as the glazing.
            for(double theta:new double[]{.66,1.19}){
                V last=null;
                for(int j=0;j<=19;j++){
                    double a=-.21+j*.088;
                    V p=s.p(2.33+2.653*cos(theta)*cos(a),.19+1.44*sin(a),sign*1.45*sin(theta)*cos(a));
                    if(last!=null)rod(last,p,.069,RESCUE,PAINT,6);
                    last=p;
                }
            }
            V last=null;
            for(int j=0;j<=24;j++){
                double a=1.68*j/24;
                V p=s.p(2.33+2.681*cos(a),.05,sign*1.46*sin(a));
                if(last!=null)rod(last,p,.048,RESCUE,PAINT,6);
                last=p;
            }
            for(int j=0;j<=2;j++){
                box(side.to(-1.07+j*1.39,.18,.096*sign),.21,.071,.088,ALUM,METAL);
                box(side.to(-1.99+j*1.40,.05,.056*sign),.04,2.13,.054,0x674128,METAL);
            }
            T top=s.to(-.83,1.41,sign*.73);
            ball(top,2.32,.62,.61,ORANGE,ENAMEL,14,15);
            cyl(top.to(1.67,.04,0),.41,.494,BLACK,METAL,17);
            ring(top.to(1.89,.04,0),.459,.06,ALUM,METAL,27,6);
            for(int j=-3;j<=3;j++)box(top.to(1.927,.09*j,0),.059,.042,.83,STEEL,METAL);
            cyl(top.to(-1.96,.02,0),.79,.367,STEEL,METAL,17);
            cyl(top.to(-2.37,.02,0),.068,.301,BLACK,MATTE,17);
            for(int j:new int[]{-1,1}){
                V a=v(1.41*j,-.93,1.14*sign),b=v(1.81*j,-2.17,1.89*sign);
                strut(s,a,b,.092,ALUM,METAL);
            }
            strut(s,v(-2.84,-2.18,sign*1.89),v(2.67,-2.18,sign*1.89),.113,BLACK,RUBBER);
            strut(s,v(2.67,-2.18,sign*1.89),v(3.18,-1.98,sign*1.89),.112,STEEL,METAL);
            bulb(top.to(.32,.48,.32*sign),.083,sign==1?PINKISH:EMERALD,.51+1.16*bell(fract(t*7),.26,.1));
        }
        T tank=s.to(.17,-1.59,0);
        box(tank,4.63,.86,2.47,ORANGE,ENAMEL);
        for(int side:new int[]{-1,1})for(int j=0;j<7;j++){
            T b=tank.to(-1.88+j*.62,0,1.273*side);
            box(b,.34,.36,.042,0xd73714,PAINT);
            for(int k=-1;k<=1;k++)box(b.to(0,.081*k,.031*side),.23,.029,.032,0x812910,MATTE);
        }
        for(int i=-3;i<=3;i++)box(tank.to(.63*i,0,0),.097,.95,2.56,ALUM,METAL);
        box(tank.to(0,-.494,0),3.66,.094,2.31,BLACK,MATTE);
        for(int i:new int[]{-1,1})box(tank.to(0,-.58,i*1.13).rx(-1.17*i*doors).to(0,0,-i*.53),3.83,.11,1.14,RED,PAINT);
        // Tail boom and stabilisers.
        T boom=s.to(-2.5,.48,0).rz(-.089);
        lathe(boom,RESCUE,ENAMEL,18,-8.26,.24,-6.16,.34,-1.83,.61,0,.85);
        for(int j=0;j<3;j++)cyl(boom.to(-6.4+j*.61,0,0),.31,.353+.043*j,RED,PAINT,14);
        T fin=boom.to(-7.92,0,0);
        foil(fin.rx(-PI/2),2.43,1.57,.99,.43,0,.089,RED,ENAMEL,5);
        foil(fin.rx(PI/2),1.19,1.17,.46,.39,0,.089,RED,PAINT,5);
        for(int i:new int[]{-1,1})foil(boom.to(-5.39,.08,0),2.11*i,.99,.61,.27,.14,.092,RESCUE,ENAMEL,3);
        T tail=fin.to(-.21,1.31,-.43).ry(PI/2);
        ring(tail,1.19,.078,RESCUE,PAINT,35,5);
        prop(tail,1.11,5,21*t,ALUM);
        if(!inLight){
            for(int j=0;j<5;j++){
                T blade=tail.to(.094,0,0).rx(21*t+TAU*j/5);
                opacity=.47;
                box(blade.to(0,.62,0),.067,.92,.116,0x303e46,PAINT);
                opacity=1;
                wire(blade,v(.063,.91,0),v(.063,1.11,0),.055,0xffdf86);
            }
        }
        bulb(fin.to(-.44,2.41,0),.13,RED,.54+bell(fract(6*t),.48,.18)*2);
        flare(s.p(4.9,-.61,-.31),2.3,0xffe4bf,1.45);
        T spindle=s.to(.11,2.18,0).rz(PI/2);
        cyl(spindle,1.37,.194,STEEL,METAL);
        cyl(spindle.to(.38,0,0),.28,.68,BLACK,METAL);
        ring(spindle.to(.53,0,0),.46,.071,ALUM,METAL);
        for(int i=0;i<5;i++)strut(spindle,v(-.31,.24*cos(i*TAU/5),.24*sin(i*TAU/5)),v(.49,.69*cos(i*TAU/5),.69*sin(i*TAU/5)),.067,STEEL,METAL);
        if(!inLight){
            boolean old=readLight;readLight=false;
            for(int i=0;i<5;i++){
                T hub=s.to(.11,2.69,0).ry(t*25.7+i*TAU/5);
                box(hub.to(0,.023,.88),.32,.161,1.66,STEEL,METAL);
                bead(hub.to(0,.14,.61),.12,ALUM,CHROME);
                wire(hub,v(.19,.07,1.51),v(.23,.48,8.31),.041,0xd2c5a1);
            }
            for(int i=0;i<5;i++)for(int j=-8;j<=8;j++){
                double phase=t*25.7+i*TAU/5+j*.019;
                T wing=s.to(.11,2.69,0).ry(phase);
                opacity=.171-.0145*abs(j);
                face(wing,v(-.19,0,.24),v(-.38,.47,8.31),v(.25,.49,8.31),v(.21,0,.24),0x485765,PAINT);
                face(wing,v(-.35,.47,7.8),v(-.36,.47,8.31),v(.15,.49,8.31),v(.15,.48,7.8),RESCUE,PAINT);
            }
            readLight=old;opacity=1;
        }
    }
    static final int PINKISH=0xff2918;
    // The downward column spreads as it falls, then vents steam and spray along the ground.
    void water(){
        for(int j=0;j<1860;j++){
            double birth=.19+.484*rnd(j*3+17),age=(t-birth)*6;
            if(age<0||age>2.7)continue;
            V origin=path(birth);
            double x=origin.x+.19+2.7*(rnd(17*j)-.5)+(9.16+rnd(41*j))*age-.51*age*age;
            double z=origin.z+(rnd(621*j)-.5)*(1.8+age*2.83);
            double y=origin.y-2.04-age*(3.15+1.98*rnd(j*31))-4.91*age*age;
            V a=v(x,y,z);
            int water=mix(0x7493a1,0xf5f2db,rnd(j+518));
            if(y>0){
                if(j%3==0)puff(a,.16+age*.44,.34+age*.57,water,.56,j);
                else{
                    opacity=.76;
                    line(a,a.add(.117,-.42-.35*age,.03),.025+.088*rnd(j),water);
                    opacity=1;
                }
            }else{
                double life=sat(-y/29);
                if(life>=1)continue;
                double size=.46+1.78*life;
                V p=v(x-.5*life,.55+life*5+1.31*sin(5*age+9*j),z+3*life*sin(j*21));
                if(j%4==0)puff(p,size*1.81,size*1.5,water,.31*(1-life),j);
                sprite(p,.117,.071,WHITE,.54*(1-life),0,j);
            }
        }
    }
    void flames(){
        for(int j=0;j<104;j++){
            double x=113*rnd(j+451)-51,z=2.11+25*rnd(j+287);
            double live=1-sm(.28,.53,t-x/58)*bell(x,11,22)*sm(21,1,z);
            double size=2.3+7.3*rnd(271+j);
            V a=v(x,1.61,z);
            fire(a,size*live,j);
            for(int k=0;k<2;k++){
                double age=fract(t*.89+rnd(j*217+k*71));
                V cloud=a.add(-age*8,age*(7.5+size*1.47)+size*.31,age*2.5);
                double scale=(.27+age*.61)*size;
                int c=mix(0xa7461b,0x281d1f,sm(.06,.91,age));
                puff(cloud,scale,scale*1.12,c,.58*sin(age*PI)*live,j*14+k);
            }
        }
    }
    void fire(V base,double size,int id){
        P p=raw(base,0);
        if(p.z<1||size<.15)return;
        double scale=lens*size/p.z;
        int x0=max(0,(int)(p.x-scale*.67)),x1=min(W,(int)(p.x+scale*.56));
        int y0=max(0,(int)(p.y-scale)),y1=min(H,(int)(p.y+scale*.37));
        x0&=~1;y0&=~1; if(x0>=x1||y0>=y1)return;
        for(int y=y0;y<y1;y+=2)for(int x=x0;x<x1;x+=2){
            int idx=y*W+x;
            if(depth[idx]>p.d*1.04)continue;
            double u=(x-p.x)/scale,v=(p.y-y)/scale;
            double a=fb(u*74+id*51,v*41-t*231);
            double q=fb(u*97+id*93,v*96-t*451);
            double f=.92-abs(u+.24*v+.45*(a-.5))*3.31-v+1.11*(q-.53);
            f*=sm(-.36,.078,v)*sm(1,.78,v)*sm(.53,.35,abs(u+.21*v));
            if(f<=0)continue;
            int tint=mix(0xff3b09,0xffeb63,sm(.26,1.14,f));
            double gl=min(1.28,f*1.19);
            col[idx]=add(col[idx],tint,gl);col[idx+1]=add(col[idx+1],tint,gl);
            col[idx+W]=add(col[idx+W],tint,gl);col[idx+W+1]=add(col[idx+W+1],tint,gl);
        }
    }
    void ash(){
        for(int i=0;i<1246;i++){
            double phase=fract(1.16*t+rnd(i*37+41));
            V a=v(86*rnd(431+i)-40-phase*8,phase*27,-12+34*rnd(171+i));
            double s=.021+.062*rnd(518+i);
            sprite(a,s*2,s,0xff7112,1.51*sin(phase*PI),0,i);
        }
    }
}
