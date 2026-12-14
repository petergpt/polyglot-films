// COURser — copper laid in narrow bundles along the muscle groups.
// The track moves one stride length per cycle, and each of the four
// legs briefly locks to that coordinate system before its return arc.
.include "pen.inc"
fields stride,beat,phase,theta,heave,pitch,nod,swivel,burst,charge,rate,reach
fields hRIDGE,ambience,speed,dy,dx,x,y,j,k,hill,edge,seed,glow,alpha,amp,a,b,c,d,z,rr,gg,bb
fields legNo,near,hind,p,pu,x0,y0,root,shoulder,footX,footY,toe,ankX,ankY
fields elbowX,elbowY,kneeX,kneeY,fx,fy,rise,xx,yy,ang,len,rad,wide,step,scale,side
fields i,u,fuzz,filament,power,fiber,opacity,detail,hue,wisps,spark
fields flow,fall,rootx,rooty,wx,wy,wave,wind,trail,tx,ty,T1,T2,T3,T4,mx,my
fields part,age,skip,impactX,vel,velY,streak,ground,flame,front,shine
fields srcx,srcy,r1,g1,b1,r2,g2,b2,r3,g3,b3,lum,soft,grain,mirror,fog
.globl _film1
_film1:
    enter
    E stride,time,2.6,-,0.9,/,ease
    E beat,time,1.82,*,time,3,-,0,max,sq,0.034,*,+,0.29,+
    E phase,beat,frac
    E theta,phase,tau,*
    E heave,theta,2.12,-,cos,27,*
    E pitch,theta,0.39,+,sin,0.059,*,neg
    E nod,theta,0.28,-,sin,0.047,*,stride,0.056,*,+
    E swivel,theta,1.72,+,sin,0.071,*,0.025,-
    E reach,stride,362,1810,lin
    E speed,beat,1810,*,time,3,-,0,max,690,*,+
    E burst,time,3.06,-,sq,15,*,neg,exp
    E charge,time,3.3,-,sq,6.1,*,neg,exp
    E ground,829
    bl Lnight
    V save
    V add
    E legNo,0
    bl Llimb
    E legNo,2
    bl Llimb
    V restore
    V save
    V translate,953,399,heave,+
    V rotate,pitch
    V translate,953,neg,399,neg
    bl Ltail
    bl Lbody
    V translate,1150,356
    V rotate,nod
    V translate,1150,neg,356,neg
    bl Lmane
    bl Lneck
    V translate,1413,203
    V rotate,swivel
    V translate,1413,neg,203,neg
    bl Lhead
    V restore
    V save
    V add
    E legNo,1
    bl Llimb
    E legNo,3
    bl Llimb
    V restore
    bl Lsparks
    V snapshot,0
    V snapshot,1
    V blur,1,5
    V snapshot,2
    V blur,2,28
    shader raster,Lemulsion,0,0,1920,1080
    leave

// Interpolate two differently shaped cubic rails with a sparse sprinkling
// of very bright filaments. Each bundle has deterministic strand spacing.
.macro loom count
    mov w26,#\count
    mov w25,#0
