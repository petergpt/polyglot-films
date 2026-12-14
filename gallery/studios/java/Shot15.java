import static java.lang.Math.*;

/** Porcelain magnetic express on a curved elevated way, in the first blossom of spring. */
final class Shot15 extends Weather {
    static final int PEARL=0xfff4eb,INKBLUE=0x152845,LACQUER=0xa62348,CERISE=0xf4527a,
        PETAL=0xffb3c7,ICICLE=0x73ecfe,MARINE=0x306b84,ASH=0x677589,WOOD=0x5f3c4a,CLOUD=0xfaf4f3;
    static final double RAIL=183.4,LENGTH=17.4;
    double lead;
    @Override void scene(){
        lead=-59.18+132.6*t+2.7*t*t;
        double look=1.204-.79*sm(.053,.531,t)-.509*sm(.547,.815,t)-.284*sm(.817,1,t);
        double dist=19.86+2.751*sin(TAU*t+.774)+24.16*sm(.681,1,t);
        T axis=route(lead-5.69);
        V cam=axis.p(dist*sin(look),3.111+2.311*sm(.023,.531,t)+7.814*sm(.682,.91,t),-dist*cos(look));
        view(cam,axis.p(-1.47-4.52*sm(.6,.95,t),2.416+2.981*sm(.41,.836,t),.213),63.36+3.66*sin(PI*t),
          -.041+.091*sin(t*TAU-.7),v(.586,.583,-.581));
        palette(0x224e92,0xe4d3df,0xffdac1,0xbddcff,0x8b91b9,0xcd9aba,1041);
        fill=.618;key=.764;bounce=.36;chroma=1.161;contrast=1.091;bloom=.262;vignette=.441;coarseCloud=true;
        hazeStart=23;sunCore=.016;
        backdrop();
        peaks();
        town();
        way();
        tunnel();
        blossom();
        for(int j=6;j>=0;j--){
            double nose=lead-j*LENGTH;
            if(nose< -108)continue;
            V front=rail(nose-.161),rear=rail(nose-LENGTH+.161);
            T body=along(rear,front).at(front.lerp(rear,.5)).rx(.03*sin(nose/24));
            coach(body,j);
        }
        petals();
    }
    V rail(double s){
        return v(RAIL*sin(s/RAIL),.764*sin(s*.028),RAIL*(1-cos(s/RAIL)));
    }
    T route(double s){
        return along(rail(s-.5),rail(s+.5)).at(rail(s));
    }
    @Override int sky(double x,double y,double z,int px,int py){
        if(y<-.024){
            double d=(-14.2-eye.y)/y;
            double u=eye.x+d*x,v=eye.z+d*z;
            int idx=2*(py*W+px);
            float inv=(float)(1/(d*(forward.x*x+forward.y*y+forward.z*z)));
            depth[idx]=depth[idx+1]=depth[idx+W]=depth[idx+W+1]=inv;
            double wave=fb(u*1.31-7*t,v*1.931+1.8*t);
            double folds=fb(u*2.11+2*wave,v*9.91+9*t);
            double far=sm(21,167,d);
            int water=mix(0x436f97,0xc096ad,sat(.18+.58*far+.41*wave));
            double silk=sm(.522,.821,folds+.24*wave);
            double reef=sm(53,307,d);
            int river=add(hdr(water,.72+.31*wave),0xffdfdf,.17*silk);
            // Reflection of the circular way on the choppy canal.
            double xa=u+(folds-.51)*.697,za=v-RAIL+(wave-.5)*.43;
            double qa=x*x+z*z,b=xa*x+za*z,det=b*b-qa*(xa*xa+za*za-RAIL*RAIL);
            if(det>0){
                double e=(-b-sqrt(det))/qa;
                if(e<0)e=(-b+sqrt(det))/qa;
                double ht=-14.2-e*y;
                if(e>0&&ht<1.91){
                    double s=atan2(xa+x*e,-za-z*e)*RAIL;
                    if(s>-146&&s<151){
                        double off=abs(s-16.02*round(s/16.02));
                        double pillar=sm(1.617,.51,off);
                        double deck=sm(-2.96,-1.83,ht)*sm(1.84,.51,ht);
                        river=blend(river,hdr(0x17334e,1),.563*max(deck,pillar));
                        if(abs(ht)<.411)river=add(river,ICICLE,.27);
                    }
                }
            }
            return blend(river,hdr(horizon,.982),reef);
        }
        int c=skyBase(y,x*sun.x+y*sun.y+z*sun.z);
        double q=fb(227*x+139*z+7*t,621*y)+.136*fb(691*x-41*z,911*y);
        return blend(c,hdr(0xffebd8,1.041),sm(.471,.849,q)*sm(.523,.091,y));
    }
    double elevation(double x,double z){
        double px=(x+23)*.0076,pz=(z-314)*.0088;
        double q=sqrt(px*px+pz*pz),ang=atan2(px,pz);
        double peak=53.71*max(0,1.08-q);
        double ridges=ridged(x*.0128,z*.0142);
        double ridges2=.51+.44*sin(ang*24+2.06*fb(x*.79,z*.691));
        double ridge=13*ridges+8*ridges2*sat(1-q);
        double slope=sm(58,182,z);
        return -12.6+slope*(5.46+peak+18.6*fb(x*.181,z*.227)+ridge)+
               sm(147,227,z)*sm(264,134,z)*17*fb(x*.411,z*.312);
    }
    void peaks(){
        landscape(I,-661,428,62,526,243,112,this::elevation,(x,y,z,n)->{
            double light=sat(.131+.809*n.dot(sun));
            int c=mix(0x1d3461,0x955775,light);
            int snow=mix(0x7197c2,0xfff5ea,light);
            double level=sm(53,57,y+10*n.y+16*(fb(x*1.7,z*1.7)-.5));
            if(y<31)c=mix(0x29516a,c,sm(3,32,y));
            return mix(c,snow,level);
        });
        for(int i=0;i<105;i++){
            V pos=v(-313+577*rnd(i+832)+6*t,4.39+38*rnd(i+483),123+164*rnd(211+i));
            double r=26+48*rnd(i+35);
            puff(pos,r,.26*r,0xe4e5fb,.26,i);
        }
    }
    void town(){
        box(I.to(0,-15,84),478,13.4,44,0x446579,MATTE);
        box(I.to(-303,-14.1,0),39,21.4,378,0x615878,MATTE);
        for(int i=0;i<52;i++){
            T lot=I.to(-244+31*rnd(i+811),-14.1,-131+i*5.29);
            double high=12+32*rnd(i+604);
            box(lot.to(0,high*.5,0),11.7,high,7.92,0x515778,MATTE);
            for(int k=0;k<6;k++)box(lot.to(5.76,high*(.412+k*.077),0),.236,.869,5.94,0xb3807f,MATTE);
        }
        box(I.to(0,-7.92,65),474,1.42,5.18,0x6a7c91,PAINT);
        for(int i=0;i<114;i++){
            double x=-177+3.21*i,z=68+24*rnd(327+i);
            int levels=2+(int)(8*pow(rnd(i+451),3));
            if(i%29==6)levels+=5;
            double span=3.43+5.79*rnd(i+180);
            T g=I.to(x,-8.31,z).ry(.21*rnd(181+i)-.19);
            int c=mix(0x3e5a6e,0xc594ad,rnd(167+i));
            box(g.to(0,1.328*levels,0),span,2.66*levels,4.71,c,MATTE);
            for(int j=0;j<levels;j++){
                T slab=g.to(0,1.329+2.65*j,-2.44);
                box(slab,span*.957,1.21,.221,0x315076,GLASS);
                for(int k=0;k<3;k++)if(rnd(i*621+j*13+k)>.68)box(slab.to((k-1)*span*.274,0,-.131),.212*span,1.11,.124,0xffb362,EMIT);
                box(slab.to(0,-.84,0),span*1.06,.21,.61,ASH);
            }
            box(g.to(0,2.66*levels,0),span*1.069,.4,5.23,INKBLUE);
            box(g.to(0,2.66*levels+.56,0),span*.415,.921,2.44,ASH);
            for(int side:new int[]{-1,1}){
                T edge=g.to(side*.512*span,0,0);
                for(int j=0;j<levels;j++){
                    box(edge.to(0,1.176+2.65*j,0),.177,1.071,3.953,0x405577,GLASS);
                    box(edge.to(0,.387+2.65*j,0),.37,.261,4.691,ASH);
                }
            }
            if(levels>=7)strut(g,v(0,2.66*levels,0),v(0,3.19*levels,0),.087,ASH,METAL);
        }
        for(int i=0;i<6;i++){
            T tower=I.to(-143+i*54,-8.31,113.46+7.13*i);
            double height=26.14+24.11*rnd(i+16);
            T stem=tower.rz(PI/2);
            lathe(stem,ASH,METAL,16,0,5.271,height*.51,1.27,height,.399);
            lathe(stem,INKBLUE,METAL,16,.73*height,1.8,.783*height,4.58,.871*height,3.62,.893*height,.751);
            ring(stem.to(.79*height,0,0),4.42,.307,CERISE,EMIT,26,6);
            bulb(stem.to(height,0,0),.251,CERISE,.642);
        }
        for(int i=0;i<44;i++)cherry(I.to(-152+i*7.21,-7.33,64.31+.781*sin(i)).scale(.79),i+401,false);
    }
    void way(){
        for(int j=-69;j<95;j++){
            double s=j*1.78;
            if(s<lead-158||s>lead+84)continue;
            T g=route(s);
            box(g.to(0,-1.051,0),1.81,1.36,4.26,ASH);
            box(g.to(0,-.312,0),1.82,.36,5.31,0x374960,METAL);
            double shade=sm(lead+1.1,lead-3.13,s)*sm(lead-129,lead-117,s);
            box(g.to(0,-.043,0),1.79,.199,3.48,mix(INKBLUE,0x010b1b,shade));
            for(int k=-1;k<=1;k++){
                box(g.to(.524*k,.071,0),.132,.057,2.41,shade>.6?0x111b2b:0x243c57);
            }
            for(int side:new int[]{-1,1}){
                T curb=g.to(0,.041,2.284*side);
                box(curb,1.791,.43,.681,0xaab1bc,PAINT);
                double rotor=bell(s,lead-4.17,7.12);
                box(curb.to(0,-.13,.374*side),1.72,.103,.103,mix(0x3392b4,ICICLE,.433+.567*rotor),EMIT);
                if(rotor>.013)flash(curb.p(0,-.11,.48*side),1.04,ICICLE,.41*rotor);
                box(curb.to(0,.24,-.17*side),1.807,.18,.271,0x425369,METAL);
                box(curb.to(0,-.561,.401*side),1.779,.107,.152,LACQUER);
                T rail=g.to(0,.147,1.201*side);
                box(rail,1.812,.118,.351,STEEL,CHROME);
                box(rail.to(0,.091,0),1.81,.06,.13,0x36b7ea,EMIT);
                if(j%2==0){
                    box(curb.to(0,-1.181,.041*side),.481,1.18,.452,0x495974);
                    box(curb.to(0,-1.021,.291*side),.294,.168,.182,AMBER,EMIT);
                }
                if(j%9==0){
                    T support=curb.to(0,-1.2,0);
                    beam(support,v(0,0,.434*side),v(0,-4.9,-1.78*side),.761,.85,ASH,PAINT);
                }
            }
            if(j%9==0){
                box(g.to(0,-8.06,0),1.87,13.3,2.36,0x6b7390);
                box(g.to(0,-6.3,0),2.11,.61,2.67,INKBLUE);
                box(g.to(0,-14.71,0),3.15,3.18,4.23,0x313f50);
                for(int side:new int[]{-1,1}){
                    beam(g,v(0,-5.671,0),v(5.12*side,-1.29,0),.551,.78,0x5d7081,PAINT);
                }
            }
        }
    }
    void tunnel(){
        T exit=route(-63.77);
        if(raw(exit.o,0).z<-32)return;
        double r=5.443;
        T root=exit.to(0,2.071,0);
        for(int j=0;j<21;j++){
            double s=-63.77-j*4.91;
            T bracket=route(s).to(0,2.071,0),next=route(s-4.91).to(0,2.071,0);
            ring(bracket,r-.14,.224,ASH,METAL,42,7);
            ring(bracket.to(.227,0,0),r-.171,.062,j%3==0?CERISE:ICICLE,EMIT,46,5);
            if(j==0){
                ring(bracket,r+.748,.98,0x35485c,PAINT,53,12);
                ring(bracket.to(.846,0,0),r+.762,.153,0x7b889f,METAL,53,7);
                ring(bracket.to(.78,0,0),r+.191,.071,CERISE,EMIT,52,5);
            }
            for(int i=0;i<36;i++){
                double a=i*TAU/36,b=(i+1)*TAU/36;
                V p=v(0,r*cos(a),r*sin(a)),q=v(0,r*cos(b),r*sin(b));
                face(bracket.p(p),bracket.p(q),next.p(q),next.p(p),bracket.n(0,-cos(a),-sin(a)),0x0b1424,MATTE);
                if(j==0){
                    T panel=bracket.rx(.5*(a+b)).to(.991,r+.779,0);
                    box(panel,.137,.622,.831,i%6==0?LACQUER:ASH,METAL);
                    box(panel.to(.083,0,0),.09,.196,.473,i%3==0?CERISE:INKBLUE,i%3==0?EMIT:MATTE);
                }
            }
            for(int sign:new int[]{-1,1}){
                if(j==0){
                    box(bracket.to(-.76,-5.331,sign*5.58),4.611,8.41,2.34,ASH);
                    box(bracket.to(0,-.92,sign*5.58),1.81,1.21,1.83,INKBLUE);
                    box(bracket.to(.918,-.92,sign*5.58),.22,.761,1.43,CERISE,EMIT);
                    for(int k=0;k<7;k++){
                        box(bracket.to(1.631,-2.44-k*.866,sign*5.58),.22,.247,1.737,0x263b52,METAL);
                    }
                }
                box(bracket.to(-2.45,1.21,sign*4.72),4.891,.191,.23,ICICLE,EMIT);
            }
            if(j==0){
                for(int sign:new int[]{-1,1}){
                    box(bracket.to(-.218,-9.61,sign*6.11),4.42,12.51,5.171,0x42506c,MATTE);
                    box(bracket.to(.41,.631,sign*7.46),1.16,17.11,2.07,0x526580,METAL);
                    box(bracket.to(1.023,.637,sign*7.46),.276,16.87,1.079,INKBLUE,MATTE);
                    for(int k=0;k<9;k++){
                        T gate=bracket.to(1.276,k*1.663-5.61,sign*7.46);
                        box(gate,.227,1.227,.611,0x556887,METAL);
                        box(gate.to(.13,0,0),.137,.11,.406,k%3==0?CERISE:ICICLE,EMIT);
                    }
                    strut(bracket,v(0,5.91,7.11*sign),v(-24,11.16,7.11*sign),.19,ASH,METAL);
                }
                box(bracket.to(.176,9.511,0),1.271,3.77,17.22,0x485470,PAINT);
                for(int k=0;k<16;k++){
                    T slat=bracket.to(.901,9.165,k*1.01-7.57);
                    box(slat,.241,1.911,.749,INKBLUE,MATTE);
                    box(slat.to(.148,.662,0),.164,.177,.613,0xe09269,EMIT);
                }
                box(bracket.to(.317,11.793,0),1.47,.641,17.332,0x8a748e,METAL);
                box(bracket.to(-.238,-9.81,0),4.21,9.86,14.19,0x42506c,MATTE);
            }
            double height=6.11+4.91*fb(j*.71,31);
            box(bracket.to(-2.517,5.63+.5*height,0),5.49,height,17.23,0x3e5263,MATTE);
            box(bracket.to(-2.517,-9.31,0),5.49,7.64,16.93,0x444e69,MATTE);
            for(int sign:new int[]{-1,1}){
                box(bracket.to(-2.517,-.51,sign*7.46),5.49,13.4,3.916,0x40536b,MATTE);
                box(bracket.to(-2.61,6.1+height,sign*4.61),5.31,1.67,8.32,0x46605c,MATTE);
                cherry(bracket.to(-2.48,6.331+height,sign*3.91),j*79+sign,false);
            }
        }
    }
    void cherry(T g,int id,boolean full){
        int count=full?11:6;
        double bend=.413*sin(id*17.1);
        V p=g.p(0,-.14,0),fork=g.p(bend,2.37,.084);
        rod(p,fork,.29*g.i.len(),WOOD,MATTE,7);
        for(int j=0;j<count;j++){
            int k=id*431+j;
            double ang=j*2.39,r=1.21+2.81*rnd(k+316),h=3.17+2.99*rnd(k+437);
            V crown=g.p(r*cos(ang),h,r*sin(ang));
            V elbow=g.p(.53*r*cos(ang)+bend,h*.709,.51*r*sin(ang));
            rod(fork,elbow,.133*g.i.len(),WOOD,MATTE,6);
            rod(elbow,crown,.067*g.i.len(),WOOD,MATTE,5);
            T bud=g.at(crown).scale(.81+.44*rnd(k+61));
            int c=mix(0x8f385b,0xdc779a,rnd(k+13));
            ball(bud,1.091,.541,1.011,c,MATTE,4,7);
            if(full)for(int k1=0;k1<11;k1++){
                int sid=k*47+k1;
                double d=.51+.943*rnd(sid+31),a=k1*2.42;
                T spray=bud.to(d*cos(a),.86*rnd(sid)-.21,d*sin(a));
                int tint=mix(0xd94b81,0xffe5e7,rnd(sid+33));
                ball(spray,.596,.342,.597,tint,MATTE,3,6);
                for(int m=0;m<29;m++){
                    int id2=sid*71+m;
                    V p2=spray.p(.687*cos(m*2.31)*rnd(id2),.347*sin(m*1.12),-.61*rnd(id2+9));
                    double r2=(.023+.098*rnd(id2+93))*g.i.len();
                    int col=mix(0xcb4372,0xffcce0,rnd(id2+627));
                    sprite(p2,r2,r2*.851,col,.867,2,id2);
                }
            }
        }
    }
    void blossom(){
        for(int i=-8;i<=14;i++){
            double s=i*10.11;
            if(s<lead-112||s>lead+75)continue;
            T g=route(s).to(0,-6.38,13.67+2.76*sin(i*19));
            box(g.to(0,-4.318,.137),11.91,8.81,7.71,0x3b5767,MATTE);
            box(g.to(0,.39,.174),11.871,1.14,8.37,0x84909a);
            for(int j=0;j<2;j++){
                T tree=g.to(4.16*j-2.941,.981,1.17*sin(i+j)).scale(1.17+.51*rnd(317+i*11+j));
                cherry(tree,i*13+j+418,s>lead-95&&s<lead+46);
            }
        }
    }
    double section(double x,int what){
        double q=sm(1.91,8.53,x),nose=sm(7.14,8.53,x);
        return switch(what){
            case 0->1.926-.58*q-1.313*nose;
            case 1->1.828-1.213*sm(1.136,6.857,x)-.576*nose;
            case 2->2.368-.858*sm(1.68,7.48,x)-.14*nose;
            default->1.211;
        };
    }
    double signed(double f,double exponent){return copySign(pow(abs(f),exponent),f);}
    V shell(double x,double angle,boolean driver,double offset){
        double h=driver?section(x,1):1.828,w=driver?section(x,0):1.926,y=driver?section(x,2):2.368;
        double p=.531+(driver?.379*sm(2.16,8.54,x):0);
        return v(x,y+(h+offset)*signed(cos(angle),p),(w+offset)*signed(sin(angle),p));
    }
    void coach(T g,int index){
        boolean lead=index==0;
        int n=lead?81:17,m=lead?62:28;
        P[] last=new P[m+1];
        for(int i=0;i<=n;i++){
            double x=17.053*i/n-8.5265;
            P prev=null,old=null;
            for(int k=0;k<=m;k++){
                double a=k*TAU/m,angle=abs(a-PI);
                V p=shell(x,a,lead,0);
                V tx=shell(x+.01,a,lead,0).sub(p),ty=shell(x,a+.003,lead,0).sub(p);
                V normal=g.n(ty.cross(tx));
                int c=PEARL,mat=ENAMEL;
                if(angle<.811){c=INKBLUE;mat=METAL;}
                if(angle>.81&&angle<1.119){c=LACQUER;mat=ENAMEL;}
                if(angle>1.119&&angle<1.23){c=GOLD;mat=METAL;}
                
                if(lead&&x>6.83&&angle<1.39){c=INKBLUE;mat=ENAMEL;}
                P pt=point(g.p(p),normal,c,mat);
                if(i>0&&k>0)quad(old,last[k],pt,prev);
                if((i==0||i==n)&&k>0){
                    V ctr=g.p(x,lead?section(x,2):2.368,0);
                    tri(point(ctr,g.i.mul(i==0?-1:1),i==0?ASH:PEARL,PAINT),prev,pt);
                }
                old=last[k];last[k]=prev=pt;
            }
        }
        if(lead)windshield(g);
        for(int side:new int[]{-1,1}){
            T face=g.to(-.171,2.612,1.931*side);
            double end=lead?1.798:8.013;
            int count=lead?5:9;
            double start=-7.932;
            for(int j=0;j<count;j++){
                double x=lerp(start,end,(j+.5)/count);
                T pane=face.to(x,0,0);
                box(pane,1.632,1.277,.107,0x12334d,GLASS);
                box(pane.to(0,.36,.083*side),1.576,.181,.029,0x336497,METAL);
                if(j!=0&&j+1!=count)box(pane.to(0,.497,.089*side),1.357,.047,.031,0xffb67d,EMIT);
                for(int k:new int[]{-1,1}){
                    box(pane.to(.464*k,-.432,.071*side),.39,.319,.059,0x131e33,MATTE);
                    if((index+j+k)%3==1){
                        ball(pane.to(.464*k,-.121,.078*side),.134,.164,.023,0x161a2b,MATTE,6,8);
                        ball(pane.to(.464*k,-.437,.078*side),.218,.244,.047,0x1d2436,MATTE,5,8);
                    }
                }
                box(pane.to(0,.709,0),1.831,.082,.114,INKBLUE,PAINT);
                box(pane.to(0,-.749,.057*side),1.82,.074,.112,0x133457,METAL);
                if(j==0||j+1==count){
                    T door=pane.to(0,-.332,.021*side);
                    box(door,1.524,2.603,.202,0xb8bed3,PAINT);
                    box(door.to(0,.063,.197*side),.049,2.471,.041,0x28516e);
                    for(int k:new int[]{-1,1}){
                        box(door.to(.324*k,.316,.129*side),.492,.939,.061,0x16334e,GLASS);
                        box(door.to(.687*k,.039,.111*side),.036,2.42,.041,0x556379,METAL);
                        box(door.to(.241*k,-.521,.128*side),.071,.334,.061,0x6e869b,METAL);
                    }
                    box(door.to(0,-1.16,.123*side),1.376,.128,.069,LACQUER);
                    box(door.to(0,1.13,.127*side),1.341,.099,.049,0x26314d);
                    box(door.to(0,.962,.13*side),.71,.058,.06,AMBER,EMIT);
                    box(door.to(0,1.234,-.061*side),1.732,.097,.454,ASH);
                }
            }
            for(int i=0;i<32;i++){
                double x=-8.414+.526*i;
                for(double angle:new double[]{1.971,2.44}){
                    V a=shell(x,angle*side,lead,.021),b=shell(x+.526,angle*side,lead,.021);
                    line(g.p(a),g.p(b),angle>2?.043:.037,angle>2?ICICLE:0x94404b,.893);
                }
            }
            if(lead){
                for(int i=0;i<31&&side*g.k.dot(eye.sub(g.o))>3;i++){
                    double f=i/31.,u=(i+1)/31.;
                    V p=shell(6.18+1.726*f,(1.18-.441*f)*side,true,.042);
                    V q=shell(6.18+1.726*u,(1.18-.441*u)*side,true,.042);
                    line(g.p(p),g.p(q),.229,0x141f34,.801);
                    line(g.p(p).ma(g.k,side*.04).add(0,.047,0),g.p(q).ma(g.k,side*.04).add(0,.047,0),.097,0x78deff,1.631);
                    if(i==18)flare(g.p(p).add(0,.126,0),1.214,ICICLE,1.29);
                }
                for(int tt=0;tt<41;tt++){
                    double u=tt/41.,v=(tt+1)/41.;
                    double a=1.681+.29*sm(.19,.711,u),b=1.681+.29*sm(.19,.711,v);
                    V p=shell(.917+6.84*u,a*side,true,.041);
                    V q=shell(.917+6.84*v,b*side,true,.041);
                    line(g.p(p),g.p(q),.037,0x713449);
                    V j=shell(.917+6.84*u,(a+.051)*side,true,.034);
                    V k=shell(.917+6.84*v,(b+.051)*side,true,.034);
                    line(g.p(j),g.p(k),.048,BRASS);
                }
                for(int k=0;k<6;k++){
                    T vent=g.to(1.737+.193*k,1.327,side*(1.971-.019*k)).rz(-.189);
                    box(vent,.084,.161,.157,0x14253b,PAINT);
                }
            }
        }
        for(int i=0;i<(lead?2:3);i++){
            T unit=g.to(-5.31+5.204*i,4.176,0);
            box(unit,3.37,.183,1.411,ASH);
            for(int j=0;j<11;j++)box(unit.to(-1.29+.24*j,.114,0),.132,.079,1.228,0x46586d);
        }
        if(index<6){
            T hinge=g.to(-8.731,2.32,0);
            box(hinge,.711,3.211,3.118,INKBLUE,MATTE);
            for(int j=-2;j<=2;j++)box(hinge.to(.11*j,0,0),.057,3.327,3.247,ASH);
        }
    }
    void windshield(T g){
        int n=38,m=36;
        P[] last=new P[m+1];
        for(int i=0;i<=n;i++){
            double u=i/(double)n;
            P prev=null,old=null;
            V prior=null;
            for(int k=0;k<=m;k++){
                double v=2.*k/m-1;
                double x=1.469+u*(4.17-.74*v*v);
                double a=v*(1.37-.51*ease(u));
                V p=shell(x,a,true,.063);
                V tx=shell(x+.014,a,true,.063).sub(p),ty=shell(x,a+.006,true,.063).sub(p);
                V normal=g.n(ty.cross(tx));
                P pt=point(g.p(p),normal,0x09243f,GLASS);
                if(i>0&&k>0)quad(old,last[k],pt,prev);
                if((i==0||i==n||i==6||i==n-2)&&k>0)line(g.p(prior),g.p(p),i==6?.083:.056,i==6?INKBLUE:0x586e7b);
                if(i>0&&(k==0||k==m||k==m/2||k==5||k==31)){
                    double uu=(i-1.)/n;
                    V v0=shell(1.469+uu*(4.17-.74*v*v),v*(1.37-.51*ease(uu)),true,.077);
                    line(g.p(v0),g.p(p),k==m/2?.029:.06,0x293c56);
                }
                old=last[k];last[k]=prev=pt;prior=p;
            }
        }
    }
    void petals(){
        for(int j=0;j<5710;j++){
            int id=j+372;
            double s=211*rnd(id*131)-77;
            if(s<lead-44||s>lead+24)continue;
            double q=(lead-s+4.29)/24;
            double stage=sm(-.05,.67,q);
            double phase=rnd(id+52)*TAU;
            double y=2.89+5.21*sin(phase)+2.24*sin(phase+q*3.12)+.961*stage;
            double z=5.311+5.14*rnd(id+179)-stage*(16.61+4.124*rnd(id+31));
            y+=1.9*sin(11*q+phase)*stage;
            V p=route(s).p(3.141*stage,y,z);
            double r=.023+.082*rnd(id+117);
            T petal=I.at(p).rx(2*phase+8*t).rz(phase+17*t);
            int c=mix(0xfe89ba,0xffe8ec,rnd(id+31));
            face(petal,v(-r,0,0),v(0,.16*r,-.582*r),v(r,0,0),v(0,.18*r,.691*r),c,SILK);
            if(j%7==0)sprite(p,r*1.14,r*1.14,PETAL,.32,2,j);
        }
    }
}
