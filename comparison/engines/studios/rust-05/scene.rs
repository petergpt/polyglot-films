// The Rose Court
// Parametric figure, costume, architecture and light. SI dimensions, +Y up,
// +Z toward the house. No state survives a frame.
use std::ops::{Add,Sub,Mul,Div,Neg,AddAssign};
use std::f32::consts::{PI,TAU};
const DEG:f32=PI/180.0;

#[derive(Copy,Clone,Default,Debug)]
struct V { x:f32,y:f32,z:f32 }
const fn v(x:f32,y:f32,z:f32)->V { V{x,y,z} }
const O:V=v(0.,0.,0.);
const X:V=v(1.,0.,0.);
const Y:V=v(0.,1.,0.);
const Z:V=v(0.,0.,1.);
const WHITE:V=v(1.,1.,1.);
impl Add for V { type Output=Self; fn add(self,r:V)->V { v(self.x+r.x,self.y+r.y,self.z+r.z) } }
impl AddAssign for V {fn add_assign(&mut self,r:V){*self=*self+r}}
impl Sub for V { type Output=Self; fn sub(self,r:V)->V { v(self.x-r.x,self.y-r.y,self.z-r.z) } }
impl Neg for V { type Output=Self; fn neg(self)->V { v(-self.x,-self.y,-self.z) } }
impl Mul<f32> for V { type Output=Self; fn mul(self,s:f32)->V { v(self.x*s,self.y*s,self.z*s) } }
impl Mul<V> for V { type Output=Self; fn mul(self,r:V)->V { v(self.x*r.x,self.y*r.y,self.z*r.z) } }
impl Div<f32> for V { type Output=Self; fn div(self,s:f32)->V { self*(1./s) } }
impl V {
    fn dot(self,r:V)->f32 { self.x*r.x+self.y*r.y+self.z*r.z }
    fn cross(self,r:V)->V { v(self.y*r.z-self.z*r.y,self.z*r.x-self.x*r.z,self.x*r.y-self.y*r.x) }
    fn sq(self)->f32 {self.dot(self)}
    fn len(self)->f32 {self.sq().sqrt()}
    fn unit(self)->V {self/self.len().max(1e-9)}
    fn mix(self,b:V,u:f32)->V {self+(b-self)*u}
    fn ry(self,a:f32)->V {let (s,c)=a.sin_cos();v(self.x*c+self.z*s,self.y,self.z*c-self.x*s)}
    fn rz(self,a:f32)->V {let (s,c)=a.sin_cos();v(self.x*c-self.y*s,self.y*c+self.x*s,self.z)}
    fn rx(self,a:f32)->V {let (s,c)=a.sin_cos();v(self.x,self.y*c-self.z*s,self.z*c+self.y*s)}
    fn max(self)->f32 {self.x.max(self.y).max(self.z)}
}
fn sat(x:f32)->f32 {x.clamp(0.,1.)}
fn mix(x:f32,y:f32,t:f32)->f32 {x+(y-x)*t}
fn smooth(t:f32)->f32 {let a=sat(t);a*a*(3.-2.*a)}
fn ss(a:f32,b:f32,t:f32)->f32 { smooth((t-a)/(b-a)) }
fn bell(x:f32)->f32 { (-x*x).exp() }
fn fract(x:f32)->f32 {x-x.floor()}
fn sq(x:f32)->f32 { x*x }
fn hash(mut n:u32)->u32 {
    n ^= n>>16; n=n.wrapping_mul(0x7feb352d);
    n ^= n>>15; n=n.wrapping_mul(0x846ca68b); n^(n>>16)
}
fn rnd(n:u32)->f32 {hash(n) as f32/4294967296.}
fn grain(x:i32,y:i32)->f32 {rnd((x as u32).wrapping_mul(152743).wrapping_add(y as u32))}
fn noise(x:f32,y:f32)->f32 {
    let i=x.floor() as i32; let j=y.floor() as i32;
    let a=smooth(fract(x));let b=smooth(fract(y));
    mix(mix(grain(i,j),grain(i+1,j),a),mix(grain(i,j+1),grain(i+1,j+1),a),b)
}
fn key(t:f32,keys:&[(f32,f32)])->f32 {
    for w in keys.windows(2) {
        if t<=w[1].0 {return mix(w[0].1,w[1].1,ss(w[0].0,w[1].0,t))}
    }
    keys.last().unwrap().1
}
fn cubic(a:V,b:V,c:V,d:V,t:f32)->V {
    let u=1.-t; a*(u*u*u)+b*(3.*u*u*t)+c*(3.*u*t*t)+d*(t*t*t)
}
// Cardinal spline over contour measurements.
fn spline(p:&[V],u:f32)->V {
    let f=sat(u)*(p.len()-1) as f32; let i=(f as usize).min(p.len()-2);
    let t=f-i as f32;
    let (a,b,c,d)=(p[i.saturating_sub(1)],p[i],p[i+1],p[(i+2).min(p.len()-1)]);
    b+((c-a)+((a*2.-b*5.+c*4.-d)+((b-c)*3.+d-a)*t)*t)*(0.5*t)
}
fn circle(a:f32)->V { let (s,c)=a.sin_cos(); v(s,0.,c) }
fn frame(axis:V)->(V,V) {
    let r=if axis.z.abs()<0.9 {Z} else {Y};
    let x=axis.cross(r).unit();(x,axis.cross(x))
}
#[derive(Clone,Copy)]
struct Basis {p:V,x:V,y:V,z:V}
impl Basis {
    fn new(p:V,a:f32,b:f32,c:f32)->Basis {
        let f=|q:V| q.rx(b).rz(c).ry(a);
        Basis{p,x:f(X),y:f(Y),z:f(Z)}
    }
    fn dir(self,q:V)->V {self.x*q.x+self.y*q.y+self.z*q.z}
    fn at(self,q:V)->V {self.p+self.dir(q)}
}

#[derive(Copy,Clone,PartialEq)]
enum Mat { Stone, Tile, Leaf, Velvet, Silk, Metal, Skin, Hair, Eye, Satin, Petal, Glint }
use Mat::*;
const GOLD:V=v(1.0,0.505,0.105);
const PALE:V=v(1.,0.79,0.39);
const SKIN:V=v(0.76,0.338,0.177);
const INK:V=v(0.017,0.006,0.009);
const RED:V=v(0.58,0.0058,0.016);
const WINE:V=v(0.22,0.0018,0.010);
#[derive(Copy,Clone)]
struct Vertex { p:V,n:V,c:V }
#[derive(Copy,Clone)]
struct Tri {a:u32,b:u32,c:u32,m:Mat}
struct Mesh {verts:Vec<Vertex>, tris:Vec<Tri>}
impl Mesh {
    fn new()->Mesh { Mesh{verts:Vec::with_capacity(260000),tris:Vec::with_capacity(420000)} }
    fn tri(&mut self,a:u32,b:u32,c:u32,m:Mat){self.tris.push(Tri{a,b,c,m});}
    fn quad(&mut self,a:V,b:V,c:V,d:V,col:V,m:Mat){
        let n=(b-a).cross(d-a).unit();
        let i=self.verts.len() as u32;
        for p in [a,b,c,d] {self.verts.push(Vertex{p,n,c:col});}
        self.tri(i,i+1,i+2,m);self.tri(i,i+2,i+3,m);
    }
    // Differentiated patches. Closed U seams share the tangent on both sides.
    fn patch(&mut self,w:usize,h:usize,closed:bool,m:Mat,f:impl Fn(f32,f32)->(V,V)){
        let k=self.verts.len();let rw=w+1;
        for j in 0..=h {
            for i in 0..=w {
                let (p,c)=f(i as f32/w as f32,j as f32/h as f32);
                self.verts.push(Vertex{p,n:O,c});
            }
        }
        for j in 0..=h {
            for i in 0..=w {
                let l=k+rw*j+i;
                let u0=if i==0 {if closed {l+w-1} else {l}} else {l-1};
                let u1=if i==w {if closed {l+1-w} else {l}} else {l+1};
                let v0=if j==0 {l} else {l-rw};
                let v1=if j==h {l} else {l+rw};
                let p=&self.verts;
                let n=(p[u1].p-p[u0].p).cross(p[v1].p-p[v0].p).unit();
                self.verts[l].n=n;
                if i<w && j<h {
                    let a=l as u32;let b=a+rw as u32;
                    self.tri(a,a+1,b,m);self.tri(b,a+1,b+1,m);
                }
            }
        }
    }
    fn surface(&mut self,w:usize,h:usize,m:Mat,c:V,f:impl Fn(f32,f32)->V){
        self.patch(w,h,true,m,|u,s|(f(TAU*u,s),c));
    }
    fn oval(&mut self,o:V,x:V,y:V,z:V,c:V,m:Mat,res:usize){
        self.surface(res,res/2,m,c,|a,b|{
            let (sy,cy)=((b-0.5)*(PI-0.0002)).sin_cos();
            let (sx,cx)=a.sin_cos();
            o+(x*sx+z*cx)*cy+y*sy
        });
    }
    fn ball(&mut self,o:V,r:V,c:V,m:Mat,res:usize){
        self.oval(o,X*r.x,Y*r.y,Z*r.z,c,m,res)
    }
    fn bead(&mut self,o:V,r:f32,c:V,m:Mat){self.ball(o,WHITE*r,c,m,8)}
    fn wire(&mut self,steps:usize,n:usize,m:Mat,c:V,f:impl Fn(f32)->(V,f32)){
        let mut rows=Vec::with_capacity(steps+1);
        let mut prev=O;
        for i in 0..=steps {
            let u=i as f32/steps as f32;
            let (p,r)=f(u);let d=(f(sat(u+0.001)).0-f(sat(u-0.001)).0).unit();
            let x=if i==0 {frame(d).0} else {(prev-d*d.dot(prev)).unit()};
            prev=x;rows.push((p,x*r,d.cross(x)*r));
        }
        self.surface(n,steps,m,c,|a,b| {
            let (p,x,y)=rows[(b*steps as f32).round() as usize];
            let (s,c)=a.sin_cos();p+x*s+y*c
        })
    }
    fn line(&mut self,steps:usize,r:f32,col:V,m:Mat,f:impl Fn(f32)->V){
        self.wire(steps,6,m,col,|u|(f(u),r));
    }
    fn block(&mut self,p:V,r:V,c:V,m:Mat){
        let (x,y,z)=(X*r.x,Y*r.y,Z*r.z);
        for (d,a,b) in [(x,y,z),(y,z,x),(z,x,y)] {
            for s in [-1.,1.] {
                let o=p+d*s;
                self.quad(o-a-b,o+a-b,o+a+b,o-a+b,c,m);
            }
        }
    }
}

