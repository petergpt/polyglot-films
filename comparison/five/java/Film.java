import java.awt.*;
import java.awt.geom.*;
import java.awt.image.*;
import java.io.*;

/** Single frame contract and primitive drawing maths shared across the five pictures. */
abstract class Film {
    static final double PI=Math.PI, T=PI*2;
    int w,h;
    double sx,sy,t;
    BufferedImage frame;
    int[] data;
    void setup() {}
    abstract void paint();
    public static void main(String[] args) throws Exception {
        String[] names={"","Courser","Matinee","Wing","Offshore","Rose"};
        int id=Integer.parseInt(args[0]), first=Integer.parseInt(args[3]), count=Integer.parseInt(args[4]), total=Integer.parseInt(args[5]);
        Film f=(Film)Class.forName(names[id]).getDeclaredConstructor().newInstance();
        f.w=Integer.parseInt(args[1]); f.h=Integer.parseInt(args[2]);
        f.sx=f.w/1920.; f.sy=f.h/1080.;
        f.frame=surface(f.w,f.h); f.data=pixels(f.frame);
        byte[] rgb=new byte[f.w*f.h*3]; f.setup();
        BufferedOutputStream out=new BufferedOutputStream(new FileOutputStream(FileDescriptor.out),65536);
        for(int k=first;k<first+count;k++) {
            f.t=6.*k/total;
            f.paint();
            int n=0;
            for (int p:f.data) {
                rgb[n++]=(byte)(p>>16);rgb[n++]=(byte)(p>>8);rgb[n++]=(byte)p;
            }
            out.write(rgb);
        }
        out.flush();
    }
    static BufferedImage surface(int w,int h) {return new BufferedImage(w,h,BufferedImage.TYPE_INT_RGB);}
    static int[] pixels(BufferedImage b) {return ((DataBufferInt)b.getRaster().getDataBuffer()).getData();}
    Graphics2D graphics(BufferedImage b) {
        Graphics2D g=b.createGraphics();
        g.setRenderingHint(RenderingHints.KEY_ANTIALIASING,RenderingHints.VALUE_ANTIALIAS_ON);
        g.setRenderingHint(RenderingHints.KEY_STROKE_CONTROL,RenderingHints.VALUE_STROKE_PURE);
        g.scale(sx,sy); return g;
    }
    static int hash(int x) {
        x^=x>>>16; x*=0x7feb352d; x^=x>>>15; x*=0x846ca68b; return x^(x>>>16);
    }
    static double rnd(int x){return (hash(x)>>>1)*0x1.0p-31;}
    static double mix(double a,double b,double f){return a+(b-a)*f;}
    static double sat(double x){return x<0?0:(x>1?1:x);}
    static double sq(double x){return x*x;}
    static double smooth(double x){return x*x*(3.-2.*x);}
    static double s(double a,double b,double x){return smooth(sat((x-a)/(b-a)));}
    static double frac(double x){return x-Math.floor(x);}
    static double mod(double x,double period){return x-Math.floor(x/period)*period;}
    static double len(double x,double y){return Math.sqrt(x*x+y*y);}
    static int clip(double n){return n<0?0:(n>=255?255:(int)n);}
    static int rgb(double r,double g,double b){return clip(r)<<16|clip(g)<<8|clip(b);}
    static int R(int c){return (c>>16)&255;}
    static int G(int c){return (c>>8)&255;}
    static int B(int c){return c&255;}
    static int mult(int c,double a){return rgb(R(c)*a,G(c)*a,B(c)*a);}
    static int add(int c,int a,double m){return rgb(R(c)+R(a)*m,G(c)+G(a)*m,B(c)+B(a)*m);}
    static int blend(int c,int d,double u) {
        int k=(int)(256.*sat(u)), l=256-k;
        return ((((c&0xff00ff)*l+(d&0xff00ff)*k)&0xff00ff00)|(((c&0xff00)*l+(d&0xff00)*k)&0xff0000))>>>8;
    }
    static final int N=16384;
    static final double[] wave=new double[N], field=new double[65536];
    static {
        for(int n=0;n<N;n++)wave[n]=Math.sin(T*n/N);
        for(int n=0;n<field.length;n++)field[n]=rnd(1493+n);
    }
    static double sin(double x){return wave[(int)(x*(N/T))&(N-1)];}
    static double cos(double x){return wave[((int)(x*(N/T))+N/4)&(N-1)];}
    static double noise(double x,double y) {
        int i=(int)Math.floor(x), j=(int)Math.floor(y);
        double u=smooth(x-i),v=smooth(y-j);
        int k=(i&255)|((j&255)<<8), l=((i+1)&255)|((j&255)<<8);
        return mix(mix(field[k],field[l],u),mix(field[(k+256)&65535],field[(l+256)&65535],u),v);
    }
    static int sample(int[] buf,int w,int h,double x,double y){
        x=Math.max(0,Math.min(w-1.001,x)); y=Math.max(0,Math.min(h-1.001,y));
        int i=(int)x,j=(int)y, p=j*w+i;
        if (w==1||h==1)return buf[p];
        double u=x-i, v=y-j;
        return blend(blend(buf[p],buf[p+1],u),blend(buf[p+w],buf[p+w+1],u),v);
    }
    static Color color(int n){return new Color(n);}
    static Color alpha(int n,double a){return new Color((clip(a*255.)<<24)|(n&0xffffff),true);}
    static void ink(Graphics2D g,int n,double a){g.setColor(alpha(n,a));}
    static void line(Graphics2D g,double width){g.setStroke(new BasicStroke((float)width,BasicStroke.CAP_ROUND,BasicStroke.JOIN_ROUND));}
    static void stroke(Graphics2D g,Shape sh,int n,double a,double width){ink(g,n,a);line(g,width);g.draw(sh);}
    static void fill(Graphics2D g,Shape sh,int n,double a){ink(g,n,a);g.fill(sh);}
    static Ellipse2D.Double oval(double x,double y,double rx,double ry){return new Ellipse2D.Double(x-rx,y-ry,2*rx,2*ry);}
    static Rectangle2D.Double rect(double x,double y,double dx,double dy){return new Rectangle2D.Double(x,y,dx,dy);}
    static Path2D.Double path(double...xy){Path2D.Double p=new Path2D.Double(); p.moveTo(xy[0],xy[1]);for(int i=2;i<xy.length;i+=2)p.lineTo(xy[i],xy[i+1]);return p;}
    static Path2D.Double cubic(double...xy){Path2D.Double p=new Path2D.Double(); p.moveTo(xy[0],xy[1]);for(int i=2;i<xy.length;i+=6)p.curveTo(xy[i],xy[i+1],xy[i+2],xy[i+3],xy[i+4],xy[i+5]);return p;}
    static void glow(Graphics2D g,double x,double y,double radius,int c,double a){
        g.setPaint(new RadialGradientPaint((float)x,(float)y,(float)radius,new float[]{0,.25f,.62f,1},
                new Color[]{alpha(c,a),alpha(c,a*.57),alpha(c,a*.14),alpha(c,0)}));
        g.fill(oval(x,y,radius,radius));
    }
}
