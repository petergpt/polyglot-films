// MONSOON MATINEE
// A Deco picture palace with a shell fan, brass tracery and running bulbs.
// The camera sits at hub height. Three separate image planes let the
// illuminated street and moving vehicle keep distinct lines of reflection.
.include "pen.inc"
fields i,j,k,n,p,q,u,v,w,z,x,y,a,b,d,h,m,s,alpha,glow,cx,cy,radius
fields building,floorN,win,storey,vendor,strut,fruit,crowd,palm,palmleaf,pylon,cable
fields side,door,fret,spoke,row,bulb,step,swell,lamp,louvre,canopy,fan
fields wx,wy,rx,ry,zx,zy,z0,seed,t,bias,wet,pendant,pulse,cap
fields hazeLamps,sprayDir,sprayN,speed2,vy,carX,carY,zoom,yaw,bank,roll,lampX,lampY,angle,shock,after
fields ty,tx,ry2,rim,axle,ax,ay,dust,mist,shard,jet,base,vi,drop,band,ripple
fields sx,sy,dx,dy,pool,shore,dist,sun,rough,bump,n0,n1,n2,n3,n4,halo,lux
fields r,g,blue,r1,g1,b1,r2,g2,b2,r3,g3,b3,c0,c1,c2,lum,pos,wetX,wetY
fields louver2,chime,cable2,flags,corner,stud,stripe,mirror,drip,trace,blade
.globl _film2
_film2:
    enter
    E after,time,4,-,0,max
    E zoom,1.15,4.9,time,-,0,max,sq,0.04,+,sqrt,0.34,+,/
    E carX,time,0.4,-,0.92,*,sin,135,675,lin
    E carX,carX,time,3.57,-,0,max,sq,365,*,-,after,sq,after,*,346,*,-
    E carY,zoom,228,557,lin
    E yaw,time,3.3,-,1.44,/,ease
    E bank,after,2.2,*,sin,yaw,*,0.034,*,neg
    E shock,after,22,*,sin,after,4,*,neg,exp,*,14,*
    E roll,time,14,*,sin,2.1,*,shock,+
    E lampX,carX,zoom,43,*,-
    E lampY,carY,zoom,195,*,-
    E wetX,586
    E wetY,764
    bl Lcity
    bl Lmarket
    bl Lpalace
    bl Lpeople
    bl Lcables
    V snapshot,0
    V snapshot,1
    V blur,1,2.6
    shader raster,Lroad,0,553,1920,1080
    bl Lraindimples
    bl Lrings2
    V snapshot,2
    bl Lauto
    V snapshot,3
    shader raster,Lbelow,0,carY,1920,1080
    bl Lsplash
    bl Ldownpour
    V snapshot,2
    V snapshot,3
    V blur,3,14
    shader raster,Lgrade,0,0,1920,1080
    leave

Lcity:
    beginfun
    G linear,0x092741,0x598ea1,0,0,0,571,1,1
    V paint
    P glow,0x76b5c1,693,397,612,476,0.53
    // Rain veils and towers stepped back into the blue hour.
    loop building
        E x,building,75,*,17,-
        E y,building,rnd,221,159,lin
        E w,building,19,+,rnd,78,47,lin
        P box,0x264e61,x,y,w,475,0.72
        P box,0x294e5f,x,8,+,y,18,-,w,0.72,*,24,0.77
        P ray,0x385970,x,18,+,y,x,18,+,y,61,-,1.8,0.87
        loop floorN
            E seed,building,457,*,floorN,+
            E wx,x,floorN,0.3333333,*,0.0001,+,frac,w,0.83,*,*,+,6,+
            E wy,y,floorN,3,/,flr,21,*,+,12,+
            P box,0x14374d,wx,wy,8,11,0.49
            E glow,seed,rnd,0.76,-,4,*,sat
            P box,0xffce8d,wx,wy,8,11,glow,0.75,*
        next floorN,48
    next building,16
    P glow,0x6097aa,727,462,592,415,0.72
    // Deep verandas of the old tenements on both sides of the lane.
    loop storey
        V save
        E p,storey,6,/,flr
        E q,storey,6,/,frac
        E s,1,q,0.81,*,-
        E x,717,s,708,*,-
        E y,580,s,616,*,-
        cond lt,Lleftfacade,p,0.5
        V translate,1502,0
        V scale,1,neg,1