// Rasterizer. Reciprocal Z and two barycentric weights are retained for
// deferred shading. The same triangle setup draws the mirror and sunlight.
#[derive(Clone,Copy)]
struct Camera { eye:V,ex:V,ey:V,ez:V,w:f32,h:f32,f:f32,focus:f32 }
impl Camera {
    fn new(w:usize,h:usize,t:f32)->Camera {
        let lift=ss(0.38,2.76,t)*ss(5.55,3.82,t);
        let orbit=mix(-0.102,0.069,ss(-0.62,6.36,t))+0.093*(t*0.81-0.6).sin();
        let radius=6.02-0.52*lift-0.26*ss(4.6,6.4,t);
        let eye=circle(orbit)*radius+Y*(0.62+1.24*lift+0.13*(t*1.1).sin());
        let above=ss(-0.16,1.02,t)*ss(5.76,4.47,t);
        let aim=Y*(0.813+0.133*above+0.008*(t*2.1).sin());
        let ez=(aim-eye).unit();let ex=ez.cross(Y).unit();let ey=ex.cross(ez);
        let focus=(aim-eye).len();
        let f=h as f32*focus/(2.34+0.3*above-0.038*lift);
        Camera{eye,ex,ey,ez,w:w as f32,h:h as f32,f,focus}
    }
    fn project(self,p:V)->V {
        let d=p-self.eye;let z=1./d.dot(self.ez);
        v(0.5*self.w+self.f*z*d.dot(self.ex),0.5*self.h-self.f*z*d.dot(self.ey),z)
    }
    fn reflect(self)->Self {
        let m=v(1.,-1.,1.);
        Camera{eye:self.eye*m,ex:self.ex*m,ey:self.ey*m,ez:self.ez*m,..self}
    }
    fn ray(self,x:f32,y:f32)->V {
        self.ez+(self.ex*(x-0.5*self.w)-self.ey*(y-0.5*self.h))/self.f
    }
}
#[derive(Copy,Clone,Default)]
struct Hit { z:f32,id:u32,b:f32,c:f32 }
fn raster<const SUN:bool>(mesh:&Mesh,pts:&[V],buf:&mut [Hit],w:usize,y0:usize) {
    let w0=w as i32;let h0=(buf.len()/w+y0) as i32;
    for (i,tri) in mesh.tris.iter().enumerate() {
        let (a,b,c)=(pts[tri.a as usize],pts[tri.b as usize],pts[tri.c as usize]);
        if !SUN && (a.z<=0. || b.z<=0. || c.z<=0.) {continue;}
        if SUN && tri.m==Glint {continue;}
        let x0=a.x.min(b.x).min(c.x).ceil() as i32;
        let x1=(a.x.max(b.x).max(c.x).floor() as i32).min(w0-1);
        if x1<x0 || x1<0 {continue}
        let x0=x0.max(0);
        let top=(a.y.min(b.y).min(c.y).ceil() as i32).max(y0 as i32);
        let bottom=(a.y.max(b.y).max(c.y).floor() as i32).min(h0-1);
        if bottom<top {continue}
        let u=b-a;let d=c-a;
        let det=u.x*d.y-d.x*u.y;
        if det.abs()<1e-6 {continue}
        let inv=1./det;
        let (bx,by,cx,cy)=(d.y*inv,-d.x*inv,-u.y*inv,u.x*inv);
        let p=(x0 as f32-a.x)*bx;let q=(x0 as f32-a.x)*cx;
        for y in top..=bottom {
            let j=(y as usize-y0)*w;
            let row=&mut buf[(j+x0 as usize)..=(j+x1 as usize)];
            let y=y as f32-a.y;
            let b0=p+by*y;let c0=q+cy*y;
            for (x,hit) in row.iter_mut().enumerate(){
                let b=b0+x as f32*bx;let c=c0+x as f32*cx;
                if b.min(c).min(1.-b-c) >= -1e-5 {
                    let z=a.z+u.z*b+d.z*c;
                    if z>hit.z {
                        if SUN {hit.z=z;} else {
                            *hit=Hit{z,id:i as u32,b,c};
                        }
                    }
                }
            }
        }
    }
}
struct Sun { d:V,x:V,y:V,o:V,res:usize,depth:Vec<f32> }
impl Sun {
    fn build(mesh:&Mesh,final_pass:bool)->Sun {
        let d=v(-0.86,0.801,-0.655).unit();
        let x=d.cross(Y).unit();let y=x.cross(d);
        let res=if final_pass {2560} else {1280};
        let f=res as f32/14.0;
        let mut s=Sun{d,x:x*f,y:y*f,o:v(0.,1.,-3.6),res,depth:Vec::new()};
        let pts:Vec<V>=mesh.verts.iter().map(|v|s.at(v.p)).collect();
        let mut z=vec![Hit::default();res*res];
        raster::<true>(mesh,&pts,&mut z,res,0);
        s.depth=z.iter().map(|p|p.z).collect();
        s
    }
    fn at(&self,p:V)->V {
        let a=p-self.o;let c=self.res as f32*0.5;
        v(c+self.x.dot(a),c+self.y.dot(a),16.+self.d.dot(a))
    }
    fn test(&self,p:V,n:f32)->f32 {
        let a=self.at(p);
        let r=self.res;
        if a.x<1. || a.y<1. || a.x>=(r-2) as f32 || a.y>=(r-2) as f32 {
            return 0.42+0.4*n;
        }
        let x=a.x as usize;let y=a.y as usize;
        let u=a.x-x as f32;let v=a.y-y as f32;
        let z=a.z+(6.+17.*(1.-n))/r as f32;
        let mut k=0.;
        for j in 0..4 {
            let i=(y+j-1)*r+x;
            let b=&self.depth[i-1..i+3];
            let sample=|s:f32| if s<=z {1.} else {0.};
            let t=sample(b[0])*(1.-u)+sample(b[1])+sample(b[2])+sample(b[3])*u;
            k+=t*if j==0 {1.-v} else if j==3 {v} else {1.};
        }
        k/9.
    }
}
// Two interlocked squares form a khatam star. The grout, inset enamel
// and surrounding smaller rosettes are continuous across adjacent stones.
fn zellij(x:f32,y:f32,k:f32)->V {
    let u=(fract(x)-0.5).abs();let v0=(fract(y)-0.5).abs();
    let a=u.max(v0);let b=(u+v0)*0.707107;
    let r=a.min(b);let s=a.max(b);
    let h=grain(x.floor() as i32,y.floor() as i32);
    let amber=v(0.69,0.433,0.185);
    let jade=v(0.032,0.257,0.235);
    let cobalt=v(0.018,0.070,0.119);
    let mut c;
    if r<0.304 {
        c=if s<0.195 {jade} else {cobalt*0.64};
        if (s-0.208).abs()<0.025 || (r-0.286).abs()<0.014 {c=amber}
        if r<0.085 {c=amber*0.82}
    } else if s<0.495 {
        c=if (a-b).abs()<0.035 {amber*0.84} else {jade*0.9}
    } else {
        let j=(0.5-u).max(0.5-v0).min((1.-u-v0)*0.707107);
        c=if j<0.11 {cobalt} else if j<0.13 {amber} else {jade*0.55};
    }
    if a>0.491 {c*=0.57}
    c*(0.78+0.38*h)*k
}
impl std::ops::MulAssign<f32> for V {fn mul_assign(&mut self,r:f32){*self=*self*r}}
struct Lighting<'a> {sun:&'a Sun,cam:Camera,time:f32}
fn sky(dir:V)->V {
    let beam=ss(-0.05,0.64,-dir.x);
    v(3.84,3.18,1.69).mix(v(0.22,0.635,0.86),sat(0.19+dir.y*2.15))+
        v(3.28,2.03,0.76)*beam*(0.96-0.75*dir.y)
}
fn pow5(x:f32)->f32 {x*x*x*x*x}
impl Lighting<'_> {
    fn surface(&self,mut c:V,m:Mat,p:V,mut n:V,mirror:bool)->V {
        let e=(self.cam.eye-p).unit();
        if n.dot(e)<0. {n=-n;}
        let ndl=n.dot(self.sun.d);
        let ndv=sat(n.dot(e));
        let rim=pow5(1.-ndv);
        let key=if ndl < -0.19 && m==Stone {0.} else {self.sun.test(p,ndl.abs())};
        let h=(self.sun.d+e).unit();
        let spec=sat(h.dot(n));
        let broad=sat(n.dot(v(0.49,0.66,0.568)));
        let bounce=sat(n.dot(v(-0.51,0.03,0.86)));
        let warm=v(1.,0.722,0.432);
        let cream=v(1.,0.84,0.619);
        let cool=v(0.259,0.397,0.505);
        let direct=warm*(2.88*key*ndl.max(0.));
        let glossy=spec*spec;
        let glossy=glossy*glossy;
        let g16=glossy*glossy*glossy*glossy;
        let g64=g16*g16*g16*g16;
        let mut color=match m {
            Stone|Tile=>{
                let u=p.x+p.z*0.857;
                let w=p.y+p.z*0.231;
                if m==Tile {
                    c=zellij((p.x+p.z)*3.7,p.y*3.7,1.);
                }
                let tex=0.825+0.19*noise(u*7.,w*7.)+0.13*noise(u*79.,w*79.)-0.064*noise(u*2.,w*2.);
                let occlusion=0.52+0.48*ss(0.,0.57,p.y);
                let amb=(cool*(0.29+0.19*n.y)+cream*(0.026+0.049*broad+0.024*bounce))*occlusion;
                (c*tex)*(amb+direct)+cream*(g16*key*0.079+rim*0.023)
            }
            Leaf=> {
                let trans=0.12+0.39*ndl.abs()+0.14*n.y;
                c*(cream*(trans+0.27*broad)+warm*(key*(0.55+1.62*ndl.abs())))
            }
            Velvet|Silk|Satin|Petal=>{
                let velvet=m==Velvet;
                let silk=m==Silk;
                let petal=m==Petal;
                let hem=if p.y<0.38 {0.56+0.44*ss(0.,0.38,p.y)} else {1.};
                let amb=cool*(0.50+0.29*n.y)+cream*(0.23+0.42*broad+0.27*bounce);
                let trans=key*(0.17-ndl).max(0.)*if petal {1.8} else {0.43};
                let cloth=c*(amb+direct+v(1.,0.28,0.11)*trans)*hem;
                let sheen=if velvet {0.16} else if silk {0.47} else {0.81};
                let r=(1.-ndv)*(1.-ndv);
                cloth+(v(1.,0.149,0.089)*(0.055*r+0.142*rim+0.016*broad*broad)+
                    warm*((0.31*g16+0.73*g64)*key+0.18*r*key)+v(0.246,0.063,0.084)*sq(broad)*0.09)*sheen
            }
            Metal=>{
                let reflection=n*(2.*ndv)-e;
                let skyshine=ss(-0.14,0.27,reflection.y);
                let strip=sq(ss(0.73,0.98,(reflection.x*0.82-reflection.z*0.55).abs()));
                c*(v(0.21,0.181,0.16)+cream*(0.48*broad+0.95*skyshine+0.44*bounce+strip*1.8)+
                    warm*(key*(1.4*ndl.max(0.)+0.58*rim)))+PALE*(6.*g64*key+sq(strip)*0.48+rim*0.28)
            }
            Skin=> {
                let blush=ss(0.65,-0.39,ndl);
                let portrait=sat(n.dot(v(-0.701,0.437,0.563)));
                let fill=cool*(0.29+0.16*n.y)+cream*(0.231+0.396*broad+0.149*bounce)
                    +v(1.14,0.891,0.679)*(portrait*0.667);
                let light=fill+warm*((ndl+0.21).max(0.)*1.49*key);
                c*light+v(1.,0.165,0.063)*(key*blush*0.082+rim*0.11)+cream*((0.124*g16+0.231*g64)*key+0.03*sq(broad))
            }
            Hair=>{
                let gleam=sq(ss(0.68,0.994,broad));
                c*(direct+cream*(0.48+0.37*broad))+cream*(key*(g16*0.24+rim*0.13)+gleam*0.044+rim*0.016)
            }
            Eye=>c*(v(0.65,0.73,0.87)+cream*(0.46*broad+0.31*bounce)+direct*0.34),
            Glint=>c*3.5,
        };
        let depth=(self.cam.focus-(p-self.cam.eye).dot(self.cam.ez)).abs();
        let haze=sat(0.0038*depth+0.000815*depth*depth).min(0.80);
        let left=ss(0.06,0.57,-p.x/(1.8+(-p.z).max(0.)));
        color=color.mix(v(0.81,0.675,0.517)+v(1.15,0.573,0.171)*left,haze);
        if (p-self.cam.eye).dot(self.cam.ez)>self.cam.focus+0.45 {
            let ray=e*(self.cam.focus/e.dot(-self.cam.ez));
            let q=ray.x+0.944*ray.y;
            let shaft=bell((q-0.84)/0.76)*(0.57+0.38*noise(q*4.41,2.)+0.19*noise(q*14.1,3.));
            let halo=bell((ray.x-1.64)/1.14)*bell((ray.y+0.79)/1.08);
            color+=v(1.,0.616,0.243)*(shaft*0.134+halo*0.216)*ss(0.42,5.8,depth);
        }
        color*(if mirror {0.84} else {1.})
    }
    fn hit(&self,mesh:&Mesh,pts:&[V],a:Hit,mirror:bool)->V {
        let tri=mesh.tris[a.id as usize];
        let (i,j,k)=(tri.a as usize,tri.b as usize,tri.c as usize);
        let (p,q,r)=(mesh.verts[i],mesh.verts[j],mesh.verts[k]);
        let inv=1./a.z;
        let b=pts[j].z*a.b*inv;let c=pts[k].z*a.c*inv;let u=1.-b-c;
        self.surface(p.c*u+q.c*b+r.c*c,tri.m,p.p*u+q.p*b+r.p*c,(p.n*u+q.n*b+r.n*c).unit(),mirror)
    }
}

