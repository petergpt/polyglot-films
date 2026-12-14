import Darwin
import simd
let args=CommandLine.arguments
func usage()->Never {
    fputs("Usage: ./render ID WIDTH HEIGHT FIRST COUNT TOTAL\n",stderr)
    exit(2)
}
guard args.count == 7,
      let id=Int(args[1]), let w=Int(args[2]), let h=Int(args[3]),
      let first=Int(args[4]),let count=Int(args[5]),let total=Int(args[6]),
      (1...15).contains(id),w>=2,h>=2,first>=0,total>0,count>=0,first+count<=total else {usage()}
let studio=Studio(w,h)
let trace=getenv("SWIFT_STUDIO_TIMING") != nil
for frame in first..<(first+count) {
    let t=Float(frame)/Float(max(1,total-1))
    let g=Scene(id,t)
    compose(g)
    studio.draw(g,trace)
    if fwrite(studio.rgb.p,1,w*h*3,stdout) != w*h*3 { exit(1) }
}
