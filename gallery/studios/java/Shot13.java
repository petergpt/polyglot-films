import static java.lang.Math.*;

/** A research aircraft passes through an unusually damp layer on its climb. */
final class Shot13 extends Weather {
    static final int CARBON=0x172336,SEAM=0x2b3e53,GLINT=0x52748b,ORANGE=0xf46027,CABIN=0x0a1a32;
    double travel,sweep,shock,burn;
    T jet;
    @Override void scene(){
        travel=390*t+697*t*t;
        sweep=sm(.072,.561,t);
        shock=sm(.239,.444,t)*sm(.725,.525,t);
        burn=sm(.125,.274,t)*(.832+.128*sin(81*t));
        double roll=.31-.47*sin(t*PI)+.194*sm(.59,.891,t);
        double camera=.95-1.86*ease(t);
        double range=31.84+2.23*sin(PI*t)+4.86*sm(.67,1,t);
        V cam=v(range*sin(camera),-1.97+8.84*sm(.051,.46,t)+5.66*sm(.65,.87,t),-range*cos(camera));
        view(cam,v(.741+1.42*sin(t*TAU),.369,0),50.1+6.47*sin(t*PI),roll,v(.433,.721,-.67));
        palette(0x00132f,0x427ba7,0xfff8e9,0xaddbff,0xa6c9ee,0x9fbdd1,1071);
        contrast=1.106;fill=.741;key=.94;bounce=.46;bloom=.165;chroma=1.11;vignette=.56;coarseCloud=true;
        backdrop();
        skybanks();
        jet=I.rz(.051+.13*sm(.64,1,t)).rx(-.48-.24*sm(.032,.444,t)+.96*sm(.527,.75,t)-.889*sm(.75,1,t));
        casts(O,13,()->model(jet));
        burner(jet);
        if(shock>.001){
            double front=3.21-13.71*sq(sm(.408,.688,t));
            cone(front,3.17+3.21*shock,.76+.397*shock,shock);
            cone(front+4.51,2.79,1.26,.43*shock);
            streaks(front);
        }
        wisps();
    }
    @Override int sky(double x,double y,double z,int px,int py){
        if(y>-.011){
            int c=skyBase(y,x*sun.x+y*sun.y+z*sun.z);
            double u=x*129+51*z+travel*.021,v=299*y-51*x;
            double haze=fb(u,v)+.22*fb(u*3,v*5);
            return blend(c,hdr(0xe6f0ff,.971),sm(.481,.95,haze)*.39*sm(-.011,.012,y)*sm(.32,.01,y));
        }
        double d=-232/y;
        double u=(x*d+travel)*.178,v=z*d*.184;
        double b=fb(u,v),cirrus=fb(u*1.88+12*b,v*2.31-11*b);
        double cloud=.72*b+.34*cirrus+.14*fb(u*5.21,v*5.24)+.08*fb(u*16,v*16);
        double shadow=.64*fb(u-4,v+4)+.32*fb(u*1.88+12*b-9,v*2.31-11*b+6);
        double deck=sm(.462,.791,cloud);
        int base=mix(0x0b3059,0x315776,deck);
        base=mix(base,0xe1eaf1,sm(.61,.981,cloud));
        int cover=hdr(base,.78+.71*sat(.18+cloud-shadow));
        return blend(cover,hdr(horizon,1),sm(-.259,-.011,y));
    }
    void skybanks(){
        for(int i=0;i<166;i++){
            double x=rnd(531+i)*1900-313-travel,y=-24-rnd(i+189)*179,z=32+192*rnd(i+740);
            double span=13+37*rnd(i+8001);
            if(abs(x)>557)continue;
            puff(v(x,y,z),span,.487*span,0x658aa7,.72,i);
            puff(v(x+8,y+span*.281,z-4),span*.86,.46*span,0xc6dbed,.68,i);
            for(int j=0;j<3;j++){
                int id=i*13+j+3931;
                double r=.476*span*(1+.82*rnd(id));
                puff(v(x+span*(rnd(id+19)-.5),y+.511*span,z-7),r,.76*r,0xf0f6ff,.49,id);
            }
        }
    }
    void model(T g){
        double[][] sections={{-9.53,.151,.12,.13},{-7.24,.827,.47,.032},{-4.28,1.185,.818,-.051},{-1.3,1.39,.883,0},{1.24,1.224,.894,.034},{4.19,.891,.696,.081},{6.74,.619,.421,.119},{9.34,.21,.112,.14},{10.71,.034,.03,.15}};
        for(int j=0;j<sections.length-1;j++){
            double[] a=sections[j],b=sections[j+1];
            for(int k=0;k<12;k++){
                V p=section(a,k),q=section(a,k+1),r=section(b,k+1),s=section(b,k);
                int c=k==2||k==9?SEAM:k==3||k==8?0x25465e:CARBON;
                if(j==6)c=0x213349;
                if((j==4||j==5)&&(k==2||k==9))c=0x3f5e74;
                face(g,p,q,r,s,c,ENAMEL);
                V edge=g.p(p).ma(g.j,.011);
                if(k==2||k==10)wire(g,p.add(0,.016,0),s.add(0,.016,0),.031,j>4?GLINT:0x203248);
                if(j==6||j==3)wire(g,p.mul(1,1.014,1.014),q.mul(1,1.014,1.014),.021,0x0f1e2c);
            }
        }
        strut(g,v(10.56,.15,0),v(11.3,.15,0),.026,STEEL,CHROME);
        ball(g.to(3.724,.687,0).rz(-.051),2.79,.722,.722,CARBON,METAL,15,24);
        T canopy=g.to(3.881,.744,0).rz(-.074);
        ball(canopy,2.34,.763,.675,CABIN,GLASS,18,26);
        for(double q:new double[]{-.531,.21,.713}){
            V prev=null;
            for(int k=0;k<=16;k++){
                double f=k*PI/16.,r=sqrt(1-q*q);
                V p=canopy.p(q*2.34,.769*r*sin(f),.686*r*cos(f));
                if(prev!=null)rod(prev,p,.034,k<5?GLINT:CARBON,METAL,6);
                prev=p;
            }
        }
        for(int sign:new int[]{-1,1}){
            T flank=g.to(-1.391,-.093,sign*1.67);
            lathe(flank,CARBON,ENAMEL,12,-6.89,.73,-4.63,.977,-2.05,1.061,1.03,1.014,4.14,.716);
            cyl(flank.to(4.092,0,0),.139,.75,SEAM,METAL,12);
            cyl(flank.to(4.175,0,0),.099,.656,0x080f18,RUBBER,12);
            lathe(flank,CARBON,METAL,16,4.17,.512,6.41,.082);
            T exhaust=flank.to(-6.732,0,0);
            lathe(exhaust,STEEL,METAL,28,-1.31,.657,-.78,.821,.013,.871,.81,.819);
            for(int j=0;j<18;j++){
                T petal=exhaust.rx(j*TAU/18);
                box(petal.to(-.69,.758,0).rz(.152),1.152,.13,.238,j%2==0?0x28304a:SEAM,METAL);
            }
            ring(exhaust.to(.169,0,0),.846,.046,ORANGE,PAINT);
            cyl(exhaust.to(-1.25,0,0),.19,.603,AMBER,EMIT,26);
            T root=g.to(-1.44,.147,sign*.897);
            foil(root,2.441*sign,14.13,7.59,1.23,.011,.054,CARBON,ENAMEL,7);
            T spindle=root.to(.131,.027,sign*1.961);
            double lean=.177+.489*sweep;
            T wing=spindle.ry(-lean*sign);
            cyl(spindle.rz(PI*.5),.739,.721,SEAM,METAL,18);
            cyl(spindle.rz(PI*.5),.778,.541,CARBON,PAINT,18);
            foil(wing,sign*6.391,6.826,1.498,1.391,-.269,.064,0x212c3d,PAINT,18);
            for(int k=0;k<=9;k++){
                double f=.082*k;
                V a=skin(sign,f,.679),b=skin(sign,f+.082,.679);
                wire(wing,a,b,.036,0x0e1926);
                wire(wing,skin(sign,f,.294),skin(sign,f+.082,.294),.026,GLINT);
                if(k%2==0)wire(wing,skin(sign,f,.56),skin(sign,f,.993),.031,0x0c1321);
            }
            stripe(wing,sign,.664,.682,.05,.94,GLINT);
            stripe(wing,sign,.747,.831,.05,.941,ORANGE);
            stripe(wing,sign,.842,.861,.056,.92,TILE);
            stripe(wing,sign,.933,.989,.04,.91,CARBON);
            T wingtip=wing.to(-1.39,-.269,sign*6.31);
            ball(wingtip,.923,.096,.104,SEAM,METAL,6,11);
            bulb(wingtip.to(-.84,0,0),.064,sign==1?RED:EMERALD,.87);
            T fin=flank.to(-3.731,.47,.467*sign).rx(-sign*1.081);
            foil(fin,sign*3.317,4.82,.88,2.21,.034,.063,CARBON,PAINT,11);
            for(int side:new int[]{-1,1}){
                face(fin,v(-.614,side*.126,sign*2.11),v(-2.521,side*.127,sign*2.11),v(-2.59,side*.081,sign*2.59),v(-1.23,side*.081,sign*2.59),ORANGE,PAINT);
                wire(fin,v(-1.521,side*.107,sign*2.716),v(-2.536,side*.086,sign*2.716),.062,IVORY);
            }
            T tail=flank.to(-5.51,-.017,.58*sign).rz(.119*sin(8*t));
            foil(tail,sign*2.79,3.68,1.21,1.327,.071,.069,SEAM,ENAMEL,6);
            for(int j=0;j<9;j++){
                T hatch=flank.to(.04+.215*j,.96,.24*sign).rz(-.021);
                box(hatch,.113,.066,.86,0x0e1721,MATTE);
            }
            T chine=g.to(3.47,.16,.677*sign);
            foil(chine,sign*.94,6.373,.971,1.34,-.011,.072,SEAM,METAL,6);
            wire(chine,v(3.27,.094,0),v(-.61,.046,.94*sign),.023,GLINT);
            for(int n=0;n<9;n++){
                V p=flank.p(-4.31+.174*n,.854,.239*sign);
                line(p,p.add(.104,0,0),.051,n<3?0xb04b21:0x22384c);
            }
            T strake=flank.to(-1.93,.933,0);
            wire(strake,v(-1.43,0,.327*sign),v(.43,.087,.327*sign),.036,SEAM);
            wire(strake,v(-1.43,0,-.327*sign),v(.43,.087,-.327*sign),.036,SEAM);
        }
    }
    static final int TILE=0xc8dee6;
    V section(double[] row,int k){
        double a=k*TAU/12;
        return v(row[0],row[3]+row[2]*cos(a),row[1]*sin(a));
    }
    V skin(int sign,double f,double u){
        double width=lerp(6.826,1.498,f)*(1-.13*sm(.88,1,f));
        double x=1-2*u;
        double y=.064*width*sqrt(max(0,1-x*x))*(.68+.32*x);
        return v(.5*x*width-1.391*f,y+.021-.269*f,sign*6.391*f);
    }
    void stripe(T s,int sign,double a,double b,double u,double v,int c){
        for(int j=0;j<9;j++){
            double m=lerp(u,v,j/9.),n=lerp(u,v,(j+1)/9.);
            face(s,skin(sign,a,m),skin(sign,b,m),skin(sign,b,n),skin(sign,a,n),c,PAINT);
        }
    }
    void burner(T g){
        for(int sign:new int[]{-1,1}){
            V root=g.p(-9.5,-.093,sign*1.67);
            flare(root,3.4,AMBER,.592+.91*burn);
            T nozzle=g.at(root);
            opacity=.81*burn;
            for(int h=0;h<13;h++){
                double f=h/13.,a=-9.24*burn*f,b=-9.24*burn*(h+1)/13.;
                double ra=.573*(1-f)*(.79+.21*cos(3*TAU*f)),rb=.573*(1-(h+1)/13.)*(.79+.21*cos(3*TAU*(h+1)/13.));
                opacity=.68*burn*(1-f);
                curve(nozzle,a,ra,b,rb,h<4?0xff7934:0x9382ec,EMIT,13);
            }
            opacity=1;
            V prev=root;
            for(int j=0;j<23;j++){
                double f=j/22.,r=(.674+.178*cos(f*4*TAU))*(1-.721*f),density=(1-f)*burn;
                V p=root.ma(g.i,-f*(2.9+7.91*burn));
                sprite(p,r*1.713,r,0x467cff,density*.59,0,j);
                sprite(p,r*1.46,.72*r,0xda6f53,density*.47,0,j);
                sprite(p,r,.463*r,0xffb73e,density*.461,0,j);
                if(j>0){
                    opacity=density*.29;additive=true;
                    line(prev,p,.367*r,0xffb16e);
                    opacity=1;additive=false;
                }
                prev=p;
            }
        }
    }
    /** Intersect both sides of a moving cone with the native rays. Depth-test the droplets against the hull. */
    void cone(double front,double length,double slope,double strength){
        V offset=eye.sub(jet.p(front,0,0));
        double x0=offset.dot(jet.i),y0=offset.dot(jet.j),z0=offset.dot(jet.k);
        double m=slope*slope,c=y0*y0+z0*z0-m*x0*x0;
        double dx=2*right.dot(jet.i)/lens,dy=2*right.dot(jet.j)/lens,dz=2*right.dot(jet.k)/lens;
        for(int py=0;py<h;py++){
            V ray=forward.ma(up,(h-1-2*py)/lens).ma(right,(1-w)/lens);
            double x=ray.dot(jet.i),y=ray.dot(jet.j),z=ray.dot(jet.k);
            for(int px=0;px<w;px++,x+=dx,y+=dy,z+=dz){
                double a=y*y+z*z-m*x*x,b=y*y0+z*z0-m*x*x0;
                double det=b*b-a*c;
                if(det<=0)continue;
                int pos=(py*W+px)*2;
                double d=sqrt(det);
                for(int pass=1;pass>=-1;pass-=2){
                    double distance=(-b+copySign(d,a)*pass)/a;
                    if(distance<near)continue;
                    double u=-(x0+x*distance)/length;
                    if(u<.029||u>1.16)continue;
                    double inv=1/distance;
                    if(depth[pos]>inv)continue;
                    double radial=u*length*slope,ny=(y0+y*distance)/radial,nz=(z0+z*distance)/radial;
                    double theta=122*ny-317*nz;
                    double noise=fb(theta+191,211*u-328*t)+.27*fb(3*theta+u*16,521*u-621*t);
                    double strip=sm(.027,.336,u)*sm(1.05,.731,u+.51*(noise-.618));
                    if(strip<=0)continue;
                    double grazing=sat(1-.581*d/radial);
                    double alpha=sat(strength*strip*(.163+.58*noise+.9*grazing*grazing));
                    // Soften the silhouette over the outermost degree of incidence and the first few inches above the skin.
                    double sep=depth[pos]>0?1/depth[pos]-distance:2;
                    alpha*=sm(0,.409,sep)*sm(0,.204,d/radial);
                    double light=.69+.156*ny+.114*noise+.21*grazing;
                    int color=hdr(0xe1f4ff,light);
                    col[pos]=blend(col[pos],color,alpha);
                    col[pos+1]=blend(col[pos+1],color,alpha);
                    col[pos+W]=blend(col[pos+W],color,alpha);
                    col[pos+W+1]=blend(col[pos+W+1],color,alpha);
                }
            }
        }
    }
    void streaks(double front){
        for(int i=0;i<223;i++){
            double a=TAU*rnd(217+i),q=fract(8*t+rnd(i+6785));
            double r=(2.9+6.43*rnd(i+311))*(.627+.399*q);
            V p=jet.p(front-4.71-q*11.59,r*cos(a),r*sin(a));
            puff(p,1.74+1.629*q,1.12,0xf5faff,.19*sin(PI*q)*shock,i);
        }
    }
    void wisps(){
        for(int i=0;i<275;i++){
            double f=fract(rnd(819+i)+6*t);
            V p=v(22-49*f,(rnd(118+i)-.5)*17,28*rnd(3207+i)-14);
            opacity=.31*sin(PI*f);
            line(p,p.add(-1.33-.72*t,.013,0),.016,0xcceefa);
        }
        opacity=1;
    }
}
