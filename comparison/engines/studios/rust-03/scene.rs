// Lamellae
// Lengths are in field heights. +Y heads down the wing and +Z is air.
use std::ops::{Add,Sub,Mul,Neg};
use std::f32::consts::{PI,TAU};

#[derive(Clone,Copy,Default)]
struct V(f32, f32, f32);
const WHITE:V=V(1.,1.,1.);
const SUN:V=V(-0.518,-0.556,0.65);
const FORWARD:V=V(0.906,0.423,0.);
const SIDE:V=V(-0.423,0.906,0.);
impl Add for V {type Output=V; fn add(self,o:V)->V{V(self.0+o.0,self.1+o.1,self.2+o.2)}}
impl Sub for V {type Output=V; fn sub(self,o:V)->V{V(self.0-o.0,self.1-o.1,self.2-o.2)}}
impl Neg for V {type Output=V;fn neg(self)->V{V(-self.0,-self.1,-self.2)}}
impl Mul<f32> for V {type Output=V; fn mul(self,f:f32)->V{V(self.0*f,self.1*f,self.2*f)}}
impl Mul for V {type Output=V;fn mul(self,o:V)->V{V(self.0*o.0,self.1*o.1,self.2*o.2)}}
impl V {
    fn dot(self,b:V)->f32{self.0*b.0+self.1*b.1+self.2*b.2}
    fn len2(self)->f32{self.dot(self)}
    fn unit(self)->V{self*(1./self.len2().max(1e-16).sqrt())}
    fn cross(self,b:V)->V{V(self.1*b.2-self.2*b.1,self.2*b.0-self.0*b.2,self.0*b.1-self.1*b.0)}
    fn mix(self,b:V,f:f32)->V{self+(b-self)*f}
    fn max(self)->f32{self.0.max(self.1.max(self.2))}
    fn reflect(self,n:V)->V{self-n*(2.*self.dot(n))}
}
fn sq(r:f32)->f32{r*r}
fn sat(r:f32)->f32{r.clamp(0.,1.)}
fn ease(r:f32)->f32{let x=sat(r); x*x*(3.-2.*x)}
fn ramp(a:f32,b:f32,r:f32)->f32{ease((r-a)/(b-a))}
fn mix(a:f32,b:f32,x:f32)->f32{a+(b-a)*x}
fn fract(a:f32)->f32{a-a.floor()}
fn hash(mut n:u32)->u32{
    n^=n>>16; n=n.wrapping_mul(0x7feb352d);
    n^=n>>15; n=n.wrapping_mul(0x846ca68b);
    n^(n>>16)
}
fn rand(x:i32,y:i32)->f32{
    let n=(x as u32).wrapping_mul(0x9e3779b9)^(y as u32).wrapping_mul(0x82ee4991);
    ((hash(n)>>8) as f32)*(1./16777216.)
}

