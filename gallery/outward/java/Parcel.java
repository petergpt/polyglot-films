import static java.lang.Math.*;

/** An addressed object whose identity comes only from its shape, colours and fastening. */
abstract class Parcel extends Coast {
    static final int WAX=0xc32022, RUBY=0xeb2c18, PAPER=0xffedc6, STRING=0x8e592f, STAMP=0xe73423,
        INDIGO=0x1c4986, VELLUM=0xfff2d0, FOLD=0xdcb784, CHERRY=0xec2d20;
    V corner(int side,int back){return v(side*1.557,1.056,back*.205);}
    void letter(T g){
        box(g,3.91,2.167,.531,FOLD,MATTE);
        box(g.to(0,0,-.273),3.932,2.182,.046,0xf6d8ab,MATTE);
        box(g.to(0,0,.271),3.924,2.176,.043,PAPER,MATTE);
        for(int side:new int[]{-1,1}){
            for(int dir:new int[]{-1,1}){
                T border=g.to(0,0,dir*.304);
                if(side>0)continue;
                for(int j=0;j<4;j++){
                    T edge=border.rz(j*PI/2);
                    boolean horizontal=(j&1)==0;
                    double top=horizontal?1.062:1.939;
                    int n=horizontal?15:8;
                    double start=horizontal?-1.819:-.978;
                    for(int k=0;k<n;k++){
                        double x=start+k*(-2*start/n);
                        face(edge,v(x,top,0),v(x+.132,top,0),v(x+.237,top-.145,0),v(x+.105,top-.145,0),
                            (k+j)%2==0?STAMP:INDIGO,MATTE);
                    }
                }
            }
            // A chamfered corner buckle captures the two outer shrouds.
            T clip=g.to(side*1.557,1.024,0);
            box(clip,.196,.126,.702,0x8f5b36,METAL);
            for(int back:new int[]{-1,1}){
                T clasp=clip.to(0,.072,.209*back);
                ring(clasp.ry(-PI/2),.067,.019,GOLD,METAL,17,6);
                cyl(clasp.to(0,-.091,.142*back).ry(PI/2),.031,.032,BRASS,METAL,12);
            }
            T wrap=g.to(side*1.934,0,0);
            for(int k=0;k<9;k++){
                T tag=wrap.to(side*.022,k*.224-.904,0);
                face(tag,v(0,-.079,-.239),v(0,.021,-.239),v(0,.121,.232),v(0,.024,.232),k%2==1?INDIGO:STAMP,MATTE);
            }
        }
        for(int side:new int[]{-1,1}){
            for(int j=0;j<16;j++){
                double x=-1.91+.231*j;
                face(g,v(x,1.089*side,-.236),v(x+.12,1.089*side,-.236),v(x+.211,1.089*side,.228),
                     v(x+.091,1.089*side,.228),j%2==0?STAMP:INDIGO,MATTE);
            }
        }
        T cover=g.to(0,0,-.311);
        V left=v(-1.77,-.854,0),right=v(1.77,-.854,0),top=v(0,.227,-.014);
        V a=v(-1.77,.846,-.016),b=v(1.77,.846,-.016),c=v(0,-.276,-.099);
        face(cover,left,right,top,top,0xe8c695,MATTE);
        wire(cover,left,top,.023,FOLD);wire(cover,right,top,.023,FOLD);
        face(cover,a.add(0,-.036,0),b.add(0,-.036,0),c.add(0,-.096,.039),c.add(0,-.096,.039),0xc39666,MATTE);
        face(cover,a,b,c,c,VELLUM,MATTE);
        wire(cover,a,c,.028,0xd8aa77);wire(cover,b,c,.028,0xd8aa77);
        wire(cover,a.add(.026,.041,-.013),c.add(0,.051,-.012),.012,0xfffae7);
        wire(cover,b.add(-.026,.041,-.013),c.add(0,.051,-.012),.012,0xfffae7);
        T wax=cover.to(0,-.153,-.104).ry(.5*PI);
        cyl(wax.to(-.05,-.039,-.026),.013,.329,0xa3633c,MATTE,37);
        for(int j=0;j<28;j++){
            T dot=wax.rx(j*TAU/28).to(.027,.273,0);
            bead(dot,.051+.033*rnd(j+17),j%2==1?WAX:0xc92620,ENAMEL);
        }
        cyl(wax,.131,.298,WAX,ENAMEL,42);
        ring(wax.to(.084,0,0),.249,.047,RUBY,ENAMEL,42,9);
        ball(wax.to(.077,0,0),.046,.227,.227,0xd9221d,ENAMEL,13,24);
        ring(wax.to(.124,0,0),.164,.009,0xec4225,ENAMEL,29,5);
        box(g.to(0,1.068,0),1.682,.211,.481,0x80502a,MATTE);
        for(int d:new int[]{-1,1})box(g.to(.597*d,1.061,0),.136,.274,.538,BRASS,METAL);
    }
    static final int PANELS=14;
    V silk(int panel,double u,double f,double a,double extend,double inflate){
        double theta=(u+panel)*TAU/PANELS;
        double angle=.041+f*1.501;
        double billow=sin(PI*u);
        double R=.18+.393*extend+3.48*inflate;
        double h=.081+3.467*extend-.816*inflate;
        double pleat=(1-inflate)*.42*sin((u*2+panel)*TAU+a+f*2.7);
        double spread=1-.161*(1-inflate)*sin(f*PI);
        double radius=R*sin(angle)*spread*(1+.077*billow+.022*sin(theta*4+a*1.26)+pleat);
        double edge=sin(PI*f*.5);
        double y=h*cos(angle)+billow*inflate*(.232+.177*f)*sin(angle);
        y+=.117*edge*inflate*sin(theta*3+a)+.194*(1-inflate)*extend*sin(2*theta+1.6*a);
        double flutter=.037*sin(f*9.37+2.87*a+theta*5)*edge*extend;
        radius+=flutter;
        double crease=sin((u*2.41+panel)*TAU+.464*sin(f*PI*3+a))+.337*sin(44*u+3*f+a);
        radius+=.029*crease*f*f*inflate*sin(u*PI);
        y+=.027*sin(37*f+3*cos(PI*u)+.538*a)*edge*inflate;
        return v(radius*cos(theta)+.144*sin(f*3.619+a)*extend,y,radius*sin(theta));
    }
    void canopy(T g,T pack,int frame,double extent,double inflate){
        double a=frame*.129;
        for(int j=0;j<PANELS;j++){
            boolean red=j%2==0;
            int n=26,m=37;
            P[] last=new P[n+1];V seam=null;
            for(int k=0;k<=m;k++){
                double f=k/(double)m;
                P prev=null,old=null;
                V prior=null;
                for(int i=0;i<=n;i++){
                    double u=i/(double)n;
                    V p=silk(j,u,f,a,extent,inflate);
                    V df=silk(j,u,f+.0006,a,extent,inflate).sub(p);
                    V du=silk(j,u+.0006,f,a,extent,inflate).sub(p);
                    V normal=g.n(du.cross(df));
                    double light=.27+.714*max(0,normal.dot(sun))+.133*max(0,normal.y);
                    light+=.061*max(0,.36-normal.dot(sun));
                    double seamShadow=.148*(bell(u,0,.093)+bell(u,1,.093));
                    double cut=sin(u*TAU*4+.51*sin(a+f*5.21))*.031*f;
                    double weave=.917+.136*fb(171*f+27*j,179*u+j)+cut;
                    double ql=sat(light-seamShadow-.073*bell(u,.94,.071)+.04*bell(u,.36,.286))*weave;
                    int c=red?mix(0x680d22,0xff422a,ql):mix(0x7789a8,0xfff5db,ql);
                    c=shade(c,.894+.126*weave);
                    P q=lit(g.p(p),c);
                    if(k>0&&i>0)quad(old,last[i],q,prev);
                    if(i==0){
                        V s=g.p(p);
                        if(k>0)line(seam,s,.022,0x80422e);
                        seam=s;
                    }
                    if(i>0&&(k==m||k==m-2||k==m-3)){
                        V lift=normal.mul(.014);
                        line(g.p(prior).add(lift),g.p(p).add(lift),k==m?.04:.015,k==m?0x9b603c:red?0xffcd77:0xa87542,.92);
                    }
                    if(i>0&&k==m-1&&i%2==0)line(g.p(prior).ma(normal,.018),g.p(p).ma(normal,.018),.011,red?0xff9f6b:0xa98d68);
                    prior=p;old=last[i];last[i]=prev=q;
                }
            }
            V tip=g.p(silk(j,0,1,a,extent,inflate));
            double theta=j*TAU/PANELS;
            int side=cos(theta)<0?-1:1,back=sin(theta)<0?-1:1;
            V lock=pack.p(corner(side,back));
            V handle=lock.add(.121*cos(theta),.116+.168*extent,.084*sin(theta));
            double slack=.83*(1-sm(.12,.91,inflate));
            V sag=v(.117*slack*sin(theta*5+a),-.47*slack,.541*slack*cos(theta*2+a)).mul(.17+.83*extent);
            if(frame>=55){
                cable(tip,handle,sag,.026,back>0?0x865747:0x5f3c31,9);
                cable(tip.add(.012,0,-.016),handle.add(.012,0,-.016),sag,.012,0xf5dda1,9);
                rod(handle,lock,.028,STRING,MATTE,7);
                bead(I.at(tip),.036,0xffc772,METAL);
            }
        }
        V cap=silk(0,0,0,a,extent,inflate);
        T valve=g.to(.144*sin(a)*extent,cap.y,0).rz(.5*PI);
        ring(valve,.032+.136*inflate,.034,0xffc369,METAL,23,5);
        cyl(valve,.047,.033+.124*inflate,0x8d2a21,SILK,16);
    }
}
