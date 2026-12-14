//! Courser • a copper-wire nocturne
//! Coordinates in metres, right-handed, +x down the course, +y up, +z towards camera.
use std::ops::{Add, AddAssign, Sub, Neg, Mul, Div};
use std::f32::consts::{PI, TAU};

#[derive(Default,Clone,Copy,Debug)]
struct V { x:f32, y:f32, z:f32 }
const fn v(x:f32,y:f32,z:f32)->V{ V{x,y,z} }
const O: V = v(0.,0.,0.);
const Z: V = v(0.,0.,1.);
fn xy(x:f32,y:f32)->V{v(x,y,0.)}
impl Add for V{ type Output=Self; fn add(self,b:Self)->Self{v(self.x+b.x,self.y+b.y,self.z+b.z)} }
impl AddAssign for V{ fn add_assign(&mut self,b:Self){*self=*self+b;} }
impl Sub for V{ type Output=Self; fn sub(self,b:Self)->Self{v(self.x-b.x,self.y-b.y,self.z-b.z)} }
impl Neg for V{ type Output=Self; fn neg(self)->Self{O-self} }
impl Mul<f32> for V{ type Output=Self; fn mul(self,b:f32)->Self{v(self.x*b,self.y*b,self.z*b)} }
impl Mul<V> for V{ type Output=Self; fn mul(self,b:V)->Self{v(self.x*b.x,self.y*b.y,self.z*b.z)} }
impl Div<f32> for V{ type Output=Self; fn div(self,b:f32)->Self{self*(1./b)} }
impl V {
 fn dot(self,b:Self)->f32{self.x*b.x+self.y*b.y+self.z*b.z}
 fn l(self)->f32{self.dot(self).sqrt()}
 fn unit(self)->Self{self/self.l().max(1e-6)}
 fn perp(self)->Self{xy(-self.y,self.x)}
 fn turn(self,a:f32)->Self{let (s,c)=a.sin_cos();v(c*self.x-s*self.y,s*self.x+c*self.y,self.z)}
 fn angle(self)->f32{ self.x.atan2(-self.y) }
}
fn bearing(a:f32)->V{xy(a.sin(),-a.cos())}
fn sat(x:f32)->f32{x.clamp(0.,1.)}
fn mix<T:Add<Output=T>+Mul<f32,Output=T>>(a:T,b:T,t:f32)->T {a*(1.-t)+b*t}
fn cubic<T:Copy+Add<Output=T>+Sub<Output=T>+Mul<f32,Output=T>>(p:T,a:T,b:T,q:T,t:f32)->T{
 let m=(b-p)*0.5; let n=(q-a)*0.5;
 a+(m+((b-a)*3.-m*2.-n+((a-b)*2.+m+n)*t)*t)*t
}
fn sample<T:Copy+Add<Output=T>+Sub<Output=T>+Mul<f32,Output=T>>(pts:&[T],s:f32)->T {
 let i=(s as usize).min(pts.len()-2);
 cubic(pts[i.saturating_sub(1)],pts[i],pts[i+1],pts[(i+2).min(pts.len()-1)],s-i as f32)
}
fn smooth(a:f32,b:f32,x:f32)->f32 {let u=sat((x-a)/(b-a)); u*u*(3.-2.*u)}
fn sq(x:f32)->f32{x*x}
fn wave(x:f32)->f32{(-x*x).exp()}
fn hash(mut x:u32)->u32{
 x^=x>>16; x=x.wrapping_mul(0x7feb352d); x^=x>>15; x=x.wrapping_mul(0x846ca68b); x^(x>>16)
}
fn rand(x:u32)->f32{(hash(x)>>8) as f32*(1./16777216.)}
struct Dice(u32);
impl Dice{
 fn next(&mut self)->f32 {self.0=self.0.wrapping_add(1);rand(self.0)}
 fn sym(&mut self)->f32 {self.next()*2.-1.}
}
fn copper(k:f32)->V {v(1.,0.096+0.241*k,0.016+0.084*k*k)}
const LIGHT: V = v(1.,0.346,0.094);

// Closed-form easing of cadences and metres per stride. The antiderivatives keep
// camera, landscape, contact points and individual debris in the same world.
fn gear(t:f32)->f32 {smooth(2.47,3.46,t)}
fn integral(t:f32,quadratic:bool)->f32 {
 let x=(t-2.47)/0.99; let f=sat(x);
 0.99*((x-1.).max(0.)+if quadratic {f.powi(5)*(1.8-2.*f+4.*f*f/7.)}
                                else {f.powi(3)*(1.-0.5*f)})
}
fn beat(t:f32)->f32 { 0.361+t*1.896+0.238*integral(t,false)}
fn track(t:f32)->f32 { 4.95*1.896*t+(0.69*1.896+0.238*4.95)*integral(t,false)+0.69*0.238*integral(t,true) }
fn time_of(p:f32)->f32{
 let mut t=(p-0.361)/1.95;
 for _ in 0..3 { t-=(beat(t)-p)/(1.896+0.238*gear(t)); }
 t
}

