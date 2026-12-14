/* Courser — a nocturne in drawn copper
 * Lengths in metres; +x down the track, y up, +z toward the near flank.
 * All geometry including light filaments is rebuilt at an absolute shutter time.
 */
function setup(THREE,renderer,width,height,final) {
'use strict';
const {sin,cos,atan2,acos,tan,sqrt,hypot,abs,pow,max,min,exp,floor,PI}=Math;
const TAU=2*PI, rad=PI/180;
const mix=(a,b,t)=>a+(b-a)*t, clip=(x,a=0,b=1)=>max(a,min(b,x)), fract=x=>x-floor(x);
const smooth=(a,b,x)=>{let r=clip((x-a)/(b-a)); return r*r*(3-2*r)};
const gauss=x=>exp(-x*x);
const W=(x,y,z=0)=>[x,y,z];
const add=(a,b)=>W(a[0]+b[0],a[1]+b[1],a[2]+b[2]);
const between=(a,b,t=0.5,dz=0)=>W(mix(a[0],b[0],t),mix(a[1],b[1],t),mix(a[2],b[2],t)+dz);
const step=(a,dx=0,dy=0,dz=0)=>W(a[0]+dx,a[1]+dy,a[2]+dz);
const len=(a,b)=>hypot(b[0]-a[0],b[1]-a[1]);
const rot=(a,t,x,y,z=0)=>W(a[0]+x*cos(t)-y*sin(t),a[1]+x*sin(t)+y*cos(t),a[2]+z);
const advance=(a,ang,l)=>step(a,sin(ang)*l,-cos(ang)*l);
const part=(a,r,w=r)=>[a[0],a[1],a[2],r,w];
function hash(k){k=(k*1597334677)|0;k=Math.imul(k^k>>>16,2246822507);k=Math.imul(k^k>>>13,3266489909);return ((k^k>>>16)>>>0)/4294967296}
let seed=4;
function rng(){return hash(++seed)}
function cm(a,b,c,d,t){return b+0.5*t*((c-a)+t*((2*a-5*b+4*c-d)+t*(3*(b-c)+d-a)))}
function spline(A,t) {
  const n=A.length-1,p=clip(t)*n,i=min(n-1,floor(p)),a=A[max(i-1,0)],b=A[i],c=A[i+1],d=A[min(n,i+2)];
  let out=[];for(let j=0;j<b.length;j++) out.push(cm(a[j],b[j],c[j],d[j],p-i));return out;
}
// Piecewise C1 Hermite with nonuniform key times, including a tangent at lift and landing.
function curve(A,t) {
  let i=1;while(i<A.length-3 && A[i+1][0]<t)i++;
  let a=A[i-1],b=A[i],c=A[i+1],d=A[i+2],h=c[0]-b[0],r=clip((t-b[0])/h),v=1-r;
  let out=[];for(let j=1;j<b.length;j++)out.push(b[j]*v*v*(1+2*r)+c[j]*r*r*(1+2*v)+h*r*v*(v*(c[j]-a[j])/(c[0]-a[0])-r*(d[j]-b[j])/(d[0]-b[0])));return out;
}

// Integrating the acceleration ramp lets a foot or spark stay attached to
// its own patch of ground across the tempo shift. No dependence on a past call.
const start=2.64, ramp=.78, f0=1.445, f1=1.685, L0=5.05,L1=6.20, pre=.408;
function extension(t){return smooth(start,start+ramp,t)}
function integral(t) {
  const r=clip((t-start)/ramp);
  return ramp*(r*r*r*(1-.5*r))+max(0,t-start-ramp);
}
const cycle=t=>pre+f0*t+(f1-f0)*integral(t);
const distance=t=>f0*L0*t+(f1*L1-f0*L0)*integral(t);
const frequency=t=>mix(f0,f1,extension(t));
const speed=t=>mix(f0*L0,f1*L1,extension(t));
function clock(q) {
  let t=(q-pre)/f0;for(let i=0;i<4;i++)t+=(q-cycle(t))/frequency(t);return t
}
function gait(t){
  let q=cycle(t),g=TAU*q,e=extension(t);
  const lift=.018*sin(2*g+.35)+.011*sin(1.78*t+.4);
  const wy=(.064+.009*e)*cos(g-.16)+lift, hy=(.068+.013*e)*cos(g+1.95)+.6*lift;
  return {t,g,q,e,wy,hy,D:distance(t),pulse:gauss((t-3.05)/.20)};
}
const legs=[
  {fore:false,near:false,offset:0,stance:.221},
  {fore:false,near:true,offset:.121,stance:.240},
  {fore:true,near:false,offset:.297,stance:.219},
  {fore:true,near:true,offset:.450,stance:.237}
];
function strike(leg,t) {
  return (leg.fore?(leg.near?1.305:1.092):(leg.near?.054:-.216))+extension(t)*(leg.fore?.093:.065);
}
function track(leg,s) {
  let {t,q,e,D}=s,{fore,near,offset,stance:d}=leg;
  let u=fract(q-offset), t0=clock(q-u),t1=clock(q-u+1), t2=clock(q-u+d);
  let x0=strike(leg,t0),x1=strike(leg,t1), x2=x0+distance(t0)-distance(t2),l1=speed(t1)/frequency(t1),l2=speed(t2)/frequency(t2);
  let ang=-.563,ax=.083*(1-cos(ang)),ay=-.083*sin(ang);
  let x,y,b;
  if(u<d) {
    let f=u/d;
    b=ang*smooth(.77,1.055,f);
    x=x0-(D-distance(t0))+.083*(1-cos(b));
    y=-.083*sin(b);
  } else {
    let lead=near?1:0;
    const mid=fore?[
      [d+.044,x2-.184,.178,-70],
      [d+.116,-.264+.147*lead-.072*e,.405,-110],
      [d+.211,-.138+.123*lead-.033*e,.562,-133],
      [d+.302,.19+.112*lead,.629,-134],
      [d+.410,.531+.058*lead,.569,-109],
      [d+.505,.864+.067*lead,.484,-81],
      [.826,1.274+.104*lead+.094*e,.425,-33],
      [.886,1.431+.118*lead+.163*e,.348,1],
      [.947,x1+.224+.021*e,.124,6]
    ]:[
      [d+.047,x2-.205,.163,-65],
      [d+.112,-1.682+.109*lead-.194*e,.343,-78],
      [d+.183,-1.624+.093*lead-.202*e,.523,-95],
      [d+.265,-1.354+.061*lead-.162*e,.524,-110],
      [d+.366,-.994+.047*lead-.064*e,.543,-105],
      [d+.474,-.596+.054*lead,.524,-80],
      [d+.564,-.270+.127*lead,.422,-54],
      [.888,x1+.109,.273,-21],
      [.946,x1+.192+.017*e,.110,1]
    ];
    [x,y,b]=curve([[d-.042,x2+l2*.042,0,0],[d,x2+ax,ay,ang/rad],...mid,[1,x1,0,0],[1.045,x1-l1*.045,0,0]],u);
    b*=rad;y=max(y,.08*abs(sin(b)));
  }
  let sign=near?1:-1;
  const z=sign*((fore?.160:.175)+.021*sin(TAU*u)*smooth(d,.39,u)*(1-smooth(.75,1,u)));
  let H=W(x,y,z);
  let load=sin(PI*clip(u/d));
  let F=rot(H,b,-.096-.033*load,.148-.046*load);
  return {H,F,u,b,load,sign};
}

// A pair of constrained triangles per limb. The upper arm folds back while
// the front carpus bends forward. Stifle and hock take the opposite branches.
function bend(leg,s) {
  const {fore,stance:d}=leg, {wy,hy,e}=s;
  let {H,F,u,b,sign,load}=track(leg,s);
  let a=fore?-1:1, reach=Math.tanh((F[0]-(fore?.555:-.65))*1.67);
  let P=fore?W(.756+.158*reach,1.198+wy+.012*reach,.201*sign):
             W(-.672+.058*reach,1.282+hy+.018*reach,.191*sign);
  const l0=fore?.38:.452, l1=fore?.468:.487, l2=fore?.344:.394;
  let base=atan2(F[0]-P[0],P[1]-F[1]), L=len(P,F);
  let relaxed=fore?-.66+.55*reach:.554+.541*reach;
  const fold=smooth(d+.014,d+.231,u)*(1-smooth(fore?.721:.845,fore?.896:.99,u));
  let rearBend=fore?.006:.023+.055*load;
  let R=l1+l2-rearBend;
  // Smoothly distribute the last few mm of reach through the shoulder girdle.
  let extra=max(0,L-l0-R+.005);
  P=advance(P,base,.72*extra); L=len(P,F); R+=.28*extra;
  let delta=acos(clip((L*L+l0*l0-R*R)/(2*L*l0),-1,1));
  let extreme=base+a*delta;
  let theta=mix(extreme,fore?max(extreme,relaxed):min(extreme,relaxed),fold);
  let E=advance(P,theta,l0);E[2]+=.021*sign;
  let base2=atan2(F[0]-E[0],E[1]-F[1]), L2=len(E,F);
  let bend=acos(clip((L2*L2+l1*l1-l2*l2)/(2*L2*l1),-1,1));
  let K=advance(E,base2-a*bend,l1);K[2]=mix(E[2],F[2],.64)+.009*sign;
  return {P,E,K,F,H,u,b,load,sign,fore};
}

// The looms. Each surface has an inset copper-oxide core, then actual threads
// on independently wound paths, plus free bundles for the long hair and spray.
const scene=new THREE.Scene(), camera=new THREE.PerspectiveCamera(14,width/height,.05,600);
const reflectionCamera=camera.clone();
const uniforms={
  uT:{value:0},uD:{value:0},uSpan:{value:4.83},uPX:{value:1},
  uCenter:{value:new THREE.Vector2()},uE:{value:0}
};
const glslCommon=`
float sat(float x){return clamp(x,0.,1.);}
float bell(float x){return exp(-x*x);}
uniform float uT,uD,uSpan,uPX,uE;
uniform vec2 uCenter;
vec3 glow(float h){
  h=clamp(h,0.,1.5);
  return vec3(1.0,.051+.389*h*h,.008+.064*h*h*h+.22*max(0.,h-1.));
}
`;
function stream(n,fields,triangles,mat){
  let stride=Object.values(fields).reduce((a,b)=>a+b,0);
  const data=new Float32Array(n*stride),index=new Uint32Array(triangles*3);
  const geo=new THREE.BufferGeometry();
  let buf=new THREE.InterleavedBuffer(data,stride);buf.setUsage(THREE.DynamicDrawUsage);
  let o=0;
  for(let k in fields){geo.setAttribute(k,new THREE.InterleavedBufferAttribute(buf,fields[k],o));o+=fields[k]}
  geo.setIndex(new THREE.BufferAttribute(index,1).setUsage(THREE.DynamicDrawUsage));
  let mesh=new THREE.Mesh(geo,mat);mesh.frustumCulled=false;scene.add(mesh);
  return {mesh,data,index,commit(v,i){
    if(v>data.length||i>index.length)throw new Error('Loom overflow '+v+'/'+data.length+' '+i+'/'+index.length);
    buf.clearUpdateRanges();buf.addUpdateRange(0,v);buf.needsUpdate=true;
    geo.index.clearUpdateRanges();geo.index.addUpdateRange(0,i);geo.index.needsUpdate=true;geo.setDrawRange(0,i);
  }};
}
const coreMaterial=new THREE.ShaderMaterial({
  uniforms,side:THREE.DoubleSide,vertexShader:glslCommon+`
    attribute vec2 patina;
    varying vec3 N,V,P;
    varying vec2 paint;
    void main(){
      paint=patina;N=normal;P=position;
      V=cameraPosition-position;
      gl_Position=projectionMatrix*viewMatrix*vec4(position,1.);
    }`,
  fragmentShader:glslCommon+`
    varying vec3 N,V,P;
    varying vec2 paint;
    void main(){
      vec3 n=normalize(N);
      vec3 v=normalize(V);
      float rim=pow(1.-sat(abs(dot(v,n))),2.);
      float frontLight=pow(sat(dot(n,vec3(.54,.76,.36))),3.);
      float backLight=pow(sat(dot(n,vec3(-.59,.67,.449))),2.);
      float gloss=pow(sat(dot(n,vec3(.34,.66,.671))),18.);
      float pulse=bell((uT-2.975-.128*abs(P.x-.31))/.121);
      vec3 bronze=vec3(.032,.0045,.0017)+vec3(.22,.044,.009)*frontLight+
         vec3(.6,.139,.019)*rim+vec3(.4,.11,.031)*gloss;
      vec3 blue=vec3(.032,.057,.084)*backLight+vec3(.006,.009,.013);
      vec3 c=blue*.74+paint.x*(.74*bronze*(1.+1.8*pulse)+glow(.45)*paint.y);
      gl_FragColor=vec4(c,1.);
    }`
});
const wireMaterial=new THREE.ShaderMaterial({
  uniforms,side:THREE.DoubleSide,transparent:true,depthWrite:false,depthTest:true,blending:THREE.AdditiveBlending,
  vertexShader:glslCommon+`
    attribute vec3 direction;
    attribute vec4 flux;
    varying vec4 val;
    void main(){
      vec4 p=viewMatrix*vec4(position,1.);
      vec3 t=mat3(viewMatrix)*direction;
      vec2 ortho=t.xy-p.xy*t.z/p.z;
      ortho=vec2(-ortho.y,ortho.x)/max(length(ortho),.000001);
      gl_Position=projectionMatrix*p;
      float r=abs(flux.x)*uPX*.5;
      float d=(r+.72)*sign(flux.x);
      gl_Position.xy+=ortho*d*gl_Position.w*vec2(2./1920.,2./1080.)/uPX;
      val=vec4(d,r,flux.y,flux.z);
    }`,
  fragmentShader:glslCommon+`
    varying vec4 val;
    void main(){
      float a=smoothstep(-.61,.61,val.y-abs(val.x))*min(1.,val.y*2.+.1);
      float h=val.z;
      vec3 c=h<0.?mix(vec3(.10,.38,.64),vec3(.65,.88,1.),sat(-h-.18)):glow(h);
      gl_FragColor=vec4(c*(val.w*a),1.);
    }`
});
wireMaterial.forceSinglePass=true;
const cores=stream(90000,{position:3,normal:3,patina:2},175000,coreMaterial);
const fibers=stream(500000,{position:3,direction:3,flux:4},500000,wireMaterial);
let cp=0,ci=0,wp=0,wi=0;
function quad(arr,i,a,b,c,d) {
  arr[i]=a;arr[i+1]=b;arr[i+2]=c;arr[i+3]=c;arr[i+4]=b;arr[i+5]=d;
}
function thread(points){
  let buf=fibers.data;
  for(let j=0;j<points.length;j++){
    let a=points[max(0,j-1)],p=points[j],b=points[min(points.length-1,j+1)];
    let dx=b[0]-a[0],dy=b[1]-a[1],dz=b[2]-a[2];
    if(j>0){
      let k=wp/10;quad(fibers.index,wi,k-2,k-1,k,k+1);wi+=6
    }
    for(let side=-1;side<=1;side+=2){
      buf[wp++]=p[0];buf[wp++]=p[1];buf[wp++]=p[2];
      buf[wp++]=dx;buf[wp++]=dy;buf[wp++]=dz;
      buf[wp++]=side*p[3];buf[wp++]=p[4];buf[wp++]=p[5];buf[wp++]=0;
    }
  }
}
function bar(p,w,h,f){return [p[0],p[1],p[2],w,h,f]}
function hairline(knots,w,h,f,n=20){
  let path=[];
  for(let j=0;j<=n;j++) {
    let t=j/n;
    path.push(bar(spline(knots,t),w*(.18+.82*pow(sin(PI*t),.48)),h,f));
  }
  thread(path);
}
function ribbon(A,count,opt={}) {
  const cuts=opt.cuts||max(13,(A.length-1)*5), sides=opt.sides||max(14,min(52,Math.ceil(count*.32)));
  const spin=opt.spin??.59,pitch=opt.pitch??0;
  let shade=opt.shade??1,bright=opt.bright??1,width=opt.w??1;
  let core=opt.core??.975,phase=rng()*TAU;
  let C=[];
  for(let i=0;i<=cuts;i++) {
    let t=i/cuts,p=spline(A,t),a=spline(A,t-.003),b=spline(A,t+.003);
    let angle=p[5]??opt.angle??atan2(b[1]-a[1],b[0]-a[0]);
    let nx=-sin(angle),ny=cos(angle);
    let r=max(.0001,p[3]),w=max(.0001,p[4]);
    let slope=clip((b[3]-a[3])/max(.0001,len(a,b)),-2,2);
    let wave=spin*(.69*sin(t*4.12+phase)+1.24*t)+pitch*t;
    let c=[p[0],p[1],p[2],nx,ny,r,w,wave];
    C.push(c);
    for(let k=0;k<sides;k++) {
      let u=k*TAU/sides, e=cos(u), h=sin(u);
      let radius=core*(1+.016*cos(3*u-3*wave)+.007*cos(7*u-6*wave+phase));
      let nd=cores.data;
      if(i>0) {
        let j=cp/8,k1=k==sides-1?j-k:j+1;
        quad(cores.index,ci,j-sides,k1-sides,j,k1);ci+=6;
      }
      nd[cp++]=p[0]+e*r*radius*nx;nd[cp++]=p[1]+e*r*radius*ny;nd[cp++]=p[2]+h*w*radius;
      nd[cp++]=e*nx-slope*ny;nd[cp++]=e*ny+slope*nx;nd[cp++]=h*r/w;
      nd[cp++]=shade;nd[cp++]=opt.under||0;
    }
  }
  for(let k=0;k<count;k++) {
    let theta=(k+.66*rng())*TAU/count;
    let seed1=rng()*TAU,seed2=rng()*TAU;
    let strandWidth=width*(.47+1.12*rng()**2);
    let heat=.16+.64*rng(),energy=.31+1.03*rng()**2;
    let lift=.007+.041*rng()**3;
    let accent=rng()<.062;
    if(accent){strandWidth*=1.28;heat+=.18;energy*=2.04}
    let swerve=.052+.14*rng(), row=[];
    for(let i=0;i<=cuts;i++) {
      let u=i/cuts,c=C[i],bend=sin(PI*u);
      let a=theta+c[7]+swerve*sin(theta*2+phase-u*5.6)+.087*sin(theta*4+u*7.4+phase)+.023*sin(seed1+u*7.2);
      let e=cos(a),h=sin(a);
      let r=1+.016*cos(3*a-3*c[7])+.007*cos(7*a-6*c[7]+phase)+lift+.012*sin(5.4*u+seed2);
      let x=c[0]+c[3]*e*c[5]*r,y=c[1]+c[4]*e*c[5]*r,z=c[2]+h*c[6]*r;
      let taper=.067+.933*pow(bend,.34);
      let v=abs(h), edge=pow(1-v,2.2);
      let crown=max(.0,c[4]*e-.19*c[3]*e);
      let hot=gauss((u-.5-.394*sin(seed1+NOW.t*1.21))/.067);
      let gleam=gauss((.45*c[3]*e+.8*c[4]*e+.45*h-.93)/.106);
      let light=(.434+.29*crown+.29*edge+.84*gleam)*(.62+.36*sin(u*7+seed1)+hot*1.46);
      let pulse=gauss((NOW.t-2.975-.128*abs(x-.31)+.056*(y-1.24))/.128);
      let value=bright*energy*light*(1+1.98*pulse);
      if(opt.barrel) {
        let side=smooth(.47,.92,h);
        let mask=smooth(.191,.382,u)*(1-smooth(.557,.738,u));
        value*=mix(1.,.091+.909*mask,side);
        value*=1.-.806*smooth(.576,.712,u)*smooth(.544,.89,e);
      }
      let col=heat+.17*gleam+.29*hot+.43*pulse;
      if(k%35===7 && !accent){col=-.29;value*=.38}
      row.push([x,y,z,strandWidth*taper,col,value]);
    }
    thread(row);
  }
  return C;
}
let NOW;

// Leg volumes overlap at moving bones. Separate tapered bundles travel
// between landmarks so the joints are not simple hinges.
function limb(s,leg) {
  const {P,E,K,F,H,u,b,load,sign,fore}=bend(leg,s);
  const near=sign===1;
  const presence=near?1:.49;
  const beam=(a,c,t,d=0,z=0)=>{
    let p=between(a,c,t,z*sign),D=len(a,c);
    return step(p,-d*(c[1]-a[1])/D,d*(c[0]-a[0])/D,0)
  };
  function wind(A,n,b=1,options={}){
    return ribbon(A,n,{shade:presence,bright:presence*b,...options})
  }
  if(fore) {
    let cap=W(.272+.45*(P[0]-.76),1.493+s.wy,sign*.152);
    let point=step(P,-.094,.069,-.002*sign);
    let B=(C,r,w,a)=>[...part(C,r,w),a];
    // A continuous thoracic sling. Section planes rotate from blade to elbow.
    wind([
      B(step(cap,-.081,-.016),.027,.031,-.63),
      B(between(cap,point,.087,.033*sign),.091,.102,-.69),
      B(between(cap,point,.293,.049*sign),.166,.124,-.82),
      B(between(cap,point,.614,.047*sign),.201,.144,-1.03),
      B(between(cap,point,.881,.029*sign),.215,.152,-1.19),
      B(step(P,-.093,.018,.017*sign),.206,.139,-1.43),
      B(step(between(P,E,.284),-.063,-.015,.014*sign),.177,.129,-1.576),
      B(step(between(P,E,.601),-.027,-.011,.015*sign),.143,.114,-1.694),
      B(beam(P,E,.862,-.013,.009),.117,.099,-1.883),
      B(beam(P,E,1.003,0),.084,.079,-1.883),
      B(beam(P,E,1.158),.014,.018,-1.883)
    ],164,.91,{spin:.614,cuts:53});
    let T=step(between(cap,P,.433),-.074,.058,.094*sign);
    wind([
      part(T,.013,.015),
      part(beam(T,E,.214,-.021,.023),.061,.056),
      part(beam(T,E,.525,-.039,.046),.094,.056),
      part(beam(T,E,.774,-.025,.023),.071,.047),
      part(beam(T,E,1.041,-.012,.017),.021,.023)
    ],69,.784,{spin:.26,w:.84});
  } else {
    let hip=W(-.713+.5*(P[0]+.67),1.513+s.hy,.132*sign);
    let C=step(P,-.041,.01,-.043*sign);
    const angle=atan2(E[1]-hip[1],E[0]-hip[0]);
    wind([
      part(step(hip,-.033,.027,-.027*sign),.041,.023),
      part(step(hip,-.015,-.066),.212,.142),
      part(C,.281,.196),
      part(beam(C,E,.315,-.024,.011),.277,.184),
      part(beam(C,E,.629,-.022,.008),.244,.142),
      part(beam(C,E,.860,-.028,-.012),.177,.126),
      part(beam(C,E,.983,-.023,-.013),.113,.091),
      part(beam(C,E,1.114,-.027,-.019),.065,.05),
      part(beam(C,E,1.164,-.028,-.022),.019,.018)
    ],182,1,{angle,spin:.96});
    let base=step(C,-.114,.112,.07*sign),D=beam(E,K,.313,-.014,.006);
    wind([
      part(step(base,.065,.042),.012,.026),
      part(step(base,-.023,-.019,.044*sign),.115,.078),
      part(beam(base,D,.338,-.049,.085),.133,.077),
      part(beam(base,D,.609,-.026,.068),.116,.061),
      part(beam(base,D,.839,-.014,.029),.087,.046),
      part(D,.032,.026)
    ],92,.917,{spin:-.412});
  }
  // Forearm / gaskin, lower cannon and backswept tendon.
  const m=fore?1:1.205;
  wind([
    part(beam(E,K,-.14),.036,.026),
    part(beam(E,K,.002),.100*m,.087*m),
    part(beam(E,K,.216,.005),.103*m,.079*m),
    part(beam(E,K,.455,.012),.081*m,.065*m),
    part(beam(E,K,.768,.005),.044*m,.045*m),
    part(beam(E,K,.938),.052*m,.050*m),
    part(beam(E,K,1.019),.057*m,.045*m),
    part(beam(E,K,1.117),.021,.017)
  ],87,.994,{spin:fore?.529:-.673});
  wind([
    part(beam(K,F,-.119),.026,.026),
    part(beam(K,F,0),.058,.052),
    part(beam(K,F,.142),.049,.043),
    part(beam(K,F,.421,.006),.033,.032),
    part(beam(K,F,.698,.004),.034,.034),
    part(beam(K,F,.88),.04,.039),
    part(beam(K,F,.993,-.003),.051,.043),
    part(beam(K,F,1.092),.026,.033)
  ],51,1.174,{spin:-.244,w:1.11,cuts:24});
  wind([
    part(beam(E,K,.510,fore?-.031:-.058),.009,.012),
    part(beam(E,K,.746,fore?-.041:-.071),.016,.019),
    part(beam(E,K,.963,fore?-.047:-.069),.025,.027),
    part(beam(K,F,.24,-.035),.014,.02),
    part(beam(K,F,.647,-.034),.013,.016),
    part(beam(K,F,.977,-.029),.023,.023)
  ],24,1.148,{cuts:23,spin:.183});
  let crown=rot(H,b,-.017,.092);
  wind([
    part(beam(F,crown,-.298),.019,.02),
    part(F,.048,.047),
    part(beam(F,crown,.398,.004),.034,.036),
    part(crown,.049,.047),
    part(rot(H,b,-.012,.069),.052,.047)
  ],38,1.19,{spin:.32,cuts:14});
  const shoe=(x,y,z=0)=>rot(H,b,x,y,z);
  wind([
    part(shoe(-.018,.12),.018,.024),
    part(shoe(-.019,.095),.051,.052),
    part(shoe(-.012,.068),.056,.055),
    part(shoe(-.005,.026),.069,.059),
    part(shoe(.001,.009),.077,.061),
    part(shoe(.001,.002),.075,.057)
  ],54,.92,{angle:b-PI/2,core:1,spin:.097,cuts:17,w:.91});
  for(let y of [.007,.020,.081]){
    let path=[];
    for(let j=0;j<=26;j++){
      let theta=j*TAU/26;
      path.push(bar(shoe((.077-y*.208)*cos(theta)-.21*y,y+.002*sin(theta),(.061-y*.073)*sin(theta)),y<.01?1.83:1.06,.54+.32*load,presence*(.91+2.8*load)));
    }
    thread(path)
  }
}
function body(s){
  let {g,hy,wy,t,e}=s;
  let v=.022*sin(g-.4),breath=.013*sin(2.76*t)+.008*sin(g);
  const spine=(x,y,d,w)=>part(W(x,y+mix(hy,wy,smooth(-.71,.519,x)),v*(.19-x)),d,w);
  ribbon([
    spine(-1.03,1.299,.025,.061),
    spine(-.98,1.295,.178,.159),
    spine(-.84,1.297,.279,.246),
    spine(-.678,1.29,.312,.299),
    spine(-.471,1.263,.298,.288),
    spine(-.291,1.213,.316,.296),
    spine(-.069,1.173,.356+breath,.337+breath),
    spine(.151,1.184,.368+breath,.343+breath),
    spine(.342,1.206,.384,.316),
    spine(.542,1.207,.357,.272),
    spine(.711,1.221,.285,.223),
    spine(.823,1.221,.192,.174),
    spine(.877,1.24,.041,.054)
  ],271,{angle:0,spin:.57,barrel:true,pitch:-.54,under:.023,cuts:55});
  // The lifted crest flows into the back. The lower taper forms the throat.
  const poll=W(1.237+.103*e+.053*sin(g-1.147),1.914-.064*e-.056*sin(g-1.15)+.44*wy+.016*sin(t*2.1),.011*sin(g+.14));
  const root=W(.51,1.322+wy,-.012);
  const neckAt=(f,dx,dy,d,w)=>part(step(between(root,poll,f),dx,dy),d,w);
  const N=[
    neckAt(-.22,0,.025,.037,.066),neckAt(-.105,.021,.001,.268,.212),
    neckAt(.014,.025,.019,.343,.25),neckAt(.195,.037,.034,.332,.23),
    neckAt(.385,.041,.037,.278,.205),neckAt(.575,.039,.041,.226,.184),
    neckAt(.744,.017,.04,.189,.154),neckAt(.891,-.005,.026,.149,.125),
    neckAt(.986,.001,.009,.097,.093),neckAt(1.075,.006,-.012,.035,.036)
  ];
  let angle=atan2(poll[1]-root[1],poll[0]-root[0]);
  ribbon(N,206,{spin:-.54,pitch:.42,angle,cuts:48,under:.022});
  let throat=step(poll,-.026,-.163,.076);
  ribbon([
    part(W(.426,1.48+wy,.221),.013,.017),
    part(W(.63,1.522+wy,.203),.076,.054),
    part(step(between(root,poll,.459),.053,.014,.177),.095,.049),
    part(step(between(root,poll,.72),.012,-.002,.148),.069,.031),
    part(throat,.02,.015)
  ],72,{spin:.24,bright:.864,w:.91});
  // An unbroken ridge over the withers joins the two longitudinal looms.
  for(let k=0;k<27;k++) {
    let u=k/26,theta=u*1.022,sw=.013*sin(u*19.118+.328*sin(g));
    let cx=cos(theta),cz=sin(theta);
    let points=[W(-.516,1.265+.291*cx+hy,.311*cz),
      W(-.259,1.224+.314*cx+mix(hy,wy,.39),.311*cz),
      W(.052,1.176+.373*cx+mix(hy,wy,.72)+sw,.352*cz),
      W(.253,1.196+.381*cx+wy+sw,.332*cz+.019)];
    for(let q of [.307,.399,.509,.617,.76,.871]) {
      let n=spline(N,q);
      points.push(W(n[0]-sin(angle)*n[3]*cx,n[1]+cos(angle)*n[3]*cx+sw,n[2]+n[4]*cz+.016));
    }
    hairline(points,1.327-.74*u,.55+.173*sin(9*k),.314+.83*sin(k*3.49)**4,53);
  }
  return {poll,N,angle};
}
function face(s,poll) {
  let {g,t,e}=s;
  let a=(-49+6.4*e+4.76*sin(g-.79)+2.1*sin(t*3.51))*rad;
  const head=(x,y,z=0)=>rot(poll,a,x,y,z);
  const skull=(x,top,bottom,w)=>part(head(x,.5*(top+bottom)),.5*(top-bottom),w);
  ribbon([
    skull(-.094,.002,-.024,.024),skull(-.051,.065,-.084,.089),
    skull(.041,.096,-.153,.13),skull(.125,.11,-.179,.139),
    skull(.189,.101,-.173,.116),skull(.241,.083,-.143,.099),
    skull(.318,.075,-.103,.088),skull(.418,.066,-.079,.073),
    skull(.477,.073,-.073,.081),skull(.518,.064,-.078,.085),
    skull(.562,.041,-.066,.076),skull(.578,.011,-.049,.052),
    skull(.581,-.008,-.031,.029)
  ],119,{angle:a,spin:.194,pitch:-.34,w:.896,under:.014,cuts:54});
  const mandible=(x,y,d,w)=>part(head(x,y),d,w);
  ribbon([
    mandible(.018,-.082,.029,.084),mandible(.083,-.117,.067,.132),
    mandible(.142,-.126,.071,.125),mandible(.203,-.126,.059,.116),
    mandible(.318,-.106,.033,.079),mandible(.432,-.082,.033,.063),
    mandible(.511,-.071,.034,.059),mandible(.549,-.068,.032,.044),
    mandible(.561,-.063,.021,.027)
  ],69,{angle:a,spin:.30,w:.847,bright:.964,cuts:36});
  for(let sign of [-1,1]) {
    const near=sign===1;
    const base=head(near?.003:.043,.062,sign*.071);
    let theta=PI/2-(near?-.101:.39)-.077*sin(1.86*t+sign*3.91)-.14*sin(.5*g+.17*sign)*sin(3.16*t);
    let ear=(x,y,z)=>rot(base,theta,x,y,z);
    ribbon([part(ear(-.042,0,0),.014,.021),part(ear(.006,0,0),.037,.033),
      part(ear(.067,.001,0),.038,.024),part(ear(.122,.002,0),.022,.013),
      part(ear(.163,-.005,0),.002,.002)],34,{angle:theta,spin:.499,shade:near?1:.67,bright:near?1.152:.698,cuts:20});
    hairline([ear(.006,-.031,.017),ear(.055,-.034,.011),ear(.131,-.016,.006),ear(.161,-.005,0)],1.51,.773,1.35);
    if(!near)continue;
    ribbon([part(ear(.045,-.014,.031),.003,.002),part(ear(.079,-.01,.024),.015,.006),part(ear(.144,-.008,.009),.001,.002)],0,{angle:theta,shade:.05,core:1});
  }
  // Cheek and brow follow the orbit; shadow insets, two arcs and a glint
  // cue the eye even when the turning wires are moving at full speed.
  ribbon([
    part(head(.013,-.036,.086),.026,.028),part(head(.062,-.078,.122),.062,.034),
    part(head(.118,-.101,.117),.069,.047),part(head(.172,-.112,.116),.058,.031),
    part(head(.211,-.103,.101),.026,.027)
  ],58,{spin:-.71,w:.84});
  function almond(x,y,z,length,d,w,b,shade=0,under=0){
    let at=(u,v=0,dz=0)=>rot(head(x,y,z),a+b,u,v,dz);
    ribbon([part(at(-length),.001,.001),part(at(-.61*length),.83*d,.7*w),part(at(0),d,w),
      part(at(.63*length),.76*d,.67*w),part(at(length),.001,.001)],0,
      {shade,under,angle:a+b,core:1,sides:16,cuts:14});return at;
  }
  let eye=almond(.16,.035,.129,.051,.033,.018,.188,.038);
  ribbon([part(eye(-.061,.003,-.019),.013,.011),part(eye(-.036,.031,-.006),.013,.016),
    part(eye(-.005,.038,-.006),.014,.012),part(eye(.031,.027,-.009),.011,.013),
    part(eye(.064,.012,-.018),.002,.005)],21,{spin:.09,w:.944});
  hairline([eye(-.043,-.004,.008),eye(-.013,.024,.015),eye(.019,.019,.019),eye(.043,.002,.011)],1.49,.85,1.33);
  hairline([eye(-.045,-.005,.009),eye(-.011,-.018,.017),eye(.021,-.016,.019),eye(.043,.002,.011)],1.322,.42,.708);
  let eye1=almond(.164,.036,.146,.015,.014,.007,.23,1,1.35);
  almond(.165,.035,.151,.011,.0051,.004,.391,.017);
  hairline([eye1(-.011,.003,.01),eye1(-.004,.009,.01),eye1(.003,.008,.01)],3.12,1.27,6,9);
  let r0=seed;
  let nose=almond(.507,.022,.081,.037,.024+.002*sin(g),.014,.91,.009);
  ribbon([part(nose(-.055,.005,-.014),.003,.004),part(nose(-.047,.021,-.006),.009,.009),
    part(nose(-.028,.035,-.003),.009,.01),part(nose(.008,.031,-.001),.009,.009),
    part(nose(.031,.014,-.004),.006,.007),part(nose(.04,-.006,-.009),.001,.002)],13,{spin:.073,w:.71,cuts:23});
  hairline([nose(-.042,.002,.004),nose(-.014,.024,.011),nose(.015,.019,.013),nose(.039,-.003,.01)],1.971,.547,1.261);
  hairline([nose(-.038,-.006,.005),nose(-.013,-.025,.009),nose(.015,-.024,.011),nose(.037,-.005,.01)],1.22,.687,.722);
  almond(.516,-.056,.079,.059,.005,.004,.039,.068);
  hairline([head(.439,-.058,.077),head(.488,-.064,.084),head(.541,-.063,.078),head(.567,-.056,.063)],1.31,.563,.894);
  hairline([head(.223,.019,.096),head(.273,.042,.082),head(.387,.043,.058),head(.467,.021,.084)],2.07,.498,1.57);
  seed=r0+2;
  // A fan of shallow facial fibres joins jaw, temple and throat.
  for(let i=0;i<19;i++){
    let k=i/18;
    hairline([head(-.042,.012,.094),head(.003,-.013-.062*k,.133),
      head(.087,-.018-.107*k,.15+.013*k),
      head(.153,-.012-.109*k,.161-.006*k),
      head(.247,.013-.105*k,.119-.006*k),head(.385,.03-.119*k,.076)],.48+.39*k,.38+.31*sin(k*PI),.27+.45*sin(k*9.61)**2,32);
  }
  return head;
}

// Bundles in the slipstream. A travelling wave lags further behind the dock
// with filament length. Each tuft gets a group path plus individual curl.
function locks(s,neck,head) {
  const {g,t,e,hy}=s,{poll,N,angle}=neck;
  let speedPhase=TAU*t*1.48+.47*e;
  for(let group=0;group<3;group++){
    let tail=group===0,fore=group===2;
    let bunches=tail?16:fore?5:22, strands=tail?15:fore?8:12, n=tail?56:fore?23:36;
    for(let i=0;i<bunches;i++){
      let f=(i+.5)/bunches,phi=rng()*TAU,m=.55+rng()*.51;
      let height=.134*(rng()-.5),drift=rng()-.5, depth=(rng()-.5)*(tail?.221:.184);
      let groupLength=tail?(.978+.087*e+.298*rng()):fore?(.14+.122*rng()):(.492+.114*e+.339*rng());
      for(let j=0;j<strands;j++) {
        let spread=rng()-.5,off=rng()-.5,shiver=rng()*TAU;
        let heat=.24+.64*rng(), glow=.24+1.41*rng()**2,thick=.61+1.52*rng()**2;
        let L=groupLength*(1+.211*spread);
        let root,reach=clip(f+.064*off);
        if(tail){
          root=W(-.929+.036*off,1.429+hy+.053*(reach-.5),.041*spread+.014*sin(g));
        } else if(fore){
          root=head(.058+.053*reach,.095+.018*off,.039+.07*reach);
        } else {
          let k=spline(N,.222+.661*reach);
          root=W(k[0]-.959*k[3]*sin(angle),k[1]+.959*k[3]*cos(angle),k[2]+.047*spread+.027*off);
        }
        let path=[];
        for(let l=0;l<=n;l++){
          let u=l/n,v=1-u,w=sin(PI*u),delay=u*L;
          let flail=sin(phi+delay*11.57-speedPhase),wave=sin(g-delay*6.3+f*1.16);
          let frizz=.023*off*sin(shiver+u*12-speedPhase)+.014*spread*sin(phi+u*21-.8*g);
          let x,y,z;
          if(tail) {
            x=root[0]-delay*(1+.022*flail);
            y=root[1]-.126*u+.018*w-(.462-.187*e)*u*u+
              .157*(f-.5)*u+.088*(sin(g-delay*4.6+1.87)-sin(g+1.87))+
              u*((.055+.046*m)*wave+.086*flail+height+.251*drift+.088*spread+frizz)+.056*w*sin(1.14*phi+3.78*u-g);
            z=root[2]+u*(depth+.077*cos(phi-delay*7+.69*g)+.081*off);
          } else if(fore){
            x=root[0]-u*L;y=root[1]+.093*w+u*(height+.036*flail+.031*off+frizz);
            z=root[2]+u*(depth+.027*sin(g+u*6.14+phi));
          } else {
            x=root[0]-delay*(.835+.139*u)+.016*sin(phi+g-u*4)*w;
            y=root[1]+(.071+.068*m)*sin(PI*u*.892)-(.181+.121*drift-.073*e)*u*u+
               u*(height+.088*flail+.048*wave+.058*spread+1.67*frizz);
            z=root[2]+(1-pow(v,3))*(depth+.039*sin(phi+u*6.12-.44*g)+.084*off+.079);
          }
          let pulse=gauss((t-(tail?3.109:3.002)-.094*reach-delay*.353)/.137);
          let flow=.57+.34*sin(4*u+phi+f*5)+.65*gauss((u-.5-.46*sin(shiver+.916*t))/.104);
          let vFlux=glow*flow*(tail?.804:.756)*(1+(tail?4.76:5.89)*pulse);
          let color=heat+.13*flow+.607*pulse;
          if(j===1&&i%3===1) {vFlux*=.42;color=-.46}
          path.push([x,y,z,thick*(.09+.91*pow(v,.469)),color,vFlux]);
        }
        thread(path);
        // Short-lived incandescent knots travel down a strand and peel away
        // into the wake, brightest at the passing crest of the pulse.
        if(!fore&&(i+j)%2===1) {
          let v=fract(.147*shiver+1.92*phi+j*.305+t*(tail?1.216:1.609));
          let r=min(.999,v*1.347),k=floor(n*r),z=r*n-k;
          let q=between(path[k],path[k+1],z);
          let free=max(0,v-.717);
          let gain=gauss((t-(tail?3.146:3.049)-.073*reach-.394*r*L)/.183);
          let b=step(q,-(tail?.33:1.06)*free,free*(.43*spread+.28*off-.22*free),free*drift);
          let w=(.97+1.86*abs(spread))*sin(PI*v),intensity=glow*(1.11+4.23*gain);
          thread([bar(step(b,.012+.073*free,.002*off+.038*free*spread),.273*w,.61,.26*intensity),bar(b,w,.94+.27*gain,intensity)]);
        }
      }
    }
  }
}

// Surface projection for long connecting filaments. Intersect the current
// triangulated skin along the lateral axis. Drape each family in 3D over
// the resulting front depth, lifting it slightly clear at flexion creases.
const strideGrid=1056,rowsGrid=626,gridScale=320;
const relief=new Float32Array(strideGrid*rowsGrid);
function flank(s,poll){
  let D=cores.data,I=cores.index;
  relief.fill(0);
  for(let i=0;i<ci;i+=3){
    let a=8*I[i],b=8*I[i+1],c=8*I[i+2],z=D[a+2];
    if(z<.034&&D[b+2]<.034&&D[c+2]<.034)continue;
    let ax=(D[a]+1.228)*gridScale,ay=(D[a+1]-.291)*gridScale;
    let bx=(D[b]+1.228)*gridScale,by=(D[b+1]-.291)*gridScale;
    let cx=(D[c]+1.228)*gridScale,cy=(D[c+1]-.291)*gridScale;
    let x0=max(0,Math.ceil(min(ax,bx,cx))),x1=min(strideGrid-1,floor(max(ax,bx,cx)));
    let y0=max(0,Math.ceil(min(ay,by,cy))),y1=min(rowsGrid-1,floor(max(ay,by,cy)));
    bx-=ax;cx-=ax;by-=ay;cy-=ay;
    let det=bx*cy-by*cx;if(abs(det)<1e-7)continue;
    bx/=det;by/=det;cx/=det;cy/=det;
    for(let y=y0;y<=y1;y++)for(let x=x0;x<=x1;x++) {
      let u=cy*(x-ax)-cx*(y-ay),v=bx*(y-ay)-by*(x-ax);
      if(u>=0&&v>=0&&u+v<=1) {
        let h=z+u*(D[b+2]-z)+v*(D[c+2]-z),k=x+y*strideGrid;
        if(h>relief[k])relief[k]=h;
      }
    }
  }
  function weave(A,count,mod=1,bend=.32,n=51) {
    let C=[],phi=rng()*TAU;
    for(let j=0;j<=n;j++){
      let u=j/n,p=spline(A,u),a=spline(A,u-.003),b=spline(A,u+.003);
      let k=p[2]/max(.00001,len(a,b));
      C.push([p[0],p[1],(a[1]-b[1])*k,(b[0]-a[0])*k]);
    }
    for(let i=0;i<count;i++) {
      let l=(i+.74*rng())/count,rank=2*l-1;
      let heat=.22+.644*rng(),lift=.004+.011*rng(),seed=rng()*TAU;
      let energy=mod*(.12+.76*rng()**2),w=.46+.81*rng()**2;
      if(i%17===8){w*=1.37;energy*=1.62;heat+=.117}
      let row=[];
      for(let j=0;j<=n;j++){
        let u=j/n,c=C[j],taper=pow(sin(PI*u),.57);
        let f=rank+.15*sin(3.41*rank+u*5.14+phi)+bend*taper*sin(u*5.64+.941*phi+rank)+.026*sin(seed+6.17*u);
        let x=c[0]+c[2]*f,y=c[1]+c[3]*f;
        let k=Math.round((x+1.228)*gridScale)+Math.round((y-.291)*gridScale)*strideGrid;
        let h=relief[k]||0;
        let z=max(h,.96*max(relief[k+1],relief[k-1],relief[k-strideGrid],relief[k+strideGrid]))+lift;
        let glint=gauss((u-.484-.398*sin(seed+s.t*1.34))/.082);
        let pulse=gauss((s.t-2.975-.128*abs(x-.31)+.056*(y-1.24))/.128);
        row.push([x,y,z,w*taper+.04,heat+.26*glint+.41*pulse,energy*taper*smooth(.081,.188,h)*(.48+.39*sin(phi+u*6.74+seed)+1.31*glint)*(1+2.38*pulse)]);
      }
      thread(row);
    }
  }
  let {P,E,K}=bend(legs[3],s),H=bend(legs[1],s),{wy,hy}=s;
  const at=(p,x,y,r)=>W(p[0]+x,p[1]+y,r);
  const A=(x,y,r)=>W(x,y+mix(hy,wy,smooth(-.58,.479,x)),r);
  const neck=(f,dx,dy,r)=>at(between(W(.38,1.376+wy),poll,f),dx,dy,r);
  // Crest, broad back to rump, arcing ribs and the lower edge of the flank.
  weave([neck(.89,0,.01,.01),neck(.654,0,.068,.073),neck(.384,.03,.057,.059),
    A(.368,1.469,.066),A(.105,1.447,.019),A(-.236,1.433,.039),A(-.57,1.461,.065),
    A(-.821,1.374,.077),at(H.P,-.207,-.143,.069),at(H.E,-.134,.039,.021)],48,.944,.23,62);
  weave([neck(.83,0,-.104,.016),neck(.597,.082,-.031,.085),
    A(.631,1.397,.054),A(.457,1.327,.096),A(.158,1.279,.115),
    A(-.209,1.282,.094),A(-.516,1.367,.099),A(-.746,1.362,.056),A(-.89,1.193,.014)],51,.771,.259,62);
  weave([at(H.P,-.191,.008,.018),at(H.P,-.065,.13,.067),
    A(-.45,1.32,.084),A(-.211,1.184,.123),A(.011,1.038,.087),
    A(.262,.986,.089),at(E,-.081,.093,.067),at(between(E,K,.347),0,0,.026)],39,.94,.178,58);
  weave([A(-.271,1.435,.056),A(-.064,1.306,.134),A(.086,1.131,.125),
    A(.277,1.003,.07),at(E,.021,.092,.028)],28,.687,-.27);
  // Around the buttock, along the quadriceps, over the shoulder blade.
  weave([A(-.246,1.23,.034),A(-.463,1.422,.065),at(H.P,-.063,.147,.056),
    at(H.P,-.186,.005,.069),at(between(H.P,H.E,.698),-.154,-.045,.081),
    at(between(H.E,H.K,.447),-.023,.014,.031),at(between(H.E,H.K,.72),0,0,.012)],38,1.047,.178);
  weave([A(-.716,1.473,.031),at(H.P,.079,.047,.059),at(between(H.P,H.E,.568),.096,.013,.108),
    at(H.E,.06,0,.056),at(between(H.E,H.K,.491),.045,0,.013)],25,.794,.27,39);
  weave([A(-.148,1.387,.019),A(.175,1.443,.064),A(.381,1.434,.116),
    at(P,-.142,.129,.089),at(P,-.058,.027,.068),at(between(P,E,.6),.048,.007,.059),
    at(E,.041,.024,.057),at(between(E,K,.41),0,0,.022)],47,1.083,.296,56);
  weave([neck(.68,0,-.081,.035),neck(.461,.069,-.077,.053),
    at(P,-.226,.083,.058),at(E,-.069,.114,.069),
    at(E,-.034,-.03,.04),at(between(E,K,.471),-.016,.004,.019)],34,.933,.33);
  weave([A(.087,1.107,.011),A(.253,1.248,.073),A(.394,1.347,.054),
    neck(.317,.025,.027,.077),neck(.581,.026,.04,.051),neck(.88,0,.021,.013)],31,.91,.138);
}

// Impact history in track coordinates. Ballistic trails are clipped at
// the instant they hit the water. A second family of flashes follows push-off.
uniforms.uHits={value:Array.from({length:8},()=>new THREE.Vector4())};
function spray(s) {
  let hit=0;
  for(let leg of legs) {
    for(let type of [0,1]){
      let phase=leg.offset+type*(leg.stance-.027),q0=floor(s.q-phase)+phase;
      let t0=clock(q0),age=s.t-t0,origin=strike(leg,clock(q0-phase+leg.offset))+distance(clock(q0-phase+leg.offset))-s.D;
      let Z=(leg.near?1:-1)*(leg.fore?.16:.175);
      uniforms.uHits.value[hit++].set(origin,Z,age,type);
      if(age>.56||origin< -3.4)continue;
      let r0=seed;
      seed=1283+floor(q0*100)*527+type*7955;
      for(let k=0;k<(type?78:162);k++){
        let a=age-rng()*(type?.028:.036),blue=k%4===1;
        let direction=(rng()-.74)*(type?7.41:5.64),side=(rng()-.5)*2.435;
        let kick=(type?.771:1.038)*(.41+2.85*rng()**1.56);
        let h=.43+.711*rng(),w=1.23+3.1*rng()**3;
        let f=(1.33+12.5*rng()**2)*(leg.near?1:.66)*(type?.717:1);
        let X=origin+(rng()-.5)*.156, depth=Z+(rng()-.5)*.071;
        let y0=type?.023:.006,gravity=blue?15:10.7;
        let drag=blue?4.9:2.46;
        const Y=u=>y0+kick*u-.5*gravity*u*u;
        const travel=u=>(1-exp(-drag*u))/drag;
        let span=(blue?.005:.006)*(.37+rng()),path=[];
        if(a<=0||Y(a)<0)continue;
        for(let j=0;j<=5;j++){
          let u=max(0,a-span*(1-j/5)),bend=travel(u);
          let x=X+direction*bend+(a-u)*speed(s.t)*.382;
          let y=Y(u),z=depth+side*bend;
          let ease=pow(sin(PI*j/5),.316);
          path.push([x,y,z,w*(.097+.91*ease),blue?-.51:h-.67*u,f*exp(-4.16*u)*(.06+.93*ease)*(.24+.184*j)]);
        }
        thread(path);

      }
      if(age<.111){
        for(let i=0;i<7;i++){
          let path=[];
          for(let j=0;j<=14;j++) {
            let a=j*TAU/14,r=.024+.116*rng()+age*.413;
            path.push([origin+.976*cos(a)*r,.004+.019*rng(),Z+.87*sin(a)*r,.632+1.073*rng(),.75,2.38*exp(-22*age)]);
          }
          thread(path);
        }
      }
      seed=r0;
    }
  }
}

const noiseGLSL=`
float hash21(vec2 p){
  vec3 p3=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
  p3+=dot(p3,p3.yzx+33.33);
  return fract((p3.x+p3.y)*p3.z);
}
float noise(vec2 p) {
  vec2 i=floor(p),u=fract(p);u=u*u*(3.-2.*u);
  return mix(mix(hash21(i),hash21(i+vec2(1,0)),u.x),mix(hash21(i+vec2(0,1)),hash21(i+vec2(1)),u.x),u.y);
}
float cloud(vec2 q){
  float f=0.,a=.519;
  for(int i=0;i<5;i++){f+=a*noise(q);q=mat2(1.65,1.22,-1.22,1.65)*q+vec2(36.74,12.54);a*=.494;}
  return f;
}
`;
const plane=new THREE.PlaneGeometry(2,2);
const flat=`varying vec2 st;void main(){st=uv;gl_Position=vec4(position.xy,1.,1.);}`;
let sky=new THREE.Mesh(plane,new THREE.ShaderMaterial({
  uniforms,depthTest:false,depthWrite:false,
  vertexShader:flat,
  fragmentShader:glslCommon+noiseGLSL+`
    varying vec2 st;
    void main(){
      vec2 uv=st+vec2(.0022*uD,0.);
      float a=sat(2.*(uv.y-.48));
      float fog=cloud(uv*vec2(4.2,9.4)+7.);
      float veil=cloud(uv*vec2(2.15,17.2)+30.*fog*.028);
      vec3 dusk=mix(vec3(.067,.158,.229),vec3(.0025,.006,.023),pow(a,.638));
      float glow=bell((uv.x-.594)*2.72)*bell((a-.215)*3.16);
      dusk+=vec3(.061,.114,.17)*glow;
      dusk*=.436+.57*fog+.327*veil;
      dusk+=.042*vec3(.26,.53,.761)*pow(veil,3.);
      vec2 field=uv*vec2(159.,88.);
      float h=hash21(floor(field));
      float stars=step(.919,h)*bell(length(fract(field)-vec2(.5))*18.);
      dusk+=stars*pow(h,37.)*vec3(.312,.405,.567)*(.59+.4*sin(uT*2.4+792.*h))*smoothstep(.18,.62,a);
      gl_FragColor=vec4(dusk,1.);
    }`
}));
sky.frustumCulled=false;sky.renderOrder=-1000;sky.layers.set(1);scene.add(sky);

// Corrugated mountain silhouettes at five genuine distances.
function ridge(index,depth,elevation,scale,low,high) {
  let data=[],indices=[],n=3100,span=4.91*(10.6+depth)/10.6;
  let amp=(10.6+depth)*.256;
  function height(k) {
    let frequency=1,acc=0,intensity=.664;
    for(let j=0;j<10;j++){
      let x=k*frequency,frac=fract(x);
      let value=mix(hash(floor(x)+2731*index+217*j),hash(floor(x)+1+2731*index+217*j),mix(frac,smooth(0,1,frac),.35));
      acc+=intensity*value;
      frequency*=2.087;intensity*=.526;
    }
    return acc;
  }
  for(let i=0;i<=n;i++){
    let x=-span*.721+(1.442*span+57)*i/n;
    let y=.951+amp*(elevation+scale*(height(x/span*3.63+7.08*index+12.16)-.57));
    data.push(x,-.03,-depth,x,y,-depth);
    if(i)quad(indices,indices.length,i*2-2,i*2-1,i*2,i*2+1);
  }
  let geo=new THREE.BufferGeometry();
  geo.setAttribute('position',new THREE.Float32BufferAttribute(data,3));geo.setIndex(indices);
  let mesh=new THREE.Mesh(geo,new THREE.ShaderMaterial({
    uniforms:{...uniforms,low:{value:new THREE.Vector3(...low)},high:{value:new THREE.Vector3(...high)}},
    side:THREE.DoubleSide,
    vertexShader:glslCommon+`
      varying vec3 P;varying float Y;
      void main(){
        P=position;
        gl_Position=projectionMatrix*viewMatrix*vec4(position-vec3(uD,0.,0.),1.);
        Y=gl_Position.y/gl_Position.w;
      }`,
    fragmentShader:glslCommon+noiseGLSL+`
      varying vec3 P;varying float Y;uniform vec3 low,high;
      void main(){
        float f=cloud(vec2(P.x*.16,1.63*P.y)+P.z*.2);
        float k=sat(Y*2.423+.226*f);
        float a=smoothstep(-.219,-.069,Y);
        float b=.831+.217*f+.156*bell((Y+.108)*13.718);
        float mist=bell((Y+.139)*18.1)*cloud(vec2(.167*P.x,3.517*P.y)-16.11);
        vec3 c=mix(low,high,k)*b;
        c=mix(vec3(.008,.023,.043),c,a);
        c+=vec3(.016,.039,.057)*mist;
        gl_FragColor=vec4(c,1.);
      }`
  }));mesh.frustumCulled=false;mesh.layers.set(1);scene.add(mesh);
}
ridge(260,253,.137,.225,[.061,.138,.178],[.028,.071,.114]);
ridge(194,151,.107,.152,[.043,.096,.127],[.013,.034,.067]);
ridge(137,88,.059,.108,[.035,.075,.092],[.007,.023,.04]);
ridge(92,47,.02,.069,[.016,.041,.062],[.005,.012,.026]);
ridge(34,23,-.012,.032,[.006,.017,.031],[.002,.008,.018]);

function target(w,h,d=false,msaa=0) {
  return new THREE.WebGLRenderTarget(Math.round(w),Math.round(h),{
    depthBuffer:d,samples:msaa,type:THREE.HalfFloatType,format:THREE.RGBAFormat,
    minFilter:THREE.LinearFilter,magFilter:THREE.LinearFilter,generateMipmaps:false
  });
}
const main=target(width,height,true,final?4:0);
const mirror=target(width*.69,height*.69*.4,true);
uniforms.uMirror={value:mirror.texture};
let ground=new THREE.Mesh(new THREE.PlaneGeometry(260,332,1,1),
 new THREE.ShaderMaterial({
   uniforms,
   vertexShader:`
     varying vec3 world;
     void main(){
       world=vec3(position.x,0.,position.y-161.);
       gl_Position=projectionMatrix*viewMatrix*vec4(world,1.);
     }`,
   fragmentShader:glslCommon+noiseGLSL+`
    varying vec3 world;
    uniform sampler2D uMirror;
    uniform vec4 uHits[8];
    vec3 refl(vec2 q) { return texture2D(uMirror,q).rgb*(1.-smoothstep(.937,1.,q.y));}
    void main(){
      vec2 uv=gl_FragCoord.xy/(vec2(1920.,1080.)*uPX);
      float depth=world.z;
      vec2 p=world.xz+vec2(uD,0.);
      vec2 v=p*vec2(1.07,4.84);
      float puddle=smoothstep(.24,.70,cloud(v*.87));
      float wave=noise(v*vec2(3.21,6.53)), rough=noise(v*vec2(8.44,16.31));
      float grit=hash21(floor(p*vec2(14.,267.)));
      float flatness=smoothstep(-20.,-1.,depth);
      float fleck=mix(.45,wave*.46+.29*rough+.25*grit,flatness);
      float thin=mix(.5,noise(v*vec2(.71,14.67)),flatness);
      float ripple=0.,contact=0.,ember=0.;
      for(int i=0;i<8;i++){
        vec4 H=uHits[i];
        float r=length(world.xz-H.xy);
        float k=bell((r-.114-H.z*1.21)*16.)*exp(-6.*H.z);
        ripple+=k*sin(169.*r-131.*H.z);
        contact+=exp(-r*9.1)*exp(-H.z*7.1);
        ember+=exp(-r*4.46)*exp(-H.z*15.5);
      }
      float wet=.315+.674*puddle;
      float oil=(.118+.659*(1.-puddle))*flatness;
      vec2 offset=vec2((fleck-.5)*.031,(fleck-.5)*.159+(thin-.5)*.106+(wave-.5)*.061)*oil;
      offset+=vec2(.005,.081)*ripple;
      vec2 q=vec2(uv.x,(.345-uv.y)*2.5)+offset;
      vec2 B=vec2((.54+1.16*oil)*.00191,(.41+oil)*.0102);
      vec3 horse=.33*refl(q)+.167*(refl(q+B)+refl(q-B)+refl(q+vec2(B.x,-B.y))+refl(q+vec2(-B.x,B.y)));
      horse*=smoothstep(.004,.149,q.y);
      vec3 water=mix(vec3(.008,.023,.043),vec3(.001,.004,.012),smoothstep(-9.,4.,depth));
      water*=mix(1.,.553+.497*thin+.071*wave+.42*fleck,flatness);
      float shore=bell((depth+15.)*.141);
      water+=vec3(.009,.029,.046)*shore*cloud(vec2(world.x*.54+uD*.062,world.z*.77));
      water+=vec3(.013,.032,.066)*flatness*pow(fleck,5.)*(1.+pow(rough,3.)*9.);
      water+=vec3(.058,.021,.008)*bell((world.x-.11)*.721)*bell(depth*.671)*(.226+.68*fleck);
      water+=horse*wet*(.416+.773*fleck+.079*ripple)*flatness;
      water+=glow(.64)*(.079*contact+.254*ember)*(.86+.46*ripple);
      gl_FragColor=vec4(water,1.);
    }`
 }));
ground.frustumCulled=false;ground.layers.set(1);scene.add(ground);
ground.material.side=THREE.DoubleSide;

// Multiscale optical diffusion, with a tight hot centre and a much fainter
// far field. Scene and reflection are composed in a linear half-float buffer.
const postScene=new THREE.Scene();
const screen=new THREE.Mesh(plane);screen.frustumCulled=false;postScene.add(screen);
const makePass=(fragmentShader,u)=>new THREE.ShaderMaterial({
  uniforms:u,vertexShader:flat,fragmentShader,depthTest:false,depthWrite:false
});
const levels=[];
for(let i=1;i<=5;i++)levels.push([target(width/2**i,height/2**i),target(width/2**i,height/2**i)]);
const diffusion=makePass(`
  varying vec2 st;uniform sampler2D src;uniform vec2 texel;
  uniform float first;
  void main(){
    vec2 dx=texel,dy=vec2(-texel.x,texel.y);
    vec3 color=.25*(texture2D(src,st+dx).rgb+texture2D(src,st-dx).rgb+texture2D(src,st+dy).rgb+texture2D(src,st-dy).rgb);
    color=mix(color,max(color-vec3(.111,.063,.071),vec3(0.)),first);
    gl_FragColor=vec4(color,1.);
  }`,{src:{value:null},texel:{value:new THREE.Vector2()},first:{value:0}});
const exposure=final?target(width,height):main;
let maps={...uniforms,film:{value:exposure.texture}};
const accumulate=makePass(`
  varying vec2 st;
  uniform sampler2D source;
  uniform float weight;
  void main(){
    gl_FragColor=vec4(texture2D(source,st).rgb*weight,1.);
  }
`,{source:{value:main.texture},weight:{value:1}});
accumulate.transparent=true;accumulate.blending=THREE.AdditiveBlending;
levels.forEach(([a,b],i)=>maps['beam'+i]={value:b.texture});
const grade=makePass(glslCommon+noiseGLSL+`
  varying vec2 st;
  uniform sampler2D film,beam0,beam1,beam2,beam3,beam4;
  vec3 tonemap(vec3 c){
    return c*(1.24*c+.631)/(c*(1.197*c+1.27)+.624);
  }
  void main(){
    vec2 uv=st;
    vec3 c=texture2D(film,uv).rgb;
    vec3 halo=.189*texture2D(beam0,uv).rgb+.139*texture2D(beam1,uv).rgb+
              .118*texture2D(beam2,uv).rgb+.098*texture2D(beam3,uv).rgb+.105*texture2D(beam4,uv).rgb;
    c+=halo*vec3(1.,.75,.68);
    c*=1.092-.947*dot(uv-.5,uv-.5);
    c=tonemap(c);
    c=pow(c,vec3(.472));
    c+=(hash21(gl_FragCoord.xy+floor(uT*24.))-.5)/209.;
    gl_FragColor=vec4(c,1.);
  }`,maps);
function blur(from,target,scale,first=false){
  const u=diffusion.uniforms;
  u.src.value=from.texture;u.texel.value.set(scale/from.width,scale/from.height);u.first.value=+first;
  screen.material=diffusion;
  renderer.setRenderTarget(target);renderer.render(postScene,camera);
}
function expose(s) {
  let {t,g,e}=s;
  const lens=4.89+.133*e+.051*cos(.93*t-.67);
  let cx=-.08-.044*e+.036*sin(t*1.17),cy=.975-.024*e+.013*cos(g+1.301)+.013*sin(.739*t);
  let a=2*atan2(lens*.5*height/width,10.6)/rad;
  camera.position.set(cx,cy,10.6);camera.fov=a;camera.updateProjectionMatrix();camera.layers.enable(1);
  reflectionCamera.position.set(cx,-cy,10.6);reflectionCamera.fov=a;
  reflectionCamera.setViewOffset(width,height,0,-.055*height,width,.4*height);
  uniforms.uD.value=s.D;uniforms.uT.value=t;uniforms.uE.value=e;uniforms.uSpan.value=lens;
  uniforms.uCenter.value.set(cx,cy);
  uniforms.uPX.value=mirror.width/1920;
  renderer.setClearColor(0,1);renderer.setRenderTarget(mirror);renderer.render(scene,reflectionCamera);
  uniforms.uPX.value=width/1920;
  renderer.setRenderTarget(main);renderer.render(scene,camera);
}
function finish() {
  let source=exposure;
  for(let [a,b] of levels) {
    blur(source,a,.577,source===exposure);
    blur(a,b,.922);
    source=b;
  }
  screen.material=grade;renderer.setRenderTarget(null);renderer.render(postScene,camera);
}
function shutter(t) {
  NOW=gait(t);cp=ci=wp=wi=0;seed=4618;
  let neck=body(NOW);
  for(let leg of legs)limb(NOW,leg);
  let head=face(NOW,neck.poll);
  locks(NOW,neck,head);
  flank(NOW,neck.poll);
  spray(NOW);
  cores.commit(cp,ci);fibers.commit(wp,wi);
  expose(NOW);
}
return function draw(t) {
  if(final){
    renderer.setRenderTarget(exposure);renderer.clear();
    // A short symmetric optical shutter softens the fastest crossings without
    // temporal history. Expose the centre last, for the instantaneous grade.
    for(const [offset,weight] of [[-2,.071],[2,.071],[-1,.204],[1,.204],[0,.45]]) {
      shutter(max(0,t+offset*.000602));
      renderer.autoClear=false;
      renderer.setRenderTarget(exposure);
      accumulate.uniforms.weight.value=weight;
      screen.material=accumulate;renderer.render(postScene,camera);
      renderer.autoClear=true;
    }
  } else shutter(t);
  finish();
}
}
