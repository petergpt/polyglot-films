import static java.lang.Math.*;

/** A rail launch through open pressure doors, into a rotating outer dock. */
final class Shot11 extends Orbit {
    static final int CAUTION=0xfc6b18,ICE=0x8cf1ff,ION=0x22d8fb,NAVY=0x112133,GRAY=0x365267,TILE=0xe1dbcb,GAS=0x058bad;
    double release,open,ignite,deployed,boost,track;
    V origin;
    @Override void scene(){
        release=sm(0,.192,t);open=sm(.116,.48,t);ignite=sm(.127,.29,t);deployed=sm(.702,.88,t);
        boost=sm(.214,.39,t)*(.8+.2*sin(51*t));track=sm(.025,.48,t);
        double travel=max(0,(t-.175)/.825);
        double z=3*sq(t)+271*sq(travel)+116*sq(sm(.615,1,t));
        double bank=.08*sin(TAU*t)-1.12*sm(.56,.87,t)+.57*sm(.84,1,t);
        double roll=.135-.204*track+.48*sm(.59,.93,t);
        origin=v(2.2*sm(.67,.94,t),-2.07+2.21*sm(.034,.264,t)+2.62*sm(.62,.87,t),z);
        V cam=origin.add(-10.52+12.04*track+7.94*deployed,2.86-3.55*sin(t*PI)+3.47*deployed,-14.5-6.38*track-17.82*deployed);
        V target=origin.add(2.15*(1-track),.021+.64*track,.24+1.27*track);
        view(cam,target,68.58+8.31*boost-16.61*deployed,roll,v(-.45,.49,.541));
        palette(0x315267,0xf1c897,0xffe8b9,0xb7e4f6,0x527095,0x062637,525);
        hazeStart=21;fill=.61;key=.79+.34*open;bounce=.52;bloom=.47;vignette=.698;chroma=1.16;contrast=1.088;
        worldCenter=v(3633,-2021,7820);radius=5200;
        backdrop();
        if(eye.z<72)hall();
        dock();
        stars(5600);
        T craft=I.at(origin).ry(-.5*PI+.061*deployed).rz(.06*release-.064*sm(.29,.46,t)).rx(bank);
        casts(origin,12.2,()->vehicle(craft));
        jet(craft);
        for(int i=0;i<840;i++){
            double x=29.92*(rnd(i+3901)-.5),y=28.1*(rnd(i+799)-.5);
            if(x*x+y*y<62||x*x+y*y>163)continue;
            double d=-16+330*rnd(1081+i);
            if(d<eye.z-1||d>eye.z+62)continue;
            V p=v(x,y,d);
            line(p,p.add(0,0,.096+1.93*t),.014,i%4==0?AMBER:ICE,.76);
        }
    }
    @Override int sky(double x,double y,double z,int px,int py){
        if(eye.z<66&&z>0){
            double d=(66-eye.z)/z;
            if(abs(x*d+eye.x)>15.98*open+.74||abs(y*d+eye.y)>16.34)return hdr(0x081523,1);
        }
        double k=limb(x,y,z);
        if(k<-.056)return cosmos(x,y,z);
        if(k<0)return add(hdr(0x171126,1),0xff9240,2.71*exp(k*145));
        double d=x*worldCenter.x+y*worldCenter.y+z*worldCenter.z-radius*sqrt(k);
        double u=(x*d-worldCenter.x)/radius,v=(y*d-worldCenter.y)/radius,a=(z*d-worldCenter.z)/radius;
        double day=sat(.31+sun.x*u+sun.y*v+sun.z*a);
        double q=v-.21*u+.094*a;
        double fb1=fb(259*u+211*a+22*t,794*q);
        double fb2=fb(338*u+641*a+17*fb1,761*q+30*fb1);
        double layer=1.09*fb(104*u+63*a,1921*q+26*fb2)+.41*fb1+.16*fb2;
        int band=mix(0x7f2842,0xf88239,sm(.38,.99,layer));
        band=mix(band,0xffe2b7,sm(.81,1.35,layer));
        return add(hdr(band,.45+day),0xffad58,1.77*exp(-k*28)+.37*pow(1-sqrt(k),2));
    }
    void hall(){
        for(int j=-2;j<=6;j++){
            double z=10*j+1;
            if(z+6<eye.z)continue;
            for(int i=0;i<16;i++){
                T wall=I.to(0,0,z).rz(i*TAU/16).to(0,14.31,0);
                int c=(i%2==0)?0x385368:0x24374c;
                box(wall,5.86,.51,10.01,NAVY,MATTE);
                box(wall.to(0,-.38,.19),5.35,.47,8.69,c,PAINT);
                box(wall.to(0,-.67,4.39),5.57,1.16,.71,0x182739,PAINT);
                box(wall.to(0,-1.24,4.39),5.26,.34,.192,GRAY,METAL);
                int mode=(i+1)%4;
                if(mode==0||mode==2){
                    box(wall.to(-.52,-.77,0),1.89,.63,7.91,NAVY,PAINT);
                    for(int k=-1;k<=1;k++){
                        T lamp=wall.to(-.52,-1.11,k*2.33);
                        boolean warm=(j%3==1&&i%4==1);
                        box(lamp,1.21,.129,1.94,warm?CAUTION:ICE,EMIT);
                        flash(lamp.p(0,-.13,0),2.91,warm?CAUTION:ICE,.49);
                    }
                    for(int k=0;k<6;k++)box(wall.to(1.15,-.873,-2.92+k*1.28).ry(-.37),.74,.29,.21,STEEL,METAL);
                }else{
                    for(int k=0;k<3;k++){
                        T bar=wall.to(-1.94+k*.43,-.95,0).ry(PI/2);
                        cyl(bar,10,.18,k==1?CAUTION:STEEL,METAL,8);
                    }
                    box(wall.to(.98,-.81,0),2.73,.65,7.93,0x172432,METAL);
                    for(int k=0;k<6;k++){
                        T cell=wall.to(.93,-1.17,-3.12+k*1.26);
                        box(cell,2.24,.39,.938,k%3==0?GRAY:0x122131,MATTE);
                        box(cell.to(-.71,-.202,0),.48,.14,.094,k%3==0?AMBER:ION,EMIT);
                    }
                }
            }
        }
        for(int sign:new int[]{-1,1}){
            T door=I.to((8.77+15.61*open)*sign,0,67);
            box(door,16.11,31,1.74,0x26374d,METAL);
            box(door.to(-sign*7.41,0,-.94),1.17,31,.51,CAUTION);
            for(int j=-7;j<=7;j++){
                T tile=door.to(0,2.13*j,-1.19);
                box(tile,12.45,1.73,.64,GRAY);
                box(tile.to(-sign*7.231,0,-.092),.271,1.937,.21,EMERALD,EMIT);
                box(tile.to(-sign*2.067,.28,-.386),6.8,.16,.15,CHARCOAL);
            }
            T rail=I.to(sign*3.51,-10.96,23);
            box(rail,1.62,1.56,83,CHARCOAL,METAL);
            box(rail.to(0,.91,0),.86,.36,83,CAUTION);
            for(int j=-3;j<13;j++){
                T track=rail.to(0,1.18,j*5.968-29);
                int c=abs(j-11*t)<1.23?ICE:AMBER;
                box(track,1.13,.29,4.76,c,EMIT);
            }
            for(int j:new int[]{-1,1}){
                T clamp=I.to(0,-9.36,3.31*j);
                V base=v(sign*3.51,0,0),grip=v(sign*(1.41+4*release),5.99-4.16*release,0);
                beam(clamp,base,grip,1.19,1,CAUTION,PAINT);
                strut(clamp,base.add(sign*.81,0,0),grip.add(0,-1,0),.23,STEEL,CHROME);
                box(clamp.to(grip),1.65,.67,1.34,STEEL,METAL);
            }
        }
    }
    void dock(){
        T hub=I.to(0,0,304).rz(-.77*t);
        T wheel=hub.ry(-.5*PI);
        ring(wheel,30.46,2.18,CHARCOAL,METAL,124,12);
        ring(wheel.to(-2.23,0,0),30.13,.46,ION,EMIT,115,6);
        ring(wheel.to(.87,0,0),44.17,.86,NAVY,METAL,114,7);
        for(int i=0;i<48;i++){
            T arm=hub.rz(i*TAU/48);
            T foot=arm.to(0,32.14,0);
            box(foot,3.05,5.18,7.42,i%4==0?CAUTION:TILE,PAINT);
            box(foot.to(0,-1.04,-3.94),2.29,1.53,.75,NAVY,METAL);
            box(foot.to(0,-1.04,-4.36),1.81,.29,.211,i%4==0?AMBER:ICE,EMIT);
            box(foot.to(0,2.91,0),1.83,1.79,5.83,GRAY,METAL);
            if(i%3==0){
                T spoke=arm.to(0,40.27,0);
                box(spoke,1.51,14.71,2.71,CHARCOAL,METAL);
                for(int k:new int[]{-1,1})strut(spoke,v(0,-5,0),v(6*k,3,0),.34,TILE,METAL);
                box(spoke.to(0,6.17,0),7.16,4.16,10.42,NAVY,METAL);
                box(spoke.to(0,6.71,-5.49),5.52,2.68,1.41,CAUTION);
                bulb(spoke.to(0,8.13,-5.97),.46,RED,1.12);
            }
        }
    }
    void vehicle(T g){
        lathe(g,0x859094,METAL,24,-5.96,.89,-5.14,1.55,-3.21,1.79,3.94,1.67,6.81,.78,7.34,.17);
        box(g.to(-.38,-.46,0),9.26,2.21,3.18,0x2c4051,METAL);
        for(int sign:new int[]{-1,1}){
            T flank=g.to(.71,.34,sign*1.46);
            box(flank,8.87,1.73,1.03,TILE);
            for(int j=0;j<6;j++){
                T tile=flank.to(-3.92+j*1.34,.094,sign*.53);
                box(tile,1.19,1.37,.31,j<2?CAUTION:TILE,PAINT);
                if(j%2==1)box(tile.to(0,-.26,sign*.17),.67,.17,.128,CHARCOAL);
            }
            T pilot=g.to(4.13,.974,.63*sign).rz(-.171);
            ball(pilot,2.42,.921,.93,NAVY,METAL);
            ball(pilot.to(.058,.14,0),2.19,.888,.884,GLAZE,GLASS);
            for(int k=-2;k<3;k++)ring(pilot.to(.613*k,0,0),.99-.06*abs(k),.041,TILE,PAINT,24,6);
            T root=g.to(.57,-.27,1.44*sign);
            foil(root,2.57*sign,8.51,6.42,1.36,.701,.14,CAUTION,PAINT,7);
            T lift=root.to(-1.06,.64,2.22*sign);
            T arm=lift.rx(-sign*(1.01-.83*deployed));
            cyl(lift,3.56,.534,STEEL,METAL,16);
            foil(arm,sign*3.81,4.98,2.12,1.11,.03,.131,TILE,METAL,8);
            for(int i=0;i<3;i++){
                T fin=arm.to(-2.24+.079*i,.031,sign*(.89+i*.71));
                box(fin,.26,.13,.58,CHARCOAL);
                box(fin.to(-.137,0,0),.023,.068,.32,i==1?ICE:CAUTION,EMIT);
            }
            T tip=arm.to(-.96,0,3.64*sign);
            box(tip,2.83,.51,.48,CAUTION);
            lathe(tip,TILE,PAINT,13,-1.73,.15,-1.12,.48,.89,.53,1.96,.141);
            bulb(tip.to(-1.73,0,0),.139,sign==1?RED:EMERALD,.92);
            foil(tip,sign*(.82+2.23*deployed),2.93,.67,1.71,.12,.13,CAUTION,PAINT,6);
            motor(g.to(-3.84,.51,sign*3.39),1.16);
            motor(g.to(-3.71,-1.44,sign*1.67),.934);
        }
        box(g.to(-.53,1.56,0),7.44,.62,2.28,CHARCOAL,METAL);
        for(int i=0;i<7;i++)box(g.to(-3.42+i*.97,1.91,0).rz(.165),.75,.321,1.84,i==1||i==5?CAUTION:TILE);
        for(int i=0;i<7;i++)box(g.to(-5.65,-.68+i*.232,0),.58,.091,1.38,i==4?ION:NAVY,i==4?EMIT:METAL);
        box(g.to(-5.82,.93,0),.54,.39,2.14,CAUTION);
        box(g.to(-6.108,.944,0),.091,.23,1.91,NAVY);
        for(int j=-4;j<=4;j++)box(g.to(-6.164,.943,j*.186),.039,.098,.139,j>1?AMBER:ION,EMIT);
        for(int j:new int[]{-1,1}){
            box(g.to(-5.16,.031,1.32*j),.66,1.55,.28,TILE);
            box(g.to(-5.5,.031,1.32*j),.21,1.25,.18,GRAY,METAL);
            for(int k=-3;k<=3;k++)box(g.to(-5.632,k*.181,1.32*j),.104,.069,.14,k<0?AMBER:CAUTION,k<0?EMIT:PAINT);
        }
        for(int j=0;j<7;j++)for(int side:new int[]{-1,1}){
            T hatch=g.to(-3.42+j*.97,2.089,side*.741).rz(.165);
            cyl(hatch.rz(PI/2),.071,.08,GRAY,METAL,8);
        }
        
        bulb(g.to(-2.31,2.38,0),.149,RED,.72+.64*sin(26*t));
    }
    void motor(T unit,double size){
        T g=unit.scale(size);
        lathe(g,CHARCOAL,METAL,28,-2.52,1.031,-2.08,.878,-1.17,1.06,1.841,1.06,3.114,.879,4.31,.39);
        for(int i=0;i<5;i++){
            double u=-1.09+.685*i;
            cyl(g.to(u,0,0),.628,1.147,i==1||i==2?CAUTION:TILE,PAINT,28);
        }
        ring(g.to(-2.49,0,0),1.014,.113,STEEL,CHROME,36,8);
        for(int i=0;i<16;i++){
            T vane=g.rx(TAU*i/16);
            box(vane.to(-1.84,1,0).rz(.043),1.24,.187,.243,i%4==0?CAUTION:0x596575,METAL);
            box(vane.to(-2.575,.99,0),.089,.162,.146,0x415569,METAL);
            if(i%4==2)box(vane.to(-2.624,1.01,0),.042,.129,.077,AMBER,EMIT);
            if(i%2==0)for(int k=0;k<3;k++)box(vane.to(.21+.281*k,1.164,0),.099,.061,.33,GRAY,METAL);
            if(i%4==0)box(vane.to(1.91,1.07,0),1.69,.23,.29,CHARCOAL,METAL);
        }
        ring(g.to(-2.45,0,0),.824,.074,mix(AMBER,ICE,ignite),EMIT);
        cyl(g.to(-2.39,0,0),.14,.84,mix(0x2d1209,0x0d3258,ignite),EMIT,34);
        for(int j=0;j<24;j++){
            T iris=g.rx(j*TAU/24+4.1*t);
            box(iris.to(-2.469,.582,0).rx(.38),.041,.362,.074,mix(0x682907,0x2a83ad,ignite),EMIT);
        }
        ring(g.to(-2.48,0,0),.558,.048,mix(0xaa3b10,0x0bb5c6,ignite),EMIT,32,5);
        cyl(g.to(-2.5,0,0),.09,.391,mix(0x441310,ION,ignite),EMIT,32);
        ring(g.to(-2.58,0,0),.305,.062,mix(0x982610,ICE,ignite),EMIT,32,5);
        cyl(g.to(-2.58,0,0),.076,.212,mix(0x441610,WHITE,ignite),EMIT,16);
    }
    void jet(T g){
        for(int side:new int[]{-1,1})for(int type=0;type<2;type++){
            T exhaust=type==0?g.to(-6.84,.51,side*3.39):g.to(-6.13,-1.44,side*1.67);
            int c=mix(AMBER,ION,ignite);
            flare(exhaust.o,3.58,c,.17+ignite*.7);
            if(ignite<=0)continue;
            // Truncated exhaust diamonds detach as soon as the rail lets go.
            for(int n=1;n<=3;n++){
                double len=(.37+4.91*boost)*n/3.;
                V flame=exhaust.p(-len,0,0);
                sprite(flame,.418,.418,ION,ignite*boost*.13,0,n);
            }
            for(int i=0;i<13;i++){
                double q=i/13.,width=.61*(1-.81*q);
                double len=(.41+5.11*boost)*q;
                V p=exhaust.p(-len,0,0);
                sprite(p,width,width,ION,(1-q)*.29*ignite,0,i);
                sprite(p,.54*width,.54*width,ICE,(1-q)*.28*ignite,3,i);
            }
        }
    }
}
