// Monsoon Matinee
// Distances in metres. +Z comes towards the audience. Water is the y=0 mirror.
function setup(THREE, renderer, width, height, final) {
  "use strict";
  const T=THREE, V=T.Vector3, PI=Math.PI, tau=2*PI, {sin,cos,pow,sqrt,abs,exp,max,min}=Math;
  let seed=718667;
  function random(){ seed=(Math.imul(1664525,seed)+1013904223)>>>0;return seed/4294967296 }
  const r=(a,b)=>a+(b-a)*random(), choice=a=>a[Math.floor(random()*a.length)];
  const add=(a,b)=>[a[0]+b[0],a[1]+b[1],a[2]+b[2]], sub=(a,b)=>[a[0]-b[0],a[1]-b[1],a[2]-b[2]],
    mul=(a,k)=>[a[0]*k,a[1]*k,a[2]*k], lerp=(a,b,t)=>add(mul(a,1-t),mul(b,t)),
    norm=a=>mul(a,1/(Math.hypot(...a)||1)), cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
  const range=(n,f)=>Array.from({length:n},(_,i)=>f(i/(n-1),i));
  const color=h=>[h>>16&255,h>>8&255,h&255].map(v=>pow(v/255,2.2));
  const scene=new T.Scene(), camera=new T.PerspectiveCamera(49,width/height,.025,200), mirror=camera.clone();
  const group=(parent=scene)=>{let o=new T.Group();parent.add(o);return o};
  const textureBytes=Uint8Array.from({length:256*256*4},()=>Math.floor(random()*256));
  const noiseTexture=new T.DataTexture(textureBytes,256,256);
  noiseTexture.wrapS=noiseTexture.wrapT=T.RepeatWrapping;
  noiseTexture.minFilter=T.LinearMipmapLinearFilter;noiseTexture.magFilter=T.LinearFilter;
  noiseTexture.generateMipmaps=true;noiseTexture.needsUpdate=true;
  const U={seconds:{value:0}, car:{value:new V()}, lamp:{value:new V()}, heading:{value:new V()}, mirrorVP:{value:new T.Matrix4()}, grainMap:{value:noiseTexture}, resolution:{value:new T.Vector2(width,height)}, reflected:{value:null}};
  const common=`
    uniform sampler2D grainMap;
    uniform vec3 car, lamp, heading;
    uniform float seconds;
    uniform vec2 resolution;
    float sat(float a) {return clamp(a,0.,1.);}
    float sq(float a){return a*a;}
    vec4 tex(vec2 p){return texture(grainMap,(p+.5)/256.);}
    float noise(vec2 p){return tex(p).r;}
    vec3 sky(vec3 v){
      float m=pow(sat(v.y*1.4),.61);
      return mix(vec3(.245,.448,.596),vec3(.032,.083,.183),m)+
             vec3(.023,.04,.061)*exp(-5.*abs(v.x+.16));
    }
    vec3 air(vec3 col, vec3 p) {
      vec3 d=p-cameraPosition;
      float l=length(d);
      float f=1.-exp(-.016*l*(.19+.020*l));
      return mix(col,mix(vec3(.085,.201,.315),sky(normalize(d)),smoothstep(24.,112.,l)),f);
    }
    float cinema(vec3 p) {
      return exp(-.56*abs(p.x-5.7)-.40*max(abs(p.z+13.)-4.5,0.)-.65*abs(p.y-2.4));
    }
    float stalls(vec3 p) {
      return exp(-.65*abs(p.x+4.35)-.48*max(abs(p.z+14.)-8.,0.)-.83*abs(p.y-1.7))
        *(.28+.72*sq(.5+.5*cos((p.z+6.8)*1.74)));
    }
    float cone(vec3 p) {
      vec3 d=p-lamp; float f=dot(d,heading);
      vec3 o=d-heading*f; o.y+=.155*f;
      return smoothstep(-.07,.15,f)*exp(-dot(o,o)/(.06+.123*f*f))/(1.+.24*f*f);
    }
    vec3 env(vec3 p,vec3 v, float k) {
      vec3 col=sky(v) * mix(.28,.97,smoothstep(-.5,.1,v.y));
      float right=(5.2-p.x)/max(.005,v.x); vec2 q=p.yz+right*v.yz;
      float a=smoothstep(0.,.22,v.x)*(1.-smoothstep(5.,11.,abs(q.y+13.5)));
      float band=1.-smoothstep(.05,.08+k*1.48,abs(q.x-3.1));
      float red=1.-smoothstep(.02,.08+k*.88,abs(q.x-3.78));
      col+=a*(vec3(3.4,1.6,.36)*band +vec3(2.4,.25,.068)*red+
        vec3(1.6,.70,.20)*smoothstep(0.,.42,q.x)*(1.-smoothstep(2.1,3.0,q.x))*(.52+.48*cos(q.y*4.)));
      float left=(p.x+4.2)/max(.005,-v.x);q=p.yz+left*v.yz;
      col+=vec3(1.9,.76,.19)*smoothstep(0.,.19,-v.x)*exp(-sq((q.x-1.94)/(.23+.89*k)))*(.66+.34*sin(q.y*2.8));
      col+=vec3(.43,.67,.8)*exp(-sq((v.y-.2)/(.02+.12*k)));
      return col;
    }
  `;
  const surfaceVert=`
    attribute vec3 albedo, finish;
    varying vec3 w,n,c,m,local;
    void main(){
      local=position;
      w=(modelMatrix*vec4(position,1.)).xyz;
      n=normalize(mat3(modelMatrix)*normal); c=albedo; m=finish;
      gl_Position=projectionMatrix*viewMatrix*vec4(w,1.);
    }`;
  const surfaceFrag=common+`
    varying vec3 w,n,c,m,local;
    vec3 surface(vec3 N,vec3 eye) {
      vec3 p=w; float g=m.x, emit=m.y;
      vec3 base=c;
      vec2 uv=vec2(local.x+.73*local.z,local.y+.64*local.z);
      vec4 low=tex(uv*vec2(5.,2.));
      vec4 fine=tex(uv*vec2(110.,112.));
      if(m.z>0.5 && m.z<1.5){ // damp plaster and concrete
        float stain=tex(uv*vec2(12.,.56)).b;
        base*=.56+.26*fine.r+.29*low.g+.22*stain;
        base*=1.-.39*smoothstep(.57,.8,.46*stain+.54*low.r);
        N=normalize(N+(fine.rgb-.5)*.052);
      } else if(m.z>1.5 && m.z<2.5){ // rain beading on enamel
        float beads=smoothstep(.59,.81,tex(uv*vec2(170.,132.)).b);
        N=normalize(N+(fine.rgb-.5)*(.015+beads*.19)); g+=.19*beads;
      } else if(m.z>2.5 && m.z<3.5){ // canvas
        base*=.66+.27*low.b+.22*fine.g;
        N=normalize(N+(low.gbr-.5)*.073);
      } else if(m.z>3.5 && m.z<4.5){ // oxidised steel
        base*=.7+.39*fine.r; g*=.87+.18*low.b;
      }
      vec3 R=reflect(-eye,N);
      float F=pow(1.-sat(dot(N,eye)),4.);
      vec3 sun=normalize(vec3(-.29,.83,-.51));
      vec3 irradiance=vec3(.114,.215,.368)*(.76+.5*N.y)
             +vec3(.25,.42,.64)*max(dot(N,sun),0.);
      float C=cinema(p), S=stalls(p);
      irradiance+=C*vec3(4.15,1.66,.50)*(.61+.42*dot(N,normalize(vec3(5.3-p.x,2.93-p.y,.32))));
      irradiance+=S*vec3(4.8,2.4,.88)*(.66+.42*dot(N,normalize(vec3(-4.3-p.x,2.09-p.y,.12))));
      irradiance+=vec3(4.9,3.35,1.56)*max(0.,dot(N,-heading))*cone(p);
      // Cool frontal bounce and red rim on the moving taxi.
      if(m.z>4.5 || (m.z>1.5 && m.z<2.5)){
         irradiance+=vec3(.23,.34,.46)*(.58+.43*N.z);
         irradiance+=vec3(.88,.23,.047)*max(0.,N.x)*exp(-.14*abs(p.z+11.));
         irradiance+=vec3(.55,.32,.12)*max(0.,-N.x)*exp(-.1*abs(p.z+9.));
      }
      float lowerOcclusion=.52+.48*smoothstep(.02,.45,p.y);
      vec3 col=base*irradiance*(emit>.001?.20:lowerOcclusion);
      if(g>.001) {
        vec3 E=env(p,R,1.-clamp(g,0.,1.));
        col+=E*g*(.26+.68*F+.49*smoothstep(.7,.99,g));
        col+=g*pow(sat(dot(R,sun)),110.)*vec3(.6,1.15,1.85);
      }
      if(m.z>5.5 && m.z<6.5){
          float phase=3.14159265*2.*(local.x*.31+local.z*.38-seconds*1.72);
          emit*=.018+1.54*smoothstep(-.06,.68,cos(phase));
      }
      col+=base*emit;
      return air(col,p);
    }
    void main(){
      vec3 eye=normalize(cameraPosition-w),N=normalize(n);
      N=dot(N,eye)<0.?-N:N;
      gl_FragColor=vec4(surface(N,eye),1.);
    }`;
  const solid=new T.ShaderMaterial({uniforms:U,side:T.DoubleSide,vertexShader:surfaceVert,fragmentShader:surfaceFrag});
  // Material channels are base colour, wet specular, radiance and surface family.
  const mat=(h,g=.02,e=0,k=0)=>[...color(h),g,e,k], wall=(h,g=.026)=>mat(h,g,0,1), cloth=h=>mat(h,.023,0,3), paint=(h,g=.18)=>mat(h,g,0,2), luminous=(h,e=2)=>mat(h,.02,e);
  const brass=mat(0xc77c34,.37),bronze=mat(0x76412a,.22,0,4), steel=mat(0x567181,.42,0,4),chrome=mat(0x758895,.88), ebony=paint(0x101a22,.115), rubber=mat(0x0b1117,.045),wood=wall(0x703628,.035),iron=mat(0x162936,.087,0,4);
  // Tiny indexed mesh builder. The separate batches are rigid bodies.
  let P=[],N=[],C=[],M=[],I=[];
  function vert(p,n,m){
    let i=P.length/3;
    P.push(...p);N.push(...(Math.hypot(...n)>.0001?n:[0,0,1]));C.push(m[0],m[1],m[2]);M.push(m[3],m[4],m[5]);return i;
  }
  function face(a,b,c,d,m) {
    let n=norm(cross(sub(b,a),sub(c,a))),i=vert(a,n,m);
    vert(b,n,m);vert(c,n,m);I.push(i,i+1,i+2);
    if(d){vert(d,n,m);I.push(i,i+2,i+3)}
  }
  function flush(parent=scene,material=solid){
    if(!P.length)return;
    let geo=new T.BufferGeometry();
    for(let [name,data]of Object.entries({position:P,normal:N,albedo:C,finish:M}))geo.setAttribute(name,new T.Float32BufferAttribute(data,3));
    geo.setIndex(I);let mesh=new T.Mesh(geo,material);
    parent.add(mesh); P=[];N=[];C=[];M=[];I=[];return mesh;
  }
  function grid(u,v,fn,m,normal){
    const base=P.length/3,at=(i,j)=>fn(i/u,j/v);
    for(let i=0;i<=u;i++)for(let j=0;j<=v;j++){
      let k=vert(at(i,j), normal?normal(i/u,j/v):norm(cross(
        sub(at(min(u,i+1),j),at(max(0,i-1),j)),sub(at(i,min(v,j+1)),at(i,max(0,j-1))))),m);
      if(i&&j)I.push(k-v-2,k-1,k,k-v-2,k,k-v-1);
    }
  }
  function box(x,y,z,w,h,d,m,ang=0) {
    let dx=[w/2*cos(ang),0,-w/2*sin(ang)],dy=[0,h/2,0],dz=[d/2*sin(ang),0,d/2*cos(ang)];
    const p=(i,j,k)=>add([x,y,z],add(mul(dx,i),add(mul(dy,j),mul(dz,k))));
    for(let s of [-1,1]){
      face(p(s,-1,-1),p(s,1,-1),p(s,1,1),p(s,-1,1),m);
      face(p(-1,s,-1),p(1,s,-1),p(1,s,1),p(-1,s,1),m);
      face(p(-1,-1,s),p(1,-1,s),p(1,1,s),p(-1,1,s),m);
    }
  }
  function orb(x,y,z,a,b,d,m,k=12,l=8){
    const v=(u,t)=>[cos(u*tau)*sin(t*PI),cos(t*PI),sin(u*tau)*sin(t*PI)];
    grid(k,l,(u,t)=>{const [i,j,h]=v(u,t);return [x+a*i,y+b*j,z+d*h]},m,
             (u,t)=>{const [i,j,h]=v(u,t);return norm([i/a,j/b,h/d])});
  }
  function rod(a,b,radius,m,k=8,R=radius,caps=true){
    let z=norm(sub(b,a)),x=norm(cross(z,abs(z[1])<.95?[0,1,0]:[1,0,0])),y=cross(z,x);
    let q=(u)=>add(mul(x,cos(u*tau)),mul(y,sin(u*tau)));
    const at=(u,t)=>add(lerp(a,b,t),mul(q(u),radius+(R-radius)*t));
    grid(k,1,at,m,(u,t)=>norm(add(q(u),mul(z,(radius-R)/Math.hypot(...sub(b,a))))));
    if(caps){
      for(let j=0;j<2;j++){
        let i=vert(j?b:a,z,m);
        for(let h=0;h<=k;h++){vert(at(h/k,j),z,m);if(h)I.push(i,i+h,i+h+1)}
      }
    }
  }
  function hose(path,radius,m,k=7){
    let last=0,x=null;
    for(let i=0;i<path.length;i++){
      let z=norm(sub(path[min(path.length-1,i+1)],path[max(0,i-1)]));
      x=x?norm(sub(x,mul(z,x[0]*z[0]+x[1]*z[1]+x[2]*z[2]))):norm(cross(z,abs(z[1])<.92?[0,1,0]:[1,0,0]));
      let y=cross(z,x),start=P.length/3;
      for(let j=0;j<=k;j++){
        let n=add(mul(x,cos(tau*j/k)),mul(y,sin(tau*j/k)));
        let v=vert(add(path[i],mul(n,radius)),n,m);
        if(i&&j)I.push(last+j-1,last+j,v,last+j-1,v,v-1);
      }last=start;
    }
  }
  const line=(a,b,w,m,k=6)=>rod(a,b,w,m,k,w,false);
  const curve=(n,fn,w,m,k=7)=>hose(range(n,fn),w,m,k);
  const skyMesh=new T.Mesh(new T.SphereGeometry(135,36,20),new T.ShaderMaterial({uniforms:U,side:T.BackSide,depthWrite:false,vertexShader:`varying vec3 wp;void main(){wp=position;gl_Position=projectionMatrix*viewMatrix*vec4(position,1.);}`,fragmentShader:common+`varying vec3 wp;void main(){vec3 v=normalize(wp-cameraPosition);gl_FragColor=vec4(sky(v)*(.86+.14*noise(v.xy*6.)),1.);}`}));
  skyMesh.renderOrder=-30;scene.add(skyMesh);

  function glowBatch(parent=scene) {
    const pos=[],uv=[],cols=[],idx=[],prop=[];
    const put=(p,s,h,a=.5,pulse=0,aspect=1)=>{
      const col=color(h), i=pos.length/3;
      for(let j=0;j<4;j++){
        pos.push(...p);uv.push(j===0||j===3?-1:1,j<2?-1:1);cols.push(...mul(col,a));prop.push(s,pulse,aspect);
      } idx.push(i,i+1,i+2,i,i+2,i+3);
    };
    put.end=()=>{
      const geo=new T.BufferGeometry();
      for(let [name,data,k]of [['position',pos,3],['coord',uv,2],['radiance',cols,3],['props',prop,3]])geo.setAttribute(name,new T.Float32BufferAttribute(data,k));
      geo.setIndex(idx);
      const obj=new T.Mesh(geo,new T.ShaderMaterial({uniforms:U,transparent:true,depthWrite:false,blending:T.AdditiveBlending,side:T.DoubleSide,forceSinglePass:true,vertexShader:`
      attribute vec2 coord;attribute vec3 radiance,props; varying vec2 v; varying vec3 c;
      uniform float seconds;
      void main(){
        vec4 p=modelViewMatrix*vec4(position,1.);
        v=coord;c=radiance*exp(-.024*length(p.xyz));
        if(props.y>0.)c*=.04+1.7*smoothstep(-.06,.68,cos(6.2831853*(position.x*.31+position.z*.38-seconds*1.72)));
        p.xy+=coord*props.x*vec2(1.,props.z); p.z+=min(props.x*.16,.19);
        gl_Position=projectionMatrix*p;
      }`,fragmentShader:`
        varying vec2 v; varying vec3 c;void main(){
          float d=dot(v,v);float a=max(0.,1.-d);
          gl_FragColor=vec4(c*(a*a/(1.+10.*d)+.44*exp(-56.*d)),1.);
        }`}));
      obj.frustumCulled=false;obj.renderOrder=8;parent.add(obj);
    };return put;
  }
  const glow=glowBatch();
  // The theatre. A long streamline bullnose, ribbed soffit, brass lozenges,
  // chasers, neon lips, and a sculpted sunrise over a lotus.
  const neon=luminous(0xff5226,4.6), amber=luminous(0xffb04c,2.8),ivory=luminous(0xffdc95,3.1),
    chaser=mat(0xffa934,.028,6.4,6), jade=paint(0x0a4544,.075), granite=wall(0x1d3946,.12), cream=wall(0xe4b574),
    gold=mat(0xeb9a37,.29,.31), goldLight=mat(0xffb64a,.18,1.8),decoRed=paint(0x8d2119,.16);
  const R=3.2, X=7.18,Z=-10.38,L=5.9,A=R*PI*.5;
  function arc(s,h=0,k=0) {
    let a=max(0,min(PI*.5,s/R))+max(0,(s-A-L)/R);
    return [X-(R+k)*sin(a),h,Z+(R+k)*cos(a)-min(L,max(0,s-A))];
  }
  const total=2*A+L;
  function fascia(h0,h1,o0,o1,m,a=0,b=total,steps=106){
    grid(steps,1,(u,t)=>arc(a+(b-a)*u,h0+t*(h1-h0),o0+t*(o1-o0)),m)
  }
  fascia(2.96,4.08,0,0,jade);
  for(let [y,h,k,m] of [[2.91,.11,.076,bronze],[2.945,.035,.126,neon],[3.01,.05,.10,gold],[3.16,.035,.073,gold],[3.225,.026,.05,amber],[3.74,.026,.058,amber],[3.802,.035,.081,gold],[3.98,.08,.09,bronze],[4.02,.047,.128,neon],[4.12,.086,.118,gold],[4.21,.049,.064,neon]]) {
    fascia(y,y+h,k,k,m);fascia(y,y,.0,k,m);fascia(y+h,y+h,k,0,m);
  }
  fascia(3.26,3.735,.011,.011,decoRed);
  for(let i=0;i<50;i++){
    let s=total*(i+.5)/50, w=.146;
    const diamond=[arc(s,3.295,.032),arc(s+w,3.49,.032),arc(s,3.695,.032),arc(s-w,3.49,.032)];
    face(...diamond,jade);
    hose([...diamond,diamond[0]],.013,brass,5);
    orb(...arc(s,3.49,.055),.036,.048,.036,goldLight,7,4);
  }
  for(let i=0;i<116;i++) for(let y of [3.105,3.91]){
    let s=total*(i+.5)/116, p=arc(s,y,.085);
    orb(...arc(s,y,.025),.060,.059,.060,brass,8,4);
    orb(...p,.040,.040,.040,chaser,8,6);
    glow(arc(s,y,.137),.276,0xff8f29,.85,1);
  }
  for(let j=0;j<12;j++){
    let k=-.252*j;
    fascia(2.917,2.917,k+.005,k-.249,j%2?bronze:wood);
    fascia(2.885,2.895,k-.018,k+.014,j%3===1?amber:brass);
    if(j===0||j===4||j===9)for(let i=0;i<Math.floor(75-j*3);i++){
      let s=total*(i+.5)/(75-j*3);
      orb(...arc(s,2.871,k-.1),.045,.042,.045,ivory,7,4);
      glow(arc(s,2.823,k-.1),.25,0xffac4e,.39);
    }
  }
  for(let s=.0;s<total;s+=.43)line(arc(s,2.895),arc(s,2.895,-3.05),.013,brass,5);
  // An ornamental fan, modelled as cut brass layers.
  function sunburst(s,y,scale,offset){
    const at=(x,h,d=.0)=>arc(s+scale*x,y+scale*h,offset+d);
    let point=(a,r,d=0)=>at(sin(a)*r,cos(a)*r,d);
    grid(48,1,(u,v)=>point(PI*(u-.5),1.22*v+.01,.01),jade);
    for(let i=-10;i<=10;i++){
      let a=i*.143;
      let len=1.12-.065*abs(i)% .12;
      face(point(a-.059,.39,.04),point(a-.029,len,.04),point(a+.029,len,.04), point(a+.059,.39,.04),i%2?goldLight:brass);
    }
    for(let [r,w,m] of [[1.246,.03,brass],[1.19,.024,neon],[.55,.036,amber],[.46,.034,brass]])curve(40,u=>point(PI*(u-.5),r,.06),w,m);
    grid(30,1,(u,v)=>point(PI*(u-.5),.45*v+.01,.07),amber);
    for(let i=0;i<=20;i++){
      let p=point((i/20-.5)*PI,1.298,.054);
      orb(...p,.032,.032,.032,chaser,7,4);glow(p,.216,0xff8526,.42,1);
    }
    for(let i=-3;i<=3;i++){
      const a=i*.364, length=.94-abs(i)*.062;
      const leaf=(u,v)=>at(length*cos(v*PI)*sin(a)+u*.145*sin(v*PI)*cos(a),
                                 length*cos(v*PI)*cos(a)-u*.145*sin(v*PI)*sin(a),.078+.12*(1.-abs(u)));
      grid(4,18,(u,v)=>leaf(u*2-1,v*.5),i%2?decoRed:gold);
      for(let hand of [-1,1])curve(14,t=>leaf(hand,t*.5),.016,ivory,6);
    }
    glow(at(0,.4,.25),1.04,0xff882a,.18);
  }
  sunburst(3.29,3.32,1.29,.21);
  sunburst(10.54,3.34,.83,.14);
  // Ticket hall, backlit glass with etched rays. Door jambs, footplates,
  // beveled risers, marble piers, copper grille and sconce fittings.
  box(9.43,1.5,-13.5,4.6,2.8,18,granite);
  for(let i=0;i<10;i++){
    let z=-6.58-1.66*i,x=7.0;
    box(x,1.54,z,.32,2.52,1.62,bronze);
    box(x-.174,1.58,z,.02,2.18,1.48,luminous(i%3===1?0xff9e48:0xffbf65,.92));
    for(let k=-1;k<=1;k++){
      box(x-.219,1.47,z+k*.7,.076,2.44,.064,brass);
      box(x-.238,1.66,z+k*.7,.046,2.17,.017,iron);
    }
    for(let h of [.47,.55,2.13,2.25,2.63])box(x-.224,h,z,.063,.045,1.58,bronze);
    for(let j=-3;j<=3;j++)
      line([x-.222,1.05,z],[x-.222,2.14,z+j*.212],.012,bronze,5);
    for(let side of [-1,1])rod([x-.3,.96,z+.126*side],[x-.3,1.44,z+.126*side],.027,brass);
    box(x-.29,1.59,z-.806,.64,2.74,.252,granite);
    for(let j=-1;j<=1;j++)box(x-.626,1.49,z-.806+.062*j,.042,2.53,.021,brass);
    box(x-.7,2.16,z-.8,.12,.68,.142,ivory);glow([x-.84,2.16,z-.8],.61,0xff9c39,.45);
    for(let h of [1.8,2.52])box(x-.72,h,z-.8,.21,.07,.204,brass);
  }
  for(let j=0;j<3;j++) {
    let x=5.24+j*.35;box(x+.94,.145+j*.074,-13.78,1.88,.126,15.4,granite);
    box(x-.004,.197+j*.074,-13.78,.046,.015,15.4,j===0?amber:brass);
  }
  for(let z of [-7.38,-11.13,-15.47,-19.03]){
    let x=5.88;
    rod([x,.29,z],[x,2.93,z],.155,granite,14,.132);
    for(let i=0;i<12;i++)line([x+.15*cos(i*PI/6),.41,z+.15*sin(i*PI/6)],[x+.135*cos(i*PI/6),2.65,z+.135*sin(i*PI/6)],.011,brass);
    for(let [h,w,d] of [[.36,.23,.14],[.48,.185,.05],[2.52,.166,.06],[2.66,.204,.12],[2.79,.249,.11],[2.88,.297,.06]]){
      rod([x,h-d/2,z],[x,h+d/2,z],w,h===2.79?amber:brass,16);
    }
  }
  // Tall, fluted theatre parapet and stepped crown.
  box(10.9,7.72,-13.5,7.87,9.9,18.3,cream);
  for(let j=0;j<11;j++){
    let z=-5.02-j*1.71,x=6.866;
    box(x,6.73,z,.27,6.75,1.23,wall(0x905441));
    for(let i=-2;i<=2;i++)box(x-.16,6.98,z+i*.215,.17,6.04,.076,cream);
    for(let h of [4.5,4.63,9.7,9.81])box(x-.14,h,z,.3,.053,1.55,bronze);
    box(x-.37,6.15,z+.83,.46,7.9,.407,cream);
    box(x-.605,6.52,z+.83,.050,4.93,.074,j%3?amber:neon);
  }
  for(let j=0;j<5;j++){
    let x=6.66-.34*j,d=4.-.64*j,h=11.+(4-j)*.83;
    box(x,4.14+h/2,-17.37,.45,h,d,cream);
    for(let s of [-1,1])box(x-.24,4.11+h/2,-17.37+s*(d/2-.12),.04,h,.07,j%2?neon:gold);
    box(x-.231,4.27+h,-17.37,.054,.072,d,neon);
  }
  flush();

  // The bazaar. Each run of cloth is sewn, sagged between spars and scalloped.
  const tarp=[0x9e1816,0x007b79,0xce6325,0x156175,0x922a22,0xc88b29,0x0b5b56];
  const fruitColors=[0xff7713,0xd22809,0xffcc0d,0x739f27,0xf99515,0xb62e13,0xe8ad09];
  const drips=[];
  function bazaar(i){
    const z=-6.84-3.61*i,x=-3.68-r(0,.4), y=2.23+r(-.11,.23), h=r(.63,1.19);
    let dye=tarp[i%tarp.length],cl=cloth(dye);
    let roof=(u,v)=>{
      let a=PI*v,fold=sin(a*20.5+.83*u), mid=sin(u*PI);
      return [x-2.58*u+.036*fold,y+h*u-.184*mid-.145*sin(a)+.035*fold-.056*abs(cos(a*5.)),z+1.803-v*3.606];
    };
    for(let k=0;k<10;k++){
      let stripe=(k===0||k===9||i===0&&k%3===2)?cloth(0xe4ab6c):cl;
      grid(10,7,(u,v)=>roof(u,(v+k)/10),stripe);
      grid(10,3,(u,v)=>add(roof(0,(k+u)/10),[.038*v,-v*(.126+.095*sin(u*PI)),.022*v]),stripe);
      curve(11,u=>add(roof(0,(k+u)/10),[.038,-(.125+.095*sin(u*PI)),.022]),.012,cloth(0xe6ab5d),5);
      drips.push(roof(0,(k+.54)/10));
    }
    line([x-.11,y-.06,z+1.78],[x-.11,y-.06,z-1.78],.036,iron);
    for(let s of [-1,1]){
      let a=[x-.053,.15,z+s*1.763],b=[x-.053,y,z+s*1.763];
      rod(a,b,.034,wood);line(b,[-6.2,y+h,z+s*1.763],.038,wood);
      line(add(a,[0,1.38,0]),[-5.06,y+.3,z+s*1.763],.025,wood);
      for(let t of [.2,.61,1.39,y-.35])rod([a[0],t,a[2]],[a[0],t+.043,a[2]],.043,brass,7)
    }
    let bulb= i%3===1?0xc6f9ff:0xffb550;
    for(let dz of [-1.05,.25,1.38]){
      let h=y+r(-.45,-.18),p=[x-.54,h,z+dz];
      line(p,[x-.54,y+.37,z+dz],.009,iron);
      rod(add(p,[0,.161,0]),add(p,[0,.048,0]),.053,steel,10,.164);
      orb(...p,.061,.082,.061,luminous(bulb,6.5),8,5);glow(p,.56,bulb,.92);
      glow(p,1.18,bulb,.16);
    }
    // Hanging marigolds, woven baskets, crates of fruit and enamel price pans.
    for(let j=0;j<8;j++){
      let k=x-.22+r(-.12,.1),dz=z+1.46-.134*j, length=r(.19,.84);
      let a=add(roof(.03,(z+1.803-dz)/3.606),[-.1,.043,0]);
      let b=[k,a[1]-length,dz];
      line(a,b,.005,wood,4);
      for(let h=0;h<length;h+=.064){
        let p=lerp(b,a,h/length);orb(...p,.048,.052,.046,mat(h/length<.14?0xbd330d:0xff8509,.022),6,4);
      }
    }
    box(x-.77,.514,z,1.2,.74,3.35,wood);
    box(x-.162,.549,z,.067,.664,3.26,cloth(i%2?0xb35c0c:0x234b49));
    for(let j=0;j<4;j++){
      let dz=z+(j-1.5)*.807, dy=r(.83,.973);
      box(x-.58,dy-.034,dz,1.08,.166,.751,wall(0x91492b));
      for(let h of [-.084,.035])box(x-.035,dy+h,dz,.036,.047,.75,wall(0xb4804b));
      for(let s of [-1,1])box(x-.024,dy-.061,dz+s*.348,.047,.264,.048,wood);
      let f=fruitColors[(i*4+j)%fruitColors.length];
      for(let a=0;a<6;a++)for(let b=0;b<5;b++){
        let p=[x-.15-a*.14+r(-.015,.015),dy+.105+a*.029+.043*sin(.797*b),dz+(b-2)*.137+r(-.018,.02)];
        orb(...p,.081,.078,.075,mat(f,.095),7,4);
        if(a>0&&a<5&&b>0&&b<4)orb(...add(p,[.046,.122,.031]),.075,.078,.075,mat(f,.088),6,4);
      }
    }
    for(let j=0;j<4;j++){
      let dz=z+1.28-.265*j;
      rod([x+.13,.136,dz],[x+.13,.53,dz],.097,mat([0x307f86,0xae4f23,0xbd3724,0x427245][j],.27),12,.135);
      rod([x+.13,.502,dz],[x+.13,.552,dz],.141,bronze,12);
    }
  }
  for(let j=0;j<7;j++){bazaar(j);if(j%3===1)flush()}
  flush();
  // Stone kerbs reflected almost down to the eye, with iron drains and bollards.
  for(let s of [-1,1]){
    let x=s===1?4.15:-3.42;
    box(x+s*2.7,.035,-27,5.4,.174,54,wall(0x4b5151,.19));
    for(let j=0;j<54;j++){
      box(x,.056,-j-.50,.226,.159,.982,wall(j%2?0x7d6950:0x454139,.21));
      if(!(j%5))for(let k=0;k<10;k++)box(x-s*.123,.024,-j-.082-.084*k,.019,.045,.044,iron);
    }
  }
  for(let z of [-5.37,-6.9,-8.73,-10.56,-12.39,-14.22,-16.05,-17.88,-19.71]){
    let x=4.4;
    rod([x,.124,z],[x,.629,z],.059,iron,10,.043);
    for(let h of [.178,.247,.552,.629])rod([x,h-.022,z],[x,h+.022,z],.069,brass,10);
    orb(x,.667,z,.071,.071,.071,brass,9,6);
  }
  function palm(x,y,z,scale,count){
    for(let j=0;j<count;j++){
      let a=tau*j/count, length=scale*r(.43,1.0), h=scale*r(.32,.83),
          reach=u=>[x+cos(a)*u*length,y+h*(1.75*u-u*u*1.14),z+sin(a)*u*length],
          side=[-sin(a),0,cos(a)], leaf=mat(choice([0x164737,0x1b6651,0x758738,0x285e34]),.086);
      curve(9,reach,.008*scale,leaf,4);
      for(let k=2;k<=14;k++){
        let u=k/15,p=reach(u),q=reach((k+1.3)/15);
        for(let s of [-1,1]){
          let v=add(mul(side,s*length*(.14*sin(u*PI)+.042)),[0,-.069*scale,0]);
          face(p,q,add(reach(u+.18*(1-u)),v),null,leaf);
        }
      }
    }
  }
  for(let z of [-6.6,-10.2,-17.4,-20.9]){
    let x=5.62;
    rod([x,.273,z],[x,.865,z],.222,paint(0x83412e),16,.308);
    rod([x,.805,z],[x,.893,z],.322,brass,16);
    palm(x,.86,z,1.12,17)
  }
  // Side blocks, shop-house windows, shutter boxes, balconies.
  const houseColours=[0x937768,0x497778,0xc39c72,0x7a726b,0xa68c7e,0x4f696a,0xb26e4d];
  for(let s of [-1,1])for(let j=0;j<10;j++){
    let z=-6.37-j*6.65;
    if(s===1&&j<3)continue;
    let x=s*r(6.34,7.6),floors=2+Math.floor(r(0,4)),h=3.02*floors+.59;
    let stucco=wall(choice(houseColours));
    box(x+s*3.55,h/2,z,7.1,h,6.67,stucco);
    box(x,h,z,.57,.27,6.79,stucco);
    for(let k=0;k<floors;k++){
      let y=1.62+3.02*k;
      box(x-s*.21,y-1.27,z,.51,.127,6.78,stucco);
      for(let w=-1;w<=1;w++){
        let d=z+w*2.096,lit=random()<.36;
        let m=lit?luminous(choice([0xffb65c,0xbeebec,0xffce78]),r(.33,1.37)):mat(0x172832,.083);
        box(x-s*.036,y,d,.19,1.96,1.26,iron);
        box(x-s*.15,y,d,.054,1.79,1.055,m);
        box(x-s*.23,y,d,.102,1.83,.048,wood);
        for(let a of [-.54,.31,.77])box(x-s*.213,y+a,d,.096,.059,1.144,iron);
        if(lit)glow([x-s*.23,y,d],1.16,0xffb76b,.13);
        if(j<5)for(let q of [-1,1]){
          box(x-s*.167,y,d+.761*q,.108,1.95,.348,wood);
          for(let t=0;t<15;t++)box(x-s*.224,y-.81+t*.116,d+.761*q,.053,.035,.324,iron);
        }
      }
      if(j<6&&k>0){
        box(x-s*.546,y-1.18,z,1.29,.207,6.319,stucco);
        for(let a of [-1.,-.44,-.22])box(x-s*1.064,y+a,z,.079,.052,6.31,iron);
        for(let a=-3.1;a<3.2;a+=.201)box(x-s*1.066,y-.636,z+a,.044,.93,.04,iron);
        for(let w of [-1,1]){
          box(x-s*.444,y-.672,z+w*2.739,.557,.74,.594,wall(0x829797));
          for(let l=0;l<6;l++)box(x-s*.73,y-.91+l*.09,z+w*2.739,.032,.039,.532,iron);
        }
      }
    }
    if(j%3===0)flush();
  }
  for(let i=0;i<23;i++){
    let x=r(-40,43),z=r(-103,-60),h=r(4.7,36);
    box(x,h*.5,z,6,h,6,wall(0x537687));
    box(x,h,z,2.93,1.74,2.52,iron);
    line([x,h,z],[x,h+4.5,z],.15,steel);
    for(let a=1;a<h;a+=2.95)for(let k=-2;k<=2;k++)
      if(random()<.33&&abs(x+k)>3.3)box(x+k,a,z+3.047,.523,1.4,.078,luminous(0xffce96,1.4));
  }
  // The tangle of cables, transformer poles and wind-swept coconut crowns.
  for(let j=0;j<4;j++){
    let x=-3.58,z=-9.8-11*j,y=r(6.7,8.54);
    rod([x,.094,z],[x,y+.38,z],.094,wall(0x393538),10,.058);
    for(let h of [y,y-.68]){
      box(x,h,z,2.11,.107,.139,wood);
      for(let i=-2;i<=2;i++){
        let a=x+i*.468;
        rod([a,h,z],[a,h+.18,z],.044,iron);
        orb(a,h+.132,z,.086,.055,.086,steel,7,4);
        let dip=r(.51,1.54);
        curve(18,u=>[a,h+.113-4*dip*u*(1-u),z+5.48-11*(u+.5)],.012,iron,4);
      }
    }
    for(let i=0;i<4;i++){
      let d=r(1.2,3.6),dz=r(-6,4),a=r(.31,1.58)+(j===0?.89:0);
      curve(23,u=>[x+10.41*u,y-a-d*4*u*(1-u),z+dz*u],.012+r(0,.011),iron,5)
    }
    let p=[-4.75+1.04*j,y+3.13,z-3.1];
    curve(13,t=>[p[0]-.45*t+1.04*t*t,p[1]*(1-t),p[2]+1.67*t],.158,wall(0x312e22),7);
    palm(...p,4.52,15);
  }
  for(let i=0;i<4;i++){
    let p=[i%2?-3.13:3.08,4.48,-24.-i*7.66];
    rod([p[0],.147,p[2]],p,.067,iron);
    let q=add(p,[-Math.sign(p[0])*.96,-.08,0]);
    line(p,q,.043,steel);
    orb(...q,.23,.055,.118,luminous(0xf9edb0,4.7),10,5);
    glow(q,1.81,0xffc875,.89);
  }
  flush();

  // Black and turmeric three-wheeler. The chassis, steered wheel assembly,
  // sprung cab, wiper and rear tyres each get their own local transform.
  const taxi=group(), cab=group(taxi), fork=group(taxi), tyres=[];
  const yellow=paint(0xffb307,.147), lemon=paint(0xffc51b,.16), black=paint(0x080e15,.091),
    alcantara=mat(0x141a1e,.032,0,3), enamel=paint(0x16212b,.19), seat=mat(0x3d231d,.065,0,5);
  function wheel(parent,x,y,z){
    let g=group(parent);g.position.set(x,y,z);tyres.push(g);
    const at=(a,t)=>[.076*sin(t),(.181+.056*cos(t))*cos(a),(.181+.056*cos(t))*sin(a)];
    grid(48,20,(u,v)=>at(u*tau,v*tau),rubber,(u,v)=>[sin(v*tau),cos(v*tau)*cos(u*tau),cos(v*tau)*sin(u*tau)]);
    for(let j=0;j<40;j++){
      let a=j*tau/40;
      for(let k of [-1,1])line(at(a,0),at(a-.067,.846*k),.004,iron,4);
    }
    for(let [w,h,m]of [[.056,.156,steel],[.065,.135,iron],[.071,.104,bronze],[.08,.086,chrome],[.094,.061,steel],[.113,.025,iron]])
      rod([-w,0,0],[w,0,0],h,m,24);
    for(let k of [-1,1])for(let j=0;j<6;j++){
      let a=j*tau/6;rod([k*.067,.116*cos(a),.116*sin(a)],[k*.079,.116*cos(a),.116*sin(a)],.013,brass,6);
    }
    flush(g);
  }
  wheel(fork,0,.223,0);
  const fender=(u,v)=>{
    let a=-1.37+u*2.38, b=(v-.5)*2.42, len=.202+.097*cos(b);
    return [.121*sin(b),.224+len*cos(a),len*sin(a)];
  };
  grid(28,18,fender,black);
  for(let k of [0,1])curve(28,u=>fender(u,k),.009,chrome);
  for(let k of [.23,.77])curve(28,u=>fender(u,k),.004,yellow);
  curve(18,v=>fender(1,v),.009,chrome);
  for(let s of [-1,1]){
    rod([s*.111,.223,.0],[s*.113,.56,-.091],.027,steel);
    rod([s*.111,.223,.0],[s*.113,.407,-.048],.034,black);
    rod([s*.096,.228,.0],[s*.146,.228,.0],.034,chrome,8);
    hose([[s*.136,.227,0],[s*.142,.359,.125],[s*.11,.385,.181],[0,.381,.219]],.011,chrome);
    rod([s*.119,.29,.0],[s*.119,.47,-.06],.012,bronze);
  }
  flush(fork);
  for(let side of [-1,1])wheel(taxi,.56*side,.223,-1.91);
  box(0,.283,-1.297,1.092,.115,1.84,iron);
  rod([-.59,.224,-1.91],[.59,.224,-1.91],.052,iron);
  rod([0,.22,-.17],[0,.46,-.11],.063,iron);
  flush(taxi);
  function profile(y){
    const rows=[[.333,.411,-.213],[.423,.486,-.091],[.545,.528,.025],[.714,.579,.105],[.923,.628,.068],[1.065,.638,.025],[1.705,.597,-.112],[1.795,.592,-.122]];
    let i=1;while(i<rows.length-1&&rows[i][0]<y)i++;
    const a=rows[i-1],b=rows[i],u=(y-a[0])/(b[0]-a[0]);
    return [a[1]+u*(b[1]-a[1]),a[2]+u*(b[2]-a[2])];
  }
  function nose(u,y,extra=0) {
    const [w,z]=profile(y), a=(u-.5)*2.75;
    return [(w+extra)*sin(a),y,z+(.427+extra)*cos(a)-.427];
  }
  function band(y0,y1,m,d=.0){
    grid(44,10,(u,t)=>nose(u,y0+t*(y1-y0),d),m);
  }
  band(.333,1.111,black);
  for(let [a,b,m]of [[.385,.406,chrome],[.475,.489,brass],[.931,.968,yellow],[.979,.992,lemon],[1.034,1.076,yellow],[1.076,1.125,lemon],[1.663,1.788,yellow]])
    band(a,b,m,.008);
  for(let side of [-1,1]){
    grid(6,12,(u,t)=>nose(.5+side*(.413+.087*u),1.083+t*.612,.007),yellow);
    curve(15,t=>nose(.5+side*.497,.43+1.314*t,.013),.017,chrome);
    // Rolled side rail, footboard and rear body with pressed vents.
    let s=side;
    box(s*.598,.387,-1.345,.083,.163,1.972,black);
    box(s*.64,.413,-1.338,.031,.027,1.974,lemon);
    box(s*.602,.309,-1.182,.192,.048,1.462,chrome);
    line([s*.661,.347,-.416],[s*.661,.347,-2.33],.026,iron);
    box(s*.593,.666,-1.945,.105,.548,.968,black);
    box(s*.652,.884,-1.95,.017,.039,.981,yellow);
    box(s*.652,.941,-1.954,.016,.028,.982,chrome);
    for(let j=0;j<5;j++)box(s*.65,.62+j*.042,-2.179,.017,.017,.292,steel);
    curve(33,u=>[s*.652,.223+.316*sin(u*PI),-1.91+.319*cos(u*PI)],.041,black);
    curve(33,u=>[s*.677,.223+.345*sin(u*PI),-1.91+.343*cos(u*PI)],.009,chrome);
    for(let z of [-.86,-1.98]){
      rod([s*.606,.404,z],[s*.606,1.783,z-.034],.027,chrome);
      for(let h of [.497,1.208,1.52])rod([s*.606,h,z-.022],[s*.606,h+.047,z-.022],.032,iron);
    }
    hose([[s*.604,1.344,-.877],[s*.632,1.319,-.944],[s*.632,1.024,-.94],[s*.601,.987,-.879]],.016,brass);
    for(let k=0;k<4;k++)line([s*.588,.57+k*.073,-1.53],[s*.588,.57+k*.073,-.877],.011,chrome);
    // Mirror stalks and two-layer enameled mirror housings.
    let q=[s*.79,1.374,-.087];
    hose([nose(.5+.41*s,1.094,.02),[s*.678,1.14,-.117],[s*.712,1.33,-.091],q],.012,chrome);
    orb(...q,.088,.124,.043,chrome,18,12);
    orb(...add(q,[0,0,.018]),.082,.117,.039,black,16,12);
    let p=nose(.5+.328*s,.82,.032);
    orb(...p,.102,.069,.064,chrome,14,9);
    orb(...add(p,[s*.026,.004,.023]),.092,.054,.054,luminous(0xff5b04,1.52),14,9);
    for(let j=-2;j<=2;j++)line(add(p,[-.048,.012*j,.073]),add(p,[.066,.012*j,.069]),.002,brass);
    // Bright tubular protection hoop and running lamp.
    hose([[s*.58,.627,-.241],[s*.57,.548,.021],[s*.517,.526,.077],[s*.366,.505,.134],[s*.225,.53,.183],[s*.15,.644,.175]],.021,chrome);
    line([s*.478,.54,.06],[s*.478,.65,-.091],.017,chrome);
    let running=nose(.5+.213*s,.665,.038);
    orb(...running,.046,.031,.027,brass);
    orb(...add(running,[0,0,.011]),.038,.019,.028,ivory);
  }
  for(let i=0;i<9;i++) {
    let y=.541+.022*i;
    curve(17,u=>nose(.369+.262*u,y,.015),.0045,i%2?steel:iron,5);
  }
  // The wing-like bumper is anchored to a pair of enamel mounting brackets.
  for(let s of [-1,1]){
    rod([s*.15,.644,.175],[s*.15,.645,.035],.021,chrome,12);
    orb(s*.15,.644,.175,.022,.021,.021,steel,9,6);
    rod([s*.515,.526,.077],[s*.453,.526,-.266],.016,steel,9);
    rod([s*.159,.524,.12],[s*.181,.397,-.094],.021,iron,9);
    rod([s*.175,.413,-.06],[s*.381,.31,-.35],.019,steel,9);
    rod([s*.475,.677,-.128],[s*.475,.677,-.178],.026,steel);
    line(nose(.5+.399*s,.78,.018),nose(.5+.404*s,.94,.027),.007,chrome);
    for(let y of [.607,.759,.957])orb(...nose(.5+s*.408,y,.034),.011,.011,.011,chrome,7,4);
    // Reverberating little vent slats and folded rail caps.
    for(let j=0;j<4;j++){
      let z=-.897-.152*j;
      box(s*.617,.39,z,.051,.047,.109,iron);
      orb(s*.646,.392,z,.009,.009,.009,chrome,6,4);
    }
  }
  // Center lamp and fluted reflector.
  const lens=[0,.785,.264];
  for(let [a,b,w,m] of [[.05,.19,.158,black],[.174,.212,.146,steel],[.195,.228,.138,chrome],[.227,.237,.125,brass],[.231,.248,.117,ivory]]){
    rod([0,.785,a],[0,.785,b],w,m,40);
  }
  orb(0,.785,.249,.109,.109,.029,luminous(0xffe6af,13),26,14);
  for(let j=-5;j<=5;j++){
    let x=j*.018,y=sqrt(.108*.108-x*x);
    curve(10,u=>[x,.785+y*(u*2-1),.253+.029*sin(PI*u)],.0025,ivory,5)
  }
  const lamps=glowBatch(cab);
  lamps(lens,.354,0xffdb90,3.83);lamps(lens,.89,0xffae4e,.41);
  lamps(lens,1.27,0xffb379,.164,0,.028);
  for(let s of [-1,1])lamps(add(nose(.5+.328*s,.82,.057),[s*.042,0,.065]),.23,0xff6b12,.66);
  lamps.end();
  // Driver's curved windscreen seal. Rounded corners are bent in 3D.
  function windowEdge(u,v,offset=0) {
    let a=(u-.5)*2,b=2*v-1;
    let xx=.423*a*(1.-.076*pow(abs(b),7.));
    let y=1.394+.279*b*(1.-.137*pow(abs(a),9.));
    return nose(.5+xx,y,offset);
  }
  for(let i of [0,1]){
    curve(38,u=>windowEdge(u,i,.017),.022,rubber);
    curve(24,u=>windowEdge(i,u,.017),.021,rubber);
    curve(38,u=>windowEdge(u,i,.033),.004,steel);
    curve(24,u=>windowEdge(i,u,.033),.004,steel);
  }
  for(let i=0;i<13;i++){
    let p=nose(.04+.92*i/12,1.053,.024);
    orb(...p,.007,.007,.007,chrome,6,4)
  }
  // Rounded stretched taxi hood. Longitudinal folds and twin welt seams.
  const hood=(u,v,offset=0)=>{
    let a=(u-.5)*PI,b=v*PI*.5;
    let x=.697*sin(a)*(1-.038*pow(abs(2*v-1),6.));
    let z=-.048-2.409*v-.284*sq(sin(a))*(1-v)**5+.157*sq(sin(a))*v**6;
    let y=1.678+(.279+offset)*pow(max(0,cos(a)),.57)+.024*sin(PI*v)-.071*pow(abs(v*2-1),6.)+.009*cos(v*tau*8.8)*sin(a)**2;
    return [x,y,z];
  };
  function sq(x){return x*x}
  grid(44,34,(u,v)=>hood(u,v),yellow);
  for(let j=0;j<6;j++){
    let v=j/5;
    curve(47,u=>hood(u,v,.008),.007,j===0?lemon:brass);
  }
  grid(44,4,(u,v)=>lerp(hood(u,0),nose(u,1.708,.021),v),lemon);
  curve(43,u=>nose(u,1.728,.048),.022,black);
  for(let s of [0,1]){
    grid(36,5,(u,v)=>add(hood(s,u),[0,-v*(.093+.016*cos(u*tau*5)),0]),yellow);
    curve(36,u=>add(hood(s,u),[0,-.087-.014*cos(u*tau*5),0]),.012,black);
    let x=(s*2-1)*.64;
    grid(9,9,(u,v)=>[x+.018*sin(u*PI)*Math.sign(x),.957+.731*v,-1.982-.353*u-.135*v],alcantara);
    line([x,.925,-1.978],[x,1.71,-2.127],.015,yellow);
  }
  grid(32,11,(u,v)=>lerp(hood(u,1),[(u-.5)*1.2,.913,-2.383],v),alcantara);
  box(0,.648,-2.318,1.205,.591,.145,enamel);
  box(0,.423,-1.961,1.173,.253,.727,black);
  box(0,.59,-1.947,1.103,.101,.547,iron);
  box(0,.686,-1.944,1.12,.164,.547,seat);
  for(let j=0;j<15;j++){
    let x=(j-7)*.073;
    orb(x,.748,-1.944,.045,.039,.268,seat,9,7);
    orb(x,1.001,-2.142,.045,.254,.027,seat,9,7);
  }
  box(0,.513,-.837,.847,.137,.34,iron);
  box(0,.311,-1.241,1.235,.103,1.891,black);
  for(let j=0;j<13;j++)box(0,.376,-.466-.095*j,1.157,.013,.027,rubber);
  for(let side of [-1,1]){
    let x=side*.612;
    box(x,.526,-.887,.111,.274,.323,enamel);
    for(let k=0;k<4;k++)box(x+side*.059,.457+k*.043,-.887,.016,.012,.224,steel);
    rod([side*.459,.47,-.973],[side*.459,.664,-.973],.022,steel);
    rod([side*.459,.47,-.714],[side*.459,.664,-.714],.022,steel);
    hose([[side*.53,.773,-.932],[side*.53,1.031,-.932],[side*.53,1.068,-1.016],[side*.53,1.068,-1.241],[side*.53,.756,-1.242]],.014,chrome);
    rod([x,.396,-1.484],[x,.944,-1.484],.021,chrome);
    for(let j=0;j<4;j++){
      orb(x,.573+j*.073,-1.492,.027,.018,.028,brass,8,5);
      orb(x,.573+j*.073,-.871,.024,.023,.028,steel,8,5);
    }
    // Curved quarter panel, steel step, black rubber foot insert.
    box(x,.294,-1.319,.193,.043,1.53,iron);
    box(side*.715,.296,-1.263,.013,.041,1.405,chrome);
    for(let i=0;i<25;i++)box(side*.673,.324,-.562-i*.053,.091,.009,.019,rubber);
    box(side*.612,.614,-2.386,.114,.337,.065,iron);
    box(side*.643,.675,-2.426,.057,.166,.027,luminous(0xef2209,2.4));
    box(side*.643,.55,-2.426,.057,.045,.027,luminous(0xff9118,1.58));
    for(let h of [.561,.833])line([side*.657,h,-2.39],[side*.657,h,-1.67],.009,chrome,5);
    for(let z of [-2.39,-1.68])for(let h of [.525,.798,.88])orb(side*.662,h,z,.013,.013,.013,brass,7,4);
  }
  box(0,.993,-2.195,1.114,.51,.112,seat);
  box(0,.631,-.813,.89,.159,.433,seat);
  box(0,.891,-1.01,.824,.439,.103,seat);
  rod([-.448,1.098,-1.014],[.448,1.098,-1.014],.063,seat,12);
  line([-.429,1.143,-1.053],[.429,1.143,-1.053],.007,bronze);
  // Piped cushion, fare meter, and a pair of rolled side shades.
  for(let s of [-1,1]){
    let x=.447*s;
    rod([x,.677,-1.008],[x,1.105,-1.008],.068,seat,14);
    line([x+.055*s,.704,-.986],[x+.055*s,1.09,-.986],.006,brass);
    line([x+.055*s,.703,-1.041],[x+.055*s,1.101,-1.041],.006,brass);
    for(let i=0;i<6;i++)orb(x,.723+.066*i,-1.016,.073,.035,.069,seat,10,6);
    rod([s*.603,1.59,-.586],[s*.603,1.59,-1.945],.048,alcantara,12);
    for(let z of [-.726,-1.268,-1.821])
      rod([s*.603,1.59,z],[s*.603,1.59,z-.048],.052,brass,10);
    for(let i=0;i<8;i++)orb(s*.413,.689,-.68-i*.044,.061,.033,.038,seat,8,5);
  }
  box(.438,1.119,-.356,.141,.126,.138,black);
  box(.437,1.122,-.43,.119,.064,.016,brass);
  for(let i=-1;i<2;i++)orb(.438+i*.029,1.119,-.444,.011,.011,.011,ivory,7,4);
  // Dashboard, steering column, hand controls.
  box(0,.987,-.288,1.065,.137,.382,black);
  rod([0,.516,-.16],[0,1.081,-.406],.054,steel);
  hose([[-.343,1.066,-.451],[-.132,1.061,-.409],[0,1.013,-.379],[.132,1.061,-.409],[.343,1.066,-.451]],.018,chrome);
  for(let s of [-1,1])rod([s*.184,1.066,-.451],[s*.33,1.066,-.451],.029,rubber);
  flush(cab);

  // Driver, seated and leaning into the bar. Forearms run from each short
  // sleeve to a closed grip. Face in warm dashboard light behind wet glass.
  const skin=mat(0x95502a,.024,.084,5),khaki=mat(0xb28a58,.01,.086,5),hair=mat(0x130f11,.022,0,5);
  orb(0,1.009,-.771,.209,.315,.136,khaki,22,15);
  rod([0,1.196,-.732],[0,1.356,-.7],.071,skin);
  for(let s of [-1,1]){
    let A=[s*.19,1.18,-.735],B=[s*.293,.951,-.616],D=[s*.257,1.074,-.452];
    orb(...A,.086,.103,.106,khaki);
    rod(A,lerp(A,B,.66),.092,khaki,12,.076);
    rod(lerp(A,B,.59),lerp(A,B,.72),.08,cloth(0x8b673f),12);
    rod(lerp(A,B,.62),B,.065,skin,12,.051);
    orb(...B,.052,.051,.054,skin);
    rod(B,D,.057,skin,12,.036);
    orb(...D,.057,.046,.048,skin);
    for(let j=-2;j<2;j++){
      let v=[D[0]+j*.019,1.086,-.417];orb(...v,.012,.021,.018,skin,7,5);
    }
    rod([s*.087,.763,-.802],[s*.165,.639,-.401],.113,cloth(0x503c26),12,.085);
    rod([s*.165,.639,-.401],[s*.196,.349,-.593],.082,cloth(0x563f2a),12,.055);
    face([s*.049,1.269,-.676],[s*.131,1.239,-.668],[s*.077,1.139,-.627],[0,1.218,-.616],khaki);
  }
  line([0,.973,-.633],[0,1.216,-.627],.005,cloth(0x755a38));
  flush(cab);
  const head=group(cab);head.position.set(0,1.395,-.695);
  orb(0,.011,0,.104,.137,.112,skin,18,16);
  orb(0,-.043,.039,.086,.086,.083,skin,18,13);
  orb(0,.088,-.014,.112,.087,.123,hair,18,13);
  orb(0,.096,.061,.099,.055,.064,hair,16,11);
  orb(0,-.001,.115,.019,.035,.021,skin);
  orb(0,-.051,.119,.034,.006,.008,mat(0x40271c));
  for(let s of [-1,1]){
    orb(s*.103,-.004,.003,.017,.035,.019,skin);
    orb(s*.098,.034,.006,.013,.046,.03,hair);
    orb(s*.04,.012,.108,.019,.007,.006,hair);
    orb(s*.041,.011,.114,.003,.003,.002,luminous(0xf0cc99,.59),6,4);
    line([s*.016,.03,.113],[s*.062,.037,.10],.007,hair);
    line([s*.003,-.033,.122],[s*.04,-.046,.111],.009,hair);
  }
  flush(head);
  const wiper=group(cab);wiper.position.set(-.218,1.12,.013);
  line([0,0,0],[.021,.282,-.034],.009,iron);
  line([.01,.157,-.023],[.035,.465,-.068],.014,rubber);
  line([.013,.159,-.006],[.038,.462,-.049],.004,steel);flush(wiper);
  grid(38,18,(u,v)=>windowEdge(u,v,.006),chrome);
  const glass=new T.ShaderMaterial({uniforms:U,side:T.DoubleSide,transparent:true,depthWrite:false,forceSinglePass:true,
    vertexShader:surfaceVert, fragmentShader:common+`
    varying vec3 w,n,c,m,local;void main(){
      vec3 v=normalize(cameraPosition-w); vec3 N=normalize(n);
      if(dot(v,N)<0.)N=-N;
      vec2 uv=local.xy+vec2(.02,.19*seconds);
      vec4 rain=tex(uv*vec2(142.,113.));
      float bead=smoothstep(.615,.85,rain.r)*.69+smoothstep(.68,.9,tex(local.xy*vec2(187.,23.)).b)*.48;
      vec2 delta=local.xy-vec2(-.218,1.12);
      float theta=atan(delta.x,delta.y);
      float wiper=.46-.71*sin(seconds*5.31);
      float wiped=smoothstep(.143,.19,length(delta))*(1.-smoothstep(.43,.49,length(delta)))*
          (1.-smoothstep(.0,.44,abs(theta-wiper)));
      bead*=1.-.93*wiped;
      N=normalize(N+(rain.gba-.5)*bead*.88);
      vec3 e=env(w,reflect(-v,N),.14);
      float F=pow(1.-sat(dot(N,v)),3.);
      gl_FragColor=vec4(air(e*.62+bead*.35,w),.186+.48*F+.55*bead);
    }`});
  flush(cab,glass);
  // Small street figures under awnings and two moving umbrellas.
  const crowd=[];
  function figure(x,z,height,clothColor,umbrella,amplitude=0){
    let p=group(),robe=cloth(clothColor),boots=mat(0x211c1e,.04),legs=[];
    p.position.set(x,.127,z);p.scale.setScalar(height/1.71);
    orb(0,1.137,0,.188,.298,.129,robe);
    orb(0,1.303,0,.225,.094,.125,robe);
    for(let side of [-1,1]){
      face([0,1.318,.128],[side*.031,1.394,.090],[side*.111,1.352,.094],[side*.058,1.264,.133],cloth(0xccc7a8));
      orb(side*.187,1.293,.017,.08,.09,.083,robe);
    }
    line([0,1.312,.132],[0,.898,.149],.005,brass,5);
    for(let k=0;k<4;k++)orb(0,1.27-k*.092,.143,.009,.009,.008,brass,6,4);
    rod([0,1.11,0],[0,.75,0],.15,robe,10,.182);
    orb(0,1.553,.027,.102,.135,.103,skin,16,11);
    orb(0,1.627,-.003,.111,.091,.122,hair,16,10);
    orb(0,1.634,.081,.102,.044,.061,hair);
    orb(0,1.576,-.042,.117,.114,.093,hair);
    orb(0,1.506,.068,.078,.085,.071,skin);
    orb(0,1.539,.13,.017,.032,.018,skin);
    orb(0,1.481,.137,.032,.005,.006,mat(0x6c3727));
    for(let s of [-1,1]){
      orb(s*.101,1.533,.015,.017,.036,.019,skin);
      orb(s*.041,1.551,.129,.016,.009,.006,hair);
      orb(s*.041,1.551,.134,.003,.003,.003,amber,5,3);
      line([s*.02,1.571,.127],[s*.062,1.577,.109],.006,hair);
      line([s*.008,1.503,.139],[s*.044,1.495,.13],.006,hair);
      orb(s*.102,1.586,.024,.012,.043,.031,hair);
    }
    rod([0,1.313,0],[0,1.494,.026],.07,skin);
    for(let s of [-1,1]){
      const A=[s*.173,1.314,0],B=[s*.224,1.07,.072],D=[s*.138,.91,.21];
      if(umbrella&&s===1)D.splice(0,3,.16,1.25,.19);
      rod(A,B,.074,robe,9,.063);orb(...B,.063,.062,.066,robe);rod(B,D,.056,skin,8,.037);rod(B,lerp(B,D,.46),.064,robe,9,.056);orb(...D,.043,.051,.044,skin);
    }
    flush(p);
    for(let s of [-1,1]){
      let leg=group(p);leg.position.set(s*.089,.812,0);
      rod([0,0,0],[0,-.724,0],.085,boots,9,.061);
      orb(0,-.749,.052,.078,.063,.141,rubber);
      flush(leg);legs.push(leg);
    }
    if(umbrella){
      rod([.16,1.06,.19],[.16,2.047,.19],.011,steel,6);
      rod([.16,1.056,.19],[.16,1.319,.19],.016,wood,8);
      for(let i=0;i<9;i++){
        const point=(u,v)=>{let a=tau*(u+i)/9;return [.16+.668*v*sin(a),2.024-.222*v*v-.071*v*v*sin(u*PI),.19+.668*v*cos(a)]};
        grid(7,8,point,paint(umbrella,.082));
        curve(10,u=>point(u,1),.009,bronze,5);
        line([.16,1.715,.19],point(.0,.713),.006,steel,4);
        curve(8,t=>point(0,t),.007,iron,4);
      }flush(p);
    }
    crowd.push({p,x,z,amplitude,legs,phase:r(0,tau)});
  }
  figure(-4.97,-8.14,1.68,0x9c634a);figure(-4.81,-10.91,1.79,0x368885);figure(-4.83,-14.31,1.64,0xecd985);
  figure(4.82,-10.03,1.73,0x16575a,0xb51e19,.49);figure(5.87,-12.17,1.64,0xe96a20);
  figure(4.81,-16.04,1.73,0x4a3942,0x0a323b,-.62);
  figure(-3.52,-17.62,1.62,0x573317,0xeca11e,.18);
  glow.end();

  // True reflected camera. Perturb its projected footprint with capillary
  // noise, rain rings, moving tyre wakes and the puddle's outward pulse.
  const waterMaterial=new T.ShaderMaterial({uniforms:U,side:T.DoubleSide,
    vertexShader:`varying vec3 w;void main(){w=(modelMatrix*vec4(position,1.)).xyz;gl_Position=projectionMatrix*viewMatrix*vec4(w,1.);}`,
    fragmentShader:common+`
    uniform mat4 mirrorVP;
    uniform sampler2D reflected;
    varying vec3 w;
    vec3 ringlets(vec2 p,float t){
      vec2 cell=floor(p);vec4 j=textureLod(grainMap,(cell+.5)/256.,0.);
      vec2 d=fract(p)-.5-(j.xy-.5)*.38;d.x*=.94;
      float a=fract(t+j.z*5.);
      float l=length(d)+.0001,r=(l-a*.315);
      float amount=sin(95.*r)*exp(-abs(r)*19.)*(1.-a)*smoothstep(.014,.054,a);
      float white=exp(-abs(r)*50.)*(1.-a)*smoothstep(.56,.83,j.w);
      return vec3(d*amount/l,white);
    }
    vec2 wake(vec2 p,vec2 center,float a,float strength){
      vec2 dv=p-center; dv*=vec2(.86,1.05);
      float d=length(dv)+.0001;
      float q=d-a;
      return dv/d*sin(q*21.)*exp(-abs(q)*3.7)*strength;
    }
    void main(){
      vec3 E=normalize(cameraPosition-w);
      vec2 p=w.xz;
      float t=seconds, d=length(cameraPosition-w);
      vec2 uv=p*vec2(.86,1.22);
      float deep=smoothstep(.28,.79,noise(p*.43)+.15*noise(p*1.79));
      float basin=length((p-vec2(.26,-5.32))*vec2(.64,.99))+.23*noise(p*1.7);
      deep*=.41+.59*smoothstep(.97,1.08,basin);
      vec2 slope=(tex(uv*2.6+vec2(-.51,.68)*t).gb-.5)*.49+
        (tex(uv*vec2(6.,13.)+vec2(-.17,1.93)*t).ra-.5)*.65+
        (tex(uv*vec2(19.,36.)+vec2(-1.23,-2.11)*t).br-.5)*.43+
        (tex(uv*vec2(37.,76.)+vec2(2.81,-2.36)*t).br-.5)*.31;
      slope*=.88+.64*deep;
      vec3 rain=ringlets(2.32*p,t*2.38)+ringlets(3.9*p+.37,t*2.92)+ringlets(6.4*p+.61,t*3.7);
      slope+=rain.xy*.98;
      float elapsed=t-4.;
      vec2 impact=vec2(.29,-5.98);
      vec2 track=car.xz;
      float tail=track.y-p.y;
      float trackX=p.x-track.x+.33*min(tail,6.);
      float bow=abs(trackX)-.366*tail;
      float foam=exp(-sq((bow-.37)/.45))*smoothstep(-.1,.7,tail)*exp(-.31*max(0.,tail));
      vec2 swell=vec2(.67*sign(trackX),.53)*sin(20.*bow)*foam;
      for(int i=0;i<3;i++){
        float dt=elapsed-float(i)*.176;
        vec2 center=impact+vec2(-.279,.766)*float(i);
        float distortion=.046*sin(11.*p.x+dt)+.069*sin(4.43*p.y-2.41*p.x+2.99*dt);
        swell+=wake(p,center,dt*2.82+distortion,smoothstep(0.,.128,dt)*exp(-.32*max(dt,0.)));
      }
      float boil=smoothstep(.0,.2,elapsed)*exp(-.91*max(0.,elapsed))*
          exp(-.27*sq(p.x+.52)-.3*sq(p.y+4.49));
      vec2 disturbed=p-vec2(-1.18,-2.11);
      float linger=smoothstep(.44,1.31,elapsed)*exp(-.104*dot(disturbed,disturbed)-.32*max(0.,elapsed-1.48));
      vec2 dir=normalize(vec2(1.,.337));
      float phase=dot(dir,disturbed)-2.57*elapsed+.23*cos(2.2*p.y+.21*p.x+elapsed*2.04);
      float crests=sin(phase*12.6)+.61*sin(phase*18.5+5.1*p.y+2.2*elapsed);
      swell+=dir*linger*crests*.73;
      slope+=swell*1.71+boil*2.3*(tex(p*vec2(17.,31.)-vec2(1.,3.)*t).rg-.5);
      float rim=pow(1.-sat(E.y),4.);
      vec4 clip=mirrorVP*vec4(w,1.);
      vec2 st=clip.xy/clip.w*.5+.5;
      vec2 ofs=slope*vec2(.012,.095)*(.41+.59*smoothstep(0.,.18,E.y));
      ofs*=smoothstep(.007,.116,E.y);
      float lod=(1.31+1.04*deep+.46*length(slope)+.74*boil)+log2(max(.25,resolution.x/1920.));
      vec2 u=st+ofs;
      vec3 refl=textureLod(reflected,u,max(0.,lod)).rgb;
      vec3 col=(.43+.43*rim-.11*deep)*refl + vec3(.0028,.014,.028);
      // Warm wheel-height beam and extended glancing reflection.
      vec2 rel=p-lamp.xz;
      float ahead=dot(rel,heading.xz);
      float across=rel.x*heading.z-rel.y*heading.x;
      float q=across+.088*slope.x+.21*slope.y;
      float footprint=smoothstep(-.23,.3,ahead)*exp(-.37*abs(ahead));
      float spread=exp(-sq(q/(.19+.115*abs(ahead))))*footprint;
      vec4 projected=mirrorVP*vec4(lamp,1.);
      float hotspot=projected.x/max(.01,projected.w)*.5+.5;
      float dx=st.x-hotspot;
      float hot=exp(-sq((dx+ofs.x)/.019));
      float stretch=smoothstep(-.65,.25,ahead)*smoothstep(.16,1.,projected.w);
      float trail=stretch*exp(-.067*max(ahead,0.))*exp(-sq((dx+.028*ofs.y+ofs.x*1.6)/(.007+.00052*max(0.,ahead))));
      trail*=.08+1.46*smoothstep(.39,.82,noise(p*vec2(7.,24.)+.75*t)+.29*slope.y);
      col+=vec3(2.28,1.22,.42)*trail;
      col+=vec3(1.17,.696,.215)*spread*(.11+1.19*noise(p*vec2(7.,29.)+t));
      col+=vec3(.69,.358,.15)*hot*footprint;
      vec2 shadow=p-car.xz+vec2(.15,1.);
      vec2 axle=vec2(heading.z,-heading.x);
      vec2 offset=p-car.xz;
      float dxWheel=dot(offset,axle);
      float dzWheel=dot(offset,heading.xz);
      float contact=exp(-sq(dxWheel/.16)-sq(dzWheel/.218))+
        exp(-sq((abs(dxWheel)-.56)/.162)-sq((dzWheel+1.91)/.233));
      col*=1.-.86*sat(contact);
      float displaced=smoothstep(.1,.25,abs(dxWheel))*(1.-smoothstep(.29,.47,abs(dxWheel)))*
        exp(-sq((dzWheel+.04)/.22));
      col+=displaced*(.14+.46*noise(p*29.-vec2(t,4.*t)))*vec3(.39,.54,.67);
      col*=1.-.64*exp(-sq(shadow.x/.812)-sq(shadow.y/1.47));
      col+=vec3(.28,.47,.58)*rain.z*(.26+.74*rim);
      col+=(foam*.47+boil*.34)*smoothstep(.53,.9,noise(p*46.+vec2(-t,2.*t)))*vec3(.55,.72,.83);
      col+=.043*vec3(.42,.68,1.)*length(swell);
      float froth=pow(sat(.66*length(swell)),2.)*smoothstep(.26,.84,tex(p*vec2(12.,22.)-vec2(t*3.,t)).g);
      col+=froth*vec3(.19,.31,.39);
      col+=linger*.084*noise(p*vec2(11.,29.)-vec2(t*3.,t))*vec3(.29,.52,.91);
      gl_FragColor=vec4(col,1.);
    }`});
  const water=new T.Mesh(new T.PlaneGeometry(92,112),waterMaterial);
  water.rotation.x=-PI/2;water.position.set(0,0,-52);water.renderOrder=-10;scene.add(water);

  // Thin, depth-tested rain streaks. Each streak is a projected ribbon with
  // independent speed and a short, slightly turbulent shutter trail.
  function attrib(geo,fields){
    for(let [name,array,size] of fields)geo.setAttribute(name,new T.Float32BufferAttribute(array,size));return geo;
  }
  function translucent(geo,vert,frag,additive=true,parent=scene,order=4){
    let obj=new T.Mesh(geo,new T.ShaderMaterial({uniforms:U,side:T.DoubleSide,transparent:true,
      depthWrite:false,blending:additive?T.AdditiveBlending:T.NormalBlending,forceSinglePass:true,vertexShader:vert,fragmentShader:frag}));
    obj.frustumCulled=false;obj.renderOrder=order;parent.add(obj);return obj;
  }
  {
    let P=[],A=[],U=[],idx=[];
    function drop(x,h,z,phase,speed,drip){
      let first=P.length/3;
      for(let j=0;j<4;j++){
        P.push(x,h,z);A.push(phase,speed,drip);U.push(j===0||j===3?-1:1,j<2?0:1)
      }idx.push(first,first+1,first+2,first,first+2,first+3)
    }
    for(let i=0;i<24900;i++){
      let z=r(.59,31),h=min(15,1.09+z*.84);
      drop(r(-.93,1.04)*z,h,-z,random(),r(6.9,11.),i%7===0?-1:0)
    }
    for(let p of drips)for(let i=0;i<14;i++)drop(p[0]+r(-.023,.023),p[1]-.19,p[2]+r(-.017,.017),random(),r(3.7,5.7),1);
    let geo=attrib(new T.BufferGeometry(),[['position',P,3],['jitter',A,3],['corner',U,2]]);geo.setIndex(idx);
    translucent(geo,common+`
      attribute vec3 jitter;attribute vec2 corner;
      varying vec3 light;varying vec2 uvRain;
      void main(){
        uvRain=corner;
        float t=seconds;
        float a=fract(jitter.x+t*jitter.y/position.y);
        float y=(1.-a)*position.y;
        float drip=step(.5,jitter.z);
        float len=jitter.y*(.012+.010*jitter.x);
        float x=position.x+(.167*a*position.y+.08*sin(t*2.4+position.z))*(1.-.94*drip);
        vec3 w=vec3(x,y,position.z);
        float d=length(w-cameraPosition);
        float width=max(.00136,.00049*d)*(.71+.43*jitter.x);
        vec3 pt=w+vec3(corner.x*width-.152*(1.-drip)*len*corner.y,len*corner.y,0.);
        float amount=(.104+.16*jitter.x+.072*drip)*(.58+.42*step(.0,jitter.z));
        light=(vec3(.27,.55,.85)+vec3(1.71,.79,.26)*(stalls(w)+cinema(w))+vec3(2.7,1.94,.83)*cone(w))
          *amount*smoothstep(.02,.1,y)*smoothstep(.56,1.56,d)*exp(-.045*d);
        gl_Position=projectionMatrix*viewMatrix*vec4(pt,1.);
      }`,`varying vec2 uvRain;varying vec3 light;
      void main(){float edge=1.-abs(uvRain.x);gl_FragColor=vec4(light*edge*(1.-uvRain.y*uvRain.y),1.);}`);
  }

  // A family of expanding, partially torn water sheets. Every filament
  // shares its launch coordinates with the luminous beads on the leading lip.
  const ballistic=common+`
    float taxiX(float d) {return 1.08-2.68*exp(-.206*max(0.,d))+.552*min(d,0.);}
    vec3 curtain(float u,float v,float s,float band,float t){
      float birth=3.981+.342*u+.051*band+.013*s+.006*sin(45.*u+s*7.);
      float age=clamp(t-birth,0.,1.28);
      float D=30.28-6.07*birth+.83*sq(max(0.,birth-4.));
      float crest=(.18+.82*pow(max(0.,sin(pow(u,1.+.29*s)*3.14159265)),.72));
      float speed=2.86+2.52*crest-.61*band+.32*sin(24.*u+2.*s)+.23*cos(65.*u+3.*s)+.20*s;
      float lateral=6.65-3.46*u-.84*band+.34*sin(14.*u+2.4*band+2.*s)+.18*s;
      float forward=1.27+4.76*u+.92*band+.76*sin(8.*u+s*4.);
      float drag=age/(1.+.71*age);
      float high=speed*age-5.79*age*age;
      float r=v+(1.-v)*(.035+.41*smoothstep(.26,.87,age));
      float wrinkle=sin(57.*u+v*5.+s*6.)+.5*sin(94.*u-12.*v);
      float x=taxiX(D)+s*(.117+drag*lateral*r+.05*wrinkle*crest+.21*sin(3.1415926*v)*age)-.72*age;
      float y=high*(v*(.93+.057*wrinkle)+.041*sin(v*3.14159));
      float z=-D+.072+forward*drag+.26*(1.-v)+.038*wrinkle;
      return vec3(x,max(-.012,y),z);
    }
  `;
  {
    let PP=[],tags=[],idx=[];
    const A=124,B=31;
    for(let s of [-1,1])for(let j=0;j<2;j++)
      for(let a=0;a<=A;a++)for(let b=0;b<=B;b++){
        let k=PP.length/3;PP.push(a/A,b/B,s);tags.push(j);
        if(a&&b)idx.push(k-B-2,k-1,k,k-B-2,k,k-B-1)
      }
    let geo=attrib(new T.BufferGeometry(),[['position',PP,3],['band',tags,1]]);geo.setIndex(idx);
    translucent(geo,ballistic+`
      attribute float band;varying vec3 p,coords;varying float age;
      void main(){
        p=curtain(position.x,position.y,position.z,band,seconds);
        coords=position;age=seconds-3.981-.342*position.x-.051*band-.013*position.z;
        gl_Position=projectionMatrix*viewMatrix*vec4(p,1.);
      }`,common+`
      varying vec3 p,coords;varying float age;
      void main(){
        vec2 uv=coords.xy;
        if(age<0.||p.y<.004)discard;
        vec4 a=tex(uv*vec2(35.,21.)+vec2(0.,seconds*-4.)+coords.z*17.);
        vec4 b=tex(uv*vec2(108.,63.)+vec2(0.,-age*6.));
        vec4 f=tex(uv*vec2(236.,107.)+coords.z*53.);
        float l=uv.y;
        vec3 N=normalize(cross(dFdx(p),dFdy(p))+vec3(1.e-9));
        vec3 eye=normalize(cameraPosition-p);
        N=normalize(N+(a.rgb-.5)*.39+(b.bga-.5)*.33);
        vec3 R=reflect(-eye,N);
        float web=.64*a.g+.36*b.b;
        float broken=smoothstep(.25,.54,web+.42*(1.-l)+.31*(.33-age));
        float foam=(.2+.8*l)*smoothstep(.46,.78,f.r*.44+b.r*.34+a.b*.22);
        float rim=smoothstep(.89,.996,l);
        float gold=exp(-.84*length(p-lamp))+.39*cinema(p);
        vec3 col=.31*env(p,R,.19)+vec3(.021,.097,.145)+vec3(.32,.165,.046)*gold;
        col+=foam*vec3(.64,.95,1.19)+rim*vec3(.34,.62,.82)*(.61+.7*f.g);
        col+=vec3(.94,.73,.27)*cone(p);
        float alpha=smoothstep(.003,.065,age)*(1.-smoothstep(.25,.68,age))*
          (broken*(.64+.29*foam)+.14+rim*.18);
        alpha*=smoothstep(.015,.156,p.y+.045*(a.r-.52));
        alpha*=smoothstep(.02,.18,uv.x+.068*(b.r-.52))*(1.-smoothstep(.81,1.,uv.x));
        alpha*=1.-smoothstep(.64,.99,l)*smoothstep(.43,.84,a.b+.26*f.b);
        gl_FragColor=vec4(air(col,p),sat(alpha));
      }`,false,scene,3);
  }
  // Broken lip droplets, attenuated mist, tyre spray and rain impacts.
  // Elongate highlights along their projected travel during exposure.
  {
    let xyz=[],attr=[],corner=[],idx=[];
    function bead(kind,side,u,a,b,c,d){
      let v=xyz.length/3;
      for(let i=0;i<4;i++){
        xyz.push(kind,side,u);attr.push(a,b,c,d);corner.push(i===0||i===3?-1:1,i<2?-1:1);
      }idx.push(v,v+1,v+2,v,v+2,v+3);
    }
    for(let i=0;i<8700;i++)bead(i%13?0:1,i%2===0?1:-1,random(),random(),random(),random(),random());
    for(let i=0;i<2700;i++)bead(2,i%2===0?1:-1,random(),random(),random(),random(),random());
    for(let i=0;i<5900;i++)bead(3,i%2===0?1:-1,random(),random(),random(),random(),random());
    let geo=attrib(new T.BufferGeometry(),[['position',xyz,3],['params',attr,4],['corner',corner,2]]);geo.setIndex(idx);
    translucent(geo,ballistic+`
      attribute vec4 params;attribute vec2 corner;
      varying vec3 bright;
      varying vec2 v;
      varying float mist;
      vec3 point(float t,out float alpha,out float size) {
        float kind=position.x,s=position.y,u=position.z;
        vec4 j=params;
        float age=0.; vec3 p=vec3(0.);
        if(kind<1.5) {
          float b=step(.686,j.w);
          age=t-3.981-.342*u-.051*b-.013*s;
          float a=max(0.,age);
          p=curtain(u,1.-.21*j.z*j.z,s,b,t);
          float spread=a*(.16+.88*j.z);
          p+=spread*vec3(s*(j.x-.38)*2.81,(j.y-.48)*2.34,(j.w-.5)*3.79);
          p.y-=1.39*a*a;
          alpha=smoothstep(.0,.062,age)*(1.-smoothstep(.44,1.04,age));
          size=.0016+.0084*pow(j.x,4.)+.0019*j.z;
          if(kind>.5){
            alpha*=.0048*(1.-smoothstep(.27,.93,age));size=.066+.19*j.w;
          }
        } else if(kind<2.5){
          float cycle=.23+.236*j.w;
          age=fract(u+t/cycle)*cycle;
          float rear=step(.64,j.z);
          float d=30.28-6.07*(t-age)+.83*sq(max(0.,t-age-4.))+1.91*rear;
          float plunge=smoothstep(3.966,4.062,t-age)*(1.-smoothstep(4.36,4.76,t-age));
          float fall=1.+plunge*.87;
          p=vec3(taxiX(d)+s*(.096+.467*rear)+age*(s*(1.03+2.4*j.y)*fall-.81),
            .021+age*(.34+1.59*j.x*fall)-4.91*age*age,-d+.075+age*(.73+4.63*j.w));
          size=.0018+.0081*j.y*j.y;
          alpha=(.29+.71*plunge)*(1.-smoothstep(.68,1.,age/cycle));
        } else {
          float depth=1.06+13.4*j.x;
          age=fract(t*4.92+j.w);
          float dx=(u-.5)*min(1.76*depth,7.);
          p=vec3(dx+.026*j.z*age, (.013+.048*sq(j.y))*4.*age*(1.-age),-depth+.042*j.y*age*s);
          size=.0012+.0045*j.z;
          alpha=.71*(1.-smoothstep(.34,1.,age));
        }
        alpha*=smoothstep(.001,.047,p.y);
        return p;
      }
      void main(){
        v=corner;mist=step(.5,position.x)*(1.-step(1.5,position.x));
        float alpha,size,oldSize,oldAlpha;
        vec3 p=point(seconds,alpha,size);
        vec3 prior=point(seconds-.004,oldAlpha,oldSize);
        vec4 q=viewMatrix*vec4(p,1.);
        vec3 dp=mat3(viewMatrix)*(p-prior);
        vec2 dir=normalize(dp.xy+vec2(.000001));
        float speed=min(length(dp.xy),.049);
        float floorSize=.33*abs(q.z)/resolution.y;
        float radius=max(floorSize,size);
        float stretch=.47*speed*(1.-mist);
        q.xy+=corner.x*vec2(-dir.y,dir.x)*radius+corner.y*dir*(radius+stretch);
        float gold=cinema(p)*1.4+1.32*stalls(p)+1.72*cone(p)+.79*exp(-.53*length(p-lamp));
        bright=(vec3(.176,.356,.523)+vec3(1.12,.636,.173)*gold)*
          alpha*min(1.,size/radius)*(.35+1.11*params.w);
        gl_Position=alpha<.00001?vec4(-2.,-2.,-2.,1.):projectionMatrix*q;
      }`,`
        varying vec2 v;varying vec3 bright;varying float mist;
        void main(){
          float d=dot(v,v);
          float a=max(0.,1.-d);
          gl_FragColor=vec4(bright*a*(1.-.78*d*mist)*(.76+.24*abs(v.y)),1.);
        }`,true,scene,5);
  }
  // HDR camera, pyramid bloom and a soft-toe film response.
  const rt=(w,h,mip=false)=>new T.WebGLRenderTarget(Math.max(1,Math.round(w)),Math.max(1,Math.round(h)),
       {type:T.HalfFloatType,format:T.RGBAFormat,depthBuffer:true,generateMipmaps:mip,
        minFilter:mip?T.LinearMipmapLinearFilter:T.LinearFilter,magFilter:T.LinearFilter});
  const sampleScale=final?1.5:1.75;
  const reflected=rt(width,height,true), main=rt(width*sampleScale,height*sampleScale);
  U.reflected.value=reflected.texture;
  const sizes=[2,4,8,16,32], levels=sizes.map(d=>rt(width/d,height/d));
  const fx=new T.Scene(),flat=new T.OrthographicCamera(-1,1,1,-1,0,2);
  const postVert=`varying vec2 v;void main(){v=uv;gl_Position=vec4(position.xy,0.,1.);}`;
  const downsample=new T.ShaderMaterial({depthWrite:false,depthTest:false,
    uniforms:{src:{value:null},px:{value:new T.Vector2()},first:{value:0}},
    vertexShader:postVert,fragmentShader:`
     varying vec2 v;uniform sampler2D src;uniform vec2 px;uniform float first;
     void main(){
       vec3 a=texture2D(src,v).rgb*4.;
       a+=(texture2D(src,v+vec2(px.x,0.)).rgb+texture2D(src,v-vec2(px.x,0.)).rgb+
          texture2D(src,v+vec2(0.,px.y)).rgb+texture2D(src,v-vec2(0.,px.y)).rgb)*2.;
       a+=texture2D(src,v+px).rgb+texture2D(src,v-px).rgb+
          texture2D(src,v+vec2(-px.x,px.y)).rgb+texture2D(src,v+vec2(px.x,-px.y)).rgb;
       a/=16.;
       if(first>0.)a*=smoothstep(.28,1.55,max(a.r,max(a.g,a.b)));
       gl_FragColor=vec4(a,1.);
     }`});
  const grade=new T.ShaderMaterial({depthWrite:false,depthTest:false,uniforms:{...U,
    film:{value:main.texture},l0:{value:levels[0].texture},l1:{value:levels[1].texture},l2:{value:levels[2].texture},l3:{value:levels[3].texture},l4:{value:levels[4].texture}},
    vertexShader:postVert,fragmentShader:`
      varying vec2 v;uniform vec2 resolution;uniform sampler2D film,l0,l1,l2,l3,l4,grainMap;uniform float seconds;
      vec3 curve(vec3 x){return clamp((x*(2.51*x+.03))/(x*(2.43*x+.59)+.14),.0,1.);}
      void main(){
        vec2 px=.243/resolution;
        vec3 c=(texture2D(film,v+px).rgb+texture2D(film,v-px).rgb+texture2D(film,v+vec2(px.x,-px.y)).rgb+texture2D(film,v+vec2(-px.x,px.y)).rgb)*.25;
        c+=.061*texture2D(l0,v).rgb+.071*texture2D(l1,v).rgb+.078*texture2D(l2,v).rgb+
            .105*texture2D(l3,v).rgb+.123*texture2D(l4,v).rgb;
        vec2 t=(v-.5)*vec2(1.,.87);
        c*=1.-.69*dot(t,t);
        c=curve(max(c*.821-.003,vec3(.0)));
        c=pow(c,vec3(.47,.46,.458))*vec3(.994,.987,.971)+vec3(.007,.013,.021);
        c+=(texture2D(grainMap,gl_FragCoord.xy/256.+fract(seconds*vec2(.217,1.39))).r-.5)*.016;
        gl_FragColor=vec4(c,1.);
      }`});
  const quad=new T.Mesh(new T.PlaneGeometry(2,2),downsample);
  quad.frustumCulled=false;fx.add(quad);
  function moveCamera(t){
    let y=.561-.033*t/6,x=.135-.224*t/6,z=-.199*t/6;
    let pan=.097-.076*exp(-sq((t-5.06)/.67));
    camera.position.set(x,y,z); camera.lookAt(x+pan,y+.063,z-1);
    mirror.position.set(x,-y,z);mirror.lookAt(x+pan,-y-.063,z-1);
    mirror.updateMatrixWorld();U.mirrorVP.value.multiplyMatrices(mirror.projectionMatrix,mirror.matrixWorldInverse);
  }
  function vehicle(t) {
    let d=30.28-6.07*t+.83*sq(max(0,t-4)),x=1.08-2.68*exp(-.206*max(0,d))+.552*min(d,0);
    let yaw=-Math.atan(.552*exp(-.206*max(d,0)));
    taxi.position.set(x,.0,-d);taxi.rotation.y=yaw;
    fork.rotation.y=-.142*exp(-sq((t-4.64)/.76))+.013*sin(t*4.16);
    let impulse=t>4?sin((t-4)*25.)*exp(-5.68*(t-4)):0;
    cab.position.y=.005*sin(t*20.)+.0025*sin(t*45.3)-.037*impulse;
    cab.rotation.set(.004*sin(t*12.8)+.022*impulse,0,.008*sin(t*9.4)-.032*exp(-sq((t-4.57)/.5)));
    for(let q of tyres)q.rotation.x=(30.28-d)/.237;
    wiper.rotation.z=-.46+.71*sin(t*5.31);
    head.rotation.set(-.034+.029*sin(8.05*t)+.101*impulse,-.026-.107*exp(-sq((t-4.56)/.74)),.023*sin(t*5.7));
    taxi.updateMatrixWorld(true);
    U.car.value.copy(taxi.position);U.lamp.value.fromArray(lens).applyMatrix4(cab.matrixWorld);
    U.heading.value.set(sin(yaw),0,cos(yaw));
    for(let {p,x,z,amplitude:a,legs,phase}of crowd) {
      let phaseNow=phase+t*5.27;
      let progress=a>.36?Math.min(t,3.89)+.31*(1-exp(-Math.max(0,t-3.89)/.31)):t;
      let watch=a>.36?1-exp(-Math.max(0,t-3.87)/.27):0;
      p.position.z=z+a*progress;p.position.y=.127+.018*abs(a)*(1-watch)*sq(sin(phaseNow));
      p.rotation.z=.029*abs(a)*(1-watch)*cos(phaseNow)-.043*watch*exp(-sq((t-4.59)/.44));
      p.rotation.y=a?(Math.PI*(a<0?1:0)-.21-.76*watch+.104*cos(t*2.+phase)):(x>0?-1:1)*(1.31+.126*sin(phase+t*1.43));
      for(let j=0;j<2;j++)legs[j].rotation.x=(1-2*j)*.32*abs(a)*((1-watch)*sin(phaseNow)+.35*watch);
    }
  }
  // A short shutter resolves the fast lateral pass without carrying any
  // data between frames. Integrate energy before applying the bloom curve.
  const shutter=rt(width,height);
  const expose=new T.ShaderMaterial({
    uniforms:{...U,weight:{value:1},film:{value:main.texture}},
    vertexShader:postVert,depthWrite:false,depthTest:false,blending:T.AdditiveBlending,transparent:true,
    fragmentShader:`varying vec2 v;uniform sampler2D film;uniform float weight;uniform vec2 resolution;
      void main(){
        vec2 px=.24/resolution;
        vec3 c=(texture2D(film,v+px).rgb+texture2D(film,v-px).rgb+texture2D(film,v+vec2(px.x,-px.y)).rgb+texture2D(film,v+vec2(-px.x,px.y)).rgb)*.25;
        gl_FragColor=vec4(c*weight,1.);
      }`});
  function renderScene(t){
    U.seconds.value=t;moveCamera(t);vehicle(t);
    water.visible=false;
    renderer.setRenderTarget(reflected);renderer.render(scene,mirror);
    water.visible=true;
    renderer.setRenderTarget(main);renderer.render(scene,camera);
  }
  return function draw(t){
    let fast=t>=4.62&&t<5.51;
    let count=fast?(final?(t>4.76?17:9):7):t>=4.13&&t<4.62?3:1;
    if(count>1){
      quad.material=expose;
      expose.uniforms.weight.value=1/count;
      let clear=renderer.autoClear;
      for(let i=0;i<count;i++) {
        let dt=((i+.5)/count-.5)*(fast?.0076:.0052);
        renderScene(t+dt);
        renderer.autoClear=i===0;
        renderer.setRenderTarget(shutter);renderer.render(fx,flat);
        renderer.autoClear=clear;
      }
    }else renderScene(t);
    U.seconds.value=t;
    let prev=count>1?shutter:main;quad.material=downsample;
    grade.uniforms.film.value=prev.texture;
    for(let layer of levels){
      downsample.uniforms.src.value=prev.texture;
      downsample.uniforms.first.value=layer===levels[0]?1:0;
      downsample.uniforms.px.value.set(1.18/prev.width,1.18/prev.height);
      renderer.setRenderTarget(layer);renderer.render(fx,flat);prev=layer;
    }
    quad.material=grade;renderer.setRenderTarget(null);renderer.render(fx,flat);
  }
}
