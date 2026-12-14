// THE ROSE COURT — front-row view into a sunlit hypostyle court.
// Angular position, depth and material angle are kept separate. The
// dancer spots toward the audience, the cloth trails the turning waist.
.include "pen.inc"
fields u,v,x,y,h,w,d,t,k,a,b,q,p,s,c,i,j,l,m,n,z,seed,sz,alpha,bias,light
fields bodyX,bodyY,look,face,profile,yaw,lat,front,turn,carry,spin,lift,open,settle,flare,step
fields archTier,archI,archX,archY,archR,archW,archBase,archSide,stone,arc1,arc2,colW
fields tile,twig,leaf,pot,roof,tower,farTree,fruit,fruitx,fruity,sky,close5
fields rr,gg,bb,red,green,blue,r1,g1,b1,r2,g2,b2,dx,dy,rx,ry,srcx,srcy
fields depth,wet,ripple,wake,ring,lightY,focus,shimmer,shadow,base,noise1,noise2,heat
fields tier,F0,F1,R0,R1,down,hem,fold,sweep,twist,ruffle,swirl,sway,inner,outer,silk
fields phi,f0,f1,ca,sa,hx,hy,ax,ay,bx,by,px0,py0,qx0,qy0,dir,run,row,mode
fields arm,armz,pass,side,el,wr,upper,lower,sx,sy,ex,ey,wx,wy,wa,wb,armlen,ang
fields lx,ly,hand,finger,fingerX,fingerY,palm,reach,grip,wide,blade,arc,angle
fields curve5,mask5,chin5,cheek5,cast5,gold5
fields nose,eye,chin,ear,rose,petal,petalpass,petalX,petalY,fall,rise,phase,age,orbit,pz
fields radius5,part,headX,headY,hair,roll,drift,shape,brace,cloth,shine,pi2,dart,frill
.globl _film5
_film5:
    enter
    E u,time,1.5,-,3,/,sat
    E turn,u,ease,tau,*,dub
    E spin,u,pi,*,sin
    E carry,time,1.61,-,3.23,/,ease,tau,*,dub
    E lift,time,0.12,-,1.36,/,ease
    E settle,time,4.34,-,1.34,/,ease
    E open,time,4.78,-,0.99,/,ease
    E flare,time,1.38,-,0.99,/,ease,time,4.22,-,1.47,/,ease,rev,*
    E sway,time,4.72,-,0,max
    E flare,flare,sway,13,*,sin,sway,2.83,*,neg,exp,*,0.079,*,+,0,max
    E yaw,turn,time,2.76,*,sin,spin,rev,*,0.105,*,+
    E front,yaw,cos
    E lat,yaw,sin
    E look,turn,turn,sin,0.51,*,-,time,2.47,*,cos,0.085,*,spin,rev,*,+
    E face,look,cos
    E profile,look,sin
    E bodyX,960,lat,18,*,+,lift,rev,22,*, -,settle,12,*,+
    E bodyY,time,2.87,*,sin,3.5,*,flare,11,*,-
    E headX,bodyX,profile,7,*,+
    E headY,bodyY,222,+
    bl Lcourt
    V snapshot,0
    shader raster,Ltiles,0,613,1920,1080
    bl Lbranches
    bl Lrings5
    V snapshot,1
    E petalpass,0
    bl Lpetals
    bl Lunderskirt
    bl Lfeet
    E pass,0
    bl Larms
    bl Lbodice
    bl Lfabric
    bl Lhead5
    E pass,1
    bl Larms
    E petalpass,1
    bl Lpetals
    V snapshot,2
    V snapshot,3
    V blur,3,8
    shader raster,Lfinish5,0,0,1920,1080
    leave

Lcourt:
    beginfun
    G linear,0x45a6b8,0xffebbb,0,0,0,563,1,1
    V paint
    P glow,0xfff1bd,590,183,865,663,0.93
    loop farTree
        E x,farTree,101,+,rnd,1920,*
        E y,farTree,347,+,rnd,142,443,lin
        E sz,farTree,rnd
        V rgb,sz,70,66,lin,sz,48,113,lin,sz,37,92,lin,0.84
        V oval,x,y,sz,47,28,lin,sz,129,64,lin
        V fill
    next farTree,109
    P box,0xf3ce9f,0,555,1920,158,1
    P box,0x497877,0,548,1920,52,1
    P box,0xffdc99,0,550,1920,8,1
    P box,0x5a7976,0,602,1920,22,1
    // Receding gallery, small end, middle arcade and foreground piers.
    loop archTier
        cond ge,Lmiddle,archTier,1
        E archR,114
        E archW,27
        E archY,455
        E archBase,607
        E n,7
        E m,279
        E close5,0.28
        b Llayer
