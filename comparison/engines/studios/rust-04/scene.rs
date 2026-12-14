// Undertow • A wave seen from the waterline
//
// Coordinates travel with the wave. +x points down the line, +z runs
// across the reef towards shore, and +y is up. Units are metres.
use std::ops::{Add,Sub,Mul,Div,Neg,AddAssign};

#[derive(Copy,Clone,Default,Debug)]
struct V {x:f32,y:f32,z:f32}
#[inline(always)] fn v(x:f32,y:f32,z:f32)->V{ V{x,y,z} }
impl Add for V {type Output=V; #[inline(always)] fn add(self,b:V)->V {v(self.x+b.x,self.y+b.y,self.z+b.z)}}
impl AddAssign for V {#[inline(always)] fn add_assign(&mut self,b:V){*self=*self+b;}}
impl Sub for V {type Output=V; #[inline(always)] fn sub(self,b:V)->V {v(self.x-b.x,self.y-b.y,self.z-b.z)}}
impl Neg for V {type Output=V; #[inline(always)] fn neg(self)->V {-1.*self}}
impl Mul<f32> for V {type Output=V; #[inline(always)] fn mul(self,b:f32)->V {v(self.x*b,self.y*b,self.z*b)}}
impl Mul<V> for f32 {type Output=V; #[inline(always)] fn mul(self,b:V)->V {b*self}}
impl Mul for V {type Output=V; #[inline(always)] fn mul(self,b:V)->V {v(self.x*b.x,self.y*b.y,self.z*b.z)}}
impl Div<f32> for V {type Output=V; #[inline(always)] fn div(self,b:f32)->V {self*(1./b)}}
impl V {
    #[inline(always)] fn dot(self,b:V)->f32{self.x*b.x+self.y*b.y+self.z*b.z}
    #[inline(always)] fn cross(self,b:V)->V{v(self.y*b.z-self.z*b.y,self.z*b.x-self.x*b.z,self.x*b.y-self.y*b.x)}
    #[inline(always)] fn len(self)->f32{self.dot(self).sqrt()}
    #[inline(always)] fn unit(self)->V{self/self.dot(self).max(1e-15).sqrt()}
    #[inline(always)] fn lum(self)->f32{self.dot(v(0.24,0.68,0.08))}
}
const BLACK:V=V{x:0.,y:0.,z:0.};
#[inline(always)] fn sat(x:f32)->f32{x.clamp(0.,1.)}
#[inline(always)] fn sq(x:f32)->f32{x*x}
#[inline(always)] fn mix(a:f32,b:f32,t:f32)->f32{a+(b-a)*t}
#[inline(always)] fn lerp(a:V,b:V,t:f32)->V{a+(b-a)*t}
#[inline(always)] fn ease(x:f32)->f32{x*x*(3.-2.*x)}
#[inline(always)] fn sm(a:f32,b:f32,x:f32)->f32{ease(sat((x-a)/(b-a)))}
#[inline(always)] fn decay(x:f32)->f32{(-x).exp()}
#[inline(always)] fn hash(mut i:u32)->u32{
    i^=i>>16;i=i.wrapping_mul(0x7feb352d);i^=i>>15;
    i=i.wrapping_mul(0x846ca68b);i^(i>>16)
}
#[inline(always)] fn rnd(i:u32)->f32{(hash(i)>>8) as f32*(1./16777216.)}
#[inline(always)] fn grid(x:i32,y:i32)->u32{(x as u32).wrapping_mul(0x39b970a1).wrapping_add((y as u32).wrapping_mul(0x7c2b1935))}
#[inline(always)] fn nval(x:i32,y:i32)->f32{rnd(grid(x,y))*2.-1.}
#[inline(always)] fn noise(x:f32,y:f32)->f32{
    let a=x.floor() as i32; let b=y.floor() as i32;
    let i=ease(x-a as f32);let j=ease(y-b as f32);
    mix(mix(nval(a,b),nval(a+1,b),i),mix(nval(a,b+1),nval(a+1,b+1),i),j)
}
#[inline(always)] fn fib(x:f32,y:f32)->f32{
    let a=x*1.837-y*0.942; let b=x*0.942+y*1.837;
    noise(x,y)+0.49*noise(a,b)+0.245*noise(a*1.8-b,b*1.8+a)+0.12*noise(-7.9*y,8.2*x)
}
struct Rand(u32);
impl Rand{
    fn f(&mut self)->f32{self.0=self.0.wrapping_add(0x9e3779b9);rnd(self.0)}
    fn s(&mut self)->f32{self.f()*2.-1.}
}

struct Camera {
    w:usize,h:usize,f:f32,pos:V,right:V,up:V,dir:V,sun:V,t:f32,
}
impl Camera{
    fn new(w:usize,h:usize,t:f32)->Self{
        // The housing is floating in the rip, swaying against the inshore current.
        let lift=sm(0.,2.35,t)-sm(3.7,5.6,t);
        let yaw=0.768+0.083*sm(1.1,6.3,t)+0.017*(t*1.84-0.4).sin();
        let pitch=0.084+0.061*lift+0.017*(2.8*t+0.3).sin();
        let roll=0.017*(1.85*t+0.3).sin()+0.009*(3.45*t+1.9).cos();
        let dir=v(yaw.sin()*pitch.cos(),pitch.sin(),-yaw.cos()*pitch.cos());
        let horizontal=v(yaw.cos(),0.,yaw.sin());
        let right=horizontal*roll.cos()+horizontal.cross(dir)*roll.sin();
        let up=right.cross(dir);
        let pos=v(0.135*(t*1.55).sin()+4.03*sm(3.76,6.31,t),0.59+0.102*(2.77*t+0.5).sin()+0.036*(4.43*t).sin(),
            11.78-0.598*t+0.56*sm(4.,6.31,t)+0.137*(2.49*t+1.).cos());
        let sun=v(1.285f32.sin(),0.123,-1.285f32.cos()).unit();
        Camera{w,h,f:w as f32*0.542,pos,dir,right,up,t,sun}
    }
    #[inline(always)] fn project(&self,p:V)->V{
        let d=p-self.pos;
        let iz=self.dir.dot(d).recip();
        v(self.w as f32*0.5+self.f*iz*self.right.dot(d)-0.5,
          self.h as f32*0.5-self.f*iz*self.up.dot(d)-0.5, iz)
    }
    #[inline(always)] fn ray(&self,x:usize,y:usize)->V{
        self.dir+self.right*((x as f32+0.5-self.w as f32*0.5)/self.f)
          +self.up*((self.h as f32*0.5-y as f32-0.5)/self.f)
    }
}

// Seven tangent-continuous panels from the trough, up the face, round
// the overturning sheet and along the back. Control points are (z,y/H).
const A:[[f32;2];22]=[
    [5.8,-0.025],[2.5,-0.025],[1.,0.20],[0.,0.45],
    [-0.6,0.60],[-1.,0.722],[-1.4,0.803],
    [-1.72,0.868],[-2.,0.907],[-2.2,0.932],
    [-2.39,0.956],[-2.53,0.974],[-2.72,0.985],
    [-2.85,0.992],[-2.96,0.997],[-3.14,0.999],
    [-3.46,1.003],[-3.68,0.997],[-4.,0.98],
    [-6.,0.875],[-9.7,0.],[-15.,0.]
];
const B:[[f32;2];22]=[
    [5.8,-0.025],[2.5,-0.025],[0.14,0.16],[0.,0.455],
    [-0.1,0.665],[-0.09,0.74],[-0.12,0.807],
    [-0.16,0.89],[-0.27,0.91],[-0.32,0.93],
    [-0.4,0.962],[-0.45,0.97],[-0.55,0.98],
    [-0.66,0.991],[-0.8,0.997],[-0.92,1.],
    [-1.13,1.005],[-1.35,0.995],[-1.55,0.975],
    [-4.55,0.675],[-9.7,0.],[-15.,0.]
];
const C:[[f32;2];22]=[
    [5.8,-0.025],[2.65,-0.025],[0.02,0.08],[0.,0.46],
    [-0.02,0.73],[0.57,0.84],[1.1,0.84],
    [1.62,0.84],[2.01,0.715],[2.15,0.68],
    [2.41,0.615],[2.58,0.711],[2.58,0.798],
    [2.58,0.91],[2.07,0.951],[1.80,0.969],
    [1.13,1.014],[0.21,1.],[-0.25,0.985],
    [-3.6,0.876],[-9.7,0.],[-15.,0.]
];
const D:[[f32;2];22]=[
    [5.8,-0.025],[2.8,-0.025],[0.1,0.04],[0.,0.43],
    [-0.07,0.73],[0.65,0.83],[1.63,0.79],
    [3.0,0.735],[3.2,0.17],[3.42,-0.07],
    [3.57,-0.23],[3.8,-0.20],[3.98,-0.10],
    [4.13,-0.017],[4.28,0.095],[4.22,0.25],
    [4.02,0.80],[2.18,1.16],[-0.25,0.95],
    [-3.6,0.66],[-9.7,0.],[-15.,0.]
];
#[inline(always)]fn phase(x:f32,t:f32)->f32{
    t+0.115-x*0.122-0.0156*x*x.max(0.)-0.035*noise(x*0.8,9.35)-0.094*noise(0.22*x,74.51)
}
struct Section{
    p:[V;22],phase:f32,stand:f32,throw:f32,t:f32,x:f32,front:f32
}
impl Section{
    fn new(x:f32,t:f32)->Self{
        let q=phase(x,t);
        let stand=sm(-0.36,1.19,q);
        let throw=sm(0.63,2.17,q);
        let reach=sm(1.92,3.91,q);
        let fall=sq(sat((q-2.1)/1.75));
        let post=sm(3.74,5.93,q);
        let off=0.262*noise(x*0.32+1.7,1.7+0.14*t)+0.122*noise(0.783*x,3.7+t*0.21);
        let height=(3.27+1.32*sm(-0.63,2.07,q)-0.38*sm(2.87,3.82,q))
            *(1.+0.068*noise(0.54*x,1.3+0.32*t)+0.028*noise(1.18*x,0.5*t)+0.036*(x*1.87-0.46*t).cos())
            *(1.-sm(9.,29.,x));
        let mut p=[BLACK;22];
        for j in 0..22 {
            let mut a=[0.;2];
            for k in 0..2{
                a[k]=mix(mix(mix(A[j][k],B[j][k],stand),C[j][k],throw),D[j][k],if k==0{reach}else{fall});
            }
            let u=sm(0.,3.,j as f32);
            p[j]=v(x,height*a[1]*(1.-0.88*post*u),a[0]+u*(off+post*1.7+2.89*sm(7.,19.,x)));
        }
        let roller=Roller::new(x,t);
        Self{p,phase:q,stand,throw,t,x,front:roller.zc+roller.rz}
    }
    #[inline(always)]fn eval(&self,k:usize,u:f32)->V{
        let j=k*3;let a=1.-u;
        self.p[j]*(a*a*a)+self.p[j+1]*(3.*a*a*u)+self.p[j+2]*(3.*a*u*u)+self.p[j+3]*(u*u*u)
    }
    // Displacement is evaluated in travelling material coordinates. The short
    // capillaries move faster beneath the lip and fan out along the face.
    #[inline(always)] fn displace(&self,mut p:V,u:f32,l:f32)->V{
        let t=self.t;
        let x=self.x;
        let face=sm(0.12,0.99,u)*(1.-sm(5.82,6.75,u))*(1.-sm(15.,25.,x));
        let lip=sm(1.65,3.23,u)*(1.-sm(4.31,6.02,u))*self.throw;
        let a=l-t*1.515;
        if face<1. {
            let z=p.z;
            let i=z+0.53*t;
            let j=z+1.02*t;
            let k=z+1.45*t;
            let h=0.050*(1.61*i+1.24*x).sin()+0.055*(2.87*i-0.95*x+1.17).sin()
                 +0.035*(0.96*i+2.61*x+0.62*t).sin()+0.022*(4.32*j-4.16*x-1.5*t).sin()
                 +0.014*(8.2*j+2.89*x+0.63*t).sin()+0.012*(11.04*k-3.27*x).sin()
                 +0.063*noise(x*1.12,j*1.42)+0.028*noise(x*2.74+0.26*t,k*3.56)
                 +0.011*fib(x*4.7+5.35,k*7.9+0.66*x);
            p.y+=(1.-face)*(h+0.67*h*h);
            p.z+=(1.-face)*0.023*(3.1*i-1.5*x+0.85).cos();
            if self.phase>3.67 {
                let dz=z-self.front;
                let w=sm(3.67,3.97,self.phase)*sm(-1.45,-0.23,dz)*sm(1.45,0.02,dz);
                if w>0. {
                    let af=fib(2.32*x,3.74*(dz+0.42*t));
                    let bf=fib(7.85*x-2.51*t,9.31*dz+3.35*t);
                    p.y+=w*(0.218+0.118*af+0.038*bf);
                    p.z+=w*(0.154*af+0.043*bf);
                }
            }
        }
        if face>0. {
            let b=x+0.052*noise(x*1.76,0.77*a)+0.075*(0.43*a+x*1.93).sin();
            if lip>0.04 {
                let edge=sm(2.35,3.20,u)*(1.-sm(3.21,4.32,u));
                let ray=fib(x*4.82+0.18*noise(x*1.84,t),0.95*t+u*0.29);
                let fingers=sm(-0.2,1.36,ray+0.27*noise(14.1*x,t*1.9)+0.13*noise(54.*x,t*3.3));
                p.y-=edge*lip*(0.211*fingers+0.042*noise(12.9*x,t*1.45));
                p.z+=edge*lip*0.089*ray;
            }
            let ripple=0.056*noise(b*2.31,a*1.1)+0.024*noise(b*5.54,a*2.29)
                +0.0088*fib(b*8.7+9.3,a*2.91)+0.004*noise(x*9.27,a*9.34);
            let d=0.066*noise(x*2.41,a*0.48)+0.029*noise(4.77*x+2.5,a*1.25)
                +0.014*fib(b*6.45,a*3.5);
            p.z+=face*(ripple+lip*1.52*d);
            p.y+=face*(d+lip*(1.85*ripple+0.012*noise(x*36.4,a*2.4)));
            p.x+=face*(0.034*noise(x*1.65,a*0.85)+0.011*noise(4.53*x,a*1.44));
        }
        p
    }
}