// A custom, radiometric wire rasterizer. Both the visible camera and its
// virtual counterpart under the water have an opaque surface depth pass.
struct Field {
 w:usize, h:usize, rgb:Vec<V>, depth:Vec<f32>,
 centre:f32, horizon:f32, eye:f32, focal:f32, range:f32,
 sign:f32, scale:f32,
}
impl Field {
 fn new(w:usize,h:usize,t:f32,mirror:bool)->Self {
  let a=gear(t);
  let hf=h as f32;
  let range=8.3+0.28*a+0.09*(1.22*t).cos();
  let scale=(0.358+0.003*(2.37*t).sin())*hf;
  let eye=0.654+0.019*(t*1.91).sin();
  let horizon=hf*(0.806+0.003*(t*2.2).cos())-eye*scale;
  let centre=-0.126+0.029*(1.41*t+0.3).sin()-0.054*wave((t-3.22)*1.86)-0.014*a;
  let rows=if mirror {(hf*0.7) as usize} else {h};
  Field{ w,h:rows,rgb:vec![O;w*rows],depth:vec![-30.;w*rows],
   centre,horizon:if mirror {horizon-hf*0.617}else{horizon},eye,
   focal:range*scale,range,sign:if mirror{-1.}else{1.},scale:scale/395. }
 }
 fn project(&self,p:V)->V{
  let k=self.focal/(self.range-p.z);
  v(0.5*self.w as f32+(p.x-self.centre)*k,self.horizon+(self.eye-self.sign*p.y)*k,p.z)
 }
 fn triangle(&mut self,a:V,b:V,c:V,col:V){
  let lo=a.y.min(b.y).min(c.y).ceil().max(0.) as i32;
  let hi=a.y.max(b.y).max(c.y).floor().min(self.h as f32-1.) as i32;
  if hi<lo{return}
  let l=a.x.min(b.x).min(c.x).ceil().max(0.) as i32;
  let r=a.x.max(b.x).max(c.x).floor().min(self.w as f32-1.) as i32;
  let e=b-a; let f=c-a;
  let d=e.x*f.y-e.y*f.x;
  if d.abs()<1e-6{return}
  let k=1./d;
  for y in lo..=hi {
   let j=y as usize*self.w;
   let sy=y as f32-a.y;
   for x in l..=r{
    let sx=x as f32-a.x;
    let u=(sx*f.y-sy*f.x)*k;
    let v=(sy*e.x-sx*e.y)*k;
    if u>=-0.0005&&v>=-0.0005&&u+v<=1.0005 {
     let i=j+x as usize; let z=a.z+e.z*u+f.z*v;
     if z>=self.depth[i] { self.depth[i]=z;self.rgb[i]=col; }
    }
   }
  }
 }
 // Integrated coverage along the major axis and analytic cross-thread filter.
 fn wire(&mut self,p:V,q:V,col:V,r:f32) {
  if p.y.min(q.y)>self.h as f32+4. || p.y.max(q.y)< -4.{return}
  let mut a=p; let mut b=q;
  let vertical=(a.y-b.y).abs()>(a.x-b.x).abs();
  if vertical { a=v(a.y,a.x,a.z);b=v(b.y,b.x,b.z); }
  if a.x>b.x {std::mem::swap(&mut a,&mut b);}
  let w=if vertical{self.h}else{self.w} as i32;
  let h=if vertical{self.w}else{self.h} as i32;
  let len=(b.x-a.x).max(0.0001); let dv=(b-a)/len;
  let k=(1.+sq(dv.y)).sqrt();
  let width=(r*self.scale*k).max(1.);
  let norm=r*self.scale*k/(width*width);
  for i in ((a.x+0.5).floor() as i32).max(0)..=((b.x+0.5).floor() as i32).min(w-1){
   let start=a.x.max(i as f32-0.5);let end=b.x.min(i as f32+0.5);
   let s=a+dv*((start+end)*0.5-a.x);
   let m=norm*(end-start);
   for j in ((s.y-width).ceil() as i32).max(0)..=((s.y+width).floor() as i32).min(h-1) {
    let idx=if !vertical{ j as usize*self.w+i as usize }else{i as usize*self.w+j as usize};
    let dz=self.depth[idx]-s.z;
    if dz>0.11{continue}
    let visibility=if dz<0.005{1.}else{sq((1.-(dz-0.005)*18.).max(0.))};
    self.rgb[idx]+=col*(m*(width-(s.y-j as f32).abs())*visibility);
   }
  }
 }
 fn fetch(&self,x:f32,y:f32)->V{
  let x=x.clamp(0.,self.w as f32-1.01);let y=y.clamp(0.,self.h as f32-1.01);
  let i=x as usize+y as usize*self.w;
  let c=&self.rgb;let t=x.fract();
  mix(mix(c[i],c[i+1],t),mix(c[i+self.w],c[i+self.w+1],t),y.fract())
 }
}
#[derive(Copy,Clone)]
struct Wire{p:V,q:V,c:V,r:f32}
struct Atelier{
 t:f32, eye:Field, water:Field, wires:Vec<Wire>,rng:Dice,
}
impl Atelier{
 fn new(w:usize,h:usize,t:f32)->Self{
  Self{t,eye:Field::new(w,h,t,false),water:Field::new(w,h,t,true),wires:Vec::with_capacity(280000),rng:Dice(61385)}
 }
 fn face(&mut self,a:V,b:V,c:V,col:V) {
  for lens in [&mut self.eye,&mut self.water]{
   if lens.sign<0.&&a.y.min(b.y).min(c.y)>1.01{continue}
   lens.triangle(lens.project(a),lens.project(b),lens.project(c),col)
  }
 }
 fn ray(&mut self,p:V,q:V,c:V,r:f32){
  self.wires.push(Wire{p,q,c,r});
 }
 fn shine(&mut self){
  for w in self.wires.drain(..){
   let lens=&mut self.eye;
   lens.wire(lens.project(w.p),lens.project(w.q),w.c,w.r);
   if w.p.y.min(w.q.y)<1.01{
    let lens=&mut self.water;
    lens.wire(lens.project(w.p),lens.project(w.q),w.c,w.r);
   }
  }
 }
}

// Swept anatomical volumes. Ring bases can tilt, flare, or displace laterally.
#[derive(Clone,Copy)]
struct Ring{c:V,a:V,b:V}
fn ring(c:V,a:V,depth:f32)->Ring{Ring{c,a,b:Z*depth}}
impl Add for Ring{type Output=Self;fn add(self,p:Self)->Self{Ring{c:self.c+p.c,a:self.a+p.a,b:self.b+p.b}}}
impl Sub for Ring{type Output=Self;fn sub(self,p:Self)->Self{Ring{c:self.c-p.c,a:self.a-p.a,b:self.b-p.b}}}
impl Mul<f32> for Ring{type Output=Self;fn mul(self,t:f32)->Self{Ring{c:self.c*t,a:self.a*t,b:self.b*t}}}
impl Ring{
 fn at(self,theta:f32,k:f32)->V{let (s,c)=theta.sin_cos();self.c+(self.a*c+self.b*s)*k}
}
fn surge(t:f32,x:f32)->f32{ wave((t-2.772+(x-1.22)*0.226)/0.167) }
impl Atelier{
 fn loft(&mut self,ctrl:&[Ring],n:usize,twist:f32,energy:f32){
  let m=ctrl.len()-1;
  let steps=m*5;
  let sides=if n>220{48}else{28};
  let rings:Vec<Ring>=(0..=steps).map(|i| sample(ctrl,i as f32/5.)).collect();
  let mut prev=vec![O;sides+1];
  for (i,&r) in rings.iter().enumerate(){
   let mut last=O; let mut behind=O;
   for j in 0..=sides {
    let theta=TAU*j as f32/(sides as f32);
    let p=r.at(theta,0.991);
    if i>0 && j>0{
     let k=(theta-PI/sides as f32).sin().abs();
     let normal=(p-r.c).unit();
     let edge=sq(1.-k);
     let bright=sat(normal.y*0.54+0.55+normal.x*0.26);
     let fill=copper(0.16)*((0.005+0.014*bright+edge*0.034)*energy)
              +v(0.007,0.022,0.038)*(bright*bright*edge);
     self.face(behind,prev[j],p,fill);
     self.face(behind,p,last,fill);
    }
    behind=prev[j];prev[j]=p;last=p;
   }
  }
  let phase=self.rng.next()*TAU;
  let max_thick=rings.iter().map(|r|r.b.l()).fold(0.001,f32::max);
  for i in 0..n {
   let theta=TAU*(i as f32+self.rng.sym()*0.42)/n as f32;
   let tint=self.rng.next();
   let size=self.rng.next();
   let power=0.047+0.423*sq(size)+2.57*size.powi(13);
   let width=0.324+0.511*self.rng.next()+0.391*size.powi(7);
   let phase_i=self.rng.next()*TAU;
   let contour=theta*3.+phase;
   let glint=self.rng.next();
   let stagger=self.rng.sym();
   let start=0.18*self.rng.next().powi(4);
   let end=1.-0.17*self.rng.next().powi(4);
   let mut p=O;
   for (j,&r) in rings.iter().enumerate(){
    let f=j as f32/steps as f32;
    let a=theta+twist*(f-0.5+0.37*(contour+f*5.2).sin()+0.13*(theta*7.-f*8.9+phase).sin()
                  +stagger*0.12*(phase_i+f*6.3).cos()+0.026*(phase_i+f*19.).sin());
    let radial=1.004+0.016*(phase_i+f*9.).sin()+0.035*glint.powi(9)*(phase_i*2.+f*13.).sin();
    let q=r.at(a,radial);
    if j>0 {
     let g=(j as f32-0.5)/steps as f32;
     let taper=smooth(start,start+0.116,g)*smooth(end,end-0.11,g);
     let normal=(q-r.c).unit();
     let shine=sq(0.65+0.33*(contour*3.2+f*7.1).sin()-0.18*(phase_i+g*17.).cos());
     let gleam=0.13+0.83*sat(0.63+normal.y*0.43+normal.x*0.31)+0.39*shine;
     let spot=wave(4.2*(glint-g+0.039*(self.t*6.7+contour).sin()));
     let blaze=surge(self.t,q.x);
     let spacing=0.341+0.65*(r.b.l()/max_thick).sqrt();
     let falloff=0.478+0.522*normal.z.abs().sqrt();
     let light=power*taper*energy*gleam*(0.252+0.689*spot+0.604*shine)*(1.+blaze*1.59)*spacing*falloff;
     self.ray(p,q,copper(tint*0.9+blaze*0.42)*light,width);
    }
    p=q;
   }
  }
  // A second winding crosses the principal fibre direction. Separate
  // angles, pitch, free ends, and scintillation preserve the filament scale.
  let mut wind=Dice(1118381+n as u32*91+phase.to_bits()%177);
  for i in 0..(if n>200{n/2}else{n/4}){
   let theta=wind.next()*TAU;
   let hot=wind.next();
   let width=0.278+0.334*wind.next();
   let amp=0.121+0.55*hot+1.82*hot.powi(7);
   let tint=wind.next();
   let offset=wind.next()*TAU;
   let circulation=if i%5==0{-1.}else{1.};
   let pitch=circulation*(1.44+wind.sym()*0.72);
   let mut p=O;
   let mut prev=0.;
   for (j,r) in rings.iter().enumerate(){
    let f=j as f32/steps as f32;
    let theta=theta+pitch*(f+0.32*(f*4.62+phase).cos())+0.252*(f*7.73+offset).cos();
    let q=r.at(theta,1.018+0.033*(8.*f+offset).cos()+0.184*hot.powi(17)*sq((f*4.7+offset).sin()));
    if j>0{
     let local=wave(5.67*(f-tint+0.06*(self.t*5.+offset).cos()));
     let speck=wave(33.*((f*3.54+offset-q.x*0.46+self.t*1.3).sin()));
     let blaze=surge(self.t,q.x);
     let gain=amp*(0.192+0.516*local+1.37*speck)*energy*(1.+blaze*1.66);
     let taper=4.*f*(1.-f)*(0.44+0.56*r.b.l()/max_thick);
     self.ray(p,q,copper(0.232+tint*0.68+speck*0.427)*gain*(prev+taper)*0.5,width);
     prev=taper;
    }
    p=q;
   }
  }
 }
 // A second family of wound courses supplies binding at the ankle and hoof.
 fn turnings(&mut self,ctrl:&[Ring],n:usize,energy:f32){
  for i in 0..n{
   let u=(i as f32+self.rng.next())/n as f32;
   let c=copper(self.rng.next())*(0.136+self.rng.next().powi(5)*1.42)*energy;
   let r=sample(ctrl,(ctrl.len()-1) as f32*u);
   let mut p=r.at(0.,1.014);
   for j in 1..=34{
    let a=j as f32*0.1;
    let q=r.at(a,1.014);
    self.ray(p,q,c*(0.67+0.33*(a*3.+u*12.).cos()),0.65);
    p=q;
   }
  }
 }
 fn trace(&mut self,ctrl:&[V],col:V,width:f32) {
  let mut p=ctrl[0];
  let n=(ctrl.len()-1)*6;
  for i in 1..=n {
   let t=i as f32/n as f32;
   let q=sample(ctrl,i as f32/6.);
   self.ray(p,q,col*(4.*t*(1.-t)+0.04),width);
   p=q;
  }
 }
}

