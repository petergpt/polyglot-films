// Monsoon Matinee
// All lengths in metres. Y up, camera looks into +Z. Radiances stay linear
// through the mirror, spray, extinction and lens passes.
use std::f32::consts::{PI,TAU};
use std::ops::{Add,AddAssign,Sub,Mul,Div,Neg};

#[derive(Clone,Copy,Default,Debug)]
struct V{x:f32,y:f32,z:f32}
const fn v(x:f32,y:f32,z:f32)->V { V{x,y,z} }
const O:V=v(0.,0.,0.);
const X:V=v(1.,0.,0.);
const Y:V=v(0.,1.,0.);
const Z:V=v(0.,0.,1.);
const W:V=v(1.,1.,1.);
impl Add for V{type Output=V;fn add(self,b:V)->V{v(self.x+b.x,self.y+b.y,self.z+b.z)}}
impl AddAssign for V{fn add_assign(&mut self,b:V){*self=*self+b}}
impl Sub for V{type Output=V;fn sub(self,b:V)->V{v(self.x-b.x,self.y-b.y,self.z-b.z)}}
impl Neg for V{type Output=V;fn neg(self)->V{O-self}}
impl Mul<f32> for V{type Output=V;fn mul(self,s:f32)->V{v(self.x*s,self.y*s,self.z*s)}}
impl Mul<V> for V{type Output=V;fn mul(self,b:V)->V{v(self.x*b.x,self.y*b.y,self.z*b.z)}}
impl Div<f32> for V{type Output=V;fn div(self,s:f32)->V{self*(1./s)}}
impl V {
 fn dot(self,b:V)->f32{self.x*b.x+self.y*b.y+self.z*b.z}
 fn cross(self,b:V)->V{v(self.y*b.z-self.z*b.y,self.z*b.x-self.x*b.z,self.x*b.y-self.y*b.x)}
 fn sq(self)->f32{self.dot(self)}
 fn n(self)->V{self/self.sq().max(1e-18).sqrt()}
 fn rot(self,a:f32)->V{let(s,c)=a.sin_cos();v(self.x*c+self.z*s,self.y,self.z*c-self.x*s)}
 fn zrot(self,a:f32)->V{let(s,c)=a.sin_cos();v(self.x*c-self.y*s,self.x*s+self.y*c,self.z)}
 fn max(self)->f32{self.x.max(self.y).max(self.z)}
 fn mix(self,b:V,f:f32)->V{self+(b-self)*f}
}
fn sat(a:f32)->f32{a.clamp(0.,1.)}
fn s(a:f32,b:f32,x:f32)->f32{let h=sat((x-a)/(b-a));h*h*(3.-2.*h)}
fn lerp(a:f32,b:f32,f:f32)->f32{a+(b-a)*f}
fn sq(a:f32)->f32{a*a}
fn frac(a:f32)->f32{a-a.floor()}
fn pulse(a:f32)->f32{1./(1.+a*a)}
fn hash(mut x:u32)->u32{
 x^=x>>16;x=x.wrapping_mul(0x7feb352d);x^=x>>15;x=x.wrapping_mul(0x846ca68b);x^(x>>16)
}
fn rnd(x:u32)->f32{hash(x) as f32 * (1./4294967296.)}
fn h2(x:i32,y:i32)->f32{rnd((x as u32).wrapping_mul(0x6a365a93)^(y as u32).wrapping_mul(0x51ed2d79))}
fn noise(x:f32,y:f32)->f32{
 let (a,b)=(x.floor() as i32,y.floor() as i32);
 let(u,w)=(s(0.,1.,x-a as f32),s(0.,1.,y-b as f32));
 lerp(lerp(h2(a,b),h2(a+1,b),u),lerp(h2(a,b+1),h2(a+1,b+1),u),w)
}
struct Rng(u32);
impl Rng{fn f(&mut self)->f32{self.0=self.0.wrapping_add(1);rnd(self.0)}
 fn a(&mut self,a:f32,b:f32)->f32{lerp(a,b,self.f())}
 fn pick(&mut self,set:&[V])->V{set[(self.f()*set.len() as f32) as usize %set.len()]}
}
#[derive(Clone,Copy)]
struct Space{p:V,x:V,y:V,z:V}
impl Space{
 fn pos(self,p:V)->V{self.p+self.vec(p)}
 fn vec(self,p:V)->V{self.x*p.x+self.y*p.y+self.z*p.z}
 fn new(p:V,yaw:f32,roll:f32)->Self{Self{p,x:X.zrot(roll).rot(yaw),y:Y.zrot(roll).rot(yaw),z:Z.rot(yaw)}}
 fn child(self,p:V,x:V,y:V,z:V)->Self{Self{p:self.pos(p),x:self.vec(x),y:self.vec(y),z:self.vec(z)}}
}
#[derive(Clone,Copy,PartialEq)]
enum Kind{Flat,Glow,Wall,Enamel,Tin,Chrome,Gold,Canvas,Tyre,Glass,Shirt,Stone,Window}
use Kind::*;
#[derive(Clone,Copy)]
struct M{c:V,k:Kind}
fn m(c:V,k:Kind)->M{M{c,k}}
fn paint(c:V)->M{m(c,Flat)}
fn lit(c:V)->M{m(c,Glow)}
fn wall(c:V)->M{m(c,Wall)}
fn wet(c:V)->M{m(c,Enamel)}
const INK:V=v(0.007,0.011,0.017);
const IRON:M=M{c:v(0.019,0.025,0.033),k:Tin};
const BRASS:M=M{c:v(0.55,0.248,0.052),k:Gold};
const SILVER:M=M{c:v(0.74,0.8,0.87),k:Chrome};
const RUBBER:M=M{c:v(0.009,0.012,0.015),k:Tyre};
const AMBER:V=v(1.,0.367,0.068);
const PEACH:V=v(1.,0.55,0.21);
const TEAL:V=v(0.08,0.66,0.77);
#[derive(Clone,Copy)]
struct Vert{p:V,n:V}
#[derive(Clone,Copy)]
struct Tri{a:Vert,b:Vert,c:Vert,m:M}
#[derive(Clone,Copy)]
struct Lamp{p:V,c:V,r:f32,halo:f32}
struct Stage{
 space:Space, triangles:Vec<Tri>, glass:Vec<Tri>, lamps:Vec<Lamp>, t:f32, driver:Space, head:V,
}
impl Stage{
 fn new(t:f32)->Self{
 let b=Space::new(O,0.,0.);Self{space:b,driver:b,head:O,triangles:Vec::with_capacity(200000),glass:vec![],lamps:vec![],t}
 }
 fn light(&mut self,p:V,c:V,r:f32,halo:f32){self.lamps.push(Lamp{p:self.space.pos(p),c,r,halo})}
 fn add(&mut self,a:Vert,b:Vert,c:Vert,mat:M){
  let tri=Tri{a,b,c,m:mat};
  if mat.k==Glass{self.glass.push(tri)}else{self.triangles.push(tri)}
 }
 fn quad(&mut self,a:V,b:V,c:V,d:V,mat:M){
  let sp=self.space;
  let (a,b,c,d)=(sp.pos(a),sp.pos(b),sp.pos(c),sp.pos(d));
  let n=(c-a).cross(d-b).n();
  let (a,b,c,d)=(Vert{p:a,n},Vert{p:b,n},Vert{p:c,n},Vert{p:d,n});
  self.add(a,b,c,mat);self.add(a,c,d,mat);
 }
 fn face(&mut self,p:V,u:V,w:V,mat:M){
  self.quad(p-u-w,p+u-w,p+u+w,p-u+w,mat)
 }
 fn block(&mut self,p:V,size:V,mat:M){
  let(x,y,z)=(X*(size.x*0.5),Y*(size.y*0.5),Z*(size.z*0.5));
  for r in [-1.,1.]{
   self.face(p+x*r,y,z,mat);self.face(p+y*r,z,x,mat);self.face(p+z*r,x,y,mat);
  }
 }
 fn mesh<F:Fn(f32,f32)->V>(&mut self,nu:usize,nv:usize,mat:M,f:F){
  let sp=self.space;let mut row=Vec::with_capacity((nu+1)*(nv+1));
  for j in 0..=nv{for i in 0..=nu{
   row.push(Vert{p:sp.pos(f(i as f32/nu as f32,j as f32/nv as f32)),n:O});
  }}
  let span=nu+1;
  for j in 0..=nv{for i in 0..=nu{
   let id=i+j*span;
   let u=row[id+usize::from(i<nu)].p-row[id-usize::from(i>0)].p;
   let q=row[id+span*usize::from(j<nv)].p-row[id-span*usize::from(j>0)].p;
   row[id].n=u.cross(q).n();
  }}
  for j in 0..nv{for i in 0..nu{
   let a=i+j*span;let b=a+span;
   self.add(row[a],row[a+1],row[b+1],mat);self.add(row[a],row[b+1],row[b],mat);
  }}
 }
 fn ball(&mut self,p:V,r:V,mat:M,n:usize){
  self.mesh(n,(n/2).max(3),mat,|u,w|{
   let (x,z)=(u*TAU).sin_cos();let(y,rho)=((w-0.5)*3.138).sin_cos();
   p+v(x*rho,y,z*rho)*r
  })
 }
 fn pipe(&mut self,p:V,q:V,r:f32,mat:M,n:usize){
  let z=(q-p).n();let x=z.cross(if z.y.abs()<0.7{Y}else{Z}).n()*r;let y=z.cross(x);
  self.mesh(n,1,mat,|u,w|{let (c,h)=(u*TAU).sin_cos();p.mix(q,w)+x*c+y*h})
 }
 fn rod(&mut self,p:V,q:V,r:f32,mat:M){
  let z=(q-p).n();let x=z.cross(if z.y.abs()<0.7{Y}else{Z}).n()*r;let y=z.cross(x);
  self.face((p+q)*0.5,(q-p)*0.5,x,mat);self.face((p+q)*0.5,(q-p)*0.5,y,mat)
 }
 fn curve<F:Fn(f32)->V>(&mut self,n:usize,sides:usize,r:f32,mat:M,f:F){
  self.mesh(n,sides,mat,|u,w|{
   let z=(f((u+0.001).min(1.))-f((u-0.001).max(0.))).n();
   let x=z.cross(if z.z.abs()<0.87{Z}else{Y}).n()*r;
   let(c,h)=(w*TAU).sin_cos();f(u)+x*c+z.cross(x)*h
  })
 }
 fn circle(&mut self,p:V,x:V,y:V,mat:M,n:usize){
  let sp=self.space;let nrm=sp.vec(x.cross(y).n());
  let c=Vert{p:sp.pos(p),n:nrm};let mut old=Vert{p:sp.pos(p+x),n:nrm};
  for i in 1..=n{let (a,b)=(i as f32*TAU/n as f32).sin_cos();
   let new=Vert{p:sp.pos(p+x*b+y*a),n:nrm};self.add(c,old,new,mat);old=new;
  }
 }
 fn orb(&mut self,p:V,r:f32,c:V,halo:f32){self.ball(p,W*r,lit(c),8);self.light(p,c,r,halo)}
}

