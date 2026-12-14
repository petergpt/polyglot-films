import Darwin
import simd

let snow=rgb(0xfffbf2), oyster=rgb(0xf7f1e4), chalk=rgb(0xeee8e1)
let smoke=rgb(0x243249), storm=rgb(0x171c2e), amber=rgb(0xff9815)
let honey=rgb(0xfec351), coral=rgb(0xf06417), orange=rgb(0xf37c16)
let creamSkin=rgb(0xffdc93)

extension Scene {
    // The cross section is a shallow vault with a raised rachis. Wind bends
    // the centre line independently of the transverse twist of the blade.
    func plume(_ root:V,_ tip:V,_ normal:V,_ bow:V,_ width:Float,_ color:V,_ seed:Int,_ detail:Int=1,_ twist:Float=0,_ long:Bool=false) {
        let dark=color.x<0.5
        let tangent=unit(tip-root)
        var across=unit(cross(normal,tangent))
        if length(across)<0.2 { across=unit(cross(yAxis,tangent)) }
        let n=unit(cross(tangent,across))
        let nu=detail==2 ? 22 : (detail==1 ? 12:7)
        let nv=detail==2 ? 10 : (detail==1 ? 6:4)
        let bend=signed(seed)*width*0.27
        let nick=0.59+0.33*random(seed+4)
        let notch=0.42+0.44*random(seed-7)
        let tint=0.981+0.042*random(seed+11)
        let mat:Mat=dark ? .featherDark : .feather
        func rachis(_ u:Float)->V {
            let drag=(4*u)*(1-u)
            return mix(root,tip,u)+(bow+across*bend)*drag
        }
        surface(nu,nv,mat) { t,v in
            let u=0.5-0.5*cosf(t*pi)
            let f=2*v-1
            let end=long ? 0.74:0.51
            let taper=powf(max(0.00001,1-powf(u,3.64)),Float(end))
            let breadth=width*taper*(0.037+0.963*step(-0.018,long ? 0.315:0.426,u))
            let split=f<0 ? nick:notch
            let jag=1-power4(abs(f))*0.121*peak((u-split)/0.052)
            let side=across*(f*breadth*jag)
            let ridge=(detail==0 ? 0.162:0.221)*(1-f*f)+0.037*peak(f/0.206)
            let cup=n*(breadth*(ridge+twist*u*f))
            let p=rachis(u)+side+cup
            let hue=0.836+0.164*step(0.05,0.65,u)+0.046*peak(f/0.25)
            let shade=color*Float(tint*hue)
            return (p,shade)
        }
        if detail==2 {
            let quill=dark ? rgb(0x555670):color*0.987
            hose(12,5,mat) { t in
                let u=t*0.89
                let taper=powf(max(0.00001,1-powf(u,3.64)),long ? 0.74:0.51)
                let breadth=width*taper*(0.037+0.963*step(-0.018,long ? 0.315:0.426,u))
                return (rachis(u)+n*(breadth*0.259),width*0.036*(1-0.922*t),quill)
            }
        }
    }
}
