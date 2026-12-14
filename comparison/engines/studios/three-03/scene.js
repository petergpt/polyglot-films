// RAIN ON A BUTTERFLY  •  Three.js
// World axes XY span the unflexed wing. One unit is about 1/16 of the frame.
function setup(THREE, renderer, width, height, final) {
  const T=THREE, V=T.Vector3, PI=Math.PI;
  const vec=(x=0,y=0,z=0)=>new V(x,y,z);
  const {sin,cos,exp,sqrt,pow,abs,min,max}=Math;
  const clamp=(x,a=0,b=1)=>max(a,min(b,x));
  const smooth=(a,b,x)=>{let u=clamp((x-a)/(b-a));return u*u*(3-2*u)};
  let seed=261593;
  const random=()=>((seed=Math.imul(1664525,seed)+1013904223>>>0)/4294967296);
  const uniform=value=>({value});
  const wing=new T.Scene(), lens=new T.Scene(), stock=new T.Scene();
  const cam=new T.OrthographicCamera(-8,8,4.5,-4.5,.1,60), ortho=new T.OrthographicCamera(-1,1,1,-1,.01,4);
  ortho.position.z=1;
  const over=1.185, aspect=width/height;
  const target=(s,depth)=>new T.WebGLRenderTarget(Math.ceil(width*s),Math.ceil(height*s),{
    type:T.HalfFloatType,minFilter:T.LinearFilter,magFilter:T.LinearFilter,
    depthBuffer:depth,stencilBuffer:false,generateMipmaps:false
  });
  const plate=target(over*(final?1.55:1.3),true), wet=target(final?1.46:1,false);
  const view={
    time:uniform(0),eye:uniform(vec()),east:uniform(vec()),north:uniform(vec()),origin:uniform(vec()),
    viewSize:uniform(new T.Vector2()), over:uniform(over), resolution:uniform(new T.Vector2(width,height)),
  };
  const fields=`
    uniform float time, over;
    uniform vec2 viewSize, resolution;
    uniform vec3 eye, east, north, origin;
    float sat(float a){return clamp(a,0.,1.);}
    float sq(float a){return a*a;}
    float hash(vec2 p) {
      vec3 p3=fract(vec3(p.xyx)*vec3(0.1031,.1030,.0973));
      p3+=dot(p3,p3.yzx+33.33);return fract((p3.x+p3.y)*p3.z);
    }
    float noise(vec2 p){
      vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
      return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),
                 mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
    }
    // The height and the two partial derivatives of the travelling bend.
    vec3 wingAt(vec2 p) {
      vec2 A=vec2(.395,.276), B=vec2(-.267,.56), C=vec2(.099,.38);
      float a=dot(A,p)-2.71*time+.49*sin(time*2.68)+.9;
      float b=dot(B,p)+2.02*time+.43*sin(time*3.1+.36)-.3;
      float c=dot(C,p)-1.32*time+.6;
      return vec3(.59*sin(a)+.24*sin(b)+.29*cos(c),
         .59*A*cos(a)+.24*B*cos(b)-.29*C*sin(c));
    }
  `;
  // Scale lattice. Each shaft continues underneath the row above it, and
  // each vane curls away from the membrane between its root and its scallops.
  const scaleGrid=new T.InstancedBufferGeometry();
  const grid=new T.PlaneGeometry(1,1,48,16);
  scaleGrid.index=grid.index;
  for(let a of ['position','uv'])scaleGrid.setAttribute(a,grid.getAttribute(a));
  let roots=[],specks=[];
  for(let j=-29;j<=30;j++)for(let i=-25;i<=25;i++){
    const x=(i+(j&1)*.5+(random()-.5)*.17)*.545,
          y=(j+(random()-.5)*.24)*.61;
    if(abs(.955*x-.296*y)>12.7||abs(.296*x+.955*y)>11)continue;
    roots.push(x,y,random(),random());
    specks.push(random(),random(),random(),random());
  }
  scaleGrid.setAttribute('root',new T.InstancedBufferAttribute(new Float32Array(roots),4));
  scaleGrid.setAttribute('spec',new T.InstancedBufferAttribute(new Float32Array(specks),4));
  scaleGrid.instanceCount=roots.length/4;
  const deform=`
    vec2 mapWing(vec2 a) {
      float x=a.x+.38*sin(a.y*.54+.17*a.x)+.18*sin(a.x*.73-a.y*.29);
      float y=a.y+.31*sin(.63*a.x-.10*a.y)+.25*sin(.61*a.y+.25*a.x)+.014*a.x*a.x;
      return vec2(.955*x-.296*y,.296*x+.955*y);
    }
  `;
  const scaleMaterial=new T.ShaderMaterial({
    uniforms:view,side:T.DoubleSide,
    vertexShader:fields+deform+`
      attribute vec4 root,spec;
      varying vec4 F,G;
      varying vec3 world, normalW, tangentW;
      varying vec2 seedPos;
      void main(){
        float x=2.*uv.x-1., v=uv.y;
        float phi=root.z*6.283, bends=root.w-.5;
        float lobe=floor(3.+spec.w*3.);
        float curl= .5+.5*cos(6.283*(uv.x*lobe+.4*bends+x*x*.12));
        float scallop=(.021+.026*spec.z)*pow(curl,1.83)+(.01+.021*root.w)*pow(curl,8.);
        float nick=smoothstep(.91,1.,spec.x)*.11*exp(-95.*sq(x-.31));
        float cut=(.11+.045*bends)*pow(abs(x),5.)+scallop+nick+.011*hash(vec2(floor(uv.x*48.),spec.z))-bends*x*.049;
        float t=v-cut*v*v*v*v;
        float span=.049+.269*smoothstep(.01,.70,t)+.012*sin(t*6.+phi);
        span*=1.+.18*(spec.y-.5)-.108*smoothstep(.87,1.,t);
        float len=1.45+.275*(spec.z-.5);
        float wobble=.029*bends*sin(t*5.+x*4.+phi);
        vec2 local=root.xy+vec2(span*x+t*t*bends*.312+wobble,-len*t);
        vec2 p=mapWing(local);
        vec2 tx=normalize(mapWing(local+vec2(.05,0.))-p);
        vec2 ty=vec2(-tx.y,tx.x);
        vec3 surf=wingAt(p);
        float arch=.021+.012*spec.x;
        float bank=.019+.041*(spec.y-.5);
        float lift=.177+.097*(root.z-.5);
        // Small individual change in the free tips' attack angle during flexion.
        float flex=.016*sin(4.64*time+1.75*surf.x+phi)+.009*cos(3.22*time+root.x+.2*root.y);
        float h=lift*(t-.78)+bank*x+arch*(1.-x*x)+.01*sin(t*5.2+phi)+flex*t*t*t
               -.018*smoothstep(.91,1.,t)+.006*x*sin(t*6.+phi);
        float steep=.20*smoothstep(.89,.966,t);
        vec2 grad=surf.yz+tx*(bank-2.*x*arch+.006*sin(t*6.+phi))/max(.25,span)
                  -ty*(lift+.052*cos(t*5.2+phi)-steep+3.*flex*t*t)/len;
        normalW=normalize(vec3(-grad,1.));
        tangentW=normalize(vec3(tx,dot(grad,tx)));
        world=vec3(p,surf.x+h);
        seedPos=mapWing(root.xy+vec2(.0,-1.01));
        F=vec4(x,v,root.zw);
        G=spec;
        gl_Position=projectionMatrix*modelViewMatrix*vec4(world,1.);
      }`,
    fragmentShader:fields+`
      varying vec4 F,G;
      varying vec3 world, normalW, tangentW;
      varying vec2 seedPos;
      vec3 spectrum(float k) {
        vec3 c=mix(vec3(.010,.016,.089),vec3(.009,.097,.57),smoothstep(-.92,-.41,k));
        c=mix(c,vec3(.004,.36,.84),smoothstep(-.43,-.08,k));
        c=mix(c,vec3(.003,.47,.38),smoothstep(-.06,.27,k));
        c=mix(c,vec3(.024,.36,.129),smoothstep(.24,.48,k));
        c=mix(c,vec3(.19,.123,.032),smoothstep(.46,.70,k));
        c=mix(c,vec3(.97,.345,.057),smoothstep(.63,.84,k));
        c=mix(c,vec3(1.,.67,.21),smoothstep(.82,1.15,k));
        return c;
      }
      void main(){
        float x=F.x, v=F.y;
        vec3 N=normalize(normalW), T=normalize(tangentW), L=normalize(vec3(-.58,.69,.81));
        vec2 ref=mix(seedPos,world.xy,.29);
        float phase=dot(ref,vec2(.44,.88))+.94*sin(ref.x*.65-ref.y*.22)+.54*cos(ref.y*.67+.12*ref.x);
        float band=.48*sin(phase)+.23*cos(ref.x*.624-ref.y*.53+.4);
        float organ=.40*noise(ref*1.2+1.7*G.z)-.2;
        float tilt=dot(N,vec3(-1.09,.82,.0));
        float alloy=band+organ+1.03*tilt+.33*(F.z-.5)+.15*(v-.5);
        float vein=sin(.5*ref.y-.32*ref.x-.73*sin(.75*ref.y+.14*ref.x));
        float shadow=1.-.83*(1.-smoothstep(.022,.31,abs(vein+.035*(F.w-.5))));
        float luma=.58+.70*G.x+.26*(F.w-.5);
        vec2 canopy=world.xy+vec2(.71,-.83)*world.z+.12*vec2(sin(1.75*time),cos(1.15*time));
        float dapple=.67*noise(canopy*.22+1.6)+.33*noise(canopy*.63+3.1);
        float window=smoothstep(.22,.67,dapple);
        // Longitudinal nanoribs, dark air slits and the transverse cross-ribs.
        float ribs=floor(mix(14.,20.,G.w));
        float r=(x*.5+.5)*ribs+F.w+.25*sin(v*3.9+F.z*7.+x*2.1)+.16*x*v
          +.04*sin(16.*v+x*12.+G.w*6.);
        r+=.163*noise(vec2(r*1.21,v*3.7+G.x));
        float a=6.2831853*r;
        float dr=length(vec2(dFdx(r),dFdy(r)));
        float fine=1.-smoothstep(.26,.61,dr);
        float corr=sin(a);
        float cap=.5+.5*cos(a-.25);
        float tooth=pow(cap,4.)+.26*cap;
        float bridge=(.5+.5*sin(6.283*(v*52.+G.z+.26*sin(x*19.+F.z*3.)+.08*sin(a))));
        float silt=noise(vec2(r*1.8,v*47.+G.x*9.));
        float dust=hash(floor(vec2(r*3.7,v*76.+G.y*8.)));
        float meshShine=(1.-cap)*(bridge-.5)*(.43+.62*silt);
        float slat=mix(.80,max(.11,.439+.82*tooth+.18*corr+.136*silt+meshShine),fine);
        vec3 facet=normalize(N+T*(.25*corr+.046*(silt-.5)));
        float ndl=max(.0,dot(N,L));
        vec3 H=normalize(eye+L);
        float gleam=pow(sat(dot(N,H)),30.);
        float hair=pow(sat(dot(facet,H)),127.);
        float polish=pow(sat(dot(N,H)),125.);
        float wire=pow(sat(dot(facet,normalize(vec3(.23,.043,1.)))),216.);
        float flash=pow(sat(dot(N,normalize(eye+vec3(.31,-.34,.79)))),42.);
        vec3 c=spectrum(alloy+.03*(silt-.5)+.054*fine*corr);
        c*=luma*(.205+.49*ndl+.94*gleam+.48*flash+1.04*polish)*(.36+.73*window);
        c*=slat*(.93+.135*dust);
        c+=fine*tooth*hair*(.028+.64*dust*dust)*vec3(1.,.92,.70)*(.32+.68*window);
        c+=pow(silt,4.)*wire*(.09+.61*cap)*vec3(.48,.82,.88);
        c+=pow(dust,9.)*wire*vec3(.14,.19,.18);
        c+=.089*smoothstep(.72,.99,v)*polish*tooth*vec3(1.,.78,.39);
        c+=.017*flash*vec3(.34,.69,.76);
        // The weathered, translucent fingering on each tip.
        float rim=1.-smoothstep(.0,.015,1.-v);
        float edge=1.-smoothstep(.0,.025,1.-abs(x));
        float sunlit=clamp(1.+2.*dot(N,L)-1.1,.07,1.);
        c+=rim*sunlit*(.026+.155*tooth)*mix(vec3(.65,.77,.74),vec3(1.,.71,.33),smoothstep(.4,.8,alloy));
        c*=1.-.27*edge;
        c*=mix(.14,1.,smoothstep(.4,.81,v));
        c*=mix(.51,1.,smoothstep(.49,.69,v));
        c*=shadow;
        c+=vec3(.002,.004,.012);
        gl_FragColor=vec4(c,world.z);
      }`
  });
  const scales=new T.Mesh(scaleGrid,scaleMaterial);
  scales.frustumCulled=false;
  wing.add(scales);
  const membrane=new T.Mesh(new T.PlaneGeometry(32,27,72,60),new T.ShaderMaterial({
    uniforms:view,side:T.DoubleSide,vertexShader:fields+`
      varying float z;
      void main(){
        z=wingAt(position.xy).x-.21;
        gl_Position=projectionMatrix*modelViewMatrix*vec4(position.xy,z,1.);
      }`,fragmentShader:`varying float z;void main(){gl_FragColor=vec4(.003,.008,.017,z);}`
  }));
  wing.add(membrane);
  // The co-moving tangent frame has its X axis along the downhill path.
  // The centre of each stationary drop is found from a contact constraint,
  // evaluated on the flexed sheet at the requested instant.
  function sheet(x,y,t){
    let a=.395*x+.276*y-2.71*t+.49*sin(t*2.68)+.9,
        b=-.267*x+.56*y+2.02*t+.43*sin(t*3.1+.36)-.3,
        c=.099*x+.38*y-1.32*t+.6;
    let h=.59*sin(a)+.24*sin(b)+.29*cos(c),
        hx=.59*.395*cos(a)-.24*.267*cos(b)-.29*.099*sin(c),
        hy=.59*.276*cos(a)+.24*.56*cos(b)-.29*.38*sin(c);
    return [h,vec(-hx,-hy,1).normalize()];
  }
  const starts=[0,2,3.5], radii=[1.49,.937,1.057];
  function path(t){
    let x=-6.28+2.09*t+.17*sin(t*3.05-.38)+.085*sin(t*5.04+.3),
        y=2.39-.868*t+.115*sin(t*2.43-.06)+.078*cos(t*4.4);
    for(let i=1;i<3;i++){
      const u=t-starts[i],jump=.245*smooth(.02,.35,u)*(1-smooth(.36,1.14,u));
      x+=jump; y-=.45*jump;
    }
    return vec(x,y);
  }
  function makeDrop(p,t,r,hero){
    let [h,n]=sheet(p.x,p.y,t);
    let u=vec(.914,-.407,0);u.addScaledVector(n,-u.dot(n)).normalize();
    let v=n.clone().cross(u).normalize();
    let roll=.017*sin(9.*t+.7)+.012*sin(14.*t-.8),stretch=0,kick=0;
    for(let i=1;i<=2;i++){
      let a=t-starts[i]-.20;
      if(a>=0){
        stretch+=.209*exp(-2.63*a)*sin(17.5*a);
        kick+=.079*exp(-3.15*a)*sin(22*a);
      }
    }
    let sx=hero?1.058+roll+stretch:1.017,
        sy=hero?1.023-.47*stretch-kick:.998,
        sz=1./(sx*sy);
    let c=vec(p.x,p.y,h+.054+(.617+(hero?.010*sin(t*12.):0.))*r*sz/n.z);
    let m=new T.Matrix3().set(u.x,u.y,u.z,v.x,v.y,v.z,n.x,n.y,n.z);
    const e=m.elements;
    for(let k=0;k<9;k++)e[k]/=max(.001,r*[sx,sy,sz][k%3]);
    return {c,m,r};
  }
  const volume=(t)=>radii[0]**3+radii.slice(1).reduce((v,r,i)=>v+r**3*smooth(.107,.47,t-starts[i+1]),0);
  function heroAt(t){return makeDrop(path(t),t,Math.cbrt(volume(t)),true)}
  function radial(drop,dir){
    const d=dir.clone().applyMatrix3(drop.m);
    let a=0,b=drop.r*1.5;
    for(let i=0;i<18;i++){
      let t=(a+b)*.5,x=t*d.x,y=t*d.y,z=t*d.z;
      if((x*x+y*y)*(1+.089*z)**2+z*z>1)b=t;
      else a=t;
    }
    return (a+b)*.5;
  }
  const resting=[null];
  for(let i=1;i<=2;i++){
    let t=starts[i],a=heroAt(t),p=path(t),d=vec(.9,-.436,0).normalize();
    let lo=.35,hi=4;
    for(let j=0;j<30;j++){
      let z=(lo+hi)*.5,q=p.clone().addScaledVector(d,z),
          b=makeDrop(q,t,radii[i],false),w=b.c.clone().sub(a.c),l=w.length();
      w.normalize();
      if(l<radial(a,w)+radial(b,w.negate()))lo=z;
      else hi=z;
    }
    resting.push(p.clone().addScaledVector(d,(lo+hi)*.5));
  }
  const drop=[0,1,2].map(()=>new T.Vector4()),turn=[0,1,2].map(()=>new T.Matrix3());
  const wetU={
    ...view, plate:uniform(plate.texture), drop:uniform(drop), turn:uniform(turn),
    ripple:uniform(new T.Vector2()), joinK:uniform(new T.Vector2()), texel:uniform(new T.Vector2(1/plate.width,1/plate.height))
  };
  function water(t){
    function set(i,d){
      drop[i].set(d.c.x,d.c.y,d.c.z,d.r);
      turn[i].copy(d.m);
    }
    set(0,heroAt(t));
    wetU.ripple.value.set(0,0);
    for(let i=1;i<=2;i++){
      const s=t-starts[i],u=smooth(.035,.51,s);
      let r=radii[i]*(1.-smooth(.131,.53,s));
      let p=resting[i].clone().lerp(path(t),u);
      set(i,makeDrop(p,t,r,false));
      let k=.006+.67*smooth(0,.177,s)*(1.-smooth(.245,.50,s));
      if(s>0&&s<1.29){
        let amp=.032*smooth(.025,.26,s)*(1.-smooth(.77,1.29,s))*exp(-2.33*max(0,s-.26));
        wetU.ripple.value.set(amp,s);
      }
      wetU.joinK.value.setComponent(i-1,k);
    }
  }
  const fullVertex=`
    varying vec2 q;
    void main(){q=uv;gl_Position=vec4(position.xy,0.,1.);}
  `;
  // Analytic water volume. The flexed wing is already a depth-tested
  // geometry pass. Its fourth channel retains the hit height, so a refracted
  // ray can be intersected with individual overlapping scales as well.
  const waterFS=fields+`
    varying vec2 q;
    uniform sampler2D plate;
    uniform vec2 texel,joinK,ripple;
    uniform vec4 drop[3];
    uniform mat3 turn[3];
    const vec3 sun=vec3(-.4786,.5694,.6684);
    const vec3 sunCol=vec3(1.,.891,.681);
    vec2 project(vec3 p){
      vec3 d=p-origin;
      return vec2(dot(d,east),dot(d,north))/(viewSize*over)+.5;
    }
    vec3 baseAt(vec2 uv){
      vec2 v=(uv-.5)*viewSize;
      return origin+east*v.x+north*v.y;
    }
    float sph(vec3 p,int i){
      if(drop[i].w<.015)return 44.;
      vec3 d=p-drop[i].xyz;
      vec3 a=turn[i]*d;
      a.xy*=1.+.089*clamp(a.z,-1.,1.);
      float raw=length(a)-1.;
      // A capillary pulse crosses the newly formed surface from the neck and
      // reflects back at lower amplitude. Both harmonics decay to zero.
      if(i==0&&ripple.x>0.){
        float wave=sin(6.4*a.x+1.2*a.z+16.*ripple.y)+.44*sin(4.8*a.x-1.3*a.y-20.*ripple.y);
        raw+=ripple.x*wave;
      }
      return raw*drop[i].w;
    }
    float fuse(float a,float b,float h){
      float z=max(h-abs(a-b),0.);
      return min(a,b)-z*z*.25/h;
    }
    float sdf(vec3 p){
      float a=sph(p,0);
      if(drop[1].w>.015)a=fuse(a,sph(p,1),joinK.x);
      if(drop[2].w>.015)a=fuse(a,sph(p,2),joinK.y);
      return a;
    }
    vec3 waterNormal(vec3 p) {
      vec2 a=vec2(.0015,0.);
      return normalize(vec3(sdf(p+a.xyy)-sdf(p-a.xyy),sdf(p+a.yxy)-sdf(p-a.yxy),
                            sdf(p+a.yyx)-sdf(p-a.yyx)));
    }
    float hull(vec3 base,float floorD){
      float front=-22.;
      for(int i=0;i<3;i++){
        float r=drop[i].w;
        if(r>.015){
          vec3 v=drop[i].xyz-base;
          float d=dot(v,eye);
          vec3 h=v-d*eye;
          float discriminant=sq(r*1.49)-dot(h,h);
          if(discriminant>0.)front=max(front,d+sqrt(discriminant));
        }
      }
      if(front<floorD)return -22.;
      float d=front;
      for(int i=0;i<66;i++){
        float z=sdf(base+eye*d);
        if(z<.00115)return d;
        d-=z*.648;
        if(d<floorD)return -22.;
      }
      return -22.;
    }
    vec3 environment(vec3 r){
      // Dapples of sunlit canopy reflected in the upper hemisphere.
      vec2 dome=r.xy/(.83+.57*r.z);
      float n=.51*noise(dome*6.1+.7)+.31*noise(dome*12.4)+.18*noise(dome*29.7);
      float clearing=smoothstep(.39,.51,n+.18*r.z+.14*r.y-.19);
      vec3 leaf=mix(vec3(.007,.028,.037),vec3(.085,.20,.102),n*n);
      vec3 sky=mix(vec3(.82,1.12,1.34),vec3(.18,.54,.98),sat(r.z));
      sky+=vec3(1.28,1.02,.68)*pow(sat(dot(r,sun)),10.);
      vec3 c=mix(leaf,sky,clearing)*smoothstep(-.13,.37,r.z+.21*(n-.5));
      c+=vec3(.013,.022,.038)*(1.-smoothstep(-.52,.15,r.z));
      float nearSun=max(.0,dot(r,sun));
      c+=sunCol*(2.1*pow(nearSun,87.)+105.*pow(nearSun,2240.));
      // Narrow opening in the leaves. Its image changes as the slope changes.
      float bow=exp(-sq((r.z-.41-.14*r.x-.035*sin(10.*r.x))*8.7));
      float slip=smoothstep(.0,.48,r.y-.29*r.x)*(1.-smoothstep(.46,.73,r.x));
      c+=vec3(.84,.94,1.)*(9.2*bow+1.4*exp(-sq((r.z-.49)*4.8)))*
         slip*(.14+.86*smoothstep(.23,.61,n));
      float hotSpot=dot(r,normalize(vec3(-.81,.251,.515)));
      c+=sunCol*26.*pow(max(0.,hotSpot),718.);
      c+=vec3(.46,.79,1.)*4.*pow(sat(dot(r,normalize(vec3(.57,.70,.42)))),61.);
      
      c+=sunCol*(1.-smoothstep(.019,.112,abs(r.z+.012+.085*sin(5.*r.x))))*
              smoothstep(-.4,.0,r.y)*smoothstep(.1,.61,n)*1.21;
      return c;
    }
    vec3 wingLight(vec3 p,vec2 uv,vec4 raw){
      // Short-range directional occlusion from the higher overlapping tips.
      float ao=0.;
      for(int i=0;i<9;i++){
        float a=float(i)*2.39996+.14;
        float d=.012+.009*float(i);
        vec2 of=vec2(cos(a),sin(a))*d;
        float h=texture2D(plate,uv+of/(viewSize*over)).w-p.z;
        ao+=smoothstep(.008,.065,h-.12*d)*(1.-.51*float(i)/9.);
      }
      vec3 c=raw.rgb*exp(-ao*.227);
      float shade=0.,light=0.,contact=0.;
      for(int i=0;i<3;i++){
        if(drop[i].w>.015){
          vec3 w=(p-drop[i].xyz)/drop[i].w;
          if(dot(w,w)<10.){
            vec3 l=normalize(mix(sun,vec3(0.,0.,1.),.14));
            float t=-dot(l,w);
            float d=length(w+l*t);
            float mask=smoothstep(.04,.39,t);
            float sh=(1.-smoothstep(.84,1.38,d))*mask;
            shade=max(shade,sh);
            float rim=smoothstep(.41,.795,length(w.xy));
            float f=(1.-smoothstep(.91,1.29,length(w)))*rim;
            contact=max(contact,f);
            float caustic=exp(-sq((d-.53)*6.1))*.74+
                   exp(-sq(d*3.64))*3.15+exp(-sq((d-.94)*24.))*.28;
            light=max(light,caustic*mask);
          }
        }
      }
      c*=mix(vec3(1.),vec3(.21,.31,.43),shade)*(1.-.72*contact);
      c+=light*sunCol*(c*1.98+vec3(.048,.072,.073));
      return c;
    }
    vec3 strike(vec3 p,vec3 d){
      // Tangent-plane Newton steps, then the depth of the scale itself.
      float t=.1;
      for(int i=0;i<3;i++){
        vec3 pt=p+t*d;
        vec3 s=wingAt(pt.xy);
        t=clamp(t+(pt.z-s.x-.032)/max(.22,dot(s.yz,d.xy)-d.z),.0,5.);
      }
      for(int i=0;i<2;i++){
        vec3 pt=p+t*d;
        float z=texture2D(plate,project(pt)).w;
        t=clamp(t+(pt.z-z)/max(.51,-d.z),.0,5.);
      }
      return p+t*d;
    }
    vec3 underwater(vec3 p,vec3 n,float v){
      vec3 d=refract(-eye,n,1./1.333);
      vec3 wp=strike(p,d);
      float lo=.002,hi=length(wp-p), farAir=sdf(wp);
      float back=0.,tir=0.;
      if(farAir>.004){
        // At oblique incidence the far water/air boundary may be visible.
        for(int i=0;i<8;i++){
          float u=.5*(lo+hi);
          if(sdf(p+u*d)<.0)lo=u;else hi=u;
        }
        vec3 b=p+lo*d, bn=waterNormal(b);
        vec3 exitRay=refract(d,-bn,1.333);
        if(dot(exitRay,exitRay)<.01){
          exitRay=reflect(d,bn);tir=1.;
        }
        back=smoothstep(.004,.105,farAir);
        if(exitRay.z<-.09)wp=mix(wp,strike(b,exitRay),back);
        else tir=1.;
      }
      vec2 uv=project(wp);
      vec2 shift=vec2(dot(n,east),dot(n,north))*(.87+.94*back)/(viewSize*over)*.007;
      vec4 source=texture2D(plate,uv);
      source.r=texture2D(plate,uv-shift).r;
      source.b=texture2D(plate,uv+shift).b;
      vec3 c=wingLight(wp,uv,source);
      c*=mix(vec3(.73,.86,.96),vec3(1.,1.,1.),smoothstep(.08,.87,v));
      c*=mix(1.,.60,back)*(1.-tir*.68);
      float bend=smoothstep(.21,.68,v);
      c*=mix(.135,1.46,bend);
      // A soft internal echo of the light source near the far meniscus.
      vec3 tilt=wingAt(wp.xy);
      vec3 opposed=normalize(vec3(.57+tilt.y*.66,-.87+tilt.z*.49,.074));
      float down=smoothstep(.57,.98,dot(n,opposed));
      float caustic=exp(-sq((v-.419-.094*n.x-.11*tilt.y)*13.));
      c+=vec3(.009,.021,.031)*(1.-v);
      c+=down*caustic*vec3(.19,.34,.42);
      c+=down*pow(sat(dot(n,normalize(opposed+eye*.44))),135.)*.44*sunCol;
      return c;
    }
    vec3 glass(vec3 p){
      vec3 n=waterNormal(p);
      float v=sat(dot(eye,n));
      vec3 r=reflect(-eye,n);
      vec3 c=underwater(p,n,v);
      vec3 sky=environment(r);
      if(r.z<-.05){
        vec2 uv=project(p+r*(1.4/max(.48,-r.z)));
        vec3 wash=texture2D(plate,uv).rgb*.17;
        sky+=wash*smoothstep(.0,.5,-r.z);
      }
      float fresnel=.024+.976*pow(1.-v,3.12);
      c=mix(c,sky,fresnel);
      float glint=pow(sat(dot(n,normalize(eye+sun))),2500.);
      float occult=.79+.21*sin(.91*p.x-.72*p.y+2.*p.z);
      c+=sunCol*glint*6.51*occult;
      vec3 h=normalize(eye+normalize(vec3(-.64,.25,.389)));
      c+=vec3(.84,.92,1.)*.13*pow(sat(dot(n,h)),241.);
      // Thin, inverted image of the canopy on the inner lip.
      float line=exp(-sq((v-.218-.041*sin(5.*n.x+2.*n.y))*23.));
      c+=vec3(.22,.63,.87)*line*sat(.23-.76*n.y+.51*n.x);
      c+=vec3(.11,.29,.43)*exp(-sq((v-.121)*54.))*sat(.34+.74*n.y-.6*n.x);
      c+=vec3(.11,.064,.023)*exp(-sq((v-.245)*55.))*sat(.34-.75*n.y+.6*n.x);
      return c;
    }
    void main(){
      vec2 uv=(q-.5)/over+.5;
      vec4 raw=texture2D(plate,uv);
      vec3 base=baseAt(q);
      float floorD=(raw.w-base.z)/eye.z;
      vec3 w=base+floorD*eye;
      float z=hull(base,floorD);
      vec3 c;
      float blur=0.;
      if(z>floorD){
        vec3 hit=base+eye*z;
        c=glass(hit);
        blur=.08;
      }else{
        c=wingLight(w,uv,raw);
        vec3 focus=drop[0].xyz;focus.z=wingAt(focus.xy).x;
        vec3 df=w-focus;
        float dist=abs(.375*df.z+dot(df.xy,vec2(.134,.327)));
        blur=1.15*smoothstep(.22,2.12,dist)*min(1.,dist*.77)+.024;
      }
      gl_FragColor=vec4(c,blur);
    }`;
  const quad=new T.PlaneGeometry(2,2);
  function screen(scene,frag,uniforms){
    let m=new T.Mesh(quad,new T.ShaderMaterial({
      vertexShader:fullVertex,fragmentShader:frag,uniforms,
      depthTest:false,depthWrite:false,toneMapped:false
    }));
    m.frustumCulled=false;scene.add(m);
  }
  screen(lens,waterFS,wetU);
  const filmFS=fields+`
    varying vec2 q;
    uniform sampler2D wet;
    vec3 filmic(vec3 x){
      x=max(x,vec3(.0));
      return clamp((x*(2.51*x+.03))/(x*(2.43*x+.59)+.14),.0,1.);
    }
    void main(){
      vec4 key=texture2D(wet,q);
      float phi=6.283185*hash(floor(gl_FragCoord.xy));
      vec2 aspectFix=vec2(.5625,1.);
      vec3 c=key.rgb;
      if(key.w>.091){
        float rho=.0063*key.w;
        vec3 sum=c;float weight=1.;
        vec2 z=vec2(cos(phi),sin(phi));
        for(int i=0;i<${final?37:22};i++){
          float radius=sqrt((float(i)+.51)/${final?37:22}.);
          z=mat2(-.73737,-.67549,.67549,-.73737)*z;
          vec4 s=texture2D(wet,q+z*radius*rho*vec2(.5625,1.));
          float w=smoothstep(.0,.22,s.w);
          sum+=s.rgb*w;weight+=w;
        }
        c=sum/weight;
      }
      // Very small optical halo at the two reflected pinlights.
      vec3 bloom=vec3(.0);
      vec2 ray=vec2(cos(phi),sin(phi));
      for(int i=0;i<16;i++){
        float r=(float(i)+.5)/16.;
        ray=mat2(-.73737,-.67549,.67549,-.73737)*ray;
        vec3 source=texture2D(wet,q+aspectFix*ray*(.002+.018*r*r)).rgb;
        bloom+=max(source-1.06,vec3(.0));
      }
      c+=bloom*.0074;
      vec2 lensPos=q-.5;
      float vignette=1.-.72*dot(lensPos,lensPos);
      c*=vignette*vec3(1.08,1.02,.97);
      c=filmic(c*.91);
      c=mix(c,c*c*(3.-2.*c),.075);
      c=pow(c,vec3(.454545));
      c+=(hash(gl_FragCoord.xy+floor(time*24.+.01)*17.)-.5)*.012;
      gl_FragColor=vec4(c,1.);
    }`;
  screen(stock,filmFS,{...view,wet:uniform(wet.texture)});
  const xaxis=vec(1,0,0),yaxis=vec(0,1,0),zaxis=vec(0,0,1);
  return t=>{
    view.time.value=t;
    let size=16.24-.92*sin(PI*t/6.)+.09*cos(t*1.9);
    let aim=vec(-.86+.284*t+.06*sin(t*1.74),.365-.151*t+.08*cos(t*2.16),0.);
    let look=vec(.067*sin(.96*t-.57),-.345+.06*sin(1.39*t+.12),1).normalize();
    cam.left=-size*.5*over;cam.right=-cam.left;
    cam.top=-cam.left/aspect;cam.bottom=-cam.top;
    cam.position.copy(aim).addScaledVector(look,24);
    let roll=.041*sin(.86*t+.3);
    cam.up.set(sin(roll),cos(roll),0);
    cam.lookAt(aim);
    cam.updateProjectionMatrix();
    cam.updateMatrixWorld(true);
    view.origin.value.copy(aim);
    view.eye.value.copy(zaxis).applyQuaternion(cam.quaternion);
    view.east.value.copy(xaxis).applyQuaternion(cam.quaternion);
    view.north.value.copy(yaxis).applyQuaternion(cam.quaternion);
    view.viewSize.value.set(size,size/aspect);
    water(t);
    renderer.setRenderTarget(plate);renderer.render(wing,cam);
    renderer.setRenderTarget(wet);renderer.render(lens,ortho);
    renderer.setRenderTarget(null);renderer.render(stock,ortho);
  };
}