#[derive(Clone,Copy)]
struct View{w:usize,h:usize,eye:V,f:f32,cx:f32,cy:f32}
impl View{
 fn project(self,p:V)->V{let q=p-self.eye;v(self.cx+self.f*q.x/q.z,self.cy-self.f*q.y/q.z,q.z)}
 fn ray(self,x:f32,y:f32)->V{v((x-self.cx)/self.f,(self.cy-y)/self.f,1.)}
}
#[derive(Clone,Copy)]
struct Sample{n:V,m:M,d:f32}
struct Image{w:usize,h:usize,c:Vec<V>}
impl Image{
 fn new(w:usize,h:usize)->Self{Self{w,h,c:vec![O;w*h]}}
 fn get(&self,x:isize,y:isize)->V{self.c[y.clamp(0,self.h as isize-1) as usize*self.w+x.clamp(0,self.w as isize-1) as usize]}
 fn bilinear(&self,x:f32,y:f32)->V{
  let (i,j)=(x.floor() as isize,y.floor() as isize);
  self.get(i,j).mix(self.get(i+1,j),frac(x)).mix(self.get(i,j+1).mix(self.get(i+1,j+1),frac(x)),frac(y))
 }
}
struct Frame{cam:View,img:Image,z:Vec<f32>}
impl Frame{
 fn new(cam:View)->Self{Self{cam,img:Image::new(cam.w,cam.h),z:vec![0.;cam.w*cam.h]}}
 fn model(&mut self,stage:&Stage,glass:bool){
  let cam=self.cam;let mut data=vec![Sample{n:O,m:paint(O),d:0.};cam.w*cam.h];
  for tr in if glass{&stage.glass}else{&stage.triangles}{
   let (a,b,c)=(tr.a,tr.b,tr.c);let z=cam.eye.z+0.045;
   if a.p.z<z || b.p.z<z || c.p.z<z{
    if a.p.z.max(b.p.z).max(c.p.z)<z{continue}
    let mut u=[a;4];let mut num=0;
    for (l,r) in [(a,b),(b,c),(c,a)]{
     if l.p.z>=z{u[num]=l;num+=1}
     if (l.p.z>=z)!=(r.p.z>=z){let h=(z-l.p.z)/(r.p.z-l.p.z);
      u[num]=Vert{p:l.p.mix(r.p,h),n:l.n.mix(r.n,h)};num+=1
     }
    }
    for i in 2..num{raster(&mut data,cam,u[0],u[i-1],u[i],tr.m)}
   }else{raster(&mut data,cam,a,b,c,tr.m)}
  }
  for j in 0..cam.h{
   for i in 0..cam.w{
    let id=j*cam.w+i;
    let sam=data[id];let ray=cam.ray(i as f32+0.5,j as f32+0.5);
    if sam.d==0.{
     if !glass {self.img.c[id]=sky(ray); }
     continue
    }
    if sam.d<self.z[id]{continue}
    let p=cam.eye+ray/sam.d;
    let n=(sam.n * -sam.n.dot(ray).signum()).n();
    let c=if glass{self.z[id]=sam.d;windscreen(stage,self.img.c[id],p,n,ray.n())}else{
     self.z[id]=sam.d;
     let mut albedo=shade(stage,p,n,ray.n(),sam.m);
     if cam.eye.y>0.&&sam.m.k!=Glow{
      albedo=albedo*occlusion(cam,&data,id,n,1./sam.d,ray);
     }
     mist(albedo,ray,1./sam.d)
    };
    self.img.c[id]=c;
   }
  }
 }
}
fn raster(data:&mut[Sample],cam:View,a:Vert,b:Vert,c:Vert,mat:M){
 let(p,q,r)=(cam.project(a.p),cam.project(b.p),cam.project(c.p));
 let x0=p.x.min(q.x).min(r.x).max(0.) as usize;
 let x1=(p.x.max(q.x).max(r.x)+1.).min(cam.w as f32) as usize;
 let y0=p.y.min(q.y).min(r.y).max(0.) as usize;
 let y1=(p.y.max(q.y).max(r.y)+1.).min(cam.h as f32) as usize;
 if x1<=x0||y1<=y0{return}
 let(l,h)=(q-p,r-p);
 let area=l.x*h.y-l.y*h.x;
 if area.abs()<0.0001{return}
 let (ux,uy,vx,vy)=(h.y/area,-h.x/area,-l.y/area,l.x/area);
 let(d0,d1,d2)=(1./p.z,1./q.z,1./r.z);
 let n0=a.n*d0;let n1=b.n*d1-n0;let n2=c.n*d2-n0;
 for j in y0..y1{
  let row=&mut data[j*cam.w..(j+1)*cam.w];
  let y=j as f32+0.5-p.y;
  for i in x0..x1{
   let x=i as f32+0.5-p.x;
   let u=ux*x+uy*y;let w=vx*x+vy*y;
   if u.min(w)< -0.00001 || u+w>1.00001{continue}
   let d=d0+(d1-d0)*u+(d2-d0)*w;
   if d>row[i].d{row[i]=Sample{n:n0+n1*u+n2*w,m:mat,d}}
  }
 }
}

fn sky(r:V)->V{
 let h=r.y.max(0.);
 let clouds=noise(r.x*4.,r.y*5.)*0.5+noise(r.x*13.,r.y*9.)*0.26+noise(r.x*30.,r.y*17.)*0.08;
 v(0.243,0.528,0.746).mix(v(0.048,0.153,0.367),s(0.,0.441,h))*(0.83+clouds*0.36)
}
fn mist(c:V,r:V,z:f32)->V{
 let d=(z-2.).max(0.);
 let fog=1.-(-d*(0.00061+0.000142*d)).exp();
 let haze=v(0.117,0.307,0.51).mix(v(0.042,0.156,0.337),s(0.,0.4,r.y));
 let city=AMBER*(0.21*pulse((r.x+0.116)*19.)*pulse((r.y-0.05)*12.));
 c.mix(haze+city,fog)
}
// Angular model of the street lighting used by chrome, wet paint and glass.
// Conserves the silhouettes of shop lights crossing the coachwork.
fn street(p:V,r:V)->V{
 let from_right=s(-0.16,0.23,r.x);
 let high=s(0.09,0.75,r.y);
 let angle=r.z/(r.x.abs()+0.27);
 let k=frac(angle*3.37+p.z*0.12)-0.5;
 let stripes=pulse(k*15.);
 let base=v(0.018,0.036,0.066).mix(v(0.137,0.314,0.604),high);
 let awning=v(0.07,0.29,0.36)+AMBER*(0.32+stripes*1.23);
 let cinema=AMBER*(0.25+1.94*stripes+1.8*pulse((r.y-0.46)*65.));
 let gradient=awning.mix(cinema,from_right)*pulse((r.y-0.31)*5.4);
 let horizon=v(0.18,0.34,0.41)*pulse((r.y-0.015)*65.);
 base+gradient+horizon+v(0.85,0.65,0.39)*(stripes*pulse((r.y+0.24)*9.))
}
fn shade(stage:&Stage,p:V,n:V,dir:V,mat:M)->V{
 let M{c,k}=mat;
 if k==Glow{return c}
 let h=sat(n.y*0.57+0.43);let low=s(1.8,0.,p.y);
 let mut sky=v(0.258,0.456,0.775)*(0.51+h*1.16+n.z*0.16-n.x*0.21);
 let cinema=s(27.,16.,p.z)*s(6.,10.,p.z)*s(6.,2.,p.y)*s(-3.8,4.1,p.x);
 let market=s(-0.6,-3.7,p.x)*s(4.,2.3,p.y);
 let onstage=s(3.6,5.3,p.x)*s(7.,9.6,p.z)*s(24.,19.,p.z);
 let warm=PEACH*(cinema*(0.75+0.85*n.x+0.44*n.y).max(0.14)+onstage*0.49);
 let bounce=AMBER*(market*(0.96-0.27*n.x)*(0.4+0.6*sq((p.z*2.03).sin())));
 sky=sky*(1.-low*0.30);
 let light=sky+warm+bounce;
 let shadow=0.44+0.56*s(0.,0.52,p.y);
 let mut shaded=c*light*shadow;
 let u=p.x+p.z*0.973;let q=p.y+0.19*p.z;
 let f=sat(1.+n.dot(dir));let f4=sq(sq(f));let r=dir-n*(2.*dir.dot(n));
 match k{
  Wall=>{
   let grains=noise(u*143.,q*137.);
   let cracks=noise(u*19.,p.y*2.);
   let stain=noise(u*1.7,p.y*0.93)+0.37*cracks+grains*0.2;
   let wash=0.72+0.25*stain+0.15*grains-0.32*s(0.68,0.2,stain)-0.14*cracks;
   shaded*wash+v(0.016,0.019,0.022)*h*h
  },
  Enamel|Tin=>{
   let bead=if k==Enamel{wet_finish(p,n,stage.t)}else{0.};
   let nx=(noise(p.z*40.+p.x*91.,p.y*75.)-0.5)*0.021+bead*0.094;
   let strength=if k==Tin{0.042}else{0.108};
   let glint=street(p,r+X*nx)*(strength*(0.62+0.45*h)+f4*0.48+bead*0.216);
   shaded+glint+PEACH*(pulse(37.*(r.y-0.54))*pulse(6.*(r.x-0.71))*cinema*0.66)
  },
  Gold|Chrome=>{
   let shine=street(p,r);
   c*(shine*1.34+light*0.15+W*(f4*0.12))
  },
  Canvas=>{
   let stitch=noise(u*44.,p.y*61.);
   let grime=noise(u*5.,p.y*7.);
   let sheen=(0.025+0.07*f4)*(0.2+0.8*stitch);
   shaded*(0.69+0.31*grime+0.26*stitch)+street(p,r)*sheen
  },
  Tyre=>shaded*(0.7+0.56*noise(u*91.,q*115.))+v(0.051,0.069,0.088)*(f4+0.22*sq(sq(h))),
  Shirt=>c*(light*(0.64+0.42*h)+v(0.068,0.037,0.025))*(0.86+0.2*noise(u*94.,p.y*77.)),
  Stone=>{
   let d=noise(u*17.,q*24.);
   shaded*(0.69+d*0.42)+street(p,r)*(0.038+0.14*f4)*(0.33+0.67*d)
  },
  Window=>shaded+v(0.022,0.052,0.099)+TEAL*(0.024*pulse((r.y-0.21)*15.)),
  _=>shaded
 }
}
fn wiper(t:f32)->f32{0.04+1.02*(5.71*t).sin()}
fn windscreen(stage:&Stage,bg:V,p:V,n:V,dir:V)->V{
 let d=p-stage.driver.p;
 let x=d.dot(stage.driver.x);let y=d.dot(stage.driver.y)-1.068;
 let a=x.atan2(y);let sweep=(a-wiper(stage.t)).abs();
 let dry=s(0.26,0.1,sweep)*s(0.55,0.41,(x*x+y*y).sqrt());
 let u=x*72.;let w=y*69.+stage.t*1.43;
 let drops=beads(u,w)+0.67*beads(u*1.63,w*2.21+stage.t*1.21);
 let drips=pulse((noise(187.*x,2.*y+stage.t*2.1)-0.77)*36.);
 let mask=(drops+drips*0.113)*(1.-dry);
 let cos=dir.dot(n);
 let r=dir-n*(2.*cos)+v(0.05,0.21,0.)*mask;
 let layer=street(p,r);
 let weight=0.075+0.14*sat(x.abs()*2.)+0.45*sq(1.+cos);
 bg*v(0.79,0.86,0.91)+layer*(weight+mask*0.54)+v(0.12,0.28,0.45)*(0.034+mask*0.38)
}


