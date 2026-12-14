// PELICAN EXPRESS • Morning crossing
// All lengths are in the coordinate system of the front wheel (radius .467).
function setup(THREE, renderer, width, height, final) {
  'use strict';
  const T=THREE, {sin,cos,sqrt,abs,pow,max,min,exp,PI,atan2,acos}=Math, tau=2*PI;
  const sat=x=>max(0,min(1,x)), mix=(x,y,t)=>x+(y-x)*t, s=x=>(x=sat(x),x*x*(3-2*x)), ease=(a,b,x)=>s((x-a)/(b-a)), bell=(x,c,w)=>exp(-((x-c)*(x-c))/(w*w));
  let seed=41799;
  const rand=()=>((seed=Math.imul(seed,1664525)+1013904223|0)>>>0)/4294967296;
  const v=(x,y,z)=>new T.Vector3(x,y,z), P=p=>p.x===undefined?v(...p):p, L=(a,b,x)=>P(a).clone().lerp(P(b),x), D=(a,b)=>P(a).clone().sub(P(b));
  const red=0xd72b1c, cream=0xffe9bd, gold=0xeeb45a, silver=0xdde5e3, dark=0x273139, black=0x161e27;
  const rgb=x=>typeof x==='number'?[((x>>16)&255)/255,((x>>8)&255)/255,(x&255)/255]:x, tint=(c,d)=>rgb(c).map(z=>z*d), blend=(c,d,x)=>rgb(c).map((z,i)=>mix(z,rgb(d)[i],x));
  const scene=new T.Scene, stage=new T.Group, coast=new T.Group;
  scene.add(stage,coast);
  const group=(parent=stage,x=0,y=0,z=0)=>{let o=new T.Group;parent.add(o);o.position.set(x,y,z);return o};
  const cam=new T.PerspectiveCamera(24,16/9,.3,230), sunCam=new T.OrthographicCamera(-3.2,3.2,3.2,-3.2,.2,18);
  const shadowSize=final?2048:1024, shadowRT=new T.WebGLRenderTarget(shadowSize,shadowSize,{depthTexture:new T.DepthTexture(shadowSize,shadowSize,T.UnsignedIntType)}), depth=new T.MeshDepthMaterial({side:T.DoubleSide});
  const rnd=new Uint8Array(256*256*4);for(let i=0;i<rnd.length;i++)rnd[i]=rand()*256;
  let noise=new T.DataTexture(rnd,256,256,T.RGBAFormat);noise.wrapS=noise.wrapT=T.RepeatWrapping;noise.magFilter=T.LinearFilter;noise.minFilter=T.LinearMipmapLinearFilter;noise.generateMipmaps=true;noise.needsUpdate=true;
  const U={};
  function uniform(k,value){U[k]={value}}
  uniform('uShutter',1.); uniform('uTime',0); uniform('uDistance',0);uniform('uNoise',noise);uniform('uSun',v(-.273,.116,-1).normalize());uniform('uShadow',shadowRT.depthTexture);uniform('uLight',new T.Matrix4);uniform('uResolution',new T.Vector2(width,height));
  const common=`
  uniform float uTime,uDistance,uShutter;
  uniform vec3 uSun;
  uniform vec2 uResolution;
  uniform sampler2D uNoise, uShadow;
  uniform mat4 uLight;
  float n(vec2 p){return texture2D(uNoise,(p+.5)/256.).x;}
  float fbm(vec2 p){
    mat2 M=mat2(1.7,1.1,-1.1,1.7);
    float r=n(p)*.53;
    p=M*p; r+=n(p)*.27;
    p=M*p; r+=n(p)*.13;
    p=M*p; return r+n(p)*.07;
  }
  float shadow(vec3 p,vec3 N){
    vec3 q=(uLight*vec4(p+N*.004,1.)).xyz*.5+.5;
    if(max(abs(q.x-.5),abs(q.y-.5))>.49||q.z>1.||q.z<0.)return 1.;
    float sh=0.;
    for(int i=0;i<12;i++){
      float a=float(i)*2.4;
      vec2 uv=q.xy+vec2(cos(a),sin(a))*(.00052*sqrt(.5+float(i)));
      sh+=step(q.z-.00015,texture2D(uShadow,uv).x);
    }
    return sh/12.;
  }
  vec3 air(vec3 c,vec3 p){
    float r=length(cameraPosition-p);
    float h=pow(max(0.,dot(normalize(p-cameraPosition),uSun)),14.);
    return mix(c,mix(vec3(.86,.795,.71),vec3(1.,.9,.68),h),1.-exp(-.0105*max(0.,r-11.)));
  }
  `;
  function shader(vertexShader,fragmentShader,opts={}){return new T.ShaderMaterial({uniforms:U,vertexShader:common+vertexShader,fragmentShader:common+fragmentShader,side:T.DoubleSide,...opts})}
  // Surface classes: paint 1, metal 2, plumage 3, cornea 4, bill 5,
  // satin 6, layered flight feather 7, distant scenery 8, glass 9, lit 10.
  const vs=`
    attribute vec3 pigment;
    attribute float kind;
    varying vec3 C,N,W;
    varying vec2 st;varying float K;
    void main(){C=pigment; K=kind; st=uv;
      W=(modelMatrix*vec4(position,1.)).xyz;
      N=mat3(modelMatrix)*normal;
      gl_Position=projectionMatrix*viewMatrix*vec4(W,1.);}
    `;
  const mat=shader(vs,`
  varying vec3 N,C,W;varying vec2 st;varying float K;
  void main(){
    vec3 V=normalize(cameraPosition-W),F=normalize(N);
    if(dot(F,V)<0.)F=-F;
    vec3 col=C;
    float f=abs(dot(V,F)),rim=1.-f;
    vec3 L=normalize(vec3(-.46,.62,-.77));
    vec3 key=normalize(vec3(.62,.57,.52));
    float lit=dot(F,L), fill=dot(F,key), day=max(0.,lit), occ=1.;
    if(K<7.5&&lit>-.35)occ=shadow(W,F);
    float up=F.y*.5+.5;
    vec3 amb=mix(vec3(.623,.491,.502),vec3(.75,.84,.917),up);
    amb+=vec3(.16,.125,.076)*max(0.,fill);
    amb+=vec3(.471,.321,.122)*day*occ;
    float sheen=0.;
    vec3 H=normalize(V+L), H2=normalize(V+key);
    float hn=max(0.,dot(F,H)), hn2=max(0.,dot(F,H2));
    vec3 R=reflect(-V,F);
    vec3 env=mix(vec3(.30,.20,.128),vec3(.17,.13,.114),smoothstep(-.5,-.1,R.y));
    env=mix(env,vec3(.43,.70,.84),smoothstep(-.06,.06,R.y));
    env=mix(env,vec3(.985,.845,.64),exp(-abs(R.y-.09)*7.));
    env+=vec3(2.,1.4,.79)*pow(max(0.,dot(R,uSun)),90.);
    float glaze=pow(rim,4.);
    float beauty=pow(max(0.,dot(F,normalize(vec3(.45,.86,.26)))),26.);
    float glint=pow(hn,130.)*occ;
    vec3 spec=vec3(0.);
    if(K>.5&&K<2.5){
      if(K<1.5){
        spec=vec3(1.,.91,.72)*(1.2*glint+.4*pow(hn2,88.)+.27*beauty)+env*(.035+.64*glaze);
        amb+=vec3(.114,.024,.012);
      }else{
        amb=.14+env*1.01;
        spec=vec3(1.,.8,.52)*(glint*1.32+beauty*.32)+vec3(.7)*pow(hn2,100.)+glaze*.22;
      }
    }else if((K>2.5&&K<3.5)||(K>6.5&&K<7.5)){
      amb=mix(amb,vec3(.935,.91,.825),.18);
      amb+=vec3(.035,.034,.014);
      if(K>6.5){
        float a=abs(st.y*2.-1.);
        float p=.5*(1.-cos(st.x*3.141593))-.16*a+.062*a*a;
        float grain=n(vec2(p*178.,a*1.6));
        float edge=smoothstep(.75,1.,a);
        amb*=1.-.061*edge+.068*(grain-.5)+.012*sin(p*323.);
        float mid=1.-smoothstep(.005,.042,a);
        spec+=vec3(.167,.14,.113)*mid*(1.-smoothstep(.58,1.,st.x))+.045*pow(hn2,9.);
      }else amb+=.023*(n(vec2(W.x+W.z,W.y)*360.)-.5);
      spec+=vec3(1.,.67,.31)*(.43*pow(rim,2.)*smoothstep(-.25,.52,lit)*occ+.09*pow(hn,15.));
    }else if(K>3.5&&K<4.5){
      vec2 pt=sin(st.x*1.5708)*vec2(cos(st.y*6.2831853),sin(st.y*6.2831853));
      vec2 q=pt-C.xy;
      float radius=length(q*vec2(1.,.972)),phi=atan(q.y,q.x);
      vec3 iris=mix(vec3(.275,.871,.767),vec3(.041,.247,.271),.53+q.y*.73);
      iris*=.942+.116*n(vec2(phi*47.,radius*9.));
      iris=mix(iris,vec3(.033,.144,.172),smoothstep(.607,.67,radius));
      col=mix(iris,vec3(.993,.946,.836),smoothstep(.697,.736,radius));
      float r=length(q-vec2(.045,.022));
      col=mix(vec3(.025,.067,.113),col,smoothstep(.46+.039*C.z,.491+.039*C.z,r));
      col+=1.21*(1.-smoothstep(.115,.151,length(q-vec2(.215,.29))));
      col+=.874*(1.-smoothstep(.032,.056,length(q+vec2(.198,-.089))));
      amb=vec3(.958)+day*.17;
      spec=.069*env+glaze*.27*env+vec3(1.)*pow(hn2,340.);
    }else if(K>4.5&&K<5.5){
      float wax=.12*pow(hn2,13.)+.25*pow(hn,20.)*occ;
      spec=vec3(1.,.74,.52)*(wax+.14*glaze);
      amb+=vec3(.25,.15,.065)+.04*(n(vec2(st.x*145.,st.y*18.))-.5);
    }else if(K>8.5&&K<9.5){
      amb=.56+env*.48;spec=.44*env+.13*glaze+vec3(.95,.86,.41)*pow(hn,9.);
    }else if(K>9.5){
      amb=vec3(1.);
    }else{
      amb+=max(0.,fill)*.09;spec=.08*pow(hn2,16.)+.1*pow(hn,12.)*vec3(1.,.78,.44);
    }
    vec3 res=col*amb+spec;
    if(K>7.5&&K<8.5){
      vec2 g=vec2(W.x+uDistance+.426*W.z,W.y+.218*W.z);
      float rock=fbm(g*vec2(1.04,1.13)+n(g*.415));
      res*=.741+.526*rock;
      res=mix(res,vec3(.285,.399,.451),.31*smoothstep(61.,101.,length(cameraPosition-W)));
    }
    float h=pow(max(0.,dot(-V,uSun)),35.);
    res+=vec3(1.,.66,.28)*(.032*h+.137*pow(rim,3.)*h*max(0.,lit+.32));
    gl_FragColor=vec4(air(res,W),1.);
  }`);
  // Ring and patch modeller. Parametric surfaces use welded seams, including
  // the tube frames, so the specular highlight follows a bend continuously.
  function cat(a,t){
    const i=min(a.length-2,Math.floor(sat(t)*(a.length-1))), f=sat(t)*(a.length-1)-i;
    const p0=a[max(0,i-1)],p1=a[i],p2=a[i+1],p3=a[min(i+2,a.length-1)];
    return p1.map((x,k)=>x+.5*f*((p2[k]-p0[k])+f*((2*p0[k]-5*x+4*p2[k]-p3[k])+f*(3*(x-p2[k])+p3[k]-p0[k]))));
  }
  function spline(a,t){return v(...cat(a,t))}
  class Plot {
    constructor(){this.p=[];this.c=[];this.k=[];this.u=[];this.i=[]}
    grid(m,n,fn,c,k=0,loop=false,cycle=false) {
      let offset=this.k.length, row=n+!loop;
      const variable=typeof c==='function', C=variable?null:rgb(c);
      for(let i=0;i<m+!cycle;i++)for(let j=0;j<row;j++){
        const a=i/m,b=j/n,p=fn(a,b);
        if(p.x!==undefined)this.p.push(p.x,p.y,p.z);else this.p.push(p[0],p[1],p[2]);
        const q=C||rgb(c(a,b,p));
        this.c.push(q[0],q[1],q[2]); this.u.push(a,b);this.k.push(k);
      }
      for(let i=0;i<m;i++)for(let j=0;j<n;j++){
        const a=offset+i*row+j,b=offset+i*row+(j+1)%row,d=offset+((i+1)%(m+!cycle))*row+j,e=d-j+(j+1)%row;
        this.i.push(a,d,b,b,d,e);
      }
      return this;
    }
    egg(p,r,c,k=0,m=15,n=24,rot=0){
      p=P(p);const [a,b,d]=r,cr=cos(rot),sr=sin(rot);
      return this.grid(m,n,(x,y)=>{let ca=sin(x*PI),A=ca*a*cos(y*tau),B=-b*cos(x*PI);
        return [p.x+cr*A-sr*B,p.y+sr*A+cr*B,p.z+d*ca*sin(y*tau)]},c,k,true)
    }
    loft(a,c,k=0,m=32,n=28,axis=0){
      let t=-1,r;
      return this.grid(m,n,(x,y)=>{
        if(t!==x){t=x;r=cat(a,x)}
        const [A,B,C,Y,Z]=r, e=max(.00001,Y)*cos(y*tau), f=max(.00001,Z)*sin(y*tau);
        return axis===0?[A,B+e,C+f]:axis===1?[A+e,B,C+f]:[A+e,B+f,C]
      },c,k,true);
    }
    tube(a,r,c,k=0,m=16,n=14){
      if(a[0].x!==undefined)a=a.map(p=>p.toArray());
      let prev=-1,p,A,B,R,ref;
      return this.grid(m,n,(x,y)=>{
        if(prev!==x){
          p=spline(a,x);const T=D(spline(a,x+.0001),spline(a,x-.0001)).normalize();
          if(!ref)ref=abs(T.z)<.94?v(0,0,1):v(1,0,0);
          A=v().crossVectors(T,ref).normalize();B=v().crossVectors(A,T).normalize();ref=B;
          prev=x;R=typeof r==='function'?max(.0001,r(x)):r
        }
        return p.clone().addScaledVector(A,R*cos(y*tau)).addScaledVector(B,R*sin(y*tau));
      },c,k,true)
    }
    rod(a,b,r,c,k=0,n=12){return this.tube([P(a),P(b)],r,c,k,1,n)}
    tor(x,y,z,r,a,b,c,k=0,m=80,n=12){
      return this.grid(m,n,(u,w)=>{const d=r+a*cos(tau*w);return [x+d*cos(tau*u),y+d*sin(tau*u),z+b*sin(tau*w)]},c,k,true,true)
    }
    disk(x,y,z,r,l,c,k=0,n=28){
      let a=l*.5,d=min(.0018,a*.6,r*.25);
      return this.grid(5,n,(u,w)=>{const j=Math.round(u*5),R=[.00001,r-d,r,r,r-d,.00001][j];return [x+R*cos(tau*w),y+R*sin(tau*w),z+[-a,-a,-a+d,a-d,a,a][j]]},c,k,true)
    }
    commit(parent,material=mat){
      let mesh;
      if(parent.isMesh)mesh=parent;else{mesh=new T.Mesh(new T.BufferGeometry,material);mesh.frustumCulled=false;parent.add(mesh)}
      const g=mesh.geometry;
      for(const [id,arr,size] of [['position',this.p,3],['uv',this.u,2],['kind',this.k,1],['pigment',this.c,3]]){
        let a=g.attributes[id];
        if(!a||a.array.length!==arr.length)g.setAttribute(id,new T.Float32BufferAttribute(arr,size));
        else if(id==='position'||id==='pigment'){a.array.set(arr);a.needsUpdate=true}
      }
      if(!g.index||g.index.count!==this.i.length)g.setIndex(this.i);
      g.computeVertexNormals();return mesh;
    }
  }

  // 1950s porteur. The chain describes the two common tangents and both
  // pitch circles. One full pedal rotation advances each link by 40 teeth.
  const R=.468, xr=-.88, xf=.92, bb=-.091, by=.438, crank=.242, frontR=.183, gear=40/18, rearR=frontR/gear;
  const bike=group(),frame=group(bike),fork=group(bike,xf,R),wheels=[];
  const hubMetal=0xb6c9d3, tire=0x21212a, leather=0x833c22, cRed=0xf03c24;
  // A brief, directional exposure on each spoke leaves its sharp centre
  // and catches the changing brass reflections just behind it.
  const sweepMeshes=[];
  const sweepMat=shader(`
    varying vec2 st;varying float spark;
    void main(){
      st=uv;
      float a=(uv.y-.5)*.089*uShutter;
      vec3 p=position;
      p.xy=mat2(cos(a),sin(a),-sin(a),cos(a))*p.xy;
      vec4 q=modelMatrix*vec4(p,1.);
      vec3 r=mat3(modelMatrix)*normalize(vec3(-p.y,p.x,0.));
      spark=pow(abs(dot(normalize(cameraPosition-q.xyz)+uSun,r)*.54),2.);
      gl_Position=projectionMatrix*viewMatrix*q;
    }`,`
    varying vec2 st;varying float spark;
    void main(){
      float e=1.-abs(st.y-.5)*2.;
      gl_FragColor=vec4(mix(vec3(.51,.602,.681),vec3(1.,.889,.622),.27+spark),e*(.249-.117*st.x));
    }`,{transparent:true,depthWrite:false});
  for(const front of [false,true]){
    const w=group(front?fork:frame,front?0:xr,front?0:R);
    wheels.push(w);let streaks=new Plot;
    let b=new Plot;
    b.tor(0,0,0,.424,.044,.049,tire,0,144,26)
     .tor(0,0,0,.385,.015,.026,silver,2,144)
     .tor(0,0,0,.373,.005,.021,hubMetal,2,144,8)
     .disk(0,0,0,.030,.148,silver,2);
    for(let d of [-1,1]){
      b.tor(0,0,d*.034,.419,.021,.016,0xecc187,6,144,16)
       .tor(0,0,d*.049,.420,.009,.0015,0xffebbf,6,144,8)
       .tor(0,0,d*.027,.388,.004,.002,gold,2,144,6)
       .tor(0,0,d*.037,.447,.002,.0016,black,0,144,6)
       .disk(0,0,d*.061,.044,.009,hubMetal,2,36)
       .disk(0,0,d*.047,.033,.008,0xb66b32,2);
      for(let i=0;i<15;i++){
        const a=(i+(d+1)*.25)*tau/15,b1=a+(i%2?-1:1)*.81,x=cos(a),y=sin(a);
        b.rod([.038*cos(b1),.038*sin(b1),d*.064],[.376*x,.376*y,.008*d],.00184,0xbaC7c6,2,7)
         .rod([.354*x,.354*y,.009*d],[.374*x,.374*y,.009*d],.00365,gold,2,7);
        streaks.grid(5,4,(u,w)=>[mix(.038*cos(b1),.376*x,u),mix(.038*sin(b1),.376*y,u),d*(.064-.056*u)],cream,0);
      }
    }
    for(let d of [-1,1]){
      // An asymmetric pair of brass balancing weights and coloured valve caps.
      b.rod([0,.334,d*.012],[.017,.365,d*.014],.0074,red,1,10);
      for(let [a,h] of [[0,.098],[.122,.039],[3.046,.041]]){
        b.grid(12,3,(u,w)=>{let q=-a-u*h,r=.417+(w-.5)*.013;return [r*cos(q),r*sin(q),.0516*d]},0xb57631,2)
      }
    }
    for(let i=0;i<92;i++){
      const a=tau*i/92;
      b.grid(2,4,(u,w)=>{let t=a+u*.026+abs(w-.5)*.042,f=(w-.5)*1.46,r=.424+.0446*cos(f);return [r*cos(t),r*sin(t),.0495*sin(f)]},0x323039,0);
    }
    b.rod([0,.336,0],[0,.377,0],.0056,gold,2).rod([0,.33,0],[0,.346,0],.0068,black);
    b.commit(w);sweepMeshes.push(streaks.commit(w,sweepMat));
    const x=front?xf:xr, f=new Plot;
    for(let d of [-1,1]){
      f.disk(x,R,d*.100,.03,.034,red,1).disk(x,R,d*.120,.0235,.013,silver,2,6)
       .disk(x,R,d*.128,.012,.009,gold,2);
      const stay=front?2.93:.22+PI;
      f.rod([x,R,.096*d],[x+.493*cos(stay),R+.493*sin(stay),.052*d],.0056,silver,2);
      f.egg([x+.493*cos(stay),R+.493*sin(stay),.052*d],[.010,.010,.009],gold,2,8,9);
      if(!front)f.rod([x,R,.096*d],[x-.356,R+.335,.048*d],.0057,silver,2)
    }
    const A=front?.915:-.51,B=front?3.48:3.31;
    function arch(a,f){
      const r=.497+.016*cos(1.58*f);
      return [x+r*cos(a),R+r*sin(a),.060*sin(1.49*f)]
    }
    f.grid(80,16,(u,w)=>arch(mix(A,B,u),2*w-1),red,1);
    for(let d of [-1,1]){
      f.tube(Array.from({length:17},(_,i)=>arch(mix(A,B,i/16),d)),.004,silver,2,80,8)
       .tube(Array.from({length:17},(_,i)=>arch(mix(A,B,i/16),.44*d)),.0027,gold,2,80,6)
    }
    if(!front){
      f.egg([xr-.514,.548,0],[.020,.044,.046],silver,2).egg([xr-.533,.544,0],[.015,.031,.034],0xff3b15,9);
    }
    f.commit(frame);
  }
  {
    const b=new Plot;
    const top=[-.265,1.09,0],bottom=[bb,by,0],headTop=[.58,1.164,0],headLo=[.662,.931,0];
    function frameTube(a,z,r){
      b.rod(a,z,r,red,1,24);
      for(let d of [0,1]){
        const x=d?z:a,y=d?a:z;
        b.rod(x,L(x,y,.12),r+.003,red,1,20);
        for(let j of [.112,.136])b.rod(L(x,y,j),L(x,y,j+.005),r+(j<.12?.0035:.00065),gold,2,20);
      }
    }
    frameTube(top,headTop,.026);
    frameTube(bottom,headLo,.034);
    frameTube(bottom,top,.032);
    b.rod(headTop,headLo,.041,cRed,1,24);
    for(let d of [-1,1]){
      b.tube([[-.259,1.078,.011*d],[-.54,.79,.074*d],[-.88,R,.097*d]],x=>.021-.007*x,red,1,24,14)
       .tube([[xr,R,.097*d],[-.51,.448,.098*d],[bb,by,.061*d]],x=>.015+.006*x,red,1,24,16)
       .tube([[.653,.965,.018*d],[.692,.883,.076*d],[.818,.565,.086*d],[.92,R,.095*d]],x=>.029-.013*x,red,1,24,16)
       .tube([[.663,.951,.019*d],[.693,.89,.075*d],[.725,.79,.085*d]],x=>.031-.006*x,silver,2,16,16)
       .tube([[.666,.940,.021*d],[.684,.901,.068*d],[.701,.86,.081*d]],.032,gold,2,14,16);
      // Hand-laid enamel darts along the down tube.
      b.grid(16,4,(t,u)=>{let p=L(headLo,bottom,.145+.35*t);let a=(u-.5)*(.58*pow(1.-t,.75));return [p.x+.019*sin(a),p.y-.029*sin(a),d*.0347*cos(a)]},cream,6);
      b.tube([[-.292,1.17,.052*d],[-.426,1.172,.068*d],[-.467,1.23,.07*d],[-.297,1.221,.081*d],[-.126,1.216,.032*d]],.0075,silver,2);
      b.tube(Array.from({length:53},(_,i)=>[-.428+.032*cos(i*tau/13),1.155+i*.0019,d*.069+.032*sin(i*tau/13)]),.0057,0xd4ab74,2,64,8)
    }
    b.disk(bb,by,0,.056,.153,silver,2);
    b.rod([-.243,.994,0],[-.31,1.204,0],.0218,silver,2,22)
      .rod([-.26,1.078,0],[-.268,1.111,0],.039,gold,2,20)
      .loft([[-.55,1.272,0,.003,.004],[-.516,1.268,0,.047,.128],[-.426,1.267,0,.065,.167],[-.302,1.263,0,.047,.149],[-.13,1.268,0,.037,.073],[-.059,1.276,0,.031,.051],[-.033,1.273,0,.002,.003]],(u,b)=>blend(leather,0x452121,.35-.32*cos(b*tau)),6);
    for(let d of [-1,1])for(let i=0;i<4;i++)b.egg([-.48+i*.04,1.264,d*(.164-abs(1.4-i)*.009)],[.008,.008,.006],gold,2,6,9);
    b.rod([.564,1.207,0],[.531,1.330,0],.025,silver,2,20);
    for(let j of [-.08,-.015,.925,1.])b.rod(L(headTop,headLo,j),L(headTop,headLo,j+.056),.047,j<0?gold:silver,2,24);
    b.tube([[.529,1.311,0],[.532,1.340,0],[.635,1.36,0]],.028,silver,2);
    b.disk(.638,1.36,0,.039,.063,silver,2);
    for(let d of [-1,1]){
      b.tube([[.636,1.36,0],[.644,1.364,d*.207],[.612,1.387,d*.302],[.523,1.408,d*.341],[.298,1.401,d*.363]],.0175,silver,2,36,18);
      b.rod([.48,1.407,d*.346],[.296,1.4,d*.365],.029,leather,6,24);
      for(let j=0;j<13;j++)b.rod([.476-.014*j,1.407-.00058*j,d*(.346+.0015*j)],[.474-.014*j,1.407-.00058*j,d*(.346+.0015*j)],.0306,j%12?0x59271b:gold,j%12?6:2,20);
      b.egg([.296,1.4,d*.365],[.014,.029,.03],gold,2,10,16);
      b.tube([[.453,1.392,d*.342],[.493,1.364,d*.342],[.358,1.353,d*.366]],.0075,silver,2);
    }
    b.rod([.58,1.38,.32],[.585,1.45,.32],.010,silver,2)
     .egg([.585,1.439,.32],[.052,.034,.052],gold,2)
     .egg([.585,1.470,.32],[.01,.008,.01],silver,2);
    b.tube([[.512,1.385,-.31],[.804,1.307,-.25],[.858,1.125,-.125],[.714,.929,.01]],.0056,0x322631,0,32)
     .tube([[.517,1.394,.314],[.736,1.295,.27],[.72,1.172,.093],[.562,1.202,.06],[-.36,1.106,.04],[-.615,.841,.08]],.0053,0x322631,0,44);
    b.rod([.656,1.002,0],[.773,1.133,0],.012,silver,2);
    b.loft([[.668,1.15,0,0,0],[.696,1.151,0,.056,.056],[.779,1.15,0,.086,.086],[.807,1.15,0,.083,.083]],red,1)
      .rod([.803,1.15,0],[.828,1.15,0],.088,silver,2,40)
      .egg([.825,1.15,0],[.027,.077,.077],0xffe8aa,9)
      .egg([.852,1.15,0],[.009,.039,.039],0xffefbd,10);
    b.commit(frame)
  }
  const rings=group(frame,bb,by,0),cog=group(frame,xr,R,0),pedals=[];
  {
    for(let [q,r,count,z0] of [[rings,frontR,40,.139],[cog,rearR,18,.139]]){
      const b=new Plot();
      b.tor(0,0,z0,r-.014,.014,.008,silver,2,108);
      b.tor(0,0,z0+.008,r-.021,.003,.003,gold,2,96,7);
      for(let i=0;i<count;i++){
        let a=tau*i/count;
        b.rod([(r-.017)*cos(a),(r-.017)*sin(a),z0],[(r+.003)*cos(a),(r+.003)*sin(a),z0],.0071,hubMetal,2,8)
      }
      const l=q===rings?5:6;
      for(let i=0;i<l;i++){let a=tau*i/l;
        b.tube([[0,0,z0],[(r-.024)*.54*cos(a-.28),(r-.024)*.54*sin(a-.28),z0],[(r-.019)*cos(a),(r-.019)*sin(a),z0]],u=>(.020-.009*sin(PI*u))*(q===rings?1:.6),silver,2,16,12);
        b.disk((r-.027)*cos(a),(r-.027)*sin(a),z0+.011,.008,.008,gold,2,9)
      }
      b.disk(0,0,z0,.037,.02,dark,2);
      if(q===rings){
        for(let d of [-1,1]){
          b.disk(0,0,d*.163,.038,.034,silver,2).disk(0,0,d*.185,.018,.012,gold,2,6);
          b.tube([[d*.02,0,d*.165],[d*.12,0,d*.173],[d*crank,0,d*.192]],u=>.022-.005*u,silver,2);
          b.disk(d*crank,0,d*.190,.023,.046,silver,2);
          let p=group(frame),a=new Plot;
          a.disk(0,0,d*.27,.016,.145,silver,2);
          for(let j of [-1,1]){
            a.rod([j*.057,0,d*.209],[j*.057,0,d*.364],.018,0x42211c,0,8)
             .disk(0,0,d*(.28+.063*j),.027,.01,silver,2,8)
             .rod([-.054,0,d*(.28+.063*j)],[.054,0,d*(.28+.063*j)],.014,silver,2,6);
          }
          a.disk(0,0,d*.369,.014,.01,gold,2,8);
          a.rod([-.074,-.006,d*.369],[.072,-.006,d*.369],.018,0x463237,6,10);
          a.rod([-.058,-.007,d*.38],[.056,-.007,d*.38],.009,0xffb12b,5,10);a.commit(p);pedals.push(p)
        }
      }
      b.commit(q);
    }
  }
  let chainMesh;
  const chainLen=Math.hypot(bb-xr,by-R),zero=atan2(by-R,bb-xr),alpha=acos((rearR-frontR)/chainLen),A=zero+alpha,B=zero-alpha,hyp=chainLen*sin(alpha),arc=2*frontR*alpha,perim=2*hyp+arc+(tau-2*alpha)*rearR;
  function roller(l){
    l=(l%perim+perim)%perim;
    const p=(x,y,r,a)=>v(x+r*cos(a),y+r*sin(a),.14);
    if(l<hyp)return L(p(xr,R,rearR,A),p(bb,by,frontR,A),l/hyp);
    l-=hyp;if(l<arc)return p(bb,by,frontR,A-l/frontR);
    l-=arc;if(l<hyp)return L(p(bb,by,frontR,B),p(xr,R,rearR,B),l/hyp);
    return p(xr,R,rearR,B-(l-hyp)/rearR);
  }
  function chain(th){
    const b=new Plot, count=86;
    for(let i=0;i<count;i++){
      let q=i*perim/count+th*frontR,p=roller(q),a=roller(q+perim/count);
      b.rod(p,a,.0093,i%2?0x25242a:0x5c5047,0,7).disk(p.x,p.y,.15,.0055,.005,i%4===1?gold:hubMetal,2,7)
    }
    chainMesh=b.commit(chainMesh||frame)
  }

  // The pelican. A turning head, independent throat and crown, folded contour
  // feathers over an S neck, and an articulated feather fan on either side.
  const milk=0xfffcf6, white=0xfffbed, pearl=0xf4f2eb, dusk=0xb4b9c4, shell=0xe8d5bf;
  const trunk=group(bike),head=group(trunk),face=group(head,-.273,-2.389,0);
  let neckMesh, crestMesh, eyeMesh, jawMesh, wingMesh, legMesh;
  function feather(b,root,tip,width,norm,shade,curve=.04,roll=.014,sweep=0,h=13,w=7,point=.44) {
    root=P(root);tip=P(tip);norm=P(norm).normalize();
    const line=D(tip,root),across=v().crossVectors(norm,line).normalize();
    norm=v().crossVectors(line,across).normalize();
    b.grid(h,w,(u,r)=>{
      u=.5*(1-cos(PI*u));
      let q=r*2-1, size=width*pow(max(.00004,1-u*u),point)*(.737+.502*sin(u*2.62))*pow(max(.00001,sat(u*5.1)),.52);
      return L(root,tip,u).addScaledVector(across,size*q+sweep*sin(PI*u)).addScaledVector(norm,curve*sin(u*PI)+roll*(1-q*q)*sin(PI*.95*u+.13));
    },shade,7)
  }
  const bodyShape=[[-1.234,1.876,0,.009,.012],[-1.12,1.851,0,.142,.229],[-.835,1.805,0,.316,.391],[-.533,1.765,0,.442,.481],[-.269,1.766,0,.481,.502],[-.024,1.772,0,.466,.464],[.184,1.783,0,.394,.384],[.331,1.789,0,.252,.276],[.398,1.794,0,.086,.101],[.406,1.794,0,.002,.002]];
  {
    const b=new Plot;
    b.loft(bodyShape,(t,a)=>blend(0xc8bfba,milk,.58+.40*cos(tau*a)),3,72,64);
    for(let d of [-1,1]){
      for(let i=0;i<8;i++){
        let z=i/7;
        feather(b,[-.78,1.88,d*.07],[-1.544+.235*z,1.954+.16*z,d*(.02+.292*z)],.083,[.08,.936,.42*d],u=>blend(0xbebbbd,pearl,u*.85),.026,.017,0,16);
      }
    }
    b.commit(trunk)
  }
  const skull=[[-.004,2.516,0,.001,.001],[.094,2.529,0,.143,.161],[.181,2.556,0,.224,.229],[.335,2.573,0,.279,.279],[.474,2.568,0,.301,.309],[.615,2.557,0,.272,.295],[.714,2.54,0,.197,.235],[.796,2.508,0,.122,.147],[.848,2.485,0,.001,.001]];
  const eyeX=.614, eyeY=2.612, eyeZ=.285;
  const lip=[[.376,2.440,0,.055,.157],[.516,2.488,0,.079,.246],[.662,2.483,0,.108,.229],[.82,2.472,0,.130,.179],[1.064,2.451,0,.099,.147],[1.389,2.404,0,.072,.116],[1.642,2.359,0,.063,.086],[1.782,2.337,0,.052,.072],[1.849,2.318,0,.032,.039],[1.878,2.304,0,.004,.005]];
  {
    const b=new Plot;
    b.loft(skull,(t,r)=>blend(0xede6da,white,.53+.46*cos(r*tau)),3,58,48);
    // Dead straight tomium below the gentle arch of the culmen.
    b.grid(60,44,(t,w)=>{
      let [x,y,z,h,r]=cat(lip,t),f=cos(tau*w);
      return [x,y+h*(f<0?.12*f:f),r*sin(tau*w)]
    },(t,w)=>{
      let x=cos(tau*w);
      return blend(blend(0xde4211,0xffa92a,ease(-.2,.72,x)),0xda3917,.75*ease(.704,1,t)+.25*ease(.49,0,t));
    },5,true);
    b.tube([[1.732,2.371,0],[1.815,2.353,0],[1.857,2.315,0],[1.859,2.281,0],[1.844,2.239,0]],t=>.030*(1-t**3)+.003,0xf56618,5,23,16);
    for(let d of [-1,1]){
      b.tube(Array.from({length:13},(_,i)=>{
        let [x,y,z,h,r]=cat(lip,.342+.59*i/12);return [x,y+.823*h,d*.575*r]
      }),t=>.003+.005*sin(PI*t),0xffb440,5,32,8);
      b.tube([[.756,2.547,d*.183],[.793,2.557,d*.154],[.843,2.551,d*.145]],t=>.002+.008*sin(t*PI),0x7e361b,6,12,8);
      // Colour around the orbit and the soft, folded smile at the gape.
      b.egg([.626,2.559,d*.252],[.18,.160,.076],0xf5ac4a,5,18,34,.13)
       .egg([eyeX,eyeY,d*eyeZ],[.138,.139,.075],0xffc14e,5,22,36)
       .egg([eyeX,eyeY,d*(eyeZ+.025)],[.119,.121,.067],0x432e2c,6,22,36)
       ;
      b.tube([[.445,2.505,d*.292],[.499,2.471,d*.298],[.548,2.446,d*.277],[.652,2.445,d*.214],[.766,2.452,d*.185]],u=>.009+.011*sin(PI*u),0xf67c26,5,26,14);
      b.tube([[.468,2.488,d*.299],[.496,2.469,d*.308],[.568,2.452,d*.278],[.663,2.455,d*.230],[.740,2.455,d*.196]],u=>.006+.002*cos(u*PI),0x76331f,6,22,8);
      b.egg([.47,2.486,d*.3],[.012,.012,.009],0x9b4128,6,7,10);
      for(let j=0;j<5;j++){
        let h=.016*j;
        feather(b,[.55-h*.18,2.552+h,.27*d],[.244-.043*sin(j+1.1),2.496+.036*j,.265*d],.029,[.04,.14,d],u=>blend(0xffefe0,milk,u),.034,.008,.009,12,7);
      }
    }
    b.commit(face)
  }
  function neck(t,puff,lean,bob,ruff){
    let b=new Plot;
    let a=[[.014,1.485,0,.01,.02],[.098,1.593,0,.262,.254],[.098,1.782,0,.32,.364],[.101,1.932,0,.311,.352],[.099+lean*.20,2.073+bob*.2,0,.257,.305],[.087+lean*.47,2.192+bob*.46,0,.225,.265],[.145+lean*.80,2.337+bob*.80,0,.224,.26],[.243+lean,2.460+bob,0,.244,.262],[.312+lean,2.588+bob,0,.192,.202],[.342+lean,2.695+bob,0,.024,.026]];
    b.loft(a,(x,y)=>blend(0xd7c8b8,milk,.38+.52*ease(0,.63,x)),3,66,52,1);
    for(let d of [-1,1]){
      for(let j=0;j<4;j++)for(let i=0;i<12;i++){
        let h=.354+j*.098+.022*sin(i*2+j),u=(.13+i*.175+(j%2)*.073),p=cat(a,h),q=cat(a,h+.079);
        let length=.119+.025*sin(j*31+i*22),z=.006+.008*sin(i*4.24+j*5)+.021*ruff*(1+sin(t*31+j*12+i));
        let r=[q[0]+(q[3]-.038)*cos(u),q[1],d*(q[4]-.032)*sin(u)],l=cat(a,h-.065);
        let tip=[l[0]+(l[3]+z)*cos(u)-.016-.038*ruff,l[1]-.022+length*.26-.051*sin(u),d*(l[4]+z)*sin(u)];
        feather(b,r,tip,.044+.012*sin(i*7+j),[cos(u),.14,d*sin(u)],x=>blend(0xd9d4d0,milk,.34+x*.61),.026,.012,.011,9,5)
      }
      for(let i=0;i<9;i++){
        let z=i*.022,p=cat(a,.655+z*.66),y=p[1],f=i/8;
        feather(b,[p[0]-.168,y+.085,d*z],[p[0]-.307-.075*f-.08*ruff,y-.152+.065*f+.041*sin(t*23.-i)*ruff,d*z*1.07],.048,[-.74,.17,d*.53],u=>blend(0xe3d9cb,milk,u),.031,.013,-.022,12,6)
      }
    }
    neckMesh=b.commit(neckMesh||trunk)
  }
  function expression(t,look,lift,open,slack,ruff,alert,blink){
    let b=new Plot;
    for(let d of [-1,1]){
      // A little forward-converging jade eye; the highlights stay in key light.
      b.grid(28,88,(u,w)=>{
        let a=u*PI*.5,f=sin(a)*.112;
        return [eyeX+f*cos(tau*w),eyeY+f*sin(tau*w),d*(eyeZ+.036+.101*cos(a))]
      },[.109+.245*look,.255*lift,alert],4);
      let eyebrow=[[.435,2.717+.014*alert,d*.242],[.518,2.746+.031*alert,d*.29],[.626,2.747+.021*alert,d*.284],[.723,2.694+.048*alert,d*.213],[.761,2.669+.064*alert,d*.15]];
      b.tube(eyebrow,u=>.012+.034*sin(PI*u),white,3,24,16);
      // Eyelids close around the sphere in two different arcs.
      for(let j of [-1,1]){
        let angle=mix((j===1?1.025:1.10)+.28*alert-.046*sin(8*t),-.054*j-.033,blink);
        function lid(u,w){
          const a=PI*(u-.5),f=mix(angle,1.733,w),c=cos(a);
          return [eyeX+.125*sin(a),eyeY+.122*j*c*sin(f),d*(eyeZ+.042+.117*c*cos(f))]
        }
        b.grid(38,13,lid,(u,w)=>blend(0xe7863e,0xffcf6e,s(w)),5);
        b.tube(Array.from({length:18},(_,i)=>lid(i/17,0)),u=>(.001+.0058*sin(PI*u))*(j===1?1:.64),0x47232a,6,32,7)
      }
    }
    eyeMesh=b.commit(eyeMesh||face);
    b=new Plot;
    // The soft pouch lags the rigid lower mandible. Its meridians bunch at
    // both ends and stretch vertically as the beak springs open.
    function pouch(u,a){
      const [x,y,z,h,r]=cat(lip,u);
      let droop=pow(max(.0001,sin(PI*u)),.71),full=1+slack*(.66+.34*sin(PI*u));
      const size=(.465-.335*u+.104*sin(tau*u))*droop*full;
      const pin=1+.008*cos(18*PI*a)*sin(PI*a)+.009*sin(t*9+u*25)*droop;
      return [x-.128*droop*(1.-u)*sin(PI*a),y-.032-open*u-size*sin(PI*a)*pin,r*.99*cos(a*PI)*(1+.21*sin(PI*a))*(1+.15*slack)];
    }
    b.grid(62,48,pouch,(u,a)=>blend(blend(0xffc04a,0xeb6921,.22+.5*sin(PI*a)),0xc14620,.48*(1.-ease(0,.19,u))+.75*ease(.68,1,u)),5);
    b.grid(46,12,(u,a)=>{const [x,y,z,h,r]=cat(lip,u);return [x,y-.029-u*open-.012*sin(PI*a),r*cos(PI*a)]},0xae3921,6);
    b.grid(46,12,(u,a)=>{const [x,y,z,h,r]=cat(lip,u);return [x,y-.001-.016*sin(PI*a),r*cos(PI*a)]},0x752418,6);
    for(let d of [-1,1])b.grid(46,12,(u,a)=>{let [x,y,z,h,r]=cat(lip,u);return [x,y+.002-(.034+u*open*(1-ease(.235,.489,u)))*a,d*(1.001-.028*sin(a*PI))*r]},0x58211c,6);
    for(let d of [-1,1]){
      b.tube(Array.from({length:22},(_,i)=>pouch(i/21,d>0?0:1)),u=>.005+.017*pow(sin(PI*u),.41),u=>blend(0xee711d,0xffb32f,u),5,52,12);
      b.tube([[.461,2.487,d*.272],[.599,2.449,d*.268],[.731,2.435-.197*open,d*.205]],u=>.009+.008*sin(PI*u),0xffb53b,5,18,12);
    }
    jawMesh=b.commit(jawMesh||face);
    b=new Plot;
    for(let i=0;i<23;i++){
      let a=i*tau/23,z=.204*sin(a),f=cos(a);
      let r=sin(18.*t+4*a)*(.009+.042*ruff),c=.5+.5*sin(7*i);
      let tip=[-.075-.114*c-.076*ruff,2.68+.117*f+.144*ruff+r+.042*c,.81*z+.033*ruff*sin(24*t-i)];
      feather(b,[.468,2.633+.116*f,z],tip,.044+.024*c,[0,.62+.31*f,sin(a)],u=>blend(0xe8d8c6,0xfffbed,.43+.5*u),.112+.019*c,.021,.011,19,7,.75)
    }
    crestMesh=b.commit(crestMesh||face);
  }

  // Wing stations read shoulder to wrist to outer primary. Pressure arrives
  // at the shoulder before the tips and the outer vanes recoil last.
  const folded=[
    [[.164,1.898,.312],[.049,2.092,.392],[-.273,2.166,.418],[-.59,2.158,.398],[-.823,2.099,.356],[-1.02,2.05,.297],[-1.186,2.004,.216]],
    [[-.076,1.563,.397],[-.408,1.488,.394],[-.747,1.508,.363],[-1.05,1.590,.303],[-1.329,1.688,.219],[-1.53,1.803,.173],[-1.618,1.982,.108]]
  ];
  const opened=[
    [[.104,1.949,.321],[.047,2.254,.679],[-.111,2.486,1.01],[-.418,2.566,1.253],[-.723,2.749,1.455],[-1.014,2.934,1.667],[-1.32,3.046,1.842]],
    [[-.64,1.747,.432],[-.903,1.771,.742],[-1.22,1.855,1.105],[-1.52,2.022,1.351],[-1.743,2.25,1.571],[-1.83,2.623,1.779],[-1.71,3.122,1.962]]
  ];
  const farOpen=[
    [[.118,1.96,.305],[.098,2.345,.576],[-.183,2.674,.839],[-.189,2.897,1.07],[-.085,3.198,1.365],[.038,3.485,1.621],[.168,3.773,1.88]],
    [[-.665,1.766,.371],[-.881,2.023,.696],[-1.058,2.38,.971],[-1.154,2.803,1.196],[-1.063,3.353,1.452],[-.651,3.872,1.666],[.061,4.04,1.926]]
  ];
  function wings(t,ruff){
    let b=new Plot;
    for(let d of [-1,1]){
      let far=d<0;
      function joint(i,j){
        const lag=.195*i+.065*j;
        const u=t-lag+(far?.026:0);
        const f=ease(3.045,3.50,u)*(1.-ease(4.447,5.015,u));
        const a=L(spline(folded[j],i),spline((far?farOpen:opened)[j],i),f);
        let beat=far?.255*bell(t,4.3,.21)-.214*bell(t,3.82,.19):.083*bell(t,3.658,.16)-.826*bell(t,4.12,.21)+.106*bell(t,4.527,.12);
        a.z+=sin(PI*f)*.362*i;
        a.y+=f*beat*pow(max(0,i),1.28);
        a.x+=(far?-.143*bell(t,4.218,.25):.077*sin(PI*f))*i;
        a.y+=(.009*sin(t*8.+i*2)+.024*ruff*sin(t*18.-i*6.-j))*i;
        a.z*=d;
        return a
      }
      const dist=(p,f,h)=>p.clone().addScaledVector(f,h);
      function point(i,j,layer=0){
        const a=joint(i,0),z=joint(i,1),f=L(a,z,j);
        const h=ease(3.007,3.6,t)*(1-ease(4.49,5.106,t));
        f.z+=d*((.090-.07*i)*(1-h)+(.121-.058*h)*(1-i*.76)*pow(max(.00001,sin(PI*j)),.82)+layer);
        return f
      }
      const tilt=ease(3.05,3.676,t)*(1-ease(4.47,5.15,t));
      const skin=(u,w,h)=>{
        const q=point(u,w);
        q.z+=h*(far?mix(-1,.87,tilt):1);
        return q;
      };
      b.grid(48,21,(u,w)=>skin(u*.905,.03+(.661-.263*u*u)*w,-.019),
        (u,w)=>blend(pearl,0x454555,ease(.45,.79,u)*ease(.14,.72,w)),3);
      b.tube(Array.from({length:24},(_,i)=>skin(.932*i/23,.078,-.002)),u=>.005+.075*pow(max(.0001,1-u),.78),white,3,54,18);
      // At full reach the far wing exposes the underside of the primary fan.
      function wingNormal(u,w){
        const line=D(point(sat(u+.002),w),point(sat(u-.002),w));
        const local=D(point(u,w+.002),point(u,w-.002));
        const n=line.cross(local).normalize();if(n.z<0)n.negate();
        return n.lerp(v(-.11,.148,1),.35).normalize()
      }
      const count=22;
      for(let i=0;i<=count;i++){
        let u=i/count,f=ease(.386,.642,u);
        let A=skin(u*.84,.035,-.023),Z=skin(u,.998,.007);
        Z.y+=.013*cos(i*9)+.031*ruff*sin(t*30+i*2.84)*(i/count);
        Z.x+=.018*sin(17*i)-.042*ruff*sin(t*25-i)*u;
        let w=(.112-.033*u)+.032*tilt;
        const N=wingNormal(u,.616);
        feather(b,A,Z,w,N,(s,v)=>{
          let darken=blend(0x363a4c,0x182332,s);
          return tint(blend(blend(dusk,pearl,s),darken,ease(.081+.15*(1-u),.32+.14*(1-u),s)*ease(.35,.526,u)),.946+.066*cos(i*6.8));
        },.041-.012*u,.016,-.027*d,22,10,.31+.28*u)
      }
      for(let j=0;j<3;j++){
        const N=18-j*2;
        for(let i=0;i<=N;i++){
          let u=(i/N)*(.91-.078*j),w=.654-.165*j+.013*sin(i*11+j)-.121*u*u;
          if(far)w*=1.-.24*tilt;
          let A=skin(u*.912,.012,.006+j*.006),Z=skin(u,w,.042+j*.024);
          Z.y+=.011*ruff*sin(t*27+5*i);
          feather(b,A,Z,.106-.008*j,wingNormal(u,w*.576),(x,y)=>tint(blend(0xd9d6d4,milk,.214+.786*x),.986+.024*sin(j+i*43)),.045,.023,-.016*d,15,9,.42)
        }
      }
      // Softer down shingles the scapular joint.
      for(let j=0;j<2;j++)for(let i=0;i<16;i++){
        let u=(i+.42*j)/16;
        const A=skin(u*.561,.03,.026),Z=skin(u*.613,.267-.103*j,.112-.038*u+.012*j);
        Z.x-=.067*ruff+.011*cos(i*3.76);Z.y+=.036*ruff*sin(25*t+i);
        feather(b,A,Z,.061,wingNormal(u*.599,.161),x=>blend(pearl,milk,x),.038,.014,.009,12,7,.45);
      }
    }
    wingMesh=b.commit(wingMesh||trunk)
  }
  function legs(t,th,lift){
    let b=new Plot;
    const skin=0xe6822f;
    for(let d of [-1,1]){
      const phi=th+(d<0?PI:0),p=v(bb+crank*cos(phi),by-crank*sin(phi),d*.284),r=-.112-.174*cos(phi-.47);
      const ped=pedals[d>0?1:0];ped.position.set(p.x,p.y,0);ped.rotation.z=r;
      function foot(x,y,z){return v(p.x+cos(r)*x-sin(r)*y-.186*d*z,p.y+sin(r)*x+cos(r)*y-.325*z,p.z+z+.16*x*d)}
      const end=foot(-.14,.105,0),top=v(-.034+.07*cos(phi-.44),1.394+lift+.031*sin(phi),d*.286),hip=v(-.234,1.566+lift,d*.204);
      let e=D(end,top),h=e.length(),q=L(top,end,.49);
      const length=.61;
      q.addScaledVector(v(e.y,-e.x,0).normalize(),sqrt(max(.012,length*length-h*h*.25))*.82);
      q.z+=d*.041;
      const kneeTint=(u,w)=>blend(0xa64623,skin,.355+.245*sin(u*PI*1.3)+.24*cos(tau*w));
      b.tube([top,L(top,q,.56).add(v(.018,.023,.011*d)),q],u=>.043+.041*(1.-u)**2+.016*u**6,kneeTint,5,18,20);
      b.tube([q,L(q,end,.52).add(v(.028,.007,.008*d)),end],u=>.038+.019*(1-u)**3+.016*u**3,kneeTint,5,23,20);
      b.egg(q,[.061,.065,.054],0xb9582f,5,13,18).egg(end,[.058,.056,.061],skin,5,12,18);
      for(let j=1;j<=9;j++){
        let u=.15+j*.079,rad=.038+.02*(1-u)**3+.016*u**3;
        let f=L(q,end,u).add(v(.028*sin(PI*u),.007*sin(PI*u),.008*d*sin(PI*u))),a=e.normalize();
        b.rod(f.clone().addScaledVector(a,-.005),f.clone().addScaledVector(a,.006),rad+.0011,0xd06b2c,5,12)
      }
      // Feather breeches.
      const lower=L(top,q,.446);
      b.tube([hip,L(hip,top,.651),top,lower],u=>.139*pow(max(.0001,1-u**3),.57),u=>blend(0xcfc5b8,pearl,.216+.66*u),3,24,25);
      for(let j=0;j<13;j++){
        let a=j/12*PI,z=d*sin(a);
        feather(b,top.clone().add(v(.103*cos(a),.158,.111*z)),lower.clone().add(v(.094*cos(a),-.024*sin(j*6.15),.076*z)),.059,[cos(a),.1,z],u=>blend(0xc9bdb1,milk,.15+.70*u),.04,.01,.007,10,6)
      }
      b.tube([end,foot(-.067,.063,0),foot(.032,.058,0)],u=>.052-.013*u,skin,5,14,16);
      const toes=[[-.046,-.157],[.177,-.122],[.222,-.004],[.154,.128]];
      function web(u,t){
        let i=min(2,Math.floor(t*3)),g=t*3-i,arch=sin(g*PI);
        let a=toes[i],c=toes[i+1];
        let l=mix(a[0],c[0],g)-arch*.044*pow(u,4);
        let h=.048-.012*u-abs(t-.50)*.026*u+.014*arch*sin(u*PI)-.024*u**5;
        return foot(mix(-.123,l,u),h,mix(0,mix(a[1],c[1],g),u))
      }
      b.grid(14,30,web,(u,w)=>blend(0xd5561a,0xffaa31,sin(PI*u)*.77+.17),5);
      for(let j=0;j<4;j++){
        const toe=Array.from({length:8},(_,k)=>web(k/7,j/3).add(v(0,.017-.009*k/7,0)));
        b.tube(toe,u=>.028-.017*u,0xf89028,5,14,11);
        const a=toe[7];
        b.tube([toe[6],a,a.clone().add(v(.017,-.027,(j-2)*.005))],u=>.015*(1-u)+.003,0xbc652a,5,8,9)
      }
    }
    legMesh=b.commit(legMesh||bike)
  }

  // Open water, sky, and a curved light path on the wet breakwater.
  const skyMat=shader(`
    varying vec3 ray;
    void main(){
      ray=position;
      gl_Position=projectionMatrix*viewMatrix*vec4(position+cameraPosition,1.);
    }`,`
    varying vec3 ray;
    void main(){
      vec3 d=normalize(ray);
      float y=max(.0001,d.y), dd=length(uSun-d), S=dot(uSun,d);
      vec3 sky=mix(vec3(1.,.745,.523),vec3(.254,.59,.756),smoothstep(-.069,.265,y));
      sky=mix(sky,vec3(.124,.354,.65),smoothstep(.18,.64,y));
      float band=exp(-y*23.);
      sky+=vec3(.07,.047,.009)*band;
      vec2 p=vec2(d.x+uDistance*.00044-.15*d.z,1.)/(y+.008);
      float c1=fbm(p*vec2(.91,.51)+vec2(uTime*.012,1.2));
      float c2=fbm(p*3.35+vec2(14.,uTime*.061));
      float cloud=smoothstep(.52,.719,c1+.207*c2-.08)*smoothstep(.011,.08,y);
      sky=mix(sky,mix(vec3(1.,.922,.824),vec3(.958,.703,.547),smoothstep(.55,.8,c1)),.814*cloud);
      sky=mix(sky,vec3(1.,.695,.372),.68*exp(-dd*5.33));
      sky+=vec3(.271,.292,.213)*exp(-dd*10.8);
      sky+=vec3(.29,.22,.216)*exp(-dd*28.);
      sky=mix(sky,vec3(1.,1.,.911),1.-smoothstep(.0207,.0228,dd));
      gl_FragColor=vec4(sky,1.);
    }`,{depthTest:false,depthWrite:false});
  const sky=new T.Mesh(new T.BoxGeometry(120,120,120),skyMat);sky.frustumCulled=false;sky.renderOrder=-99;coast.add(sky);
  const seaMat=shader(`
    varying vec3 W;
    void main(){
      W=position;
      vec2 p=W.xz+vec2(uDistance,0.);
      W.y+=.054*sin(2.71*p.y+.59*p.x-uTime*3.27)+.036*sin(1.77*p.x+3.74*p.y-uTime*3.96);
      W.y+=.012*sin(6.54*p.x-4.03*p.y+uTime*4.4);
      gl_Position=projectionMatrix*viewMatrix*vec4(W,1.);
    }`,`
    varying vec3 W;
    float ripple(vec2 p){
      vec2 t=vec2(uTime*.203,-uTime*.573);
      float a=sin(p.y*2.71+.59*p.x-uTime*3.27)*.054+sin(1.77*p.x+3.74*p.y-uTime*3.96)*.036;
      float b=sin(6.54*p.x-4.03*p.y+uTime*4.4)*.012;
      return a+b+.076*n(p*vec2(3.1,5.6)+t)+.036*n(p*vec2(7.3,15.9)-1.92*t)+.011*n(p*vec2(21.,32.)+.9*t);
    }
    void main(){
      vec3 V=normalize(cameraPosition-W);
      vec2 p=W.xz+vec2(uDistance,0.);
      float h=ripple(p),e=.024;
      vec3 N=normalize(vec3(ripple(p-vec2(e,0.))-ripple(p+vec2(e,0.)),2.*e,ripple(p-vec2(0.,e))-ripple(p+vec2(0.,e))));
      vec3 H=normalize(V+uSun);
      float t=pow(max(0.,dot(H,N)),257.);
      float r=pow(max(0.,dot(H,N)),24.);
      float f=1.-clamp(dot(V,N),0.,1.);
      float g=exp(-abs(V.x+uSun.x)*9.);
      vec3 c=mix(vec3(.039,.265,.369),vec3(.167,.646,.657),.32+1.93*h);
      c=mix(c,vec3(.692,.838,.836),pow(f,5.)*.716);
      c=mix(c,vec3(1.,.733,.367),g*.52);
      c+=vec3(.98,.736,.44)*(r*.52+3.23*t)*(.24+.92*g);
      c+=vec3(.90,.94,1.)*.44*smoothstep(.16,.222,h);
      gl_FragColor=vec4(air(c,W),1.);
    }`);
  const seaGeo=new T.PlaneGeometry(1,1,280,195),pos=seaGeo.attributes.position;
  for(let i=0;i<pos.count;i++){let t=.5+pos.getY(i),r=1.73+t*13+pow(t,6)*165;pos.setXYZ(i,pos.getX(i)*(21+r*2.4),-.158,-r)}
  const sea=new T.Mesh(seaGeo,seaMat);sea.frustumCulled=false;coast.add(sea);
  function stone(type){
    return shader(`
      varying vec3 W,N;
      void main(){
        W=(modelMatrix*vec4(position,1.)).xyz;N=normal;
        gl_Position=projectionMatrix*viewMatrix*vec4(W,1.);
      }`,`
      varying vec3 W,N;
      void main(){
        vec3 V=normalize(cameraPosition-W);
        vec2 p=vec2(W.x+uDistance,W.z*N.y+W.y*N.z);
        float sun=pow(max(0.,dot(-V.xz,normalize(uSun.xz))),45.);
        vec3 av=vec3(0.);float q=0.;
        for(int k=0;k<7;k++){
        vec2 uv=(p+vec2((float(k)-3.)*.0058*uShutter,0.))*vec2(${type===0?'1.12,2.36':type===1?'1.45,4.8':'1.04,1.53'});
        uv.x+=.5*mod(floor(uv.y),2.);
        float tone=n(floor(uv)+20.);
        vec2 edge=min(fract(uv),1.-fract(uv));
        float gap=min(edge.x,edge.y*.56);
        vec2 d=p+vec2((float(k)-3.)*.0058*uShutter,0.);
        q=fbm(d*21.);
        float grain=n(d*216.);
        vec3 base=${type===0?'vec3(.629,.518,.458)':type===1?'vec3(.435,.405,.38)':'vec3(.791,.675,.514)'};
        base+=(tone-.5)*.099+(.276*(q-.5)+.09*(grain-.5));
        base*=.62+.38*smoothstep(-.001,.008,gap+(.5-q)*.01);
        base+=vec3(.076,.064,.053)*smoothstep(.009,.016,gap)*(1.-smoothstep(.016,.024,gap));
        if(N.z>.91){
          float h=abs(fract((d.x+1.27)*.34)-.5);
          float seam=(1.-smoothstep(.0,.005,h));
          float salt=fbm(vec2(d.x*7.,d.y*21.));
          base*=1.-.28*seam;
          base+=vec3(-.017,.018,.024)*smoothstep(.375,.673,salt);
        }
        av+=base;
        }
        vec3 base=av/7.;
        if(N.y>.9){
          float occ=shadow(W,vec3(0.,1.,0.));
          base*=mix(vec3(.49,.55,.666),vec3(1.02,.979,.948),occ);
          base+=vec3(1.,.734,.373)*sun*(.288+.373*n(vec2(p.x*15.,p.y*55.)))*occ;
          base+=vec3(.019,.018,.015);
          if(W.y<.04){
            float v=min(length(vec2(W.x+.88,W.z*2.)),length(vec2(W.x-.92,W.z*2.)));
            base*=.49+.51*smoothstep(.0,.24,v);
            base*=.707+.293*smoothstep(-1.37,-.931,W.z);
          }
        }else{
          base+=vec3(.11,.13,.16)*W.y;
          base*=.651+.349*smoothstep(.0,.117,min(W.y,abs(W.y-.335)));
        }
        gl_FragColor=vec4(air(base,W),1.);
      }`);
  }
  const roadMat=stone(0),brick=stone(1),cap=stone(2);
  function slab(w,h,z,y,depth,material){
    const q=new T.Mesh(new T.BoxGeometry(w,h,depth),material);q.position.set(0,y,z);coast.add(q)
  }
  slab(80,.12,2.1,-.060,8,roadMat);slab(80,.344,-1.602,.161,.403,brick);
  slab(80,.102,-1.602,.384,.525,cap);
  // A short wave packet strikes obliquely. Successive parcels of water
  // arrive along the coping, pile up, peel backwards and collapse.
  const burst=group(coast);
  const waveMat=shader(`
      varying vec3 W,N;
      varying vec2 st;
      varying vec3 hue;
      attribute vec3 pigment;
      void main(){
        W=(modelMatrix*vec4(position,1.)).xyz;
        N=mat3(modelMatrix)*normal;
        st=uv;hue=pigment;
        gl_Position=projectionMatrix*viewMatrix*vec4(W,1.);
      }`,`
      varying vec3 W,N,hue;
      varying vec2 st;
      void main(){
        vec3 V=normalize(cameraPosition-W),F=normalize(N);
        if(dot(F,V)<0.)F=-F;
        float layer=hue.x;
        vec2 p=vec2(st.x*9.0,st.y*2.1);
        float time=uTime-3.;
        float a=fbm(p*vec2(6.63,6.54)+vec2(layer*11.,-time*3.82));
        float b=n(p*vec2(38.23,28.33)+a*3.1+31.*layer-vec2(0.,1.45*time));
        float c=n(p*vec2(111.,56.)+a*6.+layer*9.4);
        float boil=abs(a-.486)+abs(b-.503)*.34+.096*c;
        float lace=smoothstep(.09,.32,boil);
        float mist=smoothstep(.63,1.,st.y);
        float height=smoothstep(.44,1.76,W.y);
        float foam=clamp(.37*height+.64*mist+.63*lace+.32*c-.237,0.,1.);
        if(st.y>.757+.208*a+.11*b+.064*c)discard;
        if(layer>.28&&boil<.18*st.y+.044)discard;
        vec3 water=mix(vec3(.078,.421,.468),vec3(.37,.78,.748),1.2*a+F.y*.21);
        float sun=pow(max(0.,dot(uSun,-V)),39.);
        float edge=1.-max(0.,dot(V,F));
        vec3 crest=mix(vec3(.729,.858,.91),vec3(1.,.965,.864),.2+.64*height+.36*sun+.25*F.y);
        vec3 col=mix(water,crest,foam);
        col+=vec3(.196,.127,.048)*(.46+sun)*pow(edge,1.94);
        col+=vec3(1.,.86,.53)*(.091*sun*foam+.41*smoothstep(.867,.98,c)*height);
        gl_FragColor=vec4(col,1.);
      }`);
  const strikeX=13.28, waterMeshes=[];
  const strike=x=>2.877+.049*(x+1.72)+.029*sin(3*x+1.6)+.011*sin(13*x);
  const span=x=>.145*bell(x,-.08,2.86)+.86*bell(x,-1.26,1.24)+.59*bell(x,1.92,.931)+.19*bell(x,.54,.425);
  function breakWave(t){
    for(let k=0;k<3;k++){
      const b=new Plot;
      let row=0,x,h,u,env,peak,crest,fringe;
      b.grid(326,35,(s,g)=>{
        if(g===0){
          x=s*8.6-4.3;
          u=t-strike(x)-k*.044;
          env=span(x);
          peak=.944*bell(u,.235,.221)+.122*bell(u,.426,.338);
          crest=.866*bell(u,-.063,.292)+.12*bell(u,.448,.322);
          fringe=(.24*sin(x*6.1+k*2+1.2*t)+.125*sin(x*13.43-k*.5)+.057*sin(x*21.3+t*3.2)+.035*sin(x*44.3+k*6+t*2)+.041*sin(x*67.89+t*7));
          h=-.21+env*(crest+(2.025+.755*fringe)*peak)*(1-.114*k);
        }
        const j=sin(g*PI);
        let dx=peak*.511*(.85+.26*k)*g*g*(.68*sin(x*3.32+.78*k+t*1.33)+.34*sin(x*7.17-k*.5+2.66*t));
        let launch=3.1*max(0.,-u),dy=(h+.26)*g;
        let z=-2.87+g*(.834+.162*k)-launch-launch*(1-g)*.61;
        z+=peak*(.29*j+.32*g**4+.152*sin(7.18*x+5*g+2*k+t*8)+.113*sin(15*x-8*g+t*11));
        return [x+dx,-.26+dy+(.044*sin(g*18.42+33*x-t*9.37+k)+.047*sin(x*12.074+g*8.3+k)-.065*k*j)*env,
          min(-1.866+.692*ease(.66,1.,g),z+.271*k-.476*k*g+.292*k*j)];
      },[k/2,0,0],0);
      waterMeshes[k]=b.commit(waterMeshes[k]||burst,waveMat);
    }
  }
  // Ballistic drops travel completely independently once they break free.
  // Coarser beads catch the direct sun, finer particles form the drifting mist.
  const dropGeom=new T.BufferGeometry(),dropStart=[],drops=[],dropTint=[];
  for(let i=0;i<8300;i++){
    const x=rand()*7.78-3.89,env=span(x),flight=.33+.67*rand(),r=rand()**2;
    let time=strike(x)-.086+rand()*.374;
    let f=env**.661;
    const vx=rand()*2.65-1.23+sin(x*13.1)*.94,vy=(3.86+4.002*flight)*f;
    const y=.456+env*(.452+1.346*ease(-.07,.241,time-strike(x)))+.19*rand();
    const z=-2.04-rand()*.49,vz=rand()*2.84-.81;
    dropStart.push(x,y,z);drops.push(vx,vy,vz,time);
    dropTint.push((.0027+.022*r)*(.72+.51*env),rand(),rand());
  }
  dropGeom.setAttribute('position',new T.Float32BufferAttribute(dropStart,3));
  dropGeom.setAttribute('launch',new T.Float32BufferAttribute(drops,4));
  dropGeom.setAttribute('speck',new T.Float32BufferAttribute(dropTint,3));
  const dropsMat=shader(`
    attribute vec4 launch;
    attribute vec3 speck;
    varying vec3 dust;
    varying float sun;
    void main(){
      float t=uTime-launch.w;
      vec3 p=position+launch.xyz*t-vec3(.13,8.55,0.)*t*t;
      vec3 w=(modelMatrix*vec4(p,1.)).xyz;
      vec4 c=viewMatrix*vec4(w,1.);
      float size=speck.x*(1.-.36*max(0.,t));
      if(t<0.||p.y<.28||t>1.35){gl_Position=vec4(3.,3.,0.,1.);gl_PointSize=1.;return;}
      gl_Position=projectionMatrix*c;
      gl_PointSize=max(1.1,size*uResolution.y*projectionMatrix[1][1]/(-c.z));
      float age=smoothstep(.0,.046,t)*(1.-smoothstep(.473,1.14,t));
      dust=vec3(age,speck.y,speck.z);
      sun=pow(max(0.,dot(normalize(w-cameraPosition),uSun)),36.);
    }`,`
    varying vec3 dust;
    varying float sun;
    void main(){
      vec2 uv=2.*gl_PointCoord-1.;
      float r=length(uv);
      float a=(1.-smoothstep(.28,1.,r))*(.6+.33*dust.y)*dust.x;
      float g=pow(max(0.,1.-length(uv+vec2(.17,.27))),4.);
      vec3 c=mix(vec3(.51,.872,.922),vec3(1.,.852,.552),sun);
      c+=g*.93+(.077+.17*dust.z)*r+vec3(.19*sun,.161*sun,.141*sun);
      gl_FragColor=vec4(c,a);
    }`,{transparent:true,depthWrite:false});
  const salt=new T.Points(dropGeom,dropsMat);salt.frustumCulled=false;burst.add(salt);
  const mistGeom=new T.BufferGeometry(),wisps=[],cur=[];
  for(let i=0;i<295;i++){
    const x=rand()*6.6-3.3;
    wisps.push(x,.44+span(x)*(.65+rand()*1.46),-2.39-rand()*.84);
    cur.push(strike(x)+rand()*.336-.051,rand(),rand(),rand());
  }
  mistGeom.setAttribute('position',new T.Float32BufferAttribute(wisps,3));mistGeom.setAttribute('gust',new T.Float32BufferAttribute(cur,4));
  const mistMat=shader(`
    attribute vec4 gust;
    varying vec3 info;
    void main(){
      float t=uTime-gust.x;
      vec3 p=position+vec3(gust.y*1.892-.34,1.26-2.*t,.22)*t;
      vec3 w=(modelMatrix*vec4(p,1.)).xyz;
      vec4 c=viewMatrix*vec4(w,1.);
      gl_Position=projectionMatrix*c;
      float size=(.18+.31*gust.z+.74*t);
      gl_PointSize=max(1.,size*uResolution.y*projectionMatrix[1][1]/(-c.z));
      info=vec3(smoothstep(.0,.136,t)*(1.-smoothstep(.31,.79,t)),gust.w,t);
      if(t<0.||t>.81){gl_Position=vec4(3.,3.,0.,1.);gl_PointSize=1.;}
    }`,`
    varying vec3 info;
    void main(){
      vec2 uv=gl_PointCoord-.5;
      float a=max(0.,1.-length(uv)*2.);
      float c=fbm(uv*5.37+vec2(info.y*219.,info.z*.146));
      gl_FragColor=vec4(1.,.928,.82,.194*info.x*pow(a,1.42)*smoothstep(.25,.65,c));
    }`,{transparent:true,depthWrite:false});
  const haze=new T.Points(mistGeom,mistMat);haze.frustumCulled=false;burst.add(haze);
  // Bubbles cling to the overturning face of the breaker before scudding
  // sideways. A soft cloud of salt hangs in its place as the sheet drops.
  const foamGeo=new T.BufferGeometry(),puffs=[],froth=[],size=[];
  for(let i=0;i<4900;i++){
    const k=i%3,x=rand()*7.86-3.93,u=rand(),v=rand(),r=rand();
    const edge=.56+.485*(1-u**3);
    puffs.push([x,edge,k,v,r,span(x),strike(x),rand()]);
    froth.push(x,0,-2);
    size.push(.042+(v**4)*.139,rand(),rand(),rand());
  }
  foamGeo.setAttribute('position',new T.Float32BufferAttribute(froth,3));
  foamGeo.setAttribute('bubble',new T.Float32BufferAttribute(size,4));
  const foamMat=shader(`
    attribute vec4 bubble;
    varying vec4 press;
    varying float sun;
    void main(){
      vec3 w=(modelMatrix*vec4(position,1.)).xyz;
      vec4 p=viewMatrix*vec4(w,1.);
      gl_Position=projectionMatrix*p;
      gl_PointSize=max(1.,bubble.x*uResolution.y*projectionMatrix[1][1]/(-p.z));
      press=vec4(bubble.yzw,smoothstep(.42,1.9,position.y));
      sun=pow(max(0.,dot(normalize(w-cameraPosition),uSun)),42.);
    }`,`
    varying vec4 press;
    varying float sun;
    void main(){
      vec2 p=gl_PointCoord-.5;
      float a=n(p*7.+press.y*54.);
      float b=n(p*19.+press.z*422.);
      float d=length(p);
      float k=1.-smoothstep(.026,.47,d+.131*a+.051*b-.092);
      float wave=press.w;
      vec3 c=mix(vec3(.33,.714,.741),vec3(.929,.977,.93),(.37+.32*a+.35*wave-.33*p.y));
      c+=vec3(.19,.103,.006)*sun+.139*(b-.5)+.069*press.x;
      gl_FragColor=vec4(c,k*(.37+.46*press.z));
    }`,{transparent:true,depthWrite:false});
  const foam=new T.Points(foamGeo,foamMat);foam.frustumCulled=false;burst.add(foam);
  function updateFoam(t){
    let arr=foamGeo.attributes.position;
    for(let i=0;i<puffs.length;i++){
      let [x,g,k,v,r,f,time,d]=puffs[i],u=t-time-k*.042;
      const peak=.97*bell(u,.252,.231)+.13*bell(u,.461,.31);
      const edge=(.264*sin(x*6.1+k*2+1.2*t)+.125*sin(x*13.43-k*.5)+.057*sin(x*21.3+t*3.2));
      const h=.87*bell(u,-.063,.292)+.132*bell(u,.448,.319)+(2.26+edge)*peak*(1-.109*k);
      let a=peak*.521*(.85+.26*k)*g*g*(.68*sin(x*3.32+.78*k+t*1.33)+.34*sin(x*7.17-k*.5+2.66*t));
      let z=-1.994+.293*sin(5.36*x+13*g+8*t+k)*peak-.22*v-3.22*max(0.,-u);
      arr.setXYZ(i,x+a+(r-.52)*peak*.292,-.196+g*f*h+(d-.44)*peak*.238*sqrt(f),z);
    }
    arr.needsUpdate=true
  }
  function updateWave(t,d){
    burst.visible=t>1.865&&t<4.897;
    if(!burst.visible)return;
    burst.position.x=strikeX-d;breakWave(t);updateFoam(t);
  }

  // A little whitewashed breakwater light, and houses on a long promontory.
  const islands=group(coast), kites=[], boats=[];
  {
    const b=new Plot;
    function house(x,y,z,w,h,c,r){
      let q=w*.408;
      for(let d of [-1,1]){
        b.grid(1,1,(u,v)=>[x+(u-.5)*w,y+v*h,z+d*q],c,8)
         .grid(1,1,(u,v)=>[x+d*w*.5,y+v*h,z+(u-.5)*2*q],c,8)
         .grid(2,1,(u,v)=>[x+d*w*.5,y+h+v*(1-abs(u*2-1))*.38*h,z+(u-.5)*2*q],c,8)
         .grid(1,1,(u,v)=>[x+(u-.5)*w*1.12,y+h*1.38-v*h*.411,z+d*v*q*1.14],r,8);
        let p=x+d*w*.273;
        b.grid(1,1,(u,v)=>[p+(u-.5)*w*.152,y+h*(.31+v*.351),z+q+.005],0x333845,8)
      }
      b.grid(1,1,(u,v)=>[x+(u-.5)*w*.182,y+v*h*.68,z+q+.012],0x683725,8);
      b.rod([x-.56*w,y+.96*h,z+1.14*q],[x+.56*w,y+.96*h,z+1.14*q],.023*h,0x3e2520,8,6);
      b.rod([x-.314*w,y+1.16*h,z-.15*q],[x-.314*w,y+1.58*h,z-.15*q],.06*w,0x864b39,8,6);
    }
    function cypress(x,y,z,h){
      for(let i=0;i<14;i++){
        let a=i*2.399,f=i/14,r=(.108-.058*f)*h;
        b.egg([x+r*.51*cos(a),y+h*(.38+.62*f),z+r*.51*sin(a)],[r,.19*h,r*.84],tint(0x395039,.87+.197*sin(i*53)),8,6,7,cos(a)*.18)
      }
      b.rod([x,y,z],[x-.019*h,y+.92*h,z],.038*h,0x413027,8,7)
       .egg([x,y+.633*h,z],[h*.128,h*.487,h*.135],0x344f41,8,11,9,.028+rand()*.06)
    }
    // Wind-ribbed cliffs. The strata roll continuously along each coast.
    for(const [x,z,w,h,clr] of [[-81,-103,77,5.26,0x465160],[-8,-128,29,2.13,0x605862],[58,-117,54,5.65,0x485663],[-28.1,-37,10.3,1.83,0x514846],[47,-49,12,3.38,0x545054],[39,-51,8.6,2.51,0x544c47],[5,-76,6,1.14,0x414d58]]){
      for(let j=0;j<3;j++){
        let seed=rand()*7;
        b.grid(196,8,(u,a)=>{
          const wr=pow(sin(PI*u),.72),g=sin(seed+tau*u*2.4)*.172+.041*sin(u*84)+.024*sin(207*u+seed)+.102*cos(47*u)+.027*cos(83*u+a*4.12);
          return [x+(u-.5)*2*w+(g+a*.11)*h*(.21+a*.077),-.49+a*h*wr*(.82+g+.13*j),z+1.93*j+wr*h*(.61-a+.45*sin(seed+u*16)-.138*abs(cos(93*u+2*a))+.016*sin(143*u+a*33.))]
        },(u,a)=>blend(tint(clr,.97+.19*sin(u*173+j)),0x465c41,s((a-.8)*4)),8)
      }
    }
    for(let j=0;j<66;j++){
      let u=rand(),x=u<.5?-28:44,z=u<.5?-31:-43,r=.22+rand()**2*1.7;
      b.egg([x+(rand()-.5)*17,-.38+rand()*.39,z+rand()*5],[r*1.54,r*.62,r],tint(0x514344,.78+rand()*.47),8,7,9,rand()*.4-.2)
    }
    const x=-24.13,z=-31.92,y=.986;
    house(x-1.43,y-.36,z+.476,2.39,1.48,0xffeccd,0xbc4225);
    b.loft([[x,y-.56,z,.921,.921],[x,y+.152,z,.753,.753],[x,y+4.32,z,.488,.488],[x,y+4.364,z,.618,.618],[x,y+4.51,z,.667,.667]],(u,w)=>blend(0xf8e9d7,0xe6d0b2,.19*cos(tau*w)+.11),8,39,26,1);
    function cyl(lo,hi,r,c){b.rod([x,y+lo,z],[x,y+hi,z],r,c,8,32)}
    cyl(4.47,4.566,.758,0x322f34);
    cyl(4.54,5.361,.422,0x932712);
    cyl(4.8,5.275,.426,0xffc768);
    cyl(5.31,5.38,.522,0x792523);
    cyl(5.42,6.06,.036,0x462e26);
    b.tube([[x,y+5.37,z],[x,y+5.766,z]],u=>.501*(1-u)+.019,0xbd391e,8,6,24);
    for(let i=0;i<16;i++){
      let a=cos(tau*i/16),h=sin(tau*i/16);
      b.rod([x+.675*a,y+4.552,z+.675*h],[x+.675*a,y+4.962,z+.675*h],.016,0x3a3335,8,6)
       .rod([x+.429*a,y+4.769,z+.429*h],[x+.429*a,y+5.323,z+.429*h],.012,0x392732,8,6)
    }
    b.tube(Array.from({length:21},(_,i)=>[x+.676*cos(tau*i/20),y+4.93,z+.676*sin(tau*i/20)]),.022,0x322e31,8,38,7);
    b.egg([x+.27,y+5.045,z+.315],[.129,.117,.122],0xfff29e,10,9,11);
    for(let j=0;j<3;j++)b.egg([x+.287,y+1.1+j*1.11,z+.596-j*.071],[.11,.174,.042],0x352c2c,8,10,8);
    for(let j=0;j<9;j++)cypress(-27.16-rand()*2.03,.611,-32.26+rand()*2,1.17+rand()*1.72);
    for(let j=0;j<25;j++){
      let a=rand();
      b.egg([-24.41-rand()*3.7,-.175,-31.277+1.268*a],[2.117,.934+a*.181,1.289],tint(0x544b41,.75+rand()*.42),8,8,12,a*.27-.16)
    }
    for(let i=0;i<3;i++)for(let j=0;j<14;j++){
      let x=36.29+j*1.22-i*.56,r=.97+.43*rand(),y=.424+i*.724+.286*sin(j*.614+i)+max(0,j-3)*.116;
      if(rand()<.3)cypress(x,y-1.06,-43-i*1.135,1.337+1.56*rand());
      else house(x,y-.274,-43-i*1.135,r,.747+.622*rand(),[0xefd5ab,0xc56649,0xe9dbc0,0xecdba9,0xf3b66f][(rand()*5)|0],0x9e452c)
    }
    b.commit(islands);
    for(let [x,z,r,d] of [[-10.1,-25,.77,-1],[.7,-29,.48,1],[3,-30,.7,-1],[27,-21,.55,1],[32,-27,.408,-1],[13,-40,.613,1]]){
      const boat=group(islands,x,0,z),p=new Plot;
      boat.scale.setScalar(r);
      p.loft([[-1,.169,0,.001,.001],[-.78,.061,0,.154,.192],[-.27,.035,0,.184,.272],[.42,.035,0,.182,.228],[.93,.246,0,.001,.001]],0x603928,8,16,8)
       .rod([0,.109,0],[0,2.511,0],.016,0x47332c,8,7)
       .grid(14,8,(u,w)=>[u*(1-w)*d,.37+w*2.097+.079*u,.236*sin(u*PI)*(1.-w)],0xfff4da,8)
       .grid(14,8,(u,w)=>[-(.045+.683*u)*(1-w)*d,.315+w*1.74+.103*u,.138*sin(u*PI)*(1.-w)],0xffe6bd,8)
       .grid(4,1,(u,w)=>[.392*u*d,2.462+.052*sin(u*5.55)-.143*w,0],0xdf4627,8);
      p.commit(boat);boats.push({boat,x,d})
    }
    for(let [x,y,z,r] of [[-18.6,4.59,-21,.86],[-20.6,5.65,-22,.55],[-19.9,5.2,-23,.71],[-1.5,5.13,-15,.48],[-3,5.62,-15,.37],[22.4,4.49,-20,.75],[20.6,3.86,-18,.64],[19.7,4.63,-19,.82],[37,5.8,-23,.9]]){
      const gull=group(islands,x,y,z);gull.scale.setScalar(r);
      const q=new Plot;
      q.egg([0,0,0],[.246,.076,.07],0xfff6dc,8,8,12)
       .rod([.17,0,0],[.292,.014,0],.033,0xd68c42,8,6)
       .rod([-.17,0,0],[-.328,.055,0],.042,0x272634,8,7);
      q.commit(gull);
      let wings=[];
      for(let d of [-1,1]){
        let p=new Plot,o=group(gull);
        p.grid(13,4,(u,w)=>[-.23*u*u+.18*(w-.5)*(1.-u**4),.185*sin(PI*u)+.042*sin(w*PI)-.138*u,.821*u*d],u=>u<.8?0xdbd5bc:0x35313a,8);p.commit(o);wings.push(o)
      }
      kites.push({gull,wings,x,y,z,r})
    }
  }
  function updateFar(t,d){
    islands.position.x=-d;
    for(let {boat,x,d} of boats){
      boat.position.x=x+.329*d*t;boat.position.y=.047*sin(t*4.8+x);boat.rotation.z=.037*sin(t*3.75+x)-.073*d
    }
    for(let {gull,wings,x,y,z,r} of kites){
      gull.position.x=x+t*2.01;gull.position.y=y+.205*sin(2*t+x);gull.position.z=z-.625*t;
      gull.rotation.y=.758+.273*sin(t+x);
      gull.rotation.z=.136*cos(2*t+x);
      const flap=.07+.53*sin(9*t+2*x)*(.59+.41*sin(t*3+x))+.21*sin(t*1.5+x);
      wings[0].rotation.x=flap;wings[1].rotation.x=-flap
    }
  }

  // Depth-based contact shading and a very shallow halo on luminous edges.
  // The matte for the sea and cliffs is sampled on the far side of our focus
  // plane so the rider never picks up a ghost image of the shore.
  const mainRT=new T.WebGLRenderTarget(width,height,{samples:4,depthTexture:new T.DepthTexture(width,height,T.UnsignedIntType)});
  const aoRT=new T.WebGLRenderTarget(Math.floor(width*.667),Math.floor(height*.667),{depthBuffer:false});
  const glowRT=new T.WebGLRenderTarget(Math.floor(width*.25),Math.floor(height*.25),{depthBuffer:false});
  uniform('screenCol',mainRT.texture);uniform('screenZ',mainRT.depthTexture);uniform('screenAO',aoRT.texture);uniform('screenGlow',glowRT.texture);
  uniform('focusZ',7.62);uniform('projectedSun',new T.Vector3);
  const postScene=new T.Scene,postCam=new T.OrthographicCamera(-1,1,1,-1,.1,2),quad=new T.Mesh(new T.PlaneGeometry(2,2),null);
  quad.frustumCulled=false;postScene.add(quad);
  function post(body){
    return shader(`
      varying vec2 st;
      void main(){st=uv;gl_Position=vec4(position.xy,0.,1.);}
    `,`
      varying vec2 st;
      uniform sampler2D screenCol,screenZ,screenAO,screenGlow;
      uniform float focusZ;
      uniform vec3 projectedSun;
      float z(vec2 st){return .3*230./(230.-texture2D(screenZ,st).x*229.7);}
      vec3 col(vec2 p){return texture2D(screenCol,p).rgb;}
      float hash(vec2 p){return fract(52.982*fract(dot(p,vec2(.06711056,.00583715))));}
      vec2 disk(int i,float a){float t=float(i)*2.39996+a;return vec2(cos(t),sin(t));}
      `+body,{depthWrite:false,depthTest:false})
  }
  const aoPass=post(`
    void main(){
      vec2 px=1./uResolution;
      float depth=z(st);
      if(depth>13.){gl_FragColor=vec4(1.);return;}
      float size=depth*.42511/uResolution.y;
      float l=z(st-px*vec2(1.,0.))-depth,r=depth-z(st+px*vec2(1.,0.));
      float b=z(st-px*vec2(0.,1.))-depth,t=depth-z(st+px*vec2(0.,1.));
      vec2 g=vec2(abs(l)<abs(r)?l:r,abs(b)<abs(t)?b:t);
      vec3 N=normalize(vec3(-g,size));
      float phase=hash(gl_FragCoord.xy)*6.283;
      float occ=0.;
      for(int i=0;i<26;i++){
        float f=(float(i)+.6)/26.;
        vec2 off=(1.6+(.205/size)*f*f)*disk(i,phase);
        float q=depth-z(st+off*px);
        vec3 w=vec3(size*off,q);
        float d=length(w);
        float a=dot(w,N)/max(.0001,d);
        occ+=smoothstep(.075,.868,a)*(1.-smoothstep(.008,.235,d));
      }
      gl_FragColor=vec4(vec3(1.-min(.511,occ*.076)),1.);
    }`);
  const lightPass=post(`
    void main(){
      vec2 px=1./uResolution;
      vec3 c=vec3(0.);
      for(int i=0;i<12;i++){
        vec3 v=col(st+disk(i,0.)*(.8+float(i)*.38)*px);
        c+=v*smoothstep(.813,1.,dot(v,vec3(.34,.53,.13)));
      }
      gl_FragColor=vec4(c/12.,1.);
    }`);
  const finish=post(`
    void main(){
      float d=z(st),f=abs(d-focusZ),j=hash(gl_FragCoord.xy);
      vec2 px=1./uResolution;
      vec3 c=col(st);
      if(d>focusZ+2.01){
        float dof=1.-exp(-.047*max(0.,f-1.821));
        float r=.00229*uResolution.y*dof;
        float w=1.;
        for(int i=0;i<16;i++){
          vec2 u=st+px*r*disk(i,j*6.28)*sqrt((float(i)+.47)/16.);
          float q=smoothstep(focusZ+1.3,focusZ+2.41,z(u));
          c+=q*col(u);w+=q;
        }
        c/=w;
      }else{
        float occ=0.,samples=0.;
        for(int i=0;i<11;i++){
          vec2 p=st+disk(i,1.53)*px*(.52+.246*float(i));
          float w=1.-smoothstep(.023,.069,abs(d-z(p)));
          occ+=w*texture2D(screenAO,p).x;samples+=w;
        }
        float a=samples<.001?1.:occ/samples;
        c*=1.-vec3(.94,1.,1.02)*(1.-a);
      }
      vec3 glow=vec3(0.);
      for(int i=0;i<17;i++){
        float f=(float(i)+.57)/17.;
        vec2 o=disk(i,j*6.28)*vec2(.5625,1.);
        glow+=texture2D(screenGlow,st+o*(.0012+.030*f*f)).rgb;
      }
      c+=(1.-c)*glow*(vec3(.245,.199,.148)/17.);
      vec2 u=(st-.5)*vec2(1.778,1.),sun=(st-projectedSun.xy)*vec2(1.778,1.);
      float h=exp(-8.*length(sun));
      c+=vec3(1.,.743,.398)*.085*h;
      float vig=dot(u,u);
      c=(c-.5)*1.108+.505;
      c.r+=.012*c.g;c.g+=.006;
      c+=vec3(-.019,.009,.036)*pow(clamp(1.-c.b,0.,1.),1.86);
      c*=1.-.108*vig+.02;
      c+=(j-.5)*.009;
      gl_FragColor=vec4(c,1.);
    }`);
  function pass(target,material){
    quad.material=material;renderer.setRenderTarget(target);renderer.render(postScene,postCam)
  }
  sunCam.position.set(-4.6,7.9,-7.7);sunCam.lookAt(0,1.7,0);sunCam.updateMatrixWorld(true);
  U.uLight.value.multiplyMatrices(sunCam.projectionMatrix,sunCam.matrixWorldInverse);
  function draw(){
    for(let q of sweepMeshes)q.visible=false;
    renderer.setRenderTarget(shadowRT);coast.visible=false;scene.overrideMaterial=depth;renderer.render(scene,sunCam);scene.overrideMaterial=null;coast.visible=true;
    for(let q of sweepMeshes)q.visible=true;
    renderer.setRenderTarget(mainRT);renderer.render(scene,cam);
    U.projectedSun.value.copy(cam.position).add(U.uSun.value).project(cam).multiplyScalar(.5).addScalar(.5);
    pass(aoRT,aoPass);pass(glowRT,lightPass);pass(null,finish)
  }
  return function(t){
    const th=2.58+4.28*t+.075*sin(8.56*t)-.725*ease(2.713,3.89,t)+.26*ease(4.35,5.55,t);
    const dist=R*gear*(th-2.58);
    U.uTime.value=t;U.uDistance.value=dist;
    U.uShutter.value=1.+.15*cos(8.56*t)-.208*bell(t,3.302,.432)+.071*bell(t,4.95,.41);
    let wave=ease(2.86,3.20,t)*(1.-ease(4.38,5.24,t)),startle=bell(t,3.343,.295);
    let ruff=bell(t,3.263,.32)+wave*.235+.18*bell(t,4.205,.47),pride=ease(4.82,5.53,t),pulse=sin(th*2-.78);
    wheels[0].rotation.z=wheels[1].rotation.z=cog.rotation.z=-gear*th;rings.rotation.z=-th;
    chain(th);
    bike.rotation.x=.031*sin(th)-.091*bell(t,3.214,.21)+.067*bell(t,3.892,.31)-.052*bell(t,4.415,.256);
    const lift=.013*pulse+.043*startle+.027*pride;
    trunk.position.set(.013*cos(th),lift,0);
    trunk.rotation.x=.031*sin(th+.35)+.071*bell(t,3.342,.165)-.045*bell(t,3.947,.25);
    legs(t,th,lift);wings(t,ruff);
    let lean=-.156*startle-.077*pride+.032*cos(th-.44)+.06*bell(t,1.63,.46),bob=.016*sin(2*th-.46)+.06*startle+.048*pride;
    let blink=bell(t,.82,.063)+bell(t,2.19,.071)+bell(t,3.115,.079)+bell(t,4.679,.086)+bell(t,5.75,.068);
    neck(t,0,lean,bob,ruff);
    head.position.set(.273+lean,2.389+bob,0);
    head.rotation.order='YXZ';
    head.rotation.z=-.047+.025*sin(2*th-.91)-.056*bell(t,1.7,.38)+.149*startle-.082*bell(t,3.798,.226)+.246*pride;
    head.rotation.y=-.074-.239*bell(t,1.01,.482)+.147*bell(t,2.698,.373)-.193*bell(t,3.634,.427);
    head.rotation.x=.038*sin(th)-.074*startle;
    expression(t,.63-.985*bell(t,1.063,.26)-1.44*bell(t,2.95,.187),-.51+.44*pride+.856*startle,.001+.152*bell(t,3.372,.149),.079*sin(2*th-1.78)+.315*bell(t,3.468,.16)-.09*pride,ruff,startle,min(1,blink));
    updateFar(t,dist);updateWave(t,dist);
    const wide=ease(2.395,3.695,t)*(1.-ease(4.718,5.51,t));
    const theta=.348*(1-ease(-.138,3.93,t))+.027+.025*sin(t*1.1),range=7.76+.184*ease(.01,1.79,t)+2.094*wide+.196*bell(t,4.225,.227);
    const target=v(.116-.203*wide,1.461+.047*pride+.414*wide+.046*bell(t,4.225,.227),.034);
    cam.position.set(target.x+sin(theta)*range,1.502+.166*(1-ease(0.,2.,t))+.058*sin(1.33*t)+.244*wide,target.z+cos(theta)*range);cam.lookAt(target);U.focusZ.value=range;
    draw();
  };
}
