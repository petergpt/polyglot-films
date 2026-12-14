import static java.lang.Math.*;

/** Ice-sounding glider and the radiating response of a fractured shelf. */
final class Shot7 extends Weather {
    static final int CYAN=0x45ffff,FOIL=0xb5bbcd,VIOLET=0x51348d,TITAN=0x152143,SUN=0xff7f29;
    V craft,origin1,origin2;
    double dive,signal;
    V center(double f){return v(6.7*sin(7.0*f),7.7-3.24*bell(f,.41,.32)+6.5*sm(.77,1,f),162*f);}
    T rig(double f){
        V p=center(f),q=center(f+.0001);
        return along(p,q).rx(-.39*sin(f*7)+.29*cos(f*9.5)).rz(.013);
    }
    @Override void scene(){
        craft=center(t);
        origin1=center(.287);origin2=center(.614);
        dive=bell(t,.435,.238);
        signal=bell(t,.287,.045)+bell(t,.614,.043);
        V eye=craft.add(2.58*sin(t*9)-.8,1.04+11*dive-3*sm(.81,.98,t),-17.1+1.89*sin(PI*t));
        view(eye,craft.add(-.14,.72-2.13*dive,1.23),68.5,(-7*sin(6.1*t)+6*cos(11*t))*D,v(-.29,.52,.68));
        palette(0x051134,0x226080,0x8bf2ff,0xabcafb,0x1d76a5,0x31688d,216);
        fill=.68;bounce=.65;key=1.14;bloom=.36;chroma=1.14;vignette=.63;grain=1.12;contrast=1.065;
        backdrop();
        stars();ice();
        T s=rig(t);
        casts(s.o,8.2,()->sounder(s));
        contrails(s);
    }
    int aurora(double x,double y,double z){
        double u=x-.13*z,x1=u*12+t*4.21;
        double a=y-.131-.081*sin(x1)-.046*sin(2.1*x1+1.74)-.041*noise(u*13+4,t);
        double k=fb(u*181+12*t,y*11+t*4)+.49*noise(282*u+12*t,8*y);
        int c=blend(hdr(0x04102d,1),hdr(0x1d6980,1),sm(.28,-.04,y));
        double f=sm(-.031,.021,a)*sm(.33,.008,a)*k;
        c=add(c,0x29e978,.96*f);
        c=add(c,0xf066db,f*1.21*sm(.006,.192,a));
        double b=y-.21+.087*sin(9*u-2*t)+.031*sin(18*u-4*t)-.04*noise(42*u-t,11.);
        c=add(c,0x4740b9,.59*sm(-.041,.0,b)*sm(.26,.02,b)*k);
        c=add(c,0x3288bb,.31*fb(u*78,y*108+t*7));
        return c;
    }
    // Voronoi edge distances across jittered ice floes.
    double gap(double x,double z){
        int x0=(int)floor(x),z0=(int)floor(z);
        double a=42,b=43;
        for(int j=z0-1;j<=z0+1;j++)for(int i=x0-1;i<=x0+1;i++){
            int k=i*1319+j*51487;
            double d=sq(x-i-.12-.78*rnd(k))+sq(z-j-.12-.78*rnd(k+743));
            if(d<a){b=a;a=d;}else if(d<b)b=d;
        }
        return sqrt(b)-sqrt(a);
    }
    @Override int sky(double x,double y,double z,int px,int py){
        if(y>=-.003)return aurora(x,max(0,y),z);
        double d=-eye.y/y;
        if(d>240)return hdr(fog,1);
        double u=eye.x+x*d,v=eye.z+z*d;
        double rough=fb(6*u,3*v);
        double seam=gap(.147*u+.074*rough,.153*v-.071*rough);
        double fracture=gap(.44*u+rough*.23+19,.47*v-.27*rough);
        double r=sm(.039,.003,seam)*.58+sm(.047,.008,fracture)*.26*sm(.61,.22,rough);
        double gl=.081+.24*rough+.21*sm(.51,.018,abs(y));
        int base=blend(hdr(0x133065,.31+1.35*rough),aurora(x,-y+.093*(rough-.5),z),gl);
        double a=sqrt(sq(u-origin1.x)+sq(v-origin1.z))-182*(t-.287);
        double b=sqrt(sq(u-origin2.x)+sq(v-origin2.z))-184*(t-.614);
        double e=min(abs(a),abs(b));
        double wave=sm(2.9,.23,e),hit=sm(1,0,min(a,b));
        base=add(base,0x48edff,r*(.59+1.81*wave+hit*.94)+.32*wave+sm(.49,.083,e)*.87+.26*bell(e,1.62,.11));
        double shadow=bell(u,craft.x,5.84)*bell(v,craft.z-.84,2.55);
        base=blend(base,hdr(0x031836,1),.64*shadow);
        base=add(base,0x83f3ff,signal*shadow*1.05);
        return blend(base,hdr(fog,1),sm(44,174,d));
    }
    void stars(){
        for(int i=0;i<1820;i++){
            V pos=eye.add((rnd(i*813+11)-.5)*1870,13+735*rnd(i*42+1),1000);
            double r=.71+1.8*pow(rnd(i+15),11);
            sprite(pos,r,r,0xc2d6ff,1.06,0,i);
        }
    }
    void ice(){
        landscape(I,-323,323,193,377,318,79,
            (x,z)->sm(192,289,z)*(38*ridged(.018*x,.021*z)+10*fb(x*.19,z*.15)),
            (x,y,z,n)->landLight(0x0a325a,0x87d9f1,n,1.2));
        for(int i=0;i<420;i++){
            int sign=i%2==0?1:-1;
            double z=rnd(i*139+4)*269-18;
            double width=1.91+9.41*rnd(i*25+11);
            double x=sin(z*7/162)*6.7+sign*(10.8+67*sq(rnd(i+12))+width*1.13);
            double height=1.21+22*rnd(i*143+41)*sm(7,39,abs(x));
            if(z<eye.z-10||z>eye.z+188)continue;
            if(abs(x-eye.x)>1.2*(z-eye.z)+width)continue;
            T b=I.to(x,-.26,z).ry(TAU*rnd(713+i));
            shelf(b,height,width,i);
        }
        // World-space striations in the side walls of the glacier.
        for(int y=0;y<H;y+=2){
            V a=forward.ma(up,(.5*H-y)/lens).ma(right,-.5*W/lens);
            double dx=right.x/lens,dy=right.y/lens,dz=right.z/lens;
            for(int x=0;x<W;x+=2){
                int k=y*W+x;
                if(depth[k]<=0)continue;
                double d=1/depth[k];
                double u=eye.x+d*(a.x+x*dx),v=eye.y+d*(a.y+x*dy),z=eye.z+d*(a.z+x*dz);
                double f=fb(u*18+z*14,4*v+4*fb(u*3,z*2)+.23*z);
                double factor=.65+f*.61+.08*noise(u*7+v,z*.53);
                for(int i=0;i<2;i++)for(int j=0;j<2;j++){
                    int ii=k+i+j*W,c=col[ii];
                    col[ii]=high(hi(c)*factor,md(c)*factor,lo(c)*factor);
                }
            }
        }
        for(int i=0;i<105;i++){
            double z=306*rnd(71+i);
            V a=v(86*rnd(i*41+5)-43,.84+.44*sin(i+t),z);
            puff(a,6.34,1.47,0x619bc1,.21,i);
        }
    }
    void shelf(T g,double height,double size,int id){
        int n=9+(id%9);
        V center=g.p(0,height*.98,0);
        double incline=(rnd(id+53)-.5)*.87;
        V p0=null,p1=null;
        for(int j=0;j<=n;j++){
            double a=TAU*j/n;
            double r=size*(.69+.39*rnd(id*75+j%n));
            double top=height*(1+incline*.4*cos(a)+.21*rnd(19*id+j%n));
            V b=g.p(r*cos(a),0,r*sin(a));
            V l=g.p(r*cos(a)*.88-incline*size*.22,top,r*sin(a)*.83);
            if(j>0){
                double glow=.45+.68*rnd(id*459+j);
                int toe=0x0f76a3;
                V nrm=l.sub(p1).cross(b.sub(l)).unit();
                int color=mix(0x173661,0x44d8e5,.2+.69*abs(nrm.dot(sun)));
                P aa=null,bb=null;
                for(int m=0;m<=8;m++){
                    double q=m/8.;
                    V left=p0.lerp(p1,q).add(.1*size*sin(17*q+id+j-1)*sin(PI*q),0,.064*size*sin(q*6+j-1)*sin(PI*q));
                    V right=b.lerp(l,q).add(.1*size*sin(17*q+id+j%n)*sin(PI*q),0,.064*size*sin(q*6+j%n)*sin(PI*q));
                    int ice=mix(0x043758,color,sm(0,1,q));
                    ice=mix(ice,0xddfffb,sm(.79,1,q)*.56);
                    P c=glow(left,ice,glow*(.68+.43*rnd(id*53+j*157+m*23))),d=glow(right,ice,glow*(.79+.39*rnd(id*53+j*213+m)));
                    if(m>0)quad(aa,bb,d,c);
                    aa=c;bb=d;
                }
                V upper=p1.lerp(l,.5).lerp(center,.46).add(0,.031*height*sin(j*31+id),0);
                int cap=shade(0x84b5df,.78+.19*rnd(id*34+j));
                P apex=lit(upper,cap);
                tri(apex,lit(p1,0x8db0cf),lit(l,0x85abc4));
                tri(apex,lit(p1,0x8fb9df),lit(center,0x7fa8da));
                tri(apex,lit(center,0x769cd0),lit(l,0x86b1cf));
                line(p1,l,.041,0xb9e6f7);
            }
            p0=b;p1=l;
        }
    }
    V wing(double u,double v,int side,double f){
        double edge=5.9*u,arc=sin(PI*u);
        double chord=3.71-2.88*u;
        double x=1.78-4.41*u+1.1*arc-chord*v;
        double y=.48*arc+.26*sin(PI*v)*(1-u)+.32*u*u*sin(9*f+4*u)-.27*sq(v);
        y+=(.61+sin(8*f))*sm(.75,1,u);
        return v(x,y,side*(edge+.37));
    }
    void sounder(T s){
        ball(s,3.34,.55,.796,TITAN,ENAMEL,29,22);
        ball(s.to(.82,.24,0),1.84,.63,.659,0x176280,GLASS,21,24);
        for(int side:new int[]{-1,1}){
            P[] row=new P[15];
            for(int i=0;i<=32;i++){
                P last=null,prev=null;
                for(int j=0;j<=14;j++){
                    double u=i/32.,r=j/14.;
                    V a=wing(u,r,side,t),dx=wing(u+.001,r,side,t).sub(a),dy=wing(u,r+.002,side,t).sub(a);
                    V n=s.n(dy.cross(dx).mul(side));
                    int c=(j<=1||i>=30)?0x68e1e2:j>=12?VIOLET:(i/4)%2==0?0x6579b4:0x455083;
                    P p=point(s.p(a),n,c,j>=12?ENAMEL:METAL);
                    if(i>0&&j>0)quad(last,row[j],p,prev);last=row[j];prev=row[j]=p;
                }
            }
            for(double k:new double[]{.035,.61,.94}){
                V prev=null;
                for(int j=0;j<=36;j++){
                    V a=s.p(wing(j/36.,k,side,t).add(0,.037,0));
                    if(j>0)line(prev,a,k>.7?.077:.039,k>.7?CYAN:0xc3deef,k>.7?1.77:1.04);
                    prev=a;
                }
            }
            T tail=s.to(-1.41,.181,.49*side).rx(-1.02*side);
            foil(tail,1.41*side,2.28,.62,1.21,.022,.067,0x345179,ENAMEL,7);
            T pod=s.to(-1.91,-.192,.91*side).ry(PI);
            lathe(pod,FOIL,METAL,21,-1.32,.06,-.41,.37,.81,.396,1.17,.26);
            cyl(pod.to(1.17,0,0),.092,.269,BLACK,METAL,21);
            ring(pod.to(1.24,0,0),.19,.048,SUN,EMIT);
            for(int j=0;j<11;j++)box(pod.rx(j*TAU/11).to(.53,.38,0),.976,.069,.052,TITAN,METAL);
            flare(pod.p(1.31,0,0),1.57,SUN,1.44);
            V p=wing(1,.27,side,t);
            bulb(s.to(p),.092,CYAN,1.4);
        }
        for(int j=0;j<9;j++){
            T keel=s.to(-1.88+j*.219,.49,0);
            box(keel,.127,.089,.81,0x41496c,METAL);
            box(keel.to(.014,.057,0),.058,.038,.706,j%3==0?CYAN:FOIL,j%3==0?EMIT:CHROME);
        }
        for(int sign:new int[]{-1,1}){
            V last=null;
            for(int j=0;j<=28;j++){
                double q=j/28.;
                V a=s.p(.49+q*1.69,.80-.33*sq(q),sign*(.32+.084*sin(PI*q)));
                if(last!=null)line(last,a,.049,0x9de4f9);last=a;
            }
            for(int j=2;j<15;j++){
                double u=j/16.;
                V p=null;
                for(int k=0;k<=8;k++){
                    V a=s.p(wing(u,.16+.082*k,sign,t).add(0,.027,0));
                    if(p!=null)line(p,a,j%3==0?.028:.014,j%3==0?0x8498c8:0x21284e);
                    p=a;
                }
            }
        }
        T sonar=s.to(-.34,-.49,0).rz(-PI/2);
        ring(sonar,.504,.087,CYAN,EMIT);
        flash(sonar.p(.11,0,0),5.67,CYAN,1.66*signal);
    }
    static final int BLACK=0x191923;
    void contrails(T s){
        for(int sign:new int[]{-1,1}){
            V[] line=new V[47];
            for(int k=0;k<line.length;k++){
                double f=t-k*.003;
                line[k]=rig(f).p(wing(1,.27,sign,f));
            }
            wake(line,up,.61,.21,0xb6eaf0);wake(line,up,.25,.22,0x74b8fb);
            for(int j=1;j<14;j++){
                double k=j/14.;
                V a=s.p(-3.29-1.77*k,-.19,.911*sign);
                sprite(a,.244,.218,0xff6423,1.07*(1-k),3,j);
            }
        }
    }
}
