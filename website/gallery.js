'use strict';
function galleryView(filter, language, entry){
 const inner=$('#originals'),all=Object.values(gallery).sort((a,b)=>a.number-b.number);
 const artists=keys.filter(k=>data.languages[k]),forms=['globe','bubbles','drift'];
 const measures={estimated_usd:['AI cost',usd],lines:['Lines',num],tokens:['Tokens',millions],render_seconds:['Render',duration],artist_seconds:['AI work',duration]};
 const icons={
  globe:'<circle cx="12" cy="12" r="9"/><ellipse cx="12" cy="12" rx="4.3" ry="9"/><path d="M3 12h18M5 6.6q7 3.2 14 0M5 17.4q7-3.2 14 0"/>',
  bubbles:'<circle cx="8" cy="8" r="4.6"/><circle cx="18" cy="6" r="2.3"/><circle cx="16.6" cy="16" r="4.7"/><circle cx="6" cy="18" r="2.9"/>',
  drift:'<path d="M3 5h7v5H3zM14 5h7v5h-7zM0 14h5v5H0M9 14h7v5H9zM24 14h-4v5h4"/>',
  grid:'<path d="M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z"/>',
  exit:'<path d="M3 9h6V3M21 9h-6V3M3 15h6v6M21 15h-6v6"/>',
  minus:'<path d="M5 12h14"/>'
 };
 const glyph=(k,n=19)=>icons[k]?'<svg class="ico" width="'+n+'" height="'+n+'" aria-hidden="true" viewBox="0 0 24 24">'+icons[k]+'</svg>':icon(k,n);
 const tool=(name,symbol,id,caption='')=>'<button type="button" data-tool="'+id+'" aria-label="'+name+'" title="'+name+'">'+glyph(symbol)+(caption?'<span>'+caption+'</span>':'')+'</button>';
 const studioButton=k=>'<button type="button" data-lang="'+k+'">'+esc(frameName(k))+'</button>';
 let mode='globe',prior='globe',who='',query='',metric='',down=true,active=null,playing=!reduce,stopped=false,timer=0;
 let wallVisible=false,visible=false,filtered=[];
 let player=null,launch=null,returnTop=0,expanded=false;
 const focusFilm=$('#originalPlayer');
 const viewId=()=>'gallery'+(mode==='globe'?'':'/'+(mode==='grid'?'index':mode))+(who?'/'+who:'');
 inner.innerHTML='<div class="galleryTitle"><h2 id="filmsTitle" class="subTitle"><span>300</span> original films</h2>'+
  '<div class="libraryBar">'+select('Language',[['','All languages'],...artists.map(k=>[k,frameName(k)])],'','who')+
  '<button type="button" id="findFilm" aria-label="Search original films" title="Search original films">'+icon('search',20)+'</button>'+
  '<button type="button" id="gridToggle" aria-label="Browse by language" title="Browse by language">'+glyph('grid')+'<span>Index</span></button>'+
  '<a href="#features">Longer films'+icon('down',15)+'</a></div></div>'+
  '<div id="filmAtlas" class="filmAtlas">'+
   '<div class="focusHead" hidden><button data-tool="back" title="All languages" aria-label="All languages">'+icon('prev',17)+'<span>All films</span></button>'+
    '<div><h3></h3>'+tool('Previous language','prev','previous')+tool('Next language','next','next')+'</div>'+
    '<button data-tool="code" title="Read film code" aria-label="Read film code" aria-controls="originalPlayer">'+icon('code',18)+'<span>Code</span></button>'+
    '<button data-tool="stats"  title="Language statistics" aria-label="Language statistics">'+icon('info',17)+'<span>Stats</span></button></div>'+
   '<div class="filmSpace">'+
    '<canvas class="filmField" tabindex="0" aria-label="Moving film collection. Drag to explore, use the arrow keys to select a film, and press Enter to watch."></canvas>'+
    '<video class="filmFeed" playsinline muted loop preload="none" tabindex="-1" aria-hidden="true"></video>'+
    '<div class="filmKeys"><div>'+artists.slice(0,10).map(studioButton).join('')+'</div><div>'+artists.slice(10).map(studioButton).join('')+'</div></div>'+
    '<div class="filmLens" hidden><video muted loop playsinline aria-hidden="true" preload="none"></video><div><b></b><small></small></div></div>'+
   '</div>'+
   '<div class="filmCards" role="group" aria-label="All films in this language" hidden></div>'+
   '<div class="filmTools">'+
    '<div class="atlasTools" id="transportTools">'+tool('Pause motion','pause','motion')+tool('Expand gallery','full','full')+'</div>'+
    '<div class="atlasTools" id="arrangeTools" role="group" aria-label="Arrange films">'+tool('Globe','globe','globe')+tool('Bubbles','bubbles','bubbles')+tool('Drift','drift','drift')+
    tool('Shuffle films','shuffle','shuffle','Shuffle')+'</div>'+
    '<div class="atlasTools" id="sizeTools">'+tool('Zoom out','minus','out')+tool('Reset view','exit','fit')+tool('Zoom in','plus','in')+'</div>'+
   '</div>'+
  '</div>'+
  '<div id="shelves" hidden><div class="filterBar"><label class="search">'+icon('search',19)+'<input type="search" placeholder="Search the originals" aria-label="Search the originals"></label>'+
   '<div class="sortGallery">'+select('Sort gallery',[['','Original order'],...Object.keys(measures).map(k=>[k,measures[k][0]])],'','costPick')+
   '<button class="direction" hidden></button></div><output id="matches" aria-live="polite"></output></div>'+
   '<div class="tally" hidden></div><div class="libraryIndex"></div><button class="everything" hidden>Clear filters</button></div>'+
  '<div id="wallView" hidden></div>'+
  '<div class="galleryFoot"><span id="filmTotal">20 languages · 15 films each</span><button class="text" id="wallOpen">'+icon('wall',16)+'Play all 300</button></div>';
 const stage=$('#filmAtlas'),wall=$('#wallView'),shelf=$('.libraryIndex'),search=$('.search input',inner);
 const direction=$('.direction'),tally=$('.tally'),switcher=$('#gridToggle'),filmSelect=$('.who select');
 const interactive=filmSurface(stage,{open:id=>detail(id)});
 const byTool=k=>$('[data-tool="'+k+'"]',inner);
 const focusHead=$('.focusHead',stage),heading=$('.galleryTitle',inner);
 heading.prepend(focusHead);
 function url(){return player?.focused()?player.url():viewId()}
 function clearPlayer(){
   player?.destroy();player=null;focusFilm.hidden=true;launch=null;
   for(const b of $$('.filmCard[aria-current]',stage))b.removeAttribute('aria-current');
 }
 function back(){
   const ref=launch,wasExpanded=expanded;
   if(wasExpanded&&!stage.classList.contains('immersive'))full();
   const to=returnTop;
   const auto=who&&forms.includes(mode);
   if(auto)player.leave();else clearPlayer();
   launch=null;expanded=false;
   setHash(viewId());ref?.focus?.({preventScroll:true});
   if(wasExpanded)return;
   if(auto){align();requestAnimationFrame(align)}
   else scrollTo({top:to,behavior:'instant'});
 }
 function openFilm(id,continuous=false,focus=true,forceCode=false){
   if(!gallery[id])return;
   if(player&&!player.includes(id))clearPlayer();
   if(focus){
    stop();
    if(!player?.focused()||!player?.inView()){
     launch=document.activeElement;returnTop=scrollY;
     expanded=stage.classList.contains('immersive');exit();
    }
   }
   if(!player){
    focusFilm.hidden=false;
    const changeStudio=(studio,run)=>{
      change(forms.includes(mode)?mode:prior,studio);
      openFilm(data.languages[studio][0],run,true);
      $('.shortLanguage select',focusFilm).focus({preventScroll:true});
    };
    player=originalFilm(focusFilm,interactive.sequence(id),back,changeStudio,(key,selected)=>{
     for(const b of $$('.filmCard',stage)){
      if(key===b.dataset.detail)b.setAttribute('aria-current','true');
      else b.removeAttribute('aria-current');
     }
     if(selected)setHash('gallery/'+gallery[key].studio+'/'+key.split('-').at(-1));
    });
   }
   player.load(id,continuous,focus,forceCode);
 }
 function firstFilm(){
   const id=interactive.sequence(data.languages[who][0])[0];
   openFilm(id,false,false);
 }
 function transport(){
   const button=byTool('motion');
   button.title=playing?'Pause motion':'Play motion';
   button.setAttribute('aria-label',button.title);
   button.innerHTML=icon(playing?'pause':'play',17);
   const wallVideo=$('video',wall);
   if(wallVideo){
    const b=$('#mosaicPause');b.innerHTML=button.innerHTML;b.setAttribute('aria-label',button.title);
    if(playing&&wallVisible&&!stopped&&!document.hidden)wallVideo.play().catch(()=>{});else wallVideo.pause();
   }
 }
 function togglePlay(){playing=!playing;interactive.play(playing);transport()}
 function exit(){
   if(!stage.classList.contains('immersive'))return;
   stage.classList.remove('immersive');
   heading.prepend(focusHead);
   const b=byTool('full');b.title='Expand gallery';b.setAttribute('aria-label',b.title);b.innerHTML=icon('full',18);
 }
 function full(){
   if(stage.classList.contains('immersive'))return exit();
   stage.classList.add('immersive');
   stage.prepend(focusHead);
   const b=byTool('full');b.title='Exit expanded gallery';b.setAttribute('aria-label',b.title);b.innerHTML=glyph('exit');
 }
 function stop(){
   clearTimeout(timer);
   if(active){active.pause();active.removeAttribute('src');active.load();active.remove();active=null}
 }
 function roll(b){
   if(stopped||!b||reduce||box.open||matchMedia('(hover:none)').matches)return;
   stop();
   const v=document.createElement('video');
   v.muted=true;v.playsInline=true;v.loop=true;v.src=file(b.dataset.detail);
   v.onplaying=()=>v.classList.add('playing');
   active=v;$('.art',b).append(v);v.play().catch(()=>{});
 }
 function showIndex(){
   stop();
   filtered=all.filter(f=>(!who||f.studio===who)&&
    (!query||[f.title,f.technique,f.description,f.subject,f.topics,frameName(f.studio),f.loop?'loop':''].join(' ').toLowerCase().includes(query)));
   if(metric)filtered.sort((a,b)=>(a[metric]-b[metric])*(down?-1:1)||a.number-b.number);
   $('#matches').textContent=(!query&&!who)||(who&&filtered.length)?'':filtered.length+(filtered.length===1?' film':' films');
   direction.hidden=!metric;
   direction.textContent=down?'High to low':'Low to high';
   $('.everything').hidden=!!filtered.length;
   tally.hidden=!who||!filtered.length;
   if(!tally.hidden)tally.innerHTML='<b>'+esc(frameName(who))+'</b><span>'+filtered.length+(filtered.length===1?' film':' films')+'</span>'+
     Object.entries(measures).map(([k,[label,fmt]])=>{
      const text=fmt(filtered.reduce((v,f)=>v+f[k],0));
      return '<span>'+label+' <b>'+(k==='tokens'?'<button class="tokenLink" data-set-usage>'+text+'</button>':text)+'</b></span>';
     }).join('');
   function tile(f){
     return '<button class="tile" data-detail="'+f.id+'"><span class="art"><img width="576" height="324" alt="" loading="lazy" decoding="async" src="'+thumb(f.id)+'"></span>'+
      '<span class="titleLine"><b>'+esc(f.title)+'</b>'+(metric?'<span>'+measures[metric][1](f[metric])+'</span>':'')+'</span></button>';
   }
   shelf.innerHTML=filtered.length?artists.map(k=>{
    const set=filtered.filter(f=>f.studio===k);
    if(!set.length)return '';
    const label=who?'':'<h3><button data-lang="'+k+'">'+esc(frameName(k))+icon('next',17)+'</button><small>'+set.length+'</small></h3>';
    return '<section class="filmGroup" data-studio="'+k+'">'+label+'<div class="shelf">'+set.map(tile).join('')+'</div></section>';
   }).join(''):'<p class="empty">No films match those filters.</p>';
 }
 function openWall(){
   const {keys:tiles,cols,rows}=data.mosaic;
   wall.innerHTML='<div class="wallCrop" tabindex="0" role="group" aria-label="300 films. Use the arrow keys to move, then Enter to open the selected film."><div class="mosaic"><video src="'+media+'wall/mosaic.mp4" poster="'+media+'wall/mosaic.jpg" muted playsinline loop></video><div id="cursor" hidden></div></div></div><div class="wallCaption"><button id="mosaicPause" class="round"></button><button id="wallFilm" disabled>Choose a film to see it up close</button></div>';
   const mat=$('.mosaic'),p=$('#cursor'),read=$('#wallFilm'),container=$('.wallCrop');
   let i=-1;
   function mark(j,scroll=false){
    i=Math.max(0,Math.min(tiles.length-1,j));const f=gallery['g-'+tiles[i]];
    p.hidden=false;p.style.cssText='top:'+100*Math.floor(i/cols)/rows+'%;left:'+100*(i%cols)/cols+'%;width:'+100/cols+'%;height:'+100/rows+'%';
    read.disabled=false;read.textContent=f.title+' · '+frameName(f.studio);read.dataset.detail=f.id;
    if(scroll)p.scrollIntoView({block:'nearest',inline:'nearest'});
   }
   function point(e){
    const r=mat.getBoundingClientRect();
    mark(Math.floor((e.clientY-r.y)/r.height*rows)*cols+Math.floor((e.clientX-r.x)/r.width*cols));
   }
   const move={ArrowDown:cols,ArrowUp:-cols,ArrowRight:1,ArrowLeft:-1};
   mat.onpointermove=point;
   mat.onclick=e=>{point(e);read.click()};
   container.onkeydown=e=>{
    if(e.key in move){e.preventDefault();mark(i<0?0:i+move[e.key],true)}
    else if(e.key==='Enter'){e.preventDefault();read.click()}
   };
   $('#mosaicPause').onclick=togglePlay;transport();
 }
 function leaveWall(){
   const v=$('video',wall);
   if(v){v.pause();v.removeAttribute('src');v.load();wall.replaceChildren()}
 }
 function render(){
   stop();leaveWall();
   const flat=mode==='grid',mosaic=mode==='wall',showing=!(flat||mosaic);
   stage.hidden=!showing;
   $('#filmsTitle span').textContent=who?'15':'300';
   if(!showing)exit();
   $('#shelves').hidden=!flat;wall.hidden=!mosaic;filmSelect.value=who;
   const text=flat?'Move through the films':'Browse by language';
   switcher.setAttribute('aria-label',text);switcher.title=text;
   switcher.innerHTML=glyph(flat?'globe':'grid')+'<span>'+(flat?'Motion':'Index')+'</span>';
   focusHead.hidden=!who||!showing;
   $('#filmsTitle').hidden=!focusHead.hidden;
   $('.focusHead h3').textContent=who?frameName(who):'';
   heading.classList.toggle('selected',!focusHead.hidden);
   for(const b of $$('.filmKeys button',stage))b.setAttribute('aria-pressed',String(b.dataset.lang===who));
   $('#filmTotal').textContent=who?frameName(who)+' · 15 films':'20 languages · 15 films each';
   $('#wallOpen').innerHTML=mosaic?icon('prev',15)+'Browse films':icon('wall',16)+'Play all 300';
   for(const form of forms)byTool(form).setAttribute('aria-pressed',String(mode===form));
   stage.classList.toggle('hasLanguage',!!who);
   interactive.set(showing?mode:'',showing?who:'',playing);
   clearPlayer();
   if(showing&&who)firstFilm();
   if(flat)showIndex();
   if(mosaic)openWall();
   transport();
 }
 function change(form,k='',historyMode='replace'){
   if(forms.includes(mode))prior=mode;
   const old=viewId();
   who=artists.includes(k)?k:'';mode=form;
   render();
   const hash=viewId();
   if(historyMode==='push'&&hash!==old)history.pushState(null,'','#'+hash);
   else setHash(hash);
 }
 function setLanguage(k){
   change(forms.includes(mode)?mode:prior,k,who?'replace':'push');
   align();
 }
 function align(){
   if(!stage.hidden&&!stage.classList.contains('immersive'))move('gallery',false);
 }
 function nextLanguage(step){
   const i=artists.indexOf(who);setLanguage(artists[(i+step+artists.length)%artists.length]);
 }
 function restore(which,lang,clip){
   who=artists.includes(which)?which:(which==='index'||forms.includes(which))&&artists.includes(lang)?lang:'';
   query=search.value=metric='';$('.costPick select').value='';
   mode=which==='wall'?'wall':which==='index'?'grid':forms.includes(which)?which:'globe';
   if(forms.includes(mode))prior=mode;
   render();
   const slide=artists.includes(which)?lang:clip;
   const id='g-'+who+'-'+slide;
   if(who&&forms.includes(mode)&&gallery[id]){
    openFilm(id,false,true);
    requestAnimationFrame(()=>player?.align());
   }
 }
 function key(e){
   if(e.defaultPrevented||e.altKey||e.metaKey||e.ctrlKey)return;
   if(player?.inView()&&player.key(e))return;
   if(e.key==='Escape'){
     if(stage.classList.contains('immersive'))exit();else if(who&&mode!=='grid')setLanguage('');
   }else if(mode==='grid')return;
   else if(e.key===' '){e.preventDefault();togglePlay()}
   else if(mode==='wall')return;
   else if(e.key.toLowerCase()==='j')interactive.shuffle();
   else if(e.key.toLowerCase()==='f')full();
   else if(['1','2','3'].includes(e.key))change(forms[+e.key-1],who);
   else if(who&&e.target!==$('.filmField')&&['ArrowRight','ArrowLeft'].includes(e.key)){e.preventDefault();nextLanguage(e.key==='ArrowLeft'?-1:1)}
   else interactive.navigate(e);
 }
 const observer=new IntersectionObserver(entries=>{
   for(const e of entries){
    if(e.target===wall){wallVisible=e.isIntersecting;transport()}
    else{visible=e.isIntersecting;if(!visible)stop()}
   }
 });
 observer.observe(wall);observer.observe(inner);
 const press=e=>{
   if(box.open||reader.open||!stage.classList.contains('immersive'))return;
   if(e.key==='Escape'){exit();e.preventDefault()}
   if(e.key==='Tab'){
     const order=$$('button,canvas',stage).filter(x=>x.tabIndex>=0&&x.getClientRects().length);
     if(!stage.contains(document.activeElement)){e.preventDefault();order[0]?.focus();return}
     if(e.shiftKey&&document.activeElement===order[0]){e.preventDefault();order.at(-1)?.focus()}
     else if(!e.shiftKey&&document.activeElement===order.at(-1)){e.preventDefault();order[0].focus()}
   }
 };
 document.addEventListener('keydown',press,true);
 inner.addEventListener('click',e=>{
   const lang=e.target.closest('[data-lang]');
   if(lang){
    const fromIndex=mode==='grid';
    setLanguage(lang.dataset.lang===who&&!fromIndex?'':lang.dataset.lang);
    return;
   }
   if(e.target.closest('[data-set-usage]')){
    showUsage(frameName(who)+' · Token use',filtered,1,filtered.length+(filtered.length===1?' film':' films'));return;
   }
   const b=e.target.closest('[data-tool]');if(!b)return;
   const name=b.dataset.tool;
   if(forms.includes(name)){change(name,who);align()}
   if(name==='motion')togglePlay();
   if(name==='full')full();
   if(name==='back')setLanguage('');
   if(name==='previous'||name==='next')nextLanguage(name==='previous'?-1:1);
   if(name==='shuffle'){interactive.shuffle();if(who)firstFilm()}
   if(name==='code'&&who)openFilm(player?.id()||data.languages[who][0],false,true,true);
   if(name==='in'||name==='out')interactive.magnify(name==='in'?1.26:.79);
   if(name==='fit')interactive.fit();
   if(name==='stats'){
     const items=data.languages[who].map(k=>gallery[k]);
     const sum=k=>items.reduce((s,f)=>s+f[k],0);
     modal(frameName(who)+' · 15 films','<div class="languageStats"><dl class="facts">'+
       numberPair('Source lines',num(sum('lines')))+numberPair('AI work',duration(sum('artist_seconds')))+numberPair('Render',duration(sum('render_seconds')))+
       '</dl>'+tokenBreakdown(items,1,'Totals for the original films')+'</div>','usageDialog');
   }
 });
 const langList=$('.filmKeys');
 langList.onpointerover=e=>{const b=e.target.closest('[data-lang]');if(b&&e.pointerType==='mouse')interactive.highlight(b.dataset.lang)};
 langList.onpointerout=()=>interactive.highlight('');
 switcher.onclick=()=>change(mode==='grid'?prior:'grid',who,'push');
 $('#findFilm').onclick=()=>{
   if(mode!=='grid')change('grid',who,'push');
   search.focus({preventScroll:true});
 };
 $('#wallOpen').onclick=()=>{
   change(mode==='wall'?prior:'wall','','push');move('gallery',false);
 };
 search.oninput=()=>{query=search.value.trim().toLowerCase();showIndex()};
 filmSelect.onchange=()=>{if(mode==='grid')change(mode,filmSelect.value);else setLanguage(filmSelect.value)};
 $('.costPick select').onchange=e=>{metric=e.target.value;down=true;showIndex()};
 direction.onclick=()=>{down=!down;showIndex()};
 $('.everything').onclick=()=>{restore('index');setHash('gallery/index')};
 shelf.onpointerover=e=>{
   const t=e.target.closest('.tile');if(!t||e.pointerType!=='mouse'||t.contains(e.relatedTarget))return;
   clearTimeout(timer);timer=setTimeout(()=>roll(t),130);
 };
 shelf.onpointerout=e=>{const t=e.target.closest('.tile');if(t&&!t.contains(e.relatedTarget))stop()};
 restore(filter,language,entry);
 return {url,restore,exit,key,align,openFilm,inView:()=>player?.inView()||visible&&inner.getBoundingClientRect().top<innerHeight*.5,
  suspend(){player?.suspend();stop();stopped=true;interactive.pause();transport()},
  resume(){player?.resume();stopped=false;interactive.resume();transport()},
  destroy(){clearPlayer();observer.disconnect();stop();leaveWall();interactive.destroy();document.removeEventListener('keydown',press,true)}
 };
}