Lmiddle:
        cond ge,Llarge,archTier,2
        E archR,244
        E archW,55
        E archY,430
        E archBase,636
        E n,5
        E m,596
        E close5,0.65
        b Llayer
Llarge:
        E archR,457
        E archW,92
        E archY,422
        E archBase,714
        E n,3
        E m,1073
        E close5,1
Llayer:
        loop archI
            E archX,archI,n,1,-,0.5,*,-,m,*,960,+
            bl Larch
        next archI,n
        cond ge,Lnofade,archTier,2
        P box,0xffebc0,0,0,1920,655,archTier,0.164,*,neg,0.316,+
Lnofade:
    next archTier,3
    P glow,0xffcc75,508,92,831,576,0.31
    P glow,0xfffacc,680,112,499,425,0.54
    endfun

Larch:
    beginfun
    V save
    V translate,archX,archY
    E w,archW,archR,+
    E h,archBase,archY,-
    E colW,archW,1.27,*
    // Spandrels curve away from each opening.
    V move,w,neg,0
    V line,w,neg,640,neg
    V line,w,640,neg
    V line,w,0
    V line,archR,0
    V bez,archR,archR,0.553,*,neg,archR,0.553,*,archR,neg,0,archR,neg
    V bez,archR,0.553,*,neg,archR,neg,archR,neg,archR,0.553,*,neg,archR,neg,0
    V close
    cond lt,LopenSky,archTier,1
    G linear,0xf5c77f,0x966131,w,neg,434,neg,w,31,1,1
    V fill
    b Lspandrel
LopenSky:
    V path
Lspandrel:
    V arc,0,0,archR,archW,0.071,*,-,pi,tau
    P ink,0x753134,archW,0.41,*,0.92
    V arc,0,0,archR,archW,0.12,*,-,pi,tau
    P ink,0xf0b35b,archW,0.037,*,0.87
    E z,archR,archW,0.5,*,+
    loop stone
        E arc1,stone,23,/,pi,*,pi,+
        E arc2,arc1,pi,23,/,+,0.001,+
        V arc,0,0,w,arc1,arc2
        V line,arc2,cos,archR,*,arc2,sin,archR,*
        V line,arc1,cos,archR,*,arc1,sin,archR,*
        V close
        E p,stone,0.5,*,frac,dub
        cond gt,Lcream,p,0
        P wash,0xa94731,1
        b Lgrout
Lcream:
        P wash,0xffe6b4,1
Lgrout:
        E x,arc1,cos
        E y,arc1,sin
        P ray,0x8c4826,x,archR,*,y,archR,*,x,w,*,y,w,*,1.9,0.73
        E a,arc1,arc2,+,0.5,*
        E x,a,cos,z,*
        E y,a,sin,z,*
        P disc,0xf3bd66,x,y,archW,0.049,*,archW,0.049,*,0.95
    next stone,23
    V arc,0,0,archR,pi,tau
    P ink,0x6f3d2a,archW,0.074,*,1
    V arc,0,0,w,pi,tau
    P ink,0xffefb4,archW,0.08,*,0.95
    V arc,0,0,z,pi,tau
    P ink,0x50232a,archW,0.98,*,0.095
    loop archSide
        V save
        E side,archSide,dub,1,-
        E x,archR,archW,0.37,*,+,side,*
        V translate,x,0
        E x,archW,0.53,*,neg
        G linear,0xffebb5,0x975a3c,x,0,x,neg,0,1,1
        V rect,x,0,archW,1.06,*,h
        P box,0xffe0a6,x,0,archW,0.15,*,h,0.93
        P box,0x63312a,archW,0.32,*,0,archW,0.05,*,h,0.58
        E y,h,archW,1.28,*,-
        E x,archW,0.65,*,neg
        P box,0x266766,x,y,colW,archW,1.28,*,1
        loop tile
            E a,tile,0.25,*,frac
            E b,tile,0.25,*,flr
            E rx,x,colW,a,0.125,+,*,+
            E ry,y,archW,b,0.31,*,0.147,+,*,+
            E d,archW,0.129,*
            V move,rx,d,-,ry
            V line,rx,ry,d,-
            V line,rx,d,+,ry
            V line,rx,ry,d,+
            V close
            P wash,0xf3c575,0.76
            P disc,0x273e4f,rx,ry,d,0.35,*,d,0.35,*,1
        next tile,16
        P box,0x743c30,x,y,colW,archW,0.1,*,1
        P box,0xedb547,x,y,colW,archW,0.054,*,1
        P box,0x76332a,x,h,archW,0.14,*,-,colW,archW,0.16,*,1
        P box,0xffda8c,x,h,archW,0.14,*,-,colW,archW,0.041,*,1
        P box,0x804132,x,0,colW,archW,0.34,*,1
        P box,0xffda84,x,0,colW,archW,0.1,*,1
        P box,0xeab462,x,archW,0.21,*,colW,archW,0.05,*,1
        V restore
    next archSide,2
    V restore
    endfun

