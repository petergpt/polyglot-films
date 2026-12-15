'use strict';
function compareView(shot,ident,modus){
 const inner=$('#duetPane');
 const order=[6,1,2,3,4,5], examples={6:'rust',1:'three',2:'blender',3:'objc',4:'torch',5:'glsl'};
 let n=order.find(i=>scenes[i].slug===shot)||6;
 const initial=String(ident||'').split('+');
 let pair=initial.length===2&&initial[0]!==initial[1]&&initial.every(k=>keys.includes(k))?initial:['cpp','rust'];
 let all=modus==='all',hidden=false,speed=1,play=!reduce,hold=false,locked=false,dead=false;
 let source=[],generation=0,cursor=0,request=0,loaded=false,localPick=-1;
 const url=()=>'compare/'+scenes[n].slug+'/'+(hidden?'blind':pair.join('+')+(all?'/all':reading?'/code':''));
 const route=()=>setHash(url());
 let visible=false;
 inner.innerHTML='<div class="duetTitle"><h2 class="subTitle">Side by side</h2><a class="text" id="plotScene" href="#results">See scene scores '+icon('next',14)+'</a></div>'+
 '<div class="sceneRow"><div class="ribbon" aria-label="Choose a scene">'+
 order.map(i=>'<button data-scene="'+i+'"><img src="'+thumb(key(examples[i],i))+'" alt=""><span>'+esc(scenes[i].title)+'</span><span class="shortScene">'+esc(({1:'Courser',2:'Monsoon',3:'Butterfly',4:'Wave',5:'Dancer',6:'Pelican'})[i])+'</span></button>').join('')+'</div></div>'+
 '<div id="screen"><div id="stage"></div><div class="transport">'+action('Play','play','toggle')+
 '<div class="clock" aria-live="off"><span id="current">0.00</span><span class="muted"> / 6s</span></div>'+
 '<input id="seek" aria-label="Film frame" type="range" min="0" max="143" step="1" value="0">'+
 '<button id="speed" data-action="rate" aria-label="Change playback speed">1×</button>'+action('Full screen','full','full')+
 '</div><div class="compareTools"><div class="comparisonModes"><div id="modes"></div><button class="text" id="readPair" type="button" aria-controls="pairSource" aria-expanded="false">'+icon('code',18)+'Code</button></div><div class="toolsEnd">'+action('Shuffle','shuffle','random','text')+action('Hide names','hidden','blind','text')+'<button class="text" id="promptButton">'+icon('prompt',20)+'<span>Prompt</span></button></div></div></div>'+
 '<section id="pairSource" aria-label="Source comparison" hidden><div class="whichCode"><button></button><button></button></div><section></section><section></section></section>';
 const screen=$('#screen'),stage=$('#stage'),slider=$('#seek'),toggle=$('[data-action="toggle"]');
 let reading=modus==='code'?true:null;
 const readButton=$('#readPair'),pane=$('#pairSource');
 const columns=$$('section',pane),readers=columns.map(sourceReader);
 const tabs=$$('.whichCode button',pane);
 function pickSide(side){
   tabs.forEach((b,i)=>{
    b.setAttribute('aria-pressed',String(i===side));
    columns[i].classList.toggle('thisSide',i===side);
   });
 }
 tabs.forEach((b,i)=>b.onclick=()=>pickSide(i));
 pickSide(0);
 function showCode(){
   readButton.hidden=hidden||all;
   const open=!!reading&&!readButton.hidden;
   pane.hidden=!open;readButton.setAttribute('aria-expanded',String(open));
   readers.forEach((r,i)=>{
    tabs[i].textContent=open?frameName(pair[i]):'';
    if(!open)columns[i].removeAttribute('aria-label');
    r.select(open?key(pair[i],n):'');
   });
 }
 readButton.onclick=()=>{reading=!reading;showCode();route();if(reading)revealSource(pane)};
 pane.onkeydown=e=>{
   if(e.key==='Escape'&&!e.target.closest('select')){
    e.preventDefault();reading=false;showCode();route();readButton.focus({preventScroll:true});
   }
 };
 function focusSheet(){
   $$('[data-scene]').forEach(b=>b.setAttribute('aria-pressed',String(+b.dataset.scene===n)));
   $('#promptButton').dataset.prompt=n;
   $('#plotScene').href='#results/'+n+'/'+pair[0]+'/'+(page?.chart?.selection()?.metric||'estimated_usd')+'/mean';
   $('#plotScene').hidden=hidden;
   const el=$('[data-scene="'+n+'"]'),r=el.parentElement;
   if(r.scrollWidth>r.clientWidth)r.scrollLeft=Math.max(0,el.offsetLeft-r.offsetLeft-(r.clientWidth-el.clientWidth)*.5);
 }
 const clip=(k,n,v)=>'<video loop muted playsinline preload="auto" disablepictureinpicture src="'+file(key(k,n))+'" poster="'+thumb(key(k,n))+'" aria-label="'+esc(v)+'"></video>';
 function captions(){
  $$('.choice',stage).forEach((node,i)=>{
   let k=pair[i],id=key(k,n),f=films[id];
   if(hidden){
    node.innerHTML='<button class="vote" data-vote="'+i+'" aria-pressed="'+(localPick===i)+'">'+(localPick===i?'Your pick':'Choose film '+(i?'B':'A'))+'</button>';
   }else{
    node.innerHTML='<div><div class="namebar">'+studioMark(k)+select('Version '+(i+1),keys.map(a=>[a,frameName(a)]),k,'filmPick')+
    (localPick===i?'<span class="pickFlag">Your pick</span>':'')+'</div><div class="credit">'+filmCredit(f)+'</div></div>'+
    '<button data-detail="'+id+'" class="inlineStats" title="Open cost and all four votes"><span><b>'+dec(f.quality)+'</b> <small>/100</small></span><span>'+usd(f.estimated_usd)+'</span>'+icon('info',18)+'</button>';
   }
  });
  $$('.wallTile',stage).forEach((e,j)=>{
   const k=e.dataset.studio;
   e.textContent=hidden?'':frameName(k);
   e.setAttribute('aria-label',hidden?'Film '+(j+1):frameName(k)+' details');
  });
  $$('video',stage).forEach((v,i)=>{v.setAttribute('aria-label',all?scenes[n].title:hidden?'Film '+(i?'B':'A'):frameName(pair[i]))});
  $('#plotScene').hidden=hidden;
  const blind=$('[data-action="blind"]');
  blind.innerHTML=icon(hidden?'visible':'hidden',20)+'<span>'+(hidden?'Reveal names':'Hide names')+'</span>';
  blind.setAttribute('aria-pressed',String(hidden));
  blind.title=hidden?'Reveal names':'Hide names';
  blind.setAttribute('aria-label',blind.title);
  blind.hidden=all;$('[data-action="random"]').hidden=all;
  showCode();
  $('#modes').innerHTML='<button data-mode="pair" aria-pressed="'+!all+'">'+icon('code',16).replace(/<path.*\/>/,'<path d="M2 5h8v14H2zM14 5h8v14h-8z"/>')+'Pair</button><button data-mode="all" aria-pressed="'+all+'">'+icon('wall',16)+'All 25</button>';
 }
 function showTime(value){
   cursor=Math.min(143,Math.max(0,Math.floor((value+.0001)*24)));
   $('#current').textContent=(cursor/24).toFixed(2);
   if(!locked)slider.value=cursor;
   slider.style.setProperty('--progress',(cursor*100/143)+'%');
   slider.setAttribute('aria-valuetext','Frame '+(cursor+1)+' of 144');
 }
 function refresh(){
  const yes=play&&!hold&&!locked;
  const id=yes?'pause':'play';
  if(toggle.dataset.state!==id){
   toggle.dataset.state=id;toggle.innerHTML=icon(id,21);toggle.title=yes?'Pause':'Play';toggle.setAttribute('aria-label',toggle.title);
  }
 }
 function loop(){
   if(!visible||dead||!loaded||hold||locked||!play)return;
   let master=source[0];
   if(!master.paused&&!master.seeking){
    showTime(master.currentTime);
    for(const v of source.slice(1)){
     const drift=(v.currentTime-master.currentTime+9)%6-3;
     if(!v.seeking&&v.readyState>=2){
      if(Math.abs(drift)>.062){v.currentTime=master.currentTime;v.playbackRate=speed}
      else v.playbackRate=speed*(Math.abs(drift)>.014?1-Math.max(-.06,Math.min(.06,drift*1.3)):1);
     }
    }
   }
   request=requestAnimationFrame(loop);
 }
 function activity(){
  cancelAnimationFrame(request);refresh();
  if(!visible||!loaded||dead||hold||locked||!play||document.hidden){source.forEach(v=>v.pause());return}
  const tag=generation;
  for(const v of source){v.muted=true;v.playbackRate=speed}
  Promise.all(source.map(v=>v.play())).catch(e=>{
    if(!dead&&tag===generation&&e.name!=='AbortError'){play=false;activity()}
  });
  request=requestAnimationFrame(loop);
 }
 function seek(j){
  const time=Math.max(0,Math.min(143,j))/24;
  source.forEach(v=>{if(v.readyState>0)v.currentTime=time});
  showTime(time);
 }
 function load(first=0){
   const tag=++generation;
   cancelAnimationFrame(request);loaded=false;
   source.forEach(v=>{v.pause();v.removeAttribute('src');v.load()});
   focusSheet();
   stage.className=all?'many':'duet';
   stage.innerHTML=all?'<div class="wall"><video playsinline muted loop preload="auto" src="'+media+'wall/'+n+'.mp4"></video><div class="wallHit">'+scenes[n].artists.map(k=>'<button class="wallTile" data-studio="'+k+'"></button>').join('')+'</div></div>':
    pair.map((k,i)=>'<figure><div class="picture">'+clip(k,n,hidden?'Film '+i:frameName(k))+'</div><figcaption class="choice"></figcaption></figure>').join('');
   captions();source=$$('video',stage);showTime(first/24);refresh();
   const ready=()=>{
     if(tag!==generation||dead||loaded||source.some(v=>v.readyState<2))return;
     loaded=true;
     if(cursor)seek(cursor);activity();
   };
   const failed=()=>{
    if(tag!==generation||dead||$('.missing',stage))return;
    play=false;activity();stage.insertAdjacentHTML('beforeend','<button class="missing" data-action="retry">Try loading these clips again</button>');
   };
   source.forEach(v=>{v.muted=true;v.addEventListener('loadeddata',ready);v.addEventListener('canplay',ready);v.addEventListener('error',failed)});
   ready();
 }
 function choose(i,k){
  if(k===pair[i])return;
  if(k===pair[1-i])pair.reverse();else pair[i]=k;
  if(reading===null)reading=true;
  pickSide(i);
  localPick=-1;route();load(cursor);
 }
 function pairRandom(){
  const next=keys.filter(k=>!pair.includes(k));
  const one=()=>next.splice(Math.floor(Math.random()*next.length),1)[0];
  pair=[one(),one()];localPick=-1;
  if(!hidden)route();else setHash('compare/'+scenes[n].slug+'/blind');
  load(0);
 }
 function pauseToFrame(step){play=false;activity();seek((cursor+step+144)%144)}
 function playPause(){play=!play;activity()}
 function handle(e){
  const t=e.target.closest('button,video');
  if(!t)return;
  if(t.tagName==='VIDEO'){playPause();return}
  const b=t.dataset;
  if(b.mode){if(all===(b.mode==='all'))return;all=b.mode==='all';hidden=false;localPick=-1;route();load(cursor);return}
  if(b.scene){if(n===+b.scene)return;n=+b.scene;localPick=-1;if(hidden)pairRandom();else{route();load(0)}return}
  if(b.studio){detail(key(b.studio,n));return}
  if(b.vote!=null){localPick=+b.vote;hidden=false;route();captions();return}
  if(b.action==='toggle')playPause();
  if(b.action==='retry'){play=true;load(cursor)}
  if(b.action==='rate'){speed=speed===1?.5:speed===.5?.25:1;t.textContent=speed+'×';source.forEach(v=>v.playbackRate=speed)}
  if(b.action==='full'){
   if(document.fullscreenElement)document.exitFullscreen();
   else if(screen.requestFullscreen)screen.requestFullscreen().catch(()=>screen.classList.toggle('wide'));
   else screen.classList.toggle('wide');
  }
  if(b.action==='random')pairRandom();
  if(b.action==='blind'){
    hidden=!hidden;if(hidden)pairRandom();else{route();captions()}
  }
 }
 function change(e){let k=e.target.closest('.filmPick select');if(k)choose(+k.dataset.select.at(-1)-1,k.value)}
 screen.addEventListener('change',change);
 const view=$('.ribbon',inner);
 view.addEventListener('click',handle);
 screen.addEventListener('click',handle);
 slider.addEventListener('pointerdown',()=>{locked=true;activity()});
 const release=()=>{if(locked){locked=false;activity()}};
 window.addEventListener('pointerup',release);window.addEventListener('pointercancel',release);
 slider.addEventListener('input',()=>{if(!locked){play=false;activity()}seek(+slider.value)});
 const toggleBody=()=>document.body.classList.toggle('widePage',!!document.fullscreenElement||screen.classList.contains('wide'));
 document.addEventListener('fullscreenchange',toggleBody);
 const observer=new IntersectionObserver(([entry])=>{visible=entry.isIntersecting;activity()});
 observer.observe(stage);
 function withFilm(k,scene){
  pickSide(0);
  n=scene;
  pair=[k,pair.find(a=>a!==k)||(k==='cpp'?'rust':'cpp')];
  hidden=false;all=false;localPick=-1;route();load();
 }
 function restore(slug,selection,mode){
  pickSide(0);
  n=order.find(i=>scenes[i].slug===slug)||6;
  const options=String(selection||'').split('+');
  all=mode==='all';reading=mode==='code'?true:null;hidden=selection==='blind';localPick=-1;
  if(hidden){pairRandom();return}
  if(options.length===2&&options.every(k=>keys.includes(k))&&options[0]!==options[1])pair=options;
  load();
 }
 if(ident==='blind'){hidden=true;pairRandom()}else load();
 return {
   restore,withFilm,url,inView(){const r=stage.getBoundingClientRect();return visible&&r.top<innerHeight*.73&&r.bottom>innerHeight*.21},
   suspend(){hold=true;activity()},resume(){hold=false;activity()},
   key(e){
    if(e.key===' '){e.preventDefault();playPause()}
    if(e.key==='ArrowLeft'||e.key===',')pauseToFrame(-1);
    if(e.key==='ArrowRight'||e.key==='.')pauseToFrame(1);
    if(e.key==='Escape')screen.classList.remove('wide');
   },
   destroy(){dead=true;observer.disconnect();generation++;activity();document.body.classList.remove('widePage');window.removeEventListener('pointerup',release);window.removeEventListener('pointercancel',release);document.removeEventListener('fullscreenchange',toggleBody)}
 };
}
