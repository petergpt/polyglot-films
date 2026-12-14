import java.util.*;
import static java.lang.Math.*;

/** Modelling tools. All scene dimensions, profiles, hinges and trim are authored here or in the shot. */
abstract class Hangar extends Optics {
    static final int IVORY=0xf8e6c4,ALUM=0xe1dfd6,STEEL=0x63717d,CHARCOAL=0x272b35,INK=0x142330,BRASS=0xd48c38,
        GOLD=0xf9bc48,COPPER=0xbd582b,RED=0xd32924,BLUE=0x246078,TEAL=0x12a3a5,GLAZE=0x135068,
        AMBER=0xff8f33,AQUA=0x3cefff,WHITE=0xfffbed,EMERALD=0x33e98d;
    static final V[] AXES={X,Y,Z};

    void face(V a,V b,V c,V d,V n,int color,int mat){quad(point(a,n,color,mat),point(b,n,color,mat),point(c,n,color,mat),point(d,n,color,mat));}
    void face(T s,V a,V b,V c,V d,int color,int mat){
        V u=s.p(a),v=s.p(b),w=s.p(c),x=s.p(d);
        V n=v.sub(u).cross(w.sub(u)).unit();
        if(n.dot(eye.sub(u))<0)n=n.neg();
        face(u,v,w,x,n,color,mat);
    }
    void side(V p,V x,V y,V n,int c,int mat){
        if(!inLight&&n.dot(eye.sub(p))<=0)return;
        face(p.sub(x).sub(y),p.add(x).sub(y),p.add(x).add(y),p.sub(x).add(y),n,c,mat);
    }
    void box(T s,double a,double b,double c,int color,int mat){
        V x=s.i.mul(.5*a),y=s.j.mul(.5*b),z=s.k.mul(.5*c);
        V u=s.i.unit(),v=s.j.unit(),w=s.k.unit();
        side(s.o.add(x),y,z,u,color,mat);side(s.o.sub(x),y,z,u.neg(),color,mat);
        side(s.o.add(y),x,z,v,color,mat);side(s.o.sub(y),x,z,v.neg(),color,mat);
        side(s.o.add(z),y,x,w,color,mat);side(s.o.sub(z),y,x,w.neg(),color,mat);
    }
    void box(T s,double a,double b,double c,int color){box(s,a,b,c,color,PAINT);}
    void ball(T s,double a,double b,double c,int color,int mat,int u,int n){
        P[] last=new P[n+1];
        for(int i=0;i<=u;i++){
            double q=(i/(double)u-.5)*PI,m=sin(q),r=cos(q);
            P prev=null,old=null;
            for(int j=0;j<=n;j++){
                double ang=TAU*j/n,y=r*cos(ang),z=r*sin(ang);
                P p=point(s.p(a*m,b*y,c*z),s.n(m/a,y/b,z/c),color,mat);
                if(i>0&&j>0)quad(old,last[j],p,prev);
                old=last[j];last[j]=prev=p;
            }
        }
    }
    void ball(T s,double a,double b,double c,int color,int mat){ball(s,a,b,c,color,mat,12,20);}
    void bead(T s,double radius,int color,int mat){ball(s,radius,radius,radius,color,mat,5,9);}
    void bulb(T s,double radius,int c,double power){
        bead(s,radius,c,EMIT);
        flash(s.o,radius*9*s.i.len(),c,power);
    }
    // Surface of revolution around X. Profile sections are consecutive x, radius pairs.
    void lathe(T g,int color,int mat,int sides,double... pairs){
        for(int k=0;k<pairs.length-2;k+=2)curve(g,pairs[k],pairs[k+1],pairs[k+2],pairs[k+3],color,mat,sides);
    }
    void curve(T g,double a,double ra,double b,double rb,int color,int mat,int n){
        P p=null,q=null;
        for(int j=0;j<=n;j++){
            double angle=j*TAU/n,m=cos(angle),z=sin(angle);
            V nn=g.n(ra-rb,(b-a)*m,(b-a)*z);
            P f=point(g.p(a,ra*m,ra*z),nn,color,mat),l=point(g.p(b,rb*m,rb*z),nn,color,mat);
            if(j>0)quad(p,q,l,f);p=f;q=l;
        }
    }
    void cyl(T g,double length,double radius,int color,int mat,int n){
        double a=length*.5;
        curve(g,-a,radius,a,radius,color,mat,n);
        for(int sign=-1;sign<=1;sign+=2){
            V u=g.n(sign,0,0);P p=point(g.p(sign*a,0,0),u,color,mat),q=null;
            for(int j=0;j<=n;j++){
                double ang=TAU*j/n;
                P f=point(g.p(sign*a,radius*cos(ang),radius*sin(ang)),u,color,mat);
                if(j>0)tri(p,q,f);q=f;
            }
        }
    }
    void cyl(T g,double length,double radius,int color,int mat){cyl(g,length,radius,color,mat,24);}
    void ring(T s,double radius,double tube,int c,int mat,int n,int m){
        P[] last=new P[m+1];
        for(int i=0;i<=n;i++){
            double a=i*TAU/n,y=cos(a),z=sin(a);
            P before=null,old=null;
            for(int j=0;j<=m;j++){
                double q=j*TAU/m,r=radius+tube*cos(q);
                P p=point(s.p(tube*sin(q),y*r,z*r),s.n(sin(q),y*cos(q),z*cos(q)),c,mat);
                if(i>0&&j>0)quad(old,last[j],p,before);
                old=last[j];last[j]=before=p;
            }
        }
    }
    void ring(T s,double radius,double tube,int c,int mat){ring(s,radius,tube,c,mat,36,7);}
    T along(V a,V b){
        V i=b.sub(a).unit(),k=i.cross(abs(i.y)<.95?Y:Z).unit(),j=k.cross(i);
        return new T(a,i,j,k);
    }
    void rod(V a,V b,double r,int color,int mat,int n){
        T s=along(a,b);double length=b.sub(a).len();
        curve(s,0,r,length,r,color,mat,n);
    }
    void strut(T s,V a,V b,double r,int c,int mat){rod(s.p(a),s.p(b),r*s.i.len(),c,mat,9);}
    void beam(T s,V a,V b,double u,double w,int color,int mat){
        V x=s.p(a),y=s.p(b);double r=s.i.len();
        box(along(x,y).at(x.lerp(y,.5)),x.sub(y).len(),u*r,w*r,color,mat);
    }
    void line(V a,V b,double thickness,int c){line(a,b,thickness,c,1);}
    void line(V a,V b,double thickness,int c,double gain){
        if(inLight||thickness<=0)return;
        V dir=b.sub(a),d=dir.cross(eye.sub(a)).unit().mul(.5*thickness);
        quad(glow(a.sub(d),c,gain),glow(a.add(d),c,gain),glow(b.add(d),c,gain),glow(b.sub(d),c,gain));
    }
    void wire(T s,V a,V b,double width,int c){line(s.p(a),s.p(b),width*s.i.len(),c);}
    void cable(V a,V b,V sag,double width,int c,int n){
        V p=a;
        for(int i=1;i<=n;i++){
            double f=i/(double)n;
            V q=a.lerp(b,f).ma(sag,4*f*(1-f));
            line(p,q,width,c);p=q;
        }
    }