// Perspective-correct deferred rasteriser with a rolling vertex buffer.
#[derive(Clone,Copy,Default)]struct Pt{p:V,q:V,n:V,u:f32,l:f32}
#[derive(Clone,Copy,Default)]struct G{z:f32,n:V,u:f32,l:f32}
fn tri(cam:&Camera,buf:&mut [G],a:Pt,b:Pt,c:Pt){
    let k=a.q;let l=b.q;let m=c.q;
    if k.z.min(l.z).min(m.z)<=0.{return}
    let x1=k.x.min(l.x).min(m.x).ceil().max(0.) as usize;
    let x2=k.x.max(l.x).max(m.x).floor().min(cam.w as f32-1.) as i32;
    if x2<x1 as i32{return}
    let y1=k.y.min(l.y).min(m.y).ceil().max(0.) as usize;
    let y2=k.y.max(l.y).max(m.y).floor().min(cam.h as f32-1.) as i32;
    if y2<y1 as i32{return}
    let e1=l-k;let e2=m-k;
    let det=e1.x*e2.y-e1.y*e2.x;
    if det.abs()<1e-8{return}
    let r=1./det; let dx=e2.y*r; let dy=-e2.x*r;
    let ex=-e1.y*r;let ey=e1.x*r;
    for y in y1..=y2 as usize{
        let m1=dy*(y as f32-k.y);let m2=ey*(y as f32-k.y);
        let mut idx=y*cam.w+x1;
        for x in x1..=x2 as usize{
            let u=dx*(x as f32-k.x)+m1;
            let v=ex*(x as f32-k.x)+m2;
            let w=1.-u-v;
            if u.min(v).min(w)>=-0.00015 {
                let wa=w*k.z;let wb=u*l.z;let wc=v*m.z;
                let z=wa+wb+wc;
                if z>buf[idx].z{
                    let za=wa/z;let zb=wb/z;let zc=wc/z;
                    buf[idx]=G{z,n:a.n*za+b.n*zb+c.n*zc,u:a.u*za+b.u*zb+c.u*zc,l:a.l*za+b.l*zb+c.l*zc};
                }
            }
            idx+=1;
        }
    }
}
fn grid_surface<F:Fn(f32,&mut [Pt])>(cam:&Camera,buf:&mut [G],x0:f32,x1:f32,delta:f32,cols:usize,build:F){
    let mut a=vec![Pt::default();cols];let mut b=a.clone();let mut c=b.clone();
    let mut x=x0;
    let mut i=0;
    while x<x1{
        build(x,&mut c);
        if i>=2{
            for y in 0..cols{
                let n=(c[y].p-a[y].p).cross(b[(y+1).min(cols-1)].p-b[y.saturating_sub(1)].p).unit();
                b[y].n=n;b[y].q=cam.project(b[y].p);
            }
        }
        if i>=3{
            for y in 1..cols{
                tri(cam,buf,a[y-1],b[y-1],a[y]);
                tri(cam,buf,b[y-1],b[y],a[y]);
            }
        }
        std::mem::swap(&mut a,&mut b);std::mem::swap(&mut b,&mut c);
        x+=delta*(1.+0.0075*sq(x.max(0.)));
        i+=1;
    }
}
fn water(cam:&Camera,buf:&mut [G]){
    let step=(17.8/cam.w as f32).clamp(0.007,0.032);
    let front=((cam.pos.z+3.6-5.8)/step) as usize;
    let steps=[6.5,2.85,3.68,0.9,2.0,5.2,5.8].map(|a|(a/step) as usize);
    let total=front+steps.iter().sum::<usize>()+1;
    grid_surface(cam,buf,-3.,107.,step,total,|x,col|{
        let sec=Section::new(x,cam.t);
        for j in 0..front {
            let l=-((front-j) as f32)*step;
            let p=v(x,sec.p[0].y,5.8-l);
            col[j]=Pt{p:sec.displace(p,l*0.2,l),u:l*0.2,l,..Pt::default()};
        }
        let mut prev=sec.p[0];
        let mut l=0.;
        let mut j=front;
        for k in 0..7{
            for i in 0..(steps[k]+if k==6{1}else{0}){
                let a=i as f32/(steps[k] as f32);let u=k as f32+a;
                let p=sec.eval(k,a);
                l+=(p-prev).len();
                prev=p;
                col[j]=Pt{p:sec.displace(p,u,l),u,l,..Pt::default()};
                j+=1;
            }
        }
    });
}