Lbranches:
    beginfun
    loop pot
        V save
        E side,pot,dub,1,-
        E x,960,side,689,*,+
        V translate,x,713
        P glow,0x44272a,35,6,215,22,0.57
        V move,62,neg,121,neg
        V bez,67,neg,71,neg,38,neg,17,neg,37,neg,0
        V line,37,0
        V bez,43,29,neg,61,71,neg,62,121,neg
        G linear,0xf6a35d,0x76342c,51,neg,75,neg,56,75,neg,1,1
        V fill
        P box,0x763929,69,neg,128,neg,138,23,1
        P box,0xffc969,69,neg,128,neg,138,6,1
        P box,0x73372b,42,neg,15,neg,84,14,1
        P ray,0x49311e,0,128,neg,0,286,neg,16,1
        loop leaf
            E seed,pot,1512,*,leaf,+
            E a,seed,rnd,tau,*
            E d,seed,142,+,rnd,sqrt,138,*
            E x,d,a,cos,*
            E y,d,a,sin,*,1.28,*,356,-
            E t,seed,231,+,rnd
            V save
            V translate,x,y
            V rotate,a,t,0.83,*,+,time,2.27,*,a,+,sin,0.079,*,+
            V rgb,t,104,16,lin,t,86,61,lin,t,11,43,lin,1
            V oval,0,0,t,16,11,lin,t,5,9,lin
            V fill
            V restore
            cond lt,Lnofruit,t,0.934
            P disc,0xe47426,x,y,9,10,1
            P glow,0xffdf69,x,4,-,y,4,-,6,6,0.86
Lnofruit:
        next leaf,713
        V restore
    next pot,2
    endfun