// A rounded projecting canopy, laid out by arc length so each incandescent
// globe has the same spacing around the bend and down the receding side.
fn rim(u:f32,y:f32,out:f32)->V{
 let radius=1.52;let bend=2.04;let len=PI*0.5*radius;
 let a=((u-bend)/radius).clamp(0.,PI*0.5);
 v(3.54-(radius+out)*a.sin()+(bend-u).max(0.),y,10.72-(radius+out)*a.cos()+(u-bend-len).max(0.))
}
fn cinema(b:&mut Stage){
 let plaster=wall(v(0.63,0.48,0.296));
 let petrol=wall(v(0.029,0.109,0.122));
 let wine=wet(v(0.29,0.021,0.013));
 let wine2=wet(v(0.083,0.009,0.012));
 let ivory=m(v(0.61,0.47,0.305),Tin);
 let dark=paint(INK);
 let tube=lit(v(3.8,1.29,0.26));let ice=lit(v(0.092,1.84,1.69));
 // Massing and faience ribs of the upper storeys.
 b.block(v(9.05,5.,14.77),v(7.,10.,13.2),plaster);
 b.block(v(7.82,7.,14.86),v(5.74,10.,4.92),petrol);
 for (y,z) in [(3.08,13.62),(4.49,13.8),(6.92,13.36),(7.36,13.68),(9.92,13.51)]{
  b.block(v(8.69,y,14.77),v(6.99,0.175,z),petrol);
  b.block(v(8.69,y+0.113,14.77),v(7.06,0.05,z+0.08),ivory);
 }
 for j in 0..13{
  let z=8.8+j as f32*0.98;
  if (z-14.75).abs()<2.55{continue}
  b.block(v(5.477,5.64,z),v(0.164,2.1,0.698),petrol);
  b.face(v(5.384,5.64,z),Z*0.3,Y*0.953,lit(PEACH*(0.13+0.7*rnd(110+j))));
  for h in [-0.61,0.,0.61]{
   b.block(v(5.35,5.64+h,z),v(0.073,0.052,0.695),dark)
  }
  b.block(v(5.34,5.67,z),v(0.099,2.09,0.045),dark);
 }
 for j in -8i32..=8{
  let ratio=j.abs() as f32/8.;let z=14.86+j as f32*0.285;
  let height=10.-ratio*3.7;
  let x=4.62+ratio*0.32;
  let a=if j%2==0{ivory}else{BRASS};
  b.block(v(x,4.+height*0.5,z),v(0.84,height,0.17),a);
  if j%2!=0{b.block(v(x-0.44,4.2+height*0.5,z),v(0.047,height-0.42,0.043),ice)}
 }
 for j in -2i32..=2{
  let z=14.86+j as f32*1.17;
  let height=6.64-j.abs() as f32*0.31;
  b.block(v(4.6,height,z),v(1.05,0.22,1.21),petrol);
  b.block(v(4.05,height,z),v(0.05,0.073,1.23),tube);
 }
 // A stepped blade above the entrance.
 b.block(v(4.20,7.23,14.72),v(1.94,5.56,0.83),wine2);
 for j in 0..5{
  let x=3.177-0.006*j as f32;
  let z=14.72-0.31+j as f32*0.155;
  b.block(v(x,7.28,z),v(0.088,5.5,0.103),if j%2==0{tube}else{BRASS});
 }
 for j in 0..3{
  let y=4.93+j as f32*0.175;
  b.block(v(4.22,y,14.72),v(2.43,0.099,0.965),ice);
 }
 for x in [3.26,3.57,3.88,4.19,4.50]{
  b.block(v(x,7.58,14.265),v(0.063,4.49,0.09),if x<3.65{tube}else{BRASS})
 }
 // Recessed ticket hall, paired brass doors, luminous etched glass.
 b.block(v(5.21,1.49,14.73),v(0.66,2.98,13.72),petrol);
 b.block(v(4.99,0.157,14.83),v(1.94,0.202,13.24),m(v(0.175,0.122,0.079),Stone));
 for j in 0..10{
  let z=9.44+1.162*j as f32;
  b.block(v(4.79,1.51,z),v(0.219,2.49,1.088),BRASS);
  b.face(v(4.673,1.527,z),Z*0.48,Y*1.148,lit(PEACH*(0.38+0.25*rnd(19+j))));
  for i in 0..2{
   let u=z-0.23+i as f32*0.46;
   b.block(v(4.61,0.57,u),v(0.154,0.664,0.43),wine2);
   b.block(v(4.606,1.27,u),v(0.13,0.058,0.52),BRASS);
   b.pipe(v(4.54,1.03,u),v(4.54,1.48,u),0.021,BRASS,7);
   for sign in [-1.,1.]{
    b.rod(v(4.621,1.43,u),v(4.621,2.18,u+0.219*sign),0.017,BRASS)
   }
  }
  b.block(v(4.56,1.51,z),v(0.115,2.5,0.05),wine2);
  b.block(v(4.60,2.25,z),v(0.16,0.093,1.15),wine2);
  b.block(v(4.55,2.72,z),v(0.29,0.12,1.18),BRASS);
 }
 for (i,z) in [8.68,11.67,15.13,18.64,21.03].iter().enumerate(){
  let z=*z;
  b.block(v(4.59,1.53,z),v(0.85,3.06,0.702),wine2);
  for sign in [-1.,1.]{
   b.block(v(4.135,1.61,z+sign*0.292),v(0.119,2.66,0.123),BRASS);
   b.block(v(4.067,1.72,z+sign*0.221),v(0.051,2.06,0.035),tube);
  }
  for h in [0.29,0.44,2.61,2.71,2.81]{
   b.block(v(4.59,h,z),v(1.12,0.076,0.804),if h>0.4{BRASS}else{petrol});
  }
  b.ball(v(4.095,1.93,z),v(0.146,0.302,0.151),lit(PEACH*2.8),12);
  b.light(v(3.957,1.92,z),PEACH*3.,0.137,0.11);
  if i==0||i==3{
   // Silkscreen sun and wave motifs inside backlit display cases.
   let p=v(4.142,1.535,z-0.782);
   b.block(p,v(0.28,2.156,0.898),BRASS);
   b.face(p-X*0.146,Z*0.401,Y*0.986,lit(v(0.52,0.076,0.019)));
   b.circle(p-X*0.155+Y*0.363,Z*0.297,Y*0.297,lit(PEACH*1.94),32);
   for j in 0..5{
    let y=j as f32*0.166-0.832;
    b.quad(p+v(-0.17,y,-0.401),p+v(-0.17,y+0.3,0.401),p+v(-0.17,y+0.18,0.401),p+v(-0.17,y-0.11,-0.401),lit(v(0.012,0.071,0.091)));
   }
  }
 }
 // Tiled sidewalk with bevelled curb and shallow steps.
 b.block(v(4.84,0.056,14.1),v(3.19,0.124,21.),m(v(0.25,0.20,0.156),Stone));
 for i in 0..25{
  let z=3.99+i as f32*0.906;
  b.block(v(3.203,0.047,z),v(0.274,0.176,0.887),m(v(0.195,0.157,0.128),Stone));
  b.block(v(3.75,0.119,z),v(0.816,0.008,0.016),dark)
 }
 for j in 0..4{
  b.block(v(3.49+0.395*j as f32,0.122,14.15),v(0.011,0.007,20.72),dark)
 }
 let run=14.23;
 b.mesh(86,1,ivory,|u,w|{let p=rim(u*run,2.88,0.);p.mix(v(5.7,2.88,9.2+11.33*u),w)});
 b.mesh(86,1,wine,|u,w|rim(u*run,2.88+w*1.096,0.));
 b.mesh(86,1,BRASS,|u,w|rim(u*run,3.978,-1.19*w));
 // Concentric bronze and neon mouldings.
 for (y,dy,dr,a) in [
 (2.87,0.089,0.051,wine2),(2.928,0.035,0.072,tube),(2.97,0.043,0.047,BRASS),
 (3.133,0.038,0.043,BRASS),(3.196,0.021,0.057,tube),(3.477,0.516,0.008,wine2),
 (3.754,0.037,0.051,tube),(3.801,0.053,0.061,BRASS),(3.96,0.056,0.078,BRASS),
 (4.014,0.058,0.09,ice),(4.061,0.038,0.08,BRASS)]{
  b.mesh(84,1,a,|u,w|rim(u*run,y+(w-0.5)*dy,dr));
  b.mesh(84,1,a,|u,w|rim(u*run,y-dy*0.5,dr-w*(dr+0.02)));
  b.mesh(84,1,a,|u,w|rim(u*run,y+dy*0.5,dr-w*dr));
 }
 for i in 0..20{
  let u=0.356+i as f32*0.712;
  for j in -4..=4{
   let e=j as f32*0.076;
   let h=(sq(0.319)-sq(e)).max(0.001).sqrt();
   let a=rim(u+e*0.12,3.315,0.035);
   let d=rim(u+e,3.315+h,0.035);
   b.rod(a,d,0.014,BRASS);
   b.rod(d,rim(u+e*0.93,3.32+h*0.88,0.036),0.015,tube);
  }
  b.pipe(rim(u,3.30,0.029),rim(u,3.665,0.029),0.021,BRASS,6);
  b.orb(rim(u,3.328,0.069),0.049,PEACH*3.,0.023);
  for a in [-1.,1.]{
   b.rod(rim(u,3.259,0.044),rim(u+0.349*a,3.39,0.044),0.014,BRASS);
   b.rod(rim(u+0.35*a,3.39,0.044),rim(u+0.35*a,3.68,0.044),0.011,BRASS)
  }
 }
 let time=b.t;
 for j in 0..2{
  for i in 0..82{
   let u=0.081+i as f32*0.174;
   let chase=((i as f32/9.-time*1.31+j as f32*0.21)*TAU).cos();
   let q=0.173+7.9*s(-0.28,0.84,chase);
   let p=rim(u,3.063+j as f32*0.812,0.066);
   b.orb(p,0.056,v(1.,0.486,0.137)*q,0.045);
  }
 }
 for j in 0..5{
  let dist=0.16+j as f32*0.514;
  let n=52-j*3;let radius=0.044+(j%2) as f32*0.008;
  for i in 0..n{
   let f=i as f32/n as f32;
   let u=(2.+dist)+(run-2.1-dist)*f;
   let p=rim(u,2.824,-dist);
   let a=0.92+3.*s(-0.84,0.71,((f*4.36+time*0.86+j as f32*0.19)*TAU).cos());
   b.orb(p,radius,PEACH*a,0.032)
  }
  b.block(v(2.+dist,2.857,15.55),v(0.085,0.062,9.54),wine2);
 }
 for i in 0..5{
  let z=10.02+i as f32*2.26;
  b.light(v(3.3,2.58,z),AMBER*1.2,0.71,0.056)
 }
}


// Four and five storey tenements, deep eaves, open galleries and ironwork.
fn buildings(b:&mut Stage){
 let mut g=Rng(5480);
 let old=[v(0.22,0.34,0.34),v(0.34,0.32,0.238),v(0.083,0.179,0.229),v(0.25,0.17,0.112),v(0.131,0.246,0.225)];
 let soot=paint(INK);
 for sign in [-1.,1.]{
  let mut start=if sign<0.{5.6}else{21.2};
  for h in 0..6{
   let size=g.a(6.8,9.8);let z=start+0.5*size;
   let x=sign*g.a(4.91,5.76);
   let floors=g.a(2.,5.72) as i32;
   let top=2.94+floors as f32*2.72;
   let a=g.pick(&old);let plaster=wall(a);
   let trim=wall(a*1.41);
   b.block(v(x+sign*3.,top*0.5,z),v(6.,top,size-0.136),plaster);
   for j in 0..=floors{
    let y=2.94+j as f32*2.72;
    let edge=g.a(0.38,0.8);
    b.block(v(x-sign*0.16,y,z),v(0.59,0.23,size),trim);
    b.block(v(x-sign*0.3,y-0.174,z),v(0.6,0.102,size+0.08),soot);
    if j==floors{continue}
    let balcony=g.f()<0.72;
    if balcony{
     b.block(v(x-sign*edge*0.49,y,z),v(edge+0.04,0.218,size),plaster);
     for dy in [0.33,0.91,1.05]{
      b.block(v(x-sign*edge,y+dy,z),v(0.06,0.064,size),IRON);
     }
     let n=(size*5.4) as i32;
     for k in 0..n{
      let u=start+size*k as f32/n as f32;
      b.rod(v(x-sign*edge,y+0.07,u),v(x-sign*edge,y+1.045,u),0.018,IRON);
     }
    }
    let n=(size/1.74) as i32;
    for k in 0..n{
     let u=start+size*(k as f32+0.5)/n as f32;
     let p=v(x-sign*0.068,y+1.34,u);
     b.block(p,v(0.15,1.93,1.24),trim);
     b.block(p-X*(0.087*sign),v(0.088,1.83,1.11),soot);
     let pane=if g.f()<0.29{lit(PEACH*g.a(0.14,0.92))}else{m(INK,Window)};
     b.face(p-X*(0.146*sign),Y*0.828,Z*0.498,pane);
     b.block(p-X*(0.178*sign),v(0.075,1.79,0.064),IRON);
     b.block(p+Y*0.43-X*(0.178*sign),v(0.075,0.067,1.11),IRON);
     for sgn in [-1.,1.]{
      let q=p+Z*(sgn*0.66)-X*(sign*0.126);
      b.block(q,v(0.112,1.86,0.246),wall(a*0.35));
      if h<3{for t in 0..7{
       b.block(q-X*(sign*0.075)+Y*(t as f32*0.234-0.69),v(0.041,0.028,0.25),soot)
      }}
     }
     let p2=p-X*(0.224*sign)+Y*0.993;
     b.block(p2,v(0.551,0.179,1.65),trim);
     if balcony{
      let pt=v(x-sign*edge,y,u-0.842);
      b.pipe(pt,pt+Y*2.7,0.044,wall(a*0.46),5);
      b.rod(pt+Y*2.,pt+Y*2.62+Z*0.52,0.043,soot);
     }
    }
   }
   b.block(v(x-0.27*sign,top+0.4,z),v(0.26,0.84,size),plaster);
   b.block(v(x-0.29*sign,top+0.86,z),v(0.38,0.117,size),trim);
   let p=v(x-sign*0.35,0.02,start+0.31);
   b.pipe(p,p+Y*top,0.065,IRON,8);
   for i in 0..4{b.block(p+Y*(3.52+i as f32*2.7),v(0.27,0.071,0.25),soot)}
   let tank=v(x+0.6*sign,top+0.44,z+1.7);
   b.pipe(tank,tank+Y*1.8,0.804,soot,14);
   b.ball(tank+Y*1.77,v(0.81,0.2,0.81),IRON,12);
   start+=size;
  }
 }
 for _ in 0..13{
  let z=g.a(56.,97.);let x=g.a(-19.,19.);
  let h=g.a(4.4,11.6);
  b.block(v(x,h*0.5,z),v(g.a(4.4,7.9),h,6.43),wall(g.pick(&old)*0.55));
  b.block(v(x+0.64,h+0.354,z),v(2.541,1.,3.24),soot);
  b.rod(v(x,h,z),v(x,h+g.a(1.,4.),z),0.069,soot);
  for j in 0..8{
   for k in 0..4{
    let c=if g.f()<0.29{lit(PEACH*0.5)}else{soot};
    b.face(v(x-1.7+k as f32*1.131,h-1.56-j as f32*2.8,z-3.241),X*0.35,Y*0.696,c)
   }
  }
 }
 // The silhouette of a leaning coconut palm.
 for (i,p) in [v(-3.61,0.,19.9),v(3.82,0.,27.),v(-5.,0.,36.)].iter().enumerate(){
  let p=*p;let sign=if i==1{-1.}else{1.};
  let trunk=|u:f32|p+Y*((8.89+i as f32*1.29)*u)+X*(sign*(2.6*u-1.27*u*u))-Z*(0.84*u);
  b.curve(12,8,0.129,paint(v(0.019,0.018,0.017)),trunk);
  let crown=trunk(1.);
  for k in 0..21{
   let a=k as f32*2.399;let len=g.a(1.85,3.87);
   let h=g.a(0.5,4.4);
   let side=X.rot(a);let across=Z.rot(a);let t=b.t;
   let stem=|u:f32|crown+side*(len*u)+Y*(h*u-(h*0.76+1.14)*u*u)+across*(0.14*u*u*(t*2.6+a+u).sin());
   let leaf=paint(v(0.009,0.043,0.039)*g.a(0.28,1.2));
   b.curve(8,4,0.027,leaf,stem);
   for r in 1..20{
    let u=r as f32*0.05;
    let w=(PI*u).sin().sqrt()*0.38;
    for sign in [-1.,1.]{
     let v1=stem(u);
     let v2=v1+across*(w*sign)+side*(w*0.44)-Y*(w*g.a(0.74,1.45));
     b.quad(v1,stem(u+0.048),v2+side*0.053,v2,leaf)
    }
   }
  }
 }
}
fn cable(b:&mut Stage,p:V,q:V,sag:f32,r:f32,lights:bool){
 let t=b.t;
 let path=|u:f32| p.mix(q,u)+v(0.07*(t+u*4.).sin(),-sag,0.056*(u*5.+t*2.3).sin())*(4.*u*(1.-u));
 let mut prev=p;for i in 1..=24{let pt=path(i as f32/24.);b.rod(prev,pt,r,paint(INK*0.27));prev=pt;}
 if lights{for i in 1..23{
  let p=path(i as f32/23.);
  let c=if i%4==0{TEAL}else{PEACH};
  b.rod(p,p-Y*0.128,0.018,IRON);
  b.orb(p-Y*0.152,0.055,c*(2.+3.*rnd(i+46)),0.062);
 }}
}
fn utility(b:&mut Stage){
 let mut r=Rng(201014);
 for p in [v(-2.98,0.,11.3),v(-2.65,0.,21.1),v(3.42,0.,24.),v(-3.6,0.,32.5)]{
  let h=r.a(5.8,7.03);
  b.pipe(p,p+Y*h,0.099,wall(v(0.034,0.044,0.047)),9);
  for y in [h-0.09,h-0.5]{
   b.block(p+Y*y,v(1.12,0.08,0.098),IRON);
   for j in -2..=2{b.pipe(p+Y*y+X*(j as f32*0.215),p+Y*(y+0.164)+X*(j as f32*0.215),0.047,paint(INK),6)}
  }
  let x=if p.x>0.{-1.}else{1.};
  let a=p+Y*4.22;let d=a+v(x,0.41,0.);
  b.curve(9,6,0.032,IRON,|u|a.mix(d,u)+Y*((u*PI).sin()*0.21));
  b.ball(d,v(0.24,0.104,0.24),IRON,10);
  b.ball(d-Y*0.066,v(0.193,0.092,0.193),lit(PEACH*6.),10);
  b.light(d-Y*0.147,PEACH*4.81,0.126,0.19)
 }
 for _ in 0..7{
  let y=r.a(5.2,7.7);let z=r.a(9.,26.);
  cable(b,v(-4.49,y,z),v(4.49,y+r.a(-1.8,2.4),z+r.a(-6.,6.)),r.a(0.44,1.84),r.a(0.009,0.018),false);
  cable(b,v(-3.1,y,7.),v(-2.71,y+r.a(-0.44,0.7),21.4),r.a(0.27,1.7),0.013,false);
 }
 cable(b,v(-3.1,4.42,20.),v(3.9,4.87,22.),1.16,0.019,true);
 cable(b,v(-3.5,4.97,25.78),v(3.9,5.65,28.61),0.94,0.019,true);
}
fn market(b:&mut Stage){
 let mut g=Rng(550);
 let wood=paint(v(0.116,0.064,0.031));let litwood=paint(v(0.31,0.175,0.066));
 b.block(v(-4.44,0.016,17.4),v(2.76,0.196,25.2),m(v(0.131,0.112,0.105),Stone));
 for j in 0..7{
  let z=7.48+3.28*j as f32;let y=2.27+g.a(-0.23,0.17);
  let dx=-2.584+g.a(-0.296,0.227);let t=b.t;
  let cloth=[v(0.411,0.018,0.016),v(0.017,0.217,0.169),v(0.55,0.235,0.032),v(0.019,0.091,0.193)][j%4];
  let edge=|u:f32,h:f32|{
   let a=u*3.26+z-1.63;
   let ripple=0.043*(u*28.+h*0.77).sin()+0.017*(u*76.+2.*h).sin()+0.017*(u*13.+h*2.1+t*2.8+z).sin();
   v(dx-h*2.67+ripple,y+h*0.89+ripple-0.137*(h*PI).sin()-0.125*(u*PI).sin(),a)
  };
  for i in 0..12{
   let c=if i%3==0{cloth.mix(v(0.659,0.47,0.224),0.74)}else{cloth};
   let a=m(c,Canvas);
   b.mesh(6,6,a,|u,h|edge((u+i as f32)/12.,h));
   b.mesh(7,2,a,|u,h|{
    let p=edge((u+i as f32)/12.,0.);
    p+v(h*0.036*(t*6.+p.z*2.2).sin(),-h*(0.223+0.093*(u*PI).sin()),0.)
   });
  }
  b.mesh(18,2,m(cloth,Canvas),|u,w|edge(0.,u)-Y*(w*(0.2+0.041*(u*22.).sin())));
  for side in [0.,1.]{b.curve(23,5,0.012,paint(v(0.961,0.587,0.103)),|u|edge(u,0.)+v(0.015,-0.132-0.031*side,0.))}
  let p=edge(0.,0.);
  let q=edge(1.,0.);
  b.pipe(p-Y*p.y,p+Y*0.086,0.038,IRON,7);
  b.pipe(p-Y*0.046,q-Y*0.046,0.035,IRON,6);
  b.pipe(p,edge(0.,1.),0.029,IRON,6);
  b.pipe(p-Y*0.74,p-X*0.72,0.017,IRON,5);
  b.block(v(-4.75,1.38,z),v(0.66,2.56,3.24),wood);
  for i in 0..4{
   let z1=z-1.29+i as f32*0.823;
   let c=if i==1{TEAL*0.56}else{PEACH*g.a(0.15,0.66)};
   b.face(v(-4.397,1.477,z1),Y*0.722,Z*0.368,lit(c));
   b.block(v(-4.348,1.293,z1),v(0.085,0.077,0.802),wood);
   b.block(v(-4.358,1.541,z1),v(0.075,1.463,0.033),wood);
  }
  b.block(v(-3.517,0.47,z),v(1.34,0.805,3.11),wood);
  b.block(v(-3.429,0.778,z),v(1.464,0.118,3.126),litwood);
  let fruit=[v(0.97,0.224,0.012),v(0.72,0.036,0.009),v(0.311,0.531,0.021),v(0.91,0.478,0.036)];
  for i in 0..5{
   let dz=z-1.204+0.602*i as f32;
   let color=g.pick(&fruit);
   let p=v(-3.011,0.804,dz);
   for k in 0..4{
    b.block(p+v(0.232,-0.17*k as f32,0.),v(0.11,0.123,0.566),if k%2==0{wood}else{litwood});
   }
   for _ in 0..(if j<3{21}else{7}){
    let d=g.a(-0.242,0.242);
    let p=p+v(g.a(-0.14,0.154),0.046+0.146*(1.-(d/0.242).abs())+g.a(0.,0.054),d);
    b.ball(p,W*0.066,paint(color*g.a(0.66,1.44)),6);
   }
   if i==2||i==4{
    let pt=v(dx-0.236,y-0.075,dz);
    let aim=pt+v(0.046*(t*3.4+z).sin(),-g.a(0.201,0.373),0.058*(t*3.11+z).cos());
    b.rod(pt,aim,0.009,IRON);
    b.ball(aim,v(0.127,0.054,0.127),paint(v(0.161,0.039,0.018)),9);
    b.orb(aim-Y*0.057,0.063,PEACH*8.,0.167)
   }
  }
 }
}


