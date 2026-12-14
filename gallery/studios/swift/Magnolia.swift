import Darwin
import simd

// A petal is the integral of its changing inclination along a fixed length.
// The two lips, central rib and tiny gold beads are evaluated on the same
// curved surface at every frame. No interpolation between flat silhouettes.
private struct Petal {
    let f:Frame
    let root:U
    let length:Float
    let spread:Float
    let curl:Float
    let initial:Float
    let opening:Float
    let width:Float
    let seed:Float
    let leaf:Bool
    func point(_ u:Float,_ v:Float,_ out:Float=0)->V {
        let side=2*u-1
        let slope=initial+curl*v
        let a=0.5*curl*v
        let scale=abs(a)>0.004 ? sinf(a)/a:1-a*a/6
        let reach=length*v*scale
        var x=root.x+reach*cosf(initial+a)
        var h=root.y+reach*sinf(initial+a)
        let bulb=max(0,sinf(v*pi))
        let sw=powf(bulb,leaf ? 0.84:0.596)
        let half=width*sw*(0.733+0.622*v)+0.004
        let phi=min(spread,atan2f(half,max(x,0.02)))
        let arch=sq(side)*sw
        let flare=(0.134+0.051*opening)*arch
        let fold=0.027*side*bulb+0.019*bulb*cosf(8*side+seed)
        let edge=0.026*side*sw*cosf(9.17*v+seed)*opening
        let curlHeight=flare+fold+edge+out
        x-=curlHeight*sinf(slope)
        h+=curlHeight*cosf(slope)
        let reflex=0.144*opening*bulb*bulb
        let wave=0.026*cosf(19.1*v+seed)*sw*sq(side)*opening
        let roll=0.124*side*arch*opening
        let twist=0.162*sin(v*pi)+v*(0.209-0.101*opening)
        let wind=0.062*side*side*sw
        let p=pol(twist+wind+phi*side,max(0.044,x),h-reflex+wave+roll)
        return f.point(p)
    }
}
func magnolia(_ g:Scene) {
    let t=g.time
    let unfurl=ease(0.017,0.793,t)
    let lift=ease(0.257,0.941,t)
    let finish=ease(0.743,1,t)
    let aim=V(0.163-0.219*unfurl,0.098-0.284*lift,0.531-0.483*unfurl-0.189*lift+0.116*finish)
    let az:Float = -2.158+0.863*t
    let angle:Float=0.137+1.081*lift
    let back=pol(az,cosf(angle),sinf(angle))*(5.661+1.103*unfurl)
    let span=2.62+1.196*unfurl+1.578*lift+0.104*finish
    g.lens.look(aim+back,aim,span,0,1.542-0.424*unfurl,-0.349)
    g.lens.frame=Frame(aim+back,normal:back,up:Z) * .rz(0.11-0.16*lift)
    g.light.key=unit(V(-0.679+0.708*t,-0.756,1.146))
    g.light.hue=V(1.274,1.108,0.964)
    g.light.sky=V(0.404,0.293,0.442)
    g.light.halo=V(1.011,0.623,0.489)
    g.light.fade=V(0.173,0.043,0.069)
    g.light.bgSize=0.968
    g.light.center=U(0.214+0.562*unfurl,0.173+0.254*lift)
    g.light.yaw=0.169+0.669*t
    g.light.pitch=0.418+0.33*cosf(5*t)
    g.light.wash=V(1.138,0.983,0.964)
    g.light.exposure=0.749
    g.light.shadow=0.623
    g.light.ao=1.19
    g.light.bloom=0.114
    let f=Frame.rz(0.041-0.736*t)
    let gold=g.mat(richGold,0.976,0.152,.plain,coat:0.631)
    let rim=g.mat(paleGold,0.849,0.183,.plain,coat:0.436,emit:0.047)
    let bronze=g.mat(V(0.403,0.161,0.029),0.876,0.164,.brushed)
    let emerald=g.mat(V(0.017,0.326,0.224),0.527,0.173,.jade,coat:0.639,b:V(0.009,0.048,0.043))
    let pearl=g.mat(V(0.923,0.729,0.657),0.146,0.171,.nacre,coat:0.81,emit:0.096)
    let garnet=g.mat(V(0.529,0.014,0.034),0.439,0.127,.crystal,coat:0.875,emit:0.117)
    let sapphire=g.mat(I,0,0.071,.refract)
    let stem=g.mat(V(0.019,0.146,0.093),0.631,0.246,.brushed,s:2.51)
    g.local=f
    let branch:[V]=[V(-0.934,0.748,-3.74),V(-0.617,0.123,-1.703),V(0.178,0.024,-0.974),V(0,0,-0.391)]
    g.tapered(47,stem,19){u in
        let p=bez(branch[0],branch[1],branch[2],branch[3],u)
        return (p,0.143-0.054*u)
    }
    for j in 0..<5 {
        let a=Float(j)*tau/5
        g.wire(73,0.009,rim,6){ u in
            let p=bez(branch[0],branch[1],branch[2],branch[3],u)
            return p+pol(a+u*tau,0.141-0.054*u)
        }
    }
    g.oval(f.offset(-0.451*Z),V(0.413,0.413,0.219),emerald,36,17)
    g.torus(f.offset(-0.503*Z),0.391,0.041,gold,72,12)
    g.cyl(f.offset(-0.417*Z),0.394,0.31,bronze,71,bevel:0.036)
    for level in 0..<4 {
        let leaf=level==0
        let count=[7,10,9,7][level]
        let length:Float=[1.689,2.109,1.827,1.486][level]
        let width:Float=[0.237,0.618,0.538,0.492][level]
        let angle:Float=[-0.216,0.186,0.446,0.701][level]
        let foot:Float=[-0.477,-0.301,-0.183,-0.051][level]
        let dark:V=[V(0.009,0.067,0.041),V(0.472,0.034,0.073),V(0.777,0.089,0.173),V(0.446,0.021,0.061)][level]
        let pale:V=[V(0.043,0.374,0.263),V(1.016,0.762,0.691),V(1.057,0.504,0.484),V(0.983,0.278,0.287)][level]
        for j in 0..<count {
            let k=level*31+j
            let b=hash(k+513)
            let w=0.022*hash(k+402)
            let shift=Float(level)*2.394
            let a=tau*Float(j)/Float(count)+shift+w
            let begin:Float = -0.146+0.149*Float(level)+0.054*b
            let open=ease(begin,begin+0.438+0.041*b,t)
            let spread=(pi/Float(count))*(0.924+0.076*open)
            let theta=mix(leaf ? 0.169:0.626,angle+0.046*b,open)
            let bow=mix(leaf ? 1.675:1.966,0.083+0.141*b,open)
            let root=U(0.41-0.037*Float(level),foot+0.014*b)
            let il=length*(0.972+0.047*hash(k+716))
            let blossom=Petal(f:f * .rz(a),root:root,length:il,spread:spread,curl:bow,initial:theta,opening:open,width:width,seed:8.73*b,leaf:leaf)
            let c=mix(dark,pale,0.053*b)
            let surface=g.mat(c,leaf ? 0.417:0.164,0.198,.petal,coat:0.711,emit:0.073,b:pale,k:4.17*b)
            g.patch(21,39,surface){u,v in blossom.point(u,v)}
            for flank:Float in [0,1] {
                g.wire(53,leaf ? 0.008:0.0093,gold,7){v in blossom.point(flank,v)}
            }
            g.tapered(39,leaf ? rim:gold,6){v in
                let p=blossom.point(0.5,0.013+v*0.962,0.002)
                return (p,0.012*(1-0.87*v))
            }
            if !leaf {
                for s in 0..<4 {
                    let side:Float=s%2==0 ? 0.087 : 0.913
                    let pos:Float=s<2 ? 0.419:0.641
                    g.ball(blossom.point(side,pos,0.014),0.021,pearl,8)
                }
                let end=blossom.point(0.5,1)
                g.ball(end,0.028,rim,11)
                let pulse=hump((t-0.314-0.571*hash(k+63))*13.86)
                if pulse>0 {g.sparkle(end,0.046,V(3.49,2.187,1.043)*pulse,0.761)}
            }
        }
    }
    // Brass tendrils carry tiny pearls and garnets as their inner shafts
    // extend. The socket rises behind them, exposing the central sapphire.
    let reveal=ease(0.506,0.846,t)
    let socket=f.offset(Z*(-0.104+0.543*reveal)) * .rz(1.167*reveal)
    g.cyl(f.offset(-0.153*Z),0.237,0.109+0.548*reveal,bronze,63,bevel:0.026)
    g.torus(socket,0.311,0.056,gold,79,12)
    var cut=Lap()
    cut.trim(Z,0.147)
    cut.trim(-Z,0.224)
    for j in 0..<10 {
        let a=Float(j)*tau/10
        cut.trim(pol(a,1,1.19),0.309)
        cut.trim(pol(a+pi/10,1,0.633),0.312)
        cut.trim(pol(a+pi/10,1,-1.267),0.318)
        cut.trim(pol(a,1,-0.712),0.312)
    }
    cut.surface(g,socket,bronze,sapphire,gold,1.793,V(7.18,1.391,0.306),0.049)
    for j in 0..<28 {
        let theta=Float(j)*tau/28
        let q=socket.offset(pol(theta,0.346,0.049))
        g.ball(q.p,0.031,j%2==0 ? pearl:rim,9)
    }
    for j in 0..<41 {
        let a=Float(j)*2.39996
        let z=hash(j+364)
        let start=0.449+0.196*hash(j+991)
        let progress=ease(start,start+0.301,t)
        let span=0.391+progress*(0.264+0.271*z)
        let h=0.096+progress*(0.286+0.279*hash(j+117))
        let p=f.point(pol(a,0.234,-0.041))
        let q=f.point(pol(a-0.15,0.316,0.233+0.166*progress))
        let b=f.point(pol(a+0.186,span*0.897,h+0.109))
        let tip=f.point(pol(a+0.169,span,h))
        g.tapered(20,gold,6){v in (bez(p,q,b,tip,v),0.016-0.008*v)}
        let r=0.023+0.031*progress
        g.ball(tip,r,j%4==0 ? garnet:pearl,11)
        g.torus(Frame(tip),r,0.005,gold,13,5)
    }
    for j in 0..<1014 {
        let a=Float(j)*2.39996
        let u=(t-0.616-0.218*hash(j+731))/(0.266+0.33*hash(j+384))
        if u<=0 || u>=1 {continue}
        let distance=0.364+u*(0.831+2.61*hash(j+105))
        let r=0.003+0.021*fourth(hash(j+652))
        let z=0.321+u*(0.613+2.301*hash(j+284))-0.992*sq(u)
        let p=f.point(pol(a+u*0.41,distance,z))
        let light=0.31+0.97*fourth(sinf(12*u+a))
        let opacity=ease(0,0.119,u)*ease(1,0.671,u)
        let color=V(2.627,1.427,0.641)*(opacity*light)
        g.sparkle(p,r,color,j%39==0 ? 0.517:0)
    }
    let flash=hump((t-0.942)*22)
    if flash>0 {
        g.sparkle(socket.point(V(-0.104,0.076,0.159)),0.095,V(2.318,3.585,5.614)*flash,0.816)
    }
    g.dust(191,V(1.079,0.427,0.314),5.63,993,0.63)
}