// The transverse gallop is timed from the off hind strike.
// Per leg: phase of strike, side, duration of stance.
const DROP:[f32;4]=[0.,0.146,0.364,0.516];
const HOLD:[f32;4]=[0.234,0.235,0.229,0.238];
fn print_x(j:usize,start:f32)->f32{
 let end=time_of(beat(start)+HOLD[j]);
 [-0.664,-0.548,0.523,0.646][j]+0.5*(track(end)-track(start))
}
#[derive(Clone,Copy)]
struct Body{
 p:f32, fore:f32, hip:V, poll:V, nose:V, up:V, a:f32,
}
fn body(t:f32)->Body{
 let p=beat(t).fract();
 let a=gear(t);
 let lift=0.026*(TAU*(p-0.905)).cos()+0.013*(TAU*2.*(p-0.435)).cos();
 let fore=1.201+(0.063+0.014*a)*(TAU*(p-0.106)).cos()+lift;
 let hip=v(-0.578+0.015*(TAU*(p-0.074)).cos(),1.285-(0.09+0.007*a)*(TAU*(p-0.126)).cos()+lift,0.);
 let nod=(TAU*(p-0.17)).cos();
 let poll=xy(1.161+0.083*a-0.071*nod,1.728-0.034*a+0.085*nod+lift);
 let nose=bearing(0.703+0.091*a-0.061*(TAU*(p-0.054)).cos());
 Body{p,fore,hip,poll,nose,up:nose.perp(),a}
}
struct Limb{
 root:V, joint:V, knee:V, ankle:V, sole:V, hoof:f32,
}
fn joint(a:V,b:V,x:f32,y:f32,side:f32)->V{
 let d=b-a;let r=d.l();
 let u=(r*r+x*x-y*y)/(2.*r);
 let height=(x*x-u*u).max(0.00034).sqrt();
 a+d.unit()*u+d.perp().unit()*(side*height)
}
fn stance(j:usize,t:f32,r:f32)->(V,V,f32){
 let start=time_of(beat(t)-r);
 let x=print_x(j,start)+track(start)-track(t);
 let d=HOLD[j];
 let a=(-r).max(0.);
 let b=(r-d).max(0.);
 let f=sat(r/d);
 let load=(PI*f).sin();
 let roll=if j<2 {-0.092*smooth(0.84,1.,f)-10.8*b-1.1*a}
                        else {-0.135*smooth(0.82,1.,f)-9.8*b+3.9*a};
 let sole=xy(x-25.*a*a+30.*b*b, a*(if j<2{1.35}else{2.05})+b*2.38+0.012*smooth(0.81,1.,f));
 let ankle=sole-xy(0.068+0.045*load-0.044*smooth(0.69,1.,f),-0.147+0.052*load).turn(roll);
 (sole,ankle,roll)
}
fn foreleg(b:&Body,t:f32,j:usize)->Limb{
 let u=(b.p-DROP[j]).rem_euclid(1.);
 let side=if j==2{-1.}else{1.};
 let shoulder_x=sample(&[0.92,0.787,0.647,0.591,0.614,0.674,0.768,0.889,0.965,0.973,0.92,0.787],u*10.);
 let root=v(shoulder_x+0.012*side,b.fore+0.021*(shoulder_x-0.72),side*0.177);
 let limb_z=Z*(side*(0.173+0.023*(TAU*(u-0.51)).cos()));
 let p=(u-0.3)*10.;
 // Flexion angles of humerus, radius and cannon through the recovery sweep.
 let q=sample(&[
  v(-0.878,-0.373,-1.088),v(-0.908,0.077,-1.311),v(-0.955,0.571,-1.577),
  v(-0.94,0.992,-1.392),v(-0.781,1.117,-0.638),v(-0.502,1.107,0.734),
  v(-0.525,0.96,0.96),v(-0.622,0.61,0.61)
 ],p.clamp(0.,7.));
 let h=sample(&[-1.134,-1.583,-1.839,-1.809,-1.343,0.103,0.316,0.018],p.clamp(0.,7.));
 let weight=smooth(0.229,0.332,u)*smooth(0.915,0.824,u);
 let r=if u>0.6{u-1.}else{u};
 let (sx,ax,hx)=stance(j,t,r);
 let ax=ax+limb_z; let sx=sx+limb_z;
 // Sliding scapula. Let the shoulder follow the last part of the reach
 // so the elbow stays softly bent as weight comes off the hoof.
 let to_foot=ax-root;
 let over=to_foot.l()-1.138;
 let root=root+to_foot.unit()*(0.5*(over+(over*over+0.014*0.014).sqrt())*(1.-weight));
 let arm=root+bearing(q.x)*0.39;
 let carpus=arm+bearing(q.y)*0.433+Z*(limb_z.z-root.z);
 let ankle=carpus+bearing(q.z)*0.346;
 let sole=ankle+xy(0.07,-0.149).turn(h);
 let ax_elbow=joint(root,ax,0.39,0.779,-1.);
 let ax_knee=mix(ax_elbow,ax,0.433/0.779);
 Limb{ root, joint:mix(ax_elbow,arm,weight),knee:mix(ax_knee,carpus,weight),
       ankle:mix(ax,ankle,weight),sole:mix(sx,sole,weight),hoof:mix(hx,h,weight)}
}
fn hindleg(b:&Body,t:f32,j:usize)->Limb{
 let u=(b.p-DROP[j]).rem_euclid(1.);
 let side=if j==0{-1.}else{1.};
 let root=b.hip+v(0.024*side,0.,0.163*side);
 let offset=Z*(side*(0.198+0.032*(TAU*(u-0.8)).cos()));
 let r=if u>0.6{u-1.}else{u};
 let (sx,ax,hx)=stance(j,t,r);
 let sp=sample(&[
  v(-1.238,0.014,-0.149),v(-1.547,0.231,-1.105),v(-1.62,0.374,-1.423),
  v(-1.46,0.433,-1.687),v(-1.073,0.342,-1.583),v(-0.569,0.262,-1.172),
  v(-0.117,0.192,-0.517),v(0.151,0.093,-0.061),v(-0.177,0.001,-0.01)
 ],((u-0.24)*10.).clamp(0.,8.));
 let spread=b.a*smooth(0.64,0.35,u);
 let sweep=xy(sp.x+0.045*side-0.102*spread+0.049*b.a,sp.y+0.047*spread);
 let weight=smooth(0.234,0.319,u)*smooth(0.983,0.889,u);
 let mut sole=mix(sx,sweep,weight)+offset;
 let mut ankle=mix(ax,sweep-xy(0.072,-0.146).turn(sp.z),weight)+offset;
 let d=ankle-root;
 let length=d.l();
 let base=d.angle();
 let cannon=sample(&[0.649,0.185,-0.329,-0.665,-0.693,-0.312,0.163,0.511,0.826,0.88,0.649,0.185],u*10.);
 let flex=((sq(length)+sq(0.397)-sq(0.959))/(2.*length*0.397)).clamp(-1.,1.).acos();
 let alpha=base+(cannon-base).clamp(-flex,flex);
 let correction=d.unit()*((length-1.354).max(0.)*weight);
 sole=sole-correction; ankle=ankle-correction;
 let hock=ankle-bearing(alpha)*0.397;
 let stifle=joint(root,hock,0.454,0.507,1.);
 Limb{root,joint:stifle,knee:hock,ankle,sole,hoof:mix(hx,sp.z,weight)}
}
impl Atelier{
 fn leg(&mut self,b:&Body,j:usize){
  let fore=j>=2;
  let near=j%2==1;
  let e=if near{1.}else{0.526};
  let Limb{root:a,joint:k,knee:d,ankle:f,sole:s,hoof:r}=if fore{foreleg(b,self.t,j)}else{hindleg(b,self.t,j)};
  let u=(k-a).perp().unit();
  let l=(d-k).perp().unit();
  let m=(f-d).perp().unit();
  let h=(s-f).perp().unit();
  let zn=if near{1.}else{-1.};
  let z=Z*zn;
  if fore{
   let crest=xy(0.455,b.fore+0.378)+z*0.043;
   let blade=|left:V,right:V,depth:f32|ring((left+right)*0.5,(right-left)*0.5,depth);
   let base=xy(0.433+(a.x-0.764)*0.267,b.fore)+z*0.142;
   self.loft(&[
    ring(crest,xy(0.052,0.004),0.029),
    ring(mix(crest,a,0.242)+xy(-0.029,0.012),xy(0.164,0.03),0.104),
    blade(base+xy(-0.038,0.141),a+xy(0.035,0.157),0.126),
    blade(base+xy(-0.037,-0.012),a+xy(0.098,0.076),0.148),
    blade(mix(base,k,0.455)+xy(-0.041,-0.017),a+xy(0.104,-0.048),0.139),
    blade(mix(base,k,0.646)+xy(-0.026,0.026),mix(a,k,0.469)+xy(0.117,-0.043),0.13),
    ring(k+xy(0.026,0.103),xy(0.151,0.033),0.111),
    ring(k+xy(0.026,0.023),xy(0.114,0.036),0.091),
    ring(mix(k,d,0.122)+xy(0.024,0.0),(l+xy(1.,0.)).unit()*0.071,0.067)
   ],324,0.452,e*0.963);
   self.loft(&[
    ring(mix(k,a,0.276),l*0.061,0.053),
    ring(k+xy(0.014,0.0),(l+xy(1.,0.)).unit()*0.081,0.074),
    ring(mix(k,d,0.215)+l*0.013,l*0.081,0.076),
    ring(mix(k,d,0.471)+l*0.003,l*0.062,0.057),
    ring(mix(k,d,0.805),l*0.044,0.044),
    ring(d,l*0.044,0.044),
    ring(mix(d,f,0.09),m*0.024,0.032),
   ],137,-0.373,e);
  }else{
   let rump=a+xy(-0.047,0.219)-z*0.111;
   let layer=|left:V,right:V,depth:f32|ring((left+right)*0.5,(right-left)*0.5,depth);
   let haunch=a+xy(-0.347,-0.044)-z*0.046;
   let fold=mix(k,d,0.376)-l*0.106;
   self.loft(&[
    ring(rump,xy(0.041,0.003),0.021),
    ring(a+xy(-0.063,0.131)-z*0.047,xy(0.193,0.015),0.118),
    ring(a+xy(-0.074,0.051)-z*0.025,xy(0.255,0.029),0.163),
    layer(haunch,a+xy(0.191,-0.036),0.163),
    layer(mix(haunch,fold,0.428)+xy(-0.029,-0.009),mix(a,k,0.619)+xy(0.164,0.004),0.147),
    layer(mix(haunch,fold,0.791)+xy(-0.01,0.0),mix(a,k,0.891)+xy(0.121,-0.006),0.121),
    layer(fold,k+l*0.105,0.095),
    layer(mix(k,d,0.523)-l*0.102,mix(k,d,0.248)+l*0.09,0.085),
    layer(mix(k,d,0.684)-l*0.083,mix(k,d,0.524)+l*0.073,0.067),
    ring(mix(k,d,0.799)-l*0.006,l*0.058,0.052),
    ring(d-l*0.009,l*0.067,0.051),
    ring(mix(d,f,0.147),m*0.033,0.038)
   ],385,-0.631,e*0.949);
   // Paired Achilles and digital flexor tendons.
   for i in 0..19 {
    let offset=z*(self.rng.next()*0.049);
    let strength=(0.11+self.rng.next().powi(4)*1.15)*e;
    self.trace(&[mix(a,k,0.32)-u*0.214+offset,mix(k,d,0.211)-l*0.137+offset,
     mix(k,d,0.67)-l*0.089+offset,d-l*0.074+offset,mix(d,f,0.221)-m*0.034+offset],copper(0.62)*strength,0.55)
   }
  }
  let bisect=(l+m).unit();
  self.loft(&[
    ring(mix(d,k,0.104),l*0.036,0.031),
    ring(d-bisect*0.003,bisect*(if fore{0.056}else{0.061}),0.054),
    ring(mix(d,f,0.104),m*0.04,0.037),
    ring(mix(d,f,0.341),m*0.033,0.032),
    ring(mix(d,f,0.744),m*0.033,0.029),
    ring(mix(d,f,0.91),m*0.038,0.034),
    ring(f,m*0.05,0.046),ring(mix(f,s,0.18),h*0.032,0.035)
   ],94,0.254,e);
  self.loft(&[
    ring(mix(f,d,0.074),m*0.042,0.039),
    ring(f-h*0.004,h*0.049,0.045),
    ring(mix(f,s,0.228),h*0.04,0.037),
    ring(mix(f,s,0.586),h*0.04,0.044),
    ring(mix(f,s,0.765),h*0.039,0.042)
  ],80,-0.479,e);
  let shoe=|x,y,radius:f32,depth:f32|ring(s+xy(x,y).turn(r),xy(radius*1.074,0.).turn(r),depth*1.09);
  let foot=[shoe(-0.046,0.086,0.031,0.031),shoe(-0.027,0.073,0.052,0.048),
            shoe(-0.009,0.037,0.061,0.055),shoe(0.004,0.009,0.071,0.061),
            shoe(0.005,0.001,0.068,0.059),shoe(0.005,0.002,0.012,0.011)];
  self.loft(&foot,94,0.18,e*0.77);
  self.turnings(&foot,19,e*1.18);
 }
}

