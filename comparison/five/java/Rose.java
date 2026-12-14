import java.awt.*;
import java.awt.geom.*;
import java.awt.image.*;
import java.util.Arrays;

/** The Rose Court. Parametric figure, articulated hands and a lagged silk skirt. */
final class Rose extends Film {
    static final double HY=478,F=1920,CAMERA=343,BASE=HY+CAMERA;
    static final int CREAM=0xf7dfac,BRICK=0xa64830,HONEY=0xb77742,OCHRE=0xd19756,
            DARK=0x2a3038,JADE=0x28626a,SHADE=0x443140,IVORY=0xffe9be;
    BufferedImage court,garden;
    int[] plate,back;
    Graphics2D g;
    Renderer figure;
    void box(double x,double y,double dx,double dy,int c){fill(g,rect(x,y,dx,dy),c,1);}
    void ln(int c,double r,double...xy){stroke(g,path(xy),c,1,r);}
    void grad(Shape sh,int a,int b,double y0,double y1){
        g.setPaint(new GradientPaint(0,(float)y0,color(a),0,(float)y1,color(b)));g.fill(sh);
    }
    void blossom(double x,double y,double size,int color,int key){
        for(int j=0;j<7;j++){
            double angle=j*2.4+key;
            double r=(7-j)/9.;
            fill(g,oval(x+cos(angle)*r*size,y+sin(angle)*r*size,(.22+.48*r)*size,(.27+.32*r)*size),
                    mult(color,.57+.61*rnd(key*51+j)),1);
        }
        fill(g,oval(x+.14*size,y-.3*size,.29*size,.21*size),0xffc572,.95);
    }
    void tree(double x,double y,double scale,int key,boolean pot){
        AffineTransform old=g.getTransform();g.translate(x,y);g.scale(scale,scale);
        for(int j=0;j<11;j++){
            double dx=(rnd(8531*key+7*j)-.5)*208;
            stroke(g,cubic(0,-25,11,-142,dx*.45,-161,dx,-248),0x573321,.93,3.2+5*rnd(j+11));
        }
        for(int j=0;j<726;j++){
            int seed=j*781+135*key;
            double a=T*rnd(seed),r=Math.sqrt(rnd(seed+1));
            double x0=r*117*cos(a),y0=-229+r*115*sin(a)+16*cos(4*a);
            int leaf=blend(0x123d35,0x8e9b42,s(71,-132,x0+y0+186)*(.65+.37*rnd(seed+13)));
            AffineTransform m=g.getTransform();g.translate(x0,y0);g.rotate(a+.79*sin(j));
            fill(g,oval(0,0,6+13*rnd(seed+31),3+6*rnd(seed+55)),leaf,.97);g.setTransform(m);
        }
        for(int j=0;j<76;j++){
            int seed=j*2531+key;
            double a=T*rnd(seed),r=Math.sqrt(rnd(seed+63));
            double x0=r*118*cos(a),y0=-227+r*104*sin(a)+13*cos(4*a);
            double size=5.3+4.7*rnd(seed+66);
            if(j%4==1)blossom(x0,y0,size,0xfc6250,j);
            else{
                fill(g,oval(x0,y0,size*.89,size),0xda6221,1);
                fill(g,oval(x0-size*.15,y0-size*.18,.69*size,.62*size),0xffad2e,1);
                fill(g,oval(x0-size*.34,y0-size*.53,.28*size,.21*size),0xffe788,.91);
            }
        }
        if(pot){
            grad(cubic(-58,-106,-79,-79,-53,-21,-24,-6,2,4,31,-2,40,-16,51,-38,74,-76,57,-106),0xbf6338,0x5d2924,-109,-9);
            box(-66,-110,132,19,0xd77c40);box(-59,-94,118,7,0xffc175);
            box(-36,-14,72,13,0x873b27);
            for(int j=-3;j<=3;j++)stroke(g,oval(16*j,-70,6.8,9.8),0x672d21,.88,2.1);
            ln(0xf8c488,4,-52,-56,52,-56);
            ln(0xc96e33,5,-35,-22,36,-22);
        }
        g.setTransform(old);
    }
    void column(double x,double y,double height,double width,int c){
        double a=width/2;
        g.setPaint(new LinearGradientPaint((float)(x-a),0,(float)(x+a),0,
                new float[]{0,.21f,.57f,.87f,1},new Color[]{color(mult(c,.72)),color(c),color(mult(c,.91)),color(mult(c,.64)),color(mult(c,.49))}));
        g.fill(rect(x-a,y,width,height));
        for(int j=0;j<7;j++){
            double h=(j<4?.096:.068)*width,b=width*(1.04+.055*j);
            box(x-b*.5,y+height-((j+1)*.092)*width,b,h,j%2==0?mult(c,.78):mult(c,.58));
        }
        for(int j=0;j<5;j++){
            double b=width*(1.7-j*.14);
            box(x-b*.5,y+width*.13*j,b,width*.14,j%2==0?mult(c,.74):c);
        }
        for(int j=-2;j<=2;j++)stroke(g,oval(x+j*.21*width,y+.33*width,.09*width,.12*width),HONEY,.79,width*.032);
    }
    void rosette(double x,double y,double r,int a,int b){
        Path2D outline=new Path2D.Double();
        for(int i=0;i<16;i++){
            double q=i*PI/8,l=i%2==0?r:r*.62;
            double px=x+l*cos(q),py=y+l*sin(q);
            if(i==0)outline.moveTo(px,py);else outline.lineTo(px,py);
        }
        outline.closePath();
        fill(g,outline,a,1);stroke(g,outline,b,.93,r*.072);
        fill(g,oval(x,y,r*.22,r*.22),b,.95);
    }
    void backCourt(){
        grad(rect(-1,-1,1922,1082),0x7fc3ca,0xffeac1,-10,541);
        glow(g,772,241,691,0xfff1c8,.74);
        for(int i=0;i<23;i++){
            double x=539+920*rnd(711+i),y=398+133*rnd(843+i);
            box(x,y,71,152,0xe4b177);
            box(x-4,y-7,81,7,0xaf7c5c);
        }
        for(int i=0;i<12;i++){
            double x=667+47*i+39*sin(i*31),y=508+22*rnd(i+35),height=129+109*rnd(18*i+44);
            fill(g,cubic(x-29,y,x-33,y-77,x-11,y-height,x,y-height,
                    x+13,y-height+6,x+44,y-18,x+28,y),blend(0x365849,0x8a9862,rnd(i+34)),.92);
        }
        for(int i=0;i<7;i++)tree(625+105*i,585,.45,i,false);
        box(515,535,896,114,0xe2b981);box(526,529,878,13,0xffe4ab);
        for(int i=0;i<46;i++)box(502+19*i,548,9,44,0x9d6145);
        // A pair of smaller flanking bays and an open central portal.
        Path2D facade=path(314,637,314,84,1613,84,1613,637,1193,637,1193,339);
        facade.curveTo(1193,53,727,53,727,339);facade.lineTo(727,637);facade.closePath();
        grad(facade,0xffe3b1,0xd19860,77,629);
        box(451,51,1020,50,0xfbe1ab);box(445,86,1074,8,0x894a35);box(453,97,1064,8,0xca7746);
        box(431,63,1047,6,0xb97953);
        for(int j=0;j<35;j++){
            double x=406+32*j;
            fill(g,path(x,54,x+7,35,x+15,35,x+23,54),0xf5d8a2,1);
            box(x+5,50,12,4,0xf6dba8);
        }
        for(int i=0;i<25;i++){
            double a=PI*i/25,b=PI*(i+1)/25;
            int c=i%2==0?0xa44932:0xffe6b2;
            Path2D voussoir=path(960+227*cos(a),344-222*sin(a),960+282*cos(a),344-274*sin(a),
                    960+282*cos(b),344-274*sin(b),960+227*cos(b),344-222*sin(b));
            fill(g,voussoir,c,1);stroke(g,voussoir,0x793826,.63,1.3);
        }
        for(int k=0;k<2;k++){
            stroke(g,new Arc2D.Double(960-284+k*58,344-276+k*57,568-116*k,552-114*k,0,180,Arc2D.OPEN),0x884438,.83,5);
        }
        for(int side:new int[]{-1,1}){
            column(960+side*254,342,262,43,0xffe7bc);
            rosette(960+side*244,156,33,0x964332,0xe8b980);
            rosette(960+side*244,156,20,0x315658,0xffd597);
        }
        box(609,595,709,17,0xc38959);box(610,588,701,10,0xffedbd);
        glow(g,828,351,372,0xffe1a0,.43);
    }
    double py(double x,double h){return HY+h*Math.abs(x-960)/829.;}
    void gallery(boolean right){
        AffineTransform t0=g.getTransform();
        if(right){g.translate(1920,0);g.scale(-1,1);}
        double[] xs={-418,81,395,575,693};
        int sun=right?0xf6d7a1:0xf7deac;
        for(int j=3;j>=0;j--){
            double l=xs[j],r=xs[j+1],m=.5*(l+r),a=(r-l)*.5;
            double b=py(l,347),d=py(r,347);
            Shape wall=path(l-1,-1,r+1,-1,r+1,d+2,l-1,b+2);
            grad(wall,0x283340,0x68402d,py(m,-267),b);
            for(int n=0;n<6;n++){
                double q=n/6.,u=mix(l,r,q),v=mix(l,r,q+1./6.);
                int stone=n%2==0?0x492c2a:0x834533;
                fill(g,path(u,py(u,-15),v,py(v,-15),v,py(v,342),u,py(u,342)),stone,.64);
                ln(0x2e343b,4,u,py(u,13),u,py(u,342));
                ln(0x957053,2,u+8,py(u+8,49),u+8,py(u+8,336));
                fill(g,rect(u+9,py(u,126),10,61),0xf4c579,.38);
            }
            double x0=m+.08*(r-l),top=py(x0,-119),size=(r-l)/18;
            ln(0x6f5028,2,x0,py(x0,-441),x0,top);
            Shape lantern=path(x0,top-size*.76,x0+size*.71,top,x0+size*.54,top+size*1.84,x0,top+size*2.54,
                    x0-size*.54,top+size*1.84,x0-size*.71,top);
            fill(g,lantern,0xffce74,1);stroke(g,lantern,HONEY,1,size*.13);
            for(int q=-1;q<=1;q++)ln(0x71442b,.047*size+1,x0+q*.34*size,top-.17*size,x0+q*.34*size,top+size*1.96);
            glow(g,x0,top+size*.8,size*5,0xffbf61,.58);
            Path2D spandrel=path(l,-7,r,-7,r,py(r,-68));
            for(int k=0;k<=60;k++){
                double q=PI*k/60,x=m+a*cos(q);
                spandrel.lineTo(x,py(x,-68-364*sin(q)));
            }
            spandrel.lineTo(l,-4);
            grad(spandrel,sun,0xd39062,114,403);
            for(int n=0;n<19;n++){
                double a0=PI*n/19,b0=PI*(n+1)/19;
                double i1=m+a*cos(a0),i2=m+a*cos(b0),o1=m+a*1.25*cos(a0),o2=m+a*1.25*cos(b0);
                Shape band=path(i1,py(i1,-68-364*sin(a0)),i2,py(i2,-68-364*sin(b0)),
                        o2,py(o2,-68-427*sin(b0)),o1,py(o1,-68-427*sin(a0)));
                fill(g,band,n%2==0?BRICK:CREAM,1);
                stroke(g,band,0x8a3d2a,.74,1.5);
                ln(0x733822,4,i1,py(i1,-68-364*sin(a0)),i2,py(i2,-68-364*sin(b0)));
                ln(0xffdf9e,4,o1,py(o1,-68-429*sin(a0)),o2,py(o2,-68-429*sin(b0)));
            }
            for(int n=0;n<6;n++){
                double y=-493-9*n;
                ln(n%2==0?0x83402c:0xdf9961,4.8,l,py(l,y),r,py(r,y));
            }
            for(int k=0;k<7;k++){
                double x=mix(l,r,(k+.5)/7);
                rosette(x,py(x,-577),14*(960-x)/829,JADE,IVORY);
            }
            ln(0xffe7b6,7,l,b,r,d);
            ln(0x714234,10,l,b+6,r,d+6);
            ln(0xffd888,3,l,b+12,r,d+12);
        }
        for(int n=1;n<xs.length;n++){
            double x=xs[n],s=(960-x)/829.,width=s*75;
            column(x,py(x,-76),428*s,width,right?0xe5bf91:0xffe8bd);
            rosette(x,py(x,-431),38*s,BRICK,0xffd69e);rosette(x,py(x,-431),22*s,JADE,0xffdfa9);
        }
        for(int m=0;m<2;m++){
            double x=541+m*142;
            box(x,0,4,py(x,-431),0xb28257);
            box(x+4,0,2,py(x,-431),0xffe4ad);
            for(int i=0;i<6;i++){
                rosette(x-16,18+i*31,12,0xd49b66,0xffd293);
            }
        }
        for(int j=0;j<4;j++){
            double r=41-4*j;
            stroke(g,oval(592,128,r,r),0xefbe82,.72,1.61);
        }
        rosette(592,128,35,0xc48152,0xffdc98);
        rosette(592,128,21,0x93613a,0xeac987);
        // Flowers spill down the first arcade, catching the sun at their tips.
        for(int j=0;j<804;j++){
            int k=j*97+(right?91:123);
            double x=462*rnd(k),y=-23+104*sin(x*.007+1.65)*rnd(k+1)+80*rnd(k+2);
            if(j%8==1)y+=84*sq(rnd(k+5));
            if(j%4==0)blossom(x,y,4+12*rnd(k+3),right?0xd12a44:0xe34952,k);
            else fill(g,oval(x,y,7+14*rnd(k+3),4+5*rnd(k+6)),blend(0x153926,0x9a9c45,rnd(k+4)),.92);
        }
        g.setTransform(t0);
    }
    void setup(){
        court=surface(w,h);g=graphics(court);backCourt();gallery(false);gallery(true);
        tree(272,705,.79,181,true);tree(1643,707,.84,117,true);
        tree(569,627,.39,71,true);tree(1354,634,.41,82,true);
        g.dispose();
        plate=pixels(court);
        garden=surface(w,h);back=pixels(garden);
        for(int j=0,p=0;j<h;j++)for(int i=0;i<w;i++,p++){
            double x=(i+.5)/sx,y=(j+.5)/sy;
            double boundary=Math.max(609,HY+Math.abs(x-960)*.419);
            boolean floor=y>boundary;
            double plaster=.968+.047*noise(.093*x,.061*y)+.051*noise(.31*x,.32*y);
            plate[p]=mult(plate[p],plaster);
            if(!floor){back[p]=plate[p];continue;}
            double dist=CAMERA/(y-HY);
            double xx=(x-960)*dist,zz=F*(dist-1.);
            double u=(xx+zz)*.0049,v=(xx-zz)*.0049;
            double a=Math.abs(frac(u)-.5),b=Math.abs(frac(v)-.5),corner=Math.max(a,b);
            double glow=s(.92,1,a+b);
            double detail=noise(xx*.021,zz*.026);
            int tile=blend(0xd69e65,0xfee3a8,.51+.19*detail+.18*sin(Math.floor(u)*12+Math.floor(v)*138));
            if(Math.max(a,b)>.46)tile=blend(tile,0x825b42,.59);
            if(corner<.093)tile=corner<.051?0x186067:0xc89758;
            if(a+b>.834)tile=a+b>.927?0xe4b075:0x365c55;
            if(Math.abs(xx)>411&&Math.abs(xx)<483){
                tile=0x307678;
                if(Math.abs(frac(zz/80)-.5)+Math.abs((Math.abs(xx)-447)/71)<.44)tile=0xebb96a;
            }
            double band=s(819,621,Math.abs(xx));
            double shadow=s(-71,90,xx-.27*zz+443);
            double shade=.57+.43*shadow*(.32+.68*band);
            if(Math.abs(xx)>.31*zz+175&&cos((zz+xx*.21)*.017)>.48)shade*=.79;
            back[p]=mult(tile,shade);
        }
        if(sx>.42){
            int[] tmp=back.clone();
            for(int j=1;j<h-1;j++)for(int i=1;i<w-1;i++){
                int k=j*w+i;
                int blur=blend(blend(tmp[k-1],tmp[k+1],.5),blend(tmp[k-w],tmp[k+w],.5),.5);
                back[k]=blend(tmp[k],blur,s(.15,1,sx)*.78);
            }
        }
        figure=new Renderer(w,h,sx,sy);
    }
    // A small two-sided software rasteriser with a reflected projection.
    record V(double x,double y,double z){
        V add(V a){return new V(x+a.x,y+a.y,z+a.z);}
        V add(double a,double b,double c){return new V(x+a,y+b,z+c);}
        V sub(V a){return new V(x-a.x,y-a.y,z-a.z);}
        V mul(double k){return new V(x*k,y*k,z*k);}
        V to(V b,double t){return new V(mix(x,b.x,t),mix(y,b.y,t),mix(z,b.z,t));}
        V cross(V b){return new V(y*b.z-z*b.y,z*b.x-x*b.z,x*b.y-y*b.x);}
        V yaw(double a){return new V(x*cos(a)+z*sin(a),y,z*cos(a)-x*sin(a));}
        V roll(double a){return new V(x*cos(a)-y*sin(a),y*cos(a)+x*sin(a),z);}
        double dot(V a){return x*a.x+y*a.y+z*a.z;}
        V unit(){return mul(1/Math.max(.0001,Math.sqrt(dot(this))));}
    }
    static V v(double x,double y,double z){return new V(x,y,z);}
    record Screen(double x,double y,double yr,double z,int c){}
    interface Patch {V pos(double a,double f);}
    interface Dye {int colour(double a,double f);}
    static final int VELVET=1,GILT=2,SKIN=3,HAIR=4;
    static final int RED=0xc01528,WINE=0x7c0d28,RUBY=0xe52430,GOLD=0xffbe3b,SKINBASE=0xdf895a,SMOKE=0x241625;
    static final class Renderer {
        final int w,h,width,height,oversample;
        final double sx,sy;
        final int[] samples,pixels;
        final float[] depth;
        Renderer(int w,int h,double sx,double sy){
            this.w=w;this.h=h;oversample=w<910?3:2;width=w*oversample;height=h*oversample;
            this.sx=sx*oversample;this.sy=sy*oversample;
            samples=new int[width*height];depth=new float[width*height];pixels=new int[w*h];
        }
        void clear(){Arrays.fill(samples,0);Arrays.fill(depth,0);}
        Screen project(V p,int c){
            double k=F/(F-p.z);
            return new Screen((960+p.x*k)*sx,(HY+(CAMERA-p.y)*k)*sy,(HY+(CAMERA+p.y)*k)*sy,p.z+1730,c);
        }
        int illuminate(V p,V n,int base,int kind){
            double dot=n.z*(F-p.z)+n.y*(CAMERA-p.y)-n.x*p.x;
            if(dot<0)n=n.mul(-1);
            double key=sat(-.62*n.x+.61*n.y+.50*n.z);
            double rim=sat(.61*n.x+.62*n.y-.47*n.z);
            double velvet=sq(sat(1.-Math.abs(n.z)));
            double spec=sat(-.407*n.x+.429*n.y+.807*n.z);
            double shin=sq(sq(sq(spec)));
            if(kind==GILT){
                double a=.41+.64*key+.18*rim;
                int g=rgb(R(base)*a+31,G(base)*a,B(base)*a+.35*G(base)*rim);
                return add(g,0xfff3b0,1.14*sq(shin)+.46*velvet);
            }
            if(kind==SKIN){
                double f=.52+.54*key+.34*rim;
                return rgb(R(base)*f+17*velvet+21*shin,G(base)*f+13*rim+17*shin,B(base)*f+14+14*shin);
            }
            if(kind==HAIR){
                return add(mult(base,.62+.52*key),0xd8986e,.19*sq(shin)+.21*rim+.18*velvet);
            }
            double l=.39+.67*key+.16*rim;
            return rgb(R(base)*l+34*velvet+16*shin,G(base)*l+4*velvet+14*shin,B(base)*l+12+5*shin);
        }
        void triangle(Screen a,Screen b,Screen c){
            tri(a,b,c,a.y,b.y,c.y,255);
            if(a.yr<height||b.yr<height||c.yr<height)tri(a,b,c,a.yr,b.yr,c.yr,127);
        }
        void tri(Screen a,Screen b,Screen c,double y0,double y1,double y2,int alpha){
            double x0=a.x,x1=b.x,x2=c.x;
            int xa=Math.max(0,(int)Math.ceil(Math.min(x0,Math.min(x1,x2))-.5));
            int xb=Math.min(width-1,(int)Math.floor(Math.max(x0,Math.max(x1,x2))-.5));
            int ya=Math.max(0,(int)Math.ceil(Math.min(y0,Math.min(y1,y2))-.5));
            int yb=Math.min(height-1,(int)Math.floor(Math.max(y0,Math.max(y1,y2))-.5));
            if(xb<xa||yb<ya)return;
            double den=(x1-x0)*(y2-y0)-(y1-y0)*(x2-x0);if(Math.abs(den)<.000001)return;
            double ux=(y2-y0)/den,uy=(x0-x2)/den,vx=(y0-y1)/den,vy=(x1-x0)/den;
            for(int j=ya;j<=yb;j++){
                double u=ux*(xa+.5-x0)+uy*(j+.5-y0),v=vx*(xa+.5-x0)+vy*(j+.5-y0);
                for(int i=xa,k=j*width+i;i<=xb;i++,k++,u+=ux,v+=vx){
                    double w=1-u-v;
                    if(u<-.0000001||v<-.0000001||w<-.0000001)continue;
                    double z=a.z*w+b.z*u+c.z*v;
                    if(z<=depth[k])continue;
                    depth[k]=(float)z;
                    int color=rgb(R(a.c)*w+R(b.c)*u+R(c.c)*v,G(a.c)*w+G(b.c)*u+G(c.c)*v,
                            B(a.c)*w+B(b.c)*u+B(c.c)*v);
                    samples[k]=alpha<<24|color;
                }
            }
        }
        void down(){
            int ss=oversample*oversample;
            for(int j=0,index=0;j<h;j++)for(int i=0;i<w;i++,index++){
                int r=0,g=0,b=0,a=0,k=0;
                for(int y=0;y<oversample;y++)for(int x=0;x<oversample;x++){
                    int col=samples[(j*oversample+y)*width+i*oversample+x];
                    if(col==0)continue;
                    r+=R(col);g+=G(col);b+=B(col);a+=col>>>24;k++;
                }
                pixels[index]=k==0?0:((a/ss)<<24|rgb(r/k,g/k,b/k));
            }
        }
        void mesh(int u,int v,Patch field,Dye dye,int kind){
            V[] points=new V[u*(v+1)];
            Screen[] vertices=new Screen[points.length];
            for(int j=0;j<=v;j++)for(int i=0;i<u;i++)points[j*u+i]=field.pos(T*i/u,j/(double)v);
            for(int j=0;j<=v;j++)for(int i=0;i<u;i++){
                int k=j*u+i;
                V p=points[k],a=points[j*u+(i+1)%u].sub(points[j*u+(i+u-1)%u]);
                V b=points[Math.min(v,j+1)*u+i].sub(points[Math.max(0,j-1)*u+i]);
                V n=a.cross(b).unit();
                vertices[k]=project(p,illuminate(p,n,dye.colour(T*i/u,j/(double)v),kind));
            }
            for(int j=0;j<v;j++)for(int i=0;i<u;i++){
                int k=j*u+i,m=j*u+(i+1)%u;
                triangle(vertices[k],vertices[m],vertices[k+u]);
                triangle(vertices[m],vertices[k+u],vertices[m+u]);
            }
        }
    }
    void mesh(int u,int v,Patch p,int colour,int mat){figure.mesh(u,v,p,(a,f)->colour,mat);}
    void ellipsoid(V pos,double rx,double ry,double rz,double yaw,int colour,int mat){
        int slices=rx+ry+rz>43?34:14,rings=rx+ry+rz>43?22:10;
        mesh(slices,rings,(a,f)->{
            double b=(f-.5)*3.139,r=cos(b);
            return pos.add(v(sin(a)*r*rx,sin(b)*ry,cos(a)*r*rz).yaw(yaw));
        },colour,mat);
    }
    void gem(V pos,double r,int c){ellipsoid(pos,r,r,r,0,c,GILT);}
    void taper(V a,V b,double r,double s,double bulk,int c,int material){
        V n=b.sub(a).unit(),t=n.cross(Math.abs(n.z)>.94?v(1,0,0):v(0,0,1)).unit(),u=n.cross(t);
        int segments=r+s>11?21:9,rings=r+s>11?9:3;
        mesh(segments,rings,(angle,f)->{
            double width=mix(r,s,f)+bulk*sin(PI*f);
            return a.to(b,f).add(t.mul(width*cos(angle))).add(u.mul(width*sin(angle)));
        },c,material);
    }
    void cord(V a,V b,double size,int c){taper(a,b,size,size,0,c,GILT);}
    void braid(V[] p,double size,int c){
        for(int k=1;k<p.length;k++)cord(p[k-1],p[k],size,c);
    }
    double theta,faceYaw,torsion,hipX,lift,flare,trail,settle,breathe,turning,release;
    V hips,neck;
    double spin(double time){
        double u=Math.max(.0,Math.min(3,time-1.5)),r=.28;
        double arc=u<r?u*u/(2*r):(u>3-r?3-r-sq(3-u)/(2*r):u-r*.5);
        return 2*T*arc/(3-r);
    }
    void pose(){
        theta=spin(t);
        turning=s(1.4,1.98,t)*s(4.64,4.02,t);
        double a=0,av=0,q=0,w=0;
        // Integrate just two generalized coordinates. Replaying from rest makes
        // random-access requests identical to continuous rendering.
        double step=1./144;
        for(int i=0;i<Math.round(t/step);i++){
            double u=i*step,drive=(spin(u+step)-spin(u))/step;
            double target=sat(sq(drive/4.53));
            av+=step*((target-a)*62-av*10.1);a+=step*av;
            w+=step*((spin(u)-q)*43-9.7*w);q+=step*w;
        }
        flare=Math.max(-.052,Math.min(1.13,a));
        trail=q-theta;
        breathe=sin(2.47*t);
        settle=t<4.48?0:Math.exp(-3.02*(t-4.48))*sin((t-4.48)*14.1);
        release=s(4.41,5.68,t);
        double approach=s(.0,1.48,t);
        lift=6*turning+3.5*sin(2*theta)*turning-5*settle-6*sq(sin(T*approach));
        torsion=theta+.21*(1-approach)-.12*(1-turning)+.15*turning*sin(theta);
        faceYaw=theta-.54*sin(theta)-.33*(1-approach)+.096*release+.082*breathe;
        hipX=12*(1-approach)+8*(1-turning)*release;
        hips=v(hipX,350+lift,0);
        neck=hips.add(v(10*sin(theta)*turning+7*(1-turning),194+3*breathe,2).yaw(torsion));
    }
    double ease(double[] a,double f){
        double k=sat(f)*(a.length-1);int i=Math.min(a.length-2,(int)k);
        double x=a[Math.max(0,i-1)],y=a[i],z=a[i+1],w=a[Math.min(a.length-1,i+2)];
        double u=k-i;
        return y+.5*u*((z-x)+u*((2*x-5*y+4*z-w)+u*(3*y-3*z+w-x)));
    }
    static final double[] TWIDTH={62,56,48,44,45,48,55,65,69,64,58,68,57,23,18};
    static final double[] TDEPTH={49,47,42,37,34,32,35,41,47,45,38,32,21,18,17};
    V waist(double a,double f){
        double x=ease(TWIDTH,f)*sin(a),z=ease(TDEPTH,f)*cos(a);
        double y=346+207*f+lift;
        double rise=s(0,1,f);
        return v(x,y-hips.y,z).yaw(mix(theta,torsion,rise)).add(hips).add((neck.x-hips.x)*rise,0,(neck.z-hips.z)*rise);
    }
    V bodice(double a,double f){
        double neckline=.779-.109*sq(sat(cos(a)))*sq(cos(a*2));
        double u=mix(0,neckline,f);
        V p=waist(a,u);
        double r=2.1+.63*cos(a*12-u*5);
        return p.add(v(sin(a)*r,0,cos(a)*r).yaw(mix(theta,torsion,u)));
    }
    void torso(){
        mesh(62,40,this::waist,SKINBASE,SKIN);
        V jaw=neck.add(0,44,0);
        taper(neck.add(0,-11,0),jaw,20,18,-2,SKINBASE,SKIN);
        mesh(92,32,this::bodice,RED,VELVET);
        for(int k=0;k<2;k++){
            int i=k;mesh(108,3,(a,f)->bodice(a,.964+.033*f-i*.071).add(v(sin(a),0,cos(a)).yaw(torsion)),i==0?GOLD:0xe1762c,GILT);
        }
        for(int i=-3;i<=3;i++){
            double a=i*.37;
            V last=null;
            for(int j=0;j<=15;j++){
                double f=.22+j*.046;
                V p=bodice(a+.051*sin(PI*f*1.2),f).add(v(sin(a),0,cos(a)).yaw(torsion));
                if(last!=null)cord(last,p,i==0?1.8:.9,i==0?GOLD:0xe88540);
                last=p;
            }
        }
        for(int k=0;k<24;k++){
            double a=T*k/24;
            gem(bodice(a,.955),2.2,GOLD);
        }
        // Collar and pendant follow the chest instead of the head turn.
        V last=null;
        for(int i=0;i<=42;i++){
            double a=T*i/42;
            V p=waist(a,.853-.087*sq(sat(cos(a)))).add(v(2*sin(a),0,2*cos(a)).yaw(torsion));
            if(last!=null)cord(last,p,1.45,GOLD);
            if(i==0)gem(p.add(0,-5,0),5.1,GOLD);
            last=p;
        }
    }
    V skirt(double a,double f,int tier,double edge) {
        double start=tier<0?0:.093+.202*tier;
        double end=tier<0?.989:.392+.202*tier;
        double u=mix(start,end,f);
        double spin=theta+trail*(.21+.79*u)+.25*sin(2.71*t-3.1*u)*(.14+.64*flare);
        double angle=a+spin;
        double pleat=sin(a*14+u*1.74+.36*sin(5*a+t*2))+.36*sin(25*a-u*3);
        double large=sin(4*a+.73*spin+t*2.51)+.37*sin(7*a+u*3.73-t*1.71);
        double rumple=sin(19*a+u*4.31+2.14*t)+.39*sin(37*a-u*5.25+2.83*t);
        double bell=1-u;
        double radial=52+(150+246*flare)*Math.pow(u,1.125);
        double plus=tier<0?0:4+f*(9.6+13.6*f)+f*rumple*7.6;
        radial+=plus+u*(18+10*flare)*pleat+14*large*u*flare;
        double y=397+lift-(330-184*flare)*u;
        if(tier>=0)y+=f*(-4.5+23.5*flare);
        y+=u*(4.8*pleat+(7+25.3*flare)*large+6*settle*rumple)+3.45*sin(2*a-2.6*u);
        if(tier>=0)y+=f*f*(7.9+6.5*flare)*rumple;
        y+=edge*1.72;
        radial+=edge*2.74;
        return v(hipX*(1-u)+sin(angle)*radial,y,cos(angle)*radial*.924);
    }
    void dress(){
        mesh(212,19,(a,u)->skirt(a,u,-1,0),0x75091c,VELVET);
        for(int i=0;i<4;i++){
            int k=i;
            figure.mesh(394,21,(a,u)->skirt(a,u,k,0),(a,u)->{
                double shade=.58+.39*s(0,.47,u)+.08*sin(14*a+u);
                return mult(blend(0xb90827,0xed252d,.18+.21*sin(a*8+k)+.43*u),shade);
            },VELVET);
            mesh(394,3,(a,u)->skirt(a,.958+.041*u,k,.6),GOLD,GILT);
            mesh(394,2,(a,u)->skirt(a,.895+.012*u,k,.61),0xfa9437,GILT);
            for(int j=0;j<102;j++){
                double a=T*j/102;
                V p=skirt(a,.923,k,.83);
                gem(p,1.57,GOLD);
            }
        }
        mesh(96,6,(a,f)->skirt(a,.001+.042*f,-1,.91),0xffbe41,GILT);
    }
    // One continuous surface follows each chain of joints. Near a bent joint
    // both neighbouring cross-sections turn towards its bisecting plane.
    void limb(V[] joints,double[] radii,double yaw,int c){
        int slices=(joints.length-1)*6;
        V[] centers=new V[slices+1],left=new V[slices+1],right=new V[slices+1];
        double[] xs=new double[joints.length],ys=xs.clone(),zs=xs.clone();
        for(int j=0;j<joints.length;j++){
            xs[j]=joints[j].x;ys[j]=joints[j].y;zs[j]=joints[j].z;
        }
        for(int j=0;j<=slices;j++){
            double f=(double)j/slices;
            centers[j]=v(ease(xs,f),ease(ys,f),ease(zs,f));
        }
        V ref=v(0,0,1).yaw(yaw);
        for(int j=0;j<=slices;j++){
            V n=centers[Math.min(slices,j+1)].sub(centers[Math.max(0,j-1)]).unit();
            left[j]=n.cross(ref).unit();right[j]=n.cross(left[j]).unit();
        }
        mesh(26,slices,(a,f)->{
            int j=(int)Math.round(f*slices);
            double r=ease(radii,f);
            return centers[j].add(left[j].mul(r*cos(a))).add(right[j].mul(r*sin(a)));
        },c,SKIN);
    }
    void feet(){
        for(int i=0;i<2;i++){
            boolean pivot=i==0;
            int d=pivot?-1:1;
            double height=pivot?0:64*turning;
            V hip=hips.add(v(34*d,-8,1).yaw(theta));
            V knee=v(hipX*.61+d*(17+(pivot?0:22)*turning),183+.55*height,8+(pivot?11:34)*turning).yaw(theta);
            V toe=v(pivot?0:53+23*turning,height,pivot?0:-17-63*turning).yaw(theta);
            V ankle=toe.add(v(d*4,34+15*turning,-24).yaw(theta));
            V calf=knee.to(ankle,.32).add(v(1,0,-5).yaw(theta));
            limb(new V[]{hip,hip.to(knee,.3),hip.to(knee,.65),hip.to(knee,.89),knee,
                    knee.to(ankle,.13),calf,knee.to(ankle,.61),knee.to(ankle,.83),ankle},
                    new double[]{32,31,24,19,18.6,18.24,20,14.7,10.2,9.35},theta,0xd78556);
            ellipsoid(ankle,10,12,10,theta,SKINBASE,SKIN);
            V tip=toe.add(v(0,10,0).yaw(theta));
            V heel=ankle.add(0,-9,0);
            taper(heel,tip,11,13.7,.62,0x8a1128,VELVET);
            ellipsoid(heel,11.92,11.3,12.1,theta,0x8a1128,VELVET);
            V buckle=heel.to(tip,.58);
            taper(heel.to(tip,.49),heel.to(tip,.59),13.9,14.1,0,GOLD,GILT);
            ellipsoid(tip,14,9.9,19,theta+d*.08,0xa91121,VELVET);
            taper(heel,heel.add(0,-20,0),7,3,1,0x531728,VELVET);
            taper(ankle.add(0,6,0),ankle.add(0,12,0),11.1,11.7,1,GOLD,GILT);
            gem(tip.add(0,7,10),4.8,GOLD);
        }
    }
    V armPos(int side,double a,double reach,double z){
        return v(side*Math.cos(a)*reach,Math.sin(a)*reach,z).yaw(torsion);
    }
    void arms(int d){
        double rise=s(.17+.08*d,1.51+.08*d,t);
        double bend=s(1.56,1.99,t)*s(4.56,4.21,t);
        double u=mix(-.98,.88+.11*d,rise);
        double v=mix(-.67,1.97+.21*d,rise);
        u=mix(u,.54+.22*d*cos(theta*.5)+.21*sin(theta+.72*d),bend);
        v=mix(v,.82+.45*d*cos(theta*.5)+.41*sin(theta+.3*d),bend);
        u=mix(u,-.145+.054*d,release);v=mix(v,.32+.09*d,release);
        double skew=.19*sin(2.61*t+d*1.38);
        double hand=mix(v-.28+skew+.12*d,v+.41*d,s(4.7,5.96,t));
        V shoulder=hips.add(v(62*d,169+3*breathe,1).yaw(torsion));
        V elbow=shoulder.add(armPos(d,u,111,-14+10*sin(t*3.1+d)));
        V wrist=elbow.add(armPos(d,v,101,21+15*sin(t*2.5+d)));
        V axis=elbow.sub(shoulder).unit();
        V a0=axis.cross(v(0,0,1).yaw(torsion)).unit(),a1=a0.cross(axis);
        ellipsoid(shoulder,22.7,21,21,torsion,SKINBASE,SKIN);
        limb(new V[]{shoulder,shoulder.to(elbow,.24),shoulder.to(elbow,.54),shoulder.to(elbow,.79),
                shoulder.to(elbow,.92),elbow,elbow.to(wrist,.102),elbow.to(wrist,.28),
                elbow.to(wrist,.58),elbow.to(wrist,.82),wrist},
                new double[]{20.8,21.07,19.3,15.8,14.76,14.2,14.8,15.7,12.6,9.65,8.8},torsion,SKINBASE);
        ellipsoid(wrist,9.2,9,8.7,torsion,SKINBASE,SKIN);
        for(int i=0;i<4;i++){
            double z=.807+.042*i;
            taper(elbow.to(wrist,z),elbow.to(wrist,z+.029),12.5-i*.28,12.4-i*.28,1.2,i==2?RUBY:GOLD,GILT);
        }
        Patch sleeve=(a,f)->{
            double s=sin(8*a+.88*f);
            double radius=21.9+8.5*f+4.1*f*s+2.4*sin(PI*f);
            return shoulder.add(axis.mul(-9+38*f+f*s*4.3)).add(a0.mul(cos(a)*radius)).add(a1.mul(sin(a)*radius));
        };
        mesh(86,9,sleeve,0xd11a2e,VELVET);
        mesh(86,3,(a,f)->sleeve.pos(a,1).to(shoulder.add(axis.mul(26.41)),.49*f),0x8d0d28,VELVET);
        for(int j=0;j<24;j++){
            V p=sleeve.pos(T*j/24,.946);
            gem(p,1.79,GOLD);
        }
        mesh(84,2,(a,f)->sleeve.pos(a,.91+.092*f),GOLD,GILT);
        mesh(84,2,(a,f)->sleeve.pos(a,f*.067),GOLD,GILT);
        // The palm rolls as it rises. Five individual fingers unfurl on the end pose.
        V along=armPos(d,hand,1,.03).unit();
        V upright=armPos(d,hand+PI/2,1,.0);
        V out=v(0,0,1).yaw(torsion);
        double tilt=.39+.29*sin(3.6*t+1.5*d);
        V across=upright.mul(cos(tilt)).add(out.mul(sin(tilt)));
        V normal=across.cross(along).unit();
        V end=wrist.add(along.mul(25));
        mesh(22,9,(a,f)->{
            double span=8+5.3*f+1.2*sin(PI*f);
            return wrist.to(end,f).add(across.mul(cos(a)*span)).add(normal.mul((5.94+sin(PI*f))*sin(a)));
        },SKINBASE,SKIN);
        double open=.48+.31*rise-.29*turning+.37*s(4.93,5.74,t);
        for(int j=0;j<4;j++){
            double d0=(1.5-j);
            V base=end.add(across.mul(d0*5.71));
            double reach=new double[]{24.4,27.5,24.8,20.9}[j];
            V dir=along.add(across.mul(d0*.274*open)).unit();
            V joint=base.add(dir.mul(reach*.54)).add(normal.mul(1.8));
            V tip=joint.add(dir.mul(reach*.42)).add(normal.mul(4.3*(1.31-open)));
            taper(base,joint,3.27,2.84,.09,SKINBASE,SKIN);
            taper(joint,tip,2.98,2.01,0,SKINBASE,SKIN);
            ellipsoid(tip,2.06,2.12,2.14,0,0xde8153,SKIN);
        }
        V thumb=wrist.add(along.mul(8)).add(across.mul(6));
        V knuckle=thumb.add(along.mul(8)).add(across.mul(8));
        V tip=knuckle.add(along.mul(10)).add(across.mul(5*open));
        taper(thumb,knuckle,6,4.45,0,SKINBASE,SKIN);taper(knuckle,tip,4.52,2.8,0,SKINBASE,SKIN);
    }
    static final double[] FACE_WIDTH={3,18,25,31,34,35.1,35.3,34,30,23,3};
    static final double[] FACE_DEPTH={4,16,24,30,31,35,36,37,32,23,3};
    static final double[] FACE_SHIFT={17,13,8,4,2,0,-1,-2,-2,-2,-2};
    V skull(double x,double y,double z){
        return neck.add(v(x,y+17,z).roll(.083*cos(2.14*t)).yaw(faceYaw));
    }
    V face(double a,double f,double h){
        double x=sin(a)*(ease(FACE_WIDTH,f)+h);
        double z=cos(a)*(ease(FACE_DEPTH,f)+h)+ease(FACE_SHIFT,f);
        double bridge=7.1*Math.exp(-sq((f-.39)*13)-sq(a*4.9));
        double nose=4.2*Math.exp(-sq((f-.47)*6)-sq(a*7.9));
        return skull(x,f*96,z+bridge+nose);
    }
    V hair(double a,double f){
        double edge=.43+.25*cos(a)+.048*sin(a*3.1);
        double y=mix(edge,.998,f);
        double radius=4.81+2.14*sin(PI*f)+1.14*cos(29*a+2.45*f);
        return face(a,y,radius).add(0,6*f,-2*f);
    }
    void paintedLine(double a0,double a1,double y0,double y1,double bump,double depth,int c,double radius){
        V last=null;
        for(int j=0;j<=12;j++){
            double u=j/12.;
            V p=face(mix(a0,a1,u),mix(y0,y1,u)+bump*sin(u*PI),depth);
            if(last!=null)taper(last,p,radius,radius,0,c,HAIR);last=p;
        }
    }
    void head(){
        figure.mesh(72,46,(a,f)->face(a>PI?a-T:a,f,0),(a,f)->{
            double blush=Math.exp(-sq((f-.4)*12)-sq((cos(a)-.78)*7));
            return blend(0xe39868,0xc14e3f,.4*blush);
        },SKIN);
        mesh(100,31,this::hair,0x27121a,HAIR);
        ellipsoid(skull(0,91,-14),31,15,28,faceYaw,0x26141b,HAIR);
        ellipsoid(skull(0,63,-36),32,33,28,faceYaw,0x22141b,HAIR);
        // Swept locks meet behind the ears.
        for(int k=0;k<27;k++){
            double a=T*k/27;
            V last=null;
            for(int j=0;j<=14;j++){
                double u=j/14.;
                V p=hair(a+u*.62,u*.931);
                if(last!=null)taper(last,p,1.27,1.39,0,k%4==0?0x472023:0x301821,HAIR);
                last=p;
            }
        }
        for(int d:new int[]{-1,1}){
            // Eyes, brows and lashes lie on the turning facial surface.
            double halfBlink=1-s(.049,.003,Math.abs(t-1.32))-.82*s(.07,.01,Math.abs(t-5.41));
            double eye=.528;
            V center=face(.402*d,eye,1.27);
            ellipsoid(center,7.18,Math.max(.63,2.61*halfBlink),2.2,faceYaw+.41*d,0xffecd0,SKIN);
            V iris=face(.386*d,eye,3.53);
            ellipsoid(iris,2.61,2.87*halfBlink+.1,1.41,faceYaw+.38*d,0x2c1a1b,HAIR);
            gem(iris.add(v(-.47,.67,1.42).yaw(faceYaw+.32*d)),.87,0xfffbe9);
            paintedLine(.18*d,.693*d,.522,.549,.031*halfBlink,3.33,0x231019,1.34);
            paintedLine(.2*d,.67*d,.595,.61,.027,2.73,0x311820,1.71);
            paintedLine(.053*d,.132*d,.376,.37,-.005,1.53,0x7c3425,.73);
            V ear=skull(35*d,41,-2);
            ellipsoid(ear,5.9,10.1,5.1,faceYaw,0xd68050,SKIN);
            V top=ear.add(0,-6,1);
            V bottom=top.add(4*d+4*sin(theta),-19,3.45*sin(t*7));
            gem(top,4.7,GOLD);cord(top,bottom,1.18,GOLD);
            ellipsoid(bottom,4,6,4,faceYaw,GOLD,GILT);
            gem(bottom.add(v(0,1,2.6).yaw(faceYaw)),2.35,RUBY);
        }
        paintedLine(-.32,.32,.252,.252,-.034,2.34,0x9f102b,1.91);
        paintedLine(-.29,.30,.249,.249,-.015,2.65,0xc52430,1.34);
        paintedLine(-.21,.23,.242,.239,-.009,2.84,0x77132b,.66);
        // A little cluster of carmine roses pinned to the bun.
        for(int j=0;j<3;j++){
            V core=skull(-35+j*7,68+12*j,-7-j*10);
            for(int k=0;k<8;k++){
                double a=k*2.4;
                double r=9.11-.84*k;
                V p=core.add(v(r*.64*cos(a),r*sin(a),r*cos(a)).yaw(faceYaw));
                ellipsoid(p,6.7,6.8,5.2,faceYaw,blend(0x8e081f,0xf8243b,k/8.),VELVET);
            }
            gem(core.add(v(-6,0,7).yaw(faceYaw)),2.54,GOLD);
        }
    }
    void petals(){
        for(int i=0;i<222;i++){
            int k=5611*i+14;
            double a=T*rnd(k+3);
            double start=1.21+1.51*rnd(k+5),end=5.10+1.17*rnd(k+7);
            double u=sat((t-start)/(end-start));
            double rise=s(.0,.49,u)*s(1,.57,u);
            double height=109+634*rnd(k+8);
            if(i%3==0)height+=179;
            double lift=Math.min(801,height)*rise;
            double phase=a+(3.6+4.87*rnd(k+2))*s(.0,1,u);
            double radius=205+365*rnd(k+6)+104*rise+91*u;
            double x=radius*sin(phase),z=radius*cos(phase);
            double y=4+lift+rise*16*sin(t*6.8+a*11);
            
            V hub=v(x,y,z);
            double size=5.5+13.64*rnd(k+4);
            double twist=phase+2.3*PI*u;
            double rot=rise*(13*u+2*a);
            int col=blend(0xbc1234,0xff4d58,rnd(k+1));
            mesh(9,5,(b,f)->{
                double dx=size*(f*2-1);
                double h=size*sin(PI*f)*(.51+.26*f);
                double curve=h*.16*cos(b)+size*(.32*sq(1-f)-.39*sq(f));
                return hub.add(v(dx,curve,h*sin(b)).roll(rot).yaw(twist));
            },col,VELVET);
        }
    }
    double ring(double dist,double age){
        if(age<0||age>2.48)return 0;
        double d=dist-367*age;
        if(d>47||d< -167)return 0;
        double f=s(47,4,d)*s(-148,-13,d);
        return f*sin(d*.126)*s(2.48,.4,age)*s(0,.138,age);
    }
    void combine(){
        int[] actor=figure.pixels;
        for(int j=0,k=0;j<h;j++){
            double y=(j+.5)/sy;
            for(int i=0;i<w;i++,k++){
                double x=(i+.5)/sx;
                int c=back[k],actorPixel=actor[k];int opacity=actorPixel>>>24;
                double bank=Math.max(609,HY+Math.abs(x-960)*.419);
                if(y>bank){
                    double scale=CAMERA/(y-HY),xx=(x-960)*scale,zz=F*(scale-1.);
                    double d=len(xx,zz);
                    double ripple=ring(d,t-1.52)+ring(d,t-2.74)+ring(d,t-4.46)+.42*ring(d,t-4.77);
                    double q=noise(.013*xx+1.63*t,.032*zz-.19*t)-.5;
                    double r=noise(.032*xx,.087*zz+.84*t)-.5;
                    double dx=6*q+3*r+ripple*17;
                    double dy=4.1*q+1.6*r+2.6*sin(.027*xx+.011*zz-1.8*t)+14*ripple;
                    int wall=sample(plate,w,h,(x+dx)*sx,(2*bank-y+dy*1.6)*sy);
                    double shade=s(1.24,.41,sq((xx-104)/(247+210*flare))+sq((zz+87)/(226+188*flare)));
                    c=blend(c,wall,.43+.17*q+.09*r);
                    c=mult(c,1-.42*shade-.32*sq(s(123,0,d)));
                    int px=(int)Math.min(w-1,Math.max(0,(x+dx)*sx));
                    int py=(int)Math.min(h-1,Math.max(0,(y+dy)*sy));
                    int mirror=actor[py*w+px];
                    if((mirror>>>24)>0&&(mirror>>>24)<=127)c=blend(c,mirror,.69*(mirror>>>24)/127.);
                    c=add(c,0xffecab,.54*sq(Math.max(0,ripple))+.22*s(.62,.94,r+q));
                    c=mult(c,1+.23*Math.min(0,ripple));
                }
                if(opacity>127||y<BASE-48)c=blend(c,actorPixel,opacity/255.);
                double sun=.11*s(776,0,len(x-735,y-148));
                c=add(c,0xffdf93,sun);
                double factor=1-.169*sq((x-960)/1030)-.061*sq((y-542)/574);
                double grain=(rnd(k+398)-.5)*5.1;
                data[k]=rgb(R(c)*factor+grain,G(c)*factor+grain,B(c)*factor+grain);
            }
        }
    }
    void paint(){
        pose();
        figure.clear();
        feet();dress();torso();arms(-1);arms(1);head();petals();
        figure.down();
        combine();
    }
}