.p2align 4
Ltiles:
    enter
    str d0,[x19,#var_px]
    str d1,[x19,#var_py]
    E dx,px,960,-
    E base,dx,abs,0.19,*,613,+,711,min
    E base,base,dx,abs,0.42,*,550,+,min,622,max
    E dy,py,base,-
    samplebuf 0,px,py,red,green,blue
    cond lt,Lfloor_end,dy,0
    E depth,509,py,521,-,/
    E noise1,px,0.016,*,py,0.24,*,time,1.76,*,+,noise,0.5,-
    E noise2,px,0.0056,*,py,0.063,*,time,1.33,*,-,noise,0.5,-
    E wet,noise1,11,*,noise2,23,*,+
    E srcx,px,noise1,14,*,+,noise2,17,*,+
    E srcy,base,dy,0.98,*, -,wet,+
    samplebuf 0,srcx,srcy,r2,g2,b2
    E u,dx,depth,*,0.0044,*,0.5,+
    E v,depth,4.14,*
    E x,u,frac,0.5,-,abs
    E y,v,frac,0.5,-,abs
    E z,u,flr,v,flr,+,0.5,*,frac,dub
    E shine,x,y,max,0.485,-,73,*,sat
    E heat,x,y,+,0.47,-,abs,36,*,sat,rev
    E light,z,0.12,*,rev,shine,0.43,*,rev,*,heat,0.14,*,rev,*
    E shadow,px,py,1.03,*,+,0.0047,*,sin,0.36,+,2.7,*,ease
    E shadow,shadow,px,820,-,abs,0.0037,*,sat,*
    E red,224,light,*,shadow,0.36,*,rev,*
    E green,187,light,*,shadow,0.26,*,rev,*
    E blue,132,light,*,shadow,0.09,*,rev,*
    E alpha,noise1,0.11,0.48,lin,noise2,0.15,*,+
    E red,red,r2,alpha,mix
    E green,green,g2,alpha,mix
    E blue,blue,b2,alpha,mix
    E shine,noise1,noise2,+,0.54,-,2.38,*,ease
    E red,red,shine,72,*,+
    E green,green,shine,81,*,+
    E blue,blue,shine,86,*,+
Lfloor_end:
    emit red,green,blue

Lrings5:
    beginfun
    P glow,0x532c2a,1065,882,408,47,0.67
    P glow,0x3d1621,963,878,159,23,0.63
    V save
    loop ring
        E age,time,ring,1.5,*, -
        cond lt,Lecho_skip,age,0
        E w,age,347,26,lin
        E h,w,0.216,*
        E alpha,age,2.9,/,sat,rev,sq
        P ring,0x7b493a,960,888,w,h,4,alpha,0.63,*
        P ring,0xfff5c6,960,886,w,h,3.7,alpha,0.95,*
        P ring,0x853334,960,884,w,21,+,h,4,+,2.3,alpha,0.48,*
        P ring,0xffefb6,960,886,w,27,+,h,6,+,1.9,alpha,0.77,*
        P ring,0x9f503e,960,887,w,53,+,h,11,+,2,alpha,0.44,*
Lecho_skip:
    next ring,5
    V restore
    endfun

.p2align 4
Lfinish5:
    enter
    str d0,[x19,#var_px]
    str d1,[x19,#var_py]
    samplebuf 2,px,py,red,green,blue
    cond lt,Linsun,py,886
    E dx,px,960,-
    E dy,py,886,-
    E d,dx,sq,dy,sq,21,*,+,sqrt
    E wet,d,time,347,*,-,26,-,520.5,/,frac
    E wet,wet,0.5,-,abs,0.5,-,abs,6.2,*,sat,rev
    E wake,d,time,347,*,-,0.146,*,sin,wet,*,19,*
    E noise1,px,0.02,*,py,0.21,*,time,2.44,*,+,noise,0.5,-
    E noise2,px,0.008,*,py,0.094,*,time,1.62,*,-,noise,0.5,-
    E srcx,px,noise1,16,*,+,wake,0.69,*,+
    E srcy,886,dy,1.77,*,-,noise2,41,*,+,noise1,26,*,+,wake,+
    samplebuf 1,srcx,srcy,r1,g1,b1
    samplebuf 2,srcx,srcy,r2,g2,b2
    E alpha,r1,r2,-,abs,g1,g2,-,abs,+,b1,b2,-,abs,+,0.016,*,sat
    E alpha,alpha,noise1,0.27,0.69,lin,*
    E red,red,r2,alpha,mix
    E green,green,g2,alpha,mix
    E blue,blue,b2,alpha,mix
Linsun:
    samplebuf 3,px,py,r2,g2,b2
    E shine,r2,184,-,0,max
    E light,px,955,-,0.001,*,sq,py,462,-,0.0018,*,sq,+
    E light,light,0.097,*,1.047,neg,+,neg
    // Foliage dapples the edges of the colonnade.
    E cast5,px,960,-,abs,355,-,461,/,ease
    cond lt,Llightnomore,cast5,0.001
    E heat,px,0.011,*,py,0.0052,*,+,time,2.3,*,cos,0.051,*,+
    E focus,heat,py,0.018,*,noise,heat,1.8,*,py,0.034,*,noise,0.31,*,+
    E focus,focus,0.54,-,2.86,*,ease,cast5,*
    E light,light,focus,0.159,*,rev,*
    E blue,blue,focus,6,*,+
Llightnomore:
    E z,px,flr,py,flr,2029,*,+,rnd,0.5,-,6,*
    E red,red,r2,0.089,mix,light,*,shine,0.3,*,+,z,+
    E green,green,g2,0.072,mix,light,*,shine,0.21,*,+,z,+
    E blue,blue,b2,0.093,mix,light,*,shine,0.13,*,+,z,+
    emit red,green,blue

// A swept underside behind the calves. The visible tiers are made of
// closely spaced radial strips with an independently lagging material phase.
Lunderskirt:
    beginfun
    E w,flare,132,184,lin
    E y,flare,216,*,neg,802,+,bodyY,+
    E h,flare,17,42,lin
    P disc,0x4c081d,bodyX,y,w,h,1
    endfun
Lfabric:
    beginfun
    V save
    V translate,bodyX,bodyY,439,+
    loop tier
        E F0,1,tier,0.177,*,-
        E F1,F0,sq
        E R0,F0,99,59,lin,F1,91,*,+,F0,pi,*,sin,35,*,+
        E R1,F0,434,61,lin,F0,pi,*,sin,34,*,+
        E outer,R0,R1,flare,mix
        E down,392,161,flare,mix,F0,*
        E frill,flare,8.8,11,lin,F0,0.68,0.32,lin,*
        E twist,carry,F0,spin,*,0.92,*,-,F0,0.29,*,+
        E mode,0
        bl Lsew
        E mode,0.44
        bl Lsew
        P ink,0x340618,12,0.56
        E mode,1
        bl Lsew
        P ink,0x490b19,9.8,1
        bl Lsew
        P ink,0xffc446,5,1
        bl Lsew
        P ink,0xffef97,1.65,1
        E mode,2
        bl Lsew
        P ink,0xffaf45,1.65,0.89
    next tier,5
    V restore
    endfun
Lsew:
    beginfun
    loop row
        E phi,row,188,/,0.5,-,pi,*
        E ca,phi,cos
        E sa,phi,sin
        E sweep,phi,twist,-
        E f0,sweep,9,*,sweep,3,*,sin,0.42,*,+
        E f1,sweep,15,*,F0,3.1,*,+
        E fold,f0,sin,f1,sin,0.52,*,+
        E swirl,sweep,4,*,time,2.57,*,+,cos,flare,*
        E ruffle,fold,frill,*,ca,0.61,0.39,lin,*,swirl,9,*,+
        E silk,outer,f0,cos,F0,*,8,*,ca,*,+,swirl,8,*,+
        E hx,sa,silk,*
        E hy,down,ca,flare,52,19,lin,*,F0,*,+,ruffle,+
        E ax,sa,55,*
        E ay,ca,6,*,5,-
        cond gt,Ledge5,mode,0
        cond lt,Lfirststrip,row,0.5
        E light,f0,sin,0.49,*,f1,cos,0.22,*,+,0.65,+,sa,0.173,*,-,f0,2.1,*,sin,0.081,*,+
        E light,light,0.95,*,ca,0.12,*,+,0.01,max,1.43,min
        E rr,light,124,65,lin
        E gg,light,sq,17,3,lin
        E bb,light,sq,15,24,lin
        V move,px0,py0
        V line,qx0,qy0
        V line,hx,hy
        V line,ax,ay
        V close
        V rgb,rr,gg,bb,1
        V keep
        V stroke,1.33
Lfirststrip:
        E px0,ax
        E py0,ay
        E qx0,hx
        E qy0,hy
        b Lnextstrip
Ledge5:
        E v,mode,1,-,9,*
        cond gt,Ljoinstrip,row,0
        V move,hx,hy,v,-
        b Lnextstrip
Ljoinstrip:
        V line,hx,hy,v,-
Lnextstrip:
    next row,189
    endfun

fields bend,heel,toeX,ankle,knee,footY,slope,var1,var2,var3,var4,var5
Lfeet:
    beginfun
    // The free leg circles the support. A single contour traces the
    // knee, calf and ankle, with the shoe continuing into that contour.
    E ankle,bodyX,front,59,*,+,lat,78,*,-
    E footY,841,flare,105,*,-,lat,8,*,+
    E knee,bodyX,front,49,*,+,lat,41,*,-
    E x,bodyX,front,28,*,+
    E y,662,flare,56,*,-
    E var1,ankle,12,-
    E var2,ankle,12,+
    E var3,footY,6,+
    E var4,knee,22,+
    E var5,knee,20,-
    V move,x,29,-,487
    V bez,x,42,-,560,var5,y,47,-,var5,y
    V bez,var5,y,43,+,var1,footY,21,-,var1,var3
    V line,var2,var3
    V bez,var2,footY,39,-,knee,35,+,y,61,+,var4,y
    V bez,var4,y,53,-,x,46,+,568,x,29,+,487
    G linear,0x87412b,0xb6714b,knee,537,ankle,footY,1,1
    V fill
    E dir,front,0.76,*,lat,0.37,*,+
    E toeX,dir,38,*
    E slope,1
    bl Lshoe
    // The ball of the supporting foot stays at (960,886) throughout.
    E dir,front,0.43,*,lat,0.76,*,+
    E toeX,dir,33,*
    E ankle,960,toeX,-
    E footY,849
    E knee,bodyX,lat,19,*,-
    E x,bodyX,front,16,*,-
    E var1,ankle,11,-
    E var2,ankle,11,+
    E var4,knee,23,+
    E var5,knee,21,-
    V move,x,33,-,498
    V bez,x,35,-,561,var5,615,var5,663
    V bez,knee,38,-,727,var1,799,var1,855
    V line,var2,855
    V bez,var2,802,knee,31,+,741,var4,669
    V bez,var4,628,x,28,+,560,x,32,+,498
    G linear,0xf8b982,0x94492f,knee,41,-,694,knee,27,+,696,1,1
    V fill
    E slope,flare
    bl Lshoe
    endfun

Lshoe:
    beginfun
    V save
    V translate,ankle,footY
    E a,toeX,12,-
    E b,toeX,12,+
    E c,dir,10,*,neg
    E d,dir,19,*
    E h,32,slope,18,*,-
    P ray,0x670c20,c,4,c,h,8,1
    V move,11,neg,9,neg
    V bez,11,neg,4,a,18,a,30
    V bez,a,38,b,38,b,31
    V bez,b,17,11,14,11,9,neg
    G linear,0xc8794e,0xea9966,8,neg,0,9,7,1,1
    V fill
    V move,12,neg,3,neg
    V bez,7,neg,17,toeX,21,b,24
    V bez,b,7,+,34,b,5,+,37,toeX,37
    V line,a,37
    V bez,a,17,11,neg,22,12,neg,3,neg
    P wash,0x921328,1
    P ray,0x62111e,10,neg,1,11,1,5.7,1
    P ray,0xffbe54,9,neg,1,11,1,1.72,1
    P ray,0x620c18,a,37,b,37,3.2,1
    P disc,0xf0b043,b,27,2.6,2.8,1
    V restore
    endfun

// Rotating shoulders and elbows. World-space depth chooses which arm
// passes behind the back. Each slows as the wrists turn and unfold.
Larms:
    beginfun
    loop arm
        E side,arm,dub,1,-
        E armz,lat,side,*,neg,front,0.22,*,+
        E p,armz,0.0001,+,0,max,0.0001,/,sat
        cond gt,Lskiparm,p,pass,-,abs,0.5
        E s,front,side,*
        E q,spin,sq
        E h,lift,settle,-
        E d,side,time,3.42,*,sin,*,0.12,*
        E upper,2.47,0.57,lift,mix,1.51,q,mix
        E upper,upper,1.91,settle,mix,d,+
        E lower,2.12,0.57,neg,lift,mix,1.24,q,mix
        E lower,lower,1.07,settle,mix,d,1.42,*,+
        E sx,bodyX,s,68,*,+
        E sy,bodyY,304,+,lat,side,*,4,*,+
        E ex,sx,upper,sin,117,*,s,*,+,lat,32,*,+
        E ey,sy,upper,cos,117,*,-,armz,6,*,+
        E wx,ex,lower,sin,111,*,s,*,+,lat,22,*,+
        E wy,ey,lower,cos,111,*,-,armz,8,*,+
        E x,sx
        E y,sy
        E dx,ex,sx,-
        E dy,ey,sy,-
        E wa,17.2
        E wb,12.6
        bl Lskin
        E x,ex
        E y,ey
        E dx,wx,ex,-
        E dy,wy,ey,-
        E wa,12.8
        E wb,7.8
        bl Lskin
        // A double cuff of hammered gold.
        V save
        V translate,wx,wy
        V rotate,ang
        P box,0x7d361d,10,neg,19,neg,20,12,1
        P box,0xffc753,10,neg,18,neg,20,7,1
        P box,0xffe796,10,neg,17,neg,20,2,1
        P box,0xffbb4b,10,neg,25,neg,20,3.5,1
        V restore
        bl Lpalm
        // Crimson gathered epaulette.
        V save
        V translate,sx,sy
        V rotate,ex,sx,-,neg,ey,sy,-,atan2
        G linear,0xf72232,0x64081e,20,neg,0,20,0,1,1
        V oval,0,8,21,23
        V fill
        V move,25,neg,8
        V bez,12,neg,35,18,35,26,5
        P ink,0xffc766,3.3,1
        V move,25,neg,8
        V bez,6,neg,23,21,21,22,5
        P ink,0xff7b49,2.2,1
        V restore
Lskiparm:
    next arm,2
    endfun

Lskin:
    beginfun
    V save
    E armlen,dx,sq,dy,sq,+,sqrt,1,max
    E ang,dx,neg,dy,atan2
    V translate,x,y
    V rotate,ang
    E a,wa,neg
    E b,wb,neg
    E h,armlen
    E t,h,0.43,*
    E w,h,0.73,*
    E p,wa,1.23,*
    E q,wb,0.84,*
    V move,a,0
    V bez,a,wa,1.28,*,neg,wa,wa,1.28,*,neg,wa,0
    V bez,p,t,q,w,wb,h
    E d,h,wb,1.24,*,+
    V bez,wb,d,b,d,b,h
    V bez,q,neg,w,p,neg,t,a,0
    G linear,0x8f442e,0xf6af79,a,0,wa,0,1,1
    V fill
    V move,wa,0.72,*,0
    V bez,wa,t,wb,0.7,*,w,wb,0.64,*,h
    P ink,0xffce9a,2.9,0.54
    V restore
    endfun
Lpalm:
    beginfun
    V save
    V translate,wx,wy
    E hand,ang,s,0.36,*,lift,settle,-,0.27,*,+,+
    E hand,hand,settle,side,*,0.63,*,-
    V rotate,hand
    V scale,s,abs,0.44,0.59,lin,1
    V move,7.8,neg,0
    V bez,8,neg,11,15,neg,13,9,neg,25
    V line,9,24
    V bez,13,13,6,7,7,0
    V close
    G linear,0xba6748,0xf5ac73,11,neg,11,9,12,1,1
    V fill
    E grip,open,1.19,0.16,lin,spin,0.27,*,+
    loop finger
        E fingerX,finger,5.3,*,8,-
        E fingerY,27,finger,1.3,-,sq,1.94,*,-,open,rev,4,*, -
        E angle,finger,1.5,-,0.235,*,grip,*,s,0.19,*,+
        E p,angle,sin,fingerY,*,fingerX,+
        E q,angle,cos,fingerY,*,21,+
        V move,fingerX,21
        V bez,fingerX,31,p,2,+,q,9,-,p,q
        P ink,0xda8c5f,4.5,1
        P disc,0xa6122c,p,q,1.78,2.6,0.92
    next finger,4
    V move,s,6,*,9
    V bez,s,14,*,10,s,16,*,24,s,20,*,25
    P ink,0xd58c68,6,1
    V restore
    endfun

Lbodice:
    beginfun
    V save
    V translate,bodyX,bodyY
    // Warm shoulders, high waist, draped neckline.
    E shape,front,sq,0.34,0.66,lin
    V scale,shape,1
    V move,19,neg,243
    V line,19,243
    V bez,16,294,45,282,66,293
    V bez,89,311,65,350,56,368
    V line,53,neg,368
    V bez,73,neg,337,86,neg,304,66,neg,293
    V bez,45,neg,282,16,neg,294,19,neg,243
    G linear,0xffbb84,0xad5d3b,56,neg,302,46,309,1,1
    V fill
    E d,lat,21,*
    E t,d,0.57,*
    V move,74,neg,295
    V bez,51,neg,303,17,neg,315,d,347
    V bez,24,316,45,303,73,295
    V bez,78,349,53,382,50,407
    V line,60,448
    V line,60,neg,448
    V line,51,neg,407
    V bez,53,neg,382,81,neg,351,74,neg,295
    G linear,0xd41a2e,0x560a23,62,neg,310,49,395,1,1
    V fill
    V move,74,neg,295
    V bez,51,neg,303,17,neg,315,d,347
    V bez,24,316,45,303,73,295
    P ink,0xf5a54b,3,1
    V move,62,neg,327
    V bez,18,neg,392,34,364,63,337
    P ink,0xe5373c,5,0.66
    V move,61,neg,338
    V bez,31,neg,390,4,379,59,345
    P ink,0xff9243,1.5,0.79
    E alpha,front,3,*,sat
    V move,26,neg,282
    V bez,22,neg,317,10,neg,310,d,323
    V bez,24,312,23,295,28,281
    P ink,0xffdb6b,2.4,alpha
    P disc,0xf8c95e,d,324,5,7,alpha
    P disc,0x008579,d,324,3,4,alpha
    // Cross-lacing on the back makes a full rotation legible.
    E alpha,front,neg,3,*,sat
    loop brace
        E y,brace,11,358,lin
        P ray,0xffba57,21,neg,y,19,y,11,+,1.9,alpha
        P ray,0xf59745,21,neg,y,11,+,19,y,1.9,alpha
    next brace,6
    P box,0x541026,54,neg,419,108,23,1
    P box,0xf8bf4d,54,neg,421,108,4,1
    P box,0xef9a46,54,neg,434,108,4,1
    P disc,0xf9c952,d,430,13,12,1
    P disc,0x0a6860,d,430,8,7,1
    V restore
    endfun

Lhead5:
    beginfun
    V save
    V translate,headX,headY
    E roll,time,2.43,*,sin,0.064,*,profile,0.071,*,+
    V rotate,roll
    E hair,profile,43,*,neg
    P disc,0x2a131e,hair,40,neg,30,29,1
    P ring,0x532931,hair,40,neg,25,24,4,1
    E x,profile,11,*,neg
    E h,face,neg,0,max,13,43,lin
    P disc,0x211624,x,10,neg,46,h,1
    G radial,0x714032,0x1c101e,13,neg,32,neg,64,1,1
    V oval,x,8,neg,45,h
    V fill
    // The projected front of the oval shrinks continuously to the
    // profile, carrying its brows and nose toward the near contour.
    E mask5,face,0.58,+,2.86,*,ease
    E shape,face,0.415,0.585,lin,mask5,*
    E x,profile,shape,rev,*,41,*
    E chin5,face,0.22,+,1.37,*,ease,18,35,lin
    E alpha,1
    cond lt,Lbackhead,shape,0.028
    E cheek5,profile,15,*
    P disc,0xaa593e,cheek5,15,20,24,mask5,0.76,*

    V save
    V translate,x,0
    V scale,shape,1
    V move,38,neg,4,neg
    V bez,34,neg,35,neg,22,neg,43,neg,7,neg,35,neg
    V bez,19,35,neg,35,24,neg,38,4,neg
    V bez,40,21,16,chin5,3,chin5
    V bez,16,neg,chin5,42,neg,21,38,neg,4,neg
    G radial,0xffcb93,0xb55e39,9,neg,1,neg,58,alpha,alpha
    V fill
    E nose,profile,21,*
    loop eye
        E side,eye,dub,1,-
        E q,profile,side,*,0.57,-,4,*,sat,rev,mask5,*
        E ex,side,15,*,nose,0.76,*,+
        V save
        V translate,ex,3
        V scale,side,1
        V move,10,neg,8,neg
        V bez,3,neg,13,neg,8,14,neg,13,10,neg
        P ink,0x452324,2.8,q
        V move,9,neg,1
        V bez,5,neg,5,neg,8,3,neg,10,0
        V bez,8,4,1,neg,5,9,neg,1
        P wash,0xffebc6,q
        P disc,0x4e251f,0,0,3.9,4.2,q
        P disc,0x25151f,0,0,2.6,3,q
        P disc,0xfff1b7,1,neg,1,neg,1.1,1.1,q
        V move,9,neg,1
        V bez,6,neg,4,neg,7,4,neg,14,2,neg
        P ink,0x36141b,2.5,q
        P glow,0xd7503f,6,13,16,10,q,0.37,*
        V restore
    next eye,2
    E alpha,mask5
    V move,nose,3
    V line,nose,profile,5,*,+,3,-,17
    V line,nose,2,+,17
    P ink,0x9c492f,1.8,alpha,0.69,*
    V move,nose,10,-,27
    V bez,nose,5,-,21,nose,24,nose,3,+,24
    V line,nose,12,+,25
    V bez,nose,7,+,34,nose,2,-,35,nose,10,-,27
    P wash,0xba1728,alpha
    P ray,0xff9e78,nose,4,-,29,nose,3,+,29,1.1,alpha
    V restore
Lbackhead:
    loop ear
        E side,ear,dub,1,-
        E alpha,side,profile,*,0.16,-,2.9,*,sat,rev
        E x,side,39,*,face,abs,*,profile,8,*,neg,+
        E y,time,7,*,side,+,sin,spin,*,3,*,24,+
        P disc,0xe6a16d,x,13,6,10,alpha
        P disc,0xffdb74,x,18,5,5,alpha
        P ring,0xeab041,x,y,10,+,7,12,2.7,alpha
        P disc,0xffdf6c,x,y,20,+,4,5,alpha
    next ear,2
    V save
    E x,face,34,*,profile,17,*,+,neg
    V translate,x,29,neg
    E alpha,profile,0.61,+,2.9,*,sat
    loop rose
        E a,rose,2.4,*
        E d,rose,14,/,sqrt,16,*
        E x,a,cos,d,*
        E y,a,sin,d,*
        E p,rose,0.5,*,frac,dub
        V rgb,p,91,153,lin,15,p,24,29,lin,alpha
        V oval,x,y,10,8
        V fill
    next rose,13
    P disc,0x7d0722,0,0,9,7,alpha
    P disc,0xff9e4c,1,1,4,3,alpha
    V restore
    V restore
    endfun

Lpetals:
    beginfun
    loop petal
        E seed,petal,312,+,rnd
        E t,petal,99,+,rnd
        E phase,petal,995,+,rnd,tau,*
        E age,time,1.35,-,seed,1.56,*,-,2.36,t,0.63,*,+,/,sat
        E rise,age,pi,*,sin
        E orbit,phase,age,ease,petal,401,+,rnd,3.1,6,lin,*,+
        E pz,orbit,sin
        E part,pz,0.0001,+,0,max,10000,*,sat
        cond gt,Lpetalskip,part,petalpass,-,abs,0.5
        E radius5,petal,691,+,rnd,402,147,lin,age,241,*,+
        E petalX,960,orbit,cos,radius5,*,+
        E petalY,886,pz,radius5,*,0.176,*,+,rise,t,584,242,lin,*,-
        E sz,petal,rnd,0.61,0.49,lin,pz,0.25,1,lin,*
        V save
        V translate,petalX,petalY
        V rotate,phase,age,14,*,+
        V scale,sz,sz,phase,age,22,*,+,sin,abs,0.71,0.29,lin,*
        V move,13,neg,1
        V bez,11,neg,11,neg,1,12,neg,12,2,neg
        V bez,11,6,1,10,13,neg,1
        G linear,0xfa3441,0x790621,6,neg,7,neg,5,6,1,1
        V fill
        V move,11,neg,0
        V bez,2,neg,3,8,3,8,2,neg
        P ink,0xff7863,1.17,0.79
        V restore
Lpetalskip:
    next petal,97
    endfun
