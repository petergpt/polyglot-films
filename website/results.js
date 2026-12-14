'use strict';
function resultsView(n,studio,entry,view,...params){
 const [costWeight,timeWeight]=params[0]==='code'?[]:params;
 const previewId=args=>args.includes('code')&&scenes[args[args.indexOf('code')+1]]?.scene;
 const inner=$('#analysis');
 const points=(x,fallback)=>/^(?:[0-9]|10)(?:\.5)?$/.test(x)&&+x<=10?+x:fallback;
 let cost=points(costWeight,4),time=points(timeWeight,2);
 const custom=()=>cost!==4||time!==2;
 let scope=scenes[+n]?+n:0, current=keys.includes(studio)?studio:'rust',preview=scope||previewId(params)||6;
 let sort='quality',desc=true,metric=['estimated_usd','render_seconds','artist_seconds','lines','tokens'].includes(entry)?entry:'estimated_usd',total=view==='total',highlightUntil=0;
 let token=0,lastMetric=metric;
 let rows=[],front=[],coords=[],xMedian,yMedian,previous=-1,dead=false,paused=reduce,hold=false,visible=true,timeout=0;
 if(!scope&&custom())sort='all_round';
 const measure=document.createElement('canvas').getContext('2d');
 const short=frameName,names={quality:'Quality',estimated_usd:'AI cost',render_seconds:'Render',artist_seconds:'AI time',lines:'Lines',tokens:'Tokens',all_round:'All-round'};
 const axes={estimated_usd:'AI cost',render_seconds:'Render time',artist_seconds:'AI authoring time',lines:'Lines of code',tokens:'Tokens'};
 const tabs=['AI cost','Render time','AI time','Lines','Tokens'];
 const format={quality:dec,all_round:dec,estimated_usd:usd,
   lines:n=>scope||total?num(n):n.toLocaleString('en-US',{minimumFractionDigits:1,maximumFractionDigits:1}),
   artist_seconds:duration,render_seconds:n=>n<120?n.toFixed(1)+'s':duration(n),tokens:millions};
 const fmtValue=(v,k)=>format[k](v);
 const tickFormat=(v,ticks)=>metric==='tokens'?+(v/1e6).toFixed(3)+'M':metric==='estimated_usd'?'$'+(ticks.some(x=>!Number.isInteger(x))?v.toFixed(2):v):metric.endsWith('_seconds')?duration(v):v>=1000?+(v/1000).toFixed(2)+'k':v;
 const med=k=>rows.map(t=>t[k]).sort((a,b)=>a-b)[12];
 inner.innerHTML='<div class="plotTools"><div class="leftTools" role="group" aria-label="Horizontal axis">'+
  Object.keys(axes).map((m,i)=>'<button type="button" data-axis="'+m+'" title="'+axes[m]+'">'+tabs[i]+'</button>').join('')+'</div>'+
  select('Coverage',[[0,'All six scenes'],...[6,1,2,3,4,5].map(j=>[j,scenes[j].title]),['total','Six-film totals']],scope||(+total?'total':0),'scopeSelect')+'</div>'+
 '<div id="study"><section class="plane"><h1 id="plotTitle"><span id="measured"></span> vs. <span class="judged">blind quality <small>(AI judge)</small></span></h1><div class="axes"><span class="scaleLabel">Score <small>/ 100</small></span><div class="count"></div><div class="frontier"><button id="front" aria-pressed="true" title="Toggle the best score available at each value"><i></i>Pareto frontier</button><a id="watchFront" aria-label="Play the cost frontier film, 22.5 seconds" title="Play the cost frontier film · 22.5s" href="#cinema/pareto">'+icon('play',13)+'</a></div></div><div id="plot"></div><div class="axisLabel"><span id="costAxis"></span></div></section>'+
 '<aside class="spot"><div class="pointHeading"></div><div class="playPicture"><video id="preview" muted loop playsinline preload="auto"></video><button class="playOverlay" id="switchPlay" aria-label="Pause preview"></button></div>'+
 '<div id="strip"></div><div class="spotActions"><b id="sceneTitle"></b><button id="toCompare" class="text">Compare '+icon('next',15)+'</button><button id="detailLink" class="text">Ratings</button><button id="sourceLink" class="text">'+icon('code',18)+'Code</button></div><div id="creditLines"></div><section id="resultSource" hidden></section></aside></div>'+
 '<section class="ranked"><div class="rankTitle"><h2 class="subTitle">Rankings</h2><div class="rankActions"><button type="button" class="text" id="tune" aria-controls="weights" aria-expanded="false">'+icon('tune',18)+'<span>Weights</span></button><a class="text" href="#downloads" aria-label="Download data">'+icon('download',18)+'<span>Data</span></a></div></div>'+
 '<div id="weights" hidden><div><h3>What is a saving worth?</h3><p>Add points to blind quality for halving cost or render time. Doubling loses the same points.</p></div>'+
 '<div class="weigh"><label for="priceSlider">Half the AI cost <output for="priceSlider"></output></label><input id="priceSlider" type="range" min="0" max="10" step=".5" value="'+cost+'"></div>'+
 '<div class="weigh"><label for="timeSlider">Half the render time <output for="timeSlider"></output></label><input id="timeSlider" type="range" min="0" max="10" step=".5" value="'+time+'"></div>'+
 '<div class="leadNow"><strong id="leader" aria-live="polite"></strong><button type="button" class="underline" id="resetTrade">Reset to study</button></div></div>'+
 '<div class="tableBox" tabindex="0"><table><thead></thead><tbody></tbody></table></div>'+
 '<details class="readKey"><summary>How to read the results</summary><p id="reading"></p><p>Blind scores average four AI votes per film. The all-round score subtracts four points for each doubling of AI cost and two for each doubling of render time, relative to the medians for the original 20 approaches.</p><a class="quiet" href="#method">Method and limitations</a></details></section>';
 const code=sourceToggle($('#sourceLink'),$('#resultSource'),()=>route());
 const host=$('#plot'),video=$('#preview');
 const url=()=>'results/'+scope+'/'+current+'/'+metric+'/'+(total?'total':'mean')+(!scope&&custom()?'/'+cost+'/'+time:'')+(code.open?'/code'+(scope?'':'/'+preview):'');
 const route=()=>setHash(url());
 const source=k=>scope?films[key(k,scope)]:studios[k];
 const divisor=()=>scope||total?1:6;
 const tokenSummary='Input + output, including cache reads and writes';
 function usageButton(k){
   const record=source(k),n=divisor(),value=millions(record.tokens/n);
   return '<button class="tokenLink" type="button" data-usage="'+k+'" title="'+esc(tokenHint(record,n))+'" aria-label="'+esc(short(k)+' · '+value+' tokens · Show breakdown')+'">'+esc(value)+'</button>';
 }
 inner.addEventListener('click',e=>{
   const b=e.target.closest('[data-usage]');
   if(!b)return;
   const k=b.dataset.usage,all=k==='all';
   const group=all?keys.map(source):[source(k)];
   const heading=all?'Token use across 25 versions':short(k)+' · Token use';
   const basis=scope?scenes[scope].title+(scope===6?'':' · excludes shared work'):
     all?'All 150 films, including shared work':(total?'Six films':'Mean per film')+(studios[k].shared_tokens?', including shared work':'');
   showUsage(heading,group,all?1:divisor(),basis);
 });
 const panel=$('#weights'),toggle=$('#tune');
 function controls(open){
   panel.hidden=!!scope||!open;toggle.hidden=!!scope;
   toggle.setAttribute('aria-expanded',String(!panel.hidden));
   $('span',toggle).textContent=custom()?'Your weights':'All-round';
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
   if(open){sort='all_round';desc=true}else if(sort==='all_round'&&!custom()){sort='quality';desc=true}table()
 };
 panel.oninput=rerank;
 $('#resetTrade').onclick=()=>{$('#priceSlider').value=4;$('#timeSlider').value=2;rerank()};
 const narrow=matchMedia('(max-width: 799px)');
 let lastColumn=metric;
 function onWidth(){if(!dead)table()}
 narrow.addEventListener('change',onWidth);
 function table(){
   const offered=Object.keys(axes);
   const weighted=!scope&&(custom()||!panel.hidden);
   if(weighted)offered.push('all_round');
   if(!weighted&&sort==='all_round')sort='quality';
   if(sort!=='quality')lastColumn=sort;
   if(!offered.includes(lastColumn))lastColumn=metric;
   const cols=narrow.matches?['quality',lastColumn]:['quality',...Object.keys(axes)];
   if(!narrow.matches&&weighted)cols.unshift('all_round');
   function header(k){
     const active=sort===k;
     const order=active?desc?'descending':'ascending':'none';
     const label=names[k],tip='Sort '+label+' '+(active&&desc?'low to high':'high to low');
     const tag='<th scope="col" aria-sort="'+order+'">';
     const control='<button type="button" data-order="'+k+'" aria-label="'+tip+'" title="'+tip+'">';
     if(!narrow.matches||k==='quality')return tag+control+label+(active?icon('down',15):'')+'</button></th>';
     const menu=select('Ranking measure',offered.map(o=>[o,names[o]]),k,'rankPick');
     return tag+'<div class="rankField">'+menu+control+icon(active?'order':'bothWays',16)+'</button></div></th>';
   }
   const body=$('.ranked tbody');
   const entries=rows.slice().sort((a,b)=>(desc?-1:1)*(a[sort]-b[sort])||a.name.localeCompare(b.name));
   $('.ranked thead').innerHTML='<tr><th scope="col">#</th><th scope="col">Version</th>'+cols.map(header).join('')+'</tr>';
   body.innerHTML=entries.map((r,i)=>'<tr data-row="'+r.k+'"><td>'+(1+entries.findIndex(p=>p[sort]===r[sort]))+'</td><th scope="row"><button data-rank="'+r.k+'">'+esc(r.name)+'</button></th>'+cols.map(c=>'<td data-value="'+r[c]+'" class="'+(sort===c?'emph':'')+'">'+(c==='tokens'?usageButton(r.k):fmtValue(r[c],c))+'</td>').join('')+'</tr>').join('');
   mark(current);checkFit();
   if(lastMetric!==metric){$('.tableBox').scrollLeft=0;lastMetric=metric}
 }
 function checkFit(){
   const table=$('.tableBox');
   table.classList.toggle('fits',table.scrollWidth<=table.clientWidth+1);
 }
 function refresh(){
   const mean=!scope&&!total;
   $('.scopeSelect select').value=scope?String(scope):total?'total':'0';
   for(const b of $$('[data-axis]'))b.setAttribute('aria-pressed',String(b.dataset.axis===metric));
   const filmChapters={estimated_usd:'pareto',render_seconds:'explainer/3',artist_seconds:'explainer/4',lines:'explainer/5'};
   const watch=$('#watchFront');
   watch.hidden=!!scope||!filmChapters[metric];
   if(!watch.hidden){
     watch.href='#cinema/'+filmChapters[metric];
     watch.title=metric==='estimated_usd'?'Play the cost frontier film · 22.5s':'Watch the '+axes[metric].toLowerCase()+' chapter';
     watch.setAttribute('aria-label',watch.title);
   }
   const switcher=$('#plotScene');
   if(switcher)switcher.href=switcher.href.replace(/\/(estimated_usd|lines|render_seconds|artist_seconds|tokens)\//,'/'+metric+'/');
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
   const title=metric==='estimated_usd'?'Cost':metric==='artist_seconds'?'Authoring time':metric==='lines'?'Lines of code':axes[metric];
   $('#measured').textContent=mean?title+' per film':scope?title:'Total '+title[0].toLowerCase()+title.slice(1);
   const sample=scope?'25 versions of '+scenes[scope].title+' · 100 ratings':'25 languages and tools · 150 films · 600 ratings';
   const count=$('.plane .count');
   count.title=metric==='tokens'?tokenSummary:sample;
   count.innerHTML=metric==='tokens'?'<button class="tokenHelp" data-usage="all" type="button" aria-label="Show token breakdown for all versions">Token breakdown '+icon('info',15)+'</button>':
     scope?'<span>'+esc(scenes[scope].title)+' · 25 versions</span>':'<span>25 languages and tools · 150 films</span>';
   const term=metric==='artist_seconds'||metric==='estimated_usd'?axes[metric]:axes[metric].toLowerCase();
   $('#costAxis').textContent=mean?'Mean '+term+' per generation':scope?axes[metric]+' per generation':'Total '+term+' for six films';
   if(metric==='render_seconds')$('#costAxis').textContent+=' · log scale';
   $('#reading').textContent=sample+'. Each red point scores higher than every option to its left. The dotted lines mark the medians of '+fmtValue(xMedian,metric)+' and '+dec(yMedian)+' points. One generation is one finished six-second film. The mean divides all six films’ totals by six, including revisions and shared work.';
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
 function show(k,explicit=false){
   const id=key(k,preview),film=films[id],point=rows.find(p=>p.k===k);
   if(dead||!film||!point)return;
   if(video.dataset.id!==id){
    video.dataset.id=id;video.poster=thumb(id);video.src=file(id);video.setAttribute('aria-label',scenes[preview].title+' by '+short(k));play()
   }
   const tally=scope?'This film':total?'Six films':'Six-film mean';
   $('.pointHeading').innerHTML=select('Preview version',keys.map(a=>[a,short(a)]),k,'filmPick')+'<small class="basis" title="'+tally+'"><span>'+tally+'</span><span class="condensed">'+(scope?'':total?'Total':'Mean')+'</span></small><span class="quality" title="Blind quality (AI judge)">'+dec(point.quality)+' <small>/100</small></span><b title="'+tally+' · '+axes[metric]+'">'+fmtValue(point[metric],metric)+'</b>';
   if(metric==='tokens')$('.pointHeading b').innerHTML=usageButton(k);
   $('#strip').innerHTML=[6,1,2,3,4,5].map(n=>scenes[n]).map(s=>'<button data-clip="'+s.scene+'" aria-label="Preview '+esc(s.title)+'" aria-pressed="'+(s.scene===preview)+'"><img src="'+thumb(key(k,s.scene))+'" alt=""></button>').join('');
   $('#sceneTitle').textContent=scenes[preview].title;
   const credit=esc(codeCredit(film));
   $('#creditLines').innerHTML=rendererCredit(id)+'<small title="'+credit+'" aria-label="'+credit+'">'+esc(codeCredit(film,true))+'</small>';
   $('#toCompare').title='Compare '+short(k)+' with another version';
   $('#detailLink').dataset.detail=id;code.select(id,explicit);
 }
 function mark(k){
   $$('.target.active,.ranked tr.active').forEach(e=>e.classList.remove('active'));
   $('[data-code="'+k+'"]',host)?.classList.add('active');
   $('[data-row="'+k+'"]')?.classList.add('active');
 }
 function choose(k,now=true){
   if(!keys.includes(k)||dead||(!now&&(hold||code.open)))return;
   clearTimeout(timeout);
   const commit=()=>{current=k;mark(k);show(k,now);if(now)route()};
   if(now)commit();else timeout=setTimeout(commit,120)
 }
  function draw(press=false){
    if(!rows.length||(!host.clientWidth&&!press))return;
    if(!press)previous=host.clientWidth;
    const w=press?1120:previous,small=w<490,fs=press?16:small?12:w<710?13:w>960?15:14;
    const paired=innerWidth>=796&&innerWidth<1152;
    const h=press?586:paired?Math.round(300+w*.35):
      small&&innerWidth<=530?Math.min(366,Math.max(335,Math.round(310+w*.105))):small?415:Math.min(555,Math.max(425,Math.round(w*.528)));
    const l=press?43:small?28:39,r=w-12,t=9,b=h-(press?37:31),pw=r-l,ph=b-t;
    if(!press)Object.assign($('#costAxis').parentElement.style,{width:w+'px',boxSizing:'border-box',paddingInline:l+'px '+(w-r)+'px'});
    const low=k=>Math.min(...rows.map(p=>p[k])), high=k=>Math.max(...rows.map(p=>p[k]));
    const scale=(key,size,pad1,pad2)=>{
      const span=high(key)-low(key), rough=span/(size-1);
      const intervals=key==='usd'&&metric==='artist_seconds'?
        [1,2,3,4,5,6,8,10,12,15,20,30,40,60,90,120].map(minutes=>minutes*60):
        [.05,.1,.2,.25,.5,1,2,2.5,3,4,5,10,15,20,25,40,50,60,100,150,200,250,300,400,500,600,1000,1500,2000,2500,5000,10000,20000,50000,100000,250000,500000,1000000,2000000,5000000,1e7];
      const step=intervals.find(v=>v>=rough)||rough;
      const lo=Math.max(0,low(key)-span*pad1),hi=high(key)+span*pad2;
      const ticks=[];
      for(let q=Math.ceil(lo/step);q*step<=hi+1e-9;q++)ticks.push(+(q*step).toFixed(4));
      return {lo,hi,ticks,project:v=>(v-lo)/(hi-lo)};
    };
    function logScale(){
      const a=Math.log2(low('usd')),z=Math.log2(high('usd')),pad=(z-a)*.075;
      const lo=a-pad,hi=z+pad;
      const anchor=15;
      const skip=Math.max(1,Math.ceil((hi-lo)/(small?5:9)));
      const ticks=[];
      for(let i=Math.ceil(lo-Math.log2(anchor));i<=hi-Math.log2(anchor);i+=skip)ticks.push(anchor*2**i);
      return {lo,hi,ticks,project:v=>(Math.log2(v)-lo)/(hi-lo)};
    }
    const cx=metric==='render_seconds'?logScale():scale('usd',small?4:8,.066,.065),cy=scale('quality',small?6:7,.16,.137);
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
      if(u>r-8||u<l+6)continue;
      if(Math.abs(u-x)>7)s+=lineTo(u,t,u,b,'guide');
      const label=metric.endsWith('_seconds')?(a>=60?a/60+'m':a+'s'):tickFormat(a,cx.ticks);
      s+=text(label,u,b+(press?27:22),'tick','middle');
    }
    for(const v of cy.ticks){
      const u=fy(v);
      if(u<t+4||u>b-3)continue;
      if(Math.abs(u-y)>7)s+=lineTo(l,u,r,u,'guide');
      s+=text(v,l-9,u+4,'tick','end');
    }
    s+=lineTo(l,b,r,b,'rule')+lineTo(l,t,l,b,'rule');
    s+=lineTo(l,y,r,y,'median')+lineTo(x,t,x,b,'median');
    const prior=new Map(coords.map(p=>[p.k,p]));
    const projected=rows.map(d=>({...d,x:fx(d.usd),y:fy(d.quality)}));
    const poly=front.map(p=>fmt(fx(p.usd))+','+fmt(fy(p.quality))).join(' ');
    s+=svg('polyline',{points:poly,class:'edge','aria-hidden':true});
    const label=p=>small?({typescript:'TS',javascript:'JS',objc:'Obj-C',arm64:'ASM',postscript:'PS'}[p.k]||short(p.k)):short(p.k);
    const labels=placeLabels(projected,[l+1,t+2,r-1,b-1],fs,p=>{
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
    for(const p of projected.slice().sort((a,b)=>+a.front-+b.front)){
      const caption=p.name+', '+fmtValue(p.usd,metric)+', '+dec(p.quality)+' out of 100'+(p.front?', Pareto frontier':'');
      const pos={cx:p.x,cy:p.y};
      s+=svg('g',{'data-code':p.k,'data-x':p.usd,'data-y':p.quality,'data-front':p.front,class:'target'+(p.front?' best':''),tabindex:0,role:'button','aria-label':caption},
        (p.label||'')+svg('circle',{...pos,r:10,class:'halo'})+svg('circle',{...pos,r:p.front?5.55:4.65,class:'dot'}));
    }
    if(press)return s;
    coords=projected;
    host.innerHTML=svg('svg',{width:w,height:h,viewBox:'0 0 '+w+' '+h,role:'group','aria-label':'Comparison with blind quality (AI judge). Higher scores are better.',style:'--point-size:'+fs+'px'},s)+
      '<div id="tooltip" hidden></div>';
    host.dataset.count=front.length;
    host.dataset.cost=xMedian;host.dataset.quality=yMedian;
    mark(current);show(current);
    if(!reduce&&token&&prior.size){
      for(const g of $$('[data-code]',host)){
        const from=prior.get(g.dataset.code),to=coords.find(p=>p.k===g.dataset.code);
        if(!from||!to)continue;
        const dx=from.x-to.x,dy=from.y-to.y;
        for(const dot of $$('circle',g))dot.animate([{transform:'translate('+dx+'px,'+dy+'px)'},{transform:'translate(0,0)'}],{duration:355,easing:'cubic-bezier(.25,.65,.25,1)'});
      }
      const label=$$('.direct,.leader,.edge',host);
      for(const el of label)el.animate([{opacity:0},{opacity:0,offset:.43},{opacity:1}],{duration:420});
      highlightUntil=Date.now()+430;
    }
    token=0;
  }
 // The export repeats the layout at print width, so small devices get full names too.
 function exportChart(link){
   const id=({estimated_usd:'cost',render_seconds:'render-time',artist_seconds:'authoring-time',lines:'code-length',tokens:'tokens'})[metric];
   const tag=scope?scenes[scope].slug:total?'total':'mean';
   const title=$('#plotTitle').textContent;
   const metricTitle=$('#measured').textContent+' vs. blind quality';
   const subtitle=metric==='tokens'?(scope?scenes[scope].title+'  ·  ':'25 languages and tools  ·  ')+tokenSummary:scope?scenes[scope].title+'  ·  25 versions  ·  100 blind AI ratings':'25 languages and tools  ·  150 films  ·  600 blind AI ratings';
   const legend=!host.classList.contains('off');
   const style=[
    'text{font-family:-apple-system,system-ui,sans-serif;fill:#142425}',
    '.axis{font-size:19px;font-weight:600}.label{font-size:18px;fill:#546462}',
    '.tick{font-size:16px;fill:#506360}.field{fill:#fffefb}.sweet{fill:#e8f3ed}.costly{fill:#fbf1e8}',
    '.rule{stroke:#a6b1aa}.guide{stroke:#99a59d;opacity:.23}.leader{stroke:#78918b}',
    '.median{stroke:#80918b;stroke-dasharray:5 6;stroke-width:1.3;opacity:.75}',
    '.halo{fill:none}.dot{fill:#547673;stroke:#fffefa;stroke-width:1.7}',
    '.edge{fill:none;stroke:#c73d1a;stroke-width:2.7;stroke-linejoin:round}',
    '.direct{font-size:16px;font-weight:500;fill:#213d3c;paint-order:stroke;stroke:#fffefa;stroke-linejoin:round;stroke-width:4}',
    legend?'.best .dot{fill:#c73d1a}.best .direct{fill:#ab2f14;font-weight:650}':'.edge{stroke:none}'
   ].join('');
   const svg='<svg width="2400" height="1600" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 800"><style>'+style+'</style>'+
    '<rect width="1200" height="800" fill="#faf9f5"/>'+
    '<text x="40" y="66" style="font-family:Georgia,serif;font-size:48px;letter-spacing:-1.5px">'+esc(metricTitle)+' <tspan font-size="32" fill="#566764">(AI judge)</tspan></text>'+
    '<text x="42" y="101" class="label">'+esc(subtitle)+'</text>'+
    '<text x="42" y="147" class="axis">Score <tspan font-weight="400" fill="#566764"> / 100</tspan></text>'+
    (legend?'<path d="M953 141h38" stroke="#c73d1a" stroke-width="2.7"/><circle cx="972" cy="141" r="6" fill="#c73d1a"/><text x="1003" y="147" class="axis" style="fill:#ab3518">Pareto frontier</text>':'')+
    '<g transform="translate(40 158)">'+draw(true)+'</g>'+
    '<text x="615.5" y="772" text-anchor="middle" class="axis">'+esc($('#costAxis').textContent)+'</text></svg>';
   let source=URL.createObjectURL(new Blob([svg],{type:'image/svg+xml;charset=utf-8'}));
   const base='polyglot-'+id+'-'+tag,art=new Image();
   const mode=$('span',link);
   $('b',link).textContent=title;
   link.href=source;link.download=base+'.svg';mode.textContent='Current chart · SVG';
   art.onload=()=>{
     const surface=document.createElement('canvas');
     surface.width=2400;surface.height=1600;
     const context=surface.getContext('2d');
     context.drawImage(art,0,0);
     surface.toBlob(blob=>{
       if(!blob||!link.isConnected)return;
       URL.revokeObjectURL(source);source=URL.createObjectURL(blob);
       link.href=source;link.download=base+'.png';mode.textContent='Current chart · PNG · 2400 × 1600';
     });
   };
   art.src=source;
   return ()=>{art.onload=null;URL.revokeObjectURL(source)};
 }
 $('.ranked tbody').addEventListener('pointerover',e=>{
   if(hold||code.open||Date.now()<highlightUntil||e.pointerType!=='mouse'||innerWidth<1152||innerHeight<620)return;
   const tr=e.target.closest('[data-row]');if(!tr||tr.contains(e.relatedTarget))return;
   choose(tr.dataset.row,false);
 });
 const spot=$('.spot');
 const observer=new ResizeObserver(changes=>{
   if(dead)return;
   if(previous!==host.clientWidth)draw();
   if(changes.some(c=>c.target===spot))spot.style.setProperty('--previewHeight',spot.offsetHeight+'px');
   checkFit();
 });
 for(const element of [host,$('.tableBox'),spot])observer.observe(element);
 const onScreen=new IntersectionObserver(([a])=>{visible=a.isIntersecting;play()});onScreen.observe(video);
 $('.scopeSelect select').onchange=e=>{
   const v=e.target.value;total=v==='total';scope=total?0:+v;
   preview=scope||preview;clearTimeout(timeout);token++;refresh();route();
 };
 $('.pointHeading').onchange=e=>{choose(e.target.value);highlightUntil=Date.now()+360};
 $('.leftTools').onclick=e=>{
   const b=e.target.closest('[data-axis]');if(!b||b.dataset.axis===metric)return;
   metric=b.dataset.axis;
   lastColumn=metric;
   if(narrow.matches&&sort!=='quality'&&sort!=='all_round')sort=metric;
   clearTimeout(timeout);token++;refresh();route()
 };
 const over=e=>{
  const g=e.target.closest('[data-code]');
  const k=g?.dataset.code;
  if(k)clearTimeout(timeout);
  if(k&&Date.now()>highlightUntil&&k!==current)choose(k,false);
 };
 host.addEventListener('pointerover',e=>{if(e.pointerType==='mouse')over(e)});
 host.addEventListener('focusin',e=>{if(e.target.matches(':focus-visible'))choose(e.target.dataset.code,false)});
 host.addEventListener('click',e=>{
  const target=e.target.closest('[data-code]');if(!target)return;
  choose(target.dataset.code);highlightUntil=Date.now()+550;
  if(window.innerWidth<796){
    const dest=spot.getBoundingClientRect();
    const shift=Math.min(dest.top-$('.mast').offsetHeight-10,dest.bottom-innerHeight+12);
    if(shift>0)window.scrollBy({top:shift,behavior:reduce?'instant':'smooth'});
  }
 });
 host.onkeydown=e=>{if(['Enter',' '].includes(e.key)){e.preventDefault();choose(e.target.closest('[data-code]')?.dataset.code)}};
 $('#strip').onclick=e=>{
   const b=e.target.closest('[data-clip]');if(!b)return;
   preview=+b.dataset.clip;
   if(scope){scope=preview;$('.scopeSelect select').value=String(scope);token++;refresh();route()}else{show(current);if(code.open)route()}
 };
 $('.playPicture').onclick=()=>{paused=!paused;play()};
 $('#front').onclick=e=>{const off=host.classList.toggle('off');e.currentTarget.setAttribute('aria-pressed',String(!off))};
 $('.ranked thead').onchange=e=>{
   if(!e.target.matches('.rankPick select'))return;
   sort=e.target.value;desc=true;
   if(sort!=='all_round'){
     metric=sort;clearTimeout(timeout);token++;refresh();route()
   }else table();
   $('.rankPick select')?.focus({preventScroll:true})
 };
 $('.ranked').onclick=e=>{
  if(e.target.closest('[data-usage]'))return;
  const col=e.target.closest('[data-order]'),row=e.target.closest('tr[data-row]');
  if(col){
   const k=col.dataset.order;desc=k===sort?!desc:true;sort=k;table();$('[data-order="'+k+'"]').focus({preventScroll:true})
  }
  if(row){
   choose(row.dataset.row);
   const bounds=spot.getBoundingClientRect();
   if(bounds.top<$('.mast').offsetHeight-15||bounds.top>innerHeight*.55)
    spot.scrollIntoView({block:'start',behavior:reduce?'instant':'smooth'});
  }
 };
 refresh();
 if(params.includes('code'))code.restore(true);
 function restore(n,studio,entry,view,...settings){
   const [price,seconds]=settings[0]==='code'?[]:settings;
   clearTimeout(timeout);scope=scenes[+n]?+n:0;
   preview=scope||previewId(settings)||6;total=view==='total'&&!scope;
   if(keys.includes(studio))current=studio;
   metric=Object.hasOwn(axes,entry)?entry:'estimated_usd';
   cost=points(price,4);time=points(seconds,2);
   $('#priceSlider').value=cost;$('#timeSlider').value=time;
   lastColumn=metric;
   sort=custom()?'all_round':'quality';desc=true;
   controls(custom());refresh();code.restore(settings.includes('code'));
 }
 return {url,restore,exportChart,selection(){return {current,preview,metric}},key(e){
   if(e.key===' '&&visible){e.preventDefault();paused=!paused;play()}
 },suspend(){clearTimeout(timeout);hold=true;play()},resume(){hold=false;highlightUntil=Date.now()+340;play()},destroy(){dead=true;narrow.removeEventListener('change',onWidth);observer.disconnect();onScreen.disconnect();clearTimeout(timeout);video.pause()}};
}