fn limb(b:&mut Stage,a:V,c:V,r:f32,e:f32,mat:M){
 let axis=(c-a).n();
 let x=axis.cross(if axis.z.abs()<0.9{Z}else{X}).n();
 let z=axis.cross(x);
 b.mesh(10,7,mat,|u,w|{
  let (s,h)=(TAU*u).sin_cos();
  a.mix(c,w)+(x*h+z*s)*(lerp(r,e,w)*(1.+0.075*(w*16.+h*2.).sin()))
 })
}
fn umbrella(b:&mut Stage,p:V,clr:V,r:f32,phase:f32){
 let t=b.t;
 let tip=p+v(0.078+0.047*(t*2.3+phase).sin(),0.895,0.051*(t*1.7+phase).cos());
 b.pipe(p-Y*0.091,tip+Y*0.048,0.011,IRON,7);
 let old=b.space;
 b.space=old.child(tip,X.zrot(-0.13),Y.zrot(-0.13),Z);
 for i in 0..10{
  let arc=|u:f32,w:f32|{
   let a=(u+i as f32)*TAU*0.1;
   let h=(PI*u).sin();
   let x=1.-h*0.038;
   v(a.sin()*w*x,-0.387*w.powf(1.86)-0.039*w*w*h,a.cos()*w*x)*r
  };
  b.mesh(5,9,m(clr*(0.59+0.63*rnd(i+23)),Canvas),arc);
  b.curve(5,4,0.0045,IRON,|w|arc(0.,w)-Y*0.005);
  b.curve(4,4,0.004,paint(clr*0.28),|u|arc(u,1.));
 }
 b.space=old;
}
fn walker(b:&mut Stage,p:V,speed:f32,phase:f32,shirt:V,cloth:Option<V>,scale:f32){
 let main=b.space;
 let t=b.t;
 let q=t*speed.abs()*5.18+phase;
 let h=0.022*(q*2.).cos();
 let shift=0.033*q.sin();
 let dir=if speed>0.{PI}else{0.};
 let mut space=Space::new(p+Z*(speed*(t-2.7)),dir,0.);
 space.x=space.x*scale;space.y=space.y*scale;space.z=space.z*scale;
 b.space=space;
 let skin=paint(v(0.167,0.074,0.034));let pants=m(v(0.025,0.037,0.052),Shirt);
 let clothes=m(shirt,Shirt);
 for sign in [-1.,1.]{
  let top=v(sign*0.091,0.874+h,0.);
  let step=frac(q/TAU+if sign>0.{0.25}else{0.75});
  let planted=step<0.5;
  let step_z=if planted{step*2.}else{1.-s(0.5,1.,step)};
  let raise=if planted{0.}else{0.103*((step-0.5)*TAU).sin()};
  let stride=(step_z-0.5)*(PI/5.18)/scale;
  let knee=v(sign*0.093,0.481+raise*0.49,-0.051+stride*0.493-raise);
  let foot=v(sign*0.109,0.105+raise,stride);
  limb(b,top,knee,0.092,0.071,pants);limb(b,knee,foot,0.079,0.058,pants);
  b.ball(knee,W*0.072,pants,8);
  b.ball(foot-v(0.,0.052,0.051),v(0.074,0.062,0.144),RUBBER,9);
 }
 let mid=v(shift,1.184+h,-0.029);
 b.mesh(12,7,clothes,|u,w|{
  let (a,c)=(u*TAU).sin_cos();
  mid+v(a*(0.204+0.02*(w*6.).cos()),w*0.69-0.406,c*(0.141+0.026*(w*5.).cos()))
 });
 b.ball(mid+Y*0.238,v(0.239,0.096,0.139),clothes,12);
 b.pipe(mid+Y*0.237,mid+Y*0.38,0.075,skin,8);
 b.ball(mid+v(0.,0.467,-0.038),v(0.105,0.143,0.117),skin,11);
 b.ball(mid+v(0.,0.523,-0.011),v(0.121,0.111,0.134),paint(INK*0.46),12);
 b.ball(mid+v(0.,0.445,-0.144),v(0.029,0.045,0.035),skin,7);
 for sgn in [-1.,1.]{
  let a=mid+v(0.195*sgn,0.233,-0.025*q.sin()*sgn);
  let mut elbow=a+v(0.049*sgn,-0.294,-0.139*q.sin()*sgn);
  let mut palm=elbow+v(-0.022*sgn,-0.244,-0.087*q.sin()*sgn-0.087);
  if sgn<0.&&cloth.is_some(){
   elbow=a+v(-0.025,-0.272,-0.093);palm=mid+v(-0.126,0.128,-0.228)
  }
  b.ball(a,W*0.082,clothes,9);limb(b,a,elbow,0.083,0.057,clothes);
  b.ball(elbow,W*0.06,clothes,8);limb(b,elbow,palm,0.06,0.037,skin);
  b.ball(palm,v(0.046,0.062,0.047),skin,8);
  if sgn<0.{if let Some(c)=cloth{umbrella(b,palm,c,0.784,phase)}}
 }
 b.space=main;
}
fn extras(b:&mut Stage){
 walker(b,v(3.394,0.138,9.69),0.666,0.45,v(0.019,0.104,0.122),Some(v(0.671,0.015,0.034)),0.979);
 walker(b,v(3.974,0.124,13.67),-0.447,2.3,v(0.653,0.306,0.095),None,1.01);
 walker(b,v(3.539,0.123,17.99),0.754,4.8,v(0.033,0.106,0.108),Some(v(0.056,0.16,0.157)),1.063);
 walker(b,v(-2.128,0.01,10.91),-0.526,4.35,v(0.11,0.052,0.036),Some(v(0.014,0.057,0.099)),1.04);
 walker(b,v(-1.97,0.01,16.27),0.534,1.55,v(0.47,0.262,0.123),Some(v(0.543,0.137,0.021)),0.971);
 walker(b,v(-2.145,0.01,19.116),0.491,2.84,v(0.041,0.057,0.106),None,1.048);
 for i in 0..4{
  let s=if i%2==0{-1.}else{1.};
  let d=i as f32;
  let p=v(1.622*s,0.,32.35+d*3.88-s*(b.t-2.)*2.66);
  let body=wet(INK);
  b.ball(p+Y*0.615,v(0.868,0.451,1.879),body,16);
  b.block(p+Y*0.525,v(1.52,0.511,3.173),body);
  b.ball(p+Y*1.029,v(0.720,0.553,1.314),m(INK,Window),18);
  b.ball(p+Y*1.433,v(0.737,0.169,1.11),wet(v(0.745,0.287,0.016)),18);
  b.block(p+v(0.,0.404,-1.729),v(1.56,0.086,0.092),SILVER);
  for x in [-0.678,0.678]{
   b.ball(p+v(x,0.286,-1.082),v(0.139,0.303,0.303),RUBBER,12);
   b.rod(p+v(x,0.732,-1.278),p+v(x*0.767,1.453,-0.728),0.048,body)
  }
  for x in [-0.615,0.615]{
   let col=if s>0.{PEACH*4.}else{v(3.2,0.039,0.006)};
   b.orb(p+v(x,0.687,-1.636),0.091,col,0.143);
  }
 }
}


