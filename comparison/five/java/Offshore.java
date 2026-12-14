import java.awt.*;
import java.awt.geom.*;

/** Offshore Wind. A low, pitching view along a plunging breaker. */
final class Offshore extends Film {
    double horizon,sunX,sunY,roll;
    int[] sea;
    float[] profile,last,previous;
    Column[] columns;
    class Column {
        double x,hz,extent,arrival,age,crest,lip,toe,fold,drop,white,shine;
        double plume,shore,breakScale,churn;
        void update(double x){
            this.x=x;
            hz=horizon+roll*(x-960);
            double front=t-.00044*x;
            arrival=3.656+.00031*Math.min(181,x)+.00152*Math.max(0,x-181)+.026*sin(.007*x)+.027*sin(.021*x);
            age=t-arrival;
            double rise=s(-.41,2.03,front);
            double spread=1768+89*s(0,2,t)+189*s(3.1,5.88,t);
            double edge=s(spread,spread-903,x);
            double peak=1-.118*sq((x-339)/891);
            extent=(.11+.89*edge)*s(spread+55,spread-113,x)*peak;
            extent=Math.max(0,extent);
            double irregularity=20*sin(x*.0067+t*.69)+52*(noise(.0045*x+.4*t,41)-.52)
                +13*(noise(.033*x+.64*t,39)-.5)+6*noise(.089*x+.47*t,25);
            double relief=((164+271*rise)*(.99+.022*sin(t*3.17))+irregularity)*extent;
            double fade=s(-.18,.57,age);
            double floor=hz+extent*(124+67*rise+72*s(2.15,3.94,t)+17*cos(x*.005-1.87*t));
            toe=floor+extent*14*noise(.029*x+.7*t,15);
            crest=hz-relief+extent*fade*(relief*.69+110);
            fold=s(.64,2.19,t-.00047*x);
            drop=sq(sat(1+age/1.03));
            double thickness=(.063+.31*fold*(.36+.7*s(824,0,x)));
            double fraction=mix(thickness,1.,drop);
            double ragged=75*(noise(x*.008-t*.44,12)-.5)+39*(noise(x*.028-t*.82,3)-.5)+13*(noise(x*.097-t*1.16,34)-.5);
            lip=crest+(toe-crest)*fraction+extent*ragged*(.16+.61*drop+.31*fold);
            lip=Math.min(lip,toe);
            white=(.34+.66*fold)*s(0,.49,extent);
            shine=s(0,1704,x);
            double kick=s(-.041,.26,age),build=s(.04,1.31,age);
            double q=kick*(.83+.15*sq(sin(x*.0098-1.41*t)))*(.91+.17*noise(.015*x-.82*t,81));
            churn=kick;
            breakScale=471+33*build;
            plume=toe-q*(breakScale+59*sin(.009*x-t*2.1)+31*sin(.018*x+.93*t)+42*build);
            shore=toe+29*extent+q*(191+367*build);
        }
    }
    void setup(){
        sea=new int[w*h];
        profile=new float[w];last=new float[w];previous=new float[w];
        columns=new Column[w];
        for(int i=0;i<w;i++)columns[i]=new Column();
    }
    double turbulent(double u,double v){
        return .51*noise(u,v)+.275*noise(u*2.13+14,v*2.07+29)+.145*noise(u*4.63-1,v*4.41)+.07*noise(u*9.38,v*9.16+14);
    }
    void sky(){
        for(int j=0,k=0;j<h;j++){
            double y=(j+.5)/sy;
            double v=(y-sunY)*.001;
            int zenith=blend(0x5391a8,0xfadaaa,s(-75,540,y));
            for(int i=0;i<w;i++,k++){
                Column a=columns[i];
                if(y>a.hz+30){data[k]=0x4491a2;continue;}
                double x=a.x,dx=x-sunX;
                double rr=dx*dx+sq(y-sunY);
                double haze=1/(1+rr*.000013);
                double u=(x+33*t)/(154+.14*y);
                double clouds=turbulent(u,.022*y+1.44*noise(.004*x+.21*t,.008*y));
                double whisps=noise(u*4,y*.117+1.52*clouds);
                int c=blend(zenith,0x4b7887,.32*s(.40,.82,clouds));
                c=add(c,0xffdfb4,.30*s(.53,.84,clouds)*(.62+.38*whisps));
                c=blend(c,0xffc172,.73*haze);
                c=add(c,0xffcf7b,.57*sq(haze));
                c=blend(c,0xfffdef,s(7135,6604,rr)*.96);
                data[k]=c;
            }
        }
    }
    // Project a height field into the camera, keeping all crest occlusions.
    // Each row is one ring of constant forward distance. Gradients from adjacent
    // rings give the normal, including both long waves and centimetre ripples.
    void ocean(){
        double cam=.757+.026*cos(3.5*t);
        double F=1215;
        java.util.Arrays.fill(last,(float)(horizon-16));
        java.util.Arrays.fill(previous,0);
        java.util.Arrays.fill(sea,0x31616d);
        double oldZ=0;
        double dy=.79/sy;
        int[] oldColor=new int[w];
        for(double u=1.6;u<814;u+=dy){
            double z=cam*F/u;
            double r0=4.86*z+3.14*t;
            double r1=12.13*z-4.73*t;
            double r2=23.6*z-5.24*t;
            double r3=48.4*z+7.31*t;
            double r4=99*z+11*t;
            double delta=cam/u/sx;
            double dz=oldZ-z;
            double e0=s(19,88,u),e1=s(57,181,u),e2=s(97,231,u);
            double e3=s(121,276,u),e4=s(141,352,u),e5=s(197,418,u);
            for(int i=0;i<w;i++){
                Column c=columns[i];
                double x=(c.x-962)*cam/u;
                double lean=.73+.21*sin(x*1.62+z*2.71-2.4*t);
                double wave=.044*e0*sin(2.61*x+r0+2*lean+.4*sin(2.36*x+2.34*z+t*.58))+.022*e1*sin(r1-4.56*x+1.13*sin(3.84*x+z*.73+t))
                     +.011*e2*sin(r2+13.2*x+1.48*lean)+.0043*e3*sin(r3+13*x+2.11*sin(x*4.16+t))
                     +.0019*e4*sin(r4-25.43*x+1.57*lean);
                double v=noise(x*7.3-.93*t,z*9.37-2.14*t);
                double n=noise(x*22.7-1.33*t,z*34.71+1.84*t);
                double fine=noise(x*56.07+1.58*t,z*82.78-3.93*t);
                double level=wave+.047*e1*(v-.5)+.015*e3*(n-.5)+.003*e5*(fine-.5);
                level+=.021*e1*sin(x*6.75+z*7.41-t*2.6+2.8*lean);
                double y=c.hz+u*(1-level/cam);
                double prev=last[i];
                double nx=i>0?(level-profile[i-1])/delta:0;
                double nz=.0;
                if(dz>0)nz=(previous[i]-level)/dz-nx*x/z;
                profile[i]=(float)level;
                previous[i]=(float)level;
                last[i]=(float)y;
                int y0=(int)(prev*sy),y1=Math.min(h,(int)(y*sy));
                if(y1<=0||y0>=h||y1<=y0-1)continue;
                double vx=-x/z,vy=(cam-level)/z;
                double ndv=(vy-vx*nx+nz)/(1+nx*nx+nz*nz);
                double rx=-2*nx*ndv-vx,ry=2*ndv-vy,rz=1-2*nz*ndv;
                double lens=1./Math.max(.25,rz);
                double ex=960+F*rx*lens,ey=c.hz-F*ry*lens;
                double dx=ex-sunX,sy0=ey-sunY;
                double dist=dx*dx+sy0*sy0;
                double sun=1./(1+dist*.000011);
                double spec=s(12513,3151,dist);
                double crest=s(.022,.081,level);
                double horizon=s(55,694,u);
                double far=s(10,132,u);
                double rough=noise(c.x*.048-y*.013+.92*t,y*.24+1.55*t);
                double horizonLight=1./(1+sq((c.x-sunX)/(47+.31*u)));
                double reflection=.24+.71*sq(sat(1.01-ndv));
                Column other=at(ex);
                double shaft=other.extent*s(-.1,.19,rz)*s(-92,114,ey-other.crest);
                double edge=s(-51,29,ry*F);
                int deep=blend(0x082237,0x087178,.4+.3*v+.3*crest);
                int base=blend(0x062635,0x1a7a85,.16+.44*crest+.26*v);
                base=mult(base,.72+.18*n+.2*fine);
                int refr=blend(0x4a859d,0xc4ded9,s(-738,461,ey));
                refr=blend(refr,0xffd997,sun*.99);
                refr=blend(refr,0x095361,shaft*(.67+.25*sq(n)));
                int col=blend(base,refr,reflection*edge);
                col=blend(col,deep,.4*(1-edge));
                col=add(col,0x35c6a0,.21*crest*sq(n));
                col=add(col,0xffc675,(spec*1.74+sun*.39)*(1-shaft*.8)*edge);
                col=add(col,0xffac54,horizonLight*(.035+.21*rough+.38*sun));
                int distant=add(0x45787b,0xafd4cd,rough*.42);
                distant=add(distant,0xffdd92,horizonLight*(.41+1.38*sq(rough)));
                col=blend(distant,col,far);
                double inv=1./(y1-y0+.001);
                if(y1>y0)for(int j=Math.max(0,y0);j<y1;j++)sea[j*w+i]=blend(oldColor[i],col,(j-y0+.6)*inv);
                oldColor[i]=col;
            }
            oldZ=z;
        }
    }
    int wall(Column c,double y,int ocean,int sky){
        double x=c.x;
        double height=Math.max(6,c.toe-c.crest);
        double depth=(y-c.crest)/height;
        double below=y-c.lip;
        double curl=sat((c.lip-c.crest)/height);
        double body=sat((y-c.lip)/(c.toe-c.lip+1.));
        double arclength=Math.sqrt(Math.max(.0,depth));
        // The face runs down from the crest and straightens into the trough.
        double stream=x+165*sin(PI*depth)-188*depth-86*t+27*sin(4.74*depth+.005*x-.73*t);
        double washX=x*.004-t*.68;
        stream+=30*noise(washX,depth*2.96)+14*noise(washX*4,depth*7.41);
        double down=y+186*t-58*sin(depth*PI);
        double lane=noise(stream*.013,down*.0035);
        double wash=noise(.032*stream+.88*lane,.0066*down);
        double u=stream*.05+1.33*wash+.44*lane;
        double fine=noise(u*2.7,down*.0217+wash);
        double surge=noise(u,down*.0124);
        double lateral=.44*lane+.29*wash+.19*surge+.08*fine;
        double z=depth+.13*(lateral-.5);
        double inner=s(-9,17,below)*c.fold;
        double backlight=s(37,1416,x);
        double blue=s(.47,1.06,z);
        double jade=s(.11,.51,z)*s(1.25,.56,z);
        double trans=.32+.68*sq(1-s(0,.94,z));
        double sliver=.58+.53*backlight;
        int green=blend(0x005f54,0x259a70,backlight);
        int lit=blend(0x189d81,0xd7e481,backlight);
        int face=blend(green,lit,trans);
        face=blend(face,0x044941,s(.53,.98,z)*.46);
        face=mult(face,.72+.51*lateral+.22*(fine-.5)+.17*lane);
        face=add(face,0x36deb3,s(.57,.91,wash)*(.17+.18*lane)*s(1,.18,depth));
        double ring=sq((x-sunX)/538)+sq((y-sunY)/244);
        double transmission=1./(1+2.3*ring);
        face=add(face,0xffdf62,transmission*.97*s(.77,-.1,depth));
        // Recessed barrel. The lip casts its shadow across the concave wall.
        double cavity=1-s(.09,.81,body);
        double dark=1-s(500,1475,x);
        double floorLight=s(.29,.91,body);
        int tube=blend(0x021826,0x086970,.14+.33*backlight+.52*floorLight);
        tube=blend(tube,0x00a798,.62*floorLight*lateral);
        tube=mult(tube,.74+.54*wash+.11*fine);
        double f=sin(sq(body)*3.24+lane*.72);
        tube=add(tube,0x00bc93,.18*s(.61,.89,surge)*floorLight);
        double rope=noise(.012*stream,.016*down);
        double scallop=turbulent(.041*stream+1.46*rope,.039*down);
        tube=add(tube,0x26d2ac,(.09+.23*floorLight)*sq(scallop));
        // A moving crescent of reflected skylight curves outwards from the hollow.
        double line=x+283*sin(PI*body)+317*body;
        double band=noise(line*.013-t*.74,body*11+.75*lane);
        double contour=noise(line*.055-t*1.11,body*22+.61*surge);
        tube=add(tube,0x48c6c2,(.48*sq(band)+.25*sq(contour))*
                (.13+.87*s(.48,.91,body))*s(1,.83,body));
        face=blend(face,tube,inner*(.58+.4*dark));
        if(below<13&&c.fold>.03){
            double lip=s(-72*c.extent-3,4.,below);
            double uy=(y-169*t)*.011;
            double ux=(x+97*Math.sqrt(Math.max(0,depth))+41*depth*depth-60*t)*.034+1.45*lane+.65*rope;
            ux+=2.3*noise(x*.003+1.13*t,depth*3);
            uy+=.86*wash+.45*scallop;
            double jet=noise(ux,uy);
            double jets=noise(ux*3.24,uy*1.36);
            double sheet=c.fold*s(.107,.26,curl)*s(13,-4,below);
            int curtain=blend(0x046355,0x6bcf92,.31+.32*backlight);
            curtain=blend(curtain,0x168788,s(.3,.93,depth));
            curtain=mult(curtain,.69+.31*jet+.24*jets+.13*wash);
            curtain=add(curtain,0xc6f8ce,.18*s(.53,.94,jets)*(.28+.73*jet));
            double stripes=s(.67,.89,noise(ux*8.11+.69*scallop,uy*2));
            curtain=add(curtain,0xfff8de,.29*stripes*(.21+.71*scallop));
            double turbulence=s(.32,.93,c.drop)*s(.03,.75,depth);
            double mix=turbulent(ux*1.48-1.5*jet,uy*5.24+2.53*jets);
            curtain=blend(curtain,0xd7ecdc,turbulence*(.13+.64*s(.32,.73,mix)));
            curtain=mult(curtain,1-.26*turbulence*(1-mix));
            curtain=add(curtain,0xdbffbc,.52*sq(scallop));
            curtain=add(curtain,0x93ffec,.46*lip*sq(jet));
            face=blend(face,curtain,sheet);
        }
        // Subsurface tendrils and foam lace accumulate as the face overturns.
        double crestLine=y-c.crest;
        double lace=noise(.071*x+.67*lane,.069*down);
        double mottle=noise(.19*x-t*2,.247*y+.61*surge);
        double spume=s(-1,1,lace+fine-1.03);
        double rim=s(89*c.extent+6,2,crestLine+43*(wash-.41));
        double fall=s(48*c.extent+3,0,Math.abs(below)+37*(mottle-.4));
        double film=c.white*(rim*.84+fall*.79)+.19*s(.34,.94,depth);
        double foam=s(.68,1.16,lateral*.45+lace*.29+mottle*.23+film*.54);
        double strands=s(.71,.971,noise(.179*stream+wash+.5*surge,.018*down))*(.29+.65*trans);
        int froth=blend(0x97d2d9,0xfff7d9,s(.09,.86,c.shine));
        face=blend(face,froth,.36*strands+.67*foam+.19*film);
        double micro=noise(x*.422+.77*t,y*.621-t*2.24);
        double r0=film*sq(s(.42,.78,lateral+.44*micro));
        face=add(face,0x8dffef,.43*r0*(.21+.77*micro));
        face=blend(face,sky,s(8,-2,crestLine)*.46);
        face=blend(face,0x76b8bb,.44*s(.24,.019,c.extent));
        face=add(face,0xffeca8,.14*transmission*s(.32,.01,c.extent));
        double trough=s(.792,1.03,depth+.053*(surge-.51));
        return blend(face,ocean,trough);
    }
    int boil(Column c,double y,int col){
        double x=c.x;
        double d=y-c.plume,front=c.shore-y;
        double age=c.age;
        double alpha=c.churn;
        double swirl=sin(.018*x+.016*y-4.83*t);
        double u=x*.013-2.79*t+.46*swirl;
        double v=y*.015-2.69*t+.28*cos(.019*x-.009*y+2.43*t);
        double a=noise(u*.64,v*.58+1.3*t);
        double b=noise(u*.79-1.2*a,v*1.08+.93*a);
        double f=turbulent(u+2.7*b,v+1.67*a);
        double little=noise(x*.41-t*3.34,y*.49-4.64*t);
        double fines=noise(x*.126+3.52*t,y*.219-5.31*t);
        double scallop=turbulent(.041*x-3.91*t+2*f,.025*y-3.21*t+1.69*f);
        double n=.38*f+.18*b+.07*a+.04*little+.05*fines+.28*scallop;
        double gyre=noise(.028*x-3.73*t+2.6*scallop,.055*y-5.32*t+1.95*f);
        double crestShade=s(162,0,d)*s(.26,.78,gyre);
        double edge=Math.min(d,front*1.11)+(n-.46)*291+(little-.5)*34+49*(gyre-.46);
        if(edge< -24)return col;
        double whiteness=s(.29,.73,n);
        double shadow=s(.34,.61,b)*s(.24,.59,a);
        int bright=blend(0xd3eff3,0xffebc3,c.shine*.77);
        int deep=blend(0x0b4055,0x479894,c.shine);
        int foam=blend(deep,bright,.12+whiteness*.69+.08*little+.15*gyre);
        double crest=s(84,-12,edge);
        foam=add(foam,0xddeefc,.17*crest+.1*sq(little)+.08*shadow+.13*crestShade);
        double web=noise(.122*x+.95*gyre-2.45*t,.158*y+2.73*scallop-3.65*t);
        foam=add(foam,0xf7f6ed,.23*s(.62,.89,web)*s(.41,.68,n));
        return blend(col,foam,alpha*s(-11,19,edge));
    }
    void scene(){
        for(int j=0,p=0;j<h;j++){
            double y=(j+.5)/sy;
            for(int i=0;i<w;i++,p++){
                Column c=columns[i];
                int sky=data[p],water=sea[p];
                int col=blend(sky,water,s(c.hz-2,c.hz+9,y));
                if(c.extent>.009&&y>c.crest-1&&y<c.toe+14){
                    int v=wall(c,y,water,sky);
                    col=blend(col,v,s(.009,.11,c.extent)*s(c.crest-1.2,c.crest+1.2,y));
                }
                if(c.churn>0&&y>c.plume-172&&y<c.shore+131)col=boil(c,y,col);
                data[p]=col;
            }
        }
    }
    Column at(double x){return columns[Math.min(w-1,Math.max(0,(int)(x*sx)))];}
    void mist(){
        Graphics2D g=graphics(frame);
        for(int j=0;j<8328;j++){
            int key=j*71;
            double x0=1838*rnd(key+14),age=frac(t*(.64+.77*rnd(key+5))+rnd(key+59));
            Column c=at(x0);
            if(c.extent<.09||c.age>.29)continue;
            double drift=(92+204*rnd(key+6))*age;
            double speed=(49+129*sq(rnd(key+2)));
            double y=c.crest-speed*sin(age*PI)*(.43+.57*c.white)-4*rnd(key+11);
            double x=x0-drift;
            double r=.6+1.64*sq(rnd(key+8));
            double amount=s(1,.22,age)*c.extent*s(.28,-.13,c.age);
            int col=blend(0xc7f4ff,0xffefc4,c.shine);
            stroke(g,path(x,y,x+3+6*rnd(key+19),y+2.8*cos(age*PI)),col,
                    (.19+.56*rnd(key+13))*amount,r);
        }
        for(int j=0;j<9621;j++){
            int k=711*j;
            double x0=rnd(k+119)*1843;
            Column c=at(x0);
            if(c.age<-.05)continue;
            double age=c.age-rnd(k+3)*.52;
            if(age<0||age>1.28)continue;
            double v=396+812*rnd(k+543);
            double vx=752*(rnd(k+6)-.51);
            double y=c.toe-v*age+847*age*age;
            double x=x0+vx*age;
            double r=1.01+2.51*sq(rnd(k+23));
            if(y>1067)continue;
            stroke(g,path(x,y,x-vx*.009,y+(v-1694*age)*.005),0xfff8e7,
                    (.32+.58*rnd(k+7))*s(1.16,.66,age),r);
        }
        g.dispose();
    }
    void atmosphere(){
        // At grazing incidence the projected wavelets are smaller than a pixel.
        // Average only the far water to suppress glints jumping between facets.
        int[] row=new int[w];
        for(int j=Math.max(0,(int)((horizon-27)*sy));j<Math.min(h,(int)((horizon+256)*sy));j++){
            double y=(j+.5)/sy;
            int radius=Math.max(1,(int)(1+11*s(231,20,y-horizon)*sx));
            int k=j*w;int r=0,g=0,b=0;
            for(int i=-radius;i<w+radius;i++){
                int x=i+radius;
                if(x<w){int c=sea[k+x];r+=R(c);g+=G(c);b+=B(c);}
                int z=i-radius-1;
                if(z>=0){int c=sea[k+z];r-=R(c);g-=G(c);b-=B(c);}
                int n=Math.min(w,x+1)-Math.max(0,z+1);
                if(i>=0&&i<w)row[i]=blend(sea[k+i],rgb(r/n,g/n,b/n),s(245,87,y-horizon));
            }
            System.arraycopy(row,0,sea,k,w);
        }
    }
    void pressure(){
        // A driven plume sweeps off the point at which the lip meets the trough.
        Graphics2D g=graphics(frame);
        for(int n=0;n<9147;n++){
            int key=n*12947;
            double x0=rnd(key+869)*1812;
            Column c=at(x0);
            double dt=c.age-.29*rnd(key+18);
            if(dt<0||dt>1.63)continue;
            double vx=486*(rnd(key+21)-.13);
            double vy=448+1193*rnd(key+51);
            double x=x0+dt*vx;
            double y=c.toe-vy*dt+987*dt*dt;
            double opacity=s(1.51,.24,dt)*(.28+.68*rnd(key+13));
            double size=.8+4.2*sq(rnd(key+49));
            int ink=blend(0xe1faff,0xffdea7,c.shine*.62);
            stroke(g,path(x,y,x-.003*vx,y+(vy-1974*dt)*.004),ink,opacity,size);
        }
        for(int j=0;j<411;j++){
            int key=j*937;
            double x0=rnd(key+971)*1655;
            Column c=at(x0);
            double age=frac(.72*t+rnd(key+19));
            double amount=c.white*c.extent*s(.23,-.02,c.age);
            if(amount<.1)continue;
            double x=x0-124*age,y=c.crest-106*age+.73*age*58*sin(t+key);
            double length=17+age*78;
            double a=.37*amount*(1-age)*sq(rnd(key+53));
            stroke(g,cubic(x,y,x-.18*length,y-.24*length,x-.89*length,y-.45*length,x-length,y-.31*length),
                    0xe5ffff,a,1.18+4.17*rnd(key+3));
        }
        // Chains of drop fragments separate from the underside as it accelerates.
        for(int k=0;k<2505;k++){
            int key=k*127;
            double x0=rnd(key+571)*1773;
            Column c=at(x0);
            double age=frac(t*3.27+rnd(key+3));
            if(c.fold<.23||c.age>0||c.extent<.28)continue;
            double x=x0+age*(6+53*rnd(key+4));
            double y=c.lip+age*age*105*rnd(key+7);
            double amount=.69*c.extent*c.fold*s(1,.13,age);
            stroke(g,path(x,y,x+1,y+1+age*12*rnd(key+6)),0xbfedef,amount,.61+1.37*rnd(key+12));
        }
        g.dispose();
    }
    void paint(){
        horizon=525+16*sin(1.91*t)+7*sin(4.52*t+.53);
        sunX=1495+4*sin(1.37*t);
        sunY=horizon-127;
        roll=.0093*cos(1.71*t);
        for(int i=0;i<w;i++)columns[i].update((i+.5)/sx);
        sky();ocean();atmosphere();scene();mist();pressure();
        for(int j=0,p=0;j<h;j++)for(int i=0;i<w;i++,p++){
            double grain=(rnd(p+852)-.5)*5;
            double q=1-.099*sq((i/(double)w-.5)*2)-.073*sq((j/(double)h-.5)*2);
            int v=data[p];data[p]=rgb(R(v)*q+grain,G(v)*q+grain,B(v)*q+grain);
        }
    }
}