9:
    scvtf d0,w25
    str d0,[x19,#var_i]
    E fuzz,i,31,*,rnd
    E fiber,i,311,+,rnd
    E u,i,fuzz,1.9,*,+,1,-,\count,/
    E filament,u,pi,*,sin,abs
    E u,u,fiber,0.5,-,filament,*,0.046,*,+
    E hue,fiber,sq,sq,0.74,*,fuzz,0.26,*,+
    E power,hue,0.75,0.19,lin,filament,rev,sq,0.53,*,+

.endm
// Anonymous backward branches permit many independent bundles.
.macro run
9:
.endm
.macro rootline xa,ya,xb,yb
    V move,\xa,\xb,u,mix,\ya,\yb,u,mix
.endm
.macro arcrail ax,ay,bx,by,cx,cy,dx,dy,ex,ey,fx,fy
    V bez,\ax,\dx,u,mix,\ay,\dy,u,mix,\bx,\ex,u,mix,\by,\ey,u,mix,\cx,\fx,u,mix,\cy,\fy,u,mix
.endm
.macro silk multiplier
    V rgb,255,hue,132,82,lin,hue,99,16,lin,power,\multiplier,*,opacity,*
    V stroke,fuzz,0.95,0.51,lin
    add w25,w25,#1
    cmp w25,w26
    b.lt 9b
.endm
.macro bundle n
    
    loom \n
.endm

Lbody:
    beginfun
    // A dark translucent core occludes the two far legs.
    V move,602,364
    V bez,607,285,681,248,765,266
    V bez,884,291,951,310,1069,267
    V bez,1143,240,1245,269,1272,366
    V bez,1293,442,1265,497,1160,523
    V bez,1005,578,861,487,795,504
    V bez,673,549,584,476,602,364
    G linear,0x492119,0x130c14,844,272,907,514,0.94,0.97
    V fill
    V save
    V add
    E opacity,burst,0.34,0.67,lin
    // barrel
    bundle 123
    rootline 610,348,646,436
    arcrail 657,188,863,317,998,284,707,488,808,461,930,511
    arcrail 1104,266,1160,198,1241,323,1010,547,1195,554,1255,459
    silk 0.67
    // ribcage
    bundle 65
    rootline 786,272,1148,252
    arcrail 953,358,778,488,988,522,1248,342,1061,347,1149,531
    silk 0.43
    bundle 27
    rootline 801,458,794,440
    arcrail 930,475,1010,592,1179,518,959,418,1100,579,1221,474
    silk 0.63
    // outer rump and long gluteal mass
    bundle 69
    rootline 824,283,910,294
    arcrail 634,207,547,347,636,468,752,280,830,438,700,484
    silk 0.89
    bundle 34
    rootline 651,491,616,404
    arcrail 730,532,739,352,830,328,639,326,696,287,756,265
    silk 0.75
    // scapula, forechest
    bundle 74
    rootline 1098,259,1044,281
    arcrail 1266,233,1377,462,1182,508,1062,344,981,419,1129,506
    silk 0.61
    bundle 27
    rootline 1112,252,1149,253
    arcrail 1073,305,1076,417,1166,453,1190,332,1264,346,1227,439
    silk 0.91
    V restore
    endfun

Lneck:
    beginfun
    V move,1035,286
    V bez,1165,274,1273,105,1424,154
    V line,1439,269
    V bez,1330,308,1292,455,1210,484
    V bez,1267,353,1131,296,1035,286
    P wash,0x251012,0.65
    V save
    V add
    E opacity,burst,0.47,0.69,lin
    bundle 103
    rootline 1000,286,1213,488
    arcrail 1160,280,1266,105,1434,153,1319,448,1326,285,1450,270
    silk 0.66
    bundle 36
    rootline 1100,364,1159,460
    arcrail 1150,283,1266,316,1365,207,1237,435,1253,269,1417,235
    silk 0.57
    bundle 27
    rootline 1075,273,1053,297
    arcrail 1192,281,1286,121,1423,160,1236,346,1274,146,1417,184
    silk 0.62
    V restore
    endfun
Lhead:
    beginfun
    V move,1360,172
    V bez,1422,107,1498,149,1536,200
    V bez,1554,238,1618,269,1632,302
    V bez,1666,313,1628,361,1603,362
    V bez,1542,350,1533,312,1472,306
    V bez,1384,345,1329,238,1360,172
    P wash,0x210e12,0.98
    V save
    V add
    E opacity,burst,0.23,0.68,lin
    // ears
    bundle 14
    rootline 1419,150,1460,171
    arcrail 1402,139,1406,106,1455,83,1436,151,1462,140,1455,83
    silk 0.65
    bundle 19
    rootline 1401,169,1440,151
    arcrail 1373,145,1403,91,1422,77,1427,138,1453,110,1422,77
    silk 1.06
    // skull, long nasal bridge, lips
    bundle 74
    rootline 1372,166,1359,206
    arcrail 1415,116,1501,139,1537,203,1367,312,1469,289,1503,311
    arcrail 1559,245,1616,259,1639,311,1543,334,1576,365,1612,359
    silk 0.82
    bundle 25
    rootline 1629,296,1604,282
    arcrail 1670,331,1617,385,1581,347,1555,274,1622,328,1574,349
    silk 0.8
    bundle 47
    rootline 1434,144,1401,170
    arcrail 1334,126,1319,328,1454,310,1486,232,1350,285,1475,288
    arcrail 1513,294,1504,268,1543,244,1504,263,1473,209,1510,190
    silk 0.58
    bundle 22
    rootline 1483,229,1511,218
    arcrail 1527,235,1568,258,1593,307,1539,227,1572,308,1589,318
    silk 0.67
    V restore
    // almond socket and reflected pin light
    V move,1451,206
    V bez,1473,173,1494,177,1511,192
    V bez,1494,220,1464,214,1451,206
    P wash,0x251214,1
    P disc,0x060813,1481,198,15,9,1
    P ring,0xff874c,1482,198,12,7,1.6,0.8
    P disc,0xffd795,1488,197,3,2,1
    P disc,0xffffff,1483,193,2,2,1
    V move,1455,196
    V bez,1478,171,1493,183,1507,190
    P ink,0xffbd77,2.4,1
    V move,1458,202
    V bez,1471,180,1494,181,1506,196
    P ink,0x080612,4,1
    V move,1432,207
    V bez,1464,209,1464,248,1495,265
    P ink,0xffaf75,1.6,0.72
    V save
    V translate,1612,306
    V rotate,0.72
    P disc,0x210e10,0,0,17,10,1
    P ring,0xff9556,0,0,16,11,2.2,1
    V restore
    V move,1561,318
    V bez,1593,331,1620,348,1631,334
    P ink,0x320e0a,4,1
    endfun

fields wA,wB,bend,belly,opale,l1,l2,l3,l4,l5,l6,l7
fields t0,t1,seg,hs,he,hw,hz,ax,ay,bx,by,cx,cy
// Time, horizontal reach, derivative, clearance, derivative, hoof angle.
// During stance, the first two slopes are exactly the track velocity.
.pushsection __TEXT,__const
.p2align 3
Lrear:
.double 0,181,-1810,0,0,0
.double 0.191,-164.71,-1810,0,0,0
.double 0.29,-314,-927,96,1130,0.78
.double 0.40,-345,305,158,475,1.15
.double 0.55,-223,1130,183,-71,1.05
.double 0.72,12,1560,171,-304,0.81
.double 0.84,177,1175,129,-870,0.56
.double 0.93,228,-30,47,-1020,0.16
.double 1,181,-1810,0,0,0
Lfore:
.double 0,205,-1810,0,0,0
.double 0.204,-164.24,-1810,0,0,0
.double 0.29,-269,-761,91,1390,0.99
.double 0.40,-265,663,193,653,1.29
.double 0.55,-133,1085,221,-5,1.45
.double 0.70,42,1841,204,-377,0.92
.double 0.81,257,1470,157,-923,0.27
.double 0.90,339,0,78,-995,-0.36
.double 1,205,-1810,0,0,0
.popsection

Llimb:
    beginfun
    E near,legNo,0.5,*,frac,dub
    E hind,legNo,0.5,*,flr,rev
    E p,phase,hind,rev,0.335,*,-,near,0.143,*,-,frac
    E opacity,near,0.45,0.45,lin
    E side,hind,dub,1,-
    adrp x21,Lrear@PAGE
    add x21,x21,Lrear@PAGEOFF
    cond gt,Lrearset,hind,0.5
    adrp x21,Lfore@PAGE
    add x21,x21,Lfore@PAGEOFF
Lrearset:
    ldr d0,[x19,#var_p]
Lkey:
    ldr d1,[x21,48]
    fcmp d0,d1
    b.lt Lkeyok
    add x21,x21,48
    b Lkey
Lkeyok:
    ldp d0,d1,[x21]
    ldp d2,d3,[x21,16]
    ldp d4,d5,[x21,32]
    str d0,[x19,#var_t0]
    str d1,[x19,#var_ax]
    str d2,[x19,#var_bx]
    str d3,[x19,#var_ay]
    str d4,[x19,#var_by]
    str d5,[x19,#var_cx]
    ldp d0,d1,[x21,48]
    ldp d2,d3,[x21,64]
    ldp d4,d5,[x21,80]
    str d0,[x19,#var_t1]
    str d1,[x19,#var_l1]
    str d2,[x19,#var_l2]
    str d3,[x19,#var_l3]
    str d4,[x19,#var_l4]
    str d5,[x19,#var_l5]
    E seg,t1,t0,-
    E pu,p,t0,-,seg,/
    E hs,pu,ease
    E hw,pu,pu,rev,sq,*,seg,*
    E hz,pu,sq,pu,rev,*,seg,*,neg
    E fx,ax,l1,hs,mix,bx,hw,*,+,l2,hz,*,+,reach,*,1810,/
    E rise,ay,l3,hs,mix,by,hw,*,+,l4,hz,*,+
    E toe,cx,l5,hs,mix
    E root,1174,701,hind,mix
    E footX,root,fx,+
    E footY,ground,rise,-
    E ankX,footX,toe,sin,43,*,+,toe,cos,7,*,-
    E ankY,footY,toe,cos,43,*,-,toe,sin,7,*,-
    // Short upper lever pivots in the moving body. The other two
    // links use a two-circle intersection, with opposite knee signs.
    E shoulder,root,fx,0.078,*,+
    E shoulder,shoulder,theta,sin,9,*,side,*,+
    E y0,387,heave,+,pitch,root,953,-,*,+
    E elbowX,shoulder,49,neg,84,hind,mix,+,fx,0.169,*,+
    E elbowY,y0,95,108,hind,mix,+,rise,0.13,*,-
    E xx,ankX,elbowX,-
    E yy,ankY,elbowY,-
    E len,xx,sq,yy,sq,+,sqrt,1,max
    E rad,154,165,hind,mix,sq,len,sq,0.25,*,-,324,max,sqrt
    E rad,rad,side,*,len,/
    E kneeX,elbowX,xx,0.5,*,+,yy,rad,*,-
    E kneeY,elbowY,yy,0.5,*,+,xx,rad,*,+
    bl LfibrousLeg
    V save
    V translate,ankX,ankY
    V rotate,toe
    P glow,0xff753a,0,0,28,28,opacity,0.65,*
    P ring,0xff9847,0,0,14,12,1.1,opacity
    P ring,0xe78538,1,2,15,10,1.3,opacity,0.58,*
    E l1,13,neg
    E l2,19,neg
    E l3,21,neg
    E l4,9,neg
    bundle 44
    rootline l1,l4,14,l4
    arcrail 3,17,l3,25,l2,42,7,20,28,19,32,43
    silk 1.22
    V move,19,neg,42
    V line,32,43
    P ink,0xffca88,4.8,opacity
    V restore
    endfun
fields ux0,uy0,ux1,uy1,ux2,uy2,ux3,uy3
fields v0x,v0y,v1x,v1y,v2x,v2y,v3x,v3y
fields q0x,q0y,q1x,q1y,q2x,q2y,q3x,q3y
fields cp1x,cp1y,cp2x,cp2y,cp3x,cp3y,cp4x,cp4y
fields cp5x,cp5y,cp6x,cp6y,fac,noiseA,upper,lower,swirl
.macro tangent outx,outy,tx,ty,sx,sy
    E dx,\tx,\sx,-
    E dy,\ty,\sy,-
    E len,dx,sq,dy,sq,+,sqrt,0.1,max
    E \outx,dx,len,/
    E \outy,dy,len,/
.endm
.macro offset ox,oy,x,y,tx,ty,w
    E \ox,\x,\ty,\w,*,-
    E \oy,\y,\tx,\w,*,+
.endm
// Each strand traverses the whole limb. The averaged tangents make
// all three joints continuous when they fold in the gathered phase.
LfibrousLeg:
    beginfun
    tangent ux0,uy0,elbowX,elbowY,shoulder,y0
    tangent ux1,uy1,kneeX,kneeY,shoulder,y0
    tangent ux2,uy2,ankX,ankY,elbowX,elbowY
    tangent ux3,uy3,ankX,ankY,kneeX,kneeY
    E upper,57,76,hind,mix
    E lower,35,50,hind,mix
    bundle 59
    E fac,u,dub,1,-
    E wA,fac,upper,*
    E wB,fac,lower,*
    E wide,fac,19,*,fuzz,0.5,-,4,*,+
    E scale,fac,15,*
    offset q0x,q0y,shoulder,y0,ux0,uy0,wA
    offset q1x,q1y,elbowX,elbowY,ux1,uy1,wB
    offset q2x,q2y,kneeX,kneeY,ux2,uy2,wide
    offset q3x,q3y,ankX,ankY,ux3,uy3,scale
    E swirl,fuzz,0.5,-,28,*,side,15,*,+
    E cp1x,q0x,ux0,58,*,+,uy0,swirl,*,-
    E cp1y,q0y,uy0,58,*,+,ux0,swirl,*,+
    E cp2x,q1x,ux1,25,*,-
    E cp2y,q1y,uy1,25,*,-
    E cp3x,q1x,ux1,31,*,+,uy1,swirl,*,0.5,*,+
    E cp3y,q1y,uy1,31,*,+,ux1,swirl,*,0.5,*,-
    E cp4x,q2x,ux2,24,*,-
    E cp4y,q2y,uy2,24,*,-
    E cp5x,q2x,ux2,21,*,+,uy2,wide,*,0.31,*,+
    E cp5y,q2y,uy2,21,*,+,ux2,wide,*,0.31,*,-
    E cp6x,q3x,ux3,58,*, -,uy3,scale,*,0.39,*,+
    E cp6y,q3y,uy3,58,*, -,ux3,scale,*,0.39,*,-
    V move,q0x,q0y
    V bez,cp1x,cp1y,cp2x,cp2y,q1x,q1y
    V bez,cp3x,cp3y,cp4x,cp4y,q2x,q2y
    V bez,cp5x,cp5y,cp6x,cp6y,q3x,q3y
    silk 0.89
    endfun
Ltail:
    beginfun
    V save
    V add
    E opacity,charge,0.58,0.79,lin
    bundle 171
    E ty,theta,fiber,2.7,*,+,u,1.4,*,+
    E tx,u,168,*,74,+,fuzz,131,*,+
    E trail,u,0.51,-,168,*,fuzz,68,*,+,37,-
    E T1,ty,sin,25,*,trail,0.37,*,+,219,+
    E T2,ty,0.46,-,sin,43,*,trail,0.82,*,+,370,+
    E T3,ty,1.37,-,sin,54,*,trail,1.12,*,+,333,+
    E T4,ty,2.75,-,sin,56,*,trail,1.04,*,+,435,+
    V move,658,fiber,26,*,+,301,fuzz,31,*,+
    V bez,577,T1,518,T2,419,T3
    V bez,337,T3,dub,T2,-,tx,82,+,T4,tx,T4
    E power,power,0.82,*,charge,0.14,*,+
    E power,power,time,3.09,-,u,0.48,*,-,sq,32,*,neg,exp,0.91,*,+
    silk 0.87
    P glow,0xff7a26,644,time,3.04,-,785,*, -,306,172,112,charge,0.55,*
    V restore
    endfun
Lmane:
    beginfun
    V save
    V add
    E opacity,burst,0.83,0.68,lin
    bundle 183
    E mx,u,339,1098,lin
    E my,280,u,139,*, -,u,tau,*,sin,13,*,+,fiber,38,*,+
    E flow,theta,fiber,4,*,+,u,10,*,+
    E wind,fuzz,214,83,lin,u,90,*,+
    E wx,mx,wind,-
    E wy,my,flow,1.3,-,sin,42,*,+,fuzz,63,*,+,44,-
    E T1,my,flow,sin,32,*,+,86,-
    E T2,my,fiber,120,*, -,flow,0.54,-,cos,68,*,+
    V move,mx,my
    V bez,mx,35,-,T1,mx,123,-,T2,wx,wy
    E power,power,time,3.12,-,u,0.24,*,+,sq,38,*,neg,exp,0.61,*,+
    silk 0.76
    P glow,0xffad54,1370,time,2.87,-,660,*,-,194,193,92,burst,0.56,*
    V restore
    endfun

Lnight:
    beginfun
    G linear,0x040710,0x1d3449,0,0,0,699,1,1
    V paint
    P glow,0x637386,1300,time,45,*,-,547,918,497,0.22
    loop j
        E x,j,479,*,rnd,2210,*,time,32,*,-,2210,+,2210,/,frac,2210,*
        E y,j,3341,+,rnd,530,*
        E z,j,rnd
        P disc,0xcee8ff,x,y,z,0.91,*,0.25,+,z,0.93,*,0.24,+,z,0.6,*
    next j,279
    loop hill
        V move,0,863
        loop k
            E x,k,12,*
            E dx,x,time,46,hill,87,*,+,*,+
            E y,hill,89,491,lin
            E y,y,dx,0.0021,*,hill,7,*,noise,207,*,-
            E y,y,dx,0.0091,*,hill,31,*,noise,53,*,+
            E y,y,dx,0.052,*,hill,47,*,noise,9,*,+
            V line,x,y
        next k,162
        V line,1920,863
        V rgb,21,hill,5,*,-,34,hill,7,*,-,55,hill,11,*,-,0.91
        V fill
    next hill,4
    P glow,0x5c7e92,947,703,1540,154,0.19
    loop part
        E x,part,51,+,rnd,time,0.26,*,-,frac,1920,*
        E y,part,77,+,rnd,36,674,lin
        E glow,part,197,+,rnd,sq
        P ray,0xffb462,x,y,x,glow,11,*,+,y,1.8,glow,0.72,*
        P glow,0xe99157,x,y,18,7,glow,0.4,*
    next part,91
    G linear,0x182538,0x03060d,0,716,0,905,1,1
    V rect,0,713,1920,390
    loop hRIDGE
        E x,hRIDGE,31,+,rnd,speed,0.00047,*,-,frac,2060,*,120,-
        E y,hRIDGE,23,+,rnd,sq,116,718,lin
        E z,hRIDGE,rnd
        P ray,0x8ab9d6,x,y,x,z,91,*,+,y,z,1.04,0.31,lin,z,0.21,*
    next hRIDGE,587
    endfun

Lsparks:
    beginfun
    V save
    V add
    loop legNo
        E near,legNo,0.5,*,frac,dub
        E hind,legNo,0.5,*,flr,rev
        E p,phase,hind,rev,0.335,*,-,near,0.143,*,-,frac
        E impactX,1174,701,hind,mix,205,181,hind,mix,reach,*,1810,/,+,p,reach,*,-
        E flame,p,7,*,neg,exp
        P glow,0xff8547,impactX,ground,151,52,flame
        loop spark
            E seed,legNo,1341,*,spark,+
            E age,p,0.51,*,seed,33,+,rnd,0.043,*,-
            cond lt,Lskipspark,age,0
            E velY,seed,rnd,786,77,lin
            E vel,seed,290,+,rnd,1640,*,1160,-
            E x,impactX,age,vel,*,+,seed,141,+,rnd,36,*,+,16,-
            E y,ground,velY,age,*,-,age,sq,2160,*,+
            cond gt,Lskipspark,y,ground
            E glow,seed,254,+,rnd
            E streak,age,0.32,/,sat,rev
            E scale,glow,2,0.4,lin
            P ray,0xff873f,x,y,x,10,+,y,4,-,scale,streak
            P disc,0xffdda1,x,y,scale,scale,streak
            P glow,0xf86b32,x,y,12,8,glow,streak,*,0.54,*
Lskipspark:
        next spark,81
    next legNo,4
    V restore
    endfun

.p2align 4
Lemulsion:
    enter
    str d0,[x19,#var_px]
    str d1,[x19,#var_py]
    E srcx,px
    E srcy,py
    E mirror,1
    cond lt,Lnosurface,py,ground
    E dy,py,ground,-
    E fog,dy,261,/,sat
    E grain,px,speed,+,0.014,*,dy,0.43,*,noise,0.5,-
    E soft,px,speed,+,0.0069,*,dy,0.15,*,noise,0.5,-
    E srcy,ground,dy,2.21,*,-,grain,193,*,soft,149,*,+,fog,0.95,0.14,lin,*,+
    E srcx,px,soft,89,*,grain,49,*,+,fog,sqrt,*,+
    E mirror,grain,0.23,+,2.68,*,sat,0.66,0.16,lin,fog,0.52,*,rev,*
Lnosurface:
    samplebuf 0,srcx,srcy,r1,g1,b1
    samplebuf 1,srcx,srcy,r2,g2,b2
    samplebuf 2,srcx,srcy,r3,g3,b3
    E lum,r2,b2,-,0,max
    E soft,r3,b3,-,0,max
    E rr,r1,lum,0.91,*,+,soft,0.82,*,+,mirror,*
    E gg,g1,lum,0.31,*,+,soft,0.24,*,+,mirror,*
    E bb,b1,lum,0.078,*,+,soft,0.055,*,+,mirror,*
    E rr,rr,mirror,rev,3,*,+
    E gg,gg,mirror,rev,8,*,+
    E bb,bb,mirror,rev,15,*,+
    emit rr,gg,bb