// Keep one video element for the complete reel, including in full screen.
function originalFilm(host,group,back,changeStudio,onChange){
 const name=frameName(gallery[group[0]].studio);
 let index=0,continuous=false,selected=false,visible=false,held=false,playing=true;
 const movie='<div class="shortBody">'+
  '<div class="peek">'+
   '<div class="movieFrame"><video controls muted playsinline preload="none"></video></div>'+
   '<div class="under">'+
    '<div class="shortName"><h2 id="shortTitle"></h2>'+select('Film language',keys.filter(k=>data.languages[k]).map(k=>[k,frameName(k)]),gallery[group[0]].studio,'shortLanguage')+'</div>'+
    '<div class="sequence">'+action('Previous film','prev','priorFilm')+'<button class="sequencePlay"></button>'+action('Next film','next','followingFilm')+'</div>'+
    '<div class="shortLinks"><button class="text" data-source="">'+icon('code',18)+'<span>Code</span></button>'+
    '<a class="text" aria-label="Save clip" title="Save clip">'+icon('download',17)+'<span>Save clip</span></a></div>'+
   '</div>'+
   '<dl class="shortFacts">'+numberPair('AI cost','')+numberPair('Source lines','')+numberPair('AI work','')+numberPair('Render','')+
    numberPair('Tokens','<button class="tokenLink" aria-controls="shortMore" data-panel="usage"><span></span>'+icon('down',14)+'</button>')+
    '<div class="shortInfo"><dt><button class="text" aria-controls="shortMore" data-panel="about">'+icon('info',17)+'Details</button></dt><dd hidden></dd></div>'+
   '</dl>'+
  '</div>'+
  '<aside id="shortMore" hidden>'+
   '<div class="moreTop"><h3></h3>'+action('Hide details','close','hidePanel')+'</div>'+
   '<div class="shortAbout"><p></p><p></p><p class="fine"></p><a class="quiet" href="#method">How we measured this</a></div>'+
   '<div class="usageInline"></div>'+
  '</aside></div>'+
  '<section id="originalSource" hidden></section>';
 host.innerHTML='<div class="shortHeader"><button type="button" class="text" data-action="up">'+icon('prev',16)+'Back to films</button><span></span></div><div class="originalFilm">'+movie+'</div>';
 const body=$('.shortBody',host),nav=$('.sequence',body),b=$('.sequencePlay',nav);
 const video=$('video',body),more=$('#shortMore',body),heading=$('#shortTitle',host);
 const token=$('.shortFacts .tokenLink',body),save=$('.shortLinks a',body),frame=$('.movieFrame',body);
 const read=sourceToggle($('[data-source]',body),$('#originalSource',host));
 const up=$('[data-action=up]',host);
 up.onclick=back;
 $('.shortLanguage select',host).onchange=e=>changeStudio(e.target.value,continuous);
 const current=()=>group[index];
 const url=()=>'gallery/'+gallery[current()].studio+'/'+current().split('-').at(-1);
 function align(){
   const top=scrollY+host.getBoundingClientRect().top-$('.mast').offsetHeight-10;
   scrollTo({top,behavior:'instant'});
 }
 function play(){
   if(visible&&!held&&!document.hidden&&playing)video.play().catch(()=>{});
   else video.pause();
 }
 const observer=new IntersectionObserver(([e])=>{
  if(visible===e.isIntersecting)return;
  if(visible&&!held&&!video.ended&&video.readyState>=2)playing=!video.paused;
  visible=e.isIntersecting;play();
 });
 observer.observe(video);
 function show(part,scroll=true){
   host.dataset.panel=part;
   more.hidden=!part;
   $('.shortAbout',more).hidden=part!=='about';
   $('.usageInline',more).hidden=part!=='usage';
   $('.moreTop h3',more).textContent=part==='usage'?'Token breakdown':'About the film';
   for(const btn of $$('button[data-panel]',body))btn.setAttribute('aria-expanded',String(btn.dataset.panel===part));
   if(scroll)requestAnimationFrame(()=>{
     if(!more.isConnected)return;
     if(!part){align();return}
     more.scrollIntoView({block:'nearest',behavior:reduce?'instant':'smooth'});
   });
 }
 for(const btn of $$('button[data-panel]',body))btn.onclick=()=>show(btn.dataset.panel===host.dataset.panel?'':btn.dataset.panel);
 $('[data-action=hidePanel]',body).onclick=()=>{
   const toggle=$('button[aria-expanded=true]',body);
   show('');toggle?.focus({preventScroll:true});
 };
 show('',false);
 function set(on){
   continuous=on;video.loop=!on;
   b.title=on?'Repeat this film':'Play through all 15 films in '+name;
   b.setAttribute('aria-label',b.title);b.setAttribute('aria-pressed',String(on));
   b.innerHTML=icon(on?'pause':'play',12)+'<span>'+(index+1)+' / '+group.length+'</span>';
 }
 function refresh(){
   const id=group[index],f=gallery[id];
   heading.textContent=f.title;
   read.select(id,true);
   $('.shortHeader span',host).textContent=codeCredit(f);
   onChange(id,selected);
   save.href=file(id);save.download=id+'.mp4';
   const facts=$$('.shortFacts dd',body);
   [usd(f.estimated_usd),num(f.lines),duration(f.artist_seconds),duration(f.render_seconds)].forEach((v,i)=>facts[i].textContent=v);
   $('span',token).textContent=millions(f.tokens);token.setAttribute('aria-label','Token breakdown, '+millions(f.tokens));
   const about=$$('.shortAbout p',more);
   [f.description,f.technique,codeCredit(f)].forEach((v,i)=>about[i].textContent=v);
   $('.usageInline',more).innerHTML=tokenBreakdown([f]);
   more.scrollTop=0;
   if(!reduce&&video.readyState>=2&&!document.fullscreenElement){
     const cover=document.createElement('canvas');
     cover.width=video.videoWidth;cover.height=video.videoHeight;
     cover.getContext('2d').drawImage(video,0,0);
     frame.append(cover);
     cover.animate([{opacity:1},{opacity:0}],{duration:210,easing:'ease-out'}).onfinish=()=>cover.remove();
   }
   set(continuous);
   video.setAttribute('aria-label',f.title);
   video.poster=thumb(id);video.src=file(id);playing=true;play();
 }
 function move(step){
   if(!video.isConnected)return;
   if(!continuous||!video.ended)selected=true;
   index=(index+step+group.length)%group.length;
   refresh();
 }
 b.onclick=()=>{set(!continuous);if(continuous&&video.paused)video.play().catch(()=>{})};
 video.onended=()=>{if(continuous)move(1)};
 $('[data-action=priorFilm]',nav).onclick=()=>move(-1);
 $('[data-action=followingFilm]',nav).onclick=()=>move(1);
 function key(e){
   if(e.target===video||e.defaultPrevented||e.metaKey||e.altKey||e.ctrlKey||e.target.closest('pre,select,textarea,input'))return false;
   if(e.key==='Escape')back();
   else if(['ArrowLeft','ArrowRight'].includes(e.key))move(e.key==='ArrowRight'?1:-1);
   else if(e.key===' '&&!e.target.closest('a,button')){playing=video.paused;play()}
   else return false;
   e.preventDefault();e.stopPropagation();return true;
 }
 host.onkeydown=key;
 let swipe;
 video.ontouchstart=e=>{
   const t=e.touches[0],r=video.getBoundingClientRect();
   swipe=e.touches.length===1&&t.clientY<r.bottom-58?[t.clientX,t.clientY]:null;
 };
 video.ontouchend=e=>{
   if(!swipe||!e.changedTouches.length)return;
   const t=e.changedTouches[0],dx=t.clientX-swipe[0],dy=t.clientY-swipe[1];
   swipe=null;
   if(Math.abs(dx)>Math.max(55,Math.abs(dy)*2.5))move(dx<0?1:-1);
 };
 return {
  align,key,url,id:current,includes:id=>group.includes(id),
  inView:()=>!host.hidden&&host.getBoundingClientRect().top<innerHeight*.5&&host.getBoundingClientRect().bottom>innerHeight*.3,
  load(id,run,focus,forceCode){
   const changed=$('[data-source]',body).dataset.source!==id||!video.hasAttribute('src');
   index=group.indexOf(id);selected=focus;continuous=run;
   if(changed)refresh();else{set(run);onChange(id,selected)}
   if(focus){
    if(forceCode)read.show();
    up.focus({preventScroll:true});align();playing=true;play();
   }
  },
  focused:()=>selected,
  leave(){selected=false;show('',false)},
  suspend(){if(visible)playing=!video.paused;held=true;play()},
  resume(){held=false;play()},
  destroy(){observer.disconnect();host.onkeydown=null;video.onended=null;video.pause();video.removeAttribute('src');video.load();host.replaceChildren()}
 };
}