fn ridge(b:&Body,u:f32)->V{
 let p=b.poll;
 sample(&[xy(0.219,b.fore+0.363),xy(0.431,b.fore+0.41),
    mix(xy(0.59,b.fore+0.405),p,0.064),mix(xy(0.647,b.fore+0.427),p,0.24),
    mix(xy(0.702,b.fore+0.512),p,0.47),p+xy(-0.131,0.078),p+xy(-0.045,0.081),
    p+xy(0.046,0.059)],u*7.)
}
impl Atelier{
 fn trunk(&mut self,b:&Body){
  let y=b.fore;let a=b.hip.y;
  let fl=|x:f32,lo:f32,hi:f32,d|ring(xy(x,(lo+hi)*0.5),xy(0.,(hi-lo)*0.5),d);
  let mid=(y+0.107+a)*0.5;
  self.loft(&[
   fl(-0.963,a-0.027,a+0.011,0.035), fl(-0.919,a-0.128,a+0.115,0.114),
   fl(-0.788,a-0.235,a+0.222,0.206), fl(-0.63,a-0.245,a+0.251,0.25),
   fl(-0.444,a-0.249,a+0.225,0.249),fl(-0.282,mix(a,mid,0.565)-0.286,mix(a,mid,0.565)+0.207,0.236),
   fl(-0.071,mid-0.344,mid+0.224,0.264),fl(0.108,mid-0.371,mid+0.246,0.282),
   fl(0.262,mix(mid,y+0.11,0.589)-0.371,mix(mid,y+0.11,0.589)+0.264,0.277),
   fl(0.421,y-0.231,y+0.408,0.248),fl(0.608,y-0.207,y+0.334,0.217),
   fl(0.749,y-0.151,y+0.228,0.182),fl(0.836,y-0.061,y+0.156,0.127),
   fl(0.888,y+0.012,y+0.087,0.041)
  ],634,0.639,1.);
  let p=b.poll;
  let lower=[xy(0.458,y-0.121),xy(0.701,y-0.072),xy(0.822,y+0.019),
             mix(xy(0.874,y+0.044),p,0.184),p+xy(-0.188,-0.347),p+xy(-0.125,-0.267),
             p+xy(-0.082,-0.157),p+xy(0.054,-0.038)];
  let widths=[0.153,0.227,0.234,0.205,0.157,0.121,0.104,0.078];
  let neck:Vec<Ring>=(0..8).map(|i|{
    let hi=ridge(b,i as f32/7.);
    let lo=lower[i];
    ring((hi+lo)*0.5,(hi-lo)*0.5,widths[i])
  }).collect();
  self.loft(&neck,441,-0.502,0.989);
 }
 // Recessed, nested ellipses for eyelids, muzzle and specular catchlights.
 fn inset(&mut self,c:V,a:V,b:V,shade:V,rim:V){
  let at=|t:f32,k:f32|c+(a*t.cos()+b*t.sin())*k;
  for i in 0..54 {
   let t=TAU*i as f32/54.;let t1=t+TAU/54.;
   self.face(c,at(t,1.),at(t1,1.),shade);
   self.ray(at(t,1.),at(t1,1.),rim*(0.84+0.5*t.sin()),1.05);
   self.ray(at(t,1.23),at(t1,1.23),rim*(0.348+0.242*t.cos()),0.67);
  }
 }
 fn aperture(&mut self,c:V,a:V,b:V,nose:bool){
  let at=|t:f32,k:f32|{
   let (sn,cs)=t.sin_cos();
   if nose { c+(a*(cs+0.16*sn)+b*(sn*(1.+0.35*cs)-0.39*sq(cs)))*k }
   else { c+(a*cs+b*(sn*(0.95-0.44*sq(cs))+0.114*sq(sn)))*k }
  };
  for i in 0..56{
   let t=TAU*i as f32/56.;let u=t+TAU/56.;
   self.face(c,at(t,1.),at(u,1.),v(0.001,0.00018,0.00012));
   let bright=if nose{0.71+0.59*t.sin()}else{2.03+1.36*t.sin()};
   self.ray(at(t,1.),at(u,1.),copper(0.927)*bright,1.35);
   if i<28{
    self.ray(at(t,1.34),at(u,1.34),LIGHT*(0.22+0.514*t.sin()),0.76);
   }
  }
 }
 fn head(&mut self,b:&Body) {
  let n=b.nose;let u=b.up;let p=b.poll;
  let pt=|s,h,d|p+n*s+u*h+Z*d;
  let cross=|s:f32,h1:f32,h2:f32,d:f32|ring(pt(s,(h1+h2)*0.5,0.),u*((h2-h1)*0.5),d);
  self.loft(&[
   cross(-0.102,-0.087,-0.054,0.03),cross(-0.051,-0.163,0.054,0.079),
   cross(0.011,-0.204,0.105,0.096),cross(0.083,-0.213,0.136,0.123),
   cross(0.17,-0.186,0.147,0.118),cross(0.249,-0.138,0.117,0.101),
   cross(0.345,-0.103,0.094,0.073),cross(0.405,-0.085,0.092,0.068),
   cross(0.479,-0.09,0.105,0.084),cross(0.533,-0.089,0.091,0.079),
   cross(0.582,-0.039,0.061,0.054),cross(0.596,-0.009,0.035,0.023)
  ],243,0.372,1.06);
  // Masseter and lower jaw
  self.loft(&[
   cross(-0.052,-0.122,-0.07,0.06),cross(0.029,-0.209,0.021,0.117),
   cross(0.118,-0.215,0.03,0.132),cross(0.193,-0.165,0.026,0.121),
   cross(0.266,-0.109,-0.021,0.097),cross(0.353,-0.112,-0.031,0.061),
   cross(0.469,-0.111,-0.041,0.077),cross(0.544,-0.114,-0.045,0.074),
   cross(0.573,-0.08,-0.064,0.043)
  ],172,-0.523,0.78);
  let eye=pt(0.16,0.067,0.151);
  self.aperture(eye,n*0.046+u*0.021,u*0.027-n*0.012,false);
  self.inset(eye+Z*0.014+n*0.006,n*0.018,u*0.017,v(0.246,0.061,0.006),LIGHT*0.57);
  self.inset(eye+Z*0.026+n*0.004,n*0.012,u*0.006,O,O);
  self.ray(eye+Z*0.034+u*0.011,eye+Z*0.034+u*0.01+n*0.006,v(11.,8.7,7.),3.46);
  self.trace(&[pt(0.081,0.091,0.117),pt(0.157,0.112,0.117),pt(0.216,0.102,0.106),
               pt(0.301,0.054,0.089),pt(0.361,0.041,0.081)],LIGHT*2.,1.22);
  self.aperture(pt(0.505,0.038,0.136),n*0.045-u*0.013,n*0.01+u*0.027,true);
  self.trace(&[pt(0.087,0.033,0.129),pt(0.106,-0.023,0.139),pt(0.128,-0.081,0.152),
               pt(0.107,-0.153,0.139),pt(0.066,-0.179,0.113),pt(0.02,-0.156,0.106)],copper(0.54)*1.64,0.907);
  self.trace(&[pt(0.04,0.094,0.122),pt(0.099,0.122,0.13),pt(0.153,0.125,0.131),
               pt(0.239,0.082,0.108),pt(0.302,0.076,0.085)],LIGHT*1.246,0.819);
  let line=[pt(0.421,-0.039,0.095),pt(0.456,-0.05,0.103),pt(0.512,-0.048,0.102),
            pt(0.554,-0.043,0.093),pt(0.581,-0.038,0.071)];
  for q in line.windows(2){
   self.face(q[0],q[1],q[0]-u*0.011,O);self.face(q[1],q[1]-u*0.011,q[0]-u*0.011,O);
  }
  self.trace(&line,LIGHT*1.21,0.944);
  for i in 0..26 {
   let x=self.rng.next();let a=pt(0.455+0.108*x,-0.085,0.052);
   let dy=0.033+0.026*self.rng.next();self.ray(a,a+n*(0.008+x*0.037)-u*dy,copper(0.141)*0.385,0.41);
   let _=i;
  }
  // Pricked off ear, listening near ear
  for j in 0..2{
   let side=if j==0{-1.}else{1.};
   let base=pt(0.021-0.043*side,0.075,0.064*side);
   let tip=xy(-0.164-0.412*side+0.193*(b.p*TAU+j as f32).sin()-0.25*b.a,1.).unit();
   let forward= -tip.perp();
   self.loft(&[
     ring(base-tip*0.047,forward*0.044,0.034),ring(base,forward*0.05,0.043),
     ring(base+tip*0.055+Z*(side*0.011),forward*0.043,0.031),
     ring(base+tip*0.117+forward*0.006+Z*(side*0.022),forward*0.03,0.018),
     ring(base+tip*0.158+forward*0.016+Z*(side*0.03),forward*0.004,0.003)
   ],67,0.401,if j==1{1.14}else{0.61});
   if j==1{
    self.inset(base+tip*0.071+Z*0.064+forward*0.01,tip*0.053,forward*0.017,v(0.012,0.003,0.001),copper(0.64)*0.973);
   }
  }
 }
}

