import Darwin
import simd

struct Breaker {
    let scene:Scene, ride:Ride, t:Float, x:Float
    let surge:Float, impact:Float, runup:Float
    let froth=rgb(0xfff6da), foam=rgb(0xd3fff5)
    init(_ s:Scene,_ k:Ride) {
        scene=s;ride=k;t=k.t
        x=Ride(3).travel-k.travel-2.391+(t-3)*1.133
        surge=step(2.342,3.062,t)*step(3.779,3.107,t)
        impact=step(2.866,3.206,t)*step(3.672,3.202,t)
        runup=step(2.432,2.994,t)
    }
    func sheet(_ u:Float,_ v:Float,_ pass:Int)->(V,V) {
        let phase=Float(pass)
        let sway=0.081*sinf(u*27-11*t+phase)
        let w=(u-0.5)*2
        let swell=peak(w)
        let chop=noise(u*14+0.4*phase,2.78*t+phase*8.53)
        let lace=noise(u*61,3.7*t+phase*14.5)
        let front=powf(max(0.001,swell),0.61)
        let y=0.72+0.37*chop+0.188*lace
        let crest=front*y*surge
        let upward=0.389+0.55*chop+0.178*lace
        let plumes=peak(w*1.418+0.227*phase)+0.56*peak((w-0.441)*3.91)
        let burst=plumes*impact*upward*(1.893-0.274*phase)
        let curl=0.39*power4(v)
        let err=0.141*(noise(u*31+phase,7*v-6.2*t)-0.5)
        let dy = -0.669+v*(crest+burst+0.318*surge*front)+err
        let turn=v*v*impact*(0.31*sinf(15*u+2.3*phase)-0.29)
        let dx=x+2.33*w+v*(0.74*w*impact+0.193*burst+0.82*sway)+turn
        let depth = -6.469+2.639*runup+0.487*v+phase*0.129+curl
        let dz=depth+sway*(0.369+v)+err-0.15*sinf(v*pi)+0.14*turn
        let bubbles=noise(u*51+phase,11*v-t*8)
        let white=step(0.57,0.962,v+(bubbles-0.55)*0.396+err)
        let teal=mix(rgb(0x076f86),rgb(0x65d5cd),v*0.9+0.18*chop)
        let c=mix(teal,foam,sat(white+step(0.79,0.942,bubbles)*0.364))
        return (V(dx,dy,dz),c)
    }
    func build() {
        if surge>0.001 {
            for pass in 0...2 {
                scene.surface(158,19,.water) { u,v in sheet(u,v,pass) }
                for i in 0..<134 {
                    let seed=i*53+pass*796+113
                    let f=(Float(i)+0.23*signed(seed))/134
                    let tr=0.954+0.056*random(seed+1)
                    let p=sheet(f,tr,pass).0
                    let size=(0.017+0.047*random(seed+2))*surge
                    if p.y<0.26 { continue }
                    let tint=mix(foam,froth,random(seed+3))
                    scene.oval(p,V(1.59,0.933,1.181)*size,tint,.foam,size>0.034 ? 15:12)
                    for j in 1...3 {
                        let d=V(signed(seed+4*j),random(seed+2*j),signed(seed+5*j))
                        scene.ball(p+size*d,size*0.558,tint,.foam,size>0.034 ? 12:8)
                    }
                }
            }
        }
        // A foaming ridge is pushed up by the reflecting wall.
        if impact>0.001 {
            func edge(_ u:Float,_ v:Float)->V {
                let broad=0.075+0.437*noise(6.27*u,t*5.417)
                let choppy=0.137*noise(31.7*u,t*8.91)
                let reach=(broad+choppy)*peak(u)*impact
                let depth = -2.941+0.256*v+0.097*noise(u*11,v*3-t*6)
                return V(x+u*2.328,0.281+v*(0.103+reach),depth)
            }
            scene.surface(127,12,.water) { a,v in
                let u=a*2-1
                let foaminess=step(0.38,0.931,v+0.32*(noise(18*u,v*4)-0.5))
                let c=mix(rgb(0x249bad),rgb(0xd3fff5),foaminess)
                return (edge(u,v),c)
            }
            for i in 0..<206 {
                let key=908+i*13
                let u=signed(key)
                let size=(0.023+0.074*random(key+1))*impact
                let p=edge(u,0.847+0.18*random(key+2))+zAxis*0.062
                let tint=mix(rgb(0x78d6de),foam,random(key+3))
                scene.oval(p,V(1.378,1.047,0.859)*size,tint,.foam,14,u*0.741)
                for j in 1...3 {
                    let offset=V(signed(key+3*j),random(key+4*j),signed(key+5*j))
                    let r=size*(0.27+0.25*random(key+6*j))
                    scene.ball(p+offset*size,r,foam,.foam,r>0.019 ? 12:8)
                }
            }
        }
        // Each filament rides a short independent arc, then breaks up. The
        // spray shares that launch direction, with its own drag and gravity.
        for i in 0..<67 {
            let id=i*81+29
            let u=signed(id)
            let scale=1-0.593*u*u
            let b=2.873+0.169*random(id+1)+0.091*u*u
            let age=t-b
            if age<=0 || age>0.829 { continue }
            let origin=V(x+1.343*u,0.173,-2.981+0.174*signed(id+2))
            let velocity=V(3.344*u+1.991*signed(id+3),scale*(7.026+5.164*random(id+4)),1.719+1.377*random(id+5))
            let g:Float=15.76
            let life=velocity.y/g
            let p=origin+velocity*age-yAxis*(age*age*g)
            if p.y<0.287 { continue }
            let r=0.019+0.104*power4(random(id+6))
            let fade=step(life*0.89,life*0.32,age)
            if fade>0.039 && i%3 != 0 {
                let color=mix(rgb(0xa1e6de),rgb(0x30a4b9),random(id+7))
                scene.hose(13,8,.water) { v in
                    let q=age*v
                    let twist=0.136*sinf(4*v+Float(id))*v
                    let point=origin+velocity*q-yAxis*(g*q*q)+xAxis*twist
                    let width=r*fade*(1-v*0.931)*(0.98+0.28*sinf(8*v+Float(id)))
                    return (point,width,mix(color,froth,v))
                }
            }
            for j in 0..<28 {
                let seed=id*321+17*j
                let lag=age-0.146*random(seed+8)
                if lag<=0 { continue }
                let delta=V(1.397*signed(seed+1),2.84*signed(seed+2),1.751*signed(seed+3))
                let v=velocity+delta
                let q=origin+v*lag-yAxis*(g*lag*lag)
                if q.y<0.396 || q.x < -6.88 || q.z > -0.18 { continue }
                let size=0.0042+0.032*power4(random(seed+4))
                let color=mix(foam,V(1.138,1.128,0.906),random(seed+5))
                let direction=unit(v-2*lag*g*yAxis)
                let right=unit(cross(direction,zAxis))
                let normal=cross(right,direction)
                let stretch=1.11+0.161*abs(v.y-2*g*lag)
                scene.egg(q,direction*(size*stretch),right*size,normal*size,color,.spray,size>0.019 ? 14:(size>0.009 ? 10:8))
                let light=0.13+0.87*peak((lag-0.28)/0.23)
                if j%6==0 {
                    scene.glints.append((q+zAxis*size,0.021+3.01*size,V(1,0.84,0.482)*light))
                }
            }
        }
    }
}
