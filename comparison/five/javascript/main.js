'use strict'
const fs = require('node:fs')
const [id,w,h,first,count,total] = process.argv.slice(2).map(Number)
if (!(id>=1 && id<=5 && w>0 && h>0 && first>=0 && count>=0 && first+count<=total && total>0))
    throw Error('Expected ID WIDTH HEIGHT FIRST COUNT TOTAL')
const paint = require('./'+[null,'courser','matinee','butterfly','wind','rose'][id]+'.js')
const pixels = Buffer.allocUnsafe(w*h*3)
function writeAll(buffer) {
    for (let off=0; off<buffer.length; ) {
        try { off+=fs.writeSync(1,buffer,off,buffer.length-off) }
        catch (err) {
            if (err.code==='EAGAIN' || err.code==='EINTR') {Atomics.wait(new Int32Array(new SharedArrayBuffer(4)),0,0,1); continue}
            throw err
        }
    }
}
for(let f=first;f<first+count;f++){
    const image=paint(w,h,6*f/total,f,total,pixels)
    if(image===pixels || image===undefined) { writeAll(pixels); continue }
    const bytes=image.data()
    for(let j=0,k=0;j<bytes.length;j+=4) {
        pixels[k++]=bytes[j];pixels[k++]=bytes[j+1];pixels[k++]=bytes[j+2]
    }
    writeAll(pixels)
}