// The wheel marks the path. The instantaneous tangent orients the body.
// Motion is tangent-continuous through the start of the pass.
fn drive(t:f32)->(V,f32){
 let z=5.33+4.73*(4.-t);
 let dz=(z-5.33).max(0.);
 let x=-0.066+0.303*(z-5.33).min(0.)+1.251*(1.-(-0.2422*dz).exp());
 let yaw=(0.303*(-0.2422*dz).exp()).atan();
 (v(x,0.,z),yaw)
}
fn wheel(b:&mut Stage,pos:V,front:bool){
 let t=b.t;
 let hub=pos+Y*0.227;
 let side=if front{1.}else{pos.x.signum()};
 let spin=4.73*t/0.234;
 let axis=|a:f32|v(0.,a.cos(),a.sin());
 b.mesh(44,16,RUBBER,|u,w|{
  let (si,co)=(w*TAU).sin_cos();
  hub+axis(TAU*u)*(0.183+0.054*co)+X*(si*0.068)
 });
 b.pipe(hub-X*0.058,hub+X*0.058,0.165,IRON,32);
 for x in [-0.024,0.,0.024]{
  b.mesh(44,2,paint(INK*0.2),|u,w|hub+axis(u*TAU)*(0.238-1.8*x*x)+X*(x+0.004*(w-0.5)));
 }
 for sgn in [-1.,1.]{
  let p=hub+X*(sgn*0.059);
  b.circle(p,Y*0.153,Z*0.153,m(v(0.151,0.142,0.112),Tin),30);
  b.curve(32,6,0.009,SILVER,|u|p+axis(u*TAU)*0.151);
  b.circle(p+X*(sgn*0.003),Y*0.107,Z*0.107,IRON,28);
  b.ball(p,v(0.033,0.064,0.064),SILVER,13);
  for i in 0..7{
   let q=axis(TAU*i as f32/7.+spin);
   b.ball(p+q*0.12,v(0.007,0.015,0.015),RUBBER,6);
   b.ball(p+q*0.078+X*(sgn*0.005),W*0.0105,SILVER,6)
  }
  if front{
   let p=p+X*(sgn*0.031);
   b.pipe(p,p+v(0.,0.416,0.095),0.021,SILVER,9);
   b.pipe(p,p+v(0.,0.187,0.043),0.029,IRON,9);
   b.ball(p,W*0.041,SILVER,10);
   b.rod(p,p+v(0.,0.1,-0.204),0.009,BRASS)
  }
 }
 if !front{
  b.pipe(hub,hub-X*(side*0.48),0.061,IRON,8);
 }
}
fn driver(b:&mut Stage){
 let t=b.t;
 let skin=m(v(0.281,0.119,0.056),Shirt);let hair=paint(INK*0.45);
 let shirt=m(v(0.384,0.278,0.169),Shirt);
 let p=v(0.014*(t*3.).sin(),1.208+0.014*(t*9.).sin(),0.662);
 b.block(v(0.,0.577,0.816),v(0.529,0.389,0.416),IRON);
 b.ball(v(0.,0.816,0.876),v(0.29,0.14,0.216),m(v(0.098,0.037,0.017),Canvas),14);
 b.mesh(22,12,shirt,|u,w|{
  let x=(u*TAU).sin();let z=(u*TAU).cos();
  p+v(x*(0.201+0.023*(w*6.).cos()),(w-0.785)*0.629,z*(0.148+0.024*(w*4.).cos())-0.064*w)
 });
 b.ball(p+v(0.,0.094,-0.058),v(0.263,0.103,0.144),shirt,20);
 b.pipe(p+v(0.,0.083,-0.067),p+v(0.,0.256,-0.087),0.071,skin,12);
 for a in [-1.,1.]{
  let r=p+v(a*0.192,0.093,-0.054);
  let elbow=p+v(a*0.305,-0.15,-0.131);
  let hand=v(a*0.231,1.07,0.184);
  b.ball(r,W*0.091,shirt,11);limb(b,r,elbow,0.092,0.066,shirt);
  b.ball(elbow,W*0.069,skin,11);limb(b,elbow,hand,0.062,0.039,skin);
  b.ball(hand,v(0.062,0.048,0.051),skin,11);
  b.pipe(v(0.,0.94,0.236),hand,0.016,SILVER,8);
  b.quad(p+v(a*0.01,0.034,-0.195),p+v(a*0.114,0.142,-0.121),p+v(a*0.088,0.204,-0.164),p+v(a*0.049,0.088,-0.194),m(v(0.556,0.409,0.253),Shirt));
 }
 let h=p+v(0.,0.287,-0.094);
 let saved=b.space;let yaw=-0.114+0.144*((t-2.1)*1.87).sin();
 b.space=saved.child(h,X.rot(yaw),Y,Z.rot(yaw));
 b.ball(O,v(0.112,0.141,0.132),skin,22);
 b.ball(v(0.,-0.048,-0.031),v(0.094,0.093,0.105),skin,16);
 b.ball(v(0.,0.071,0.013),v(0.121,0.095,0.141),hair,18);
 b.ball(v(0.,0.018,0.067),v(0.115,0.113,0.091),hair,15);
 for sign in [-1.,1.]{
  b.ball(v(sign*0.108,-0.011,-0.008),v(0.023,0.04,0.025),skin,9);
  b.ball(v(sign*0.049,0.003,-0.119),v(0.031,0.013,0.009),paint(v(0.065,0.029,0.017)),10);
  b.ball(v(sign*0.048,0.003,-0.128),v(0.009,0.009,0.005),hair,8);
  b.pipe(v(sign*0.072,0.018,-0.103),v(sign*0.023,0.023,-0.134),0.007,hair,7);
  b.ball(v(sign*0.024,-0.054,-0.129),v(0.027,0.012,0.014),hair,10);
 }
 b.ball(v(0.,-0.021,-0.131),v(0.019,0.032,0.021),skin,11);
 b.ball(v(0.,-0.077,-0.127),v(0.031,0.004,0.007),paint(v(0.062,0.019,0.011)),8);
 b.space=saved;
}
fn nose(x:f32,w:f32)->V{
 let u=(x-0.5)*2.;let r=0.245+0.359*(1.-(1.-w).powf(2.35));
 v(r*u,0.414+0.716*w,-0.019-0.114*(w*2.33).sin()+0.347*u.abs().powf(2.74))
}
fn windshield(x:f32,w:f32)->V{
 let u=x*2.-1.;
 let corners=s(0.373,0.5,(w-0.5).abs());
 let hw=0.543-0.051*w-0.037*corners;
 v(u*hw,1.112+w*0.512-0.014*u*u,0.004+0.133*w+0.151*u*u)
}
fn cab(b:&mut Stage){
 let black=wet(v(0.009,0.012,0.014));
 let yellow=wet(v(1.,0.453,0.009));
 let lemon=wet(v(0.958,0.548,0.024));
 let canvas=m(v(0.004,0.007,0.011),Canvas);
 let tan=m(v(0.119,0.046,0.008),Canvas);
 let time=b.t;
 let front=|u:f32,w:f32|{
  let z=nose(u,1.);
  let x=(u-0.5)*2.;
  let end=v(x*0.62,1.735-0.022*x*x,0.103+0.244*x*x);
  z.mix(end,w)-Z*(0.04*(PI*w).sin())
 };
 // Pressed shell and the wraparound yellow pillars.
 b.mesh(44,23,black,nose);
 for i in 0..2{
  let sgn=i as f32*2.-1.;
  b.mesh(14,10,black,|w,h|{
   let a=nose(i as f32,h);let c=v(sgn*(0.583+0.061*h),a.y,0.486);
   a.mix(c,w)+X*(sgn*0.024*(w*PI).sin())
  });
  b.mesh(12,13,yellow,|u,w|front(if i==0{u*0.106}else{0.894+u*0.106},w));
  b.mesh(8,15,yellow,|u,w|{
   let a=front(i as f32,w);
   let d=v(sgn*0.643,a.y,0.58+0.014*w);
   a.mix(d,u)+X*(sgn*0.027*(u*PI).sin())
  });
  b.mesh(5,21,yellow,|u,w|{
   let a=front(if i==0{0.105}else{0.895},w);
   let p=windshield(i as f32,w);
   a.mix(p,u)
  });
  // Rain gutters, side opening, rolled vinyl curtains and rain-specked trim.
  let x=sgn*0.634;
  b.pipe(v(x,0.375,0.464),v(x,1.704,0.599),0.026,SILVER,12);
  b.pipe(v(x,0.434,1.811),v(x,1.734,1.757),0.029,IRON,10);
  b.pipe(v(x,0.463,0.422),v(x,0.463,2.017),0.028,BRASS,9);
  b.pipe(v(x,0.708,1.063),v(x,0.708,1.881),0.023,SILVER,10);
  b.block(v(x,0.581,1.447),v(0.049,0.201,0.938),black);
  b.block(v(x,0.595,1.447),v(0.054,0.037,0.905),yellow);
  b.mesh(16,30,canvas,|u,w|{
   let flap=(w*8.+u*12.+time*12.).sin()*0.009;
   v(x+sgn*(0.047+0.026*(u*19.+w*2.).sin()+flap),0.657+w*1.064,1.864-0.246*u+flap*1.47+0.042*w)
  });
  for h in [0.963,1.433]{
   b.block(v(x+sgn*0.055,h,1.723),v(0.079,0.041,0.207),tan)
  }
  b.block(v(sgn*0.567,0.311,1.017),v(0.204,0.069,1.182),IRON);
  b.block(v(sgn*0.645,0.341,1.018),v(0.12,0.018,1.159),SILVER);
 }
 b.mesh(36,4,yellow,|u,w|front(u,1.).mix(windshield(u,1.),w));
 b.mesh(36,4,yellow,|u,w|nose(u,1.).mix(windshield(u,0.),w));
 b.mesh(42,24,m(W,Glass),windshield);
 for f in [0.,1.]{
  for (rad,mat,depth) in [(0.036,yellow,0.016),(0.021,RUBBER,-0.003),(0.004,SILVER,-0.022)]{
   b.curve(34,8,rad,mat,|u|windshield(u,f)+Z*depth);
   b.curve(19,8,rad,mat,|w|windshield(f,w)+Z*depth);
  }
 }
 // The wiper is carried by the glass, even at the ends of its sweep.
 let arm=wiper(time);
 let at=|u:f32|{let h=u*0.469;
  let x=0.5+h*arm.sin();let y=(h*arm.cos()-0.024)*1.93;
  windshield(x,y)-Z*0.026
 };
 b.curve(21,6,0.008,IRON,at);
 b.curve(14,6,0.012,RUBBER,|u|at(0.31+u*0.69)-Z*0.012);
 b.ball(at(0.051),W*0.023,SILVER,10);
 // Folded canvas roof, dome and piping.
 let roof=|u:f32,w:f32|{
  let x=u*2.-1.;let z=0.019+w*2.344+0.123*x*x;
  let h=1.707+0.136*(1.-x.powi(4))+0.053*(PI*w).sin()-0.111*w.powi(8);
  v(0.701*x,h+0.0055*(w*23.+u*8.+time*5.).cos(),z)
 };
 b.mesh(36,41,canvas,roof);
 b.mesh(32,6,black,|u,w|roof(u,0.)-Y*(0.079*w));
 b.curve(34,7,0.014,lemon,|u|roof(u,0.)-Y*0.078);
 for side in [0.,1.]{
  b.mesh(33,7,canvas,|u,w|roof(side,u)-Y*(w*(0.095+0.012*(w*6.+u*25.+time*3.).sin())));
  b.curve(36,8,0.012,SILVER,|u|roof(side,u)-Y*0.092);
 }
 for z in [0.193,0.558,1.68,2.182]{
  b.curve(29,7,0.016,canvas,|u|roof(u,z/2.344)+Y*0.004)
 }
 // Rear bench and cowl.
 b.mesh(32,20,canvas,|u,w|{
  let a=u*PI;
  v(-0.666*a.cos(),0.837+w*0.856,1.808+(0.547+0.055*w)*a.sin())
 });
 b.mesh(35,12,black,|u,w|v(-0.645*(u*PI).cos(),0.343+0.552*w,1.747+0.657*(u*PI).sin()));
 b.mesh(33,4,yellow,|u,w|v(-0.654*(u*PI).cos(),0.704+0.117*w,1.747+0.663*(u*PI).sin()));
 b.block(v(0.,0.363,1.273),v(1.139,0.131,1.963),IRON);
 b.block(v(0.,0.513,1.781),v(1.116,0.294,0.89),black);
 b.ball(v(0.,0.65,1.754),v(0.598,0.108,0.325),tan,19);
 b.ball(v(0.,0.935,2.012),v(0.595,0.406,0.152),tan,21);
 b.block(v(0.,0.65,1.102),v(1.199,0.452,0.09),black);
 b.pipe(v(-0.603,1.222,1.168),v(0.603,1.222,1.168),0.022,SILVER,10);
 b.pipe(v(0.,0.52,0.152),v(0.,1.027,0.23),0.051,IRON,11);
 driver(b);
 // Raised lines in the pressed face, chromed accents, recessed signals, mirrors.
 for (h,d,r,mat) in [(0.077,-0.005,0.021,SILVER),(0.145,-0.004,0.006,BRASS),(0.798,-0.007,0.006,BRASS),(0.875,-0.003,0.021,yellow),(0.968,-0.005,0.018,yellow)]{
  b.curve(32,8,r,mat,|u|nose(u,h)+Z*d)
 }
 for i in 0..2{
  let sgn=i as f32*2.-1.;
  let signal=nose(0.5+0.355*sgn,0.672);
  b.ball(signal,v(0.067,0.054,0.039),SILVER,15);
  b.ball(signal-Z*0.017,v(0.056,0.042,0.04),lit(v(1.91,0.294,0.013)),14);
  b.light(signal-Z*0.058,v(1.7,0.25,0.016),0.056,0.094);
  b.curve(28,6,0.009,SILVER,|u|nose(0.5+sgn*(0.228+0.175*u),0.193+0.514*u)-Z*0.009);
  b.curve(28,6,0.007,BRASS,|u|nose(0.5+sgn*(0.192+0.172*u),0.184+0.488*u)-Z*0.008);
  let mirror=v(sgn*0.778,1.441,0.021);
  b.pipe(v(sgn*0.549,1.133,0.163),mirror,0.014,SILVER,8);
  b.ball(mirror,v(0.069,0.104,0.042),SILVER,18);
  b.ball(mirror-Z*0.019,v(0.058,0.091,0.037),black,18);
  for k in 0..5{
   let p=nose(0.5+sgn*0.226,0.486-k as f32*0.047)-Z*0.004;
   b.face(p,X*(0.064-k as f32*0.004)+Z*(0.03*sgn),Y*0.006,RUBBER)
  }
  let p=v(sgn*0.604,0.886,0.415);
  b.pipe(p,p+Y*0.184,0.029,SILVER,9);
  b.ball(p-Y*0.017,W*0.032,lit(AMBER*2.6),9);
 }
 // Black mudguard, twin gold pinstripes.
 let fender=|u:f32,w:f32|{
  let a=-1.49+2.99*w;let x=u*2.-1.;let r=0.304-0.047*x*x;
  v(0.124*x,0.223+r*a.cos(),r*a.sin())
 };
 b.mesh(16,34,black,fender);
 for i in [0.,1.]{
  b.curve(26,7,0.009,SILVER,|w|fender(i,w));
  b.curve(25,5,0.006,lemon,|w|fender(0.132+0.736*i,w)+Y*0.003-Z*0.003);
 }
 b.curve(17,6,0.008,SILVER,|u|fender(u,0.));
 // Central sealed beam in a rolled chrome bezel.
 let p=v(0.,0.699,-0.126);
 b.ball(p,v(0.173,0.158,0.128),black,24);
 for (r,w,d,mat) in [(0.145,0.021,0.072,SILVER),(0.129,0.007,0.093,RUBBER),(0.119,0.007,0.106,BRASS)]{
  b.curve(40,9,w,mat,|u|p+v(r*(u*TAU).sin(),r*(u*TAU).cos(),-d))
 }
 b.ball(p-Z*0.096,v(0.116,0.116,0.043),lit(v(6.,3.8,1.67)),24);
 b.ball(p-Z*0.128,v(0.083,0.082,0.021),lit(v(12.,9.,5.)),20);
 b.head=b.space.pos(p-Z*0.153);b.light(p-Z*0.153,v(9.,5.8,2.7),0.109,0.068);
 b.block(v(0.,0.904,-0.145),v(0.278,0.082,0.043),BRASS);
 b.block(v(0.,0.904,-0.168),v(0.254,0.066,0.011),yellow);
 for sgn in [-1.,1.]{b.ball(v(sgn*0.112,0.904,-0.176),W*0.007,SILVER,7)}
 // Orange and saffron marigolds tied to the upper rail.
 for j in 0..37{
  let u=j as f32/36.;
  let p=nose(0.078+0.844*u,0.928-0.143*(PI*u).sin())-Z*0.042;
  let q=if j%5<2{v(1.67,0.86,0.035)}else{v(1.44,0.197,0.016)};
  b.ball(p+Y*(0.007*(j as f32*1.47+time*7.).sin()),W*0.022,paint(q),8);
 }
}
fn rickshaw(b:&mut Stage){
 let t=b.t;let base=b.space;
 let (p,yaw)=drive(t);
 let hit=(t-4.).max(0.);
 let sink=-0.044*(hit*16.).sin()*(-hit*5.8).exp();
 let jitter=0.006*(t*11.).sin()+0.003*(t*29.).sin();
 let body=Space::new(p+Y*(sink+jitter),yaw,0.018*(t*3.4).sin()+0.024*pulse((t-4.17)*4.5));
 b.space=body;b.driver=body;
 cab(b);
 for x in [-0.561,0.561]{wheel(b,v(x,0.,1.797),false)}
 b.space=Space::new(p+Y*(sink*0.56),yaw+0.043*(t*4.2).sin(),0.);
 wheel(b,O,true);
 b.space=base;
}


