'use strict'
// The cinema facade, vehicle and their images on the road are separate
// optical layers. Ground coordinates are in the foreground image plane.
const {sin,cos,PI,abs,hypot,max,min,sqrt,floor,exp,atan2,tau,clamp,smooth,mix,fract,wrap,rng,hash,noise,gauss,byte}=require('./math')
const {start,rgb,grad,radial,rect,oval,ink,draw,line,spline,curve,halo,bloom,createCanvas}=require('./art')

function bulb(g,x,y,r,lum=1,warm=true){
    g.save();g.globalCompositeOperation='lighter'
    oval(g,x,y,r*5,r*5,radial(g,x,y,r*5,
        warm?rgb(255,140,32,lum*.81):rgb(91,210,255,lum*.79),'rgba(10,10,15,0)'))
    oval(g,x,y,r,r,warm?rgb(255,232,154,lum):rgb(178,236,255,lum))
    g.restore()
}
function town(g,t){
    rect(g,0,0,1920,1080,grad(g,0,0,0,630,'#0d2852','#25538a','#6298b7','#96c5d5'))
    const r=rng(26)
    for(let layer=0;layer<3;layer++){
        let x=0
        while(x<1580){
            let w=45+82*r(),y=171+112*layer+r()*169
            let c=['#426895','#325780','#235176'][layer]
            rect(g,x,y,w,594-y,c)
            rect(g,x+w*.25,y-22,w*.6,25,c)
            rect(g,x+w*.65,y-r()*102,2,108,c)
            for(let j=0;j<11;j++)for(let i=0;i<5;i++){
                let xx=x+9+i*w*.18,yy=y+j*31+10
                if(yy>538)continue
                rect(g,xx,yy,5+r()*6,12,r()<.11?rgb(244,180,106,.35):rgb(21,54,95,.22))
            }
            x+=w
        }
    }
    rect(g,0,129,1600,476,grad(g,0,143,0,587,'rgba(55,97,142,0)','rgba(51,109,155,.38)','rgba(122,180,204,.86)'))
    // Utility wires and sagging lines in silhouette.
    for(let n=0;n<7;n++){
        const x=577+n*45,y=288+n*38
        line(g,x,y,x+8,619,'#153457',max(2,8-n))
        line(g,x-20,y+14,x+32,y+14,'#153457',4)
        if(n<5)for(let i=0;i<4;i++){
            draw(g,[[x-18+i*13,y+12],[x+i*13,y+69,x+30+i*13,y+51]],null,'#143551',1)
        }
    }
    for(let n=0;n<6;n++)draw(g,[[472,5+n*33],[866,515+n*23,1482,22+n*13]],null,rgb(4,22,42,.79),1.52+n*.26)
    for(let n=0;n<28;n++){
        let x=627+r()*420,y=523+r()*75
        rect(g,x,y,6,608-y,'#143655')
        bulb(g,x+3,y+1,1+r()*3,.8,r()<.53)
    }
}
function palm(g,x,y,s,wind){
    g.save();g.translate(x,y);g.scale(s,s)
    draw(g,[[23,520],[43,255,-8,117,0,0],[-7,0],[1,93,21,199,-5,520]],'#0a243e')
    const r=rng(62)
    for(let j=0;j<14;j++){
        const a=j/14*tau,dx=(90+92*r())*cos(a),dy=(23+93*r())*sin(a)
        let p=[[0,0],[dx*.55,dy*.44-56],[dx,dy+39+wind*4]]
        curve(g,p,null,'#0a243e',3.4)
        for(let i=1;i<=29;i++){
            let u=i/30,l=spline(p,u),v=(i&1)?1:-1
            let end=[l[0]+v*(4+13*r())+14*wind*sin(u*PI),l[1]+(11+35*r())*sin(u*PI)]
            draw(g,[l,[l[0]+v*6,l[1]+17,end[0],end[1]],spline(p,min(1,u+.041))],'#0a253f')
        }
    }
    g.restore()
}
function balconies(g,x,y,s){
    g.save();g.translate(x,y);g.scale(s,s);g.transform(1,.21,0,1,0,0)
    rect(g,-250,-732,265,755,grad(g,-250,0,0,0,'#0b213d','#1b3b57','#0c2442'))
    for(let j=0;j<6;j++){
        let top=-714+119*j
        rect(g,-250,top,263,12,'#0b192d')
        for(let k=0;k<4;k++){
            let x=-238+k*63
            rect(g,x,top+13,43,80,rgb(5,17,33,.8))
            rect(g,x+4,top+16,35,49,hash(k,j)<.34?'#ae6550':'#123953')
            rect(g,x+21,top+16,3,53,'#0c1932')
            rect(g,x,top+44,45,3,'#0c1932')
            if(k===2){
                rect(g,x-11,top+63,51,30,'#43627c')
                oval(g,x+4,top+77,10,10,'#192d44')
                for(let l=0;l<6;l++)line(g,x+21,top+69+l*3,x+34,top+69+l*3,'#102138')
            }
        }
        rect(g,-257,top+101,278,12,'#020e20')
        rect(g,-257,top+99,278,3,'#407293')
        rect(g,-257,top+68,278,4,'#061428')
        for(let i=0;i<32;i++)rect(g,-255+8*i,top+68,2,34,'#061428')
    }
    g.restore()
}
function stall(g,x,y,s,j,t){
    const rand=rng(511*j+48)
    g.save();g.translate(x,y);g.scale(s,s)
    rect(g,-264,-213,271,230,'#071526')
    for(let k=0;k<4;k++){
        let x=-44-67*k
        rect(g,x,-162,64,99,grad(g,x,-162,x,-61,'#b66935','#381f29','#111421'))
        line(g,x,-213,x,0,'#060f1f',6)
        for(let m=0;m<3;m++){
            line(g,x+12*m,-155,x+12*m,-105,'#190e18',1.8)
            for(let z=0;z<6;z++)oval(g,x+12*m+4*rand(),-148+8*z,4+rand()*2,6,
                ['#bd5130','#ee9a47','#52704a'][m])
        }
        rect(g,x,-56,57,48,'#271821')
        for(let m=0;m<4;m++)rect(g,x+2,-51+10*m,51,5,'#533335')
    }
    for(let m=0;m<118;m++){
        let a=rand()*237-239
        let z=rand()*31-92+11*sin(.053*a)
        oval(g,a,z,4+rand()*6,5+rand()*4,['#527050','#d7792f','#8f2325','#f0a34c'][floor((a+240)/61)])
    }
    rect(g,-241,-60,257,7,'#c08048')
    rect(g,-241,-54,257,4,'#241723')
    for(let m=0;m<2;m++){
        let x=-51-143*m
        line(g,x,-223,x,-152,'#0b1321',2)
        bulb(g,x,-149,7,.97,j%3!==0)
    }
    // Glazed canvas awning and a scalloped wet fringe.
    for(let m=0;m<9;m++){
        const x=-300+m*34,y1=-176+x*.127
        const a=['#741b35','#0b514e','#ab392d','#153f7a'][j%4],c=m%2?'#b7947e':a
        draw(g,[[x+9,y1-61],[x+44,y1-57],[x+34,y1+4],[x,y1]],grad(g,x,y1-61,x,y1,'#151e37',c))
        draw(g,[[x,y1],[x+34,y1+4],[x+33,y1+24],[x+14,y1+31,x,y1+20]],c)
        line(g,x,y1,x+34,y1+4,'#7aabc5',1.8)
        for(let l=0;l<3;l++){
            let z=fract(t*(2+rand())+rand())
            line(g,x+9,y1+18+z*92,x+7,y1+31+z*92,'rgba(166,217,235,.34)',1.4)
        }
    }
    line(g,4,-178,-2,2,'#041023',7)
    g.restore()
}
function walk(g,x,y,s,j,t){
    g.save();g.translate(x,y);g.scale(s,s)
    const a=sin(t*(5.7+hash(j)*1.5)+j*9)
    line(g,0,-41,12*a,0,'#071326',7)
    line(g,0,-41,-12*a,0,'#020d20',8)
    oval(g,0,-71,9,11,'#0d1527')
    draw(g,[[-7,-62],[7,-63],[12,-22],[-14,-23]],j%3===0?'#471730':'#0e1a2d')
    line(g,11,-94,9,-44,'#020d20',2)
    line(g,-4,-58,9,-43,'#2c2434',5)
    line(g,-11,-56,-13+3*a,-35,'#0e1928',4)
    oval(g,3,-67,5,6,'#3c2430')
    line(g,-6,-61,-9,-34,'#463044',1.3)
    g.translate(0,-77-6*hash(j,1));g.rotate(.31*(hash(j,2)-.5)+.026*a);g.translate(0,77)
    g.scale(.87+.21*hash(j,4),1)
    const shade=['#1a2338','#882a3e','#a46635','#11425d'][j%4]
    draw(g,[[-43,-71],[-30,-107,34,-108,51,-69],[27,-79,19,-68],[-4,-79,-12,-69],[-27,-76,-43,-71]],
       grad(g,0,-95,0,-69,shade,'#101725'),'#477996',1)
    for(let n=0;n<4;n++)draw(g,[[3,-96],[-24+n*20,-91,-39+n*27,-73]],null,'rgba(213,192,197,.23)',1)
    g.restore()
}
function market(g,t){
    palm(g,1059,246,.83,.43*sin(t*1.5))
    palm(g,646,295,.59,.54*sin(t*1.8))
    for(let j=6;j>=0;j--){
        let s=1.42*.74**j,x=735-468*.74**j
        balconies(g,x,641,s)
        stall(g,x+26,599+58*.74**j,s,j,t)
    }
    for(let i=0;i<5;i++)walk(g,94+97*i+13*t,679-12*i,1.7-.26*i,i,t)
    palm(g,257,29,1.32,.74*sin(t*1.8))
}
function deco(g,t){
    // The high, fluted tower and the side plane receding up the street.
    draw(g,[[847,590],[847,358],[1037,219],[1118,206],[1118,92],[1580,-150],[1970,-42],[1970,672]],
        grad(g,1044,37,1595,650,'#174462','#141e3b','#422641','#1b1d37'))
    for(let j=0;j<15;j++){
        let x=869+j*26,y=368-j*17
        rect(g,x,y,14,601-y,'#07182c')
        rect(g,x,y+3,3,598-y,'#496381')
        line(g,x+7,y+27,x+7,412,'#bf7446',2)
    }
    for(let j=0;j<30;j++){
        const x=1157+j*27,y=123-j*13
        rect(g,x,y,22,405-y,grad(g,x,y,x+24,y,'#2f394e','#151e35','#091527'))
        rect(g,x+4,y,2,382-y,j%6===0?'#5ff6ff':'#35647e')
    }
    for(let j=0;j<7;j++){
        let x=1467+j*33
        rect(g,x,-123,26,408,grad(g,x,0,x+30,0,'#4f2730','#eb6946','#821e29','#492035'))
        rect(g,x+10,-143,5,396,'#ffce79')
    }
    // Entry doors and sunken foyer.
    rect(g,1115,252,855,405,'#25152a')
    for(let j=0;j<7;j++){
        const x=1124+j*122,y=386-12*j
        rect(g,x,y,111,247+12*j,grad(g,x,y,x,628,'#8a3741','#f29844','#c16233','#452238'))
        for(let i=0;i<2;i++){
            rect(g,x+8+i*51,y+69,42,172+12*j,'#271d30')
            rect(g,x+12+i*51,y+75,34,147+12*j,grad(g,x,y,x,608,'#dd7634','#914c36','#472036'))
            line(g,x+41+i*51,y+131,x+41+i*51,y+167,'#e89048',3)
        }
        for(let k=0;k<3;k++)line(g,x+8,y+67+87*k,x+104,y+67+87*k,'#161529',6)
        for(let k=0;k<5;k++)line(g,x+6+23*k,y+6,x+6+23*k,y+68,'#211324',5)
    }
    for(let j=0;j<4;j++){
        let x=1081+j*247
        rect(g,x,289,54,360,grad(g,x,291,x+54,291,'#49152b','#c4643e','#35152a','#190e24'))
        for(let i=0;i<3;i++)rect(g,x+8+5*i,317,1,309,'#f09555')
        rect(g,x-4,607,62,40,'#29182d')
        rect(g,x-7,619,68,3,'#b4513a')
        oval(g,x+28,416,17,23,'#fed788')
        bulb(g,x+28,416,14,.81)
    }
    for(let j=0;j<4;j++){
        draw(g,[[987-j*19,588+j*11],[1970,628+j*19],[1970,653+j*19],[979-j*17,603+j*11]],
           j%2?'#482639':'#140e21','#8d5440',2)
    }
    // Fluted bronze lintels, projecting lamp brackets and balcony trim.
    for(let i=0;i<19;i++){
        let x=1123+44*i,y=452-i*3
        rect(g,x,y-7,5,153,'rgba(252,155,80,.12)')
        for(let j=0;j<3;j++)line(g,x+6,y+31*j,x+14,y+5+31*j,'rgba(255,192,112,.27)',1.4)
    }
    // Projecting canopy. A perspective transform keeps every trim and chaser
    // on the same oblique face.
    draw(g,[[992,357],[1960,219],[1990,337],[1115,426]],grad(g,1237,250,1264,446,'#341220','#9a4334','#1b1228'))
    for(let n=0;n<4;n++)for(let j=0;j<34;j++){
        let x=1010+j*28+27*n,y=360+17*n-4*j
        bulb(g,x,y,3.6,.56)
    }
    g.save();g.translate(983,257);g.transform(1,-.167,0,1,0,0)
    rect(g,-16,-35,1030,144,grad(g,0,-34,0,109,'#120d22','#611d37','#1e1525','#9f3534','#2d192b'))
    for(let [height,h,c] of [[-34,4,'#291b2c'],[-26,4,'#e19243'],[-15,98,'#481229'],[-10,87,'#cf3934'],[-4,74,'#2b1028'],[2,62,'#a42831'],[11,44,'#3d1732'],[82,5,'#f2a040'],[94,8,'#3a0e29'],[105,3,'#ffc762']]){
        rect(g,-12,height,1010,h,c)
    }
    for(let i=0;i<49;i++){
        const x=i*20
        draw(g,[[x,34],[x+10,18],[x+20,34],[x+10,49],[x,34]],i%2?'#991f33':'#511b32','#df6441',2)
        bulb(g,x+10,34,2.6,.73)
    }
    // Sunburst medallion with concentric brass rings and a winged Deco peak.
    g.save();g.translate(504,28)
    for(let j=0;j<3;j++){
        draw(g,[[-232+j*22,-28+j*19],[0,-3+j*19],[232-j*22,-28+j*19],[115,4+j*20],[0,24+j*18],[-115,4+j*20]],
            '#b5352e','#ffd268',3,true)
    }
    for(let j=0;j<19;j++){
        let a=(j-9)*.147,dx=sin(a),dy=-cos(a),len=132+24*(j%2)
        draw(g,[[dx*42,dy*42],[dx*len-6*cos(a),dy*len-6*sin(a)],[dx*(len+13),dy*(len+13)],[dx*len+6*cos(a),dy*len+6*sin(a)]],
            '#fd8a2d','#ffe27d',2)
        bulb(g,dx*(len+13),dy*(len+13),4,.79)
    }
    for(let j=0;j<6;j++)oval(g,0,1,89-j*8,89-j*8,['#1c172e','#f5aa44','#601431','#e84036','#2d1530','#e9913e'][j])
    for(let j=0;j<5;j++)oval(g,27*cos(j*tau/5),1+27*sin(j*tau/5),11,11,'#361532')
    oval(g,0,1,7,7,'#3e1527')
    g.restore()
    for(let row=0;row<2;row++)for(let i=0;i<53;i++){
        const phase=fract((i*(row?1:-1)-t*16)/9)
        const l=.37+.63*smooth(.14,.77,phase)
        bulb(g,-8+i*19.5,row?97:-30,3.6+l*1.55,l)
    }
    g.restore()
    for(let j=0;j<7;j++)walk(g,1051+j*119-16*t+57*(hash(j,8)-.5),609+j*9+17*hash(j,4),.88+j*.063+.26*hash(j,7),j+2,t*.83)
}

