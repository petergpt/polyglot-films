/* The Rose Court  ·  a study in damask, brass and water
   Y is up, +Z toward the audience. Dimensions in metres. */
function setup(THREE, renderer, width, height, final) {
  'use strict';
  const T=THREE, PI=Math.PI, TAU=2*PI, {sin,cos,atan2,sqrt,abs,pow,max,min,exp}=Math;
  const clamp=(x,a=0,b=1)=>min(b,max(a,x)), mix=(a,b,t)=>a+(b-a)*t;
  const smooth=(a,b,x)=>{x=clamp((x-a)/(b-a));return x*x*(3-2*x)};
  const V=(x=0,y=0,z=0)=>new T.Vector3(x,y,z), X=V(1),Y=V(0,1),Z=V(0,0,1);
  const sub=(a,b)=>a.clone().sub(b), add=(a,b)=>a.clone().add(b), scale=(a,k)=>a.clone().multiplyScalar(k), lerp=(a,b,t)=>a.clone().lerp(b,t);
  const unit=a=>a.clone().normalize(), cross=(a,b)=>a.clone().cross(b), offset=(p,x,y,z)=>add(p,V(x,y,z));
  let seed=74819173;
  const rand=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296);
  const range=(a,b)=>mix(a,b,rand()), pick=a=>a[Math.floor(rand()*a.length)];
  const cache=new Map();
  function C(hex) {
    if(Array.isArray(hex)) return hex;
    if(!cache.has(hex))cache.set(hex,new T.Color(hex).toArray());
    return cache.get(hex);
  }
  function shade(c,k){c=C(c);return [c[0]*k,c[1]*k,c[2]*k]}
  function blend(a,b,t){a=C(a);b=C(b);return [mix(a[0],b[0],t),mix(a[1],b[1],t),mix(a[2],b[2],t)]}
  const scene=new T.Scene(), cam=new T.PerspectiveCamera(30,width/height,.06,75), mirror=cam.clone();
  const group=parent=>{let g=new T.Group();parent.add(g);return g};
  const stone=0,skin=1,gold=2,satin=3,hair=4,leaf=5,ceramic=6,lit=7,glass=8,braid=9,frill=10,petal=11,bodice=12,velvet=13,water=14,plaster=15,eye=16;
  const sun=unit(V(-.585,.80,.32));
  const uniforms={time:{value:0},solar:{value:sun},res:{value:new T.Vector2(width,height)},
    darkMap:{value:null},lightPV:{value:new T.Matrix4()},courtMap:{value:null},courtPV:{value:new T.Matrix4()},
    reflected:{value:null},focusFoot:{value:V()},wave:{value:0}};
  const vs=`
    attribute vec4 paint;
    varying vec4 dye;
    varying vec3 P,N;
    varying vec2 ST;
    void main(){
      dye=paint;
      P=(modelMatrix*vec4(position,1.)).xyz;
      N=mat3(modelMatrix)*normal;
      ST=uv;
      gl_Position=projectionMatrix*viewMatrix*vec4(P,1.);
    }`;
  const noiseGL=`
    float hash(vec2 u){
      vec3 p=fract(vec3(u.xyx)*vec3(.1031,.1030,.0973));
      p+=dot(p,p.yzx+33.33);
      return fract((p.x+p.y)*p.z);
    }
    float noise(vec2 u){
      vec2 i=floor(u),f=fract(u);
      f=f*f*(3.-2.*f);
      return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
    }
    float sat(float x){return clamp(x,0.,1.);}
    const float pi=3.14159265359;
  `;
  const fs=`
    varying vec4 dye;
    varying vec3 P,N;
    varying vec2 ST;
    uniform float time,wave;
    uniform vec3 solar,focusFoot;
    uniform vec2 res;
    uniform highp sampler2DShadow darkMap,courtMap;
    uniform mat4 lightPV,courtPV;
    uniform sampler2D reflected;
    ${noiseGL}
    float pcf(highp sampler2DShadow smap,vec3 w,float radius){
      float r=0.;
      for(int j=0;j<8;j++){
        float t=float(j)+.5, a=t*2.399963;
        vec2 d=vec2(sin(a),cos(a))*sqrt(t*.125)*radius;
        r+=texture(smap,vec3(w.xy+d,w.z));
      }
      return r*.125;
    }
    float shadow(vec3 p,vec3 n){
      float slope=1.-max(dot(n,solar),0.);
      vec3 l=(lightPV*vec4(p+n*(.0009+.0017*slope),1.)).xyz*.5+.5;
      vec3 c=(courtPV*vec4(p+n*(.003+.011*slope),1.)).xyz*.5+.5;
      float edge=max(abs(l.x-.5),abs(l.y-.5));
      float lit=1., exterior=1.;
      if(edge<.498)lit=pcf(darkMap,l-vec3(0,0,.00007),.00093);
      if(edge>.45 && max(abs(c.x-.5),abs(c.y-.5))<.499)
         exterior=pcf(courtMap,c-vec3(0,0,.00018),.00099);
      return mix(lit,exterior,smoothstep(.45,.496,edge));
    }
    float star(vec2 p){
      p=abs(p);
      return min(max(p.x,p.y),.70710678*(p.x+p.y));
    }
    vec3 mosaic(vec2 p){
      p*=2.72;
      vec2 q=fract(p)-.5;
      float d=star(q), k=hash(floor(p));
      vec3 tint=mix(vec3(.048,.211,.229),vec3(.082,.30,.30),k);
      if(d<.342)tint=vec3(.78,.675,.438);
      if(d<.32)tint=mix(vec3(.04,.24,.235),vec3(.082,.32,.314),k);
      if(d<.235)tint=vec3(.021,.105,.143);
      if(d<.221)tint=vec3(.126,.403,.38);
      if(d<.175)tint=vec3(.725,.572,.326);
      if(d<.148)tint=vec3(.055,.21,.212);
      if(d<.065)tint=vec3(.475,.366,.19);
      if(star(abs(q)-.5)<.126)tint=vec3(.907,.7,.387);
      if(star(abs(q)-.5)<.099)tint=vec3(.085,.199,.226);
      return tint*mix(.52,1.,smoothstep(.001,.011,min(.5-abs(q.x),.5-abs(q.y))));
    }
    vec3 paving(vec2 p){
      vec2 q=p*2.3;
      float r=length(p);
      vec2 a=abs(fract(q)-.5);
      float seam=min(.5-max(a.x,a.y),abs(a.x+a.y-.897));
      float v=hash(floor(q));
      vec3 tile=mix(vec3(.50,.318,.154),vec3(.85,.69,.442),v*.52+.29);
      if(a.x+a.y>.908)tile=vec3(.054,.21,.212);
      tile*=.63+.37*smoothstep(.001,.009,seam);
      if(r<1.23){
        tile=mix(mosaic(p),vec3(.055,.267,.286),.43);
        if(r>1.075){
          tile=vec3(.024,.106,.134);
          if(r>1.115 && r<1.203){
            float d=atan(p.x,p.y)*40.;
            tile=mix(vec3(.75,.53,.287),vec3(.102,.371,.346),smoothstep(.44,.52,abs(sin(d))+abs(r-1.16)*12.));
          }
        }
        if(abs(r-1.067)<.01 || abs(r-1.222)<.01 || abs(r-.68)<.009)tile=vec3(.755,.506,.205);
      }
      if(max(abs(p.x),abs(.78*p.y))<1.69 && r>1.23)
        tile=mix(tile,vec3(.39,.571,.46),.36);
      if(abs(abs(p.x)-1.75)<.19)tile=mosaic(p*1.2);
      return tile;
    }
    vec2 rings(vec2 q,float age,float power){
      float d=length(q)+.001;
      float x=d-age*.77;
      float k=smoothstep(-.035,.14,age)*exp(-.82*max(age,0.))*exp(-x*x*25.);
      return q/d*k*power*(cos(x*49.)+.28*sin(x*71.));
    }
    vec3 pool(vec3 p,vec3 v,float vis){
      vec2 q=p.xz;
      vec2 w=.00105*vec2(sin(q.x*18.+q.y*22.+time)+cos(q.x*7.+q.y*13.-2.*time),
                       sin(q.y*24.+q.x*9.+time)+cos(q.y*11.-q.x*23.-time));
      w+=rings(q,time+.44,.054)+rings(q,time-.52,.071);
      w+=rings(q,time-1.44,.112)+rings(q,time-2.07,.055)+rings(q,time-2.91,.113);
      w+=rings(q,time-3.57,.075)+rings(q,time-4.32,.136)+rings(q-focusFoot.xz,time-4.91,.086);
      w+=rings(q,time-5.34,.053);
      vec3 n=normalize(vec3(w.x,1.,w.y)),R=reflect(-v,n);
      vec2 uv=gl_FragCoord.xy/res;
      uv.x=1.-uv.x;
      vec2 screen=uv+vec2(-w.x*.216,w.y*.324);
      float blur=clamp(max(length(dFdx(screen)*res),length(dFdy(screen)*res)),1.,13.);
      vec3 reflectedColor=textureLod(reflected,clamp(screen,.0001,.9999),.64+.70*log2(blur)).rgb;
      float fres=.175+.81*pow(1.-sat(dot(v,n)),4.);
      vec3 tile=paving(q+vec2(.001)+w*.07);
      vec3 color=tile*(vec3(.29,.406,.478)+vis*vec3(1.08,.897,.67));
      color*=.965+.065*noise(q*10.)+1.23*length(w);
      float caustic=abs(noise(q*10.+w*3.+time*.3)-noise(q*8.-time*.38));
      color+=.058*exp(-caustic*20.)*vis;
      color=mix(color,reflectedColor,fres);
      float shine=max(dot(R,solar),0.);
      color+=vis*vec3(1.,.83,.51)*(pow(shine,450.)*20.+pow(shine,38.)*.28);
      float slope=dot(w,normalize(vec2(-.95,.3)));
      color*=1.-.36*smoothstep(.009,.052,-slope);
      color+=mix(.46,1.,vis)*vec3(.93,.85,.56)*(smoothstep(.017,.087,slope)*1.88+.15*smoothstep(.026,.054,-slope));
      float ao=1.-.53*exp(-dot(q,q)*51.)-.44*exp(-dot(q-focusFoot.xz,q-focusFoot.xz)*64.)*(1.-wave);
      return color*ao;
    }
    void main(){
      int kind=int(dye.w+.25);
      vec3 n=normalize(N), v=normalize(cameraPosition-P);
      if(dot(v,n)<0.)n=-n;
      float visible=shadow(P,n);
      // The shade of the high orange canopy moves a little in the breeze.
      vec2 ground=P.xz-solar.xz*(P.y/solar.y);
      float edge=smoothstep(.72,2.95,-ground.x+.29*ground.y+1.0);
      if(edge>.001){
        vec2 g=ground+vec2(.013*sin(time*2.+ground.y),.017*cos(time*1.8+ground.x));
        float branch=.53*noise(g*2.94)+.34*noise(g*8.12)+.13*noise(g*23.2);
        visible*=1.-.95*edge*smoothstep(.39,.57,branch);
      }
      vec3 base=dye.rgb;
      vec3 h=normalize(v+solar);
      float glossy=0., exponent=36., scatter=0.;
      float dv=sat(dot(v,n)), dl=dot(n,solar), rim=pow(1.-dv,3.);
      float patina=1.;
      float d=length(P-cameraPosition);
      if(kind==0 || kind==15){
        vec2 uv=P.xy+P.zy*.84;
        float grit=.52*noise(uv*45.)+.48*noise(uv*203.);
        base*=.88+.15*grit+.11*noise(uv*4.);
        glossy=.042;
        if(kind==15){
          vec2 u=ST*4.;
          vec2 a=abs(fract(u)-.5);
          float s=star(a);
          float line=2.-smoothstep(0.,.014,abs(s-.38))-smoothstep(0.,.012,abs(s-.33));
          base*=1.-line*.23;
        }
      }
      if(kind==1){glossy=.104;exponent=42.;scatter=.45;}
      if(kind==3 || kind==10 || kind==12 || kind==13){
        scatter=.23;
        glossy=.081;
        exponent=39.;
        if(kind==13){glossy=.043;exponent=12.;}
        if(kind==10){
          float u=ST.x,vv=ST.y;
          float a=cos(u*96.*pi);
          float border=abs(vv-.109-.024*a);
          float dotline=length(vec2((fract(u*144.)-.5)*.127,vv-.064));
          float hem=1.-smoothstep(.021,.033,vv);
          float trim=max(max(hem,1.-smoothstep(.004,.011,border)),1.-smoothstep(.009,.017,dotline));
          trim=max(trim,1.-smoothstep(.002,.007,abs(vv-.155)));
          float lace=(1.-smoothstep(.04,.08,abs(a+.40*sin(vv*56.))))*(1.-smoothstep(.28,.50,vv));
          base*=.89+.11*cos(96.*pi*u+sin(vv*23.)*2.)+.21*lace;
          vec2 tile=vec2(fract(u*48.)-.5,vv-.39);
          float stem=length(tile*vec2(.56,1.11));
          float blade=atan(tile.y,tile.x*.56);
          float blossom=1.-smoothstep(.001,.014,abs(stem-.090-.043*cos(blade*6.)));
          float arabesque=1.-smoothstep(.008,.017,abs(stem-.193-.021*sin(blade*8.)));
          base+=vec3(.098,.009,.002)*(blossom+.66*arabesque)*(1.-smoothstep(.62,.82,vv));
          base*=.974+.049*noise(vec2(u*1412.,vv*135.));
          base=mix(base,vec3(.693,.304,.044),trim);
          glossy+=trim*.34;exponent+=trim*29.;
          if(trim>.75){glossy=.45;exponent=51.;}
        }
        if(kind==12){
          float u=ST.x*2.*pi;
          base*=.78+.20*pow(abs(cos(u*9.)),.68)+.035*sin(ST.y*196.);
        }
      }
      if(kind==4 || kind==9){glossy=.097;exponent=66.;base*=.71+.29*sin(380.*ST.x+sin(ST.y*13.));}
      if(kind==5){glossy=.11;scatter=.54;}
      if(kind==6){glossy=.22;exponent=73.;base*=mosaic(ST);}
      if(kind==8 || kind==16){glossy=.51;exponent=126.;}
      if(kind==11){glossy=.148;scatter=.69;exponent=32.;}
      if(kind==16){
        float r=length(ST-vec2(0.,.032));
        float iris=1.-smoothstep(.201,.222,r);
        vec3 hazel=mix(vec3(.012,.004,.006),vec3(.194,.078,.022),(1.-smoothstep(.095,.215,r)));
        hazel*=.72+.26*cos(atan(ST.y,ST.x)*24.);
        if(r<.111)hazel=vec3(.004,.002,.005);
        base=mix(base,hazel,iris);
        base+=vec3(1.7,1.59,1.4)*(1.-smoothstep(.022,.046,length(ST-vec2(-.061,.103))));
      }
      if(kind==2){glossy=.91;exponent=76.;}
      vec3 sky=vec3(.198,.289,.396)*(.62+.39*n.y);
      vec3 bounce=vec3(.237,.129,.068)*(.53-.48*n.y);
      float wrapped=sat((dl+scatter*.69)/(1.+scatter*.69));
      vec3 direct=vec3(1.99,1.675,1.23)*visible;
      vec3 color=base*(sky+bounce+direct*wrapped);
      float hv=max(dot(h,n),.0);
      vec3 shine=direct*glossy*(pow(hv,exponent)+.112*pow(hv,exponent*.233));
      if(kind==2){
        vec3 r=reflect(-v,n);
        float edge=.54+.49*sin(6.6*r.y+r.x*3.1);
        color+=base*(.22+edge*.61+rim*.70);
        shine*=base*2.;
      }else{
        float kick=pow(sat(dot(n,normalize(vec3(.65,.51,-.625)))),4.);
        color+=base*vec3(.48,.392,.29)*kick;
        if(kind==1)color+=vec3(.057,.019,.011)*(1.-visible)+vec3(.156,.031,.011)*sat(-dl)*rim;
        if(kind==5 || kind==11)color+=base*visible*max(0.,-dl)*vec3(1.38,1.17,.76);
        if(kind==10 || kind==12 || kind==3 || kind==1 || kind==11 || kind==4 || kind==9)
          color+=rim*(.054+.49*kick)*vec3(.97,.55,.32);
      }
      if(kind==7)color=base*4.7;
      if(kind==14)color=pool(P,v,visible);
      color+=shine;
      float mist=1.-exp(-.010*max(0.,d-5.15));
      color=mix(color,vec3(.791,.859,.818),mist);
      float behind=smoothstep(4.12,9.85,d);
      if(behind>0.){
        vec3 diff=P-cameraPosition;
        vec3 q=cameraPosition+diff*min(1.,.65+1.1/d);
        float x=q.x+q.y*.73125;
        float shaft=.68*exp(-1.65*pow(abs(x+1.32),2.))+.16*exp(-23.*pow(abs(x+.43),2.));
        shaft+=.28*exp(-7.*pow(abs(x+.08),2.));
        color+=vec3(.47,.313,.128)*behind*shaft;
      }
      gl_FragColor=vec4(color,1.);
    }`;
  const mat=new T.ShaderMaterial({uniforms,vertexShader:vs,fragmentShader:fs,side:T.DoubleSide});
  // The reflected camera sees the same geometry, lamps and light maps.
  const landscape=group(scene), cast=group(scene), horizon=group(scene);
  const lightScene=new T.MeshBasicMaterial({side:T.DoubleSide});
  function shadowCamera(size,r,at,tex,pv){
    const camera=new T.OrthographicCamera(-r,r,r,-r,.1,36);
    camera.position.copy(at).addScaledVector(sun,17);camera.lookAt(at);camera.updateMatrixWorld();
    const map=new T.WebGLRenderTarget(size,size);
    map.depthTexture=new T.DepthTexture(size,size,T.UnsignedIntType);
    map.depthTexture.magFilter=map.depthTexture.minFilter=T.LinearFilter;
    map.depthTexture.compareFunction=T.LessEqualCompare;
    tex.value=map.depthTexture;pv.value.multiplyMatrices(camera.projectionMatrix,camera.matrixWorldInverse);
    return ()=>{renderer.setRenderTarget(map);renderer.render(scene,camera)};
  }
  const nearMap=shadowCamera(final?3072:1536,2.20,V(0,1,0),uniforms.darkMap,uniforms.lightPV);
  const farMap=shadowCamera(final?3072:1536,11.20,V(0,2,-3),uniforms.courtMap,uniforms.courtPV);
  const floatTex=renderer.extensions.has('EXT_color_buffer_float')?T.HalfFloatType:T.UnsignedByteType;
  const reflection=new T.WebGLRenderTarget(width,height,{type:floatTex,minFilter:T.LinearMipmapLinearFilter,generateMipmaps:true});
  const temporal=final && floatTex===T.HalfFloatType;
  const hdr=new T.WebGLRenderTarget(width,height,{type:floatTex,samples:final?4:2,minFilter:temporal?T.LinearFilter:T.LinearMipmapLinearFilter,generateMipmaps:!temporal});
  hdr.depthTexture=new T.DepthTexture(width,height,T.UnsignedIntType);
  const sky=new T.Mesh(new T.SphereGeometry(52,40,21),new T.ShaderMaterial({
    vertexShader:`varying vec3 p;void main(){p=position;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}`,
    fragmentShader:`varying vec3 p;${noiseGL}
       void main(){vec3 ray=normalize(p-cameraPosition);
        float a=smoothstep(-.08,.50,ray.y);
        vec3 sky=mix(vec3(1.86,1.497,.977),vec3(.22,.69,1.24),sqrt(a));
        vec2 u=ray.xz/(abs(ray.y)+.033);
        sky+=.27*smoothstep(.42,.77,noise(u*.88)*.55+noise(u*2.1)*.32+noise(u*6.9)*.13);
        gl_FragColor=vec4(sky,1.);}`,side:T.BackSide,depthWrite:false}));
  sky.renderOrder=-100;horizon.add(sky);
  const lensScene=new T.Scene(), lensCam=new T.OrthographicCamera(-1,1,1,-1,0,1);
  // A short shutter integrates the real moving surfaces before the lens pass.
  const exposure=temporal?new T.WebGLRenderTarget(width,height,{type:floatTex,depthBuffer:false,minFilter:T.LinearMipmapLinearFilter,generateMipmaps:true}):hdr;
  const shutterScene=new T.Scene();
  const shutterParams={image:{value:hdr.texture},gain:{value:1}};
  shutterScene.add(new T.Mesh(new T.PlaneGeometry(2,2),new T.ShaderMaterial({
    uniforms:shutterParams,depthWrite:false,depthTest:false,transparent:true,
    blending:T.CustomBlending,blendSrc:T.OneFactor,blendDst:T.OneFactor,blendEquation:T.AddEquation,
    vertexShader:`varying vec2 screen;void main(){screen=uv;gl_Position=vec4(position.xy,0.,1.);}`,
    fragmentShader:`varying vec2 screen;uniform float gain;uniform sampler2D image;
      void main(){gl_FragColor=texture2D(image,screen)*gain;}`
  })));
  const lensParams={image:{value:exposure.texture},depth:{value:hdr.depthTexture},res:uniforms.res,distanceFocus:{value:4.4}};
  lensScene.add(new T.Mesh(new T.PlaneGeometry(2,2),new T.ShaderMaterial({
    uniforms:lensParams,depthWrite:false,depthTest:false,
    vertexShader:`varying vec2 screen;void main(){screen=uv;gl_Position=vec4(position.xy,0.,1.);}`,
    fragmentShader:`
      varying vec2 screen;
      uniform sampler2D image,depth;
      uniform vec2 res;
      uniform float distanceFocus;
      ${noiseGL}
      vec3 film(vec3 x){
        return clamp((x*(2.51*x+.03))/(x*(2.43*x+.59)+.14),0.,1.);
      }
      void main(){
        vec2 uv=screen;
        vec3 c=texture2D(image,uv).rgb;
        float z=.06*75./(75.-texture2D(depth,uv).x*74.94);
        float coc=smoothstep(.093,.60,abs(1.-distanceFocus/z));
        if(coc>.025){
          vec3 blur=vec3(0.);
          for(int i=0;i<14;i++){
            float a=float(i)*2.39996;
            vec2 du=vec2(cos(a)*.5625,sin(a))*sqrt((float(i)+.5)/14.)*.0043*coc;
            blur+=textureLod(image,uv+du,coc*1.39).rgb;
          }
          c=mix(c,blur/14.,min(1.,4.*coc));
        }
        vec3 fuzzy=textureLod(image,uv,3.7).rgb*.65+textureLod(image,uv,5.4).rgb*.35;
        c+=max(fuzzy-.57,vec3(.0))*.154;
        c=mix(c,fuzzy,.026);
        vec2 w=screen-.5;
        c*=1.052-1.085*dot(w,w);
        c=film(c*vec3(.822,.799,.799));
        c=mix(vec3(dot(c,vec3(.236,.68,.084))),c,1.047);
        c+=vec3(.004,.006,.011)*(1.-c);
        c+=(hash(gl_FragCoord.xy)-.5)*.005;
        gl_FragColor=vec4(max(c,vec3(0.)),1.);
        #include <colorspace_fragment>
      }`
  })));
  // Packed indexed surfaces. A ring shares vertices with its neighbours except on UV seams.
  class Batch {
    constructor(parent,live=false){
      this.live=live;
      this.geo=new T.BufferGeometry();
      this.obj=new T.Mesh(this.geo,mat);
      this.obj.frustumCulled=false;
      parent.add(this.obj);
      this.reset();
    }
    reset(){this.p=[];this.n=[];this.u=[];this.c=[];this.i=[];return this}
    put(p,n,c,m,u=0,v=0){
      c=C(c);
      this.p.push(p.x,p.y,p.z);
      this.n.push(n.x,n.y,n.z);
      this.u.push(u,v);
      this.c.push(c[0],c[1],c[2],m);
    }
    face(a,b,c,d,color,m=0,st){
      let n=cross(sub(b,a),sub(c,a)).normalize(),i=this.p.length/3;
      for(let [k,p] of [a,b,c,d].entries()){
        if(!p)break;
        let uv=st?st(p):[(k==1||k==2)?1:0,k>1?1:0];
        this.put(p,n,color,m,...uv);
      }
      this.i.push(i,i+1,i+2);
      if(d)this.i.push(i+2,i+3,i);
    }
    finish(){
      for(let [name,data,count] of [['position',this.p,3],['normal',this.n,3],['uv',this.u,2],['paint',this.c,4]]){
        let a=this.geo.getAttribute(name);
        if(a&&a.array.length===data.length){a.array.set(data);a.needsUpdate=true}
        else this.geo.setAttribute(name,new T.Float32BufferAttribute(data,count));
      }
      let a=this.geo.index;
      if(a&&a.array.length===this.i.length){if(this.live===2){a.array.set(this.i);a.needsUpdate=true}}
      else this.geo.setIndex(this.i);
      this.reset();return this.obj;
    }
  }
  function grid(b,n,m,fn,color,type=0,loop=false,uvFn){
    let start=b.p.length/3, points=[];
    for(let j=0;j<=m;j++)for(let i=0;i<=n;i++)points.push(fn(i/n,j/m,i,j));
    let du=V(),dv=V(),norm=V();
    for(let j=0,k=0;j<=m;j++)for(let i=0;i<=n;i++,k++){
      let u=i/n,v=j/m,p=points[k];
      du.subVectors(points[i<n?k+1:(loop?k-n+1:k)],points[i>0?k-1:(loop?k+n-1:k)]);
      dv.subVectors(points[j<m?k+n+1:k],points[j>0?k-n-1:k]);
      norm.crossVectors(du,dv);
      if(norm.lengthSq()<1e-22)norm.copy(Y);else norm.normalize();
      let tint=typeof color==='function'?color(u,v,p,i,j):color;
      if(uvFn){let q=uvFn(u,v,p);b.put(p,norm,tint,type,q[0],q[1])}
      else b.put(p,norm,tint,type,u,v);
      if(i<n&&j<m){let f=start+k;b.i.push(f,f+1,f+n+2,f+n+2,f+n+1,f)}
    }
  }
  function ball(b,p,rx,ry,rz,c,m=0,n=14,l=9,rot){
    grid(b,n,l,(u,v)=>{
      let h=(v-.5)*PI*.999,a=u*TAU;
      let q=V(rx*cos(h)*sin(a),ry*sin(h),rz*cos(h)*cos(a));
      if(rot)q.applyEuler(rot);return q.add(p);
    },c,m,true);
  }
  const rot=(x=0,y=0,z=0)=>new T.Euler(x,y,z,'YXZ');
  const point=(x=0,y=0,z=0)=>V(x,y,z);
  function ringPoint(row,a){
    let [y,rx,rz=rx,z=0,x=0]=row;
    return V(x+rx*sin(a),y,z+rz*cos(a));
  }
  function rings(b,rows,c,m=stone,n=40,warp,uv){
    grid(b,n,rows.length-1,(u,v,i,j)=>{
      let a=u*TAU,p=ringPoint(rows[j],a);
      return warp?warp(p,a,v,j):p;
    },c,m,true,uv);
  }
  function lathe(b,x,z,rows,c,m=0,n=24){
    rings(b,rows.map(([y,r])=>[y,r,r,z,x]),c,m,n);
  }
  function pipe(b,path,r,c,m=0,sides=9,hint=Z){
    let frames=[],normal=hint.clone();
    for(let j=0;j<path.length;j++){
      let tangent=unit(sub(path[min(path.length-1,j+1)],path[max(0,j-1)]));
      if(abs(normal.dot(tangent))>.999)normal=abs(tangent.y)>.8?X.clone():Y.clone();
      normal.addScaledVector(tangent,-normal.dot(tangent)).normalize();
      let rad=typeof r==='function'?r(j/(path.length-1),j):r;
      let p=Array.isArray(rad)?rad:[rad,rad];
      frames.push([scale(normal,p[0]),cross(tangent,normal).multiplyScalar(p[1])]);
    }
    grid(b,sides,path.length-1,(u,v,i,j)=>path[j].clone().addScaledVector(frames[j][0],cos(TAU*u)).addScaledVector(frames[j][1],sin(TAU*u)),c,m,true);
  }
  function curve(b,fn,n,...args){pipe(b,Array.from({length:n+1},(_,i)=>fn(i/n)),...args)}
  function spline(points,steps){
    return new T.CatmullRomCurve3(points).getPoints(steps);
  }
  function arc(b,p,rx,rz,r,c,m=gold,steps=36,from=0,to=TAU){
    curve(b,u=>offset(p,rx*sin(mix(from,to,u)),0,rz*cos(mix(from,to,u))),steps,r,c,m,7,Y);
  }
  function box(b,x,y,z,w,h,d,c,m=stone,uv){
    let p=[];
    for(let i=0;i<8;i++)p.push(V(x+(i&1?w:-w)*.5,y+(i&2?h:-h)*.5,z+(i&4?d:-d)*.5));
    for(let [a,e,f,g] of [[0,4,6,2],[1,3,7,5],[0,1,5,4],[2,6,7,3],[0,2,3,1],[4,5,7,6]])
      b.face(p[a],p[e],p[f],p[g],c,m,uv);
  }
  // The dancer. Everything down to her eyelids is modelled at human scale.
  const apricot=0xc57858, sunKiss=0xd99067, ochre=0xab6045, rouge=0xac453e, kohl=0x251316;
  const black=0x21131e, chestnut=0x431d22, brass=0xefab44, champagne=0xffda79, oxblood=0x600824;
  const garnet=0x940a26, ruby=0xcf0c23, vermilion=0xeb2724, roseRed=0xb60932;
  const dancer=group(cast), trunk=group(dancer), head=group(trunk);
  head.position.set(0,.622,.002);
  const bod=new Batch(trunk), face=new Batch(head), glance=new Batch(head,true);
  // Cup-shaped garden roses, with a tightly furled heart.
  function rose(b,origin,r,angles,c=ruby){
    let orient=p=>p.multiplyScalar(r).applyEuler(angles).add(origin);
    for(let k=0;k<4;k++){
      let count=[3,5,7,8][k];
      for(let j=0;j<count;j++){
        let phase=TAU*j/count+k*1.72,h=range(.94,1.10);
        grid(b,8,5,(u,v)=>{
          let a=phase+(u-.5)*TAU/count*1.72-.29*v;
          let d=(.039+.137*k)*(.64+.37*v)+(.083+.354*pow(k/3,1.43))*v*v;
          d*=.78+.22*sin(u*PI);
          let z=pow(v,.68)*(.92-.155*k)*h*(.78+.22*sin(u*PI))-.046*sin(5*u+phase)*v;
          return orient(V(sin(a)*d,cos(a)*d,z));
        },(u,v)=>blend(shade(c,.16),blend(c,0xff6045,.16*k/3),pow(v,1.56)),petal);
      }
    }
    ball(b,orient(V(0,0,.43)),.094*r,.096*r,.11*r,garnet,petal,9,5);
  }
  function gem(b,p,size,c){
    ball(b,p,size*.92,size,size*.72,brass,gold,10,6);
    ball(b,offset(p,0,0,.42*size),size*.66,size*.80,size*.60,c,glass,10,7);
    ball(b,offset(p,-.23*size,.39*size,.93*size),size*.102,size*.099,size*.099,champagne,lit,6,4);
  }
  const skull=[
    [-.104,.009,.019,.039],[-.101,.022,.033,.027],[-.095,.035,.052,.012],
    [-.085,.044,.064,.004],[-.071,.053,.071,.001],[-.055,.061,.078,-.001],
    [-.038,.070,.083,-.002],[-.023,.076,.086,-.002],[-.011,.0775,.087,-.002],
    [.004,.076,.088,-.004],[.019,.076,.090,-.004],[.034,.076,.093,-.005],
    [.054,.075,.094,-.008],[.071,.072,.091,-.009],[.087,.066,.084,-.011],
    [.103,.054,.070,-.013],[.115,.040,.054,-.014],[.123,.021,.029,-.014],[.126,.002,.004,-.015]
  ];
  function contour(y){
    let i=1;while(i<skull.length-1&&skull[i][0]<y)i++;
    let a=skull[i-1],b=skull[i],v=clamp((y-a[0])/(b[0]-a[0]));
    return [y,mix(a[1],b[1],v),mix(a[2],b[2],v),mix(a[3],b[3],v)];
  }
  function gauss(x,y){return exp(-x*x-y*y)}
  function features(x,y){
    let X=abs(x);
    let brow=gauss((X-.029)/.023,(y-.022)/.008);
    let socket=gauss((X-.030)/.022,(y-.004)/.013);
    let cheek=gauss((X-.042)/.019,(y+.020)/.017);
    let ridge=gauss(x/.008,(y+.009)/.029);
    let nose=gauss(x/.011,(y+.026)/.008);
    let wing=gauss((X-.0094)/.006,(y+.031)/.0058);
    let chin=gauss(x/.021,(y+.083)/.011);
    return .0026*brow-.0038*socket+.0033*cheek+.0115*ridge+.0128*nose+.0056*wing+.0029*chin;
  }
  function portrait(x,y,depth=0){
    let [,w,d,k]=contour(y);
    return V(x,y,k+d*sqrt(max(0,1-x*x/(w*w)))+features(x,y)+depth);
  }
  grid(face,112,86,(u,v)=>{
    let y=mix(-.104,.126,v),r=contour(y),a=TAU*u,x=r[1]*sin(a);
    return cos(a)>0?portrait(x,y):ringPoint(r,a);
  },(u,v,p)=>{
    let x=abs(p.x),y=p.y;
    let c=blend(apricot,sunKiss,smooth(-.09,.035,y)*.60);
    c=blend(c,rouge,.36*gauss((x-.048)/.019,(y+.021)/.012));
    c=blend(c,0x71332b,.51*gauss((x-.031)/.022,(y-.011)/.011));
    c=blend(c,0x93342a,.24*gauss(x/.016,(y+.03)/.01));
    return shade(c,.82+.18*smooth(-.094,-.064,y));
  },skin,true);
  const earrings=[];
  for(let s of [-1,1]){
    ball(face,V(s*.074,-.015,-.004),.012,.024,.013,apricot,skin);
    ball(face,V(s*.076,-.014,.004),.008,.016,.007,ochre,skin);
    let drop=group(head);drop.position.set(s*.079,-.033,.006);
    let ear=new Batch(drop);
    gem(ear,V(),.0066,0x058284);
    for(let k=0;k<2;k++)curve(ear,u=>{
      let a=TAU*u;
      return V(s*(.006+.012*cos(a))*(1-.21*k),-.022+.017*sin(a),.004-.008*cos(a));
    },27,.00117,champagne,gold,6);
    for(let j=0;j<5;j++){
      let a=(j/4-.5)*2.34;
      ball(ear,V(s*(.006+.014*sin(a)),-.022-.018*cos(a),.005-.008*sin(a)),.0021,.0028,.0021,brass,gold,7,5);
    }
    gem(ear,V(s*.005,-.046,.005),.0057,ruby);
    ear.finish();earrings.push(drop);
    curve(face,t=>portrait(s*(.011+.043*t),.022+.007*sin(PI*t*.95)+.001*t,.00132),19,t=>.0004+.0027*pow(sin(PI*pow(t,.70)),.66),chestnut,hair,7);
    curve(face,t=>portrait(s*(.004+.0076*t),-.0347+.0018*sin(PI*t)-.0002*t,.00062),12,t=>.00022+.0007*sin(PI*t),0x672526,velvet,6);
  }
  const smile=t=>-.056+.0058*t*t;
  for(let upper of [true,false]){
    grid(face,34,6,(u,v)=>{
      let t=2*u-1,x=.024*t,mouth=smile(t),fade=pow(max(0,1-t*t),.86);
      let y=mouth+fade*v*(upper?.0057+.0026*exp(-pow((abs(t)-.28)*6,2)):-.0077);
      return portrait(x,y,.001+.003*fade*(.41+sin(PI*(.18+.82*v))));
    },(u,v)=>blend(upper?0x7d091e:0xa00c24,upper?0xb31e29:0xd2343c,sin(v*PI)),satin);
  }
  curve(face,t=>{let x=2*t-1;return portrait(.024*x,smile(x),.00456-.0027*x*x)},23,t=>.00017+.00055*sin(PI*t),0x570819,velvet,6);
  function animateEyes(t){
    let blink=0;
    for(let a of [.69,1.74,2.67,4.02,5.09])blink+=.99*exp(-pow((t-a)*21,2));
    for(let s of [-1,1]){
      let eyeLine=u=>-.0006+.0049*u;
      let upper=u=>eyeLine(u)+(.0095-.014*blink)*pow(max(0,sin(PI*u)),.79);
      let lower=u=>eyeLine(u)-.0055*pow(max(0,sin(PI*u)),.75);
      let x=u=>s*mix(.012,.050,u);
      grid(glance,30,9,(u,v)=>{
        let y=mix(lower(u),upper(u),v);
        return portrait(x(u),y,.00084+.0024*sin(u*PI)*sin(v*PI));
      },0xffebd7,eye,false,(u,v,p)=>[(p.x-s*.029)/.038,(p.y-.002)/.038]);
      for(let high of [true,false]){
        curve(glance,u=>{
          let a=high?1.116*u:u;
          let y=(high?upper:lower)(min(1,a))+max(0,a-1)*.036;
          return portrait(x(a),y,.00142);
        },28,u=>(high?.00020+.00124*pow(sin(PI*u),.63):.00018+.00028*u),kohl,hair,6);
      }
      curve(glance,u=>portrait(x(u),upper(u)+.0032+.0016*sin(PI*u),.00067),18,u=>.00016+.00037*sin(PI*u),0x804033,velvet,5);
    }
    glance.finish();
  }
  // Lacquer-black parted hair swept into a plaited low bun.
  function cap(a,v){
    let l=cos(a),edge=.044-.059*pow(1-l,.86)+.012*cos(2*a+.42)+.015*max(l,0);
    let y=mix(edge,.139,sin(v*PI*.5)),e=clamp((y-.021)/.119,-1,1);
    let z=cos(Math.asin(e)),th=a+.21*v;
    return V(.084*z*sin(th),y,-.012+.104*z*cos(th)+.002*sin(a*7)*cos(v*PI*.5));
  }
  grid(face,84,21,(u,v)=>cap(u*TAU,v),black,hair,true);
  for(let j=0;j<66;j++){
    let a=TAU*j/66;
    curve(face,v=>{
      let p=cap(a,v*.98);
      return offset(p,.0008*sin(a),.0004,.001*cos(a));
    },19,v=>.00034+.00163*pow(sin(PI*v),.54),j%3===1?0x37191d:black,hair,5);
  }
  for(let s of [-1,1]){
    curve(face,t=>V(s*(.072+.002*sin(TAU*t)),.043-.073*t,.030+.018*t+.006*sin(PI*t*2)),21,t=>.0004+.005*pow(1-t,.71),black,hair,7);
    curve(face,t=>V(s*(.063+.012*sin(PI*t)),.058-.059*t,.051+.006*sin(PI*t*2)),15,t=>.00038+.0018*(1-t),chestnut,hair,6);
  }
  ball(face,V(0,.035,-.111),.064,.065,.058,black,hair,32,19);
  for(let j=0;j<3;j++){
    curve(face,u=>{
      let a=TAU*u, q=9*a+TAU*j/3, r=.051+.006*cos(q);
      return V(r*sin(a),.035+r*cos(a),-.128+.008*sin(q));
    },99,.0095,j===2?0x311820:black,hair,7);
    curve(face,u=>{
      let a=TAU*u, r=.013+j*.012;
      return V(r*sin(a),.035+r*cos(a),-.167+.007*j);
    },34,.0075,0x331a21,hair,7);
  }
  for(let j=0;j<8;j++){
    let a=(j-3.5)*.318;
    let loc=V(.076*sin(a),.034+.083*cos(a),-.092+.008*sin(a));
    curve(face,u=>lerp(V(0,.028,-.095),loc,u),4,.00143,brass,gold,6);
    ball(face,loc,.0049,.0053,.0046,champagne,gold,8,6);
  }
  rose(face,V(.056,.087,-.022),.047,rot(-.61,.75,-.4),roseRed);
  rose(face,V(.079,.057,-.047),.034,rot(-.24,1.41),ruby);
  rose(face,V(.023,.121,-.042),.024,rot(-.88,.2),vermilion);
  face.finish();
  const blouse=[
    [-.085,.169,.129,-.007],[-.050,.153,.122,-.008],[.000,.118,.090],
    [.041,.116,.091],[.085,.118,.094],[.143,.133,.098,.001],[.201,.142,.107,.004],
    [.243,.146,.116,.009],[.272,.151,.121,.011],[.295,.149,.113,.006],[.319,.147,.097,.001],
    [.332,.145,.091,-.002]
  ];
  function topCut(a){
    let l=cos(a);
    return -.056+.046*l+.022*cos(2*a+PI)-.015*exp(-pow(7.8*sin(a),2));
  }
  function corset(a,v,d=0){
    let y=mix(-.085,.332,v),i=1;
    while(i<blouse.length-1&&blouse[i][0]<y)i++;
    let p=blouse[i-1],q=blouse[i],k=clamp((y-p[0])/(q[0]-p[0]));
    let rx=mix(p[1],q[1],k),rz=mix(p[2],q[2],k),z=mix(p[3]||0,q[3]||0,k);
    let scallop=pow(smooth(.235,.332,y),1.37)*topCut(a);
    let dart=pow(max(0,cos(a)),2)*.010*gauss((abs(sin(a))-.44)/.27,(y-.262)/.057);
    return V(sin(a)*(rx+d),y+scallop,z+cos(a)*(rz+d)+dart);
  }
  // décolletage, collarbones, nape
  rings(bod,[
    [.203,.136,.102,.001],[.254,.137,.108,.003],[.289,.140,.102,.002],
    [.317,.142,.093],[.349,.153,.088,-.002],[.379,.173,.082,-.003],
    [.397,.184,.070,-.003],[.414,.182,.062,-.004],[.429,.153,.054,-.004],
    [.441,.094,.049,-.003],[.453,.056,.046,-.004],[.467,.047,.043,-.005],
    [.484,.046,.043,-.004],[.516,.047,.043,-.003],[.542,.051,.044,-.003],[.572,.054,.048,-.003]
  ],(u,v,p)=>shade(apricot,1.08-.30*smooth(.47,.555,p.y)),skin,69,(p,a,v)=>{
    p.z+=.0039*gauss((abs(p.x)-.066)/.053,(p.y-.403)/.010)*max(cos(a),0);
    return p;
  });
  grid(bod,96,34,(u,v)=>corset(TAU*u,v),(u,v,p)=>blend(0x560718,0xa80c2a,.46+.38*cos(TAU*3*u)+.14*v),bodice,true);
  // Embroidered princess seams, scalloped neckline and a little knot of roses.
  for(let s of [-1,1]){
    for(let a of [.45,.55,1.12,1.93,2.63]){
      curve(bod,v=>corset(s*(a+.065*sin(v*PI*2)),v,.0013),32,a===.55?.00120:.0021,a===.55?brass:0x52041a,a===.55?gold:satin,7);
    }
    for(let j=0;j<8;j++){
      let v=.35+j*.071;
      curve(bod,u=>corset(s*(.075+.36*u),v+.042*sin(PI*u)+.02*u,.0023),15,t=>.00055+.00084*sin(PI*t),j%3===2?brass:0xd73331,j%3===2?gold:satin,6);
    }
    curve(bod,u=>corset(s*(.065+.037*sin(PI*u)),u*.73+.208,.0018),26,.0019,brass,gold,6);
  }
  for(let i=0;i<7;i++)gem(bod,corset(0,.33+.08*i,.003),.0047,i%2?ruby:0x198e85);
  curve(bod,u=>corset(TAU*u,1,.002),124,.0043,champagne,gold,8);
  curve(bod,u=>corset(TAU*u,.957,.002),124,.0020,brass,gold,7);
  for(let i=0;i<38;i++){
    curve(bod,u=>corset(TAU*(i+u)/38,.943-.034*sin(u*PI),.002),10,.00130,brass,gold,6);
  }
  rose(bod,corset(.71,.984,.010),.046,rot(-.24,.79,.17),ruby);
  rose(bod,corset(.35,.974,.009),.029,rot(-.2,.26,-1),vermilion);
  for(let k=0;k<3;k++){
    curve(bod,u=>{
      let a=TAU*u;
      return V((.051+.007*k)*sin(a),.488-.007*k-(1+cos(a))*.006*k,-.003+(.047+.005*k)*cos(a));
    },47,k===1?.0032:.0017,k===1?oxblood:champagne,k===1?satin:gold,7);
  }
  curve(bod,u=>V(.026*sin(TAU*u),.441+.019*cos(TAU*u),.062-.005*cos(TAU*u)),33,.0017,brass,gold,6);
  gem(bod,V(0,.434,.065),.0104,0x008d8e);
  gem(bod,V(0,.412,.077),.0058,champagne);
  bod.finish();
  // Local time splines expressed in degrees of elevation from the arm's outstretched position.
  const interpolate=(keys,t)=>{
    let i=1;while(i<keys.length-1&&keys[i][0]<t)i++;
    const a=keys[max(i-2,0)],b=keys[i-1],c=keys[i],d=keys[min(keys.length-1,i+1)];
    let h=c[0]-b[0],v=clamp((t-b[0])/h);
    return b.slice(1).map((f,j)=>{
      j++;
      let m=h*(c[j]-a[j])/(c[0]-a[0]),n=h*(d[j]-b[j])/(d[0]-b[0]);
      return mix(f,c[j],v*v*(3-2*v))+v*(1-v)*((1-v)*m-v*n);
    });
  };
  const leftPoses=[
    [0,-44,9,-26,4,19,11,-47,.57],
    [.41,-19,16,-9,6,14,17,15,.78],
    [.94,34,73,118,8,11,17,63,.28],
    [1.39,68,125,145,4,10,-6,11,.63],
    [1.89,71,120,154,1,11,-1,-34,.28],
    [2.62,54,111,119,7,17,11,12,.58],
    [3.18,67,121,141,8,14,5,49,.69],
    [3.82,69,122,154,1,6,-8,8,.47],
    [4.31,48,95,102,3,4,20,36,.36],
    [4.74,3,18,40,4,17,28,79,.13],
    [5.19,-33,7,9,2,35,37,139,.29],
    [5.70,-27,1,19,7,31,41,153,.91],
    [6,-24,2,13,5,27,35,162,.98]
  ];
  const rightPoses=[
    [0,-64,-24,-54,-4,34,28,9,.47],
    [.39,-51,-14,-44,6,26,19,-19,.38],
    [.85,-17,13,-14,8,25,29,29,.72],
    [1.35,22,59,87,4,8,17,60,.31],
    [1.65,25,42,71,-4,9,14,21,.55],
    [2.22,2,19,1,-3,24,28,-7,.69],
    [2.78,35,76,126,-4,11,5,36,.47],
    [3.20,54,107,108,-7,14,13,54,.22],
    [3.84,39,90,79,3,12,8,79,.67],
    [4.35,15,52,97,5,17,12,113,.38],
    [4.88,-22,24,37,7,23,42,88,.15],
    [5.25,-43,17,22,12,43,46,127,.29],
    [5.67,-41,11,34,9,38,36,159,.92],
    [6,-40,13,28,10,36,34,162,1]
  ];
  const arms=new Batch(trunk,true);
  function animateArm(s,t){
    let [a,b,h,f,g,l,twist,fan]=interpolate(s<0?leftPoses:rightPoses,t);
    const rad=PI/180;
    let dir=(pitch,pan)=>V(s*cos(pitch*rad)*cos(pan*rad),sin(pitch*rad)*cos(pan*rad),sin(pan*rad));
    let A=dir(a,f),B=dir(b,g),H=dir(h,l);
    let S=V(.167*s,.394+.014*max(A.y,0),-.004),E=S.clone().addScaledVector(A,.282),W=E.clone().addScaledVector(B,.246);
    ball(arms,S,.051,.055,.054,apricot,skin,18,13);
    let axisRows=[
      [-.08,.035],[-.03,.045],[0,.051],[.09,.053],[.20,.051],[.34,.048],[.49,.044],[.58,.042],
      [.69,.0385],[.80,.034],[.91,.031],[.976,.030],[1,.0297],[1.04,.0305],[1.11,.034],[1.21,.036],
      [1.35,.035],[1.52,.031],[1.68,.0257],[1.81,.0217],[1.94,.0196],[2,.0187],[2.06,.0179]
    ];
    let limbPath=axisRows.map(([u])=>{
      if(u<.81)return lerp(S,E,u);
      if(u>1.214)return lerp(E,W,u-1);
      let v=(u-.81)/.404;
      return E.clone().addScaledVector(A,-.0536*(1-v)*(1-v)).addScaledVector(B,.0526*v*v);
    });
    pipe(arms,limbPath,(u,j)=>[axisRows[j][1]*.96,axisRows[j][1]],(u,v)=>shade(apricot,.89+.14*smooth(.1,.85,v)),skin,18);
    const across=cross(A,Z).normalize(),along=cross(across,A).normalize();
    let capPt=(u,v)=>{
      let angle=u*TAU;
      let length=mix(-.044,.095,v)+.008*v*cos(angle*9);
      let radius=.035+.019*smooth(0,.28,v)+.009*sin(PI*v)+v*v*(.019+.010*sin(angle*9+.38));
      return S.clone().addScaledVector(A,length).addScaledVector(across,radius*cos(angle)).addScaledVector(along,radius*sin(angle));
    };
    grid(arms,84,13,capPt,(u,v)=>blend(oxblood,roseRed,v),satin,true);
    curve(arms,u=>capPt(u,1),92,.0023,champagne,gold,6);
    curve(arms,u=>capPt(u,.39).addScaledVector(A,.0014),53,.0029,0xc87a29,gold,6);
    curve(arms,u=>capPt(u,.82+.061*cos(u*TAU*9)),91,.00164,brass,gold,6);
    for(let j=0;j<9;j++){
      let p=capPt((j+.075)/9,1);
      let q=offset(p,.0049*sin(t*9+j),-.012-.003*sin(j+t),.0029*cos(t*8.48+j));
      pipe(arms,[p,q],.0011,brass,gold,5);
      ball(arms,q,.0029,.0037,.0029,champagne,gold,7,5);
    }
    let U=cross(B,Y);
    if(U.length()<.001)U.copy(X);U.normalize();
    let R=cross(U,B).normalize();
    for(let k=0;k<4;k++){
      let x=.013+.009*k,r=.022+.00093*k;
      curve(arms,u=>W.clone().addScaledVector(B,-x).addScaledVector(U,r*cos(TAU*u)).addScaledVector(R,r*sin(TAU*u)),24,k===2?.0037:.0024,k===2?0x0b7776:brass,k===2?glass:gold,6);
    }
    // Thumb, articulated fingers and nails share the palm's twisting local frame.
    let I=dir(h+90,0).applyAxisAngle(H,s*twist*rad),K=cross(H,I).multiplyScalar(s).normalize();
    const hand=(x,y,z)=>W.clone().addScaledVector(H,x).addScaledVector(I,y).addScaledVector(K,z);
    let palm=[[0,.019,.016],[.022,.026,.016],[.044,.036,.015],[.067,.037,.013],[.084,.033,.012],[.094,.028,.010],[.101,.008,.006]];
    grid(arms,18,palm.length-1,(u,v,i,j)=>{
      let [x,w,h]=palm[j],a=u*TAU;return hand(x+.006*v*sin(a),w*sin(a),h*cos(a)-.0018*v);
    },apricot,skin,true);
    for(let j=0;j<4;j++){
      let z=(1-fan)*(.037+.003*j)+.002*j,y=.024-.016*j,start=.085-.0036*max(0,j-1),length=[.074,.080,.074,.059][j];
      let bend=[-.001,.004,.009,.013][j];
      let finger=u=>{
        let d=fan*.0078*(1.37-j)*u;
        return hand(start+length*u*(1-.48*(1-fan)*u),y+d,
                    -.002-z*pow(u,1.55)-bend*sin(PI*u)+.005*fan*u*u);
      };
      curve(arms,finger,8,u=>(.0081-.0027*u)*(.99-.035*j)*(.92+.08*cos(4*PI*u)),(u,v)=>blend(apricot,rouge,.31*v),skin,8);
      ball(arms,finger(1),.005,.005,.005,apricot,skin,9,5);
      curve(arms,u=>finger(.825+.139*u).addScaledVector(K,.0041),4,.0024,0xb5162a,satin,5);
    }
    let thumb=[hand(.021,.014,0),hand(.036,.030,-.004),hand(.051,.039,-.010),hand(.073,.049+.010*fan,-.017),hand(.085,.05+.016*fan,-.021)];
    pipe(arms,spline(thumb,10),u=>.013-.0069*u,apricot,skin,10);
    ball(arms,thumb[4],.0061,.0061,.0061,apricot,skin,9,5);
  }
  // Footwork. The origin coincides with the ball of the supporting shoe.
  const legs=new Batch(dancer,true), shoes=[],limits=[];
  for(let s of [-1,1]){
    let joint=group(dancer), shoe=new Batch(joint);
    shoes.push(joint);
    const last=[
      [-.178,.003,.075,.065],[-.173,.019,.082,.047],[-.158,.029,.098,.042],
      [-.136,.033,.117,.037],[-.112,.033,.119,.037],[-.088,.030,.096,.035],
      [-.071,.030,.073,.030],[-.047,.034,.053,.018],[-.022,.041,.043,.006],
      [.004,.041,.037,.002],[.023,.037,.034,.003],[.046,.029,.029,.005],
      [.058,.016,.023,.009],[.062,.003,.017,.012]
    ];
    function shoePoint(a,j,d){
      let [z,w,top,base]=last[j];
      return V((w+d)*sin(a),mix(base-d,top+d,(cos(a)+1)*.5),z);
    }
    grid(shoe,24,last.length-1,(u,v,i,j)=>shoePoint(u*TAU,j,0),apricot,skin,true);
    grid(shoe,26,last.length-1,(u,v,i,j)=>{
      let a=[0,0,0,.55,.87,1.03,1.32,1.35,.0,0,0,0,0,0][j];
      return shoePoint(mix(a,TAU-a,u),j,.0027);
    },garnet,satin);
    grid(shoe,26,last.length-1,(u,v,i,j)=>shoePoint(mix(2.31,3.97,u),j,.0041),0x512023,velvet);
    lathe(shoe,0,-.154,[[.0,.014],[.003,.014],[.004,.011],[.023,.011],[.039,.023],[.05,.024]],oxblood,satin,14);
    for(let sign of [-1,1]){
      pipe(shoe,last.slice(1).map((_,i)=>shoePoint(sign*2.3,i+1,.0038)),.00135,brass,gold,5);
      pipe(shoe,spline([V(-sign*.030,.054,-.032),V(-sign*.015,.074,-.061),V(sign*.016,.099,-.085),V(sign*.033,.116,-.119)],11),.0049,ruby,satin,7);
    }
    arc(shoe,V(0,.116,-.119),.035,.033,.005,garnet,satin);
    gem(shoe,V(0,.047,-.013),.008,brass);
    shoe.finish();
  }
  function footwork(t,spin,waist,lift,shift){
    for(let i=0;i<2;i++){
      let s=i===0?-1:1,shoe=shoes[i];
      let step=smooth(1.69,2.205,t)*(1-smooth(4.25,4.82,t));
      let toe=i===0?V(-shift,-waist+.009*lift,.066):V(mix(.286,.155,step),-waist+.246*step,.181-.132*step+.057*sin(spin+.4)*step);
      shoe.position.copy(toe);
      let yaw=i===0?-.22+.14*lift:.53+.88*step;
      let pointe=i===0?.027+.30*lift:.04+.78*step;
      shoe.rotation.set(pointe,yaw,0,'YXZ');
      let hip=V(.084*s,-.106,-.008);
      let ankle=V(0,.106,-.121).applyEuler(shoe.rotation).add(toe);
      let axis=sub(ankle,hip),d=axis.length();axis.normalize();
      let forward=i===0?V(-.18,0,.89):V(.16+.97*step,0,.87);
      forward.addScaledVector(axis,-axis.dot(forward)).normalize();
      let bend=sqrt(max(.0007,.424*.424-.25*d*d));
      let knee=lerp(hip,ankle,.508).addScaledVector(forward,bend);
      limits[i]={hip,knee,ankle};
      let profile=[[-.12,.085],[.0,.093],[.14,.095],[.31,.084],[.52,.071],[.71,.061],[.84,.053],[.95,.048],[1,.047],[1.044,.046],[1.15,.048],[1.25,.053],[1.34,.054],[1.48,.049],[1.63,.040],[1.81,.029],[1.93,.027],[2,.027],[2.052,.026]];
      let path=profile.map(([x])=>x<1?lerp(hip,knee,x):lerp(knee,ankle,x-1));
      pipe(legs,path,(u,j)=>[profile[j][1]*1.04,profile[j][1]*.921],(u,v,p)=>shade(apricot,.69+.33*smooth(-.23,-.48,p.y)),skin,18);
      pipe(legs,path.slice(0,5),(u,j)=>[profile[j][1]*1.10,profile[j][1]],0x62071e,velvet,18);
    }
    legs.finish();
  }
  const belt=new Batch(dancer);
  rings(belt,[[-.168,.149,.111],[-.105,.189,.134],[-.061,.173,.131],[.007,.130,.102],[.044,.121,.096]],oxblood,velvet,44);
  rings(belt,[[-.015,.145,.112],[.0,.138,.108],[.018,.130,.102],[.047,.123,.098],[.057,.121,.097]],0x510718,satin,48,
        (p,a,v)=>{p.y-=.021*pow(max(0,cos(a)),11);return p});
  for(let k=0;k<3;k++){
    curve(belt,u=>{
      let a=TAU*u;
      return V((.123+k*.011)*sin(a),.055-k*.032-.021*pow(max(0,cos(a)),11),(.099+k*.007)*cos(a));
    },70,k===1?.0024:.0040,champagne,gold,7);
  }
  for(let j=0;j<27;j++){
    let a=TAU*(j+.5)/27;
    ball(belt,V(.134*sin(a),.015-.021*pow(max(0,cos(a)),11),.106*cos(a)),.0055,.0054,.0054,brass,gold,8,5);
  }
  rose(belt,V(-.085,.012,.078),.046,rot(-.1,-.66,0),ruby);
  rose(belt,V(-.064,-.006,.086),.030,rot(-.12,-.38),0xdf291b);
  belt.finish();
  const skirt=new Batch(dancer,true);
  function rotation(t){
    let u=clamp(t-1.50,0,3),a=.37;
    let rise=x=>(x-a/PI*sin(PI*x/a))*.5;
    return 4*PI*(u<a?rise(u):u>3-a?3-a-rise(3-u):u-a*.5)/(3-a);
  }
  function flare(t){
    return smooth(1.49,2.33,t)*(1-smooth(4.20,5.37,t))+.095*gauss((t-5.52)/.195,0);
  }
  function danceCloth(t,angle){
    // A delayed hem carries the two phases of rotation and the settling pulse.
    let sag=exp(-2.90*max(0,t-4.63))*sin((t-4.63)*12.2)*smooth(4.5,4.85,t);
    function roll(u){
      let lag=.253*u*u+.058*u;
      let lift=flare(t-.096*u)*(1+.051*sin(6.5*t+u*.8));
      let inertia=rotation(t-lag)-angle+.76*u*u*sag;
      let radius=mix(.132+.181*u+.173*u*u,.132+.797*u,lift);
      let height=mix(.013-.859*u,.013-.243*(1-exp(-4.02*u))-.294*u+.018*u*u,lift);
      return {u,lag,lift,inertia,radius,height};
    }
    let theta=angle*.27;
    function drape(a,k){
      let {u,lift,inertia,radius,height}=k;
      let t1=a+inertia, b=a+inertia*.30;
      let wave0=sin(3*b+theta+.82*sin(t*5.9)+1.51*u);
      let wave1=cos(5*b-.44*theta-3.94*u+1.2*t),wave2=cos(2*b+theta*.34+t*3.2);
      let fold=sin(13*a+1.3*u+.51*sin(5*a+4.98*u))+.61*cos(9*a-1.02*u)+.32*sin(24*a-1.35*u);
      let play=.53*wave0+.36*wave1+.27*wave2;
      let kick=max(0,cos(t1-.78));
      radius+=u*(.035*fold+.039*play+.032*lift*wave2+.024*kick);
      height+=u*u*(.026*play+lift*(.136*play+.015*fold)+sag*.074)+.018*u*kick;
      if(u>.052 && height<-.092){
        // Soft radial collision envelope around the two articulated legs.
        let st=sin(t1),ct=cos(t1),aspect=.793+.198*u;
        for(let {hip,knee,ankle} of limits){
          let p=height>=knee.y?hip:knee,q=height>=knee.y?knee:ankle;
          let f=clamp((height-p.y)/(q.y-p.y));
          let x=mix(p.x,q.x,f),z=mix(p.z,q.z,f)/aspect;
          let d=sqrt(x*x+z*z+.00001),along=(st*x+ct*z)/d;
          let reach=height>=knee.y?mix(.108,.074,f):mix(.077,.054,f);
          let clear=(d+reach)*exp(-4.9*(1-along));
          let overlap=clear-radius;
          radius+=smooth(.052,.18,u)*.5*(overlap+sqrt(overlap*overlap+.00050));
        }
      }
      return [t1,radius,height,fold];
    }
    let base=Array.from({length:30},(_,i)=>roll(i/29));
    grid(skirt,224,29,(u,v,i,j)=>{
      let [a,r,y]=drape(TAU*u,base[j]);
      return V(r*sin(a),y,r*cos(a)*(.793+.198*v));
    },(u,v)=>blend(0x440519,0x790825,.52+.30*cos(14*TAU*u)),velvet,true);
    // Each flounce is gathered independently. Its cut is longer than the fitted skirt underneath.
    const hems=[
      [.736,1.014,0x740624,0x9f102d,37],
      [.521,.817,0x83061e,0xcd102a,32],
      [.295,.605,0x81021d,0xc20625,29],
      [.105,.383,0x85021d,0xc80923,24],
      [.006,.211,0x7a071d,0x9c0a2a,23]
    ];
    for(let n=0;n<hems.length;n++){
      let [start,end,a0,a1,count]=hems[n], pleats=final?400:304, d=final?23:17;
      let rows=Array.from({length:d+1},(_,j)=>roll(mix(end,start,j/d)));
      grid(skirt,pleats,d,(u,v,i,j)=>{
        let a=u*TAU,k=rows[j],w=1-v;
        let [b,r,y,fold]=drape(a,k),push=k.lift;
        let motif=count*a+.67*sin(6*a+.29*n)+n*.74+1.77*w-.72*push*sin(a*3+t*5.6);
        let gather=sin(motif)+.21*sin(motif*2+.4)+.17*cos(Math.round(count*.7)*a+.24*n);
        let fit=1-n*.113;
        let hem=.012+k.u*.007+fit*(.075+.028*gather)*pow(w,1.57);
        let tuck=.022*fit*pow(w,2)*cos(motif+.36);
        let tilt=push*(1-exp(-8*k.u));
        r+=hem*(1-.56*tilt)+tuck*tilt;
        y+=hem*tilt*.84+tuck*(1-.46*tilt);
        b+=.005*fit*sin(motif+.77)*w*w;
        return V(r*sin(b),y,r*cos(b)*(.793+.198*k.u));
      },(u,v)=>shade(blend(a0,a1,pow(1-v,.83)),(.62+.42*pow(1-v,.51))*(.93+.10*cos(u*TAU*count+1.77*(1-v)+n*.74))),frill,true);
    }
    skirt.finish();
  }
  // Courtyard, nested arcades, column capitals and zellige revetments.
  const court=new Batch(landscape);
  const limestone=0xeac490, ashlar=0xfce0ad, umber=0x784431, adobe=0xb34c32, terracotta=0xad4932;
  const lapis=0x075a66, turquoise=0x14978d, teal=0x164c57, darkWood=0x43222a;
  const stage=new Batch(scene);
  stage.face(V(-24,.0,18),V(24,.0,18),V(24,.0,-30),V(-24,.0,-30),0xffffff,water);
  const pool=stage.finish();
  function capital(b,x,z,h,row){
    let col=row===0?0xf6d7a2:0xe4c49a;
    let sc=h/1.67;
    let profile=[[.0,.144],[.05,.144],[.08,.121],[.10,.122],[.12,.099],[.15,.109],[.18,.105],[.205,.086],[.22,.088],[1.32,.071],[1.345,.082],[1.375,.082],[1.385,.097],[1.41,.097],[1.49,.128],[1.54,.136],[1.567,.118],[1.60,.137],[1.612,.146]];
    profile=profile.map(([a,r])=>[a*sc,r]);
    rings(b,profile.map(([y,r])=>[y,r,r,z,x]),(u,v,p)=>shade(col,.71+.28*smooth(.09,.43,p.y)),stone,36,(p,a,v,j)=>{
      if(j===8||j===9){
        let r=.0047*cos(a*12);
        p.x+=sin(a)*r;p.z+=cos(a)*r;
      }
      return p;
    });
    for(let y of [.055,1.345,1.395,1.56]){
      let r=y<.15?.141:y<1.36?.082:y<1.40?.098:.141;
      lathe(b,x,z,[[sc*y,r],[sc*y+.012,r*1.02],[sc*y+.022,r]],row===0?brass:umber,row===0?gold:stone,21);
    }
    box(b,x,.043,z,.324,.086,.324,limestone);
    box(b,x,1.641*sc,z,.32,.059*sc,.32,ashlar);
    for(let j=0;j<12;j++){
      let a=j*TAU/12;
      b.face(V(x+.095*sin(a),1.408*sc,z+.095*cos(a)),
             V(x+.141*sin(a-.215),1.515*sc,z+.141*cos(a-.215)),
             V(x+.151*sin(a),1.538*sc,z+.151*cos(a)),
             V(x+.141*sin(a+.215),1.515*sc,z+.141*cos(a+.215)),j%2?umber:adobe);
    }
  }
  function arch(b,x,z,span,y,row,side=0){
    let r=span*.438, R=span*.532, base=y+.224*r, alpha=-.223, high=base+R+.17;
    let world=(u,h,d)=>side?V(x+d*side,h,z+u):V(x+u,h,z+d);
    let pt=(a,r,d)=>world(cos(a)*r,base+sin(a)*r,d);
    const count=25;
    let bg=row===0?limestone:0xe3b67e,outer=row===0?.196:.157;
    for(let i=0;i<count;i++){
      let start=mix(alpha,PI-alpha,i/count),end=mix(alpha,PI-alpha,(i+1)/count);
      let c=shade(i%2?pick([adobe,terracotta,0xbd5634,0xa74429]):pick([ashlar,0xffdfa9,0xf1ce96]),range(.91,1.02));
      let d=outer+range(-.001,.001);
      for(let k=0;k<3;k++){
        let p=mix(start,end,k/3),q=mix(start,end,(k+1)/3);
        for(let s of [-1,1]){
          let h=s*d;
          b.face(pt(p,r,h),pt(q,r,h),pt(q,R,h),pt(p,R,h),c);
          b.face(pt(p,R*.985,h*1.022),pt(q,R*.985,h*1.022),pt(q,R,h*1.022),pt(p,R,h*1.022),0xe0a454);
          b.face(pt(p,r,h*1.022),pt(q,r,h*1.022),pt(q,r+.018,h*1.022),pt(p,r+.018,h*1.022),0xffdaad);
          if(p>=-.03&&q<=PI+.03){
            let pa=pt(p,R-.017,s*(outer-.021)),qa=pt(q,R-.017,s*(outer-.021));
            b.face(pa,qa,world(cos(q)*R,high,s*(outer-.021)),world(cos(p)*R,high,s*(outer-.021)),bg,plaster,v=>[side?v.z:v.x,v.y]);
          }
        }
        b.face(pt(p,r,-d),pt(q,r,-d),pt(q,r,d),pt(p,r,d),shade(c,.78));
      }
      for(let s of [-1,1]){
        let a=start,h=s*(d+.001);
        b.face(pt(a,r,h),pt(a,R,h),pt(a+.003,R,h),pt(a+.003,r,h),0xffdb9e);
      }
    }
    if(!side){
      box(b,x,high+.15,z,span,.31,.35,bg,plaster,p=>[p.x,p.y]);
      for(let [k,c] of [[0,umber],[.047,brass],[.091,darkWood],[.143,adobe]])box(b,x,high+k,z,span,.038,.462,c);
    }
    return high;
  }
  for(let row=0;row<4;row++){
    let z=[-4.05,-6.28,-8.84,-11.73][row],span=2.20,h=[1.67,1.73,1.83,1.95][row];
    for(let i=-3;i<=3;i++)arch(court,i*span,z,span,h,row);
    for(let i=-4;i<=3;i++)capital(court,(i+.5)*span,z,h,row);
    if(row===0)box(court,0,4.46,z,16,2.16,.61,ashlar,plaster,p=>[p.x,p.y]);
  }
  for(let s of [-1,1]){
    let x=s*3.30;
    for(let k=0;k<4;k++){
      let z=-2.95+k*2.20;
      arch(court,x,z,2.2,1.67,0,s);
      capital(court,x,z+1.1,1.67,0);
    }
    box(court,x+s*.94,3.46,0,2.12,.59,9.5,ashlar);
    box(court,x+s*1.91,1.68,-3.01,.30,3.36,18,limestone,plaster,p=>[p.z,p.y]);
    box(court,x+s*1.734,.455,-3.01,.058,.91,18,0xffffff,ceramic,p=>[p.z,p.y]);
    box(court,x+s*1.68,.89,-3.01,.122,.052,18,teal);
    for(let x0 of [2.20,4.4]){
      box(court,x0*s,.45,-10.1,2.2,.9,.09,0xeadeac,ceramic,p=>[p.x,p.y]);
      box(court,x0*s,.9,-10.03,2.2,.038,.22,brass,gold);
    }
  }
  // Small brass lanterns with blown amber glass, suspended from the vaults.
  function lantern(b,x,y,z,L){
    let glassY=y-L;
    lathe(b,x,z,[[glassY+.21,.005],[y+.4,.005]],darkWood,stone,7);
    lathe(b,x,z,[[glassY-.166,.003],[glassY-.116,.044],[glassY-.087,.081],[glassY-.067,.099],[glassY+.067,.099],[glassY+.093,.082],[glassY+.118,.058],[glassY+.213,.012]],0x89401c,gold,8);
    lathe(b,x,z,[[glassY-.069,.100],[glassY+.069,.100]],0xffb744,lit,8);
    for(let k=0;k<8;k++){
      let a=TAU*k/8;
      let pt=(y,r)=>V(x+r*sin(a),glassY+y,z+r*cos(a));
      pipe(b,[pt(-.085,.084),pt(-.069,.103),pt(.069,.103),pt(.085,.084)],.006,brass,gold,4);
    }
    ball(b,V(x,glassY-.166,z),.018,.025,.018,brass,gold,7,5);
  }
  for(let s of [-1,1])for(let k=0;k<3;k++)lantern(court,s*2.2,2.82,-4.23-2.48*k,.84-.16*k);
  for(let k=0;k<22;k++){
    let x=range(-13,13),z=range(-24,-18);
    let h=range(.71,1.17);
    box(court,x,h*.5,z,range(1.1,2.8),h,2.2,pick([0xe5a064,0xffd496,limestone,0xeac69d]));
    if(k%3===0)ball(court,V(x,h,z),.6,.53,.6,teal,stone,18,12);
  }
  court.finish();
  // Bitter-orange trees, climbing flowers and cypress silhouettes.
  const garden=new Batch(landscape);
  function sprig(b,root,tip,w,c){
    let axis=unit(sub(tip,root)),wings=cross(axis,V(range(-1,1),range(-1,1),range(-1,1))).normalize().multiplyScalar(w);
    let mid=lerp(root,tip,.49),peak=offset(mid,0,w*.44,0);
    let l=add(mid,wings),r=sub(mid,wings);
    b.face(root,l,peak,null,shade(c,.69),leaf);
    b.face(l,tip,peak,null,c,leaf);
    b.face(tip,r,peak,null,shade(c,.77),leaf);
    b.face(r,root,peak,null,shade(c,.60),leaf);
  }
  function shrub(x,y,z,w,h,n,fruit){
    let base=V(x,y,z);
    for(let j=0;j<n;j++){
      let a=range(0,TAU),l=range(-1,1),v=pow(rand(),.37),r=w*v*sqrt(1-l*l);
      let p=offset(base,r*cos(a),h*v*l,r*sin(a));
      let th=a+range(-1.59,1.59);
      let q=offset(p,.103*cos(th),range(-.09,.085),.103*sin(th));
      let c=shade(pick([0x315936,0x134731,0x2c572c,0x749944,0x456f3b]),.93+.34*l);
      sprig(garden,p,q,range(.021,.047),c);
      if(fruit&&j%32===0)ball(garden,p,.040,.042,.040,pick([0xe57613,0xff8d16,0xdc4812]),satin,9,5);
    }
  }
  function orange(x,z,s){
    let cols=pick([lapis,terracotta,teal]);
    let profile=[[0,.173],[.018,.201],[.072,.204],[.101,.158],[.139,.204],[.232,.265],[.33,.266],[.394,.245],[.424,.245],[.445,.271],[.487,.263],[.48,.229]];
    rings(garden,profile.map(([a,r])=>[a*s,r*s,r*s,z,x]),(u,v)=>shade(cols,1+.15*cos(24*PI*u)),stone,48);
    for(let [y,r] of [[.066,.203],[.146,.218],[.406,.25],[.449,.276]])arc(garden,V(x,y*s,z),r*s,r*s,.008*s,brass,gold,32);
    lathe(garden,x,z,[[.247*s,.271*s],[.346*s,.269*s]],0xfcdb93,ceramic,36);
    pipe(garden,[V(x,.39*s,z),V(x-.033,.65*s,z),V(x+.021,.92*s,z),V(x,1.22*s,z)],u=>.045-.018*u,0x663628,stone,9);
    for(let i=0;i<8;i++){
      let a=TAU*i/8;
      pipe(garden,[V(x,.83*s,z),V(x+.21*cos(a),1.16*s,z+.21*sin(a)),V(x+.31*cos(a),1.39*s,z+.31*sin(a))],u=>.024-.021*u,umber,stone,6);
    }
    shrub(x,1.51*s,z,.51*s,.64*s,921,true);
  }
  for(let s of [-1,1]){
    orange(s<0?-2.63:2.69,s<0?-2.56:-2.73,s<0?1.16:1.09);
    orange(s<0?-1.71:1.61,s<0?-5.44:-5.04,s<0?.94:.82);
    for(let j=0;j<8;j++){
      let x=s*range(1.69,6.45),z=range(-17,-11.8);
      let h=range(1.175,1.98),r=range(.27,.52);
      ball(garden,V(x,h,z),r,h,r,pick([0x22503b,0x4a6c32,0x396739]),leaf,16,18);
    }
    for(let j=0;j<17;j++){
      let x=s*range(2.94,4.22),z=range(-3.74,-2.98),y=range(2.27,3.28)-.48*(abs(x)-3);
      let p=V(x,y,z);
      for(let k=0;k<45;k++){
        let q=offset(p,range(-.21,.21),range(-.27,.22),range(-.21,.22));
        sprig(garden,q,offset(q,range(-.12,.12),range(-.16,.08),range(-.1,.12)),.043,pick([0x385324,0x415926,0x174931]));
        if(k%4===0){
          for(let a=0;a<3;a++)sprig(garden,q,offset(q,.057*cos(2.09*a),range(-.05,.05),.057*sin(2.09*a)),.038,pick([0xa80d36,0xf1444c,0xc30e44,0xe42061]));
        }
      }
    }
  }
  // Trailing bougainvillea on the outer jambs.
  for(let s of [-1,1]){
    for(let j=0;j<7;j++){
      let x=s*range(2.26,3.26),y=range(2.74,3.26),z=range(-3.98,-3.50);
      let drop=range(.47,1.08)*(.48+.56*(abs(x)-2.12));
      let vine=t=>V(x+s*(.167*t+.097*sin(7*t+j)),y-t*drop,z+.064*cos(t*4+j));
      curve(garden,vine,19,u=>.011*(1.04-u),0x6d4526,stone,6);
      for(let k=0;k<44;k++){
        let u=rand(),e=vine(u),d=offset(e,range(-.123,.123),range(-.125,.051),range(-.114,.122));
        sprig(garden,e,d,.039,pick([0x347539,0x304514,0x203c2b]));
        if(k%3!==0){
          let c=pick([0xcc2951,0xbf0047,0xea3661,0xa0213e]);
          for(let l=0;l<3;l++){
            let a=l*TAU/3+j;
            sprig(garden,d,offset(d,.056*cos(a),.056*sin(a),.041),.024,c);
          }
        }
      }
    }
  }
  garden.finish();
  const petalField=new Batch(cast,true),petals=[];
  for(let i=0;i<235;i++) {
    let sweeping=i<175,r=range(.27,1.7),a=range(0,TAU);
    let start=range(1.32,3.0),peak=range(3.36,4.18);
    let stream=i<99;
    if(stream){
      a=(i%2===0?.62:3.39)+range(-.46,.46);
      r=range(.52,1.11);
      start=1.34+1.67*i/99;
      peak=3.14+.93*i/99+range(-.13,.12);
    }
    petals.push({a,r,start,peak,fall:range(4.85,6.08),speed:stream?range(3.34,3.63):range(2.28,3.92),
      dest:stream?range(1.36,1.76):range(1.01,1.97),high:stream?range(1.73,2.26):range(.58,2.41),size:range(.017,.038),
      hue:pick([0xc00021,0xbf0936,0xe91530,0xd8192f,0xa4082a,0xff4054]),
      sweeping,x:range(-2.70,2.70),z:range(-3.40,1.48),phase:range(-4,3)});
  }
  function movePetals(t){
    for(let o of petals){
      let {start,peak,fall,speed,a,dest,high,sweeping,size,phase}=o;
      let age=t-start;
      let lift=smooth(start,peak,t)*(1-smooth(peak,fall,t));
      let travel=smooth(start,fall,t),twirl=smooth(start-.043,start+.31,t)*(1-smooth(fall-.43,fall,t));
      let distance=x=>x<=0?0:x<.42?x*x/.84:x-.21;
      let spin=speed*(distance(age)-distance(t-fall+.42));
      let theta=a+spin;
      let r=mix(o.r,dest,travel)+.15*twirl*sin(phase+age*3.3)+.24*lift;
      let x=sweeping?sin(theta)*r:o.x,z=sweeping?cos(theta)*r:o.z;
      let y=sweeping?max(0,high*lift+.053*twirl*sin(phase+t*6.9)):0;
      // A little cross-draught parts the fountain of petals at eye level.
      if(sweeping&&z>.0){
        let q=smooth(.02,.86,cos(theta));
        y=mix(y,1.26*Math.tanh(y/1.26),q);
      }
      let flutter=sweeping?twirl:0;
      let ph=flutter*(sin(t*6.2+phase)*1.30+.7),tilt=flutter*1.13*cos(phase-t*7.3);
      let e=rot(ph,theta+.63*sin(age*2.97)*flutter+phase,tilt);
      let P=V(x,.006+size*.17+y,z);
      grid(petalField,5,5,(u,v)=>{
        let a=TAU*(u-.5),k=sin(v*PI);
        let p=V((u*2-1)*(.018+.77*pow(max(k,0),.56))*(.74+.39*v),
          .19*cos(a*.91+PI)*k+.29*v*v-.18*sin(PI*v),2*v-1+.11*cos(a*1.7)*v);
        p.multiplyScalar(size).applyEuler(e).add(P);p.y=max(.0019,p.y);return p;
      },(u,v)=>blend(shade(o.hue,.36),blend(o.hue,0xff8885,.091),pow(v,.47)),petal);
    }
    petalField.finish();
  }
  // The smallest beads rise only a few centimetres above the mosaic.
  const spray=new Batch(cast,true);
  const impulses=[.52,1.44,2.07,2.91,3.57,4.32,4.91,5.34].map((start,k)=>({
    start,off:k===6,beads:Array.from({length:16},()=>({
      speed:range(.52,1.24),a:range(0,TAU),lag:range(0,.088),vy:range(.43,1.08),r:range(.0019,.0047)
    }))
  }));
  function moveSpray(t){
    for(let event of impulses){
      let dt=t-event.start;
      if(dt<0||dt>.35)continue;
      for(let {speed,a,lag,vy,r} of event.beads){
        let age=dt-lag,y=age*(vy-4.905*age);
        if(y<.001)continue;
        let d=.035+age*speed;
        let p=V(d*sin(a),y,d*cos(a));
        if(event.off)p.add(uniforms.focusFoot.value);
        ball(spray,p,r,r*1.32,r,0xadf8ff,glass,6,4);
        ball(spray,offset(p,-.39*r,.54*r,.52*r),.57*r,.54*r,.58*r,0xffedba,lit,5,3);
      }
    }
    spray.finish();spray.obj.visible=spray.geo.index.count>0;
  }
  function animate(t){
    uniforms.time.value=t;
    let angle=rotation(t),lift=smooth(1.26,1.81,t)*(1-smooth(4.12,4.87,t));
    let release=smooth(4.21,5.80,t);
    let b=smooth(0,1.5,t);
    let shift=mix(.102,.049,lift)+.009*sin(3*t);
    let waist=1.019+.047*lift+.0084*sin(3.4*t)-.022*gauss((t-1.3)/.18,0)-.03*gauss((t-4.67)/.22,0);
    dancer.position.set(shift,waist,-.066).applyAxisAngle(Y,angle);
    dancer.rotation.y=angle;
    trunk.rotation.set(-.034+.044*cos(2.59*t),-.18*(1-b)-.152*sin(angle)-.023*sin(5*t),
      .070*(1-b)+.067*sin(t*2.54)+.040*sin(angle), 'YXZ');
    head.rotation.set(.019+.13*(1-b)-.133*gauss((t-1.21)/.36,0)+.057*sin(2.8*t)+release*.113,
      -.29*(1-b)-.764*sin(angle)+.141*sin(3*angle)+.10*sin(3.58*t)-.117*release,
      -.152*(1-b)+.049*sin(5.16*t)+.092*sin(angle),'YXZ');
    for(let i=0;i<2;i++){
      earrings[i].rotation.set(.16*sin(6.23*t)+.28*sin(angle),.17*(i?1:-1),(.25*lift+.054*sin(10.11*t))*(i?1:-1));
    }
    animateEyes(t);
    animateArm(-1,t);animateArm(1,t);arms.finish();
    footwork(t,angle,waist,lift,shift);
    uniforms.focusFoot.value.copy(shoes[1].position).applyAxisAngle(Y,angle).add(dancer.position);
    uniforms.wave.value=lift;
    danceCloth(t,angle);movePetals(t);moveSpray(t);
    // A subtle dolly move makes room for the rising hands, then comes in to the final curtsy.
    let out=smooth(.12,1.67,t)*(1-smooth(4.05,5.69,t));
    let look=.803+.129*out-.006*release;
    let distance=4.235+.492*out-.085*release;
    let x=.346*cos(.81*t)-.079;
    cam.position.set(x,1.034+.381*out+.026*sin(t*1.15),distance);
    cam.lookAt(.038-.043*out,look,0);
    mirror.position.set(x,-cam.position.y,distance);
    mirror.up.set(0,-1,0);
    mirror.lookAt(.038-.043*out,-look,0);
    lensParams.distanceFocus.value=distance+.049;
  }
  let farBuilt=false;
  renderer.setClearColor(0x88b0c4);
  function expose(t){
    animate(t);
    scene.overrideMaterial=lightScene;
    pool.visible=false;horizon.visible=false;
    if(!farBuilt){cast.visible=false;farMap();cast.visible=true;farBuilt=true}
    nearMap();
    scene.overrideMaterial=null;horizon.visible=true;
    uniforms.reflected.value=null;
    renderer.setRenderTarget(reflection);renderer.render(scene,mirror);
    uniforms.reflected.value=reflection.texture;
    pool.visible=true;
    renderer.setRenderTarget(hdr);renderer.render(scene,cam);
  }
  return function draw(t){
    if(!temporal)expose(t);
    else{
      let samples=(t>1.45 && t<4.95)?7:3;
      let duration=samples===7?.0096:.0094;
      shutterParams.gain.value=1/samples;
      renderer.setRenderTarget(exposure);renderer.setClearColor(0);renderer.clear();
      for(let i=samples-1;i>=0;i--){
        let dt=duration*Math.ceil(i*.5)*(i%2?1:-1)/samples;
        expose(clamp(t+dt,0,5.99999));
        renderer.autoClear=false;
        exposure.texture.generateMipmaps=i===0;
        renderer.setRenderTarget(exposure);renderer.render(shutterScene,lensCam);
        renderer.autoClear=true;
      }
    }
    renderer.setRenderTarget(null);renderer.render(lensScene,lensCam);
  };
}
