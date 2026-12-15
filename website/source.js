'use strict';

// One request per scene or studio, even when the same two films are shown
// in the chart, the comparison and a detail view. Source is always text.
const sourceFiles=new Map(), sourceLoads=new Map();
window.polySource=(name,files)=>sourceFiles.set(name,files);
function readBundle(name){
 if(sourceFiles.has(name))return Promise.resolve(sourceFiles.get(name));
 if(sourceLoads.has(name))return sourceLoads.get(name);
 const load=new Promise((resolve,reject)=>{
  const tag=document.createElement('script');
  tag.src='source/'+name+'.js';
  tag.onload=tag.onerror=()=>{
   tag.remove();sourceLoads.delete(name);
   if(sourceFiles.has(name))resolve(sourceFiles.get(name));
   else reject(new Error('Source unavailable'));
  };
  document.head.append(tag);
 });
 sourceLoads.set(name,load);
 return load;
}

function colourSource(text,path){
 const ext=path.split('/').pop().split('.').pop().toLowerCase();
 const comment=/^(py|rb|r|pl|build|render)$/.test(ext)?'#.*':
  /^(sql|lua)$/.test(ext)?'--.*':ext==='ps'?'%.*':ext==='f90'?'!.*':'//.*';
 const words=new Set(('as async auto await bool boolean break by case char class const continue create def do double elif else elseif end enum export extern false final float fn for from func function global if import in inline int integer interface into join let local long match mod module mut namespace new none null of or order out override pass private proc public real recursive ref return select self short signed static string struct super switch template then this throw to true try type typedef union uniform unsigned use using val var vec2 vec3 vec4 void when where while with yield').split(' '));
 const block=comment==='//.*'||ext==='sql'?'|/\\*[\\s\\S]*?\\*/':'';
 const lex=new RegExp('('+comment+block+')|'+
   '("(?:\\\\.|[^"\\\\\\n])*"|\'(?:\\\\.|[^\'\\\\\\n])*\')|'+
   '(\\b(?:0x[0-9a-fA-F]+|\\d+(?:\\.\\d*)?(?:[eE][+-]?\\d+)?)[fFuU]?)|'+
   '([a-zA-Z_]\\w*)','g');
 // Permit soft breaks between arguments without altering copied text.
 const plain=t=>esc(t).replace(/([,({])/g,'$1<wbr>');
 const mark=(kind,t)=>t.split('\n').map(line=>line?'<i class="'+kind+'">'+esc(line)+'</i>':'').join('\n');
 let result='',at=0;
 for(const m of text.matchAll(lex)){
  const word=m[0],start=m.index;result+=plain(text.slice(at,start));at=start+word.length;
  const kind=m[1]?'comment':m[2]?'string':m[3]?'number':words.has(word.toLowerCase())?'keyword':'';
  result+=kind?mark(kind,word):esc(word);
 }
 result+=plain(text.slice(at));
 const rows=result.split('\n'),last=rows.length-1;
 return rows.map((row,i)=>i===last&&!row?'':'<span data-line="'+(i+1)+'">'+row+'</span>').join('\n');
}

// Count files separately from text embedded in a file. E.g. an SQL line
// can contain both the expression and the SVG path it places.
function filmSourceMix(f){
 if(!f.lines_by_type)return '';
 const parts=Object.entries(f.lines_by_type).sort((a,b)=>b[1]-a[1]);
 const sql=data.sql[f.film],shader=data.shaders?.[f.film];
 const pct=(n,total)=>(100*n/total).toFixed(1)+'%';
 let label='',note='';
 if(sql){
  label=sql.svg_markup!==''?pct(sql.sql,sql.characters)+' SQL · '+pct(sql.svg_markup+sql.svg_path,sql.characters)+' SVG · '+pct(sql.other,sql.characters)+' other strings':
   pct(sql.sql,sql.characters)+' SQL · '+pct(sql.quoted,sql.characters)+' quoted text including SVG';
  note='Share of source characters excluding whitespace and comments';
 }else if(shader){
  label='GLSL shaders account for '+pct(shader.shader_text,shader.characters)+' of the JavaScript file';
  note='Share of non-whitespace source characters';
 }else if(parts.length>1){
  label=parts.map(([type,lines])=>'<span>'+esc(type.replace('ARM64 assembly','Assembly'))+' '+num(lines)+'</span>').join(' · ');
  note='Lines by file type, including comments and blank lines. Shared studio files are counted separately.';
 }
 if(!label)return '';
 return '<div class="sourceMix" title="'+esc(note)+'"><b>'+(sql||shader?'By character':'Lines')+'</b> '+label+'</div>';
}

function sourceReader(root){
 root.classList.add('sourcePane');
 let selected='',serial=0,files={},active='',wrap=true;
 const svg=d=>'<svg class="ico" width="17" height="17" aria-hidden="true" viewBox="0 0 24 24">'+d+'</svg>';
 const copyIcon=svg('<rect x="8" y="8" width="12" height="13" rx="2"/><path d="M15 5V3H3v12h2"/>');
 const wrapIcon=svg('<path d="M3 6h17M3 11h14a4 4 0 1 1 0 8h-4m3-3-3 3 3 3M3 16h4"/>');
 const linkIcon=svg('<path d="M6 18 18 6M7 6h11v11"/>');
 function pick(path){
  active=path;
  const f=byId(selected),text=files[path];
  const lines=text.split('\n').length-(text.endsWith('\n')?1:0);
  const label=path.slice(f.folder.length+1);
  const pre=$('pre',root);
  pre.scrollTop=pre.scrollLeft=0;
  pre.dataset.codeFile=selected;pre.dataset.path=path;
  pre.setAttribute('aria-label',label+' source code, '+num(lines)+' lines');
  pre.innerHTML='<code>'+colourSource(text,path)+'</code>';
  $('.fileName',root).textContent=label;
  $('.openFile',root).href=goSource(path);
  const note=$('.lineCount',root);
  note.textContent=num(lines)+(lines===1?' line':' lines');
  if(f.lines!==lines)note.insertAdjacentHTML('beforeend','<span> in file</span>');
  const shared=f.library&&Object.hasOwn(sourceFiles.get(f.library)||{},path);
  note.title=shared?'Shared studio file':num(lines)+' lines in this file · '+num(f.lines)+' counted for the film';
  $('.fileChoice',root).title=path;
  $('.copyFile',root).innerHTML=copyIcon;
  root.removeAttribute('aria-busy');
 }
 function display(f,first,common){
  files={...first,...common};
  const name=frameName(f.studio),keys=Object.keys(first);
  const group=(title,paths)=>paths.length?'<optgroup label="'+title+'">'+paths.map(path=>
    '<option value="'+esc(path)+'">'+esc(path.slice(f.folder.length+1))+'</option>').join('')+'</optgroup>':'';
  const many=Object.keys(files).length>1;
  const options=group('This film',[f.source,...keys.filter(path=>path!==f.source)])+group('Studio files',Object.keys(common));
  root.innerHTML=filmSourceMix(f)+'<div class="sourceHead">'+
   '<label class="fileChoice"><b class="fileName"></b>'+(many?icon('down',14)+'<select aria-label="'+esc(name)+' source file">'+options+'</select>':'')+'</label>'+
   '<span class="lineCount"></span><div class="codeActions">'+
    '<button type="button" class="wrapFile" title="Wrap long lines" aria-label="Wrap long lines" aria-pressed="'+wrap+'">'+wrapIcon+'</button>'+
    '<button type="button" class="copyFile" title="Copy code" aria-label="Copy code">'+copyIcon+'</button>'+
    '<a class="openFile" title="Open file on GitHub" aria-label="Open file on GitHub" target="_blank" rel="noopener">GitHub'+linkIcon+'</a></div></div>'+
   '<pre tabindex="0" dir="ltr"'+(wrap?' class="wrapped"':'')+'></pre><span role="status"></span>';
  if(many)$('select',root).onchange=e=>pick(e.target.value);
  $('.wrapFile',root).onclick=e=>{
   wrap=!wrap;e.currentTarget.setAttribute('aria-pressed',String(wrap));
   $('pre',root).classList.toggle('wrapped',wrap);
  };
  $('.copyFile',root).onclick=async e=>{
   const btn=e.currentTarget,path=active,body=files[path];
   let success=false;
   try{await navigator.clipboard.writeText(body);success=true}catch{
    const field=document.createElement('textarea');
    field.className='codeBuffer';field.value=body;root.append(field);field.select();
    try{success=document.execCommand('copy')}finally{field.remove();btn.focus({preventScroll:true})}
   }
   if(!btn.isConnected||path!==active)return;
   if(success)btn.innerHTML=svg('<path d="m4 12 5 5L20 6"/>');
   else{
    const range=document.createRange();range.selectNodeContents($('code',root));
    const sel=window.getSelection();sel.removeAllRanges();sel.addRange(range);
   }
   const status=$('[role=status]',root);
   status.textContent=success?'Copied':'Selected for copying';
   setTimeout(()=>{btn.innerHTML=copyIcon;status.textContent=''},1600);
  };
  pick(f.source);
 }
 async function select(id){
  if(selected===id)return;
  const turn=++serial;
  selected=id;root.replaceChildren();
  if(!id){root.removeAttribute('aria-busy');return}
  const f=byId(id);
  root.setAttribute('aria-label',frameName(f.studio)+' · '+(f.title||scenes[f.scene].title)+' source');
  root.setAttribute('aria-busy','true');
  try{
   const [first,shared]=await Promise.all([readBundle(id),f.library?readBundle(f.library):{}]);
   if(turn===serial&&root.isConnected)display(f,first,shared);
  }catch(error){
   if(turn!==serial)return;
   selected='';root.removeAttribute('aria-busy');
   root.innerHTML='<a href="'+goSource(f.folder,true)+'" class="quiet" target="_blank" rel="noopener">Read the files on GitHub</a>';
  }
 }
 return {select};
}

// Keep the disclosure open when the selection changes. Never replace the
// movie or reset playback to display its source.
function sourceToggle(button,panel,changed=()=>{}){
 const view=sourceReader(panel);
 let id='',preference=null;
 panel.hidden=true;
 button.setAttribute('aria-controls',panel.id);
 button.setAttribute('aria-expanded','false');
 function show(open){
  panel.hidden=!open;button.setAttribute('aria-expanded',String(open));
  view.select(open?id:'');
 }
 function toggle(){
  preference=panel.hidden;show(preference);changed();
  if(preference)revealSource(panel);
 }
 button.onclick=toggle;
 panel.addEventListener('keydown',e=>{
  if(e.key==='Escape'&&!e.target.closest('select')){
   e.preventDefault();e.stopPropagation();
   preference=false;show(false);changed();button.focus({preventScroll:true});
  }
 });
 return {
  select(next,automatic=false){
   id=next;button.dataset.source=id;
   if((automatic&&preference!==false)||!panel.hidden)show(true);
  },
  show(){preference=true;show(true)},
  restore(open){preference=null;show(open)},
  get open(){return !panel.hidden}
 };
}
function revealSource(panel){
 requestAnimationFrame(()=>{
  if(!panel.isConnected||panel.hidden)return;
  const dialog=panel.closest('dialog[open]');
  const viewport=dialog?.getBoundingClientRect();
  const bottom=viewport?.bottom||innerHeight,head=viewport?.top||$('.mast').offsetHeight;
  const top=panel.getBoundingClientRect().top;
  const shift=Math.min(top-head-12,top+Math.min(258,(bottom-head)*.45)-bottom);
  if(shift>0)(dialog||window).scrollBy({top:shift+6,behavior:reduce?'instant':'smooth'});
 });
}