function drive(t){
    const a=max(0,t-3.58),s=1.92/(6.035-t),x=796+38*sin(t*.8)-27*t-352*a*a*a
    return {x,y:566+153*s,s,turn:smooth(3.05,5.41,t)}
}
function auto(g,t,car){
    let {x,y,s,turn}=car
    const dip=1.3*sin(29*t)+7*gauss((t-4.06)*17)-5*gauss((t-4.22)*14)
    g.save();g.translate(x,y);g.scale(s,s)
    const cyan='#6286a2'
    function wheel(x,y,sx,r){
        g.save();g.translate(x,y-r);g.scale(sx,1)
        oval(g,0,0,r,r,'#04080f',0,'#172334',3)
        oval(g,0,0,r*.61,r*.64,'#1f2b3c',0,'#3d4c60',3)
        oval(g,0,0,r*.51,r*.51,'#0c1422')
        oval(g,0,0,r*.22,r*.22,'#65565a')
        for(let i=0;i<6;i++){
            let a=i*PI/3-t*14
            oval(g,.37*r*cos(a),.37*r*sin(a),r*.05,r*.05,'#111020')
        }
        g.restore()
    }
    const front=1-.31*turn, depth=87+281*turn
    const side=118*front
    wheel(-135*front+.61*depth,-25,.69,53)
    wheel(side+depth*.87,-28,.65+.32*turn,57)
    g.save();g.translate(0,dip);g.rotate(-.014*sin(3*t)-.021*turn)
    // Receding passenger compartment.
    g.save();g.translate(side,0);g.scale(depth/300,1)
    draw(g,[[-25,-441],[82,-455],[295,-423,317,-399,324,-329],
      [333,-143],[320,-94],[276,-72],[10,-61],[-8,-122]],grad(g,0,-451,0,-82,'#2b3447','#0b1220','#060a14','#1d2431'),'#061020',3)
    draw(g,[[44,-350],[199,-349],[274,-327],[284,-177],[39,-147]],
        grad(g,0,-354,0,-147,'#121621','#313344','#a75531','#10121c'))
    draw(g,[[28,-342],[173,-341],[169,-185],[31,-150]],'#081525')
    for(let j=0;j<2;j++){
        oval(g,196+j*48,-274+j*26,23,30,'#130f16')
        oval(g,185+j*48,-227+j*19,31,46,'#141523')
    }
    draw(g,[[50,-356],[57,-395],[297,-371],[321,-338],[310,-271],[285,-270],[281,-319],[78,-329],[74,-102],[28,-106]],
        grad(g,12,-382,296,-328,'#ffb43d','#cc6413','#ffbb42','#af4b12'))
    draw(g,[[29,-147],[292,-174],[308,-122],[32,-97]],'#0a1120','#384459',3)
    line(g,57,-165,299,-192,'#ec8724',4)
    line(g,178,-340,182,-180,'#e69d52',6)
    line(g,99,-388,268,-372,cyan,2)
    line(g,65,-86,282,-106,'#716d64',4)
    draw(g,[[196,-79],[199,-151,284,-173,312,-96]],null,'#262b38',13)
    draw(g,[[196,-78],[204,-156,285,-163,310,-96]],null,'#8f7048',3)
    g.restore()
    g.scale(front,1)
    // Vinyl rain hood, painted cowl, screen surround and rubber seals.
    draw(g,[[-169,-124],[-169,-358],[-164,-444,-137,-464,-73,-468],
        [99,-470],[147,-468,175,-425,178,-390],[174,-110],[142,-70],[-118,-65],[-169,-124]],
        grad(g,-147,-418,132,-173,'#071225','#263749','#050b15','#121b26'),'#040a12',5)
    draw(g,[[-166,-380],[-155,-460,-128,-465,-10,-466],[102,-467,152,-457,168,-389],[102,-433,-119,-424,-166,-380]],
        grad(g,0,-463,0,-394,'#30425a','#07111e','#030913'))
    for(let i=0;i<7;i++){
        let y=-450+5*i
        draw(g,[[-104,y+12],[-6,y-10,127,y+7]],null,'rgba(99,119,152,.32)',.67)
    }
    draw(g,[[-164,-355],[-143,-421,-81,-423,-8,-422],[126,-422,152,-410,169,-372],
        [173,-202],[141,-178],[-154,-177],[-172,-217]],
        grad(g,-158,-376,141,-213,'#8c480e','#ffa920','#ffcb3e','#d5790b','#ffc84a'),'#201211',3)
    draw(g,[[-143,-357],[-136,-393,-107,-399,-5,-399],[95,-399,143,-393,146,-352],[149,-243],
        [144,-216,97,-218,-5,-218],[-116,-218,-145,-219,-145,-248]],
        grad(g,0,-399,0,-227,'#152940','#355673','#1b2433','#090e1b'),'#080d18',9)
    // Driver and handlebars behind wet glass.
    draw(g,[[-94,-230],[-83,-292,-52,-286,-37,-294],[-10,-317,7,-296,19,-290],[51,-280,55,-272,84,-227]],'#0c1623')
    oval(g,-13,-318,32,40,'#15131a',-.09)
    oval(g,-13,-341,32,17,'#080f19')
    draw(g,[[-33,-329],[-27,-286,15,-276,14,-323],[7,-313,-18,-324,-33,-329]],'#58342a')
    draw(g,[[-33,-305],[-25,-288,7,-281,11,-307],[-4,-312,-10,-299,-33,-305]],'#09111c')
    line(g,-68,-244,72,-245,'#080c14',8)
    line(g,-55,-250,-29,-272,'#3f3339',11)
    line(g,64,-246,32,-275,'#352e32',11)
    draw(g,[[-139,-359],[-126,-389,-98,-394,-29,-394],[-86,-232],[-127,-231],[-140,-242,-139,-359]],
       'rgba(130,204,239,.19)')
    draw(g,[[92,-385],[123,-381,138,-372,140,-342],[112,-229],[55,-225]],'rgba(179,218,248,.15)')
    const rnd=rng(819)
    for(let i=0;i<172;i++){
        const x=rnd()*269-134,y=-377+wrap(rnd()*136+39*t,136)
        line(g,x,y,x-.5,y+rnd()*8,'rgba(175,219,251,.44)',.68)
    }
    line(g,-24,-317,-14,-319,'#32252a',2.6)
    line(g,-4,-319,6,-319,'#32252a',2.6)
    oval(g,-19,-316,1.9,1.2,'#c18a60');oval(g,1,-316,1.9,1.2,'#c18a60')
    line(g,-9,-315,-12,-309,'#9d6340',1.8)
    line(g,-8,-309,-12,-309,'#9d6340',1.4)
    line(g,-17,-299,-6,-299,'#865745',2.2)
    line(g,-61,-248,-51,-250,'#714737',10)
    line(g,56,-249,66,-247,'#6c4032',10)
    const a=-.80+.64*sin(t*6)
    line(g,107,-220,107+147*sin(a),-221-148*cos(a),'#030713',5)
    line(g,107+74*sin(a),-221-74*cos(a),107+163*sin(a),-221-163*cos(a),'#071019',9)
    for(let n of [-1,1]){
        line(g,n*160,-280,n*212,-298,'#030817',7)
        oval(g,n*210,-308,19,30,'#0b101b',-.29*n,'#566376',2)
        oval(g,n*216,-312,5,21,'#24374b',-.27*n)
        oval(g,n*119,-178,26,21,'#0c111b',0,'#462d20',4)
        oval(g,n*119,-178,19,13,'#a5470c')
        bulb(g,n*119,-178,7,.81)
    }
    rect(g,-42,-440,83,21,'#0b1017')
    rect(g,-35,-439,69,14,'#f2a91c')
    draw(g,[[-163,-119],[-127,-159,-73,-173,-3,-170],[99,-169,130,-152,155,-112],[131,-80],[-133,-78]],
      grad(g,0,-168,3,-73,'#344050','#101c2f','#030612'),'#14121f',3)
    draw(g,[[-151,-93],[-46,-77,72,-78,150,-94]],null,'#787b81',7)
    oval(g,-3,-144,43,43,'#071323',0,'#697380',6)
    oval(g,-3,-144,33,33,'#ffecad')
    g.restore()
    wheel(-6,0,.42+.19*turn,56)
    draw(g,[[-54,-54],[-51,-112,-25,-115,0,-115],[34,-115,49,-106,54,-60],[27,-88,-25,-90,-54,-54]],
      grad(g,-48,-77,37,-69,'#a8530e','#ffbf22','#ffd863','#935517'),'#1b1520',3)
    for(let i=0;i<8;i++){
        const y=-41+4.9*i
        line(g,-17,y,8,y-2,'#26334a',1.7)
    }
    // Multi-scale headlamp bloom.
    let cy=-144+dip
    g.save();g.globalCompositeOperation='lighter'
    for(let [r,a] of [[243,.3],[137,.68],[74,1]])halo(g,-3,cy,r,rgb(255,181,76,a))
    oval(g,-3,cy,34*front,34,'#fff5d1')
    oval(g,-3,cy,233,2.3,grad(g,-236,0,231,0,'rgba(255,151,50,0)','#fce89c','rgba(255,151,50,0)'))
    g.restore()
    g.restore()
}

