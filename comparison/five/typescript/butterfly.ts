// Rain on a Butterfly. Relief and interference colour are separate, so the
// scales can change colour as a wave of flexion travels down the wing.
const {floor,ceil,min,max,sin,cos,sqrt,abs,exp}=Math
const tau=2*Math.PI
function sat(x:number){return x<0?0:x>1?1:x}
function s(x:number){x=sat(x);return x*x*(3-2*x)}
function random(seed:number){
  return ()=>((seed=(Math.imul(seed,1664525)+1013904223)>>>0)/4294967296)
}
const keys=[
  [0,4,8,22],[.11,9,18,45],[.23,12,52,125],[.34,13,106,210],
  [.41,9,153,189],[.50,2,160,137],[.56,25,115,75],[.61,10,49,47],
  [.67,8,17,32],[.71,42,22,20],[.75,143,63,10],[.82,240,147,23],
  [.87,254,210,95],[.95,9,57,64],[1,4,8,22]
]
function spectra(){
  const p=new Float32Array(4096*3)
  for(let i=0;i<4096;i++){
    let h=i/4096,j=1
    while(keys[j][0]<h)j++
    const a=keys[j-1],b=keys[j],f=s((h-a[0])/(b[0]-a[0]))
    for(let c=0;c<3;c++)p[i*3+c]=a[c+1]*(1-f)+b[c+1]*f
  }
  return p
}
type Texture={data:Uint8Array, width:number,height:number,scale:number}
const ox=305,oy=780
function wing(scale:number):Texture{
  const width=ceil(3270*scale),height=ceil(2350*scale)
  const data=new Uint8Array(width*height*4)
  const dice=random(1915), grain=random(35179)
  // Petioles are covered by the preceding course. The exposed scales curve
  // outward to a comb of teeth; paired lamellae cross each longitudinal rib.
  for(let row=19;row>=-13;row--){
    for(let col=-7;col<33;col++){
      const x0=col*99+((row&1)?52:0)+18*sin(row*.81+col*.43)+13*dice()
      const y0=row*80+20*cos(.65*col-.52*row)+24*dice()
      const dx=dice()*29-14, bend=10*(dice()-.5)
      const length=164+37*dice(),half=55+10*dice()
      const tone=.061*(dice()-.5),shine=.68+.52*dice()
      const ribs=18+floor(6*dice()), teeth=4+floor(4*dice()),phase=tau*dice()
      const fringe=dice()*8+4
      const use=min(1,scale*1.65)
      const amber=sin(x0*.00348+y0*.00235+.72*sin(y0*.0044)-.55)
      const base=.365+.127*cos(x0*.0043-y0*.0026)+.034*sin(x0*.018+y0*.019)+tone+
        .367*s((amber-.63)*3.62)+.26*s((-amber-.84)*7)
      for(let j=max(0,ceil((y0+oy)*scale));j<min(height,(y0+oy+length+fringe)*scale);j++){
        const v=(j/scale-oy-y0)/length
        const w=half*(.46+.61*sin(min(1,v*1.43)*1.57)-.11*v**4)
        const center=x0+dx*v+bend*sin(v*Math.PI)
        const cross=16*sin(v*length*2.2+phase)
        for(let i=max(0,ceil((center+ox-w)*scale));i<min(width,(center+ox+w)*scale);i++){
          const u=(i/scale-ox-center)/w, a=abs(u)
          const f=(u*.5+.53)*ribs+phase+.06*sin(v*4+phase+u*4)
          const serrated=fringe*(.5+.45*cos(teeth*u*Math.PI+phase)+.16*sin(f*3.17))
          const tip=(1-v-.135*a*a*a*a)*length+serrated
          const e=min((1-a)*w,tip)
          const idx=(j*width+i)*4
          if(e<0){data[idx]*=1-.88*exp(e/7.5);continue}
          // Raised flanks, inset grooves and tiny crosswalls have a common
          // fibre coordinate. The grain is fixed to the wing at all times.
          const rib=cos(tau*f)
          const ridge=rib>0?rib*rib:0
          const valley=exp(-4*(rib+1))
          const strut=sin(v*length*2.2+phase+u*5)*.5+.5
          const p=grain()
          const tipEdge=exp(-e/1.6),shadow=.26+.74*s((v-.35)*3.1)
          const stripe=(.90+use*(.20*rib-.46*valley+.24*ridge*ridge+.13*strut))
          const bright=shine*shadow*(1.21-.49*u*u-.16*u)*stripe*(.83+.33*p)
          const fleck=ridge*ridge*ridge*(.42+.7*strut)+tipEdge*.76
          data[idx]=min(255,bright*136+tipEdge*30)
          data[idx+1]=floor((base+.021*u+.025*v+.008*strut)*220+15)
          data[idx+2]=min(255,fleck*151+exp(-e/5)*23+13*p+cross*.1)
          data[idx+3]=min(255,(.5+.28*u+.19*sin(v*2.1+phase)+.03*rib)*255)
        }
      }
    }
  }
  return {data,width,height,scale}
}
function down(a:Texture){
  const width=a.width>>1,height=a.height>>1,data=new Uint8Array(width*height*4)
  for(let y=0;y<height;y++)for(let x=0;x<width*4;x++){
    const i=(y*width*4+x),j=((y<<1)*a.width+(x>>2)*2)*4+(x&3)
    data[i]=(a.data[j]+a.data[j+4]+a.data[j+a.width*4]+a.data[j+4+a.width*4]+2)>>2
  }
  return {width,height,data,scale:a.scale/2}
}
type Cap={x:number,y:number,r:number,k:number,ax:number,ay:number,spin:number}
function track(t:number):[number,number]{
  const x=290+220*t+9*sin(t*4.6)
  return [x,204+(x-290)*.47+16*sin(t*2.1)]
}
function drops(t:number){
  let [x,y]=track(t),r=170,osc=.018*sin(t*8),angle=.48
  const others:Cap[]=[]
  for(const [time,rad,theta] of [[2,84,.44],[3.5,101,.55]]){
    let [x0,y0]=track(time)
    const delta=t-time,m=s(delta/.43)
    const dist=r+rad+1
    const tx=x0+dist*cos(theta),ty=y0+dist*sin(theta)
    x+=19*sin(Math.PI*m)*cos(theta);y+=18*sin(Math.PI*m)*sin(theta)
    if(delta<.43){
      others.push({x:tx+(x-tx)*m,y:ty+(y-ty)*m,r:rad*(1-.63*m),
        k:6+69*s((delta+.03)/.21),ax:1,ay:1,spin:theta})
    }
    r=Math.cbrt(r*r*r+m*rad*rad*rad)
    if(delta>=0){
      osc+=.143*sin((delta-.09)*23)*exp(-max(0,delta-.29)*3.35)*s(delta/.19)
      angle=theta
    }
  }
  return [{x,y,r,k:0,ax:1/(1+osc),ay:1+osc,spin:angle},...others]
}
const dew=[[47,328,19],[115,385,6],[103,353,12],[79,302,5],[78,782,32],[404,907,17],[429,892,5],[424,875,4],[493,872,8],[759,93,26],[741,54,9],[796,98,6],[1351,148,46],[1404,177,9],[1447,223,5],[1615,436,14],[1643,447,6],[1831,506,10],[1871,966,35],[1025,921,9],[990,949,18],[972,976,5],[965,903,5],[337,633,8]]
export default function butterfly(w:number,h:number){
  const base=wing(min(1.44,max(.49,w/1410))), layers=[base]
  for(let n=0;n<4;n++)layers.push(down(layers[n]))
  const palette=spectra()
  const sx=1920/w,sy=1080/h
  return function paint(t:number,rgb:Uint8Array){
    const beads=drops(t)
    for(const [x,y,r] of dew)beads.push({x,y,r,k:0,ax:1,ay:1,spin:0})
    const shift=1.7*t, tilt=.63*sin(t*1.4)
    const row=new Float32Array(w*8)
    const spin=.08*sin(t*1.85)
    const lightx=-.337+spin,lighty=-.412+.032*cos(t*1.65)
    let pixel=0
    for(let j=0;j<h;j++){
      const Y=(j+.5)*sy
      // The glass cap and the wing share a translating coordinate frame.
      const y=Y+14*sin(shift-.0021*Y)+7*cos(.83*t)
      const wobble=19*sin(shift-.0043*Y)+8*sin(Y*.0081+1.2*t)
      row.fill(0)
      for(const b of beads){
        let dy=y-b.y
        if(dy< -b.r*1.5-8||dy>b.r*1.75+8)continue
        const c=cos(b.spin),q=sin(b.spin),left=b.x-wobble
        for(let i=max(0,floor((left-b.r*1.65-6)/sx));i<min(w,(left+b.r*1.75+6)/sx);i++){
          let dx=(i+.5)*sx-left
          const u=(dx*c+dy*q)*b.ax,v=(dy*c-dx*q)*b.ay
          let z=(b.r*b.r-u*u-v*v)*.5/b.r
          let nx=(u*c*b.ax-v*q*b.ay)/b.r,ny=(u*q*b.ax+v*c*b.ay)/b.r
          const k=i*8
          let r=b.r
          if(row[k+3]){
            const f=sat(.5+.5*(row[k]-z)/max(.01,b.k))
            z=z*(1-f)+row[k]*f+b.k*f*(1-f)
            nx=nx*(1-f)+row[k+1]*f;ny=ny*(1-f)+row[k+2]*f
            r=r*(1-f)+row[k+3]*f
          }
          row[k]=z;row[k+1]=nx;row[k+2]=ny;row[k+3]=r
          const cast=sqrt((dx/b.r-.21)**2+(dy/b.r-.31)**2)
          row[k+4]=max(row[k+4],.76*s((1.26-cast)*3.4))
          row[k+5]=max(row[k+5],.81*exp(-((cast-.87)**2)*245)*sat((dx+dy)/b.r-.45))
        }
      }
      for(let i=0;i<w;i++,pixel+=3){
        const X=(i+.5)*sx,x=X+wobble,k=i*8
        let fx=x,fy=y
        let lum=1-row[k+4],add=row[k+5]*67,cool=add*.6,red=add*.96
        const z=row[k],r=row[k+3]
        let magnify=1
        if(r>0&&z>=-sx){
          const nx=row[k+1],ny=row[k+2],nr=sat(1-2*z/r)
          const wet=sat(z/sx+.6),edge=1-sat(z*1.62/r+.021)
          const nz=sqrt(1-.958*nr)
          const d=r*(.193+.411*nz)*wet
          fx-=d*nx;fy-=d*ny
          magnify=(1+.95*nz)/(1+min(5,2.8*max(0,1-nr-nx*nx-ny*ny)*(nr>.35?1:0)))
          const caustic=exp(-((nx-.36)**2*7+(ny-.53)**2*12))
          const frost=exp(-((nx+.06)**2*2+(ny+.46)**2*18))
          const ring=exp(-((nr-.924)**2)*1550)
          const rim=exp(-((nr-.996)**2)*2600)
          lum+=wet*(1.13+.49*caustic-.97*edge**3-lum-.3*frost)
          const skyX=(nx-lightx)+.44*(ny-lighty),skyY=(ny-lighty)-.45*(nx-lightx)
          const glint=skyX*skyX+skyY*skyY
          const canopy=(ny+.8-nx*nx*.82+sin(22*nx+tilt)*.024+sin(59*nx)*.013+sin(97*nx+shift)*.009)
          const reflect=(1-s((canopy+.03)*11))*(.44+.56*s((nx+.83)*5))
          const gleam=exp(-55*glint)*137+exp(-350*glint)*335+
            exp(-((skyX+.27)**2*972+(skyY+.06)**2*80))*163+
            exp(-((skyX-.12)**2*150+(skyY-.019)**2*2400))*198+
            exp(-((ny-.83+.8*nx*nx)**2*330+(nx-.29)**2*6))*82
          const haze=24*frost+40*caustic+143*reflect+ring*(20+75*sat(nx+ny))+
            rim*(50+111*sat(-nx-ny))+9
          add=add*(1-wet)+wet*(gleam+haze*.93)
          cool=cool*(1-wet)+wet*(gleam+haze*1.2)
          red=red*(1-wet)+wet*(gleam+haze*.67+caustic*31)
        }
        // Map the optical ray back onto the travelling wing, then project
        // along the scale rows. A narrow focus plane follows the drop's path.
        const u=fx+fy*.405+49*sin(fy*.0047+fx*.0012)+21*sin(shift-fx*.0048+fy*.0021)
        const v=fy-fx*.298+44*cos(fx*.0047-fy*.002)+16*cos(shift-.0031*fy)
        const flex=sin(shift-u*.0037-v*.0011)
        const dof=abs((X*.00054-Y*.00117)+.134)
        const lod=max(0,min(3,logLevel(dof,sx,base.scale,magnify)))
        const l=floor(lod),a=layers[l],b=layers[l+1]
        let glow=0,hue=0,flash=0,camber=0
        for(let j=0;j<(lod>0?2:1);j++){
          const m=j===0?a:b
          const tx=(u+ox)*m.scale,ty=(v+oy)*m.scale
          const ix=floor(tx),iy=floor(ty)
          const f=tx-ix,g=ty-iy
          const f0=(j===0?1-lod+l:lod-l),d=m.data
          const z0=4*(ix+iy*m.width),z1=z0+4*m.width
          const tl=(1-f)*(1-g)*f0,bl=(1-f)*g*f0,tr=f*(1-g)*f0,br=f*g*f0
          glow+=d[z0]*tl+d[z0+4]*tr+d[z1]*bl+d[z1+4]*br
          hue+=d[z0+1]*tl+d[z0+5]*tr+d[z1+1]*bl+d[z1+5]*br
          flash+=d[z0+2]*tl+d[z0+6]*tr+d[z1+2]*bl+d[z1+6]*br
          camber+=d[z0+3]*tl+d[z0+7]*tr+d[z1+3]*bl+d[z1+7]*br
        }
        let idx=(floor(((hue-15)/220+.097*flex+.00035*(camber-128)+.034*tilt)*4096)&4095)*3
        const beam=1/(1+.00039*(camber-136+92*flex)**2)
        const vignette=1-.39*((X-955)/1070)**2-.39*((Y-510)/670)**2
        const intensity=(.75+.44*beam+.17*flex)*lum*vignette
        const tint=glow/135*intensity
        let shine=flash*(.075+beam**4*.55)*intensity
        rgb[pixel]=min(255,2+tint*palette[idx]+shine*.86+red)
        rgb[pixel+1]=min(255,3+tint*palette[idx+1]+shine+add)
        rgb[pixel+2]=min(255,8+tint*palette[idx+2]+shine+cool)
      }
    }
  }
}
function logLevel(dof:number,sx:number,res:number,magnify:number){
  return Math.log2((.64*sx+max(0,dof-.29)**2*23)*res/magnify)
}