Lleftfacade:
        V translate,x,y
        V scale,s,s
        G linear,0x18344b,0x092334,0,0,275,0,1,1
        V rect,0,0,255,688
        P box,0x153044,0,0,223,18,1
        P box,0x71a9b2,0,0,228,4,0.24
        P box,0x062136,37,27,19,534,1
        loop win
            E wx,win,0.5,*,frac,205,65,lin
            E wy,win,0.5,*,flr,116,47,lin
            E seed,storey,371,*,win,+
            E glow,seed,rnd,0.31,-,2.2,*,sat
            P box,0x0a1928,wx,wy,55,83,1
            P box,0xf6ba70,wx,3,+,wy,4,+,46,68,glow,0.6,*
            P box,0x0a2232,wx,22,+,wy,4,76,1
            P box,0x0a2232,wx,wy,24,+,51,5,1
            P glow,0xff9b51,wx,27,+,wy,35,+,61,78,glow,0.21,*
        next win,8
        loop strut
            E y,strut,116,110,lin
            P box,0x091c30,0,y,239,15,1
            P box,0x597687,0,y,239,2,0.52
            P ray,0x071d2f,0,y,32,-,229,y,32,-,3,1
            loop k
                E x,k,16,*
                P ray,0x061b2c,x,y,31,-,x,y,2,1
            next k,15
        next strut,4
        V restore
    next storey,12
    P glow,0x699bb0,730,475,478,455,0.39
    P glow,0xffb270,680,565,149,98,0.46
    loop hazeLamps
        E x,hazeLamps,783,+,rnd,283,564,lin
        E y,hazeLamps,176,+,rnd,34,537,lin
        E z,hazeLamps,rnd
        P disc,0xffc482,x,y,z,3,1,lin,z,3,1,lin,0.83
        P glow,0xffcd8b,x,y,32,29,z,0.48,*
    next hazeLamps,22
    P box,0x294751,566,583,397,16,0.47
    // Two wind-bent palms outlined against the drifting mist.
    loop palm
        E cx,palm,341,434,lin
        E cy,palm,94,108,lin
        E x,cx,79,+
        V move,x,664
        V bez,x,381,cx,48,+,cy,69,+,cx,cy
        P ink,0x0e2635,14,0.94
        loop palmleaf
            E q,palmleaf,0.67,*,palm,1.9,*,+
            E dx,q,cos,palmleaf,rnd,113,87,lin,*
            E dy,q,sin,97,*,24,+
            E dy,dy,time,2.21,*,q,+,sin,5,*,+
            V move,cx,cy
            V bez,cx,dx,0.34,*,+,cy,94,-,cx,dx,+,cy,39,-,cx,dx,+,cy,dy,+
            P ink,0x112e3d,4,0.89
            loop canopy
                E a,canopy,23,/,0.04,+
                E b,a,rev
                            E x,cx,dx,a,*,a,rev,0.35,1,lin,*,+
                E y,cy,a,dy,*,+,a,pi,*,sin,91,*,-
                E d,a,pi,*,sin,49,*,canopy,27,+,rnd,13,*,+
                V move,x,y
                V line,x,dx,0.094,*,+,y,d,+
                V line,x,10,+,y,4,+
                P wash,0x132f3e,0.78
            next canopy,21
        next palmleaf,10
    next palm,2
    endfun

Lmarket:
    beginfun
    // A scalloped cloth roof, brass tins, citrus, night lamps.
    loop vendor
        V save
            E s,1,vendor,0.181,*,-
        E x,647,s,776,*,-
        E y,582,s,295,*,-
        V translate,x,y
        V scale,s,s
        P box,0x071b24,0,0,341,383,1
        P box,0x382120,13,76,310,225,1
        P box,0x81462b,24,127,257,112,0.88
        P glow,0xf8a641,164,182,231,178,0.92
        P box,0x201920,0,211,315,12,1
        P box,0x112431,7,267,291,89,1
        P box,0x37404a,10,264,287,9,1
        loop flags
            E x,flags,27,22,lin
            E h,flags,412,+,rnd,39,9,lin
            P box,0x36231a,x,201,h,-,16,h,0.96
            P box,0xe6a143,x,3,+,206,h,-,11,4,0.79
        next flags,10
        loop fruit
            E x,fruit,473,+,rnd,246,27,lin
            E y,fruit,81,+,rnd,19,237,lin
            E radius,fruit,rnd,5,4,lin
            E glow,fruit,123,+,rnd
            V rgb,glow,161,72,lin,glow,42,94,lin,26,1
            V oval,x,y,radius,radius
            V fill
            P disc,0xffca6e,x,2,-,y,3,-,3,2,0.74
        next fruit,94
        P box,0x07151f,9,81,9,297,1
        P box,0x07151f,298,81,9,297,1
        P ray,0x281b1a,133,37,133,128,3,1
        P disc,0xffec98,133,128,12,9,1
        P glow,0xffb950,133,128,89,79,0.84
        V move,0,0
        V line,297,21
        V line,363,102
        V line,0,88
        V close
        E z,vendor,0.5,*,frac,dub
        V rgb,z,114,42,lin,z,42,neg,57,lin,z,47,neg,67,lin,1
        V fill
        loop stripe
            E x,stripe,30,*
            E y,stripe,1.17,87,lin
            V move,x,y
            V bez,x,y,32,+,x,29,+,y,33,+,x,31,+,y
            V line,x,25,+,y,9,-
            V close
            V rgb,z,133,20,lin,35,z,47,neg,59,lin,1
            V fill
            P ray,0xffb990,x,y,x,52,-,x,0.058,*,3,0.29
            P ray,0xe7a468,x,y,x,30,+,y,1,+,2.3,0.67
        next stripe,12
        V restore
    next vendor,5
    endfun

