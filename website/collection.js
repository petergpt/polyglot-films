'use strict';
function galleryView(filter){
 const inner=$('#originals');
 const all=Object.values(gallery).sort((a,b)=>a.number-b.number);
 const artists=keys.filter(k=>all.some(f=>f.studio===k));
 const measures={estimated_usd:['AI cost',usd],lines:['Lines',num],tokens:['Tokens',num],render_seconds:['Render',duration],artist_seconds:['AI work',duration]};
 let who=artists.includes(filter)?filter:'',metric='',query='',down=true,active=null,atWall=filter==='wall',playing=!reduce,stopped=false;
 inner.innerHTML='<div class="galleryTitle"><h2 class="subTitle">300 originals</h2><button class="text" id="wallOpen">'+icon('wall',18)+'Play all</button></div>'+
 '<div id="wallView" hidden></div><div id="shelves"><div class="filterBar"><label class="search">'+icon('search',19)+'<input type="search" placeholder="Search the originals" aria-label="Search the originals"></label>'+
 select('Language',[['','All languages'],...artists.map(k=>[k,frameName(k)])],who,'who')+
 '<div class="sortGallery">'+select('Sort gallery',[['','Original order'],...Object.keys(measures).map(k=>[k,measures[k][0]])],metric,'costPick')+
 '<button class="direction" hidden></button></div><output id="matches" aria-live="polite"></output></div>'+
 '<div class="tally" hidden></div><div class="shelf"></div><button class="everything" hidden>Clear filters</button>'+
 '</div>';
 const shelf=$('.shelf'),stage=$('#wallView'),direction=$('.direction'),tally=$('.tally');
 function stop(){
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
 function render(){
   stop();
   const set=all.filter(f=>(!who||f.studio===who)&&
    (!query||[f.title,f.technique,f.description,f.subject,f.topics,frameName(f.studio),f.loop?'loop':''].join(' ').toLowerCase().includes(query)));
   if(metric)set.sort((a,b)=>(a[metric]-b[metric])*(down?-1:1)||a.number-b.number);
   $('#matches').textContent=(!query&&!who)||(who&&set.length)?'':set.length+(set.length===1?' film':' films');
   direction.hidden=!metric;
   direction.innerHTML=(down?'High to low':'Low to high');
   $('.everything').hidden=!!set.length;
   tally.hidden=!who||!set.length;
   if(!tally.hidden)tally.innerHTML='<b>'+esc(frameName(who))+'</b><span>'+set.length+(set.length===1?' film':' films')+'</span>'+
     Object.entries(measures).map(([k,[name,fmt]])=>'<span>'+name+' <b>'+fmt(set.reduce((v,f)=>v+f[k],0))+'</b></span>').join('');
   shelf.innerHTML=set.length?set.map(f=>'<button class="tile" data-detail="'+f.id+'"><span class="art"><img width="576" height="324" alt="" loading="lazy" decoding="async" src="'+thumb(f.id)+'"></span>'+
     '<span class="titleLine"><b>'+esc(f.title)+'</b>'+(metric?'<span>'+measures[metric][1](f[metric])+'</span>':'')+'</span><small>'+esc(frameName(f.studio))+'</small></button>').join(''):'<p class="empty">No films match those filters.</p>';
 }
 function toggleWall(){
   $('#shelves').hidden=atWall;stage.hidden=!atWall;
   const button=$('#wallOpen');button.innerHTML=atWall?icon('search',18)+'Browse films':icon('wall',18)+'Play all';
   if(!atWall){stage.replaceChildren();render();return}
   stop();
   const {keys:tiles,cols,rows}=data.mosaic;
   stage.innerHTML='<div class="wallCrop" tabindex="0" role="group" aria-label="300 films. Use the arrow keys to move, then Enter to open the selected film."><div class="mosaic"><video src="'+media+'wall/mosaic.mp4" poster="'+media+'wall/mosaic.jpg" muted playsinline loop></video><div id="cursor" hidden></div></div></div><div class="wallCaption"><button id="mosaicPause" class="round"></button><button id="wallFilm" disabled>Choose a film to see it up close</button></div>';
   const v=$('video',stage),mat=$('.mosaic'),p=$('#cursor'),read=$('#wallFilm'),container=$('.wallCrop');
   let i=-1;
   function mark(j,scroll=false){
    i=Math.max(0,Math.min(tiles.length-1,j));const f=gallery['g-'+tiles[i]];
    p.hidden=false;p.style.cssText='top:'+100*Math.floor(i/cols)/rows+'%;left:'+100*(i%cols)/cols+'%;width:'+100/cols+'%;height:'+100/rows+'%';
    read.disabled=false;read.textContent=f.title+' · '+frameName(f.studio);read.dataset.detail=f.id;
    if(scroll)p.scrollIntoView({block:'nearest',inline:'nearest'})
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
   function transport(){
    const b=$('#mosaicPause');b.innerHTML=icon(playing?'pause':'play',18);b.setAttribute('aria-label',playing?'Pause':'Play');
    if(playing&&!stopped&&inView)v.play().catch(()=>{});else v.pause();
   }
   $('#mosaicPause').onclick=()=>{playing=!playing;transport()};transport();
 }
 let inView=false;
 const observer=new IntersectionObserver(([entry])=>{
    inView=entry.isIntersecting;
    const v=$('video',stage);
    if(v&&inView&&playing&&!stopped)v.play().catch(()=>{});else v?.pause();
 });
 observer.observe(stage);
 function restore(filter){
   who=artists.includes(filter)?filter:'';
   query=search.value=metric='';
   $('.who select').value=who;$('.costPick select').value='';
   atWall=filter==='wall';toggleWall();
 }
 $('#wallOpen').onclick=()=>{atWall=!atWall;toggleWall();setHash(atWall?'gallery/wall':'gallery')};
 const search=$('.search input');
 search.oninput=()=>{query=search.value.trim().toLowerCase();render()};
 $('.filterBar').onchange=e=>{
   const c=e.target.dataset.select,val=e.target.value;
   if(c==='Language'){who=val;setHash('gallery'+(who?'/'+who:''))}
   if(c==='Sort gallery'){metric=val;down=true}
   if(c){render()}
 };
 direction.onclick=()=>{down=!down;render()};
 $('.everything').onclick=()=>{query=who=metric=search.value='';$$('.filterBar select').forEach(s=>s.selectedIndex=0);setHash('gallery');render()};
 let timer=0;
 shelf.onpointerover=e=>{
   const t=e.target.closest('.tile');if(!t||e.pointerType!=='mouse'||t.contains(e.relatedTarget))return;
   clearTimeout(timer);timer=setTimeout(()=>roll(t),135);
 };
 shelf.onpointerout=e=>{const t=e.target.closest('.tile');if(t&&!t.contains(e.relatedTarget)){clearTimeout(timer);stop()}};
 toggleWall();
 return {url:()=>atWall?'gallery/wall':who?'gallery/'+who:'gallery',restore,suspend(){clearTimeout(timer);stop();stopped=true;$('video',stage)?.pause()},resume(){stopped=false;if(playing&&inView)$('video',stage)?.play().catch(()=>{})},destroy(){observer.disconnect();stop();clearTimeout(timer);$('video',stage)?.pause()}};
}

const screenings=[
 ['explainer','Twenty-Five Ways',chapters.at(-1).end,'Twenty-Five-Ways-4K.mp4','What did it cost to draw the same six scenes in 25 different ways?'],
 ['pareto','The Pareto frontier',22.5,'Pareto-4K.mp4','Nine approaches set a new high score as the budget rises. The chart uses all six films. The riders on the right show the same two and a half seconds of each pelican.'],
 ['glasshouse','Glasshouse',80,'Glasshouse-4K.mp4','An eye opens. A thread of light runs through the original 20 languages. The score and sound effects were synthesised in C++.'],
 ['cloudburst','Cloudburst',80,'Cloudburst-4K.mp4','Follow the rain from orbit to a city, into a single drop and out to sea. JavaScript made the sound of thunder, cranes and bells.'],
 ['relay','Relay',120,'Relay-4K.mp4','Each of the original coders had two bars of music and six seconds of film. Listen for the switch from fiddle to guitar as a dancer takes over from a dragon.'],
 ['air-mail','Air Mail',80,'Air-Mail-4K.mp4','A letter travels from a lighthouse to the Moon and back through 20 interlocking worlds. The waltz was written in Tcl and synthesised in C. This cut loops.'],
 ['air-mail-cinema','Air Mail · Cinema cut',84,'Air-Mail-Cinema-4K.mp4','A different view of the orbital post office and a last musical phrase as the bird passes the lighthouse.']
];
function cinemaView(which,chapter){
 const inner=$('#paper');
 const item=screenings.find(r=>r[0]===which)||screenings[0];
 const [id,title,len,download,blurb]=item,guide=id==='explainer',front=id==='pareto';
 const asset=(guide?updateRelease:release)+download;
 const place=id=>media+'cinema/'+id;
 const timeLabel=s=>s===22.5?'22.5s':clock(s);
 const cues=guide?chapters:front?Object.values(studios).filter(s=>!Object.values(studios).some(o=>o.estimated_usd<=s.estimated_usd&&o.quality>=s.quality&&s!==o)).sort((a,b)=>a.estimated_usd-b.estimated_usd).map((s,i)=>({start:i*2.5,name:frameName(s.studio)+'  ·  '+usd(s.estimated_usd/6)})):[];
 const playingFrom=Number(chapter)-1,stream=guide&&data.stream;
 const url=stream?'':' src="'+place(id)+'.mp4"';
 inner.innerHTML='<div class="screening"><section class="featureFilm"><div class="projector"><video id="feature" width="1600" height="900" controls playsinline preload="metadata" '+(id==='air-mail'?'loop':'')+' poster="'+place(id)+'.jpg" data-film="'+id+'"'+url+' aria-label="'+esc(title)+'">'+(front?'':'<track kind="subtitles" srclang="en" label="'+(guide?'English':'Film credits')+'">')+'</video></div>'+
 '<div class="filmTitle"><h1>'+esc(title)+'</h1><a href="'+asset+'" class="text">'+icon('download',17)+'Download 4K</a></div>'+
 (guide?'<p class="fine">AI narration by OpenAI’s Cedar voice. English captions available.</p>':'<p>'+blurb+'</p>')+
 (cues.length?'<div class="chapterList">'+cues.map((ch,i)=>'<button data-jump="'+i+'"><time>'+(front?ch.start+'s':clock(ch.start))+'</time>'+esc(ch.name)+'</button>').join('')+'</div>':'')+'</section>'+
 '<nav class="programme" aria-label="Films with sound"><h2 class="subTitle">Films</h2>'+
 screenings.map(([name,t,s])=>'<a href="#cinema/'+name+'" '+(name===id?'aria-current="true"':'')+'><div><img width="320" height="180" src="'+place(name)+'.jpg" alt=""></div><span><b>'+esc(t)+'</b><small>'+timeLabel(s)+'</small></span></a>').join('')+
 '</nav></div>';
 const v=$('#feature');
 let subtitles;
 if(location.protocol==='file:'&&!front){
   subtitles=URL.createObjectURL(new Blob([data.captions[id]],{type:'text/vtt'}));
   $('track',v).src=subtitles;
 }else if(!front)$('track',v).src=id+'.vtt';
 let paused=true,active=-1;
 const tick=()=>{
  const index=cues.findLastIndex(c=>c.start<=v.currentTime+.0001);
  if(active!==index){
    $('[data-jump][aria-current]')?.removeAttribute('aria-current');
    $('[data-jump="'+index+'"]')?.setAttribute('aria-current','true');active=index;
  }
 };
 function jump(i){
   if(!cues[i])return;
   if(story)story.seek(cues[i].start);else v.currentTime=cues[i].start;
   v.play().catch(()=>{});setHash('cinema/'+id+'/'+(i+1));
 }
 if(cues.length){
  v.ontimeupdate=tick;tick();
  $('.chapterList').onclick=e=>{
   const b=e.target.closest('[data-jump]');if(!b)return;jump(+b.dataset.jump);
   if(v.getBoundingClientRect().y<reader.getBoundingClientRect().y)v.scrollIntoView({block:'start',behavior:reduce?'instant':'smooth'})
  }
 }
 v.onerror=()=>{if(v.isConnected&&!$('.backup'))$('.projector').insertAdjacentHTML('afterend','<p class="backup">This device couldn’t load the film. <a class="quiet" href="'+asset+'">Download the 4K copy</a></p>')};
 const story=stream?playStory(v,place('story/'),stream,v.onerror):null;
 if(cues[playingFrom])jump(playingFrom);
 else if(which&&!reduce&&navigator.userActivation?.hasBeenActive)v.play().catch(()=>{});
 return {suspend(){paused=v.paused;v.pause()},resume(){if(!paused)v.play().catch(()=>{})},key(e){if(e.key===' '){e.preventDefault();if(v.paused)v.play().catch(()=>{});else v.pause()}},destroy(){story?.dispose();if(subtitles)URL.revokeObjectURL(subtitles);v.onerror=null;v.pause();v.removeAttribute('src');v.load()}};
}

// These notes concern only the 4K rider. The same entry can use a different
// drawing engine for another scene. The number selects a chapter in the film.
const riderNotes={
 arm64:[9,'Handwritten assembly moves the rider and flexes the feathers. A C++ program lights the surfaces and draws the picture.'],
 blender:[13,'Python builds the bird, bicycle and wave as 3D objects in Blender. The EEVEE renderer draws what the camera sees.'],
 c:[8,'The C program shapes the feathers, works out where shadows fall and colours the visible triangles on the CPU.'],
 cpp:[9,'C++ links the feet to the pedals and shades the triangles. Rebuilding the scene from the compiler’s assembly listing gave us 144 identical frames.'],
 fortran:[8,'Fortran draws the curved plumage and checks four points per pixel to smooth the edges. A C interface writes the finished colours.'],
 glsl:[6,'C builds grids of triangles. GLSL programs shape and shade them on the graphics chip, which can work on many parts of the bird at once.'],
 go:[8,'The Go program builds the feather and bicycle surfaces, then calculates the colour of each visible triangle without a separate graphics library.'],
 java:[8,'Java checks which surface lies nearest the camera. Switching off its runtime compiler took one frame from 1.11 to 54.77 seconds. Every pixel matched.'],
 javascript:[7,'The program keeps the nearest surface at each point. Remove that one test and feathers from the far wing show through the bird.'],
 kotlin:[8,'Kotlin moves the joints and checks how far each surface is from the camera. Like the Java entry, it runs on the Java virtual machine.'],
 lua:[10,'Lua shapes the bird and bends each feather. A C++ program draws the triangles and adds the glow of the low sun.'],
 metal:[6,'An Objective-C program sends work to the graphics chip. Metal draws the rider and uses a second view from the light to place shadows.'],
 objc:[16,'Objective-C coordinates the frame. C functions in the same files shape the surfaces, check which ones are visible and calculate their colours.'],
 opencl:[6,'C launches the drawing work. OpenCL programs on the graphics chip fill and light the triangles of the bicycle, rider and spray.'],
 perl:[10,'Perl describes the joints and the curved surfaces of the rider. C++ turns those descriptions into triangles and shades them.'],
 postscript:[10,'Ghostscript reads the PostScript instructions for the moving shapes. A custom C++ program builds the surfaces, casts shadows and paints the frame.'],
 python:[10,'Python and NumPy shape the feathers and move the legs. C++ draws the surfaces and adds the soft focus.'],
 r:[10,'R works out the leg positions and the curves of the feathers. C++ divides those surfaces into triangles and draws the shadows and colours.'],
 ruby:[10,'Ruby builds the bird, fluttering scarf and bicycle as linked surfaces. A custom C++ program draws the triangles and their shadows.'],
 rust:[16,'Rust moves the rider, tests which surfaces are visible and writes the colours straight into memory on the CPU. It uses only its standard library.'],
 sql:[12,'SQL calculates the positions of the pedals and feathers and inserts them into an SVG drawing. Python passes that text to resvg, which paints the frame.'],
 swift:[8,'Swift bends the flight feathers and draws the picture itself. It checks four points inside each pixel to keep the edges smooth.'],
 three:[11,'JavaScript uses Three.js to position the camera and 3D surfaces. Three.js passes the shapes and shading instructions to WebGL in the browser.'],
 torch:[13,'The Python program uses PyTorch to calculate which surfaces are visible and what colour to give them. This version ran on the CPU.'],
 typescript:[10,'TypeScript sends the moving rider to a 191-line C++ renderer as a set of triangles. That program turns the triangles into coloured pixels.']
};

function methodView(selected){
 const inner=$('#paper');
 const files=[
  ['studios','Six-film totals and scores','25 approaches'],['scenes','Creative prompts','6 briefs'],
  ['films','Production figures and scores','150 films'],['ballots','Ratings and judge comments','600 votes'],
  ['credits','Scene code and renderers','150 credits'],['frontier','Cost and quality frontier','9 approaches'],
  ['source-lines','Lines by file type','Individual and shared work'],['leave-one-out','Remove one brief','6 recalculations'],
  ['sql-text','SQL and quoted text','6 films'],['shader-text','Shader code inside Three.js','6 films'],
  ['sampling','Viewing windows','120 anonymous boards'],['masters','Original movie checksums','150 films'],
  ['requests','AI token counts and costs','5,127 requests'],['gallery-requests','Gallery token counts','2,481 requests'],
  ['files','Source files and checksums','408 files'],['gallery','Original gallery','300 films']
 ];
 const routes=Object.fromEntries(keys.map(k=>[k,films[key(k,6)]]));
 const s=data.sql['sql-06'];
 const split=[['SQL',s.sql],['SVG',s.svg_markup+s.svg_path],['Other strings',s.other]];
 inner.innerHTML='<div class="barTitle"><div><h1>Who draws <em>the pelican?</em></h1><p>The scene code moves the bird and bicycle. A renderer turns that scene into a grid of colours. Some programs handle both jobs.</p></div></div>'+
 '<section class="tech"><div class="demo"><div class="demoFilm"><video loop playsinline muted id="working" preload="auto"></video><button class="playOverlay" id="demoplay" aria-label="Play"></button></div><div class="demoTime"><label for="demoFrame">Frame <output id="frameNo">64</output></label><input id="demoFrame" type="range" min="0" max="143" step="1" value="64"></div></div>'+
 '<div class="maker">'+select('Choose approach',keys.map(k=>[k,frameName(k)]),keys.includes(selected)?selected:'sql','filmPick')+'<dl id="pathway"></dl><div id="tasks"></div><div class="riderLinks"><button id="sceneSource" class="text">'+icon('code',19)+'Read the code</button><a class="text" id="riderChapter"></a></div></div></section>'+
 '<div id="sqlCase"><div class="isolated"><svg viewBox="675 626 457 379" role="img" aria-label="The original SVG foot follows the positions computed by the SQL query"><circle id="orbit" cy="840" r="92"/><line id="crank"/><circle id="hub" r="8"/><g id="placeFoot"><image href="foot.svg" width="200" height="125" x="-88" y="-86"/></g></svg><code id="placement"></code></div>'+
 '<article class="parts"><h2 class="subTitle">One foot, 144 positions</h2><p>The orange foot is a drawing written in SVG. At each instant, the SQL query computes the pedal’s position and tilt, then writes those numbers into the SVG. Scrub the film to move the same drawing with the actual query results.</p>'+
 '<p>At frame 91, the query assembled 7,170 rows into a single SVG. A program called resvg painted that drawing into pixels. The isolated view here uses your browser to draw the same foot before the camera moves.</p>'+
 '<div class="bands" aria-hidden="true">'+split.map(([k,v])=>'<i style="width:'+100*v/s.characters+'%"></i>').join('')+'</div><div class="splitKey">'+split.map(([k,v])=>'<span>'+k+' <b>'+(100*v/s.characters).toFixed(1)+'%</b></span>').join('')+
 '</div><p class="fine">Share of '+num(s.characters)+' characters in the SQL pelican after removing whitespace and comments. This measures source text. A short expression can produce thousands of shapes.</p></article></div>'+
 '<section class="essay"><div><h2 class="subTitle">Who wrote the code?</h2><p>We ran Codex with reasoning set to Persistent. GPT-6.3 Astra wrote all 25 pelican programs and the other 25 entries for Blender, Three.js, Rust, PyTorch and SQL. Helio Alpha wrote the first 100 comparison programs and the 300 original experiments.</p>'+
 '<p>The 150 comparison films share six briefs. The model changed during production, so the results reflect both the coder and the tools.</p>'+
 '<p>Each coder could use its assigned language, graphics libraries and supporting code. Eight approaches besides C++ used a custom C++ renderer for the pelican. Three.js is a JavaScript library, Blender is a 3D application and PyTorch is a tensor library. Each label here describes one particular solution.</p>'+
 '<p>Five briefs were rendered at 1920 × 1080. The pelican was rendered at 3840 × 2160. Each has 144 frames at 24 fps. The player uses smaller copies.</p><a class="quiet" href="#compare">Compare the films</a></div>'+
 '<div><h2 class="subTitle">How blind was the vote?</h2><p>Four fresh GPT-6.3 Astra judges per brief saw anonymous groups of five, with no language names or costs. Each clip appeared in four different positions alongside 16 different neighbours. Judges saw 672 × 378 pixels per film.</p>'+
 '<p>Motion counted for 35%, image for 30%, following the brief for 20% and finish for 15%. We averaged four votes per film, then six films per approach. All judges used the same model. Small differences deserve caution.</p>'+
 '<h3>Does the winner depend on the scene?</h3>'+select('Omit a scene',[[0,'All six scenes'],...Object.values(scenes).map(s=>[s.scene,'Omit '+s.title])],0,'omit')+'<ol id="shortRanking"></ol></div></section>'+
 '<section class="essay"><div><h2 class="subTitle">What did a film cost?</h2><p>AI cost estimates what it took to write, test and revise the programs at our study rates. The 5,127 requests cost an estimated $428.37 across the comparison, excluding judging, editing, electricity and hardware. The original 20 coders shared work across five films. The five additional approaches had a separate coder for each film. The six-film mean includes shared work.</p>'+
 '<p>Artist time includes tests and waits. Render time measures the accepted render and encoding pass. Jobs ran in parallel. Lines count project code, helpers, comments and blank lines, excluding the shared harness and library internals.</p>'+
 '<details><summary>Token prices used in the study</summary><p>Per million tokens, we used $8 for fresh input, $0.40 for cache reads, $10 for cache writes and $40 for output. Above 272,000 input tokens in a request we used $16, $0.80, $20 and $60, respectively. Reasoning is counted once in output.</p></details></div>'+
 '<div><h2 class="subTitle">Which result matters?</h2><p>Rust led the blind scores at 86.88. PyTorch finished 0.41 points behind. JavaScript had the lowest mean AI cost at $1.79. Nine approaches sit on the frontier, each improving on the best score available for less.</p>'+
 '<p>We also tried a trade-off. Starting from the quality score, subtract four points per doubling of cost and two per doubling of render time. The reference values are the six-film medians for the original 20 approaches. GLSL leads under those weights. See the calculation in the <a class="quiet" href="'+goSource('data/analyze.py')+'">analysis script</a>.</p>'+
 '<p>These are the results of one production run per brief and toolset. A different author, hardware, scene mix or weighting could change the order.</p><a class="quiet" href="#results">Explore the rankings</a></div></section>'+
 '<section id="downloads"><div class="rankTitle"><h2 class="subTitle">Data and source</h2><a class="text" href="'+repo+'">'+icon('code',18)+'MIT repository</a></div>'+
 '<div class="downloads"><a id="chartFile" download href="data/cost-vs-quality.png"><div><b>Cost per film vs. blind quality</b><span>Chart · PNG</span></div>'+icon('download',19)+'</a>'+files.map(([name,t,amount])=>'<a download href="data/'+name+'.csv"><div><b>'+t+'</b><span>'+amount+' · CSV</span></div>'+icon('download',19)+'</a>').join('')+
 '</div><p><a class="quiet" href="'+repo+'/releases">Download films and production files</a></p></section>';
 const revoke=page.chart.exportChart($('#chartFile'));
 const v=$('#working'),range=$('#demoFrame'),play=$('#demoplay'),p=$('#placeFoot'),crank=$('#crank');
 let k=keys.includes(selected)?selected:'sql',active=!reduce&&section!=='downloads',last=-1,hold=section==='downloads',onScreen=true,dead=false;
 function position(i){
  i=Math.max(0,Math.min(143,i));if(i===last)return;
  last=i;range.value=i;$('#frameNo').textContent=i;
  const step=data.positions[i],transform=step.svg.split('"')[1];
  p.setAttribute('transform',transform);
  crank.setAttribute('x1',step.ax);crank.setAttribute('y1',step.ay);
  crank.setAttribute('x2',step.px);crank.setAttribute('y2',step.py);
  $('#orbit').setAttribute('cx',step.ax);
  $('#hub').setAttribute('cx',step.ax);$('#hub').setAttribute('cy',step.ay);
  $('#placement').textContent='translate('+step.px+' '+step.py+')';
 }
 function update(){
   play.innerHTML=icon(active?'pause':'play',17);
   play.setAttribute('aria-label',active?'Pause':'Play');
   if(active&&!hold&&onScreen&&!dead){v.playbackRate=.5;v.play().catch(()=>{})}else v.pause();
 }
 function swap(){
   const f=routes[k];
   $('#pathway').innerHTML=numberPair('Scene code',esc(f.scene_code))+numberPair('Drawn by',esc(f.pixels))+numberPair('Video file','FFmpeg · H.264');
   const [number,description]=riderNotes[k],chapter=chapters[number-1];
   $('#tasks').innerHTML='<p>'+esc(description)+'</p>';
   const link=$('#riderChapter');
   link.href='#cinema/explainer/'+number;
   link.innerHTML=icon('play',15)+'Watch from '+clock(chapter.start);
   link.title=chapter.name;
   $('#sceneSource').dataset.source=f.film;
   $('#sqlCase').hidden=k!=='sql';
   v.poster=thumb(f.film);v.src=file(f.film);v.setAttribute('aria-label','Pelican Express by '+frameName(k));
   v.currentTime=Math.max(0,last)/24;update()
 }
 function tally(){
   const omit=+$('.omit select').value;
   const all=omit?data.leave.filter(r=>r.omit_scene===omit):Object.values(studios);
   const top=all.sort((a,b)=>b.quality-a.quality).slice(0,3);
   $('#shortRanking').innerHTML=top.map((r,i)=>'<li><a href="#results/0/'+r.studio+'">'+(i+1)+'. '+esc(frameName(r.studio))+'</a><b>'+dec(r.quality)+'</b></li>').join('');
 }
 $('.omit select').onchange=tally;
 $('.maker select').onchange=e=>{k=e.target.value;setHash('method/'+k);swap()};
 $('.demoFilm').onclick=()=>{hold=false;active=!active;update()};
 range.oninput=()=>{active=false;update();position(Number(range.value));v.currentTime=last/24};
 let request;
 const frame=()=>{if(!dead){if(!v.paused&&!v.seeking)position(Math.floor(v.currentTime*24+.0001));request=requestAnimationFrame(frame)}};
 const observer=new IntersectionObserver(([e])=>{onScreen=e.isIntersecting;update()});observer.observe(v);
 position(64);if(section!=='downloads')swap();else{
  // Fetch the demonstration when a reader scrolls up from the downloads.
  const lazy=new IntersectionObserver(([e])=>{if(e.isIntersecting&&!dead){lazy.disconnect();hold=false;swap()}});lazy.observe(v);v.cleanup=()=>lazy.disconnect();
 }
 tally();frame();
 return {suspend(){hold=true;update()},resume(){hold=false;update()},destroy(){dead=true;revoke();observer.disconnect();v.cleanup?.();v.pause();cancelAnimationFrame(request)}};
}
