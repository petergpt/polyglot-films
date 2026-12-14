import {type V,type Ctx,layer,glow,oval,line,keys,seed,hash,sat,fract,ease,mix,rgba,tau,sin,cos,sqrt,hypot,atan2,abs,max,min,exp,floor,ceil,PI} from "./draw.ts"

// The crest turns through a quarter ellipse then falls under gravity. A
// separate, more distant shoulder can be seen through the dark barrel.
const quarter=PI/2
const lattice=new Float32Array(1024*1024)
for(let i=0;i<lattice.length;i++)lattice[i]=hash(i)*2-1
function water(x:number,y:number){
  const i=floor(x),j=floor(y)
  const u=ease(x-i),v=ease(y-j)
  const a=(j&1023)*1024,b=((j+1)&1023)*1024,l=i&1023,r=(i+1)&1023
  return mix(mix(lattice[a+l],lattice[a+r],u),mix(lattice[b+l],lattice[b+r],u),v)
}
function field(x:number,y:number){
  return water(x,y)+.49*water(x*2.17-y*.43,y*2.17+x*.43)+.233*water(x*4.71+y*.23,y*4.71-x*.23)+.12*water(x*10.47,y*10.47)
}
function sq(x:number){return x*x}
function value(x:number){return x<0?0:x>255?255:x}
function swell(t:number){
  const bob=14*sin(t*3.3)-5*cos(t*5.7)
  const [x,y,width,height,angle]=keys(t,[
    [0,401,517,519,157,-.78],[.8,474,478,493,245,-.19],
    [1.55,545,452,498,304,.47],[2,584,447,497,324,1.046],
    [2.73,658,445,526,344,1.48],[3.28,697,447,535,351,1.806],
    [3.75,724,468,534,344,2.266],[4.36,938,474,515,325,2.75],
    [5.16,1185,491,449,280,2.86],[6,1486,503,422,207,2.95]
  ])
  return {x,y:y+bob,width,height,angle,bob,open:ease((t-.72)/1.38),breakage:ease((t-3.72)/1.89)}
}
type Wave=ReturnType<typeof swell>
function shoulder(wave:Wave,x:number,t:number){
  const {x:cx,y:cy,width:rx,height:ry,open,breakage}=wave
  const end=min(1.52,wave.angle)
  const u=(x-cx)/rx
  const grade=ease((u+.19)*.73)
  const low=cy-ry*(1.05-.176*min(1.14,abs(u))**2)
  const fall=grade*(1.05*ry+104)*(.53+.38*open)
  const roll=cy-ry*(1.03-.165*min(1.15,abs(u+.3))**2)
  const base=mix(low+fall,roll,ease((-u-.1)*.97))
  const beyond=ease((x-1020-497*breakage)/947)
  const crest=mix(base,637+wave.bob,beyond*.92)
  const curve=cy-ry*sqrt(max(0,1.114-u*u))
  const active=ease((sin(end+.07)-u)*9)*ease((u+.81)*3.6)*open
  const near=mix(crest,min(crest,curve),active)
  const rough=water(x*.011-t*.37,t*.513)*16+water(x*.043-t*1.51,t*.88)*6+water(x*.116-t*4.36,t*1.36)*3
  return [crest+rough,near+rough,active]
}
function air(w:number,h:number){
  const canvas=layer(w,h)
  const img=canvas.createImageData(w,h)
  const sx=1920/w,sy=1080/h
  const columns=new Float32Array(w*9)
  const sunX=1615,sunY=403
  return function frame(t:number,wave:Wave){
    const data=img.data
    const {x:cx,y:cy,width:rx,height:ry,angle,bob,open,breakage}=wave
    const horizon=623+bob
    const foamT=t-3.711
    for(let i=0;i<w;i++){
      const x=(i+.5)*sx,j=i*9,u=(x-cx)/rx
      const [top,near,active]=shoulder(wave,x,t)
      columns[j]=top;columns[j+1]=near
      columns[j+2]=u;columns[j+3]=active
      columns[j+4]=sin(x*.0123+t*2.5)+.51*sin(x*.037-5.3*t)
      columns[j+5]=water(x*.024-t*2.1,t*.4)+.35*water(x*.093-t*6.5,t)
      columns[j+6]=exp(-sq((x-sunX)/481))
      const age=foamT-max(0,(x-1205)/306,(1205-x)/1490)
      columns[j+7]=age
      columns[j+8]=max(0,1-exp(-max(0,age)*3.5))
    }
    let k=0
    for(let j=0;j<h;j++){
      const y=(j+.5)*sy,v=(y-cy)/ry
      const sky=sat((y-bob)/659),distance=sat((y-horizon)/460)
      const zz=7710/(max(-94,y-horizon)+138)
      const skyR=26+212*sky,skyG=71+138*sky,skyB=101+70*sky
      for(let i=0;i<w;i++,k+=4){
        const x=(i+.5)*sx,p=i*9
        const top=columns[p],near=columns[p+1],u=columns[p+2],swell=columns[p+4],light=columns[p+6]
        const cap=columns[p+7],age=columns[p+8]
        const dub=sin((x-y*.38)*.0074+2.51*t)
        const sun2=sq(x-sunX)+sq(y-sunY-bob)
        const mist=exp(-sun2/181000),scat=exp(-sun2/23600)
        let r=0,g=0,b=0
        const face=y-top
        const crestY=y-near
        const surf=y-(724+bob+18*swell+16*dub+9*columns[p+5]-89*light)
        if(face<99||crestY<27){
          const clouds=field(x*.0025+t*.049,y*.0083+t*.023)
          const cloud=26*clouds*(.34+.89*sky)+12*water(x*.0067+t*.13,y*.072)
          const sun=exp(-sun2/1182)*231+scat*83+mist*69
          const disk=229*ease((57-sqrt(sun2))*.79)
          const amber=sat(.39+mist)
          r=skyR+sun+disk+cloud+43*amber;g=skyG+sun*.71+disk+cloud;b=skyB+sun*.33+disk*.81+cloud*.9-27*amber
        }
        if((crestY>=-32||(open>0&&u>-.91&&u<1.18&&v> -1.23))&&surf<97){
          // The transmitted rear face has curved depth contours and a family
          // of upward-running capillary streaks, all attached to the water.
          const depth=sat((y-mix(top,near,open))/max(120,768+bob-mix(top,near,open)))
          const offset=x-193*cos(depth*3.23-1.03)-199*depth+26*sin(v*2.37+t)
          const s=offset*.014-t*.55,dy=y*.016+t*2.48
          const broad=field(s*.61,dy*.43)
          const flow=field(s*3+broad*.77,dy*.73)+.5*water(s*10.1,dy*2.1)
          const shear=water(offset*.038+t*.84,y*.061+flow*.47+t*5.21)
          const thin=water(offset*.123+t*1.21,y*.182+t*8.2)
          const sparkle=max(0,flow*.44+shear*.67+thin*.48+.19)**3
          const rind=water(x*.042+t*.58,y*.052+t*1.68)+.49*water(x*.166-t*4,y*.163+4*t)
          const nu=u+.024*rind+.009*flow
          const nv=v+.014*flow+.011*shear
          const right=nu>0
          const angleHere=right&&nv>0?quarter+nv:atan2(nu,-nv)
          const radial=right&&nv>0?nu-.012*nv*nv:sqrt(nu*nu+nv*nv)
          const mouth=ease((age-.11)*1.13)
          const hollow=sqrt(sq(nu-.07+.277*nv)+sq(nv*1.05-.069))
          const cavity=ease((1.066-hollow)*2.16)*open*(1-.64*mouth)
          const lowerLight=ease((y-594)*.0073)
          const under=1-.93*cavity*ease((angle-.5*nu-.66*nv+.48)*1.33)
          const sapphire=.86+.19*broad+.098*flow
          const glow=(.138+.82*(1-depth)**1.12+.27*light)*under*sapphire
          const arc=sqrt(sq(u-.03+.36*v)+sq(v-.16))
          const shaft=water(arc*29+.73*broad,dy*.29-t*.86)+.46*water(arc*71+.33*flow,dy*.34-t*1.31)
          const bands=(8*shear+6.6*thin+33*sparkle+(2+12*open*ease((arc-.43)*2.6))*shaft)*(.63+depth*.6)*(.27+.73*under)
          const back=light*(1-depth)**1.6
          const caustic=max(0,broad+flow*.38-.31)**2
          const lit=20*caustic*(.35+under)
          let R=3+12*glow+94*back*under+lit+bands*.51
          let G=16+198*glow+59*back*under+lit*1.51+bands
          let B=29+139*glow+20*back+lit*1.25+bands*.91
          const backing=sat(1.08*ease((.82-u)*1.88)+.09*open)
          const cutaway=64*open*exp(-sq((u-.84)/.262))*sat(2.49-angle)
          const blade=y-mix(top,near,backing)+rind*3.4-cutaway
          const edge=ease((23-blade)*.047)*ease((blade+7)*.2)*sat(1-1.17*cavity)
          R+=203*edge;G+=132*edge;B+=84*edge
          const a=ease((blade+5)*.34)
          r=mix(r,R,a);g=mix(g,G,a);b=mix(b,B,a)
          // Thicker breaker on the camera side. Flow lines accelerate and
          // stretch as the sheet hooks around the cylindrical air pocket.
          if(open>.001&&u>-.933&&u<1.34&&y<852+bob){
            const path=angleHere*ry,margin=(angle-angleHere)*ry+rind*14+broad*6
            const tip=ease((margin+17)/126)
            const edgeIn=.722-.045*sin(angleHere*3.1+t)-.017*broad+.054*(1-tip)
            const edgeOut=1.077+.017*broad-.078*(1-tip)
            const endRound=sq((edgeIn+edgeOut)*.5-radial)*2.15
            const cover=ease((radial-edgeIn)*55)*ease((edgeOut-radial)*63)*ease((margin+14-460*endRound)*.18)
            const alpha=cover*ease((angleHere+.94)*4.6)*open
            if(alpha>.001){
              const z=(radial-edgeIn)/(edgeOut-edgeIn)
              const curr=path*.012-t*3.18
              const grain=field(radial*12+broad*.27,curr*1.11)
              const fibre=field(radial*26+grain*.29,curr*3.1)
              const cord=water(radial*97+grain*1.62,curr*7.2)
              const color=(.42+.54*sat(z)+.103*fibre+.11*grain+.04*cord)
              const froth=sat((z-.43)*1.5+grain*.38+fibre*.36+cord*.44+(.87-tip)*1.08+angleHere*.21-.1)
              const rim=sat(1-abs(z-.10)*6.5)*.64
              const forward=sat((angleHere+.6)/2.7)
              const intensity=(.62+.38*forward)*(1+.13*dub)
              const white=228*froth+24*rim+21*cord+16*thin
              R=10+white*intensity+40*froth*light
              G=45+170*color*(1-froth*.74)+white*.86
              B=54+132*color*(1-froth*.60)+white*.87
              r=mix(r,R,alpha);g=mix(g,G,alpha);b=mix(b,B,alpha)
            }
          }
          // Lower trough darkens to indigo and returns a glancing strip of sky.
          const trough=ease((y-612-26*dub-bob)/114)*ease((885-y)/134)
          const line=trough*(.3+.18*shear+.26*thin+.16*flow+.13*rind)
          r+=line*59;g+=line*82;b+=line*88
        }
        // Choppy foreground. Increasing spacing and amplitude towards the
        // camera gives the surface an uninterrupted low grazing perspective.
        if(surf> -58){
          const u=(x-940)*zz*.000412
          const long=water(u+1.17*t,zz*.43+t*1.69)
          const med=water(3.07*u-1.37*t,zz*1.72-t*1.45+long*.791)
          const micro=water(8.7*u+1.5*t,zz*6.17-t*1.92+med*.512)
          const fine=water(u*26.8-t*3.71,zz*18.8+t+micro*1.28)
          const waves=.89*long+.64*med+.31*micro+.18*fine
          const fade=ease((surf+waves*(14+32*distance))/15)
          const sunDir=exp(-sq((x-sunX)/(127+139*distance)))
          const normals=(.41*med+.33*micro+.29*fine+.51*long)
          const fres=sat((normals+.133)*1.65)
          const spec=fres*fres*(.64+.33*med)
          const glint=sunDir*sat((normals+micro*.34-.26)*2.2)
          const green=.4+.39*waves+.47*(1-distance)
          const R=3+4*green+102*spec+281*glint+48*sunDir
          const G=14+39*green+116*spec+170*glint+31*sunDir
          const B=26+45*green+112*spec+83*glint+16*sunDir
          r=mix(r,R,fade);g=mix(g,G,fade);b=mix(b,B,fade)
          // White lace on the turbulent surface advances ahead of the bore.
          if(cap>-.37){
            const surge=sat((cap+.37)*1.2)
            const foam=field(u*6+med*.23,zz*2.91+2.14*t+.9*long)
            const volume=sat(.27+.4*med+.67*long+.18*fine+.29*micro)
            const mesh=ease((.24-abs(foam))*(5.3+3*fine))*.62
            const white=sat(volume+mesh+foam*.17-.21)*surge*fade
            r=mix(r,149+45*fine,white);g=mix(g,196+43*fine,white);b=mix(b,207+41*fine,white)
          }
        }
        // Offshore wind shears a veil of mist off the rim.
        if(crestY<92&&crestY> -225){
          const windX=(x+t*254)*.0086,windY=(y+t*103-x*.17)*.0157
          const plume=field(windX,windY)+.42*field(windX*3.7,windY*2.7)
          const band=exp(-sq(min(0,crestY+13)/(44+20*swell)))*ease((53-crestY)/44)
          const factor=band*sat(.28+.46*plume+.11*swell)
          r=mix(r,244,factor);g=mix(g,254,factor);b=mix(b,247,factor)
        }
        if(cap>-.08){
          // Each column of white water has its own impact time, vertical
          // velocity, depth and roll. Thick foam shadows the following roll.
          const pos=x*.0074+.66*t,alt=y*.009+1.97*t
          const over=field(pos,alt)
          const churn=field(pos*2.6+over*.85,alt*2.7+.7*over-t*.75)
          const spume=field(pos*7.1+churn,alt*7.1-over-t*1.72)
          const bubbles=water(x*.255+t*5+spume,y*.279-t*2.14)
          const frost=over*.59+churn*.32+spume*.24+bubbles*.14
          const collapsed=ease((t-4.2)/1.59)*ease((1607-x)/551)
          const plume=716+bob-age*(372+174*collapsed-46*sin(x*.013-4*t)-65*sin(4.1*cap))
          const cover=ease((y-plume+172)/143)
          const waveY=plume+age*(73*over+49*churn+21*spume+19*bubbles)*cover
          const upper=ease((y-waveY)*.026)
          const lower=ease((784+age*(368+48*frost)+37*churn-y)/103)
          const a=upper*lower*ease(cap*13)
          const inner=sat((y-waveY)/432)
          const light=sat(.868-.3*inner+.212*frost+.087*churn+.144*bubbles)
          const breakers=sin(.037*y-4.61*t+.5*churn)-over
          const secondary=ease((breakers-.28)*1.6)*inner
          const white=80+179*light+secondary*(35+26*spume)-27*abs(churn)*inner
          r=mix(r,white-25+18*spume,a);g=mix(g,white+10+14*spume,a);b=mix(b,white+21+12*spume,a)
        }
        const vignette=1.04-.20*sq((x-952)/1048)-.16*sq((y-527)/652)
        const grain=5.5*hash(i+j*2347)
        data[k]=value(r*vignette+grain)
        data[k+1]=value(g*vignette+grain)
        data[k+2]=value(b*vignette+grain)
        data[k+3]=255
      }
    }
    canvas.save();canvas.resetTransform();canvas.putImageData(img,0,0);canvas.restore()
    return canvas
  }
}
function spray(c:Ctx,wave:Wave,t:number){
  const rnd=seed(427)
  c.save()
  for(let i=0;i<4410;i++){
    const x=rnd()*1845+32,a=fract(t*(1+1.3*rnd())+rnd())
    const [top,y]=shoulder(wave,x,t)
    const vx=-45-242*rnd(),vy=-68-310*rnd()
    const X=x+a*vx,Y=y+vy*a+181*a*a+12*sin(x*.079)
    const d=.54+rnd()**4*2.24
    if(Y>y+36)continue
    line(c,X,Y,X+vx*.018,Y+(vy+362*a)*.018,rgba(239,252,247,(1-a)*.66),d)
  }
  // As the lip pitches out, torn threads of water fall ahead of it.
  if(wave.open>.01){
    const alpha=wave.open*(1-wave.breakage)
    const q=wave.angle
    const seeds=seed(97135)
    for(let i=0;i<1450;i++){
      const radius=.78+.29*seeds(),a=fract(seeds()+t*(1.56+seeds()))
      const start=q-.17*seeds()
      const x=wave.x+radius*wave.width*(start<quarter?sin(start):1)
      const y=wave.y+wave.height*(start<quarter?-radius*cos(start):start-quarter)
      const vx=83*cos(min(start,quarter))+(seeds()-.58)*117
      const vy=-15+156*seeds(),X=x+vx*a,Y=y+vy*a+108*a*a
      const opacity=alpha*(1-a)*seeds(),r=.4+seeds()**2*1.6
      if(Y>737)continue
      line(c,X,Y,X+vx*.014,Y+(vy+178*a)*.023,rgba(195,243,241,opacity),r)
    }
  }
  if(t>3.75){
    // Droplets continue shedding from the tumbling front.
    const s=seed(28141)
    for(let i=0;i<4140;i++){
      const x=1920*s()
      const cap=t-3.75-max(0,(x-1205)/306,(1205-x)/1490)
      const v=fract(t*(1.44+s())+s()),dx=(s()-.64)*212,dy=186+s()*313
      const alpha=(1-v)*s(),radius=.5+2.8*s()**3
      if(cap<=0)continue
      const age=1-exp(-cap*3.5)
      const collapsed=ease((t-4.2)/1.59)*ease((1607-x)/551)
      const y=750+wave.bob-age*(365+156*collapsed-54*sin(x*.013-4*t)-71*sin(4.1*cap))
      const X=x+v*dx,Y=y-v*dy+280*v*v
      line(c,X,Y,X+dx*.016,Y+(560*v-dy)*.015,rgba(238,255,251,alpha*ease(cap*7)),radius)
    }
  }
  for(let i=0;i<6530;i++){
    const srcX=rnd()*1861
    const delay=max(0,(srcX-1205)/306,(1205-srcX)/1490)
    const a=t-3.711-delay-rnd()*.592
    const dx=309*(rnd()-.63),dy=460+1066*rnd()
    const radius=.7+rnd()**3*3.5
    if(a<0||a>1.48)continue
    const X=srcX+dx*a,Y=756-dy*a+896*a*a+wave.bob
    if(Y>825)continue
    line(c,X,Y,X+dx*.014,Y+(1792*a-dy)*.014,rgba(242,255,253,.79*sat(1.46-a)),radius)
  }
  c.restore()
}
export default function offshore(w:number,h:number){
  const atmosphere=air(w,h)
  return function paint(t:number,rgb:Uint8Array){
    const wave=swell(t)
    const c=atmosphere(t,wave)
    spray(c,wave,t)
    const d=c.getImageData(0,0,w,h).data
    for(let i=0,k=0;i<d.length;i+=4){
      rgb[k++]=d[i];rgb[k++]=d[i+1];rgb[k++]=d[i+2]
    }
  }
}