const SUN:V=V{x:1.,y:0.596,z:0.22};
const HORIZON:V=V{x:1.52,y:0.614,z:0.196};
fn sky(cam:&Camera,r:V,visible:bool)->V{
    let y=r.y.max(0.);
    let ds=(2.-2.*cam.sun.dot(r)).max(0.);
    let dust=decay(8.23*y);
    let mut c=lerp(v(0.018,0.082,0.206),v(0.35,0.54,0.724),decay(y*5.15));
    c=lerp(c,HORIZON,0.95*dust);
    let glow=0.045/(0.055+ds)+0.0018/(0.0012+ds);
    c+=v(1.07,0.54,0.132)*glow;
    if visible{
        let a=r.x/(y+0.05);let b=r.z/(y+0.05);
        let x=a*1.83+0.013*cam.t;let z=b*2.35;
        let mist=fib(x,z);
        let f=fib(x*1.91+mist*0.85,z*2.11)+0.18*fib(11.*x,10.*z);
        let cloud=sm(0.22,0.95,0.78*mist+0.51*f)*sm(0.,0.09,y);
        let lining=sm(-0.8,0.6,fib(x-0.28,z-0.065));
        c=lerp(c,lerp(v(1.22,0.758,0.501),v(0.243,0.223,0.36),lining)+SUN*glow*0.75,0.86*cloud);
        let veil=sm(-0.1,1.,fib(r.z*4.+0.015*cam.t,y*31.+r.z*3.4)+0.38*fib(r.z*15.,y*78.));
        c+=v(0.223,0.124,0.091)*veil*sm(0.,0.05,y);
        // A low distant bank of altocumulus catches a copper lower edge.
        let cx=(r.z-0.007*cam.t)/(y+0.069);
        let cy=1.11/(y+0.061);
        let q=fib(2.16*cx+1.78,2.62*cy+2.07);
        let s=fib(6.12*cx+0.37*q,7.74*cy)+0.16*fib(33.*cx,33.*cy+q);
        let bank=sm(0.06,0.74,q+0.49*s-0.21)*sm(0.269,0.084,y)*sm(0.,0.034,y);
        let rim=sm(-0.45,1.22,s+0.22*q);
        let lit=lerp(v(1.56,0.72,0.26),v(0.289,0.193,0.208),rim)+SUN*glow*0.73;
        c=lerp(c,lit,bank*0.59);
        c+=v(1.32,0.44,0.063)*0.088/(1.+ds*55.);
        c+=v(1.,0.65,0.27)*0.72*decay(66.*ds.sqrt());
        c+=v(42.,33.,20.)*sm(0.0205,0.018,ds.sqrt());
    }
    c
}
#[inline(always)]fn fr(c:f32)->f32{0.024+0.94*sq(sq(1.-c))*(1.-c)}
fn water_light(cam:&Camera,p:V,r:V,g:G)->V{
    if g.u>10.{return whitewater(cam,p,r,g)}
    let t=cam.t;let u=g.u;
    let a=g.l-t*1.515;
    let phase=phase(p.x,t);
    let tube=sm(0.51,2.35,phase)*(1.-sm(3.94,5.13,phase));
    let face=sm(0.14,0.93,u)*(1.-sm(4.65,6.12,u));
    let sheet=sm(1.61,2.94,u)*(1.-sm(4.14,5.91,u))*tube;
    let ocean=1.-sm(0.21,0.73,u);
    let warp=noise(a*1.3,1.5*p.x+6.6);
    let x=p.x+0.09*warp+0.055*noise(2.85*p.x,1.12*a+3.24);
    let y=mix(a*(1.-0.69*face),(u-3.35)*0.75+0.48*t,sm(1.59,2.74,u));
    let da=noise(x*17.+3.6,y*18.7);
    let db=noise(x*26.-y*6.,y*27.+x*6.);
    let dc=noise(x*52.+43.,y*58.+3.);
    let detail=sm(0.009,0.12,g.z);
    let mut n=(g.n+v(da+0.61*dc,db+0.38*da,db-0.45*dc)*(0.025+0.026*ocean+0.10*sheet)*detail).unit();
    if r.dot(n)>0.{n=-n;}
    let cn=sat(-r.dot(n));
    let refs=r+n*(2.*cn);
    let fres=fr(cn);
    let lens=(1.-r.dot(cam.sun)).max(0.);
    let xh=sm(0.,1.,(-p.z+4.9)*0.285+0.6*n.y);
    let pattern=fib(x*3.27+0.3*da,y*2.64+0.2*db);
    let low=fib(x*0.85+warp*0.23,y*1.46);
    let speckle=da*0.48+db*0.41+dc*0.32;
    let range=sm(-0.32,1.5,p.y);
    let ambient=v(0.005,0.024,0.043)+v(0.003,0.031,0.038)*(0.45+0.43*n.y+0.18*low);
    let root=sm(0.09,1.66,u);
    let slope=sm(0.,2.02,u);
    let occl=1.-tube*0.87*(1.-sm(1.36,2.52,u))*(1.-sm(6.4,15.,p.x));
    let through=(0.58+0.33*low+0.21*pattern+0.19*n.x+0.11*speckle).max(0.23);
    let bright=sm(0.35,0.94,slope+0.16*pattern+0.095*warp-0.32*tube);
    let backlit=(0.5+0.5*sm(-0.2,7.,p.x))*(0.46+0.72*sm(0.,2.,u));
    let glow=lerp(v(0.001,0.119,0.134),v(0.078,0.842,0.437),bright)*(0.35+through)*backlit;
    let mut bulk=ambient*occl+glow*(root*occl*face);
    let uv=mix(a,0.53*a,face);
    let gx=x+0.07*noise(3.5*x,1.45*uv);
    let gy=uv+0.16*noise(x*1.76,uv*0.83);
    let (rib,lace)=bubbles(gx,gy,da,db);
    let caustic=sm(-0.31,1.17,0.48*pattern+0.39*lace+0.26*speckle+0.41*warp);
    bulk+=v(0.033,0.214,0.132)*(0.48+0.54*sat(n.y+0.53))*rib*caustic*face*(0.19+0.67*root)*occl;
    bulk+=v(0.009,0.057,0.073)*caustic*ocean;
    bulk+=v(0.003,0.025,0.035)*range*(0.4+0.4*pattern);
    bulk+=v(0.005,0.079,0.127)*(1.-face)*sm(-0.1,0.17,p.y);
    let mut env=sky(cam,refs,false);
    // Below the reflected line of sight to the crest, the water sees the
    // barrel instead of the sky. Keep that dark reflection in the trough.
    let hit=sm(0.05,0.55,-refs.z)*sm(0.64,0.03,refs.y)
        *(1.-sm(8.,21.,p.x+p.z*refs.x/(-refs.z).max(0.02)));
    let redir=sm(-0.2,0.13,refs.y)*(1.-hit);
    env=lerp(v(0.004,0.063,0.078)+v(0.012,0.133,0.119)*xh,env,redir);
    let age=phase-3.69;
    let crash=sm(-0.17,0.38,age);
    env=lerp(env,v(0.274,0.368,0.396)*(1.+0.31*low+0.25*pattern),crash*sm(0.25,-0.61,refs.z));
    let direct=(1.-hit)*sm(-0.02,0.13,refs.y)*mix(0.27,1.,occl);
    let reflect=lerp(env,env*v(0.78,1.,1.),face);
    let mut c=lerp(bulk,reflect*(1.-tube*face*0.59),fres);
    let m=(cam.sun-r).unit();
    let diff=(1.-m.dot(n)).max(0.);
    let spec=(26.*decay(diff*1520.)+2.62*decay(diff*160.)+0.095*decay(diff*17.))*direct;
    c+=v(1.,0.492,0.135)*spec;
    c+=SUN*decay(lens*18.)*0.065;
    let foam_ridge=sm(2.17,3.42,u)*(1.-sm(3.72,5.06,u))*sm(0.64,2.21,phase);
    let crest=sm(1.62,3.74,u)*(1.-sm(4.27,6.11,u));
    let flurry=0.41*pattern+0.33*speckle+0.3*low;
    let foam=sm(0.57,0.96,0.71*foam_ridge+0.17*crest+flurry+0.097*rib+0.19*lace);
    let drift=sm(0.31,0.81,0.37*pattern+0.14*speckle+0.34*low+0.43*lace+0.32*rib-0.243);
    let web=sat(rib*sm(-0.16,0.86,0.31*pattern+0.38*lace+0.44*low+0.19*speckle+0.037*warp));
    let mut ash=0.;
    let mut surge=0.;
    if age> -0.17 {
        let edge=Roller::new(p.x,t);
        let dz=p.z-edge.zc-edge.rz;
        surge=crash*sm(1.93,-0.24,dz-0.47*low+0.19*pattern);
        ash=surge*sm(-0.24,0.69,0.25+0.56*surge+0.41*flurry+0.26*lace+0.23*rib);
    }
    let froth=(foam*sm(0.71,1.98,u)).max(0.38*foam_ridge).max(drift*0.52*ocean).max(ash).max(web*(0.017+0.242*ocean+0.24*sheet));
    let shade=sat(0.34+0.31*n.y+0.24*n.dot(cam.sun)+0.14*pattern+0.12*speckle+0.095*lace);
    let mut surf=lerp(v(0.084,0.211,0.257),v(1.22,1.29,1.18),shade*shade)
        +SUN*(0.23+0.58*crest)*shade;
    if surge>0.008{
        let pt=0.45*noise(57.15*x,58.84*gy)+0.43*noise(124.4*x,125.7*gy);
        let lacy=sat(0.28+0.24*rib+0.21*lace+0.31*pt+0.19*pattern+0.18*speckle+0.083*n.y);
        surf=lerp(surf,lerp(v(0.052,0.12,0.141),v(1.31,1.37,1.27),lacy),0.88*surge);
    }
    c=lerp(c,surf,froth);
    let amber=sm(1.42,0.18,(p.z+0.8).abs())*sm(0.64,1.87,u)*(1.-sm(1.95,2.91,u));
    c+=v(0.035,0.125,0.063)*amber*sat(0.64+0.43*low+0.24*pattern)*sm(0.31,0.82,0.45+n.y);
    let haze=1.-decay(0.00081/g.z+0.00001/sq(g.z));
    lerp(c,HORIZON,haze)
}
fn shade(cam:&Camera,g:&[G])->Vec<V>{
    let mut out=vec![BLACK;cam.w*cam.h];
    for y in 0..cam.h{
        for x in 0..cam.w{
            let idx=y*cam.w+x;let s=g[idx];let ray=cam.ray(x,y);
            let r=ray.unit();
            out[idx]=if s.z>0.{
                water_light(cam,cam.pos+ray/s.z,r,s)
            }else if r.y<0.{
                lerp(v(0.068,0.137,0.191),HORIZON,0.67*decay(-r.y*140.))
            }else{sky(cam,r,true)};
        }
    }
    out
}
#[inline(always)]fn tone(x:f32)->f32{
    let a=x.max(0.);
    let v=(a*(1.77*a+0.15))/(a*(1.72*a+0.81)+0.16);
    sat(v).sqrt()*255.
}
fn develop(cam:&Camera,col:&[V],rgb:&mut [u8]){
    for i in 0..cam.h*cam.w{
        let g=(rnd(i as u32)-0.5)*1.29+0.5;
        let x=i%cam.w;let y=i/cam.w;
        let vign=1.-0.16*(sq((x as f32/cam.w as f32-0.5)*1.92)+sq((y as f32/cam.h as f32-0.5)*1.34));
        let mut c=col[i];
        if x>0&&x<cam.w-1&&y>0&&y<cam.h-1{
            let around=col[i-1]+col[i+1]+col[i-cam.w]+col[i+cam.w];
            c=0.72*c+0.07*around;
        }
        let c=(c*v(1.015,0.998,0.977))*vign;
        rgb[3*i]=(tone(c.x)+g) as u8;
        rgb[3*i+1]=(tone(c.y)+g) as u8;
        rgb[3*i+2]=(tone(c.z)+g) as u8;
    }
}
// The aerated roller. The front travels ballistically at first, then
// spills inshore. Several scales of overturning eddies ride its surface.
fn impact_age(x:f32,t:f32)->f32 {
    phase(x,t)-3.716+0.012*noise(x*3.1,2.7)
}
#[derive(Copy,Clone)]
struct Roller {x:f32,age:f32,rz:f32,ry:f32,zc:f32,base:f32}
impl Roller{
    fn new(x:f32,t:f32)->Self{
        let age=impact_age(x,t).max(0.);
        let rise=1.-decay(3.82*age);
        let spread=0.95*rise+0.31*age;
        let crush=1.-0.125*age-0.1*sq(age);
        let ry=(3.02+0.44*noise(x*1.27,4.55+age*0.76))*rise*crush.max(0.53)*(1.-0.31*sm(3.,10.,x));
        let rz=spread*(1.+0.141*noise(x*2.7,7.14-age));
        let zc=3.79+1.02*age+0.142*noise(x*1.65,5.26)+0.064*noise(x*3.25,0.36*age);
        let base=-0.265-0.09*noise(x*1.58,age*1.34);
        Self{x,age,rz,ry,zc,base}
    }
    fn eval(&self,angle:f32)->(V,f32){
        let x=self.x;let a=self.age;
        let spin=angle+1.32*a+0.413*noise(x*1.34,4.6+a);
        let y=1.42*spin+0.122*noise(x*1.93,spin*2.7);
        let r=x-0.65*a+0.086*noise(2.*x,spin*2.);
        let lumps=fib(2.17*r,2.36*y);
        let small=fib(8.31*r+0.42*lumps,7.81*y);
        let warp=0.16*lumps+0.059*small+0.018*noise(31.1*x,33.34*y);
        let f=self.ry.min(1.);
        let h=self.base+(self.ry+warp*f)*angle.sin();
        let z=self.zc+(self.rz+warp*f)*angle.cos();
        (v(x+f*0.065*noise(4.1*x,5.52*spin),h,z),lumps+0.47*small)
    }
}
fn breakers(cam:&Camera,buf:&mut [G]){
    if cam.t<3.33{return}
    let step=(14./cam.w as f32).clamp(0.006,0.03);
    let count=(5.36/step) as usize;
    grid_surface(cam,buf,-2.1,((cam.t-3.5)*7.6+1.2).max(0.),step,count,|x,col|{
        let roller=Roller::new(x,cam.t);
        for (j,pt) in col.iter_mut().enumerate(){
            let a=-0.315+3.78*j as f32/((count-1) as f32);
            let (p,l)=roller.eval(a);
            *pt=Pt{p,u:12.+a,l,..Pt::default()};
        }
    })
}
fn whitewater(cam:&Camera,p:V,r:V,g:G)->V{
    let a=g.u-12.;
    let n=g.n.unit();
    let h=sm(-0.25,2.2,p.y);
    let t=impact_age(p.x,cam.t);
    let x=p.x-0.65*t;
    let y=a+1.32*t;
    let mid=0.48*fib(x*11.,y*16.)+0.33*noise(x*39.3,y*41.2);
    let fine=noise(x*88.,y*124.)+0.59*noise(x*157.,y*204.);
    let (rib,lace)=bubbles(x*2.38,y*3.43,mid,fine);
    let bubble=0.14*rib+0.18*lace+0.09*mid;
    let bounce=sat(0.28+0.163*g.l+0.118*mid+0.078*fine+0.13*h+0.12*a.sin()+bubble);
    let scatter=sat(0.395+0.27*n.y+0.18*n.dot(cam.sun)+0.18*g.l+0.19*mid+0.19*fine+0.85*bubble);
    let jade=v(0.061,0.145,0.162);let ice=v(0.612,0.796,0.849);
    let c=lerp(jade,ice,bounce)*(0.41+0.81*scatter)+SUN*sq(scatter+0.27*h)*0.972;
    c+v(0.183,0.202,0.199)*sq(1.-r.dot(n).abs())
}


