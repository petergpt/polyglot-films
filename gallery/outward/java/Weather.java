import static java.lang.Math.*;

abstract class Weather extends Hangar {
    // Cloud shadows and highlights on a plane at world height level.
    int cirrus(int c,double x,double y,double z,double level,double size,double drift,
               double cut,double alpha,int low,int high){
        double k=level-eye.y;
        if(y*k<0||abs(y)<.017)return c;
        double dist=k/y;
        double a=(eye.x+dist*x+drift)*size,b=(eye.z+dist*z)*size;
        double q=fb(a,b);
        double coverage=alpha*sm(cut,cut+.254,q)*min(1,abs(y)*8);
        if(coverage<=0)return c;
        double s=sat(.48+2.6*(q-fb(a+4.8*sun.x,b+4.8*sun.z)));
        return blend(c,hdr(mix(low,high,s),1),coverage);
    }
    // Screen-vertical relief grids. Rows become more distant as the angle flattens.
    interface Height { double f(double x,double z); }
    interface Paint { int f(double x,double h,double z,V n); }
    void landscape(T base,double x0,double x1,double z0,double z1,int m,int n,Height height,Paint paint){
        P[] last=new P[m+1];
        double dx=(x1-x0)/m,dz=(z1-z0)/n;
        double[] a=new double[m+3],b=new double[m+3],d=new double[m+3];
        for(int j=-1;j<=n+1;j++){
            double z=z0+(j-1)*dz;
            for(int i=-1;i<=m+1;i++)d[i+1]=height.f(x0+i*dx,z+dz);
            if(j>0){
                P old=null,prev=null;
                for(int i=0;i<=m;i++){
                    double x=x0+i*dx,y=b[i+1];
                    V normal=base.n((b[i]-b[i+2])/(2*dx),1,(a[i+1]-d[i+1])/(2*dz));
                    int ground=paint.f(x,y,z,normal);
                    if(inLight) continue;
                    P p=lit(base.p(x,y,z),ground);
                    if(i>0&&j>1){
                        if(abs(p.z-old.z)<abs(prev.z-last[i].z))quad(old,prev,p,last[i]);
                        else quad(prev,p,last[i],old);
                    }
                    prev=p;old=last[i];last[i]=p;
                }
            }
            double[] tmp=a;a=b;b=d;d=tmp;
        }
    }
    int landLight(int dark,int light,V n,double ao){
        double a=sat((.11+.89*max(0,n.dot(sun)))*ao);
        return mix(dark,light,a);
    }
    double ridged(double x,double z){
        double q=0,s=.55;
        for(int i=0;i<6;i++){
            double d=1-abs(2*noise(x,z)-1);
            q+=d*d*s;
            double a=x*1.6-z*1.19+63.5,b=x*1.19+z*1.6-31;
            x=a;z=b;s*=.57;
        }
        return q;
    }
    void wake(V[] path,V axis,double width,double opacity,int color){
        double ao=this.opacity;
        P q0=null,q1=null;
        for(int i=0;i<path.length;i++){
            double u=(double)i/(path.length-1);
            double r=width*(.1+u);
            V a=path[i];
            P p0=lit(a.ma(axis,r),color),p1=lit(a.ma(axis,-r),color);
            this.opacity=opacity*(1-u)*(1-u);
            if(i>0)quad(q0,q1,p1,p0);
            q0=p0;q1=p1;
        }
        this.opacity=ao;
    }
}
