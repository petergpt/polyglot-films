import kotlin.math.*

fun Stage.scene(id:Int) {
    when (id) {
        1 -> submarine()
        2 -> railway()
        3 -> observatory()
        4 -> breakfast()
        5 -> chapel()
        6 -> folio()
        7 -> gramophone()
        8 -> vault()
        9 -> verdure()
        10 -> porcelain()
        11 -> furnace()
        12 -> bambooRoom()
        13 -> chocolatier()
        14 -> guardian()
        15 -> alchemy()
        else -> error("Film $id is not installed")
    }
}
fun main(args:Array<String>) {
    require(args.size==6){"Usage: ./render ID WIDTH HEIGHT FIRST COUNT TOTAL"}
    val a=args.map{it.toInt()};val id=a[0];val w=a[1];val h=a[2];val first=a[3];val count=a[4];val total=a[5]
    require(id in 1..15&&w>0&&h>0&&first>=0&&count>0&&total>=first+count)
    val stage=Stage(w,h)
    val out=java.io.FileOutputStream(java.io.FileDescriptor.out)
    val profile=System.getenv("PROFILE")!=null
    val tm=java.lang.management.ManagementFactory.getThreadMXBean()
    for(frame in first until first+count) {
        var start=tm.currentThreadCpuTime
        fun tick():String{val t=tm.currentThreadCpuTime;val s=((t-start)/1000000L).toString();start=t;return s}
        stage.reset(frame.toDouble()/max(1,total-1));stage.scene(id);val m=tick()
        stage.shade();if(id==12)stage.mirrorPond();val l=tick()
        stage.scatter();stage.sprites();val a=tick()
        stage.halo();val b=tick()
        stage.finish();val c=tick()
        out.write(stage.output)
        if(profile)System.err.println("frame $frame ms, geometry $m, shading $l, scatter $a, bloom $b, finish $c, pipe "+tick())
    }
    out.flush()
}