// Depth-tested sprays. Every jet has a birth time and a deterministic
// scatter of small droplets about its centre of mass. Subpixel droplets
// preserve projected area and have a velocity-aligned exposure footprint.
struct Air<'a>{
    cam:&'a Camera,g:&'a [G],col:&'a mut[V],
}
impl Air<'_>{
    #[inline]
    fn dot(&mut self,p:V,rad:f32,opacity:f32,colour:V,velocity:V){
        if opacity<0.002 || p.y< -0.24 {return}
        let c=self.cam;
        let q=c.project(p);
        if q.z<=0. || q.z>4. {return}
        let px=c.f*q.z;
        let rr=px*rad;
        let mut r=(rr*rr+0.62).sqrt();
        if q.x < -r-8. || q.x>c.w as f32+r+8. || q.y< -r-8. || q.y>c.h as f32+r+8.{return}
        let mut blur=if rr<3. {v(velocity.dot(c.right),-velocity.dot(c.up),0.)*(0.0041*px)}else{BLACK};
        if blur.dot(blur)>144.{blur=blur.unit()*12.;}
        r=r.min(124.);
        let rx=r+blur.x.abs();let ry=r+blur.y.abs();
        let min_x=(q.x-rx).ceil().max(0.) as usize;
        let max_x=(q.x+rx).floor().min(c.w as f32-1.) as i32;
        let min_y=(q.y-ry).ceil().max(0.) as usize;
        let max_y=(q.y+ry).floor().min(c.h as f32-1.) as i32;
        if min_x as i32>max_x || min_y as i32>max_y{return}
        let long2=blur.dot(blur)+r*r;
        let area=rr*rr/(r*long2.sqrt());
        let alpha=opacity*area;
        let dz0=1./(1./q.z+rad*0.31);
        let dz1=1./(1./q.z-(rad*0.81).min(0.17));
        let inv=(dz1-dz0).max(1e-8).recip();
        let s=1./(r*r); let f=1./long2;
        let aa=s*(1.-blur.x*blur.x*f);
        let ab=s*2.*blur.x*blur.y*f;
        let bb=s*(1.-blur.y*blur.y*f);
        for y in min_y..=max_y as usize {
            let dy=y as f32-q.y;
            let a=1.-bb*dy*dy; let b=ab*dy;
            let mut i=y*c.w+min_x;
            for x in min_x..=max_x as usize {
                let dx=x as f32-q.x;
                let k=a+dx*(b-aa*dx);
                if k>0.{
                    let fade=sat((dz1-self.g[i].z)*inv);
                    let weight=sat(alpha*fade*k*k);
                    self.col[i]=lerp(self.col[i],colour,weight);
                }
                i+=1;
            }
        }
    }
    // Fast offshore wind lifts filaments from the entire ridge.
    fn wind(&mut self){
        let t=self.cam.t;
        let rate=13300.;
        for i in ((t-1.32)*rate).floor() as i32..(t*rate).ceil() as i32 {
            let mut rng=Rand(hash(i as u32)^0x396fd21f);
            let at=(i as f32+rng.f())/rate;
            let age=t-at;
            let x=rng.f()*17.3-1.42;
            let sec=Section::new(x,at);
            let life=0.36+0.96*rng.f();
            if age<0. || age>life ||sec.phase>4.31{continue}
            let gush=fib(0.84*x,0.85*at)+0.35*noise(4.87*x,2.25*at);
            let flow=(0.81+0.34*gush+0.15*sec.stand).max(0.12)*(1.-sm(11.5,17.,x));
            let power=sm(-0.33,1.34,sec.phase);
            let u=4.45+1.27*rng.f()+0.32*sq(sat((sec.phase-2.04)/1.75));
            let raw=sec.eval(u as usize,u.fract());
            let start=sec.displace(raw,u,8.6+u*0.91);
            let speed=0.45+0.76*rng.f();
            let lift=flow*(2.33+speed+0.76*power)+0.39*rng.s();
            let out=-(2.15+1.89*speed+0.48*rng.s())*flow;
            let turbulence=0.33*noise(1.38*x+0.13*at,1.64*age+0.65*at);
            let spin=0.32*noise(2.4*x+0.21*at,age*2.7+at);
            let dir=v(-2.4+0.49*rng.s()+turbulence,lift+spin,out+turbulence);
            let grav=2.12+0.65*rng.f();
            let vel=dir-v(0.,2.*grav*age,0.);
            let pos=start+age*dir-v(0.,grav*age*age,0.);
            let alpha=sm(0.,0.056,age)*(1.-sm(life*0.41,life,age))*sm(0.02,0.71,flow)*(1.-sm(3.83,4.31,sec.phase));
            if alpha<0.01 {continue}
            let c=lerp(v(0.91,1.12,1.29),v(2.74,2.18,1.41),sat(0.31+0.31*rng.s()+0.22*age+0.18*gush));
            let drift=0.011+0.126*age;
            if rng.f()<0.71{
                self.dot(pos,(0.046+0.10*rng.f()+0.16*age)*flow,alpha*(0.071-0.036*age),c,BLACK);
            }
            for _ in 0..15{
                let offset=v(rng.s(),rng.s(),rng.s())*drift;
                let r=0.002+0.015*rng.f().powi(4);
                self.dot(pos+offset,r,(0.17+0.47*rng.f())*alpha,c*(0.86+0.43*rng.f()),vel);
            }
        }
    }
    // A separate fluid curtain shears off the lower rim and falls into the hollow.
    fn lip(&mut self){
        let t=self.cam.t;
        if t<0.69{return}
        let rate=22300.;
        for i in ((t-0.83)*rate) as i32..(t*rate) as i32{
            let mut rng=Rand(hash(i as u32)^0x7d3bc639);
            let at=(i as f32+rng.f())/rate;let age=t-at;
            let x=rng.f()*16.-1.32;
            let sec=Section::new(x,at);
            if sec.phase<0.81 ||sec.phase>3.86{continue}
            let life=0.12+0.5*sq(rng.f());
            if age>=life{continue}
            let strength=sm(0.81,2.27,sec.phase);
            let a=0.44*noise(x*1.62,at)+0.44*fib(x*5.78,1.7*at);
            let power=sm(-0.43,0.39,a+0.1);
            let u=2.82+1.52*rng.f();
            let eval=|k:&Section| k.displace(k.eval(u as usize,u.fract()),u,8.24+(u-2.)*1.41);
            let start=eval(&sec);
            let jet=(eval(&Section::new(x,at+0.036))-start)/0.036;
            let rip=0.3+power*0.88;
            let dir=0.94*jet+v(0.19+0.78*rng.s(),0.31+0.85*rng.s(),0.47+0.79*rng.s())*rip;
            let gravity=3.61+1.37*rng.f();
            let pos=start+dir*age-v(0.,gravity*age*age,0.);
            if pos.y< -0.19{continue}
            let vel=dir-v(0.,2.*gravity*age,0.);
            let alpha=sm(0.,0.033,age)*(1.-sm(0.31*life,life,age))*strength*(0.19+1.08*power);
            let light=sat(0.55+0.17*power+0.26*rng.s()+0.41*dir.x-0.42*age);
            let c=lerp(v(0.16,0.301,0.376),v(1.56,1.41,1.17),light);
            let radius=(0.016+age*0.036)*(0.85+rng.f());
            self.dot(pos,radius,alpha*0.081,c,vel);
            let spread=0.028+age*0.176;
            for _ in 0..24{
                let p=pos+v(rng.s(),rng.s(),rng.s())*spread;
                let rad=0.0016+0.0081*rng.f().powi(3);
                self.dot(p,rad,alpha*(0.43+0.73*rng.f()),c*(0.68+0.86*rng.f()),vel);
            }
        }
    }
    // Bursts from the first line of contact. Foam in the air falls back
    // over the translating roller, constantly replenished from its surface.
    fn crash(&mut self){
        let t=self.cam.t;
        if t<3.32{return}
        for j in 0..33500{
            let mut rng=Rand(hash(j)^0x24b8312d);
            let x=-2.6+18.*rng.f();
            let q=impact_age(x,t);
            if q<0. || q>1.94 {continue}
            let delay=0.42*sq(rng.f());
            let age=q-delay;
            let life=1.02+0.92*rng.f();
            if age<0. || age>=life{continue}
            let jolt=0.8*fib(x*1.24,delay*3.9)+0.45*noise(x*6.1,delay*8.2);
            let launch=0.54+0.43*rng.f()+0.078*jolt;
            let dir=v(0.39+0.51*jolt+0.82*rng.s(),7.38*launch,1.48+1.78*rng.s()+0.42*jolt);
            let grav=4.56+0.41*rng.s();
            let pos=v(x,0.09,3.78+0.37*rng.s())+dir*age-v(0.,grav*age*age,0.);
            let vel=dir-v(0.,2.*grav*age,0.);
            let alpha=sm(0.,0.043,age)*(1.-sm(0.49*life,life,age))*(1.-0.72*sm(3.,8.,x));
            let c=lerp(v(0.275,0.407,0.454),v(2.33,1.95,1.41),
                sat(0.32+0.25*rng.s()+0.066*pos.y+0.09*dir.x));
            let cloud=0.03+0.088*rng.f()+age*0.032;
            self.dot(pos,cloud,alpha*(0.039+0.046*rng.f()),c,BLACK);
            let spread=0.039+age*0.172;
            for _ in 0..24{
                let p=pos+v(rng.s(),rng.s(),rng.s())*spread;
                self.dot(p,0.0018+0.013*rng.f().powi(3),alpha*(0.38+0.71*rng.f()),c*(0.73+0.66*rng.f()),vel);
            }
        }
        let rate=31200.;
        for j in ((t-0.91)*rate) as i32..(t*rate) as i32{
            let mut rng=Rand(hash(j as u32)^0xc59b3415);
            let x=-2.+15.23*rng.f(); let at=(j as f32+rng.f())/rate;
            let age=t-at;let roller=Roller::new(x,at);
            let life=0.14+0.77*rng.f();
            if roller.age<0.04 || age>=life{continue}
            let a=0.12+1.93*rng.f();
            let (base,rough)=roller.eval(a);
            let flow=0.58+0.92*rng.f()+0.22*rough;
            let dir=v(0.48+rng.s(),1.7*a.sin()-0.77*a.cos()+rng.s(),1.23+0.41*a.cos()+rng.s())*flow;
            let pos=base+dir*age-v(0.,4.15*age*age,0.);
            let alpha=sm(0.,0.04,age)*(1.-sm(life*0.32,life,age))*(1.-0.46*sm(5.,10.,x));
            let c=lerp(v(0.29,0.425,0.49),v(1.86,1.69,1.31),sat(0.21+0.12*pos.y+0.25*rng.s()+0.24*rough));
            self.dot(pos,0.036+0.067*rng.f(),alpha*0.092,c,BLACK);
            let spread=0.044+age*0.14;
            let vel=dir-v(0.,8.3*age,0.);
            for _ in 0..23{
                let p=pos+v(rng.s(),rng.s(),rng.s())*spread;
                self.dot(p,0.0018+0.012*rng.f().powi(3),alpha*(0.41+0.68*rng.f()),c*(0.74+0.56*rng.f()),vel);
            }
        }
    }
    fn draw(&mut self){self.wind();self.wisps();self.lip();self.threads();self.crash();self.wash()}
}


