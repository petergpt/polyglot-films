import static java.lang.Math.*;

/** A moving screen print of the salt-flat regatta. */
final class Shot9 extends Weather {
    static final int PAPER=0xffe2ac,UMBER=0x422c32,SEAL=0xc52b11;
    boolean flatten;
    double run;
    @Override void scene(){
        run=t*102+17*t*t;coarseCloud=true;
        double rate=sm(.095,.845,t);
        V lead=start(0);
        view(lead.add(6.7-12.8*rate,1.47+8.81*sm(.186,.83,t),-11.1-4.73*rate-1.2*bell(t,.38,.19)),
            lead.add(-.58,3.84-.33*rate,1.02),72-6.9*rate,(-6+4.61*sin(4*t))*D,v(-.53,.99,.54));
        palette(0x3b7692,0xf5ceb0,0xffddad,0xfdd9c0,0xffb253,0xf2c398,630);
        fill=.65;key=.91;bounce=.4;contrast=1.14;chroma=1.32;grain=3.22;vignette=.26;bloom=.19;
        backdrop();bluffs();
        for(int i=0;i<3;i++){
            T sled=I.at(start(i));
            flatten=true;
            boat(sled,i);
            flatten=false;
            boat(sled,i);
            trail(sled,i);
        }
        dust();
    }
    V start(int i){return switch(i){
        case 0->v(run,0,0);
        case 1->v(run+14-31*sm(.08,.87,t),0,8.44);
        default->v(run-33+44*t,0,16.2);
    };}
    @Override P proj(V a,double r,double g,double b,boolean mist){
        if(flatten)return super.proj(v(a.x-sun.x*a.y/sun.y,0,a.z-sun.z*a.y/sun.y),128,76,55,true);
        return super.proj(a,r,g,b,mist);
    }
    @Override int sky(double x,double y,double z,int px,int py){
        double q=fb(84*x+z*97+t*6,373*y)+.21*fb(x*213,877*y);
        if(y>=-.001){
            int c=blend(hdr(0x4f909c,1),hdr(0xfcc28f,1),sm(.32,.02,y));
            double a=sq(x+.46)+sq(y-.239);
            if(a<.021)c=blend(c,hdr(0xffeead,1),sm(.0165,.0161,a));
            return blend(c,hdr(PAPER,1),sm(.727,.79,q)*.81);
        }
        double d=-eye.y/y;
        if(d>511)return hdr(fog,1);
        double u=eye.x+x*d,v=eye.z+z*d;
        double grain=fb(u*.58,v*16)+.31*fb(u*3,v*41);
        int sand=mix(0xcc855d,PAPER,sm(.27,.87,grain));
        double tile=sat(.51+.51*noise(4*u,.61*v));
        sand=mix(sand,0xffe7b3,sm(.37,.991,tile)*.41);
        if(d>45)sand=mix(sand,0xe89964,sm(45,270,d));
        for(int i=0;i<3;i++){
            V p=start(i);
            if(u>=p.x-1.56)continue;
            double off=abs(p.z-v);
            double intensity=sm(92,4,p.x-u);
            double rail=sm(.138,.046,abs(off-2.37));
            sand=mix(sand,0xab5a34,intensity*(.55*rail+.17*sm(.16,.11,off)));
        }
        return hdr(sand,.997);
    }
    void bluffs(){
        for(int k=0;k<3;k++){
            int distance=290-79*k;
            T b=I.to(0,0,distance);
            final int n=k;
            landscape(b,-628,778,0,61,511,21,(x,z)->{
                double a=fb(x*.16+37*n,13*n+z*.12);
                return (2.4+11.83*a+sm(.55,.63,a)*25+3*noise(.19*x,.16*z))*sm(0,33,z);
            },(x,y,z,norm)->{
                int sunlit=norm.dot(sun)>.23?0xde7c4e:0x773938;
                return y<9?0xe39766:y>29&&norm.y>.45?0xfcc48c:sunlit;
            });
        }
        for(int i=-11;i<23;i++){
            int id=1387+i;
            T tr=I.to(26.1*i,-1.4,66.1+35*rnd(id)).ry(.73+.43*rnd(4+id));
            double h=25.9+8.71*rnd(id*31);
            curve(tr.rz(PI*.5),0,1.09,h,.53,IVORY,PAINT,9);
            V ground=tr.o.add(0,1.39,0);
            V far=ground.add(-sun.x*h/sun.y,.03,-sun.z*h/sun.y);
            int tone=0xc88f5f;
            quad(lit(ground.add(.58,0,.59),tone),lit(ground.add(-.58,0,-.59),tone),
                lit(far.add(-.26,0,-.29),tone),lit(far.add(.26,0,.29),tone));
            T top=tr.to(0,h,0);
            box(top,3.73,1.63,1.81,IVORY,PAINT);
            T spool=top.to(2.18,0,0);
            ball(spool,1.41,.9,.9,SEAL,PAINT,8,12);
            for(int j=0;j<3;j++){
                T blade=spool.rx(j*TAU/3+t*4.5+id);
                foil(blade,12.71,1.78,.51,.62,.083,.081,IVORY,PAINT,5);
                foil(blade.to(-.54,.07,10.71),1.89,.799,.51,.091,.014,.096,SEAL,PAINT,3);
            }
        }
        for(int j=-7;j<23;j++){
            double x=j*9.43;
            T flag=I.to(x,0,4.54);
            rod(flag.o,flag.p(0,1.7,0),.052,UMBER,METAL,6);
            face(flag,v(0,1.69,0),v(0,1.08,0),v(-1.7,1.51+.21*sin(t*37+j),.25),v(-.7,1.62,.21),j%2==0?SEAL:0x195467,SILK);
        }
    }
    void tire(T s,double radius,int color,int id){
        T q=s.ry(PI/2).rx(-run/radius+id);
        ring(q,radius*.837,radius*.163,0x231c20,RUBBER,43,10);
        cyl(q,.113,radius*.738,0x42302a,METAL,24);
        for(int j=0;j<11;j++){
            T a=q.rx(j*TAU/11);
            box(a.to(.082,radius*.41,0),.092,.56*radius,.083,color,PAINT);
        }
        ring(q.to(.085,0,0),radius*.686,.031,PAPER,PAINT,36,5);
        cyl(q,.37,radius*.24,BRASS,ENAMEL,21);
    }
    V sail(double u,double f,int id){
        double chord=.64+3.68*(1-u);
        double flutter=(.047*sin(46*t+u*9+f*11)+.068*sin(u*15-22*t))*f;
        return v(1.11-.69*u-chord*f,1.59+6.31*u+.16*f,.68*sin(PI*f)*sin(PI*.86*(u+.04))+.29*f+.12*u+flutter);
    }
    void boat(T g,int id){
        int c=id==0?SEAL:id==1?0x0a5a67:0xf19a1c;
        T s=g.to(0,.019*sin(t*44+id),0);
        ball(s.to(0,.92,0),3.46,.431,.581,UMBER,ENAMEL,24,19);
        ball(s.to(.71,1.031,0),3.044,.37,.62,c,ENAMEL,19,19);
        ball(s.to(-.31,1.32,0),.961,.43,.447,0x113d4b,GLASS,15,19);
        for(int sign:new int[]{-1,1}){
            strut(s,v(.83,.88,sign*.39),v(-1.73,.63,sign*2.37),.092,UMBER,PAINT);
            strut(s,v(-2.63,.88,sign*.31),v(-1.73,.63,sign*2.37),.082,UMBER,PAINT);
            wire(s,v(-2.5,1.16,sign*.19),v(-1.7,.63,sign*2.37),.048,BRASS);
            tire(g.to(-1.73,.652,sign*2.37),.652,c,id);
            box(s.to(-1.74,.641,sign*1.16),.26,.27,2.34,c,PAINT);
            T trim=s.to(-1.34,.86,.46*sign);
            for(int j=0;j<4;j++)box(trim.to(-.29*j,0,-.06*sign*j).rz(.37),.099,.41,.099,PAPER,METAL);
            for(int j=0;j<8;j++)box(s.to(1.17+j*.137,1.03,sign*(.614-.014*j)),.063,.191,.039,CHARCOAL,MATTE);
            wire(s,v(-2.21,1.04,sign*.457),v(2.21,1.04,sign*.46),.076,PAPER);
        }
        if(!flatten){
            for(int side:new int[]{-1,1}){
                V p=g.p(-1.73,.018,2.37*side);
                line(p.add(-.19,0,0),p.add(.19,0,0),.095,UMBER);
            }
        }
        tire(g.to(2.829,.546,0),.546,BRASS,id);
        T boom=s.to(1.11,1.53,0).rx(.052+.093*sin(8*t+id)).to(-1.11,-1.53,0);
        strut(boom,v(1.17,1.15,0),v(.41,8.14,.12),.084,UMBER,PAINT);
        strut(boom,v(1.21,1.59,0),v(-3.28,1.71,.32),.059,BRASS,METAL);
        for(int sign:new int[]{-1,1}){
            wire(boom,v(.48,7.74,.12),v(-.66,.76,sign*1.55),.024,UMBER);
            wire(boom,v(.58,6.24,.12),v(3.28,1.08,sign*.19),.018,UMBER);
        }
        P[] row=new P[25];
        for(int i=0;i<=36;i++){
            double u=i/36.;
            P last=null,old=null;
            for(int j=0;j<=24;j++){
                double f=j/24.;
                V a=sail(u,f,id),du=sail(u+.001,f,id).sub(a),df=sail(u,f+.001,id).sub(a);
                V n=boom.n(df.cross(du));
                int color=c;
                color=shade(color,.89+.115*(j%5==0?.24:1));
                P p=point(boom.p(a),n,color,SILK);
                if(i>0&&j>0)quad(old,row[j],p,last);
                old=row[j];last=row[j]=p;
            }
        }
        for(double[] stripe:new double[][]{{.007,.082},{.61,.704},{.761,.792},{.866,.897}}){
            for(int k=0;k<4;k++){
                double u=lerp(stripe[0],stripe[1],k/4.),b=lerp(stripe[0],stripe[1],(k+1)/4.);
                P old=null,last=null;
                for(int j=0;j<=24;j++){
                    V p=boom.p(sail(u,j/24.,id).add(0,0,-.013)),q=boom.p(sail(b,j/24.,id).add(0,0,-.013));
                    P a=lit(p,PAPER),d=lit(q,PAPER);
                    if(j>0)quad(old,last,d,a);
                    old=a;last=d;
                }
            }
        }
        // A separate, curved decal mesh keeps the emblem crisp across the belly of the sail.
        for(int ring=0;ring<3;ring++){
            int color=ring==1?UMBER:PAPER;
            double rr=ring==0?1:ring==1?.87:.61;
            P[] prev=new P[61];
            for(int band=0;band<=7;band++){
                P last=null,old=null;
                for(int k=0;k<=60;k++){
                    double r=rr*band/7.;
                    if(ring==2)r*=.71+.28*cos(TAU*k/60*(3+id));
                    double u=.389+.148*r*sin(k*TAU/60),v=.49+.302*r*cos(k*TAU/60);
                    V pos=boom.p(sail(u,v,id).add(0,0,-.021-.011*ring));
                    P a=lit(pos,color);
                    if(k>0&&band>0)quad(old,prev[k],a,last);
                    old=prev[k];prev[k]=last=a;
                }
            }
        }
        for(int i=0;i<=6;i++){
            V last=null;
            if(i==2||i==3)continue;
            for(int j=0;j<=17;j++){
                V a=boom.p(sail(i/6.,j/17.,id)).add(0,0,-.014);
                if(j>0)line(last,a,.027,UMBER);last=a;
            }
        }
        V a=v(.41,8.13,.12),b=v(.41,7.61,.12);
        for(int j=1;j<=13;j++){
            double f=j/13.;
            V u=v(.41-2.2*f,8.13+.13*sin(f*7+t*27)*f,.12+.34*f*sin(f*6.1-t*28));
            V l=u.add(0,-.52*(1-f),0);
            face(boom,a,b,l,u,c,SILK);a=u;b=l;
        }
    }
    void trail(T sled,int id){
        for(int j=0;j<166;j++){
            double u=fract(2.26*t+rnd(j*14+41)),x=-1.76-12*u;
            double z=(j%2==0?2.37:-2.37)+u*(2.91*rnd(41+j)-.74);
            double y=u*(.49+1.41*rnd(j+13));
            double r=.033+u*.86;
            if(j%3==0)puff(sled.p(x,y,z),r*1.47,r,0xeabb83,.66*(1-u),j);
            else sprite(sled.p(x,y,z),r*.27,r*.066,0xffe6bd,1-u,0,j);
        }
    }
    void dust(){
        for(int i=0;i<69;i++)puff(v(317*rnd(41+i)-83-21*t,2.31*rnd(47+i),28+61*rnd(i+78)),11,2.1,0xffdda8,.29,i);
    }
    @Override void post(){
        // Ink contour at discontinuities in inverse depth, then coarse print-like colour bands.
        for(int y=1;y<H-1;y++)for(int x=1;x<W-1;x++){
            int i=x+y*W,c=col[i];
            float d=depth[i];
            if(d<.013)continue;
            float near=min(min(depth[i-1],depth[i+1]),min(depth[i-W],depth[i+W]));
            if(d-near>.062*d)col[i]=blend(c,hdr(0x271421,1),.81);
        }
        super.post();
        for(int y=0;y<h;y++)for(int x=0;x<w;x++){
            int i=(y*w+x)*3;
            double texture=.69+.24*rnd(y*1271+x)+.17*sin(.51*x+.23*y)*cos(.29*x-.42*y);
            for(int k=0;k<3;k++){
                int c=rgb[i+k]&255;
                int band=(int)((c+9*texture)/18)*18;
                rgb[i+k]=(byte)min(255,(int)(lerp(c,band,.52)+2));
            }
        }
    }
}
