/* Candidate boundary labels use measured text widths. Protect every true dot position. */
function placeLabels(points,bounds,font,measure){
 const [l,t,r,b]=bounds;
 const g=font/13;
 const dist=(p,q)=>Math.hypot(p.x-q.x,p.y-q.y);
 const inside=(q,p)=>p.x>=q.l&&p.x<=q.r&&p.y>=q.t&&p.y<=q.b;
 const cross=(a,b,c)=>(b.x-a.x)*(c.y-a.y)-(b.y-a.y)*(c.x-a.x);
 const through=(a,b,c,d)=>cross(a,b,c)*cross(a,b,d)<0&&cross(c,d,a)*cross(c,d,b)<0;
 function cuts(a,b,q){
   if(Math.max(a.x,b.x)<q.l||Math.min(a.x,b.x)>q.r||Math.max(a.y,b.y)<q.t||Math.min(a.y,b.y)>q.b)return false;
   if(inside(q,a)||inside(q,b))return true;
   const a1={x:q.l,y:q.t},b1={x:q.r,y:q.t},a2={x:q.l,y:q.b},b2={x:q.r,y:q.b};
   return through(a,b,a1,b1)||through(a,b,a2,b2)||through(a,b,a1,a2)||through(a,b,b1,b2);
 }
 const overlap=(q,z)=>q.l<z.r&&q.r>z.l&&q.t<z.b&&q.b>z.t;
 const nearest=(d,lo,hi)=>Math.max(lo,Math.min(hi,d));
 const front=points.filter(p=>p.front).sort((a,b)=>a.x-b.x);
 const blocked=points.map(p=>({l:p.x-7*g,t:p.y-7*g,r:p.x+7*g,b:p.y+7*g}));
 const crowded=p=>points.filter(v=>Math.abs(v.x-p.x)<95*g&&Math.abs(v.y-p.y)<60*g).length;
 const order=[...points].map(p=>({p,c:crowded(p)})).sort((a,b)=>b.c-a.c||Number(b.p.front)-Number(a.p.front)||a.p.x-b.p.x).map(z=>z.p);
 const labels=new Map();
 function best(p,iter){
  const width=measure(p),height=font*1.16;
  const used=[...labels.values()];
  let winner,bad=Infinity;
  function add(x,y,extra){
    const q={l:x-3*g,t:y-height*.5-g,r:x+width+3*g,b:y+height*.5+g};
    if(q.l<l||q.r>r||q.t<t||q.b>b||blocked.some(k=>overlap(q,k))||used.some(k=>overlap(q,k)))return;
    const target={x:nearest(p.x,q.l,q.r),y:nearest(p.y,q.t,q.b)};
    let d=dist(p,target)/g;
    if(d>14&&Math.abs(p.x-target.x)>7){
      target.y=nearest(target.y,q.t+5*g,q.b-5*g);
      d=dist(p,target)/g;
    }
    let score=d+extra+(d>15?12:0);
    if(score>=bad)return;
    for(let i=1;i<front.length;i++)if(cuts(front[i-1],front[i],q))score+=63;
    const leader=d>=14;
    for(const z of used){
      if(z.leader&&cuts(z.p,z.target,q))score+=70;
      if(leader&&cuts(p,target,z))score+=120;
      if(leader&&z.leader&&through(p,target,z.p,z.target))score+=88;
    }
    if(leader)for(let i=0;i<blocked.length;i++)if(points[i]!==p&&cuts(p,target,blocked[i]))score+=70;
    for(const pt of points)if(pt!==p&&dist(pt,{x:x+width*.5,y})<dist(p,{x:x+width*.5,y})*.9)score+=leader?2:8;
    if(score<bad){
      bad=score;winner={...q,p,x,y:y+font*.34,leader,target,score}
    }
  }
  for(const v of [0,-1,1,-2,2,-3,3,-4,4,-5,5,-6,6,-7,7,-8,8,-9,9,-10,10,-11,11,-12,12]){
   if(Math.abs(v)*13>bad+15)break;
   const y=p.y+v*height*1.13;
   for(const u of [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16]){
    if(u*10>bad+5)break;
    const d=(11+u*11)*g;
    const penalty=(u>0?2:0)+(v===0?0:1);
    add(p.x+d,y,penalty);
    add(p.x-d-width,y,penalty+.3);
    if(u===0&&v){
      add(p.x-width*.5,y,2);
      add(p.x-width*.15,y,3);
      add(p.x-width*.85,y,3)
    }
   }
  }
  if(!winner){
    for(let yy=t+height*.5+g;yy<=b;yy+=3*g)
      for(let xx=l+3*g;xx<r-width;xx+=5*g)add(xx,yy,4);
  }
  if(winner)labels.set(p.k,winner);
 }
 for(const p of order)best(p,0);
 for(let i=0;i<2;i++)for(const p of [...order].sort((a,b)=>(labels.get(b.k)?.score||0)-(labels.get(a.k)?.score||0))){
    labels.delete(p.k);best(p,i+1);
 }
 return labels;
}
if(typeof module!=='undefined')module.exports=placeLabels;