// Rain impacts are world-locked cells. Each encounter generates a capillary
// wave packet, with a much slower second packet for the tyre's bow wave.
fn ring(x:f32,z:f32,t:f32)->V{
 let i=x.floor() as i32;let j=z.floor() as i32;
 let h=h2(i,j);let a=frac(t*1.61+h*31.42);
 let dx=frac(x)-0.29-0.42*frac(h*121.52);
 let dz=frac(z)-0.29-0.42*frac(h*73.43);
 let r=(dx*dx+dz*dz+0.0001).sqrt();let d=r-a*0.56;
 let k=(1.-a)*pulse(d*12.)*(d*79.).sin()*s(0.241,0.,d.abs())/(r+0.024);
 v(dx*k,dz*k,s(0.079,0.004,r)*s(0.13,0.012,a))
}
fn water(frame:&mut Frame,reflection:&Frame,stage:&Stage){
 let cam=frame.cam;let rcam=reflection.cam;let t=stage.t;
 let head=cam.project(stage.head);
 let wheel=stage.driver.p;
 let invf=1./cam.f;let ratio=rcam.f*invf;
 for j in cam.cy as usize..cam.h{
  let y=j as f32+0.5-cam.cy;
  if y<=0.{continue}
  let z=(cam.eye.y*cam.f/y).min(110.);
  let pz=z+cam.eye.z;
  let reflect_y=rcam.cy-y*ratio;
  let fresnel=0.38+0.37*s(0.24,0.015,y*invf);
  let focus=s(18.,4.,z);
  let wake_time=(t-4.).max(0.);
  let dz=pz-5.33;
  let path=drive(4.-dz/4.73).0.x;
  let pass=(pz-wheel.z)/4.73;
  let splash=s(0.,0.067,t-4.);
  for i in 0..cam.w{
   let idx=j*cam.w+i;
   if frame.z[idx]>1./z{continue}
   let x=(i as f32+0.5-cam.cx)*invf*z+cam.eye.x;
   let run=(x-path).abs();
   let r=((x+0.066).powi(2)+dz*dz).sqrt();
   let cap=ring(x*2.76+0.31,pz*2.76,t)+ring(x*4.11,pz*4.11+21.,t+0.3)*0.62;
   let rolling=r-wake_time*1.62;
   let wave=r-wake_time*1.118;
   let echo=(wave*32.6).sin()*pulse(wave*4.14)*s(0.16,0.61,wake_time);
   let crest=((rolling*19.6).sin()*pulse(rolling*3.61)+echo*0.581)*splash;
   let trail=(1.-s(0.23,2.51,pass))*s(0.,0.061,pass)*s(10.7,4.9,pz);
   let track=run-pass*1.91;
   let turbulence=trail*s(1.12,0.11,track);
   let vee=(track*23.).sin()*pulse(track*3.2)*trail;
   let low=noise(3.5*x+t*0.82,pz*5.6-t*0.8)-0.5;
   let medium=noise(11.*x+pz*0.34,19.*pz+t*1.46)-0.5;
   let fine=noise(59.*x-t*2.5,71.*pz+t*3.1)-0.5;
   let high=((x*0.91+1.8*t+low)*27.+pz*11.).sin();
   let chop=(low*0.6+medium*0.85+fine*0.44+high*0.048)*(1.+1.91*turbulence);
   let sx=(chop*0.005+cap.x*0.006+0.0041*vee+0.0069*crest)*(0.64+focus*0.76);
   let sy=(chop*0.033+cap.y*0.031+vee*0.037+0.056*crest)*(0.59+0.7*focus);
   let mx=rcam.cx+(i as f32+0.5-cam.cx)*ratio+sx*rcam.f;
   let my=reflect_y+sy*rcam.f;
   let angle=(0.003+0.009*focus)*rcam.f*(1.+turbulence);
   let image=&reflection.img;
   let sample=|dx:f32,dy:f32|image.bilinear(mx+dx,my+dy);
   let base=sample(0.,0.)*0.55+(sample(1.,-angle)+sample(-1.,angle))*0.158+(sample(1.7,-angle*2.2)+sample(-1.7,angle*2.2))*0.067;
   let shadow=s(0.95,0.29,run)*s(-0.56,0.28,pz-wheel.z)*s(3.27,1.97,pz-wheel.z);
   let mut c=base*v(0.86,0.931,0.97)*(fresnel*(0.88+0.41*medium+0.29*fine)*(1.-0.77*shadow));
   c+=v(0.0048,0.0121,0.0211)*(0.68+low*0.56+medium*0.34);
   if head.z>0.{
    let dx=(i as f32+0.5-head.x)*invf;
    let spread=0.009+0.013*focus+0.039/head.z.max(0.54);
    let streak=pulse((dx+sx*3.2+fine*0.009)/spread);
    let beam=s(1.33,-0.52,pz-stage.head.z)*s(-1.,1.,head.z);
    let breakup=sat(0.39+medium*1.1+low*0.76+fine*0.89+cap.y);
    let amount=beam*(0.014+0.128*breakup+breakup.powi(4)*1.69)*streak*streak;
    let core=pulse((dx+0.010*medium)/(0.017+0.074/head.z))*pulse((pz-wheel.z*0.48)*0.17);
    c+=v(1.,0.588,0.241)*(amount*(1.47+4./head.z.max(0.91))+beam*core*0.357)
   }
   c+=v(0.29,0.42,0.61)*(cap.z*0.76+s(0.36,0.49,fine)*s(0.01,0.48,medium)*0.26);
   let foam=(vee.abs()+crest.abs()*0.39+turbulence*0.66)*sat(0.29+1.96*medium+1.26*fine);
   c+=v(0.214,0.314,0.433)*(foam*(0.4+0.6*focus));
   frame.img.c[idx]=c;frame.z[idx]=1./z;
  }
 }
}
impl Image{
 fn half(&self,threshold:bool)->Self{
  let mut out=Self::new(self.w/2,self.h/2);
  for j in 0..out.h{for i in 0..out.w{
   let id=2*(self.w*j+i);
   let mut c=(self.c[id]+self.c[id+1]+self.c[id+self.w]+self.c[id+self.w+1])*0.25;
   if threshold{c=c*s(0.14,0.94,c.max())}
   out.c[j*out.w+i]=c;
  }}out
 }
 fn blur(&mut self,r:usize){
  let mut tmp=Self::new(self.w,self.h);let scale=1./(2*r+1) as f32;
  for j in 0..self.h{
   let mut total=O;
   for i in -(r as isize)..=r as isize{total+=self.get(i,j as isize)}
   for i in 0..self.w{
    tmp.c[j*self.w+i]=total*scale;
    total+=self.get((i+r+1)as isize,j as isize)-self.get(i as isize-r as isize,j as isize)
   }
  }
  for i in 0..self.w{
   let mut total=O;
   for j in -(r as isize)..=r as isize{total+=tmp.get(i as isize,j)}
   for j in 0..self.h{
    self.c[j*self.w+i]=total*scale;
    total+=tmp.get(i as isize,(j+r+1)as isize)-tmp.get(i as isize,j as isize-r as isize)
   }
  }
 }
 fn bloom(&mut self){
  let mut spread=self.half(true);
  let mut scale=0.5;
  for (j,g) in [0.064,0.039,0.05,0.047,0.061].iter().enumerate(){
   if spread.w<4||spread.h<4{break}
   let r=if self.w>1600{3}else{2};
   spread.blur(r);spread.blur(r);
   for y in 0..self.h{for x in 0..self.w{
    let c=spread.bilinear((x as f32+0.5)*scale-0.5,(y as f32+0.5)*scale-0.5);
    self.c[y*self.w+x]+=c*(*g)
   }}
   if j<4{spread=spread.half(false);scale*=0.5}
  }
 }
}
fn glow(frame:&mut Frame,stage:&Stage){
 let cam=frame.cam;
 for l in &stage.lamps{
  let p=cam.project(l.p);
  if p.z<0.25{continue}
  let r=cam.f*l.r/p.z;
  let k=(cam.w as f32/1920.).max(0.44);
  let x=p.x.clamp(0.,cam.w as f32-1.) as usize;
  let y=p.y.clamp(0.,cam.h as f32-1.) as usize;
  let beam=(l.p-stage.head).sq()<0.0001;
  if frame.z[y*cam.w+x]>1./(p.z-l.r*2.3).max(0.16)&&!beam{continue}
  let width=(r*if beam{2.31}else{1.98}).max(1.66*k);
  let extent=width*(if beam{6.7}else{4.76});
  let off_axis=if beam{s(-0.272,-0.039,p.x/cam.w as f32)}else{1.};
  let weight=l.halo*(0.45+0.55*sat(r/(1.74*k)))*off_axis;
  for j in (p.y-extent).max(0.) as usize..(p.y+extent+1.).min(cam.h as f32) as usize{
   let dy=(j as f32+0.5-p.y)/width;
   for i in (p.x-extent).max(0.) as usize..(p.x+extent+1.).min(cam.w as f32) as usize{
    let dx=(i as f32+0.5-p.x)/width;
    let d=dx*dx+dy*dy;
    let intensity=1./(1.+d*1.93+d*d*0.332);
    let flare=if beam{0.196*pulse(dy*26.)*pulse(dx*0.24)}else{0.};
    frame.img.c[j*cam.w+i]+=l.c*((intensity+flare)*weight)
   }
  }
 }
}
fn grade(x:f32)->u8{
 let a=x.max(0.);
 let f=a*(1.49*a+0.27)/(a*(1.389*a+0.79)+0.315);
 (sat(f).sqrt()*255.+0.5) as u8
}
fn output(frame:&Frame,w:usize,h:usize,t:f32,rgb:&mut[u8]){
 let img=&frame.img;
 let sx=img.w as f32/w as f32;let sy=img.h as f32/h as f32;
 for j in 0..h{
  for i in 0..w{
   let x=(i as f32+0.5)*sx-0.5;let y=(j as f32+0.5)*sy-0.5;
   let c=if sx>1.1{
    let dx=sx*0.233;let dy=sy*0.233;
    (img.bilinear(x-dx,y-dy)+img.bilinear(x+dx,y-dy)+img.bilinear(x+dx,y+dy)+img.bilinear(x-dx,y+dy))*0.25
   }else{img.c[j*w+i]};
   let p=i as f32/w as f32-0.5;let q=j as f32/h as f32-0.5;
   let grain=rnd(((t*24.) as u32).wrapping_mul(7787981).wrapping_add((j*w+i) as u32))-0.5;
   let exposed=c*(0.96-0.62*(p*p+q*q)+0.032*grain);
   let a=3*(j*w+i);
   rgb[a]=grade(exposed.x);rgb[a+1]=grade(exposed.y);rgb[a+2]=grade(exposed.z)
  }
 }
}
pub fn render(width:usize,height:usize,t:f64,final_pass:bool,rgb:&mut [u8]){
 let t=t as f32;
 let mut stage=Stage::new(t);
 buildings(&mut stage);utility(&mut stage);cinema(&mut stage);ornament(&mut stage);market(&mut stage);provisions(&mut stage);
 extras(&mut stage);rickshaw(&mut stage);
 let scale=if final_pass{1.3334}else{1.};
 let (w,h)=((width as f32*scale) as usize,(height as f32*scale) as usize);
 let eye=v(0.042*(0.8*t).sin(),0.545+0.008*(t*1.13).sin(),(t-4.)*0.112);
 let cam=View{w,h,eye,f:w as f32*0.805,cx:w as f32*0.426,cy:h as f32*(0.62+0.002*(t*1.42).sin())};
 let mw=(width as f32*0.833) as usize;
 let mh=(mw as f32*0.406) as usize;
 let mirror=View{w:mw,h:mh,eye:eye-Y*(2.*eye.y),f:mw as f32*0.805,cx:mw as f32*0.426,cy:mh as f32*0.958};
 let mut reflection=Frame::new(mirror);
 reflection.model(&stage,false);reflection.model(&stage,true);splash(&mut reflection,&stage,true);glow(&mut reflection,&stage);
 let mut frame=Frame::new(cam);
 frame.model(&stage,false);frame.model(&stage,true);
 water(&mut frame,&reflection,&stage);
 lanterns(&mut frame,&stage);
 lens(&mut frame,&stage);
 splash(&mut frame,&stage,false);
 rain(&mut frame,&stage);
 glow(&mut frame,&stage);
 frame.img.bloom();
 output(&frame,width,height,t,rgb);
}


