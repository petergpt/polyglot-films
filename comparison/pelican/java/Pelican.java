import static java.lang.Math.*;

/**
 * Pélagie in the afternoon. Pose in the bicycle's coordinate system.
 * A second transform, applied by the rasterizer, lets her lean the whole bicycle.
 */
public class Pelican extends Bicycle {
    Pelican(int w,int h){super(w,h);}
    static final int white=0xfff7e9, chalk=0xfffcf3, shell=0xf4e5d1, blue=0x243446, ink=0x162036;
    double nod,lift,surge,turnHead,tilt,stretch,mouth,pulse,ruff;
    V head,body;
    void posing(){
        double t=time;
        nod=.018*sin(2*crank-.4)+.016*sin(5*t);
        lift=wob+.023*cos(2*crank-.5)-.136*shock+.053*gust+.034*pride;
        surge=.043*sin(crank*2-.21)-.158*gust+.086*shock-.038*pride;
        ruff=ease(2.86,3.24,t)*(1-ease(3.7,5.02,t));
        pulse=ruff*(.48*sin(21*t)+.52*sin(14*t));
        turnHead=.036+.122*peak(t,.71,.48)+.172*peak(t,2.88,.30)-.079*gust;
        tilt=-.135+nod-.078*peak(t,1.72,.43)-.129*shock+.177*gust+.178*pride+.032*pulse;
        stretch=-.077*peak(t,1.68,.49)+.054*peak(t,2.85,.24)+.068*flap+.064*pride;
        mouth=.009+.011*peak(t,.83,.19)+.119*peak(t,3.42,.28)+.037*peak(t,4.01,.18);
        body=v(-.658+surge*.48,2.227+lift*.30,.03*sin(crank));
        head=v(.321+surge+.053*cos(3.4*t),3.423+lift+stretch+.023*sin(4.83*t),.022+.038*sin(3*t));
    }
    V local(double x,double y,double z){return head.add(v(x,y,z).rot(tilt).turn(-turnHead));}
    V axis(V d){return d.rot(tilt).turn(-turnHead);}
    void headEgg(V p,double a,double d,double e,int c,int mat,int sides){egg(p,axis(X).mul(a),axis(Y).mul(d),axis(Z).mul(e),c,mat,sides);}
    void web(int side){
        double ang=shoeAngle(side);
        V f=pedal(side).at(Y.rot(ang),.058),dir=X.rot(ang),n=Y.rot(ang),across=Z.mul(side);
        V heel=f.at(dir,-.159).at(n,.037),ankle=heel.at(n,.079).at(dir,-.023);
        V hip=body.plus(.31,-.333,side*.264);
        V knee=v(.036+side*.095*cos(crank),1.475-.108*sin(crank)*side+wob,side*.388);
        // The backward hock folds as the crank comes up.
        V upper=knee.lerp(ankle,.54);
        double d=knee.sub(ankle).len();
        V hock=upper.plus(-.048-.176*sat(1.36-d),-.019,side*.042);
        int skin=0xf5852e,footColor=0xff9631;
        stroke(t->bez(hip,knee.plus(.002,.096,0),knee,t),t->.066+.148*pow(1-t,.71),0xf3eee4,DOWN,14,22);
        stroke(t->bez(knee,knee.lerp(hock,.5).plus(-.021,0,0),hock,t),t->.047+.034*sq(1-t)+.013*pow(t,6),skin,HORN,22,18);
        ball(knee,.083,skin,HORN,18);
        ball(hock,.067,skin,HORN,16);
        Path shin=t->bez(hock,hock.lerp(ankle,.5).plus(.017,-.024,0),ankle,t);
        stroke(shin,t->.047+.014*sq(2*t-1),skin,HORN,15,16);
        for(int j=1;j<10;j++){
            double u=j*.09+.002*sin(4.96*j);
            rod(shin.at(u),shin.at(u+.014),.049+.014*sq(2*u-1),0xd65e1e,HORN,12);
        }
        egg(heel.at(n,.039),dir.mul(.077),n.mul(.101),Z.mul(.079),footColor,HORN,20);
        egg(f.at(dir,-.054),dir.mul(.184),n.mul(.051),Z.mul(.079),footColor,HORN,22);
        V[] toes=new V[3];
        for(int i=0;i<3;i++){
            toes[i]=f.at(dir,i==1?.319:i==0?.217:.246).at(across,(i-1)*.187+.031).at(n,i==1?-.047:-.036+.043*(i-1));
        }
        for(int i=0;i<2;i++){
            V a=toes[i],b=toes[i+1];
            P[] prev=null;
            for(int j=0;j<=12;j++){
                double t=j/12.;P[] curr=new P[11];
                for(int k=0;k<=10;k++){
                    double u=k/10.,sc=sin(u*PI);
                    V end=a.lerp(b,u).at(dir,-.062*sc);
                    V p=bez(heel,f.at(n,.029).at(dir,.113).at(across,((u+i)-1)*.095),end,t).at(n,-.012*sc*t);
                    V normal=n.at(dir,t*.41).at(across,cos(u*PI)*.63).unit();
                    curr[k]=vertex(p,normal,blend(0xfa9f43,0xe65621,t),HORN,1);
                }
                if(prev!=null)strip(prev,curr);prev=curr;
            }
        }
        for(int i=0;i<3;i++){
            V end=toes[i];V middle=f.at(n,.029).at(dir,.113).at(across,(i-1)*.095);
            Path toe=t->bez(heel,middle,end,t);
            stroke(toe,t->.043-.021*t,footColor,HORN,19,12);
            ball(end,.022,0xe15520,HORN,12);
            stroke(t->bez(end,end.at(dir,.031),end.at(dir,.043).at(n,-.026),t),t->.018*(1-t*t),0x79382e,HORN,6,8);
        }
        stroke(t->bez(heel,heel.at(dir,-.083).at(n,-.001),heel.at(dir,-.094).at(n,-.077),t),t->.034*(1-t*.84),skin,HORN,9,10);
    }
    // A feather has a flexed rachis, cupped vanes, a polished ridge and an asymmetric tip.
    void plume(V a,V bend,V tip,V normal,double width,int root,int end,boolean flight,int id){
        int rows=flight?40:17;
        double quill=tip.sub(a).len();
        P[] prev=null;
        double camber=.31+.14*rnd(id+233);
        for(int j=0;j<=rows;j++){
            double t=(double)j/rows;
            V p=bez(a,bend,tip,t),dir=bend.sub(a).lerp(tip.sub(bend),t).unit();
            V across=dir.cross(normal).unit(),outward=across.cross(dir).unit();
            double shape=pow(max(0,sin(PI*t)),flight?.55:.51)*(flight?1.14-.42*t:.70+.54*t);
            double rad=width*shape;
            double vane=sin(t*PI)*quill*(flight?.046:.023);
            int dye=blend(root,end,ease(.24,.78,t));
            P[] curr=new P[13];
            for(int k=0;k<=12;k++){
                double u=(k-6)/6.,v=abs(u);
                double fray=flight&&k%12==0&&t>.36&&t<.934&&rnd(id*219+j)>.809?.137:0;
                double x=u*(1+u*.089)*(1-fray),c=camber*(1-u*u)-.13*v;
                V pos=p.at(across,x*rad).at(outward,c*rad).at(dir,v*vane);
                V n=outward.at(across,2*u*camber+.14*signum(u)).at(dir,.26*(t-.37)).unit();
                int col=dye;
                if(flight&&k==6)col=blend(dye,white,.22);
                if(flight&&k==5)col=tint(dye,.916);
                if((j&1)==0)col=tint(col,flight?.963:.979);
                if(k==0||k==12)col=blend(dye,0xffcf8c,flight?.227:.091);
                if(normal.z()<-.77)n=n.mul(-1);
                curr[k]=vertex(pos,n,col,DOWN,.82+.18*ease(.06,.79,t)-.038*pow(v,4));
            }
            if(prev!=null)strip(prev,curr);prev=curr;
        }
    }
    // The four rails of the loft describe the crown, nape, throat and breast together.
    // Coordinates are in the torso frame below the shoulder, and in the skull frame above.
    static final double[][] stations={
        // height, front x, rear x, half breadth, influence of the skull
        {-.633,.158,.158,.001,0},{-.619,.339,-.047,.132,0},{-.571,.539,-.347,.256,0},
        {-.455,.786,-.638,.419,0},{-.287,1.008,-.914,.544,0},{-.061,1.168,-1.091,.614,0},
        {.146,1.214,-1.178,.637,0},{.317,1.168,-1.163,.596,0},{.467,1.086,-1.038,.519,.06},
        {.557,1.023,-.848,.437,.16},{.623,.986,-.577,.393,.25},
        {.672,.965,-.242,.345,.31},{.718,.955,.063,.311,.421},
        {.784,.963,.252,.274,.58},{.857,1.012,.338,.256,.721},
        {.939,1.171,.414,.296,.84},{1.034,1.329,.496,.352,.941},
        {1.166,1.461,.507,.398,1},{1.288,1.463,.515,.398,1},
        {1.406,1.401,.572,.349,1},{1.505,1.308,.651,.281,1},{1.572,1.217,.739,.196,1},
        {1.615,1.102,.854,.098,1},{1.631,.979,.977,.001,1}
    };
    double railValue(int channel,double t){
        int last=stations.length-1,i=min(last-1,max(0,(int)t));
        double a=stations[max(0,i-1)][channel],b=stations[i][channel],c=stations[i+1][channel],d=stations[min(last,i+2)][channel];
        double f=t-i;
        return b+.5*f*(c-a+f*(2*a-5*b+4*c-d+f*(3*(b-c)+d-a)));
    }
    V surface(double t,double a){
        double front=railValue(1,t),back=railValue(2,t),blend=railValue(4,t);
        double x=mix(back,front,.5+.5*cos(a)),z=railValue(3,t)*sin(a);
        double y=railValue(0,t);
        V p=body.plus(x,y,z);
        V d=head.sub(body).plus(-.979,-1.196,0);
        return p.at(d,blend);
    }
    void trunk(){
        V c=body;
        int rows=92,sides=92;
        P[] prev=null;
        for(int j=0;j<=rows;j++){
            double t=(stations.length-1)*j/(double)rows;
            P[] curr=new P[sides+1];
            for(int k=0;k<sides;k++){
                double a=TAU*k/sides;
                V p=surface(t,a);
                V dx=surface(t,a+.001).sub(surface(t,a-.001));
                V dy=surface(min(stations.length-1,t+.001),a).sub(surface(max(0,t-.001),a));
                V n=dy.cross(dx).unit();
                double fac=ease(1,12,t);
                int tone=blend(0xffebd7,chalk,.19+.81*fac);
                double blush=peak(t,16.188,1.232)*peak(cos(a),.22,.399);
                tone=blend(tone,0xffb17a,.30*blush);
                curr[k]=vertex(p,n,tone,DOWN,1);
            }
            curr[sides]=curr[0];if(prev!=null)strip(prev,curr);prev=curr;
        }
        for(int i=-4;i<=4;i++){
            double k=i/4.;
            V from=c.plus(-.804,.143,k*.138),to=c.plus(-1.739+.117*abs(k),.519-.12*abs(k)+.056*sin(4*time+k)+.082*flap,.313*k);
            plume(from,from.lerp(to,.49).plus(0,-.074,0),to,Y.plus(0,0,k*.56),.12,shell,white,true,i);
        }
        // A small collar of filoplumes rises independently in the gust.
        for(int side:new int[]{-1,1})for(int i=0;i<10;i++){
            double k=12.1+i*.414;
            double phi=side*(PI-.18-.147*sin(i*.64));
            V normal=v(cos(phi),.03,sin(phi));
            V start=surface(k+.55,phi).at(normal,-.039);
            V end=surface(k-.243,phi-.089*side).at(normal,.031+.049*ruff+.017*pulse*sin(i));
            plume(start,start.lerp(end,.35).at(normal,.027),end,normal,.041,shell,chalk,false,i);
        }
    }
    double wingSpread(int s,double u,double f){
        double delay=s<0?.075:0,t=time-delay-.125*u-.048*f;
        return ease(2.985,3.47,t)*(1-ease(4.086,4.865,t));
    }
    // s distinguishes the two shoulders. u runs down the fan, f out along a bent flight feather.
    V mantle(int s,double u,double f){
        double k=u*2-1,wave=sin(time*10.7-u*1.73-.95*f),open=wingSpread(s,u,f),ruffle=ruff*wave;
        V a=body.plus(.687-.174*k*k,.154-.18*k,s*(.355-.072*k*k));
        V b=body.plus(.281,.186-.571*k,s*(.807-.169*k*k));
        V c=body.plus(-.853,.149-.533*k,s*(.749-.123*k*k));
        V d=body.plus(-1.843+1.137*pow(u,1.61),.552-.937*u+.035*ruffle,s*(.109+.344*u));
        V closed=bez(a,b,c,d,f);
        V elbow=body.plus(.047-.094*k,.352-.599*k,s*.934);
        V middle=body.plus(-.426,.436-.656*k,s*1.346);
        V end;
        if(s>0){
            double angle=1.827+u*2.048;
            end=body.plus(-.368+1.312*cos(angle)-.129*wave,.357+1.008*sin(angle)+.107*wave,
                          1.996+.123*sin(PI*u)-.347*u+.131*wave);
            middle=middle.plus(-.135,.144,.096);
        }else{
            double angle=.499-u*1.289;
            end=body.plus(1.238+1.832*cos(angle)+.099*wave,.179+.887*sin(angle)-.158*u-.112*wave,-2.024+.333*u-.183*wave);
            middle=body.plus(1.123,.294-.619*k,-1.48);
            elbow=elbow.plus(.493,-.13,0);
        }
        V opened=bez(a,elbow,middle,end,f);
        V p=closed.lerp(opened,open);
        return p.plus(-.123*sin(PI*open)*f,.126*sin(PI*open)*f+.078*ruffle*f*f,
                      s*(.109+.38*(1-s))*sin(PI*open)*f);
    }
    void wing(int s){
        double spread=wingSpread(s,.46,.52);
        V normal=v(s==1?.19:-.208,.101,s==1?1:mix(-1,1,ease(.31,.69,spread))).unit();
        V bulk=body.plus(.123,.161,s*.459);
        // A fillet of muscle ties the layered feathers to the shoulder.
        egg(bulk,X.rot(.19).mul(.536),Y.rot(.19).mul(.344),Z.mul(.192),shell,DOWN,36);
        for(int layer=0;layer<5;layer++){
            int count=switch(layer){case 0->12;case 1->14;case 2->13;case 3->10;default->8;};
            double start=switch(layer){case 0->.338;case 1->.207;case 2->.096;case 3->.034;default->.0;};
            double len=switch(layer){case 0->1.;case 1->.763;case 2->.587;case 3->.419;default->.263;};
            double baseWidth=switch(layer){case 0->.081+.032*spread;case 1->.076+.023*spread;case 2->.076+.017*spread;case 3->.072+.011*spread;default->.069;};
            for(int i=count-1;i>=0;i--){
                int id=i+layer*31;
                double u=(i+.09*layer)/(count-1+.18*layer);
                double root=start-.046*abs(u-.5),end=len+.039*(rnd(23+id)-.5);
                if(layer>0)end-=.121*(u-.4);
                if(layer==0)end+=.035*sin(PI*u)-.048*sq(u)+.011*sin(id*5.73);
                double depth=.010*layer+.021*(1-u);
                double round=1-.205*sq(2*u-1);
                V a=mantle(s,u,root).at(normal,depth*.88);
                V tip=mantle(s,u,end).at(normal,depth+.014*layer+.006*ruff*sin(id+time*14));
                V mid=mantle(s,u,(root+end)*.5).at(normal,depth+.02*layer);
                V bend=mid.mul(2).sub(a.lerp(tip,.5)).at(normal,.038+.022*spread);
                if(layer==0)bend=bend.plus(.041*spread*sin(i*2.4),spread*(-.139+.288*u+.022*sin(time*11+i*.61)),0);
                int dark1=blend(0x3d4a64,0x64627d,rnd(id)*.47),dark2=blend(0x142133,0x334369,rnd(53+id)*.77);
                int pale=blend(0xe8d9ca,0xd6deec,.23+.74*rnd(18+id));
                int base=layer==0?dark1:layer==1&&i<3?0x767486:pale;
                int top=layer==0?dark2:layer==1&&i<2?0x617287:layer==1?shell:chalk;
                plume(a,bend,tip,normal,round*baseWidth,base,top,layer<2,id);
            }
        }
        V start=body.plus(.416,.071,s*.401);
        for(int j=0;j<7;j++){
            V tip=mantle(s,j/6.,.173).at(normal,.114);
            plume(start,start.lerp(tip,.46).at(normal,.089),tip,normal,.071,shell,white,false,j);
        }
    }
    void eye(int s){
        double t=time;
        double close=max(max(peak(t,1.081,.049),peak(t,2.357,.057)),max(peak(t,3.16,.069),peak(t,4.688,.072)));
        double wide=.29*peak(t,2.935,.235)+.27*peak(t,3.564,.34)-.128*pride;
        V N=axis(v(.339,.067,s*.938).unit());
        V A=axis(v(.938,0,-s*.339).unit()),B=N.cross(A).mul(s).unit();
        V origin=local(.205,.079,.319*s);
        egg(origin.at(N,-.041),A.mul(.224),B.mul(.195),N.mul(.097),0xffbb59,HORN,34);
        egg(origin.at(N,-.018),A.mul(.19),B.mul(.17),N.mul(.102),0xe0692a,HORN,36);
        double radius=.139;
        ball(origin,radius+.004,0x342137,MAT,40);
        V globe=origin.at(N,.011);
        ball(globe,radius,0xfff6db,HORN,40);
        double glance=.23+.085*sin(t*3.3)-.392*peak(t,2.916,.303)+.144*peak(t,3.61,.31);
        double look=-.061-.119*peak(t,1.80,.46)+.174*peak(t,2.92,.25)+.043*pride;
        V gaze=N.at(A,glance).at(B,look).unit();
        V vaxis=gaze.cross(A).unit().mul(s),uaxis=vaxis.cross(gaze).unit().mul(s);
        double iris=.1075+.006*wide;
        // Concentric spherical caps keep the painted iris continuous at grazing angles.
        double pupil=.661-.078*wide;
        for(int j=0;j<3;j++){
            double outer=j==0?1:j==1?.916:pupil;
            double inner=j==0?.916:j==1?pupil:0;
            P[] prev=null;
            for(int k=0;k<=6;k++){
                P[] curr=new P[81];
                double f=k/6.,rad=mix(inner,outer,f)*iris;
                for(int i=0;i<80;i++){
                    double a=TAU*i/80;
                    V dir=uaxis.mul(cos(a)).at(vaxis,sin(a));
                    V n=gaze.mul(sqrt(1-sq(rad/radius))).at(dir,rad/radius);
                    V p=globe.at(n,radius+.0027+.008*(1-sq(rad/iris)));
                    int dye=j==0?0x231e32:0x081424;
                    if(j==1){
                        dye=blend(0x5ad3bd,0x16416a,ease(-.84,.61,sin(a)));
                        dye=blend(dye,0x8bcada,.18*ease(.42,.11,f));
                        dye=tint(dye,.81+.225*rnd(i+309));
                    }
                    curr[i]=vertex(p,n,dye,GLASS,1);
                }
                curr[80]=curr[0];if(prev!=null)strip(prev,curr);prev=curr;
            }
        }
        V spec=globe.at(gaze,.132).at(uaxis,-.039).at(vaxis,.051);
        if(close<.52)ball(spec,.022,0xffffff,FLAT,16);
        if(close<.49)ball(spec.at(uaxis,.042).at(vaxis,.009).at(gaze,.009),.0096,0xfffff9,FLAT,12);
        if(close<.57)ball(globe.at(gaze,.128).at(uaxis,.061).at(vaxis,-.031),.007,0xb5ebff,FLAT,9);
        for(int sign:new int[]{1,-1}){
            double low=sign>0?.982+wide:-.959-.44*wide;
            double limit=mix(low,-.018,close);
            Path lash=u->{
                double a=PI*(u-.5),f=limit-.108*sin(a)*(.55+pride)-.091*sq(sin(a))*sign;
                return globe.at(A,.152*sin(a)).at(B,.152*cos(a)*sin(f)).at(N,.152*cos(a)*cos(f));
            };
            P[] prev=null;
            for(int j=0;j<=11;j++){
                P[] curr=new P[33];
                for(int i=0;i<=32;i++){
                    double a=PI*(i/32.-.5);
                    double f=mix(limit-.108*sin(a)*(.55+pride)-.091*sq(sin(a))*sign,1.77*sign,j/11.);
                    V n=A.mul(sin(a)).at(B,cos(a)*sin(f)).at(N,cos(a)*cos(f));
                    curr[i]=vertex(globe.at(n,.153),n,blend(0xd47b35,0xffda91,j/11.),HORN,1);
                }
                if(prev!=null)strip(prev,curr);prev=curr;
            }
            stroke(lash,u->sign>0?.005+.008*sin(PI*u):.004,0x452439,MAT,32,8);
        }
        V a=origin.at(A,-.16).at(B,.134+.047*wide),b=origin.at(A,.163).at(B,.128+.062*wide);
        V q=origin.at(B,.252+.115*wide).at(N,.083);
        stroke(u->bez(a,q,b,u),u->.038*pow(sin(PI*u),.45),chalk,DOWN,20,12);
    }
    void crown(){

        for(int i=-3;i<=3;i++){
            double u=i/3.;
            V a=local(.079,.281,.131*u),
              m=local(-.257,.544-.083*abs(u)+.097*ruff,.177*u),
              b=local(-.603+.162*abs(u),.369-.161*abs(u)+.146*ruff+.054*pulse*cos(i)+.022*sin(6*time+i),.224*u);
            plume(a,m,b,axis(v(-.14,1,u*.75)),.089,0xffdfaa,white,false,19+i);
        }
        for(int side:new int[]{1,-1}){
            for(int i=0;i<7;i++){
                double u=i/6.;
                V a=local(-.039,.211-.361*u,.293*side),m=local(-.294,.221-.432*u,.356*side),
                  e=local(-.584+.173*u,.145-.413*u+.047*ruff*sin(i+12*time),side*(.146+.095*u));
                plume(a,m,e,axis(v(-.174,.049,side)),.072,shell,white,false,i);
            }
            eye(side);
        }
    }
    double lip(double t){return -.137-.032*t-.022*sin(PI*t)-.039*pow(max(t,0),13);}
    double billWidth(double t){return (.277-.211*t+.017*sin(3*PI*t))*sqrt(max(0,1-pow(t,28)));}
    V pouch(double t,double angle){
        double x=-.135+2.197*t;
        double f=(x-.136)/1.96;
        double rad=(.384-.299*t)*pow(max(.00001,1-pow(1-t,11)),.63);
        double top=lip(f)-.037-mouth*(.23+.84*t)-.055*sq(1-t);
        double air=.031*sin(7.5*time-4*t)+.022*sin(crank*2-2.9*t)+.071*gust*sin(15*time-4*t);
        double depth=(.648+air)*pow(sin(PI*t),.57)*pow(1-t,1.087)+.012;
        double fluting=1+.009*cos(23*angle+1.5*t)*sin(PI*t);
        return local(x,top-depth*sin(angle)*fluting,rad*cos(angle)*fluting);
    }
    void beak(){
        // An elastic sheet hung from the two rami. Fine fluting follows the pouch as it billows.
        P[] prev=null;
        for(int i=0;i<=68;i++){
            double t=i/68.;
            P[] curr=new P[77];
            for(int j=0;j<=76;j++){
                double u=j/76.,a=u*PI;
                V pt=pouch(t,a);
                V across=pouch(t,a+.003).sub(pouch(t,a-.003));
                V forward=pouch(min(1,t+.001),a).sub(pouch(max(0,t-.001),a));
                V normal=across.cross(forward).unit();
                int tone=blend(0xf1662b,0xffb93c,ease(.113,.603,t));
                tone=blend(tone,0xffda75,.31+.37*sin(a));
                tone=blend(tone,0xcf5325,.38*ease(.55,1,sin(a))+.19*sq(cos(a)));
                int dye=tint(tone,1+.032*cos(23*a+1.5*t)*sin(PI*t));
                curr[j]=vertex(pt,normal,dye,POUCH,1);
            }
            if(prev!=null)strip(prev,curr);prev=curr;
        }
        // Inside the mouth, the curved upper table, raised centre keel and turned-down nail.
        Path upper=t->local(.136+1.96*t,lip(t),0);
        Path lower=t->local(.136+1.96*t,lip(t)-.042-mouth*(.35+.71*t),0);
        sweep(t->upper.at(t).lerp(lower.at(t),.46),t->axis(Z),t->billWidth(t)*.964,t->.021+mouth*(.213+.366*t),
            (t,u)->0x6e2531,MAT,58,20,1);
        sweep(lower,t->axis(Z),t->billWidth(t)*1.03,t->.022+.019*(1-t),(t,u)->0xff8624,HORN,68,20,1);
        prev=null;
        for(int i=0;i<=76;i++){
            double t=i/76.;P[] curr=new P[41];
            double high=.076+.154*pow(1-t,5)+.038*pow(t,8);
            for(int j=0;j<=40;j++){
                double a=PI*j/40.,x=cos(a),v=sin(a),dim=pow(v,.79);
                V pt=local(.136+1.96*t,lip(t)+high*dim,billWidth(t)*x);
                V n=axis(v(.126+.322*sq(1-t)+.87*pow(t,12),v*billWidth(t),x*high)).unit();
                int col=blend(0xf66a16,0xffb434,.82*pow(v,.83));
                col=blend(col,0xed491e,ease(.82,1,t)*.59);
                if(j==20)col=blend(col,0xffda65,.64);
                curr[j]=vertex(pt,n,col,HORN,1);
            }
            if(prev!=null)strip(prev,curr);prev=curr;
        }
        stroke(t->local(.197+1.879*t,lip(t)+.074+.124*pow(1-t,5)+.028*pow(t,8),0),
                 t->.021+.006*(1-t),0xffb539,HORN,52,12);
        for(int side:new int[]{1,-1}){
            tube(t->upper.at(t).at(axis(Z),side*billWidth(t)*.991),.012,0xff8720,HORN,66,9);
            tube(t->lower.at(t).at(axis(Z),side*billWidth(t)*.994),.014,0xffad38,HORN,66,9);
            stroke(t->pouch(t,side==1?0:PI),t->(.041-.021*t)*(1-ease(.92,1,t)),0xf36827,HORN,56,10);
            headEgg(local(.521,-.069,.215*side),.061,.009,.018,0x9f451d,MAT,20);
        }
        Path nail=t->local(1.964+.203*sin(t*PI*.679),-.129+.022*sin(PI*t)-.149*pow(t,2.3),0);
        sweep(nail,t->axis(Z),t->.09*pow(1-t,.57),t->.073*pow(1-t,.60)*ease(-.12,.23,t),(t,a)->blend(0xff821d,0xe6491d,t),HORN,22,20,1);
    }
    void paint(double t){
        action(t);
        setting();
        posing();
        bicycle();
        web(-1);web(1);
        trunk();wing(-1);wing(1);crown();beak();
        resolve();
        finish();
    }
    public static void main(String[] args)throws Exception{
        if(args.length!=6||!args[0].equals("6"))throw new IllegalArgumentException("./render 6 WIDTH HEIGHT FIRST COUNT TOTAL");
        int width=Integer.parseInt(args[1]),height=Integer.parseInt(args[2]),first=Integer.parseInt(args[3]),count=Integer.parseInt(args[4]),total=Integer.parseInt(args[5]);
        Pelican scene=new Pelican(width,height);
        for(int n=0;n<count;n++){
            scene.paint(6.*(first+n)/total);
            System.out.write(scene.out);
        }
        System.out.flush();
    }
}
