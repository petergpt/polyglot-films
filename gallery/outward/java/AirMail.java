import java.io.*;
import java.util.*;
import static java.lang.Math.*;

/** A rear-facing mail lock is both an optical rangefinder and a parcel chute. */
public final class AirMail extends Carrier {
    static final double FOV=63, R=2.556, FOCAL=.5/tan(FOV*.5*D);
    double d,roll,ex,ey;
    byte[] cut;
    int frame;
    double opening,slam,launch,unroll,fillOut,jerk,pass;
    V mail;
    T envelope,parachute;
    static double retreat(double f){
        double u=min(16,f),v=max(0,f-16);
        return 3.38+.045*u+.012*sq(u)+.429*v-.00094*v*v;
    }
    void opticsAt(int index){
        frame=index;t=index/143.;
        double f=frame;
        d=retreat(f);
        roll=.073*sm(20,38,f)-.151*sm(39,75,f)+.13*sm(79,139,f);
        ex=1.371*sm(20,44,f);
        ey=-.86*sm(20,44,f);
        slam=sm(29,43,f);opening=(1-slam+sm(44,57,f))*(1-sm(61,75,f));
    }
    static void printTrack(){
        System.out.println("0.5 0.5 1 0");
        AirMail a=new AirMail();
        for(int f=1;f<48;f++){
            a.opticsAt(f);
            double c=cos(a.roll),s=sin(a.roll);
            double x=.5-FOCAL*(a.ex*c+a.ey*s)/a.d;
            double y=.5+FOCAL*(a.ey*c-a.ex*s)*16/9/a.d;
            double diameter=2*FOCAL*R*16/9/a.d;
            double scale=min(1,diameter*1.113+.011);
            // Avoid a cusp as the full composition clears the circular crop.
            if(scale>.939&&scale<1)scale+=.061*sq((scale-.939)/.061)*(1-(scale-.939)/.061);
            scale*=1-.57*a.slam;
            System.out.println(x+" "+y+" "+scale+" "+a.roll/D);
        }
    }
    public static void main(String[] args)throws Exception{
        if(args.length==1&&args[0].equals("track")){printTrack();return;}
        if(args.length!=4)throw new IllegalArgumentException("WIDTH HEIGHT FIRST COUNT");
        int[] q=Arrays.stream(args).mapToInt(Integer::parseInt).toArray();
        if(q[0]<2||q[1]<2||q[2]<0||q[3]<1||q[2]+q[3]>144)
            throw new IllegalArgumentException("Invalid frame range");
        AirMail scene=new AirMail();
        scene.init(q[0],q[1]);scene.cut=new byte[q[0]*q[1]];
        try(BufferedOutputStream out=new BufferedOutputStream(new FileOutputStream(FileDescriptor.out),1<<17)){
            for(int f=q[2];f<q[2]+q[3];f++){
                if(f==0)Arrays.fill(scene.rgb,(byte)0);
                else scene.frame(f/143.);
                out.write(scene.rgb);
            }
        }
    }