Lpalace:
    beginfun
    // Blue stone pilasters rising into a stepped tower.
    P box,0x0b2532,943,163,1095,491,1
    P box,0x173c4a,1009,88,1067,341,1
    P box,0x10313f,1084,17,1001,375,1
    P box,0x244654,1123,0,814,341,1
    loop louvre
        E x,louvre,53,1027,lin
        E y,166,louvre,26,*, -,0,max
        P box,0x102632,x,y,29,304,1
        P box,0x0a1923,x,4,+,y,8,290,1
        P box,0x7293a0,x,30,+,y,4,303,0.78
        P ray,0xc59e65,x,26,+,y,x,26,+,334,2,0.75
    next louvre,18
    P box,0x1b3038,1321,0,356,283,1
    P box,0x143240,1345,0,310,283,1
    loop pylon
        E x,pylon,49,1357,lin
        P box,0x66402c,x,0,31,278,1
        P box,0xb07049,x,8,+,0,17,269,1
        P ray,0xff9e52,x,3,+,0,x,3,+,264,7,1
        P ray,0xffefaa,x,3,+,0,x,3,+,264,2.4,1
        P glow,0xff653c,x,130,47,314,0.47
    next pylon,7
    // Warm glazed doors and their scroll grilles.
    G linear,0x341624,0x1c0d19,975,451,1819,657,1,1
    V rect,967,412,1005,351
    loop door
        E x,door,111,990,lin
        E y,x,916,-,0.103,598,lin
        E h,y,445,-
        G linear,0xac4821,0xffb967,x,447,x,y,1,1
        V rect,x,444,101,h
        P box,0x351923,x,440,8,h,12,+,1
        P box,0x371821,x,95,+,440,6,h,12,+,1
        P box,0x401922,x,49,+,444,5,h,1
        P box,0x622227,x,591,93,16,1
        V move,x,7,+,511
        V bez,x,11,+,436,x,91,+,439,x,96,+,511
        V line,x,7,+,511
        P ink,0x55221e,5,1
        loop fret
            E a,fret,0.46,*,0.17,+
            E wx,x,51,+,a,cos,41,*,+
            E wy,510,a,sin,51,*,-
            P ray,0x5c281f,x,51,+,506,wx,wy,3.4,1
        next fret,7
        P glow,0xffac56,x,51,+,498,88,122,0.56
        P ray,0xffce78,x,43,+,556,x,43,+,581,4,1
        P ray,0xffce78,x,61,+,556,x,61,+,581,4,1
    next door,9
    loop corner
        E x,corner,338,933,lin
        E y,x,916,-,0.103,598,lin
        E h,y,405,-
        P box,0x542324,x,405,43,h,1
        P box,0xeba048,x,7,+,405,6,h,1
        P box,0x672626,x,22,+,405,9,h,1
        P box,0x1f151d,x,15,-,y,31,-,72,27,1
        P ray,0xff7061,x,32,+,419,x,32,+,y,33,-,5,1
    next corner,4
    // The underside of the canopy.
    V move,907,382
    V line,1936,350
    V line,1936,508
    V line,1047,472
    V bez,949,462,897,439,907,382
    G linear,0x421822,0xc66431,1069,395,1069,486,1,1
    V fill
    loop pendant
        E x,pendant,81,986,lin
        E y,pendant,2.9,449,lin
        P disc,0xffdf8a,x,y,19,6,1
        P glow,0xff8841,x,y,72,37,0.91
        P disc,0xfffee5,x,y,10,3,1
    next pendant,12
    // The facade wraps around the corner at the vanishing side.
    V move,895,326
    V bez,900,294,980,273,1098,261
    V line,1940,121
    V line,1940,444
    V line,1102,441
    V bez,971,441,895,418,895,378
    V close
    G linear,0x17333d,0x390d20,1000,276,1040,453,1,1
    V keep
    P ink,0x1b080f,17,1
    V move,895,326
    V bez,900,294,980,273,1098,261
    V line,1940,121
    P ink,0xd98848,9,1
    V move,907,337
    V bez,932,299,1010,292,1099,282
    V line,1944,158
    P ink,0xef5253,8,1
    V move,909,338
    V bez,941,308,1010,300,1101,289
    V line,1945,169
    P ink,0xffc183,3,1
    V move,901,377
    V bez,913,409,1005,426,1102,426
    V line,1940,424
    P ink,0xfc4550,9,1
    V move,905,371
    V bez,930,398,1005,415,1102,415
    V line,1940,409
    P ink,0xffb767,4,1
    // Brass crown with a stepped Art Deco fan and two wing motifs.
    loop side
        V save
        V translate,1499,321
        E s,side,2,*,1,-
        V scale,s,1
        loop blade
            E y,blade,18,*,51,-
            E x,blade,3,-,abs,15,*,103,+
            E h,382,blade,3,-,abs,35,*,-
            V move,x,y
            V line,h,y,side,0.5,-,28,*,-
            V line,h,12,+,y,11,+
            P ink,0xb5803d,5.7,1
            P ray,0xffce64,x,y,h,y,side,0.5,-,28,*,-,1.7,0.87
        next blade,7
        V restore
    next side,2
    V save
    V translate,1499,338
    P disc,0x5f271d,0,0,97,69,1
    loop fan
        E a,fan,0.123,*,0.11,+
        E w,fan,0.5,*,frac,62,105,lin
        E x,a,cos,w,*
        E y,a,sin,w,*,neg
        V move,0,35
        V line,x,y
        V line,x,0.77,*,y,0.64,*
        V line,0,35
        P wash,0xdc8540,0.81
        P ray,0xffdb76,0,35,x,y,3,1
        P disc,0xffeeae,x,y,3,3,1
    next fan,25
    P disc,0x491625,0,29,48,47,1
    P ring,0xffad42,0,29,47,45,5,1
    P glow,0xffac46,0,29,86,87,0.45
    loop spoke
        E a,spoke,5,/,tau,*
        E x,a,sin,25,*
        E y,a,cos,25,*,29,+
        P disc,0xffda72,x,y,9,9,1
    next spoke,5
    V restore
    // Chased lamps move around the rolled end, along the eaves and back.
    V save
    V add
    loop row
        loop bulb
            E x,bulb,23,1091,lin
            E y,bulb,3.79,*,neg,272,+
            E y,y,433,row,mix
            E step,bulb,row,dub,1,-,* 
            E pulse,step,time,26,*,-,0.091,*,frac
            E glow,pulse,0.5,-,abs,3.87,*,sat,rev
            E w,bulb,0.072,4.3,lin
            bl Lbulb
        next bulb,39
        loop stud
            E a,stud,15,/,1.52,*
            E x,1091,a,sin,187,*,-
            E y,327,a,cos,55,*,-
            E y,y,378,a,cos,55,*,+,row,mix
            E step,stud,row,dub,1,-,*,neg
            E pulse,step,time,26,*,-,0.091,*,frac
            E glow,pulse,0.5,-,abs,3.87,*,sat,rev
            E w,4.2
            bl Lbulb
        next stud,16
    next row,2
    V restore
    P glow,0xff8733,1528,377,761,314,0.18
    endfun
