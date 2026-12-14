import java.io.*;
import java.util.*;
import static java.lang.Math.*;

/** Entry point. The renderer is headless and writes complete RGB frames directly to the pipe. */
public final class Flight {
    public static void main(String[] args) throws Exception {
        if(args.length != 6) throw new IllegalArgumentException("ID WIDTH HEIGHT FIRST COUNT TOTAL");
        int[] p=Arrays.stream(args).mapToInt(Integer::parseInt).toArray();
        if(p[0]<1 || p[0]>15 || p[1]<2 || p[2]<2 || p[3]<0 || p[4]<1 || p[5]<p[3]+p[4])
            throw new IllegalArgumentException("Invalid shot or range");
        Optics shot=(Optics)Class.forName("Shot"+p[0]).getDeclaredConstructor().newInstance();
        shot.init(p[1],p[2]);
        BufferedOutputStream out=new BufferedOutputStream(new FileOutputStream(FileDescriptor.out),1<<17);
        for(int frame=p[3];frame<p[3]+p[4];frame++) {
            shot.frame(frame/(double)max(p[5]-(shot.loop()?0:1),1));
            out.write(shot.rgb);
        }
        out.flush();
    }
}

/** Coordinates in metres. X right, Y up, Z away from viewer. */
final class V {
    final double x,y,z;
    V(double x,double y,double z){this.x=x;this.y=y;this.z=z;}
    V add(V a){return new V(x+a.x,y+a.y,z+a.z);}
    V sub(V a){return new V(x-a.x,y-a.y,z-a.z);}
    V add(double i,double j,double k){return new V(x+i,y+j,z+k);}
    V mul(double s){return new V(x*s,y*s,z*s);}
    V mul(double i,double j,double k){return new V(x*i,y*j,z*k);}
    V ma(V a,double s){return new V(x+a.x*s,y+a.y*s,z+a.z*s);}
    V cross(V a){return new V(y*a.z-z*a.y,z*a.x-x*a.z,x*a.y-y*a.x);}
    double dot(V a){return x*a.x+y*a.y+z*a.z;}
    double len2(){return x*x+y*y+z*z;}
    double len(){return sqrt(len2());}
    V unit(){double h=len();return h<1e-15?new V(0,1,0):mul(1/h);}
    V lerp(V b,double t){return ma(b.sub(this),t);}
    V neg(){return new V(-x,-y,-z);}
}

/** Rigid transform with uniform model scale. */
final class T {
    final V o,i,j,k;
    static final T I=new T(new V(0,0,0),new V(1,0,0),new V(0,1,0),new V(0,0,1));
    T(V o,V i,V j,V k){this.o=o;this.i=i;this.j=j;this.k=k;}
    V p(double x,double y,double z){
        return new V(o.x+i.x*x+j.x*y+k.x*z, o.y+i.y*x+j.y*y+k.y*z, o.z+i.z*x+j.z*y+k.z*z);
    }
    V p(V a){return p(a.x,a.y,a.z);}
    V n(double x,double y,double z){
        return new V(i.x*x+j.x*y+k.x*z, i.y*x+j.y*y+k.y*z, i.z*x+j.z*y+k.z*z).unit();
    }
    V n(V a){return n(a.x,a.y,a.z);}
    T to(double x,double y,double z){return new T(p(x,y,z),i,j,k);}
    T to(V a){return to(a.x,a.y,a.z);}
    T at(V a){return new T(a,i,j,k);}
    T rx(double a){double c=cos(a),s=sin(a);return new T(o,i,j.mul(c).ma(k,s),k.mul(c).ma(j,-s));}
    T ry(double a){double c=cos(a),s=sin(a);return new T(o,i.mul(c).ma(k,-s),j,k.mul(c).ma(i,s));}
    T rz(double a){double c=cos(a),s=sin(a);return new T(o,i.mul(c).ma(j,s),j.mul(c).ma(i,-s),k);}
    T scale(double s){return new T(o,i.mul(s),j.mul(s),k.mul(s));}
}

class Maths {
    static final double TAU=PI*2, D=PI/180;
    static final V X=new V(1,0,0),Y=new V(0,1,0),Z=new V(0,0,1),O=new V(0,0,0);
    static final T I=T.I;
    static V v(double x,double y,double z){return new V(x,y,z);}
    static double sq(double x){return x*x;}
    static double sat(double x){return max(0,min(1,x));}
    static double ease(double x){x=sat(x);return x*x*(3-2*x);}
    static double sm(double a,double b,double t){return ease((t-a)/(b-a));}
    static double lerp(double a,double b,double t){return a+(b-a)*t;}
    static double fract(double x){return x-floor(x);}
    static double frac(double x){return fract(x);}
    static double bell(double t,double p,double w){return exp(-sq((t-p)/w));}
    static int hash(int x){x^=x>>>16;x*=0x7feb352d;x^=x>>>15;x*=0x846ca68b;x^=x>>>16;return x;}
    static double rnd(int x){return (hash(x)>>>1)/2147483648.;}
    static int R(int c){return (c>>16)&255;}
    static int G(int c){return (c>>8)&255;}
    static int B(int c){return c&255;}
    static int rgb(double r,double g,double b){return min(255,max(0,(int)r))<<16|min(255,max(0,(int)g))<<8|min(255,max(0,(int)b));}
    static int shade(int c,double a){return rgb(R(c)*a,G(c)*a,B(c)*a);}
    static int mix(int a,int b,double f){return rgb(lerp(R(a),R(b),f),lerp(G(a),G(b),f),lerp(B(a),B(b),f));}
    static int light(int c,int a,double f){return rgb(R(c)+R(a)*f,G(c)+G(a)*f,B(c)+B(a)*f);}
    // Seamless 2-D lattice and six-octave tile. Wind and projection are evaluated every frame.
    static final int M=1024, MASK=M-1;
    static final float[] lattice=new float[M*M],texture=new float[M*M];
    static {
        for(int i=0;i<M*M;i++)lattice[i]=(float)rnd(i+413);
        for(int y=0;y<M;y++)for(int x=0;x<M;x++){
            double z=0,w=.488;
            for(int s=32;s>=1;s>>=1,w*=.545)z+=w*look(lattice,x/(double)s,y/(double)s,M/s-1);
            texture[y*M+x]=(float)(z-.024);
        }
    }
    static float look(float[] tab,double x,double y,int m){
        int ix=(int)floor(x),iy=(int)floor(y),x0=ix&m,x1=(ix+1)&m,y0=(iy&m)*M,y1=((iy+1)&m)*M;
        float u=(float)(x-ix),v=(float)(y-iy);u*=u*(3-2*u);v*=v*(3-2*v);
        float p=tab[y0+x0],q=tab[y1+x0];
        return (p+(tab[y0+x1]-p)*u)*(1-v)+(q+(tab[y1+x1]-q)*u)*v;
    }
    static float noise(double x,double y){return look(lattice,x,y,MASK);}
    static float fb(double x,double y){return look(texture,x,y,MASK);}
}
