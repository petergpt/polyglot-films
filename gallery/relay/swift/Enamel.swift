import Darwin

typealias LR = SIMD2<Double>
let hz = 48_000.0, length = 384_000
let turn = Double.pi * 2
let start = 0.75, picture = 143.0 / 24.0
let beat = 0.75

@inline(__always) func square(_ x:Double) -> Double { x*x }
@inline(__always) func clamp(_ x:Double) -> Double { min(1,max(0,x)) }
@inline(__always) func blend(_ a:Double,_ b:Double,_ x:Double) -> Double { a+(b-a)*x }
@inline(__always) func smooth(_ a:Double,_ b:Double,_ x:Double) -> Double {
    let u = clamp((x-a)/(b-a))
    return u*u*(3-2*u)
}
@inline(__always) func bow(_ x:Double) -> Double { square(max(0,1-x*x)) }
@inline(__always) func frame(_ x:Double) -> Int { Int((x*hz).rounded()) }
@inline(__always) func pan(_ x:Double) -> LR { LR(sqrt(1-x),sqrt(1+x)) }

struct Random {
    var state:UInt64
    init(_ seed:UInt64) { state=seed }
    mutating func white() -> Double {
        state &+= 0x9E3779B97F4A7C15
        var x=state
        x=(x ^ (x >> 30)) &* 0xBF58476D1CE4E5B9
        x=(x ^ (x >> 27)) &* 0x94D049BB133111EB
        x=x ^ (x >> 31)
        return Double(x >> 11) * (1.0/4503599627370496.0) - 1
    }
}

// Rotating pair of damped states. The radius controls bandwidth independently
// of the centre frequency, so the film can sweep a resonance without a jump.
struct Resonance {
    var a=0.0, b=0.0
    let pole:Double, weight:Double
    init(_ bandwidth:Double) {
        pole=exp(-Double.pi*bandwidth/hz)
        weight=sqrt(6*(1-pole*pole))
    }
    @inline(__always) mutating func excite(_ input:Double,_ frequency:Double) -> Double {
        let phase=turn*frequency/hz
        let c=cos(phase)*pole, s=sin(phase)*pole
        let next=a*c-b*s+weight*input
        b=a*s+b*c
        a=next
        return b
    }
}

final class Performance {
    var bus=[LR](repeating:LR.zero,count:length)
    var noise=Random(0xA76B914D)

    // Finite contact time followed by exponential loss. The first few cycles
    // can bend up under impact and settle as the striker lifts.
    func mode(_ when:Double,_ frequency:Double,_ gain:Double,_ decay:Double,
              _ position:Double,_ contact:Double,_ phase:Double,
              _ bend:Double=0,_ damper:Double=10) {
        if frequency>=18_800 || gain==0 {return}
        let i0=frame(when)
        let extent=min(9.6*decay,damper+1.22)
        let i1=min(length,i0+frame(extent))
        if i1<=i0 {return}
        let gain0=pan(position)*gain
        let release=exp(-1/(decay*hz))
        let lift=exp(-1/(contact*hz))
        let tap=exp(-1/(0.012*hz))
        let felt=exp(-1/(0.153*hz))
        let stop=frame(damper)
        var strength=1.0, held=1.0, strain=1.0
        let omega=turn*frequency/hz
        var state=phase
        for i in i0..<i1 {
            let j=i-i0
            let value=sin(state)*strength*(1-held)*smooth(Double(i1),Double(i1-384),Double(i))
            if i>=0 {bus[i]+=gain0*value}
            held*=lift
            strength*=release
            if j>=stop {strength*=felt}
            state+=omega*(1+bend*strain)
            strain*=tap
        }
    }

    func tap(_ when:Double,_ position:Double,_ colour:Double,_ decay:Double,
             _ gain:Double,_ attack:Double=0.00011) {
        var edge=Resonance(colour*0.473)
        var wood=Resonance(colour*0.097)
        let i0=frame(when), i1=min(length,i0+frame(12*decay))
        if i0>=i1 {return}
        let scale=pan(position)*gain
        var amp=1.0, onset=1.0
        let loss=exp(-1/(decay*hz))
        let hit=exp(-1/(attack*hz))
        for i in i0..<i1 {
            let q=noise.white()
            let a=edge.excite(q,colour)
            let b=wood.excite(q,0.413*colour)
            if i>=0 {bus[i]+=scale*((a*0.61+b*0.29)*amp*(1-onset))}
            amp*=loss
            onset*=hit
        }
    }