#[derive(Clone,Copy,Default)]
struct Scale{
    x:f32,y:f32,half:f32,lean:f32,curve:f32,round:f32,
    teeth:f32,serration:f32,channels:f32,
    id:f32,phase:f32,strength:f32,tilt:f32,
}
impl Scale{
    fn new(i:i32,j:i32)->Scale{
        let mut n=hash((i+32+64*(j+32)) as u32);
        let mut u=||{ n=hash(n.wrapping_add(0x42fee1)); (n>>8) as f32/16777216.};
        let faded=u();
        Scale{x:i as f32 + (j&1) as f32*0.5+(u()-0.5)*0.27,
              y:j as f32+(u()-0.5)*0.51,
              half:0.528+0.146*u(),lean:(u()-0.5)*0.32,curve:(u()-0.5)*0.19,
              round:0.073+0.24*u(),teeth:(2.+u()*4.).floor(),
              serration:0.050+0.184*u(),channels:(12.+u()*10.).floor(),
              id:u(),phase:(u()-0.5)*0.29,
              strength:(0.39+u()*0.91)*(0.042+0.958*ease(faded/0.19)),tilt:u()-0.5}
    }
}
const GRID:i32=48;
struct Lattice{
    scales:Vec<Scale>,
}
impl Lattice{
    fn new()->Lattice {
        let mut scales=Vec::new();
        for j in -GRID/2..GRID/2 {for i in -GRID/2..GRID/2 {scales.push(Scale::new(i,j));}}
        Lattice{scales}
    }
    fn get(&self,i:i32,j:i32)->Scale{
        self.scales[((i+GRID/2).rem_euclid(GRID)+GRID*(j+GRID/2).rem_euclid(GRID)) as usize]
    }
}
// h carries height, dh/dx and dh/dy. A travelling bend crosses a larger
// breathing mode. The scales are measured in the wing's material coordinates.
#[derive(Clone,Copy)]
struct Wing{ t:f32, lift:f32, pitch:f32, bank:f32 }
impl Wing{
    fn new(t:f32)->Wing{
        Wing{t,lift:0.014*(t*3.07).sin(),pitch:0.064*(t*2.95+0.48).sin(),
             bank:0.058*(t*2.14-1.91).cos()}
    }
    fn h(self,p:V)->V{
        let x=p.0; let y=p.1;
        let (a,b)=(4.04*x+2.64*y-3.10*self.t+0.38).sin_cos();
        let (c,d)=(1.35*x-5.44*y+1.97*self.t+2.17).sin_cos();
        V(self.lift+x*self.bank+y*self.pitch+0.035*a+0.014*c-0.048*y*y+0.008,
          self.bank+0.035*4.04*b+0.014*1.35*d,
          self.pitch+0.035*2.64*b-0.014*5.44*d-0.096*y)
    }
    fn intersect(self,o:V,d:V)->(V,V){
        let mut p=o+d*(-o.2/d.2);
        let mut h=self.h(p);
        for _ in 0..2{
            p=p+d*((h.0-p.2)/(d.2-d.0*h.1-d.1*h.2));
            h=self.h(p);
        }
        (p,h)
    }
    fn anchor(self,p:V,r:f32)->(V,V){
        let h=self.h(p);
        let n=V(-h.1,-h.2,1.).unit();
        (V(p.0,p.1,h.0)+n*(0.60*r),n)
    }
}
// Effective wavelength response of successive chitin plates, in linear light.
fn interference(q:f32)->V{
    const S:[V;9]=[
        V(0.024,0.042,0.172),V(0.008,0.11,0.43),V(0.002,0.252,0.64),
        V(0.001,0.409,0.51),V(0.006,0.442,0.238),V(0.054,0.336,0.089),
        V(0.63,0.388,0.054),V(0.704,0.225,0.017),V(0.32,0.067,0.013)
    ];
    let a=(q*8.).clamp(0.,7.999);
    let i=a as usize; S[i].mix(S[i+1],a-i as f32)
}
#[derive(Clone,Copy,Default)]
struct Patch{ x:f32,v:f32,edge:f32,side:f32,shadow:f32,cell:Scale }
impl Lattice{
    fn surface(&self,p:V,eye:V,h:V)->Patch{
        let bend=(5.03*p.0+1.35*p.1+0.4).sin();
        let bow=(5.43*p.1-2.81*p.0+0.7).sin();
        let u=(0.858*p.0+0.514*p.1+0.044*bend+0.040*bow+0.007*(17.*p.1+10.*p.0).sin())*10.60;
        let v=(-0.514*p.0+0.858*p.1+0.056*(3.34*p.0-4.25*p.1+2.13).sin()+0.006*(16.*p.1+5.*p.0).sin())*8.52;
        // Intersect the inclined, cambered plates over the wing. One local
        // height correction suffices because relief is small vs the pitch.
        let inv=1./(eye.2-eye.0*h.1-eye.1*h.2).max(0.35);
        let du=(0.858*eye.0+0.514*eye.1)*10.60*inv;
        let dv=(-0.514*eye.0+0.858*eye.1)*8.52*inv;
        let first=(v+0.19).floor() as i32;
        let mut s=Patch::default();
        let mut obscurity=0f32;
        for j in first..first+4 {
            let left=(u-(j&1) as f32*0.5).floor() as i32;
            for i in left..=left+1{
                let c=self.get(i,j);
                let z=c.y-v;
                if z < -0.46 {continue}
                let a=(u-c.x-z*(c.lean+z*c.curve))/c.half;
                let relief=(0.59-z)*0.0085+0.0037*(0.48-sq(a).min(1.))+0.002*c.tilt;
                let b=z-dv*relief;
                let x=(u+du*relief-c.x-b*(c.lean+b*c.curve))/(c.half*(1.-0.121*sq(b-0.25)).max(0.42));
                let side=1.-x.abs();
                if side < -0.37 || b < -0.39 {continue;}
                let phi=c.teeth*0.5*x+c.id+0.083*(x*6.84+c.id*13.).sin();
                let gap=2.*(fract(phi)-0.5).abs();
                let tip=b-c.round*sq(x)-0.08*sq(sq(x))
                        -c.serration*gap*gap*(0.8+0.2*(x*10.8+c.id*29.).sin())
                        -0.012*(x*44.+c.id*TAU).sin()-0.10*x*c.tilt-0.005*(x*117.+c.id*23.).sin();
                if tip>=0. && side>=0. {
                    s=Patch{x,v:b,edge:tip,side,shadow:obscurity,cell:c};
                    return s
                }
                let near=(1.-ease((-tip)/0.55))*(1.-ease((-side)/0.3));
                let cast=(1.-ease((-tip-0.084)/0.154))*(1.-ease((-side-0.08)/0.14));
                obscurity=obscurity.max(0.58*near+0.42*cast);
            }
        }
        s
    }
    fn shade(&self,p:V,h:V,eye:V,foot:f32)->V{
        let s=self.surface(p,eye,h); let c=s.cell; let x=s.x; let v=s.v;
        // Tapered flutes curve with the transverse camber. Filter both rib
        // systems in the image footprint to prevent crawling in the distance.
        let a=(x*(1.-0.059*v)+0.032*sq(v)*c.tilt+0.014*(5.3*x+2.5*v+c.id*14.).sin())*c.channels*0.5+c.id*5.;
        let lane=a.floor();
        let w=rand(lane as i32,(c.id*15541.) as i32);
        let b=v*(38.+10.*w)+w+0.17*(a*5.+8.*v).sin()+0.055*(v*49.+w*17.).cos();
        let mote=rand((a*5.).floor() as i32,(b*2.+c.id*106.).floor() as i32);
        let angular=a*TAU+0.16*(v*18.+w*6.).sin()+0.067*(v*82.+a*3.).sin();
        let (sd,cd)=angular.sin_cos();
        let filter=1.-ramp(0.0023,0.0048,foot);
        let hf=1.-ramp(0.0006,0.00169,foot);
        let rib=0.5+0.5*cd;
        let lip=0.5+0.5*(0.72*cd-0.69*sd);
        let cross=0.5+0.5*(b*TAU).cos();
        let comb=mix(0.77,0.20+0.84*rib+0.55*sq(sq(lip))+
            (0.21+hf*0.71*(sq(cross)-0.4))*(1.-rib),filter);
        let scab=0.74+0.44*w+0.57*(mote-0.5)*(0.31+0.69*hf);
        let slope_u=h.1*0.86+h.2*0.514;
        let slope_v=h.2*0.86-h.1*0.514;
        let lateral=slope_u-0.163*x+0.044*c.tilt;
        let axial=slope_v+0.10-0.044*v+0.087*c.tilt;
        let bend=0.51*eye.0+0.29*(eye.1-0.4);
        let q=0.343+0.147*(3.38*p.0-2.64*p.1+0.59).sin()+
            0.074*(10.5*p.0+5.7*p.1+0.42).sin()+
            1.57*slope_u-0.56*axial-0.080*x+0.091*(v-0.5)+c.phase+0.043*(w-0.5)+bend;
        let stripe=p.1-0.23*(p.0*p.0)+0.39*p.0;
        let pigment=0.59+0.41*ramp(0.015,0.33,(stripe+0.04).abs());
        let color=interference(q);
        let lobe=1./(1.+sq(10.3*(lateral-0.089+0.25*axial+bend)));
        let silk=1./(1.+sq(18.*(axial+0.032+0.08*x+bend*0.37)));
        let rim=1.-ease(s.edge/0.023);
        let flank=1.-ease(s.side/0.044);
        let glint=sq(sq(lip))*filter+0.26*(1.-filter);
        let sheen=1./(1.+sq(50.*(axial+0.075*x+0.038*v+0.035*w+0.05+0.15*bend)));
        let highlight=sq(lobe)*sq(silk)*glint*(0.65+3.2*w)+
            sheen*glint*(0.55+1.8*sq(w))*(0.4+lobe);
        let ambient=(1.-0.926*s.shadow)*(0.55+0.45*ease(s.edge/0.047))*(0.56+0.44*ease(s.side/0.087));
        let exposed=c.strength*(0.385+1.11*lobe+0.23*silk)*(1.16-0.43*sat(v))*pigment;
        let iridescence=color*(comb*exposed*scab)*(1.-0.11*rim);
        let lipcolor=V(0.64,0.84,0.96).mix(V(1.0,0.67,0.27),ramp(0.42,0.8,q));
        let flashes=lipcolor*(0.83*highlight+0.029*glint+0.009*exposed+
            (0.43*rim+0.17*flank)*(0.35+0.77*silk+1.44*w)*exposed);
        let copper=ramp(0.46,0.91,q);
        let fleck=ramp(0.977,0.998,mote)*glint*sq(w)*filter;
        let scatter=lipcolor*(fleck*(0.49+1.92*sheen+0.33*lobe))+
            V(0.87,0.64,0.21)*(sq(copper)*sq(1.-s.shadow)*0.22*glint*scab);
        (iridescence+flashes+scatter)*ambient+V(0.001,0.003,0.007)
    }
}

