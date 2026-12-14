'use strict';
function resultsView(n,studio,entry,view,costWeight,timeWeight){
 const points=(x,fallback)=>/^(?:[0-9]|10)(?:\.5)?$/.test(x)&&+x<=10?+x:fallback;
 let cost=points(costWeight,4),time=points(timeWeight,2);
 const custom=()=>cost!==4||time!==2;
 let scope=scenes[+n]?+n:0, current=keys.includes(studio)?studio:'rust',preview=scope||6;
 let sort='quality',desc=true,metric=['estimated_usd','render_seconds','artist_seconds','lines','tokens'].includes(entry)?entry:'estimated_usd',total=view==='total',highlightUntil=0;
 let rows=[],front=[],coords=[],xMedian,yMedian,previous=-1,dead=false,paused=reduce,hold=false,visible=true,timeout=0;
 if(!scope&&custom())sort='all_round';
 const measure=document.createElement('canvas').getContext('2d');
 const short=frameName,names={quality:'Quality',all_round:'All-round',estimated_usd:'AI cost',lines:'Lines',artist_seconds:'AI work',render_seconds:'Render',tokens:'Tokens'};
 const axes={estimated_usd:'AI cost',lines:'Lines of code',artist_seconds:'AI work time',render_seconds:'Render time',tokens:'Tokens'};
 const format={quality:dec,all_round:dec,estimated_usd:usd,lines:num,artist_seconds:duration,render_seconds:duration,tokens:num};
 const fmtValue=(v,k)=>format[k](v);
 const tickFormat=(v,ticks)=>metric==='estimated_usd'?'$'+(ticks.some(x=>!Number.isInteger(x))?v.toFixed(2):v):metric.endsWith('_seconds')?duration(v):v>=1e6?+(v/1e6).toFixed(2)+'M':v>=1000?+(v/1000).toFixed(2)+'k':v;
 const med=k=>rows.map(t=>t[k]).sort((a,b)=>a-b)[12];
 inner.innerHTML='<div class="plotTools"><div class="leftTools">'+
 select('Coverage',[[0,'All six scenes'],...[6,1,2,3,4,5].map(j=>[j,scenes[j].title])],scope,'scopeSelect')+
 select('Horizontal axis',Object.entries(axes),metric,'metricSelect')+
 select('Reporting basis',[['mean','Mean per film'],['total','Six-film total']],total?'total':'mean','howSelect')+'</div>'+
 '<a href="#cinema/pareto" class="text shortLink">'+icon('play',15)+'Watch the frontier <span>22.5s</span></a></div>'+
 '<div id="study"><section class="plane"><h1 id="plotTitle"></h1><div class="count"></div><div class="axes"><span>Blind quality <small>/ 100</small></span><button id="front" aria-pressed="true" title="Toggle the best score available at each budget"><i></i>Pareto frontier</button></div><div id="plot"></div><div class="axisLabel"><span id="costAxis"></span></div></section>'+
 '<aside class="spot"><div class="pointHeading"></div><div class="playPicture"><video id="preview" muted loop playsinline preload="auto"></video><button class="playOverlay" id="switchPlay" aria-label="Pause preview"></button></div>'+
 '<div id="strip"></div><div id="creditLines"></div><div class="spotActions"><button id="detailLink" class="underline">Votes and details</button><button id="sourceLink" class="text">'+icon('code',18)+'View code</button></div></aside></div>'+
 '<section class="ranked"><div class="rankTitle"><h2 class="subTitle">Rankings</h2><div class="rankActions"><button type="button" class="text" id="tune" aria-controls="weights" aria-expanded="false">'+icon('tune',18)+'<span>Adjust weights</span></button><a class="text" href="#downloads" aria-label="Download data">'+icon('download',18)+'<span>Download data</span></a></div></div>'+
 '<div id="weights" hidden><div><h3>What is a saving worth?</h3><p>Add points to blind quality for halving cost or render time. Doubling loses the same points.</p></div>'+
 '<div class="weigh"><label for="priceSlider">Half the AI cost <output for="priceSlider"></output></label><input id="priceSlider" type="range" min="0" max="10" step=".5" value="'+cost+'"></div>'+
 '<div class="weigh"><label for="timeSlider">Half the render time <output for="timeSlider"></output></label><input id="timeSlider" type="range" min="0" max="10" step=".5" value="'+time+'"></div>'+
 '<div class="leadNow"><strong id="leader" aria-live="polite"></strong><button type="button" class="underline" id="resetTrade">Reset to study</button></div></div>'+
 '<div class="tableBox" tabindex="0"><table><thead></thead><tbody></tbody></table></div>'+
 '<details class="readKey"><summary>How to read the results</summary><p id="reading"></p><p>Blind scores average four AI votes per film. The all-round score subtracts four points for each doubling of AI cost and two for each doubling of render time, relative to the medians for the original 20 approaches.</p><a class="quiet" href="#method">Method and limitations</a></details></section>';
 const host=$('#plot'),video=$('#preview');
 function route(){setHash('results/'+scope+'/'+current+'/'+metric+'/'+(total?'total':'mean')+(!scope&&custom()?'/'+cost+'/'+time:''))}
 const panel=$('#weights'),toggle=$('#tune');
 function controls(open){
   panel.hidden=!!scope||!open;toggle.hidden=!!scope;
   toggle.setAttribute('aria-expanded',String(!panel.hidden));
   $('span',toggle).textContent=custom()?'Your weights':'Adjust weights';
   toggle.classList.toggle('changed',custom());
 }
 function scores(){
   if(scope)return;
   const median=field=>{
     const list=Object.values(studios).filter(s=>s.baseline).map(s=>s[field]).sort((a,b)=>a-b);
     return (list[9]+list[10])/2
   };
   const costMid=median('estimated_usd'),renderMid=median('render_seconds');
   for(const row of rows){
     const s=studios[row.k];
     row.all_round=custom()?s.quality-cost*Math.log2(s.estimated_usd/costMid)-time*Math.log2(s.render_seconds/renderMid):s.all_round;
   }
   names.all_round=custom()?'Your score':'All-round';
   for(const [id,x] of [['priceSlider',cost],['timeSlider',time]]){
     const value=x+(x===1?' point':' points');
     $('output[for="'+id+'"]').value=value;
     $('#'+id).setAttribute('aria-valuetext',value);
   }
   const top=rows.reduce((a,b)=>a.all_round>b.all_round?a:b);
   $('#leader').textContent=top.name+' leads';
   $('#resetTrade').disabled=!custom();
 }
 function rerank(){
   cost=+$('#priceSlider').value;time=+$('#timeSlider').value;
   sort='all_round';desc=true;controls(true);scores();table();route()
 }
 toggle.onclick=()=>{
   const open=panel.hidden;
   controls(open);
   if(open){sort='all_round';desc=true;table()}
 };
 panel.oninput=rerank;
 $('#resetTrade').onclick=()=>{$('#priceSlider').value=4;$('#timeSlider').value=2;rerank()};
 function table(){
   const cols=Object.keys(names).filter(k=>!scope||k!=='all_round');
   if(!scope&&custom())cols.splice(0,2,'all_round','quality');
   const body=$('.ranked tbody');
   const entries=rows.slice().sort((a,b)=>(desc?-1:1)*(a[sort]-b[sort])||a.name.localeCompare(b.name));
   $('.ranked thead').innerHTML='<tr><th scope="col">#</th><th scope="col">Version</th>'+cols.map(k=>'<th scope="col" aria-sort="'+(sort===k?desc?'descending':'ascending':'none')+'"><button data-order="'+k+'">'+names[k]+(sort===k?icon('down',15):'')+'</button></th>').join('')+'</tr>';
   body.innerHTML=entries.map((r,i)=>'<tr data-row="'+r.k+'"><td>'+(1+entries.findIndex(p=>p[sort]===r[sort]))+'</td><th scope="row"><button data-rank="'+r.k+'">'+esc(r.name)+'</button></th>'+cols.map(c=>'<td data-value="'+r[c]+'" class="'+(sort===c?'emph':'')+'">'+fmtValue(r[c],c)+'</td>').join('')+'</tr>').join('');
   mark(current);
 }
 function refresh(){
   const mean=!scope&&!total;
   $('.howSelect').hidden=!!scope;
   if(scope&&sort==='all_round')sort='quality';
   rows=keys.map(k=>{
    const src=scope?films[key(k,scope)]:studios[k];
    const d={k,name:frameName(k),quality:src.quality,all_round:src.all_round};
    for(const m in axes)d[m]=src[m]/(mean?6:1);
    d.usd=d[metric];
    return d;
   });
   front=rows.filter(p=>!rows.some(q=>q.usd<=p.usd&&q.quality>=p.quality&&(q.usd<p.usd||q.quality>p.quality))).sort((a,b)=>a.usd-b.usd);
   for(const p of rows)p.front=front.includes(p);
   xMedian=med('usd');yMedian=med('quality');
   const title=metric==='estimated_usd'?'Cost':axes[metric];
   $('#plotTitle').textContent=(mean?title+' per film':scope?title:'Total '+title[0].toLowerCase()+title.slice(1))+' vs. blind quality';
   $('.plane .count').textContent=scope?'25 versions of '+scenes[scope].title+'  ·  100 blind AI ratings':'25 approaches  ·  150 six-second films  ·  600 blind AI ratings';
   const term=metric==='estimated_usd'?axes[metric]:axes[metric].toLowerCase();
   $('#costAxis').textContent=mean?'Mean '+term+' per generation':scope?axes[metric]+' per generation':'Total '+term+' for six films';
   $('#reading').textContent='A red point has the highest quality available at that value or lower. The dotted lines mark the medians of '+fmtValue(xMedian,metric)+' and '+dec(yMedian)+' points. One generation is one finished six-second film. The mean divides all six films’ totals by six, including revisions and shared work.';
   if(scope){
     preview=scope;
     if(scope!==6)$('#reading').textContent+=' Single-scene figures exclude shared work. Use all six scenes to compare full costs.';
   }
   controls(custom()||!panel.hidden);scores();
   draw();table();
 }
 function play(){
  $('#switchPlay').innerHTML=icon(paused?'play':'pause',16);$('#switchPlay').setAttribute('aria-label',paused?'Play preview':'Pause preview');
  if(!dead&&!hold&&!paused&&visible&&!document.hidden){video.muted=true;video.play().catch(()=>{})}else video.pause();
 }
 function show(k){
   const id=key(k,preview),film=films[id],point=rows.find(p=>p.k===k);
   if(dead||!film||!point)return;
   if(video.dataset.id!==id){
    video.dataset.id=id;video.poster=thumb(id);video.src=file(id);video.setAttribute('aria-label',scenes[preview].title+' by '+short(k));play()
   }
   $('.pointHeading').innerHTML='<h2>'+esc(short(k))+'</h2><span class="quality">'+dec(point.quality)+' <small>/100</small></span><b>'+fmtValue(point[metric],metric)+'</b>';
   $('#strip').innerHTML=Object.values(scenes).map(s=>'<button data-clip="'+s.scene+'" aria-label="Preview '+esc(s.title)+'" aria-pressed="'+(s.scene===preview)+'"><img src="'+thumb(key(k,s.scene))+'" alt=""></button>').join('');
   $('#creditLines').innerHTML=[['Scene',scenes[preview].title],['Scene code',film.scene_code],['Renderer',film.pixels]].map(([a,b])=>'<div><span>'+esc(a)+'</span><b>'+esc(b)+'</b></div>').join('');
   $('#detailLink').dataset.detail=id;$('#sourceLink').dataset.source=id;
 }
 function mark(k){
   $$('.target.active,.ranked tr.active').forEach(e=>e.classList.remove('active'));
   $('[data-code="'+k+'"]',host)?.classList.add('active');
   $('[data-row="'+k+'"]')?.classList.add('active');
 }
 function choose(k,now=true){
   if(!keys.includes(k)||dead)return;
   current=k;clearTimeout(timeout);mark(k);
   if(now){show(k);route()}else timeout=setTimeout(()=>show(k),80)
 }
  function draw(){
    if (!rows.length||!host.clientWidth) return;
    previous=host.clientWidth;
    const w=previous,small=w<490,press=host.classList.contains('press'),fs=press?16:small?12:w<710?13:w>960?15:14,
      h=press?586:small?438:Math.min(555,Math.max(425,Math.round(w*.528)));
    const l=press?43:small?28:39,r=w-12,t=9,b=h-(press?37:31),pw=r-l,ph=b-t;
    Object.assign($('#costAxis').parentElement.style,{width:w+'px',boxSizing:'border-box',paddingInline:l+'px '+(w-r)+'px'});
    const low=k=>Math.min(...rows.map(p=>p[k])), high=k=>Math.max(...rows.map(p=>p[k]));
    const scale=(key,size,pad1,pad2)=>{
      const span=high(key)-low(key), rough=span/(size-1);
      const step=[.05,.1,.2,.25,.5,1,2,2.5,3,4,5,10,15,20,25,40,50,60,100,150,200,250,300,400,500,600,1000,1500,2000,2500,5000,10000,20000,50000,100000,250000,500000,1000000,2000000,5000000,1e7].find(v=>v>=rough)||rough;
      const lo=Math.max(0,low(key)-span*pad1),hi=high(key)+span*pad2;
      const ticks=[];
      for(let q=Math.ceil(lo/step);q*step<=hi+1e-9;q++)ticks.push(+(q*step).toFixed(4));
      return {lo,hi,ticks,project:v=>(v-lo)/(hi-lo)};
    };
    const cx=scale('usd',small?4:8,.066,.065),cy=scale('quality',small?6:7,.16,.137);
    const fx=v=>l+cx.project(v)*pw,fy=v=>b-cy.project(v)*ph;
    const x=fx(xMedian),y=fy(yMedian);
    const fmt=v=>(Math.round(v*10)/10).toString();
    const svg=(tag,attrs,inner='')=>'<'+tag+' '+Object.entries(attrs).map(([k,v])=>k+'="'+esc(String(v))+'"').join(' ')+'>'+inner+'</'+tag+'>';
    const text=(str,x,y,kind,anchor='start')=>svg('text',{x,y,'text-anchor':anchor,class:kind},esc(str));
    const lineTo=(x1,y1,x2,y2,kind)=>svg('line',{x1,y1,x2,y2,class:kind});
    let s=svg('rect',{x:l,y:t,width:pw,height:ph,class:'field'});
    s+=svg('rect',{x:l,y:t,width:x-l,height:y-t,class:'sweet'});
    s+=svg('rect',{x,y,width:r-x,height:b-y,class:'costly'});
    for(const a of cx.ticks){
      const u=fx(a);
      if(u>r-4||u<l+3)continue;
      if(Math.abs(u-x)>7)s+=lineTo(u,t,u,b,'guide');
      s+=text(tickFormat(a,cx.ticks),u,b+(press?27:22),'tick','middle');
    }
    for(const v of cy.ticks){
      const u=fy(v);
      if(u<t+4||u>b-3)continue;
      if(Math.abs(u-y)>7)s+=lineTo(l,u,r,u,'guide');
      s+=text(v,l-9,u+4,'tick','end');
    }
    s+=lineTo(l,b,r,b,'rule')+lineTo(l,t,l,b,'rule');
    s+=lineTo(l,y,r,y,'median')+lineTo(x,t,x,b,'median');
    coords=rows.map(d=>({...d,x:fx(d.usd),y:fy(d.quality)}));
    const poly=front.map(p=>fmt(fx(p.usd))+','+fmt(fy(p.quality))).join(' ');
    s+=svg('polyline',{points:poly,class:'edge','aria-hidden':true});
    const label=p=>small?({typescript:'TS',javascript:'JS',objc:'Obj-C',arm64:'ASM',postscript:'PS'}[p.k]||short(p.k)):short(p.k);
    const labels=placeLabels(coords,[l+1,t+2,r-1,b-1],fs,p=>{
      measure.font=(p.front?'650 ':'500 ')+fs+'px -apple-system,system-ui,sans-serif';
      return Math.ceil(measure.measureText(label(p)).width)+1;
    });
    if(!scope&&metric==='estimated_usd'&&w>=975){
      // C and Perl are almost on top of each other. Separate their callouts.
      for(const [code,n] of [['c',-1],['perl',1]]){
        const z=labels.get(code);if(!z)continue;
        const u=z.p.x+fs*1.52, v=z.p.y+n*fs*.81;
        const box={l:u-2,r:u+z.r-z.l,t:v-fs*.66,b:v+fs*.66};
        if(![...labels.values()].some(q=>!['c','perl'].includes(q.p.k)&&q.l<box.r&&q.r>box.l&&q.t<box.b&&q.b>box.t)){
          z.x=u;z.y=v+fs*.34;z.leader=true;z.target={x:u-3,y:v};
        }
      }
    }
    for(const z of labels.values()){
      if(z.leader)s+=lineTo(z.p.x,z.p.y,z.target.x,z.target.y,'leader');
      z.p.label=text(label(z.p),z.x,z.y,'direct');
    }
    // The frontier and every dot use the full-precision values, before display rounding.
    for(const p of coords.slice().sort((a,b)=>+a.front-+b.front)){
      const caption=p.name+', '+fmtValue(p.usd,metric)+', '+dec(p.quality)+' out of 100'+(p.front?', Pareto frontier':'');
      const pos={cx:p.x,cy:p.y};
      s+=svg('g',{'data-code':p.k,'data-x':p.usd,'data-y':p.quality,'data-front':p.front,class:'target'+(p.front?' best':''),tabindex:0,role:'button','aria-label':caption},
        (p.label||'')+svg('circle',{...pos,r:10,class:'halo'})+svg('circle',{...pos,r:p.front?5.55:4.65,class:'dot'}));
    }
    host.innerHTML=svg('svg',{width:w,height:h,viewBox:'0 0 '+w+' '+h,role:'group','aria-label':'Comparison with blind quality. Higher scores are better.',style:'--point-size:'+fs+'px'},s)+
      '<div id="tooltip" hidden></div>';
    host.dataset.count=front.length;
    host.dataset.cost=xMedian;host.dataset.quality=yMedian;
    mark(current);show(current);
  }
 const observer=new ResizeObserver(()=>{if(!dead&&previous!==host.clientWidth)draw()});observer.observe(host);
 const onScreen=new IntersectionObserver(([a])=>{visible=a.isIntersecting;play()});onScreen.observe(video);
 $('.leftTools').onchange=e=>{
  const s=e.target.dataset.select,v=e.target.value;
  if(s==='Reporting basis')total=v==='total';
  if(s==='Coverage'){scope=+v;preview=scope||6}
  if(s==='Horizontal axis')metric=v;
  clearTimeout(timeout);refresh();route()
 };
 const over=e=>{
  const g=e.target.closest('[data-code]');
  const k=g?.dataset.code;
  if(k&&Date.now()>highlightUntil&&k!==current)choose(k,false);
 };
 host.addEventListener('pointerover',e=>{if(e.pointerType==='mouse')over(e)});
 host.addEventListener('focusin',over);
 host.addEventListener('click',e=>{
  const target=e.target.closest('[data-code]');if(!target)return;
  choose(target.dataset.code);highlightUntil=Date.now()+340;
  if(window.innerWidth<730)detail(key(current,preview))
 });
 host.onkeydown=e=>{if(['Enter',' '].includes(e.key)){e.preventDefault();choose(e.target.closest('[data-code]')?.dataset.code);detail(key(current,preview))}};
 $('#strip').onclick=e=>{
   const b=e.target.closest('[data-clip]');if(!b)return;
   preview=+b.dataset.clip;
   if(scope){scope=preview;$('.scopeSelect select').value=String(scope);refresh();route()}else show(current);
 };
 $('.playPicture').onclick=()=>{paused=!paused;play()};
 $('#front').onclick=e=>{const off=host.classList.toggle('off');e.currentTarget.setAttribute('aria-pressed',String(!off))};
 $('.ranked').onclick=e=>{
  const col=e.target.closest('[data-order]'),row=e.target.closest('tr[data-row]');
  if(col){
   const k=col.dataset.order;desc=k===sort?!desc:true;sort=k;table();$('[data-order="'+k+'"]').focus({preventScroll:true})
  }
  if(row){choose(row.dataset.row);detail(key(current,preview))}
 };
 refresh();
 return {suspend(){hold=true;play()},resume(){hold=false;play()},destroy(){dead=true;observer.disconnect();onScreen.disconnect();clearTimeout(timeout);video.pause()}};
}
