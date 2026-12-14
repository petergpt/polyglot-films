// Pelican Express • 6 s • Rust software cinema
// All distances are in metres. +x = travel, +y = up, +z = drive side.
use std::ops::{Add,Sub,Mul,Div,Neg};
use std::f32::consts::{PI,TAU};

#[derive(Clone,Copy,Default,Debug)]
struct V { x:f32, y:f32, z:f32 }
const fn v(x:f32,y:f32,z:f32)->V { V{x,y,z} }
const X:V=v(1.,0.,0.);
const Y:V=v(0.,1.,0.);
const Z:V=v(0.,0.,1.);
const O:V=v(0.,0.,0.);
const W:V=v(1.,1.,1.);
impl Add for V { type Output=Self; #[inline] fn add(self,b:Self)->Self {v(self.x+b.x,self.y+b.y,self.z+b.z)} }
impl Sub for V { type Output=Self; #[inline] fn sub(self,b:Self)->Self {v(self.x-b.x,self.y-b.y,self.z-b.z)} }
impl Neg for V { type Output=Self; #[inline] fn neg(self)->Self {O-self} }
impl Mul<f32> for V { type Output=Self; #[inline] fn mul(self,k:f32)->Self {v(self.x*k,self.y*k,self.z*k)} }
impl Mul<V> for V { type Output=Self; #[inline] fn mul(self,b:Self)->Self {v(self.x*b.x,self.y*b.y,self.z*b.z)} }
impl Div<f32> for V { type Output=Self; #[inline] fn div(self,k:f32)->Self {self*(1./k)} }
impl V {
    #[inline] fn dot(self,b:V)->f32 { self.x*b.x+self.y*b.y+self.z*b.z }
    #[inline] fn cross(self,b:V)->V { v(self.y*b.z-self.z*b.y,self.z*b.x-self.x*b.z,self.x*b.y-self.y*b.x) }
    #[inline] fn len(self)->f32 { self.dot(self).sqrt() }
    #[inline] fn n(self)->V { self/(self.dot(self)+1.0e-18).sqrt() }
    #[inline] fn lum(self)->f32 { self.dot(v(0.25,0.6,0.15)) }
    #[inline] fn rz(self,a:f32)->V {let(s,c)=a.sin_cos(); v(c*self.x-s*self.y,s*self.x+c*self.y,self.z)}
    #[inline] fn ry(self,a:f32)->V {let(s,c)=a.sin_cos(); v(c*self.x+s*self.z,self.y,-s*self.x+c*self.z)}
}
#[inline] fn rgb(x:u32)->V {v((x>>16) as f32,((x>>8)&255)as f32,(x&255) as f32)/255.}
#[inline] fn sat(t:f32)->f32{ t.clamp(0.,1.) }
#[inline] fn sq(t:f32)->f32{t*t}
#[inline] fn sm(t:f32)->f32{t*t*(3.-2.*t)}
#[inline] fn soft(a:f32,b:f32,t:f32)->f32{ sm(sat((t-a)/(b-a))) }
#[inline] fn mix(a:V,b:V,t:f32)->V { a+(b-a)*t }
#[inline] fn lerp(a:f32,b:f32,t:f32)->f32 { a+(b-a)*t }
#[inline] fn fract(x:f32)->f32 {x-x.floor()}
#[inline] fn pulse(a:f32,b:f32,c:f32,d:f32,t:f32)->f32 {soft(a,b,t)*soft(d,c,t)}
#[inline] fn hsh(mut n:u32)->f32{
    n^=n>>16; n=n.wrapping_mul(0x7feb352d);
    n^=n>>15; n=n.wrapping_mul(0x846ca68b);
    ((n^(n>>16))>>8) as f32*(1./16777216.)
}
fn r(i:usize)->f32 {hsh(i as u32+4057)}
#[inline] fn noise(x:f32,y:f32)->f32 {
    let i=(x.floor() as i32 as u32).wrapping_mul(71123).wrapping_add(y.floor() as i32 as u32);
    let u=sm(fract(x)); let w=sm(fract(y));
    lerp(lerp(hsh(i),hsh(i.wrapping_add(71123)),u),lerp(hsh(i.wrapping_add(1)),hsh(i.wrapping_add(71124)),u),w)
}
fn bez(a:V,b:V,c:V,d:V,t:f32)->V {
    let q=1.-t; a*(q*q*q)+ b*(3.*q*q*t) + c*(3.*q*t*t) + d*(t*t*t)
}
fn ease(a:f32,b:f32,t:f32)->f32 {let x=sat((t-a)/(b-a));x*x*x*(x*(x*6.-15.)+10.)}
fn orth(d:V)->V { if d.z.abs()<0.82 {d.cross(Z).n()} else {d.cross(Y).n()} }

const DIFF:u8=0;
const ENAMEL:u8=1;
const CHROME:u8=2;
const DOWN:u8=3;
const QUILL:u8=4;
const SKIN:u8=5;
const EYE:u8=6;
const LAMP:u8=7;
const SILK:u8=8;
const RUBBER:u8=9;
const COAST:u8=10;
const ROCK:u8=11;
const FOAM:u8=12;
const BILL:u8=13;
const BRASS:u8=14;
const LEATHER:u8=15;
const POUCH:u8=16;
const WIRE:u8=17;

#[derive(Clone,Copy,Default)]
struct Vert{p:V,n:V,c:V,u:f32,w:f32}
fn vx(p:V,n:V,c:V,u:f32,w:f32)->Vert {Vert{p,n,c,u,w}}
#[derive(Clone,Copy,Default)]
struct Tri {a:u32,b:u32,c:u32,m:u8}
#[derive(Clone,Copy)]
struct Spark { p:V, speed:V, size:f32, g:f32, kind:u8 }

struct Model { vs:Vec<Vert>, fs:Vec<Tri>, particles:Vec<Spark> }
impl Model {
    fn new()->Self {
        Self{vs:Vec::with_capacity(225000),fs:vec![Tri::default()], particles:Vec::new()}
    }
    fn tri(&mut self,a:u32,b:u32,c:u32,m:u8){self.fs.push(Tri{a,b,c,m});}
    fn grid(&mut self,s:usize,k:usize,m:u8,mut f:impl FnMut(f32,f32)->Vert){
        let base=self.vs.len() as u32;
        for i in 0..=s {
            let a=i as f32 /s as f32;
            for j in 0..=k {
                let b=j as f32 /k as f32;
                self.vs.push(f(a,b));
                if i!=0 && j!=0{
                    let q=base+(i*(k+1)+j) as u32; let p=q-k as u32-1;
                    self.tri(p-1,p,q,m); self.tri(q,q-1,p-1,m);
                }
            }
        }
    }
    fn surface(&mut self,s:usize,k:usize,m:u8,f:impl Fn(f32,f32)->(V,V)){
        let beg=self.vs.len();
        self.grid(s,k,m,|a,b|{
            let (p,c)=f(a,b); vx(p,O,c,a,b)
        });
        let end=self.vs.len();
        for i in beg..end {
            let row=(i-beg)/(k+1); let col=(i-beg)%(k+1);
            let du=self.vs[if row<s{i+k+1}else{i}].p-self.vs[if row>0{i-k-1}else{i}].p;
            let dv=self.vs[if col<k{i+1}else{i}].p-self.vs[if col>0{i-1}else{i}].p;
            self.vs[i].n=du.cross(dv).n();
        }
    }
    fn egg(&mut self,p:V,a:V,b:V,d:V,c:V,m:u8,n:usize){
        let (x,y,z)=(a/a.dot(a),b/b.dot(b),d/d.dot(d));
        self.grid(n,2*n,m,|u,w|{
            let (st,ct)=(u*PI).sin_cos(); let (sp,cp)=(w*TAU).sin_cos();
            let (aa,bb,dd)=(st*cp,ct,st*sp);
            vx(p+a*aa+b*bb+d*dd,(x*aa+y*bb+z*dd).n(),c,u,w)
        });
    }
    fn oval(&mut self,p:V,rad:V,c:V,m:u8,n:usize){
        self.egg(p,X*rad.x,Y*rad.y,Z*rad.z,c,m,n)
    }
    fn ball(&mut self,p:V,s:f32,c:V,m:u8,n:usize){ self.oval(p,W*s,c,m,n) }
    fn frustum(&mut self,p:V,q:V,b:f32,e:f32,c:V,m:u8,n:usize){
        let d=(q-p).n();let u=orth(d);let z=d.cross(u);let l=(q-p).len();
        self.grid(1,n,m,|a,w|{
            let (sn,co)=(TAU*w).sin_cos(); let side=u*sn+z*co;
            vx(mix(p,q,a)+side*lerp(b,e,a),(side*l+d*(b-e)).n(),c,a,w)
        });
    }
    fn rod(&mut self,p:V,q:V,s:f32,c:V,m:u8,n:usize){self.frustum(p,q,s,s,c,m,n)}
    fn cap(&mut self,p:V,q:V,s:f32,c:V,m:u8,n:usize){
        self.rod(p,q,s,c,m,n); self.ball(p,s,c,m,n/2);self.ball(q,s,c,m,n/2)
    }
    fn path(&mut self,f:impl Fn(f32)->(V,f32,V),m:u8,s:usize,k:usize){
        let mut old=O; let mut here=O; let mut ax=O; let mut ay=O; let mut rad=0.; let mut col=W;
        self.grid(s,k,m, |a,b|{
            if b==0. {
                (here,rad,col)=f(a);
                let d=(f(a+0.0005).0-f(a-0.0005).0).n();
                ay=if a==0.{orth(d)}else{d.cross(old).n()};
                ax=ay.cross(d).n();old=ax;
            }
            let (sn,co)=(b*TAU).sin_cos(); let nn=ax*co+ay*sn;
            vx(here+nn*rad,nn,col,a,b)
        });
    }
    fn spline(&mut self,p:V,q:V,l:V,e:V,a:f32,b:f32,c:V,m:u8,s:usize,k:usize) {
        self.path(|t|(bez(p,q,l,e,t),lerp(a,b,t),c),m,s,k);
    }
    fn wheel(&mut self,p:V,r:f32,r1:f32,r2:f32,z:f32,a:f32,b:f32,c:V,m:u8,n:usize,k:usize){
        self.grid(n,k,m,|u,w|{
            let d=X.rz(lerp(a,b,u));let (sn,co)=(w*TAU).sin_cos();
            vx(p+d*(r+r1*co)+Z*(z+r2*sn),(d*(co*r2)+Z*(sn*r1)).n(),c,u,w)
        });
    }
    fn ring(&mut self,p:V,r:f32,s:f32,z:f32,c:V,m:u8,n:usize,k:usize){self.wheel(p,r,s,s,z,0.,TAU,c,m,n,k)}
    fn brick(&mut self,o:V,a:V,b:V,d:V,c:V,m:u8){
        for (x,y,z) in [(a,b,d),(b,d,a),(d,a,b)] {
            for sign in [-1.,1.]{
                self.grid(1,1,m,|u,w|vx(o+z*sign+x*(2.*u-1.)+y*(2.*w-1.),z.n()*sign,c,u,w))
            }
        }
    }
}

struct Take {
    t:f32,w:usize,h:usize,f:f32,pos:V,dir:V,right:V,up:V,
    travel:f32, cr:f32, pitch:f32,
    gust:f32,open:f32,pride:f32,sun:V,
}
const RW:f32=0.437;
const BACK:V=v(-0.875,RW,0.);
const FRONT:V=v(0.882,RW,0.);
const CRANK:V=v(-0.025,0.46,0.);
const SEAT:V=v(-0.28,1.114,0.);
const RC:f32=0.197;
const GEAR:f32=40./24.;
const REAR:f32=0.080;
impl Take {
    fn new(w:usize,h:usize,t:f32)->Self{
        let sweep=sm(sat((t+0.1)/6.35));
        let open=pulse(3.04,3.61,4.08,4.91,t);
        let gust=pulse(2.90,3.19,3.71,4.96,t);
        let pride=pulse(4.47,5.27,5.68,6.54,t);
        let wide=pulse(2.41,3.59,4.14,5.23,t);
        let yaw=0.461-0.422*sweep;
        let phase=t*TAU*0.927+0.044*(t*TAU*1.854).sin()-0.51*soft(2.91,3.84,t)+0.28*soft(4.27,5.6,t);
        let travel=phase*RW*GEAR;
        let cr=0.53-phase;
        let dist=5.22+0.89*wide+0.34*sweep;
        let yo=1.174+0.256*wide+0.022*sweep+0.03*pride+0.012*(t*2.6).sin();
        let target=v(0.115+0.07*sweep-0.266*wide,yo,0.);
        let delta=v(dist*yaw.sin(),0.091-0.15*wide+0.038*(1.5*t).sin(),dist*yaw.cos());
        let dir=-delta.n();let right=dir.cross(Y).n();let up=right.cross(dir);
        let field=2.742+0.528*wide+0.051*pride+0.017*(t*1.53).cos()-0.062*sweep;
        let f=h as f32*delta.len()/field;
        Self{w,h,t,f,pos:target+delta,dir,right,up,travel,cr,pitch:yaw,
             gust,open,pride,sun:v(0.291,0.149,-1.).n()}
    }
    #[inline] fn project(&self,p:V)->V{
        let s=p-self.pos; let z=1./s.dot(self.dir);
        v(self.w as f32*0.5+s.dot(self.right)*z*self.f,self.h as f32*0.5-s.dot(self.up)*z*self.f,z)
    }
    fn pedal(&self,side:f32)->V { CRANK+X.rz(self.cr)*(RC*side)+Z*(0.183*side) }
}


fn bike(scene:&mut Model,cam:&Take) {
    let s=scene; let red=rgb(0xe81422);let dark=rgb(0x940f16);
    let trim=rgb(0xffbf55);let gold=rgb(0xecac4f);let leather=rgb(0xa44c2a);
    let iron=rgb(0x36373d);let metal=rgb(0xe8ebec);let rubber=rgb(0x22242a);
    let cream=rgb(0xffefc8); let rot= -cam.travel/RW;
    for (idx,p) in [BACK,FRONT].iter().copied().enumerate(){
        let offset=rot+idx as f32*1.35;
        // Pneumatic carcass and ivory sidewall. Squash the contact patch.
        let begin=s.vs.len();
        s.wheel(p,0.398,0.043,0.036,0.,0.,TAU,rubber,RUBBER,168,24);
        for side in [-1.,1.] {
            s.wheel(p,0.396,0.0138,0.0027,0.0348*side,0.,TAU,cream,DIFF,156,10);
            s.ring(p,0.414,0.0017,0.033*side,rgb(0x4c4944),RUBBER,144,6);
            s.ring(p,0.424,0.0021,0.0288*side,rubber,RUBBER,144,6);
            s.ring(p,0.377,0.0035,0.030*side,dark,ENAMEL,148,6);
            s.ring(p,0.371,0.004,0.026*side,trim,BRASS,148,7);
            s.ring(p,0.358,0.004,0.019*side,metal,CHROME,148,7);
        }
        for k in &mut s.vs[begin..]{
            k.p.z*=1.+0.15*soft(0.075,0.,k.p.y);
            k.p.y=k.p.y.max(0.0002);
        }
        s.wheel(p,0.365,0.012,0.027,0.,0.,TAU,metal,CHROME,148,12);
        s.rod(p-Z*0.072,p+Z*0.072,0.031,metal,CHROME,24);
        for side in [-1.,1.] {
            s.ring(p,0.041,0.007,0.046*side,metal,CHROME,32,8);
            s.rod(p+Z*(0.038*side),p+Z*(0.049*side),0.041,red,ENAMEL,24);
            s.rod(p+Z*(0.049*side),p+Z*(0.093*side),0.016,iron,CHROME,10);
            s.oval(p+Z*(0.086*side),v(0.024,0.024,0.011),metal,CHROME,6);
            for i in 0..14 {
                let a=(i as f32+if side<0.{0.5}else{0.})*TAU/14.+offset;
                let b=a+if i%2==0{0.747}else{-0.747};
                let u=X.rz(a);let q=p+X.rz(b)*0.039+Z*(0.046*side);
                let e=p+u*0.357+Z*(0.008*side);
                let rad=if cam.w<1100{0.0022}else{0.00147};
                s.rod(q,e,rad,rgb(0xd2d7e1),WIRE,5);
                s.rod(e-u*0.015,e,0.0038,gold,WIRE,6);
                if i==3 || i==4 {
                    s.cap(mix(q,e,0.68),mix(q,e,0.758),0.008,trim,WIRE,6);
                }
            }
        }
        let valve=X.rz(offset+0.108);
        s.cap(p+valve*0.315,p+valve*0.358,0.0045,iron,CHROME,6);
        s.ball(p+valve*0.322,0.006,red,ENAMEL,4);
        // Raised pressed-steel fenders with rolled gold edges
        let first=if idx==0{0.44}else{0.774};
        let last=if idx==0{3.29}else{3.027};
        s.wheel(p,0.469,0.017,0.049,0.,first,last,red,ENAMEL,88,16);
        for side in [-1.,1.]{
            s.wheel(p,0.465,0.0034,0.0034,0.047*side,first,last,trim,BRASS,88,5);
            let a=p+Z*(0.065*side);
            for t in [last-0.072,last-0.534]{
                let b=p+X.rz(t)*0.467+Z*(0.049*side);
                s.rod(a,b,0.004,metal,CHROME,6);s.ball(b,0.007,metal,CHROME,4);
            }
        }
        for a in [first,last]{s.egg(p+X.rz(a)*0.469,X.rz(a)*0.016,Y.rz(a)*0.018,Z*0.049,red,ENAMEL,6)}
        if idx==0 {
            let q=p+X.rz(2.92)*0.486;
            s.oval(q,v(0.025,0.033,0.036),metal,CHROME,8);
            s.oval(q-X*0.012,v(0.029,0.024,0.026),rgb(0xff1922),ENAMEL,8)
        }
    }
    let head=v(0.658,0.799,0.);let top=v(0.595,1.005,0.);
    let saddle=SEAT; let seat=mix(CRANK,saddle,0.822);
    s.rod(CRANK,saddle,0.024,metal,CHROME,20);
    s.rod(CRANK,seat,0.038,red,ENAMEL,24);
    s.rod(seat,top,0.031,red,ENAMEL,24);
    s.rod(CRANK,head,0.042,red,ENAMEL,24);
    s.rod(head,top,0.049,red,ENAMEL,24);
    s.rod(head,mix(head,top,1.61),0.022,metal,CHROME,16);
    for (a,b,thick) in [(head,top,0.05),(seat,CRANK,0.039),(top,seat,0.032),(head,CRANK,0.043)]{
        let u=(b-a).n();
        for t in [0.052,0.069]{
            s.rod(a+u*t,a+u*(t+0.006),thick,trim,BRASS,20)
        }
        if thick<0.049 {s.rod(a+u*0.007,a+u*0.025,thick+0.004,dark,ENAMEL,20)}
    }
    for &pt in &[top,head,seat]{s.oval(pt,v(0.053,0.039,0.05),red,ENAMEL,8)}
    s.rod(top,top+(top-head)*0.18,0.043,metal,CHROME,20);
    s.rod(head,head-(top-head)*0.139,0.044,metal,CHROME,20);
    for side in [-1.,1.] {
        let q=BACK+Z*(0.063*side);
        s.rod(q,seat+Z*(0.019*side),0.016,red,ENAMEL,12);
        s.rod(q,CRANK+Z*(0.037*side),0.02,red,ENAMEL,12);
        s.oval(q,v(0.047,0.039,0.015),red,ENAMEL,8);
        let a=FRONT+Z*(0.065*side);
        let b=head+Z*(0.043*side);
        s.spline(b,b+v(0.037,-0.132,0.034*side),a-X*0.125,a,0.029,0.016,red,ENAMEL,16,16);
        s.oval(a,v(0.028,0.034,0.013),red,ENAMEL,8);
        s.rod(b+v(0.019,-0.058,0.012*side),b+v(0.022,-0.067,0.013*side),0.029,trim,BRASS,16);
        let decoration=Z*side*0.0418;
        s.rod(mix(head,CRANK,0.203)+decoration,mix(head,CRANK,0.578)+decoration,0.0022,trim,BRASS,6);
        for i in 0..3{
            let mid=mix(head,CRANK,0.601+i as f32*0.036);
            s.rod(mid-X*0.009+decoration,mid+X*0.009+decoration,0.0048,trim,BRASS,6)
        }
        // Paired saddle springs, stitched hide
        let b=saddle+v(-0.082,-0.115,0.074*side);
        s.rod(b,mix(CRANK,saddle,0.866),0.009,metal,CHROME,8);
        s.path(|t| (b+Y*(0.086*t)+(X*(t*20.).cos()+Z*(t*20.).sin())*0.021,0.004,metal),CHROME,36,6);
    }
    s.oval(saddle,v(0.167,0.045,0.137),leather,LEATHER,16);
    s.oval(saddle+v(0.10,-0.009,0.),v(0.139,0.031,0.075),leather,LEATHER,12);
    s.oval(saddle-Y*0.015,v(0.163,0.024,0.14),gold,BRASS,12);
    let stem=mix(head,top,1.59);let bar=stem+v(0.104,0.018,0.);
    s.cap(stem,bar,0.027,metal,CHROME,14);
    s.cap(bar-Z*0.17,bar+Z*0.17,0.017,metal,CHROME,16);
    for side in [-1.,1.]{
        let a=bar+Z*(0.146*side);let b=bar+v(-0.064,0.082,0.278*side);
        s.spline(a,a+v(0.028,0.014,0.129*side),b+X*0.063,b,0.017,0.017,metal,CHROME,16,14);
        let vec=v(-0.147,0.018,0.012*side);
        s.cap(b,b+vec,0.026,leather,LEATHER,16);
        for i in 0..11{
            let d=b+vec*(i as f32*0.1);
            s.rod(d,d+vec*0.028,0.027,if i%10==0 {gold}else{rgb(0x76301e)},if i%10==0{BRASS}else{LEATHER},16);
        }
        s.ball(b+vec*1.094,0.018,metal,CHROME,8);
        s.cap(b-Y*0.028,b+vec*0.74-Y*0.057,0.007,metal,CHROME,8);
        s.spline(b-Y*0.028,b+v(0.578,-0.068,0.059*side),top+v(0.176,-0.128,0.20*side),head+Z*(0.051*side),0.004,0.004,iron,RUBBER,30,6);
    }
    let bell=bar+Z*0.151+Y*0.045;
    s.oval(bell,v(0.043,0.044,0.043),gold,BRASS,14);
    s.oval(bell-Y*0.012,v(0.048,0.009,0.048),iron,CHROME,10);
    s.ball(bell+Y*0.042,0.008,metal,CHROME,6);
    let lamp=top+v(0.155,0.01,0.);
    s.rod(top,lamp,0.018,metal,CHROME,10);
    s.oval(lamp,v(0.103,0.077,0.075),red,ENAMEL,14);
    s.rod(lamp+X*0.025,lamp+X*0.051,0.076,metal,CHROME,28);
    s.oval(lamp+X*0.053,v(0.025,0.069,0.069),rgb(0xffebbf),LAMP,14);
    // Cranks run on one true spindle. Chain pins follow the same pitch velocity
    // on both tangent runs and both sprocket arcs.
    s.rod(CRANK-Z*0.115,CRANK+Z*0.115,0.047,metal,CHROME,24);
    let c0=BACK+Z*0.089;
    let c1=CRANK+Z*0.089;
    for (pt,rad,count,rotor) in [(c0,REAR,24,rot),(c1,REAR*GEAR,40,cam.cr)]{
        s.ring(pt,rad-0.009,0.011,0.,iron,CHROME,80,8);
        s.ring(pt,rad-0.018,0.005,0.004,gold,BRASS,80,8);
        s.ring(pt,0.032,0.006,0.004,metal,CHROME,40,8);
        for i in 0..count {
            let u=X.rz(rotor+i as f32*TAU/count as f32);
            s.rod(pt+u*(rad-0.012),pt+u*(rad+0.004),0.004,metal,CHROME,5)
        }
        for i in 0..5 {
            let u=X.rz(rotor+i as f32*TAU/5.);
            s.rod(pt+u*0.02,pt+u*(rad-0.015),0.011,metal,CHROME,9);
            s.ball(pt+u*(rad-0.026)+Z*0.01,0.006,gold,BRASS,5)
        }
    }
    let big=REAR*GEAR;let length=(c1-c0).len();let el=((big-REAR)/length).asin();
    let up=(c1-c0).n().rz(PI*0.5+el);let dn=(c1-c0).n().rz(-PI*0.5-el);
    let run=length*el.cos();let over=(PI+el*2.)*big;
    let total=run*2.+over+(PI-el*2.)*REAR;
    let chain=|t:f32|{
        let mut x=t.rem_euclid(total);
        if x<run {return mix(c0+up*REAR,c1+up*big,x/run)}
        x-=run;
        if x<over{return c1+up.rz(-x/big)*big}
        x-=over;
        if x<run{return mix(c1+dn*big,c0+dn*REAR,x/run)}
        c0+dn.rz(-(x-run)/REAR)*REAR
    };
    let links=(total/(TAU*REAR/24.)*0.5).round() as usize*2;
    let step=total/links as f32;
    for i in 0..links{
        let a=i as f32*step-cam.cr*big;
        let p=chain(a);let q=chain(a+step);
        let c=if i%8<2 {gold} else if i%2==0{metal}else{iron};
        s.rod(p,q,0.0057,c,if i%8<2{BRASS}else{CHROME},6);
        s.ball(q+Z*0.003,0.0059,iron,CHROME,3);
        s.ball(q+Z*0.008,0.003,gold,BRASS,3);
    }
    for side in [-1.,1.] {
        let a=CRANK+Z*(0.117*side);let pedal=cam.pedal(side);
        let b=pedal-Z*(0.066*side);
        s.cap(a,b,0.019,metal,CHROME,12);
        s.cap(pedal-Z*(0.077*side),pedal+Z*(0.082*side),0.013,iron,CHROME,10);
        let u=X.rz(-0.044+side*0.168*(cam.cr+0.93).sin());let y=u.rz(PI*0.5);
        s.brick(pedal,u*0.061,y*0.012,Z*0.074,iron,RUBBER);
        s.brick(pedal+Z*(0.074*side),u*0.061,y*0.011,Z*0.004,gold,BRASS);
        for sign in [-1.,1.] {
            s.cap(pedal+u*(0.053*sign)-Z*0.078,pedal+u*(0.053*sign)+Z*0.078,0.011,iron,RUBBER,6)
        }
    }
}


const WHITE:V=v(1.,0.986,0.925);
const PEARL:V=v(0.887,0.916,0.907);
const INK:V=v(0.088,0.109,0.166);
fn plume(s:&mut Model, spine:impl Fn(f32)->V, across:V, width:f32, camber:f32, base:V, tip:V, id:usize, fine:bool) {
    // A swept, cambered vane built on a bendable rachis.
    let along=spine(1.)-spine(0.);
    let normal=along.cross(across).n()*camber;
    let cross=(across-along*(across.dot(along)/along.dot(along))).n();
    let seed=r(id);
    s.grid(if fine{17}else{8},if fine{10}else{6},QUILL,|u,w|{
        let v0=w*2.-1.;
        let d=(spine(u+0.001)-spine(u-0.001)).n();
        let g=(0.225+0.775*sq((1.-u)*0.95).sqrt().sqrt())*
            (0.15+0.85*(PI*u.powf(1.31)).sin().max(0.).powf(0.435))*(1.-0.81*soft(0.89,1.,u));
        let wd=g*width;let h=(1.-v0*v0)*wd;
        let pt=spine(u)+cross*(v0*wd)+normal*h+d*(v0*0.2*wd);
        let n=(d.cross(cross).n()+cross*(v0*2.*camber)-d*(0.02*g)).n();
        let c=mix(base,tip,soft(0.035,0.92,u))*(0.93+0.069*seed+0.038*v0 + 0.04*(1.-v0*v0));
        vx(pt,n,c,u,w)
    });
    if fine {
        let rachis=mix(base,tip,0.46)*1.17;
        s.path(|u|{let g=0.225+0.775*sat(1.-u).sqrt();
            (spine(u)+normal*(g*width*0.97),0.0027*(1.-u)+0.00055,rachis)
        },QUILL,14,4)
    }
}
fn feet(s:&mut Model,c:&Take,body:V){
    for side in [-1.,1.] {
        let phase=c.cr+if side<0.{PI}else{0.};
        let q=c.pedal(side);
        let a=-0.044+0.168*(phase+0.93).sin();
        let forward=X.rz(a);let up=Y.rz(a);let out=Z*side;
        let burnt=rgb(0xb54217);let gold=rgb(0xff9823);let leg=rgb(0xec6a19);
        let heel=q-forward*0.107+up*0.068+out*0.008;
        let hip=body+v(0.075,-0.179,0.175*side);
        let flex=sat((heel.y-0.28)/0.45);
        // Pick a backward hock angle, then solve both fixed-length bones in
        // the leg plane. The feet stay on the cranks throughout the recoil.
        let angle=0.135+0.524*flex;
        let hock=heel+v(-0.385*angle.sin(),0.385*angle.cos(),0.022*side);
        let d=(hock-hip).len();let direction=(hock-hip)/d;
        let length=(sq(0.313)+d*d-sq(0.362))/(2.*d);
        let knee=hip+direction*length+Z.cross(direction).n()*(sq(0.313)-sq(length)).max(0.).sqrt();
        s.cap(hip,knee,0.075,leg,SKIN,16);
        let spine=|a:f32|{
            if a<0.379{return mix(knee,hock,a*2.)}
            if a>0.621{return mix(hock,heel,2.*a-1.)}
            let u=(a-0.379)/0.242;
            mix(mix(mix(knee,hock,0.758),hock,u),mix(hock,mix(hock,heel,0.242),u),u)
        };
        // A continuous, scaled skin turns the corner of the hock.
        s.surface(102,24,SKIN,|u,w|{
            let (sn,co)=(w*TAU).sin_cos();
            let axis=(spine(u+0.0006)-spine(u-0.0006)).n();
            let d=axis.cross(Z).n();
            let n=d*sn+d.cross(axis)*co;
            let z=sat((u-0.51)/0.49);
            let scales=(z*PI*26.+0.49*sn).sin()*soft(0.023,0.18,z);
            let rad=0.069-0.021*soft(0.16,0.47,u)+0.009*pulse(0.361,0.497,0.515,0.611,u)
                   -0.009*soft(0.576,0.867,u)+0.006*soft(0.877,1.,u)+0.0014*scales;
            let hue=mix(leg,gold,0.108+0.127*co*side+0.277*soft(0.241,0.964,u)+0.067*scales);
            (spine(u)+n*rad,hue*(0.893+0.115*soft(0.235,0.5,u)))
        });
        let u=(knee-hip).n();
        s.egg(mix(hip,knee,0.46),u*((knee-hip).len()*0.71+0.084),u.cross(Z).n()*0.132,Z*0.114,WHITE,DOWN,16);
        for i in 0..8{
            let a=i as f32*TAU/8.;
            let n=u.cross(Z).n()*a.sin()+Z*a.cos();
            let st=mix(hip,knee,0.47)+n*0.111;
            plume(s,|f|st+u*(f*(0.137+0.046*r(i)))+n*(0.017*f-0.04*f*f),n.cross(u),0.047,0.22,PEARL,WHITE,i,false)
        }
        // Four articulating digits and three membranes per foot.
        s.egg(q-forward*0.016+up*0.056,forward*0.128,up*0.041,Z*0.073,gold,SKIN,12);
        s.ball(heel,0.046,leg,SKIN,10);
        let toe=|i:usize,f:f32|{
            let l=[0.143,0.211,0.242,0.169][i];
            let z=[-0.113,-0.05,0.046,0.132][i];
            q+forward*lerp(-0.086,l,f)+out*(z*(0.17+0.83*f))+up*(0.035+0.008*(PI*f).sin()+0.006*f-0.018*f*f*f-0.139*f*z*side)
        };
        for j in 0..3 {
            s.surface(14,12,SKIN,|f,w|{
                let d=f*(1.-0.193*(PI*w).sin());
                let mut p=mix(toe(j,d),toe(j+1,d),w);
                p=p+up*(0.018*(1.-f)-0.004*f*(PI*w).sin());
                (p,mix(leg,rgb(0xffbb36),0.48*f+0.428*(PI*w).sin()))
            });
        }
        for j in 0..4 {
            s.path(|f|(toe(j,f),lerp(0.024,0.011,f),mix(leg,gold,f)),SKIN,12,10);
            s.ball(toe(j,1.),0.011,gold,SKIN,6);
            let b=toe(j,0.98);
            s.spline(b,b+forward*0.017,b+forward*0.018-up*0.008,b+forward*0.027-up*0.012,0.007,0.0008,burnt,SKIN,6,7);
        }
    }
}

fn eye(s:&mut Model,c:&Take,head:V,tilt:f32,side:f32,panic:f32,blink:f32){
    let z=Z*side;
    let n=v(0.401,0.071,0.914*side).n().rz(tilt);
    let u=z.cross(Y)*(-side);
    let u=(u-n*u.dot(n)).n();
    let y=(n.cross(u)*side).n();
    let center=head+v(0.088,0.041,0.197*side).rz(tilt);
    let k=0.081*(1.+0.089*panic);
    let patch=rgb(0xf2ab36);
    let iris=rgb(0x32aab4);
    let black=rgb(0x121322);
    let scale=|i:f32|k*i;
    s.egg(center-n*0.023,u*k*1.63,y*k*1.40,n*0.036,patch,SKIN,16);
    s.egg(center-n*0.009,u*k*1.23,y*k*1.19,n*0.048,rgb(0x723122),DIFF,16);
    s.egg(center-n*0.007,u*k*1.16,y*k*1.114,n*0.052,rgb(0xffdc78),SKIN,16);
    s.ball(center,k*1.046,black,DIFF,18);
    let yaw=0.382+0.073*(c.t*3.2).sin()-0.724*pulse(2.69,2.89,3.48,3.75,c.t)-0.125*pulse(0.22,0.38,0.69,0.87,c.t);
    let pitch=0.065+0.099*c.pride+0.244*panic-0.152*pulse(1.55,1.71,2.18,2.37,c.t);
    let dn=(n+u*yaw+y*pitch).n(); let rx=(u-dn*dn.dot(u)).n(); let ry=(dn.cross(rx)*side).n();
    let pupil=0.413+0.066*panic+0.027*(c.t*3.5).sin();
    // Rings of the iris follow one moving gaze. Two eyelid shells slide on the cornea.
    s.grid(42,92,EYE,|t,w|{
        let a=t*1.247;
        let (sn,co)=(w*TAU).sin_cos();
        let d=dn*a.cos()+(rx*co+ry*sn)*a.sin();
        let spoke=noise(w*90.,t*5.);
        let mut col=mix(rgb(0x98e3c0),iris,soft(0.41,0.631,t))*(0.84+0.276*spoke);
        col=mix(col,rgb(0x072f47),soft(0.52,0.679,t));
        col=mix(col,rgb(0xfffae0),soft(0.671,0.692,t));
        col=mix(col,black,soft(pupil+0.008,pupil-0.012,t));
        vx(center+d*(k*1.062),d,col,t,w)
    });
    for (sx,sy,rd) in [(-0.302,0.329,0.165),(0.29,0.206,0.057),(-0.44,0.056,0.038)]{
        let d=(n+u*sx+y*sy).n();
        if blink<0.642 {s.ball(center+d*scale(1.043),scale(rd*(1.-soft(0.28,0.65,blink))),rgb(0xfffffb),LAMP,8)}
    }
    for m in [-1.,1.] {
        let f=|a:f32,b:f32|{
            let angle=(a-0.5)*PI;
            let rim=if m>0.{lerp(1.006+0.265*panic,-0.085,blink)}else{lerp(1.117,0.067,blink)};
            let q=lerp(rim,1.85,b);
            let d=u*angle.sin()+(y*(q.sin()*m)+n*q.cos())*angle.cos();
            (center+d*scale(1.096),d)
        };
        s.grid(30,14,SKIN,|a,b|{let(p,d)=f(a,b);vx(p,d,mix(rgb(0xbd6524),patch,b),a,b)});
        s.path(|a| (f(a,0.).0,scale(0.031+0.025*(a*PI).sin()),black),DIFF,28,6);
    }
    let q=center+n*0.017+y*scale(1.01+panic*0.28);
    let rise=0.034*panic-0.019*c.pride;
    s.spline(q-u*0.093,q-u*0.061+y*(0.056+rise),q+u*0.025+y*(0.042+rise),q+u*0.087-y*0.003,
            0.011,0.004,rgb(0x71462e),DIFF,20,9);
}

fn face(s:&mut Model,c:&Take,head:V,tilt:f32,panic:f32) {
    let t=c.t;
    let pos=|x,y,z|head+v(x,y,z).rz(tilt);
    let blink=pulse(0.889,0.977,1.009,1.12,t)+pulse(2.404,2.495,2.526,2.627,t)
                +pulse(3.312,3.39,3.49,3.62,t)+pulse(4.472,4.583,4.60,4.765,t)+pulse(5.65,5.722,5.741,5.83,t);
    let base=rgb(0xffbb36);let top=rgb(0xffd965);let scarlet=rgb(0xe44319);
    let lip=rgb(0xbc3915);let pink=rgb(0xfa6943);let dark=rgb(0x691f1a);
    let gape=0.105*pulse(3.02,3.241,3.502,3.938,t)+0.021*pulse(4.644,4.87,4.929,5.18,t);
    let jig=0.024*(3.*t).sin()+0.012*(c.cr*2.+0.37).sin()+0.017*c.gust*(t*19.).sin();
    let bulge=0.057*panic+0.030*pulse(4.52,4.80,4.879,5.18,t);
    s.egg(head,X.rz(tilt)*0.263,Y.rz(tilt)*0.241,Z*0.242,WHITE,DOWN,34);
    s.egg(pos(-0.057,-0.019,0.),X.rz(tilt)*0.253,Y.rz(tilt)*0.206,Z*0.227,WHITE,DOWN,24);
    // Lemon crown, swept wisps and softly overlapping cheek feathers.
    for j in 0..29{
        let angle=(r(j+180)-0.5)*1.54;
        let lift=0.014+0.09*c.gust+0.06*panic+0.015*(c.cr+0.7).sin();
        let d=pos(0.079,0.146*angle.cos(),0.169*angle.sin());
        let n=v(0.,angle.cos(),angle.sin()).rz(tilt);
        let length=0.33+0.17*r(j+92);let depth=0.113+0.033*r(j+82);
        let h=length-0.381;
        let offset=Z*((r(j+6)-0.5)*0.035);
        plume(s,|u|{
            let u2=u*u;
            d+n*(depth*(1.-sq(1.-1.21*u))+(lift-0.07+h+0.03*(t*9.+r(j)*2.).sin())*u2*u)
              -X.rz(tilt)*(length*u)+offset*u
        },n.cross(X.rz(tilt)),0.038+0.033*r(j),0.276,
            WHITE,mix(WHITE,rgb(0xffcd62),0.17+0.52*r(j+37)),j,false)
    }
    for side in [-1.,1.] {
        eye(s,c,head,tilt,side,panic,sat(blink));
        for i in 0..13{
            let q=i as f32/12.;let a=lerp(-0.15,1.58,q);
            let n=v(-a.cos()*0.32,-a.sin(),side*0.973).n().rz(tilt);
            let d=pos(0.037,-0.041,0.)+n*0.171;
            plume(s,|u|d+n*(0.052*(u*PI*0.89).sin())+v((-0.319+0.052*q)*u,-0.049*u+0.024*u*u*c.gust,0.).rz(tilt),
                  Y.rz(tilt),0.036,0.157*side,PEARL,WHITE,14+i,false)
        }
    }
    let x=|u:f32| 0.021+1.208*u;
    let seam=|u:f32| -0.043-0.049*(PI*u).sin()-0.019*u+0.039*soft(0.227,0.0,u)-0.027*soft(0.875,1.,u);
    let width=|u:f32| 0.046+0.119*(1.-u).max(0.).powf(0.783)+0.039*soft(0.425,0.055,u)+0.015*soft(0.8,0.923,u);
    let dep=|u:f32| 0.049+0.049*(1.-u)+0.043*soft(0.4,0.154,u)-0.042*soft(0.878,1.,u);
    let gap=|u:f32|gape*u*(0.84+0.16*(PI*u).sin());
    let pouch=|u:f32|(PI*u.powf(0.742)).sin().max(0.).powf(0.788)*(0.207+bulge+jig-0.025*u)+0.031*(1.-u);
    // The pouch membrane contains longitudinal flutes; each one stretches with
    // the beak opening. The corner of the mouth has a rising smile.
    s.surface(88,49,POUCH,|u,w|{
        let q=w*PI;
        let pleat=0.0032*(q*35.+5.*u).sin()+0.0015*(q*63.).sin();
        let sine=q.sin().max(0.);
        let height=0.018+pouch(u)*(sine.powf(0.78)+pleat*5.);
        let breadth=width(u)*(0.965+0.12*sine)+pleat*3.*sine;
        let p=pos(x(u),seam(u)-0.011-gap(u)-height,breadth*q.cos());
        let mut col=mix(rgb(0xe95a18),rgb(0xffb12c),0.23+0.53*sine+0.174*(PI*u).sin());
        col=mix(col,rgb(0xf78722),soft(0.45,0.17,u));
        (p,col*(0.972+pleat*9.))
    });
    s.surface(81,12,DIFF,|u,w|(
        pos(x(u),seam(u)-0.01-gap(u),width(u)*(0.992-1.984*w)),mix(pink,dark,0.38+0.46*u)
    ));
    s.surface(75,12,DIFF,|u,w|(
        pos(x(u),seam(u)+0.001,width(u)*(1.-2.*w)),dark
    ));
    s.surface(80,33,BILL,|u,w|{
        let q=w*PI;
        let ridge=0.008*sq(sat(1.-(w-0.5).abs()*22.))+0.003*sq((q*5.).sin())*(1.-u);
        let p=pos(x(u),seam(u)+dep(u)*q.sin().max(0.).powf(0.72)+ridge,width(u)*q.cos());
        let col=mix(mix(rgb(0xff8416),top,sat(q.sin()*0.894+u*0.25)),scarlet,soft(0.846,0.995,u));
        (p,col)
    });
    for side in [-1.,1.] {
        let at=|a:f32,off:f32,b:f32|{
            let u=sat(a);
            pos(x(u),seam(u)+off-gap(u)*b,side*width(u)*(1.-0.023*b))
        };
        s.path(|u|(at(u,0.002,0.),0.007*(1.24-0.7*u),dark),DIFF,64,8);
        s.path(|u|(at(u,0.012,0.),0.007*(1.4-0.44*u),mix(base,scarlet,soft(0.78,1.,u))),BILL,64,8);
        s.path(|u|(at(u,-0.012,1.),0.013-0.005*u,mix(lip,scarlet,u)),SKIN,64,9);
        s.path(|u|(at(u,-0.023,1.),0.009-0.005*u,base),BILL,64,7);
        s.ball(at(0.016,0.003,0.),0.014,lip,SKIN,8);
        let na=0.215;
        let k=pos(x(na),seam(na)+0.071,width(na)*side*0.888);
        s.egg(k,X.rz(tilt-0.18)*0.048,Y.rz(tilt-0.18)*0.012,Z*0.009,lip,SKIN,8);
        s.egg(k+Z*(0.004*side),X.rz(tilt-0.18)*0.044,Y.rz(tilt-0.18)*0.008,Z*0.009,dark,DIFF,8)
    }
    s.egg(pos(x(1.)-0.016,seam(1.)-0.022-gap(1.),0.),X.rz(tilt)*0.047,Y.rz(tilt)*0.019,Z*0.062,scarlet,BILL,10);
    let tip=pos(x(1.)-0.044,seam(1.)+0.017,0.);
    s.spline(tip,tip+v(0.081,0.,0.).rz(tilt),tip+v(0.088,-0.045,0.).rz(tilt),
             tip+v(0.061,-0.085,0.).rz(tilt),0.04,0.005,rgb(0xed4420),BILL,20,18);
}


fn wing(s:&mut Model,c:&Take,body:V,side:f32) {
    let t=c.t;
    let near=side>0.;
    let open=pulse(3.036,if near{3.597}else{3.661},if near{4.074}else{4.148},if near{4.949}else{4.852},t);
    let fan=pulse(3.115,3.658,4.185,4.932,t);
    let lift=c.gust*(0.057*(t*11.7+side).sin()+0.072*(t*6.6+side).sin());
    let sway=0.017*(c.cr+side).sin();
    let o=body+v(0.349,0.070,0.21*side);
    let up=Y*(lift+sway);
    let a=body+v(0.098,0.337,0.393*side);
    let b=body+v(-0.342,0.291,0.325*side);
    let d=body+v(-0.567,0.134+sway,0.214*side);
    let wingtip=if near{v(-0.745,2.28,1.07)}else{v(0.936,2.849,-1.062)};
    let f=|u:f32|{
        let p=bez(o,a,b,d,u);
        let x=if near{
            bez(o,v(-0.22,1.73,0.578),v(-0.30,2.24,0.881),wingtip,u)
        }else{bez(o,v(-0.101,2.328,-0.614),v(0.361,2.877,-0.881),wingtip,u)};
        let mid=(open*PI).sin()*u;
        mix(p,x+up*u,open) + v(-0.122*mid,0.291*mid,0.681*mid*side)
    };
    let chord=|u:f32|{
        let a=v(-0.267,-0.451+0.189*u,0.117*side*(1.-u));
        let b=if near{v(-0.218,-0.378-0.078*u,0.076)}else{v(0.241-0.175*u,-0.298-0.117*u,0.089)};
        mix(a,b,open)
    };
    let skin=|u:f32,w:f32|{
        let arch=(w*PI).sin();
        let feathered=soft(-0.196,0.312,u)*soft(1.18,0.786,u);
        f(u)+chord(u)*(w*(0.64+0.36*feathered))+Z*(arch*(0.065+0.047*feathered))
    };
    let grey=rgb(0x404250);let navy=rgb(0x151b2b);
    for j in 0..11 {
        let h=j as f32/10.;
        let root=skin(0.878-0.125*h,0.073+0.701*h)-Z*(0.032+0.021*h);
        let end=body+v(-1.057+0.172*h*h-0.046*(PI*h).sin(),0.097-0.237*h+0.041*(h*PI).sin()+sway*2.,(0.196+0.087*h)*side);
        let target=if near{
            v(-1.413-0.193*(PI*h).sin()+0.282*h*h,2.503-0.846*h+0.009*(PI*h).sin(),1.493-0.297*h)
        }else{
            v(1.922+0.246*(PI*h).sin()-0.437*h*h,2.959-0.617*h,-1.521+0.202*h)
        };
        let bend=(PI*open).sin();
        let end=mix(end,target+up*1.35,open)
             +v(-0.122,0.228,side*0.582)*bend+Y*((r(j+90)-0.5)*(0.037+fan*0.112));
        let ax=Y;
        let end=end+Y*(c.gust*0.062*(t*16.+h*3.13).sin());
        let spine=|a:f32|{
            let sweep=a*a*(1.-a)*6.;
            mix(root,end,a)+Y*(sweep*(0.024+fan*(0.056-0.107*h)))+
                Z*(side*(0.043*sweep+0.023*h)) + X*(open*0.062*sweep)
        };
        plume(s,spine,ax,0.061+0.044*fan,if near{-0.269}else{0.214},grey,navy,j,true)
    }
    // Secondary feathers spread along the ulna.
    for i in 0..16{
        let u=0.953-i as f32*0.058;
        let st=skin(u,0.125);let handle=skin(u,0.62);
        let end=skin(u,1.)+chord(u)*(0.195*r(i+770))+
            v((-0.053-0.139*u)*if near{1.}else{1.-2.*open},-0.014+0.029*r(i),0.041)+up*(0.51*u);
        let flutter=0.026*c.gust*(t*15.+6.*u).sin();
        plume(s,|a|bez(st,handle,handle*0.45+end*0.55+Z*(0.036*side),end+Y*flutter,a),
              f(u+0.01)-f(u-0.01),0.068+0.022*u,side*0.239,
              if i<3{grey}else{PEARL},if i<3{INK}else{WHITE},i,true)
    }
    s.surface(26,16,DOWN,|u,w| (skin(u,w*0.79),mix(WHITE,PEARL,w)));
    s.surface(26,12,DOWN,|u,w|{
        let p=skin(u,w*0.79);
        (p-Z*(0.148*(PI*w).sin()),PEARL)
    });
    // Rounded shoulder and four staggered tracts of overlapping coverts.
    for row in 0..4 {
        let n=if row<2{14}else{17};
        for i in 0..n{
            let u=0.984-(i as f32+0.403*(row%2) as f32)/n as f32;
            let y=0.534-0.181*row as f32;
            let length=0.483-0.047*row as f32+0.092*r(row*20+i);
            let dv=Z;let dw=r(i+45)*0.059;
            let mut axis=f(u+0.01)-f(u-0.01);
            if axis.len()<0.001{axis=X}
            let span=0.069-0.005*row as f32;
            let flutter=0.037*c.gust*(t*14.7+u*6.+row as f32).sin();
            let pos=|a:f32|{
                let h=(y+a*length).min(1.);
                skin(u,h)+dv*(0.013+0.024*row as f32*0.28+0.022*a+dw*a*0.49)
                  +v(-0.112*u*if near{1.}else{1.-2.082*open},flutter,0.013)*a*a
            };
            plume(s,pos,axis,span,0.255*side,mix(PEARL,WHITE,row as f32*0.143),WHITE,i+row*17,row<2);
        }
    }
    s.path(|a|(f(a),0.030-0.019*a,WHITE),DOWN,26,12);
    for i in 0..23 {
        let t=i as f32/23.;
        let tip=f(t)+Z*0.012+Y*0.017;
        let axis=f(t+0.065)-f(t);
        let rise=skin(t,0.217)-f(t);
        let curve=|w:f32|tip+rise*w+Z*(0.046*(PI*w).sin()+0.029)+axis*(0.51*w+0.393*w*w);
        plume(s,curve,axis,0.041,0.183,WHITE,WHITE,i,false);
    }
    s.ball(o,0.056,WHITE,DOWN,14);
}
fn scarf(s:&mut Model,c:&Take,center:V){
    let red=rgb(0xda1528);let bright=rgb(0xfc2f29);let stripe=rgb(0xffd083);
    let wind=c.gust; let t=c.t;
    let knot=center+v(-0.184,0.038,0.229);
    s.spline(knot,knot+X*0.061+Z*0.017,center+v(-0.077,0.014,0.248),
             center+v(-0.027,-0.016,0.22),0.052,0.047,red,SILK,14,18);
    for i in 0..2{
        let dir=if i==0{1.}else{-1.};let len=if i==0{1.15}else{0.91};
        let ribbon=|u:f32,w:f32|{
            let phase=7.49*u-8.47*t+dir*0.916+0.68*wind*(18.*t-6.*u).sin();
            let e=2.*w-1.;
            let q=u-((1.-e.abs())*0.069)*soft(0.93,1.,u);
            let twist=phase*0.87+0.387*dir;
            knot+v(-len*q,0.021+0.193*q+0.1*(PI*q).sin()+q*(0.082*phase.sin()+dir*0.08+wind*0.12),
                  -0.18*q+0.063*q*twist.sin())+
               v(0.024,0.038+0.014*twist.cos(),0.036*twist.sin())*e+
               Y*(0.012*(1.-e*e))
        };
        s.surface(96,12,SILK,|u,w|{
            let bright_band=(u>0.835&&u<0.852)||(u>0.877&&u<0.908);
            let col=if bright_band{stripe}else{mix(red,bright,w)};
            (ribbon(u,w),col)
        });
        for side in [0.,1.]{
            s.path(|u|(ribbon(u,side),0.0029,rgb(0xf87345)),SILK,64,5)
        }
    }
    for i in 0..3{
        s.grid(66,14,SILK,|u,w|{
            let a=u*TAU;
            let b=w*TAU;let q=Y*b.sin()+v(a.cos(),0.,a.sin())*b.cos();
            let p=center+v(0.215*a.cos(),0.027*(a+1.).sin()+0.025*(i as f32-1.)-0.022*a.sin(),0.236*a.sin())
                 +q*(0.046-0.004*i as f32);
            vx(p,q,mix(red,bright,i as f32*0.32),u,w)
        })
    }
    s.egg(knot,X.rz(0.374)*0.087,Y.rz(0.374)*0.078,Z*0.089,bright,SILK,16);
}
fn bird(s:&mut Model,c:&Take) {
    let t=c.t;
    let sway=0.0135*(c.cr*2.-0.31).cos()+0.005*(t*3.7).sin();
    let wobble=0.017*c.cr.sin();
    let dip=pulse(2.915,3.122,3.171,3.314,t)+0.9*pulse(3.385,3.588,3.725,4.139,t);
    let panic=pulse(2.936,3.136,3.693,4.214,t);
    let body=v(-0.279+0.018*c.cr.sin(),1.514+sway-0.009*dip,wobble-0.031*c.gust);
    let head=v(0.308+0.038*(c.cr+0.496).cos()-0.145*panic-0.08*c.pride,
             1.994+sway*1.64-0.073*dip+0.043*panic+0.057*c.pride+0.025*soft(4.71,5.329,t),
             0.011+wobble*1.41+0.047*c.gust*(8.*t).sin());
    let tilt=-0.084+0.03*(c.cr+0.157).sin()+0.019*(t*2.79).sin()-0.056*pulse(1.45,1.93,2.14,2.517,t)
                +0.251*panic-0.147*dip+0.056*c.gust*(13.*t).sin()+0.188*c.pride+0.056*soft(4.68,5.27,t);
    feet(s,c,body);
    for i in 0..17{
        let f=i as f32/16.;let a=f*2.-1.;let q=body+v(-0.221,0.048,0.241*a);
        let end=body+v(-0.999+0.117*a*a,0.161+0.079*a+0.061*c.gust+0.031*(c.cr+f).sin(),0.184*a);
        plume(s,|u|mix(q,end,u)+Y*(0.026*(u*PI).sin()),v(0.,0.512,1.),0.071,0.231,PEARL,WHITE,i,false)
    }
    // The belly and upper breast blend into a separately articulated neck.
    s.grid(58,78,DOWN,|u,w|{
        let q=u*PI;let d=-(q.cos());let r=q.sin();
        let theta=w*TAU;
        let rad=r*(0.981+0.188*d);
        let p=body+v(0.619*d,0.378*rad*theta.cos()+0.059*d*d-0.007*d,0.363*rad*theta.sin());
        let n=v(d-0.174*sq(r),r*(theta.cos()*1.67-0.182*d),r*theta.sin()*1.77).n();
        vx(p,n,mix(PEARL,WHITE,0.77+0.207*theta.cos()),u,w)
    });
    let root=body+v(0.256,-0.108,0.);
    let spine=|u:f32|bez(root,root+v(0.115,0.131,0.),head+v(-0.313,-0.194,0.),head,u);
    s.surface(52,65,DOWN,|u,w|{
        let d=spine(u);let r=0.182+0.096*soft(0.653,0.289,u)-0.071*soft(0.359,0.,u);
        let a=TAU*w;
        let p=d+v(r*a.cos(),-0.011*a.cos(),r*a.sin());
        (p,mix(WHITE,PEARL,sat(0.223-0.229*a.cos())))
    });
    for side in [-1.,1.]{
        for i in 0..29{
            let a=r(i+991)*1.86-0.37;let j=r(i+83)*1.573-0.662;
            let rad=Y*(-a.sin())+Z*(a.cos()*side);
            let d=body+v(0.617*j.sin(),0.057*j.sin()*j.sin(),0.);
            let f=|u:f32|d+rad*(0.357*(j+0.116*u).cos()*(0.989+0.179*j.sin())+0.016*(u*PI).sin())-
                              X*(0.098*u)+Y*(0.019*u*u);
            plume(s,f,rad.cross(X),0.032,0.193,PEARL,WHITE,i,false)
        }
    }
    scarf(s,c,spine(0.659));
    wing(s,c,body,-1.);
    wing(s,c,body,1.);
    face(s,c,head,tilt,panic);
}


// A small deferred rasterizer. The visibility buffer stores a triangle number
// and reciprocal depth; material work happens once at the front surface.
#[derive(Clone,Copy,Default)]
struct Zed {depth:f32,id:u32}
fn raster(scene:&Model,proj:&[V],w:usize,h:usize,shadow:bool,dx:f32,dy:f32)->Vec<Zed>{
    let mut out=vec![Zed::default();w*h];
    for (idx,face) in scene.fs.iter().enumerate().skip(1) {
        if shadow && (face.m==ROCK||face.m==COAST || face.m==FOAM||(scene.vs[face.a as usize].p.z< -1.2&&scene.vs[face.a as usize].p.y<0.47)) {continue}
        let p=proj[face.a as usize];let q=proj[face.b as usize];let d=proj[face.c as usize];
        if !shadow && p.z.min(q.z).min(d.z)<=0.{continue}
        let lx=(p.x.min(q.x).min(d.x)-dx).ceil().max(0.) as usize;
        let hx=(p.x.max(q.x).max(d.x)-dx+1.).min(w as f32) as usize;
        let ly=(p.y.min(q.y).min(d.y)-dy).ceil().max(0.) as usize;
        let hy=(p.y.max(q.y).max(d.y)-dy+1.).min(h as f32) as usize;
        if hx<=lx || hy<=ly {continue}
        let a=q-p;let b=d-p;
        let area=a.x*b.y-a.y*b.x;
        if area.abs()<0.00001{continue}
        let du=b.y/area; let dv=-a.y/area; let iu=-b.x/area;let iv=a.x/area;
        let x=lx as f32+dx-p.x;
        for j in ly..hy{
            let y=j as f32+dy-p.y;
            let mut u=du*x+iu*y;let mut w1=dv*x+iv*y;
            for k in &mut out[j*w+lx..j*w+hx] {
                if u.min(w1)>=-0.000005 && u+w1<=1.000005 {
                    let z=p.z+a.z*u+b.z*w1;
                    if z>k.depth {k.depth=z;k.id=idx as u32}
                }
                u+=du;w1+=dv;
            }
        }
    }
    out
}
struct Shadow {n:usize,a:V,b:V,c:V,mid:V,z:Vec<Zed>}
impl Shadow{
    fn new(scene:&Model,cam:&Take,final_pass:bool)->Self {
        let n=if final_pass{1792}else{864};
        let nn=n as f32;
        let h=cam.sun.cross(Y).n(); let up=h.cross(cam.sun);
        let mut sh=Self{n,a:h*(nn/5.65),b:up*(nn/4.05),c:cam.sun,mid:v(nn*0.5,nn*0.191,5.),z:Vec::new()};
        let p:Vec<V>=scene.vs.iter().map(|a|sh.project(a.p)).collect();
        sh.z=raster(scene,&p,n,n,true,0.5,0.5);
        sh
    }
    #[inline]fn project(&self,p:V)->V{self.mid+v(self.a.dot(p),self.b.dot(p),self.c.dot(p))}
    #[inline]fn occluded(&self,p:V,ndl:f32)->f32{
        let q=self.project(p);
        if q.x<2.||q.x>self.n as f32-2.||q.y<2.||q.y>self.n as f32-2.{return 0.}
        let x=q.x as usize;let y=q.y as usize;let mut s=0.;
        let depth=q.z+(0.0029+0.006*(1.-ndl.abs()))*1590./self.n as f32;
        for j in y-1..=y+1{
            let r=&self.z[j*self.n+x-1..j*self.n+x+2];
            s+=if r[0].depth>depth{1.}else{0.};
            s+=if r[1].depth>depth{1.}else{0.};
            s+=if r[2].depth>depth{1.}else{0.}
        }
        s*(1./9.)
    }
}
fn material(c:&Take,shadow:&Shadow,surface:Vert,mat:u8,eye:V)->V {
    let Vert{p,n,c:mut base,u,w}=surface;
    let n=if n.dot(eye)<0.{-n}else{n};
    let cos=n.dot(eye).max(0.01);let rim=sq(1.-cos);
    let nl=n.dot(c.sun);
    let refl=n*(cos*2.)-eye;
    let key=n.dot(v(0.536,0.764,0.368)).max(0.);
    let warm=v(1.,0.71,0.36);
    let shallow=v(0.988,0.836,0.719);let blue=v(0.56,0.726,0.885);
    let ambient=mix(v(0.564,0.492,0.549),v(0.642,0.78,0.933),n.y*0.5+0.5);
    if mat==LAMP {return base*1.39}
    if mat==COAST {
        let shade=sat(0.498+0.236*n.y+0.107*n.z+0.292*nl);
        let dist=sat(0.236+0.0061*(-p.z));
        return mix(base*(v(0.388,0.434,0.538)+shallow*shade),rgb(0xffcc9c),dist);
    }
    if mat==FOAM {return base*(0.888+0.112*n.y+0.176*nl)+warm*(0.262*rim)}
    let vis=1.-shadow.occluded(p,nl);
    let high=nl.max(0.)*vis;
    let spec=sat(refl.dot(c.sun));
    let flash=sq(sq(sq(sq(sq(spec)))));
    let gloss=sat(refl.dot(v(0.35,0.7,0.62)));
    let sparkle=sq(sq(sq(sq(gloss))));
    if mat==EYE {
        return base*(0.918+0.116*n.y)+v(0.476,0.737,0.832)*(0.173*soft(0.245,0.918,refl.y)+0.25*rim)
    }
    if mat==CHROME || mat==BRASS || mat==WIRE {
        let y=refl.y;
        let steel=mix(rgb(0x8e6553),rgb(0x2a2337),soft(-0.73,-0.04,y));
        let mut env=mix(steel,rgb(0xffdb95),soft(0.016,0.072,y));
        env=mix(env,rgb(0x5382ab),soft(0.09,0.38,y));
        env=mix(env,rgb(0xe5f9ff),soft(0.479,0.94,y));
        let env=env*(0.717+0.159*n.y+0.236*vis)+W*(0.278*rim+0.22*soft(0.52,0.98,refl.z));
        return base*(env+warm*(2.16*flash*vis)+W*(0.688*sparkle));
    }
    if mat==QUILL || mat==DOWN {
        let mut shade=ambient*0.826+shallow*(0.305*key+0.218*high+0.114*vis);
        let edge=rim*(0.288+vis*0.491)*sat(nl+0.694);
        if mat==QUILL{
            let v0=(2.*w-1.).abs();
            let q=fract(u*51.-v0*8.+0.37*(u*12.).sin());
            let bars=0.938+0.048*soft(0.08,0.67,q)+0.038*(1.-v0)+0.077*soft(0.053,0.0,v0);
            let dark=sat((0.504-base.y)*2.829);
            let rachis=soft(0.046,0.003,v0)*(0.093-0.05*u);
            let bars=bars+dark*(0.121*soft(0.79,0.97,v0)+0.047*q);
            base=base*bars+v(0.712,0.841,1.)*(dark*(rachis+0.026*soft(0.783,0.989,v0)));
            shade=shade*(0.93+0.096*soft(0.211,0.873,u)+0.057*soft(0.733,0.996,v0));
        }
        return base*shade+warm*(edge+0.142*high)+blue*(0.057*rim);
    }
    if mat==ROCK {
        let a=p.x+c.travel;
        let grit=noise(a*86.,p.y*81.+p.z*38.);
        let veins=noise(a*7.,p.y*3.+p.z*10.);
        let shade=ambient*0.892+shallow*(0.256*key+0.389*high+0.084*vis);
        return base*shade*(0.864+0.119*grit+0.093*veins)
    }
    if mat==POUCH{
        let depth=(w*PI).sin().abs();
        let trans=0.268*depth+0.073*vis+0.089*sat(-n.y);
        let shade=ambient*1.03+shallow*(0.358*key+0.219*high+0.147*vis);
        return base*shade+v(1.0,0.463,0.056)*(trans+0.137*rim)+warm*(0.147*high+0.263*rim*vis+0.061*sparkle)
    }
    if mat==SKIN || mat==BILL{
        let saturn=ambient*1.03+shallow*(0.266*key+0.223*high+0.111*vis);
        let sheen=if mat==BILL{0.256}else{0.081};
        return base*saturn + v(1.,0.394,0.066)*(0.242*vis+0.155*rim)+warm*(0.217*high+
            0.214*rim*vis+sheen*(sparkle+0.7*flash*vis))
    }
    if mat==ENAMEL || mat==LEATHER {
        let specular=sq(sq(sparkle));
        let skystripe=soft(0.186,0.013,(refl.y-0.437).abs());
        let gloss=if mat==ENAMEL{1.}else{0.19};
        let coat=base*(ambient*0.825+shallow*(0.503*key+0.363*high+0.146*vis));
        return coat+(warm*(1.376*flash*vis+0.316*rim*vis)+v(0.87,0.94,1.)*(0.697*specular+
              0.26*skystripe*(0.58+0.41*refl.z)+0.173*rim))*gloss;
    }
    if mat==RUBBER{
        return base*(0.596+0.32*key+0.083*n.y)+blue*(0.086*rim+0.094*sparkle)+warm*(0.151*flash*vis)
    }
    if mat==SILK {
        let sheen=sat(n.y*0.48+0.525);
        return base*(ambient*0.736+shallow*(0.56*key+0.347*high+0.193*vis))+
               warm*((0.065+0.151*sheen)*rim+0.036*sparkle)
    }
    base*(ambient*0.84+shallow*(0.271*key+0.365*high+0.099*vis))+warm*(0.121*rim*vis)
}
fn ao(z:&[Zed],width:usize,height:usize,x:usize,y:usize,d:f32)->f32{
    let i=y*width+x;
    let k=(width/201).max(2);
    if x<k || y<k || x>=width-k||y>=height-k {return 1.}
    let mut s=0.;
    let q=k/2;
    for j in [k,k*width,q*width+q,q*width-q]{
        let a=z[i+j].depth-d;let b=z[i-j].depth-d;
        let pair=(a+b).max(0.);
        s+=sat((pair-0.000124)*487.)*sat(1.27-pair*124.);
    }
    1.-0.098*s
}


fn plate(c:&Take,shadow:&Shadow,dir:V)->V {
    let t=c.t;
    let z=-1.59;
    let floor=-c.pos.y/dir.y;
    if dir.y<0. && c.pos.z+dir.z*floor>z{
        let p=c.pos+dir*floor;
        let x=p.x+c.travel;let y=p.z;
        let row=((y+1.58)*1.96).floor();
        let a=x*0.996+row*0.452;
        let b=y*1.96+1.58*1.96;
        let join=((fract(a)-0.5).abs()-0.5).abs();
        let line=((fract(b)-0.5).abs()-0.5).abs();
        let seam=0.194*soft(0.008,0.0001,join)+0.246*soft(0.019,0.005,line);
        let tone=noise(a.floor(),b.floor());
        let stone=noise(x*9.2,y*15.)*0.553+noise(x*47.,y*92.)*0.327+noise(x*163.,y*201.)*0.12;
        let albedo=mix(rgb(0xad7a65),rgb(0xf7c993),0.316+0.446*tone+0.343*stone);
        let sun=(1.-shadow.occluded(p,0.17))*(0.926-0.416*soft(-0.012,-1.486,y));
        let mut ao=0.272*soft(-1.093,-1.594,y);
        for hub in [FRONT,BACK]{
            ao+=0.67*sat(1.-sq((hub.x-p.x)*4.7)-sq(y*11.))+0.216*sat(1.-sq((hub.x-p.x)*1.89)-sq(y*3.46));
        }
        ao+=0.173*sat(1.-sq(p.x*0.76)-sq(y*1.39));
        return (albedo*(v(0.672,0.693,0.814)+v(0.411,0.293,0.141)*sun)+
            v(0.188,0.115,0.05)*(sun*(1.-sat(sq(dir.x-0.229)*8.))))*((1.-seam)*(1.-sat(ao)));
    }
    let ray=dir.n(); let sun=(ray-c.sun).len();
    let horizon=ray.y+0.001;
    let x=ray.x/(-ray.z);
    let haze=mix(rgb(0xf5b091),rgb(0xffe691),soft(0.88,0.051,sun));
    if horizon>0. {
        let ridge=0.014+0.052*noise(x*8.65,0.357)+0.012*noise(x*35.,0.138)+0.004*noise(x*149.,0.713);
        let sky=mix(haze,mix(rgb(0x71becb),rgb(0x278bb3),soft(0.136,0.313,horizon)),soft(0.012,0.199,horizon));
        let fx=x*4.7;let fy=horizon*31.;
        let n=noise(fx-t*0.026,fy)+0.49*noise(fx*2.734,fy*2.427)+0.251*noise(fx*7.93,fy*6.12);
        let cloud=soft(0.95,1.387,n)*soft(0.023,0.098,horizon);
        let glow=0.038/(sun+0.063)+0.013/(sun+0.008);
        let veil=mix(sky,rgb(0xffeac5),cloud*0.964)+v(1.,0.693,0.306)*glow+v(1.32,1.156,0.91)*soft(0.034,0.031,sun);
        return mix(veil,mix(rgb(0xb58f8c),haze,0.54*soft(0.84,0.08,sun)),soft(ridge+0.003,ridge-0.003,horizon)*0.712)
    }
    let dist=(c.pos.y+0.395)/(-ray.y);
    let px=c.pos.x+c.travel+ray.x*dist;
    let pz=c.pos.z+ray.z*dist;
    let xx=px*0.92+pz*0.31;
    let zz=pz*2.97+px*0.467;
    let w1=noise(xx-t*0.53,zz+t*1.06);
    let w2=noise(xx*2.97,zz*2.38+t*2.33);
    let w3=noise(xx*7.87-t*0.93,zz*5.2+t*3.24);
    let f=0.593*w1+0.283*w2+0.173*w3;
    let far=soft(0.17,0.003,-ray.y);
    let a=mix(rgb(0x167f91),rgb(0x1f6481),far);
    let b=mix(a,rgb(0x62bfc0),soft(0.22,0.871,f));
    let shine=soft(0.593,0.784,w1*0.48+w2*0.37+w3*0.15);
    let strip=1./(1.+sq(9.52*(x-0.288)));
    let glint=soft(0.733-0.261*strip,0.821-0.13*strip,w3*0.419+w2*0.415+w1*0.19)*soft(0.0007,0.026,-ray.y);
    let reflection=mix(b,haze,(0.131+0.297*strip)*far+shine*(0.313+0.327*strip));
    mix(reflection,haze,0.619*soft(0.017,0.0009,-ray.y))+v(1.54,1.074,0.558)*glint*strip
}
fn resolve(c:&Take,scene:&Model,shadow:&Shadow,proj:&[V],z:&[Zed],idx:usize,sx:f32,sy:f32)->V{
    let (i,j)=(idx%c.w,idx/c.w);
    let x0=i as f32+sx; let y0=j as f32+sy;
    let dir=c.dir+c.up*((c.h as f32*0.5-y0)/c.f)+c.right*((x0-c.w as f32*0.5)/c.f);
    let point=z[idx];
    if point.id==0 {return plate(c,shadow,dir)}
    let tri=scene.fs[point.id as usize];
    let (a,b,d)=(tri.a as usize,tri.b as usize,tri.c as usize);
    let p=proj[a];let ab=proj[b]-p;let ac=proj[d]-p;
    let x=x0-p.x;let y=y0-p.y;
    let q=1./((ab.x*ac.y-ab.y*ac.x)*point.depth);
    let t=(x*ac.y-y*ac.x)*q*proj[b].z;
    let h1=(y*ab.x-x*ab.y)*q*proj[d].z;
    let g=1.-t-h1;
    let va=scene.vs[a];let vb=scene.vs[b];let vd=scene.vs[d];
    let vtx=vx(c.pos+dir/point.depth,(va.n*g+vb.n*t+vd.n*h1).n(),va.c*g+vb.c*t+vd.c*h1,
               va.u*g+vb.u*t+vd.u*h1,va.w*g+vb.w*t+vd.w*h1);
    if (tri.m==COAST||tri.m==FOAM) && (vtx.p.y< -0.396 || (dir.y<0. && c.pos.z-dir.z*c.pos.y/dir.y> -1.59)) {
        return plate(c,shadow,dir)
    }
    let occlusion=if tri.m==COAST||tri.m==FOAM{1.}else{ao(z,c.w,c.h,i,j,point.depth)};
    material(c,shadow,vtx,tri.m,(-dir).n())*occlusion
}

fn shot(c:&Take,scene:&Model,shadow:&Shadow,final_pass:bool)->Vec<V>{
    let (w,h)=(c.w,c.h);
    let proj:Vec<V>=scene.vs.iter().map(|a|c.project(a.p)).collect();
    let z=raster(scene,&proj,w,h,false,0.375,0.125);
    let mut colors=vec![O;w*h];
    for (idx,col) in colors.iter_mut().enumerate() {
        *col=resolve(c,scene,shadow,&proj,&z,idx,0.375,0.125);
    }
    // Re-rasterize at rotated offsets, shading extra samples only at boundaries.
    // No 4x colour image ever needs to exist.
    let mut base=colors.clone();
    let offsets:&[(f32,f32)]=if final_pass||w<960 {&[(0.875,0.375),(0.125,0.625),(0.625,0.875)]}else{&[(0.625,0.875)]};
    for &(a,b) in offsets{
        let next=raster(scene,&proj,w,h,false,a,b);
        for i in 0..w*h{
            let here=z[i];let tap=next[i];
            if here.id!=tap.id && (here.depth-tap.depth).abs()>0.00021 {
                let new=resolve(c,scene,shadow,&proj,&next,i,a,b);
                colors[i]=colors[i]+(new-base[i])*(1./(1.+offsets.len() as f32));
            }
        }
    }
    let limit=c.project(O).z*0.882;
    // The tracking shutter is short. Only stationary subjects sweep rapidly
    // through it. A small disc of confusion softens the horizon.
    let near=c.project(v(0.,0.,-1.59));
    let horizon=c.project(c.pos+v(0.,0.,-1000.)).y;
    let scale=w as f32/3840.;
    let cos=c.pitch.cos();
    let tan=c.pitch.tan();
    let screen_sea=|i:usize|near.y-(i as f32-near.x)*(near.y-horizon)/c.f*tan;
    let weights=[(-1.,0.11),(-0.84,-0.59),(-0.66,0.61),(-0.49,-0.09),(-0.33,-0.91),(-0.15,0.838),(0.034,-0.39),(0.17,0.25),(0.349,0.866),(0.493,-0.78),(0.65,0.31),(0.83,-0.13),(0.956,0.598)];
    base.copy_from_slice(&colors);
    for j in 0..h{
        let y=j as f32;
        let slope=(y-horizon)/c.f*tan;
        for i in 0..w{
            let idx=j*w+i;let sample=z[idx];let id=scene.fs[sample.id as usize].m;
            let floor=sample.id==0 && y>screen_sea(i);
            let wall=id==ROCK;
            let sea=sample.depth<limit && !floor && !wall && id!=QUILL;
            if !floor && !wall && !sea {continue}
            let amount=if floor{sat((y-screen_sea(i))/(h as f32*0.21))}else{0.};
            let v1=if sea{5.89}else if wall{9.7}else{9.91+5.53*amount};
            let v2=if sea{if id==FOAM{1.36}else{4.73}}else{0.82};
            let (sx,sy)=(v1*scale,v2*scale);
            let mut sum=base[idx]*2.;let mut denom=2.;
            for &(u,v) in &weights {
                let x=(i as f32+0.5+u*sx).clamp(0.,w as f32-1.) as usize;
                let y=(y+0.5+v*sy-u*sx*slope).clamp(0.,h as f32-1.) as usize;
                let ii=x+y*w;
                let ok=if floor {z[ii].id==0 || scene.fs[z[ii].id as usize].m==FOAM}
                   else if wall{scene.fs[z[ii].id as usize].m==ROCK}else{z[ii].depth<limit&&scene.fs[z[ii].id as usize].m!=QUILL};
                if ok {sum=sum+base[ii];denom+=1.}
            }
            colors[idx]=sum/denom;
        }
    }
    // Integrate the angular travel of the spokes across the shutter while
    // leaving chain, stays, fork, and shoes at their own depths.
    base.copy_from_slice(&colors);
    for hub in [BACK,FRONT] {
        let p=c.project(hub);let rad=0.399*c.f*p.z;
        let l=(p.x-rad).max(0.) as usize;let r=(p.x+rad).min(w as f32) as usize;
        let t=(p.y-rad).max(0.) as usize;let b=(p.y+rad).min(h as f32) as usize;
        for j in t..b{for i in l..r{
            let dx=(i as f32-p.x)/cos;let dy=j as f32-p.y;
            if sq(dx)+sq(dy)>sq(rad){continue}
            let idx=j*w+i;let ok=|i:usize|z[i].depth<limit||scene.fs[z[i].id as usize].m==WIRE;
            if !ok(idx){continue}
            let mut sum=base[idx]*2.32;let mut denom=2.32;
            for a in [-0.023,-0.017,-0.011,-0.005,0.005,0.011,0.017,0.023]{
                let x=(i as f32+0.5-dy*cos*a).clamp(0.,w as f32-1.) as usize;
                let y=(j as f32+0.5+dx*a).clamp(0.,h as f32-1.) as usize;
                let ii=x+y*w;
                if ok(ii){sum=sum+base[ii];denom+=1.}
            }
            colors[idx]=sum/denom;
        }}
    }
    droplets(c,&scene.particles,&z,&mut colors);
    colors
}

// Short and long-range halation from the same HDR radiance as the light
// reaching the lens. The three passes run on a compact image pyramid.
fn bloom(cam:&Take,frame:&[V])->Vec<V>{
    let (w,h)=(cam.w,cam.h);
    let s=(w/480).max(2);
    let bw=w.div_ceil(s);let bh=h.div_ceil(s);
    let mut glow=vec![O;bw*bh];
    for y in 0..h {
        for x in 0..w {
            let col=frame[y*w+x];
            let bright=(col.lum()-0.837).max(0.);
            glow[(y/s)*bw+x/s]=glow[(y/s)*bw+x/s]+col*(bright.min(1.36)/(s*s) as f32)
        }
    }
    let mut temp=glow.clone();
    let mut total=vec![O;bw*bh];
    for (k,amt) in [(2usize,0.171f32),(6,0.182),(15,0.118)]{
        let norm=1./(2*k+1) as f32;
        for y in 0..bh {
            let mut run=glow[y*bw]*k as f32;
            for x in 0..k.min(bw){run=run+glow[y*bw+x]}
            for x in 0..bw{
                run=run+glow[y*bw+(x+k).min(bw-1)];
                temp[y*bw+x]=run*norm;
                run=run-glow[y*bw+x.saturating_sub(k)];
            }
        }
        for x in 0..bw{
            let mut run=temp[x]*k as f32;
            for y in 0..k.min(bh){run=run+temp[y*bw+x]}
            for y in 0..bh{
                run=run+temp[(y+k).min(bh-1)*bw+x];
                glow[y*bw+x]=run*norm;
                total[y*bw+x]=total[y*bw+x]+run*(norm*amt);
                run=run-temp[y.saturating_sub(k)*bw+x]
            }
        }
    }
    total
}
fn finish(c:&Take,frame:&[V],bytes:&mut [u8]){
    let w=c.w;let h=c.h;
    let gl=bloom(c,frame);
    let step=(w/480).max(2);let bw=w.div_ceil(step);let bh=h.div_ceil(step);
    for j in 0..h{
        let y=(j as f32/h as f32-0.5)*2.;
        let gy=((j as f32+0.5)/step as f32-0.5).max(0.);
        let y0=(gy as usize)*bw;let y1=(y0+bw).min((bh-1)*bw);
        for i in 0..w{
            let idx=j*w+i;
            let x=(i as f32/w as f32-0.5)*2.;
            let gx=((i as f32+0.5)/step as f32-0.5).max(0.);
            let x0=gx as usize;let x1=(x0+1).min(bw-1);
            let glow=mix(mix(gl[y0+x0],gl[y0+x1],fract(gx)),mix(gl[y1+x0],gl[y1+x1],fract(gx)),fract(gy));
            let value=frame[idx]+glow*v(1.,0.876,0.725);
            let grain=(hsh(idx as u32)-0.5)*0.010;
            let shade=0.997-0.118*sq(0.47*x*x+0.53*y*y);
            let col=value*shade+W*grain;
            let film=|x:f32|{
                let x=if x>0.843{0.843+0.167*(x-0.843)/(x-0.676)}else{x};
                (255.*sat(1.073*x-0.034)+0.5) as u8
            };
            bytes[idx*3]=film(col.x);
            bytes[idx*3+1]=film(col.y);
            bytes[idx*3+2]=film(col.z);
        }
    }
}

pub fn render(width:usize,height:usize,t:f64,final_pass:bool,rgb:&mut [u8]){
    let c=Take::new(width,height,t as f32);
    let mut scene=Model::new();
    coast(&mut scene,&c);
    wave(&mut scene,&c);
    bike(&mut scene,&c);
    bird(&mut scene,&c);
    let shadows=Shadow::new(&scene,&c,final_pass);
    let frame=shot(&c,&scene,&shadows,final_pass);
    finish(&c,&frame,rgb);
}


// A limestone quay, a little Ligurian port and the beacon on the breakwater.
fn coast(s:&mut Model,c:&Take){
    let cream=rgb(0xffe0a2);let red=rgb(0xce3827);let iron=rgb(0x203449);
    let ivory=rgb(0xfff7d7);let gold=rgb(0xffc055);
    let trav=c.travel;
    let x=trav.floor() as i32;
    s.brick(v(0.,0.13,-1.781),X*7.,Y*0.135,Z*0.209,rgb(0x8d6c64),ROCK);
    for i in x-6..=x+5 {
        let j=(i+16) as usize;
        let seed=r(j+6100);
        let o=v(i as f32+0.5-trav,0.,-1.747);
        let color=mix(rgb(0xca9f73),rgb(0xe6cca2),seed);
        s.brick(o+v(0.,0.157,-0.03),X*0.496,Y*0.121,Z*0.22,color,ROCK);
        s.brick(o+v(0.,0.031,0.04),X*0.499,Y*0.035,Z*0.168,rgb(0x977867),ROCK);
        s.brick(o+v(0.,0.269,0.037),X*0.499,Y*0.023,Z*0.187,rgb(0x856156),ROCK);
        let edge=o+v(0.19,0.315,0.003);
        s.brick(edge,X*0.498,Y*0.038,Z*0.249,mix(rgb(0xecd2a7),ivory,seed*0.68),ROCK);
        s.rod(edge-X*0.496+v(0.,0.034,0.241),edge+X*0.496+v(0.,0.034,0.241),0.011,cream,ROCK,6);
        s.brick(edge+v(0.,-0.023,0.243),X*0.498,Y*0.009,Z*0.018,rgb(0xb09177),ROCK);
        if (i+4).rem_euclid(5)==1 {
            let ring=o+v(0.,0.178,0.216);
            s.ring(ring,0.066,0.011,0.,iron,CHROME,26,7);
            s.rod(ring+Y*0.069-Z*0.043,ring+Y*0.069+Z*0.019,0.014,iron,CHROME,8);
            s.ball(ring+Y*0.064+Z*0.014,0.016,gold,BRASS,5);
        }
    }
    // Rocky promontories. Each building sits on a procedural sloping terrace.
    let start=s.vs.len();
    let center=v(-34.-trav,0.,-43.);
    let land=|x:f32| 0.19+6.47*soft(9.4,-8.6,x)+1.148*noise(x*0.24,0.73);
    if c.t<5.68 {
        for i in 0..67 {
            let u=i as f32*0.581-27.6;
            let h=land(u);
            let q=center+v(u,-0.35,-4.3+2.32*r(i));
            s.oval(q,v(1.74+r(i+1),h+0.44,2.45),mix(rgb(0x735553),rgb(0x8f8859),r(341+i)),COAST,6);
            s.oval(q+v(0.,h*0.765,0.36),v(2.2,1.0,2.),rgb(0x59754c),COAST,6);
            s.oval(q+Z*2.24,v(1.464,0.437+r(i+3)*2.,1.57),rgb(0x9c775e),COAST,5);
        }
        for i in 0..83{
            let u=34.*r(74+i)-26.;
            let z=-5.+8.31*r(i+777);
            let q=center+v(u,land(u)*0.925-z*0.406+0.317,z-4.);
            let scale=0.746+0.753*r(i+43);
            let a=X*scale;let b=Y*scale;let d=Z*scale;
            if i%4==0{
                let pos=q+Y*0.473;
                s.oval(pos,v(0.397,2.786,0.43)*scale,rgb(0x245649),COAST,7);
                continue
            }
            let color=[ivory,cream,rgb(0xea8a58),rgb(0xf3bf72),rgb(0xe79468)][i%5];
            s.brick(q,a*1.15,b*1.76,d*0.98,color,COAST);
            s.brick(q+b*1.807,a*1.242,b*0.159,d*1.047,rgb(0xb34822),COAST);
            for m in [-0.61,0.03,0.674]{
                for n in [-0.382,0.511,1.215]{
                    s.brick(q+a*m+b*n+d*0.986,a*0.117,b*0.208,d*0.036,rgb(0x1b4b55),COAST)
                }
            }
        }
        let a=center+v(-0.7,6.36,-2.21);
        s.brick(a,X*0.982,Y*3.412,Z*0.97,cream,COAST);
        for j in [-1.,1.] {
            s.brick(a+X*(0.412*j)+Y*2.399+Z,X*0.218,Y*0.467,Z*0.021,iron,COAST);
            s.oval(a+X*(0.412*j)+Y*2.853+Z,v(0.218,0.187,0.032),iron,COAST,6)
        }
        s.brick(a+Y*3.287,X*1.077,Y*0.10,Z*1.041,ivory,COAST);
        s.frustum(a+Y*3.374,a+Y*5.559,1.276,0.072,rgb(0xcd4926),COAST,8);
    }
    for pt in &mut s.vs[start..]{pt.p.y=(pt.p.y+0.396)*0.54-0.396;}
    let start=s.vs.len();
    let beacon=v(5.24-trav,-0.396,-45.);
    for i in 0..37 {
        let a=beacon+v((i as f32-24.)*0.395,0.072,r(i)*2.895-1.);
        s.oval(a,v(0.43+r(i+71),0.23+0.86*r(213+i),0.712+r(i+13)),mix(rgb(0x655257),rgb(0xa5826b),r(i)),COAST,5);
    }
    s.brick(beacon+Y*0.526,X*2.04,Y*0.534,Z*1.768,rgb(0x9d7152),COAST);
    let tower=beacon+Y*1.043;
    s.frustum(tower,tower+Y*6.413,1.036,0.691,ivory,COAST,19);
    s.frustum(tower+Y*1.822,tower+Y*3.057,0.958,0.875,red,COAST,19);
    s.frustum(tower+Y*4.35,tower+Y*5.463,0.821,0.774,red,COAST,19);
    s.frustum(tower+Y*6.124,tower+Y*6.52,0.708,1.084,iron,COAST,19);
    s.rod(tower+Y*6.516,tower+Y*6.679,1.092,iron,COAST,20);
    s.rod(tower+Y*6.625,tower+Y*7.66,0.661,iron,COAST,20);
    s.rod(tower+Y*6.954,tower+Y*7.549,0.668,cream,COAST,20);
    s.frustum(tower+Y*7.641,tower+Y*8.341,0.866,0.118,red,COAST,16);
    s.rod(tower+Y*8.311,tower+Y*8.916,0.036,iron,COAST,6);
    s.ball(tower+Y*8.856,0.093,gold,COAST,6);
    for i in 0..10{
        let u=X.ry(i as f32*TAU/10.);
        s.rod(tower+Y*6.595+u,tower+Y*7.038+u,0.021,iron,COAST,5);
        s.rod(tower+Y*6.916+u*0.658,tower+Y*7.602+u*0.658,0.032,iron,COAST,5);
        s.rod(tower+Y*7.038+u,tower+Y*7.038+u.ry(TAU/10.),0.026,iron,COAST,5);
    }
    let house=beacon+v(-2.18,0.965,0.);
    s.brick(house,X*1.38,Y*0.944,Z*1.,cream,COAST);
    s.brick(house+Y*0.906,X*1.52,Y*0.16,Z*1.12,red,COAST);
    for x in [-0.716,0.437] {s.brick(house+X*x+Z,X*0.161,Y*0.299,Z*0.021,iron,COAST)}
    for pt in &mut s.vs[start..]{pt.p.x=beacon.x+(pt.p.x-beacon.x)*0.686;pt.p.y=(pt.p.y+0.396)*0.712-0.396;}
    // Cutters, rigged in three depths.
    for (i,(x,z,len)) in [(-10.,-19.,0.577),(-0.88,-22.,0.691),(19.,-26.,0.681),(31.,-18.,0.54)].into_iter().enumerate(){
        let d=v(x-trav-0.41*c.t,-0.262+0.039*(c.t*2.468+i as f32).sin(),z);
        let roll=0.062*(c.t*2.11+i as f32).sin();
        let mast=Y.rz(roll)*len;
        s.egg(d,X.rz(roll)*(0.86*len),mast*0.131,Z*0.31,iron,COAST,9);
        s.rod(d,d+mast*2.406,0.023,iron,COAST,6);
        for side in [-1.,1.]{
            let ht=if side<0.{2.38}else{1.927};
            s.surface(12,13,COAST,|a,b|{
                let p=d+mast*(0.178+ht*(1.-a))+X.rz(roll)*((0.046+0.71*a*b)*side*len)+Z*(0.159*(b*PI).sin()*a);
                (p,if a>0.819&&a<0.905 {red}else{ivory})
            });
        }
        s.egg(d-mast*0.116,X.rz(roll)*len,mast*0.02,Z*0.142,ivory,COAST,5)
    }
    for i in 0..9{
        let t=c.t;let f=i as f32;
        let a=v(-20.+f*7.126-trav-1.389*t,4.074+r(788+i)*3.814+0.197*(t+f).sin(),-31.-r(915+i)*11.);
        let ang=(t*3.517+f*2.261).sin()*0.491;
        s.egg(a,X*0.091,Y*0.064,Z*0.189,iron,COAST,4);
        for side in [-1.,1.]{
            let n=X*(0.616*side);
            s.spline(a,a+n*0.443+Y*(0.218+0.218*ang),a+n*0.759+Y*(0.219+0.39*ang),
                     a+n+Y*(0.037+0.481*ang),0.051,0.008,iron,COAST,8,5);
        }
    }
}


// One shoaling swell strikes obliquely. A moving line of impacts feeds
// two raised sheets, bubble clusters and wind-carried ballistic droplets.
fn wave(s:&mut Model,c:&Take){
    let t=c.t;
    if t<2.021||t>4.624{return}
    let origin=12.244;
    let impact=|x:f32|2.864+0.056*x+0.018*(3.76*x).sin()+0.038*noise(x*3.,0.1);
    let strength=|x:f32| {
        let a=1.-sat(sq((x+0.126)/2.578));
        let b=1.-sat(sq((x-3.012)/1.93));
        (0.941*a*a+0.634*b*b+0.137+0.277*sq(1.-sat(sq((x+1.23)/0.751)))).min(1.101)*soft(-3.73,-2.41,x)*soft(4.52,3.19,x)
    };
    let energy=|x:f32|strength(x)*(0.719+0.316*noise(x*3.716,0.424)+0.153*noise(x*13.27,4.35));
    let start=|x:f32|0.623*energy(x)+0.177;
    let speed=|x:f32| 1.21+5.13*energy(x);
    let foam=rgb(0xfcf9df);let fizz=rgb(0xc9ece7);let teal=rgb(0x067f90);
    // An incoming face leans seaward at the foot and curls at the lip.
    s.surface(264,56,FOAM,|a,b|{
        let x=-3.41+7.83*a;
        let age=t-impact(x);
        let y=energy(x);
        let crest=(PI*b).sin().max(0.).powf(1.563);
        let height=(start(x)+0.396)*pulse(2.023,2.792,2.974,3.788,t)*soft(0.861,0.308,age);
        let turbulence=(noise(18.17*x+3.*b,t*1.283+b*8.4)-0.5)*0.132;
        let zz=-2.156+age.min(0.)*5.34+(b-0.5)*3.21+0.116*(x*5.).sin()+turbulence;
        let h=-0.414+height*crest*(1.+turbulence*0.93);
        let p=v(origin+x-c.travel,h,zz.min(-1.993));
        let tide=mix(rgb(0x127489),rgb(0x77ceca),b*0.77+crest*0.28);
        let pale=soft(0.756,0.999,crest+turbulence)*soft(0.01,0.618,y);
        (p,mix(tide,foam,pale*0.92))
    });
    for layer in 0..2 {
        let l=layer as f32;
        s.surface(302,42,FOAM,|a,b|{
            let x=-2.95+7.59*a;
            let age=t-impact(x)-0.038*l;
            let q=sat(age/1.09);
            let n=noise(11.77*x+0.74*b,2.189*b-t*0.49+l);
            let fine=noise(x*44.62+b,b*5.081+t*1.173+l);
            let fly=(speed(x)*q-8.64*q*q)*(1.-0.26*l);
            let k=(start(x)+fly+0.145*(fine-0.43)+0.112*(n-0.32))*
                  soft(-0.167,0.011,age)*soft(0.89,0.476,age);
            let y=-0.392+(k+0.389)*b;
            let sway=(noise(x*5.314,l+1.)-0.5)*0.92+0.217*x;
            let ruffle=(n-0.5)*0.131+(fine-0.5)*0.048;
            let p=v(origin+x-c.travel+(sway*q-1.306*q*q)*b+ruffle*0.453+0.128*x.sin()*sq(b)*sq(b),
                    y,-2.048+l*0.155+b*b*(0.196+0.373*sat(fly))+0.14*(x*3.597).sin()*b+ruffle);
            let head=soft(0.686,0.986,b+0.153*n);
            let flakes=soft(0.397,0.711,n*0.538+0.493*fine);
            let col=mix(teal,fizz,sat(0.12+0.29*b+0.232*flakes+0.311*head));
            (p,mix(col,foam,sat(head*0.911+flakes*0.312+0.126*l)))
        });
    }
    for i in 0..17721 {
        let j=i*17+7079;
        let cloud=i<418;
        let bubble=i<5440 && !cloud;
        let x=-2.75+7.08*r(j);
        let age=t-impact(x)-r(j+1)*if bubble{0.188}else{0.138};
        if age< -0.131 || age>0.987 {continue}
        let en=strength(x);
        if r(j+2)>en+0.246 {continue}
        let a=age.max(0.);
        let uq=(x*3.67).sin()*0.353+0.354*x;
        let dx=uq+(r(j+3)-0.563)*if bubble{2.47}else{5.627};
        let dz=if bubble{0.46+r(j+4)}else{0.143+3.746*r(j+4)};
        let sp=if bubble{0.627+0.427*r(j+5)}else{0.394+0.871*r(j+5)};
        let vel=speed(x)*sp;
        let drop=if bubble{8.21}else{6.48+2.3*r(j+6)};
        let h0=start(x)*(0.77+0.349*r(j+7));
        let h=h0+vel*a-drop*a*a+0.137*(r(j+8)-0.5);
        let p=v(origin+x-c.travel+dx*a-1.816*a*a,
                h*soft(-0.153,0.026,age),-1.937+dz*a+age.min(0.)*4.856+0.492*(r(j+9)-0.5));
        if p.y<0.245 || p.x < -4.6 || p.x>4.7{ continue }
        let speed=v(dx-3.632*a-4.161,vel-drop*2.*a,dz);
        let life=soft(-0.138,0.005,age)*soft(0.942,0.502,age);
        let rad=if cloud{0.111+0.169*r(j+10)}else if bubble{0.008+0.04*sq(r(j+10))}else{0.0029+0.0145*sq(sq(r(j+10)))};
        let g=(0.684+0.324*r(j+11))*life;
        let kind=if cloud{0}else if bubble{1}else if r(j+12)>0.966{3}else{2};
        s.particles.push(Spark{p,speed,size:rad,g,kind});
    }
    // Airborne salt catches the sun longer than the crest itself.
    for i in 0..1213 {
        let j=i*9+635004;
        let q=t-3.037-r(j)*0.367;
        if q<=0.||q>1.206{continue}
        let p=v(14.824+6.387*(r(j+1)-0.5)-c.travel-(0.383+1.837*r(j+2))*q,
            0.571+(1.184+6.217*r(j+3))*q-5.439*q*q,-1.688+q*(1.377+3.731*r(j+4)));
        if p.y<0.149 || p.x< -4.2 ||p.x>4.5 {continue}
        let speed=v(-4.996,1.184+6.217*r(j+3)-10.878*q,2.38);
        s.particles.push(Spark{p,speed,size:0.0026+0.005*sq(r(j+5)),
             g:soft(0.0,0.146,q)*soft(1.196,0.586,q),kind:if r(j+6)<0.2{3}else{2}})
    }
}
fn droplets(c:&Take,drops:&[Spark],z:&[Zed],rgb:&mut [V]) {
    let (w,h)=(c.w,c.h);
    for d in drops {
        let p=c.project(d.p);
        if p.z<=0.{continue}
        let radius=d.size*c.f*p.z;
        let r=radius.max(0.749);
        let vel=c.project(d.p+d.speed*0.00216)-p;
        let vel=if d.kind<2{vel*0.081}else{vel};
        let len=vel.len();
        let long=r+len*0.583;
        let u=vel/(len+0.0001);let thick=if d.kind==3{1.932}else{1.};
        let end=long*thick+1.;
        let ix=(p.x-end).max(0.) as usize;let ex=(p.x+end).min(w as f32) as usize;
        let iy=(p.y-end).max(0.) as usize;let ey=(p.y+end).min(h as f32) as usize;
        if ix>=ex||iy>=ey {continue}
        let g=d.g*sat(radius/r);
        for j in iy..ey{
            for i in ix..ex{
                let idx=j*w+i;
                if z[idx].depth>p.z+0.00013 {continue}
                let x=i as f32+0.5-p.x;let y=j as f32+0.5-p.y;
                let q=sq((x*u.x+y*u.y)/long)+sq((x*u.y-y*u.x)/r);
                if q>=thick*thick{continue}
                let alpha=g*match d.kind {
                    0=>0.141*sq(sat(1.-q)),
                    1=>0.392*sat(1.286-q*1.262),
                    2=>0.934*sat(1.244-q*1.237),
                    _=>sat(1.03-q),
                };
                let v=match d.kind{
                    0=>v(1.08,1.017,0.916),
                    1=>v(0.978,1.045,1.062),
                    2=>v(1.296,1.154,0.967)*(0.876+0.21*sat(-y/r+0.5)),
                    _=>v(2.68,2.103,1.018),
                };
                rgb[idx]=mix(rgb[idx],v,alpha);
                if d.kind==3{rgb[idx]=rgb[idx]+v*(0.232*g*sq(sat(1.-q*0.37)))}
            }
        }
    }
}

