import java.util.*;
import static java.lang.Math.*;

/** Lacquer, polished aluminium and racing floats at the mouth of the lagoon. */
final class Shot2 extends Weather {
    static final int CARMINE=0xc7160e,HOT=0xff4b21,RACING=0xffc229,PEARL=0xfff5df;
    double run,alt,roll,pitch,swell;
    int[] reflection;
    @Override void prepare(){reflection=new int[w*h];}

    @Override void scene(){
        run=109*t+30*t*t;
        swell=.041*sin(run*.71);
        alt=1.69+swell*(1-sm(.29,.41,t))+7.5*sm(.3,1.19,t);
        pitch=.021*cos(run*.71)*(1-sm(.29,.41,t))+.13*sm(.24,.48,t)-.092*sm(.7,.95,t);
        roll=.049*sin(18*t)*sm(.22,.34,t)-.73*sm(.44,.78,t)+.39*sm(.81,1,t);
        T s=I.to(0,alt,0).ry(.078*sm(.46,.93,t)).rz(pitch).rx(roll);
        view(v(-9.65+18.35*sm(.04,1.2,t),alt+9.8-10.4*sm(.04,.96,t),-5.7-7.7*sm(.08,.65,t)-3.2*bell(t,.686,.18)),
             v(.23,alt-.84,.30),60,(-13+26*t)*D,v(.73,.79,-.21));
        palette(0x005d9e,0xc9edf9,0xffefd3,0xe4f6ff,0x52bbb5,0xbce8f9,518);
        fill=.59;bounce=.47;key=.94;bloom=.29;contrast=1.12;chroma=1.13;vignette=.4;sunCore=.014;
        if(t<.78)mirror(s);
        backdrop();
        shore();
        gates();
        casts(s.o,6.33,()->racer(s));
        spray(s);
    }
    V flip(V a){return v(a.x,-a.y,a.z);}
    void invert(){
        eye=flip(eye);forward=flip(forward);up=flip(up);right=flip(right);
    }
    void mirror(T s){
        invert();
        gates();
        racer(s);
        for(int y=0;y<h;y++)for(int x=0;x<w;x++){
            int i=2*y*W+2*x;
            reflection[y*w+x]=depth[i]>0?col[i]:-1;
        }
        invert();
        Arrays.fill(depth,0);
        fx.clear();
    }
    @Override int sky(double x,double y,double z,int px,int py){
        if(y>-.004){
            int sky=skyBase(y,x*sun.x+y*sun.y+z*sun.z);
            return cirrus(sky,x,y,z,40,1.52,run,.47,.75,0x88b9cc,WHITE);
        }
        double d=-eye.y/y;
        if(d>730)return hdr(horizon,1);
        float floorDepth=(float)(1/(d*(x*forward.x+y*forward.y+z*forward.z)));
        int sample=2*py*W+2*px;
        depth[sample]=depth[sample+1]=depth[sample+W]=depth[sample+W+1]=floorDepth;
        double u=x*d+eye.x+run,v=z*d+eye.z;
        double lag=fb(8.5*u,5.8*v+1.57*u);
        double flats=fb(1.9*u,1.7*v);
        double mottled=sm(.31,.69,flats+.08*(lag-.51));
        int base=mix(0x004268,0x17bcb4,mottled);
        base=mix(base,0xb4f2cc,sm(.69,.92,flats)*.89);
        double ripples=(fb(u*23+t*15,v*8.6+t*19)-.52)*.72+.65*(noise(u*1.7+t*3,v*2.8)-.5);
        double ang=sat(1+y+.13*ripples);
        double fresnel=ang*ang*ang*ang;
        int water=blend(hdr(base,.83+lag*.29+ripples*.15),hdr(0xb6e6f7,1),.097+.73*fresnel);
        double gl=sm(.038,.001,sq(x-sun.x+ripples*.41)+sq(z-sun.z+(lag-.47)*1.4));
        if(gl>0)water=add(water,0xfff0b8,gl*gl*.83);
        double sparkle=fb(167*u+7*t,183*v+41*t)-.43;
        if(sparkle>0)water=add(water,0xc2f9fa,(.1+gl*4)*sparkle*sm(135,17,d));
        if(d<45){
            double shadow=exp(-sq((u-run+alt*.88)/4.7)-sq((v-.27*alt)/1.18));
            shadow+=.81*exp(-sq((u-run-.68+alt*.9)/1.31)-sq((v-.29*alt)/5.05));
            if(shadow>.01)water=blend(water,hdr(0x023948,1),min(.83,shadow)*sm(9,1.6,alt));
            if(t<.78){
                int sx=px+(int)(ripples*w*.014),sy=py+(int)((lag+1.3*ripples-.51)*h*.049);
                if(sx>=0&&sy>=0&&sx<w&&sy<h){
                    int c=reflection[sx+sy*w];
                    if(c>=0)water=blend(water,c,(.3+fresnel*.43)*sm(.78,.56,t));
                }
            }
        }
        for(int i=-1;i<=1;i+=2){
            double age=run-u;
            double width=min(1.6,.27+.05*abs(age));
            double distance=abs(v-i*(1.56+.14*age));
            if(age>-.6&&age<50&&distance<width*1.95){
                double foam=sm(.54,-.19,distance/width-.75+ripples*1.87+sparkle*.87)*sm(52,2,age)*sm(48,34,u);
                water=blend(water,hdr(WHITE,.9+ripples*.34+sparkle*.08),foam*.85);
            }
        }
        return blend(water,hdr(horizon,1),sm(38,480,d));
    }
    double island(double x,double z){
        return -14.2+38*sm(56,168,z)*(ridged(.016*x,.013*z)+.28)+3.38*fb(.75*x,.48*z);
    }
    void shore(){
        if(t<.215)return;
        T b=I.to(-run,0,0);
        landscape(b,-580,727,79,295,533,123,
            this::island,
            (x,y,z,n)->{
                if(y<=.03)return 0xf6efca;
                return y<.98?0xffedb4:landLight(0x0a3f4d,0x63943c,n,1.2);
            });
        for(int i=0;i<460;i++){
            double x=420*rnd(21+i)-190,z=82;
            while(z<168&&island(x,z)<.93)z+=1.6;
            double scale=1.2+3.1*rnd(611+i);
            T palm=b.to(x,.26,z).scale(scale).ry(TAU*rnd(18+i)).rz(.08+.21*rnd(i));
            wire(palm,O,v(0,1.35,0),.089,0x6b5e35);
            for(int j=0;j<6;j++){
                T branch=palm.to(0,1.35,0).ry(j*TAU/6).rz(rnd(i+141*j)*.41);
                face(branch,O,v(.36,.10,-.13),v(.79,-.10,0),v(.36,.10,.13),0x467633,SILK);
            }
        }
        for(int i=0;i<37;i++){
            T boat=b.to(-127+13*i,0,27+14*rnd(81+i));
            if(i%3==0){
                double ht=2.1+3*rnd(31+i);
                ball(boat,2,.4,.51,0x51402b,PAINT,5,9);
                strut(boat,O,v(0,ht,0),.06,CHARCOAL,METAL);
                face(boat,v(0,.4,0),v(-1.9,.74,0),v(0,ht,0),v(.64,.74,0),i%2==0?PEARL:RED,SILK);
            }
        }
    }
    void gates(){
        for(int i=0;i<3;i++)for(int side:new int[]{-1,1}){
            double x=12+52*i-run;
            double z=side*(i==1?9.5:10.6);
            T base=I.to(x,.12*sin(i+.24*run),z).rz(.028*sin(2*i+run*.2));
            T g=base.rz(PI*.5);
            cyl(g,.61,1.45,0x282d35,RUBBER,18);
            cyl(g.to(.29,0,0),.28,1.21,RACING,PAINT,18);
            double height=7.36+i;
            for(int j=0;j<9;j++)
                curve(g,.49+height*j/9,.73-.053*j,.49+height*(j+1)/9,.73-.053*(j+1),j%2==0?RED:PEARL,SILK,18);
            ball(g.to(height+.49,0,0),.3,.251,.251,RACING,ENAMEL,6,10);
            double h=height+.74;
            V p=v(0,h,0),q=v(0,h-.81,0);
            for(int j=1;j<14;j++){
                double k=j/13.;
                V r=v(-k*2.65,h-.42*k+.18*k*sin(k*5+run*.55),.33*sin(k*7+run*.55)*k);
                V s=r.add(0,-.81*(1-k),.03*k);
                face(base,p,q,s,r,RACING,SILK);p=r;q=s;
            }
        }
    }
    void racer(T s){
        // Tapered body sections. The upper cowl gives way to the open cockpit.
        double[][] data={{-4.9,.09,.16,.19},{-4.2,.2,.26,.17},{-2.5,.34,.43,.11},{-1.2,.5,.55,.06},
            {-.2,.59,.62,0},{.92,.62,.65,0},{1.8,.59,.65,.01},{2.8,.52,.54,.04},{3.41,.42,.43,.07}};
        for(int i=0;i<data.length-1;i++){
            double[] a=data[i],b=data[i+1];
            P p=null,q=null;
            for(int j=0;j<=48;j++){
                double theta=j*TAU/48,y=cos(theta),z=sin(theta);
                V normal=s.n((a[1]-b[1])/(b[0]-a[0]),y,z);
                int c=abs(y)<.08?PEARL:(y<-.64?0x9f1210:CARMINE);
                P f=point(s.p(a[0],a[3]+a[2]*y,a[1]*z),normal,c,ENAMEL);
                P l=point(s.p(b[0],b[3]+b[2]*y,b[1]*z),normal,c,ENAMEL);
                if(j>0)quad(p,q,l,f);
                p=f;q=l;
            }
        }
        ball(s.to(-4.86,.19,0),.23,.179,.113,STEEL,METAL,7,10);
        for(int i=0;i<14;i++){
            double x=.66+i*.116;
            for(int sign:new int[]{-1,1}){
                V p=v(x,.39,.488*sign);
                bead(s.to(p),.018,0xe19167,METAL);
            }
        }
        T head=s.to(2.21,0,0);
        for(int i=0;i<6;i++){
            ring(head.to(-.35+i*.126,0,0),.635-.005*i,.034,i==0||i==5?RACING:CHARCOAL,METAL,35,5);
        }
        lathe(head,RED,ENAMEL,36,.32,.6,1.01,.55,1.32,.42,1.49,.33);
        cyl(head.to(1.4,0,0),.2,.43,CHARCOAL,METAL,26);
        ring(head.to(1.54,0,0),.433,.055,RACING,METAL);
        ball(head.to(1.56,0,0),.58,.32,.32,PEARL,ENAMEL,12,25);
        for(int sign:new int[]{-1,1}){
            T wing=s.to(.39,-.23,0);
            foil(wing,sign*5.63,2.18,.86,.39,.27,.073,CARMINE,ENAMEL,23);
            foil(wing.to(-.258,.177,sign*3.7),sign*.72,1.37,1.24,.04,.036,.085,PEARL,ENAMEL,5);
            foil(wing.to(-.319,.218,sign*4.55),sign*.20,1.177,1.12,.02,.014,.085,RACING,METAL,3);
            // Painted inspection seams and a gold star inset on each wing.
            for(int j=0;j<7;j++){
                double f=.21+.111*j,xx=-.39*f,chord=lerp(2.18,.86,f),zz=5.63*sign*f;
                V last=null;
                for(int k=0;k<=14;k++){
                    double a=PI*(k+.4)/15,yy=sin(a)*(.68+.32*cos(a))*chord*.074;
                    V p=v(xx+.5*chord*cos(a),.27*f+yy+.005,zz);
                    if(last!=null)wire(wing,last,p,.009,0x77221d);last=p;
                }
            }
            T medallion=wing.to(-.14,.223,sign*2.49).rx(-sign*.035).rz(.038).rz(PI*.5);
            cyl(medallion,.044,.485,0x1d3448,ENAMEL,48);
            ring(medallion.to(.021,0,0),.465,.029,RACING,PAINT,44,6);
            for(int j=0;j<5;j++){
                T blade=medallion.to(.027,0,0).rx(j*TAU/5);
                face(blade,O,v(.005,.13,-.13),v(.008,.401,0),v(.005,.13,.13),PEARL,PAINT);
            }
            bulb(wing.to(-.39,.26,sign*5.62),.059,sign>0?EMERALD:AMBER,1.05);
            foil(s.to(-3.64,.15,0),sign*2.06,1.47,.61,.42,.10,.063,CARMINE,ENAMEL,9);
            foil(s.to(-3.92,.22,sign*1.3),sign*.37,.96,.79,.096,.012,.075,PEARL,ENAMEL,4);
            // Triangulated float braces and polished racing pontoons.
            double z=sign*1.56;
            T f=s.to(.29,-1.29,z);
            for(int j=-1;j<=1;j+=2){
                strut(s,v(.28+1.31*j,-.25,.36*sign),v(.34+1.23*j,-1.34,z),.074,STEEL,METAL);
                strut(s,v(.34+.71*j,-.19,sign*2.7),v(.34+1.23*j,-1.34,z),.065,RED,PAINT);
                wire(s,v(.34-1.12*j,-.28,.4*sign),v(.34+1.23*j,-1.34,z),.022,STEEL);
            }
            ball(f,3.36,.377,.35,PEARL,METAL,23,20);
            ball(f.to(.16,.083,0),3.41,.32,.349,CARMINE,ENAMEL,23,20);
            ball(f.to(3.07,.066,0),.57,.23,.19,RACING,ENAMEL,9,13);
            cyl(f.to(.63,.04,0),.32,.37,RACING,PAINT,21);
            for(int j=0;j<7;j++)box(s.to(1.03+.096*j,.08,sign*.604).rz(.13),.051,.31,.061,INK,METAL);
        }
        T tail=s.to(-3.68,.34,0).rx(-PI*.5);
        foil(tail,1.48,1.95,.66,.59,0,.066,CARMINE,ENAMEL,8);
        foil(tail.to(-.35,0,.88),.32,1.23,.91,.11,0,.074,PEARL,PAINT,4);
        ball(s.to(-.79,.47,0),1.29,.32,.51,CHARCOAL,RUBBER);
        ball(s.to(-.74,.63,0),1.05,.48,.43,GLAZE,GLASS,19,26);
        for(int j=-2;j<=1;j++){
            T hoop=s.to(-.73+.371*j,.60,0);
            double r=sqrt(1-sq(.37*j/1.06));
            V old=null;
            for(int k=0;k<=16;k++){
                double q=PI*k/16;
                V next=hoop.p(0,.533*sin(q)*r,.45*cos(q)*r);
                if(old!=null)rod(old,next,.024,ALUM,METAL,5);old=next;
            }
        }
        prop(head.to(1.66,0,0),1.49,3,41*t,RACING);
        if(!inLight){
            for(int i=0;i<180;i++){
                double a=TAU*i/180,b=TAU*(i+1)/180;
                double r=1.45;
                opacity=.21;
                wire(head,v(1.64,r*sin(a),r*cos(a)),v(1.64,r*sin(b),r*cos(b)),.049,PEARL);
                opacity=.082;
                face(head,v(1.65,0,0),v(1.65,r*sin(a),r*cos(a)),v(1.65,r*sin(b),r*cos(b)),v(1.65,0,0),0x383437,PAINT);
            }
            opacity=1;
        }
    }
    void spray(T s){
        for(int j=0;j<1220;j++){
            int sign=(j%2)*2-1;
            double age=fract(t*3.71+rnd(j*13+1)),x=run-1.83-11.8*age;
            double intensity=sm(47,32,x);
            if(intensity<=0)continue;
            double y=(1.68+5.75*rnd(11*j+9))*age*(1-age)*intensity;
            double z=sign*(1.56+(rnd(2*j+817)-.23)*3.5*age);
            V a=v(x-run,y,z);
            if(j%8==0)puff(a,.39+.4*age,.11+.31*age,0xe1f8ec,.48*intensity*(1-age),j);
            else{
                double r=.028+rnd(97+j)*.043;
                sprite(a,r*2.18,r,WHITE,.71*intensity*(1-age),0,j);
            }
        }
    }
}
