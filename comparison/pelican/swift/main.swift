import Darwin
import simd
let args=CommandLine.arguments
guard args.count == 7, args[1]=="6", let w=Int(args[2]), let h=Int(args[3]), let first=Int(args[4]), let count=Int(args[5]), let total=Int(args[6]), w>0 && h>0 && first>=0 && total>0 && first+count<=total else { exit(2) }
for index in first..<(first+count) {
    let ride=Ride(6*Float(index)/Float(total))
    let camera=Camera(ride,w,h)
    let scene=Scene()
    bicycle(scene,ride)
    pelican(scene,ride)
    #if BLOCKING
    var b=V(repeating:99999), a=V(repeating:-9999)
    for point in scene.points {
        let xy=camera.project(point.p)
        b=simd_min(b,xy); a=simd_max(a,xy)
    }
    print(index,Int(b.x),Int(b.y),Int(Float(w)-a.x),Int(Float(h)-a.y))
    #else
    coast(scene,ride)
    let render=Painter(scene,camera,ride,w,h)
    let pixels=render.develop()
    pixels.withUnsafeBytes { data in
        if fwrite(data.baseAddress,1,data.count,stdout) != data.count { exit(3) }
    }
    #endif
}