function reflections(g,img,rig,car,t){
    const w=img.width,h=img.height,dx=1920/w,dy=1080/h
    const src=img.data(),auto=rig.data()
    const pic=g.getImageData(0,0,w,h),out=pic.data
    const {x:cx,y:cy,s}=car
    const ex=t-4
    for(let j=floor(572/dy);j<h;j++){
        const y=(j+.5)*dy,z=y-575
        for(let i=0;i<w;i++){
            const x=(i+.5)*dx
            const horizon=589+.044*abs(x-737)+.052*max(0,x-1100)
            if(y<horizon)continue
            const a=noise(x/169+t*.28,z*.082+t*1.4)-.5
            const b=noise(x/62+t*.58,z*.318-t*2.5)-.5
            const c=noise(x/14,z*.87+t*3)-.5
            let d=hypot((x-619)*.6,(y-712)*2.4)-ex*433
            let ripple=ex>0?sin(d*.112)*gauss(d/(96+ex*118))*exp(-ex*.87):0
            const strength=min(1,(y-horizon)/132)
            const offset=(a*183+b*164+c*52+ripple*121)*strength
            let ix=clamp(floor((x+(b*62+c*11+a*43)*strength)/dx),0,w-1)
            let iy=clamp(floor((2*horizon-y+offset)/dy),0,h-1)
            const k=4*(iy*w+ix),p=4*(j*w+i)
            let br=.50+b*.31+c*.19
            const l=min(src.length-4,k+4*w),m=max(0,k-4*w)
            let red=(src[k]*.58+.21*(src[l]+src[m]))*br+5
            let green=(src[k+1]*.58+.21*(src[l+1]+src[m+1]))*br+14
            let blue=(src[k+2]*.58+.21*(src[l+2]+src[m+2]))*(br+.14)+23
            if(t<5.6&&y>=cy){
                let u=clamp(floor((2*cy-y+offset*.79)/dy),0,h-1),q=4*(u*w+ix)
                let mixin=auto[q+3]/255
                red=mix(red,auto[q]*.56,mixin)
                green=mix(green,auto[q+1]*.59,mixin)
                blue=mix(blue,auto[q+2]*.66+8,mixin)
                const fall=(y-cy)/max(55,s*250)
                const beam=18+60*s+22*fall
                const glint=gauss((x-cx+b*80+ripple*20)/beam)*(1.7+b+c+.3*ripple)*exp(-fall*.69)
                red+=glint*192;green+=glint*126;blue+=glint*43
            }
            const glow=gauss((x-1343+a*139)/190)+gauss((x-1838+b*62)/135)
            const light=strength*(.61+b+c*.8)*glow
            out[p]=byte(red+light*95);out[p+1]=byte(green+light*39);out[p+2]=byte(blue+light*8)
        }
    }
    g.save();g.resetTransform();g.putImageData(pic,0,0);g.restore()
}
function rain(g,t){
    let r=rng(500)
    for(let i=0;i<4300;i++){
        let z=r()**2
        let x=wrap(r()*2360-t*(203+331*z),2360)-230
        let y=wrap(r()*1370+t*(1027+1983*z),1370)-166
        let len=12+67*z
        line(g,x,y,x-.174*len,y+len,rgb(183,218,254,.064+.207*r()),.51+1.44*z)
    }
    for(let i=0;i<116;i++){
        let x=997+926*r(),y=362-.166*(x-983)
        let a=wrap(t*(1.56+r())+r())
        line(g,x-14*a,y+178*a,x-16*a,y+178*a+11*r(),rgb(255,217,161,.44*(1-a)),1.2)
    }
    for(let i=0;i<750;i++){
        let x=1920*r(),a=r(),y=674+421*a
        let u=wrap(t*(1.3+.9*r())+r())
        let w=(4+40*a)*u
        const col=rgb(183,224,255,(1-u)*.35)
        oval(g,x,y,w,.102*w,null,0,col,1.1+.52*a)
        if(u<.32)for(let k=0;k<3;k++)line(g,x+w*(k-1),y,x+w*(k-1)*2,y-u*44*(1+a),col,1.25)
    }
}
function splash(g,t,c){
    let r=rng(76)
    // A steady low bow wave follows the tire before the deep puddle.
    if(t<5.35){
        for(let i=0;i<232;i++){
            let u=fract(t*4+r())
            let dir=i%2?1:-1,s=c.s
            let x=c.x+dir*s*(11+u*167*r()),y=c.y-s*(u*(1-u)*143*r()+u*17)
            line(g,x,y,x+dir*s*4,y-(1-2*u)*12*s,rgb(156,215,247,.54*(1-u)),s*2)
        }
    }
    if(t<4)return
    // Shock rings keep spreading after the suspension has passed.
    let age=t-4
    let impact=drive(4)
    for(let j=0;j<21;j++){
        let dt=age-.017*j
        if(dt<0)continue
        oval(g,impact.x-12*j,impact.y+1.8*j,dt*614,dt*143,null,.028,rgb(160,214,253,.26*exp(-dt)),1+2*exp(-dt))
    }
    for(let dir of [1,-1])for(let i=0;i<11;i++){
        let a=age-.014*i, duration=.78+i*.023
        if(a<=0||a>duration)continue
        let k=a/duration,alpha=(1-k)**.43
        let src=drive(4+i*.014),x=src.x,y=src.y+i*3
        let L=[],R=[],P=[]
        for(let j=0;j<=57;j++){
            let u=j/57
            const v=1-.68*u
            let dx=(277+24*i+177*u)*a+68*sin(u*3.6)*sin(k*PI)
            let dy=sin(k*PI)*(44+340*v+sin(i*.9)*29+49*noise(u*13,i))
            L.push([x+dir*(dx+9*sin(u*11))*u,y-dy*u**.72+9*a*i])
            R.push([x+dir*(dx*u+78*u*k),y+7*a*i+.32*dy*u])
        }
        const rim=i%2?'#c6e3f3':'#91c2e2'
        draw(g,[...L,...R.reverse()],grad(g,x,y-245,x,y+38,rgb(194,227,245,alpha*.19),rgb(57,102,135,alpha*.32),rgb(42,80,111,0)))
        curve(g,L,null,rgb(176,215,240,alpha*.42),1.45)
    }
    for(let i=0;i<4860;i++){
        let dt=age-r()*.27,dir=(r()<.53?1:-1)
        let vx=(110+r()*944)*dir,vy=117+r()**.64*1308
        let gx=drive(t-dt).x+(r()-.5)*65,gy=impact.y+r()*104
        let u=dt*vy-1220*dt*dt
        if(u<=0||dt<=0)continue
        let x=gx+dt*vx,y=gy-u
        let b=hash(i,551)
        let col=dir>0&&b<.23?rgb(255,220,167,.64):rgb(183,222,255,.17+.62*b)
        line(g,x,y,x+.008*vx,y+.008*(2440*dt-vy),col,.44+b*b*3.8)
        if(b>.934){
            oval(g,x,y,3.1,2.8,'rgba(155,204,232,.24)')
            oval(g,x-1,y-1,1.3,1.6,'#ffedd0')
        }
    }
}
module.exports=function matinee(w,h,t){
    let [img,g]=start(w,h), [rig,m]=start(w,h)
    const car=drive(t)
    town(g,t)
    market(g,t)
    deco(g,t)
    rect(g,0,0,1920,705,radial(g,731,529,731,'rgba(50,135,193,.26)','rgba(66,109,183,0)'))
    if(t<5.6)auto(m,t,car)
    reflections(g,img,rig,car,t)
    g.drawImage(rig,0,0,1920,1080)
    splash(g,t,car)
    rain(g,t)
    halo(g,700,424,447,'rgba(124,181,228,.085)')
    rect(g,0,0,1920,1080,radial(g,971,565,1180,'rgba(0,0,0,0)','rgba(0,0,0,.04)','rgba(0,8,23,.48)'))
    return img
}
