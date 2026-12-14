import static java.lang.Math.*;

class Bicycle extends Coast {
    Bicycle(int w,int h){super(w,h);}
    static final int rouge=0xed231e,ruby=0xb71315,gold=0xffad47,cream=0xffedc6,nickel=0xe9f9ff,carbon=0x22232d,hide=0x77321e;
    static final V rear=v(-1.09,.688,0),front=v(1.157,.688,0),bb=v(-.156,.661,0),cap=v(-.441,1.416,0),
                   stem=v(.852,1.509,0),foot=v(.946,1.202,0);
    static V polar(double a,double length){return v(length*cos(a),length*sin(a),0);}
    void hoops(V c,double radius,double rw,double rh,int col,int mat,int steps,int sides){
        sweep(t->c.add(polar(t*TAU,radius)),t->Z,t->rw,t->rh,(t,u)->col,mat,steps,sides,1);
    }
    void disk(V c,double radius,double half,int col,int mat,int count){
        P[] prev=null;
        for(int i=0;i<=5;i++){
            double dx=i<3?-1:1,scale=i==0||i==5?0:i==1||i==4?.89:1;
            double z=(i==2||i==3?.74:1)*half*dx;
            P[] curr=new P[count+1];
            for(int j=0;j<count;j++){
                V n=polar(TAU*j/count,1);
                curr[j]=vertex(c.at(n,radius*scale).plus(0,0,z),Z.mul(dx).at(n,i==2||i==3?2:.08).unit(),col,mat,1);
            }
            curr[count]=curr[0];
            if(prev!=null)strip(prev,curr);prev=curr;
        }
    }
    void wheel(V c,boolean leading){
        // The tyre is flattened under the load. Two narrow mouldings run over the tread.
        int count=208;
        double[][] bands={{0,.688,0},{.013,.686,0},{.017,.684,1},{.019,.685,0},{.024,.683,0},{.030,.679,0},{.036,.672,0},{.040,.663,0},{.041,.657,0},{.041,.654,1},{.041,.651,2},{.040,.637,2},{.039,.635,3},{.038,.632,2},{.033,.625,2},{.032,.618,0}};
        int[] colors={0x23232c,0x101622,0xffe2ae,0xa7593d};
        for(int sign:new int[]{-1,1}){
            P[] prev=null;
            for(int i=0;i<bands.length;i++){
                double[] l=bands[max(0,i-1)],u=bands[min(bands.length-1,i+1)],a=bands[i];
                P[] curr=new P[count+1];
                for(int j=0;j<count;j++){
                    V dir=polar(TAU*j/count,1);
                    V pt=c.at(dir,a[1]).plus(0,0,a[0]*sign);
                    if(pt.y()<.014)pt=v(pt.x(),max(.001,pt.y()*.85-.002),pt.z()*1.07);
                    V normal=dir.mul(u[0]-l[0]).plus(0,0,(l[1]-u[1])*sign).unit();
                    curr[j]=vertex(pt,normal,colors[(int)a[2]],VELVET,1);
                }
                curr[count]=curr[0];if(prev!=null)strip(prev,curr);prev=curr;
            }
        }
        hoops(c,.609,.035,.02,nickel,NICKEL,192,16);
        for(int s:new int[]{-1,1}){
            hoops(c.plus(0,0,s*.033),.608,.0037,.006,ruby,LAC,160,7);
        }
        disk(c,.056,.102,nickel,NICKEL,28);
        disk(c,.069,.066,ruby,LAC,36);
        for(int s:new int[]{-1,1}){
            V p=c.plus(0,0,s*.072);
            disk(p,.081,.0074,nickel,NICKEL,32);
            disk(c.plus(0,0,s*.135),.041,.016,gold,BRASS,6);
            disk(c.plus(0,0,s*.155),.023,.008,nickel,NICKEL,12);
        }
        for(int i=0;i<20;i++){
            int s=i%2==0?1:-1;
            double a=TAU*i/20-spin+(leading?.13:0),offset=(i/2%2==1?.53:-.53);
            V begin=c.add(polar(a+offset,.064)).plus(0,0,s*.081),end=c.add(polar(a,.603));
            rod(begin,end,.0036,0xbfccd3,NICKEL,6);
            rod(end.lerp(begin,.074),end,.0076,0x887779,BRASS,6);
            ball(begin,.0087,0xffe2b3,BRASS,8);
        }
        V valve=c.add(polar(-spin+(leading?.13:0)+.157,.596));
        rod(valve,valve.lerp(c,.065),.009,nickel,NICKEL,8);
        ball(valve.lerp(c,.064),.011,carbon,MAT,8);
        // Rolled, lacquered mudguards and their brass trim.
        double start=leading?1.21:.52,stop=leading?PI+.22:PI+.12;
        Path fender=t->c.add(polar(mix(start,stop,t),.731));
        sweep(fender,t->Z,t->.068,t->.024,(t,a)->rouge,LAC,96,22,1);
        for(int sign:new int[]{-1,1}){
            tube(t->fender.at(t).plus(0,0,.066*sign),.0064,cream,BRASS,74,7);
            V p=c.plus(0,0,.107*sign),q=fender.at(.87).plus(0,0,.065*sign);
            rod(p,q,.009,nickel,NICKEL,8);ball(q,.014,gold,BRASS,10);
        }
        tube(t->c.add(polar(mix(start,stop,t),.755)),.005,gold,BRASS,80,8);
        if(!leading){
            V lamp=fender.at(.887).plus(-.027,.012,0);
            oval(lamp,.039,.052,.047,nickel,NICKEL,18);
            oval(lamp.plus(-.024,0,0),.03,.042,.042,rouge,LAC,20);
        }
    }
    V pedal(int side){
        return bb.add(polar(-crank,.318*side)).plus(0,0,.285*side);
    }
    double shoeAngle(int side){return -.066+.176*side*sin(crank+.42)+.055*shock;}
    void transmission(){
        double d=bb.sub(rear).len(),pitch=.043;
        for(int k=0;k<9;k++){
            double dr=13*pitch/TAU,half=acos(-dr/d);
            pitch=2*sqrt(d*d-dr*dr)/(68-18-13*half/PI);
        }
        final double R=31*pitch/TAU,S=18*pitch/TAU,L=sqrt(d*d-sq(R-S)),phi=atan2(bb.y()-rear.y(),bb.x()-rear.x()),
                     half=acos((S-R)/d),alpha=phi+half,beta=phi-half,length=68*pitch,fore=2*R*half;
        V f=bb.plus(0,0,.166),a=rear.plus(0,0,.166);
        Path chain=t->{
            if(t<L)return a.add(polar(alpha,S)).lerp(f.add(polar(alpha,R)),t/L);
            t-=L;if(t<fore)return f.add(polar(alpha-t/R,R));
            t-=fore;if(t<L)return f.add(polar(beta,R)).lerp(a.add(polar(beta,S)),t/L);
            return a.add(polar(beta-(t-L)/S,S));
        };
        disk(bb,.082,.169,rouge,LAC,36);
        disk(a,S-.006,.011,0xc4b8a9,NICKEL,36);
        disk(a.plus(0,0,.014),S*.704,.009,ruby,LAC,22);
        disk(a.plus(0,0,.031),.052,.014,gold,BRASS,12);
        disk(a.plus(0,0,.047),.031,.009,nickel,NICKEL,6);
        hoops(f,R-.015,.014,.017,nickel,NICKEL,84,12);
        hoops(f.plus(0,0,.015),R-.019,.005,.008,gold,BRASS,80,8);
        disk(f,.072,.026,gold,BRASS,28);
        for(int k=0;k<5;k++){
            double theta=TAU*k/5-crank;
            stroke(t->f.add(polar(theta+t*.33,t*(R-.015))),t->.026-.01*t,nickel,NICKEL,12,10);
            disk(f.add(polar(theta+.23,.133)).plus(0,0,.018),.013,.008,carbon,MAT,8);
        }
        for(int i=0;i<68;i++){
            double s=(i*pitch+crank*R)%length;
            V p=chain.at(s),q=chain.at((s+pitch)%length);
            rod(p,q,.015,0x363540,MAT,7);
            rod(p.plus(0,0,.013),q.plus(0,0,.013),.011,(i&1)==0?0x9b7b62:0x625860,BRASS,7);
            disk(p.plus(0,0,.018),.0076,.006,nickel,NICKEL,7);
        }
        for(int s:new int[]{1,-1}){
            V p=bb.plus(0,0,.211*s),e=pedal(s),q=v(e.x(),e.y(),.211*s);
            stroke(t->p.lerp(q,t),t->.027+.019*sq(1-t)+.005*sq(t),nickel,NICKEL,7,14);
            disk(p,.046,.031,nickel,NICKEL,16);
            disk(p.plus(0,0,.038*s),.025,.012,carbon,MAT,8);
            disk(q,.034,.033,gold,BRASS,12);
            V axis=X.rot(shoeAngle(s)),normal=Y.rot(shoeAngle(s));
            egg(e,axis.mul(.129),normal.mul(.031),Z.mul(.117),carbon,VELVET,24);
            for(int u:new int[]{-1,1}){
                V edge=e.plus(0,0,.096*u);
                rod(edge.at(axis,-.102),edge.at(axis,.102),.023,nickel,NICKEL,9);
                rod(edge.plus(0,0,.017*u).at(axis,-.061),edge.plus(0,0,.017*u).at(axis,.061),.01,0xff982f,LAC,8);
            }
        }
    }
    void enamel(V a,V b,double size){
        rod(a,b,size,rouge,LAC,24);
        for(int s:new int[]{-1,1}){
            V p=s==1?a:b,q=s==1?b:a;
            rod(p,p.lerp(q,.13),size*1.092,ruby,LAC,22);
            rod(p.lerp(q,.121),p.lerp(q,.137),size*1.103,gold,BRASS,20);
            rod(p.lerp(q,.17),p.lerp(q,.178),size*1.02,cream,LAC,18);
        }
        rod(a.lerp(b,.18).plus(0,0,size*.996),a.lerp(b,.82).plus(0,0,size*.996),.0028,cream,BRASS,7);
    }
    void saddle(){
        V p=cap.plus(-.034,.159+wob,0);
        rod(cap,p,.036,nickel,NICKEL,16);
        for(int s:new int[]{-1,1}){
            V q=p.plus(-.146,-.105,.108*s);
            rod(cap,q,.016,nickel,NICKEL,10);
            tube(t->q.plus(.033*cos(t*TAU*4),.094*t,.033*sin(t*TAU*4)),.008,nickel,NICKEL,44,7);
        }
        Path line=t->p.plus(-.27+.575*t,.037*sq(t-.51),0);
        Scalar width=t->.045+.147*peak(t,.246,.36);
        sweep(line,t->Z,t->width.at(t)*pow(sin(PI*t),.25),t->.058*pow(sin(PI*t),.3),(t,a)->hide,VELVET,40,26,1);
        for(int s:new int[]{-1,1}){
            Path welt=t->line.at(t).plus(0,0,s*width.at(t)*pow(sin(t*PI),.25));
            tube(welt,.006,0xda8651,HORN,42,7);
            for(int i=0;i<4;i++)ball(welt.at(.12+i*.072).plus(-.002,-.018,0),.009,gold,BRASS,8);
        }
    }
    void cockpit(){
        V joint=stem.plus(-.044,.192+wob,0),hub=joint.plus(.114,.057,0);
        rod(stem,joint,.043,nickel,NICKEL,20);rod(joint,hub,.035,nickel,NICKEL,18);
        ball(joint,.05,nickel,NICKEL,18);disk(hub,.061,.038,ruby,LAC,24);
        for(int s:new int[]{1,-1}){
            V end=hub.plus(-.134,.087,s*.435);
            tube(t->bez(hub,hub.plus(.007,0,.274*s),hub.plus(.095,.071,.383*s),end,t),.023,nickel,NICKEL,30,14);
            V grip=end.plus(-.192,.024,s*.048);
            rod(end,grip,.042,hide,VELVET,22);
            for(int i=0;i<11;i++)rod(end.lerp(grip,i*.095),end.lerp(grip,i*.095+.022),.0435,0x4b241e,MAT,16);
            ball(grip,.043,gold,BRASS,16);ball(end,.044,nickel,NICKEL,16);
            V brake=hub.plus(.005,.065,s*.374);
            tube(t->bez(brake,brake.plus(.022,-.044,0),brake.plus(-.182,-.09,.036*s),t),.012,nickel,NICKEL,14,9);
            ball(brake.plus(-.182,-.09,.036*s),.018,carbon,MAT,12);
            tube(t->bez(brake,brake.plus(.34,.03,-s*.19),stem.plus(.42,-.05,.148*s),foot.plus(.016,.232,.089*s),t),.0075,carbon,VELVET,30,8);
        }
        V bell=hub.plus(.007,.095,.275);
        rod(bell,hub.plus(.008,.036,.275),.021,carbon,MAT,10);
        oval(bell,.079,.064,.079,gold,BRASS,30);
        oval(bell.plus(0,-.026,0),.081,.014,.081,carbon,LAC,24);
        ball(bell.plus(0,.064,0),.014,nickel,NICKEL,12);
        V lamp=stem.plus(.217,.006,0);
        rod(stem,lamp,.021,nickel,NICKEL,12);
        oval(lamp,.132,.098,.098,ruby,LAC,30);
        oval(lamp.plus(.068,0,0),.054,.102,.102,nickel,NICKEL,28);
        oval(lamp.plus(.097,0,0),.046,.088,.088,0xffedba,GLASS,28);
    }
    void bicycle(){
        wheel(rear,false);wheel(front,true);
        for(int s:new int[]{1,-1}){
            V p=rear.plus(0,0,.104*s);
            rod(p,cap.plus(0,-.056,.037*s),.023,rouge,LAC,14);
            rod(p,bb.plus(0,0,.072*s),.027,rouge,LAC,14);
            V q=front.plus(0,0,.113*s);
            stroke(t->bez(q,q.plus(-.151,.064,0),foot.plus(.002,.12,.09*s),stem.plus(.018,-.045,.039*s),t),t->.022+.022*t,rouge,LAC,32,22);
            disk(p,.052,.014,ruby,LAC,22);disk(q,.058,.014,ruby,LAC,24);
        }
        enamel(bb,cap,.048);
        enamel(bb,foot.plus(-.006,.063,0),.057);
        enamel(cap.plus(.01,-.051,0),stem.plus(.015,-.052,0),.039);
        enamel(foot,stem,.067);
        rod(cap.plus(.007,-.016,0),cap.plus(-.004,.024,0),.057,nickel,NICKEL,18);
        oval(stem.plus(.071,-.145,.04),.028,.06,.032,gold,BRASS,20);
        transmission();saddle();cockpit();
    }
}