impl Atelier{
 fn hair(&mut self,b:&Body){
  let t=self.t;
  // Three independent grooms. Filament waves travel along arc length with
  // history sampled from the pose function. No temporal cache or billboard.
  for group in 0..3 {
   let tail=group==0;
   let forelock=group==2;
   let count=[553,717,61][group];
   for j in 0..count{
    let u=(j as f32+self.rng.next())/count as f32;
    let z=self.rng.sym();
    let lane=self.rng.sym();
    let tuft=(u*59.21).cos();
    let bend=self.rng.sym();
    let length=if tail{(0.964+0.171*b.a+0.181*tuft+0.125*lane+0.101*z).max(0.55)}
               else if forelock{0.227+0.089*lane}
               else{0.53+0.089*b.a+0.149*tuft+0.142*lane+0.087*z};
    let power=self.rng.next();
    let base=0.033+0.228*power+2.52*power.powi(10);
    let hot=self.rng.next();
    let phase=self.rng.next()*TAU;
    let width=0.37+0.545*self.rng.next()+0.245*power;
    let n=if tail{67}else{42};
    let mut prev=O;
    for i in 0..=n{
     let s=i as f32/n as f32;
     let x=s*length;
     let old=body(t-x*0.143);
     let phase_t=old.p*TAU;
     let loose=s*(1.8-0.803*s);
     let turn=(x*10.9-t*13.61+tuft*0.376+u*2.3).cos();
     let crest=(x*17.33-t*10.79+u*17.42).sin();
     let filament=(phase+x*32.6-t*8.72).sin();
     let q=if tail{
      let root=old.hip+v(-0.226,0.14,0.071*z);
      let branch=(u-0.5)*2.;
      let lift=0.134*phase_t.cos()-0.144-0.187*x+0.065*b.a;
      let float=0.071*turn+0.039*crest+0.009*filament+0.195*branch+0.106*lane;
      root+v(-x-0.017*crest*s, (0.078*branch-0.021)* (1.-s) +lift*x+float*loose
            +0.062*(1.-(-x*9.).exp())-0.088*s*s,
            (0.22*z+0.047*crest)*loose-0.01*x)
     }else if forelock{
      let root=old.poll+v(0.046,0.067,0.06);
      root+v(0.134*s-0.081*s*s+lane*x*0.45, (0.068+0.023*tuft)*(s*PI).sin()-0.09*s*s+0.021*turn*s,0.059*s+0.033*z)
     }else{
      let root=ridge(&old,0.113+0.857*u);
      let height=0.068+0.009*u+0.043*tuft+0.048*lane+0.023*bend;
      let drape=smooth(0.54,0.86,z)*smooth(0.,0.91,s);
      let arc=(height+0.031*turn+0.014*crest+0.0065*filament)*(s*PI*0.876).sin()-0.206*drape;
      root+v(-x,arc+(0.051*phase_t.sin()+0.017*u+0.065*lane)*s-0.076*s*s
                      +0.015*z-0.018,
             z*0.039+s*(0.043+0.203*z+0.045*crest)+0.037)
     };
     if i>0{
      let w=surge(t,q.x);
      let spangle=wave((s-hot+0.11*(phase+t*7.6).cos())*8.);
      let intensity=base*(0.49+0.27*turn+0.89*spangle+0.18*crest)*(1.-s.powi(3))*(1.+w*4.4);
      self.ray(prev,q,copper(hot*0.972+w*0.664)*intensity,width*(1.-0.426*sq(s)));
     }
     prev=q;
    }
    if tail&&j%5==0{
     let f=(t*3.47+phase).fract();
     let p=prev+v(-0.217*f,-0.197*f*f,0.03*z);
     self.ray(p,p+xy(-0.013,0.006*lane),LIGHT*(2.3*power*(PI*f).sin()),0.92);
    }
   }
  }
 }
 fn impacts(&mut self) {
  let t=self.t;
  for j in 0..4{
   let p=beat(t)-DROP[j];
   for repeat in 0..2 {
    let k=p.floor()-repeat as f32;
    let start=time_of(k+DROP[j]);
    let dt=t-start;
    if !(0.0..0.515).contains(&dt){continue}
    let mut rng=Dice(137791+(k as i32+4) as u32*5827+977*j as u32);
    let side=if j%2==0{-1.}else{1.};
    let pos=v(print_x(j,start)+track(start)-track(t),0.008,side*0.19);
    let strength=if side>0.{1.}else{0.654};
    // Small star-shaped crush of light that holds for a fraction of stance.
    let flash=wave((dt-0.019)*25.);
    for i in 0..18{
     let a=TAU*i as f32/18.;
     let d=xy(0.156*a.cos(),0.055*a.sin().abs());
     self.ray(pos,pos+d*(0.29+0.76*rng.next()),LIGHT*(2.18*flash),0.658);
    }
    for i in 0..143{
     let mut rng=Dice(137791+(k as i32+4) as u32*5827+977*j as u32+i*23);
     let age=dt-0.026*sq(rng.next());
     if age<0.{continue}
     let brightness=rng.next();
     let spread=rng.sym();let h=rng.next();
     let origin=pos+v(rng.sym()*0.071,0.,rng.sym()*0.062);
     let speed=v(spread*2.69-1.331,0.366+sq(h)*(if i%7==0{3.71}else{2.76}),rng.sym()*2.11);
     let fall=6.32;
     let life=(speed.y/fall).min(0.435);
     if age>life{continue}
     let q=origin+speed*age-xy(0.,fall*sq(age));
     let streak=(speed-xy(0.,2.*fall*age))*(0.0042+0.021*rng.next().powi(4));
     let embers=(0.68+12.65*brightness.powi(4))*sq(1.-age/life)*strength;
     let col=if i%5==0{v(0.378,0.651,0.955)}else{copper(h+brightness*0.616)};
     self.ray(q,q-streak,col*embers,0.685+0.81*brightness);
     if i%3==0{self.ray(q-streak,q-streak*2.,col*(embers*0.17),0.557);}
    }
    for index in 0..3{
     let r=(dt*0.924+0.033)*(1.+0.214*index as f32);
     let energy=(0.073+0.211*flash)*strength*wave(dt*5.6);
     for i in 0..53{
      let a=TAU*i as f32/53.;let c=v(a.cos(),0.,a.sin());
      self.ray(pos+c*r,pos+v((a+0.094).cos(),0.,(a+0.094).sin())*r,LIGHT*(energy*rng.next()),0.97);
     }
    }
   }
  }
 }
}

