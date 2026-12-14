'use strict'
const {createCanvas}=require('@napi-rs/canvas')
const {sin,cos,abs,hypot,min,max,sqrt,floor,mix,clamp,byte}=require('./math')

function start(w,h){
    const img=createCanvas(w,h),g=img.getContext('2d')
    g.scale(w/1920,h/1080);g.lineCap='round';g.lineJoin='round'
    return [img,g]
}
function rgb(r,g,b,a=1){return 'rgba('+Math.round(byte(r))+','+Math.round(byte(g))+','+Math.round(byte(b))+','+clamp(a)+')'}
function palette(grad,stops){
    stops.forEach((p,i)=>Array.isArray(p)?grad.addColorStop(p[0],p[1]):grad.addColorStop(i/(stops.length-1),p))
    return grad
}
function grad(g,x,y,ex,ey,...stops){return palette(g.createLinearGradient(x,y,ex,ey),stops)}
function radial(g,x,y,r,...stops){return palette(g.createRadialGradient(x,y,0,x,y,r),stops)}
function rect(g,x,y,w,h,c){g.fillStyle=c;g.fillRect(x,y,w,h)}
function oval(g,x,y,rx,ry,c,rot=0,stroke,width=1){
    g.beginPath();g.ellipse(x,y,max(.01,rx),max(.01,ry),rot,0,6.283185307)
    ink(g,c,stroke,width)
}
function ink(g,fill,stroke,width=1){
    if(fill){g.fillStyle=fill;g.fill()}
    if(stroke){g.strokeStyle=stroke;g.lineWidth=width;g.stroke()}
}
function draw(g,arr,fill,stroke,width=1,close=false){
    g.beginPath();g.moveTo(...arr[0])
    for(let j=1;j<arr.length;j++){
        let p=arr[j]
        if(p.length===2)g.lineTo(...p)
        else if(p.length===4)g.quadraticCurveTo(...p)
        else g.bezierCurveTo(...p)
    }
    if(close)g.closePath()
    ink(g,fill,stroke,width)
}
function line(g,x,y,a,b,c,w=1){
    g.beginPath();g.moveTo(x,y);g.lineTo(a,b);g.strokeStyle=c;g.lineWidth=w;g.stroke()
}
function cr(a,b,c,d,t){
    return b+.5*t*((c-a)+t*(2*a-5*b+4*c-d+t*(3*(b-c)+d-a)))
}
function spline(points,u){
    let x=clamp(u,0,.9999999)*(points.length-1), j=floor(x),t=x-j
    const a=points[max(0,j-1)],b=points[j],c=points[j+1],d=points[min(points.length-1,j+2)]
    return b.map((val,i)=>cr(a[i],val,c[i],d[i],t))
}
function curve(g,points,fill,stroke,width=1){
    g.beginPath();g.moveTo(...points[0])
    for(let j=0;j<points.length-1;j++){
        let a=points[max(0,j-1)],b=points[j],c=points[j+1],d=points[min(points.length-1,j+2)]
        g.bezierCurveTo(b[0]+(c[0]-a[0])/6,b[1]+(c[1]-a[1])/6,c[0]-(d[0]-b[0])/6,c[1]-(d[1]-b[1])/6,c[0],c[1])
    }
    ink(g,fill,stroke,width)
}
function halo(g,x,y,r,c){
    rect(g,x-r,y-r,r*2,r*2,radial(g,x,y,r,c,'rgba(0,0,0,0)'))
}
// Screen a softened copy of emissive elements on the original canvas.
// Two lower resolution passes reduce cost while retaining the sharp lines.
function bloom(img,g,passes=[[4,2.7,.7],[10,4,.46]]){
    let {width:w,height:h}=img
    g.save()
    g.resetTransform();g.globalCompositeOperation='screen'
    for(let [step,r,amount] of passes){
        let a=createCanvas(max(1,w/step|0),max(1,h/step|0)),ctx=a.getContext('2d')
        ctx.imageSmoothingQuality='high'
        ctx.drawImage(img,0,0,a.width,a.height)
        g.filter='blur('+max(.24,r*w/1920)+'px)'
        g.globalAlpha=amount
        g.drawImage(a,0,0,w,h)
    }
    g.restore()
}
module.exports={start,rgb,grad,radial,rect,oval,ink,draw,line,cr,spline,curve,halo,bloom,createCanvas}