// Visibility-aware shutter strokes. Radius below one sample covers less
// area, which also keeps a distant storm from becoming a white screen.
fn streak(f:&mut Frame,a:V,b:V,r:f32,col:V,opacity:f32,add:f32){
 let cam=f.cam;
 if a.z<0.04||b.z<0.04{return}
 let aa=sat(r/0.56);let r=r.max(0.55);
 let w=r+0.61;
 let x0=(a.x.min(b.x)-w).max(0.) as usize;
 let x1=(a.x.max(b.x)+w+1.).min(cam.w as f32) as usize;
 if x1<=x0{return}
 let y0=(a.y.min(b.y)-w).max(0.) as usize;
 let y1=(a.y.max(b.y)+w+1.).min(cam.h as f32) as usize;
 if y1<=y0{return}
 let q=b-a;let inv=1./(q.x*q.x+q.y*q.y).max(0.0001);
 let mut lower=x0;let mut upper=x1;
 let tall=(q.y.abs()>w*4.)&&(q.y.abs()>q.x.abs());
 let depth=1./a.z;
 for j in y0..y1{
  let y=j as f32+0.5-a.y;
  if tall{
   let center=a.x+q.x*sat(y/q.y);
   lower=x0.max((center-w*1.52).max(0.) as usize);
   upper=x1.min((center+w*1.52+1.) as usize)
  }
  for i in lower..upper{
   let id=j*cam.w+i;
   if f.z[id]>depth*1.006{continue}
   let x=i as f32+0.5-a.x;
   let h=sat((x*q.x+y*q.y)*inv);
   let d=sq(x-q.x*h)+sq(y-q.y*h);
   if d>w*w{continue}
   let coverage=sat((w-d.sqrt())/(0.91+0.33*r));
   let weight=(1.-0.48*h)*aa*opacity*coverage;
   f.img.c[id]=f.img.c[id]*(1.-weight*(1.-add))+col*weight
  }
 }
}
fn rain(f:&mut Frame,b:&Stage){
 let cam=f.cam;let t=b.t;
 let hero=b.head;
 let mut r=Rng(391585);
 for i in 0..19300{
  let depth=if i<16800{r.a(2.8,28.)}else if i<19148{r.a(1.44,5.7)}else{r.a(0.66,1.65)};
  let span=depth*0.82+1.;
  let speed=r.a(7.1,11.8);
  let wind=-1.3+r.a(-0.34,0.11);
  let y=frac(r.f()-speed*t/span)*span-0.04;
  let x=(frac(r.f()+(wind*t+0.068*(t*2.3+depth*0.73).cos())/(depth*1.72))-0.53)*depth*1.72;
  let z=depth-0.217;
  let radius=r.a(0.0012,0.00335);
  let shutter=r.a(0.0081,0.0174);
  let hue=r.f();
  let p=v(x,y,z);
  let a=cam.project(p);
  if a.x< -22.||a.x>cam.w as f32+22.||a.y< -8.||a.y>cam.h as f32*1.19{continue}
  if x>2.&&y<2.9&&z>9.32&&z<20.21{continue}
  if x< -2.72&&y<2.06&&z>5.71&&z<27.{continue}
  let prev=cam.project(p-v(wind,-speed,-0.32)*shutter);
  let front=s(24.,4.,z);
  let golden=s(-0.4,2.21,x)*s(25.,18.,z)*s(3.,8.,z)+s(-0.71,-2.9,x)*s(17.,9.,z);
  let cone=hero.z-z;
  let h=s(-0.15,0.13,cone)*s(10.,2.,cone);
  let headlight=h*pulse((x-hero.x+cone*0.237)*2.95)*pulse((y-0.58)*2.14);
  let light=v(0.22,0.423,0.62)*(0.4+0.78*front)+PEACH*(golden*0.71+headlight*1.691);
  let blur=s(2.8,0.32,z);
  let alpha=(0.049+0.181*hue.powi(3))*(1.-0.82*blur)*(0.53+0.47*front);
  streak(f,a,prev,(radius+0.0023*blur)*cam.f/a.z,light,alpha,0.59)
 }
 // Falling chains draining the lower edge of the tarps and the canopy.
 for i in 0..1100{
  let j=i/140;
  let p=if j<4{
   v(-2.723,1.88,6.36+1.506*j as f32)
  }else{rim((j as f32-3.)*1.43,2.856,0.086)};
  let dt=frac(0.63*r.f()+0.42*i as f32+1.38*t);
  let pos=p+v(r.a(-0.024,0.024)-0.07*dt,-p.y*dt*dt,r.a(-0.031,0.031));
  let c=PEACH*r.a(0.39,1.66);
  streak(f,cam.project(pos),cam.project(pos+Y*(0.016+0.066*dt)),0.00335*cam.f/(pos.z-cam.eye.z),c,0.21,0.51);
 }
 // Near water, tiny inverted splashes flatten into concentric ripples.
 for _ in 0..3480{
  let depth=r.a(1.83,11.51);
  let x=r.a(-0.684,0.792)*depth;
  let life=frac(t*3.806+r.f());
  let bounce=life*(1.-life);
  let p=v(x,0.002,depth);
  let k=cam.project(p);
  let a=cam.project(p+v(0.009*life,bounce*r.a(0.036,0.129),0.));
  let c=v(0.234,0.398,0.581).mix(PEACH,s(0.15,3.,x))*r.a(0.31,1.2);
  streak(f,a,k,0.0029*cam.f/k.z,c,0.37*(1.-life),0.38);
 }
}


// A train of small lamellae follows the wheel. Particles sharing a pressure
// pulse share their launch velocity, then separate into filaments and drops.
fn splash(f:&mut Frame,b:&Stage,mirror:bool){
 let t=b.t;let cam=f.cam;
 
 let palettes=[v(0.021,0.055,0.104),v(0.104,0.274,0.482),v(0.373,0.655,0.901),v(0.803,0.913,1.06)];
 for side in [-1.,1.]{
  for (set,count) in [(0,2350),(1,1170),(2,1600)]{
   let rear=set==1;
   let main=set<2;
   if set==0&&!(4.0..5.84).contains(&t){continue}
   if set==1&&!(4.27..5.92).contains(&t){continue}
   let release=if rear{4.357}else{4.};
   for i in 0..count{
    let seed=hash((i*700+set*440009+if side>0.{1114}else{888})as u32);
    let mut rng=Rng(seed);
    let birth=if main{release+rng.a(0.,0.563)}else{t-frac(t/0.626+rng.f())*0.626};
    let age=t-birth;
    if age< -0.012||age>1.33{continue}
    let (origin,yaw)=drive(birth); 
    let trail=if rear{v(side*0.551,0.,1.797).rot(yaw)}else{O};
    let root=origin+trail+v(side*0.058,0.018,-0.107);
    let launch=birth-release;
    let peak=if main{(0.26+0.74*s(0.495,0.096,launch))*s(-0.021,0.021,launch)}else{0.429};
    let energy=if rear{0.74}else if main{1.}else{0.55};
    let a=rng.f();
    let speed=(0.762+0.24*(launch*42.+a*14.+side*1.78).sin()+0.211*rng.f())*peak*energy;
    let high=if i%19==0{1.37}else if i%7==0{1.142}else{0.971};
    let q=a.sqrt();
    let power=(0.41+4.48*q)*speed*high*(0.967+0.077*side);
    let vx=(5.81-2.106*q+0.681*(launch*59.07+q*12.05+side*0.67).cos())*speed;
    let velocity=v(side*vx-0.62,power,-2.05+rng.a(-1.15,1.22));
    let scatter=if i%6==0{0.57}else{0.217};
    let count=if main{19}else{7};
    let primary=rng.a(0.18,1.24);
    for k in 0..count{
     let mut rng=Rng(seed.wrapping_add(83+11*k as u32));
     let dt=age+rng.a(-0.009,0.009);
     if dt<=0.||dt>t-release&&main{continue}
     let vel=velocity+v(rng.a(-scatter,scatter),rng.a(-scatter,scatter),rng.a(-scatter,scatter));
     let p=root+vel*(dt/(1.+dt*0.295))-Y*(4.87*dt*dt)+v(rng.a(-0.011,0.011),0.,rng.a(-0.018,0.018));
     if p.y<0.||p.z<cam.eye.z+0.41{continue}
     let tail=vel/(1.+0.6*dt)-Y*(9.84*dt);
     let size=rng.f();
     let bright=rng.f();
     let age_fade=s(0.92,0.014,dt);
     let thickness=if main{0.0034+0.00486*primary*age_fade}else{0.0052};
     let radius=thickness*(0.317+0.683*size*size);
     let mut color=palettes[(k+i)%4]*(0.26+bright*0.89);
     let front=(p.z-b.head.z).abs();
     let glint=pulse((p.x-b.head.x)*1.8)*pulse(front*1.23);
     let amber=if side>0.{0.298}else{0.019};
     color=color*v(0.71,0.808,0.91)+PEACH*(amber*bright.powi(2)+glint*(0.086+0.311*bright));
     if size<0.293{color+=PEACH*(bright*3.95)}
     let alpha=if main{0.192+bright*0.47}else{0.458};
     let opacity=alpha*if mirror{0.45}else{0.82};
     let point=cam.project(p);
     let past=cam.project(p-tail*(0.0022+0.00379*size));
     streak(f,point,past,radius*cam.f/point.z,color,opacity,0.061);
    }
   }
  }
 }
}


