import kotlin.math.*

// Catmull-Rom through the shoulder, elbow, wrist, and finger fan.
private fun curve(nodes:Array<V>,t:Double):V{
    val k=t.coerceIn(.0,.9999999)*(nodes.size-1)
    val i=k.toInt(); val u=k-i
    val a=nodes[max(i-1,0)];val b=nodes[i];val c=nodes[i+1];val d=nodes[min(nodes.lastIndex,i+2)]
    return b+(c-a)*(.5*u)+(a*2.0-b*5.0+c*4.0-d)*(.5*u*u)+(b*3.0-a-c*3.0+d)*(.5*u*u*u)
}
private val nearTop=arrayOf(
    V(.18,2.124,.353),V(.074,2.371,.521),V(-.104,2.53,.69),V(-.304,2.706,.881),V(-.652,2.873,1.043),
    V(-.884,2.897,1.142),V(-1.017,2.94,1.232),V(-1.151,2.979,1.286),V(-1.319,3.009,1.307))
private val nearEdge=arrayOf(
    V(-.31,1.981,.432),V(-.716,1.887,.554),V(-1.121,1.83,.732),V(-1.5,1.816,.944),V(-1.876,1.889,1.033),
    V(-2.319,1.99,1.124),V(-2.684,2.327,1.245),V(-2.689,2.726,1.31),V(-2.27,3.124,1.312))
private val farTop=arrayOf(
    V(.124,2.21,-.293),V(-.163,2.651,-.56),V(-.181,3.206,-.776),V(.24,3.596,-.948),V(.838,3.792,-1.074),
    V(1.266,3.937,-1.209),V(1.525,3.949,-1.321),V(1.749,3.951,-1.409),V(1.933,3.959,-1.524))
private val farEdge=arrayOf(
    V(.454,2.014,-.445),V(.577,2.669,-.693),V(.806,3.108,-.808),V(1.33,3.235,-.944),V(1.911,3.284,-1.181),
    V(2.547,3.302,-1.346),V(3.026,3.388,-1.483),V(3.151,3.673,-1.563),V(2.769,4.06,-1.649))
private val foldTop=arrayOf(
    V(.168,2.114,.361),V(.106,2.306,.39),V(-.08,2.432,.447),V(-.31,2.464,.442),
    V(-.519,2.436,.427),V(-.671,2.404,.39),V(-.878,2.348,.339))
private val foldEdge=arrayOf(
    V(.017,1.951,.375),V(-.313,1.809,.447),V(-.649,1.816,.462),V(-.971,1.863,.42),
    V(-1.271,1.938,.399),V(-1.581,2.039,.351),V(-1.926,2.178,.299))
fun Studio.wing(act:Performance,s:Double){
    val near=s>0
    val spread=act.opened(s)
    val flutter=sin(time*7.5+s*2)*.013+act.storm*.018*sin(time*16+s*1.5)
    fun wingPoint(u:Double,v:Double,lead:Double=spread):V{
        val top=curve(if(near)nearTop else farTop,u)
        val bottom=curve(if(near)nearEdge else farEdge,u)
        val folded=mix(curve(foldTop,u),curve(foldEdge,u),v)
        val fold=V(folded.x,folded.y,s*(folded.z+.060*sin(PI*v)+.009*sin(PI*u)))
        val full=mix(top,bottom,v)+Z*(.093*sin(PI*v))
        val blend=mix(fold,full,lead)
        val turning=if(near)V(-.199,.13,.27) else V(-.277,.247,-1.01)
        return blend+act.shift+turning*(sin(PI*lead)*u)+V(.0,flutter*(.1+.91*u),.0)
    }
    // The far sail rolls forward to rebalance while the near arm brakes aft.
    val normal=V(-.017,.033,1.0)
    grid(48,22,M.IVORY){u,v->
        val p=wingPoint(u,v*.697)
        Dot(p-Z*.031,if(near)blend(pearl,linen,u) else 0xc3c5da)
    }
    val shoulder=wingPoint(.123,.38)
    oval(shoulder+V(-.041,-.012,-.056*s),X.rot(-.54*spread)*.215,Y.rot(-.54*spread)*.201,Z*.131,pearl,M.DOWN,23,38)
    val gust=act.storm
    for(row in 0..3){
        val count=when(row){0->17;1->15;2->13;else->11}
        for(j in 0 until count){
            val u=(j+.24)/(count-.75)
            val q=u*u
            val drift=sin(15.2*time+j*.848+row*.57+s)
            val tweak=(rnd(774*j+row*711+s.toInt())-.5)
            val flare=spread+.018*drift*gust*q
            val black=row==0 && j>=9
            val v0=when(row){0->.066;1->.025;2->.012;else->.0}
            val v1=when(row){0->1.0+.061*tweak;1->.84-.306*u+.084*tweak;2->.592-.20*u+.11*tweak;else->.347-.16*u+.068*tweak}
            val width=when(row){
                0->if(black) .101+.052*spread else .103+.058*spread
                1->.097+.057*spread
                2->.093+.05*spread
                else->.083+.047*spread
            }*(.89+.13*sin(u*PI))
            val push=.018*row+.009
            val tipFlutter=.013*sin(9.7*time+u*6)+gust*(.026*drift+.017)
            val root=wingPoint(u,v0)+Z*(push-.017)
            val end=wingPoint(u,v1,flare)+Z*(push+.013*gust)+V(-.05*s,.017,0.0)*(if(black)spread else .0)+
                V(-.21,.67,s)*tipFlutter*(.42+.6*q)
            val b=wingPoint(u-.021,mix(v0,v1,.33),mix(spread,flare,.3))+Z*(push+.023)
            val c=wingPoint(u-.026,mix(v0,v1,.71),mix(spread,flare,.67))+Z*(push+.026)+Y*(if(black).038 else .0)
            val base=when{
                !near&&!black->0xb2b7ca
                black->0x444964
                row==0->0xc4cfe2
                row==1->linen
                else->pearl
            }
            val tip=when{
                !near&&!black->0xe3dbcd
                black->blend(0x141929,0x263653,.54+tweak)
                row==0->0xf9f6f3
                else->milk
            }
            plume(root,b,c,end,normal,width,base,tip,if(black)M.JET else M.DOWN,
                if(black).36 else .639,if(black).016 else .022,row<2,if(row==0)25 else 15)
        }
    }
}
