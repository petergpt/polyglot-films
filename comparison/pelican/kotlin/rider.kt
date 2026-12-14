import java.io.FileDescriptor
import java.io.FileOutputStream
fun main(args:Array<String>){
    require(args.size==6 && args[0]=="6")
    val width=args[1].toInt();val height=args[2].toInt()
    val first=args[3].toInt();val count=args[4].toInt();val total=args[5].toInt()
    require(width>0 && height>0 && first>=0 && first+count<=total && total>0)
    val scene=Studio(width,height)
    val out=FileOutputStream(FileDescriptor.out)
    for(frame in first until first+count){
        val start=System.nanoTime()
        scene.reset(6.0*frame/total)
        scene.coast()
        scene.roadster()
        scene.pelican()
        val built=System.nanoTime()
        scene.draw()
        out.write(scene.result)
        if(System.getenv("TIMING")=="1")System.err.println("$frame   ${scene.vertices} vertices ${scene.faces/3} faces    build ${(built-start)/1000000}ms   total ${(System.nanoTime()-start)/1000000}ms")
    }
    out.flush()
}
