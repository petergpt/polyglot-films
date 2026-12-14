import {writeSync} from "node:fs"
const [id,w,h,first,count,total]=process.argv.slice(2).map(Number)
if(!(id>=1&&id<=5&&w*h>0&&first>=0&&count>=0&&first+count<=total&&total>0)||
   ![id,w,h,first,count,total].every(Number.isInteger))throw Error("render ID WIDTH HEIGHT FIRST COUNT TOTAL")
const names=["","courser","monsoon","butterfly","offshore","court"]
type Paint = (time:number, rgb:Uint8Array)=>void
async function run(){
  const paint:Paint=(await import("./"+names[id]+".ts")).default(w,h)
  const rgb=Buffer.alloc(w*h*3)
  for(let i=first;i<first+count;i++){
    paint(i*6/total,rgb)
    let offset=0
    while(offset<rgb.length) offset+=writeSync(1,rgb,offset)
  }
}
run()
