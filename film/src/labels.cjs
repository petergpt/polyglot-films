// Optional. Run "build/film --measure | node src/labels.cjs" to re-fit the callouts after a data or font change.
const place=require('../../website/labels.js'), fs=require('fs');
const rows=fs.readFileSync(0,'utf8').trim().split('\n').map(line=>{
 const [m,k,x,y,h,w,f]=line.split(' ');
 return {m:+m,k,x:+x,y:+y,h:+h,w:+w,front:Boolean(+f)}
});
const sets=[0,1,2,3].map(m=>{
 const items=rows.filter(p=>p.m===m);
 const labels=place(items,[98,242,1073,894],25,p=>p.w+1);
 if(labels.size!==25)throw Error('missing label');
 return '{\n'+items.map(p=>{
   const {x,y,target,leader}=labels.get(p.k);
   return ' {"'+p.k+'",{'+[x,y+(p.h-25)*.34,target.x,target.y].map(s=>s.toFixed(2)).join(',')+','+(+leader)+'}}';
 }).join(',\n')+'\n}';
});
fs.writeFileSync('src/chart-typeset.h','// From src/labels.cjs. Text coordinates only.\nconst Positions typeset[4]={\n'+sets.join(',\n')+'\n};\n');
