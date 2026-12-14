// Offline WebGL in a dedicated, headless Chromium instance. No ports or network.
const path=require("node:path"),fs=require("node:fs");
const {chromium}=require("playwright");
const key=JSON.parse(process.argv[2]);
const three=path.resolve(__dirname,"../node_modules/three/build");
const executablePath=process.env.TEST_BROWSER || undefined;
const fd=Number(process.env.FRAME_FD);
function send(x){let i=0;while(i<x.length)i+=fs.writeSync(fd,x,i,Math.min(x.length-i,65536))}
async function run(){
 const browser=await chromium.launch({executablePath,headless:true,args:["--enable-gpu",...(process.platform==="darwin"?["--use-angle=metal"]:[]),"--disable-background-networking","--disable-extensions","--no-first-run","--renderer-process-limit=2"]});
 try{
  const page=await browser.newPage({viewport:{width:Math.min(1024,key.width),height:600},acceptDownloads:false});
  let errors=[];
  const report=x=>console.error(String(x).slice(0,4000));
  page.on("pageerror",e=>{errors.push(String(e));report(e)});
  page.on("console",m=>{if(m.type()==="error")errors.push(m.text());report(m.text())});
  const base="https://movie.invalid/";
  const pages=new Map([["","<!doctype html><html><body></body></html>"],["three.module.js",fs.readFileSync(path.join(three,"three.module.js"))],["three.core.js",fs.readFileSync(path.join(three,"three.core.js"))],["scene.js",fs.readFileSync("scene.js","utf8")+"\n;globalThis.createPicture=setup;"]]);
  await page.route("**/*",async route=>{
    const u=route.request().url();const piece=u.slice(base.length);
    if(!u.startsWith(base)||!pages.has(piece))return route.abort();
    return route.fulfill({status:200,contentType:piece?"text/javascript; charset=utf-8":"text/html; charset=utf-8",body:pages.get(piece)});
  });
  await page.goto(base);
  await page.evaluate(async()=>{window.THREE=await import("./three.module.js")});
  await page.addScriptTag({url:base+"scene.js"});
  const info=await page.evaluate(async k=>{
    const renderer=new THREE.WebGLRenderer({antialias:true,alpha:false,preserveDrawingBuffer:true,powerPreference:"high-performance"});
    renderer.setPixelRatio(1);renderer.setSize(k.width,k.height,false);renderer.outputColorSpace=THREE.SRGBColorSpace;
    const gl=renderer.getContext(),ext=gl.getExtension("WEBGL_debug_renderer_info");
    const model=ext?gl.getParameter(ext.UNMASKED_RENDERER_WEBGL):gl.getParameter(gl.RENDERER);
    const ctx=gl.getContextAttributes();window.drawShot=await window.createPicture(THREE,renderer,k.width,k.height,k.final);
    if(typeof drawShot!=="function")throw new Error("setup must return draw(t)");
    window.captureShot=async n=>{
      await drawShot(n/24);
      if(gl.isContextLost())throw new Error("WebGL context lost");
      const fault=gl.getError();
      if(fault!==gl.NO_ERROR)throw new Error("WebGL error "+fault);
      if(renderer.domElement.width!==k.width||renderer.domElement.height!==k.height)throw new Error("Unexpected drawing buffer size");
      return renderer.domElement.toDataURL("image/png").split(",")[1];
    };
    return {revision:THREE.REVISION,device:model,antialias:ctx.antialias};
  },key);
  console.error("ENGINE",JSON.stringify(info));
  if(errors.length)throw new Error(errors[0]);
  for(const n of key.frames){
    const start=performance.now();
    const b=Buffer.from(await page.evaluate(n=>window.captureShot(n),n),"base64");
    if(errors.length)throw new Error(errors[0]);
    const head=Buffer.alloc(4);head.writeUInt32BE(b.length);
    send(head);send(b);
    console.error("EXPOSE",n,((performance.now()-start)/1000).toFixed(3));
  }
 }finally{await browser.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1});