Lbulb:
    beginfun
    E alpha,glow,0.64,0.31,lin
    P disc,0xff9b4f,x,y,w,w,alpha
    P glow,0xff9a4c,x,y,w,7,*,w,6,*,glow,0.46,0.12,lin
    E w,w,0.59,*
    P disc,0xffead2,x,y,w,w,alpha
    endfun

// Waiting in the doorway and beneath the market canopies.
Lpeople:
    beginfun
    loop crowd
        E seed,crowd,901,+,rnd
        E x,crowd,123,115,lin,seed,114,*,+
        E y,x,916,-,0.103,598,lin
        E s,seed,0.19,0.81,lin
        cond gt,Lpersonset,crowd,6
        E x,crowd,83,21,lin,seed,39,*,+
        E y,670,x,0.14,*,-
        E s,1.17,crowd,0.078,*,-
Lpersonset:
        V save
        V translate,x,y
        E p,crowd,0.5,*,frac,4,*,1,-
        V scale,s,p,*,s
        E q,crowd,59,+,rnd
        E glow,crowd,160,+,rnd
        E a,crowd,time,1.29,*,+,sin,3,*
        P ray,0x0c1521,9,neg,64,neg,8,neg,3,neg,12,1
        P ray,0x131321,5,68,neg,12,3,neg,11,1
        P ray,0x0e101c,7,neg,4,neg,17,neg,3,neg,7,1
        P ray,0x0b0e17,10,3,neg,19,3,neg,7,1
        V translate,a,0
        P ray,0x3b2626,2,112,neg,3,130,neg,14,1
        P disc,0x2d1f22,2,133,neg,11,15,1
        P disc,0x11131b,0,140,neg,12,11,1
        P disc,0x11131a,5,neg,132,neg,8,13,1
        P ray,0xa27955,11,137,neg,14,131,neg,2,0.73
        V move,5,neg,119,neg
        V bez,20,neg,116,neg,23,neg,105,neg,17,neg,86,neg
        V line,20,neg,61,neg
        V line,18,62,neg
        V bez,16,89,neg,25,111,neg,9,116,neg
        V close
        G linear,0x332733,0x071625,17,neg,91,neg,19,88,neg,1,1
        V keep
        P ink,0x130f1e,1.8,1
        cond lt,Ltunic,q,0.41
        P disc,0x0b1521,13,neg,132,neg,7,9,1
        V move,14,neg,93,neg
        V line,26,neg,9,neg
        V line,18,9,neg
        V line,13,97,neg
        V close
        G linear,0x253343,0x601a33,23,neg,18,neg,17,40,neg,1,1
        V fill
        V move,11,115,neg
        V bez,27,85,neg,23,neg,78,neg,14,neg,29,neg
        P ink,0x7f3136,14,1
        V move,14,114,neg
        V bez,28,85,neg,21,neg,78,neg,11,neg,29,neg
        P ink,0xd38b54,1.7,1
        P ray,0xf6aa5d,24,neg,12,neg,18,12,neg,2.5,0.87
Ltunic:
        P ray,0x1a1b2a,13,neg,108,neg,18,neg,86,neg,11,1
        P ray,0x101728,18,neg,86,neg,14,neg,62,neg,8,1
        P ray,0xea9e60,17,neg,107,neg,22,neg,88,neg,1.3,0.79
        P ray,0x0e1424,14,108,neg,23,89,neg,10,1
        P ray,0x0e1424,23,89,neg,14,98,neg,9,1
        P disc,0x9d5842,14,96,neg,4,5,0.91
        cond lt,Lnoumbrella,glow,0.285
        P ray,0x0d1921,15,86,neg,15,197,neg,2.8,1
        V translate,15,157,neg
        V rotate,crowd,1.13,*,time,1.7,*,+,cos,0.081,*
        V move,66,neg,6
        V bez,45,neg,45,neg,48,43,neg,67,6
        V bez,42,0,18,0,0,5
        V bez,23,neg,0,40,neg,1,65,neg,6
        V rgb,q,143,12,lin,q,17,19,lin,40,1
        V keep
        P ink,0xeda570,1.4,0.87
        V move,0,29,neg
        V bez,15,neg,18,neg,21,neg,15,neg,22,neg,3
        P ink,0xcfa17a,1.4,0.56
Lnoumbrella:
        V restore
    next crowd,15
    endfun