// A broken network of foam and caustics. Evaluate the gap between two
// nearest bubble fronts, then pull it through the eddies in material space.
fn cells(x:f32,y:f32)->f32{
    let i=x.floor() as i32;let j=y.floor() as i32;
    let mut nearest=9.;let mut next:f32=9.;
    for a in i-1..=i+1{
        for b in j-1..=j+1{
            let r=hash(grid(a,b));
            let dx=x-a as f32-(r&65535) as f32/65535.;
            let dy=y-b as f32-(r>>16) as f32/65535.;
            let d=dx*dx+dy*dy;
            if d<nearest {next=nearest;nearest=d}else{next=next.min(d)}
        }
    }
    next.sqrt()-nearest.sqrt()
}
fn bubbles(x:f32,y:f32,grain:f32,smudge:f32)->(f32,f32){
    let a=fib(1.78*x+4.9,1.71*y+5.18);
    let b=fib(-2.1*y+17.,2.16*x+1.48);
    let u=x+0.27*a+0.14*b+0.02*grain;
    let v=y+0.24*b-0.17*a+0.036*smudge;
    let d=cells(u*2.67,v*2.67);
    let f=fib(7.31*u-1.35*y,8.71*v+0.58*x);
    let rib=sm(0.147,0.024,d+0.034*grain-0.041*f);
    let rim=sm(0.346,0.132,d-0.052*f);
    (rib+0.46*rim,0.65*f+0.4*a+0.32*b)
}


