'use strict';
const $=(s,root=document)=>root.querySelector(s), $$=(s,root=document)=>[...root.querySelectorAll(s)];
const data=window.polyData,{scenes,studios,films,gallery,chapters}=data;
const repo='https://github.com/petergpt/polyglot-films';
const release=repo+'/releases/download/v1.0.0/';
const updateRelease=repo+'/releases/download/v1.1.1/';
const media=window.polyMedia || 'media/';
const byId=id=>films[id]||gallery[id], key=(k,n)=>k+'-0'+n;
function codeCredit(f,compact=false){
 const model=({'gpt-6.3-astra':'GPT-6.3 Astra','helio-alpha':'Helio Alpha'})[f.coding_model]||f.coding_model;
 const effort=f.reasoning_effort;
 if(!model||!effort)return '';
 const setting=effort[0].toUpperCase()+effort.slice(1);
 return compact?model+' · '+setting:'Code by '+model+' · '+setting+' reasoning';
}
const frameName=k=>({arm64:'Assembly',metal:'Metal',opencl:'OpenCL'}[k]||studios[k].version);
const keys=Object.keys(studios).sort((a,b)=>frameName(a).localeCompare(frameName(b)));
// Small, locally drawn identifiers. Keep the text label as the accessible name
// and keep the plot's colours exclusively for the data.
const studioMark=(()=>{
 const letter=(s,size=16,x=12,y=17)=>'<text x="'+x+'" y="'+y+'" font-family="system-ui,sans-serif" text-anchor="middle" font-weight="800" font-size="'+size+'" letter-spacing="-.65" fill="white">'+s+'</text>';
 const stroke=(d,w=2)=>'<path fill="none" stroke="currentColor" stroke-width="'+w+'" stroke-linejoin="round" stroke-linecap="round" d="'+d+'"/>';
 const hex='<path d="M12 .8 22 6.5v11L12 23.2 2 17.5v-11Z"/>';
 const tag=(s,size=12)=>'<rect x="1" y="1" width="22" height="22" rx="4"/>'+letter(s,size,12,16.5);
 const ring='<circle cx="12" cy="12" r="9.4" stroke="currentColor" stroke-width="3.5" stroke-dasharray="1.7 2.52" fill="none"/><circle cx="12" cy="12" r="9"/>';
 const forms={
  rust:['#273a39',ring+letter('R',15,11.65,17.3)],
  c:['#546d97',hex+letter('C')],cpp:['#2163a2',hex+letter('C',14,9,17)+letter('++',7,17.4,14)],
  objc:['#426783',hex+letter('Obj',9,12,15)],
  go:['#00859c','<g transform="skewX(-10)"><path d="M2 9h6l-1 1H2zm-1 3h5v1H1zm2 3h4l1 1H3z"/><text x="6" y="17" font-weight="900" font-family="system-ui,sans-serif" font-size="13" letter-spacing="-1">GO</text></g>'],
  r:['#2562a9','<ellipse cx="11.6" cy="10" rx="9.2" ry="6.35" fill="none" stroke="#929b9e" stroke-width="3.3"/><path d="M9 21V8h6.2c6.4 0 6.5 6 2.7 7.1L22 21h-4.6l-3.2-5.2h-1.4V21zm3.8-7.9h2.1c2.4 0 2.4-2.4 0-2.4h-2.1z" fill-rule="evenodd"/>'],
  swift:['#e45531','<rect x="1" y="1" width="22" height="22" rx="5"/><path fill="white" d="M4 6q7 6 10 7L7 4q5 5 10 8 1-4-2-8 5 4 4 11 2 2 1 5-2-3-5-2-8 2-12-5 5 4 9 2Q8 12 4 6"/>'],
  three:['#243e3f',stroke('M2 3 22 6 10 22ZM6 12.5 16 14 12 4.5ZM8 8.25 14 9.25 11 13.25Z',1.55)],
  torch:['#d84224',stroke('M13 2 5.8 9.3A8.7 8.7 0 1 0 19 10',3)+'<circle cx="17.5" cy="5" r="2"/>'],
  blender:['#d97921',stroke('M3 16 10 10 4 10M9 10h7L9 4M16 10a7 5.6 0 1 1-3 0',3.2)+'<ellipse cx="14.5" cy="15.5" rx="3.9" ry="3.2" fill="#2075a8"/>'],
  sql:['#397e76','<ellipse cx="12" cy="5.5" rx="9" ry="3.8"/><path d="M3 8q9 6 18 0v5q-9 6-18 0zm0 7q9 6 18 0v4q-9 7-18 0z"/>'],
  javascript:['#f1cb44','<rect x="1" y="1" width="22" height="22" rx="3"/><text x="5" y="19.5" fill="#302b19" font-family="system-ui,sans-serif" font-size="13" font-weight="800">JS</text>'],
  typescript:['#2c6fb7',tag('TS')],kotlin:['#8256cc','<path d="M2 2H22L12 12 22 22H2Z"/><path d="M2 22V2h20" fill="#c15281"/>'],
  python:['#3479aa','<path d="M6 8V5q0-4 6-4t6 4v5q0 2-3 2H9q-4 0-4 5-4 0-4-4.5T4 8h8V7H6Z"/><path fill="#e3ab34" d="M18 16v3q0 4-6 4t-6-4v-4q0-2 3-2h6q4 0 4-6 4 0 4 4.5T20 16h-8v1h6Z"/><g fill="white"><circle cx="9" cy="4" r="1"/><circle cx="15" cy="20" r="1"/></g>'],
  java:['#35778d',stroke('M3 13q10 2 14 0l-2 5H6ZM17 13c5-1 5 3 0 3M3 21q8 2 17 0',1.7)+'<path fill="none" stroke="#bc452b" stroke-width="1.8" d="M10 12C2 5 16 6 12 1m2 11c-4-5 3-4 3-8"/>'],
  ruby:['#b32d36','<path d="M1.5 10 9 3h10l3.5 5-3 13-13-2z"/><path fill="#ee7864" d="m1.5 10 11 2-6 7zm11 2L19 3l3.5 5z"/><path fill="#7c2532" d="m6.5 19 6-7 7 9z"/>'],
  lua:['#2a4286','<circle cx="10.5" cy="13" r="9"/><circle cx="14" cy="9" r="2.6" fill="white"/><circle cx="20" cy="3.7" r="2.6"/>'],
  arm64:['#516372','<rect x="5" y="5" width="14" height="14" rx="2"/>'+stroke('M8 2v3m4-3v3m4-3v3M8 19v3m4-3v3m4-3v3M2 8h3m-3 4h3m-3 4h3m14-8h3m-3 4h3m-3 4h3')+letter('A',10,12,15.5)],
  fortran:['#735594',tag('F',15)],glsl:['#3d7580',stroke('M2 7 12 2 22 7 12 12ZM2 12l10 5 10-5M2 17l10 5 10-5',2.2)],
  metal:['#465665','<path d="M1 20 6 4h3l3 10 6-10h4l-2 16h-4l1-8-5 8h-2l-3-9-2 9z"/>'],
  opencl:['#266c7f',stroke('M10 18a7 7 0 1 1 0-12m11 1a6 6 0 1 0 0 10M9 12h6',2.5)],
  perl:['#526a91',stroke('M3 15q1-8 4-5t4 0q3-5 5 1l2-7 4 1M5 15l-2 5m5-5 2 5m5-5-1 5m2-6 3 6M4 14q8 3 13-1',2.1)],
  postscript:['#ac4a38',tag('PS')]
 };
 return k=>{
   const [ink,shape]=forms[k];
   return '<svg class="studioMark" width="22" height="22" viewBox="0 0 24 24" style="color:'+ink+'" fill="currentColor" aria-hidden="true">'+shape+'</svg>';
 };
})();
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
function filmCredit(f){
 if(f.studio==='sql')return '<span><b>SQL</b> assembles SVG</span><span><b>resvg</b> draws it</span>';
 if(f.studio==='three')return '<span>Scene <b>JS + Three.js</b></span><span>Render <b>GLSL + WebGL</b></span>';
 const compact=s=>s.replace('ARM64 assembly','ARM64').replace('Objective-C','Obj-C').replace(/ (with|and) /g,' + ');
 const scene=esc(compact(f.scene_code)),pixels=esc(compact(f.pixels.replace(/^Custom (.+) renderer$/,'$1')));
 if(scene===pixels)return '<span>Scene and renderer in <b>'+scene+'</b></span>';
 if(f.scene===6&&pixels==='C++')return '<span>Animated in <b>'+scene+'</b></span><span>Rendered in <b>C++</b></span>';
 return '<span>Scene <b>'+scene+'</b></span><span>Render <b>'+pixels+'</b></span>';
}
function rendererCredit(id){
 const f=films[id],caption=filmCredit(f)+icon('info',15);
 const attr=' class="makerLink" aria-label="'+esc('Scene code in '+f.scene_code+'. Rendered by '+f.pixels+'. How this film works')+'" title="'+esc(f.scene_code+' → '+f.pixels+' → FFmpeg')+'"';
 return f.scene===6?'<a'+attr+' href="#method/'+f.studio+'">'+caption+'</a>':'<button type="button"'+attr+' data-detail="'+id+'">'+caption+'</button>';
}
const goSource=(f,tree=false)=>repo+(tree?'/tree/main/':'/blob/main/')+f.split('/').map(encodeURIComponent).join('/');
let page,section='',creating=false;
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
function detail(id,continuous=false){
 const f=byId(id);if(!f)return;
 if(gallery[id])return page.works.openFilm(id,continuous);
 const k=f.studio,r=studios[k];
 const heading=scenes[f.scene].title+'  /  '+frameName(k);
 const sql=id==='sql-06'?'<p class="call">In this file, 70.3% of the characters are SQL, 15.3% are SVG and 14.4% are other strings. The count excludes whitespace and comments.</p>':'';
 let s='<div class="detailBody"><div class="peek"><video controls muted autoplay loop playsinline poster="'+thumb(id)+'" src="'+file(id)+'"></video>'+
 '<div class="under"><button class="text" data-source="'+id+'">'+icon('code',20)+'View code</button><a href="'+file(id)+'" download="'+id+'.mp4">Save clip</a></div><section id="detailSource" hidden></section></div>';
 s+='<article><h3>'+esc(f.scene_code)+'</h3><p class="paint">'+esc(f.pixels)+'</p><p>'+esc(f.technique)+'</p>';
 s+='<dl class="facts">'+numberPair('Blind quality',dec(f.quality)+' / 100')+
  numberPair('AI cost',usd(f.estimated_usd))+numberPair('Source lines',num(f.lines))+numberPair('Render',duration(f.render_seconds))+numberPair('AI work',duration(f.artist_seconds))+numberPair('Tokens',esc(millions(f.tokens)))+'</dl>'+
  '<details class="usageInline"><summary>Token breakdown</summary>'+tokenBreakdown([f])+'</details>'+sql;
 s+='<details><summary>How this version works</summary><p>'+esc(r.work)+'</p><p>'+esc(r.pixels)+'</p><p class="fine">Lines in this entry · '+Object.entries(f.lines_by_type).map(([s,n])=>esc(s)+' '+num(n)).join(' · ')+'</p></details>';
 s+='<details open><summary>Four blind AI ratings</summary>'+f.notes.map(b=>'<div class="ballot"><b>'+dec(b.score)+'</b><p>'+esc(b.note)+'</p></div>').join('')+'</details>';
 s+='<a class="quiet" href="#method">How we measured this</a></article></div>';
 modal(heading,s,'detail');
 sourceToggle($('[data-source]',box),$('#detailSource',box)).select(id);
}
function linkEvents(e){
 const n=e.target.closest('a[href^="#"]');if(n&&box.contains(n))dismiss();
 const b=e.target.closest('[data-detail],[data-prompt]');
 if(!b)return;
 if(b.dataset.detail)detail(b.dataset.detail);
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
  '</section>';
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
 const el={compare:$('#duetPane'),gallery:$('#originals'),films:$('#originals'),rankings:$('.ranked')}[name];
 const offset=$('.mast').offsetHeight+18;
 const top=el?scrollY+el.getBoundingClientRect().top-offset:0;
 activeNav(name);
 scrollTo({top,behavior:animate&&!reduce?'smooth':'instant'});
}
function mount(origin){
 let [name,...args]=location.hash.slice(1).split('/');
 if(!['results','rankings','compare','films','gallery','features','cinema','method','downloads'].includes(name))name='results';
 if(name==='features'){name='cinema';args=['explainer']}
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
 const opening=/^#(cinema|features|method|downloads)/.test(a.hash);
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
 if(!box.open&&!e.target.closest('button,input,select,summary,a,video,textarea,pre'))(reader.open?extra:page)?.key?.(e)
});
