'use strict'
// A breaking wave section, evaluated at the camera sample. A tilted
// ellipse traces the hollow. The falling sheet leaves it under gravity
// while wind drives a separate population of particles off the ridge.
const {sin,cos,PI,abs,hypot,max,min,sqrt,floor,exp,atan2,tau,clamp,smooth,mix,fract,wrap,rng,hash,gauss,byte}=require('./math')
const {start,rgb,grad,radial,rect,oval,ink,draw,line,spline,curve,halo}=require('./art')
const tex=new Float32Array(512*512)
const seed=rng(8997)
for(let i=0;i<tex.length;i++)tex[i]=seed()-.5
function field(x,y){
    let u=floor(x),v=floor(y),a=x-u,b=y-v
    a*=a*(3-2*a);b*=b*(3-2*b)
    let i=u&511,j=(u+1)&511,k=(v&511)<<9,l=((v+1)&511)<<9
    return mix(mix(tex[k+i],tex[k+j],a),mix(tex[l+i],tex[l+j],a),b)
}
function surf(x,y){
    return field(x,y)+.51*field(x*2.13+y*.24,y*1.94-x*.13)+.27*field(x*4.31-y*.14,y*3.95+x*.16)
       +.14*field(x*8.44,y*8.44)+.07*field(x*17.68,y*17.68)
}
function mist(x,y){
    return field(x,y)+.46*field(x*2.19+y*.51,y*2.19)+.23*field(x*4.51,y*4.51-x*.4)
}
function wave(t){
    const grown=smooth(-.23,2.06,t),hook=smooth(.15,1.89,t)
    const x=313+141*t+118*max(0,t-3.75)
    const y=406-280*grown+19*sin(t*1.37)
    const R=510+41*grown, H=776-y
    const drop=.343+.686*clamp((t-1.66)/2.09)**2
    return {x,y,R,H,grown,hook,drop}
}
function crest(u){
    return u<0?-.187*u+.017*u*u:.34*(1-sqrt(max(0,1-u*u)))
}
function angleTop(x,y,w,t){
    let u=(x-w.x)/w.R
    const rough=mist(x*.013+t*.84,14-t*.77)
    const j=(14*rough+9*field(x*.11+2*t,t)+5*field(x*.33,2*t))
    const fall=419*smooth(3.76,5.86,t)*smooth(.56,-1.19,u)
    return w.y+w.H*crest(u)+j+fall
}
function surface(g,w,h,t,sw){
    const pic=g.createImageData(w,h),buf=pic.data
    const sx=1920/w, sy=1080/h
    const cn=sw.x,A=sw.y,R=sw.R,H=sw.H,hood=sw.hook,spread=sw.drop
    const horizon=584, sun=1590, sunY=389
    const after=t-3.73
    const columns=[]
    for(let i=0;i<w;i++){
        let x=(i+.5)*sx, u=(x-cn)/R
        const init=A+22*u*u+46*max(-u,0)+177*max(0,u)**1.67
        const head=mix(init,angleTop(x,0,sw,t),hood)
        const back=.094+.33*max(0,u)**1.74+.55*max(0,u)**8
        const waveEdge=max(head+31,mix(init,A+H*back,hood)+27*mist(x/117,t*.73)+8*mist(x/27,t*.6))
        columns.push([x,u,head,waveEdge,gauss((x-sun)/294),field(x*.005+t*.34,47)])
    }
    let p=0
    for(let j=0;j<h;j++){
        const y=(j+.5)*sy+8*sin(t*2.53)+4*sin(t*4.17)
        const depth=max(1,y-horizon),near=depth/490
        const v=(y-A)/H
        const ylip=sqrt(max(0,1-((v-.608)/.392)**2))
        const seat=v<.608?.758*ylip:.758-.065*(v-.608)
        for(let i=0;i<w;i++){
            const [x,u,top,edge,dusk,wisp]=columns[i]
            let r=0,b=0,l=0
            const sunX=x-sun, sunZ=y-sunY
            
            if(y<horizon){
                const z=clamp(y/horizon)
                const d=sqrt(sunX*sunX+sunZ*sunZ)
                const aureole=1/(1+.000017*d*d)
                let c=surf((x+t*19)/278,(y+t*4)/87)
                c=smooth(-.04,.43,c+.19*sin(y*.041))
                r=42+174*z+c*18+135*aureole
                l=98+110*z+c*8+56*aureole
                b=132+52*z-c*16+2*aureole
                let ray=(1-smooth(57,62,d))*1.8+gauss(d/104)*.7
                r+=ray*215;l+=ray*180;b+=ray*143
            }else{
                // Perspective-compressed chop. Height differences perturb the
                // sky reflection and the broken path of low sunlight.
                let ratio=800/(depth+58)
                let U=(x-881)*ratio/145,V=ratio*13.5+t*3.2
                let chop=mist(U*.81,V*.83)
                let n=surf(U*1.46+chop,V*2.47+.73*chop)
                const rough=field(U*10+V,V*16+t*3)
                let light=smooth(-.05,.2,n+.13*rough)
                const reflected=gauss((sunX+chop*295)/(90+near*252))
                const spark=reflected*(.3+1.52*smooth(.19,.45,n+.22*rough))
                const glint=clamp((n-.28)*4)*.73
                r=3+35*light+267*spark+102*glint
                l=42+78*light+144*spark+92*glint
                b=59+87*light+74*spark+76*glint
                const foam=smooth(.57,.72,n+rough*.43+near*.05)
                r+=foam*126;l+=foam*98;b+=foam*63
                const air=.70*gauss(depth/51)
                r=mix(r,105+134*dusk,air)
                l=mix(l,155+70*dusk,air)
                b=mix(b,174+20*dusk,air)
            }
            // Behind the front lip there is water in shadow. Narrow filaments
            // curve upwards to meet the disappearing end of the hollow.
            const trough=788+64*gauss(u*.96)+29*mist(x/123+1.4*t,17+t*.73)
            if(y>edge-36&&y<trough+102&&u<1.25){
                // The inside wall converges on a vanishing point at the
                // end of the barrel. Streaks trace the entire concave face.
                let current=smooth(edge-19,edge+26,y)*smooth(trough+95,trough-70,y)*smooth(1.25,.74,u)
                const m=sqrt(((u-1.15)/1.95)**2+((v-.669)/.415)**2)
                       +.053*mist(x/147-t*.4,y/141+t*.61)+.014*mist(x/38+t,y/25+t*.81)
                const a=atan2(.663-v,1.30-u)
                const band=mist(12*m-.64*t,8.5*a+t*1.33)
                const strip=mist(m*46+band*.73-t,22.5*a+t*1.12)
                const grain=field(x*.182,y*.138+t)
                const streak=clamp((band*.58+strip*.41+grain*.19+.07)*1.37)
                const gleam=clamp((u+.11)+.33*streak+.14*strip)
                const glow=gauss((v-.606)*4.2)*smooth(.02,.98,u)
                const hl=gauss((v-.36)*6)*(1-gleam)
                const deep=clamp(.37+.78*gleam+.23*streak-.34*hl)
                const reflection=smooth(.56,.91,v)*streak
                const rr=2+deep*15+glow*54+reflection*72
                const gg=(19+deep*76+glow*93+reflection*58)*(1+.18*strip)
                const bb=21+deep*84+glow*42+reflection*65
                r=mix(r,rr,current);l=mix(l,gg,current);b=mix(b,bb,current)
            }
            if(u<1.32 && y>top-36 && y<trough+97){
            // Rollover profile. The right-hand edge of the hollow is the
            // inside of the lip. At low amplitude it is a continuous swell.
            const rough=mist(x*.014+t*.11,y*.027-t)
            const swell=field(x*.057-t*.42,y*.048+t)
            const cap=spread+.059*sin(17*u-13)-.085*max(0,u-.93)*11+.072*rough+.032*swell
            let tip=u-1-.083*v+.116*(v-.36)**2-.036*mist(y/84-t*1.66,t)+.012*swell
            const outer=(y-top)/H
            const base=1-smooth(trough-24,trough+83,y)
            const radial=sqrt((u/.78)**2+((v-.608)/.392)**2)
            let left=.80*ylip+u+.088*rough+.048*sin(4*v)
            let right=seat-u+.037*rough-.153*v+.063*sin(8*v)
            const advance=mix(1.21-1.26*max(0,u),-tip,hood)
            const hollow=max(-left,min(-right,cap-v),.216-v)+.03*rough
            const broad=mix(.23,.052,smooth(.12,.49,u)*smooth(.14,.43,v))
            const film=smooth(-broad,broad,mix(.46,hollow,hood))
            const sector=smooth(-.012-.15*(1-hood),.018+.315*(1-hood),advance)*smooth(-.004,.004,outer)
            const wall=sector*film*base
            if(wall>.001){
                // Advection along converging streamlines. The long ribs use
                // material-coordinate curl, secondary ripples run across it.
                const s=u+.83*(v-.67)**2-.18*v+.12*u*v*v
                const roll=.14*rough
                const turbulence=surf((x-227*t)*.007+1.87*v,y*.014-t*.93)
                const U=s*13+u*t*.15+turbulence*.64-.69*t+roll
                const V=v*2.39+u*.62+1.36*t
                const rib=surf(U,V)
                const lace=mist(U*5.38+turbulence*.71,V*2.91+.43*rib)
                const wrinkle=field(U*18.4,V*7.8)+field(U*42.4,V*11.3)*.49
                const tone=clamp(.48+rib*.38+lace*.19+wrinkle*.101+.18*turbulence)
                const trans=gauss((outer-.213+.068*rough)/.31)*clamp(1.06+.29*u)
                const green=clamp(1.16*trans+.11*tone)
                const lower=gauss((v-.78)*5.24)
                const inner=gauss((radial-1+.14*rough)*4.16)*hood
                const shine=clamp((tone-.61)*4)**2
                const lit=.54+.8*tone
                const foamEdge=1-smooth(.003,.077,outer+.014*lace+.036*wrinkle)
                const edgeLight=clamp(foamEdge*.9+.24*shine)
                let red=2+72*green**2*lit+66*shine
                let grn=(47+152*green+32*lower)*lit
                let blu=(66+74*green+44*lower)*lit
                const wet=clamp(1-.60*inner)
                red=red*wet+189*edgeLight
                grn=grn*wet+103*edgeLight
                blu=blu*wet+96*edgeLight
                let lip=smooth(.29,.89,u)*hood
                const stream=clamp(.11+lace+.44*wrinkle+.64*turbulence)
                const cresting=clamp(lip*(.22+.92*stream+.84*smooth(.113,-.008,cap-v)))
                red=mix(red,150+tone*79,cresting)
                grn=mix(grn,184+tone*61,cresting)
                blu=mix(blu,201+tone*48,cresting)
                const solar=gauss(sunX/232)*gauss(sunZ/159)
                const glisten=clamp(11*(.143-abs(rib+.28*lace-.41)))*clamp(tone-.44)
                r=mix(r,red+solar*65+74*glisten,wall)
                l=mix(l,grn+solar*68+67*glisten,wall)
                b=mix(b,blu+solar*21+62*glisten,wall)
            }
            }
            const back=(top-y)
            if(back>-31&&back<235&&u<.98){
                let vapor=surf((x+t*192+y*1.7)/62,(y+t*37)/48)
                let haze=clamp(.3+vapor*.9)*gauss((back-17)/73)
                       *smooth(.95,.22,u)*smooth(-37,6,back)
                r=mix(r,229,haze);l=mix(l,241,haze);b=mix(b,234,haze)
            }
            if(after>-.02){
                const age=max(0,after)
                
                const nearx=x-1321
                let z=max(age-.26-.47*x/1321,age-abs(nearx)/(nearx<0?884:316))
                if(z>-.13){
                    const phase=age*2.34-(x-1204)/247
                    const height=smooth(-.028,.79,z)*(456-94*cos(phase))+104*gauss((z-.25)/.16)*gauss(nearx/240)
                    const swell=mist(x/143+age*1.7,y/179-age*1.3)
                    let lim=810-height+67*sin(x/83+age*2.33)+swell*109
                    const current=age*1.69
                    let g=surf(x/103-1.25*current+swell,y/86+2.48*current+swell*1.4)
                    let n=surf(x*.031+g*.73-age*3,y*.038+g-age*4)
                    let fine=mist(x*.19+n+age*3,y*.21+g-age)
                    const heightY=y-lim+102*g+37*n+26*fine
                    const reach=970+128*age+61*g+51*n
                    const fade=smooth(-.11,.068,z)*smooth(-16,29,heightY)*smooth(reach+68,reach-113,y)
                    const sunlit=gauss((heightY-48)/116)
                    const topLight=clamp(.70+.39*g+.23*n+.21*fine-.29*smooth(161,469,heightY))
                    const shell=clamp(.22+topLight+sunlit*.23)
                    const crest=smooth(714,966,y)
                    const drift=mist((x-331*age)/58,(y-183*age)/16+n)
                    const cell=smooth(.175,.04,abs(drift+.32*g+.23*fine))
                    const energy=clamp(topLight*.87+.1*shell+.16*sunlit+crest*(.27*cell+.12*drift-.116))
                    r=mix(r,28+213*energy,fade)
                    l=mix(l,72+178*energy,fade)
                    b=mix(b,105+150*energy,fade)
                }
            }
            const vignette=.99-.17*((x-980)/1050)**2-.12*((y-410)/708)**2
            buf[p++]=byte(r*vignette);buf[p++]=byte(l*vignette);buf[p++]=byte(b*vignette);buf[p++]=255
        }
    }
    g.save();g.resetTransform();g.putImageData(pic,0,0);g.restore()
}
function spindrift(g,t,sw){
    let r=rng(779)
    const roll=-8*sin(t*2.53)-4*sin(t*4.17)
    for(let j=0;j<3710;j++){
        let u=1.9*r()-1,age=fract(t*1.77+r())
        let x=sw.x+u*sw.R*1.11
        let y=mix(sw.y+68*max(-u*1.11,0)+197*max(0,u*1.11)**1.59,angleTop(x,0,sw,t),sw.hook)+roll
        let life=.53*age
        let z=r(),speed=85+385*z
        let xx=x-speed*life, yy=y-life*(69+381*r())+life*life*306
        line(g,xx,yy,xx-speed*.009,yy-1.65,
             rgb(249,251,238,(1-age)**1.48*(.21+z*.59)),.44+r()*2.2)
    }
    for(let j=0;j<1280;j++){
        let u=fract(r()+t*1.8),x=sw.x+sw.R*(.648+.379*r())
        let a=sw.y+sw.H*(sw.drop+.059*sin(17*(x-sw.x)/sw.R-13))+roll
        let y=a+u*u*414+(r()-.5)*48
        if(y>829)continue
        let z=x+u*(105*r()+41)
        line(g,z,y,z+1,y+4.7*u,rgb(232,248,240,.61*(1-u)*sw.hook),.5+r()*3)
    }
    if(t>=3.75)for(let j=0;j<6630;j++){
        const birth=3.75+2.26*r(),v=t-birth
        const u=j%3?1319+(birth-3.75)*256:1365*hash(j,271)
        const x=u+v*(r()-.72)*1714
        const y=774+112*r()-v*(504+1084*r())+943*v*v
        const rad=.4+3.7*r()**3
        if(y>916||v<=0||v>1.48||(! (j%3) && birth<4.12+.46*u/1321))continue
        oval(g,x,y,rad,rad*.78,rgb(243,246,243,.23+.5*hash(j)))
    }
}
module.exports=function wind(w,h,t){
    const [pic,g]=start(w,h),sw=wave(t)
    surface(g,w,h,t,sw)
    spindrift(g,t,sw)
    return pic
}