// A shallow, two-scale optical glow, in scene-linear colour before exposure.
fn blur(c:&mut[V],temp:&mut[V],w:usize,h:usize,r:usize){
    let f=1./(r*2+1) as f32;
    for j in 0..h{
        let mut v=c[j*w]*(r+1) as f32;
        for x in 1..=r{v+=c[j*w+x.min(w-1)]}
        for i in 0..w{
            temp[j*w+i]=v*f;
            v+=c[j*w+(i+1+r).min(w-1)]-c[j*w+i.saturating_sub(r)];
        }
    }
    for i in 0..w{
        let mut v=temp[i]*(r+1) as f32;
        for j in 1..=r{v+=temp[j.min(h-1)*w+i]}
        for j in 0..h{
            c[j*w+i]=v*f;
            v+=temp[(j+r+1).min(h-1)*w+i]-temp[j.saturating_sub(r)*w+i];
        }
    }
}
fn optical_glow(cam:&Camera,c:&mut [V]){
    let w=(cam.w+3)/4;let h=(cam.h+3)/4;
    let mut b=vec![BLACK;w*h];let mut tmp=b.clone();
    for y in 0..cam.h{for x in 0..cam.w{
        let a=c[y*cam.w+x];
        let k=a.lum();
        b[y/4*w+x/4]+=a*(sm(0.47,1.47,k)*0.0625*(1.-0.78*sm(12.,29.,k)));
    }}
    let r=(w/171).max(1);
    for _ in 0..3{blur(&mut b,&mut tmp,w,h,r)}
    let near=b.clone();
    for _ in 0..3{blur(&mut b,&mut tmp,w,h,r*5)}
    for i in 0..b.len(){b[i]=b[i]*0.078+near[i]*0.081;}
    for y in 0..cam.h{for x in 0..cam.w{
        let u=(x as f32-1.5).max(0.)*0.25;let v=(y as f32-1.5).max(0.)*0.25;
        let i=u as usize;let j=v as usize;
        let k=(i+1).min(w-1);let l=(j+1).min(h-1);
        c[y*cam.w+x]+=lerp(lerp(b[j*w+i],b[j*w+k],u.fract()),lerp(b[l*w+i],b[l*w+k],u.fract()),v.fract());
    }}
}