// A ticket kiosk turned on a circular plinth. The curved grille and its
// horizontal mouldings repeat the profile of the canopy above it.
fn ornament(b:&mut Stage){
 let red=m(v(0.219,0.013,0.016),Tin);
 let green=m(v(0.012,0.079,0.081),Tin);
 let gold=lit(v(1.64,0.622,0.131));
 let cool=lit(v(0.067,1.283,1.253));
 let brass=m(v(0.414,0.189,0.066),Gold);
 let pt=v(4.955,0.,7.967);
 let polar=|u:f32,h:f32,r:f32|pt+v(r*(u*TAU).cos(),h,r*(u*TAU).sin());
 for (h,k,r,a) in [(0.,2.99,0.62,green),(0.114,0.258,0.72,brass),(0.311,0.034,0.723,gold),(0.433,0.683,0.664,red),(0.945,0.117,0.741,brass),(1.055,0.071,0.703,gold),(1.13,0.918,0.639,lit(PEACH*0.583)),(2.032,0.04,0.68,gold),(2.103,0.66,0.689,green),(2.841,0.111,0.735,brass),(3.028,0.085,0.706,cool)]{
  b.mesh(48,1,a,|u,w|polar(u,h+k*w,r));
  if k<0.25{b.mesh(48,1,brass,|u,w|polar(u,h,r-0.14*w))}
 }
 for i in 0..42{
  let u=i as f32/42.;
  b.pipe(polar(u,1.075,0.661),polar(u,2.108,0.661),0.013,brass,6);
  b.pipe(polar(u,0.344,0.671),polar(u,0.941,0.671),0.012,brass,6);
  b.pipe(polar(u,2.126,0.716),polar(u,2.81,0.716),0.031,brass,7);
  if i%2==0{
   b.pipe(polar(u,2.237,0.739),polar(u,2.666,0.739),0.013,gold,6);
   b.ball(polar(u,2.711,0.739),W*0.026,gold,7)
  }
 }
 for j in 0..3{b.mesh(48,1,brass,|u,w|polar(u,1.21+0.355*j as f32+0.025*w,0.675))}
 for i in 0..3{
  let u=0.544+i as f32*0.147;
  let p=polar(u,1.335,0.676);
  b.ball(p,W*0.081,brass,14);
  for j in 0..5{b.pipe(polar(u-0.009,1.298+j as f32*0.018,0.757),polar(u+0.009,1.298+j as f32*0.018,0.757),0.006,IRON,6)}
 }
 // Projecting reel medallion in a bronze case on the corner of the cinema.
 let p=rim(3.098,3.868,0.278);
 let x=X.rot(0.523);let out=-Z.rot(0.523);
 let radial=|u:f32|x*(u*TAU).sin()+Y*(u*TAU).cos();
 b.pipe(p-out*0.236,p,0.512,red,48);
 for (r,h,a) in [(0.514,0.013,brass),(0.482,0.024,green),(0.397,0.033,gold),(0.362,0.045,red),(0.331,0.061,lit(v(0.833,0.387,0.105))),(0.079,0.073,BRASS),(0.031,0.081,red)]{
  b.circle(p+out*h,x*r,Y*r,a,48)
 }
 for (r,h,a) in [(0.52,0.023,cool),(0.502,0.038,BRASS),(0.421,0.049,gold),(0.364,0.067,BRASS)]{
  b.curve(48,6,0.016,a,|u|p+radial(u)*r+out*h)
 }
 for j in 0..5{
  let off=p+radial(j as f32*0.2)*0.204;
  b.circle(off+out*0.067,x*0.095,Y*0.095,BRASS,24);
  b.circle(off+out*0.076,x*0.083,Y*0.083,red,24);
  b.circle(off+out*0.084,x*0.071,Y*0.071,paint(INK),24)
 }
 for j in 0..26{
  let u=j as f32/26.;
  let k=1.14+3.11*s(-0.4,0.5,(b.t*6.68+u*TAU*3.).cos());
  b.orb(p+radial(u)*0.46+out*0.053,0.025,PEACH*k,0.036)
 }
 for side in [-1.,1.]{
  for i in 0..3{
   let a=p+x*(0.401*side)-Y*(i as f32*0.109);
   let r=(0.826-0.144*i as f32)*side;
   b.face(a+x*(r*0.5),x*(r*0.5),Y*0.053,BRASS);
   b.face(a+x*(r*0.5)+out*0.017,x*(r*0.5),Y*0.023,gold)
  }
 }
}
fn provisions(b:&mut Stage){
 let wood=wall(v(0.194,0.075,0.034));
 let dark=paint(v(0.022,0.012,0.005));
 let steel=m(v(0.127,0.112,0.075),Tin);
 let mut g=Rng(9819);
 // Shelves of tea tins, spice jars, hanging citrus and little canvas sacks.
 for n in 0..4{
  let z=7.48+3.28*n as f32;
  let p=v(-4.097,0.,z);
  let wall=v(-4.297,1.44,z);
  b.face(wall,Y*1.163,Z*1.584,dark);
  for k in 0..4{
   let h=0.909+0.37*k as f32;
   b.block(p+Y*h,v(0.468,0.038,3.093),wood);
   for i in 0..13{
    if g.f()<0.22{continue}
    let q=p+v(g.a(-0.057,0.061),h+0.021,(i as f32-6.)*0.224);
    let end=q+Y*g.a(0.17,0.314);let r=g.a(0.057,0.092);
    b.pipe(q,end,r,paint(g.pick(&[v(0.737,0.135,0.028),v(0.531,0.376,0.119),v(0.078,0.206,0.198)])),7);
    b.pipe(end-Y*0.035,end,r*1.05,steel,7);
    b.pipe(q+Y*0.044,q+Y*0.091,r*1.043,paint(v(0.57,0.47,0.23)),7)
   }
  }
  for k in 0..4{
   let p=v(-3.266,2.267,z-1.14+k as f32*0.795);
   let tip=p-Y*g.a(0.22,0.588);
   b.rod(p,tip,0.006,IRON);
   for j in 0..11{
    let x=(j as f32*2.38).sin();let zz=(j as f32*2.38).cos();
    let q=tip+v(x*0.091,j as f32*0.025,zz*0.081);
    b.ball(q,v(0.039,0.071,0.044),paint(v(0.68,0.496,0.036)*g.a(0.45,1.3)),7)
   }
  }
  for j in 0..3{
   let p=v(-2.711,0.001,z+0.756+j as f32*0.348);
   let yellow=m(v(0.32,0.132,0.044),Canvas);
   b.mesh(12,8,yellow,|u,w|{
    let r=0.163+0.021*(PI*w).sin()-0.023*w*w;
    p+v(r*(u*TAU).sin(),0.441*w+0.012*(u*16.).sin(),r*(u*TAU).cos())
   });
   for h in [0.071,0.299,0.423]{
    b.pipe(p+Y*h,p+Y*(h+0.032),0.177,wood,12)
   }
   let fruit=paint(v(0.946,0.17,0.018)*g.a(0.49,1.12));
   b.ball(p+Y*0.443,v(0.143,0.058,0.143),fruit,10);
   for k in 0..13{
    let angle=k as f32*2.398;
    let r=g.a(0.024,0.125);
    b.ball(p+v(r*angle.sin(),0.526-r*0.486,r*angle.cos()),W*0.034,fruit,7)
   }
  }
  // A shopkeeper, shaded by the canvas.
  let old=b.space;
  b.space=old.child(v(-3.617,0.111,z-0.263),-Z,Y,X);
  let cloth=m(v(0.342,0.188,0.079),Shirt);
  b.ball(v(0.,1.107,0.),v(0.231,0.418,0.156),cloth,12);
  b.ball(v(0.,1.552,0.024),v(0.119,0.156,0.115),paint(v(0.146,0.061,0.022)),13);
  b.ball(v(0.,1.65,0.004),v(0.138,0.082,0.123),dark,11);
  b.ball(v(0.,1.546,0.127),v(0.036,0.038,0.038),dark,7);
  for side in [-1.,1.]{
   let p=v(0.198*side,1.296,0.);
   let hand=v(0.282*side,1.012,0.351+0.064*(b.t*3.+side).sin());
   limb(b,p,hand,0.089,0.056,cloth)
  }
  b.space=old;
 }
}


// Short-range diffuse occlusion. Reconstruct a neighbour in view space
// from its inverse depth, then integrate along the visible hemisphere.
fn occlusion(cam:View,z:&[Sample],idx:usize,n:V,d:f32,ray:V)->f32{
 let center=ray*d;
 let r=(0.226*cam.f/d).min(cam.w as f32*0.041);
 if r<1.52{return 1.}
 let (x,y)=((idx%cam.w) as isize,(idx/cam.w) as isize);
 let mut sum=0.;
 let twist=((idx*17%23) as f32-11.)*0.019;
 for (px,py) in [(-0.13,0.11),(0.047,-0.221),(0.29,0.109),(-0.286,-0.293),(-0.157,0.397),(0.484,-0.29),(0.43,0.49),(-0.719,0.097),(-0.282,-0.724),(0.087,0.908)]{
  let i=((px+py*twist)*r).round() as isize;
  let j=((py-px*twist)*r).round() as isize;
  if x+i<0||y+j<0||x+i>=cam.w as isize||y+j>=cam.h as isize{continue}
  let k=(x+i)as usize+cam.w*(y+j)as usize;
  let iz=z[k].d;
  if iz<=0.{continue}
  let dist=1./iz;
  if (d-dist).abs()>0.32{continue}
  let delta=(ray+v(i as f32,-(j as f32),0.)/cam.f)*dist-center;
  let r2=delta.sq();let dp=delta.dot(n)/(r2+0.00001).sqrt();
  sum+=sat(1.-r2*13.1)*sat((dp-0.06)*1.57)
 }
 1.-sum*0.076
}
fn wet_finish(p:V,n:V,t:f32)->f32{
 let u=p.x*0.873+p.z;
 let grain=noise(u*141.,p.y*125.+t*1.94);
 let drip=noise(u*191.,p.y*4.72+t*1.44);
 s(0.85,0.988,grain)*0.43+s(0.77,0.974,drip)*(0.123+0.13*n.y.abs())
}
fn beads(u:f32,w:f32)->f32{
 let i=u.floor() as i32;let j=w.floor() as i32;
 let h=h2(i,j);let k=h2(i+78,j-382);
 let x=frac(u)-(0.19+0.62*k);let y=frac(w)-(0.19+0.62*h);
 let radius=0.024+0.134*frac(k*27.);
 let shape=(x*x+sq((y-radius*0.266)*(0.47+0.52*h)))/(radius*radius);
 s(1.19,0.02,shape)*s(0.12,0.84,h)*(0.39+0.61*k)
}
// Finite aperture and a short horizontal shutter during the pass.
fn lens(f:&mut Frame,b:&Stage){
 let cam=f.cam;let t=b.t;
 let wheel=b.driver.p-cam.eye;
 let focus=lerp(wheel.z.clamp(2.81,10.1),3.49,s(4.93,5.76,t));
 let src=&f.img;
 let mut dst=Image::new(cam.w,cam.h);
 let h=1./cam.f;
 let aperture=(0.0086+0.0025*s(2.71,4.27,t))*cam.f;
 let mut disk=[(0.,0.);16];
 for i in 0..disk.len(){
  let (u,v)=(i as f32*2.39996).sin_cos();let r=((i as f32+0.3)/16.).sqrt();
  disk[i]=(u*r,v*r)
 }
 for j in 0..cam.h{
  let y=(j as f32+0.5-cam.cy)*h;
  for i in 0..cam.w{
   let x=(i as f32+0.5-cam.cx)*h;
   let id=j*cam.w+i;let iz=f.z[id];let d=1./iz.max(0.007);
   let p=v(x,-y,1.)*d-wheel;
   let hero=(p.dot(b.driver.x).abs()<0.87)&&(p.dot(b.driver.z)>-0.496)&&(p.dot(b.driver.z)<2.65)&&p.y>-0.069;
   let mut radius=(aperture*(iz-1./focus).abs()).min(0.004*cam.f);
   if y>0.056&&!hero{radius*=0.53}
   let shutter=0.0027+0.0044*s(4.423,4.967,t);
   let movement=if hero{cam.f*0.5*(shutter*iz)}else{0.};
   let smear_x=((4.73*x-1.435)*movement).clamp(-cam.f*0.023,cam.f*0.023);
   let smear_y=(4.73*y*movement).clamp(-cam.f*0.018,cam.f*0.018);
   if radius<0.534&&smear_x.abs()+smear_y.abs()<0.61{dst.c[id]=src.c[id];continue}
   let mut c=src.c[id];
   let steps=if radius<1.7&&smear_x.abs()<3.{8}else{16};
   for k in 0..steps{
    let (a,e)=disk[k*16/steps];let u=(2.*k as f32+1.)/steps as f32-1.;
    let cx=i as f32+radius*a+smear_x*u;
    let cy=j as f32+radius*e+smear_y*u;
    c+=src.bilinear(cx,cy)
   }
   dst.c[id]=c/(steps+1)as f32;
  }
 }
 f.img=dst
}


// Light scattered by the downpour below the two open street lanterns.
// The visibility term keeps the shafts behind the passing cab.
fn lanterns(f:&mut Frame,b:&Stage){
 let cam=f.cam;
 for l in &b.lamps{
  if l.p.y<4.22||l.r<0.116||l.p.z>28.{continue}
  let source=cam.project(l.p);
  let end=cam.project(l.p-Y*l.p.y);
  let pixels=cam.f/source.z;
  for j in source.y.max(0.) as usize..(end.y+1.).min(cam.h as f32) as usize{
   let drop=(j as f32+0.5-source.y)/pixels;
   let width=0.17+0.341*drop;
   let extent=pixels*width*1.32;
   let strength=(0.034+0.04*pulse(drop))*(1.-s(0.3,4.62,drop))*s(0.,0.14,drop);
   for i in (source.x-extent).max(0.) as usize..(source.x+extent).min(cam.w as f32) as usize{
    let id=j*cam.w+i;
    let x=(i as f32+0.5-source.x)/pixels;
    let vis=s(1./(source.z-width),1./(source.z+width),f.z[id]);
    if vis<0.0001{continue}
    let u=x/width;
    let shape=pulse(1.69*u)*s(1.26,0.58,u.abs());
    let texture=noise(5.*u+b.t*0.59,drop*0.3-b.t*0.61);
    let glow=strength*shape*(0.61+0.55*texture)*vis;
    f.img.c[id]+=v(1.,0.574,0.213)*glow
   }
  }
 }
}