    // A fired enamel cap is struck against a spring-metal tongue. Its root
    // gently beats against the support. Bending and transverse modes above
    // it shed energy much faster than the pitch-bearing motion.
    func lamella(_ when:Double,_ f:Double,_ power:Double,_ hard:Double,
                 _ pos:Double,_ hold:Double) {
        let width=pow(440/f,0.35)
        let tail=0.707*width
        let strike=0.00074-0.00039*hard
        let snap=0.409+1.011*hard
        let bend=0.0031+0.006*hard
        let pull=1.58+0.00137*f
        mode(when,f,power*0.767,tail,pos,0.0035,0.043,bend,hold)
        mode(when+0.00041,f+pull,power*0.158,tail*0.821,pos+0.122,0.009,0.283,bend,hold)
        mode(when+0.00019,f-pull*0.91,power*0.123,tail*0.76,pos-0.126,0.0068,-0.261,bend,hold)
        // The enamel has a different stiffness and loss from the tongue.
        let ratios = [1.998,2.756,3.993,5.39,6.258,8.937,11.71,13.34,17.49]
        let levels = [0.133,0.231,0.071,0.161,0.132,0.091,0.106,0.057,0.041]
        let times = [0.257,0.289,0.183,0.116,0.102,0.048,0.031,0.029,0.019]
        for j in ratios.indices {
            let k=Double(j), ratio=ratios[j]
            let centre=f*ratio
            let roll=1-smooth(7800,17700,centre)
            let focus=0.844+0.156*cos((1.36+0.29*hard)*k)
            let amp=levels[j]*snap*power*focus*roll
            let offset=0.093*sin(k*2.64)
            mode(when,centre,amp,times[j]*width,pos+offset,strike+0.000091*k,0.34*k,bend*0.32,hold)
            if j==1 || j==3 {
                mode(when+0.00052,centre+4.09+3.51*k,amp*0.319,times[j]*width*0.842,
                     pos-offset-0.113,0.0017,0.62,bend*0.17,hold)
            }
        }
        // A vibrating support picks up the second bending mode after the
        // impact, then sends a quieter beating partial back to the tongue.
        let bridge=f*(2.759+0.00071*hard)
        mode(when+0.033,bridge-2.33,0.073*power,0.319*width,pos-0.213,0.041,0.261,0,hold)
        mode(when+0.041,bridge+4.71,0.061*power,0.273*width,pos+0.211,0.029,0.431,0,hold)
        let cap=4100+1.78*f
        tap(when,pos,cap,0.0028,power*(0.172+0.141*hard))
        tap(when+0.00093,pos*0.66,1457+77*hard,0.0045,0.179*power)
        mode(when,cap*0.728,0.107*snap*power,0.016,pos,0.00019,0.211,0.042)
        mode(when+0.00044,cap*1.25,0.082*power,0.009,pos,0.00027,-0.31,0.031)
        mode(when+0.00062,984+0.106*f,power*0.09,0.029,pos*0.5,0.00084,0.323,0.011)
    }

    func music() {
        // Equal-temperament note numbers, with A4 at index 69.
        let phrase:[(Double,Int,Double,Double,Double)] = [
            (0,67,0.854,0.59,0.664),
            (1,70,0.718,0.37,0.336),
            (1.5,74,0.804,0.67,0.779),
            (2.5,77,0.743,0.44,0.312),
            (3,81,0.811,0.79,0.724),
            (4,79,0.946,0.68,0.808),
            (5,74,0.799,0.45,1.108),
            (6.5,72,0.853,0.26,2.13)
        ]
        for (time,key,level,hardness,hold) in phrase {
            let f=440*pow(2,(Double(key)-69)/12)
            let pos=0.039*Double(key-74)
            lamella(start+beat*time,f,level,hardness,pos,hold)
        }
    }

    func note() {
        lamella(0.020,293.664768,0.88,0.557,0,10)
    }

