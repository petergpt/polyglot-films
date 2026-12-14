import static java.lang.Math.*;

/** A folding sunlight collector. The pleats smooth as tension builds in its radial wires. */
final class Shot3 extends Orbit {
    static final int CORK=0x8c4518,TUNGSTEN=0x413a38,ELECTRIC=0x58d7ff;
    static final int PETALS=10;
    double extension;
    @Override void scene(){
        double depart=sm(.02,.95,t);
        extension=sm(.075,.86,t);
        double range=11.46+26.08*depart+3.48*t;
        double azimuth=-.34+.76*t;
        view(v(sin(azimuth)*range,(.28-.25*t)*range,-cos(azimuth)*range),
             v(.27+.87*sin(PI*t),-.17,.23),57,(-26+49*t)*D,v(-.65,.225,1));
        palette(0x020e27,0x59718b,0xffecd0,0x7d9ccd,0x91acf7,0x182343,25000);
        worldCenter=v(1130,-4080,4690);radius=4120;spin=31*t;
        backgroundSetup();
        backdrop();stars(4200);
        T hub=I.ry(PI/2-.82+1.64*t).rz(-.07+.64*t).rx(.37+t*1.38);
        casts(O,11.38,()->vessel(hub));
        lensFlare();
    }
    void backgroundSetup(){
        fill=.63;bounce=.58;key=1.4;chroma=1.07;exposure=.99;bloom=.43;
        contrast=1.047;vignette=.56;grain=1.14;
    }
    @Override int sky(double x,double y,double z,int px,int py){
        return earth(x,y,z,cosmos(x,y,z));
    }
    void lensFlare(){
        double edge=limb(sun.x,sun.y,sun.z);
        if(edge<0)sunLens(1.4);
    }
    void vessel(T s){
        for(int i=0;i<PETALS;i++){
            T petal=s.rx(TAU*i/PETALS);
            membrane(petal,i);
            boom(petal.rx(PI/PETALS),i);
        }
        // Hexagonal bus, heat shield, instrument stacks and reaction-control nozzles.
        cyl(s,2.26,1.05,ALUM,METAL,10);
        for(int i=0;i<10;i++){
            T unit=s.rx((i+.5)*TAU/10).to(0,1.03,0);
            box(unit.to(.26,.0,0),1.63,.20,.571,0xb2702b,METAL);
            box(unit.to(.53,.132,0),.87,.13,.51,CHARCOAL,PAINT);
            for(int j=0;j<6;j++)box(unit.to(.18+j*.126,.207,0),.027,.058,.45,ALUM,METAL);
            T support=unit.to(-.85,.18,0);
            box(support,.66,.42,.54,0x78472e,METAL);
            cyl(support.to(-.16,.16,0).rz(PI/2),.35,.157,STEEL,METAL,12);
            if(i%2==0){
                T probe=support.to(.13,.20,0).rz(.51);
                rod(probe.o,probe.p(.74,0,0),.065,BRASS,METAL,7);
                box(probe.to(.75,0,0),.31,.18,.27,ALUM,METAL);
                bulb(probe.to(.91,0,0),.045,i==4?AMBER:ELECTRIC,.6+.5*sin(t*9+i));
            }
        }
        for(int k=0;k<4;k++)ring(s.to(-1.13+k*.733,0,0),1.223,.064,k%2==1?BRASS:STEEL,METAL,48,7);
        lathe(s,0xbb833c,METAL,40,1.06,1.05,1.26,1.12,1.39,.92,1.52,.73);
        cyl(s.to(1.52,0,0),.22,.794,TUNGSTEN,METAL,36);
        for(int k=0;k<2;k++)ring(s.to(1.63+k*.077,0,0),.712-.09*k,.035,k==0?ALUM:STEEL,CHROME);
        ball(s.to(1.614,0,0),.248,.605,.605,0x235982,GLASS,15,32);
        ring(s.to(1.774,0,0),.461,.019,ELECTRIC,EMIT);
        flash(s.p(1.866,0,0),.85,ELECTRIC,.43+.23*cos(8*t));
        for(int i=0;i<6;i++){
            T camera=s.rx(i*PI/3).to(1.4,.89,0);
            box(camera,.47,.25,.25,i%2==0?ALUM:TUNGSTEN,METAL);
            cyl(camera.to(.22,0,0),.23,.09,STEEL,CHROME,14);
            bead(camera.to(.34,0,0),.057,i==1?ELECTRIC:GOLD,EMIT);
        }
        T radio=s.to(-1.36,0,0).ry(PI);
        cyl(radio,.54,.664,TUNGSTEN,METAL);
        lathe(radio.to(.27,0,0),IVORY,METAL,28,0,.27,.24,.95,.55,1.31,.57,1.31,.32,.95,.041,.19);
        ring(radio.to(.56,0,0),1.32,.034,ALUM,METAL,45,6);
        for(int k=0;k<14;k++){
            T rib=radio.rx(k*TAU/14);
            strut(rib,v(.02,.51,0),v(.21,.95,0),.024,STEEL,METAL);
            strut(rib,v(.21,.95,0),v(.55,1.31,0),.024,STEEL,METAL);
        }
        for(int j=0;j<4;j++){
            T q=radio.rx(j*PI*.5);
            strut(q,v(.69,.97,0),v(1.45,.08,0),.035,GOLD,METAL);
        }
        cyl(radio.to(1.49,0,0),.31,.135,CHARCOAL,METAL,14);
    }
    double span(int i){return 1.93+7.51*sm(.09+.007*i,.79+.006*i,t);}
    V film(double r,double u,int i){
        double f=sm(.09+.007*i,.79+.006*i,t);
        double dist=lerp(1.27,span(i),r);
        double width=dist*tan(PI/PETALS)*(.899-.49*sm(.66,1,r)*f);
        double wrinkle=.035*noise(r*26+i*10,u*11+61);
        double fold=sin(PI*14*r)*(.197-.168*f)+.049*cos(7*u+3*r+2*i);
        double ripple=sin(23*r-14*t+i*.7+3.32*u)*(.023+.07*sin(t*PI));
        double pressure=(1-u*u)*(.61*sin(PI*r)*f+.096);
        double ax=(1-f)*r*1.62-1.5*sq(r)*f+pressure+fold+ripple+wrinkle+u*r*.43;
        return v(ax,dist,u*width+.42*sq(r));
    }
    void membrane(T s,int i){
        int m=24,n=61;
        P[] last=new P[m+1];
        for(int j=0;j<=n;j++){
            double r=j/(double)n;
            P prev=null,old=null;
            for(int k=0;k<=m;k++){
                double u=2.*k/m-1;
                V a=film(r,u,i),p=s.p(a);
                P pt;
                if(inLight)pt=raw(p,0);
                else{
                    V dr=film(r+.004,u,i).sub(film(r-.004,u,i));
                    V du=film(r,u+.013,i).sub(film(r,u-.013,i));
                    V norm=s.n(dr.cross(du));
                    V dir=eye.sub(p).unit();
                    double inc=norm.dot(sun),cosV=norm.dot(dir);
                    double align=abs(2*cosV*inc-dir.dot(sun));
                    double facet=.86+.24*rnd(i*74+j/4*7+k/3);
                    double spec=pow(align,21),gleam=pow(align,112);
                    double heat=facet*(.13+.76*abs(inc)+.24*abs(cosV));
                    double spectral=.5+.5*sin(16*abs(cosV)+4*inc+r*4+u);
                    double red=242*heat+86*spec+212*gleam;
                    double green=(78+54*spectral)*heat+116*spec+196*gleam;
                    double blue=(24+37*(1-spectral))*heat+123*spec+162*gleam;
                    double cool=.93*sm(.61,.015,abs(cosV));
                    if(k%6==0||j%9==0){red*=.77;green*=.71;blue*=.65;}
                    pt=raw(p,lerp(red,79,cool),lerp(green,102,cool),lerp(blue,181,cool));
                    pt.occ=.16f;
                }
                if(j>0&&k>0)quad(old,last[k],pt,prev);
                old=last[k];prev=last[k]=pt;
            }
        }
        for(int l=0;l<=4;l++){
            double u=l*.5-1;
            V prev=null;
            for(int j=0;j<=48;j++){
                V a=s.p(film(j/48.,u,i).add(.012,0,0));
                if(j>0)line(prev,a,l%4==0?.033:.012,0xffd05f,1.06);
                prev=a;
            }
        }
    }
    void boom(T s,int i){
        V p=s.p(film(0,0,i));
        for(int j=0;j<13;j++){
            double r=(j+1)/13.;
            V a=film(r,0,i);
            V q=s.p(a.x-.51*sin(PI*r),a.y,0);
            rod(p,q,.067-.025*r,j%3==0?ALUM:TUNGSTEN,METAL,7);
            if(j%3==2)bead(I.at(q),.074,BRASS,METAL);
            p=q;
        }
        if(!inLight){
            V edge=film(1,1,i);
            V attach=s.rx(-PI/PETALS).p(edge);
            line(p,attach,.016,0xffcf83);
            V next=s.rx(PI/PETALS).p(film(1,-1,(i+1)%PETALS));
            line(p,next,.016,0xffcf83);
        }
        T end=s.at(p);
        box(end,.163,.27,.181,STEEL,METAL);
        bulb(end.to(.08,.16,0),.052,i%2==0?WHITE:ELECTRIC,.35+bell(t,.47+.041*i,.09)*1.8);
        if(!inLight){
            V a=s.p(.79,1.24,0);
            cable(a,p,v(-.15*(1-extension),.05,0),.017,0xc5d5cc,6);
            flare(p,.82,0xffd897,.76*bell(t,.59+i*.035,.07));
        }
    }
}