// Atmospheric perspective and moonlit, wind-scoured ridgelines.
fn grid(i:i32,j:i32)->f32 {
 rand((i as u32).wrapping_mul(0xd2177363)^(j as u32).wrapping_mul(0x923642ad))
}
fn noise(x:f32,y:f32)->f32{
 let l=x.floor();let b=y.floor();
 let u=smooth(0.,1.,x-l);let v=smooth(0.,1.,y-b);
 let i=l as i32;let j=b as i32;
 mix(mix(grid(i,j),grid(i+1,j),u),mix(grid(i,j+1),grid(i+1,j+1),u),v)
}
fn fnoise(mut x:f32,mut y:f32,n:usize)->f32{
 let mut sum=0.;let mut amp=0.51;
 for _ in 0..n{
  sum+=amp*noise(x,y);
  let next=1.937*x+0.877*y;
  y=1.937*y-0.877*x;x=next; amp*=0.51;
 }
 sum
}
fn ridge_noise(mut x:f32,j:i32)->f32 {
 let mut sum=0.;let mut amp=0.483;
 for _ in 0..8{
  let i=x.floor() as i32;let t=x-i as f32;
  sum+=amp*mix(grid(i,j),grid(i+1,j),t);
  x=x*2.17-17.;amp*=0.526;
 }
 sum
}
impl Atelier{
 fn world(&mut self,visibility:&[f32]){
  let h=self.eye.h;let w=self.eye.w;
  let hf=h as f32;let wf=w as f32;
  let lens=&mut self.eye;
  let dist=track(self.t)+lens.centre;
  let horizon=lens.horizon/hf;
  let b=body(self.t);
  let hooves=[hindleg(&b,self.t,0).sole,hindleg(&b,self.t,1).sole,
              foreleg(&b,self.t,2).sole,foreleg(&b,self.t,3).sole];
  let travel=track(self.t);
  let mut sky=vec![O;w];
  let mut peaks=vec![[0.;5];w];
  for x in 0..w{
   let u=(x as f32-0.5*wf)/hf;
   let light=0.376+0.624*wave((u-0.401+dist*0.00054)*1.81);
   sky[x]=v(0.067,0.168,0.253)*light;
   for j in 0..5{
    let parallax=[0.0016,0.0034,0.0067,0.0116,0.021][j];
    let s=u+dist*parallax;
    let freq=[2.64,4.16,4.94,8.02,14.12][j];
    let rough=ridge_noise(s*freq+18.338,j as i32+27);
    let base=[0.351,0.423,0.475,0.512,0.549][j];
    let amplitude=[0.317,0.216,0.155,0.084,0.042][j];
    let haze=if j>1{(0.006+(0.002*j as f32))*sq(noise(s*441.,j as f32))}else{0.};
    peaks[x][j]=base+(rough-0.5)*amplitude-haze;
   }
  }
  for y in 0..h{
   let f=y as f32/hf;
   for x in 0..w{
    let idx=y*w+x;
    if visibility[idx]<0.001{continue}
    let u=(x as f32-wf*0.5)/hf;
    let bg=if f<horizon {
     let high=sky[x];
     let mut layer=0;
     for j in 0..5 {if f>peaks[x][j] {layer=j+1;}}
     if layer==0{
      let sx=u+dist*0.00035;
      let cloud=fnoise(sx*3.98+5.17,f*13.25+sx*2.15,6);
      let halo=wave((u-0.405)*2.54)*wave((f-0.245)*5.93);
      let glow=smooth(-0.097,0.516,f);
      let scatter=(0.104+0.896*sq(glow))*(0.274+1.28*cloud);
      v(0.0011,0.0029,0.0093)+high*scatter
       +v(0.016,0.025,0.031)*halo*(0.33+cloud*1.34)
     }else{
      let j=layer-1;
      let ridge=peaks[x][j];
      let touch=smooth(ridge,ridge+0.12,f);
      let v2=u+dist*[0.0016,0.0034,0.0067,0.0116,0.021][j];
      let rock=fnoise(v2*26.+f*13.,f*18.,4);
      let clarity=[0.246,0.138,0.069,0.027,0.0093][j];
      let mist=0.218*wave((f-0.524)*25.)+0.061*smooth(0.419,horizon,f);
      let edge=wave((f-ridge)*124.)*0.031*rock;
      high*(clarity*(0.52+rock*0.72+0.96*touch)+edge+mist*(1.-j as f32*0.207))+v(0.0007,0.0013,0.0026)
     }
    }else{
     let d=(lens.eye*lens.focal/(y as f32-lens.horizon+0.001)).min(120.);
     let wx=dist+u*hf*d/lens.focal;
     let wz=d-lens.range;
     let scuff=noise(wx*1.74,wz*8.23);
     let wet=noise(wx*0.729,wz*1.129)*0.51+scuff*0.301+noise(wx*6.3,wz*32.767)*0.189;
     let rain=noise(wx*7.33,wz*74.117);
     let g=grid(x as i32,y as i32);
     let roughness=(1.143-wet)*(0.42+rain);
     let lane=0.56+0.44*wave((u-0.413)*2.8);
     let polished=noise(wx*0.764+11.7,wz*1.488);
     let pools=smooth(0.204,0.716,polished*0.67+wet*0.33);
     let rut=noise(wx*0.196,wz*28.85);
     let grit=noise(wx*4.4,wz*160.11);
     let streak=sq(sq(rut))*(0.68+0.32*grit);
     let glimmer=lane*(0.178+0.669*wet+0.362*scuff+0.49*pools)*
       (0.193+0.743*sq(rain)+0.91*streak+0.21*g);
     let colour=v(0.014,0.039,0.062)*(glimmer*wave((f-0.669)*6.74))
                +v(0.0014,0.0035,0.0067)*(0.65+g);
     let fog=sky[x]*(0.112*wave((f-horizon)*44.));
     let edge=1.-wave((f-horizon-0.011)*75.);
     let mut c=colour*(0.35+0.65*edge)+fog;
     if f>0.739{
      let mut orange=0.;
      for toe in hooves{
       let dx=(wx-travel-toe.x)*3.21;
       let dz=(wz+toe.z)*2.107;
       let haze=1./(1.+dx*dx+dz*dz+sq(toe.y*5.29));
       orange+=haze*haze;
      }
      let grit_light=(0.019+0.75*sq(rain)*sq(grit)+0.193*streak)*(0.16+0.84*pools);
      c+=copper(0.46)*(orange*(0.012+0.681*grit_light));
      c+=v(0.007,0.014,0.025)*((0.203+0.65*streak)*grit*grit);
     }
     if f>0.692 {
      let rise=sat((f-0.765)*4.);
      let xoff=(noise(wx*2.638,wz*34.71)-0.5)*0.018+(rain-0.5)*0.012;
      let yoff=(scuff-0.5)*0.073+(rain-0.5)*0.139+(g-0.5)*0.021;
      let muddle=(0.093+1.269*rise)*roughness*(1.477-0.88*pools);
      let xx=x as f32+hf*xoff*muddle;
      let yy=(f-0.617+yoff*muddle)*hf;
      let blur=(0.163+0.044*hf*muddle).min(0.037*hf);
      let mut glint=self.water.fetch(xx,yy)*0.514;
      glint+=self.water.fetch(xx+blur*0.22,yy+blur*0.717)*0.194;
      glint+=self.water.fetch(xx-blur*0.26,yy-blur*0.656)*0.16;
      glint+=self.water.fetch(xx+blur*0.06,yy+blur*1.61)*0.132;
      let intensity=(0.226+0.797*wet+0.23*sq(rain))*(1.-rise*0.29)*(0.334+0.872*pools);
      c+=glint*v(0.962,0.852,0.861)*intensity;
     }
     c
    };
    lens.rgb[idx]+=bg*visibility[idx];
   }
  }
  let mut stars=Dice(5618);
  for _ in 0..744 {
   let x=(stars.next()-0.5)*wf-dist*0.000162*hf+0.506*wf;
   let y=0.344*hf*stars.next();
   if x<0.||x>wf-1.||y>hf*peaks[x as usize][0]{continue}
   let intensity=stars.next().powi(12)*0.748+0.028;
   let q=v(x,y,-3.);
   lens.wire(q,q+xy(0.814,0.),v(0.477,0.763,1.)*intensity,0.53+intensity);
  }
 }
}
fn soft(src:&[V],w:usize,h:usize)->Vec<V> {
 let mut t=vec![O;src.len()];
 let mut d=vec![O;src.len()];
 for j in 0..h{
  for i in 0..w {
   let row=j*w;
   t[row+i]=(src[row+i]*6.+(src[row+i.saturating_sub(1)]+src[row+(i+1).min(w-1)])*4.
       +src[row+i.saturating_sub(2)]+src[row+(i+2).min(w-1)])*0.0625;
  }
 }
 for j in 0..h{
  for i in 0..w{
   d[j*w+i]=(t[j*w+i]*6.+(t[j.saturating_sub(1)*w+i]+t[(j+1).min(h-1)*w+i])*4.
       +t[j.saturating_sub(2)*w+i]+t[(j+2).min(h-1)*w+i])*0.0625;
  }
 }
 d
}
fn expand(src:&[V],w:usize,h:usize,i:usize,j:usize)->V{
 let x=(i as f32*0.5-0.25).clamp(0.,w as f32-1.001);
 let y=(j as f32*0.5-0.25).clamp(0.,h as f32-1.001);
 let k=y as usize*w+x as usize;
 mix(mix(src[k],src[k+1],x.fract()),mix(src[k+w],src[k+w+1],x.fract()),y.fract())
}
fn halation(src:&[V],w:usize,h:usize,depth:usize)->Vec<V>{
 let ww=w/2;let hh=h/2;
 let mut down=vec![O;ww*hh];
 for j in 0..hh{
  for i in 0..ww{
   let k=j*2*w+i*2;
   let mut c=(src[k]+src[k+1]+src[k+w]+src[k+w+1])*0.25;
   if depth==0{c=c*smooth(0.031,0.353,c.x);}
   down[j*ww+i]=c;
  }
 }
 let mut blur=soft(&down,ww,hh);
 if depth<6&&hh>6 {
  let next=halation(&down,ww,hh,depth+1);
  for y in 0..hh{
   for x in 0..ww{
    blur[y*ww+x]=blur[y*ww+x]*0.364+expand(&next,ww/2,hh/2,x,y)*0.808;
   }
  }
 }
 blur
}
fn grade(c:f32,dither:f32)->u8{
 let s=(1.-1./(1.+c*(1.+c*0.471))).max(0.).sqrt();
 (255.*s+dither) as u8
}
fn expose(width:usize,height:usize,t:f32)->Atelier{
 let mut a=Atelier::new(width,height,t);
 let b=body(a.t);
 a.trunk(&b);
 for j in 0..4{ a.leg(&b,j); }
 a.head(&b);
 a.hair(&b);
 a.impacts();
 a.shine();
 a
}
pub fn render(width:usize,height:usize,t:f64,final_pass:bool,rgb:&mut [u8]){
 // A short exposure for readable flight. Five samples retain a crisp centre
 // at rest and create a little motion along the faster fetlocks and sparks.
 let mut a=expose(width,height,t as f32);
 let mut visibility=vec![0.;width*height];
 let centre=if final_pass{0.48}else{1.};
 for i in 0..width*height{
  visibility[i]=if a.eye.depth[i]< -1.{centre}else{0.};
  a.eye.rgb[i]=a.eye.rgb[i]*centre;
 }
 if final_pass{
  for c in &mut a.water.rgb{*c=*c*centre;}
  for (dt,k) in [(-0.00187,0.072),(-0.00081,0.188),(0.00081,0.188),(0.00187,0.072)]{
   let extra=expose(width,height,(t as f32+dt).max(0.));
   for i in 0..width*height{
    if extra.eye.depth[i]< -1. {visibility[i]+=k;}
    a.eye.rgb[i]+=extra.eye.rgb[i]*k;
   }
   for (c,b) in a.water.rgb.iter_mut().zip(extra.water.rgb){ *c+=b*k; }
  }
 }
 a.world(&visibility);
 let w=width;let h=height;
 let glow=halation(&a.eye.rgb,w,h,0);
 for y in 0..h{
  for x in 0..w{
   let i=y*w+x;
   let light=expand(&glow,w/2,h/2,x,y);
   let stop=1.23-0.782*(sq(x as f32/w as f32-0.5)+sq(y as f32/h as f32-0.5));
   let c=(a.eye.rgb[i]+light*v(0.488,0.381,0.33))*stop;
   let dither=(rand(i as u32)-0.5)*1.81+0.47;
   rgb[i*3]=grade(c.x,dither);
   rgb[i*3+1]=grade(c.y,dither);
   rgb[i*3+2]=grade(c.z,dither);
  }
 }
}