struct Mirror {w:usize,y0:usize,h:usize,pix:Vec<V>}
impl Mirror {
    fn new(mesh:&Mesh,sun:&Sun,cam:Camera,t:f32)->Mirror {
        let cam=cam.reflect();
        let w=cam.w as usize;let h=cam.h as usize;
        let y0=((cam.h*0.5+cam.f*cam.ez.y/cam.ey.y-cam.h*0.07) as usize).min(h-1);
        let pts:Vec<V>=mesh.verts.iter().map(|p|cam.project(p.p)-v(0.5,0.5,0.)).collect();
        let mut buf=vec![Hit::default();(h-y0)*w];
        raster::<false>(mesh,&pts,&mut buf,w,y0);
        let light=Lighting{sun,cam,time:t};
        let mut pix=Vec::with_capacity(buf.len());
        for (i,a) in buf.into_iter().enumerate() {
            let x=(i%w) as f32+0.5;let y=(i/w+y0) as f32+0.5;
            let c=if a.z>0. {light.hit(mesh,&pts,a,true)} else {sky(cam.ray(x,y))};
            pix.push(c);
        }
        Mirror{w,h,y0,pix}
    }
    fn get(&self,x:f32,y:f32)->V {
        let x=x.clamp(0.,(self.w-2) as f32);
        let y=y.clamp(self.y0 as f32,(self.h-2).max(self.y0) as f32);
        let i=x as usize+(y as usize-self.y0)*self.w;
        let u=fract(x);let v=fract(y);
        let j=(i+self.w).min(self.pix.len()-2);
        self.pix[i].mix(self.pix[i+1],u).mix(self.pix[j].mix(self.pix[j+1],u),v)
    }
}
// Surface gradient of short gravity waves, plus separate ring packets at
// each weight transfer. The mirror sample and enamel below shear oppositely.
fn water(p:V,dir:V,x:f32,y:f32,light:&Lighting,mirror:&Mirror)->V {
    let t=light.time;
    let r=(p.x*p.x+p.z*p.z).sqrt().max(0.001);
    let mut dr=0.;
    for beat in [-0.48,0.26,1.33,1.71,2.33,2.98,3.65,4.32,4.68,5.54] {
        let age=t-beat;
        if age>0. && age<3.6 {
            let q=r-0.64*age;
            if q.abs()<0.46 {
                let env=ss(0.,0.09,age)*ss(3.6,1.25,age)*ss(0.,0.10,r);
                dr+=env*(q*61.-age*1.57).cos()*bell(q/(0.134+0.037*age))*(0.038/(0.69+r));
            }
        }
    }
    let waves=(p.x*32.7+p.z*41.3-2.74*t+0.92*(6.*p.z+t).sin()).sin();
    let cross=(17.4*p.z-p.x*14.7+t*2.1).sin();
    let gust=noise(p.x*8.+0.18*t,p.z*10.-0.43*t)-0.5;
    let nx=dr*p.x/r+0.0027*waves+0.0021*cross+0.017*gust;
    let nz=dr*p.z/r+0.004*waves-0.0037*cross+0.014*gust;
    let no=v(nx,1.,nz).unit();
    let n=light.sun.d.dot(no);
    let sun=light.sun.test(p,n);
    let e=-dir.unit();
    let f=sat(e.dot(no));
    let k=mirror.h as f32;
    let dx=(0.58*nx+0.12*nz)*k; let dy=(0.57*nz+0.21*nx)*k;
    let refl=mirror.get(x+dx,y+dy);
    let floor_x=p.x+nx*0.054;let floor_z=p.z+nz*0.088;
    let tx=(floor_x+floor_z)*1.72+0.5;let tz=(floor_z-floor_x)*1.72+0.5;
    let grout=ss(0.002,0.019,fract(tx).min(1.-fract(tx)).min(fract(tz).min(1.-fract(tz))));
    let tiles=zellij(tx,tz,0.82).mix(v(0.069,0.122,0.126),0.38);
    let far=ss(2.5,8.6,r);
    let base=(tiles*(0.54+0.46*grout)).mix(v(0.066,0.132,0.14),far);
    let caustic=sq(ss(0.39,1.,waves*0.57+cross*0.38+gust*0.71));
    let wet=base*(v(0.087,0.193,0.262)+v(0.893,0.826,0.485)*(sun*(1.+0.586*caustic)));
    let contact=0.24+0.76*ss(0.,0.221,r);
    let glint=sq(ss(0.024,0.050,nx.abs()+nz.abs()*0.86+0.012*cross))*(0.55+0.45*waves);
    let fresnel=0.221+0.541*pow5(1.-f)+0.085*far+0.128*ss(1.38,0.38,r);
    let sheen=v(0.018,0.108,0.151)*(0.31+far*0.16);
    (wet+sheen).mix(refl,fresnel)*contact+v(1.,0.734,0.39)*(glint*(0.32+sun*2.68)+sun*0.011)
}
fn render_view(mesh:&Mesh,cam:Camera,sun:&Sun,t:f32,aa:usize)->(Vec<V>,Vec<f32>) {
    let w=cam.w as usize;let h=cam.h as usize;
    let mir=Mirror::new(mesh,sun,cam,t);
    let light=Lighting{sun,cam,time:t};
    let af=aa as f32;
    let pts:Vec<V>=mesh.verts.iter().map(|a|{
        let p=cam.project(a.p);v(p.x*af-0.5,p.y*af-0.5,p.z)
    }).collect();
    let mut image=vec![O;w*h];
    let mut depth=vec![1e3;w*h];
    let mut motion=if aa>1 {vec![O;w*h]} else {Vec::new()};
    let trail:Vec<V>=if aa>1 {
        let mut next=Mesh::new();
        animate(&mut next,t+1./169.);
        next.verts.iter().zip(mesh.verts.iter()).map(|(a,b)| {
            let d=cam.project(a.p)-cam.project(b.p);
            v(d.x,d.y,0.)
        }).collect()
    } else { Vec::new() };
    let strip=if aa==1 {h} else {240};
    for y0 in (0..h).step_by(strip) {
        let nr=(h-y0).min(strip);
        let mut buf=vec![Hit::default();w*nr*aa*aa];
        raster::<false>(mesh,&pts,&mut buf,w*aa,y0*aa);
        for y in 0..nr {for x in 0..w {
            let mut color=O;let mut nearest:f32=1000.;
            for yy in 0..aa { for xx in 0..aa {
                let a=buf[(y*aa+yy)*w*aa+x*aa+xx];
                let u=x as f32+(xx as f32+0.5)/af;let v=(y0+y) as f32+(yy as f32+0.5)/af;
                let ray=cam.ray(u,v);
                let floor_z=-ray.y/cam.eye.y;
                if a.z>floor_z.max(0.) {
                    color+=light.hit(mesh,&pts,a,false);
                    if aa>1 {
                        let tri=mesh.tris[a.id as usize];
                        let i=tri.a as usize;
                        if i<trail.len(){
                            let vel=trail[i]*(1.-a.b-a.c)+trail[tri.b as usize]*a.b+trail[tri.c as usize]*a.c;
                            motion[(y+y0)*w+x]+=vel*0.25;
                        }
                    }
                    nearest=nearest.min(1./a.z);
                } else if floor_z>0.037 {
                    color+=water(cam.eye+ray/floor_z,ray,u-0.5,v-0.5,&light,&mir);
                    nearest=nearest.min(1./floor_z);
                } else { color+=sky(ray); }
            }}
            let i=(y+y0)*w+x;
            image[i]=color/(af*af);
            depth[i]=nearest;
        }}
    }
    if aa>1 {exposure(&mut image,&motion,w,h);}
    (image,depth)
}
// A small split-radius circle of confusion, then a wide low-frequency halo.
fn soften(pix:&mut [V],depth:&[f32],w:usize,h:usize,focus:f32) {
    let mut b=vec![O;w*h];
    let f=h as f32/1080.;
    {
        let (src,dst,j,axis)=(&*pix,&mut b[..],1,w);
        for i in 0..w*h {
            let dist=(depth[i]-focus).abs();
            let r=(3.25*ss(0.56,9.4,dist)+0.58*ss(0.18,2.5,dist))*f;
            let x=i%axis;let n=r.ceil() as usize;
            let mut a=src[i];let mut sum=1.;
            for u in 1..=n {
                let weight=sat(1.+r-u as f32);
                if x>=u && (depth[i-u*j]-focus).abs()>0.59 {a+=src[i-u*j]*weight;sum+=weight;}
                if x+u<axis && (depth[i+u*j]-focus).abs()>0.59 {a+=src[i+u*j]*weight;sum+=weight;}
            }
            dst[i]=a/sum;
        }
    }
    for i in 0..w*h {
        let dist=(depth[i]-focus).abs();
        let r=(3.25*ss(0.56,9.4,dist)+0.58*ss(0.18,2.5,dist))*f;
        let y=i/w;let n=r.ceil() as usize;
        let mut a=b[i];let mut sum=1.;
        for u in 1..=n {
            let weight=sat(1.+r-u as f32);
            if y>=u && (depth[i-u*w]-focus).abs()>0.59 {a+=b[i-u*w]*weight;sum+=weight;}
            if y+u<h && (depth[i+u*w]-focus).abs()>0.59 {a+=b[i+u*w]*weight;sum+=weight;}
        }
        pix[i]=a/sum;
    }
}
fn grade(q:f32,d:f32)->u8 {
    let a=(q-0.0085).max(0.);
    let s=(a*(1.45*a+0.63))/(a*(1.35*a+1.07)+0.356);
    (s.sqrt()*255.+d) as u8
}
fn finish(mut pix:Vec<V>,d:Vec<f32>,cam:Camera,t:f32,rgb:&mut [u8]){
    let w=cam.w as usize;let h=cam.h as usize;
    soften(&mut pix,&d,w,h,cam.focus);
    pollen(&mut pix,&d,cam,t);
    let nw=(w+7)/8;let nh=(h+7)/8;
    let mut a=vec![O;nw*nh];let mut b=a.clone();
    for y in 0..h {for x in 0..w {
        let c=pix[y*w+x];
        a[(y/8)*nw+x/8]+=c*(ss(0.64,2.1,c.max())/64.);
    }}
    for r in [2,3,4] {
        for y in 0..nh {for x in 0..nw {
            let mut l=O;
            for i in x.saturating_sub(r)..=(x+r).min(nw-1) {l+=a[y*nw+i]}
            b[y*nw+x]=l/(2*r+1) as f32;
        }}
        for y in 0..nh {for x in 0..nw {
            let mut l=O;
            for i in y.saturating_sub(r)..=(y+r).min(nh-1) {l+=b[i*nw+x]}
            a[y*nw+x]=l/(2*r+1) as f32;
        }}
    }
    for y in 0..h {for x in 0..w {
        let i=y*w+x;
        let u=x as f32/cam.w-0.5;let v0=y as f32/cam.h-0.5;
        let vig=1.04-0.76*u*u-0.53*v0*v0;
        let f=(x as f32*0.125-0.5).max(0.);let g=(y as f32*0.125-0.5).max(0.);
        let k=f as usize+(g as usize)*nw;
        let h0=(k+nw).min(a.len()-1);
        let glow=a[k].mix(a[(k+1).min(a.len()-1)],fract(f))
            .mix(a[h0].mix(a[(h0+1).min(a.len()-1)],fract(f)),fract(g));
        let veil=0.66+0.34*ss(0.4,1.8,(d[i]-cam.focus).abs());
        let color=(pix[i]+glow*v(0.134,0.099,0.068)*veil)*vig;
        let grain=1.59*(rnd((i as u32).wrapping_add((t*285906.1) as u32))-0.5)+0.5;
        rgb[i*3]=grade(color.x,grain);rgb[i*3+1]=grade(color.y,grain);rgb[i*3+2]=grade(color.z,grain);
    }}
}
// Court of alternating limestone and terracotta archivolts.
const IVORY:V=v(0.87,0.678,0.421);
const CLAY:V=v(0.53,0.112,0.049);
const AZURE:V=v(0.039,0.143,0.171);
fn column(mesh:&mut Mesh,o:V,near:bool){
    let n=if near {40} else {18};
    let lathe=|mesh:&mut Mesh,y1:f32,y2:f32,r1:f32,r2:f32,c:V,m:Mat|{
        mesh.patch(n,1,true,m,|u,s|{
            let d=circle(u*TAU);
            (o+Y*mix(y1,y2,s)+d*mix(r1,r2,s),c)
        })
    };
    mesh.block(o+Y*0.092,v(0.252,0.092,0.252),AZURE,Tile);
    mesh.block(o+Y*0.197,v(0.259,0.027,0.259),IVORY*0.84,Stone);
    let profile=[
        (0.224,0.234),(0.245,0.235),(0.27,0.21),(0.271,0.179),(0.303,0.168),
        (0.337,0.188),(0.36,0.165),(0.388,0.153),(1.355,0.133),(1.373,0.155),
        (1.417,0.161),(1.438,0.146),(1.466,0.153),(1.5,0.182),
        (1.526,0.189),(1.564,0.221),(1.595,0.243),(1.628,0.253)
    ];
    for (k,p) in profile.windows(2).enumerate() {
        let (c,m)=match k {
            0|5|10|14=>(GOLD*0.83,Metal),4|9=>(AZURE,Stone),
            _=>(IVORY*(if k==7 {1.15} else {0.88}),Stone)
        };
        lathe(mesh,p[0].0,p[1].0,p[0].1,p[1].1,c,m);
    }
    if near {
        for j in 0..14 {
            let a=TAU*j as f32/14.;
            mesh.patch(5,3,false,Stone,|u,b|{
                let d=circle(a+0.30*(u-0.5));
                (o+d*(mix(0.154,0.134,b)+0.013*(u*PI).sin())+Y*mix(0.388,1.355,b),IVORY*1.08)
            });
            for k in 0..2 {
                let dr=circle(a+k as f32*0.19);
                let h=1.482+k as f32*0.086;
                mesh.oval(o+dr*(0.173+k as f32*0.054)+Y*h,dr.cross(Y)*0.038,Y*0.066+dr*0.041,dr*0.027,IVORY,Stone,8);
            }
        }
    }
    mesh.block(o+Y*1.639,v(0.265,0.024,0.265),IVORY,Stone);
    mesh.block(o+Y*1.676,v(0.287,0.013,0.287),GOLD*0.73,Metal);
    mesh.block(o+Y*1.724,v(0.322,0.035,0.307),IVORY,Stone);
    mesh.block(o+Y*1.769,v(0.409,0.021,0.289),IVORY*0.76,Stone);
    mesh.block(o+Y*1.794,v(0.442,0.015,0.286),IVORY,Stone);
}
fn arch(mesh:&mut Mesh,origin:V,right:V,r:f32,close:bool) {
    let front=right.cross(Y);let cy=2.036;
    let center=origin+Y*cy;
    let angle: f32=0.168;
    let height=1.759;
    let ring=|a:f32,q:f32,z:f32|center+(right*a.cos()+Y*a.sin())*q+front*z;
    let n=31;
    let steps=if close {3} else {2};
    let outer=r+0.294;
    for j in 0..n {
        let c=if j%2==0 {CLAY} else {IVORY*1.15};
        let c=c*(0.88+0.20*rnd(j as u32+15));
        let a0=-angle+(PI+angle*2.)*(j as f32)/n as f32;
        let a1=-angle+(PI+angle*2.)*(j as f32+1.)/n as f32;
        let zf=0.212+0.017*rnd(14+j as u32);
        for k in 0..steps {
            let u=mix(a0,a1,k as f32/steps as f32);
            let w=mix(a0,a1,(k+1) as f32/steps as f32);
            let tile=|mesh:&mut Mesh,r1:f32,r2:f32,z1:f32,z2:f32,col:V,mat:Mat|{
                mesh.quad(ring(u,r1,z1),ring(w,r1,z1),ring(w,r2,z2),ring(u,r2,z2),col,mat)
            };
            tile(mesh,r,outer,zf,zf,c,Stone);
            tile(mesh,r,r,-0.225,zf,c*0.94,Stone);
            tile(mesh,r-0.025,r,0.225,0.225,IVORY*0.77,Stone);
            tile(mesh,r-0.025,r-0.025,0.17,0.225,GOLD*0.51,Metal);
            tile(mesh,outer-0.022,outer,zf+0.01,zf+0.01,GOLD*0.81,Metal);
            tile(mesh,outer,outer+0.065,zf,zf+0.015,IVORY,Stone);
            tile(mesh,outer+0.063,outer+0.081,zf+0.013,zf,CLAY,Stone);
            tile(mesh,outer+0.078,outer+0.105,zf,zf-0.06,IVORY,Stone);
            let p=ring(u,outer+0.096,0.127);let q=ring(w,outer+0.096,0.127);
            mesh.quad(p,q,v(q.x,5.55,q.z),v(p.x,5.55,p.z),IVORY*0.93,Stone);
            if close && k==0 {
                let d=0.0047;
                mesh.quad(ring(u,r,0.246),ring(u+d,r,0.246),ring(u+d,outer,0.246),ring(u,outer,0.246),IVORY*0.48,Stone);
                mesh.quad(ring(u,r-0.002,-0.224),ring(u+d,r-0.002,-0.224),ring(u+d,r-0.002,0.213),ring(u,r-0.002,0.213),IVORY*0.48,Stone);
            }
        }
    }
    let width=r+0.397;
    let frieze=|mesh:&mut Mesh,y1:f32,y2:f32,z:f32,c:V,m:Mat|{
        let p=origin+front*z+Y*y1;
        mesh.quad(p-right*width,p+right*width,p+right*width+Y*(y2-y1),p-right*width+Y*(y2-y1),c,m)
    };
    frieze(mesh,cy+outer+0.14,cy+outer+0.36,0.164,AZURE,Tile);
    frieze(mesh,cy+outer+0.35,cy+outer+0.40,0.18,IVORY,Stone);
    frieze(mesh,cy+outer+0.1,cy+outer+0.14,0.17,GOLD,Metal);
    for s in [-1.,1.] {
        let p=origin+right*(s*width);
        let w=0.142;
        let q=p+front*0.124;
        mesh.quad(q-w*right+Y*height,q+w*right+Y*height,q+w*right+Y*5.,q-w*right+Y*5.,IVORY,Stone);
        if close {
            let o=p+Y*3.08+front*0.185;
            mesh.oval(o,right*0.246,Y*0.246,front*0.028,CLAY*0.52,Stone,24);
            mesh.oval(o+front*0.022,right*0.219,Y*0.219,front*0.018,AZURE,Tile,24);
            for j in 0..12 {
                let a=TAU*(j as f32)/12.;
                let d=right*a.cos()+Y*a.sin();
                let e=right*(-a.sin())+Y*a.cos();
                mesh.quad(o+front*0.044+d*0.034,o+front*0.044+d*0.117+e*0.028,o+front*0.044+d*0.194,o+front*0.044+d*0.117-e*0.028,GOLD,Metal);
            }
        }
    }
}
impl Mul<V> for f32 {type Output=V;fn mul(self,r:V)->V {r*self}}
fn garden(mesh:&mut Mesh,t:f32){
    parterre(mesh,t);
    for j in -4..=4 {
        let x=j as f32*2.1;
        let p=v(x,0.,-19.7-rnd((j+5) as u32)*3.);
        let h=1.37+2.67*rnd((j+9) as u32);
        mesh.block(p+Y*(h*0.5),v(1.03,h*0.5,1.7),IVORY,Stone);
        mesh.ball(p+Y*h,v(1.05,0.78,1.05),AZURE,Stone,18);
        mesh.block(p+Y*h,v(1.11,0.067,1.79),IVORY,Stone);
        mesh.block(p+Y*(h-0.179),v(1.07,0.064,1.77),GOLD*0.78,Metal);
        for k in -1..=1 {
            let o=p+X*(0.546*k as f32)+Z*1.705;
            let roof=h*0.63;
            mesh.quad(o-X*0.17+Y*0.175,o+X*0.17+Y*0.175,o+X*0.17+Y*roof,o-X*0.17+Y*roof,AZURE*0.47,Stone);
            mesh.ball(o+Y*roof,v(0.173,0.231,0.014),AZURE*0.48,Stone,12);
        }
        mesh.line(2,0.05,GOLD,Metal,|u|p+Y*(h+0.68+u*0.48));
    }
}
fn court(mesh:&mut Mesh,t:f32) {
    let w=3.78;
    for j in 0..5 {
        let z= -2.96-j as f32*3.22;
        let count=if j<2 {1} else {2};
        for k in -count..=count {
            arch(mesh,v(k as f32*w,0.,z),X,w*0.5-0.397,j<2);
        }
        for k in -count-1..=count {
            column(mesh,v((k as f32+0.5)*w,0.,z),j<2);
        }
    }
    garden(mesh,t);
}
pub fn render(width:usize,height:usize,t:f64,final_pass:bool,rgb:&mut [u8]){
    let t=t as f32;
    let mut mesh=Mesh::new();
    animate(&mut mesh,t);
    droplets(&mut mesh,t);
    court(&mut mesh,t);
    let cam=Camera::new(width,height,t);
    let sun=Sun::build(&mesh,final_pass);
    let (image,depth)=render_view(&mesh,cam,&sun,t,if final_pass {2} else {1});
    finish(image,depth,cam,t,rgb);
}
// The camera sees a short exposure. Integrate the projected paths of
// moving surfaces over a fraction of the frame interval. The finite
// difference uses corresponding material vertices, including cloth folds.
fn animate(mesh:&mut Mesh,t:f32) {
    let mut d=Dancer::new(t);
    legs(mesh,&mut d);
    body(mesh,&d);
    face(mesh,&d);
    arms(mesh,&d);
    skirt(mesh,&d);
    petals(mesh,t);
}
fn exposure(pix:&mut [V],motion:&[V],w:usize,h:usize) {
    let mut accum=vec![(O,0.0f32);w*h];
    for i in 0..w*h {
        let delta=motion[i];
        let len=delta.len();
        if len<0.84 {
            accum[i].0+=pix[i];accum[i].1+=1.;
            continue
        }
        let range=delta*(10./(100.+len*len).sqrt());
        let n=(range.len()*1.35).ceil() as usize+2;
        let u=(i%w) as f32;let v=(i/w) as f32;
        for j in 0..n {
            let s=(j as f32+0.5)/n as f32-0.5;
            let x=(u+range.x*s).clamp(0.,(w-2) as f32);
            let y=(v+range.y*s).clamp(0.,(h-2) as f32);
            let k=y as usize*w+x as usize;
            let (a,b)=(fract(x),fract(y));
            for (j,f) in [(k,(1.-a)*(1.-b)),(k+1,a*(1.-b)),(k+w,(1.-a)*b),(k+w+1,a*b)]{
                let weight=f/n as f32;
                accum[j].0+=pix[i]*weight;accum[j].1+=weight;
            }
        }
    }
    for i in 0..w*h {
        let (c,s)=accum[i];
        if s>0.08 { pix[i]=c/s; }
    }
}
// Backlit motes in the colonnade. Their projected radius includes a
// circle of confusion, and the resolved surface depth occludes them.
fn pollen(pix:&mut [V],depth:&[f32],cam:Camera,t:f32) {
    let w=cam.w as usize;let h=cam.h as usize;
    for i in 0..327 {
        let n=3713*i+371;let r=|j:u32|rnd(n+j);
        let drift=TAU*r(12)+t*(0.47+0.74*r(11));
        let p=v(-3.62+r(1)*6.43+0.073*drift.sin(),0.15+r(2)*3.47-0.071*t+0.042*drift.cos(),-5.78+r(3)*8.13+0.087*drift.cos());
        let a=cam.project(p);
        let z=1./a.z;
        let focus=(z-cam.focus).abs();
        let radius=(cam.h/1080.)*(0.55+1.39*r(4)+focus*0.417);
        let brightness=(0.68+0.37*(drift*2.47).cos())*(1.39-0.87*ss(-1.72,1.01,p.x))/(1.+focus*0.28);
        let size=radius*2.03;
        let x0=(a.x-size) as usize;let x1=((a.x+size) as usize).min(w-1);
        let y0=(a.y-size) as usize;let y1=((a.y+size) as usize).min(h-1);
        for y in y0..=y1 {for x in x0..=x1 {
            let j=y*w+x;
            if depth[j]>z {
                let q=(sq(x as f32-a.x)+sq(y as f32-a.y))/(radius*radius);
                pix[j]+=v(1.,0.681,0.337)*(brightness*(-q*1.79).exp());
            }
        }}
    }
}
// The choreography is expressed in local anatomical frames. The two
// revolutions share a trapezoidal velocity profile with cubic-eased ramps.
struct Dancer {
    t:f32,turn:f32,speed:f32,open:f32,beat:f32,hip:Basis,chest:Basis,head:Basis,legs:[[V;3];2]
}
impl Dancer {
    fn new(t:f32)->Dancer {
        let elapsed=(t-1.5).clamp(0.,3.);
        let r=0.39;
        let ramp=|a:f32| {let u=a/r;r*u*u*u*(1.-0.5*u)};
        let travelled=if elapsed<r {ramp(elapsed)} else if elapsed>3.-r {
            3.-r-ramp(3.-elapsed)
        } else {elapsed-0.5*r};
        let turn=TAU*2.*(travelled/(3.-r));
        let speed=ss(0.,r,elapsed)*ss(3.,3.-r,elapsed);
        let beat=(turn*2.-0.67).sin();
        let open=ss(1.46,2.32,t)*ss(5.44,4.19,t);
        let prep=ss(1.08,1.42,t)*ss(1.78,1.42,t);
        let settle=ss(4.1,4.54,t)*ss(5.1,4.54,t);
        let lift=0.045*speed-0.036*prep-0.044*settle+0.007*beat*speed+0.007*(3.34*t).sin();
        let yaw=turn-0.063-0.29*ss(1.39,-0.3,t)+0.094*ss(4.50,4.94,t)*ss(6.33,4.94,t);
        let sway=-0.04+0.032*(t*2.25).sin()-0.054*prep-0.045*settle;
        let hip=Basis::new(v(sway,0.948+lift,-0.092+0.055*speed).ry(yaw),
                           yaw, -0.028, 0.027+0.03*(t*2.4).sin());
        let lean=0.065*(t*1.96+0.24).cos()+0.055*speed*(-turn+0.45).sin();
        let twist=-0.072*(t*2.62+0.55).sin()-0.145*prep+0.104*speed-0.127*settle;
        let chest=Basis::new(hip.at(v(-0.22*lean,0.302,0.009)),yaw+twist,-0.073+0.055*(t*2.77).sin(),lean);
        let spotting=-(turn-0.08).sin()*speed*1.09;
        let head_yaw=yaw+spotting+key(t,&[(0.,0.29),(0.59,-0.38),(1.27,0.19),(1.69,0.012),(4.22,0.0),(4.71,-0.39),(5.64,-0.018),(6.23,0.036)]);
        let nod=key(t,&[(0.,0.18),(0.83,-0.21),(1.4,-0.087),(2.,-0.043),(3.,0.001),(4.1,-0.12),(4.74,0.21),(5.63,-0.083),(6.4,0.003)]);
        let head=Basis::new(chest.at(v(0.,0.392,0.025)),head_yaw,nod,0.047*(2.58*t).sin()-0.064*ss(0.96,0.12,t));
        Dancer{t,turn,speed,open,beat,hip,chest,head,legs:[[O;3];2]}
    }
    fn waist(&self,p:V)->V {
        self.hip.at(p).mix(self.chest.at(p-Y*0.302),ss(0.092,0.41,p.y))
    }
}
// A loft with a parallel-transported normal frame. Width and depth can
// vary independently, including through bent joints.
fn anatomy(mesh:&mut Mesh,points:&[V],radii:&[V],axis:V,c:V,res:usize) {
    let n=(points.len()-1)*4;
    let mut sections=Vec::with_capacity(n+1);
    let mut prev=axis;
    for j in 0..=n {
        let s=j as f32/n as f32;let p=spline(points,s);
        let tangent=(spline(points,s+0.001)-spline(points,s-0.001)).unit();
        let x=(prev-tangent*tangent.dot(prev)).unit();
        let r=spline(radii,s);
        sections.push((p,x*r.x,x.cross(tangent)*r.y,r.z));prev=x;
    }
    mesh.patch(res,n,true,Skin,|u,b|{
        let (p,x,y,ao)=sections[(b*n as f32).round() as usize];
        let (sn,cs)=(TAU*u).sin_cos();
        (p+x*sn+y*cs,c*ao)
    });
}
fn legs(mesh:&mut Mesh,d:&mut Dancer) {
    let t=d.t;
    for side in [-1.,1.] {
        let planted=side>0.;
        let flight=ss(1.30,1.94,t)*ss(4.76,4.09,t);
        let sweep=d.beat*0.042*d.speed;
        let pivot=if planted {O} else {
            v(-0.283+0.112*ss(0.18,1.32,t)-0.073*ss(4.52,5.39,t),0.,0.066-0.31*ss(0.25,1.38,t)+0.275*ss(4.56,5.27,t))
                .mix(v(-0.271+sweep,0.181+0.056*d.beat*d.speed+0.081*ss(2.7,3.65,t),-0.401+sweep+0.093*ss(2.8,3.73,t)),flight)
        };
        let yaw=d.turn-0.064+side*(if planted {0.154} else {0.58+0.25*flight});
        let pitch=if planted {0.024+0.282*d.speed} else {0.05+0.846*flight+0.106*ss(4.5,5.3,t)};
        let foot=Basis::new(pivot.ry(d.turn-0.064)+Y*0.008,yaw,pitch,0.);
        let shoe=[
            v(0.015,0.001,0.009),v(0.004,0.010,0.033),v(-0.035,0.011,0.042),v(-0.069,0.017,0.045),
            v(-0.106,0.025,0.039),v(-0.142,0.037,0.032),v(-0.184,0.043,0.034),v(-0.215,0.045,0.028),v(-0.226,0.047,0.004)
        ];
        let sole=|u:f32,a:f32|{
            let r=spline(&shoe,u);
            let top=0.021+0.013*ss(0.43,0.74,u);
            let h=if a.cos()<0. {0.014} else {top};
            foot.at(v(a.sin()*r.z,r.y+a.cos()*h,r.x))
        };
        mesh.patch(24,36,true,Satin,|a,b|{
            let theta=a*TAU;
            let c=if theta.cos()< -0.36 {v(0.067,0.017,0.009)} else {WINE*1.46};
            (sole(b,theta),c)
        });
        for s in [-1.,1.] {
            mesh.line(20,0.0021,GOLD,Metal,|u|sole(u,s*1.69));
        }
        mesh.line(10,0.0028,PALE,Metal,|u|sole(0.286,u*PI-0.5*PI));
        let heel=foot.at(v(0.,0.036,-0.192));
        mesh.wire(4,12,Velvet,WINE,|u|(heel-Y*(0.05*u),0.024-0.012*u));
        let ankle=foot.at(v(0.,0.10,-0.16));
        let hip=d.hip.at(v(0.079*side,-0.016,0.));
        let axis=(ankle-hip).unit();
        let turn_out=v(side*(0.107+0.40*flight),0.,1.).ry(d.turn-0.064+side*0.321);
        let pole=(turn_out-axis*turn_out.dot(axis)).unit();
        let bend=(sq(0.43)-0.25*(ankle-hip).sq()).max(0.0016).sqrt();
        let knee=hip.mix(ankle,0.498)+pole*bend;
        let local=|p:V|{
            let q=p-d.hip.p;
            v(q.dot(d.hip.x),q.dot(d.hip.y),q.dot(d.hip.z))
        };
        d.legs[planted as usize]=[local(hip),local(knee),local(ankle)];
        let x=d.hip.x;
        let points=[
            hip+Y*0.054,hip,hip.mix(knee,0.29),hip.mix(knee,0.58),hip.mix(knee,0.82),
            hip.mix(knee,0.934),knee,knee.mix(ankle,0.102),knee.mix(ankle,0.275)-pole*0.010,
            knee.mix(ankle,0.415)-pole*0.014,knee.mix(ankle,0.66)-pole*0.005,knee.mix(ankle,0.86),ankle,
            foot.at(v(0.,0.064,-0.145)),foot.at(v(0.,0.047,-0.118)),foot.at(v(0.,0.031,-0.071)),
            foot.at(v(0.,0.014,-0.042))
        ];
        let dims=[
            v(0.069,0.087,0.59),v(0.084,0.108,0.68),v(0.087,0.091,0.69),v(0.071,0.071,0.76),v(0.055,0.059,0.79),
            v(0.048,0.052,0.86),v(0.047,0.052,0.89),v(0.046,0.05,0.96),v(0.052,0.057,1.),
            v(0.049,0.052,1.),v(0.034,0.038,0.95),v(0.027,0.031,0.95),v(0.029,0.031,0.97),
            v(0.033,0.037,0.98),v(0.029,0.028,0.88),v(0.034,0.016,0.93),v(0.025,0.012,0.79)
        ];
        anatomy(mesh,&points,&dims,x,SKIN*0.93,24);
        for j in 0..3 {
            let f=|u:f32|{
                let a=TAU*u;
                let h=0.09+0.031*j as f32+0.023*(a+j as f32*PI).sin();
                let p=ankle.mix(knee,h);
                p+circle(a+yaw)*0.033
            };
            mesh.line(30,0.0047,WINE,Satin,f);
            if j==2 {mesh.line(30,0.0017,GOLD,Metal,|u|f(u)+Y*0.0047);}
        }
    }
}
// Fitted waist and collar bones.
fn torso_surface(d:&Dancer,a:f32,h:f32,pad:f32)->V {
    let (s,c)=a.sin_cos();
    let width=key(h,&[(-0.07,0.167),(0.024,0.16),(0.145,0.113),(0.205,0.123),(0.285,0.143),(0.367,0.157),(0.426,0.174),(0.47,0.143),(0.50,0.083),(0.534,0.048),(0.624,0.046)]);
    let depth=key(h,&[(-0.07,0.135),(0.024,0.125),(0.148,0.086),(0.233,0.098),(0.308,0.111),(0.38,0.106),(0.428,0.085),(0.49,0.066),(0.526,0.046),(0.645,0.052)]);
    let x=(width+pad)*s;
    let bust=0.035*bell((h-0.348)/0.074)*bell((x.abs()-0.068)/0.066)*ss(0.05,0.48,c);
    let z=(depth+pad)*c+bust+0.009*ss(0.177,0.46,h);
    d.waist(v(x,h,z))
}
fn neckline(a:f32)->f32 {
    let c=a.cos();
    0.293+0.074*ss(-0.9,0.66,c)+0.045*bell((a.sin().abs()-0.49)/0.304)*ss(0.12,0.82,c)-0.021*bell((1.-c)/0.041)
}
fn body(mesh:&mut Mesh,d:&Dancer){
    mesh.patch(80,46,true,Skin,|u,b|{
        let a=u*TAU;let h=mix(0.234,0.629,b);
        let color=SKIN*(1.-0.23*ss(0.492,0.601,h));
        (torso_surface(d,a,h,0.),color)
    });
    for s in [-1.,1.] {
        mesh.wire(18,7,Skin,SKIN*1.03,|u|{
            let a=s*(0.082+u*1.19);let h=0.448+0.02*u-0.008*(u*PI).sin();
            (torso_surface(d,a,h,-0.002),0.002+0.0027*(PI*u).sin())
        })
    }
    let chain=|a:f32|{
        let c=a.cos();
        let drop=0.079*ss(-0.22,1.,c)+0.014*bell((1.-c)/0.158);
        torso_surface(d,a,0.535-drop,0.0028)
    };
    mesh.line(132,0.00163,GOLD,Metal,|u|chain(TAU*u));
    for i in -13..=13 {
        let a=i as f32*0.119;
        mesh.bead(chain(a),if i%3==0 {0.0035} else {0.0022},PALE,Metal);
    }
    let drop=chain(0.)-d.chest.y*0.011+d.chest.z*0.006;
    mesh.oval(drop,d.chest.x*0.008,d.chest.y*0.012,d.chest.z*0.004,GOLD,Metal,14);
    mesh.oval(drop+d.chest.z*0.003,d.chest.x*0.0055,d.chest.y*0.0084,d.chest.z*0.004,RED,Satin,12);
    let corset=|a:f32,u:f32,pad:f32|{
        let h=mix(-0.06,neckline(a),u);
        torso_surface(d,a,h,pad+0.007+0.0017*(a*13.+u*11.).cos())
    };
    mesh.patch(116,49,true,Velvet,|u,b|{
        let a=TAU*u;
        (corset(a,b,0.),WINE.mix(RED,0.16+0.29*b+0.089*(a*12.).cos()))
    });
    for (h,r,c) in [(1.,0.0047,GOLD),(0.966,0.0022,PALE),(0.942,0.00165,GOLD)] {
        mesh.line(158,r,c,Metal,|u|corset(TAU*u,h,0.001));
    }
    for i in 0..12 {
        let a=TAU*i as f32/12.;
        mesh.line(24,0.0026,WINE*0.26,Velvet,|b|corset(a,0.283+0.68*b,0.002));
        mesh.line(24,0.0011,GOLD,Metal,|b|corset(a+0.026,0.283+0.68*b,0.002));
    }
    for side in [-1.,1.] {
        let motif=|u:f32,s:f32|{
            let a=side*(0.076+u*0.782+s);
            corset(a,0.462+0.469*u-0.036*(u*TAU).sin(),0.0047)
        };
        mesh.line(23,0.0021,GOLD,Metal,|u|motif(u,0.));
        for j in 0..9 {
            let u=0.052+0.095*j as f32;
            for s in [-1.,1.] {
                mesh.wire(7,5,Metal,if j%2==0 {GOLD} else {PALE},|b|{
                    (motif(u+0.086*b,s*0.139*b),0.0033*(b*PI).sin()+0.00028)
                });
            }
        }
    }
    // A contoured belt under the first flounce.
    mesh.patch(112,10,true,Satin,|u,b|{
        let a=TAU*u;
        let h=0.084+0.061*b-0.023*a.cos();
        (torso_surface(d,a,h,0.014),WINE*0.73)
    });
    for h in [0.084,0.093,0.136,0.145] {
        mesh.line(112,0.0026,GOLD,Metal,|u|torso_surface(d,TAU*u,h-0.023*(u*TAU).cos(),0.017));
    }
    for i in 0..32 {
        let a=TAU*i as f32/32.;
        mesh.bead(torso_surface(d,a,0.1145-0.023*a.cos(),0.018),if i%4==0 {0.0085} else {0.004},PALE,Metal);
    }
}
// Facial planes are one displaced loft, including the bridge, chin,
// orbital hollows and malar pads. Eye and lip patches follow that surface.
fn skull(y:f32)->V {
    let contours=[
        v(0.006,0.068,-0.038),v(0.036,0.082,0.012),v(0.052,0.085,0.052),v(0.062,0.087,0.073),
        v(0.070,0.087,0.088),v(0.078,0.086,0.098),v(0.081,0.087,0.104),v(0.081,0.091,0.109),
        v(0.081,0.096,0.111),v(0.083,0.096,0.109),v(0.084,0.09,0.100),v(0.080,0.082,0.09),
        v(0.071,0.067,0.078),v(0.051,0.047,0.054),v(0.003,0.004,0.005)
    ];
    spline(&contours,(y+0.108)/0.233)
}
fn relief(x:f32,y:f32)->f32 {
    let a=x.abs();
    let nose=0.013*bell(x/0.0105)*bell((y+0.005)/0.043)
            +0.020*bell(x/0.014)*bell((y+0.027)/0.014)
            +0.010*bell((a-0.011)/0.007)*bell((y+0.033)/0.008);
    let cheek=0.009*bell((a-0.047)/0.026)*bell((y+0.021)/0.027);
    let orbit=-0.0064*bell((a-0.035)/0.022)*bell((y-0.005)/0.014);
    let chin=0.0039*bell(x/0.025)*bell((y+0.081)/0.017);
    nose+cheek+orbit+chin
}
fn face_z(x:f32,y:f32)->f32 {
    let k=skull(y);let fraction=sat(1.-sq(x/k.x));
    k.y*fraction.powf(0.344)+relief(x,y)
}
fn rose(mesh:&mut Mesh,o:V,n:V,r:f32,shade:f32) {
    let n=n.unit();let (x,y)=frame(n);
    for i in 0..22 {
        let u=i as f32/21.;let q=i as f32*2.401;
        let col=WINE.mix(v(0.742,0.004,0.018),0.33+0.6*u)*shade;
        mesh.patch(8,5,false,Silk,|a,b|{
            let t=q+(a-0.5)*(1.52+0.97*(1.-u));
            let dx=x*t.cos()+y*t.sin();
            let dr=r*(0.057+0.416*u+b*b*(0.154+0.412*u))*(0.69+0.31*(PI*a).sin());
            let h=r*(0.22+0.33*(1.-u)+0.31*b+0.17*(PI*a).sin()-0.21*b*b);
            (o+dx*dr+n*h,col*(0.62+0.52*b))
        });
    }
    mesh.bead(o+n*(0.748*r),r*0.071,GOLD,Metal)
}
fn hairline(a:f32)->f32 {
    let x=a.sin();let z=a.cos();
    -0.091+0.159*ss(-0.84,0.88,z)-0.024*bell((x.abs()-0.952)/0.127)
        -0.007*bell((x+0.35)/0.14)*ss(0.3,0.9,z)+0.004*(a*3.).sin()
}
fn hair_point(head:Basis,a:f32,b:f32,pad:f32)->V {
    let h=hairline(a);
    let u=ss(0.,1.,b);
    let y=h+( 0.125-h)*b;
    let k=skull(y);
    let c=a.cos();
    let r=(0.008+pad)*(1.-b*b*b);
    let x=(k.x+r)*a.sin();
    let z=if c>=0. {(k.y+r)*c.powf(0.688)} else {(k.z+r)*c};
    head.at(v(x,y+0.011*u,z-0.004*u))
}
fn face(mesh:&mut Mesh,d:&Dancer){
    let h=d.head;let t=d.t;
    let fp=|x:f32,y:f32,pad:f32|h.at(v(x,y,face_z(x,y)+pad));
    mesh.patch(116,76,true,Skin,|u,b|{
        let a=TAU*u;let y=mix(-0.108,0.125,b);
        let k=skull(y);
        let c=a.cos();let x=k.x*a.sin();
        let z=if c>0. {k.y*c.powf(0.688)+relief(x,y)*ss(0.,0.16,c)} else {k.z*c};
        let blush=bell((x.abs()-0.049)/0.023)*bell((y+0.025)/0.021);
        let shadow=bell((x.abs()-0.032)/0.026)*bell((y-0.012)/0.014);
        let col=SKIN.mix(v(0.76,0.193,0.102),blush*0.68)
            .mix(v(0.254,0.064,0.035),0.64*shadow)*(1.-0.146*ss(-0.075,-0.108,y));
        (h.at(v(x,y,z)),col)
    });
    let blink=bell((t-0.29)/0.049)+bell((t-1.42)/0.055)+bell((t-4.64)/0.068)+bell((t-5.63)/0.041);
    let eye_open=(0.97-0.93*blink).max(0.064);
    let glance=0.00166*(d.turn-0.12).sin()*d.speed;
    for s in [-1.,1.] {
        // Almond aperture, lashes and sienna irises.
        let edge=|u:f32,b:f32|{
            let x=s*(0.0136+0.0413*u);
            let y=0.0014+0.0061*u+0.0023*(u*PI).sin()+(u*PI).sin()*(b-0.46)*0.013*eye_open;
            let z=0.0021+0.0017*(PI*b).sin()*(PI*u).sin();
            (x,y,z)
        };
        mesh.patch(36,12,false,Eye,|u,b|{
            let (x,y,z)=edge(u,b);
            let r=((x-0.0353*s-glance).powi(2)+(y-0.0064).powi(2)).sqrt();
            let c=if r<0.0044 {INK*0.28} else if r<0.0073 {v(0.119,0.048,0.017)}
                else {v(0.682,0.594,0.49)*(0.81-0.33*b*b)};
            (fp(x,y,z),c)
        });
        {
            mesh.bead(fp(s*0.0353+glance-0.0021,0.008,if eye_open>0.73 {0.0043} else {-0.007}),0.00115,WHITE,Glint);
        }
        mesh.wire(25,7,Eye,INK,|u|{
            let (x,y,z)=edge((u*1.16).min(1.),1.);
            let v0=(u-0.862).max(0.);
            (fp(x+s*v0*0.055,y+v0*0.041,z+0.00065),0.00018+0.00132*(PI*u).sin().max(0.).sqrt())
        });
        mesh.wire(18,6,Eye,WINE*0.21,|u|{
            let (x,y,z)=edge(u,0.);
            (fp(x,y,z+0.0005),0.00028+0.00044*u)
        });
        mesh.wire(24,7,Eye,INK*1.37,|u|{
            let x=s*(0.012+0.049*u);
            let y=0.022+0.0084*(2.78*u).sin()+0.0019*u-0.0063*u*u*u;
            (fp(x,y,0.0015),0.00029+0.00239*(1.-u*u)*ss(0.,0.074,u))
        });
        mesh.wire(8,5,Eye,v(0.127,0.021,0.013),|u|{
            (fp(s*(0.0053+0.01*u),-0.036+0.0019*(PI*u).sin(),0.0016),0.00031+0.0011*(PI*u).sin())
        });
        let ear=h.at(v(s*0.079,-0.013,0.001));
        mesh.oval(ear,h.x*0.012,h.y*0.024,h.z*0.013,SKIN,Skin,16);
        let pin=h.at(v(s*0.086,-0.033,0.01));
        let swing=0.38*(6.7*t+s).sin()+0.15*d.speed;
        let down=(Y*(-1.)+h.x*(s*(0.058+0.22*d.speed))+h.z*(0.24*swing)).unit();
        let right=down.cross(h.z).unit();
        mesh.bead(pin,0.0068,GOLD,Metal);
        mesh.bead(pin+h.z*0.0045,0.0042,PALE,Metal);
        mesh.line(28,0.00184,GOLD,Metal,|u|{
            let a=TAU*u;
            pin+down*(0.021-0.018*a.cos())+right*(0.009*a.sin())
        });
        mesh.oval(pin+down*0.039,right*0.0052,down*0.009,h.z*0.0052,PALE,Metal,12);
    }
    let smile=0.0018+0.0034*ss(4.75,5.72,t);
    for s in [-1.,1.] {
        mesh.patch(38,6,false,Satin,|u,b|{
            let x=(u-0.5)*0.054;
            let edge=(PI*u).sin();
            let a=x.abs();
            let seam=-0.055+smile*(1.-edge);
            let lip=if s>0. {0.0054+0.0028*bell((a-0.007)/0.006)} else {0.0074};
            let y=seam+s*b*lip*edge;
            let c=if s>0. {v(0.278,0.001,0.008)} else {v(0.53,0.016,0.028)};
            (fp(x,y,0.0019+(0.0033+0.0016*(b*PI).sin())*edge),c*(0.59+0.42*b))
        });
    }
    mesh.wire(28,5,Eye,INK*0.61,|u|(fp((u-0.5)*0.052,-0.055+smile*(1.-(PI*u).sin()),0.0051),0.0001+0.00088*(PI*u).sin()));
    // Swept hair, low chignon and rose comb.
    mesh.patch(132,38,true,Hair,|u,b|{
        let a=u*TAU;
        (hair_point(h,a,b,0.),INK*(0.81+0.36*(a*33.+b*4.).cos()))
    });
    for j in 0..84 {
        let a=TAU*j as f32/84.;
        let side=if a>PI {-1.} else {1.};
        mesh.wire(18,5,Hair,INK*(1.1+0.9*rnd(j+184)),|u|{
            let theta=a+side*0.71*u;
            let b=u*(0.67+0.164*(PI*u).sin());
            (hair_point(h,theta,b,0.001),0.00048+0.00181*(PI*u).sin())
        });
    }
    let bun=h.at(v(0.,0.032,-0.108));
    mesh.oval(bun,h.x*0.071,h.y*0.068,h.z*0.062,INK,Hair,32);
    for i in 0..16 {
        mesh.wire(24,6,Hair,INK*(0.78+0.71*rnd(i)),|u|{
            let a=TAU*u;let b=TAU*i as f32/16.+u*2.65;
            let p=(h.x*b.cos()+h.y*b.sin())*(0.068*a.sin());
            (bun+p-h.z*(0.059*a.cos()),0.0045)
        });
    }
    for i in 0..9 {
        let a=-0.91+0.184*i as f32;
        let o=h.at(v(0.072*a.sin(),0.047+0.082*a.cos(),-0.067));
        mesh.bead(o,0.0056,GOLD,Metal);
        mesh.line(3,0.00135,GOLD,Metal,|u|o-h.y*(0.048*u)+h.z*(0.011*u))
    }
    rose(mesh,h.at(v(-0.076,0.057,-0.027)),h.dir(v(-0.76,0.39,0.54)),0.047,1.23);
    rose(mesh,h.at(v(-0.056,0.089,-0.05)),h.dir(v(-0.6,0.59,0.47)),0.032,0.89);
    rose(mesh,h.at(v(-0.081,0.019,-0.057)),h.dir(v(-0.72,0.061,0.19)),0.031,0.94);
}
// Euler angles in the shoulder plane, plus forward reach for each link.
// The two flamenco braceos have independent timing. The wrists keep
// phrasing while the upper arms hold an arc above the head.
#[derive(Copy,Clone)]
struct Pose {at:f32,ang:V,z:V,roll:f32}
fn choreography(t:f32,s:f32)->Pose {
    let p=|at,x,y,z,a,b,c,roll|Pose{at,ang:v(x,y,z),z:v(a,b,c),roll};
    let left=[
        p(-0.22,-53.,-18.,-48.,0.05,0.23,0.13,-42.),
        p(0.39,-19.,4.,-21.,0.11,0.23,0.28,-6.),
        p(0.88,28.,76.,48.,0.06,0.23,0.04,12.),
        p(1.44,58.,117.,154.,-0.03,0.22,0.06,26.),
        p(1.98,61.,114.,136.,0.02,0.13,0.23,-31.),
        p(2.45,28.,76.,103.,0.13,0.44,0.25,-7.),
        p(2.97,-2.,8.,-15.,0.06,0.11,0.24,14.),
        p(3.48,-14.,-2.,23.,0.11,0.23,0.07,-18.),
        p(4.06,14.,62.,83.,0.16,0.28,0.07,-12.),
        p(4.44,23.,88.,111.,0.24,0.34,0.25,28.),
        p(4.93,-41.,146.,125.,0.44,0.42,0.18,65.),
        p(5.4,-24.,53.,77.,0.32,0.39,0.18,26.),
        p(6.28,-30.,4.,-9.,0.08,0.11,0.18,-17.)
    ];
    let right=[
        p(-0.28,-34.,-11.,-44.,-0.06,0.13,0.15,-31.),
        p(0.26,-13.,6.,-21.,0.11,0.18,0.26,-10.),
        p(0.67,31.,58.,48.,0.17,0.11,0.12,17.),
        p(1.23,52.,113.,151.,-0.04,0.11,0.16,23.),
        p(1.61,55.,114.,142.,0.04,0.08,0.12,-29.),
        p(2.17,32.,55.,20.,-0.12,0.02,0.11,-34.),
        p(2.52,-3.,9.,-17.,-0.08,0.17,0.12,-7.),
        p(3.08,13.,29.,49.,0.08,0.24,0.06,16.),
        p(3.64,54.,116.,149.,0.03,0.21,0.25,-45.),
        p(4.09,43.,98.,121.,0.02,0.31,0.28,19.),
        p(4.52,-7.,63.,41.,0.08,0.31,0.16,34.),
        p(4.84,-39.,149.,135.,0.41,0.37,0.18,45.),
        p(5.28,-31.,69.,88.,0.27,0.36,0.31,13.),
        p(6.29,-19.,15.,6.,0.07,0.17,0.14,-27.)
    ];
    let keys:&[Pose]=if s>0. {&left} else {&right};
    for i in 0..keys.len()-1 {
        let a=keys[i];let b=keys[i+1];
        if b.at>=t {
            let u=ss(a.at,b.at,t);let u=0.77*u+0.23*sat((t-a.at)/(b.at-a.at));
            return Pose{at:t,ang:a.ang.mix(b.ang,u),z:a.z.mix(b.z,u),roll:mix(a.roll,b.roll,u)};
        }
    }
    *keys.last().unwrap()
}
fn hand(mesh:&mut Mesh,d:&Dancer,s:f32,w:V,along:V,roll:f32) {
    let side=(d.chest.z.cross(along)*s).unit();
    let n=along.cross(side)*s;
    let x=side*roll.cos()+n*roll.sin();
    let z=(along.cross(x)*s).unit();
    let f=|a:f32,b:f32,c:f32|w+x*a+along*b+z*c;
    let opening=0.19+0.81*ss(4.94,5.7,d.t)+0.28*ss(4.95,4.43,d.t);
    let curl=0.044*(9.*d.t+s).sin()+0.055+0.46*bell((d.t-4.87)/0.34)+0.22*bell((d.t-1.5)/0.4);
    mesh.patch(20,16,true,Skin,|a,b|{
        let q=spline(&[v(-0.012,0.021,0.018),v(0.014,0.025,0.018),v(0.053,0.035,0.015),v(0.078,0.033,0.012),v(0.088,0.018,0.004)],b);
        let (sn,cs)=(a*TAU).sin_cos();
        (f(q.y*sn,q.x,q.z*cs-0.004*b*b),SKIN)
    });
    for i in 0..4 {
        let k=i as f32;
        let l=[0.057,0.073,0.081,0.073][i];let x0=(k-1.5)*0.0164;
        let spread=(k-1.37)*opening*0.168;
        let cur=curl+0.068*(3.-k)+0.11*(7.2*d.t+k*1.78+s).sin();
        let finger=|u:f32|{
            let angle=cur*(0.43+1.1*u);
            let h=l*u;
            f(x0+h*spread,0.074+0.006*(k*0.98).sin()+h*angle.cos(),-0.003+h*angle.sin())
        };
        mesh.wire(9,8,Skin,SKIN*(0.969+0.01*k),|u|{
            let r=(0.00794-0.00265*u)*(0.91+0.091*(u*3.*PI).cos());
            (finger(u),r)
        });
        let p=finger(1.);
        mesh.bead(p,0.00495,SKIN,Skin);
        let tangent=(p-finger(0.83)).unit();
        mesh.oval(p-z*0.0045-tangent*0.003,x*0.0034,tangent*0.005,z*0.00155,WINE,Satin,8);
        if i==1 {mesh.line(11,0.00148,GOLD,Metal,|u|finger(0.205)+x*(0.0076*(u*TAU).cos())+z*(0.0076*(u*TAU).sin()));}
    }
    let thumb=|u:f32|{
        cubic(f(0.014,0.019,0.002),f(0.039,0.034,0.015),f(0.045+0.015*opening,0.057,0.016),f(0.046+0.018*opening,0.079,0.019+0.029*curl),u)
    };
    mesh.wire(12,9,Skin,SKIN,|u|(thumb(u),0.013-0.0066*u));
    mesh.bead(thumb(1.),0.00642,SKIN,Skin);
}
fn arms(mesh:&mut Mesh,d:&Dancer) {
    for s in [-1.,1.] {
        let pose=choreography(d.t,s);
        let dir=|angle:f32,z:f32|{
            let (y,x)=(angle*DEG).sin_cos();let l=(1.-z*z).sqrt();
            d.chest.dir(v(s*x*l,y*l,z))
        };
        let a=dir(pose.ang.x,pose.z.x);
        let b=dir(pose.ang.y,pose.z.y);
        let c=dir(pose.ang.z,pose.z.z);
        let shoulder=d.chest.at(v(s*0.163,0.132+0.019*a.y,0.004));
        let elbow=shoulder+a*0.299;
        let wrist=elbow+b*0.258;
        let points=[
            shoulder-d.chest.x*(s*0.066)-Y*0.003,shoulder-d.chest.x*(s*0.024),
            shoulder,shoulder+a*0.048,shoulder+a*0.093,shoulder+a*0.154,shoulder+a*0.22,
            elbow-a*0.031,elbow,elbow+b*0.036,elbow+b*0.079,elbow+b*0.127,
            elbow+b*0.184,wrist-b*0.023,wrist,wrist+c*0.017
        ];
        let radii=[
            v(0.047,0.04,0.91),v(0.054,0.048,0.997),v(0.055,0.052,1.),v(0.057,0.055,0.95),
            v(0.048,0.049,0.96),v(0.044,0.048,0.97),v(0.037,0.043,0.98),v(0.035,0.036,0.93),
            v(0.036,0.034,0.94),v(0.037,0.036,1.),v(0.037,0.036,1.),v(0.033,0.032,1.),
            v(0.027,0.027,1.),v(0.022,0.022,1.),v(0.02,0.02,0.97),v(0.018,0.017,0.96)
        ];
        anatomy(mesh,&points,&radii,d.chest.z,SKIN,24);
        let x=a.cross(d.chest.z).unit();let y=a.cross(x);
        let sleeve=|a0:f32,u:f32,layer:f32|{
            let (sn,cs)=a0.sin_cos();
            let rf=(a0*12.+layer*1.5+d.t*2.).sin();
            let r=0.057-0.004*layer+(0.014+0.007*rf)*u*u;
            shoulder+a*(0.019+0.033*layer+0.058*u+0.005*rf*u)+(x*sn+y*cs)*r
        };
        for j in 0..2 {
            mesh.patch(96,9,true,Silk,|a,b|(sleeve(a*TAU,b,j as f32),RED*(0.43+0.47*b)));
            mesh.line(108,0.00215,GOLD,Metal,|u|sleeve(u*TAU,1.,j as f32));
        }
        let q=b.cross(d.chest.z).unit();let w=q.cross(b);
        for i in 0..4 {
            let off=0.019+0.008*i as f32;
            mesh.line(24,if i==1 {0.0049} else {0.0024},if i==1 {GOLD} else {PALE},Metal,|u|{
                let (sn,cs)=(u*TAU).sin_cos();
                wrist-b*off+(q*sn+w*cs)*(0.024+0.001*i as f32)
            });
        }
        hand(mesh,d,s,wrist,c,pose.roll*DEG);
    }
}
// The skirt is cut into overlapping wide bias flounces. A radial
// material coordinate travels with the dancer, with a longer delay for
// the outer cloth. Three slow bending modes carry smaller pleats.
// Turn energy moves the flounce normal from radial to vertical.
fn cloth(d:&Dancer,a:f32,s:f32,frill:f32,layer:f32,lift:f32)->V {
    let t=d.t;let t0=d.turn;
    let trailing=ss(1.48,1.99,t)*ss(5.32,4.34,t);
    let spring=ss(4.36,4.98,t)*ss(6.86,5.24,t);
    let recoil=spring*((t-4.97)*8.61).sin();
    let flare=d.open;
    let spin= -trailing*(0.51*s+0.51*s*s)+0.22*s*recoil;
    let phi=a+spin+0.061*s*(a*3.+t*2.77).sin();
    let (sn,cs)=phi.sin_cos();
    let sweep=t*3.31+3.12*s;
    let scallops=0.56*(a*9.+sweep*0.38).sin()+0.35*(a*14.-1.27*s+0.79*t).sin()
        +0.27*(a*22.+2.74*s-0.88*t).sin()+0.23*(a*6.-0.8*s+1.34*t).cos();
    let mode=0.55*(a*3.+2.4*t-1.53*s).cos()+0.38*(a*5.-3.57*t+2.39*s).sin()
        +0.28*(a*8.+2.7*t+s).sin()+0.23*(a*2.+1.21*t).cos();
    let gather=0.67*(a*31.+0.9*layer+0.51*sweep).cos()+0.33*(a*41.-1.3*layer-0.23*sweep).cos()
        +0.15*(a*53.+0.63*layer-0.18*t).sin();
    let dr=mix(0.124*s+0.232*s*s,0.914*s,flare);
    let folds=scallops*(0.015+0.081*s)*(1.-0.37*flare)*ss(-0.06,0.25,s);
    let ripples=frill*frill*(0.024+0.026*s)*(0.95+gather);
    let billow=(0.015+0.014*s)*frill+0.018*frill*(layer*0.91+a*13.+1.12*t).cos();
    let curl=0.010*ss(0.795,1.,frill)*(26.*a+1.714*layer+0.54*t).sin();
    let out=ripples+billow+lift+curl;
    let normal=mix(0.17+0.38*s,1.22+0.161*s,flare);
    let radius=dr+folds+out*normal.cos()+0.059*mode*flare*s+0.035*s*s*recoil;
    let swish=(0.026*(a+4.45*t).sin()+0.018*(a*3.-2.01*t).cos())*s*s;
    let anticipation=0.089*bell((t-1.506)/0.44)*s*s*(0.82+0.18*cs);
    let y=0.054+anticipation-mix(0.855*s,0.448*s-0.149*s*s,flare)
        +swish*(1.-flare)+s*(0.024*scallops+0.039*mode*flare+0.080*mode*flare*s)
        +0.081*s*flare*(phi+t0-1.84*t).sin()+0.019*s*recoil+out*normal.sin();
    let mut local=v((0.158+radius)*sn,y,(0.131+radius)*cs);
    if s<0.88 && y<0.014 {
        // A differentiable radial envelope above both thighs and knees
        // keeps the falling silk in front of the bent supporting leg.
        for leg in &d.legs {
            let [a,b,c]=*leg;
            let along=|u:V,w:V|u.mix(w,sat((y-u.y)/(w.y-u.y)));
            let center=if y>b.y {along(a,b)} else {along(b,c)};
            let thickness=0.103-0.043*ss(0.12,0.413,-y);
            let support=center.x*sn+center.z*cs+thickness
                -3.38*sq(center.x*cs-center.z*sn)+out*normal.cos();
            let delta=support-local.x*sn-local.z*cs;
            let shift=(delta+(delta*delta+0.00034).sqrt())*0.5*ss(0.014,-0.071,y)*ss(0.88,0.72,s);
            local+=v(sn*shift,0.,cs*shift);
        }
    }
    d.hip.at(local)
}
fn skirt(mesh:&mut Mesh,d:&Dancer){
    let n=464;
    mesh.patch(280,34,true,Velvet,|u,s|{
        let a=u*TAU;
        (cloth(d,a,s,0.,0.,-0.003),WINE*(0.63+0.18*(14.*a).cos()))
    });
    for (i,(end,len)) in [(0.325,0.349),(0.512,0.281),(0.681,0.261),(0.84,0.247),(1.008,0.24)].iter().enumerate() {
        let layer=i as f32;
        let panel=|a:f32,b:f32,lift:f32|{
            let wave=(a*9.+layer*0.714+0.71*d.t).sin();
            let drape=0.020*(a*2.+layer*1.37-0.88*d.t).sin()+0.009*(a*4.-layer*1.31).sin();
            let s=end-len*(1.-b)+(0.0138*wave+drape)*b;
            cloth(d,a,s,b,layer,lift)
        };
        mesh.patch(n,19,true,Silk,|u,b|{
            let a=TAU*u;
            let col=mix(0.224,0.964,ss(0.21,0.88,b))*(0.847+0.115*(a*13.-b*4.+layer).cos()+0.021*layer);
            let dark=ss(0.891,0.953,b);
            let color=RED.mix(v(0.826,0.013,0.025),0.24*b)*col*(1.-0.63*dark);
            (panel(a,b,0.),color)
        });
        // Sewn double selvedge, one narrow wandering metallic vine,
        // then a rolled lip. All are displaced with the cloth.
        for (b,r,c) in [(0.976,0.0148,GOLD),(0.924,0.0062,PALE),(0.876,0.0061,GOLD)] {
            mesh.patch(n,1,true,Metal,|u,k|{
                let a=TAU*u;
                let meander=if b<0.9 {0.019*(a*36.+layer).cos()} else {0.};
                (panel(a,b+(k-0.5)*r+meander,0.001),c)
            });
        }
        mesh.line(n,0.00203,PALE,Metal,|u|panel(TAU*u,0.999,0.0002));
        for j in 0..72 {
            let a=TAU*(j as f32)/72.;
            let b=0.844-0.012*(a*36.+layer).cos();
            mesh.bead(panel(a,b,0.002),if j%2==0 {0.0036} else {0.0027},GOLD,Metal);
        }
    }
    let center=torso_surface(d,1.08,0.121,0.023);
    rose(mesh,center,d.hip.dir(v(0.72,0.27,0.77)),0.047,1.14);
}
fn leaf(mesh:&mut Mesh,p:V,d:V,w:V,c:V) {
    let h=p+d*0.44;
    mesh.quad(p,h+w,p+d,h-w,c,Leaf);
}
fn cypress(mesh:&mut Mesh,o:V,height:f32,radius:f32,t:f32,seed:u32,near:bool) {
    let tint=v(0.023,0.096,0.068)*(0.73+0.64*rnd(seed));
    let canopy=|a:f32,u:f32| {
        let base=(0.42+0.78*(PI*u).sin()).max(0.).sqrt();
        let scale=radius*base*(1.-u).sqrt()*(0.91+0.085*(a*7.+u*14.).cos()+0.034*(a*13.-u*36.).sin());
        let tip=(t*1.8+u*8.+seed as f32).sin();
        o+Y*(0.21+u*height)+circle(a)*scale+X*(0.022*u*tip)
    };
    let n=if near {52} else {24};
    mesh.patch(n,n,true,Leaf,|a,b|{
        let f=noise(a*22.,b*14.);
        (canopy(a*TAU,b)+Y*(0.062*f),tint*(0.18+0.63*f))
    });
    let count=if near {435} else {125};
    for j in 0..count {
        let n=seed+734*j;
        let u=0.992*rnd(n+1);
        let a=TAU*rnd(n+2);
        let d=circle(a);
        let o=canopy(a,u)+d*(rnd(n+3)*0.056);
        let q=0.058+0.072*rnd(n+4);
        let c=tint.mix(v(0.10,0.223,0.039),0.66*rnd(n+5))*(0.47+0.71*rnd(n+6));
        for k in 0..7 {
            let f=n+8*k;
            let b=a+2.94*(rnd(f)-0.5);
            let branch=Y+circle(b)*(0.27+0.56*rnd(f+1));
            let p=o+circle(b)*(0.078*rnd(f+2));
            leaf(mesh,p-Y*0.045,branch*(q*(0.48+0.82*rnd(f+3))),circle(b+1.57)*(0.013+0.034*rnd(f+4)),c*(0.81+0.6*rnd(f+5)));
        }
    }
}
fn hedge(mesh:&mut Mesh,o:V,side:f32,t:f32,seed:u32,near:bool){
    mesh.block(o+Y*0.131,v(0.526,0.131,1.61),AZURE,Tile);
    mesh.block(o+Y*0.275,v(0.557,0.032,1.61),IVORY*0.82,Stone);
    mesh.block(o+Y*0.247,v(0.558,0.009,1.61),GOLD*0.51,Metal);
    mesh.block(o+Y*0.312,v(0.472,0.014,1.61),v(0.048,0.019,0.007),Stone);
    let count=if near {533} else {183};
    for k in 0..count {
        let n=seed+k*487;
        let z=(rnd(n+113)-0.5)*3.22;
        let x=(rnd(n+121)-0.5)*0.991;
        let u=rnd(n+1);
        let wave=0.103*(z*4.26+side*3.41).cos()+0.031*(z*8.35).sin();
        let height=0.328+u*(0.733-x.abs()*0.79+wave);
        let p=o+v(x+0.014*u*(z*5.7+1.37*t).sin(),height,z);
        let tint=v(0.013,0.048,0.031).mix(v(0.093,0.241,0.072),rnd(n+2))*(0.56+0.47*u);
        let steps=if near {13} else {7};
        for j in 0..steps {
            let m=n+j*23;
            let a=rnd(m+144)*TAU;
            let r=circle(a);
            let len=0.043+0.068*rnd(m+1);
            let base=p+r*(rnd(m+2)*0.108)+Y*(0.21*rnd(m+3)-0.118);
            let d=(r+Y*(rnd(m+4)*1.5-0.71))*len;
            leaf(mesh,base,d,circle(a+1.57)*(len*0.386),tint*(0.69+0.67*rnd(m+5)));
        }
        if u>0.66 && rnd(n+394)<0.39 {
            let col=if rnd(n+49)>0.13 {v(0.693,0.016,0.046)} else {v(0.97,0.595,0.377)};
            let c=col*(0.59+0.91*rnd(n+52));
            let r=0.021+0.032*rnd(n+6);
            let center=p+v(-side*0.034,0.079,0.031);
            let normal=v(-side*0.61,0.6,0.27+rnd(n+52)).unit();
            let (a,b)=frame(normal);
            for j in 0..9 {
                let ang=j as f32*2.398;
                let q=a*ang.cos()+b*ang.sin();
                let u=q.cross(normal);
                let base=center+normal*(0.006*j as f32);
                let start=base+q*(r*0.16);
                let top=base+q*r+normal*(r*0.41);
                mesh.quad(start-u*r*0.51,start+u*r*0.51,top+u*r*0.45,top-u*r*0.45,c*(0.57+0.06*j as f32),Leaf);
            }
        }
    }
}
fn parterre(mesh:&mut Mesh,t:f32){
    for side in [-1.,1.] {
        for j in 0..6 {
            let seed=470036+j*426591+(side>0.) as u32*81972;
            let z= -3.43-j as f32*3.22;
            hedge(mesh,v(side*3.76,0.,z),side,t,seed+12106,j<3);
            cypress(mesh,v(side*4.17,0.,z+0.071),2.42+1.93*rnd(seed),0.457+0.177*rnd(seed+45),t,seed+123,j<3);
            cypress(mesh,v(side*4.37,0.,z-1.46),2.08+1.51*rnd(seed+7),0.479+0.127*rnd(seed+33),t,seed+9153,j<3);
        }
    }
}
fn wind(t:f32)->f32 {
    if t<4.08 {(t-1.33)*2.23} else {6.1325+1.17*(1.-(-1.91*(t-4.08)).exp())}
}
fn petals(mesh:&mut Mesh,t:f32){
    for i in 0..226u32 {
        let n=728451+i*53769;
        let r=|j:u32|rnd(n+j);
        let u=r(1);let group=i%3;
        let flying=i<149;
        let scattered=i>=173;
        let launch=1.304+1.88*u+0.41*r(2);
        let peak=2.917+0.95*u+0.663*r(3);
        let touchdown=if i%17==4 {5.791+0.187*r(4)} else {4.47+1.39*r(4)+0.233*u};
        let rise=ss(launch,peak,t);
        let descent=sat((t-peak)/(touchdown-peak));
        let sink=descent*descent*(1.8-0.8*descent);
        let top=0.651+1.198*(1.-u)+0.527*r(6);
        let flutter=0.042*(t*5.7+TAU*r(7)).sin();
        let y=top*rise*(1.-sink);
        let roll=TAU*r(8);
        let (pos,lift,spin)=if flying {
            let tick=t.clamp(launch,touchdown);
            let arc=2.304+wind(tick)+TAU*(group as f32)/3.+1.88*top*rise+0.417*sink
                +0.59*(r(9)-0.5)+0.25*(tick-launch)*(r(10)-0.5);
            let radius=0.668+0.513*r(11)+rise*(0.528+0.445*r(12))+0.184*sink+0.13*(arc*0.9+roll).sin();
            let float=ss(0.006,0.183,y);
            let dir=circle(arc+0.042*(9.*t+roll).sin()*float);
            let drift=(t-touchdown).max(0.);
            let p=dir*(radius+0.053*drift)+Y*(y+flutter*float);
            (p,float,roll+7.4*(tick-launch)+0.29*drift)
        } else if scattered {
            let a=TAU*u+0.031*t*r(18);
            let radius=0.62+2.14*r(12);
            (circle(a)*radius+X*(0.035*(t*1.78+roll).sin()),0.,roll+0.22*t)
        } else {
            let s=if i%2==0 {1.} else {-1.};
            let end=0.42+1.73*r(5);
            let tick=t.min(end);
            let x=(0.793+1.321*u+0.178*(tick*3.6+roll).sin())*s;
            let height=(end-tick)*(0.47+0.617*r(9));
            let p=v(x,height,(r(8)-0.53)*2.23+0.31*(tick*2.57+roll).sin());
            (p,ss(0.,0.114,height),roll+tick*8.77)
        };
        let width=0.012+0.020*r(13)+if i%21==0 {0.009} else {0.};
        let color=if r(14)<0.084 {v(1.,0.326,0.254)} else {
            v(0.339,0.003,0.016).mix(v(0.936,0.018,0.042),r(15))
        };
        let flip=lift*(1.28*(spin*0.58).sin()+0.31*(t*5.4+roll).sin());
        let tilt=lift*(1.31*(spin*0.76+roll).cos());
        let f=Basis::new(pos+Y*(0.005+width*0.164),spin,flip,tilt);
        mesh.patch(7,6,false,Petal,|a,b|{
            let q=2.*a-1.;
            let scale=(PI*b).sin().max(0.).sqrt()*(0.62+0.66*b);
            let x=q*scale;
            let z=(b-0.44)*2.28-0.27*b.powi(3)*bell(q/0.279);
            let y=0.29*x*x+0.26*b*b-0.084+0.092*x*z;
            (f.at(v(x,y,z)*width),color*(0.48+0.64*b+0.123*x))
        });
    }
}
fn droplets(mesh:&mut Mesh,t:f32) {
    for (i,beat) in [0.26,1.33,1.71,2.33,2.98,3.65,4.32,4.68,5.54].iter().enumerate(){
        for j in 0..32 {
            let n=i as u32*6713+j*467;
            let age=t-*beat-rnd(n+1)*0.087;
            let vel=0.464+1.083*rnd(n+2);
            let h=age*(vel-4.89*age);
            if age<0. || h<0. {continue}
            let side=circle(TAU*rnd(n+3));
            let o=side*(0.051+age*(0.163+0.556*rnd(n+4)))+Y*h;
            let z=0.00131+0.0021*rnd(n+5);
            mesh.ball(o,v(z,z*(1.+0.86*(vel-9.78*age).abs()),z),v(0.62,0.72,0.69),Metal,6)
        }
    }
}
