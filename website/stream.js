'use strict';

// Only the web build splits the long film. The offline player uses ordinary MP4.
// The HLS manifest and the MediaSource path point to the same fMP4 fragments.
function playStory(video, base, spec, fail){
 const playlist=base+'index.m3u8';
 const native=video.canPlayType('application/vnd.apple.mpegurl');
 const supported=window.MediaSource?.isTypeSupported(spec.mime);
 let stop=false,loading=false,objectURL,current,source,buffer,init=false,assembled=false;
 let queued=null;
 const parts=spec.parts;
 const part=s=>Math.max(0,parts.findLastIndex(([start])=>start<=s));
 const whenReady=()=>{
   if(queued!==null&&video.readyState>=1){
     const t=queued;queued=null;video.currentTime=t;
   }
 };
 function seek(t){
   queued=t;whenReady();pump();
 }
 function cancel(){
   current?.abort();
   if(objectURL){URL.revokeObjectURL(objectURL);objectURL=null}
 }
 function dispose(){
   stop=true;cancel();video.removeEventListener('loadedmetadata',whenReady);
   for(const e of ['timeupdate','seeking','waiting','play'])video.removeEventListener(e,pump);
   video.onerror=null;
 }
 function get(name,signal){
   return fetch(base+name,{signal}).then(r=>{
     if(!r.ok)throw Error('Could not load film segment '+name);
     return r.arrayBuffer();
   });
 }
 // The last resort for browsers with MP4 playback but no streaming support.
 async function whole(){
   if(stop||assembled)return;
   assembled=true;
   const paused=video.paused;
   if(queued===null)queued=video.currentTime;
   cancel();
   video.onerror=fail;
   current=new AbortController();
   try{
     const files=['init.mp4',...parts.map(p=>p[1])],blobs=[];
     for(let i=0;i<files.length;i+=4){
       blobs.push(...await Promise.all(files.slice(i,i+4).map(n=>get(n,current.signal))));
     }
     if(stop)return;
     video.src=objectURL=URL.createObjectURL(new Blob(blobs,{type:'video/mp4'}));
     if(!paused)video.play().catch(()=>{});
   }catch(e){if(!stop)fail()}
 }
 function has(i){
   const t=parts[i][0]+.1;
   for(let j=0;j<buffer.buffered.length;j++){
     if(buffer.buffered.start(j)<=t&&buffer.buffered.end(j)>t)return true;
   }
   return false;
 }
 async function pump(){
   if(stop||assembled||!buffer||buffer.updating||loading||source.readyState==='closed')return;
   const t=queued??video.currentTime;
   let i=part(t);
   if(init){
     // A seek can land in the leading audio samples of the next fragment.
     if(i>0&&!has(i-1)&&!has(i))i--;
     while(i<parts.length&&has(i))i++;
     if(i===parts.length){
       // Mark the track as ended even when earlier ranges were skipped.
       // A later append after a backward seek reopens the media source.
       if(source.readyState==='open')source.endOfStream();
       return;
     }
     if(parts[i][0]>t+(video.paused?8:22))return;
   }
   loading=true;current=new AbortController();
   try{
     const bytes=await get(init?parts[i][1]:'init.mp4',current.signal);
     if(stop||assembled)return;
     buffer.appendBuffer(bytes);init=true;
   }catch(e){
     if(e.name==='QuotaExceededError'&&t>36){
       buffer.remove(0,t-30);
     }else if(!stop)whole();
   }finally{loading=false}
 }
 function mediaSource(){
   if(stop||assembled)return;
   if(!supported){whole();return}
   source=new MediaSource();
   source.addEventListener('sourceopen',()=>{
     if(stop||assembled||buffer)return;
     try{
       source.duration=spec.duration;
       buffer=source.addSourceBuffer(spec.mime);
       buffer.timestampOffset=-spec.offset;
       buffer.addEventListener('error',whole);
       buffer.addEventListener('updateend',pump);
       for(const e of ['timeupdate','seeking','waiting','play'])video.addEventListener(e,pump);
       pump();
     }catch{whole()}
   },{once:true});
   video.onerror=whole;
   video.src=objectURL=URL.createObjectURL(source);
 }
 video.addEventListener('loadedmetadata',whenReady);
 if(native){video.onerror=mediaSource;video.src=playlist}
 else mediaSource();
 return {seek,dispose};
}
