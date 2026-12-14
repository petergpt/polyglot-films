'use strict';
// The whole wall, and each group of 15, use a single decoder. Projection,
// animation, picking and keyboard navigation all use the same coordinates.
function filmSurface(stage,api){
 const canvas=$('.filmField',stage),ctx=canvas.getContext('2d');
 const atlas=document.createElement('canvas'),copy=atlas.getContext('2d',{alpha:false});
 const host=$('.filmSpace',stage),lens=$('.filmLens',host),tiles=$('.filmCards',stage);
 const keys=$('.filmKeys',stage),video=$('.filmFeed',stage),poster=new Image();
 const ids=data.mosaic.keys.map(k=>'g-'+k);
 const index=new Map(ids.map((id,n)=>[id,n]));
 const clamp=(x,a,b)=>Math.max(a,Math.min(b,x)),mod=(v,n)=>(v%n+n)%n;
 const pi=Math.PI,tau=2*pi,lerp=(a,b,k)=>a+(b-a)*k;
 // Stable variation in size, phase and resting angle. Reloading a URL returns
 // to the same composition. Only Shuffle changes the order.
 const salt=(n,s=1)=>mod(43758.5453*Math.sin((n+11.5)*78.233+31.323*s),1);
 const metadata=new Map(ids.map((id,i)=>[id,{phase:salt(i)*tau,rad:salt(i,2),spin:salt(i,3)-.5}]));
 let source='',sheet=null,ready=false,lastTime=-1,loaded=false,stillReady=false;
 let mode='',who='',moving=!reduce,visible=false,held=false,dirty=true,order=[];
 let width=1,height=1,dpr=1,cx=0,cy=0,radius=0,zoom=1,aim=1,yaw=0,tilt=0;
 let panX=0,panY=0,velX=0,velY=0,age=0,frame=0,last=0,grab=null;
 let hover='',arm=0,accent='',surface=[],old=null,start=0;
 let anchors=[],layout=[],thumbs=[],glideX=0,glideY=0,glanceX=0,glanceY=0;
 let twist=0,spin=0,burst=0,shaking=false,lastShake=-Infinity,focusByKey=false;
 let pulseX=0,pulseY=0,wake=0;
 const paper=getComputedStyle(stage).getPropertyValue('--bg').trim()||'#faf9f5';
 const overview=ids.slice();
 const first=index.get('g-c-08');
 if(first>0)[overview[0],overview[first]]=[overview[first],overview[0]];
 const shouldDraw=()=>visible&&mode&&!held&&!document.hidden&&!box.open&&!reader.open;
 function queue(){
   dirty=true;
   if(shouldDraw()&&!frame)frame=requestAnimationFrame(draw);
 }
 function arrangeFeed(){
   const group=who&&data.sheets.includes(who);
   const next=mode?(group?'languages/'+who:'wall/mosaic'):'';
   if(source!==next){
     source=next;lastTime=-1;ready=false;
     sheet=group?new Map(data.languages[who].map((id,i)=>[id,i])):null;
     video.pause();video.removeAttribute('src');video.load();
     tiles.classList.remove('sheetPlaying');
   }
   if(!shouldDraw()){video.pause();last=0;cancelAnimationFrame(frame);frame=0;return}
   if(!loaded){poster.src=media+'wall/mosaic.jpg';loaded=true}
   if(!video.hasAttribute('src')&&(moving||!reduce)){
     video.muted=true;video.defaultMuted=true;video.playsInline=true;
     video.src=media+source+'.mp4';
   }
   if(moving){
     if(video.paused)video.play().catch(()=>{if(shouldDraw()&&video.paused)queue()});
   }else video.pause();
   queue();
 }
 poster.onload=()=>{stillReady=true;queue()};
 video.onloadeddata=video.oncanplay=()=>queue();
 video.onerror=()=>{ready=false;tiles.classList.remove('sheetPlaying');queue()};
 function crop(target,id,x,y,w,h){
   const compact=ready&&sheet&&sheet.has(id),im=ready&&(!sheet||compact)?atlas:stillReady?poster:null;
   if(!im)return;
   const n=compact?sheet.get(id):index.get(id),cols=compact?5:data.mosaic.cols;
   const tw=im.width/cols,th=im.height/(compact?3:data.mosaic.rows);
   target.drawImage(im,n%cols*tw+1,Math.floor(n/cols)*th+1,tw-2,th-2,x,y,w,h);
 }
 function sample(){
   if(video.readyState>=2&&video.videoWidth&&video.currentTime!==lastTime){
     if(atlas.width!==video.videoWidth||atlas.height!==video.videoHeight){
       atlas.width=video.videoWidth;atlas.height=video.videoHeight;
     }
     copy.drawImage(video,0,0);lastTime=video.currentTime;ready=true;
     if(thumbs.length){
       for(const {target,id} of thumbs)crop(target,id,0,0,208,117);
       tiles.classList.add('sheetPlaying');
     }
   }
 }
 function showCards(){
   tiles.hidden=!who;
   tiles.classList.remove('sheetPlaying');
   tiles.innerHTML=who?order.map(id=>'<button class="filmCard" data-detail="'+id+'" aria-label="'+esc(gallery[id].title)+'"><img alt="" src="'+thumb(id)+'"><canvas width="208" height="117" aria-hidden="true"></canvas></button>').join(''):'';
   thumbs=$$('.filmCard',tiles).map(el=>({el,id:el.dataset.detail,target:$('canvas',el).getContext('2d',{alpha:false})}));
   lastTime=-1;
 }
 function measure(){
   const w=canvas.clientWidth,h=canvas.clientHeight;
   if(!w||!h)return;
   width=w;height=h;cx=w*.5;cy=h*.5;
   const gutter=keys.offsetHeight&&getComputedStyle(keys).position==='absolute'?Math.min(152,w*.148):0;
   const span=Math.min(w-gutter*2,h);
   radius=span*(who?.389:.438);
   dpr=Math.min(devicePixelRatio||1,2,Math.sqrt(3300000/(w*h)));
   const a=Math.round(w*dpr),b=Math.round(h*dpr);
   if(canvas.width!==a||canvas.height!==b){canvas.width=a;canvas.height=b}
   if(mode&&mode!=='globe')pack(gutter);
   hideLens();queue();
 }
 const resize=new ResizeObserver(measure);resize.observe(canvas);
 const intersection=new IntersectionObserver(([e])=>{
   visible=e.isIntersecting;
   if(!visible){hideLens();grab=null}
   arrangeFeed();
 });
 intersection.observe(host);

 // Each band has a different population. This keeps the polar tiles broad
 // and avoids a single seam from pole to pole.
 function seats(){
   const small=order.length===15,bands=small?7:19;
   const counts=small?[1,2,3,3,3,2,1]:[];
   if(!small){
     const mass=Array.from({length:bands},(_,i)=>Math.sin(pi*(i+.5)/bands));
     const sum=mass.reduce((a,b)=>a+b,0);
     let used=0,cumulative=0;
     for(const m of mass){
       cumulative+=m;
       const next=Math.round(cumulative*order.length/sum);
       counts.push(next-used);used=next;
     }
   }
   anchors=[];
   for(let r=0;r<bands;r++){
     const lat=small?[-1.055,-.658,-.32,0,.32,.658,1.055][r]:pi*((r+.5)/bands-.5);
     const n=counts[r],offset=r===(bands-1)/2?0:small?[.08,.65,-.22,0,.18,.29,-.11][r]:.38*Math.cos(r*2.91);
     for(let j=0;j<n;j++){
       const lon=tau*(j+offset)/n, z=Math.cos(lon)*Math.cos(lat);
       const w=small?(n===1?.545:n===2?.626:.598):tau*Math.cos(lat)/n*.855;
       anchors.push({lat,lon,z,w,h:small?.503:pi/bands*.824});
     }
   }
   anchors.sort((a,b)=>b.z-a.z);
 }
 function globe(){
   const small=!!who,list=[],r=radius*zoom,depth=small?.16:.44,focal=r*Math.sqrt(1-depth*depth);
   const t=age,wind=Math.min(1,1.12/zoom),swing=(small?tilt*.19:tilt)+wind*(.07*Math.sin(t*.65)+.036*glanceY);
   const sy=Math.sin(swing),cyaw=Math.cos(swing);
   for(let i=0;i<order.length;i++){
     const id=order[i],seat=anchors[i],{phase,rad,spin}=metadata.get(id);
     const wave=t*(.93+.31*rad)+phase,swim=Math.sin(wave),swell=Math.cos(.88*wave);
     const lat=seat.lat+wind*(small?.019:.012)*swim;
     const angle=seat.lon+yaw+(twist+.041*Math.sin(t+4*lat))*Math.sin(lat*2.2)+wind*(.025*swell+.025*glanceX);
     // Spread a small collection over the visible hemisphere. The return
     // around the far side is compressed so a viewer can see every film.
     const signed=mod(angle+pi,tau)-pi;
     const lon=small?Math.sign(signed)*(.376*Math.abs(signed)+.395*(signed/pi)**4):angle;
     const s=Math.sin(lat),c=Math.cos(lat),ls=Math.sin(lon),lc=Math.cos(lon);
     const nx=ls*c,ny=cyaw*s-sy*lc*c,z=sy*s+cyaw*lc*c;
     const edge=(z-depth)/(1-depth*z);
     if(!small&&edge<-.19)continue;
     const rim=1-clamp(edge,0,1),bend=wind*rim*rim;
     const ripple=swim*.43+.57*Math.sin(2.7*lon+2.1*lat+t*1.4);
     const wander=(.047+.07*rad)*ripple+.126*(rad-.41)+.037*Math.sin(t*.94+phase*2.5);
     const f=focal/(1-depth*z),push=1+bend*wander*(small?.48:.88)+(small?.022:.013)*swell+burst*(.09+.23*rad);
     const x=cx+f*nx*push,y=cy+f*ny*push;
     const w=f*seat.w*(1+wind*(.12*spin+.043*swim));
     const h=w*(small?.5625:clamp(seat.h/seat.w,.50,.638));
     if(x<-w||y<-h||x>width+w||y>height+h)continue;
     // Rotate toward the viewer at the limb instead of collapsing edge-on.
     const curve=(small?.53:.91)-bend*(small?.28:.48);
     const dz=depth/(1-depth*z);
     let a=lerp(1,lc-dz*nx*cyaw*ls,curve),b=curve*(sy*ls-dz*ny*cyaw*ls);
     let u=curve*(-ls*s+dz*nx*(sy*c-cyaw*lc*s)),v=lerp(1,cyaw*c+sy*lc*s+dz*ny*(sy*c-cyaw*lc*s),curve);
     if(small){
       a=.55+.45*z;b*=.86;u*=.72;v=.68+.32*z;
     }else{
       const angle=Math.atan2(b-u,a+v),pull=.09+.33*rim;
       a=lerp(a,1,pull*.42);v=lerp(v,1,pull*.42);b*=1-pull*.42;u*=1-pull*.42;
       if(a*v-b*u<.13){a=.58;v=.61;b=0;u=0}
       b-=angle*.20;u+=angle*.20;
     }
     const rot=wind*(spin*.118+.045*swell+bend*.196*swim)+twist*.38+burst*spin*.45;
     const cr=Math.cos(rot),sr=Math.sin(rot);
     const alpha=small?clamp((pi-Math.abs(signed))/.29,0,1)*(.59+.41*clamp(z*1.65,0,1)):clamp((edge+.19)/.27,0,1)*(.66+.34*clamp(edge*1.6,0,1));
     list.push({id,x,y,a:w*(cr*a-sr*b),b:w*(sr*a+cr*b),u:h*(cr*u-sr*v),v:h*(sr*u+cr*v),opacity:alpha,z,round:.105+rim*.082});
   }
   if(small)separate(list);
   return list.sort((a,b)=>a.z-b.z);
 }
 // A few short relaxation passes leave a sliver of paper between neighbouring
 // films on the small globe. Apply the same displacement to the pick targets.
 function separate(list){
   for(let pass=0;pass<5;pass++)for(let i=0;i<list.length;i++){
     const p=list[i];
     for(let j=0;j<i;j++){
       const q=list[j],dx=p.x-q.x,dy=p.y-q.y;
       const u=(Math.abs(p.a)+Math.abs(q.a))*.512-Math.abs(dx);
       const v=(Math.abs(p.v)+Math.abs(q.v))*.535-Math.abs(dy);
       if(u<=0||v<=0)continue;
       const mobility=Math.min(p.opacity,q.opacity)*.43;
       const axis=clamp(.5+(v-u)/Math.max(4,.16*p.a),0,1);
       const sx=axis*Math.sign(dx)*u*mobility,sy=(1-axis)*Math.sign(dy)*v*mobility;
       p.x+=sx;q.x-=sx;p.y+=sy;q.y-=sy;
     }
   }
 }

 // Start with staggered rows, keep the seats nearest the centre of an
 // ellipse, then separate neighbours using their actual diameters.
 function pack(gutter){
   const circles=mode==='bubbles',n=order.length,ratio=circles?1:.5625;
   const avail=width-2*gutter,wide=avail/height*ratio;
   const step=circles?.87:1,seats=[];
   const limX=Math.ceil(Math.sqrt(n*wide))+4,limY=Math.ceil(Math.sqrt(n/wide))+4;
   for(let j=-limY;j<=limY;j++)for(let i=-limX;i<=limX;i++){
     const x=i+(j%2)*.5,y=j*step;
     seats.push({x,y,d:(x/wide)**2+y*y});
   }
   seats.sort((a,b)=>a.d-b.d);
   const points=seats.slice(0,n).map(({x,y},i)=>{
     const k=i?Math.pow(salt(i,7),1.5):1;
     return {x:x+(salt(i,5)-.5)*.15,y:y+(salt(i,6)-.5)*.16,w:circles?.68+.74*k:.82+.4*k};
   });
   for(let g=0;g<24;g++){
     for(let a=0;a<n;a++){
       const p=points[a];
       for(let b=0;b<a;b++){
         const q=points[b],dx=p.x-q.x,dy=p.y-q.y,d=(p.w+q.w)*(circles?.552:.565);
         if(Math.abs(dx)>=d||Math.abs(dy)>=d)continue;
         let px=0,py=0;
         if(circles){
           const length=Math.hypot(dx,dy);
           if(length>=d||!length)continue;
           px=dx*(d-length)/length*.48;py=dy*(d-length)/length*.48;
         }else if(Math.abs(dx)>Math.abs(dy))px=Math.sign(dx)*(d-Math.abs(dx))*.49;
         else py=Math.sign(dy)*(d-Math.abs(dy))*.49;
         p.x+=px;p.y+=py;q.x-=px;q.y-=py;
       }
     }
   }
   const xs=Math.max(...points.map(p=>Math.abs(p.x)+p.w*.52));
   const ys=Math.max(...points.map(p=>Math.abs(p.y)+p.w*.52))*ratio;
   const scale=Math.min(avail/(2*xs),height/(2*ys))*(who?.88:.96);
   layout=points.map(p=>({x:p.x*scale,y:p.y*scale*ratio,w:p.w*scale,h:p.w*scale*ratio}));
 }
 function cloud(){
   const circles=mode==='bubbles',list=[];
   for(let i=0;i<order.length;i++){
     const id=order[i],p=layout[i],{phase,rad,spin}=metadata.get(id);
     const f=age*(.78+.15*rad)+phase,wave=Math.sin(f),pulse=Math.cos(f*1.17);
     const swell=1+.004*wave+burst*(.26+.12*rad),k=zoom*(1+.015*pulse);
     const wx=p.w*(circles?.031:.026),wy=p.h*.031;
     const x=cx+zoom*(p.x*swell+wx*wave+panX+glanceX*(4+rad*7)+Math.sin(age*.66+p.y*.008)*4);
     const y=cy+zoom*(p.y*swell+wy*pulse+panY+glanceY*(4+rad*7)+Math.cos(age*.72+p.x*.009)*4);
     const w=p.w*k,h=p.h*k;
     if(x<-w||y<-h||x>width+w||y>height+h)continue;
     const angle=circles?0:.112*spin+.029*wave+.1*burst*spin;
     const c=Math.cos(angle),s=Math.sin(angle);
     list.push({id,x,y,a:w*c,b:w*s,u:-h*s,v:h*c,z:w,opacity:1,round:circles?.5:.105});
   }
   return list;
 }
 function drawPiece(p){
   const {a,b,u,v,x,y,id}=p;
   const w=Math.hypot(a,b),h=Math.hypot(u,v);
   if(w<1||h<1||p.opacity<.01)return;
   ctx.setTransform(a/w*dpr,b/w*dpr,u/h*dpr,v/h*dpr,x*dpr,y*dpr);
   ctx.globalAlpha=p.opacity;
   ctx.save();ctx.beginPath();
   ctx.roundRect(-w/2,-h/2,w,h,Math.min(w,h)*p.round);
   ctx.clip();
   const cover=p.round>.20?Math.max(w,h*16/9):w;
   const high=p.round>.20?cover*9/16:h;
   crop(ctx,id,-cover/2,-high/2,cover,high);
   ctx.restore();
 }
 function transition(duration=780){
   if(reduce||!moving||!visible||!surface.length){old=null;return}
   old={byId:new Map(surface.map(p=>[p.id,{...p}])),duration};
   start=performance.now();
 }
 function morph(list,now){
   if(!old)return;
   const t=clamp((now-start)/old.duration,0,1);
   if(t===1){old=null;return}
   const arriving=new Set(list.map(p=>p.id)),leaving=[];
   for(const p of list){
     const {rad,spin}=metadata.get(p.id),f=clamp((t-.093*rad)/.907,0,1);
     const q=old.byId.get(p.id),mix=1-(1-f)**3*(1-1.85*f);
     if(q){
       const turn=Math.sin(f*pi)*(.105+.155*rad);
       const dx=p.x-q.x,dy=p.y-q.y;
       p.x=q.x+mix*dx-turn*dy;p.y=q.y+mix*dy+turn*dx;
       for(const field of ['a','b','u','v'])p[field]=lerp(q[field],p[field],mix)*(1-turn*.68);
       p.opacity=lerp(q.opacity,p.opacity,Math.min(1,mix));p.round=lerp(q.round,p.round,Math.min(1,mix));
     }else{
       const travel=1-mix;
       const x=p.x-cx,y=p.y-cy;
       p.x-=travel*(.44*x+spin*y*.61);p.y-=travel*(.44*y-spin*x*.61);
       for(const field of ['a','b','u','v'])p[field]*=1-.58*travel;
       p.opacity*=Math.min(1,f*3);
     }
   }
   if(t<.72)for(const p of old.byId.values()){
     if(arriving.has(p.id))continue;
     const k=(1-t/.72)**2,a=1-k;
     const x=p.x-cx,y=p.y-cy;
     leaving.push({...p,x:p.x-a*(.17*x+.19*y),y:p.y+a*(.19*x-.17*y),
       a:p.a*(1-a*.64),b:p.b*(1-a*.64),u:p.u*(1-a*.64),v:p.v*(1-a*.64),opacity:p.opacity*k});
   }
   for(const p of leaving)drawPiece(p);
 }
 function boundPan(dt){
   const ex=Math.max(0,(1-1/zoom)*width*.5),ey=Math.max(0,(1-1/zoom)*height*.5);
   // Give the floating views a little travel even when the full set fits.
   // On release the whole group settles back inside the viewport.
   const settle=(value,limit,extent)=>{
     const edge=clamp(value,-limit,limit),offset=clamp(value-edge,-extent*.17,extent*.17);
     if(Math.abs(offset)<.25||reduce||!moving)return edge;
     return edge+offset*(grab?1:Math.exp(-dt*10));
   };
   panX=settle(panX,ex,width);panY=settle(panY,ey,height);
 }
 function ripple(list){
   if(wake<.01||reduce||!moving)return;
   const distance=Math.max(90,Math.min(width,height)*.28);
   for(const p of list){
     const dx=p.x-pulseX,dy=p.y-pulseY;
     const r=Math.hypot(dx,dy)/distance;
     if(r>=1)continue;
     const strength=(1-r)**2*wake;
     p.x+=dx*.29*strength;p.y+=dy*.29*strength;
     for(const k of ['a','b','u','v'])p[k]*=1+.08*strength;
   }
 }
 function draw(now){
   frame=0;
   if(!shouldDraw()||!width||!height)return;
   const dt=last?clamp((now-last)/1000,0,.055):.016;
   if(!dirty&&now-last<(old||grab||Math.abs(velX)>.1?15:29)){frame=requestAnimationFrame(draw);return}
   last=now;dirty=false;
   const free=moving&&!grab&&!pinch&&!hover&&!accent;
   const blend=reduce?1:1-Math.exp(-dt*7.5);
   if(!grab&&!hover&&!pinch){
     if(mode==='globe'){
       yaw=mod(yaw+(free?(who?.205:.106)*dt:0)+velX*dt,tau);
       tilt=clamp(tilt+velY*dt,-1.4,1.4);
     }else{panX+=velX*dt;panY+=velY*dt}
     if(free)age+=dt;
     velX*=Math.exp(-dt*4);velY*=Math.exp(-dt*4);
   }
   const target=!moving||mode!=='globe'?0:clamp((grab?grab.speed:velX)*-.038,-.18,.18);
   spin+=dt*((target-twist)*112-16*spin);twist+=spin*dt;
   glanceX=lerp(glanceX,moving?glideX:0,blend);glanceY=lerp(glanceY,moving?glideY:0,blend);
   zoom+=((reduce?1:1-Math.exp(-dt*14))||0)*(aim-zoom);
   if(Math.abs(aim-zoom)<.002)zoom=aim;
   burst*=Math.exp(-dt*5.6);wake*=Math.exp(-dt*5.4);boundPan(dt);
   sample();
   ctx.setTransform(dpr,0,0,dpr,0,0);ctx.globalAlpha=1;
   ctx.fillStyle=paper;ctx.fillRect(0,0,width,height);
   const next=mode==='globe'?globe():cloud();
   ripple(next);morph(next,now);surface=next;
   if(ready||stillReady)for(const p of surface){
     const m=metadata.get(p.id),glow=accent&&!who&&gallery[p.id].studio!==accent?.21:1;
     m.light=lerp(m.light??1,glow,reduce||!moving?1:Math.min(1,blend*2.3));
     const opacity=p.opacity;p.opacity*=m.light;drawPiece(p);p.opacity=opacity;
   }
   ctx.globalAlpha=1;
   if(focusByKey&&hover){
     const p=surface.find(item=>item.id===hover);
     if(p)outline(p);
   }
   if(old||aim!==zoom||moving||Math.abs(velX)+Math.abs(velY)>.01)frame=requestAnimationFrame(draw);
 }
 function outline(p){
   ctx.setTransform(dpr,0,0,dpr,0,0);
   ctx.strokeStyle='#b93618';ctx.lineWidth=2;ctx.beginPath();
   for(const [x,y] of [[-1,-1],[1,-1],[1,1],[-1,1]])
     ctx.lineTo(p.x+(x*p.a+y*p.u)/2,p.y+(x*p.b+y*p.v)/2);
   ctx.closePath();ctx.stroke();
 }
 function at(x,y,pad=0){
   let nearest=null,best=pad;
   for(let n=surface.length-1;n>=0;n--){
     const p=surface[n],dx=x-p.x,dy=y-p.y;
     const det=p.a*p.v-p.u*p.b;
     if(Math.abs(det)<4||p.opacity<.12)continue;
     const u=(dx*p.v-dy*p.u)/det,v=(dy*p.a-dx*p.b)/det;
     if(p.round>.3?u*u+v*v<=.25:Math.abs(u)<=.5&&Math.abs(v)<=.5)return p;
     if(pad){
       const distance=p.round>.3?(Math.hypot(u,v)-.5)*Math.hypot(p.a,p.b):
         Math.hypot(Math.max(0,Math.abs(u)-.5)*Math.hypot(p.a,p.b),Math.max(0,Math.abs(v)-.5)*Math.hypot(p.u,p.v));
       if(distance<best){best=distance;nearest=p}
     }
   }
   return nearest;
 }
 function local(e){
   const r=canvas.getBoundingClientRect();
   return [e.clientX-r.left,e.clientY-r.top];
 }

 const lensMovie=$('video',lens);
 let cursor=null;
 function hideLens(){
   clearTimeout(arm);hover='';focusByKey=false;lens.hidden=true;
   canvas.style.cursor='';canvas.removeAttribute('aria-description');
   if(lensMovie.hasAttribute('src')){
     lensMovie.pause();lensMovie.removeAttribute('src');lensMovie.load();
   }
   for(const el of $$('.lit',stage))el.classList.remove('lit');
 }
 function preview(p,keyboard=false,strip=false){
   if(!p||p.opacity<.05){hideLens();return}
   if(hover===p.id)return;
   hideLens();
   hover=p.id;focusByKey=keyboard;
   const f=gallery[p.id],title=f.title+' · '+frameName(f.studio);
   canvas.style.cursor='pointer';canvas.setAttribute('aria-description',title);
   if(!who)$('[data-lang="'+f.studio+'"]',keys)?.classList.add('lit');
   thumbs.find(b=>b.id===hover)?.el.classList.add('lit');
   queue();
   arm=setTimeout(()=>{
     if(!shouldDraw()||hover!==p.id)return;
     const size=Math.min(Math.max(242,width*(who?.37:.285)),who?448:385,width-18,height*1.49);
     const high=size*9/16;
     const x=clamp((strip?cx:p.x)-size*.5,9,width-size-9);
     const y=clamp((strip?cy:p.y)-high*.5,7,height-high-7);
     Object.assign(lens.style,{width:size+'px',left:x+'px',top:y+'px',
       transformOrigin:(p.x-x)+'px '+(p.y-y)+'px'});
     $('b',lens).textContent=f.title;$('small',lens).textContent=frameName(f.studio);
     lensMovie.poster=thumb(p.id);
     lens.hidden=false;
     if(moving){
       lensMovie.src=file(p.id);lensMovie.muted=true;
       lensMovie.play().catch(()=>{});
     }
   },keyboard||reduce?0:135);
 }
 function stripPreview(e){
   const el=e.target.closest('.filmCard');
   if(!el||el.contains(e.relatedTarget)||e.pointerType==='touch')return;
   preview({id:el.dataset.detail,x:cx,y:cy,opacity:1},e.type==='focusin',true);
 }
 tiles.onpointerover=tiles.onfocusin=stripPreview;
 tiles.onpointerleave=tiles.onfocusout=()=>{hideLens();queue()};
 const pointers=new Map();
 let pinch=null;
 const distance=()=>{
   const [a,b]=pointers.values();return Math.max(1,Math.hypot(a[0]-b[0],a[1]-b[1]));
 };
 canvas.onpointerdown=e=>{
   if(e.button!==0)return;
   hideLens();canvas.setPointerCapture(e.pointerId);velX=velY=0;
   const [x,y]=local(e);
   pointers.set(e.pointerId,[x,y]);
   if(pointers.size>1){
     pinch={width:distance(),zoom:aim};grab=null;return;
   }
   grab={x,y,lastX:x,lastY:y,t:e.timeStamp,active:false,id:e.pointerId,speed:0,swaps:0,dir:0,run:0,turn:e.timeStamp};
   canvas.classList.add('turn');
 };
 canvas.onpointermove=e=>{
   const [x,y]=local(e);
   if(!reduce&&moving){
     pulseX=x;pulseY=y;wake=Math.min(1,wake+.12*Math.hypot(e.movementX||0,e.movementY||0));
   }
   if(pointers.has(e.pointerId))pointers.set(e.pointerId,[x,y]);
   if(pinch&&pointers.size>1){
     magnify((pinch.zoom*distance()/pinch.width)/aim);return;
   }
   if(grab&&grab.id===e.pointerId){
     if(!grab.active&&Math.hypot(x-grab.x,y-grab.y)<5)return;
     grab.active=true;
     const dx=x-grab.lastX,dy=y-grab.lastY,seconds=Math.max(.014,(e.timeStamp-grab.t)*.001);
     if(mode==='globe'){
       const speed=.93/(radius*zoom);
       yaw+=dx*speed;tilt=clamp(tilt-dy*speed,-1.4,1.4);
       velX=grab.speed=clamp(dx*speed/seconds,-5.3,5.3);
       velY=clamp(-dy*speed/seconds,-3.4,3.4);
     }else{
       const damp=zoom>1?1/zoom:.38;
       panX+=dx*damp;panY+=dy*damp;
       glideX=clamp((x-grab.x)/65,-1.9,1.9);glideY=clamp((y-grab.y)/65,-1.9,1.9);
       const limit=zoom>1?1250:380;
       velX=clamp(dx*damp/seconds,-limit,limit);velY=clamp(dy*damp/seconds,-limit,limit);
     }
     // A deliberate three-way shake shuffles. A turn, fling or pinch does not.
     const d=Math.abs(dx)>=Math.abs(dy)?dx:dy;
     if(Math.abs(d)>1.6&&moving&&!reduce){
       if(grab.dir&&grab.dir!==Math.sign(d)){
         const fast=e.timeStamp-grab.turn<295&&grab.run>Math.min(46,width*.105);
         grab.swaps=fast?grab.swaps+1:0;grab.run=0;grab.turn=e.timeStamp;
       }
       grab.run+=Math.abs(d);grab.dir=Math.sign(d);
       if(grab.swaps>=3&&e.timeStamp-lastShake>1050){
         grab.swaps=0;lastShake=e.timeStamp;shaking=true;shuffle();
       }
     }
     grab.lastX=x;grab.lastY=y;grab.t=e.timeStamp;queue();return;
   }
   if(e.pointerType==='mouse'&&!grab){
     if(cursor&&cursor.x===e.clientX&&cursor.y===e.clientY)return;
     cursor={x:e.clientX,y:e.clientY};
     glideX=(x-cx)/cx;glideY=(y-cy)/cy;
     if(!old||performance.now()-start>old.duration*.66)preview(at(x,y));
   }
 };
 function letGo(e){
   pointers.delete(e.pointerId);
   if(pointers.size<2)pinch=null;
   if(!pointers.size)canvas.classList.remove('turn');
   if(!grab||grab.id!==e.pointerId)return;
   const was=grab;grab=null;
   if(reduce||!moving||e.timeStamp-was.t>80||shaking)velX=velY=0;
   shaking=false;
   if(!was.active&&e.type==='pointerup'){
     const p=at(...local(e),e.pointerType==='touch'?13:0);
     if(p)api.open(p.id);
   }
   queue();
 }
 canvas.onpointerup=canvas.onpointercancel=canvas.onlostpointercapture=letGo;
 canvas.onpointerleave=()=>{cursor=null;glideX=glideY=0;if(!grab){hideLens();queue()}};
 canvas.onblur=()=>{if(focusByKey){hideLens();queue()}};
 function magnify(factor){
   hideLens();aim=clamp(aim*factor,.72,mode==='globe'?(who?2.45:3.45):4.8);
   queue();
 }
 function fit(){
   hideLens();transition(480);
   aim=zoom=1;panX=panY=velX=velY=yaw=tilt=0;queue();
 }
 canvas.addEventListener('wheel',e=>{
   if(!stage.classList.contains('immersive')&&!e.ctrlKey&&!e.metaKey)return;
   e.preventDefault();magnify(Math.exp(clamp(-e.deltaY*.004,-.42,.42)));
 },{passive:false});
 function navigate(e){
   if(!shouldDraw())return;
   if(['+','=','-','0'].includes(e.key)){
     e.preventDefault();if(e.key==='0')fit();else magnify(e.key==='-'?.79:1.26);return;
   }
   if(e.key==='Enter'&&hover){e.preventDefault();api.open(hover);return}
   if(!e.key.startsWith('Arrow')||!surface.length)return;
   e.preventDefault();
   const direction={ArrowRight:[1,0],ArrowLeft:[-1,0],ArrowUp:[0,-1],ArrowDown:[0,1]};
   const [a,b]=direction[e.key];
   const from=focusByKey&&surface.find(p=>p.id===hover);
   let best=Infinity,candidate;
   for(const p of surface){
     if(p.x<4||p.y<4||p.x>width-4||p.y>height-4||p.opacity<.12)continue;
     const dx=p.x-(from?from.x:cx),dy=p.y-(from?from.y:cy);
     if(from&&dx*a+dy*b<4)continue;
     const score=Math.hypot(dx,dy)+(from?2*Math.abs(dy*a-dx*b):0);
     if(score<best){candidate=p;best=score}
   }
   if(candidate)preview(candidate,true);
 }
 function shuffle(){
   hideLens();transition(715);
   for(let i=order.length-1;i>0;i--){
     const j=Math.floor(Math.random()*(i+1));[order[i],order[j]]=[order[j],order[i]];
   }
   if(who)showCards();
   if(!reduce&&moving){
     burst=1;
     $('[data-tool=shuffle]',stage).animate([{transform:'scale(1)'},{transform:'scale(1.09)'},{transform:'scale(1)'}],{duration:380});
   }
   queue();
 }
 function set(form,lang='',play=moving){
   if(mode!==form||who!==lang){
     hideLens();transition();accent='';velX=velY=0;wake=0;
     const changed=who!==lang;
     mode=form;who=lang;zoom=aim=1;panX=panY=tilt=yaw=0;
     if(changed||!order.length)order=who?data.languages[who].slice():overview;
     host.dataset.form=who?'language':mode;
     host.dataset.shape=mode;
     if(changed||!mode)showCards();
     if(mode){seats();measure()}
     surface=[];
   }
   moving=play;arrangeFeed();
 }
 return {set,shuffle,navigate,magnify,fit,
   sequence:id=>who&&order.includes(id)?order:data.languages[gallery[id].studio],
   pause(){held=true;hideLens();arrangeFeed()},
   resume(){held=false;arrangeFeed()},
   play(on){moving=on;hideLens();velX=velY=0;old=null;arrangeFeed()},
   destroy(){held=true;hideLens();arrangeFeed();resize.disconnect();intersection.disconnect()},
   active:()=>visible&&mode,
   highlight(k){accent=!who&&k&&surface.some(p=>gallery[p.id].studio===k&&p.opacity>.5)?k:'';queue()}
 };
}