Lcables:
    beginfun
    loop cable
        E y,cable,18,23,lin
        E z,cable,rnd,141,65,lin
        V move,0,y
        V bez,261,y,135,+,693,y,z,+,1423,z
        P ink,0x091624,2.25,0.92
    next cable,4
    P ray,0x14202a,358,34,386,621,11,1
    P ray,0x111c27,269,87,465,87,9,1
    P ray,0x101d2a,1423,51,1423,203,3.5,1
    P ray,0x132137,1413,58,1427,58,3.1,1
    V move,394,610
    V line,394,299
    V bez,395,261,418,244,472,248
    P ink,0x081a26,9,1
    P disc,0x38291c,475,244,35,12,1
    P disc,0xffde89,475,251,27,6,1
    V save
    V add
    P glow,0xff9934,474,251,151,147,0.68
    P glow,0xffb454,474,261,42,61,0.67
    V restore
    V move,450,257
    V line,362,556
    V line,613,550
    V line,500,253
    G linear,0xfda94a,0xf6bc98,400,255,449,540,0.23,0
    V fill
    endfun

Lauto:
    beginfun
    cond gt,Lgone,time,5.5
    V save
    V translate,carX,carY
    V scale,zoom,zoom
    P glow,0x010710,106,27,neg,432,78,0.89
    V rotate,bank
    P glow,0x020919,155,28,neg,332,78,0.74
    // Rear axle and the spinning wire wheels. The broad side is revealed
    // as the driver leans into the left turn.
    E ax,yaw,155,202,lin
    E ay,96,neg
    V save
    V translate,ax,ay
    V scale,yaw,0.47,0.34,lin,1
    bl Lwheel
    V restore
    P disc,0x070a0f,111,neg,86,neg,31,49,1
    V save
    V translate,0,roll
    V save
    V scale,yaw,0.51,0.62,lin,1
    // Black vinyl top and open passenger bay.
    V move,70,375,neg
    V line,103,494,neg
    V bez,223,506,neg,376,472,neg,402,434,neg
    V line,455,124,neg
    V line,367,77,neg
    V line,125,84,neg
    V close
    G linear,0x251923,0x07131e,75,405,neg,371,181,neg,1,1
    V fill
    V move,147,neg,491,neg
    V bez,24,508,neg,286,495,neg,369,464,neg
    V bez,434,435,neg,422,249,neg,431,196,neg
    V line,361,221,neg
    V line,342,378,neg
    V line,94,417,neg
    V close
    G linear,0x422819,0x111722,321,458,neg,386,298,neg,1,1
    V keep
    P ink,0xffba4e,5,0.84
    P ray,0xffcb76,348,413,neg,406,202,neg,4,0.78
    P ray,0x657d84,228,405,neg,248,143,neg,8,0.62
    P ray,0x2b170d,228,405,neg,248,143,neg,3,0.93
    P box,0x763023,277,264,neg,69,86,0.98
    P box,0xc87136,206,202,neg,125,16,0.59
    P box,0x381926,218,181,neg,132,26,1
    P glow,0xff9f62,327,318,neg,132,176,0.29
    P ray,0x07101a,298,375,neg,325,228,neg,13,1
    V move,56,227,neg
    V line,443,229,neg
    V line,458,137,neg
    V line,439,91,neg
    V line,387,87,neg
    V bez,367,168,neg,283,166,neg,267,79,neg
    V line,84,72,neg
    V close
    G linear,0x35434a,0x020c12,68,215,neg,367,87,neg,1,1
    V fill
    P ray,0xe9aa33,93,223,neg,444,229,neg,16,1
    P ray,0xffeb87,88,230,neg,444,235,neg,2,1
    P ray,0x853623,161,209,neg,421,214,neg,4,1
    P ray,0x8095a2,86,84,neg,270,87,neg,6,1
    P ray,0xffdd7b,125,103,neg,246,104,neg,2,1
    V move,254,92,neg
    V bez,269,179,neg,362,193,neg,388,98,neg
    P ink,0x394049,14,1
    V move,254,92,neg
    V bez,269,179,neg,362,193,neg,388,98,neg
    P ink,0xb1a298,2.3,1
    P disc,0xff4931,437,184,neg,11,25,1
    P glow,0xff4f23,432,186,neg,64,75,0.83
    V restore
    // Engine cowl and front steel shell.
    V move,153,neg,270,neg
    V bez,147,neg,348,neg,130,neg,441,neg,104,neg,474,neg
    V line,123,451,neg
    V bez,147,352,neg,193,187,neg,165,119,neg
    V bez,143,78,neg,106,71,neg,76,72,neg
    V line,109,neg,86,neg
    V bez,153,neg,104,neg,168,neg,174,neg,153,neg,270,neg
    G linear,0x2e4651,0x050b12,158,neg,258,neg,137,98,neg,1,1
    V keep
    P ink,0x1c2732,5,1
    // Driver, brass steering column and hands below the leaning glass.
    V move,132,neg,266,neg
    V line,98,neg,434,neg
    V line,105,443,neg
    V line,148,274,neg
    V close
    G linear,0x2b4250,0x624337,22,434,neg,15,273,neg,1,1
    V fill
    P disc,0x19181c,4,364,neg,31,41,1
    P disc,0x14141b,8,384,neg,34,28,1
    P ray,0x18171a,8,344,neg,54,326,neg,24,1
    P ray,0x100f18,13,neg,337,neg,41,neg,296,neg,23,1
    P ray,0x13161d,8,332,neg,26,274,neg,79,1
    P ray,0x18151b,48,327,neg,84,284,neg,17,1
    P ray,0x0a1821,85,neg,291,neg,95,290,neg,8,1
    P disc,0x4b3025,6,neg,364,neg,26,29,1
    P disc,0x1f1419,0,381,neg,30,19,1
    P ray,0x19151c,15,neg,364,neg,6,neg,366,neg,3,1
    P ray,0x271818,9,363,neg,19,362,neg,3,1
    P ray,0xb7744e,6,neg,361,neg,10,neg,353,neg,3,0.71
    P ray,0x201416,17,neg,345,neg,4,344,neg,6,0.9
    P ray,0x7d513b,59,neg,292,neg,42,neg,288,neg,12,1
    P ray,0x98583b,73,288,neg,89,284,neg,13,1
    V move,134,neg,262,neg
    V line,99,neg,443,neg
    V line,115,447,neg
    V line,150,271,neg
    V close
    G linear,0x8ec6d4,0x102b34,50,neg,447,neg,50,309,neg,0.48,0.24
    V keep
    P ink,0x0d1822,14,1
    P ray,0x89b1c3,132,neg,265,neg,98,neg,444,neg,2.8,0.83
    P ray,0xe5a050,113,445,neg,150,271,neg,3.6,0.71
    P ray,0x398091,61,neg,427,neg,101,neg,271,neg,15,0.28
    P ray,0x92b9cb,72,neg,424,neg,111,neg,284,neg,6,0.43
    P ray,0xf7be60,85,428,neg,119,305,neg,9,0.23
    E a,time,6.7,*,sin,1.06,*
    E x,a,sin,113,*
    E y,a,cos,100,*,260,+,neg
    P ray,0x06111e,0,262,neg,x,y,5,1
    P ray,0x10212a,x,0.58,*,y,36,+,x,1.17,*,y,30,-,8,1
    // Lacquered yellow hood with black vinyl roof above.
    V move,126,neg,457,neg
    V bez,121,neg,532,neg,67,neg,550,neg,19,548,neg
    V bez,100,547,neg,155,516,neg,165,457,neg
    V close
    G linear,0x2a3f48,0x080f18,9,548,neg,8,459,neg,1,1
    V keep
    P ink,0x7395a5,4,0.78
    V move,141,neg,439,neg
    V line,136,neg,495,neg
    V bez,60,neg,517,neg,88,517,neg,156,490,neg
    V line,176,439,neg
    V bez,91,454,neg,24,neg,444,neg,141,neg,439,neg
    G linear,0xe08411,0xffcf27,123,neg,499,neg,87,433,neg,1,1
    V keep
    P ink,0x372012,5,1
    V move,124,neg,486,neg
    V bez,48,neg,504,neg,64,497,neg,151,481,neg
    P ink,0xffec8b,4.7,1
    P box,0x3b2720,19,neg,536,neg,66,31,1
    P box,0xffca32,14,neg,531,neg,56,22,1
    P ray,0x0c1924,137,neg,272,neg,187,neg,345,neg,5,1
    P ray,0x0c1924,131,267,neg,188,348,neg,5,1
    P disc,0x15202e,188,neg,343,neg,16,22,1
    P disc,0x15202e,190,341,neg,16,23,1
    P ring,0xb2c7cc,188,neg,343,neg,16,22,2,0.78
    P ring,0xffb55e,190,341,neg,16,23,2,0.78
    V move,157,neg,267,neg
    V bez,81,neg,254,neg,71,254,neg,159,266,neg
    V line,161,220,neg
    V bez,31,187,neg,80,neg,210,neg,158,neg,222,neg
    V close
    G linear,0xffb115,0xd37a0b,136,neg,240,neg,113,227,neg,1,1
    V keep
    P ink,0x6d391e,3,1
    P ray,0x8f3822,151,neg,234,neg,109,234,neg,3,1
    P ray,0x6a777e,121,neg,111,neg,112,105,neg,9,0.81
    P ray,0x9b6441,142,211,neg,147,123,neg,3.1,0.72
    P ray,0x5c7e87,108,neg,151,neg,93,neg,131,neg,4.9,0.69
    P ray,0xefc284,115,neg,108,neg,103,104,neg,1.8,1
    loop louver2
        E y,louver2,7,*,191,- 
        P ray,0x060d16,88,y,135,y,4,-,3.5,1
    next louver2,6
    P disc,0xff6821,133,neg,205,neg,15,11,1
    P glow,0xff8726,133,neg,205,neg,49,44,0.8
    P disc,0xff8e1b,134,213,neg,15,11,1
    P glow,0xff8726,134,213,neg,53,49,0.8
    P disc,0x0c121d,44,neg,195,neg,53,46,1
    P ring,0xccccba,44,neg,195,neg,44,38,5,1
    P disc,0xffdc79,44,neg,195,neg,38,32,1
    P disc,0xffffdc,44,neg,195,neg,31,26,1
    V restore
    V save
    V translate,0,59,neg
    V scale,yaw,0.60,0.42,lin,1
    bl Lwheel
    V restore
    V move,48,neg,83,neg
    V bez,34,neg,142,neg,47,132,neg,63,89,neg
    V line,43,83,neg
    V bez,13,101,neg,3,neg,95,neg,48,neg,83,neg
    G linear,0x5d757b,0x0c141b,0,134,neg,0,85,neg,1,1
    V keep
    P ink,0xb4aca1,3,0.82
    V save
    V add
    P glow,0xffa542,44,neg,195,neg,296,255,0.48
    P glow,0xffc156,44,neg,195,neg,116,91,0.83
    P glow,0xffc97c,44,neg,195,neg,334,16,0.41
    P glow,0xfbc765,44,neg,195,neg,14,167,0.28
    V restore
    V restore