impl Air<'_>{
    fn wash(&mut self){
        let t=self.cam.t;
        if t<3.44{return}
        let rate=19000.;
        for j in ((t-0.67)*rate) as i32..(t*rate) as i32{
            let mut rng=Rand(hash(j as u32)^0xab27481a);
            let x=-1.4+12.4*rng.f();
            let birth=(j as f32+rng.f())/rate;
            let a=t-birth;let l=0.24+0.43*rng.f();
            let base=Roller::new(x,birth);
            if base.age<0.04||a>l{continue}
            let q=0.53*noise(2.1*x,birth*3.31)+0.32*noise(4.5*x,birth*4.21);
            let speed=v(0.41+1.08*rng.s(),1.16+0.82*rng.s()+0.91*q,2.17+1.32*rng.s()+q);
            let pos=v(x,0.04+0.213*rng.f(),base.zc+base.rz+0.137*rng.s())+speed*a-v(0.,4.41*a*a,0.);
            if pos.y< -0.17{continue}
            let vel=speed-v(0.,8.82*a,0.);
            let c=lerp(v(0.19,0.31,0.34),v(1.39,1.35,1.17),sat(0.52+0.27*rng.s()+0.14*q+0.15*vel.x));
            let opacity=sm(0.,0.04,a)*sm(l,l*0.4,a);
            self.dot(pos,(0.087+0.037*rng.f()).min(0.115),opacity*0.078,c,BLACK);
            let d=0.05+0.19*a;
            for _ in 0..15{
                let p=pos+v(rng.s(),rng.s(),rng.s())*d;
                self.dot(p,0.0013+0.014*rng.f().powi(3),opacity*(0.52+0.32*rng.f()),c*(0.81+0.46*rng.f()),vel);
            }
        }
    }
}