    /** Cambered foil, X forward, Z along the span. Set sweep positive toward tail. */
    void foil(T s,double span,double root,double tip,double sweep,double rise,double thick,int color,int mat,int count){
        int N=24;
        P[] last=new P[N+1];
        for(int i=0;i<=count;i++){
            double f=i/(double)count,scale=1-.13*sm(.88,1,f),chord=lerp(root,tip,f)*scale;
            P prev=null,old=null;
            for(int j=0;j<=N;j++){
                double theta=j*TAU/N,x=cos(theta),y=sin(theta)*(.68+.32*x);
                double r=thick*chord;
                V a=s.p(.5*x*chord-f*sweep,y*r+rise*f,span*f);
                V normal=s.n(2*(x*(.68+.32*x)-.32*sq(sin(theta))),sin(theta)/thick,
                    (sweep*2*x-rise*sin(theta)/thick+.5*(root-tip))/span);
                P q=point(a,normal,color,mat);
                if(i>0&&j>0)quad(old,last[j],q,prev);
                if(i==count&&j>0)tri(point(s.p(-f*sweep,rise,span),s.n(0,0,signum(span)),color,mat),q,prev);
                prev=q;old=last[j];last[j]=q;
            }
        }
    }
    void prop(T s,double radius,int blades,double phase,int c){
        T g=s.scale(radius);
        cyl(g,.2,.095,CHARCOAL,METAL,16);
        ball(g.to(.08,0,0),.17,.094,.094,c,ENAMEL,9,15);
        if(inLight)return;
        // A fan of angular samples approximates the blade's exposure during the shutter.
        double alpha=opacity;boolean old=readLight;readLight=false;
        for(int i=0;i<blades;i++)for(int j=-3;j<=3;j++){
            double a=i*TAU/blades+phase+j*.1;
            T b=g.rx(a);
            opacity=.114*(1-abs(j)*.18);
            face(b,v(0,.05,-.025),v(.012,.95,-.037),v(.02,.98,.042),v(-.015,.1,.07),0x332632,PAINT);
            opacity*=1.3;
            face(b,v(0,.88,-.033),v(.016,.98,-.037),v(.035,1,.04),v(-.004,.89,.051),GOLD,EMIT);
        }
        readLight=old;opacity=alpha;
    }
    void sunLens(double scale){
        P p=raw(eye.ma(sun,9000),0);
        if(p.z<=near)return;
        double x=p.x/W,y=p.y/H,u=scale*sm(1.24,.81,max(abs(x-.5),abs(y-.5))*2);
        if(u<=0)return;
        screenDot(x,y,.25,.25,sunshine,u*.5,3);
        screenDot(x,y,.65,.018,sunshine,u*.32,3);
        for(int i=0;i<6;i++){
            double f=2.24*rnd(i+347),r=.017+.048*rnd(i+635);
            screenDot(x+(.5-x)*f,y+(.5-y)*f,r,r,i%2==0?0x56bccd:0xeb622e,u*.095,0);
        }
    }
}
