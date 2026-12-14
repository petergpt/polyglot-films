'use strict'
// A copper wire engraving in motion. Coordinates are changes of pose in a
// moving frame. Stance motion and impact trails share a world-space odometer.
const {sin,cos,PI,abs,hypot,max,min,sqrt,floor,exp,atan2,tau,clamp,smooth,mix,fract,wrap,rng,hash,noise,gauss,byte}=require('./math')
const {start,rgb,grad,radial,rect,oval,ink,draw,line,spline,curve,halo,bloom,createCanvas}=require('./art')
const hoofLevel=840
const rate=1.78
function distance(q){
    const x=clamp((q-4.86)/1.8)
    return 1820*q+385*(1.8*x*x*x*(1-.5*x)+max(0,q-6.66))
}
function keys(arr,u){
    for(let j=0;j<arr.length-1;j++){
        let a=arr[max(0,j-1)],b=arr[j],c=arr[j+1],d=arr[min(j+2,arr.length-1)]
        if(u<=c[0]){
            const l=c[0]-b[0],t=(u-b[0])/l,p=t*t*(3-2*t)
            return b.slice(1).map((x,k)=>mix(x,c[k+1],p)+
               (c[k+1]-a[k+1])*l/(c[0]-a[0])*t*(t-1)**2+
               (d[k+1]-b[k+1])*l/(d[0]-b[0])*t*t*(t-1))
        }
    }
    return arr.at(-1).slice(1)
}
function joint(a,b,l1,l2,forward,limit){
    const x=b[0]-a[0],y=b[1]-a[1],L=max(1,hypot(x,y))
    let j=clamp((L*L+l1*l1-l2*l2)/(2*L),.35*L,.75*L)
    let k=forward*min(limit,sqrt(max(36,l1*l1-j*j)))
    return [a[0]+(j*x+k*y)/L,a[1]+(j*y-k*x)/L]
}
function rotate(x,y,a){return [x*cos(a)-y*sin(a),x*sin(a)+y*cos(a)]}
const offset=(p,dx,dy)=>[p[0]+dx,p[1]+dy]
const lerp=(a,b,u)=>[mix(a[0],b[0],u),mix(a[1],b[1],u)]
function plus(a,b){return [a[0]+b[0],a[1]+b[1]]}

function pose(q,fore,near){
    let strike=fore?(near?.48:.32):(near?.155:0), u=fract(q-strike)
    let e=smooth(4.85,6.55,q-u), reach=51*e
    let base=fore?1170:680, anchor=base+177+(near?44:-24)+reach*.75
    let x=anchor-(distance(q)-distance(q-u)),y=hoofLevel,angle=0
    const lift=.207
    if(u>lift){
        const back=anchor-(distance(q-u+lift)-distance(q-u))
        const lead=base+177+(near?44:-24)+51*.75*smooth(4.85,6.55,q-u+1)
        const shift=near?27:-32
        const rearKeys=[[.17,back+72,840,0],[lift,back,840,0],[.28,345-reach+shift,766,.84],
            [.407,273-reach+shift,661,1.61],[.52,356+shift,629,1.95],[.65,547+shift,658,1.64],
            [.78,763+shift,684,.97],[.897,899+shift+reach*.62,754,.04],
            [.955,lead+66,815,-.16],[1,lead,840,0],[1.05,lead-95,840,0]]
        const foreKeys=[[.17,back+72,840,0],[lift,back,840,0],[.306,871-reach+shift,739,1.35],
            [.414,931+shift,658,1.94],[.56,1083+shift,615,1.57],
            [.684,1242+shift,590,1.24],[.787,1446+shift+reach,614,.4],[.853,1531+shift+reach,683,-.19],
            [.921,lead+117,762,-.24],[1,lead,840,0],[1.046,lead-92,840,0]]
        ;[x,y,angle]=keys(fore?foreKeys:rearKeys,u)
        y=min(y,840-abs(sin(angle))*31)
    }
    const foot=[x,y],fetlock=plus(foot,rotate(-14,-61,angle))
    return {foot,fetlock,angle,u,anchor,strike}
}

