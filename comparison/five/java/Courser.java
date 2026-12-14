import java.awt.*;
import java.awt.geom.*;
import java.awt.image.*;

/** Courser. The horse is constructed from skeins stretched between anatomical splines. */
final class Courser extends Film {
    static final int TRACK=822;
    static final int BRONZE=0xf94d18,COPPER=0xff7529,GOLD=0xffc881,FIRE=0xffecd1;
    BufferedImage light;
    int[] raw;
    Graphics2D g;
    double phase,cycles,travel,up,reach,baseX,baseY,slope,direction,beat;
    double hot,neckDX,neckDY,headTilt;
    AffineTransform body;
    record P(double x,double y) {
        P plus(double dx,double dy){return new P(x+dx,y+dy);}
        P at(P q,double m){return new P(mix(x,q.x,m),mix(y,q.y,m));}
        double dist(P q){return len(q.x-x,q.y-y);}
    }
    static double[] bez(double x,double y,double a,double b,double c,double d,double z,double w){return new double[]{x,y,a,b,c,d,z,w};}
    P world(double x,double y){return new P(baseX+cos(slope)*x*reach-sin(slope)*y,baseY+sin(slope)*x*reach+cos(slope)*y);}
    double cycle(double time){double u=time-3; return .309+time*1.66+.095*(u+Math.sqrt(u*u+.13));}
    double travel(double phase){double u=phase-5.29;return 1840*phase+185*(u+Math.sqrt(u*u+.25));}
    double pulse(double delay){return Math.exp(-sq((t-3.08-delay)*4.9));}
    void setup(){light=surface(w,h);raw=pixels(light);}
    void pose(){
        cycles=cycle(t);phase=frac(cycles); travel=travel(cycles);
        up=s(2.73,3.45,t);
        beat=cycles*T;
        reach=1+.038*up-.027*cos(beat+.76);
        baseX=1066+14*sin(.8*t)+16*sin(beat-.44)+9*up;
        baseY=450+20*cos(beat-1.83)+5*sin(2*beat-2.13)+3*sin(4*t);
        slope=.049*cos(beat-2.97)+.009*sin(beat*2);
        direction=sin(beat+1.);
        neckDX=20*up-8*cos(beat-.16);neckDY=10+12*cos(beat-2.33)+9*sin(2*beat+.9);
        headTilt=.074*cos(beat-2.27)+.025*up+.013*sin(3*t);
        hot=pulse(.02);
        body=new AffineTransform();
        body.translate(baseX,baseY); body.rotate(slope); body.scale(reach,1);
    }
    void horizon(){
        // Three receding ridges, the closest cut through with mountain pines.
        for(int j=0,p=0;j<h;j++){
            double y=(j+.5)/sy;
            int base=blend(0x050a18,0x244b67,s(5,620,y));
            for(int i=0;i<w;i++,p++) {
                double x=(i+.5)/sx;
                double haze=noise(x*.003+travel*.00016,y*.014)+.35*noise(.011*x+travel*.00037,y*.05);
                double veil=.17*(1-s(120,700,Math.abs(y-488)))*(.3+.9*haze);
                data[p]=add(mult(base,1-.34*sq((x-994)/1025)),0x597496,veil);
            }
        }
        Graphics2D bg=graphics(frame);
        for(int z=0;z<172;z++){
            int key=1352*z+379;
            double x=mod(2070*rnd(key)-travel*.008,2070)-75;
            double y=351*rnd(key+1), r=.5+1.4*sq(rnd(key+2));
            fill(bg,oval(x,y,r,r),0xa8e4ff,.14+.55*rnd(key+4));
        }
        for(int k=0;k<4;k++){
            double drift=travel*(.014+.011*k+.008*k*k);
            Path2D ridge=new Path2D.Double();
            ridge.moveTo(-1,720);
            for(int j=3*((int)drift/3)-3;j<drift+1925;j+=3){
                double x=j-drift;
                double y=356+k*87+(104-19*k)*sin(.005*j+k*4.2)
                    +64*noise(j*.007,16+k*17)+20*noise(j*.03,k*9)+10*noise(j*.074,59+k*29);
                if(k==3)y-=16*rnd(j+3258);
                ridge.lineTo(x,y);
            }
            ridge.lineTo(1924,725);ridge.closePath();
            fill(bg,ridge,new int[]{0x203955,0x192d45,0x102238,0x0b192a}[k],.97);
        }
        bg.setPaint(new GradientPaint(0,502,alpha(0x24536c,0),0,707,alpha(0x52869c,.33)));
        bg.fill(rect(0,502,1920,218));
        for(int j=0;j<145;j++){
            double x=mod(2380*rnd(7*j)-.18*travel,2380)-130;
            double y=623+noise((x+.18*travel)*.008,6)*44+18*rnd(j*16);
            double r=1+2.2*rnd(3*j);
            int c=rnd(7*j+4)>.22?0x9ccfe7:0xffcf94;
            if(j%3==0)glow(bg,x,y,12*r,c,.24);
            fill(bg,oval(x,y,r*1.6,r*.58),c,.38+.42*sin(j)*sin(j));
        }
        bg.dispose();
    }
    // Interpolated bands of tension between illuminated muscle contours.
    void skein(int key,int count,double[] a,double[] b,double strength,double twist,double power) {
        for(int j=0;j<count;j++) {
            int k=key+j*83;
            double u=(j+.75*rnd(k))/count;
            double n1=rnd(k+8), n2=rnd(k+55), n3=rnd(k+12);
            double m=s(.0,.48,Math.abs(.5-u));
            double d=sin(PI*u);
            double bend=twist*d*(n1-.39);
            double r=(u-.5)*.19;
            double q0=sat(u+r*.2+bend*.003);
            double q1=sat(u+r*.3-bend*.003);
            double q2=sat(u-r*.5+bend*.006);
            double q3=sat(u+r*.1-bend*.002);
            Path2D p=cubic(mix(a[0],b[0],q0),mix(a[1],b[1],q0),
                    mix(a[2],b[2],q1)+bend*.65,mix(a[3],b[3],q1)-bend,
                    mix(a[4],b[4],q2)-bend*.63,mix(a[5],b[5],q2)+bend,
                    mix(a[6],b[6],q3),mix(a[7],b[7],q3));
            int colour=blend(BRONZE,GOLD,s(.28,.996,n2)+.23*power);
            if(n2>.954)colour=blend(0xffddb0,FIRE,power);
            double intensity=strength*(.33+.6*n3)*(.45+.67*m+.35*sq(sin(13*u+k*.00015)))*(1+.5*power);
            if(n2>.952)intensity*=1.66;
            stroke(g,p,colour,intensity,.53+1.03*n3*n3+.85*power+.3*m);
        }
    }
    void contour(double strength,double...xy){
        Path2D p=cubic(xy);
        stroke(g,p,0xd84b1a,strength*.39,4.1);
        stroke(g,p,GOLD,strength,1.38);
    }
    void body(){
        
        double dx=neckDX,dy=neckDY;
        Path2D p=cubic(-420,-30,-436,-150,-315,-196,-177,-156,
                -43,-116,95,-149,170,-171,
                259,-204,341+dx,-324+dy,478+dx,-282+dy,
                527+dx,-276+dy,534+dx,-209+dy,478+dx,-157+dy,
                420+dx,-101+dy,348,-117,330,1,
                328,94,249,122,112,130,
                -83,160,-91,63,-234,99,
                -361,160,-417,110,-420,-30);
        fill(g,p,0x21101a,1);
        stroke(g,p,BRONZE,.8,2.8);
        // Barrel and the long sweep of the lateral back muscles.
        skein(118,127,bez(-384,-63,-275,-264,-144,-76,176,-174),
                bez(-330,114,-190,-20,-96,166,215,107),.73,40,hot*.29);
        skein(500,85,bez(-337,-67,-129,-179,59,-43,253,-144),
                bez(-317,72,-161,-23,56,208,263,87),.48,-62,hot*.5);
        skein(415,49,bez(-368,-124,-229,-234,-108,-70,171,-174),
                bez(-309,-109,-114,-108,-49,-72,201,-152),.78,13,hot);
        skein(670,36,bez(-228,85,-57,36,-28,161,188,114),
                bez(-248,94,-53,56,-79,174,204,120),.82,15,hot);
        skein(419,47,bez(-394,-109,-462,57,-384,184,-230,88),
                bez(-337,-124,-337,-11,-246,39,-141,96),.69,42,hot*.36);
        // The pennation of the flank.
        skein(920,45,bez(-211,62,-87,55,5,19,132,-121),
                bez(-115,88,16,129,146,118,234,-126),.52,51,hot);
        skein(341,24,bez(-370,-102,-385,-129,-246,-208,-131,-133),
                bez(-355,-82,-299,-154,-150,-123,-29,-126),.82,34,hot);
        // Neck ligaments run up to the moving poll and join under the jaw.
        skein(3432,125,bez(20,-128,225,-140,348+dx,-336+dy,502+dx,-271+dy),
                bez(310,83,334,-99,403+dx,-127+dy,486+dx,-164+dy),.72,38,hot);
        skein(926,58,bez(11,-132,219,-157,356+dx,-329+dy,480+dx,-270+dy),
                bez(197,-66,313,-207,354+dx,-277+dy,498+dx,-242+dy),.88,23,hot);
        skein(112,36,bez(306,52,365,-136,291,-102,486+dx,-177+dy),
                bez(296,60,369,-80,393+dx,-104+dy,477+dx,-154+dy),.71,24,hot);
        contour(.96,-400,-86,-311,-271,-138,-68,147,-164,275,-205,355+dx,-320+dy,473+dx,-282+dy);
        contour(.89,-208,86,-132,60,5,173,203,114,350,95,314,-108,457+dx,-140+dy);
        // Far ear and near ear are rooted in the head frame.
    }
    void head(){
        AffineTransform old=g.getTransform();
        g.translate(neckDX,neckDY);
        g.rotate(headTilt,475,-240);
        for(int i=0;i<2;i++){
            AffineTransform ear=g.getTransform();
            double x=472+i*35;
            g.rotate((i==0?-.18:.28)+.064*sin(beat*2+i+.2*t)+.12*sin(4*t+3*i),x,-264);
            Path2D shape=cubic(x-14,-251,x-19,-282,x-27,-315,x+13,-359,
                    x+18,-311,x+28,-287,x+6,-249);
            fill(g,shape,0x291720,1);
            stroke(g,shape,0xffb86b,1,2.5);
            skein(61,19,bez(x-11,-260,x-28,-291,x-13,-327,x+12,-355),
                    bez(x+6,-257,x+29,-289,x+10,-320,x+12,-355),.91,11,hot);
            g.setTransform(ear);
        }
        Path2D head=cubic(412,-215,414,-295,493,-322,545,-268,
                564,-251,573,-239,581,-209,
                604,-175,635,-154,669,-120,
                692,-91,681,-67,658,-55,
                652,-39,636,-31,613,-50,
                586,-74,560,-113,518,-134,
                465,-105,405,-139,412,-215);
        fill(g,head,0x271121,1);
        stroke(g,head,BRONZE,.99,3.5);
        skein(340,70,bez(438,-255,470,-315,547,-295,580,-211),
                bez(423,-166,505,-166,572,-217,627,-96),.66,29,hot);
        skein(817,60,bez(538,-259,590,-182,619,-178,670,-112),
                bez(500,-145,573,-124,600,-52,648,-47),.77,13,hot);
        skein(411,29,bez(526,-213,573,-210,627,-121,662,-110),
                bez(508,-191,571,-183,628,-103,649,-82),.82,16,hot);
        // Cheek, the mandibular rim and chin.
        skein(981,52,bez(531,-240,392,-310,379,-108,510,-130),
                bez(512,-217,452,-237,457,-140,542,-153),.84,40,hot);
        skein(1110,28,bez(514,-143,552,-123,597,-92,619,-54),
                bez(541,-169,606,-112,643,-24,673,-78),.89,18,hot);
        contour(.92,417,-233,446,-326,546,-299,581,-210,601,-168,651,-147,674,-108);
        contour(.72,412,-204,418,-124,457,-110,526,-137,582,-109,628,-12,652,-47);
        Path2D eye=cubic(510,-224,528,-242,543,-236,550,-219,540,-206,521,-204,510,-224);
        stroke(g,eye,0xff7d22,.96,7.2);
        fill(g,eye,0x140c15,1);
        fill(g,oval(533,-222,7.8,6),0xd97728,1);
        fill(g,oval(535,-223,5.4,4.9),0x180f1b,1);
        fill(g,oval(538,-225,2.9,2.65),0xffffea,1);
        contour(.93,488,-230,510,-261,547,-254,555,-227);
        Path2D nose=cubic(630,-104,631,-131,663,-110,660,-91,656,-76,634,-86,630,-104);
        stroke(g,nose,GOLD,.96,4.3);
        fill(g,nose,0x24101b,1);
        stroke(g,cubic(597,-85,626,-64,650,-52,670,-73),0x381724,1,6);
        contour(.92,600,-86,628,-71,657,-57,675,-80);
        for(int k=0;k<21;k++){
            double y=-62+rnd(k+3)*16;
            stroke(g,cubic(634,y,652,y+9,676,y+12,692+24*rnd(k),y+21*rnd(k+316)),GOLD,.19,.7);
        }
        // A little forelock, swept back from the poll.
        for(int k=0;k<52;k++) {
            double j=rnd(628+k),a=sin(beat*.9+k*.07);
            stroke(g,cubic(539+21*j,-260+6*j,521,-324+7*a,448-67*j,-259-99*j,
                    389-89*j,-245-85*j+16*a),k%6==0?FIRE:COPPER,.32+.45*rnd(k+184),.8+.87*j);
        }
        contour(.96,414,-162,447,-101,499,-119,530,-134);
        contour(.85,620,-107,625,-130,656,-127,670,-102);
        g.setTransform(old);
    }
    void hair(boolean mane,boolean near) {
        int count=mane?211:234;
        for(int j=0;j<count;j++){
            int k=j*61+(mane?1127:814);
            if((j%4==0)!=near)continue;
            double root=rnd(k),group=Math.floor(root*14)/14;
            double thickness=rnd(k+81),puff=rnd(k+459)-.5;
            double local=mane?root:.62*group+.38*root;
            double x0=mane?mix(135,468+neckDX,root):-370-15*root;
            double y0=mane?mix(-154,-280+neckDY,s(root)):-120+92*root;
            double length=mane?(124+152*root+125*rnd(k+122)+30*up):(252+142*thickness+135*rnd(k+822)+37*up);
            double lift=mane?(-32-36*thickness-29*root):(59+72*root-97*thickness);
            int stages=31;
            double energy=pulse((mane?.028:.32)+.20*root);
            double flash=(t-(mane?3.003:3.2)-.097*(1-root))/(mane?.464:.575);
            Path2D spark=new Path2D.Double();
            boolean tagged=false;
            int c=blend(BRONZE,0xffb562,thickness*.93+.47*energy);
            if(j%12==0)c=FIRE;
            Path2D p=new Path2D.Double();
            p.moveTo(x0,y0);
            for(int n=1;n<=stages;n++){
                double u=(double)n/stages;
                double q=beat-(mane?5.2:7.1)*u+5*local+1.4*puff;
                double x=x0-length*u+6*sin(q*1.5+local)*u;
                double wave=(mane?16:27)*sin(q)+14*sin(1.71*q+.42*sin(t*3)+6*local);
                double y=y0+lift*sin(PI*.68*u)+u*(wave+42*puff)+(mane?55:-50)*u*u;
                if(mane)y+=24*u*sin(beat+local*8-u*9)+22*root*u;
                else y+=62*u*sin(beat*.58+root*3-u*6)+90*u*u*(root-.39);
                p.lineTo(x,y);
                if(Math.abs(flash-u)<.22) {
                    if(!tagged)spark.moveTo(x,y);else spark.lineTo(x,y);
                    tagged=true;
                }
                if(n==stages&&j%4==0){
                    double drift=frac(.92*t+root*4);
                    double ax=x-213*drift,ay=y+drift*131*puff;
                    stroke(g,path(ax,ay,ax+5+12*thickness,ay+1.5*root),GOLD,(1-drift)*.72,1.56);
                }
            }
            stroke(g,p,c,(.19+thickness*.44)*(near?.8:1)+energy*.29,.45+1.37*sq(thickness)+.95*energy);
            if(tagged&&j%3==0)stroke(g,spark,0xfff1c8,s(-.22,.14,flash)*s(1.19,.93,flash)*.54,1.23+thickness);
        }
    }
    double s(double f){return f*f*(3-2*f);}
    static final double[][] HIND={{0,164,0,0},{.17,-162,0,0},{.239,-301,67,.91},{.32,-374,161,1.39},
            {.421,-311,186,1.64},{.55,-171,178,1.37},{.66,26,167,.96},{.781,181,139,.43},{.885,239,72,.12},{.958,216,19,-.11},{1,164,0,0}};
    static final double[][] FORE={{0,173,0,0},{.17,-152,0,0},{.252,-312,76,1.06},{.35,-334,175,1.57},
            {.445,-235,220,1.7},{.546,-124,227,1.73},{.631,26,224,1.61},{.707,171,211,1.1},{.793,313,165,.1},
            {.853,361,116,-.55},{.941,275,50,-.4},{1,173,0,0}};
    // Cyclic nonuniform Hermite interpolation for airborne limbs.
    double curve(double[][] a,double u,int k){
        int n=0,m=a.length-1;
        while(n<m-1&&a[n+1][0]<u)n++;
        int i=n==0?m-1:n-1,j=n+2>m?1:n+2;
        double[] l=a[n],r=a[n+1];
        double dt=r[0]-l[0], f=(u-l[0])/dt;
        double p=(r[k]-a[i][k])/(r[0]-a[i][0]+(n==0?1:0));
        double q=(a[j][k]-l[k])/(a[j][0]-l[0]+(j==1?1:0));
        if(k>1&&(n==0||n==1||n==m-1)){if(n==0||n==1)p=0; if(n==0||n==m-1)q=0;}
        return mix(l[k],r[k],s(f))+dt*f*(1-f)*(p*(1-f)-q*f);
    }
    P joint(P a,P b,double l,double r,int sign){
        double x=b.x-a.x,y=b.y-a.y;
        double d=Math.max(1,len(x,y));
        double p=(d*d+l*l-r*r)*.5/d;
        p=Math.max(1,Math.min(d-.01,p));
        double q=sign*Math.sqrt(Math.max(0,l*l-p*p));
        return a.plus((x*p+y*q)/d,(y*p-x*q)/d);
    }
    void muscle(P a,P b,double top,double mid,double bot,double arc,double tone,int seed) {
        double length=a.dist(b),nx=(b.y-a.y)/length,ny=(a.x-b.x)/length;
        P c=a.at(b,.36),d=a.at(b,.68);
        double c0=(mid-top*.26)*1.39, c1=(mid-bot*.26)*1.39;
        double[] left=bez(a.x-top*nx,a.y-top*ny,c.x+(arc-c0)*nx,c.y+(arc-c0)*ny,
                d.x+(arc-c1)*nx,d.y+(arc-c1)*ny,b.x-bot*nx,b.y-bot*ny);
        double[] right=bez(a.x+top*nx,a.y+top*ny,c.x+(arc+c0)*nx,c.y+(arc+c0)*ny,
                d.x+(arc+c1)*nx,d.y+(arc+c1)*ny,b.x+bot*nx,b.y+bot*ny);
        Path2D region=cubic(left);
        region.lineTo(right[6],right[7]);region.curveTo(right[4],right[5],right[2],right[3],right[0],right[1]);
        fill(g,region,0x1b0e19,.56);
        fill(g,oval(b.x,b.y,bot,bot),0x25101b,.56);
        skein(seed,(int)(9+mid*.58),left,right,tone*.82,Math.min(mid*.44,27),hot*.35);
        stroke(g,cubic(left),0xff9959,.49*tone,1.15);
        stroke(g,cubic(right),0xffca7b,.48*tone,1.1);
        for(int i=0;i<10;i++){
            double r=rnd(seed+i);
            double x=r*2*bot-bot;
            stroke(g,cubic(b.x+x*nx,b.y+x*ny,b.x+x*nx+bot*ny,b.y+x*ny-bot*nx,
                    b.x-x*nx+bot*ny,b.y-x*ny-bot*nx,b.x-x*nx,b.y-x*ny),COPPER,.54*tone,.86+.76*r);
        }
    }
    // Long threads weave over the bones. Control points along both edges of
    // each knot round off a bent joint without replacing it with a socket.
    P strand(P a,P b,double progress,double width) {
        P center=a.at(b,progress);
        double q=width/Math.max(.1,a.dist(b));
        return center.plus((b.y-a.y)*q,(a.x-b.x)*q);
    }
    void via(Path2D p,P prev,P point,P next,double amount) {
        P a=point.at(prev,amount), b=point.at(next,amount);
        p.lineTo(a.x,a.y);
        p.quadTo(point.x,point.y,b.x,b.y);
    }
    void braid(P a,P b,P c,P ankle,P heel,boolean front,double tone) {
        P start=front?world(181,-125):world(-279,-145);
        int count=front?68:78;
        for(int n=0;n<count;n++){
            int k=6173*n+(front?98:351);
            double u=(2.*n+2*rnd(k))/count-1;
            double v=u*.65+.35*(2*rnd(k+575)-1);
            double r=rnd(k+51),bump=sin(T*u+.27*r);
            double ua=u*(front?67:95),ub=u*(front?36:49);
            Path2D p=new Path2D.Double();
            P A=start.plus(32*u,-9*bump);
            P B=a.plus(ua,front?-3*u:16*u);
            P C=b.plus(ub,3*bump);
            P D=strand(b,c,.28,u*(front?36:47));
            P E=strand(b,c,.86,v*(front?19:21));
            P F=strand(b,c,1,u*20);
            P G=strand(c,ankle,0,u*17);
            P H=strand(c,ankle,.44,v*12);
            P I=strand(c,ankle,.88,u*13);
            P J=strand(c,ankle,1,u*16);
            P K=strand(ankle,heel,0,u*14);
            P L=strand(ankle,heel,.48,v*13);
            P M=strand(ankle,heel,1,v*18);
            p.moveTo(A.x,A.y);
            p.curveTo(A.x+36*u,A.y+11,B.x+38*u-13,B.y-57,B.x,B.y);
            p.curveTo(B.x+23*v,B.y+58,C.x+16*v,C.y-24,C.x,C.y);
            p.quadTo(C.x+5*v,C.y+10,D.x,D.y);
            p.quadTo(D.x+(E.x-D.x)*.38+8*bump,D.y+(E.y-D.y)*.38,E.x,E.y);
            P L1=c.plus((F.x+G.x-2*c.x)*.66,(F.y+G.y-2*c.y)*.66);
            p.quadTo(L1.x,L1.y,G.x,G.y);
            p.quadTo(H.x,H.y,I.x,I.y);
            p.quadTo(J.x,J.y,K.x,K.y);
            p.quadTo(L.x,L.y,M.x,M.y);
            int col=blend(BRONZE,GOLD,s(.38,.99,r));
            if(n%18==0)col=FIRE;
            stroke(g,p,col,(.26+.25*r+.21*sq(u))*tone,.53+.92*r);
        }
    }
    void plait(P b,double radius,int dir,double tone){
        for(int n=0;n<21;n++){
            double r=(.68+.38*rnd(n+65))*radius;
            double j=(rnd(83*n)-.5)*r;
            stroke(g,cubic(b.x+dir*j,b.y-r*1.27,b.x+dir*r*1.41,b.y-r*.52,b.x+dir*r*1.12,b.y+r*1.27,b.x+dir*j,b.y+r*.55),
                n%7==0?FIRE:COPPER,tone*(.24+.47*rnd(n+174)),.54+1.04*rnd(n*6+7));
        }
    }
    double xContact(boolean fore,boolean far,double sequence){
        double extension=s(4.73,6.05,sequence);
        return 1066+(fore?446:-130)+(far?-22:18)+(fore?1:-1)*22*extension;
    }
    double start(boolean fore,boolean far){return (fore?.34:0)+(far?0:.144);}
    void leg(boolean fore,boolean far){
        double offset=start(fore,far);
        double u=frac(cycles-offset);
        double[][] keys=fore?FORE:HIND;
        double stance=s(.17,.33,u)*(1-s(.84,.997,u));
        double advance=(u<=.5?u:u-1);
        double footprint=xContact(fore,far,cycles-advance);
        double attached=footprint+travel(cycles-advance)-travel;
        double ext=1+.16*up;
        double tx=baseX+(fore?277:-293)*reach+curve(keys,u,1)*ext+(far?-17:17);
        double x=mix(attached,tx,stance);
        double lift=curve(keys,u,2);
        double trackY=TRACK+(far?-7:6);
        double y=trackY-lift*(1+.08*up);
        double theta=curve(keys,u,3);
        P sole=new P(x,y);
        P fetlock=sole.plus(-18*cos(theta)+57*sin(theta),-18*sin(theta)-57*cos(theta));
        double z=far?.48:.91;
        P a=world(fore?282:-290,fore?-3:-42);
        P b,c;
        if(fore){
            // Shoulder, elbow, carpus, fetlock.
            double angle=.86-.76*s(-180,241,x-a.x)+.25*sin(u*T*1.0);
            b=a.plus(-118*sin(angle),118*cos(angle));
            double d=b.dist(fetlock);
            if(d>302)b=b.at(fetlock,(d-302)*.68/d);
            c=joint(b,fetlock,166,136,1);
            muscle(a,b,71,65,39,8,z,116);
            muscle(b,c,41,32,21,-8,z,194);
            muscle(c,fetlock,19,11.7,17,0,z,361);
            P sh=world(166,-135);
            muscle(sh,a,32,79,66,12,z,514);
            P chest=world(299,-69);
            double[] arch=bez(sh.x-30,sh.y,sh.x-61,sh.y+30,b.x-75,b.y-25,b.x-11,b.y+20);
            skein(144,63,arch,bez(sh.x+41,sh.y+2,chest.x+77,chest.y,chest.x+35,b.y+15,b.x+21,b.y+15),z*.9,25,hot*.51);
        } else {
            // Hip, stifle, hock and fetlock. The hock points behind the cannon.
            double angle=.51+.48*sin(T*(u+.39))+.34*s(-86,143,x-a.x);
            b=a.plus(161*sin(angle),161*cos(angle));
            double d=b.dist(fetlock);
            if(d>331)b=b.at(fetlock,(d-331)*.77/d);
            c=joint(b,fetlock,186,145,-1);
            muscle(a,b,97,89,48,-17,z*.63,16);
            muscle(b,c,52,38,21,-6,z,173);
            muscle(c,fetlock,19,13,17,-7,z,381);
            P top=world(-275,-163);
            P butt=world(-399,-96);
            skein(987,40,bez(butt.x+77,butt.y-49,butt.x-88,butt.y+66,butt.x-6,butt.y+221,b.x-38,b.y+14),
                bez(butt.x+139,butt.y-6,butt.x-48,butt.y+40,butt.x+70,butt.y+212,b.x+6,b.y-33),z*.82,22,hot*.45);
            skein(812,92,bez(top.x,top.y,a.x-184,a.y-21,a.x-132,a.y+131,b.x-23,b.y+9),
                    bez(top.x,top.y,a.x+78,a.y-2,a.x+88,a.y+4,b.x+24,b.y-4),z*.86,47,hot*.52);
            skein(1602,33,bez(a.x-86,a.y-55,a.x+15,a.y-67,a.x+40,a.y+14,b.x+24,b.y-11),
                    bez(a.x-88,a.y-33,a.x+27,a.y-37,a.x-1,a.y+41,b.x-23,b.y+4),z*.88,12,hot*.42);
        }
        P heel=sole.plus(-7*cos(theta)+14*sin(theta),-7*sin(theta)-14*cos(theta));
        muscle(fetlock,heel,16,14,19,-3,z,30);
        braid(a,b,c,fetlock,heel,fore,z);
        plait(b,fore?39:49,1,z*.93);
        plait(c,19,fore?1:-1,z);
        plait(fetlock,15,-1,z*.85);
        AffineTransform old=g.getTransform();
        g.translate(x,y);g.rotate(theta);
        Path2D hoof=path(-26,-4,-23,-23,2,-32,12,-27,35,-2,28,0,-23,0);
        fill(g,hoof,0x7a2814,1);
        stroke(g,hoof,0xffc277,z,2.8);
        for(int j=0;j<20;j++){
            double p=j/19.;
            stroke(g,path(mix(-21,6,p),-21-6*p,mix(-23,32,p),-2),j%3==0?FIRE:COPPER,z*.91,.9);
        }
        g.setTransform(old);
    }
    void sparks(){
        for(int j=0;j<4;j++){
            boolean fore=j>=2,far=(j&1)!=0;
            double phase=start(fore,far);
            double age=frac(cycles-phase),sequence=cycles-age;
            double x=xContact(fore,far,sequence)+travel(sequence)-travel, y=TRACK+(far?-7:6);
            if(x<-281||age>.61)continue;
            glow(g,x,y,122,GOLD,.45*sq(s(.23,0,age)));
            for(int k=0;k<177;k++){
                int seed=k*337+(int)Math.round(sequence*100)*839;
                double time=age/(1.66+.19*up)-rnd(seed)*.044;
                if(time<0)continue;
                double vx=(rnd(seed+1)-.73)*1240,vy=-(199+1001*sq(rnd(seed+2)));
                double py=y+vy*time+time*time*2120;
                if(py>y)continue;
                double px=x+vx*time+55*(rnd(seed+5)-.5);
                double r=rnd(seed+47);
                double ageFade=s(.36,.155,time);
                stroke(g,path(px,py,px+3+13*r,py-(vy+4760*time)*.0039),r>.81?FIRE:COPPER,
                    ageFade*(.48+.77*r),1.04+2.12*r);
            }
        }
    }
    // Integrate reduced luminance buffers to bloom only the filaments.
    int bw,bh;
    float[] radiance(int factor){
        bw=(w+factor-1)/factor;bh=(h+factor-1)/factor;
        float[] a=new float[bw*bh];
        double norm=1./(factor*factor*255.);
        for(int j=0,k=0;j<h;j++){
            int row=j/factor*bw;
            for(int i=0;i<w;i++,k++){
                int c=raw[k];
                a[row+i/factor]+=(float)((.35*R(c)+.81*G(c)+.28*B(c))*norm);
            }
        }
        return a;
    }
    float[] blur(float[] src,int r){
        int end=bw*bh;
        float[] tmp=new float[end],ret=src.clone();
        for(int z=0;z<2;z++){
            for(int j=0;j<end;j+=bw){
                float sum=0;
                for(int k=-r;k<bw;k++){
                    if(k+r<bw)sum+=ret[j+k+r];
                    if(k-r>0)sum-=ret[j+k-r-1];
                    if(k>=0)tmp[j+k]=sum/(2*r+1);
                }
            }
            for(int i=0;i<bw;i++){
                float sum=0;
                for(int k=-r;k<bh;k++){
                    if(k+r<bh)sum+=tmp[(k+r)*bw+i];
                    if(k-r>0)sum-=tmp[(k-r-1)*bw+i];
                    if(k>=0)ret[k*bw+i]=sum/(2*r+1);
                }
            }
        }
        return ret;
    }
    double luma(float[] a,double x,double y){
        x=Math.min(bw-1.001,Math.max(0,x)); y=Math.min(bh-1.001,Math.max(0,y));
        if(bw<2||bh<2)return a[0];
        int u=(int)x,v=(int)y,k=v*bw+u;
        return mix(mix(a[k],a[k+1],x-u),mix(a[k+bw],a[k+bw+1],x-u),y-v);
    }
    void combine(){
        int f=Math.max(1,(int)(4*sx));
        float[] src=radiance(f);
        float[] tight=blur(src,Math.max(1,(int)(5*sx/f))),far=blur(src,Math.max(2,(int)(39*sx/f)));
        for(int j=0,p=0;j<h;j++){
            double y=(j+.5)/sy;
            for(int i=0;i<w;i++,p++){
                double x=(i+.5)/sx;
                double key=(i+.5)/f-.5,row=(j+.5)/f-.5;
                double n=luma(tight,key,row),d=luma(far,key,row);
                int base=data[p];
                if(y>691){
                    double m=s(691,732,y);
                    double depth=s(698,1120,y);
                    double u=x+travel*(.30+.69*s(692,822,y));
                    double v=noise(u*.006,(y-695)*.22);
                    double l=noise((x+travel)*.022,y*.56+t*2.3);
                    double noise=.34*v+.48*l+.18*noise(x*.007+t*2,y*1.03);
                    int water=blend(0x10263b,0x040812,s(687,1065,y));
                    water=add(water,0x47708e,.16*m+.34*sq(s(.47,.82,noise)));
                    if(y>814){
                        double amt=(y-814)*.004;
                        double rx=x+(noise-.5)*(29+62*amt);
                        double ry=822-(y-822)*1.73+(l-.5)*(22+104*amt)+(v-.5)*(39+51*amt);
                        int reflection=sample(raw,w,h,rx*sx,ry*sy);
                        double ll=luma(far,rx*sx/f,ry*sy/f);
                        water=add(water,0xff6a2c,ll*.5);
                        water=add(water,reflection,(.33+.52*s(.25,.7,noise))*(1-amt*.34));
                    }
                    base=blend(base,water,m);
                }
                int c=raw[p];
                double k=1-.72*sat(R(c)/81.);
                double burst=0;
                if(t>2.72&&t<4.23){
                    double pos=mix(675,95,(t-3.22)*1.6);
                    burst=1.35*(Math.exp(-sq((x-pos)*.006)-sq((y-396)*.006))*s(3.07,3.31,t)*s(4.14,3.72,t)
                         +Math.exp(-sq((x-(1502-835*(t-3)))*.006)-sq((y-162)*.008))*s(2.76,3.08,t)*s(3.79,3.37,t));
                }
                double aura=.42*n+.55*d+burst*(.69*d+.42*n);
                int q=rgb(R(base)*k+R(c)+aura*199,G(base)*k+G(c)+aura*(63+36*burst),B(base)*k+B(c)+aura*(14+28*burst));
                data[p]=add(mult(q,1-.18*sq((x-961)/1014)-.06*sq((y-439)/605)),0x9596a4,.024*rnd(p));
            }
        }
    }
    void paint(){
        pose();horizon();
        g=graphics(light);
        fill(g,rect(-1,-1,1922,1082),0,1);
        AffineTransform cam=g.getTransform();
        leg(false,true);leg(true,true);
        g.transform(body);
        hair(false,false);hair(true,false);
        body();head();
        g.setTransform(cam);
        leg(false,false);leg(true,false);
        g.transform(body);hair(true,true);hair(false,true);
        g.setTransform(cam);sparks();
        // Small flakes blown off the tail and shoulders, with continuous lifetimes.
        for(int i=0;i<231;i++){
            double age=frac(t*1.32+rnd(435+i));
            double x=1275-1408*age-475*rnd(58*i);
            double y=138+393*rnd(481*i)+153*age;
            double size=.43+2.41*sq(rnd(41*i+7));
            double b=.52*sin(age*PI)*(.74+pulse(age*.8));
            stroke(g,path(x,y,x+4+18*rnd(i),y+2*sin(i)),i%3==0?GOLD:COPPER,b,size);
        }
        g.dispose();
        combine();
    }
}
