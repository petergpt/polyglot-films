import simd
import Darwin
@inline(__always) func grain(_ i:Int,_ j:Int)->Float {
    random((i &* 131071) &+ (j &* 7789))
}
@inline(__always) func noise(_ x:Float,_ y:Float)->Float {
    let a=floorf(x), b=floorf(y)
    let i=Int(a),j=Int(b), u=ease(x-a), v=ease(y-b)
    let e=mix(grain(i,j),grain(i+1,j),u)
    let f=mix(grain(i,j+1),grain(i+1,j+1),u)
    return mix(e,f,v)
}
@inline(__always) func ridges(_ x:Float,_ y:Float)->Float {
    noise(x,y)*0.64+noise(2.41*x+9.9,2.53*y-3.1)*0.26+noise(6.31*x+2.1,6.29*y)*0.10
}