function hillscape(g,q,t){
    const d=distance(q)
    rect(g,0,0,1920,1080,grad(g,0,0,0,845,'#020611','#07152b','#314962','#1e324a'))
    const rand=rng(143)
    for(let n=0;n<410;n++){
        const x=wrap(rand()*2180-d*.002,2180),y=rand()*586
        oval(g,x,y,.35+1.22*rand(),.9,rgb(182,217,255,rand()*.56))
    }
    // A long horizon, each ridge with its own parallax scale.
    for(let j=0;j<5;j++){
        let pts=[[0,860]]
        for(let x=-12;x<1950;x+=8){
            let z=x+d*(.012+.012*j+j*j*.0012)
            let y=575+47*j-149*noise(z/392,143+j*7)-59*noise(z/142,102+j*8)
                         -19*noise(z/41,350+j*2)-6*noise(z/13,55+j)
            pts.push([x,y])
        }
        pts.push([1940,860])
        draw(g,pts,['#243b55','#192d45','#132338','#0a1829','#030d1a'][j])
    }
    rect(g,0,715,1920,174,grad(g,0,715,0,872,'rgba(23,67,115,0)','#152539','#050a12'))
    for(let j=0;j<660;j++){
        const x=wrap(rand()*2150-d*(.15+.28*rand()),2150)-100,y=754+rand()*86
        line(g,x,y,x+rand()*92,y,rgb(86,140,186,rand()*.15),.2+rand()*1.4)
    }
    rect(g,0,840,1920,240,'#040913')
}
// Draw bundles between pairs of cubic guides. Coherent change of strand
// curvature describes bulging muscle without locking a rigid outline in place.
function horse(g,q,t){
    const e=smooth(4.86,6.65,q), ph=tau*q, cyc=fract(q)
    const heave=20*sin(ph-.5)-10*e+4*sin(2*ph+1)
    const pitch=-.076*cos(ph-.89)
    const rand=rng(907)
    const body=(x,y)=>[x,y+heave+(x-930)*pitch]
    let brightness=1
    const pulse=(x,y)=>gauss((t-2.97-(1480-x)*.00068-.00016*y)/.135)
    function copper(power,a=1){
        const z=power*brightness
        return rgb(26+318*z,2+77*z+102*z*z,2+16*z+65*z*z,a)
    }
    function bundle(L,R,n,amp=1,fill='#210e0c',loose=2){
        if(fill)curve(g,[...L,...R.slice().reverse(),L[0]],fill)
        for(let k=0;k<=n;k++){
            let f=k/n, edge=abs(2*f-1)**7, seed=rand()*tau
            let twist=rand()-.5, pts=[]
            for(let j=0;j<L.length;j++){
                const m=sin(j*PI/(L.length-1))
                let u=f+sin(PI*f)*(.085*sin(j*1.23+f*5)+.08*twist*m)
                pts.push([mix(L[j][0],R[j][0],u)+loose*m*sin(seed+j*1.37),
                    mix(L[j][1],R[j][1],u)+loose*m*cos(seed+j*.78)])
            }
            let shine=powHighlight(f)+edge*.48
            let middle=pts[pts.length>>1]
            const hot=pulse(middle[0],middle[1])
            const light=(.24+.61*rand()+.76*shine)*amp*(1+hot*.81)
            curve(g,pts,null,copper(light,.23+.60*rand()+.21*edge),.44+rand()*1.07+edge*.58)
        }
    }
    function powHighlight(f){return gauss((f-.17)*8)*.42+gauss((f-.78)*8)*.31}
    function thread(points,light=.86,width=1,alpha=.86){curve(g,points,null,copper(light,alpha),width)}
    function tendon(p,r,n,a,x=0){
        let l=[],v=[]
        for(let j=0;j<p.length;j++){
            let [dx,dy]=[p[min(p.length-1,j+1)][0]-p[max(0,j-1)][0],p[min(p.length-1,j+1)][1]-p[max(0,j-1)][1]]
            let m=hypot(dx,dy)||1
            let q=offset(p[j],dy/m*x,-dx/m*x)
            l.push(offset(q,dy/m*r[j],-dx/m*r[j]));v.push(offset(q,-dy/m*r[j],dx/m*r[j]))
        }
        bundle(l,v,n,a,'#27100c',1.24)
    }
    function limb(fore,near){
        const pose0=pose(q,fore,near)
        const {foot:toe,fetlock:ft,angle,u}=pose0
        brightness=near?1.05:.66
        const A=fore?body(1234+19*sin(tau*(u+.23)),423):body(680+4*sin(ph),383)
        const B=fore?
            body(...keys([[0,1214,519],[.18,1112,531],[.34,1094,524],[.54,1169,495],[.74,1251,457],[.864,1287,472],[1,1214,519]],u)):
            body(...keys([[0,784,516],[.19,672,529],[.36,620,513],[.52,653,481],[.72,818,478],[.854,833,513],[1,784,516]],u))
        const knee=joint(B,ft,fore?179:191,fore?134:147,fore?1:-1,112)
        // Hoof, coronet and pastern.
        g.save();g.translate(...toe);g.rotate(angle)
        bundle([[-24,-30],[-28,-21],[-32,-9],[-32,-1]],[[9,-27],[16,-20],[28,-7],[32,-1]],21,.79)
        thread([[-33,-2],[-16,0],[32,0]],1.22,2.4)
        thread([[-25,-25],[-1,-23],[17,-17]],1.16,2)
        g.restore()
        const ank=plus(toe,rotate(-5,-23,angle))
        // One continuous muscle envelope reaches from shoulder or hip to
        // fetlock and pastern. A second fan picks up the sliding scapula.
        let feet=[B,lerp(B,knee,.29),lerp(B,knee,.75),knee,lerp(knee,ft,.29),lerp(knee,ft,.69),ft,lerp(ft,ank,.60),ank]
        tendon(feet,[37,33,16,21,13,12,18,11,17],33,1.02)
        const kneelet=lerp(B,knee,.52)
        const m=lerp(B,knee,.86)
        const vel=atan2(knee[1]-B[1],knee[0]-B[0])
        const end=plus(m,rotate(0,7,vel))
        const out=plus(kneelet,rotate(0,24,vel))
        const under=plus(kneelet,rotate(0,-24,vel))
        if(!fore){
            const x=B[0]
            const L=[body(743,326),body(667,311),body(589,332),body(553,389),lerp(body(545,398),out,.32),
                     lerp(body(539,420),out,.61),out,end]
            const R=[body(743,326),body(775,344),body(803,394),lerp(body(810,408),offset(B,57,-10),.33),
                    lerp(body(800,446),offset(B,57,-10),.77),offset(B,46,8),under,m]
            bundle(L,R,88,.89,'#1e0c0b',3.2)
            bundle([body(729,327),body(646,333),body(591,387),offset(B,-43,-44),offset(B,-29,8),out],
                [body(729,327),body(762,354),body(764,397),offset(B,44,-54),offset(B,13,-5),under],34,.96,null)
            bundle([body(673,335),body(580,390),lerp(body(573,419),out,.51),out,end],
                [body(673,335),body(665,401),offset(B,-33,-34),kneelet,m],16,.92,null)
        }else{
            bundle([body(1136,342),body(1081,375),body(1084,433),lerp(body(1096,487),out,.12),lerp(body(1105,511),out,.58),out,end],
                [body(1136,342),body(1193,352),offset(A,12,-31),offset(A,31,4),lerp(offset(A,25,6),under,.60),under,m],59,.88,'#200d0c')
            bundle([body(1138,346),body(1114,387),offset(B,-29,-12),out,end],
                [body(1138,346),offset(A,-15,-37),offset(B,27,-19),kneelet,m],27,.97,null)
        }
        brightness=1
    }
    // Tail strands fan out in phase-delayed travelling waves.
    const dock=body(575,357)
    for(let k=0;k<207;k++){
        const f=rand(), amp=13+61*rand(), len=294+217*rand(), phase=rand()*.65
        let p=[]
        for(let j=0;j<=10;j++){
            let u=j/10, x=dock[0]-u*len, free=sin(u*PI*.62)
            let y=dock[1]-42*sin(u*PI*1.21)+u*(48+104*f-47*e)
               +free*(amp*sin(ph*.5-u*5+phase+f*1.5)+(f-.5)*73+32*cos(ph-u*6.2+f))
               +u*sin(phase+u*7+f*4)*23
            p.push([x,y+(f-.5)*44])
        }
        const hot=pulse(p[6][0],p[6][1])
        thread(p,(.43+rand()*.56)*(1+hot*1.21),.4+rand()*1.14,.18+.54*rand())
    }
    limb(false,false);limb(true,false)
    function B(points){return points.map(p=>body(...p))}
    // Poll and jaw are carried by the neck. The nod anticipates landing.
    const pitch2=.103*sin(ph-1)+.085*e+.08
    const poll=body(1422+24*e+12*cos(ph),169+30*e+21*sin(ph-1))
    const head=(x,y)=>plus(poll,rotate(x,y,pitch2))
    const H=arr=>arr.map(a=>head(...a))
    const crest=[body(820,327),body(961,347),body(1110,310),body(1203,248+e*18),offset(poll,-139,24),offset(poll,-50,-4),head(30,8)]
    const chest=[body(845,541),body(990,565),body(1169,537),body(1271,485),offset(poll,-103,221),offset(poll,1,153),head(30,73)]
    bundle([...B([[589,368],[643,315],[731,310]]),...crest],
        [...B([[589,368],[627,457],[739,495]]),...chest],131,.94,'#260d0a',4.5)
    for(let j=0;j<29;j++){
        const a=j/28
        thread(B([[764+285*a,346+6*sin(a*PI)],[793+288*a,391],[862+241*a,471],
              [854+232*a,518+20*sin(PI*a)]]),.79,1.15,.32)
    }
    bundle(B([[659,321],[780,317],[951,346],[1091,318],[1198,271]]),
           B([[659,321],[808,394],[949,430],[1115,381],[1198,271]]),27,.91,null)
    bundle([body(1164,335),body(1303,270+e*13),offset(poll,-27,45),head(38,50)],
           [body(1164,335),body(1241,409+e*13),offset(poll,-6,121),head(38,88)],39,.81,null)
    limb(false,true);limb(true,true)
    for(let i=0;i<195;i++){
        const f=rand(),length=90+176*rand()+34*e, root=spline(crest,.34+f*.608)
        let p=[],a=rand()*2
        for(let j=0;j<=7;j++){
            let u=j/7
            p.push([root[0]-length*u,root[1]-sin(u*PI*.78)*(17+19*a)
                +u*(44+16*a+26*sin(f*14+ph*.5-u*5+a*.35))+9*sin(ph-u*3+a)*u])
        }
        const hot=pulse(p[4][0],p[4][1])
        thread(p,(.48+rand()*.54)*(1+hot*1.42),.48+rand()*1.13,.23+rand()*.6)
    }
    // Ears, face and muzzle.
    for(let i=0;i<2;i++){
        const a=-44+i*49+8*sin(ph+i)
        bundle(H([[18-i*24,11],[a-19,-23],[a-14,-54],[a-5,-77+i*16]]),
            H([[40-i*24,4],[a+14,-19],[a+6,-52],[a-5,-77+i*16]]),18,.92)
    }
    bundle(H([[-22,22],[24,-3],[86,4],[122,38],[158,69],[202,103],[220,134],[223,159],[196,180]]),
        H([[-22,22],[-24,75],[-3,128],[46,151],[103,156],[146,173],[168,187],[188,189],[196,180]]),64,1,'#2e110b')
    bundle(H([[74,37],[48,51],[5,64],[3,98],[28,130],[63,138],[120,152]]),
        H([[74,37],[77,55],[92,63],[126,85],[145,123],[133,136],[120,152]]),30,.86,'#26100c')
    for(let f=0;f<27;f++){
        let n=rand()
        thread(H([[-4,6],[23,-7-n*11],[56,2-19*n],[69+31*n,14-12*n+sin(ph+4*n)*6]]),.88,.68+.9*rand())
    }
    let eye=head(86,47),nose=head(193,132)
    thread(H([[47,44],[65,32],[95,33],[115,60],[143,83],[182,114]]),1.2,2)
    oval(g,...eye,17,10,'#100909',.3,copper(1.09),1.6)
    oval(g,...offset(eye,1,0),7,7,copper(.96));oval(g,...offset(eye,2,0),6,4,"#1f0700")
    oval(g,...offset(eye,4,-3),3.4,2.7,'#fffdee')
    oval(g,...nose,18,11,'#130907',.62+pitch2,copper(1.13),2)
    thread(H([[152,148],[173,169],[197,176],[211,169]]),.16,5)
    thread(H([[153,155],[172,175],[197,180],[214,168]]),1.27,1.55)
    for(let j=0;j<10;j++){
        const p=head(188+19*rand(),176+8*rand())
        thread([p,offset(p,23*rand(),12+rand()*14)],.71,.62,.77)
    }
}
function sparks(g,q,t){
    for(let fore of [true,false])for(let near of [true,false]){
        const {anchor,u}=pose(q,fore,near)
        for(let j=0;j<94;j++){
            const r=rng(917+32*fore+near+Math.imul(j,343541))
            let v=u/rate-r()*.076
            if(v<0||v>.36)continue
            let launch=(75+875*r()),duration=launch/2100
            const speed=100+905*r(),back=distance(q)-distance(q-v*rate)
            let b=v>duration?v-duration:v,f=v>duration?.21:1
            let x=anchor-back-speed*v+(r()-.5)*85
            let y=840-min(max(0,b*(launch*f-2100*b)),155)+r()*5
            const alpha=clamp(1-v/.36)
            line(g,x,y,x+speed*.009,y+(launch*f-4200*b)*.009,rgb(255,142+95*r(),48+137*r(),alpha),.8+2.7*r())
        }
    }
}
module.exports=function courser(w,h,t,frame,total,out){
    const q=rate*t+.236
    const [img,g]=start(w,h)
    hillscape(g,q,t)
    const [silhouette,c]=start(w,h)
    horse(c,q,t)
    sparks(c,q,t)
    g.save();g.globalCompositeOperation='lighter'
    for(let [radius,opacity] of [[22,.57],[6,.63],[2.2,.43]]){
        g.filter='blur('+radius*w/1920+'px)'
        g.globalAlpha=opacity
        g.drawImage(silhouette,0,0,1920,1080)
    }
    g.restore()
    g.drawImage(silhouette,0,0,1920,1080)
    g.save();g.globalCompositeOperation='screen'
    g.filter='blur('+4*w/1920+'px)'
    g.globalAlpha=.72
    g.drawImage(silhouette,0,0,1920,1080);g.restore()
    // Fireflies of torn filament follow the wake.
    g.save();g.globalCompositeOperation='screen'
    for(let i=0;i<118;i++){
        let f=wrap(.81*t+hash(i,994)),r=hash(552,i)
        let x=473-539*f,y=378+275*(r-.48)*f+100*sin(.8*t+6*r)*f
        line(g,x,y,x+1.8+10*r,y-2,rgb(255,162+73*r,74, .42*sin(f*PI)),.9+1.3*r)
    }
    g.restore()
    const raw=img.data(),dx=1920/w,dy=1080/h,d=distance(q)
    let p=0
    for(let j=0;j<h;j++)for(let i=0;i<w;i++){
        const y=j*dy-840,x=i*dx
        let k=(j*w+i)*4
        if(y<=0){out[p++]=raw[k];out[p++]=raw[k+1];out[p++]=raw[k+2];continue}
        const wave=noise((x+d)/129,y*.23+t*2),rug=noise((x+d)/41,y*1.2)
        let s=smooth(0,52,y)
        let xx=x+(wave-.5)*s*91+(rug-.5)*22
        let yy=839-y*1.84+(noise((x+d)/217,y*.15)-.5)*s*144
        k=4*(min(j-1,max(0,floor(yy/dy)))*w+clamp(floor(xx/dx),0,w-1))
        const r=(.22+.67*rug)*(.94-.14*s)
        out[p++]=byte(3+raw[k]*r+3*wave)
        out[p++]=byte(6+raw[k+1]*r+5*wave)
        out[p++]=byte(10+raw[k+2]*r+9*wave)
    }
}