Lgone:
    endfun
Lwheel:
    beginfun
    P disc,0x020712,0,0,62,60,1
    P ring,0x25313e,0,0,52,51,5,0.87
    P disc,0x333338,0,0,36,35,1
    P ring,0x736965,0,0,31,31,3,1
    P ring,0x0b111b,0,0,23,23,10,1
    P disc,0x556467,0,0,13,13,1
    loop rim
        E angle,rim,0.7854,*,time,9.99,*,-
        E x,angle,cos,25,*
        E y,angle,sin,25,*
        P disc,0xaba999,x,y,4,4,0.8
    next rim,8
    endfun

// Road sampler. Inverse depth shortens the reflected signs at distance.
// Two frequencies of capillary waves modulate the virtual source position.
.p2align 4
Lroad:
    enter
    str d0,[x19,#var_px]
    str d1,[x19,#var_py]
    E shore,598,px,916,-,0,max,0.103,*,+,524,px,-,0,max,0.142,*,+
    E dy,py,shore,-
    cond lt,Ldry2,dy,0
    E pool,dy,451,/,sat
    E n0,px,0.015,*,py,0.26,*,time,3.6,*,+,noise,0.5,-
    E n1,px,0.0087,*,time,0.7,*,+,py,0.086,*,time,2.7,*,-,noise,0.5,-
    E n2,px,0.046,*,py,0.55,*,time,4.4,*,+,noise,0.5,-
    E n3,px,0.003,*,py,0.021,*,time,0.8,*,+,noise
    E dx,px,wetX,-
    E dist,dx,sq,py,wetY,-,sq,11,*,+,sqrt
    E ripple,dist,after,782,*,-
    E bump,ripple,abs,315,/,sat,rev,sq,ripple,0.095,*,sin,*,after,0.07,/,ease,*
    E rough,n0,59,*,n1,97,*,+,n2,31,*,+,bump,67,*,+
    E sx,px,n0,36,*,n2,23,*,+,n1,54,*,+,pool,0.78,0.24,lin,*,+
    E sy,shore,dy,1.21,*,-,rough,pool,sqrt,1.27,0.26,lin,*,+
    samplebuf 0,sx,sy,r1,g1,b1
    samplebuf 1,sx,sy,r2,g2,b2
    E alpha,n2,0.4,+,sat
    E lum,n3,0.36,0.53,lin,n2,0.26,*,+,pool,0.24,*,-
    E r,r1,r2,alpha,mix,lum,*,4,+
    E g,g1,g2,alpha,mix,lum,*,11,+
    E blue,b1,b2,alpha,mix,lum,*,21,+
    E halo,n0,n1,+,n2,+,0.48,-,2.5,*,sat,sq
    E r,r,halo,39,*,+
    E g,g,halo,47,*,+
    E blue,blue,halo,52,*,+
    emit r,g,blue
Ldry2:
    samplebuf 0,px,py,r,g,blue
    emit r,g,blue
.p2align 4
Lbelow:
    enter
    str d0,[x19,#var_px]
    str d1,[x19,#var_py]
    E dy,py,carY,-
    E n0,px,0.019,*,py,0.34,*,time,4.1,*,+,noise,0.5,-
    E n1,px,0.009,*,py,0.084,*,time,1.78,*,-,noise,0.5,-
    E n2,px,0.038,*,py,0.63,*,time,3.43,*,-,noise,0.5,-
    E sx,px,n0,49,*,+,n1,33,*,+,n2,28,*,+
    E sy,carY,dy,1.16,*,-,n1,94,*,+,n2,63,*,+
    samplebuf 3,px,py,r,g,blue
    samplebuf 2,sx,sy,r1,g1,b1
    samplebuf 3,sx,sy,r2,g2,b2
    E alpha,r1,r2,-,abs,g1,g2,-,abs,+,b1,b2,-,abs,+,0.027,*,sat,0.72,*
    E r,r,r2,0.76,*,alpha,mix
    E g,g,g2,0.78,*,alpha,mix
    E blue,blue,b2,0.91,*,alpha,mix
    E dx,sx,lampX,-,abs
    E halo,dx,zoom,188,*,109,+,/,sat,rev,sq,dy,604,/,sat,rev,*
    E halo,halo,n0,0.56,0.87,lin,*,zoom,3.37,*,sat,*
    E lux,dx,zoom,59,*,dy,0.086,*,+,11,+,/,sat,rev
    E lux,lux,n0,n1,+,n2,+,0.36,+,sat,*,halo,*,1.98,*
    E r,r,halo,95,*,+,lux,249,*,+
    E g,g,halo,49,*,+,lux,199,*,+
    E blue,blue,halo,8,*,+,lux,112,*,+
    emit r,g,blue
.p2align 4
Lgrade:
    enter
    str d0,[x19,#var_px]
    str d1,[x19,#var_py]
    samplebuf 2,px,py,r,g,blue
    samplebuf 3,px,py,r2,g2,b2
    E glow,r2,108,-,0,max
    E pos,px,950,-,0.001,*,sq,py,480,-,0.00163,*,sq,+
    E lum,1.05,pos,0.115,*,-
    E rough,px,flr,py,flr,1781,*,+,rnd,0.5,-,10,*
    E r,r,r2,0.084,mix,glow,0.48,*,+,lum,*,rough,+
    E g,g,g2,0.084,mix,glow,0.29,*,+,lum,*,rough,+
    E blue,blue,b2,0.085,mix,glow,0.08,*,+,lum,*,rough,+,3,+
    emit r,g,blue

Lraindimples:
    beginfun
    loop drip
        E x,drip,rnd,1930,*
        E y,drip,201,+,rnd,427,653,lin
        E t,time,1.86,*,drip,66,+,rnd,+,frac
        E q,y,617,-,486,/,sat
        E radius,t,q,27,14,lin,*,2,+
        E alpha,t,rev,sq,drip,17,+,rnd,0.28,0.26,lin,*
        E ry,radius,0.179,*
        P ring,0x7ebccc,x,y,radius,ry,1.28,alpha
        E glow,t,3,*,sat,rev
        P ray,0xe1fbff,x,y,x,2,+,y,q,9,3,lin,-,1.9,glow,0.7,*
    next drip,692
    endfun
Lrings2:
    beginfun
    cond lt,Lpoolend,time,4
    V save
    V add
    V move,0,670
    V line,524,598
    V line,916,598
    V line,1920,701
    V line,1920,1080
    V line,0,1080
    V close
    V clip
    loop ripple
        E t,after,ripple,0.126,*,-
        cond lt,Lnoripple,t,0
        E x,t,521,56,lin
        E y,x,0.26,*
        E glow,1,t,2.1,/,-,sat
        P ring,0x74b1c2,wetX,wetY,x,y,3,glow,0.47,*
        P ring,0x356584,wetX,wetY,x,7,+,y,3,+,1.5,glow,0.51,*
Lnoripple:
    next ripple,6
    V restore
Lpoolend:
    endfun
// A continuous water sheet bridges the fast droplets near the wheel.
Lcurtain:
    beginfun
    E t,after
    E vi,t,0.099,/,ease,t,0.27,-,0.37,/,ease,rev,*
    E vi,vi,0.48,*
    cond lt,Lvanish2,vi,0.001
    loop sprayDir
        E side,sprayDir,dub,1,-
        loop sprayN
            E u,sprayN,265,/
            E n0,u,11,*,sprayDir,4,*,noise,0.5,-
            E n1,u,44,*,sprayDir,8,*,noise,0.5,-
            E n2,sprayN,rnd
            E speed2,u,1295,263,lin,side,*,331,-
            E vy,u,pi,*,sin,309,1030,lin
            E vy,vy,n0,378,*,+,n1,205,*,+,n2,123,*,+
            E x,wetX,t,speed2,*,+,side,21,*,+
            E y,wetY,t,vy,*,-,t,sq,2262,*,+
            cond gt,Lsheetoff,y,wetY
            E wx,wetX,t,speed2,*,0.72,*,+,t,163,*,-
            E wy,wetY,t,147,*,+
            E rx,wx,speed2,0.063,*,+
            E ry,y,wy,0.57,mix
            E zx,x,speed2,0.034,*,-
            E zy,y,wy,0.17,mix
            E alpha,u,pi,*,sin,n2,*,0.253,0.08,lin,vi,*
            V move,wx,wy
            V bez,rx,ry,zx,zy,x,y
            P ink,0x85c9de,3.4,alpha
            E alpha,alpha,2.76,*
            P ray,0xd1f5ff,x,y,x,side,5,*,-,y,10,+,1.7,alpha
Lsheetoff:
        next sprayN,266
    next sprayDir,2
Lvanish2:
    endfun

Lsplash:
    beginfun
    cond lt,Lnopool,time,4
    bl Lcurtain
    V save
    V add
    // A fan ejected to either side. Gravity overcomes the wheel's
    // backward throw and the suspended curtain thins to beads.
    loop jet
        E q,jet,rnd
        E side,jet,0.5,*,frac,4,*,1,-
        E vi,jet,5793,+,rnd
        E t,after,q,0.13,*,-
        cond lt,Lnojet,t,0
        E speed2,jet,2193,+,rnd,1313,361,lin,side,*,326,-
        E vy,vi,1301,361,lin
        E x,wetX,t,speed2,*,+,q,117,*,-,side,23,*,+
        E y,wetY,t,vy,*,-,t,sq,2090,*,+,q,41,*,+
        cond gt,Lnojet,y,wetY,45,+
        E alpha,t,0.76,/,sat,rev
        E glow,jet,1531,+,rnd,sq
        E z,glow,3.7,0.51,lin
        E ry,z,0.64,*
        E m,jet,89,+,rnd
        E alpha,alpha,m,0.38,0.087,lin,*,t,0.116,/,ease,0.81,0.19,lin,*
        E wx,x,speed2,0.008,*,-
        E wy,y,vy,t,4180,*,-,0.008,*,+
        P ray,0x87d1ee,x,y,wx,wy,z,alpha
        P disc,0xbdd7ee,x,y,ry,z,alpha
        cond lt,Lnojet,glow,0.73
        P glow,0xc7ebff,x,y,17,19,alpha,0.43,*
Lnojet:
    next jet,3632
    V restore
Lnopool:
    endfun
Ldownpour:
    beginfun
    V save
    V add
    loop drop
        E seed,drop,rnd
        E z,seed,sq,sq
        E s,z,2.63,0.63,lin
        E tx,time,seed,2.12,0.92,lin,*,drop,93,+,rnd,+
        E y,tx,frac,1370,*,185,-
        E x,drop,331,+,rnd,2300,*,y,0.189,*,-,32,+
        E w,s,9,7,lin
        E h,s,22,9,lin
        E halo,x,1180,-,0.0011,*,sq,y,452,-,0.0031,*,sq,+,sat,rev
        E glow,drop,1284,+,rnd
        E alpha,glow,0.132,0.051,lin,halo,0.126,*,+
        E wx,x,h,0.189,*,+
        E wy,y,h,-
        P ray,0xadd7f2,x,y,wx,wy,s,0.77,*,alpha
    next drop,4783
    V restore
    endfun
