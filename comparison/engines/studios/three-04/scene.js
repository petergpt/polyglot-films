/* OFFSHORE WIND
   One translating frame, with s along the ridge and q across it.
   The crest is a closed turn in a continuous sheet, not a height map. */
function setup(THREE, renderer, width, height, final) {
  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(47.6, width/height, .045, 500);
  const v3 = (x,y,z) => new THREE.Vector3(x,y,z);
  const clamp = x => Math.min(1,Math.max(0,x));
  const ease = (a,b,x) => {let k=clamp((x-a)/(b-a));return k*k*(3-2*k)};
  let seed = 0x98ef33;
  function random(){seed = (Math.imul(1664525,seed)+1013904223)>>>0;return seed/4294967296}

  // Two small toroidal fields. Their only input is a seeded stream of numbers.
  function field(size,bytes) {
    const tex = new THREE.DataTexture(bytes,size,size);
    tex.wrapS = tex.wrapT = THREE.RepeatWrapping;
    tex.magFilter = THREE.LinearFilter;
    tex.minFilter = THREE.LinearMipmapLinearFilter;
    tex.generateMipmaps = true;
    tex.needsUpdate=true;
    return tex;
  }
  function turbulences(){
    const n=512, m=n-1, b=new Uint8Array(4*n*n), f=new Float32Array(n*n);
    const f01=x=>x*x*(3-2*x);
    for(let period=4;period<=256;period*=2){
      const a = Float32Array.from({length:period*period},()=>random()-.5);
      const gain = .55*Math.pow(4/period,.57);
      for(let y=0;y<n;y++) {
        const py=y*period/n, iy=py|0, j=(iy+1)%period, yy=f01(py-iy);
        for(let x=0;x<n;x++){
          const px=x*period/n, ix=px|0, k=(ix+1)%period, xx=f01(px-ix);
          const lo=a[iy*period+ix]*(1-xx)+xx*a[iy*period+k];
          const hi=a[j*period+ix]*(1-xx)+xx*a[j*period+k];
          f[y*n+x]+=((1-yy)*lo+yy*hi)*gain;
        }
      }
    }
    for(let y=0;y<n;y++) for(let x=0;x<n;x++){
      const p=y*n+x;
      const dx=f[y*n+((x+1)&m)]-f[y*n+((x-1)&m)];
      const dy=f[((y+1)&m)*n+x]-f[((y-1)&m)*n+x];
      b[4*p]=256*random();
      b[4*p+1]=255*clamp(.5+1.13*f[p]);
      b[4*p+2]=255*clamp(.5+6.2*dx);
      b[4*p+3]=255*clamp(.5+6.2*dy);
    }
    return field(n,b);
  }
  function cells(){
    const n=512,m=32, b=new Uint8Array(4*n*n), a=Float32Array.from({length:3*m*m},random);
    for(let y=0;y<n;y++) for(let x=0;x<n;x++){
      const u=x*m/n,v=y*m/n, p=(u|0),q=(v|0);
      let d=9, e=9,r=0;
      for(let j=q-1;j<=q+1;j++) for(let i=p-1;i<=p+1;i++){
        const k=3*((i&31)+m*(j&31)), dx=i+.08+.84*a[k]-u,dy=j+.08+.84*a[k+1]-v;
        const dd=dx*dx+dy*dy;
        if(dd<d){e=d;d=dd;r=a[k+2]}
        else if(dd<e)e=dd;
      }
      const k=4*(y*n+x);
      b[k]=255*clamp((Math.sqrt(e)-Math.sqrt(d))*1.6);
      b[k+1]=255*clamp(Math.sqrt(d));
      b[k+2]=255*r;b[k+3]=255;
    }
    return field(n,b)
  }
  const uniforms = {
    t:{value:0}, noiseTex:{value:turbulences()}, bubbleTex:{value:cells()},
    sunDir:{value:v3(.575,.112,-1).normalize()},
    size:{value:new THREE.Vector2(width,height)}
  };

  const common = /* glsl */`
    uniform float t;
    uniform vec3 sunDir;
    uniform vec2 size;
    uniform sampler2D noiseTex;
    uniform sampler2D bubbleTex;
    const float sn=.670, cs=.74236173;
    const vec3 along = vec3(cs,0.,-sn), across=vec3(sn,0.,cs), up=vec3(0,1,0);
    const float PI=3.141592654;
    float sat(float a){return clamp(a,0.,1.);}
    float sq(float x){return x*x;}
    vec2 rot(vec2 x){return mat2(.8,-.6,.6,.8)*x;}
    float seaDistance(){return 28.9-2.20*t+1.64*max(t-3.17,0.)*smoothstep(3.17,4.72,t);}
    vec3 toWorld(float s,float q,float h){
      return s*along+across*q+vec3(0.,h,-seaDistance());
    }
    float hash1(vec2 p){
      vec2 i=floor(p), f=fract(p);
      return textureLod(noiseTex,(i+f*f*(3.-2.*f)+.5)/512.,0.).r;
    }
    float cloud(vec2 v){return textureLod(noiseTex,v*.25,0.).g;}
    float fb(vec2 v){return texture(noiseTex,v*.25).g;}
    vec2 rough(vec2 v){return texture(noiseTex,v*.25).ba-.5;}
  `;
  const shade=common+`
    vec3 tone(vec3 c){
      c = max(vec3(.00005),c);
      c = (c*(2.51*c+.03))/(c*(2.43*c+.59)+.14);
      return clamp(c,0.,1.);
    }
    vec3 finish(vec3 c){
      vec2 uv = gl_FragCoord.xy/size;
      c *= 1.045-.31*dot(uv-.5,uv-.5);
      float g=fract(52.982*fract(dot(gl_FragCoord.xy+floor(24.*t),vec2(.06711056,.00583715))));
      return pow(tone(c),vec3(.4545))+(g-.5)*.009;
    }
  `;
  const skyColor = /* glsl */`
    vec3 air(vec3 d) {
      float h=max(.0,d.y), dist=length(d-sunDir);
      float halo=exp(-3.8*dist);
      vec3 horizon=mix(vec3(.66,.8,.86),vec3(1.46,.613,.192),exp(-1.62*dist));
      vec3 sky=mix(horizon,vec3(.023,.071,.16),1.-exp(-h*5.3));
      sky+=vec3(1.,.48,.19)*halo*(.47+.36*exp(-9.*h));
      sky+=vec3(1.,.68,.31)*(.0044/(.0047+dist*dist));
      return sky;
    }
    vec3 sunlight(vec3 d){
      float dst=length(d-sunDir);
      return vec3(1.,.77,.42)*(1.05*exp(-32.*dst)+27.*(1.-smoothstep(.0171,.0186,dst)));
    }
    vec3 skyField(vec3 d) {
      vec3 c=air(d);
      vec2 p=(d.xz/vec2(1.,1.65))/(max(.0,d.y)+.095)+vec2(-.005,.008)*t;
      vec2 a=rot(p*.69);
      float w=fb(a+vec2(.35,.01));
      float m=fb(p*.5+.12*w)+.32*(fb(p*1.3-.05*w)-.5)+.14*(fb(p*3.7)-.5);
      float f=smoothstep(.48,.8,m)*smoothstep(.012,.13,d.y);
      vec3 cl=mix(vec3(.35,.43,.545),vec3(.84,.495,.335),exp(-2.7*length(d-sunDir)));
      c=mix(c,cl+.4*air(d),f*.57);
      float st=fb(p*vec2(.46,1.65)+w*.08);
      c+=.085*(st-.48)*smoothstep(.1,.29,d.y);
      float vapor=fb(d.xy*vec2(8.2,37.)+vec2(-.018,.002)*t);
      float strata=smoothstep(.45,.81,.54*vapor+.46*fb(p*vec2(1.13,1.86)));
      float belt=exp(-sq((d.y-.055)/.072))*smoothstep(.0,.035,d.y);
      c=mix(c,c*vec3(.86,.72,.62)+vec3(.09,.037,.012),belt*strata*.62);
      return c+sunlight(d);
    }
    vec3 haze(vec3 c,vec3 d,float distance){
      float forward=pow(max(dot(d,sunDir),0.),9.);
      float fall=1.-exp(-max(0.,distance-7.)*(.0018+.0007*forward));
      c=mix(c,air(d)*.69,fall);
      c+=vec3(1.,.54,.21)*(.0035/(.012+sq(length(d-sunDir))));
      return c;
    }
  `;
  const sky = new THREE.Mesh(
    new THREE.SphereGeometry(330,40,24),
    new THREE.ShaderMaterial({
      uniforms, side:THREE.BackSide,depthWrite:false,
      vertexShader:`
        varying vec3 ray;
        void main(){ray=position;gl_Position=projectionMatrix*viewMatrix*vec4(position+cameraPosition,1.);}
      `,
      fragmentShader:shade+skyColor+`
        varying vec3 ray;
        void main(){gl_FragColor=vec4(finish(skyField(normalize(ray))),1.);}
      `
    })
  );
  sky.frustumCulled=false;sky.renderOrder=-10;scene.add(sky);

  const crest = /* glsl */`
    // Analytic state, shared by the water, fragments of foam and spindrift.
    struct State {float tau;float k;float scale;float h;float hook;float L;float drop;float trough;float s;};
    State profile(float s){
      State a;
      float z=s+sn*(seaDistance()-28.9);
      a.s=z;
      float flutter=.078*sin(z*1.09+.59*t)+.048*sin(z*2.3-.73*t)+.16*(hash1(vec2(.31*z,.33*t))-.5);
      a.tau=t-.116*(s+13.42)-.108*max(0.,s+9.2)*smoothstep(1.72,4.95,t)+.55*flutter;
      float shoulder=1.-smoothstep(-4.,34.,s+.85*sin(z*.39+.32*t));
      a.k=.09+.91*shoulder;
      a.scale=.40+.60*a.k;
      a.trough=-1.22*a.k;
      float steep = smoothstep(-3.3,1.7,a.tau);
      float collapse=smoothstep(3.35,5.78,a.tau);
      float high=5.30+3.70*steep-8.1*collapse;
      float ripple= .26*sin(.42*z-.48*t)+.12*sin(1.08*z+.9*t)+.092*sin(2.9*z-.79*t)
                  +.27*(hash1(vec2(z*1.6,t*.61))-.5);
      a.h=(high+ripple)*a.k;
      float p=sat((a.tau-.05)/3.70);
      a.hook=smoothstep(.085,.48,p);
      a.L=a.scale*(.94+6.96*p+.32*flutter+1.65*smoothstep(3.75,5.1,a.tau));
      a.drop=mix(.54*a.k,a.h-a.trough+.24,p*p);
      return a;
    }
    vec2 bez(vec2 a,vec2 b,vec2 c,vec2 d,float x){
      float k=1.-x;
      return k*k*k*a+3.*x*k*k*b+3.*x*x*k*c+x*x*x*d;
    }
    vec2 section(State a,float u) {
      float H=a.h, L=a.L, R=a.scale, W=a.hook, Y=a.trough;
      float nose=H-a.drop;
      float qMin=mix(4.4,-1.64,W)*R;
      float qC=mix(1.91*R,L-1.15*R,W);
      float qD=mix(2.94,.18,W)*R;
      float yC=mix(H*.826,nose-.24*R,W);
      float yD=H*mix(.715,.847,W);
      float qF=R*mix(12.4,7.64,W);
      if(u<0.)return vec2(-32.+u*65.,0.);
      if(u<1.)return bez(vec2(-32.,0.),vec2(-15.,0.),vec2(-6.*R,H),vec2(0.,H),u);
      if(u<2.)return bez(vec2(0.,H),vec2(L*.51,H),vec2(L,nose+.63*a.drop),vec2(L,nose),u-1.);
      if(u<3.)return bez(vec2(L,nose),vec2(L,nose-mix(.065*H,.71*R,W)),
               vec2(qC+mix(-.37,.42,W)*R,yC+mix(.047*H,-.57*R,W)),vec2(qC,yC),u-2.);
      if(u<4.)return bez(vec2(qC,yC),vec2(qC+mix(.42,-.68,W)*R,yC+mix(-.059*H,.91*R,W)),
                vec2(mix(2.43*R,qD+(qC-qD)*.61,W),yD+.056*H*(1.-W)),vec2(qD,yD),u-3.);
      if(u<5.)return bez(vec2(qD,yD),vec2(mix(3.42,-.91,W)*R,yD-.058*H*(1.-W)),
               vec2(qMin-.4*R*(1.-W),.658*H),vec2(qMin,.49*H),u-4.);
      if(u<6.)return bez(vec2(qMin,.49*H),vec2(qMin+.71*R*(1.-W),.165*H),
                vec2(mix(7.35,1.68,W)*R,Y),vec2(qF,Y),u-5.);
      if(u<7.)return bez(vec2(qF,Y),vec2(qF+3.58,Y),vec2(qF+6.34,0.),vec2(qF+10.6,0.),u-6.);
      if(u<8.)return vec2(qF+10.6+(u-7.)*22.,0.);
      return vec2(qF+32.6+(u-8.)*81.,0.);
    }
    vec3 shortSea(vec2 st){
      vec3 w=vec3(0.);
      st+=.30*vec2(hash1(st*.46-.21*t),hash1(st*.55+.24*t))-.15;
      vec4 phase=vec4(dot(st,vec2(.48,1.14))+.94*t,
        dot(st,vec2(-1.72,.95))+.89*t+1.2,
        dot(st,vec2(2.51,2.67))-1.62*t,
        dot(st,vec2(-2.66,4.87))+1.98*t+1.4);
      vec4 height=vec4(.145,.104,.064,.032);
      vec4 slopes=cos(phase)*height;
      w.y=dot(sin(phase),height);
      w.x=dot(slopes,vec4(.33,-.66,.58,-.47));
      w.z=dot(slopes,vec4(.76,.39,.61,.78));
      w.y+=.035*sin(st.x*4.39-st.y*6.3+1.99*t)+.018*sin(st.x*9.87+st.y*5.71-2.38*t);
      w.y+=.087*sin(st.x*.78-st.y*.64+.68*t)+.025*sin(st.x*5.73-st.y*1.43-1.16*t);
      w.y+=.133*(cloud(st*.82-vec2(.101,.21)*t)-.48);
      return w;
    }
    vec3 sheet(float s,float u,State a){
      vec2 Q=section(a,u);
      float wrap=smoothstep(.2,.99,u)*(1.-smoothstep(4.9,6.14,u))*a.k;
      float face=smoothstep(2.96,4.29,u)*(1.-smoothstep(5.26,6.,u));
      vec3 w=shortSea(vec2(a.s,Q.x-1.58*t));
      float fold=.28*(cloud(vec2(.95*a.s,.41*u-t*.39))-.5)+.065*sin(3.68*a.s+2.*u-1.06*t);
      float drag=.24*sin(1.15*a.s+.77*u-1.5*t)+.086*sin(3.56*a.s+1.78*u-t);
      float lipNoise=smoothstep(1.32,2.02,u)*(1.-smoothstep(3.,3.79,u))*a.hook;
      float scallop=.22*sin(4.*a.s+u+t)+.39*(cloud(vec2(a.s*1.82,u*.4-t*.5))-.5);
      Q.y+=mix(w.y,fold*.62,wrap)+lipNoise*scallop;
      Q.x+=mix(w.z,drag*.47+fold+.110*face*sin(.87*a.s+Q.y-t),wrap);
      float tail=smoothstep(3.74,4.42,a.tau)*smoothstep(1.,2.,u)*(1.-smoothstep(3.,4.57,u));
      Q.y-=tail*2.;
      return toWorld(s+w.x*(1.-wrap),Q.x,Q.y);
    }
  `;
  function steps(a,segments){
    const values=[a];
    for(const [b,n] of segments){
      for(let j=1;j<=n;j++) values.push(a+(b-a)*j/n);
      a=b;
    }
    return values;
  }
  function grid(xs,ys){
    const n=xs.length,m=ys.length, pos=new Float32Array(n*m*3), idx=new Uint32Array((n-1)*(m-1)*6);
    for(let i=0;i<n;i++) for(let j=0;j<m;j++) {
      let p=i*m+j;
      pos[3*p]=xs[i];pos[3*p+1]=ys[j];
      if(i+1<n&&j+1<m) {
        let k=6*(i*(m-1)+j);
        idx[k]=p;idx[k+1]=p+1;idx[k+2]=p+m;
        idx[k+3]=p+m;idx[k+4]=p+1;idx[k+5]=p+m+1;
      }
    }
    const g = new THREE.BufferGeometry();
    g.setAttribute('position',new THREE.BufferAttribute(pos,3));
    g.setIndex(new THREE.BufferAttribute(idx,1));
    return g;
  }
  const vary=`
    varying vec3 P;
    varying vec3 N;
    varying vec3 T;
    varying vec4 water;
    varying vec4 act;
    varying float chop;
  `;
  const waterVert = common+crest+vary+/* glsl */`
    void main(){
      float s=position.x, u=position.y;
      State a=profile(s);
      P=sheet(s,u,a);
      float ds=.017;
      vec3 dx=sheet(s+ds,u,profile(s+ds))-sheet(s-ds,u,profile(s-ds));
      vec3 dy=sheet(s,u+.002,a)-sheet(s,u-.002,a);
      N=normalize(cross(dy,dx));
      T=normalize(dx);
      float Q=dot(P+vec3(0.,0.,seaDistance()),across);
      water=vec4(a.s,u,Q,a.k);
      act=vec4(a.tau,a.h,a.L,a.hook);
      chop=P.y-section(a,u).y;
      gl_Position=projectionMatrix*viewMatrix*vec4(P,1.);
    }
  `;
  const waterFrag = shade+skyColor+vary+/* glsl */`
    void main(){
      float z=water.x,u=water.y,q=water.z,k=water.w;
      float tau=act.x,H=act.y,L=act.z,hook=act.w;
      vec3 V=normalize(cameraPosition-P), D=-V;
      float dist=distance(P,cameraPosition);
      float face=smoothstep(.27,.88,u)*(1.-smoothstep(5.28,6.1,u));
      float crest=smoothstep(.64,1.52,u)*(1.-smoothstep(3.18,3.95,u));
      float pool=smoothstep(5.45,6.2,u);
      float broken=smoothstep(3.39,4.7,tau);
      float chaos=smoothstep(2.7,3.87,tau);
      float height=sat((P.y+1.22*k)/(H+1.22*k));
      vec2 small=vec2(z,q-1.62*t);
      vec2 arc=vec2(z,(u-3.)*3.8+1.19*t+.036*sin(z*3.76+u*2.+t));
      vec2 flow=arc*vec2(.88,.44);
      vec2 curl=vec2(fb(flow*.96+.52),fb(rot(flow*.73)))-.5;
      flow+=curl*.076;
      vec2 crossSea=rot(small)*vec2(.73,1.33);
      vec2 wind=vec2(.26,.58)*t;
      vec2 sea0=rough(small*.075-.07*wind)*.53+
                rough(crossSea*.166-.3*wind)*.38+
                rough(rot(crossSea)*.517+.42*wind)*.32+
                rough(small*1.62+.45*wind)*.28;
      vec2 lip0=rough(flow*.106-.085*wind)*.37+
                rough(rot(flow)*.26+.071*wind)*.33+
                rough(flow*.819-.12*wind)*.29+
                rough(flow*2.73-.2*wind)*.32;
      vec2 slope=mix(sea0,lip0,face);
      vec2 streak=flow*vec2(2.4,.87)+.13*curl;
      vec2 facet=vec2(fb(streak-.21*t),fb(rot(streak*1.39)+.341*t))-.5;
      slope+=facet*face*vec2(.33,.23)+rough(arc*.057)*.11*face;
      // Short capillary waves travel across the gravity waves and the
      // shorter axis of the striations pulled down the water curtain.
      vec2 closeup=mix(small,vec2(z,1.19*P.y+.42*q+.31*u),face);
      float scale=length(fwidth(closeup));
      vec2 caps=rot(closeup*vec2(8.14,6.9))-.96*wind+.19*curl;
      vec2 cap1=vec2(hash1(caps),hash1(caps*.94+.6))-.5;
      vec2 cap2=vec2(hash1(2.56*rot(caps)+wind),hash1(2.71*caps-wind))-.5;
      vec2 cap3=vec2(hash1(closeup*vec2(4.,2.7)+.21*t),hash1(closeup*vec2(2.9,3.8)-.44*t))-.5;
      slope+=.126*cap3*(1.-smoothstep(.11,.4,scale));
      slope+=.196*cap1*(1.-smoothstep(.057,.23,scale));
      slope+=.15*cap2*(1.-smoothstep(.02,.087,scale));
      slope*=.79+.31*chaos*crest;
      vec3 n0=normalize(N), tangent=normalize(T), bitangent=normalize(cross(tangent,n0));
      if(dot(V,n0)<0.)n0=-n0;
      vec3 n=normalize(n0+tangent*slope.x+bitangent*slope.y);
      float nv=sat(dot(n,V));
      vec3 R=reflect(D,n);
      float frontal=sat(dot(D,sunDir));
      float facing=sat(dot(n,across));
      // Approximate the horizon of the wave seen in its own foreground.
      float toward=max(.001,-dot(R,across));
      float crown=H*(1.-.71*smoothstep(0.,27.,q*dot(R,along)/toward));
      float obstruction=(crown-P.y)*toward/max(1.,q);
      float shadow=1.-smoothstep(obstruction-.27,obstruction+.06,R.y);
      shadow*=pool*(1.-broken*.67);
      float dark=hook*smoothstep(3.,3.87,u)*(1.-smoothstep(5.2,6.28,u));
      float fold=hook*smoothstep(.93,1.92,u)*(1.-smoothstep(3.42,4.28,u));
      float underside=(1.-smoothstep(-.49,.1,n0.y))*face;
      float skyVis=smoothstep(-.2,.26,R.y)*(1.-.94*shadow)*(1.-.80*dark);
      skyVis*=1.-.78*underside;
      vec3 reflected=mix(vec3(.019,.065,.075)*(1.-.78*dark),air(R),skyVis);
      float fresnel=.021+.979*pow(1.-nv,5.);
      fresnel*=1.-.36*face*(1.-hook);
      float satSun=exp(-1.85*length(sunDir-D));
      float fray=fb(flow*.68+.07*curl)-.5;
      float twist=fb(flow*vec2(1.4,.41)+fray*.19)-.5;
      float bands=.58+.84*fray+.36*twist+.17*sin(arc.x*2.9+arc.y*.45+fray*1.83);
      // Scattered shafts carried through the back of the ridge. They bend
      // in the rolling lip as the local optical path grows and shortens.
      vec2 lightUV=vec2(z*.49-.39*P.y-.067*q+.32*t,P.y*.103+q*.143+.09*t);
      lightUV+=.19*curl+.14*fray;
      float shafts=.59*fb(lightUV)+.26*fb(lightUV*2.71+.09*t)+.15*fb(lightUV*6.5-.21*t);
      float caustic=1.-smoothstep(.018,.116,abs(shafts-.51-.11*fray));
      bands+=(shafts-.5)*1.11+caustic*.105;
      float tip=exp(-.64*abs(u-2.3));
      float lens=smoothstep(.01,.97,height+.22*twist);
      float green=sat(.25+.78*facing+.34*tip);
      float thin=(.061+1.08*lens*lens+.397*tip)*(.43+bands*.78)*(.29+satSun*1.83);
      thin*=.74+.31*green+.083*twist;
      thin*=1.-.78*dark;
      vec3 deep=mix(vec3(.002,.024,.04),vec3(.011,.136,.118),height);
      deep*=1.-.91*dark;
      vec3 transmission=mix(vec3(.003,.222,.122),vec3(.220,.54,.119),sat(1.48*satSun-.21));
      vec3 waterLight=deep+transmission*thin*(.39+.68*face);
      waterLight+=vec3(.011,.14,.076)*caustic*face*(.37+lens)*smoothstep(.45,.76,shafts)*(.28+.72*satSun);
      waterLight+=vec3(.013,.097,.089)*smoothstep(.21,.9,n.y)*height;
      waterLight*=.77+.23*(1.-shadow);
      vec3 col=mix(waterLight,reflected,fresnel);
      // The glints have a finite angular radius even at a grazing angle.
      float sd=length(R-sunDir);
      float spec=(13.*exp(-sq(sd*34.))+1.85*exp(-sq(sd*14.))+.23*exp(-sq(sd*5.)));
      spec*=1.-.22*face*(1.-hook);
      col+=vec3(1.,.694,.35)*spec*(.37+.71*fresnel)*(1.-shadow*.99)*(1.-.98*dark);
      // Running lace recedes on the surface. A second field travels with the lip.
      vec2 foamCoord=mix(small+vec2(.031*t,.16*t),flow*vec2(1.,.84),face);
      float foamOpacity=fb(foamCoord*.91);
      float speck=fb(foamCoord*6.31-.15*t);
      vec2 lace=foamCoord+.235*vec2(fb(foamCoord*.51),fb(foamCoord*1.08+.39));
      vec3 cell=texture(bubbleTex,lace*.095).rgb;
      float wet=fb(foamCoord*2.01+.04*t);
      float threads=1.-smoothstep(.02,.17,cell.r+.22*(speck-.5));
      float whites=foamOpacity*.43+wet*.34+speck*.23;
      float brokenCell=fb(foamCoord*.43+.21*curl);
      float old=smoothstep(.588,.728,whites+.093*threads+.33*(brokenCell-.5))*(.22+.78*threads);
      float scum=old*(.13+.58*pool)+.147*threads*smoothstep(.5,.69,whites+.22*(brokenCell-.5))*pool;
      // Flecks of old foam caught on secondary wavelets just above the lens.
      vec2 wrack=small*vec2(.61,1.17)+vec2(-.08,.12)*t;
      float lather=fb(wrack+.16*curl);
      float bubbleField=texture(bubbleTex,rot(lace)*.234).r;
      float spindles=1.-smoothstep(.02,.28,bubbleField);
      float cap=smoothstep(.168,.36,chop+.077*(lather-.5));
      float bubbles=threads*.52+spindles*.33+speck*.17;
      float taper=smoothstep(.41,.68,whites+.34*(lather-.5)+.29*bubbles);
      scum+=pool*cap*taper*(.19+.67*bubbles);
      scum+=pool*smoothstep(.639,.78,lather+.11*threads+.09*speck-.051)*bubbles*.65;
      float tear=smoothstep(.88,1.9,u)*(1.-smoothstep(2.28,3.64,u));
      float rim=smoothstep(.55,.78,whites+.105*tear+.031*chaos)*tear;
      scum+=rim*(.24+.34*chaos)*(.31+.69*hook);
      scum+=.24*old*smoothstep(.1,.61,face)*smoothstep(.51,.9,height);
      float streakFoam=smoothstep(.49,.73,.36*fb(streak*.47-.13*t)+.36*fb(streak*2.1+.068*t)+.28*speck);
      scum+=.19*face*streakFoam*(.31+.69*threads)*(.28+.72*height);
      scum+=.17*tear*streakFoam*chaos;
      float frill=smoothstep(.34,.75,whites+.194*fray+.116*cap1.x+.13*bubbles);
      scum+=smoothstep(.28,.91,face)*frill*.12*bubbles*(.25+.75*height);
      float edge=exp(-5.6*abs(u-2.45+.37*twist));
      scum+=edge*hook*(.12+.79*frill)*(.45+.55*bubbles);
      float seaBore=smoothstep(3.51,3.88,tau);
      float flood=(8.25+3.43*max(0.,tau-3.69))*(.44+.56*k);
      float trail=seaBore*smoothstep(-1.,1.,flood-q+(wet-.49)*2.3);
      scum+=trail*smoothstep(.24,.71,whites+.16*threads)*(1.-.93*face*(1.-broken));
      vec3 foam=mix(vec3(.13,.23,.245),vec3(.73,.85,.84),sat(n.y*.57+.42));
      foam+=vec3(.68,.39,.14)*satSun;
      foam*=.68+.62*whites;
      foam*=1.-.69*dark;
      col=mix(col,foam,sat(scum));
      gl_FragColor=vec4(finish(haze(col,D,dist)),1.);
    }
  `;
  const detail=final?1:.76;
  const nsteps=segments=>segments.map(([b,n])=>[b,Math.round(n*detail)]);
  const sx=steps(-100,nsteps([[-30,35],[-18,62],[15,512],[34,127],[70,79],[235,75]]));
  const uy=steps(-2,nsteps([[0,48],[.7,56],[1,26],[2,52],[3,28],[4,52],[5,42],[6,74],[7,99],[8,67],[10,41]]));
  const sea=new THREE.Mesh(grid(sx,uy),new THREE.ShaderMaterial({
    uniforms,vertexShader:waterVert,fragmentShader:waterFrag,side:THREE.DoubleSide
  }));
  sea.frustumCulled=false;
  scene.add(sea);

  const roller = /* glsl */`
    // A rolling broken front. Coordinates on the foam are advected around it.
    vec4 bore(vec2 st, float lane) {
      float s=st.x;
      State a=profile(s);
      float d=a.tau-3.66-.46*lane;
      float dt=max(d,0.);
      float z=s+sn*(seaDistance()-28.9);
      float m=smoothstep(-.08,.19,d);
      float age=1.-exp(-dt*3.65);
      float high=(4.52*age-.77*dt)*a.k;
      float alpha=(st.y-.52)*3.96;
      float sa=sin(alpha),ca=cos(alpha);
      vec2 uv=vec2(z,st.y*7.3-3.48*t+.77*d)+vec2(5.,2.)*lane;
      vec2 bent=uv+vec2(.27*hash1(uv*1.14),.38*hash1(uv*1.06+1.31));
      float swell=hash1(bent*vec2(1.05,.94))-.5;
      float mid=hash1(rot(bent)*2.72+vec2(.09*t,-.3*t))-.5;
      float small=hash1(bent*6.38+vec2(.13*t,-.17*t))-.5;
      float turbulent=textureLod(noiseTex,bent*.56,2.15).g-.5;
      float splashes=(.34*swell+.128*mid+.043*small+.086*turbulent);
      float lobes=.18*sin(z*2.23+1.99*t)+.23*(hash1(vec2(z*2.01,t*.77))-.5);
      float q0=7.49+.82*dt+.30*sin(z*1.31+1.1*t);
      float radius=.37+1.13*age+.13*dt;
      float sector=sin(z*1.28-.79*t)*.33+.17*sin(z*3.07+t*1.92);
      if(lane>.5){
        q0+=1.29+.41*age+.32*sector;
        radius*=.67;
        high=(2.47-.23*dt+.46*sin(z*3.02+1.6*t))*age*a.k;
      }
      float q=a.scale*(q0+radius*sa+.75*ca*age+lobes*.58
            +((1.34*sa+.41*ca)*splashes+.19*sin(3.1*alpha+z))*m);
      float h=a.trough+(high+.17)*ca+(sector+lobes+(2.25*ca-.71*sa)*splashes)*a.k*m-3.3*(1.-m);
      return vec4(toWorld(s+.092*age*mid+.031*turbulent,q,h),splashes);
    }
  `;
  const boreVary=`
    varying vec3 bP;
    varying vec3 bN;
    varying vec4 foamPart;
  `;
  for(const lane of [0,1]){
  const breaker=new THREE.Mesh(
    grid(steps(-24,nsteps([[-14,122],[11,667],[18,63]])),steps(0,nsteps([[1,210]]))),
    new THREE.ShaderMaterial({uniforms,side:THREE.DoubleSide,defines:{LANE:lane.toFixed(1)},
    vertexShader:common+crest+roller+boreVary+`
      void main(){
        vec2 uv=position.xy;
        vec4 f=bore(uv,LANE);
        bP=f.xyz;
        vec3 ds=bore(uv+vec2(.032,0.),LANE).xyz-bore(uv-vec2(.032,0.),LANE).xyz;
        vec3 dv=bore(uv+vec2(0.,.0046),LANE).xyz-bore(uv-vec2(0.,.0046),LANE).xyz;
        bN=normalize(cross(dv,ds));
        State a=profile(uv.x);
        foamPart=vec4(a.s+5.*LANE,uv.y*7.3-3.48*t+.77*(a.tau-3.66)+2.*LANE,f.w,uv.y);
        gl_Position=projectionMatrix*viewMatrix*vec4(bP,1.);
      }
    `,
    fragmentShader:shade+skyColor+boreVary+`
      void main(){
        vec3 D=normalize(bP-cameraPosition);
        vec2 uv=foamPart.xy;
        vec3 n=normalize(bN);
        if(dot(n,D)>0.)n=-n;
        vec3 source=bP+up*(.21*t)+along*(.16*t)-across*(.87*t);
        vec2 world=vec2(dot(source,along)+.37*source.y,source.y-.37*dot(source,across));
        vec2 ground=vec2(dot(source,across),dot(source,along))+.29*source.y;
        vec2 crease=vec2(fb(world*1.47+.23),fb(ground*.96+.151*t))-.5;
        float wet=fb(world*1.62+.32*crease);
        float soft=fb(rot(ground)*4.72-.61*t);
        float rind=fb(world*12.94+crease*.71-.29*t);
        float spark=fb(rot(world)*26.59+.26*t);
        float pocket=foamPart.z+(wet-.5)*.28+(soft-.5)*.2+(rind-.5)*.16;
        float shade=sat(.45+.156*n.y+.106*dot(n,sunDir)+pocket*.96+.135*spark);
        float toe=smoothstep(-1.1,.52,bP.y);
        float radiance=exp(-1.9*length(D-sunDir));
        vec3 base=mix(vec3(.021,.068,.082),vec3(.86,.98,1.04),shade*shade);
        base*=.51+.49*toe;
        base+=vec3(.79,.502,.198)*radiance*(.08+.55*shade)*(.27+.73*toe);
        base+=vec3(.16,.17,.145)*sat(rind+spark-1.)*shade;
        gl_FragColor=vec4(finish(haze(base,D,distance(bP,cameraPosition))),1.);
      }
    `
    })
  );
  breaker.frustumCulled=false;
  scene.add(breaker);
  }

  // The smallest airborne water has a light-catching core and an outer halo.
  // Larger clumps use a dissolving, internally shaded, turbulent profile.
  const pVary=`
    varying vec3 vSeed;
    varying vec2 disc;
    varying vec4 ink;
  `;
  function spume(count, mode, kind, order) {
    const plane=new THREE.InstancedBufferGeometry();
    plane.setAttribute('position', new THREE.Float32BufferAttribute([-1,-1,0,1,-1,0,1,1,0,-1,1,0],3));
    plane.setIndex([0,1,2,0,2,3]);
    const init = new Float32Array(count*4);
    const speed = new Float32Array(count*4);
    for(let i=0;i<count;i++){
      init[4*i]=mode===2 ? -19+random()*31 : (mode===4 ? -17+random()*20 : -22+random()*49);
      for(let j=1;j<4;j++)init[4*i+j]=random();
      for(let j=0;j<4;j++)speed[4*i+j]=random();
    }
    plane.setAttribute('life',new THREE.InstancedBufferAttribute(init,4));
    plane.setAttribute('ballistic',new THREE.InstancedBufferAttribute(speed,4));
    plane.instanceCount=count;
    const mat=new THREE.ShaderMaterial({
      uniforms,defines:{MODE:mode,KIND:kind},transparent:true,depthTest:true,depthWrite:false,
      vertexShader:common+crest+roller+pVary+/* glsl */`
        attribute vec4 life;
        attribute vec4 ballistic;
        void main(){
          float s=life.x, b=life.y, c=life.z, f=life.w;
          float r=ballistic.x, l=ballistic.y, j=ballistic.z, p=ballistic.w;
          float cycle=.63+.78*l;
          float age=fract(b+t/cycle);
          float alive=smoothstep(.0,.09,age)*(1.-smoothstep(.62,1.,age));
          float rad=.01, angle=0., ratio=1., alpha=1.;
          float flare=.5;
          State a=profile(s);
          float tau=a.tau;
          float energy=(1.-smoothstep(3.59,4.34,tau))*smoothstep(.12,.68,a.k);
          float d=max(0.,tau-3.62);
          float level=.85;
          vec3 wc;
          #if MODE == 0
            // Offshore. Water stripped from the top travels to leeward.
            float g=sin(PI*age);
            float gust=.65+.25*sin(.88*a.s-1.1*t)+.36*hash1(vec2(a.s*.8,t*.67));
            float loft=gust*(.74+1.92*j*j+.76*max(0.,sin(a.s*2.81+t)));
            float h=a.h+loft*g+(.52*r-.05)+1.07*age-.37*age*age;
            float q=.58*c+1.31*(f-.42)-age*(.69+5.12*r);
            float dx=-age*(1.9+3.49*l)+.71*age*sin(a.s+j+t);
            wc=toWorld(s+dx,q,h);
            angle= -.37+.48*age+(f-.5)*.37;
            flare=.63;
            #if KIND == 0
              rad=.089+.26*c*c+.27*age;
              ratio=2.22+1.53*j;
              alpha=.23*alive*energy*(.44+.74*gust);
            #else
              rad=.002+.016*pow(c,4.);
              ratio=1.2+.85*l;
              alpha=.69*alive*energy;
            #endif
          #elif MODE == 1
            // Shreds fall at the leading edge of the hook.
            float x=1.44+.83*f+.49*p;
            vec2 off=section(a,x);
            float forward=(.17+.93*j*j)*age;
            float h=off.y+.22*(p-.5)+.38*sin(a.s*4.+x+t)*a.hook-age*age*(.34+1.52*r);
            float q=off.x+forward;
            wc=toWorld(s+.22*(l-.5)*age,q,h);
            angle=-1.56+.37*l;
            float lip=energy*(.13+.87*a.hook);
            flare=.48;
            #if KIND == 0
              rad=.053+.154*c+.083*age;
              ratio=1.62+.63*p;
              alpha=.21*alive*lip;
            #else
              rad=.002+.016*pow(c,3.);
              ratio=1.16+2.*j;
              alpha=.94*alive*lip;
            #endif
          #elif MODE == 4
            // A jet leaves the seam only once, unlike the continuing aeration.
            float dt=tau-3.66-.24*b-.057*r;
            float duration=.83+.44*l;
            if(dt<=0.||dt>=duration){gl_Position=vec4(2.,2.,2.,1.);return;}
            age=dt/duration;
            float bunch=hash1(vec2(s*1.41,4.73));
            float pulse=.71+.7*bunch;
            float speed=(5.6+4.17*f*f)*pulse;
            float xdt=dt*(.22+.93*j+.81*sin(s*2.26));
            float h=a.trough+.13+speed*dt-3.87*dt*dt;
            float q=7.61*a.scale+(1.42+2.86*c)*dt-.41*dt*dt;
            wc=toWorld(s+xdt,q,h);
            angle=1.32-.71*age+.26*(r-.5);
            flare=.66;
            alive=smoothstep(.0,.12,age)*(1.-smoothstep(.49,1.,age));
            level=.43+.57*smoothstep(-.68,2.91,h);
            #if KIND == 0
              rad=.05+.14*c+.19*age;
              ratio=1.21+.47*p;
              alpha=.135*alive;
            #else
              rad=.001+.013*pow(c,4.);
              ratio=1.14+.83*l;
              alpha=.85*alive;
            #endif
          #elif MODE == 3
            float x=1.12+.24*j;
            vec2 off=section(a,x);
            float gust=cloud(vec2(a.s*.63,.41*t));
            float gate=smoothstep(.29,.735,gust);
            float dx=-age*(1.59+3.96*r);
            float h=off.y+.18*f+age*(1.34+2.31*gate+1.18*l)-age*age*1.03;
            float q=off.x+.21+r*.18-age*age*(.65+3.2*f);
            wc=toWorld(s+dx,q,h);
            angle=-.395+.31*age+.17*(p-.5);
            flare=.61;
            #if KIND == 0
              rad=.047+.143*c*c+.141*age;
              ratio=2.49+1.94*r;
              alpha=.31*alive*energy*(.26+1.04*gate);
            #else
              rad=.001+.009*pow(c,3.);
              ratio=1.23+.71*age;
              alpha=.91*alive*energy*(.28+.83*gate);
            #endif
          #else
            float hit=smoothstep(3.55,3.93,tau);
            if(hit<=.002){gl_Position=vec4(2.,2.,2.,1.);return;}
            float path=.37+.576*f;
            float lane=step(.62,l);
            hit*=smoothstep(3.57,3.95,tau-.46*lane);
            vec4 b0=bore(vec2(s,path),lane);
            float e=1.-smoothstep(.06,.95,d);
            float outA=(path-.43)*2.79;
            float h=cos(outA);
            float q=sin(outA);
            float plume=.96+.45*sin(a.s*3.2+1.4*t)+.67*hash1(vec2(a.s*1.38,t*.85));
            float lift=(.27+1.91*j*j)*plume*(.43+1.08*e);
            vec3 axis=normalize(vec3(.33*(p-.5),h,q)+vec3(0.,.05,.021));
            vec3 direction=axis.x*along+axis.y*up+axis.z*across;
            float push=.051+sin(PI*.79*age)*lift;
            wc=b0.xyz+direction*push+across*(j*age*.47)+along*(r-.5)*age*1.21;
            wc.y-=age*age*(.76+.64*c);
            angle=1.4-outA*.63-.71*age+(j-.5)*.52;
            flare=.19+.59*h;
            float low=smoothstep(-.72,2.9,wc.y);
            level=.34+.58*low+.061*cos(a.s*4.+t*2.1)+.22*cloud(vec2(a.s*.83,path*4.-t*1.61));
            level*=.61+.58*plume*.54;
            level=clamp(level,.344,1.22);
            #if KIND == 0
              rad=.094+.25*c+.21*age;
              ratio=1.18+.63*p;
              alpha=.121*alive*hit;
            #elif KIND == 1
              rad=.0019+.015*pow(c,3.);
              ratio=1.11+1.29*l;
              alpha=.79*alive*hit;
            #else
              wc=b0.xyz+direction*(.065+.34*age)+across*(j*.13*age);
              wc.y-=.26*age*age;
              rad=.051+.132*pow(c,2.)+.069*age;
              ratio=1.+.42*l;
              alpha=.47*alive*hit;
            #endif
          #endif
          vec4 viewP=viewMatrix*vec4(wc,1.);
          if(viewP.z>-.5||alpha<.001){gl_Position=vec4(2.,2.,2.,1.);return;}
          float worldPx=-2.*viewP.z/(size.y*projectionMatrix[1][1]);
          #if KIND == 1
            alpha*=min(1.,rad/(worldPx*.69));
            rad=max(rad,worldPx*.68);
          #endif
          vec2 anchor=position.xy*vec2(rad*ratio,rad);
          float ca=cos(angle), sa=sin(angle);
          viewP.xy+=mat2(ca,sa,-sa,ca)*anchor;
          vec3 D=normalize(wc-cameraPosition);
          float rim=exp(-1.83*length(D-sunDir));
          vec3 glow=mix(vec3(.41,.63,.69),vec3(.96,1.01,1.06),flare);
          glow+=vec3(1.42,.67,.24)*rim;
          glow*=(.72+.41*p)*level;
          #if KIND == 1
            glow*=.76+1.31*pow(f,4.)+1.45*rim;
          #endif
          ink=vec4(glow,alpha);
          disc=position.xy;
          vSeed=vec3(p*19.,r*11.,b+age);
          gl_Position=projectionMatrix*viewP;
        }
      `,
      fragmentShader:shade+pVary+/* glsl */`
        void main(){
          float dd=dot(disc,disc);
          if(dd>1.)discard;
          vec3 col=ink.rgb;
          float alpha=ink.a;
          #if KIND == 1
            alpha*=1.-smoothstep(.11,1.,dd);
          #else
            vec2 p=disc*vec2(1.33,.73)+vSeed.xy+vec2(-.72,.43)*vSeed.z;
            float a=fb(p),b=fb(rot(p)*2.84+.28*vSeed.z),c=fb(p*6.47+.23*vSeed.z);
            float l=.57*a+.26*b+.17*c;
            #if KIND == 0
              alpha*=pow(1.-dd,1.7)*smoothstep(.22,.73,l)*1.42;
              col*=.74+.41*l;
            #else
              float thickness=sat(.81-dd*.84+1.23*(l-.49));
              alpha*=smoothstep(.11,.73,thickness);
              col*=.44+.52*l+.28*thickness+.16*disc.x;
            #endif
          #endif
          gl_FragColor=vec4(finish(col),sat(alpha));
        }
      `
    });
    const mesh=new THREE.Mesh(plane,mat);
    mesh.frustumCulled=false;
    mesh.renderOrder=order;scene.add(mesh);
  }
  spume(3270,0,0,5);
  spume(27800,0,1,6);
  spume(4220,1,0,7);
  spume(33000,1,1,8);
  spume(24600,2,2,10);
  spume(4240,2,0,11);
  spume(84000,2,1,12);
  spume(3780,3,0,7);
  spume(31100,3,1,8);
  spume(1510,4,0,13);
  spume(23900,4,1,14);


  function expose(time){
    uniforms.t.value=time;
    const dip=Math.exp(-Math.pow((time-3.695)/.62,2));
    const recoil=Math.exp(-Math.pow((time-4.176)/.31,2));
    const bob=.104*Math.sin(1.82*time+.22)+.039*Math.sin(4.32*time-.65)-.39*dip+.085*recoil;
    camera.position.set(.128*Math.sin(.645*time),1.08+bob+.17*ease(3.61,4.36,time),.097*Math.cos(1.48*time));
    const pitch=.105+.027*Math.sin(.85*time-.23)-.025*ease(3.41,5.98,time)-.025*dip;
    camera.rotation.order='YXZ';
    camera.rotation.set(pitch,.013*Math.sin(.97*time+.75),.008*Math.sin(1.33*time+.31)+.003*recoil);
    renderer.render(scene,camera);
  }

  // Three strictly local shutter samples at delivery resolution give the fine
  // spray continuous motion. The proof takes the central sample only.
  const exposures=final?[0,-.0039,.0039]:[0];
  const buffers=exposures.map((e,i)=>new THREE.WebGLRenderTarget(width,height,{
    format:THREE.RGBAFormat,type:THREE.UnsignedByteType,
    samples:i===0?4:2,depthBuffer:true,stencilBuffer:false,
    generateMipmaps:i===0,minFilter:i===0?THREE.LinearMipmapLinearFilter:THREE.LinearFilter
  }));
  const resolve=new THREE.Scene(), lens=new THREE.OrthographicCamera(-1,1,1,-1,0,1);
  const film=new THREE.ShaderMaterial({
    depthTest:false,depthWrite:false,
    uniforms:{
      middle:{value:buffers[0].texture},early:{value:(buffers[1]||buffers[0]).texture},
      late:{value:(buffers[2]||buffers[0]).texture},size:uniforms.size
    },
    vertexShader:`
      varying vec2 space;
      void main(){
        space=uv;
        gl_Position=vec4(position.xy,0.,1.);
      }
    `,
    fragmentShader:`
      varying vec2 space;
      uniform vec2 size;
      uniform sampler2D middle,early,late;
      float luma(vec3 c){return dot(c,vec3(.2126,.7152,.0722));}
      void main(){
        vec3 a=textureLod(middle,space,0.).rgb;
        vec3 b=textureLod(early,space,0.).rgb;
        vec3 c=textureLod(late,space,0.).rgb;
        vec3 light=sqrt(.38*a*a+.31*(b*b+c*c));
        float mip=log2(size.y/1080.);
        vec3 halo=textureLod(middle,space,max(.0,mip+2.8)).rgb*.45
                 +textureLod(middle,space,max(.0,mip+4.7)).rgb*.36
                 +textureLod(middle,space,max(.0,mip+6.3)).rgb*.19;
        float lum=luma(light);
        float haze=smoothstep(.49,.96,luma(halo));
        light=mix(light,halo,.054*haze);
        light+=halo*haze*.044*(1.-lum);
        light+=.14*(light-.5)*4.*light*(1.-light);
        light=mix(vec3(luma(light)),light,1.046);
        light+=vec3(-.009,.003,.011)*(1.-lum)*lum*3.;
        gl_FragColor=vec4(clamp(light,0.,1.),1.);
      }
    `
  });
  const frame=new THREE.Mesh(new THREE.PlaneGeometry(2,2),film);
  frame.frustumCulled=false;resolve.add(frame);
  return function draw(time){
    for(let i=0;i<buffers.length;i++){
      renderer.setRenderTarget(buffers[i]);
      expose(Math.max(0,Math.min(5.9999,time+exposures[i])));
    }
    renderer.setRenderTarget(null);
    renderer.render(resolve,lens);
  }
}