// One quadratic per free surface. M stores the rotated inverse squared
// semiaxes scaled so the potential has unit slope near the interface.
#[derive(Clone,Copy,Default)]
struct Ball{
    c:V, r:f32, mx:V,my:V,mz:V,
}
#[derive(Clone,Copy,Default)]
struct Curve{a:f32,b:f32,c:f32}
impl Curve{
    fn at(self,t:f32)->f32{(self.a*t+2.*self.b)*t+self.c}
    fn roots(self,k:f32)->(f32,f32){
        let q=self.b*self.b-self.a*(self.c-k);
        if q<0.{return(100.,-100.)}
        let delta=q.sqrt(); ((-self.b-delta)/self.a,(-self.b+delta)/self.a)
    }
}
impl Ball{
    fn new(c:V,r:f32,n:V,along:V,stretch:f32,width:f32)->Ball{
        let b=n.cross(along).unit(); let a=b.cross(n);
        let z=1./(stretch*width);
        let axis=|v:V| (a*(v.dot(a)/sq(stretch))+b*(v.dot(b)/sq(width))+n*(v.dot(n)/sq(z)))*(0.5/r);
        Ball{c,r,mx:axis(V(1.,0.,0.)),my:axis(V(0.,1.,0.)),mz:axis(V(0.,0.,1.))}
    }
    fn m(self,v:V)->V{V(self.mx.dot(v),self.my.dot(v),self.mz.dot(v))}
    fn ray(self,o:V,d:V)->Curve{
        let v=o-self.c; let md=self.m(d);
        Curve{a:d.dot(md),b:v.dot(md),c:v.dot(self.m(v))-0.5*self.r}
    }
}
#[derive(Clone,Copy,Default)]
struct Drop{
    big:Ball,small:Ball,k:f32,
}
impl Drop{
    fn single(big:Ball)->Drop{Drop{big,..Drop::default()}}
    fn normal(self,p:V)->V{
        let a=p-self.big.c; let g=self.big.m(a);
        if self.k<=0.{return g.unit()}
        let b=p-self.small.c; let h=self.small.m(b);
        let t=sat(0.5+(a.dot(g)-self.big.r*0.5-b.dot(h)+self.small.r*0.5)/(2.*self.k));
        g.mix(h,t).unit()
    }
    fn roots(self,o:V,d:V)->(f32,f32){
        let a=self.big.ray(o,d);
        if self.k<=0. {return a.roots(0.)}
        let b=self.small.ray(o,d);
        let (ai,ao)=a.roots(0.); let (bi,bo)=b.roots(0.);
        let (mut l,mut r)=(ai.min(bi),ao.max(bo));
        // Only a short interval can contain the meniscus. Intersect both
        // expanded quadrics, then refine the two roots of their smooth union.
        // The potential can be almost k on one side of a shoulder even
        // though the correction to the lower potential is at most k/4.
        let (ia,oa)=a.roots(self.k); let (ib,ob)=b.roots(self.k);
        let lo=ia.max(ib); let hi=oa.min(ob);
        if hi<=lo || (lo>=l && hi<=r){return(l,r)}
        let phi=|u:f32|{
            let x=a.at(u); let y=b.at(u);
            x.min(y)-0.25/self.k*sq((self.k-(x-y).abs()).max(0.))
        };
        let edge=|mut out:f32,mut inn:f32|{
            for _ in 0..16 {
                let mid=(inn+out)*0.5;
                if phi(mid)<0.{inn=mid}else{out=mid}
            }
            inn
        };
        if lo<l && l<=hi { l=edge(lo,l) }
        if lo<=r && r<hi { r=edge(hi,r) }
        if lo>r || hi<l{
            // A silhouette ray can hit the water bridge alone. Locate its
            // grazing minimum before bracketing the entrance and exit.
            let mut left=lo;let mut right=hi;
            for _ in 0..15 {
                let u=mix(left,right,1./3.); let v=mix(left,right,2./3.);
                if phi(u)<phi(v){right=v}else{left=u}
            }
            let g=0.5*(left+right);
            if phi(g)<0. {l=l.min(edge(lo,g));r=r.max(edge(hi,g));}
        }
        (l,r)
    }
}
const A:f32=0.167;
const B:f32=0.096;
const C:f32=0.120;
fn combine(a:f32,b:f32)->f32{(a*a*a+b*b*b).cbrt()}
fn path(t:f32)->V{
    let d=0.2075*t+0.009*(2.16*t).sin()+0.038*ramp(2.,2.43,t)+0.059*ramp(3.5,3.95,t);
    V(-0.617,-0.216,0.)+FORWARD*d+SIDE*(0.017*(2.30*t-0.3).sin()+0.009*(4.26*t).sin())
}
fn waiting(time:f32,r1:f32,r2:f32,lateral:f32)->V{
    let w=Wing::new(time);
    let p=path(time);
    let (a,_)=w.anchor(p,r1);
    // Aim for tangency with the slightly wider equators at frames 48 and 84.
    let mut distance=r1+r2;
    let mut b=p;
    for _ in 0..8{
        b=p+FORWARD*distance+SIDE*lateral;
        let (q,_)=w.anchor(b,r2);
        distance+=r1+r2+0.00665-(q-a).len2().sqrt();
    }
    b
}
struct Scene {
    wing:Wing, scales:Lattice, drops:Vec<Drop>, balls:Vec<(Ball,f32)>, view:V, down:V,
    focus:V, centre:V, sun:V, foot:f32,
}
impl Scene{
    fn new(t:f32,height:usize)->Scene{
        let wing=Wing::new(t);
        let ab=combine(A,B);
        let second=waiting(2.,A,B,-0.082);
        let third=waiting(3.50,ab,C,0.038);
        let p=path(t);
        let (start,rad,other,q) = if t<3.5 {(2.,A,B,second)}else{(3.5,ab,C,third)};
        let dt=t-start;
        let f=ramp(0.,0.395,dt);
        let r=mix(rad,combine(rad,other),ramp(0.13,0.87,f));
        let (base,n)=wing.anchor(p,r);
        let mut drops=Vec::new(); let mut balls=Vec::new();
        // Volume-preserving axial recoil starts as each neck fills.
        let kick=|when:f32|{
            let elapsed=(t-when-0.145).max(0.);
            0.183*(elapsed*18.6).sin()*(-3.85*elapsed).exp()
        };
        let wobble=kick(2.)+1.23*kick(3.5);
        let along=FORWARD+SIDE*(0.20*(t*6.2).sin()+wobble*2.1);
        let roll=(t*7.43).sin()*0.016;
        let main=Ball::new(base,r,n,along,1.033+roll+wobble,1.019-roll*0.5-0.39*wobble);
        balls.push((main,1.));
        let passive=|loc:V,radius:f32|{
            let (c,z)=wing.anchor(loc,radius); Ball::new(c,radius,z,FORWARD,1.021,1.019)
        };
        if (0.0..0.395).contains(&dt){
            let rr=other*(1.-0.28*f);
            let (baby,nn)=wing.anchor(q.mix(p,0.91*f),rr);
            let small=Ball::new(baby,rr,nn,along,1.021+0.11*(PI*f).sin(),1.019);
            let neck=0.005+0.114*ramp(0.,0.22,dt)*(1.-ramp(0.235,0.395,dt));
            drops.push(Drop{big:main,small,k:neck});
            balls.push((small,1.-ramp(0.13,0.78,f)));
        }else{drops.push(Drop::single(main));}
        for (when,loc,rr) in [(2.,second,B),(3.5,third,C)] {
            if t<when{
                let b=passive(loc,rr);
                drops.push(Drop::single(b));balls.push((b,1.));
            }
        }
        let angle=0.46+0.030*(1.44*t-1.43).sin();
        let (s,c)=angle.sin_cos();
        let view=V(0.,s,c);
        let down=V(0.,c,-s);
        let follow=ramp(4.33,6.21,t);
        let centre=V(0.050*(t/6.-0.5)+0.037*follow,
                     0.024*(t*0.64-1.57).sin()+0.058*follow,0.);
        let sun=(SUN+V(0.085*(t*1.74).sin(),0.074*(t*1.31-0.78).cos(),0.)).unit();
        Scene{wing,scales:Lattice::new(),drops,balls,view,down,focus:p,centre,sun,foot:1./height as f32}
    }
    // Shadow of the cap and the compressed stripe of transmitted light on
    // the wing. The weaker caustic moves under the leading edge of the bead.
    fn illuminate(&self,p:V,mut value:V,wet:bool)->V{
        let mut light=1.;
        let mut warm=0.;
        for &(b,weight) in &self.balls{
            let q=(b.c-p)*(1./b.r);
            let d=q.len2();
            if d>6.25{continue}
            let a=q.dot(self.sun);
            let r2=(d-a*a).max(0.);
            let shadow=(1.-ramp(0.60,1.59,r2))*ramp(-0.32,0.38,a);
            let contact=1.-ramp(0.91,1.62,d);
            let band=1.-ramp(0.016,0.54,(r2-0.34).abs());
            let lens=ramp(0.42,0.96,a)*(1.-ramp(0.08,0.66,r2));
            let caustic=band*ramp(0.33,0.79,a);
            let wetting=if wet {1.}else{0.16+0.84*ramp(1.10,2.32,d)};
            light=mix(light,wetting*(light*(1.-0.75*shadow-0.16*contact)+
                2.69*lens+1.29*caustic+0.18*contact),weight);
            warm+=(0.09*caustic+0.25*lens)*weight*wetting;
        }
        value=value*V(light+warm,light+0.38*warm,0.91*light+0.09);
        value
    }
    fn sky(&self,d:V)->V{
        // A scalloped opening in a canopy, a broken reflection from the sun,
        // and a cooler strip of grazing backlight make the water legible.
        let u=d.0;let v=d.1;let z=d.2;
        let canopy=(u*8.+v*4.+z*8.).sin()*0.105+(u*13.-v*16.+z*3.).sin()*0.064+
            (u*35.+v*24.-z*23.).sin()*0.026;
        let open=ramp(-0.06,0.055,z*0.59-v*0.65-u*0.29-0.48+canopy);
        let sky=V(0.88,1.48,2.17).mix(V(4.1,5.65,6.10),ramp(0.,1.,-u));
        let leaves=V(0.018,0.050,0.044)+V(0.18,0.31,0.14)*ramp(0.024,0.25,canopy);
        let mut c=leaves.mix(sky,open);
        let dist=(d-self.sun).len2();
        let halo=0.020/(0.0025+dist);
        let sun=(1.-ramp(0.00085,0.0058,dist))*545.+(1.-ramp(0.005,0.014,dist))*32.;
        let speck=(d-self.sun-V(0.139,-0.056,0.045)).len2();
        let silver=(1.-ramp(0.00021,0.0032,speck))*71.;
        let side=(d-V(0.845,-0.483,0.224)).len2();
        c=c+V(1.,0.93,0.74)*(halo+sun+silver)
            +V(0.59,0.84,1.16)*(0.41/(0.012+side)+97.*(1.-ramp(0.,0.0039,side)));
        let slit=1.-ramp(0.045,0.099,(u+0.44*(v-0.28)-0.87).abs());
        let edge=(1.-ramp(0.02,0.17,(z-0.23+0.34*canopy).abs()))*ramp(-0.19,0.38,-u);
        let reflection=V(3.3,5.1,7.2)*(slit*ramp(0.06,0.32,z))+
            V(2.5,4.0,5.2)*(edge*ramp(-0.087,0.14,canopy));
        c+reflection
    }
    fn outside(&self,p:V,d:V)->V{
        if d.2>=0.04 {return self.sky(d)}
        if d.2> -0.32 {
            return V(0.016,0.035,0.052).mix(self.sky(d),ramp(-0.20,0.04,d.2))
        }
        let (q,h)=self.wing.intersect(p,d);
        if !((q-p).len2()<=1.44){return V(0.022,0.058,0.094)}
        let c=self.scales.shade(q,h,-d,0.004);
        V(0.016,0.035,0.052).mix(c,ramp(-0.32,-0.79,d.2)*0.74)
    }
    fn transmitted(&self,drop:Drop,mut p:V,mut d:V,eta:f32)->V{
        let mut c=V(0.,0.,0.); let mut energy=1.;
        for _ in 0..4{
            let (_,t)=drop.roots(p,d);
            if t<0.00001{return c+self.outside(p,d)*energy}
            let exit=p+d*t;
            if exit.2<self.wing.h(exit).0 && d.2< -0.28{
                let (q,h)=self.wing.intersect(p,d);
                let value=self.scales.shade(q,h,-d,self.foot*0.57);
                return c+self.illuminate(q,value,true)*V(0.983,1.03,1.08)*energy
            }
            let n=drop.normal(exit);
            let cos=sat(n.dot(d));
            let inv=1./eta;
            let disc=1.-inv*inv*(1.-cos*cos);
            if disc>0. {
                let a=disc.sqrt();
                let refr=d*inv+n*(a-inv*cos);
                let f=0.021+0.979*sq(sq(1.-a))*(1.-a);
                c=c+self.outside(exit,refr)*(energy*(1.-f));
                energy*=f;
                if energy<0.031{return c}
            }
            d=d.reflect(n);
            p=exit;
            energy*=0.92;
        }
        c+V(0.032,0.083,0.094)*energy
    }
    fn glass(&self,drop:Drop,p:V)->V{
        let n=drop.normal(p);
        let cos=sat(n.dot(self.view));
        let eta=0.7502;
        let a=(1.-eta*eta*(1.-cos*cos)).sqrt();
        let d=(-self.view)*eta+n*(eta*cos-a);
        let rel=(p-drop.big.c)*(1./drop.big.r);
        let ripple=0.011*(1.+12.*(drop.big.r-0.167).max(0.));
        let rn=(n+V((11.4*rel.1+2.2*rel.0-5.3*self.wing.t).sin(),
            (8.1*rel.0-3.2*rel.2-6.2*self.wing.t).sin(),0.)*ripple).unit();
        let refl=self.outside(p,(-self.view).reflect(rn));
        let f=0.5*(sq((eta*cos-a)/(eta*cos+a))+sq((cos-eta*a)/(cos+eta*a)));
        let rim=ramp(0.63,0.16,cos);
        let line=1.-ramp(0.065,0.226,cos);
        let streak=1./(1.+sq((rn.dot(self.view)-0.374)*23.));
        let facing=ramp(0.27,0.65,-rn.dot(self.sun));
        let fire=V(0.93,0.97,0.82)*(0.64*streak*facing)+
            V(0.32,0.56,0.63)*(0.29*sq(rim)*(0.47+rn.1).max(0.));
        let edge=V(0.61,0.89,1.)*line*(0.14+0.22*n.1.abs());
        let mut through=self.transmitted(drop,p,d,eta);
        // Trace the outer annulus at the red and blue indices too. Dispersion
        // is minute on axis, most evident in the folded reflections at the rim.
        let weight=ramp(0.72,0.39,cos);
        if weight>0.{
            let ray=|e:f32|{
                let refr=(-self.view)*e+n*(e*cos-(1.-e*e*(1.-cos*cos)).sqrt());
                self.transmitted(drop,p,refr,e)
            };
            through.0=mix(through.0,ray(0.75165).0,weight);
            through.2=mix(through.2,ray(0.74765).2,weight);
        }
        through*((1.-f)*(1.22-1.01*rim))+refl*(f*1.30)+fire+edge
    }
    fn trace(&self,x:f32,y:f32)->(V,f32){
        let o=V(x,0.,0.)+self.down*y+self.centre+self.view*0.73;
        let d=-self.view;
        let mut distance=2.; let mut hit=None;
        for &drop in &self.drops {
            let (a,_)=drop.roots(o,d);
            if a<distance{distance=a; hit=Some(drop)}
        }
        if let Some(drop)=hit {
            let p=o+d*distance;
            if p.2>=self.wing.h(p).0{
                let c=self.glass(drop,p);
                let off=(p-self.focus).dot(self.down).abs();
                return(c,0.00028+0.0015*ease((off-0.18)*1.9))
            }
        }
        let (p,h)=self.wing.intersect(o,d);
        let q=p-self.focus;
        let depth=q.dot(self.view)-0.016;
        let radius=0.00036+0.0073*sq(q.1*0.86-q.0*0.22)+0.0016*sq(q.0)+
            0.006*(depth.abs()-0.075).max(0.);
        let c=self.scales.shade(p,h,self.view,(self.foot*0.9).max(radius*0.84));
        (self.illuminate(p,c,false),radius.min(0.009))
    }
}
// A shallow focal wedge follows the travelling contact. Reflections and
// ridges are still in linear light while the out-of-focus highlights spread.
fn soften(src:&[V],blur:&[f32],w:usize,h:usize,vertical:bool)->Vec<V>{
    let mut dst=vec![V::default();src.len()];
    for j in 0..h{
        for i in 0..w{
            let k=j*w+i;
            let sigma=blur[k];
            let mut value=src[k];
            if sigma>0.30{
                let (start,end,stride)=if vertical{(j,h-j,w)}else{(i,w-i,1)};
                let support=(sigma*2.26).ceil() as usize;
                let sr=1./(sigma*2.46);
                let mut weight=1.;
                for l in 1..=support{
                    let f=sq(sat(1.-sq(l as f32*sr)));
                    if l<=start{value=value+src[k-l*stride]*f; weight+=f}
                    if l<end{value=value+src[k+l*stride]*f; weight+=f}
                }
                value=value*(1./weight);
            }
            dst[k]=value;
        }
    }
    dst
}
fn output(x:f32,grain:f32)->u8{
    let v=x.max(0.);
    let tonemap=v*(2.43*v+0.078)/(v*(2.38*v+0.59)+0.185);
    (255.*tonemap.sqrt()+grain) as u8
}
pub fn render(width:usize,height:usize,t:f64,final_pass:bool,rgb:&mut [u8]){
    let scene=Scene::new(t as f32,height);
    let mut colors=Vec::with_capacity(width*height);
    let mut blur=Vec::with_capacity(width*height);
    let f=scene.foot;
    let bw=width.div_ceil(4); let bh=height.div_ceil(4);
    let mut flare=vec![V::default();bw*bh];
    for j in 0..height{
        let y=(j as f32+0.5-height as f32*0.5)*f;
        for i in 0..width{
            let x=(i as f32+0.5-width as f32*0.5)*f;
            let (c,r)=if final_pass{
                // The sharp focal strip and the water receive four rotated
                // subpixel samples. Two suffice for the defocused regions.
                let (a,r)=scene.trace(x+0.33*f,y+0.14*f);
                let (b,s)=scene.trace(x-0.33*f,y-0.14*f);
                let r=r.min(s);
                let wt=0.5*(1.-ramp(0.55,1.26,r/f));
                let mut color=(a+b)*0.5;
                if wt>0. {
                    let (c,_)=scene.trace(x-0.14*f,y+0.33*f);
                    let (d,_)=scene.trace(x+0.14*f,y-0.33*f);
                    color=color.mix((c+d)*0.5,wt);
                }
                (color,r)
            }else{scene.trace(x,y)};
            let c=c*(1.-0.46*(sq(x*0.9)+sq(y)));
            let b=(j/4)*bw+i/4;
            flare[b]=flare[b]+c*(ramp(0.44,2.0,c.max())*0.0625);
            colors.push(c);blur.push(r/f);
        }
    }
    let tmp=soften(&colors,&blur,width,height,false);
    let film=soften(&tmp,&blur,width,height,true);
    let glow_radius=vec![height as f32*0.0031;bw*bh];
    let glow=soften(&soften(&flare,&glow_radius,bw,bh,false),&glow_radius,bw,bh,true);
    for j in 0..height{
        for i in 0..width{
            let k=j*width+i;
            let glow_x=i/4;let glow_y=j/4;
            let u=(i%4) as f32*0.25;let v=(j%4) as f32*0.25;
            let g=|y:usize|glow[y*bw+glow_x].mix(glow[y*bw+(glow_x+1).min(bw-1)],u);
            let halo=g(glow_y).mix(g((glow_y+1).min(bh-1)),v);
            let c=film[k]+halo*0.12;
            let grain=(rand(i as i32,j as i32)-0.5)*2.3+0.5;
            rgb[3*k]=output(c.0,grain);rgb[3*k+1]=output(c.1,grain);rgb[3*k+2]=output(c.2,grain);
        }
    }
}
