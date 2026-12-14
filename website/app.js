'use strict';
const $=(s,root=document)=>root.querySelector(s), $$=(s,root=document)=>[...root.querySelectorAll(s)];
const data=window.polyData,{scenes,studios,films,gallery,chapters}=data;
const repo='https://github.com/petergpt/polyglot-films';
const release=repo+'/releases/download/v1.0.0/';
const updateRelease=repo+'/releases/download/v1.1.1/';
const media=window.polyMedia || 'media/';
const byId=id=>films[id]||gallery[id], key=(k,n)=>k+'-0'+n;
function codeCredit(f){
 const model=({'gpt-6.3-astra':'GPT-6.3 Astra','helio-alpha':'Helio Alpha'})[f.coding_model]||f.coding_model;
 const effort=f.reasoning_effort;
 if(!model||!effort)return '';
 return 'Code by '+model+' · '+effort[0].toUpperCase()+effort.slice(1)+' reasoning';
}
const frameName=k=>({arm64:'Assembly',metal:'Metal',opencl:'OpenCL'}[k]||studios[k].version);
const keys=Object.keys(studios).sort((a,b)=>frameName(a).localeCompare(frameName(b)));
const filename=id=>media+(films[id]?'study/':'gallery/')+byId(id).film;
const thumb=id=>filename(id)+'.jpg', file=id=>filename(id)+'.mp4';
const num=n=>Math.round(n).toLocaleString('en-US'),dec=n=>Number(n).toFixed(2),usd=n=>'$'+dec(n);
const pad=n=>('0'+n).slice(-2);
const clock=s=>Math.floor(s/60)+':'+pad(Math.floor(s%60));
function duration(n){const a=Math.round(n);return a<60?a+'s':a<3600?Math.floor(a/60)+'m '+pad(a%60)+'s':Math.floor(a/3600)+'h '+pad(Math.floor(a%3600/60))+'m'}
const esc=s=>String(s??'').replace(/[&"'<>]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const icon=(name,size=22)=>{
 const svg={
 tune:'<path d="M3 7h3m5 0h10M3 17h10m5 0h3"/><circle cx="8.5" cy="7" r="2.5"/><circle cx="15.5" cy="17" r="2.5"/>',
 play:'<path d="M6 3.7 20 12 6 20.3Z" fill="currentColor"/>',pause:'<path d="M7.4 4v16M16.6 4v16" stroke-width="4"/>',
 order:'<path d="M12 4v16m-6-6 6 6 6-6"/>',
 bothWays:'<path d="M8 19V4L4 8m12-3v15l4-4"/>',
 next:'<path d="m9 5 7 7-7 7"/>',prev:'<path d="m15 5-7 7 7 7"/>',down:'<path d="m6 9 6 6 6-6"/>',
 dots:'<circle cx="5" cy="12" r="1"/><circle cx="12" cy="12" r="1"/><circle cx="19" cy="12" r="1"/>',
 full:'<path d="M9 4H4v5m11-5h5v5M4 15v5h5m6 0h5v-5"/>',
 close:'<path d="m5 5 14 14M19 5 5 19"/>',plus:'<path d="M12 4v16M4 12h16"/>',
 code:'<path d="m7 7-5 5 5 5M17 7l5 5-5 5M14 4l-4 16"/>',
 search:'<circle cx="10" cy="10" r="6.5"/><path d="m15 15 5.5 5.5"/>',
 hidden:'<path d="m3 3 18 18M4.2 8Q2.5 10 1.5 12c5 7 10 8 15 5M8 5.8c5.2-2.5 11 .7 14.5 6.2a21 21 0 0 1-2.6 3.1M9 9a4 4 0 0 0 5.7 5.7"/>',
 visible:'<path d="M1 12Q12-3 23 12 12 27 1 12Z"/><circle cx="12" cy="12" r="3.6"/>',
 wall:'<path d="M3 3h18v18H3zM9 3v18M15 3v18M3 9h18M3 15h18"/>',
 prompt:'<path d="M4 3h16v14H9l-5 4zM8 8h8M8 12h5"/>',
 shuffle:'<path d="M3 6h2Q8 6 12 12T19 18h2m-4 4 4-4-4-4M3 18h2q2 0 4.8-3M14 9q2-3 5-3h2m-4-4 4 4-4 4"/>',
 folder:'<path d="M3 5h7l2 2h9v13H3z"/>',
 info:'<circle cx="12" cy="12" r="9.5"/><path d="M12 11v5.5M12 7v.4"/>',
 download:'<path d="M12 3v12m-5-5 5 5 5-5M4 15v5h16v-5"/>',
 };
 return '<svg class="ico" aria-hidden="true" width="'+size+'" height="'+size+'" viewBox="0 0 24 24">'+svg[name]+'</svg>';
};
const inner=$('#main'),box=$('#inspect'),reduce=matchMedia('(prefers-reduced-motion: reduce)').matches;
function select(name,opts,choice,cls='',label=''){
 return '<label class="choose '+cls+'">'+(label?'<span>'+esc(label)+'</span>':'')+
 '<select aria-label="'+esc(name)+'" data-select="'+esc(name)+'">'+opts.map(([v,s])=>'<option value="'+esc(v)+'" '+(String(v)===String(choice)?'selected':'')+'>'+esc(s)+'</option>').join('')+'</select>'+icon('down',17)+'</label>';
}
function action(label,ico,id,cls='round'){
 return '<button type="button" class="'+cls+'" aria-label="'+esc(label)+'" title="'+esc(label)+'" data-action="'+id+'">'+icon(ico)+(cls.includes('text')?'<span>'+esc(label)+'</span>':'')+'</button>';
}
function numberPair(label,val){return '<div><dt>'+label+'</dt><dd>'+val+'</dd></div>'}
// A language credit alone can obscure an implementation's drawing engine.
// The matching stroke, renderer and underlying source are one click apart.
function rendererCredit(id){
 const f=films[id];
 const caption=esc(f.pixels);
 const attr=' class="makerLink" title="'+esc(f.scene_code+' → '+f.pixels)+'"';
 return f.scene===6?'<a'+attr+' href="#method/'+f.studio+'">'+caption+'</a>':'<button type="button"'+attr+' data-detail="'+id+'">'+caption+'</button>';
}
const goSource=(f,tree=false)=>repo+(tree?'/tree/main/':'/blob/main/')+f.split('/').map(encodeURIComponent).join('/');
let page,section='',creating=false;
const previews={};
function modal(heading,content,cl=''){
 if(!box.open)(reader.open?extra:page)?.suspend?.();
 else $$('video',box).forEach(v=>{v.onended=null;v.pause();v.removeAttribute('src');v.load()});
 box.className=cl;
 box.innerHTML='<header class="dialogTop"><h2 id="boxTitle">'+esc(heading)+'</h2>'+action('Close','close','dismiss')+'</header>'+content;
 if(!box.open)box.showModal();
 box.scrollTop=0;
 document.body.classList.add('dialogOpen');
}
function dismiss(){if(box.open)box.close()}
box.addEventListener('close',()=>{
 if(box.open)return;
 $$('video',box).forEach(v=>{v.pause();v.removeAttribute('src');v.load()});
 box.replaceChildren();document.body.classList.remove('dialogOpen');
 if(!creating&&!document.hidden)(reader.open?extra:page)?.resume?.();
});
box.addEventListener('click',e=>{
 const r=box.getBoundingClientRect();
 if(e.target.closest('[data-action="dismiss"]')||e.target===box&&(e.clientX<r.left||e.clientX>r.right||e.clientY<r.top||e.clientY>r.bottom))dismiss();
});
function promptView(n){
 const s=scenes[n];
 modal(s.title,'<div class="prose"><div class="detailTag">Original creative prompt</div><p>'+esc(s.prompt)+'</p><div class="meta">'+s.width+' × '+s.height+'  ·  24 fps  ·  6 seconds</div></div>','prompt');
}
function fillCode(id,txt){
 const el=$('[data-code-file="'+id+'"]',box);if(!el)return;
 el.textContent=txt;
}
window.polySource=(id,source)=>{previews[id]=source;fillCode(id,source)};
function codeView(id){
 const f=byId(id);
 if(!f)return;
 const viewing=box.classList.contains('originalFilm');
 const advance=viewing&&$('.sequencePlay',box)?.getAttribute('aria-pressed')==='true';
 modal(frameName(f.studio)+'  /  '+f.source.split('/').pop(),'<div class="fileLinks"><span title="'+esc(f.source)+'">'+esc(codeCredit(f))+'</span><a href="'+goSource(f.folder,true)+'" target="_blank" rel="noopener">All files on GitHub</a></div><pre tabindex="0" data-code-file="'+id+'">Reading source…</pre>','codePanel');
 if(viewing){
   const back=document.createElement('button');back.className='text returnFilm';
   back.innerHTML=icon('prev',17)+'Back to film';
   back.onclick=()=>detail(id,advance);
   $('.fileLinks',box).prepend(back);
 }
 if(previews[id])fillCode(id,previews[id]);
 else{
  const s=document.createElement('script');s.src='source/'+id+'.js';
  s.onerror=()=>fillCode(id,'Open the source on GitHub using the link above.');
  s.onload=()=>s.remove();document.head.append(s);
 }
}
function detail(id,continuous=false){
 const f=byId(id);if(!f)return;
 if(gallery[id])return originalFilm(id,continuous);
 const k=f.studio,r=studios[k];
 const heading=scenes[f.scene].title+'  /  '+frameName(k);
 const sql=id==='sql-06'?'<p class="call">In this file, 70.3% of the characters are SQL, 15.3% are SVG and 14.4% are other strings. The count excludes whitespace and comments.</p>':'';
 let s='<div class="detailBody"><div class="peek"><video controls muted autoplay loop playsinline poster="'+thumb(id)+'" src="'+file(id)+'"></video>'+
 '<div class="under"><button class="text" data-source="'+id+'">'+icon('code',20)+'View code</button><a href="'+file(id)+'" download="'+id+'.mp4">Save clip</a></div></div>';
 s+='<article><h3>'+esc(f.scene_code)+'</h3><p class="paint">'+esc(f.pixels)+'</p><p>'+esc(f.technique)+'</p>';
 s+='<dl class="facts">'+numberPair('Blind quality',dec(f.quality)+' / 100')+
  numberPair('AI cost',usd(f.estimated_usd))+numberPair('Source lines',num(f.lines))+numberPair('Render',duration(f.render_seconds))+numberPair('AI work',duration(f.artist_seconds))+numberPair('Tokens',esc(millions(f.tokens)))+'</dl>'+
  '<details class="usageInline"><summary>Token breakdown</summary>'+tokenBreakdown([f])+'</details>'+sql;
 s+='<details><summary>How this version works</summary><p>'+esc(r.work)+'</p><p>'+esc(r.pixels)+'</p><p class="fine">Lines in this entry · '+Object.entries(f.lines_by_type).map(([s,n])=>esc(s)+' '+num(n)).join(' · ')+'</p></details>';
 s+='<details open><summary>Four blind AI ratings</summary>'+f.notes.map(b=>'<div class="ballot"><b>'+dec(b.score)+'</b><p>'+esc(b.note)+'</p></div>').join('')+'</details>';
 s+='<a class="quiet" href="#method">How we measured this</a></article></div>';
 modal(heading,s,'detail');
}
function linkEvents(e){
 const n=e.target.closest('a[href^="#"]');if(n&&box.contains(n))dismiss();
 const b=e.target.closest('[data-source],[data-detail],[data-prompt]');
 if(!b)return;
 if(b.dataset.source)codeView(b.dataset.source);
 else if(b.dataset.detail)detail(b.dataset.detail);
 else promptView(+b.dataset.prompt);
}
document.addEventListener('click',linkEvents);
function setHash(hash){history.replaceState(reader.open?history.state:null,'','#'+hash)}
// Results, the comparison and the films are one document. Long films and
// background material open over it so a reader keeps their place and filters.
const reader=$('#reader'),pages=$('#pages');
let extra,returnTo='',returnFocus,locationKey='',queuedScroll=false;
let returnHash=null,returnY=0;
function activeNav(name){
 const target=['gallery','features'].includes(name)?'films':name==='rankings'?'results':name;
 if(locationKey===target)return;
 locationKey=target;
 for(const a of $$('.mast nav a')){
  if(a.hash==='#'+target)a.setAttribute('aria-current','location');
  else a.removeAttribute('aria-current');
 }
}
function syncNav(){
 queuedScroll=false;
 if(!page)return;
 const edge=Math.min(250,innerHeight*.36);
 activeNav($('#library').getBoundingClientRect().top<=edge?'films':$('#duetPane').getBoundingClientRect().top<=edge?'compare':'results');
}
function closeReader(change=true){
 if(!reader.open)return;
 // An in-page film owns one history entry, even after several chapter jumps.
 // Go back to the still-mounted study. A shared film URL can open on its own.
 if(change&&returnHash!==null){
   history.back();
   return;
 }
 extra?.destroy?.();extra=null;reader.close();pages.replaceChildren();
 if(change){
   setHash(returnTo||'results');
   returnFocus?.focus?.({preventScroll:true});
 }
 document.title='Polyglot Films';
 if(!box.open&&!document.hidden)page.resume();
}
function openReader(name,params,origin){
 if(!reader.open){
   returnFocus=origin||document.activeElement;
   returnHash=page&&history.state?.underFilm!==undefined?history.state.underFilm:null;
   returnY=scrollY;
   returnTo=history.state?.returnTo||page?.place()||'results';
   page.suspend();
   reader.showModal();
 }
 extra?.destroy?.();
 const cinema=name==='cinema';
 section=name;
 reader.className=cinema?'cinema':'method';
 pages.innerHTML='<div class="closeRow">'+action('Close','close','exit')+'</div><div id="paper"></div>';
 $('.closeRow button').onclick=()=>closeReader();
 extra=(cinema?cinemaView:methodView)(...params);
 reader.scrollTop=0;
 const close=$('.closeRow button');
 close.focus({preventScroll:true});
 if(name==='downloads')$('#downloads').scrollIntoView({block:'start'});
 const title=cinema?$('.filmTitle h1').textContent:name==='method'?'How it works':'Downloads';
 reader.setAttribute('aria-label',title);document.title=title+' · Polyglot Films';
}
reader.addEventListener('cancel',e=>{e.preventDefault();closeReader()});
reader.addEventListener('click',e=>{
 if(e.target!==reader)return;
 const r=reader.getBoundingClientRect();
 if(e.clientX<r.left||e.clientX>r.right||e.clientY<r.top||e.clientY>r.bottom)closeReader();
});
function assemble(name,args){
 inner.className='studyPage';
 inner.innerHTML='<div id="analysis" class="results"></div><section id="duetPane" class="compare"></section>'+
  '<section id="library" aria-label="Films"><section id="originals" class="gallery" aria-labelledby="filmsTitle"></section>'+
  '<section id="features" aria-labelledby="featuresTitle"><h2 class="subTitle" id="featuresTitle">Longer films</h2><div class="reels">'+
  screenings.map(([id,t,s])=>'<a href="#cinema/'+id+'"><div><img src="'+media+'cinema/'+id+'.jpg" loading="lazy" width="320" height="180" alt=""><span>'+icon('play',15)+(s===22.5?'22.5s':clock(s))+'</span></div><b>'+esc(t)+'</b></a>').join('')+'</div></section></section>';
 const chart=resultsView(...(name==='results'?args:[]));
 const pair=compareView(...(name==='compare'?args:[]));
 const works=galleryView(...(name==='gallery'?args:[]));
 const all=[chart,pair,works];
 $('#toCompare').onclick=()=>{
   const {current,preview}=chart.selection();
   setHash(chart.url());
   history.pushState(null,'','#compare');
   pair.withFilm(current,preview);
   move('compare');
 };
 return {
   chart,pair,works,
   place(){return locationKey==='compare'?pair.url():locationKey==='films'?($('#originals').getBoundingClientRect().top<innerHeight*.3?works.url():'films'):chart.url()},
   key(e){if(works.inView())works.key(e);else if(pair.inView()||document.fullscreenElement)pair.key(e);else chart.key(e)},
   suspend(){for(const view of all)view.suspend()},
   resume(){for(const view of all)view.resume()}
 };
}
function move(name,animate=true){
 const el={compare:$('#duetPane'),gallery:$('#originals'),films:$('#originals'),features:$('#features'),rankings:$('.ranked')}[name];
 const offset=$('.mast').offsetHeight+18;
 const top=el?scrollY+el.getBoundingClientRect().top-offset:0;
 activeNav(name);
 scrollTo({top,behavior:animate&&!reduce?'smooth':'instant'});
}
function mount(origin){
 let [name,...args]=location.hash.slice(1).split('/');
 if(!['results','rankings','compare','films','gallery','features','cinema','method','downloads'].includes(name))name='results';
 const first=!page;
 // Back and Escape must leave the selected film, scroll, sort and search intact.
 if(!origin&&reader.open&&returnHash!==null&&location.hash===returnHash){
   closeReader(false);
   returnHash=null;
   returnFocus?.focus?.({preventScroll:true});
   scrollTo({top:returnY,behavior:'instant'});
   syncNav();
   return;
 }
 creating=true;dismiss();
 if(first)page=assemble(name,args);
 if(['cinema','method','downloads'].includes(name)){
   openReader(name,args,origin);
   if(first)returnHash=null;
 }else{
   closeReader(false);
   section=name;
   if(!first&&name!=='gallery')page.works.exit();
   if(!first&&name==='films')page.works.restore();
   if(!first&&name==='gallery')page.works.restore(...args);
   if(!first&&args.length){
     if(name==='compare')page.pair.restore(...args);
     if(name==='results')page.chart.restore(...args);
   }
   document.title='Polyglot Films';
   move(name,!first&&!!origin);
 }
 creating=false;
}
$('#skip').onclick=e=>{e.preventDefault();inner.focus();move('results')};
document.addEventListener('click',e=>{
 const a=e.target.closest('a[href^="#"]');
 if(!a||e.defaultPrevented||e.button||e.metaKey||e.ctrlKey||e.shiftKey||e.altKey)return;
 e.preventDefault();
 const opening=/^#(cinema|method|downloads)/.test(a.hash);
 const state=opening?(reader.open?history.state:{returnTo:page.place(),underFilm:location.hash}):null;
 if(reader.open||location.hash===a.hash)history.replaceState(state,'',a.hash);
 else history.pushState(state,'',a.hash);
 mount(a);
});
window.addEventListener('hashchange',()=>mount());
window.addEventListener('scroll',()=>{if(!queuedScroll){queuedScroll=true;requestAnimationFrame(syncNav)}},{passive:true});
window.addEventListener('DOMContentLoaded',()=>{
 $('.mast time').textContent=clock(chapters.at(-1).end);
 if('scrollRestoration' in history)history.scrollRestoration='manual';
 mount();
});
document.addEventListener('visibilitychange',()=>{
 const controller=reader.open?extra:page;
 if(!box.open)(document.hidden?controller?.suspend?.():controller?.resume?.());
});
document.addEventListener('keydown',e=>{
 if(!box.open&&!e.target.closest('button,input,select,summary,a,video,textarea'))(reader.open?extra:page)?.key?.(e)
});
