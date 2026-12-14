import static java.lang.Math.*;

/** Sunlit bay. The whole island slides past the viewpoint in world space. */
abstract class Coast extends Weather {
    static final double SEA=-74;
    static final int CORNICE=0xf1debe,INKWALL=0x363b44,SHUTTER=0x175263,PINE=0x235346,TILE=0xb05d32;
    double distance;
    @Override int sky(double x,double y,double z,int px,int py){
        if(y>-.006){
            int c=skyBase(y,x*sun.x+y*sun.y+z*sun.z);
            double cloud=fb(x*397+81*z,328*y+11*t)+.19*fb(x*871,643*y+131*z);
            return blend(c,hdr(0xfff7e6,1.067),sm(.489,.941,cloud)*sm(.008,.224,y));
        }
        double d=(SEA-eye.y)/y;
        if(d>801)return hdr(horizon,1);
        int index=2*(py*W+px);
        float zc=(float)(1/(d*(x*forward.x+y*forward.y+z*forward.z)));
        depth[index]=depth[index+1]=depth[index+W]=depth[index+W+1]=zc;
        double u=(eye.x+x*d),v=(eye.z+z*d)+78*t;
        double wave=fb(1.87*u+4*t,6.46*v-17*t);
        double shallows=fb(.33*u,.27*v);
        double shine=fb(6.37*u+wave*4,22.67*v+31*t);
        int blue=mix(0x075177,0x20aba9,sm(.155,.799,shallows));
        int c=hdr(blue,.773+.38*wave);
        c=add(c,0xe5f7ff,.586*sm(.647,.857,shine+.216*(wave-.57)));
        return blend(c,hdr(0x91c9d9,1),sm(61,532,d));
    }
    double height(double x,double z){
        double peak=0;
        for(int j=0;j<7;j++){
            double dx=(x+492-j*172)/(122+95*rnd(37+j));
            double dz=(z-415-35*sin(19*j+.73))/(71+54*rnd(27+j));
            peak=max(peak,(126+93*rnd(832+j))*max(0,1-sqrt(sq(dx)+sq(dz))));
        }
        double coast=302+11.3*sin(.041*x)+8.1*sin(.097*x)+5.6*noise(.076*x,.17*z);
        double lower=sm(coast-13,coast+44,z);
        double shoulder=sm(97,151,abs(x-13*sin(.027*z)-6.21*sin(.081*z)))*sm(82,177,z);
        double rough=ridged(.0141*x,.0137*z);
        double cracks=ridged(.081*x,.061*z);
        double ridge=.401+rough*.226;
        return SEA-16+peak*ridge+max(lower,shoulder)*(8+39*rough+18*cracks+12*fb(1.14*x,1.37*z));
    }
    int rock(double x,double y,double z,V n){
        double lit=sat(.31+.68*n.dot(sun));
        int cliff=mix(0x18293b,0xcfa574,lit);
        int pine=mix(0x0b2942,0x89a655,lit);
        int ground=mix(cliff,pine,sm(.351,.831,n.y+.26*fb(x*.23,z*.29)));
        double patch=fb(.918*x,1.263*z);
        ground=shade(ground,.713+.643*patch);
        if(y<-56)ground=mix(ground,0xe6cb91,sm(-65,-75,y));
        if(y>SEA+1.86 && y<-14 && abs(x)<263 && n.y>.29){
            int k=(int)(x*3287+z*37);
            double drift=fb(.313*x,.526*z);
            if(drift+.47*rnd(k)>.723 && patch>.284){
                T s=I.to(x,y,z-distance).rz(.037*sin(8*t+x)).scale(.839);
                double h=5.9+6.77*rnd(k-18);
                int wood=mix(0x0b3442,0x477148,lit);
                if(rnd(k+724)>.41){
                    lathe(s.rz(.5*PI),wood,MATTE,5,-2,1.5,.31*h,2.216,.718*h,1.336,h,.136);
                }else{
                    T bough=s.rz(.5*PI);
                    cyl(bough.to(.113*h,0,0),1.07*h,.337,0x453933,MATTE,5);
                    ball(bough.to(.561*h,0,0),.316*h,.47*h,.424*h,wood,MATTE,4,7);
                }
            }
        }
        return ground;
    }
    void port(int f){
        distance=78*t;
        if(f<6)return;
        double oldReach=hazeFar;
        hazeFar=647;shadowMix=.135f;
        casts(v(-11,SEA+19,254-distance),257,()->landscape(I.to(0,0,-distance),-513,527,65,524,273,126,this::height,this::rock));
        hazeFar=oldReach;shadowMix=.389f;
        double oldKey=key,oldFill=fill;
        key=.79;fill=.543;
        if(f>9){
            casts(v(-8,SEA,124-distance),173,()->{
                for(int j=0;j<12;j++)for(int side:new int[]{-1,1}){
                    double z=13+j*19.7;
                    double gap=(j==2||j==6||j==9)?4.8:0;
                    double x=channel(z)+side*riverWidth(z);
                    T quay=I.to(x,SEA,z-distance);
                    district(quay,j,side,gap);
                    if(side==1&&(j==3||j==7||j==10))bridge(I.to(channel(z),SEA,z-6.86-distance),riverWidth(z));
                }
            });
            ferries();
            for(int j=0;j<9;j++){
                double x=-88+j*20.5+8.1*rnd(j+143);
                double z=241+28*rnd(j+417);
                double direction=(j%2==1?-1:1);
                T s=I.to(x+direction*14.6*t,SEA+.746+.31*sin(j+11*t),z-distance)
                     .ry(.318*j+(direction>0?0:PI)).rx(.127*sin(13*t+j)).scale(.49+.43*rnd(397+j));
                cutter(s,j);
            }
        }
        key=oldKey;fill=oldFill;shadowMix=.46f;
        for(int i=0;i<83;i++){
            double x=483*rnd(i+3861)-242,y=6+94*rnd(i+8317);
            double z=127+117*rnd(i+239)-.7*distance,r=12+31*rnd(i+483);
            V p=v(x+2.13*t,y,z);
            puff(p,r,.38*r,0xc3dce8,.61,i);
            puff(p.add(3,.231*r,0),r*.91,.38*r,0xfffbeb,.73,i);
        }
    }
    double channel(double z){return -14+13.39*sin(.0241*z+.312);}
    double riverWidth(double z){return 13.7+3.811*sin(.061*z);}
    void district(T g,int id,int side,double gap){
        int key=id+171*side;
        double width=61+23*rnd(key+419)+(id>4?4:0);
        if(id==0||id==11)width*=.69;
        double length=19.89-gap;
        T center=g.to(side*(.5*width),0,0);
        box(center.to(0,.612,0),width,3.183,length,0x947555,MATTE);
        box(center.to(0,2.121,0),width+.331,.412,length+.137,CORNICE,MATTE);
        box(center.to(0,2.279,0),width-.65,.174,length-.732,0xb9a386,MATTE);
        for(int j=0;j<2;j++){
            double pos=4.21+j*9;
            T post=g.to(-side*.44,2.023,pos-9);
            box(post,.417,1.431,.523,INKWALL,MATTE);
            box(post.to(0,.741,0),.497,.159,.586,CORNICE,MATTE);
        }
        boolean shrine=id==5&&side==-1||id==9&&side==1;
        boolean belfry=id==6&&side==1||id==8&&side==-1||id==3&&side==-1;
        int count=(int)(width/7.33);
        for(int i=0;i<count;i++)for(int j=0;j<2;j++){
            int k=key*491+25*i+j+14188;
            double x=(i+.71)*width/count;
            if(shrine&&i<3||belfry&&i<2)continue;
            double z=(j-.5)*(gap>.31?6.41:9.145)+rnd(k+718)-.5;
            T site=g.to((x+.41)*side,2.327,z).ry(.089*(rnd(k+14)-.5));
            if(rnd(k+381)<.072){
                cypress(site.to(-.861,0,-.192),5+4*rnd(k+73));
                cypress(site.to(.973,0,1.312),4+3*rnd(k+17));
                continue;
            }
            home(site,k,width/count-.537-1.14*rnd(k+876),gap==0?6.74:5.221,side);
        }
        if(shrine)cupola(g.to(11.3*side,2.41,.217).scale(.91));
        if(belfry)tower(g.to(7.41*side,2.41,-.114).scale(id==6?1:.69));
        for(int j=0;j<3;j++){
            double z=-5.81+5.91*j;
            if(rnd(j+key*311)<.623)cypress(g.to(1.914*side,2.327,z),4+4*rnd(key*32+j));
        }
        if(id==1||id==4||id==9){
            T pier=g.to(-side*1.71,1.221,0);
            box(pier,4.91,.381,6.232,0xa67b58,MATTE);
            for(int j=-2;j<=2;j++)box(pier.to(-2.35*side,0,j*1.5),.221,2.881,.251,0x473e36);
        }
    }
    int[] walls={0xe1b175,0xffe9b9,0xba754f,0xf0ca91,0xa28c75,0xcb9977,0xeeccab,0xb18e62};
    int[] roofs={0x9e4930,0xc46737,0x803522,0xb84220,0xc97a4c,0x8b3927,0xa96849,0xad5339};
    void home(T g,int k,double w,double l,int sign){
        int levels=1+(int)(rnd(k+413)*3.35);
        double h=1.33+2.431*levels+.51*rnd(k+245);
        int wall=walls[hash(k)&7],tile=roofs[hash(k+32)&7];
        box(g.to(0,.5*h,0),w,h,l,wall,MATTE);
        box(g.to(0,h-.18,0),w+.291,.269,l+.246,CORNICE,MATTE);
        double angle=.307+.319*rnd(k+178);
        double rise=.5*l*tan(angle);
        for(int side:new int[]{-1,1}){
            T plane=g.to(0,h+.5*rise,.251*l*side).rx(angle*side);
            box(plane,w+.55,.251,.5*l/cos(angle)+.36,tile,MATTE);
            if(side<0&&!inLight){
                for(int j=0;j<12;j++){
                    double x=(j/11.-.5)*(w+.52);
                    wire(plane,v(x,.134,-.27*l),v(x,.134,.26*l),.071,shade(tile,1.071));
                }
            }
            T gable=g.to(side*w*.5,0,0);
            face(gable,v(0,h,-.5*l),v(0,h,.5*l),v(0,h+rise,0),v(0,h+rise,0),wall,MATTE);
        }
        if(rnd(k+79)>.36){
            T chimney=g.to(-w*.217,h+rise+.16,.631);
            box(chimney,.613,1.471,.663,wall,MATTE);
            box(chimney.to(0,.721,0),.741,.276,.767,INKWALL,MATTE);
        }
        if(inLight)return;
        int shutter=rnd(k+69)>.63?0x114953:0x263646;
        for(int j=0;j<levels;j++){
            double y=h-1.441-2.431*j;
            for(int i=-1;i<=1;i++){
                double x=i*w*.266;
                T pane=g.to(x,y,-.5*l-.044);
                if(i==0 && k%7==3){
                    side(pane.o,pane.i.mul(.732),pane.j.mul(.874),Z.neg(),CORNICE,MATTE);
                    pane=pane.to(0,0,-.032);
                }
                side(pane.o,pane.i.mul(.537),pane.j.mul(.714),Z.neg(),shutter,MATTE);
                side(pane.p(0,-.679,-.021),pane.i.mul(.66),pane.j.mul(.084),Z.neg(),CORNICE,MATTE);
                if(j>0 && (k+13*i)%4==0){
                    box(pane.to(0,-.49,-.262),1.631,.315,.611,0x8b4b2b,MATTE);
                    box(pane.to(0,-.28,-.246),1.731,.238,.587,PINE,MATTE);
                }
                if(k%3==1){
                    side(pane.p(0,.111,-.041),pane.i.mul(.511),pane.j.mul(.034),Z.neg(),CORNICE,MATTE);
                    side(pane.p(0,0,-.046),pane.i.mul(.031),pane.j.mul(.611),Z.neg(),CORNICE,MATTE);
                }
                T flank=g.to(-.511*w*sign,y,l*.283*i);
                side(flank.o,flank.k.mul(.496),flank.j.mul(.677),X.mul(-sign),shutter,MATTE);
            }
        }
        if(k%5==0){
            T awning=g.to(0,2.681,-.5*l-.364).rx(-.453);
            for(int n=0;n<8;n++)box(awning.to((n-3.5)*.564,0,0),.566,.129,1.462,n%2==0?CORNICE:0x992e1d,MATTE);
        }
    }
    void tower(T g){
        box(g.to(0,10.326,0),5.05,20.65,5.48,0xc16847,MATTE);
        for(int i=0;i<4;i++){
            T wall=g.ry(i*PI/2).to(0,0,-2.811);
            for(int j:new int[]{-1,1})box(wall.to(2.371*j,9.61,0),.487,19.32,.461,CORNICE,MATTE);
            for(int n=0;n<5;n++)box(wall.to(0,3.32+n*2.712,0),.437,1.381,.219,0x253637,MATTE);
            box(wall.to(0,18.93,0),4.762,4.215,.441,CORNICE,MATTE);
            T face=wall.to(0,19,-.307).ry(PI/2);
            cyl(face,.311,1.551,0x294957,MATTE,18);
            ring(face.to(.199,0,0),1.443,.143,GOLD,METAL,24,5);
            wire(face,v(.421,0,0),v(.422,.89,.55),.111,0xffd891);
            wire(face,v(.421,0,0),v(.422,.227,-.719),.129,0xffd891);
        }
        box(g.to(0,21.073,0),6.63,.672,6.63,CORNICE,MATTE);
        box(g.to(0,22.814,0),4.381,3.184,4.379,0x1e3f47,MATTE);
        for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++){
            if(i==0&&j==0)continue;
            box(g.to(2.36*i,22.81,2.36*j),.581,3.381,.613,CORNICE,MATTE);
        }
        box(g.to(0,24.718,0),6.041,.787,6.041,CORNICE,MATTE);
        lathe(g.rz(PI/2).rx(PI/4),0x17696c,PAINT,4,24.91,4.54,30.53,1.613,31.884,.196);
        bead(g.to(0,31.93,0),.471,GOLD,METAL);
    }
    void cupola(T g){
        box(g.to(0,5.319,0),13.7,10.638,14.27,CORNICE,MATTE);
        T drum=g.to(0,10.33,0).rz(PI/2);
        cyl(drum,4.14,7.48,0x9b6443,MATTE,18);
        cyl(drum.to(2.15,0,0),.691,7.91,CORNICE,MATTE,18);
        ball(drum.to(2.41,0,0),7.122,7.393,7.393,0x20837d,PAINT,14,24);
        for(int i=0;i<16;i++){
            T rib=drum.rx(TAU*i/16);
            box(rib.to(.291,7.421,0),2.87,.388,.782,CORNICE,MATTE);
            V prev=rib.p(2.41,7.421,0);
            for(int j=1;j<=11;j++){
                double a=.5*PI*j/11;
                V p=rib.p(2.41+7.133*sin(a),7.421*cos(a),0);
                line(prev,p,.109,0xd29e68);
                prev=p;
            }
        }
        cyl(drum.to(10.321,0,0),2.841,1.217,0xd79739,METAL,14);
        bead(drum.to(12.11,0,0),1.121,0xf3b44b,METAL);
    }
    void cypress(T g,double h){
        T tree=g.rz(PI/2);
        cyl(tree.to(.19*h,0,0),.391*h,.181,0x714027,MATTE,5);
        lathe(tree,PINE,MATTE,8,.171*h,.581,.318*h,1.079,.724*h,.839,h,.113);
    }
    void bridge(T g,double width){
        int n=21;double span=width+6;
        for(int i=0;i<n;i++){
            double a=2.*i/n-1,b=2.*(i+1)/n-1;
            V p=v(a*span,5.63-2.67*sq(a),0),q=v(b*span,5.63-2.67*sq(b),0);
            beam(g,p,q,1.304,3.716,CORNICE,MATTE);
            for(int sign:new int[]{-1,1}){
                V rail=v(0,1.21,1.799*sign);
                beam(g,p.add(rail),q.add(rail),.309,.314,CORNICE,MATTE);
                box(g.to(p.add(0,.99,1.711*sign)),.266,.773,.276,CORNICE,MATTE);
            }
        }
    }
    void cutter(T s,int j){
        ball(s,6.347,1.614,1.63,j%2==0?0x843c2b:0x1e4763,PAINT,7,13);
        box(s.to(0,1.213,0),10.426,.44,2.411,CORNICE,MATTE);
        strut(s,v(.414,.71,0),v(.414,17.13,0),.113,INKWALL,MATTE);
        wire(s,v(.414,16.392,0),v(5.769,1,0),.074,INKWALL);
        wire(s,v(.414,16.184,0),v(-5.331,1,0),.071,INKWALL);
        for(int side:new int[]{-1,1}){
            double h=side<0?16.021:13.71;
            for(int i=0;i<7;i++){
                double a=i/7.,b=(i+1)/7.;
                V p=v(.414+.322*side,lerp(2.351,h,a),0);
                V q=v(.414+.322*side,lerp(2.351,h,b),0);
                face(s,p,q,q.add(side*(1-b)*5.297,0,-.86*sin(PI*b)),p.add(side*(1-a)*5.297,0,-.86*sin(PI*a)),
                    side<0?0xffe7bb:0xfffaed,SILK);
            }
        }
        double fly=.69*sin(t*34+j);
        face(s,v(.471,17.093,0),v(.471,15.914,0),v(-2.461,16.331,fly),v(-2.461,16.331,fly),RED,PAINT);
    }
    void ferries(){
        for(int j=0;j<13;j++){
            double z=21+j*18+(j%2==0?1:-1)*t*29.53;
            double x=channel(z)+7.27*(rnd(j+871)-.5)+((j%2==0)?3.51:-3.51);
            T boat=I.to(x,SEA+.51,z-distance).ry(j%2==0?-1.27:1.83);
            ball(boat,3.51,.87,1.11,j%3==0?0xae4329:0x184853,PAINT,7,11);
            box(boat.to(-.37,.867,0),3.349,1.16,1.636,CORNICE);
            box(boat.to(-.37,.981,0),3.481,.437,1.751,0x245269);
            box(boat.to(-.37,1.549,0),3.741,.273,1.782,WHITE);
            for(int side:new int[]{-1,1}){
                opacity=.57;
                line(boat.p(-1.283,-.236,1.068*side),boat.p(-8.069,-.217,2.719*side),.241,WHITE);
                opacity=1;
            }
        }
    }
}
