import static java.lang.Math.*;

/** The bay, the stone quay and the breaking swell. */
class Coast extends Light {
    Coast(int w,int h){super(w,h);}
    static final double sea=-.53,wall=-1.856,rail=.69,wallBack=wall-.42;
    double horizon,sunX,sunY,sunR,sa=-.323,alt=.076;
    double[] angles,hills;
    int[] colors;
    double xAngle(double slope){return cx+focal*(slope*cyaw+syaw)/((cyaw-slope*syaw)*cp);}
    double fbm(double a){return .53*noise(a)+.267*noise(a*2.239+58)+.134*noise(a*5.41)+.069*noise(a*13.897-13);}
    double promontory(double a,int layer){
        double bank=max(-a-.486,a-.142);
        double edge=bank+.063-.032*layer;
        double fade=ease(0,.145+.025*layer,edge);
        double ridge=.008+.011*sin(a*21+layer*5)+.074*fbm(17*a+381*layer+23);
        return fade*(.033-.009*layer+ridge)*(.75-.129*layer);
    }
    void bay(){
        angles=new double[w];hills=new double[w*3];colors=new int[w*3];
        horizon=cy-focal*sp/cp;
        double denom=(cyaw-sa*syaw)*cp-alt*sp;
        sunX=cx+focal*(sa*cyaw+syaw)/denom;
        sunY=cy-focal*((cyaw-sa*syaw)*sp+alt*cp)/denom;
        sunR=.049*h/denom;
        for(int x=0;x<w;x++){
            double u=(x+.5-cx)/focal;
            double a=(cyaw*u-syaw/cp)/(cyaw/cp+syaw*u);
            angles[x]=a;
            for(int layer=0;layer<3;layer++){
                double slope=a+(track-15)/((3-layer)*126.);
                double mound=promontory(slope,layer),rapids=promontory(slope+.002,layer);
                double scale=1/(cyaw-a*syaw);
                hills[x*3+layer]=horizon-mound*focal*scale;
                double facing=sat(.48+(rapids-mound)*39);
                int base=switch(layer){case 0->0xc49999;case 1->0x837c92;default->0x485e79;};
                int hit=switch(layer){case 0->0xe6b199;case 1->0xcd8b73;default->0xca7b55;};
                colors[x*3+layer]=blend(base,hit,.63*facing*facing);
            }
        }
    }
    // Narrow streaks shear a little as the warm air moves above the headlands.
    int sky(int x,int y,double v,int grad){
        double a=angles[x],z=(horizon-y)/(double)h;
        double dx=(x-sunX)/h,dy=(y-sunY)/h;
        double dist=sqrt(dx*dx+dy*dy),glow=1/(1+dist*dist*19);
        int c=blend(grad,0xffb060,.85*glow);
        double ribbon=abs(v-.097-.014*noise(a*13+.032*time)-.008*noise(a*41));
        if(ribbon<.023){
            double puff=.018*fbm(a*16+.037*time+193)-.0065;
            double mix=ease(.008,-.002,ribbon-puff);
            c=blend(c,0xffdac5,mix*.38);
        }
        double sil=abs(v-.146-.021*noise(a*17+.052*time)-.009*noise(a*35+6));
        if(sil<.034){
            double puff=.036*fbm(a*11+.04*time+92)-.017;
            double cloud=ease(.007,-.0006,sil-puff);
            c=blend(c,blend(0xffd9bb,0xd9a7ab,ease(.144,.178,v)),cloud*.63);
        }
        double mist=1/(1+dist*dist*117);
        c=blend(c,0xfff2b5,.94*mist);
        c=blend(c,0xfffee3,ease(sunR/h+.003,sunR/h-.002,dist));
        for(int j=0;j<3;j++){
            int k=x*3+j;
            double top=hills[k];
            if(top<horizon-.01&&y>top-.67){
                double depth=sat((y-top)/(horizon-top+.1));
                int tint=blend(colors[k],0xffc1a2,.125+.51*depth*depth-.031*j+.267*glow);
                c=blend(c,tint,ease(top-.67,top+.52,y));
            }
        }
        return c;
    }
    int water(int x,int y,double z,double v,double west){
        double d=(eye.y()-sea)/v;
        double p=eye.x()+track+west*d,q=eye.z()+z*d;
        double dist=(y-horizon)/h;
        double a=angles[x];
        double dx=abs((x-sunX)/h);
        double far=ease(.125,.0015,dist);
        // Long swells and smaller wind ripples move through world space on different bearings.
        double u=.41*p-.273*q-.47*time;
        double ripple=noise(u+21.19);
        double swell=noise(q*1.49+.58*ripple+.31*p+1.22*time);
        double ridges=noise(q*4.61+.821*p+.45*ripple+.89*swell+1.76*time);
        double glitter=noise(.766*p-2.51*q-.85*ridges+2.67*time);
        double wave=noise(1.97*p+.551*q+2*swell-.364*time);
        double start=sat(.357*wave+.468*swell+.324*ridges-.084);
        int lagoon=blend(0x084965,0x68c7c0,start);
        int reflected=blend(0x406988,0xf5c495,ease(.31,.77,ripple)*.62);
        int c=blend(lagoon,reflected,.72*far);
        c=blend(c,0xffd5a7,.47*ease(.041,0,dist));
        double base=ease(1.6,.0,dx);
        double flash=1./(1+dx*dx*21);
        double patch=ease(.311,.745,glitter*.45+ridges*.55);
        double glittering=ease(.68,.861,.532*ridges+.332*glitter+.136*wave);
        c=blend(c,0xffbf78,.63*flash+.119*patch*base);
        double sparkle=ease(.71,.944,.47*glitter+.36*ridges+.17*wave+.28*flash-.071*dx);
        c=blend(c,0xffebae,min(1,.73*sparkle+.105*glittering+.19*flash));
        return plus(c,100*sq(sparkle),110*sq(sparkle),133*sq(sparkle));
    }
    void azure(){
        bay();
        for(int y=0;y<h;y++){
            double v=(cy-y-.5)/focal,vert=sp-cp*v;
            double z=(horizon-y)/focal;
            int grad=blend(0xffd7a4,0xd9b1b1,ease(.018,.147,z));
            grad=blend(grad,0x4d9cbe,ease(.052,.243,z));
            int start=y*w;
            if(y<horizon){
                for(int x=0;x<w;x++)pixels[start+x]=sky(x,y,z,grad);
            }else{
                double forward=cp+sp*v;
                for(int x=0;x<w;x++){
                    double u=(x+.5-cx)/focal;
                    double dx=cyaw*u-syaw*forward,dz=-syaw*u-cyaw*forward;
                    double dw=(wall-eye.z())/dz;
                    if(eye.y()-dw*vert<rail+.004)continue;
                    pixels[start+x]=water(x,y,dz,vert,dx);
                }
            }
        }
    }
    void spot(double px,double py,double rx,double ry,int col,double alpha,double feather){
        rx=max(.36,rx);ry=max(.36,ry);
        int left=max(0,(int)floor(px-rx-feather)),right=min(w-1,(int)ceil(px+rx+feather));
        int low=max(0,(int)floor(py-ry-feather)),high=min(h-1,(int)ceil(py+ry+feather));
        double delta=min(.97,feather/min(rx,ry));
        for(int y=low;y<=high;y++){
            double t=sq((y-py)/ry);
            for(int x=left;x<=right;x++){
                double d=sq((x-px)/rx)+t;
                double a=alpha*ease(1+delta,1-delta,d);
                if(a>0)pixels[y*w+x]=over(pixels[y*w+x],col,a);
            }
        }
    }
    void dash(double x,double y,double x2,double y2,double radius,int col,double alpha){
        double dx=x2-x,dy=y2-y,dd=dx*dx+dy*dy;
        int start=max(0,(int)floor(min(x,x2)-radius-1)),end=min(w-1,(int)ceil(max(x,x2)+radius+1));
        for(int j=max(0,(int)floor(min(y,y2)-radius-1));j<min(h,ceil(max(y,y2)+radius+1));j++){
            for(int i=start;i<=end;i++){
                double f=sat(((i-x)*dx+(j-y)*dy)/(dd+.0001));
                double weight=sat(radius+.67-sqrt(sq(i-x-f*dx)+sq(j-y-f*dy)));
                pixels[j*w+i]=over(pixels[j*w+i],col,weight*alpha);
            }
        }
    }
    void cottage(double x,double y,double s,int variant){
        int paint=variant%2==0?0xffd699:0xffe8bd;
        for(int j=max(0,(int)(y-1.72*s));j<min(h,y);j++){
            double v=(y-j)/s;
            for(int i=max(0,(int)(x-.22*s));i<min(w,x+2.61*s);i++){
                double u=(i-x)/s;
                int c=-1;
                if(u>=0&&u<=2.45&&v<=.85){
                    c=u<.85?paint:0xcf8873;
                    if(v<.52&&u>.263&&u<.519)c=0x594854;
                    if(v<.628&&v>.294&&u>1&&fract((u-1)*1.94)<.363)c=0x5b4d65;
                }
                if(u>=1.66&&u<1.95&&v<1.67&&v>.723)c=0xefab7e;
                if(u>=-.14&&u<=2.57&&v>=.819&&v<=1.423-abs(min(0,u-.467))*.979-max(u-2.056,0)*1.14){
                    c=u<1.062&&abs(u-.467)*1.15<1.32-v?paint:0xb94c36;
                }
                if(c!=-1)pixels[j*w+i]=over(pixels[j*w+i],c,.95);
            }
        }
    }
    void beacon(){
        double bearing=.337+(17-track)/124.;
        double px=xAngle(bearing);
        double a=(focal/1900)/(cyaw-bearing*syaw);
        if(px<-170*a||px>w+330*a)return;
        double base=horizon-a*74,top=base-122*a;
        int dark=0x4b485b,red=0xcd5743;
        // A little ochre headland in front of the far blue hills.
        for(int x=max(0,(int)(px-227*a));x<w;x++){
            double u=(x-px)/a;
            double h1=(89+19*noise(u*.013+111)-.048*max(0,u-92))*ease(-223,-6,u);
            double v=h1+(9*noise(u*.110)+4*noise(u*.37))*ease(-223,-149,u);
            for(int y=max(0,(int)(horizon-v*a));y<min(h,horizon+2*a);y++){
                double b=(horizon-y)/a;
                double light=noise(u*.041+b*.004)+.19*noise(u*.211-b*.076)+.115*noise(b*.21+.275*noise(u*.19));
                int col=blend(0x65647a,0xe79f71,ease(.33,.96,light));
                col=blend(col,0xa4ada1,.36*ease(73,0,b));
                if(b>h1-12)col=blend(0x46666b,0x87825d,light*.69);
                pixels[y*w+x]=over(pixels[y*w+x],col,.86);
            }
        }
        base-=23*a;top-=23*a;
        for(int i=0;i<24;i++){
            double u=21+246*rnd(i*39),x=px+u*a,y=base+(8+8*noise(u*.034))*a;
            double height=(8+40*rnd(227+i))*a;
            spot(x,y-height*.45,height*.122,height*.57,0x334d5a,.88,a*2);
            spot(x-height*.069,y-height*.57,height*.053,height*.36,0x777c57,.79,a*2);
        }
        for(int i=0;i<4;i++){
            double x=px+(-53+68*i)*a;
            double y=base+(6+12*noise((x-px)*.013/a))*a;
            cottage(x,y,(i==0?16:10+rnd(i)*5)*a,i);
        }
        for(int i=0;i<42;i++){
            double u=-74+236*rnd(i*853);
            double size=(4+6*noise(u*.3))*a;
            double y=base+(12+9*noise(u*.06)+8*rnd(i+22))*a;
            spot(px+a*u,y,size*1.43,size*.87,blend(0x41575e,0x8b8e5f,rnd(i*81)),.93,1.3*a);
        }
        for(int y=max(0,(int)(top-44*a));y<=min(h-1,base);y++){
            double k=(y-top)/a;
            double dx=14+.061*k;
            if(k<0)dx=k< -23?max(0,(k+44)*.86):k< -6?11:20;
            for(int x=max(0,(int)(px-a*dx-1));x<min(w,px+a*dx+1);x++){
                double u=(x-px)/(dx*a+.001);
                int c=blend(0xffe5b7,0x867b85,ease(-.56,.35,u));
                if(k<0)c=k< -21?blend(red,dark,ease(-.4,.92,u)):k<-8?0xffd780:dark;
                if(k>19&&k<44)c=blend(red,0x834451,ease(-.52,.51,u));
                if(k>0&&abs(u)<.109&&(k%31)<8)c=dark;
                if(k>105+6*sq(u)&&abs(u+.367)<.203)c=0x61465b;
                if(k>117)c=0x6b5761;
                double f=sat(dx*a-abs(x-px)+.54);
                pixels[y*w+x]=over(pixels[y*w+x],c,.92*f);
            }
        }
        dash(px-21*a,top-15*a,px+21*a,top-15*a,.75*a,dark,.87);
        for(int j=-2;j<=2;j++)dash(px+j*9*a,top-15*a,px+j*9*a,top-3*a,.68*a,dark,.82);
        dash(px,top-44*a,px,top-59*a,.93*a,dark,.91);
        spot(px-5*a,top-16*a,7*a,7*a,0xffffce,.88,5*a);
        spot(px,top-59*a,2.8*a,2.8*a,0xd75b42,.91,1.16*a);
        for(int i=0;i<29;i++){
            double x=px+a*(-171+i*16+3*sin(2*time+i));
            double y=horizon+a*(3+11*rnd(58+i));
            spot(x,y,a*(3+23*rnd(i+5)),1.7*a,0xffe9bc,.51,.83*a);
        }
    }
    void distant(){
        beacon();
        for(int i=0;i<4;i++){
            double ang=-.53+.077*i+i*.053-.023*time+(15-track)/153;
            double px=xAngle(ang),py=horizon+.067*h+i*.011*h;
            double r=h*(i==0?.036:i==2?.019:.012);
            if(px<-r||px>=w+r)continue;
            dash(px-.85*r,py,px+.94*r,py,.074*r,0x695665,.79);
            dash(px,py,px,py-1.97*r,.022*r,0x574960,.78);
            for(int y=max(0,(int)(py-1.86*r));y<min(h,py-.21*r);y++){
                double t=(py-y)/r;
                for(int x=max(0,(int)(px-.69*r));x<min(w,px+.9*r);x++){
                    double u=(x-px)/r;
                    if(u>-.79+.416*t&&u<-.062)pixels[y*w+x]=over(pixels[y*w+x],0xffe8b7,.8);
                    if(u>.071&&u<.767-.53*t)pixels[y*w+x]=over(pixels[y*w+x],0xfff7d4,.93);
                }
            }
            spot(px,py+.16*r,.39*r,.142*r,0xffd093,.61,r*.14);
        }
        for(int i=0;i<5;i++){
            double x=xAngle(-.619+.039*i+.024*time+(15-track)/273.),y=(.137+.024*sin(i*1.87)+.011*cos(time*2+i))*h;
            double d=h*(.014+.012*rnd(622+i)),f=.44*sin(time*5.6+3*i);
            for(int s:new int[]{-1,1}){
                double u=x+d*s*.49,v=y-d*(.24+.46*f);
                dash(x,y,u,v,d*.067,0x655066,.67);
                dash(u,v,x+d*s,y-f*d,d*.035,0x655066,.61);
            }
        }
    }
    double shadow(double x,double z,double wheelX){
        double k=z*.729,dx=x-wheelX;
        double imprint=sq(dx*.511*1.95)+sq(z*2.1);
        double contact=ease(.167,.001,imprint);
        double radius=sqrt(sq(dx-.583*k)+sq(k-.688));
        double near=ease(.158+.037*k,.008,abs(radius-.677));
        double spoke=.14*ease(.76,.41,radius);
        return sat(.80*contact+(near*.73+spoke)*ease(-.135,.031,z));
    }
    double beamShadow(double x,double y,double x0,double y0,double x1,double y1){
        double a=x1-x0,b=y1-y0;
        double m=sat((a*(x-x0)+b*(y-y0))/(a*a+b*b));
        return ease(.018,.0009,sq(x-x0-a*m)+sq(y-y0-b*m));
    }
    double castByFrame(double x,double z){
        double y=z*.729,u=x-.583*y;
        if(y<.50||y>1.62)return 0;
        double a=beamShadow(u,y,-1.09,.688,-.156,.661);
        double b=beamShadow(u,y,-.156,.661,.946,1.202);
        double c=beamShadow(u,y,-1.09,.688,-.441,1.416);
        double d=beamShadow(u,y,1.157,.688,.852,1.509);
        double e=beamShadow(u,y,-.156,.661,-.441,1.416);
        return sat(a+b+c+d+e);
    }
    int wood(double x,double z,double glare){
        double t=x+track,q=(z+.09)*3.79;
        int row=(int)floor(q);
        double u=fract(q),e=min(u,1-u);
        double seam=fract(.409*t+row*.389+.09*rnd(row));
        double grain=.24*noise(14*q+noise(t*2.41+row)*.76)+.54*noise(q*5.11+.21*t)+.22*noise(q+1.27*t);
        double fib=noise(q*96+.793*t+1.45*grain);
        double shade=sat(.28*rnd(row*75+(int)floor(t*.409+row*.389))+.576*grain+.193*fib);
        int plank=blend(0xb66b4a,0xfed693,shade);
        plank=blend(plank,0x603536,.62*ease(.024,.001,e)+.14*ease(.055,.003,e));
        if(u<.063)plank=blend(plank,0xffe7b5,.58*ease(.043,.019,abs(u-.03)));
        double edge=min(seam,1-seam);
        if(edge<.004)plank=blend(plank,0x65373a,.68*ease(.004,0,edge));
        double nail=sq((edge-.011)*2.41)+sq((e-.174)*.263);
        if(nail<.00021)plank=blend(plank,0x65373a,.69*ease(.00021,.00005,nail));
        double left=shadow(x,z,-1.09),right=shadow(x,z,1.157);
        double wheel=sat(left+right+.52*castByFrame(x,z));
        double ambient=ease(1.49,.08,abs(z))*ease(2.02,.56,abs(x+.16));
        double block=ease(-1.57,-1.865,z);
        double total=sat(.84*wheel+.34*ambient+.59*block);
        plank=blend(plank,0xffedbd,(.41+grain*.265)*glare*(1-total));
        double contact=ease(.037,.00035,sq(abs(x-.0335)-1.1235)+sq(z*1.84));
        return blend(plank,0x2c2434,total*.81+(1-total*.81)*.68*contact);
    }
    int stone(double x,double y,double z,boolean top,double glare){
        double u=x+track,v=fract(.635*u),d=min(v,1-v);
        int seg=(int)floor(.635*u);
        double rough=.61*noise(.92*u+1.2*y+z)+.28*noise(14.73*u+24.44*y+16.4*z)+.11*noise(79*u+59*y-73*z);
        int c;
        if(top){
            c=blend(0xeeb27f,0xffebbc,.65*rough+.22*rnd(seg)+.2*glare);
            c=blend(c,0xfff0ba,ease(.077,.003,abs(z-wall))*.73);
        }else{
            double light=.16+.37*rough+.093*rnd(seg)+.15*glare;
            c=blend(0x52576e,0xc49079,light);
            if(y>rail-.117){
                c=blend(0x9d756c,0xeabc92,light);
                c=blend(c,0xffdaa1,ease(.024,.008,rail-y)*.86);
            }else if(y>rail-.221)c=blend(c,0x3a435e,.59*ease(.105,.009,rail-.117-y));
            else c=blend(c,0x60485a,.24*ease(.295,0,y));
        }
        c=blend(c,0x50445c,.42*ease(.009,.0001,d));
        return c;
    }
    void quay(){
        for(int x=0;x<w;x++){
            double u=(x+.5-cx)/focal;
            double glare=1/(1+sq((x-sunX)/(h*.356)));
            for(int y=max(0,(int)horizon);y<h;y++){
                double v=(cy-y-.5)/focal,vert=sp-v*cp,forward=cp+v*sp;
                double dx=cyaw*u-syaw*forward,dz=-syaw*u-cyaw*forward;
                double dy=(eye.y()-rail)/vert,ds=(wall-eye.z())/dz;
                double z=eye.z()+dy*dz;
                if(z<wallBack)continue;
                int c;
                if(z<wall)c=stone(eye.x()+dx*dy,rail,z,true,glare);
                else if(ds*vert<eye.y())c=stone(eye.x()+dx*ds,eye.y()-ds*vert,wall,false,glare);
                else{double d=eye.y()/vert;c=wood(eye.x()+dx*d,eye.z()+dz*d,glare);}
                pixels[y*w+x]=c;
            }
        }
    }
    // A long swell, then a curling lip, aerated water and ballistic fans at the seawall.
    // The generation coordinates stay fixed in the bay as the camera passes them.
    double wakeX(double u){return 8.69-track+u;}
    double crest(double u){
        double g=time-2.943-.039*u;
        double height=(.24+1.11*peak(g,.031,.327))*ease(-.901,-.32,g)*(1-ease(.08,.584,g));
        double detailing=.763+.329*noise(3.2*u-g*3)+.08*noise(19*u+g);
        return .37+height*detailing*ease(3.6,.27,abs(u));
    }
    void surf(){
        if(time<2.13||time>4.31)return;
        double z=wallBack-.826-3.66*max(0,2.952-time);
        double center=wakeX(0);
        // The face of the breaker. The rim is the top of the same analytic surface.
        for(int x=0;x<w;x++){
            double ray=(x+.5-cx)/focal;
            double world=eye.x()+(eye.z()-z)*(cyaw*ray-syaw)/(cyaw+syaw*ray);
            double u=world-center;
            if(abs(u)>3.7)continue;
            V top=project(v(world,crest(u),z)),base=project(v(world,sea,z-.483));
            double thickness=base.y()-top.y();
            double active=ease(2.26,2.77,time)*(1-ease(3.17,3.542,time))*ease(3.7,1.21,abs(u));
            double strut=.38*noise(u*2.73+time)+.62*noise(u*11-time);
            for(int y=max(0,(int)top.y());y<min(h,base.y());y++){
                double t=sat((y-top.y())/thickness);
                double detail=noise(33*u+2.37*t+2*time)*.45+strut*.55;
                double opacity=active*ease(.93,.68,t);
                int c=blend(0x0c5e78,0x54cbbe,ease(.76,.14,t));
                c=blend(c,0xbef1c4,ease(.33,.012,t)*detail);
                c=blend(c,0xfff5cd,ease(.014+.16*detail,.0,t));
                pixels[y*w+x]=over(pixels[y*w+x],c,opacity);
            }
        }
        for(int i=0;i<770;i++){
            double u=(rnd(i+630)-.5)*6.3;
            double ww=.016+.089*sq(rnd(8617+i)),f=noise(u*8+time*4);
            double y=crest(u)+.078*(rnd(i*11)-.49);
            V p=project(v(wakeX(u),y,z));
            double rad=focal*ww/p.z();
            double opacity=ease(2.39,2.896,time)*(1-ease(3.28,3.72,time))*ease(3.16,1.18,abs(u));
            spot(p.x(),p.y(),rad,rad*.86,blend(0xd4fff0,0xfff8df,f),.69*opacity,rad);
        }
    }
    void impact(){
        if(time<2.742||time>4.182)return;
        double t=time-2.946,z=wallBack-.103;
        double center=wakeX(.42*t*t+.17*t);
        for(int x=0;x<w;x++){
            double ray=(x+.5-cx)/focal;
            double world=eye.x()+(eye.z()-z)*(cyaw*ray-syaw)/(cyaw+syaw*ray);
            double u=(world-center)/(1+.85*max(0,t)),a=t-.033*u;
            if(abs(u)>2.714)continue;
            double body=.53+.47*peak(u,0,1.38);
            double fade=ease(-.203,.016,a)*(1-ease(.598,1.15,a))*ease(2.68,1.67,abs(u));
            double plume=noise(u*3.08+t*.316);
            double height=1.147+body*.247+5.73*a*body-4.949*a*a;
            height+=.25*(plume-.5)+.143*noise(u*17+a)+.068*noise(u*63+a);
            height=max(rail+.061,height);
            V top=project(v(world,height,z)),bottom=project(v(world,rail,z));
            int start=max(0,(int)(top.y()-h*.034)),end=min(h,(int)bottom.y());
            for(int y=start;y<end;y++){
                double f=(bottom.y()-y)/(bottom.y()-top.y());
                double g=sat(f);
                double curl=noise(g*13-u*5.3+3.3*a)+.62*noise(23*u+14.9*g-7*a);
                double wind=noise(19*u+4.13*f+1.23*t+curl);
                double foam=noise(7*u-5.48*g+wind*.73+t*1.292)*.55+.45*wind;
                double veins=noise(u*48+18.22*f-1.68*t+foam+2.4*curl);
                double glow=sat(.37*foam+.184*veins+.129*plume+.176*g+.303);
                int c=blend(0x217e95,0x71d1cc,ease(0,.59,glow));
                c=blend(c,0xe6fff5,ease(.366,.782,glow));
                c=blend(c,0xfff7dc,ease(.52,1,glow)*.72);
                double alpha=fade*ease(1.14,.711,f);
                pixels[y*w+x]=over(pixels[y*w+x],c,alpha);
            }
        }
    }
    void spray(boolean front){
        if(time<2.794||time>4.78)return;
        // A moving impact generates one connected white mass and a lighter, faster mist.
        int jets=front?16:123;
        for(int j=0;j<jets;j++){
            int seed=40147+j*739+(front?12038:0);
            double u=(rnd(seed)-.5)*4.633;
            double launch=2.953+.035*u+.216*(rnd(seed+61)-.5);
            double age=time-launch;
            if(age<0||age>1.74)continue;
            double strength=.54+.46*peak(u,-.048,1.335);
            double vx=1.862*u+.757*rnd(seed+53)-.62;
            double vz=.716+2.29*rnd(seed+31);
            double vy=(3.85+3.88*rnd(seed+815))*strength;
            double floor=.997+.367*peak(u,0,1.33);
            int pieces=front?8:48;
            for(int i=0;i<pieces;i++){
                int id=seed+i*21;
                double delay=rnd(id+3)*.17;
                double a=age-delay;
                if(a<0)continue;
                double f=i/(double)pieces;
                boolean particle=f>.466||front;
                double spd=.42+.58*f;
                double ax=(vx*.501+1.278*(rnd(id*87)-.5))*a;
                double ax2=.824*sq(a);
                double ay=(vy*spd+1.1*rnd(id*57))*a-5.58*sq(a);
                double windward=wakeX(u)+ax+ax2+.238*(rnd(id*31)-.5);
                double height=floor+ay+(.317*rnd(id*183)-.18);
                if(height<rail*.81)continue;
                double z=wallBack-.14+(front?3.94:vz*.545)*a+.137*(rnd(id*79)-.53);
                V p=project(v(windward,height,z));
                double k=focal/p.z(),size=.58+.58*rnd(id*141);
                double fade=ease(.003,.054,a)*(1-ease(.74,1.493,a))*ease(rail+.08,rail+.726,height);
                double reach=1-ease(1.833,2.374,abs(u));
                double life=fade*reach;
                if(life<.002)continue;
                if(particle){
                    double rad=k*(.004+.023*pow(rnd(id+524),4))*size*(front?1.67:1);
                    double drop=(vy*spd-11.16*a)*k*.004;
                    double bright=.75+.25*rnd(id*631);
                    int c=blend(0xe0f8ff,0xffffcb,.62*rnd(id+654));
                    if(rad>.3)spot(p.x(),p.y(),rad,rad+abs(drop)*.91,c,.87*bright*life,max(rad*.72,.87));
                    else dash(p.x(),p.y(),p.x()+k*.004*vx,p.y()-drop,.36,c,life*.51);
                    if(rnd(id*583)>.879)spot(p.x(),p.y(),rad*2.8,rad*2.8,0xffe99c,.25*life,rad*2.8);
                }else{
                    double rad=k*size*(.147-.216*f)*(.728+.571*a);
                    double glow=ease(.06,.68,f)+.16*rnd(id+79);
                    int fog=blend(0x9cdce0,0xfffbdd,sat(glow));
                    spot(p.x(),p.y(),rad*.76,rad*1.41,fog,.558*life,rad);
                    spot(p.x()-rad*.22,p.y()-rad*.68,rad*.54,rad*.706,0xfffeec,.45*life,rad*.62);
                }
            }
        }
    }
    /** Defocus the far plane before exposing the rider and spokes.
        Even on the smallest prints this is always a full-resolution background. */
    void soften(){
        int radius=max(1,(int)round(h*.00156));
        int span=2*radius+1;
        int[] red=new int[w],green=new int[w],blue=new int[w];
        for(int y=0;y<h;y++){
            int k=y*w,radiusX=y>.822*h?max(radius,(int)(h*.0047)):radius;
            int sz=2*radiusX+1;
            int rr=0,gg=0,bb=0;
            for(int i=-radiusX;i<=radiusX;i++){
                int c=pixels[k+min(w-1,max(0,i))];rr+=r(c);gg+=g(c);bb+=b(c);
            }
            for(int x=0;x<w;x++){
                mesh[k+x]=((rr+radiusX)/sz)<<16|((gg+radiusX)/sz)<<8|(bb+radiusX)/sz;
                int add=pixels[k+min(w-1,x+radiusX+1)],sub=pixels[k+max(0,x-radiusX)];
                rr+=r(add)-r(sub);gg+=g(add)-g(sub);bb+=b(add)-b(sub);
            }
        }
        for(int y=-radius;y<=radius;y++){
            int k=w*min(h-1,max(0,y));
            for(int x=0;x<w;x++){
                int c=mesh[k+x];red[x]+=r(c);green[x]+=g(c);blue[x]+=b(c);
            }
        }
        double amount=.51+.49*ease(170,971,h);
        for(int y=0;y<h;y++){
            int k=y*w,k1=w*min(h-1,y+radius+1),k0=w*max(0,y-radius);
            double amt=amount*(1-.45*ease(.653,.825,y/(double)h));
            for(int x=0;x<w;x++){
                int c=((red[x]+radius)/span)<<16|((green[x]+radius)/span)<<8|(blue[x]+radius)/span;
                pixels[k+x]=over(pixels[k+x],c,amt);
                int add=mesh[k1+x],sub=mesh[k0+x];
                red[x]+=r(add)-r(sub);green[x]+=g(add)-g(sub);blue[x]+=b(add)-b(sub);
            }
        }
    }
    void setting(){azure();distant();surf();impact();quay();spray(false);soften();}
    void finish(){
        spray(true);
        // A low, broad halation pass, downsampled from the actual highlights in this exposure.
        int stride=max(2,h/154),nw=w/stride+2,nh=h/stride+2;
        float[] small=new float[nw*nh],work=new float[nw*nh];
        for(int y=0;y<h;y++){
            int ix=y*w,off=(y/stride)*nw;
            for(int x=0;x<w;x++){
                int c=pixels[ix+x];
                small[off+x/stride]+=max(0,(r(c)*.36f+g(c)*.47f+b(c)*.17f)-198);
            }
        }
        for(int pass=0;pass<3;pass++){
            for(int y=0;y<nh;y++)for(int x=0;x<nw;x++){
                int at=y*nw+x;
                work[at]=(small[y*nw+max(0,x-2)]+small[y*nw+max(0,x-1)]+small[at]+small[y*nw+min(nw-1,x+1)]+small[y*nw+min(nw-1,x+2)])*.2f;
            }
            for(int y=0;y<nh;y++)for(int x=0;x<nw;x++){
                int at=y*nw+x;
                small[at]=(work[max(0,y-2)*nw+x]+work[max(0,y-1)*nw+x]+work[at]+work[min(nh-1,y+1)*nw+x]+work[min(nh-1,y+2)*nw+x])*.2f;
            }
        }
        double visibility=0;
        for(int j=-3;j<=3;j++)for(int i=-3;i<=3;i++){
            int x=(int)(aa*(sunX+i*.33*sunR)),y=(int)(aa*(sunY+j*.33*sunR));
            if(x>=0&&x<bw&&y>=0&&y<bh&&depth[y*bw+x]>50)visibility+=1./49;
        }
        double light=7.5+7.7*visibility;
        double base=.58/(stride*stride);
        for(int y=0;y<h;y++){
            double v=y/(double)stride;int iy=(int)v;v-=iy;
            double sky=sq((y-cy)/h),ay=sq((y-sunY)/h);
            for(int x=0;x<w;x++){
                int k=y*w+x,c=pixels[k];
                double u=x/(double)stride;int ix=(int)u;u-=ix;
                int index=iy*nw+ix;
                double glow=base*mix(mix(small[index],small[index+1],u),mix(small[index+nw],small[index+nw+1],u),v);
                double rr=ay+sq((x-sunX)/h);
                double radiance=light/(1+28*rr);
                double edge=sky+sq((x-cx)/w);
                double density=1.035-.35*edge*edge;
                double grain=(rnd(k*3731)-.5)*3.4;
                double red=(r(c)-94)*1.066+94,green=(g(c)-87)*1.04+87,blue=(b(c)-85)*1.012+85;
                double r=(red+glow*.97*(1-red*.003)+radiance+grain)*density;
                double g=(green+glow*.76*(1-green*.003)+.65*radiance+grain)*density;
                double b=(blue+glow*.46*(1-blue*.003)+.31*radiance+grain)*density;
                out[3*k]=(byte)clip(r+1);
                out[3*k+1]=(byte)clip(g+.71);
                out[3*k+2]=(byte)clip(b+2.68-.014*blue);
            }
        }
    }
}