    @Override void scene(){
        opticsAt((int)round(t*143));
        double f=frame;
        launch=sm(49,76,f); unroll=sm(57,75,f);
        fillOut=sm(65,84,f);
        jerk=bell(f,85.5,4.1);
        pass=sm(42,87,f);
        double seconds=max(0,(f-53)/24.);
        double delay=max(0,(f-81)/24.);
        double drop=4.92*sq(min(seconds,28./24)) + 3.88*delay+1.27*(1-exp(-6.22*delay))-.33*bell(f,90,4.3);
        double rollOut=.229*sm(72,87,f)*exp(-.014*max(0,f-85))*sin(.143*(f-84));
        double wind=sm(64,90,f)*sin(.119*(f-82));
        double separation=13.84+2.17*sm(89,144,f);
        double throwZ=lerp(1.571,-retreat(min(f,57))+13.84,sm(49,76,min(f,57)));
        mail=v(-2.95*sm(55,76,f)-.084*max(0,f-73)+.594*wind,-drop-.247*launch,
               lerp(1.571,-d+separation,launch));
        envelope=I.at(mail).ry(.39*sm(53,70,f)-.721*sm(68,103,f)+.481*sm(103,142,f))
                   .rz(.133*bell(f,64,7.6)+rollOut-.053*wind+.102*sin(.097*f)*(1-sm(52,61,f)))
                   .rx(-.451*bell(f,68,7.8)+.181*jerk+.074*wind);
        double inflate=fillOut+.059*jerk-.034*bell(f,93,3.81);
        V high=mail.add(.668*wind+.364*bell(f,72,6),1.153+1.91*unroll+.484*inflate,.37*wind);
        parachute=I.at(high).rz(-.094*wind+.112*bell(f,69,6)).rx(-.081*cos(.11*f)).ry(.286*sin(.089*f));
        double chase=sm(43,72,f);
        V aim=v(0,0,0);
        V eyePos=v(ex,ey,-d);
        if(f>=43){
            V sight=mail.add(.33*wind,3.193*sm(53,81,f)+.181*sm(82,121,f),0);
            double lookX=lerp(ex,mail.x+4.11*cos((f-66)*.045),chase);
            double lookY=lerp(ey,sight.y+2.11+5.93*sm(74,148,f),chase);
            eyePos=v(lookX,lookY,-d);
            aim=v(lerp(ex,sight.x-.691*bell(f,64,9),chase),lerp(ey,sight.y,chase),sight.z*chase);
        }else aim=v(ex,ey,0);
        view(eyePos,aim,FOV,roll,v(-.515,.754,-.579));
        palette(0x1574af,0xa9d6f4,0xffebc3,0xcce8ff,0x71a1c6,0x9abbd3,568);
        hazeStart=23; key=.861;fill=.653;bounce=.359;chroma=1.12;contrast=1.102;
        bloom=.216;vignette=.417;grain=1.24;coarseCloud=true;
        backdrop();
        port(frame);
        T body=I.to(8.29*sm(55,104,f),6.64*sm(60,106,f),9.18*sm(62,113,f))
                .rz(.102*sin(f*.097)+.412*sm(55,96,f)).ry(.482*sm(48,92,f)).rx(-.274*sm(51,83,f));
        if(f<104){
            casts(body.p(0,0,5),17,()->carrier(body,frame,opening,throwZ));
        }
        if(f>=44){
            // The letter emerges from shade while leaving the lock.
            double shade=sm(47,58,f);
            key=.334+.506*shade;fill=.482+.131*shade;
            letter(envelope);
            if(f>=55)canopy(parachute,envelope,frame,unroll,inflate);
        }
    }
    /**
     * The mirror lies on the stern plane. Test coverage at four subpixel
     * samples against the actual depth of the iris, rivets and lip. Resolve
     * foreground radiance independently of the hidden image behind the glass.
     */
    @Override void post(){
        if(frame>=43){super.post();return;}
        double cx=.5*W-lens*(ex*cos(roll)+ey*sin(roll))/d;
        double cy=.5*H+lens*(ey*cos(roll)-ex*sin(roll))/d;
        double rad=R*lens/d,rs=rad*rad;
        double plane=1/d;
        int xmin=max(0,(int)((cx-rad)*.5)-1),xmax=min(w,(int)((cx+rad)*.5)+2);
        int ymin=max(0,(int)((cy-rad)*.5)-1),ymax=min(h,(int)((cy+rad)*.5)+2);
        Arrays.fill(cut,(byte)0);
        int[] offsets={0,1,W,W+1};
        for(int y=ymin;y<ymax;y++)for(int x=xmin;x<xmax;x++){
            int idx=(y*W+x)*2;
            double px=x*2+.5-cx,py=y*2+.5-cy;
            if(px*px+py*py>rs+3*rad+3)continue;
            int n=0,r=0,g=0,b=0;
            for(int k=0;k<4;k++){
                int p=idx+offsets[k];
                if(sq(px+(k&1))+sq(py+(k>>1))<=rs&&depth[p]<plane)continue;
                int c=col[p];r+=hi(c);g+=md(c);b+=lo(c);n++;
            }
            if(n==4)continue;
            cut[y*w+x]=(byte)(4-n);
            int ink=n==0?0:high(r/n,g/n,b/n);
            for(int offset:offsets)col[idx+offset]=ink;
        }
        super.post();
        double coat=sm(6,24,frame);
        for(int y=ymin;y<ymax;y++)for(int x=xmin;x<xmax;x++){
            int n=cut[y*w+x];if(n==0)continue;
            double px=(2*x+1-cx)/rad,py=(2*y+1-cy)/rad;
            double rim=sq(sq(px*px+py*py));
            double gleam=bell(px+.54*py,-1.74+.072*frame,.079)+.31*bell(px+.54*py,-1.57+.072*frame,.037);
            double tint=coat*(.012+.113*rim+.193*gleam);
            double visible=1-.25*n,glaze=.25*n*tint,alpha=visible+glaze;
            int j=(y*w+x)*4;
            if(alpha<.5/255){
                rgb[j]=rgb[j+1]=rgb[j+2]=rgb[j+3]=0;continue;
            }
            rgb[j]=(byte)min(255,(int)round((visible*(rgb[j]&255)+glaze*(137+87*gleam))/alpha));
            rgb[j+1]=(byte)min(255,(int)round((visible*(rgb[j+1]&255)+glaze*(196+32*gleam))/alpha));
            rgb[j+2]=(byte)min(255,(int)round((visible*(rgb[j+2]&255)+glaze*242)/alpha));
            rgb[j+3]=(byte)round(alpha*255);
        }
    }
}