    // Each hinge has a latch, a sprung pawl and a stop. Size shifts the
    // acoustic scale from the paired main catches to the six tiny knees.
    func pivot(_ seconds:Double,_ position:Double,_ power:Double,
               _ scale:Double,_ duration:Double) {
        let when=start+seconds
        let f=946*scale
        tap(when,position,4860*sqrt(scale),0.00169,power*0.741)
        mode(when,f,power*0.414,duration*0.203,position,0.00031,0.067,0.023)
        mode(when,f*2.698,power*0.189,duration*0.514,position,0.00027,0.61,-0.013)
        mode(when,f*4.56,power*0.165,duration*0.227,position,0.00016,0.448,0.028)
        mode(when+0.0014,f*0.554,power*0.304,duration*0.195,position*0.83,0.00062,0.318,0.093)
        // The contact excites a cluster of short, heavily damped case
        // modes. Stroke and return are deliberately different materials.
        tap(when+0.00062,position,1597*sqrt(scale),0.00396,power*0.484)
        mode(when+0.00039,397+0.088*f,power*0.38,0.00443,position,0.00049,0.47,0.192)
        mode(when+0.00077,214+0.182*f,power*0.198,0.00763,position,0.00077,0.593,-0.121)
        mode(when+0.00182,4318+0.357*f,power*0.086,0.0111,position,0.00121,0.24,0.04)
        let back=when+0.0117/scale
        tap(back,position,3042*sqrt(scale),0.00291,power*0.37)
        mode(back,1.69*f,power*0.221,duration*0.241,position,0.00019,0.54,-0.013)
    }

    func catches() {
        // The feelers move first, followed by the two locks on the seam.
        pivot(0.138,-0.182,0.189,2.33,0.029)
        pivot(0.269,0.183,0.145,2.16,0.017)
        pivot(0.654,-0.046,0.417,1.11,0.036)
        pivot(0.718,0.054,0.832,0.713,0.083)
        pivot(0.759,-0.108,0.471,0.919,0.053)
        // Turn angular progress into nonuniform tooth times. This is the
        // inverse of the eased rotation used by the blue covers.
        for j in 0..<15 {
            let index=Double(j)
            let u=(0.461+index+noise.white()*0.109)/15
            let phi=0.5-sin(asin(1-2*u)/3)
            let sec=picture*(0.12+0.61*phi)
            let left = j%2==0 ? -1.0:1.0
            let pos=left*blend(0.062,0.388,u)
            let s=1.49+0.38*noise.white()
            let amp=(0.161+0.057*noise.white())*(0.61+0.4*bow(2*u-1))
            pivot(sec,pos,amp,s,0.024)
            if j%3==1 {pivot(sec+0.038,-pos,amp*0.59,s*1.136,0.018)}
        }
        for (j,second) in [2.071,2.286,2.493,3.404,3.799,4.189].enumerated() {
            let left = j%2==0 ? -1.0:1.0
            let pos=left*(0.371+0.053*Double(j%3))
            let s=1.18+Double(j%3)*0.387
            pivot(second,pos,j<3 ? 0.301:0.416,s,0.033)
        }
        pivot(4.298,-0.451,0.353,1.283,0.043)
        pivot(4.386,0.466,0.437,1.026,0.057)
        pivot(5.302,-0.568,0.331,1.471,0.046)
        pivot(5.339,0.592,0.387,1.159,0.061)
        pivot(5.581,-0.032,0.262,0.842,0.052)
    }

    func sheen() {
        // The paired rubies cross the key light at these exact frame times.
        for side in [-1.0,1.0] {
            let when=start+picture*(0.57+0.22*side)
            let f=side<0 ? 3578.0:3851.0
            for j in 0..<4 {
                let n=Double(j)
                let a=(0.091+0.016*noise.white())/(1+0.334*n)
                let pan=side*(0.24+0.059*n)
                mode(when+0.011*n,f*(1+0.269*n),a,0.177,pan,0.011,0.18*n,0.0021)
                mode(when+0.011*n+0.0013,f*(1+0.269*n)+11,a*0.41,0.121,pan,0.014,-0.41,0.0014)
            }
        }
    }

