import static java.lang.Math.*;

/** The trans-alpine postal airship and its wingmen. */
final class Shot1 extends Weather {
    static final int SILVER=0xe2e6e5,PARCHMENT=0xe5d8ae,OXBLOOD=0x922a22,TRIM=0xb76927;
    double drift;

    @Override void scene(){
        drift=260*t;
        double cx=81-154*t,cy=-15+44*sm(.03,.96,t);
        view(v(cx,cy,-92-34*sin(PI*t)),v(4-9*t,-2+2*sin(PI*t),0),65,(-6+11*t)*D,v(.78,.48,-.22));
        palette(0x03417d,0xe0eef7,0xffdeab,0xc7e1ff,0xa69e9d,0xbacfdd,2150);
        skyGain=.99;contrast=1.13;fill=.47;key=.76;bounce=.38;chroma=1.06;vignette=.45;bloom=.25;
        backdrop();
        mountains();
        T ship=I.to(0,sin(t*4)*1.28,0).rx(.085*sin(5*t)).rz(.032*sin(3*t+.4));
        casts(ship.o,67,()->airship(ship));
        for(int i=0;i<3;i++)scout(i,t);
    }

    @Override int sky(double x,double y,double z,int px,int py){
        int sky=skyBase(y,x*sun.x+y*sun.y+z*sun.z);
        sky=add(sky,0xf7c58c,.38*exp(-sq((x-.78)*2.17)-sq((y-.058)*5.3)));
        return cirrus(sky,x,y,z,500,.11,drift*.77,.43,.71,0x879baf,0xffffe5);
    }
    static final int MX=1781, MZ=609;
    static final double xMin=-1880,zMin=9,step=2.25;
    final float[] height=new float[MX*MZ];
    final int[] tint=new int[MX*MZ];
    double peak(double x,double z,double x0,double z0,double rx,double rz){
        return max(0,1-sqrt(sq((x-x0)/rx)+sq((z-z0)/rz)));
    }
    @Override void prepare(){
        for(int j=0;j<MZ;j++)for(int i=0;i<MX;i++){
            double x=xMin+i*step,z=zMin+j*step;
            double range=sm(100,860,z);
            double r=ridged(x*.00256+202,z*.00213-122);
            double u=x+88*fb(.089*x,.065*z)+36*fb(.3*x,.18*z)-78;
            double v=z+49*fb(.055*z,.105*x);
            double m=max(275*peak(u,v,-730,698,366,440),248*peak(u,v,-886,704,310,411));
            m=max(m,245*peak(u,v,523,778,400,455));
            m=max(m,215*peak(u,v,420,773,640,360));
            m=max(m,235*peak(u,v,322,369,284,235));
            m=max(m,174*peak(u,v,-372,312,180,282));
            m=max(m,110*peak(u,v,-51,427,160,296));
            m=max(m,298*peak(u,v,1510,771,298,403));
            m=max(m,135*peak(u,v,-125,1011,320,324));
            double erosion=pow(max(0,1-abs(2*noise(x*.025,z*.019)-1)),2);
            double low=-224+170*range;
            height[j*MX+i]=(float)(low+(276*r-92)*(.23+.72*range)+m+22*fb(x*.27,z*.14)+6*erosion);
        }
        V dir=v(.87,.40,-.2).unit();
        for(int j=1;j<MZ-1;j++)for(int i=1;i<MX-1;i++){
            int k=j*MX+i;
            double x=xMin+i*step,z=zMin+j*step,y=height[k];
            V n=v(height[k-1]-height[k+1],step*2,height[k-MX]-height[k+MX]).unit();
            double confidence=sat(n.dot(dir)),shade=1;
            for(int l=2;l<96&&i+l<MX&&j>l/4;l+=1+l/4){
                double blocker=height[k+l-MX*(l/4)]-y-l*step*.44;
                shade=min(shade,sm(4,-3,blocker));
            }
            confidence*=shade;
            double snow=y*.24+27*fb(x*.216,z*.341)+89*n.y+18*noise(.167*x-.29*y,z*.19)-82;
            int rock=mix(0x152239,0xb2825a,confidence);
            int ice=mix(0x577194,0xfff3db,sat(1.15*confidence+.10*n.y));
            int c=mix(rock,ice,sm(-6,5,snow));
            c=shade(c,.89+.25*fb(x*.8,z*.8)+.05*n.y);
            c=mix(c,0xe9c7a1,sm(-31,-195,y)*.6);
            tint[k]=mix(c,0xd7e3ec,sm(1280,1820,abs(x)));
        }
    }
    void mountains(){
        double journey=drift;
        double left=10,rightLimit=-10;
        for(int i:new int[]{-1,1})for(int j:new int[]{-1,1}){
            V a=forward.ma(right,W*.51*i/lens).ma(up,H*.51*j/lens);
            left=min(left,a.x/max(.01,a.z));rightLimit=max(rightLimit,a.x/max(.01,a.z));
        }
        P[] row=new P[MX];
        for(int j=1;j<MZ-1;j++){
            double z=zMin+j*step;
            double x0=eye.x+(z-eye.z)*left+journey;
            double x1=eye.x+(z-eye.z)*rightLimit+journey;
            int r0=max(1,(int)((x0-xMin)/step)-4),r1=min(MX-2,(int)((x1-xMin)/step)+4);
            P prev=null,old=null;
            for(int i=r0;i<=r1;i++){
                int k=j*MX+i;
                P p=lit(v(xMin+i*step-journey,height[k],z),tint[k]);
                if(old!=null&&row[i]!=null)quad(old,prev,p,row[i]);
                prev=p;old=row[i];row[i]=p;
            }
        }
        // Break up the snow line with a projected, world-locked rock grain.
        for(int y=0;y<H;y+=2){
            V ray=forward.ma(up,(.5*H-y)/lens).ma(right,-.5*W/lens);
            V advance=right.mul(2/lens);
            for(int x=0;x<W;x+=2){
                int i=y*W+x;
                if(depth[i]<=0)continue;
                double d=1/depth[i];
                double u=eye.x+journey+d*(ray.x+advance.x*(x*.5));
                double m=eye.y+d*(ray.y+advance.y*(x*.5));
                double z=eye.z+d*(ray.z+advance.z*(x*.5));
                double q=fb(u*3.1+m*.8,z*2.1+m*1.5)+.23*noise(u*4,m*6+z);
                double k=1+(q-.62)*.51*(1-fogAt(d));
                for(int yy=0;yy<=1;yy++)for(int xx=0;xx<=1;xx++){
                    int idx=i+yy*W+xx,c=col[idx];col[idx]=high(hi(c)*k,md(c)*k,lo(c)*k);
                }
            }
        }
        for(int i=0;i<135;i++){
            double x=rnd(i+4181)*1480-720-journey,z=rnd(i+22)*570+89;
            double alt=-151+rnd(i+2)*96+23*sin(x*.009);
            double radius=40+87*rnd(437+i);
            int tint=mix(0xa9b7c9,0xffeccb,rnd(i+144));
            puff(v(x,alt,z),radius,radius*.33,tint,.53,i+98);
        }
    }
    double shell(double angle){
        double m=cos(angle);
        return 15.3*sin(angle)*(.95+.205*m+.06*cos(2*angle));
    }
    V hull(double theta,double phi,double inset){
        double x=56*cos(theta),r=shell(theta)+inset;
        return v(x,cos(phi)*r,sin(phi)*r);
    }
    void airship(T s){
        int rings=36,seams=34;
        // Each bay has bowed stretched linen, raised alloy rings and longitudinal stringers.
        for(int j=0;j<seams;j++){
            double a=TAU*j/seams,b=TAU*(j+1)/seams;
            double f=cos(.5*(a+b));
            P[] old=new P[5];
            V pre=null;
            for(int i=0;i<=rings;i++){
                double theta=PI*i/rings;
                double dd=(shell(theta+.001)-shell(theta-.001))/.002;
                P prev=null,last=null;
                int base=f<-.81?OXBLOOD:(j==9||j==24||j==8||j==25?TRIM:PARCHMENT);
                if(i<4||i>32)base=TRIM;
                
                double variation=.927+.090*rnd(i/3*128+j/2);
                for(int l=0;l<=4;l++){
                    double u=.25*l,phi=lerp(a,b,u),d=.074*sin(PI*u)*sin(theta);
                    V p=s.p(hull(theta,phi,d));
                    double n=phi-.071*cos(PI*u);
                    int c=shade(base,(l==0||l==4?.84:1)*variation);
                    P vtx=point(p,s.n(dd,56*sin(theta)*cos(n),56*sin(theta)*sin(n)),c,f<-.81?PAINT:SILK);
                    if(l>0&&i>0)quad(last,old[l],vtx,prev);
                    last=old[l];prev=old[l]=vtx;
                }
                V qp=s.p(hull(theta,a,.038));
                if(pre!=null)line(pre,qp,.085,0x9e7448);pre=qp;
            }
        }
        for(int i=3;i<35;i+=3){
            double theta=PI*i/rings;
            ring(s.to(56*cos(theta),0,0),shell(theta)+.07,i%6==0?.115:.063,i%6==0?BRASS:SILVER,METAL,68,5);
        }
        for(double pos:new double[]{.235,.768}){
            double theta=PI*pos,th2=PI*pos+.066;
            T q=s.to(0,0,0);
            double a=56*cos(theta),b=56*cos(th2),ra=shell(theta)+.23,rb=shell(th2)+.23;
            curve(q,b,rb,a,ra,OXBLOOD,PAINT,96);
            ring(s.to(a,0,0),ra,.152,GOLD,METAL,80,6);
            ring(s.to(b,0,0),rb,.152,GOLD,METAL,80,6);
        }
        for(int sign:new int[]{-1,1}){
            // Three swept brass feathers around a glazed compass rose.
            T badge=s.to(6,0,sign*(shell(acos(6./56))+.31)).ry(-sign*PI*.5);
            cyl(badge,.21,2.96,OXBLOOD,ENAMEL,38);
            ring(badge.to(.12,0,0),2.87,.18,GOLD,METAL);
            ring(badge.to(.23,0,0),1.9,.06,IVORY,ENAMEL,32,5);
            for(int j=0;j<8;j++){
                T ray=badge.rx(j*PI/4);
                double rad=j%2==0?2.62:1.72;
                face(ray,v(.31,0,-.53),v(.33,rad,0),v(.31,0,.53),v(.31,-.2,.09),GOLD,METAL);
            }
            ball(badge.to(.35,0,0),.39,.63,.63,GLAZE,GLASS);
            for(int dir:new int[]{-1,1})for(int j=-1;j<=1;j++){
                V a=null;
                for(int k=0;k<=12;k++){
                    double x=6+dir*(2.8+k*(1-j*.17)),yy=j*.86+.024*(k-6);
                    double r=shell(acos(x/56))+.32;
                    V b=s.p(x,yy,sign*sqrt(r*r-yy*yy));
                    if(a!=null)line(a,b,.43-.021*k,0xffd888);
                    a=b;
                }
            }
            // Two continuous promenades tucked under the silk envelope.
            for(int i=0;i<34;i++){
                double x=-36+2.23*i,a=acos(x/56),r=shell(a);
                T q=s.to(x,-.475*r,.884*r*sign).rx(sign*.49);
                box(q,2.28,1.68,.50,OXBLOOD,ENAMEL);
                box(q.to(0,0,.284*sign),1.48,.99,.17,i%8==4?GOLD:GLAZE,i%8==4?EMIT:GLASS);
                box(q.to(0,.72,.41*sign),2.31,.15,.26,BRASS,METAL);
            }
            for(int j=0;j<4;j++){
                double x=-30+j*21;
                strut(s,v(x,-10.7,sign*6.3),v(x*.72,-16.21,sign*5.9),.16,TRIM,METAL);
                wire(s,v(x+5,-9.3,sign*9.7),v(x*.72,-16.21,sign*5.9),.11,BRASS);
            }
            for(int i=0;i<2;i++){
                double x=-24+i*46;
                T e=s.to(x,-9,sign*15.7);
                strut(s,v(x+5,-5,10*sign),v(x,-9,15.7*sign),.42,BRASS,METAL);
                strut(s,v(x-5,-6,9*sign),v(x,-9,15.7*sign),.42,STEEL,METAL);
                strut(s,v(x-2,-14.2,2*sign),v(x,-9,15.7*sign),.26,STEEL,METAL);
                engine(e,i==0?.96:1.17,sign);
            }
        }
        // Aft stabilisers with tapered rudders and gold trim.
        for(int i=0;i<4;i++){
            T fin=s.to(-44,0,0).rx(i*PI*.5);
            foil(fin,18.4,20,7,10,0,.055,OXBLOOD,PAINT,8);
            foil(fin.to(-7,0,13.5),1.3,11.5,11,.65,0,.068,PARCHMENT,SILK,1);
            for(int side:new int[]{-1,1})for(int n=1;n<=4;n++)
                wire(fin,v(1-n*1.76,.49*side,8),v(-7.1-n*1.36,.18*side,18.1),.061,0x6f231f);
            wire(fin,v(0,.45,7),v(-9,.24,18.4),.22,GOLD);
            wire(fin,v(-8,.08,18.3),v(13,0,11.2),.098,STEEL);
            bulb(fin.to(-12,0,18.3),.25,i==0?EMERALD:AMBER,.8+.3*cos(t*13));
        }
        lathe(s.to(55,0,0),BRASS,METAL,24,-1.6,5.1,1.1,2.1,2.0,.92,5,.25,6,0);
        ring(s.to(55.31,0,0),2.99,.3,OXBLOOD,PAINT);
        ring(s.to(57,0,0),.97,.12,GOLD,EMIT);
        bulb(s.to(60.94,0,0),.29,WHITE,1.3);
        T cab=s.to(4,-13.85,0);
        ball(cab,29,4.55,5.24,OXBLOOD,ENAMEL,27,26);
        ball(cab.to(4,-1.13,0),26.2,3.36,5.84,GLAZE,GLASS,29,24);
        ball(cab.to(1,-2.9,0),22.6,2.15,4,TRIM,METAL,20,16);
        for(int i=-7;i<=9;i++){
            double x=i*2.69;
            double r=sqrt(max(.001,1-sq((x-4)/26.4)));
            for(int sign:new int[]{-1,1}){
                T win=cab.to(x,-1.34,sign*r*5.84);
                box(win,.26,3.88*r,.43,BRASS,METAL);
                box(win.to(1.1,1.14,.08*sign),2.65,.25,.38,SILVER,METAL);
                if(i%3==0)bulb(win.to(.52,.44,.3*sign),.21,GOLD,.88);
            }
        }
        for(int i=0;i<2;i++){
            T car=s.to(-13+26*i,-18,0);
            box(car,10,1.43,3.8,OXBLOOD,PAINT);
            for(int sign:new int[]{-1,1}){
                wire(car,v(-5,0,sign*1.8),v(-8,5,sign*4.7),.18,TRIM);
                wire(car,v(5,0,sign*1.8),v(8,5,sign*4.7),.18,TRIM);
                box(car.to(0,-.65,sign*1.8),10.3,.23,.47,BRASS,METAL);
                for(int j=-3;j<=3;j++)box(car.to(1.29*j,0,sign*1.91),.86,.71,.08,j%3==0?GOLD:INK,j%3==0?EMIT:GLASS);
            }
            for(int j=-2;j<=2;j++)cyl(car.to(0,-.81,j*.6),5.23,.24,STEEL,METAL,6);
        }
        // Dorsal radio aerial, beacon and cable web.
        for(int i=-1;i<=1;i++){
            double x=i*28+6,y=shell(acos(x/56));
            T mast=s.to(x,y-.4,0);
            strut(mast,O,v(0,4.6,0),.13,STEEL,METAL);
            wire(mast,v(-8,-.5,0),v(0,4.5,0),.062,BRASS);
            wire(mast,v(8,-.5,0),v(0,4.5,0),.062,BRASS);
            if(i<1)cable(mast.p(0,4.5,0),s.p(x+28,shell(acos((x+28)/56))+4.1,0),v(0,-1.27,0),.082,CHARCOAL,11);
            bulb(mast.to(0,4.61,0),.23,AMBER,.2+bell(fract(t*5),.4,.16)*1.8);
        }
    }
    void engine(T q,double scale,int sign){
        T e=q.scale(scale);
        lathe(e,OXBLOOD,ENAMEL,24,-6,0,-3,1.68,1.4,1.89,2.4,1.41,3,.48);
        for(int i=0;i<6;i++)ring(e.to(-.95+i*.43,0,0),1.9,.13,i%2==0?STEEL:BRASS,METAL,24,5);
        cyl(e.to(2.9,0,0),1.77,.53,ALUM,CHROME,12);
        for(int i=-1;i<=1;i++)cyl(e.to(-3,.72*i,sign*1.15),2.47,.238,CHARCOAL,METAL,8);
        prop(e.to(3.77,0,0),4.29,4,sign*24*t,TRIM);
    }
    V path(int i,double time){
        double f=time-i*.14;
        return v(-86+199*f,-17+i*6+11*sin(5.31*f+.5)+37*sm(.46,1,f),-23-20*sin(4*f+i*.27)-i*7);
    }
    void scout(int i,double time){
        V a=path(i,time),b=path(i,time+.001);
        T s=along(a,b).rx(-.90*sin(t*6.3+i*.39+.49)).scale(.82+i*.14);
        int c=i==1?0xb82619:0x243a48;
        ball(s,4.97,.85,.82,c,ENAMEL,13,15);
        ball(s.to(.4,.58,0),1.48,.68,.58,GLAZE,GLASS,8,12);
        for(int sign:new int[]{-1,1}){
            foil(s.to(1,0,0),sign*6.7,2.8,1.38,.96,.33,.062,i==1?GOLD:IVORY,PAINT,4);
            foil(s.to(-3.53,0,0),sign*2.27,1.71,.79,.62,0,.065,c,PAINT,3);
            bulb(s.to(0,.31,sign*6.66),.133,sign==1?EMERALD:AMBER,.68);
        }
        foil(s.to(-3.68,0,0).rx(-PI*.5),2.14,1.9,1.14,.7,0,.07,RED,PAINT,4);
        cyl(s.to(3.59,0,0),1.29,.78,GOLD,METAL,14);
        prop(s.to(4.52,0,0),2.09,3,31*t+i,RED);
        V[] trail=new V[33];
        for(int j=0;j<trail.length;j++)trail[j]=path(i,time-.018-.36*j/32.).add(0,.05*j*sin(j*.21+time*5),0);
        wake(trail,up,1.87,.13,0xfff6e4);
        wake(trail,up,1.35,.22,0xfff6e4);
        wake(trail,up,.97,.45,0xfff6e4);
    }
}
