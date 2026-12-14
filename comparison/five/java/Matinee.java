import java.awt.*;
import java.awt.geom.*;
import java.awt.image.*;

/** Monsoon Matinee. A hand-built Art Deco street and a projected three-wheeler. */
final class Matinee extends Film {
    static final int INK=0x091729, DARK=0x152940, NIGHT=0x28425e, SKY=0x82b8d2;
    static final int LAMP=0xffd389, HOT=0xfff3ce, BULB=0xffb143;
    BufferedImage city,car;
    int[] carData;
    Graphics2D g;
    void flat(Shape p,int c){fill(g,p,c,1);}
    void box(double x,double y,double a,double b,int c){flat(rect(x,y,a,b),c);}
    void poly(int c,double...xy){flat(path(xy),c);}
    void ln(int c,double r,double...xy){stroke(g,path(xy),c,1,r);}
    void grad(Shape p,int top,int bottom,double y,double h){
        g.setPaint(new GradientPaint(0,(float)y,color(top),0,(float)(y+h),color(bottom)));
        g.fill(p);
    }
    void bulb(double x,double y,double r,int c,double strength){
        glow(g,x,y,r*6.1,c,strength*.51);
        fill(g,oval(x,y,r*1.08,r*1.08),c,.89*strength);
        fill(g,oval(x,y,r*.78,r*.78),HOT,strength);
    }
    void setup(){
        city=surface(w,h);g=graphics(city);
        grad(rect(-1,-1,1922,1082),0x2b476e,0xb1d1d6,0,602);
        for(int i=0;i<100;i++){
            double x=rnd(i+1500)*1900,y=rnd(i+1751)*490;
            fill(g,oval(x,y,120+141*rnd(i+13),13+rnd(346+i)*31),0x7492ac,.032);
        }
        for(int i=0;i<43;i++){
            double x=rnd(170+i)*1366,y=271+209*rnd(140+i),width=47+83*rnd(i+139);
            int col=blend(0x375570,0x7795a8,rnd(i+273));
            box(x,y,width,375,col);
            box(x+12,y-19,31,23,col);
            ln(col,2,x+16,y-52,x+16,y);
            for(int a=0;a<4;a++)for(int b=0;b<8;b++){
                fill(g,rect(x+8+(width-13)*a/4,y+15+b*29,7,14),rnd(i*153+a+b*3)>.76?LAMP:INK,.39);
            }
        }
        glow(g,817,532,433,0xabccdf,.62);
        for(int j=0;j<5;j++)palm(791+205*j,534,156+rnd(83+j)*153,j,0x415c71);
        tenements(); wiring(); cinema(); market();
        // Slivers of distant traffic and stalls beneath the haze.
        for(int i=0;i<67;i++){
            double x=521+623*rnd(i*41+10),y=533+39*rnd(i+142);
            bulb(x,y,1+2.5*rnd(i+13),i%2==0?0xff4d28:0xffc754,.68);
        }
        lampPost(935,588,.68);lampPost(406,604,1.02);
        g.dispose();
        int[] pic=pixels(city);
        for(int j=0,k=0;j<h;j++)for(int i=0;i<w;i++,k++){
            double x=i/sx,y=j/sy;
            double a=.925+.086*noise(x*.062,y*.095)+.079*noise(x*.19,y*.115);
            pic[k]=mult(pic[k],a);
        }
        car=new BufferedImage(w,h,BufferedImage.TYPE_INT_ARGB);
        carData=pixels(car);
    }
    void palm(double x,double y,double size,int seed,int col) {
        double cx=x+size*(.07+.12*rnd(seed+178)),cy=y-size;
        stroke(g,cubic(x,y,x+.1*size,y-.42*size,x+.29*size,y-.84*size,cx,cy),col,1,size*.031);
        for(int i=0;i<13;i++){
            double angle=T*i/13+rnd(417+seed+i)*.14;
            double a=size*(.21+.13*rnd(seed*177+i));
            double ex=cx+cos(angle)*a, ey=cy+a*(.38*sin(angle)+.49);
            double ax=cx+a*cos(angle)*.6, ay=cy-a*(.21-.3*sin(angle));
            Path2D p=new Path2D.Double();p.moveTo(cx,cy);p.quadTo(ax,ay,ex,ey);
            stroke(g,p,col,.98,2);
            for(int k=1;k<=25;k++){
                double u=k/25.;
                double tx=cx*sq(1-u)+2*ax*u*(1-u)+ex*u*u,ty=cy*sq(1-u)+2*ay*u*(1-u)+ey*u*u;
                double h=(.03+.16*sin(PI*u))*size*(.24+.47*rnd(i*731+k));
                stroke(g,path(tx,ty,tx+h*cos(angle)*.65,ty+h),col,.95,1.2+size*.0035);
            }
        }
    }
    void tenements(){
        for(int i=8;i>=0;i--){
            double k=Math.pow(.787,i),l=752-997*k,r=752-769*k,roof=574-731*k;
            int wall=blend(0x1b344c,0x587791,1-k),edge=blend(0x081828,0x35536d,1-k);
            double drop=23*rnd(i+519);
            poly(wall,l,roof+drop,r,574-556*k+drop,r,647,l,677);
            poly(edge,r,574-556*k+drop,r+38*k,574-535*k+drop,r+38*k,626,r,647);
            for(int j=0;j<4;j++){
                double a=roof+(16+151*j)*k+drop,b=574-(542-117*j)*k+drop;
                ln(edge,k*10,l-8*k,a,r+7*k,b);
                ln(SKY,k*1.4,l-8*k,a-5*k,r+7*k,b-5*k);
                for(int q=0;q<4;q++){
                    double z=(q+.12)/4,x=mix(l,r,z),y=mix(a,b,z),height=k*94*(1-.14*z);
                    boolean lit=rnd(99*i+j+17*q)>.55;
                    int window=lit?blend(0xec8864,0xffc885,rnd(40*i+j*11+q)):edge;
                    box(x,y+14*k,33*k,height,edge);
                    fill(g,rect(x+5*k,y+21*k,23*k,height-13*k),window,.74);
                    ln(edge,k*2,x+17*k,y+18*k,x+17*k,y+height+6*k);
                    ln(edge,k*5,x,y+44*k,x+31*k,y+48*k);
                }
                for(int k1=0;k1<26;k1++){
                    double q=k1/26.,x=mix(l,r,q),y=mix(a,b,q);
                    ln(edge,1.8*k,x,y+80*k-18*q*k,x,y+139*k-33*q*k);
                }
                ln(edge,6*k,l,a+80*k,r,b+62*k);
                ln(edge,11*k,l,a+132*k,r,b+102*k);
            }
        }
        palm(473,555,426,925,0x102a41);
        palm(639,569,318,522,0x1a334f);
        palm(70,554,493,282,0x091b31);
        palm(1093,561,505,614,0x142c49);
    }
    void wiring(){
        for(int i=0;i<6;i++){
            double y=-132+76*i,depth=70+rnd(i+61)*155;
            stroke(g,cubic(-27,y,319,y+depth,684,y+depth+156,1177,120+52*i),0x0c2236,.87,1.8+1.2*rnd(i+61));
        }
        for(int i=0;i<3;i++){
            double x=372+146*i,y=65+128*i,h=8-i*2;
            ln(INK,h,x,620,x+5,y);
            ln(INK,h*.77,x-35,y+24,x+41,y+24);
            for(int j=-2;j<=2;j++)box(x+j*16-3,y+12,7,13,INK);
        }
    }
    void market(){
        for(int i=4;i>=0;i--){
            double k=Math.pow(.665,i),x=709-780*k,base=598+57*k;
            double top=572-265*k,width=283*k;
            int[] cs={0xbc3b2e,0x157470,0xd06b22,0x752743,0x193746};
            int cloth=cs[i], shadow=mult(cloth,.43);
            box(x+7*k,top+44*k,width,299*k,0x0d1b29);
            grad(rect(x+27*k,top+44*k,width-36*k,222*k),0xd67f37,0x3f2222,top+71*k,187*k);
            for(int b=0;b<8;b++){
                int bcol=b%3==0?0xd1aa62:cloth;
                double l=x+b*width/8,r=x+(b+1)*width/8;
                double a=top+8*b*k,c=top+(94+5*b)*k;
                poly(bcol,l-33*k,a,r-32*k,a+8*k,r+26*k,c+5*k,l+25*k,c);
                poly(mult(bcol,.65),l+25*k,c,r+26*k,c+5*k,r+26*k,c+19*k,l+25*k,c+15*k);
                flat(oval(l+25*k+width/16,c+14*k,width/16,12*k),mult(bcol,.65));
                ln(0xbbc2bd,.9,l-33*k,a,l+25*k,c);
            }
            for(int j=0;j<4;j++){
                double xx=x+(53+57*j)*k,yy=top+(142+j*6)*k;
                ln(INK,2*k,xx,yy-30*k,xx,yy+30*k);
                fill(g,oval(xx,yy+7*k,9*k,14*k),0x783e1c,1);
                bulb(xx,yy+16*k,7*k,LAMP,.95);
            }
            for(int b=0;b<3;b++){
                int color=b==0?0xd64d18:b==1?0x809b37:0xd78523;
                double xx=x+(25+78*b)*k,yy=top+(245+11*b)*k;
                box(xx,yy,83*k,61*k,0x301e1b);
                for(int u=0;u<4;u++)ln(0x71432a,6*k,xx,yy+u*14*k,xx+81*k,yy+u*14*k);
                for(int n=0;n<43;n++){
                    double dx=rnd(43*b+n+8),h=(13+23*sin(PI*dx))*rnd(41*n+5);
                    flat(oval(xx+dx*81*k,yy-k*h,6*k,5*k),mult(color,.5+.86*rnd(n+11)));
                }
            }
            ln(INK,6*k,x+22*k,top+102*k,x+22*k,base+5*k);
            ln(INK,6*k,x+width+8*k,top+134*k,x+width+8*k,base-22*k);
            box(x,base-17*k,width,16*k,0x0b1726);
        }

    }
    void umbrella(double x,double y,double a,int n){
        AffineTransform old=g.getTransform();g.translate(x,y);g.scale(a,a);
        int col=new int[]{0x3c5360,0x97302c,0x1c4056,0x09182b,0x007780,0xcb452e}[n%6];
        int shade=0x0b182a;
        boolean sari=n==1||n==4,walk=n==2||n==3;
        double stride=walk?sin(5.04*t+.73*n):.18;
        double bounce=walk?3.1*sq(stride):.78*sin(t*3+n);
        if(n%3==1)g.scale(-1,1);
        for(int j=0;j<2;j++){
            int sign=j<1?-1:1;
            double dx=sign*11,dy=0;
            if(walk){
                double u=frac(t*.8+j*.5);
                double step=(n==2?25.4:37.7)/(.8*a);
                dx=(.25-u)*step;
                if(u>.5){dx+=step*s(.5,1,u);dy=10*sq(sin(T*(u-.5)));}
            }
            int ink=j==0?0x0b111e:0x142333;
            ln(ink,11,dx,-3-dy,dx*.48+6,-39+bounce,sign*7,-72+bounce);
            ln(ink,7,dx-3,-3-dy,dx+10,-3-dy);
        }
        g.translate(0,bounce);
        if(sari) {
            grad(cubic(-19,-18,-24,-75,-23,-109,-13,-145,13,-158,25,-84,32,-16),n==4?0x282842:0x491e2c,0x161928,-144,123);
            stroke(g,cubic(-11,-142,8,-92,19,-140,32,-25),0xb55d38,.7,2);
            ln(0xa34b29,3,-15,-22,25,-21);
        } else {
            Path2D coat=cubic(-25,-59,-17,-113,-38,-149,0,-152,23,-149,16,-99,29,-52);
            flat(coat,shade);
            stroke(g,cubic(8,-149,28,-144,19,-82,31,-53),0x995942,.84,1.6);
        }
        flat(oval(3,-157,14,18),shade);
        flat(oval(10,-155,7,12),0x57372d);
        poly(0x57372d,13,-160,20,-153,13,-151);
        flat(oval(1,-166,15,10),shade);
        ln(shade,3,15,-96,10,-197);
        stroke(g,cubic(9,-136,27,-125,-10,-108,14,-104),shade,1,10);
        flat(oval(14,-111,5,6),0x814326);
        if(n==0||n==3){
            flat(rect(-30,-90,23,25),0x704224);
            ln(0x1d2639,4,-11,-138,-31,-92);
        }
        g.translate(8,-5);
        g.rotate(.037*sin(t*2.31+n)+.078*cos(n*13),-6,-162);
        Path2D roof=cubic(-109,-149,-79,-208,27,-216,78,-166);
        for(int i=0;i<5;i++)roof.quadTo(61-i*37,-175+3*i,41-i*37,-163+3*i);
        grad(roof,blend(col,0x92b5ce,.26),col,-196,33);
        stroke(g,cubic(-107,-151,-76,-203,23,-218,78,-167),0x93b5c1,.77,1.8);
        for(int i=0;i<3;i++)stroke(g,cubic(-17,-196,-37+17*i,-191,-67+34*i,-167,-68+i*36,-153-4*i),0xc4bdb0,.32,1);
        g.setTransform(old);
    }
    void streetLife(){
        umbrella(1019,593,.47,0);
        umbrella(1111,601,.62,4);
        umbrella(1194+25.4*t,603+1.27*t,.68,2);
        umbrella(1782,645,.92,1);
        umbrella(1912,658,1.02,5);
        umbrella(113+37.7*t,624-1.76*t,1.02-.011*t,3);
        umbrella(440,611,.69,1);umbrella(581,594,.58,5);
        // Runoff from the awning ribs and the leading edge of the canopy.
        for(int k=0;k<84;k++){
            double x=mod(rnd(k+311)*1920,1920);
            if(x>621&&x<918)continue;
            double y=x>=918?marqueeY(x,.995):421+.226*x;
            int c=x>918?0xffdec9:0xbcddf2;
            for(int j=0;j<4;j++){
                double age=frac(2.77*t+rnd(311*j+k*41));
                double h=224*age*age;
                double px=x-age*14+2*sin(age*6+k*61);
                stroke(g,path(px,y+h,px+.82,y+h-age*13),c,.09+.29*rnd(k+451),1.08);
            }
        }
    }
    void lampPost(double x,double y,double a){
        AffineTransform old=g.getTransform();g.translate(x,y);g.scale(a,a);
        ln(INK,7,0,0,0,-348);
        stroke(g,cubic(0,-296,4,-392,57,-395,79,-342),INK,1,6);
        stroke(g,cubic(1,-307,8,-341,32,-326,48,-367),INK,1,4);
        flat(oval(80,-343,27,8),INK);bulb(80,-336,10,LAMP,1);
        glow(g,80,-336,134,0xffae50,.4);
        box(-7,-73,14,73,INK);
        g.setTransform(old);
    }
    void cinema(){
        // Relief tower, cream fins washed with turquoise neon.
        poly(0x324561,943,152,1230,-54,1320,12,1930,-212,1930,673,930,611);
        poly(0x546379,974,167,1194,-22,1194,565,975,600);
        for(int j=0;j<5;j++){
            double x=992+41*j,y=173-37*j;
            box(x,y,16,288,0x1b304c);
            ln(0x428890,4,x+16,y,x+16,y+241);
            ln(0xe2c3a6,3,x-2,y,x-2,y+175);
        }
        grad(rect(1184,-1,747,668),0x434257,0x755252,0,570);
        for(int k=0;k<6;k++){
            double y=11+k*28;
            ln(0x2d354d,14,1187,y+72,1934,y-74);
            ln(0xc48164,3,1187,y+69,1934,y-77);
        }
        for(int j=0;j<10;j++){
            double x=1220+j*76;
            box(x,0,23,231,0x14273e);
            ln(0x415676,3,x+5,0,x+5,201);
        }
        for(int j=0;j<5;j++){
            double x=1341+j*47;
            box(x-9,-20,42,265,0x685561);
            box(x+2,-20,21,250,0x403344);
            ln(0x249ba5,9,x+12,-10,x+12,184);
            ln(0x97efde,3,x+12,-10,x+12,176);
            glow(g,x+12,104,88,0x43cecc,.19);
        }
        // Recessed ticket halls, frames and decorative grilles.
        grad(rect(1002,314,962,353),0x1a2338,0x542636,309,353);
        for(int j=0;j<7;j++){
            double x=1031+j*99+j*j*8,ww=75+j*14,k=.67+j*.075;
            double base=588+j*10,height=(217+j*21);
            box(x-12,base-height-7,ww+23,height+11,0x301c2d);
            grad(rect(x,base-height,ww,height),0xec723a,0x7b3924,base-height,height);
            for(int n=0;n<6;n++){
                double u=x+(n+.11)*ww/6;
                ln(0x612431,3,u,base-height,u,base);
                ln(0xffbe73,2,u+2,base-height,u+2,base-55);
            }
            for(int n=0;n<3;n++){
                double u=x+n*ww/3;
                fill(g,rect(u+1,base-height*.51,ww/3-5,height*.51),0x210f1d,.85);
                ln(0xffcf91,2,u,base-height*.55,u+ww/3,base-height*.55);
                ln(0xdf8c53,2,u+ww*.25,base-81,u+ww*.25,base-51);
            }
            box(x-18,base-height-7,14,height+12,0xa6785c);
            ln(0x673942,6,x-14,base-height-7,x-14,base+5);
            bulb(x-13,base-height*.67,7.5*k,LAMP,1);
            glow(g,x+ww*.5,base-89,132,0xff902d,.18);
        }
        for(int j=0;j<3;j++){
            double y=587+j*6;
            ln(0x211c2e,7,956,y,1923,y+61);
            ln(0xcb7b4e,1.8,956,y-2,1923,y+58);
        }
        // Overhanging two-level marquee. The fascia carries a rising sun motif.
        poly(0x381c25,920,425,1364,285,2022,248,2022,350,1309,383,1034,453);
        for(int j=0;j<7;j++) {
            ln(j%2==0?0x7b3625:0x542626,11,952+j*13,426+j*3,1374,302+j*16,1922,296+j*12);
        }
        for(int j=0;j<20;j++){
            double x=1084+j*48,y=437-.079*(x-1040);
            bulb(x,y-18,3.4,LAMP,.94);
        }
        Path2D fascia=cubic(917,314,1034,287,1176,221,1301,176,
                1451,122,1771,114,1974,124);
        fascia.lineTo(1960,325);
        fascia.curveTo(1728,315,1476,305,1327,344);
        fascia.curveTo(1157,390,1081,417,917,444);
        fascia.closePath();
        grad(fascia,0xb44e2e,0x590e23,130,435);
        stroke(g,fascia,0x342433,1,15);
        for(double p:new double[]{.15,.84}){
            Path2D b=new Path2D.Double();
            for(int j=0;j<151;j++){
                double x=921+j*7.1,y=marqueeY(x,p);
                if(j==0)b.moveTo(x,y);else b.lineTo(x,y);
            }
            stroke(g,b,0xff7045,.4,12);
            stroke(g,b,0xffd27b,1,3.4);
        }
        Shape clip=g.getClip();g.clip(fascia);
        for(int j=0;j<44;j++){
            double x=938+24*j,y=marqueeY(x,.51),r=19+17*s(927,1421,x);
            double sl=marqueeY(x+14,.5)-y;
            stroke(g,path(x-12,y-r-sl,x+13,y+sl,x-12,y+r-sl),0xffae54,.44,2);
        }
        for(int j=0;j<2;j++){
            int side=j==1?1:-1;
            for(int k=0;k<5;k++){
                double x=1453+side*(104+k*32),y=marqueeY(x,.5);
                ln(0x60202a,9,x,y-32,x+side*44,y-8,x+side*17,y+36);
                ln(0xffc067,2,x,y-32,x+side*44,y-8,x+side*17,y+36);
            }
        }
        g.setClip(clip);
        flat(oval(1451,234,110,108),0x5b1d26);
        stroke(g,oval(1451,234,100,97),LAMP,1,6);
        for(int k=0;k<30;k++){
            double a=T*k/30;
            ln(0xf18e40,4,1451+32*cos(a),234+32*sin(a),1451+84*cos(a),234+84*sin(a));
        }
        flat(oval(1451,234,39,39),0xffb54c);
        glow(g,1451,234,147,0xffab47,.42);
        flat(oval(1451,234,31,31),0xffe6a5);
    }
    double marqueeY(double x,double u){
        double y=319-.355*(x-915)+51*sq((x-969)/421);
        double top=mix(y,118+.00011*sq(x-1707),s(1263,1583,x));
        double bottom=mix(438-.198*(x-918)-17*sq((x-900)/570),317+.000078*sq(x-1690),s(1228,1542,x));
        return mix(top,bottom,u);
    }
    void chase(){
        for(int row=0;row<2;row++){
            for(int i=0;i<69;i++){
                double x=925+i*13+.057*i*i,y=marqueeY(x,row==0?.034:.947);
                double power=.12+.88*s(-.55,.67,cos(i*.56*(row==1?-1:1)-11*t));
                bulb(x,y,5.17+2.77*s(900,1430,x),BULB,power);
            }
        }
        for(int i=0;i<35;i++){
            double a=T*i/35;
            bulb(1451+96*cos(a),234+94*sin(a),4.2,BULB,.41+.59*s(-1,.67,cos(4*a-t*9)));
        }
        for(int i=0;i<7;i++){
                double x=919+i*1.2,y=321+i*18;
                bulb(x,y,4.4,BULB,.35+.65*s(-.5,.7,cos(i*.9+11*t)));
        }
    }
    record Pt(double x,double y){}
    static final double FOCUS=1190,UNIT=313,CAMY=.597;
    double camZ(double u){return 4.075+(4-u)*2.98+.35*sq(Math.max(0,u-4.03));}
    double camX(double u){return -.50-.087*(u-2)-.83*sq(Math.max(0,u-3.66));}
    Pt project(double x,double y,double z){double k=FOCUS/Math.max(.30,z);return new Pt(850+k*x,565+k*(CAMY+y));}
    double carX,carZ,heading,ca,sa,suspension,roll,scale;
    Pt lamp,contact;
    double panel;
    boolean side;
    Pt point(double x,double y,double z){
        return project(carX+(ca*x+sa*z)/UNIT,(y+suspension+roll*x)/UNIT,carZ+(ca*z-sa*x)/UNIT);
    }
    Pt pt(double u,double v){return side?point(panel,v,u):point(u,v,panel);}
    void side(double n){side=true;panel=n;}
    void front(double n){side=false;panel=n;}
    Shape face(Shape src){
        Path2D result=new Path2D.Double();
        double[] a=new double[6];
        for(PathIterator it=src.getPathIterator(null);!it.isDone();it.next()){
            int op=it.currentSegment(a);
            if(op==PathIterator.SEG_CLOSE){result.closePath();continue;}
            Pt p=pt(a[0],a[1]);
            if(op==PathIterator.SEG_MOVETO)result.moveTo(p.x,p.y);
            if(op==PathIterator.SEG_LINETO)result.lineTo(p.x,p.y);
            if(op==PathIterator.SEG_QUADTO){Pt q=pt(a[2],a[3]);result.quadTo(p.x,p.y,q.x,q.y);}
            if(op==PathIterator.SEG_CUBICTO){Pt q=pt(a[2],a[3]),r=pt(a[4],a[5]);result.curveTo(p.x,p.y,q.x,q.y,r.x,r.y);}
        }
        return result;
    }
    void paint(Shape shp,int c){flat(face(shp),c);}
    void rim(Shape shp,int c,double width){stroke(g,face(shp),c,.99,width*scale);}
    void bar(int c,double width,double...a){rim(path(a),c,width);}
    void enamel(Shape p,int c0,int c1,double y0,double y1){
        Pt a=pt(1,y0),b=pt(1,y1);
        g.setPaint(new GradientPaint((float)a.x,(float)a.y,color(c0),(float)b.x,(float)b.y,color(c1)));
        g.fill(face(p));
    }
    void wheel(double x,double z,boolean rear){
        double old=suspension;suspension=0;
        double r=rear?76:69;
        side(x-27);paint(oval(z,-r,r,r),0x030812);
        for(int j=0;j<16;j++){
            double ang=j*T/16+t*13;
            Pt p=point(x-27,-r+r*sin(ang),z+r*cos(ang)),q=point(x+27,-r+r*sin(ang),z+r*cos(ang));
            stroke(g,path(p.x,p.y,q.x,q.y),0x172233,.87,4*scale);
        }
        front(z-28);
        paint(new RoundRectangle2D.Double(x-26,-r-26,51,r+26,17,16),0x080b15);
        for(int j=-2;j<=2;j++)bar(0x253040,2.1,x+j*9,-r-21,x+j*9,-9);
        side(x+27);
        for(int i=0;i<7;i++){
            int c=new int[]{0x050c15,0x283445,0x111824,0x0a111c,0x465367,0x0b131e,0x9c9e9e}[i];
            double k=new double[]{1,.95,.90,.78,.61,.54,.31}[i];
            paint(oval(z,-r,k*r,k*r),c);
        }
        for(int j=0;j<6;j++){
            double a=T*j/6-t*13.5;
            bar(0x8a7e65,6,z+r*.2*sin(a),-r+r*.2*cos(a),z+.58*r*sin(a),-r+.58*r*cos(a));
        }
        paint(oval(z,-r,13,13),0x3b3c44);
        suspension=old;
    }
    // One occupant in vehicle coordinates. Both apertures see the same seat,
    // facial profile and bent arm, occluded by the A pillar between them.
    void driver(){
        Pt seat=point(0,-414,181);
        double q=FOCUS/(Math.max(1.,carZ+ca*181/UNIT)*UNIT);
        double yaw=heading+Math.atan2(-carX-.58*sa,carZ+.58*ca);
        double u=s(.0,1.41,yaw);
        AffineTransform old=g.getTransform();g.translate(seat.x,seat.y);g.scale(q,q);
        double shoulder=-7+23*u;
        grad(cubic(-62,182,-42,147,-76,26,-8,20,66,14,73,76,73,156,74,193,-15,188,-62,182),0xa2663a,0x432821,24,192);
        flat(cubic(-51,147,5,157,42,143,69,152,94,184,61,206,17,210,-81,209,-78,197,-91,181),0x162435);
        ln(0x182333,23,-64,182,-94,214,-95,256);
        ln(0xbd814a,3,-54,123,-24,139,19,135);
        ln(0x5c3825,3,47,95,25,122,58,119);
        ln(0xd49561,3,-29,28,-9,54,1,38,15,46,29,27);
        flat(path(-19,12,-14,31,0,39,13,21,14,13),0x7d3f29);
        // Skull and profile turn continuously with the vehicle.
        double a=-5-10*u,eye=a+12-26*u;
        flat(oval(a,0,30,37),0x985238);
        flat(oval(a+3,-18,34,29),0x171a24);
        flat(cubic(a-29,-13,a-49,-34,a-14,-53,a+9,-43,a+42,-41,a+43,-5,a+27,9,
                a+29,-6,a+11,-13,a-4,-18),0x151b27);
        flat(path(a-31,-17,a+16,-21,a+17,18,a-16,30,a-28,17),0x8d492f);
        flat(cubic(a-26,17,a-17,24,a+9,23,a+16,8,a+16,43,a-23,43,a-26,17),0x332328);
        double nose=a-5-26*u;
        flat(path(nose,-9,nose-7,8,nose+5,8),0xb86c40);
        ln(0x331e1b,4,eye-8,-5,eye+4,-6);
        ln(0xd78e57,2,eye-7,-1,eye-1,-1);
        flat(oval(eye-5,-2,1.5,2.3),0x171a19);
        if(u<.71)stroke(g,path(eye-29,-6,eye-19,-6),0x321e1a,s(.71,.42,u),4);
        ln(0x371b17,4,nose-1,13,nose+10,13);
        ln(0xc7815d,2,nose+2,17,nose+10,17);
        flat(oval(a+19-u*16,3,6.2,10.1),0xac6641);
        ln(0x151f2e,11,-116,88,83-153*u,87);
        ln(0x703b27,19,-39,52,-58,84,-88,88);
        ln(0x855437,31,39,50,54-47*u,79);
        ln(0x9b5736,17,53-41*u,74,58-88*u,101,82-163*u,87);
        flat(oval(81-162*u,86,11,10),0xb36c41);
        ln(0xc38953,3,33-31*u,77,58-44*u,63);
        g.setTransform(old);
    }
    void cabin(){
        wheel(-153,564,true);
        int yellow=0xffbc20,shade=0xaa5a15;
        side(164);
        paint(rect(35,-456,610,311),0x0c1522);
        enamel(path(52,-260,248,-244,609,-311,670,-283,671,-139,39,-132),0x594136,0x1e1f2d,-274,-132);
        paint(rect(264,-272,318,55),0x703621);
        paint(rect(262,-294,343,30),0x7f5037);
        bar(0xd59562,4,265,-291,569,-293,581,-448);
        // Side opening and rear bench.
        side(192);
        enamel(path(3,-525,92,-568,611,-551,691,-401,673,-111,533,-133,496,-481,127,-492,113,-203,4,-188),
            0x314054,0x0a1120,-556,-248);
        paint(path(0,-497,6,-551,90,-575,550,-552,604,-482,360,-471,101,-483,65,-294,-4,-189),0x171f2d);
        enamel(path(7,-534,86,-579,617,-569,677,-502,656,-454,63,-472),0xffdb6e,0xd98011,-580,-471);
        bar(0x475065,6,20,-548,94,-585,422,-574,611,-567);
        bar(0xfcb82b,11,13,-495,13,-256);
        bar(0xfaf2db,2,16,-496,16,-262);
        for(int n=0;n<5;n++)bar(0x96661a,1.6,129,-558+n*9,622,-545+n*9);
        bar(0xfff0a7,3,134,-571,602,-554,663,-514);
        for(int i=0;i<3;i++)bar(0x7a8790,3.4,119+i*171,-481,136+i*170,-193);
        bar(0x26344a,8,98,-511,119,-194);
        bar(0xe6b44f,3,109,-513,129,-196);
        enamel(path(22,-195,509,-180,525,-243,665,-247,680,-102,43,-105),0x252933,0x050d19,-218,-104);
        bar(0xff9b0c,10,51,-191,660,-194);
        bar(0xa3875d,4,79,-118,401,-115);
        bar(0xf16833,13,644,-198,664,-202);
        for(int k=0;k<11;k++){
            double x=125+k*34;
            bar(0x8e5b40,1.8,x,-286,x,-251);
        }
        wheel(167,564,true);
        side(196);
        Path2D guard=cubic(451,-76,455,-208,649,-201,662,-83);
        guard.lineTo(642,-83);guard.curveTo(611,-185,493,-158,472,-82);
        paint(guard,0x111822);rim(guard,0x926138,2);
        // Rings of dry paint on the body give way to the wet lower sill.
        side(192);
        for(int j=0;j<39;j++){
            double dx=94+531*rnd(141+j),dy=mod(rnd(j+162)*62+31*t,62)-186;
            fill(g,face(oval(dx,dy,1.31,3)),0xc9cab9,.35);
        }
        side(192);
        Shape oldClip=g.getClip();
        g.clip(face(path(76,-474,323,-467,312,-190,83,-196)));
        driver();
        g.setClip(oldClip);
        bar(0x111e30,19,76,-499,83,-188);
        bar(0x485567,3.2,82,-486,89,-194);
        bar(0x26344a,8,98,-511,119,-194);
        bar(0xe6b44f,3,109,-513,129,-196);
        side(188);
        bar(0x1e2a34,10,325,-492,313,-192);
        bar(0xcdc2b2,2,312,-491,309,-196);
        paint(rect(117,-109,332,18),0x070f1d);
        bar(0x070f1d,17,120,-98,449,-98);
        bar(0xc68b47,4,128,-100,444,-100);
    }
    void frontBody(){
        front(14);
        Path2D shell=cubic(-179,-482,-165,-585,-104,-595,-1,-591,
                156,-595,187,-553,182,-436,205,-256,246,-115,158,-98);
        shell.lineTo(-145,-98);shell.curveTo(-222,-103,-196,-318,-179,-482);shell.closePath();
        enamel(shell,0xffbd1e,0xe57f08,-537,-177);
        rim(shell,0x141b24,6);
        // Black canvas and chrome lip.
        Path2D roof=cubic(-186,-490,-171,-587,-144,-600,-3,-601,156,-604,190,-568,186,-493,
                130,-530,-98,-536,-186,-490);
        enamel(roof,0x354461,0x0c1522,-600,-520);
        rim(roof,0x111828,5);
        rim(cubic(-161,-565,-89,-602,128,-605,171,-549),0x9fa8b1,3);
        rim(cubic(-183,-499,-132,-533,134,-534,183,-499),0xffde75,8);
        front(8);
        Path2D wind=cubic(-158,-452,-156,-506,-101,-506,0,-506,132,-509,161,-486,165,-450);
        wind.lineTo(178,-329);wind.curveTo(147,-302,-127,-298,-173,-329);wind.closePath();
        enamel(wind,0x172333,0x5c7282,-501,-304);
        rim(wind,0x0c1521,10);
        rim(wind,0x526476,2.4);
        Shape save=g.getClip();g.clip(face(wind));
        driver();
        for(int i=0;i<7;i++){
            double x=-188+i*54+24*sin(t*.8);
            fill(g,face(path(x,-535,x+31,-527,x+126,-291,x+52,-315)),i==5?0xffb963:0x9ec1cf,.095);
        }
        for(int j=0;j<86;j++){
            double x=333*rnd(j+3)-167,y=mod(211*rnd(j+191)+21*t,211)-513;
            fill(g,face(oval(x,y,1.04+.59*rnd(j+617),2.39)),0xd9fcff,.41);
        }
        double u=.79*sin(t*5.8);
        bar(0x0a1820,7,15,-301,17+127*sin(u),-294-128*cos(u));
        bar(0x0d1925,4,22+83*sin(u),-291-83*cos(u),8+179*sin(u),-307-179*cos(u));
        g.setClip(save);
        // Sills, headlight housing, enamel front apron.
        front(-3);
        Path2D apron=cubic(-185,-262,-117,-248,143,-249,189,-259,217,-193,226,-114,152,-94);
        apron.lineTo(-147,-94);apron.curveTo(-212,-108,-201,-196,-185,-262);
        enamel(apron,0x29333d,0x050916,-252,-129);
        rim(apron,0x0c1421,5);
        rim(cubic(-188,-254,-131,-240,101,-242,192,-255),0xffc122,6);
        rim(cubic(-169,-99,-45,-79,82,-82,176,-106),0x86795e,5);
        for(int j=0;j<5;j++){
            bar(0x050e17,3,-123,-284+5*j,-77,-282+5*j);
            bar(0x0b1120,3,81,-281+5*j,121,-283+5*j);
        }
        for(int dir:new int[]{-1,1}){
            double d=dir;
            bar(0x171b22,8,169*d,-303,229*d,-364,240*d,-389);
            bar(0xaeaba1,2,174*d,-304,232*d,-361);
            paint(oval(239*d,-390,21,33),0x182232);
            rim(oval(239*d,-390,20,31),0x9e937b,2);
            paint(rect(d*155-25,-243,49,28),0x100f17);
            paint(rect(d*155-20,-238,40,17),0xe87719);
            Pt light=pt(d*155,-232);
            bulb(light.x,light.y,7*scale,0xff9527,dir==1?.98:.68);
        }
        wheel(0,0,false);
        front(-36);
        Path2D mud=cubic(-44,-61,-48,-181,59,-180,52,-61,29,-78,-21,-79,-44,-61);
        enamel(mud,0x415061,0x080e18,-151,-70);
        rim(mud,0x141a23,4);
        rim(cubic(-38,-91,-14,-110,27,-110,47,-93),0xd9901e,4);
        rim(cubic(-16,-102,-13,-115,17,-115,23,-102),0xe6e7c9,2);
        front(-22);
        paint(oval(0,-211,55,53),0x030817);
        rim(oval(0,-211,51,49),0xb7a887,6);
        paint(oval(0,-211,42,42),0xffdb88);
        for(int j=-4;j<=4;j++)bar(0xffeac3,1,j*7,-242,j*7,-182);
        lamp=pt(0,-211);
        glow(g,lamp.x,lamp.y,231*scale,0xffaf42,.74);
        glow(g,lamp.x,lamp.y,105*scale,0xfff3b8,.95);
        flat(oval(lamp.x,lamp.y,scale*32,scale*33),0xfffee1);
        stroke(g,path(lamp.x-137*scale,lamp.y,lamp.x+137*scale,lamp.y),0xffebaa,.3,1.3);
    }
    void auto(){
        carX=camX(t);carZ=camZ(t);
        heading=Math.atan((.087+1.66*Math.max(0,t-3.66))/(2.98-.7*Math.max(0,t-4)));
        ca=cos(heading);sa=sin(heading);scale=FOCUS/(Math.max(2.2,carZ)*UNIT);
        suspension=-3+2.8*sin(t*12.2)+3.1*cos(t*6)+8.5*Math.exp(-sq((t-4.12)*14));
        roll=.009*sin(t*6.6)-.023*s(3.82,4.64,t);
        lamp=point(0,-211,-22);
        contact=project(carX,0,carZ);
        java.util.Arrays.fill(carData,0);
        if(t>5.54)return;
        g=graphics(car);
        cabin();frontBody();
        g.dispose();
    }
    double bank(double x){return 580+.071*Math.abs(x-769);}
    void reflections(){
        double time=t-4;
        double shineX=lamp.x,shineY=2*contact.y-lamp.y;
        for(int j=(int)(573*sy);j<h;j++){
            double y=(j+.5)/sy,depth=s(561,1110,y);
            for(int i=0;i<w;i++){
                double x=(i+.5)/sx,bank=bank(x);
                if(y<bank)continue;
                double q=noise(x*.011+t*.4, y*.311+1.71*t);
                double r=noise(x*.021+t*.77,y*.087-t*1.43);
                double v=noise(x*.044-.64*t,y*.74+3.05*t);
                double m=(q-.5)+.55*(v-.5)+.44*(r-.5);
                double wake=0,foam=0;
                if(time>0){
                    double ring=len(x-619,3.77*(y-749));
                    double a=ring-508*time;
                    double envelope=s(-491,-132,a)*s(136,10,a)*s(2.9,.7,time)*s(0,.18,time);
                    wake=(sin(a*.082+r*.34)+.35*sin(a*.159+q))*envelope;
                    foam=Math.max(0,wake)*depth*sq(r);
                }
                double drift=m*(23+62*depth)+wake*17;
                double rx=x+drift;
                double ry=Math.min(bank(rx)-1,2*bank-y+drift*.85+11*wake);
                int street=sample(data,w,h,rx*sx,ry*sy);
                double gloss=.55+.21*q+.17*r;
                int c=blend(0x091f36,street,gloss);
                c=add(c,0x618198,.11+.18*sq(m));
                // The nearer wheel has its own contact line and a bright vertical smear.
                if(y>contact.y-17&&Math.abs(x-contact.x)<854*scale+79){
                    int ai=(int)Math.max(0,Math.min(w-1,(x+drift*.71)*sx));
                    int aj=(int)Math.max(0,Math.min(h-1,(2*contact.y-y+drift*.9)*sy));
                    int rc=carData[aj*w+ai];
                    if((rc>>>24)>0)c=blend(c,rc,.76*(rc>>>24)/255.*s(contact.y-17,contact.y+5,y)*s(852*scale+79,510*scale,Math.abs(x-contact.x)));
                }
                if(shineX>-570&&y>contact.y-12){
                    double spread=34+154*depth;
                    double dx=(x-shineX+drift*.62)/spread;
                    double dy=(y-shineY)/Math.max(131,432*scale);
                    double f=s(contact.y-11,contact.y+17,y)*s(3.6,0,Math.abs(dx));
                    double shine=1./(1+dx*dx*3+dy*dy);
                    c=add(c,0xffa337,f*shine*(.53+.17*m));
                    c=add(c,0xffdf82,f*sq(shine)*s(.26,.76,.8*q+.43*v)*1.13);
                }
                c=add(c,0xa6c4d6,.18*sq(s(.35,.71,m))+foam*.67);
                if(t<5.46){
                    double shadow=0.;
                    for(int j1=0;j1<4;j1++){
                        double z=.59*j1;
                        double k=FOCUS/Math.max(.32,carZ+ca*z);
                        double ax=850+k*(carX+sa*z),ay=565+k*CAMY;
                        shadow=Math.max(shadow,s(1.,.0,sq((x-ax)/(.903*k))+sq((y-ay)/(.232*k))));
                    }
                    c=mult(c,1-.68*shadow);
                }
                c=mult(c,1-.21*depth);
                data[j*w+i]=c;
            }
        }
    }
    void ripples(){
        for(int i=0;i<1904;i++){
            int key=155*i+331;
            double age=frac(t*(1.47+.65*rnd(key+18))+rnd(key+10));
            double x=rnd(key+1)*1968-24;
            double y=mix(bank(x)+1,1093,rnd(key+3));
            double depth=s(571,1099,y),r=(5+depth*27)*(.34+rnd(key+7))*(.18+age);
            double aspect=.12+.09*depth;
            int c=x>1060&&rnd(key+6)>.27?0xffc49d:0xc1efff;
            double f=s(1,.095,age)*(.12+.36*rnd(key+7));
            if(age<.2)stroke(g,path(x-2,y,x,y-(.2-age)*(16+depth*54),x+2,y+1),c,f*.95,1.3);
            stroke(g,oval(x,y,r,r*aspect),c,f*.58,.66+depth*.78);
            stroke(g,path(x-r,y,x-r*.47,y+r*aspect),c,f*.91,.97+depth*.56);
        }
    }
    void rain(boolean near){
        int count=near?2350:4660;
        for(int i=0;i<count;i++){
            int k=i*191+(near?111:73);
            double d=rnd(k+4);
            double y=mod(rnd(k)*1328+(near?978:512)*(1+.68*d)*t,1328)-121;
            double x=mod(rnd(k+3)*2152-.176*y-21*t,2152)-73;
            double length=(near?44:18)*(.36+d);
            double k1=s(847,1318,x);
            int c=blend(0xb5def5,0xffdfbd,.75*k1*s(73,417,y)*s(1111,583,y));
            double f=(near?.153:.097)+.104*d;
            if(near&&Math.abs(lamp.x-x)<251&&Math.abs(lamp.y-y)<155)f*=1.58;
            stroke(g,path(x,y,x+.176*length,y-length),c,f,(near?.74:.39)+d*.61);
        }
        if(near){
            for(int i=0;i<78;i++){
                double y=mod(rnd(i+281)*1402+2158*t,1402)-69;
                double x=mod(rnd(i+529)*2295-.19*y-61*t,2295)-135;
                stroke(g,path(x,y,x+17,y-91),0xb8e1ff,.19,1.7+2.1*rnd(i+99));
            }
        }
    }
    Pt spray(double u,double born,double side,double velocity,double height,double zWind){
        double a=Math.max(.0,t-born);
        double x=camX(born)+a*velocity*side+.067*side;
        double z=camZ(born)+a*zWind;
        double y=-a*height+a*a*4.905;
        return project(x,y,z);
    }
    void splash(){
        // The front tyre meets the deep water at four seconds. The lighter
        // wake of the other wheels follows their individual contact patches.
        if(t<4)return;
        double elapsed=t-4;
        if(elapsed<1.48)for(int dir:new int[]{-1,1}){
            for(int layer=0;layer<13;layer++){
                double born=4+.034*layer;
                double age=t-born;if(age<=0||age>.87)continue;
                double q=1-.037*layer;
    
                Pt previous=null,foot=null;
                for(int j=0;j<114;j++){
                    double u=(.5+j)/114.,n=noise(u*10,dir*51+layer*7.03);
                    double h=(1.02+2.91*Math.sqrt(sin(PI*u)))*q*(.74+.33*n+.049*rnd(j+154));
                    double v=(.91+3.27*u+.14*n)*q;
                    double z=.46-1.44*u+.22*n;
                    if(age*4.905>h){previous=null;continue;}
                    Pt p=spray(u,born,dir,v,h,z);
                    Pt ground=project(camX(born)+(v*age*.86+.064)*dir,.0,camZ(born)+age*z);
                    int c=dir>0?0xffd0a2:0x95d4ff;
                    double amp=s(.64,.19,age)*s(.0,.039,age);
                    if(previous!=null){
                        fill(g,path(foot.x,foot.y,previous.x,previous.y,p.x,p.y,ground.x,ground.y),c,.096*amp);
                        double width=1.2+3*sq(rnd(j*59+layer));
                        double weight=.48*sq(rnd(j*829+layer*163));
                        double bend=(dir*21+age*81*dir)*(1-u);
                        stroke(g,cubic(ground.x,ground.y,ground.x+3,ground.y-52,p.x-bend,p.y+16,p.x,p.y),
                            c,weight*amp,width);
                        if(rnd(j*89+layer)>.67)
                            fill(g,oval(p.x,p.y,width*.94,width*.48),0xe9f5fb,.68*amp);
                    }
                    previous=p;foot=ground;
                }
            }
            for(int n=0;n<3711;n++){
                int seed=n*48+157;
                double born=4+.49*sq(rnd(seed));
                double age=t-born;if(age<=0)continue;
                double wind=2.48*(rnd(seed+41)-.69),velocity=.53+4.83*rnd(seed+8);
                double height=.41+4.69*rnd(seed+21);
                if(age*4.905>height)continue;
                Pt p=spray(n,born,dir,velocity,height,wind);
                double d=.55+2.75*sq(rnd(seed+6)),alpha=.28+.66*rnd(seed+12);
                int c=dir>0&&n%3==0?0xffca8a:0xc9eaff;
                stroke(g,path(p.x,p.y,p.x-dir*d*1.6,p.y+d*(height-9.81*age)),c,alpha,d*.86);
            }
        }
        if(t<5.6){
            for(int wheel=0;wheel<2;wheel++){
                Pt p=wheel==0?contact:project(carX+(sa*564+ca*167)/UNIT,0,carZ+(ca*564-sa*167)/UNIT);
    
                double f=s(wheel==0?4:4.37,wheel==0?4.16:4.62,t);
                for(int k=0;k<910;k++){
                    double age=frac(t*3.71+rnd(k*16));
                    double dx=(65+221*rnd(k+73))*age*f;
                    double dy=(29+49*rnd(k+22))*sin(age*PI)*rnd(k+445);
                    int c=k%3==0?0xffc68c:0xa4dbec;
                    double x=p.x+dx+81*rnd(k+117)-44,y=p.y-dy+19*rnd(k+338)-6;
                    stroke(g,path(x,y,x+7.6,y+2*sin(k+age*T)),c,f*(1-age)*.7,1.91);
                }
            }
        }
        // A train of elliptical wakes catches the theatre lights after the pass.
        for(int n=0;n<11;n++){
            double a=elapsed-.061*n;if(a<=0)continue;
            double radius=464*a,cy=751+17*n,px=624-25*n;
            double f=s(0,.24,a)*s(2.73,.87,a);
            for(int j=0;j<86;j++){
                double theta=T*(j+.41)/86;
                double r=radius+4*sin(theta*13+4*t)+3*sin(theta*31+t*5);
                double x=px+cos(theta)*r,y=cy+sin(theta)*r*.247;
                if(y<bank(x)+6)continue;
                int c=x>994?0xffb063:0xb1d2e2;
                double width=(.3+rnd(j*61+n))*.046;
                double u=theta+width;
                stroke(g,path(x,y,px+cos(u)*r,cy+sin(u)*r*.247),0x04101e,.45*f,4.7);
                stroke(g,path(x,y-1,px+cos(u)*r,cy+sin(u)*r*.247-1),c,.61*f*rnd(j*12+n),1.8);
            }
        }
    }
    void grade(){
        for(int y=0,p=0;y<h;y++)for(int i=0;i<w;i++,p++){
            double x=(i+.5)/sx;
            double v=1.008-.151*sq((x-936)/1024)-.119*sq((y/sy-542)/562);
            int c=data[p];
            double grain=(rnd(p+719)-.47)*8;
            data[p]=rgb((R(c)+grain)*v,(G(c)+grain)*v,(B(c)+grain)*v);
        }
    }
    void paint(){
        auto();
        g=graphics(frame);g.drawImage(city,0,0,1920,1080,null);chase();streetLife();rain(false);
        g.dispose();
        reflections();g=graphics(frame);ripples();

        g.drawImage(car,0,0,1920,1080,null);
        splash();rain(true);g.dispose();grade();
    }
}
