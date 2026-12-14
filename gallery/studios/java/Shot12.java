import static java.lang.Math.*;

/** An ivory courier over the arcades. One period includes four complete strokes. */
final class Shot12 extends Weather {
    static final int JADE=0x075366,AZURE=0x288c93,GILT=0xd69b44,BONE=0xfff2cc,SCARLET=0xba2933,STONE=0xb39973,SLATE=0x384450;
    double a,beat;
    @Override boolean loop(){return true;}
    @Override void scene(){
        a=TAU*t;beat=a*4+.41+.22*sin(a);
        double angle=.26+.77*sin(a-.22),d=16.42-.73*cos(a)+3.39*sm(.0,-.4,sin(a-.31));
        V center=v(.031,.14-.32*sin(beat-.53)+1.04*sin(a+.5),0);
        V camera=center.add(d*sin(angle),2.62*cos(a+.91)+.163,-d*cos(angle));
        view(camera,center.add(.66+1.08*sin(a+.7),.49+1.47*sin(beat-.468),0),57.7,.062*cos(a-.32),v(-.42,.388,.77));
        palette(0x4c938e,0xffdc98,0xffe5b2,0xf2ebd5,0x7eb0ab,0xe6bf88,101);
        key=.96;fill=.63;bounce=.42;contrast=1.116;chroma=1.088;bloom=.247;vignette=.561;hazeStart=14;
        sunCore=.034;sunGlare=.346;
        backdrop();
        cloister();
        T bird=I.at(center).rz(.047*sin(beat-.98)+.061*cos(a)).rx(.173*sin(a+.21));
        casts(center,8.2,()->courier(bird));
        dust();
        sunLens(.461);
    }
    @Override int sky(double x,double y,double z,int px,int py){
        int c=skyBase(y,x*sun.x+y*sun.y+z*sun.z);
        double q=fb(228*x+92*z+8*cos(a),184*y-42*x+9*sin(a));
        double w=fb(947*x+94*q,738*y+64*z);
        c=blend(c,hdr(0xffffd8,1.03),sm(.52,.89,q+.37*w)*sm(.004,.478,y));
        double hills=fb(318*x+182*z,77*x-19*z)-.5;
        if(y<.143*hills){
            double k=sm(.12,-.32,y-.143*hills);
            c=blend(c,hdr(mix(0x889a92,0x3b6368,k),1),.34+.27*sm(.04,-.33,y));
        }
        if(y<-.041)c=blend(c,hdr(0xffe2ac,1),sm(-.041,-.31,y)*sm(.23,.8,q+.38*w));
        return c;
    }
    void cloister(){
        for(int j=-11;j<=15;j++){
            double x=(j-4*t)*16+2.7;
            if(abs(x)>127)continue;
            T pier=I.to(x,0,17);
            boolean tall=(j&1)==0;
            column(pier,tall);
            arch(pier.to(8,1.81,0),7.41);
            arch(pier.to(8,-13.92,0),7.41);
            for(int k=0;k<3;k++){
                T brace=pier.to(0,-6.99-.54*k,-1.79);
                box(brace,3.45-.68*k,.49,.54,0xa68962);
            }
            if((j&1)==0){
                silk(pier.to(1.641,6.12,-1.331),j&3);
                lantern(pier.to(-1.618,3.26,-1.82),j&3);
            }
            T distant=pier.to(8,1.69,31.7);
            column(distant,false);
            arch(distant.to(8,1.81,0),7.41);
            box(pier.to(8,-6.37,0),16,1.06,3.83,SLATE);
            box(pier.to(8,-5.68,0),16,.26,4.26,STONE);
            for(int m=0;m<14;m++){
                T bal=pier.to(1+1.062*m,-4.98,-1.39);
                box(bal,.3,1.27,.31,0xc9b18b);
            }
            box(pier.to(8,-4.32,-1.39),16,.26,.39,0x75664f);
            if((j&3)==1||tall){
                T tower=pier.to(4.27,-11.5,52);
                box(tower.to(0,-53,0),7.33,146,7.33,STONE,MATTE);
                T spire=tower.to(0,20,0).rz(.5*PI);
                lathe(spire,JADE,PAINT,8,-1,6,0,4.27,1,4.34,1.57,2.91,2.86,2.1,8,.18);
                ring(spire.to(1.032,0,0),4,.17,GILT,METAL,20,6);
                bulb(spire.to(8,0,0),.35,GOLD,.37);
            }
        }
    }
    void column(T g,boolean detailed){
        T pole=g.rz(.5*PI);
        lathe(pole,STONE,PAINT,16,-153,1.75,-7,1.13,-5.45,1.21,-4.36,.829,1.28,.79,1.87,1.22,2.37,1.21,3.12,.72,9.12,.62,10.31,.22,10.72,.031);
        lathe(pole,GILT,METAL,9,8.31,.72,8.71,.81,9.24,.43,10.07,.084);
        bead(pole.to(10.42,0,0),.274,GILT,METAL);
        for(double y:new double[]{-5.4,-4.3,1.17,1.93,2.27,8.41}){
            cyl(pole.to(y,0,0),.192,y>1.65||y<-5?1.34:1.04,y==1.17||y==-4.3?GILT:SLATE,METAL,16);
        }
        box(g.to(0,2.463,0),2.84,.38,2.84,0x8d6f48);
        if(detailed)for(int i=0;i<12;i++){
            T flute=g.ry(i*TAU/12).to(.773,-1.55,0).rz(PI/2);
            cyl(flute,5.374,.103,0x665846,MATTE,6);
        }
    }
    void arch(T g,double r){
        int n=24;
        for(int i=0;i<n;i++){
            double u=(i+.5)*PI/n-PI/2;
            T cut=g.rz(u).to(0,r,0);
            boolean cap=i==n/2||i==n/2-1;
            box(cut,1.04,1.21,2.31,i%3==0?0xa98254:STONE);
            box(cut.to(0,-.419,-1.19),.941,.157,.194,GILT,METAL);
            if(cap)box(cut.to(0,-.452,-1.068),.92,1.68,.64,SLATE);
            if(g.o.z<27&&g.o.y>0){
                T relief=cut.to(0,-.724,-.979);
                if(i%2==0){
                    box(relief,.347,.294,.402,SLATE);
                    box(relief.to(0,-.296,0).rz(PI*.25),.211,.211,.251,GILT,METAL);
                }
                if(cap)box(relief.to(0,.491,-.463).rz(PI*.25),.427,.427,.194,GILT,METAL);
            }
        }
    }
    void silk(T g,int id){
        strut(g,v(-2.52,0,0),v(1.12,0,0),.077,GILT,METAL);
        for(int j=0;j<27;j++){
            double f=j/27.,a0=f*12-2*a+id;
            for(int k=0;k<7;k++){
                P[] tile=new P[4];
                for(int m=0;m<4;m++){
                    int dx=(m==1||m==2)?1:0,dy=m>1?1:0;
                    double u=(k+dx)/7.,v=(j+dy)/27.,ang=v*12-2*a+id;
                    V p=g.p(1.97*(u-.5)+v*(1.61+.67*sin(ang)),-(7.98+1.26*sin(u*PI))*v,v*(1.1*sin(ang)+.28*sin(u*11+ang)));
                    int color=(k==0||k==6||j==20||j==22)?GOLD:SCARLET;
                    tile[m]=point(p,g.n(.531*sin(u*11+ang),.58*cos(ang),-1),color,SILK);
                }
                quad(tile[0],tile[1],tile[2],tile[3]);
            }
        }
    }
    void lantern(T g,int id){
        strut(g,v(1.45,0,.75),O,.096,SLATE,METAL);
        T hang=g.rz(.04*cos(2*a+id)).rz(-.5*PI);
        cyl(hang.to(1.21,0,0),2.42,.036,SLATE,METAL,7);
        lathe(hang,GILT,METAL,8,2.32,.08,2.77,.474,3.4,.41,3.91,.06);
        cyl(hang.to(3.09,0,0),.511,.458,AMBER,EMIT,8);
        flash(hang.p(3.06,0,-.43),2.34,GOLD,.71);
    }
    void courier(T body){
        ball(body,1.671,.671,.684,JADE,ENAMEL,19,26);
        ball(body.to(.366,-.173,0).rz(.112),1.26,.613,.638,BONE,ENAMEL);
        for(int j=0;j<4;j++){
            T collar=body.to(.571+.131*j,-.078,0).rz(.174);
            ring(collar,.695-.023*j,.021,GILT,METAL,30,6);
        }
        for(int j=0;j<9;j++){
            double f=j/8.,x=-1.422+1.823*f;
            double r=.73*sqrt(max(0,1-sq(x/1.767)));
            lathe(body.to(x,.042,0),j%3==0?GILT:JADE,METAL,20,-.037,r-.032,0,r,.046,r,.094,r-.035);
        }
        for(int sign:new int[]{-1,1}){
            V leg=body.p(-.505,-.361,.367*sign);
            V joint=body.p(-1.821,-.608+.077*cos(beat),.312*sign);
            V foot=body.p(-3.1,-.613+.136*sin(beat-1),.299*sign);
            rod(leg,joint,.092,JADE,METAL,10);
            rod(joint,foot,.053,GILT,METAL,9);
            bead(I.at(joint),.119,GOLD,METAL);
            for(int j=-1;j<=1;j++)rod(foot,foot.add(-.411,-.044,.104*j),.023,0x613a25,METAL,6);
            wing(body,sign);
        }
        for(int k=-5;k<=5;k++){
            double s=k/5.;
            V root=body.p(-.91,.034,.27*s);
            V tip=body.p(-4.16+1.41*abs(s),-.19+.381*cos(beat-1.16)+.437*s*s,1.338*s);
            pin(root,tip,body.j,.29,.12,k%2==0?JADE:BONE,k+5);
        }
        T neck=body.to(1.04,.121,0).rz(.072*sin(beat));
        V prev=neck.o;
        for(int i=1;i<=16;i++){
            double f=i/16.,w=.295-.134*sin(PI*f)+.05*(1-f);
            V p=neck.p(1.9*f+.182*sin(f*TAU),.922*ease(f)+.108*sin(beat-.68)*f,
                .167*sin(a*2)*f);
            T scale=along(prev,p);
            double length=p.sub(prev).len();
            lathe(scale,i%4==0?JADE:BONE,ENAMEL,13,-.054,w+.019,length*.53,w+.022,length+.04,w);
            cyl(scale.to(.012,0,0),.03,w+.035,GILT,METAL,16);
            prev=p;
        }
        T head=body.at(prev).ry(.204*sin(a*2)-.151).rz(-.036+.058*cos(beat-.131));
        ball(head,.58,.387,.392,BONE,ENAMEL,16,22);
        ball(head.to(-.061,.273,0),.481,.18,.278,SCARLET,ENAMEL);
        lathe(head.to(.321,-.028,0).rz(-.084),GILT,METAL,11,0,.223,.353,.197,1.363,.015);
        for(int sign:new int[]{-1,1}){
            T eye=head.to(.182,.092,.351*sign).ry(-.5*PI*sign);
            cyl(eye,.102,.151,JADE,ENAMEL,18);
            ring(eye.to(.061,0,0),.139,.029,GILT,METAL,21,6);
            bead(eye.to(.061,0,0),.101,0x101a27,GLASS);
            bulb(eye.to(.133,.045,.022),.027,AQUA,.51);
            for(int j=0;j<4;j++){
                V base=head.p(-.084,.24-.051*j,.242*sign);
                V tip=head.p(-1.07+.149*j,.37-.17*j+.13*sin(beat-.432*j),(.136*j+.263)*sign);
                pin(base,tip,head.k.mul(sign),.078,.069,j==0?SCARLET:JADE,j);
            }
        }
    }
    void wing(T body,int sign){
        double lift=.119+.529*sin(beat),curl=.423*sin(beat-1.297);
        T shoulder=body.to(.36,.234,.417*sign).rx(-sign*lift).ry(.081*sign);
        T wrist=shoulder.to(.166,0,sign*2.797).rx(-sign*curl).ry(-sign*(.286-.181*cos(beat)));
        V joint=shoulder.o;
        V mid=shoulder.p(-.294,.081,1.4*sign);
        V tip=wrist.p(.033,.05,1.989*sign);
        for(V p:new V[]{joint,mid,wrist.o,tip}){
            bead(I.at(p),p==joint?.248:.168,GILT,METAL);
        }
        rod(joint,mid,.124,JADE,METAL,12);
        rod(mid,wrist.o,.101,GILT,METAL,12);
        rod(wrist.o,tip,.082,JADE,METAL,12);
        rod(shoulder.p(-.414,-.066,.49*sign),shoulder.p(-.672,-.071,2.17*sign),.044,GILT,METAL,8);
        for(int i=0;i<7;i++){
            V elbow=wrist.o.lerp(tip,.145*i);
            T sleeve=along(wrist.o,tip).at(elbow);
            cyl(sleeve,.056,.107,GILT,METAL,11);
        }
        T hub=wrist.ry(.5*PI);
        cyl(hub,.41,.202,GILT,METAL,16);
        cyl(hub,.442,.149,JADE,ENAMEL,16);
        for(int j=0;j<13;j++){
            double f=j/12.;
            V start=shoulder.p(-.394*sin(f*PI)+.134*f,0,sign*2.86*f);
            V end=shoulder.p(-2.111+.051*sin(f*5),-.19+.47*cos(beat-.781)-.071*f,sign*(.31+3.17*f));
            pin(start,end,shoulder.j,.258,.141,j%4==0?0xedd8a3:BONE,j);
            V end2=start.lerp(end,.611).ma(shoulder.j,.104);
            pin(start.ma(shoulder.j,.083),end2,shoulder.j,.201,.158,j%3==0?AZURE:JADE,j);
        }
        for(int j=0;j<13;j++){
            double f=j/12.,s=1.986*f;
            V start=wrist.p(.041,0,sign*s);
            V end=wrist.p(-2.057+1.574*f,.27*cos(beat-1.18)-.18*f+.427*sin(beat-2.072)*f,sign*(.449+3.28*f));
            pin(start,end,wrist.j,.254,.182,j%3==0?JADE:AZURE,j);
            pin(start.ma(wrist.j,.064),start.lerp(end,.621).ma(wrist.j,.033),wrist.j,.183,.131,BONE,j);
        }
    }
    void pin(V base,V tip,V top,double half,double camber,int c,int id){
        V axis=tip.sub(base).unit(),side=top.cross(axis).unit(),normal=axis.cross(side);
        double sign=normal.dot(eye.sub(base))<0?-1:1;
        int n=13;
        P[] last=new P[5];
        V quill=base;
        for(int j=0;j<=n;j++){
            double f=j/(double)n,r=half*pow(max(0,sin(PI*f)),.47)*(1-.18*f);
            V p=base.lerp(tip,f).ma(normal,camber*sin(PI*f)).ma(side,.091*sin(PI*f));
            P prev=null,old=null;
            for(int k=0;k<5;k++){
                double u=k*.5-1;
                V q=p.ma(side,r*u).ma(normal,-u*u*r*.36);
                V nn=normal.ma(side,.72*u).ma(axis,-camber*cos(PI*f)).unit().mul(sign);
                int tint=j==10&&id%2==0?GILT:shade(c,.87+.13*(1-u*u));
                if(j==12)tint=mix(tint,GOLD,.37);
                P pt=point(q,nn,tint,SILK);
                if(j>0&&k>0)quad(old,last[k],pt,prev);
                old=last[k];last[k]=prev=pt;
            }
            V ridge=p.ma(normal,.014*sign);
            if(j>0)line(quill,ridge,.016*(1.41-f),GILT,.854);
            quill=ridge;
        }
    }
    void dust(){
        // Amber light through the spaces between the arches.
        for(int j=-4;j<=7;j++){
            double x=(j-4*t)*16+14;
            for(int i=0;i<3;i++){
                double d=x-1.71*i;
                V top=v(d-7.8,29,10),bottom=v(d+19.6,-38,10);
                additive=true;
                for(int k=0;k<3;k++){
                    opacity=(.024-.005*i)*(1-.25*k);
                    line(top,bottom,(4.41-1.04*i)*(1-.34*k),0xffdd8c);
                }
                additive=false;opacity=1;
            }
        }
        for(int i=0;i<1051;i++){
            double p=fract(rnd(i+973)+t);
            V pos=v(32-64*p,(rnd(i+31)-.5)*18+.94*sin(a+i),29*rnd(i+102)-11);
            double scale=.009+.026*rnd(i+611);
            sprite(pos,scale,scale,0xffdb82,1.51*sin(PI*p),2,i);
            if(i%4==0)sprite(pos,.271,.271,0xffc655,.378,3,i);
        }
    }
}
