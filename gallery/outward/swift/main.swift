import Darwin
import simd

let args=CommandLine.arguments
_ = pthread_set_qos_class_self_np(QOS_CLASS_UTILITY,0)
if args.count==2 && args[1]=="track" {
    for k in 0..<48 {
        if k==0 {print("0.5 0.5 1 0");continue}
        let q=LensDrop(Float(k))
        print(Double(q.cx),Double(q.cy),Double(q.scale),Double(q.angle))
    }
    exit(0)
}
guard args.count==5,let w=Int(args[1]),let h=Int(args[2]),
      let first=Int(args[3]),let count=Int(args[4]),
      first>=0,count>=0,first+count<=144,w>=16,h>=9 else {exit(2)}
let studio=Studio(w,h)
let debug=getenv("TIDE_TIMING") != nil
for k in first..<(first+count) {
    if k==0 {studio.rgba.reset(0)}
    else {studio.draw(Stage(Float(k)),debug)}
    if fwrite(studio.rgba.p,1,w*h*4,stdout) != w*h*4 {exit(1)}
}