    // The thin gold leaf radiates through resonances that tighten as it
    // stretches. Air loading follows the speed of the spar and the hover.
    func foil(_ side:Double) {
        var hiss=Resonance(2901), foil=Resonance(312)
        var wing=Resonance(647), spar=Resonance(103)
        var bearing=Resonance(118), buzz=Resonance(43)
        var feeler=Resonance(630)
        var rng=Random(side<0 ? 0xAB4F6C:0x755AD8)
        let i0=frame(start)
        for i in i0..<frame(start+6.391) {
            let sec=Double(i-i0)/hz
            let t=sec/picture
            let lift=smooth(0.12,0.73,t)
            let flex=smooth(0.33,0.89,t)
            let angle=15.4*t+0.035*side
            let velocity=abs(cos(angle))*flex
            let release=smooth(6.31,5.921,sec)
            let hinge=bow((t-0.425)/0.305)
            let opening=bow((t-0.61)/0.28)
            let hover=bow((t-0.755)/0.185)
            let cycle=0.53+0.47*sin(angle)
            let ga=velocity*velocity
            let flutter=0.819+0.138*cos(42*sec+0.84*side)+0.043*sin(74*sec+1.17*side)
            let motion=(0.711*opening+0.233*hover+0.609*ga)*flutter
            let sheen=sin(3.14159*lift)
            let x=rng.white()
            let y=rng.white()
            let w=hiss.excite(x,5813+1624*cycle)
            let v=foil.excite(y,2300+976*cycle+722*flex)
            let air=wing.excite(x,713+367*opening+231*cycle)
            let rib=spar.excite(y,293+104*cycle+193*flex)
            let click=bearing.excite(x,1471+627*lift+23*sin(71*sec))
            let catchRing=buzz.excite(y,627+218*sheen+63*sin(3*sec))
            let antenna=feeler.excite(y,4998+431*side*cos(8.4*t+side))
            let small=abs(cos(8.4*t+side))*smooth(0.0,0.121,t)*smooth(0.63,0.206,t)
            let friction=(0.026*click+0.019*catchRing)*hinge*(0.71+0.29*sin(41*lift+side))
            let leaf=(w*0.014+v*0.019+air*0.031+rib*0.016)*motion
            let liftNoise=(0.009*air+0.006*v)*hover
            let sound=friction+leaf+liftNoise+0.011*small*antenna
            let pos=side*(0.11+0.173*lift+0.259*flex)
            bus[i]+=pan(pos)*(release*sound)
        }
        // Thirteen embossed veins straighten along each wing, producing
        // short, irregular foil crackles and tiny bent-metal chirps.
        for j in 0..<13 {
            let u=(Double(j)+0.50+0.29*rng.white())/13
            let v=0.5-sin(asin(1-2*u)/3)
            let sec=picture*(0.33+0.56*v)+0.061*side
            let pos=side*(0.238+0.29*u)
            let when=start+sec
            let colour=4731+2103*rng.white()
            let gain=0.138+0.079*rng.white()
            tap(when,pos,colour,0.0062,gain)
            mode(when+0.0009,colour*0.32,gain*0.53,0.021,pos,0.001,0.2,0.093)
            tap(when+0.008+0.003*rng.white(),pos,colour*1.42,0.0026,gain*0.69)
        }
    }
    func world() {
        catches()
        sheen()
        foil(-1)
        foil(1)
    }

    func write(_ target:Double) {
        // DC blocking precedes the final soft window and peak calibration.
        var mean=LR.zero, peak=0.0
        let damping=1-exp(-turn*21/hz)
        for i in bus.indices {
            let x=bus[i]
            mean+=(x-mean)*damping
            let release=smooth(Double(length-1),Double(length-1)-0.238*hz,Double(i))
            let value=(x-mean)*release
            precondition(value.x.isFinite && value.y.isFinite)
            peak=max(peak,max(abs(value.x),abs(value.y)))
            bus[i]=value
        }
        precondition(peak>0)
        let factor=target*32767/peak
        var interleaved=[Int16](repeating:0,count:length*2)
        for i in bus.indices {
            let v=bus[i]*factor
            interleaved[2*i]=Int16(v.x.rounded()).littleEndian
            interleaved[2*i+1]=Int16(v.y.rounded()).littleEndian
        }
        interleaved.withUnsafeBytes { buffer in
            precondition(fwrite(buffer.baseAddress!,1,buffer.count,stdout)==buffer.count)
        }
    }
}

// Run the single synthesis thread at reduced utility priority in a sandbox
// that disallows process-wide priority changes.
_ = pthread_set_qos_class_self_np(QOS_CLASS_UTILITY,0)
let p=Performance()
switch CommandLine.arguments[1] {
case "music": p.music(); p.write(0.756)
case "world": p.world(); p.write(0.694)
case "note": p.note(); p.write(0.722)
default: exit(2)
}
