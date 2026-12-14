import Darwin
import simd

// Clipping a wrapped strip by nearest-site bisectors creates puzzle pieces
// whose edges still agree after a shared high-frequency UV displacement.
private func fracture(_ seeds:[U],_ k:Int)->[U] {
    let p=seeds[k]
    var poly=[U(p.x-0.27,0),U(p.x+0.27,0),U(p.x+0.27,1),U(p.x-0.27,1)]
    for (j,q0) in seeds.enumerated() where j != k {
        var q=q0
        q.x -= roundf(q.x-p.x)
        let n=(q-p)*U(31,1), middle=(p+q)*0.5
        var next=[U]()
        for i in 0..<poly.count {
            let a=poly[i],b=poly[(i+1)%poly.count]
            let x=dot(a-middle,n),y=dot(b-middle,n)
            if x<=0 { next.append(a) }
            if (x>0) != (y>0) { next.append(mix(a,b,x/(x-y))) }
        }
        poly=next
    }
    return poly
}
func repair(_ g:Scene) {
    let t=g.time, order=ease(0.04,0.709,t)
    let bend=0.23*sinf(4.68*t)-0.23
    let bowl=Frame(V(0,0,0.107*order-0.011)) * .ry(-0.84+1.08*t) * .rx(bend*(1-order))
    g.local=bowl
    let target=V(0,-0.044,0)
    g.lens.look(V(0.68-1.73*t,2.26-1.64*order+1.06*ease(0.79,1,t),6.91),target,3.46-1.04*order+0.31*ease(0.722,1,t),-0.16+0.194*order,0.98,-0.99)
    g.light.yaw=0.41-0.86*t
    g.light.pitch=0.28+0.33*sinf(4.36*t)
    g.light.key=unit(V(0.64,0.65,0.47))
    g.light.hue=V(1.37,0.71,0.47)
    g.light.sky=V(0.33,0.19,0.16)
    g.light.fade=V(0.003,0.0009,0.00017)
    g.light.halo=V(0.071,0.016,0.011)
    g.light.bgSize=0.83
    g.light.center=U(0.62,0.41)
    g.light.wash=V(1.3,0.69,0.482)
    g.light.bloom=0.113
    g.light.shadow=0.71
    let red=g.mat(V(0.521,0.015,0.003),0.361,0.176,.lacquer,coat:0.88,emit:0.047)
    let inside=g.mat(V(0.107,0.002,0.002),0.469,0.201,.lacquer,coat:0.77,emit:0.034)
    let exposed=g.mat(V(0.269,0.102,0.033),0.28,0.44,.hammered,s:1.31)
    let gold=g.mat(V(1.0,0.609,0.199),0.918,0.145,.hammered,coat:0.38,emit:0.37,s:0.89)
    let fresh=g.mat(V(1.0,0.54,0.079),0.81,0.221,coat:0.37,emit:1.27)
    let brass=g.mat(V(0.943,0.598,0.137),0.95,0.185,.brushed,s:1.16)
    func shell(_ uv:U,_ thick:Float=0)->V {
        let u=uv.x*tau, v=uv.y
        let rough=0.016*sinf(16*v+7*u)+0.009*sinf(60*v+19*u)+0.0044*cosf(129*v-12*u)
        let a=u+rough
        let noise=0.013*cosf(22*u+9*v)+0.007*sinf(46*u-28*v)
        let w=v+noise*sinf(v*pi)
        let r=0.391+1.026*sinf(1.324*w)+0.166*w-thick
        let y = -0.832+1.477*powf(max(w,0),1.38)
        return V(r*cosf(a),y+thick*0.16,r*sinf(a))
    }
    var seeds=[U]()
    for j in 0..<3 {
        for i in 0..<9 {
            let x=(Float(i)+0.43*Float(j)+0.26*hash(109+j*29+i))/9
            let y=(Float(j)+0.21+0.57*hash(866+i+j*19))/3
            seeds.append(U(frac(x),y))
        }
    }
    for i in 0..<seeds.count {
        let seed=seeds[i], poly=fracture(seeds,i)
        if poly.isEmpty { continue }
        let u=seed.x*tau
        let center=shell(seed)
        let arrival=0.345+0.278*seed.y+0.073*hash(i+149)
        let remaining=1-ease(0.014+0.09*hash(i+114),arrival,t)
        let burst=0.38+1.01*hash(277+i)
        let translation=V(cosf(u)*burst,(seed.y-0.43)*1.62+0.23*hash(i),sinf(u)*burst)
        let rx=(hash(i+37)-0.5)*2.61*remaining
        let ry=(hash(i+78)-0.5)*1.71*remaining
        let rz=(hash(i+131)-0.5)*1.69*remaining
        let f=bowl.offset(center+translation*remaining) * .rx(rx) * .ry(ry) * .rz(rz) * Frame(-center)
        for j in 0..<poly.count {
            let a=poly[j], b=poly[(j+1)%poly.count]
            let length=simd_length((b-a)*U(6,1))
            let n=max(5,Int(48*length))
            // The two faces and the fracture surface form a closed shard.
            for insidePiece in 0...1 {
                let m=insidePiece==1 ? inside:red
                let h:Float=insidePiece==1 ? 0.066:0
                let begin=g.vs.count
                g.patch(n,10,m,f){x,y in shell(mix(mix(a,b,x),seed,y),h)}
                for k in begin..<g.vs.count {
                    let q=g.vs[k].uv
                    let uv=mix(mix(a,b,q.x),seed,q.y)
                    let pos=shell(uv,h)
                    let a=atan2f(pos.z,pos.x)
                    let angle=a+tau*roundf(uv.x-a/tau)
                    let v=powf(max(0,(pos.y+0.832-0.16*h)/1.477),1/1.38)
                    let dr=1.3584*cosf(1.324*v)+0.166
                    let dy=2.03826*powf(v,0.38)
                    let normal=unit(V(dy*cosf(angle),-dr,dy*sinf(angle)))
                    g.vs[k].n=f.vec(normal)
                    g.vs[k].uv=U(angle,pos.y)
                }
            }
            let lip=a.y>0.999 && b.y>0.999
            g.patch(n,2,lip ? brass:exposed,f){x,y in shell(mix(a,b,x),0.066*y)}
            if lip {
                g.wire(n,0.017,brass,8){x in f.point(shell(mix(a,b,x))) }
                continue
            }
            // A gold mend climbs from the foot of the vessel to its lip.
            let front=1.186*ease(0.364,0.951,t)-0.09
            let h=0.0086+0.0028*cosf(41*a.x+63*b.y)
            if front>=min(a.y,b.y) && remaining<0.01 {
                let low=a.y<b.y ? a:b, high=a.y<b.y ? b:a
                let span=max(0.001,high.y-low.y)
                let q=saturate((front-low.y)/span)
                let last=mix(low,high,q)
                let tip=f.point(shell(last))
                if q>0.008 {
                    g.wire(n,h,gold,7){x in f.point(shell(mix(low,last,x),-0.003))}
                    g.wire(n,h*0.59,brass,6){x in f.point(shell(mix(low,last,x),0.069))}
                }
                if q<1 {
                    g.sparkle(tip,0.017,V(2.47,1.43,0.394),0.78)
                    for k in 0..<8 {
                        let progress=frac(Float(k)/8+t*4.11)
                        let shift=f.vec(V(cosf(Float(k)*2.39),2.18,sinf(Float(k)*2.39)))
                        let p=tip+shift*progress*0.064
                        g.ball(p,0.007*(1-progress)+0.0014,fresh,7)
                    }
                }
            }
        }
    }
    let stand=bowl.offset(-Y*0.978) * .rx(-pi*0.5)
    g.cyl(stand,0.438,0.166,inside,66,bevel:0.039)
    g.torus(stand.offset(Z*0.031),0.422,0.012,brass)
    g.torus(stand.offset(Z*0.148),0.473,0.018,brass)
    g.dust(296,V(0.71,0.39,0.092),3.14,428,0.56)
}
