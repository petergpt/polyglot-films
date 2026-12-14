import static java.lang.Math.*;

/** A sky junk changes tack off a cliffside port. */
final class Shot14 extends Weather {
    static final int FLAME=0xc1341f,COQUELICOT=0xe34426,LINEN=0xffdda8,WOOD=0x6d3328,BLACK=0x281f31,
        VERDE=0x145157,LEAF=0x7aa24b,FLUX=0x66ecfa,LIME=0xd0bf69,WALL=0xffedc0;
    double a;
    @Override void scene(){
        a=TAU*t;coarseCloud=true;
        double x=-29+59*t,y=1.31*sin(a+.2)-1.24*sm(.42,1,t);
        V o=v(x,y,1.62*sin(a*.8));
        double yaw=.64-1.34*ease(t);
        double dist=35.91+2.21*cos(a+.247);
        V camera=o.add(dist*sin(yaw),-1.75+13.7*sm(0,.854,t),-dist*cos(yaw));
        V target=o.add(3.27*cos(a+.64),4.86+.72*sin(a),1.21);
        view(camera,target,61.1,.073*cos(a-.83),v(-.536,.468,-.712));
        palette(0x28789d,0xefad89,0xffd7ac,0xd6f0fd,0x9a728f,0xe9b89b,218);
        fill=.619;key=.89;bounce=.468;contrast=1.083;bloom=.293;hazeStart=21;chroma=1.103;vignette=.557;
        backdrop();
        for(int j=0;j<12;j++){
            double xx=171*rnd(401+j)-89,z=88+78*rnd(107+j);
            island(I.to(xx,-24+51*rnd(81+j),z).scale(.38+.64*rnd(j+388)),j,false);
        }
        island(I.to(-72,5,36).scale(.79),17,true);
        island(I.to(61,-1,47).scale(.904),13,true);
        island(I.to(-4,-1.83,39.41),1,true);
        island(I.to(36,-11.31,27).scale(.364),46,false);
        island(I.to(-37,-9.78,29).scale(.31),82,false);
        T quay=I.to(73.12,-3.92,-7.8);
        island(quay,48,true);
        mooring(quay);
        for(int i=0;i<4;i++){
            double px=-62+i*36-32*t;
            T small=I.to(px,11+3.31*sin(a+i),30+rnd(513+i)*34).ry(PI-.181*i).scale(.244+.18*rnd(147+i));
            junk(small,false,i);
        }
        T boat=I.at(o).ry(.297*sin(a-1.78)).rz(.055*cos(3*a)).rx(.118*sin(a+.811));
        casts(o.add(0,4.38,0),14.5,()->junk(boat,true,0));
        bubbles(boat);
        birds();
    }
    @Override int sky(double x,double y,double z,int px,int py){
        int c=skyBase(y,x*sun.x+y*sun.y+z*sun.z);
        double u=288*x+173*z+7*t,v=311*y;
        double cloud=fb(u,v)+.289*fb(u*3.14,v*3.74);
        double edge=fb(u-4,v+8);
        int col=mix(0xd88d8d,0xfff9cb,sat(.721+1.16*(cloud-edge-.14)));
        c=blend(c,hdr(col,1.017),sm(.51,.871,cloud)*sm(-.052,.14,y));
        if(y<-.031){
            double d=-56/y;
            u=(eye.x+x*d-6*t)*1.61;v=(eye.z+z*d)*1.59;
            double f=fb(u,v)+.21*fb(u*3.31,v*3.29);
            double s=fb(u+7,v+4);
            int low=mix(0x47718d,0xe0a2a2,sm(.271,.724,f));
            low=mix(low,0xf6d298,sm(.481,1,f+.46*(f-s)));
            c=blend(c,hdr(low,1),sm(-.031,-.47,y));
        }
        return c;
    }
    V cliff(double theta,double f,int seed){
        double bulge=1+.131*sin(theta*5+seed)+.067*sin(theta*11)+.051*sin(theta*23+seed);
        double r=(1-.21*sm(.05,.42,f)-.78*pow(f,1.27))*(17.561+1.74*(fb(cos(theta)*58+seed,sin(theta)*58+f*26)-.5));
        return v(r*cos(theta)*bulge,-pow(f,1.11)*(25+3.71*sin(theta*5+seed)),r*sin(theta)*bulge);
    }
    void island(T g,int seed,boolean big){
        if(raw(g.o,0).z< -26)return;
        int n=big?87:38,m=big?22:9;
        P[] last=new P[n+1];
        
        for(int j=0;j<=m;j++){
            double f=j/(double)m;
            P prev=null,old=null;
            for(int i=0;i<=n;i++){
                double angle=i*TAU/n;
                V p=cliff(angle,f,seed);
                double mark=.38*rnd(seed+i*7)+.76*fb(i*2,j*7);
                int c=mix(0x472e42,0xab5c43,mark);
                if(j==0)c=mix(0x326452,LEAF,rnd(i+166));
                if(j==1&&i%3==1)c=0x314d39;
                V normal=g.n(cos(angle+.25*sin(17*angle)),-.41*f+mark*.41,sin(angle+.218*sin(13*angle)));
                P q=point(g.p(p),normal,c,MATTE);
                if(i>0&&j>0)quad(old,last[i],q,prev);
                if(i>0&&j==0)tri(point(g.o,Y,LEAF,MATTE),prev,q);
                old=last[i];last[i]=prev=q;
            }
        }
        for(int i=0;i<(big?31:10);i++){
            double angle=i*TAU/(big?31:10.);
            V p=cliff(angle,.037,seed);
            T tooth=g.to(p.mul(.89,1,.89)).rz(-.5*PI);
            double len=4+11*rnd(i+seed*32);
            lathe(tooth,0x5d4551,MATTE,6,-.49,1.44,1,1.57,len*.34,1.26,len,.09);
            if(i%3==0){
                V a=g.p(p);
                cable(a,a.add(1.64,-len*.84,.083),v(-1.78,-.57,0),.162*g.i.len(),0x536044,9);
            }
        }
        if(big){
            falls(g,seed);
            settlement(g,seed);
        }else{
            T post=g.to(0,.016,0);
            house(post,2.36,3,VERDE,seed,0);
            for(int i=0;i<7;i++)tree(g.to(23*rnd(i*183+seed)-11,0,9*rnd(i*17+seed)-2),seed*41+i,.921);
        }
    }
    void falls(T g,int seed){
        for(int j=0;j<32;j++){
            double u=(j-15.5)/15.5;
            double x=2.51*u,d=.231*rnd(j+seed),z=-16.32+d;
            V prev=g.p(x,.28,z+1.12);
            for(int k=1;k<=31;k++){
                double f=k/31.,drop=f*f*41.19;
                V p=g.p(x*(1+.42*f)+f*.43*sin(k*.31+j*.371),.28-drop,z-f*9.4+1.13);
                int c=mix(0x239da7,0xd6ffff,.47+.412*sin(TAU*(f*3-4*t+d)+j*.58));
                opacity=.917*sm(1,.38,f);
                line(prev,p,(.21+.24*f)*g.i.len(),c,.823+.25*d);
                prev=p;
            }
        }
        opacity=1;
        for(int j=0;j<173;j++){
            double f=fract(rnd(j+61)+1.5*t);
            V p=g.p(8*(rnd(j+411)-.5)*(1+f),.072-41.*f*f,-15.94-10.46*f);
            double r=(.024+.191*f)*g.i.len();
            sprite(p,r,.79*r,0xe6fffb,.83*sin(PI*f),2,j);
            if(j%6==0)puff(p,(2+f*4)*g.i.len(),(3+f*6)*g.i.len(),0xa3e7e9,.133*sin(PI*f),j);
        }
    }
    void settlement(T g,int seed){
        cyl(g.to(0,.4,0).rz(PI/2),1.14,11.51,0xbb8a61,MATTE,22);
        for(int j=0;j<13;j++){
            T block=g.ry(j*TAU/13).to(9.18,.934,0);
            int levels=1+(int)(3*rnd(j*13+seed));
            house(block,1.55,levels,j%3==0?FLAME:VERDE,j+seed,.187);
        }
        house(g.to(-2.3,1.11,1.81),3.281,4,VERDE,seed,.127);
        house(g.to(3.41,1.04,4.39),2.4,3,COQUELICOT,seed+17,.146);
        for(int j=0;j<49;j++){
            double ang=j*TAU/49,r=11.5+4.21*rnd(j+411+seed);
            V p=v(r*cos(ang),.17,r*sin(ang));
            if(p.z<0&&abs(p.x)<2.79)continue;
            tree(g.to(p),j+seed,1.06+.74*rnd(j+seed*91));
        }
        T bridge=g.to(0,1.23,-13);
        for(int j=0;j<18;j++){
            double x=j*.47-4.111;
            T plank=bridge.to(x,1.178*(1-sq(x/4.21)),0);
            box(plank,.52,.26,1.14,WOOD);
            if(j%2==0)box(plank.to(0,.46,-.517),.081,1.15,.084,FLAME);
            box(plank.to(0,.981,-.517),.542,.121,.13,FLAME);
        }
    }
    void tree(T base,int id,double scale){
        T g=base.scale(scale);
        double h=1.12+1.58*rnd(id+201);
        strut(g,O,v(.13,h,0),.131,WOOD,MATTE);
        for(int j=0;j<4;j++){
            T b=g.to(0,h,0).ry(TAU*j/4).to(.601,j*.141,0);
            int c=mix(0x17594c,0x91a94c,rnd(91+id*31+j));
            if(id%11==0)c=mix(0xb43936,0xfa8d41,rnd(j+419));
            ball(b,.921,.62,.851,c,MATTE,4,7);
        }
    }
    void house(T g,double scale,int levels,int roof,int seed,double shrink){
        for(int k=0;k<levels;k++){
            double s=scale*(1-shrink*k);
            T block=g.to(0,k*1.246*scale,0).scale(s);
            box(block.to(0,.71,0),1.81,1.51,1.94,WALL);
            box(block.to(0,.776,0),1.93,.621,2.019,WOOD);
            for(int side:new int[]{-1,1})for(int m=-1;m<=1;m++){
                T p=block.to(.537*m,.747,side*1.03);
                box(p,.389,.374,.074,(m+seed+k)%3==0?AMBER:0xfda344,EMIT);
                box(p.to(0,0,side*.046),.054,.41,.041,BLACK);
            }
            for(int side=0;side<4;side++){
                T edge=block.to(0,1.287,0).ry(side*PI/2);
                for(int j=0;j<7;j++){
                    double u=j/3.5-1,v=(j+1)/3.5-1;
                    V a=v(1.33*u,.19*u*u,1.33),b=v(1.33*v,.19*v*v,1.33);
                    face(edge,a,b,v(.37*v,.65,.37),v(.37*u,.65,.37),roof,PAINT);
                    strut(edge,a,b,.047,GILT,METAL);
                }
            }
            if(k==levels-1){
                lathe(block.to(0,1.821,0).rz(PI/2),roof,PAINT,8,0,.624,1.071,.132,1.761,.026);
                bead(block.to(0,3.487,0),.091,GILT,METAL);
            }
        }
    }
    static final int GILT=0xc68342;
    V shell(double f,double q,int side){
        double x=8.319*f;
        double depth=pow(max(0,1-sq(f)),.561);
        double y=-2.42*depth+q*(2.42*depth+1.47*pow(abs(f),3));
        double width=.064+2.258*depth*sqrt(q)*(.938+.161*q);
        return v(x,y,width*side);
    }
    void junk(T g,boolean hero,int id){
        for(int side:new int[]{-1,1}){
            int n=hero?36:16;
            P[] last=new P[n+1];
            for(int j=0;j<=10;j++){
                double q=j/10.;
                P prev=null,old=null;
                for(int k=0;k<=n;k++){
                    double f=2.*k/n-1;
                    V p=shell(f,q,side);
                    int c=j==2||j==8?GILT:j>7?VERDE:WOOD;
                    P w=point(g.p(p),g.n(f,-.95*(1-q),side),c,PAINT);
                    if(j>0&&k>0)quad(old,last[k],w,prev);
                    if(k>0&&(j%2==0||j>7)){
                        V a=shell(2.*(k-1)/n-1,q,side);
                        if(j==10){
                            face(g,a,p,v(p.x,p.y,0),v(a.x,a.y,0),0xa46741,PAINT);
                            strut(g,a,p,.084,GOLD,METAL);
                        }else wire(g,a,p,.03,j==8?GOLD:BLACK);
                    }
                    old=last[k];last[k]=prev=w;
                }
            }
            for(int k=0;k<14;k++){
                double f=-.81+k*.123;
                T pane=g.to(shell(f,.667,side)).ry(.283*f*side).rx(-.51*side);
                if(hero){
                    T lamp=pane.ry(-PI*.5*side);
                    cyl(lamp,.18,.213,BLACK,METAL,12);
                    cyl(lamp.to(.111,0,0),.073,.161,AMBER,EMIT,12);
                    ring(lamp.to(.141,0,0),.179,.034,GILT,METAL,13,6);
                }
                T pole=g.to(shell(f,1,side));
                box(pole.to(0,.31,0),.068,.651,.068,WOOD);
                if(k<13)wire(g,shell(f,1,side).add(0,.561,0),shell(f+.123,1,side).add(0,.561,0),.059,GILT);
            }
            if(hero){
                for(int j=0;j<17;j++){
                    double f=-.831+.104*j;
                    for(int k=0;k<3;k++){
                        V p=shell(f,.291+.276*k,side);
                        V q=shell(f+.104,.291+.276*k,side);
                        wire(g,p.add(0,0,.029*side),q.add(0,0,.029*side),k==2?.053:.031,k==2?GOLD:BLACK);
                    }
                }
                for(int j=0;j<6;j++){
                    double f=j*.178-.437;
                    V pivot=shell(f,.548,side);
                    T oar=g.to(pivot).rx(-side*(.186+.496*sin(3*a-j*.461))).ry(-side*(.42+.212*cos(3*a-j*.461)));
                    T arm=oar.ry(-side*PI/2);
                    cyl(arm.to(1.271,0,0),2.542,.084,GILT,METAL,10);
                    T fin=arm.to(3.031,0,0).rx(-.212+.591*cos(3*a-.461*j));
                    ball(fin,1.271,.107,.354,VERDE,ENAMEL,8,13);
                    wire(fin,v(-1,.09,0),v(1,.09,0),.053,GOLD);
                    bead(oar,.234,GOLD,METAL);
                }
                strut(g,v(-6.413,.839,side*1.471),v(-6.682,2.94,side*1.829),.078,WOOD,METAL);
                T lamp=g.to(-6.682,2.816,side*1.829);
                ball(lamp,.346,.549,.343,AMBER,EMIT);
                flash(lamp.p(0,0,-.354),1.66,AMBER,.924);
            }
        }
        T deckhouse=g.to(-5.211,.389,0).scale(1.281);
        house(deckhouse,1,1,VERDE,3,0);
        sail(g.to(.94,.029,0).scale(1.01),hero,1,id);
        sail(g.to(-3.77,.412,0).rz(.119).scale(.71),hero,0,id);
        sail(g.to(5.64,.653,0).rz(-.108).scale(.577),hero,2,id);
        strut(g,v(5.751,.413,0),v(10.16,2.61,0),.132,WOOD,METAL);
        cable(g.p(10.16,2.61,0),g.p(.94,12.94,0),v(0,-.51,0),.044*g.i.len(),0x402934,14);
        if(hero){
            for(int j=0;j<6;j++){
                double phase=a*3-j*.461;
                double f=j*.178-.437,lean=.18*sin(phase);
                V pivot=shell(f,.548,-1);
                T man=g.to(pivot.x-.127,.162,-1.451).rz(-.127*sin(phase));
                T hinge=g.to(pivot.x,.17,-2.187);
                V bar=hinge.p(.124+.281*sin(phase),.441+.122*cos(phase),.146+.109*sin(phase));
                rod(g.p(pivot),hinge.o,.038,BRASS,METAL,7);
                rod(hinge.o,bar,.042,WOOD,METAL,7);
                rod(bar.add(-.281,0,0),bar.add(.281,0,0),.043,BRASS,METAL,7);
                for(int side:new int[]{-1,1}){
                    V hip=v(.084*side,.14,0),foot=v(.139*side,-.19,0);
                    strut(man,hip,foot,.067,BLACK,MATTE);
                    V upper=man.p(.157*side,.536,0),hand=bar.add(.159*side,0,0);
                    V elbow=upper.lerp(hand,.5).add(.061*side,-.074,0);
                    rod(upper,elbow,.078,j%3==0?JADE:FLAME,PAINT,7);
                    rod(elbow,hand,.061,j%3==0?JADE:FLAME,PAINT,7);
                    bead(I.at(hand),.071,0xd49965,MATTE);
                }
                lathe(man.rz(.5*PI),j%3==0?JADE:FLAME,PAINT,9,-.13,.207,.33,.167,.51,.217,.684,.088);
                cyl(man.to(0,.347,0).rz(PI/2),.076,.181,0x402124,PAINT,9);
                T head=man.to(0,.826,0).ry(-.281-.21*cos(phase));
                ball(head,.146,.177,.149,0xeaa673,MATTE,7,11);
                for(int sign:new int[]{-1,1}){
                    bead(head.to(.057*sign,.033,-.126),.017,0x2a1823,MATTE);
                    bead(head.to(.134*sign,0,0),.033,0xbf744c,MATTE);
                }
                ball(head.to(0,.06,.061),.151,.143,.124,BLACK,MATTE,6,9);
                lathe(head.to(0,.131,0).rz(.5*PI),GOLD,PAINT,10,0,.301,.163,.041);
            }
        }
    }
    static final int JADE=0x0b6263;
    V cloth(double u,double f,int id){
        double w=5.77*(.612+.471*sin(.25+2.19*f));
        double x=(.5-u)*w-.437*sin(f*PI)+.129*sin(PI*8*f);
        double y=2.17+f*(10.31-1.297*u)-.548*u;
        double billow=1.156*sin(PI*u)+.448*f*sin(TAU*f+2*a+id)+.154*sin(8*PI*f);
        return v(x,y,billow);
    }
    void sail(T root,boolean hero,int id,int boat){
        strut(root,O,v(0,13.71,0),.128,WOOD,METAL);
        bead(root.to(0,13.67,0),.212,GILT,METAL);
        for(int side:new int[]{-1,1})
            cable(root.p(0,12.7,0),root.p(-1.131,.241,side*2.41),v(-.3,-.391,0),.039*root.i.len(),BLACK,13);
        T g=root.ry(.261+.41*sin(a+.27*id));
        int n=hero?31:7,m=hero?48:16;
        P[] last=new P[n+1];
        for(int j=0;j<=m;j++){
            P prev=null,old=null;
            double f=j/(double)m;
            for(int k=0;k<=n;k++){
                double u=k/(double)n;
                V p=cloth(u,f,id);
                V tx=cloth(u+.003,f,id).sub(p),ty=cloth(u,f+.003,id).sub(p);
                V norm=g.n(tx.cross(ty));
                int c=(boat%2==0)?mix(COQUELICOT,FLAME,.72*u):LINEN;
                if(k==0||k==1||k==n||j<2||j>=m)c=0xfab34c;
                
                
                P q=point(g.p(p),norm,c,SILK);
                if(j>0&&k>0)quad(old,last[k],q,prev);
                if(j%(m/8)==0&&k>0){
                    V before=cloth((k-1)/(double)n,f,id);
                    wire(g,before,p,.064,j==0||j==m?GILT:0x512c24);
                }
                old=last[k];last[k]=prev=q;
            }
        }
        if(hero){
            if(id==1)for(int sign:new int[]{-1,1}){
                for(int j=0;j<96;j++){
                    double a=TAU*j/96,b=TAU*(j+1)/96;
                    for(int k=0;k<2;k++){
                        double r=k==0?.151:.109;
                        V p=cloth(.5+1.571*r*cos(a),.562+r*sin(a),id).add(0,0,sign*.061);
                        V q=cloth(.5+1.571*r*cos(b),.562+r*sin(b),id).add(0,0,sign*.061);
                        if(k==0||j<68)line(g.p(p),g.p(q),k==0?.079:.134,0xffd788,.91);
                    }
                    if(j%6==0){
                        V p=cloth(.5+1.571*.171*cos(a),.562+.171*sin(a),id).add(0,0,sign*.062);
                        V q=cloth(.5+1.571*.195*cos(a),.562+.195*sin(a),id).add(0,0,sign*.062);
                        line(g.p(p),g.p(q),.093,GOLD,.917);
                    }
                }
            }
            for(int side:new int[]{0,1}){
                cable(g.p(cloth(side,0,id)),root.p(0,.24,1.71*(2*side-1)),v(0,-.203,0),.032,WOOD,7);
                cable(g.p(cloth(side,1,id)),root.p(0,13.44,0),v(0,-.107,0),.029,WOOD,6);
            }
            for(int k=0;k<13;k++){
                double p=k/13.,q=(k+1)/13.;
                V u=v(-p*3.13,13.48+.15*sin(9*p-4*a),.271*p*cos(11*p-3*a));
                V w=v(-q*3.13,13.48+.15*sin(9*q-4*a),.271*q*cos(11*q-3*a));
                face(root,u,w,w.add(0,-.626*(1-q),0),u.add(0,-.626*(1-p),0),GOLD,SILK);
            }
        }
    }
    void bubbles(T g){
        for(int j=0;j<215;j++){
            double f=fract(.92*t+rnd(j+169));
            V p=g.p(-4.51-17*f,-1.41-1.636*f+2.38*sin(j+f),2.764*sin(391*j+f));
            double r=.097*rnd(j+14);
            sprite(p,r,r,0xffc768,.84*(1-f),2,j);
            flash(p,.261,GOLD,.28*(1-f));
        }
    }
    void mooring(T quay){
        T jetty=quay.to(-23,.34,3.91);
        box(jetty,19.1,.81,4.44,WOOD);
        for(int j=0;j<39;j++)box(jetty.to(-9.3+j*.48,.478,0),.452,.18,4.68,j%2==0?0xa37041:0xbf8154);
        for(int s:new int[]{-1,1}){
            T post=jetty.to(-9.15,0,1.92*s);
            strut(post,v(0,-5.42,0),v(.03,9.87,0),.213,WOOD,PAINT);
            strut(post,v(0,-.514,0),v(15.14,-8.16,0),.34,WOOD,PAINT);
            strut(post,v(0,-5.17,0),v(13.27,0,0),.24,WOOD,PAINT);
            for(int k=0;k<4;k++)cyl(post.to(0,5.42+.944*k,0).rz(PI/2),.121,.248,GILT,METAL,12);
            bead(post.to(0,9.86,0),.347,GILT,METAL);
            strut(post,v(18,-1.5,0),v(18,12.42,0),.21,WOOD,PAINT);
            bead(post.to(18,12.39,0),.348,GILT,METAL);
            V a=post.p(0,9,0),b=post.p(18,12,0);
            cable(a,b,v(0,-1.8,0),.038,WOOD,21);
            for(int j=0;j<11;j++){
                double f=j/11.;
                V p=a.lerp(b,f).add(0,-1.8*4*f*(1-f)-.59,.147*sin(12*t+j));
                T glow=I.at(p).rx(.166*sin(12*t+j));
                double light=sm(.888-.173*f,.933-.173*f,t);
                ball(glow,.362,.56,.363,mix(0x6a1807,j%3==0?0xfa3913:AMBER,light),EMIT,7,10);
                ring(glow.to(0,-.447,0).rz(.5*PI),.267,.045,GILT,METAL,13,5);
                flash(p.add(0,0,-.382),1.86,AMBER,.594*light);
            }
        }
    }
    void birds(){
        for(int j=0;j<31;j++){
            T bird=I.to(23-56*t+7.61*sin(j*13),4+6.37*cos(j*11)+1.61*sin(a+31*j),13.31+rnd(j+17)*9.4).ry(.18).scale(.51+.31*rnd(j+51));
            ball(bird,.361,.102,.084,LINEN,PAINT,4,7);
            for(int side:new int[]{-1,1}){
                T wing=bird.rx(-side*(.212+.613*sin(7*a+j)));
                face(wing,v(.129,0,0),v(.162,.164,.719*side),v(-.093,.15,.67*side),v(-.187,0,0),LINEN,SILK);
                face(wing,v(.162,.164,.719*side),v(.267,.04,1.19*side),v(.319,.031,1.27*side),v(-.093,.15,.67*side),SLATE,SILK);
            }
        }
    }
    static final int SLATE=0x325569;
}