// Long coherent filaments in the wind. A train from one small instability
// follows different ballistic paths as the ridge rises under it.
impl Air<'_>{
    fn wisps(&mut self){
        let t=self.cam.t;
        let rate=244.;
        for j in ((t-1.38)*rate).floor() as i32..(t*rate).ceil() as i32{
            let mut rng=Rand(hash(j as u32)^0x439e291f);
            let birth=(j as f32+rng.f())/rate;
            let x=16.4*rng.f()-0.4;
            let q=phase(x,birth);
            if q>3.81{continue}
            let strength=sm(16.,10.,x)*(1.-sm(3.26,3.81,q));
            let shear=0.12+0.08*rng.f();
            let lift=(0.85+0.32*rng.f()+0.151*noise(2.73*x,1.21*birth))*(0.97+0.31*sm(-0.6,1.23,q));
            let loft=v(-2.52+0.61*rng.s(),3.16*lift,-4.12+0.93*rng.s());
            let end=0.67+0.39*rng.f();
            let col=lerp(v(0.97,1.24,1.51),v(2.56,1.86,1.1),sat(0.63+0.18*rng.s()));
            let scale=0.71+0.42*rng.f();
            let sp=0.81*rng.s();
            for k in 0..42{
                let b=k as f32/41.;
                let emit=birth+b*shear;
                let a=t-emit;
                if a<0. || a>end{continue}
                let sec=Section::new(x+b*0.09,emit);
                let u=4.98+0.29*sm(1.3,3.17,sec.phase);
                let p=sec.displace(sec.eval(u as usize,u.fract()),u,8.6+u*0.91);
                let eddy=0.11*a*noise(x*2.1,emit*2.14+a*2.9);
                let pos=p+loft*a+v(eddy-0.25*a*a,sp*0.31*a*b-1.96*a*a+eddy,-0.71*a*a);
                let w=(0.034+0.119*a)*scale;
                let fade=strength*sm(0.,0.089,a)*sm(end,end*0.37,a)*sm(0.,0.21,b)*sm(1.,0.76,b);
                self.dot(pos,w*1.67,fade*0.024,col,BLACK);
                self.dot(pos,w*0.64,fade*0.057,col,loft);
            }
        }
    }
}

pub fn render(width:usize,height:usize,t:f64,final_pass:bool,rgb:&mut[u8]){
    // Both passes use identical illumination and dynamics. Mesh density follows width.
    let _ = final_pass;
    let cam=Camera::new(width,height,t as f32);
    let mut g=vec![G::default();width*height];
    water(&cam,&mut g);
    breakers(&cam,&mut g);
    let mut col=shade(&cam,&g);
    Air{cam:&cam,g:&g,col:&mut col}.draw();
    optical_glow(&cam,&mut col);
    develop(&cam,&col,rgb);
}

// Retain fine threads of liquid on the leading edge before they fragment.
// Motion starts on the actual folded surface with its material coordinate.
impl Air<'_>{
    fn threads(&mut self) {
        let t=self.cam.t;
        if t<0.9{return}
        let rate=33500.;
        for i in ((t-0.264)*rate) as i32..(t*rate) as i32 {
            let mut rng=Rand(hash(i as u32)^0xf6ae08bd);
            let x=12.7*rng.f()-0.7;
            let a=t-(i as f32+rng.f())/rate;
            let phase=phase(x,t);
            if phase<1.01 || phase>3.84{continue}
            let life=0.133+0.13*rng.f();
            if a>life{continue}
            let sec=Section::new(x,t);
            let u=3.2+0.29*rng.s();
            let k=u as usize;
            let mut last=sec.p[0];
            let mut l=0.;
            for panel in 0..=k{
                let stop=if panel==k {u.fract()} else {1.};
                for step in 1..=4{
                    let point=sec.eval(panel,stop*step as f32*0.25);
                    l+=(point-last).len();
                    last=point;
                }
            }
            let base=sec.displace(last,u,l);
            let intensity=sm(-0.92,0.41,noise(x*4.19,t*1.6)+0.28*noise(x*13.6,t*2.41));
            let vel=v(0.16+0.38*rng.s(),-0.44+0.28*rng.s(),0.49+0.39*rng.s());
            let p=base+vel*a-v(0.,2.51*a*a,0.);
            let fade=sm(0.,0.03,a)*sm(life,0.28*life,a)*sm(1.01,1.95,phase)*intensity;
            let c=lerp(v(0.163,0.314,0.326),v(1.45,1.33,1.029),sat(0.48+0.24*rng.s()+0.32*vel.x));
            let velocity=vel-v(0.,4.3*sm(2.01,3.77,phase),0.);
            self.dot(p,0.022+0.027*rng.f(),fade*0.145,c,velocity);
            for _ in 0..9 {
                let r=p+v(rng.s(),rng.s(),rng.s())*(0.015+0.158*a);
                self.dot(r,0.0016+0.0098*sq(rng.f()),fade*0.94,c*(0.78+0.54*rng.f()),velocity);
            }
        }
    }
}
