// The face of the incoming breaker, a feathered lip and individual hot drops.
mat lagoon,0x44777e,0,.24,.26,.095,1,.023,0
mat crestBlue,0x74acb4,.08,.27,.23,.1,1,.015,0
mat froth,0xb5d7d3,0,.29,.28,.17,1,.021,0
mat fleck,0xe8efda,0,.21,.24,.21,1,.012,0
mat spark,0xffefd2,0,.04,.21,1.22,1,.006,1
mat sprayA,0xffefd3,0,.02,.21,1,.65,.01,1
mat sprayB,0xe3f5eb,0,.02,.21,1,.58,.01,1
val crashX
val crashT
val rise
val length
val anchor
val spreadX
val curl
val crestH

breaker:
    sav
    ld s0,timecode
    f s1,2.647
    fcmp s0,s1
    b.lt Lcalm
    f s1,3.972
    fcmp s0,s1
    b.gt Lcalm
    delta rise,2.815,3.098,3.211,3.721
    ld s0,timecode
    f s1,3.0
    fsub s0,s0,s1
    st s0,crashT
    f s1,-7.95
    f s2,-2.674
    fmadd s0,s0,s1,s2
    st s0,crashX
    push
    bl slide
    bl curtain
    bl streams
    bl frothfield
    bl droplets
    pop
Lcalm:
    done

curtain:
    sav
    begin 68
    mov w19,#0
LcurtainRow:
    scvtf s16,w19
    f s1,.05
    fmul s16,s16,s1
    mov w20,#0
LcurtainCol:
    scvtf s17,w20
    f s1,.0294117647
    f s2,-1
    fmadd s17,s17,s1,s2
    fmul s18,s17,s17
    fmov s1,#1.
    fsub s18,s1,s18
    fmul s18,s18,s18
    fmul s18,s18,s16
    f s1,23.59
    f s2,3.61
    fmul s2,s16,s2
    fmadd s0,s17,s1,s2
    ld s1,crashT
    f s2,4.48
    fmadd s0,s1,s2,s0
    bl trig
    fmov s19,s0
    fmov s20,s1
    f s1,11.2
    f s2,-2.58
    fmul s2,s16,s2
    fmadd s0,s17,s1,s2
    bl trig
    f s1,1.82
    f s2,.53
    fmadd s1,s2,s16,s1
    fmul s1,s1,s17
    f s2,.43
    fmul s2,s2,s16
    fmul s2,s2,s16
    fadd s21,s1,s2
    f s1,.13
    fmadd s21,s19,s1,s21
    ld s1,rise
    f s2,.42
    f s3,1.875
    fmadd s2,s1,s3,s2
    f s3,.49
    fmadd s2,s0,s3,s2
    f s3,.39
    fmadd s2,s20,s3,s2
    f s3,-.32
    fmadd s22,s2,s18,s3
    f s2,3.77
    f s3,-2.99
    fmadd s2,s3,s16,s2
    f s3,-4.35
    fmadd s23,s2,s16,s3
    f s3,.135
    fmadd s23,s19,s3,s23
    f s3,.15
    fmadd s23,s0,s3,s23
    f s3,.87
    f s4,.28
    fmadd s3,s19,s4,s3
    f s4,.55
    fmadd s3,s16,s4,s3
    mov v21.s[1],v22.s[0]
    mov v21.s[2],v23.s[0]
    mov v21.s[3],v3.s[0]
    str q21,[x27],#16
    add w20,w20,#1
    cmp w20,#68
    b.le LcurtainCol
    add w19,w19,#1
    cmp w19,#20
    b.le LcurtainRow
    draw lagoon,1
    done

streams:
    sav
    ld s0,rise
    f s1,.161
    fcmp s0,s1
    b.lt LnoStreams
    mov w19,#133
Lstream:
    random w19,737
    fmov s1,#2.
    fmov s2,#-1.
    fmadd s16,s0,s1,s2
    f s1,1.41
    fmul s1,s1,s16
    st s1,anchor
    random w19,553
    f s1,1.54
    f s2,-.31
    fmadd s1,s0,s1,s2
    f s2,.879
    fmadd s1,s16,s2,s1
    st s1,spreadX
    random w19,803
    f s1,-3.611
    f s2,.328
    fmadd s1,s0,s2,s1
    st s1,curl
    random w19,1143
    f s1,.117
    f s2,.037
    fmadd s1,s0,s1,s2
    st s1,length
    random w19,2569
    fmul s16,s16,s16
    f s1,1.044
    f s2,-.878
    fmadd s16,s16,s2,s1
    f s1,1.51
    f s2,1.572
    fmadd s1,s0,s1,s2
    ld s2,rise
    fmul s1,s1,s2
    fmul s1,s1,s16
    st s1,crestH
    begin 8
    mov w20,#0
LstreamY:
    scvtf s16,w20
    f s1,.1
    fmul s16,s16,s1
    scvtf s1,w19
    f s2,9.21
    fmadd s0,s16,s2,s1
    bl trig
    ld s1,anchor
    ld s2,spreadX
    fmul s3,s16,s16
    fmadd s17,s2,s3,s1
    f s1,.054
    fmadd s17,s0,s1,s17
    ld s1,crestH
    f s2,.143
    fmadd s18,s1,s16,s2
    ld s1,curl
    f s2,.146
    fmadd s19,s0,s2,s1
    f s2,-.313
    fmsub s19,s3,s2,s19
    fmov s1,#1.
    fsub s1,s1,s16
    ld s2,length
    fmul s1,s2,s1
    f s2,.004
    fadd s1,s1,s2
    f s2,.041
    fmul s2,s2,s0
    fmul s2,s2,s16
    fmul s2,s2,s16
    fabs s2,s2
    fadd s1,s1,s2
    f s2,.83
    f s3,.3
    fmadd s20,s3,s16,s2
    mov v17.s[1],v18.s[0]
    mov v17.s[2],v19.s[0]
    mov v17.s[3],v20.s[0]
    mov v0.16b,v17.16b
    vec 2,0,0,1,0
    fmul v2.4s,v2.4s,v1.s[0]
    bl ring
    add w20,w20,#1
    cmp w20,#10
    b.le LstreamY
    addr x4,crestBlue
    addr x10,froth
    tst w19,#1
    csel x4,x4,x10,eq
    tst w19,#3
    b.ne 1f
    addr x4,fleck
1:  mov w5,#0
    bl submit
    subs w19,w19,#1
    b.ge Lstream
LnoStreams:
    done

// Analytic gravity. The arc, drag, scale and takeoff delay are stable per drop.
droplets:
    sav
    mov w19,#3650
Ldrop:
    random w19,401
    ld s1,crashT
    f s2,.109
    fadd s1,s1,s2
    f s2,.167
    fmsub s16,s0,s2,s1
    fcmp s16,#0.0
    b.le LskipDrop
    random w19,612
    f s1,14.3
    f s2,6.64
    fmadd s17,s0,s1,s2
    f s1,26.46
    fmsub s17,s1,s16,s17
    f s1,.506
    fmadd s17,s17,s16,s1
    fcmp s17,#0.0
    b.le LskipDrop
    random w19,921
    f s1,14.92
    f s2,-4.97
    fmadd s18,s0,s1,s2
    random w19,3294
    f s1,2.259
    f s2,-1.123
    fmadd s1,s0,s1,s2
    fmadd s18,s18,s16,s1
    random w19,1878
    f s1,5.38
    f s2,-2.29
    fmadd s1,s0,s1,s2
    f s2,-3.07
    fmadd s19,s1,s16,s2
    random w19,645
    fmul s0,s0,s0
    fmul s0,s0,s0
    f s1,.0265
    f s2,.0055
    fmadd s20,s0,s1,s2
    f s1,.18
    fmul s1,s1,s16
    fmov s2,#1.
    fsub s1,s2,s1
    fmul s20,s20,s1
    f s1,1.17
    fmul s21,s1,s20
    vec 0,0,0,0
    mov v0.s[0],v18.s[0]
    mov v0.s[1],v17.s[0]
    mov v0.s[2],v19.s[0]
    movi v1.4s,#0
    mov v1.s[0],v20.s[0]
    mov v1.s[1],v21.s[0]
    mov v1.s[2],v20.s[0]
    mov w14,#12
    addr x4,sprayA
    addr x10,sprayB
    tst w19,#1
    csel x4,x4,x10,eq
    tst w19,#3
    b.ne 1f
    addr x4,spark
1:  bl oval
LskipDrop:
    subs w19,w19,#1
    b.ge Ldrop
    done

// Swollen three-dimensional foam lobes, advected up and out on the face.
frothfield:
    sav
    ld s0,rise
    f s1,.128
    fcmp s0,s1
    b.lt LfrothDone
    mov w19,#1661
Lfroth:
    random w19,312
    fmov s1,#2.
    fmov s2,#-1.
    fmadd s16,s0,s1,s2
    random w19,2136
    fmov s17,s0
    f s1,1.96
    f s2,1.295
    fmadd s1,s17,s2,s1
    fmul s18,s1,s16
    ld s1,crashT
    f s2,2.518
    fmul s1,s1,s2
    fmadd s18,s1,s17,s18
    fmul s16,s16,s16
    f s1,-1.663
    f s2,2.825
    fmadd s16,s1,s16,s2
    ld s1,rise
    fmul s16,s16,s1
    f s1,.322
    fmadd s20,s17,s16,s1
    random w19,781
    f s1,.426
    f s2,-3.272
    fmadd s21,s0,s1,s2
    f s1,-.402
    fmadd s21,s1,s17,s21
    random w19,1719
    fmul s0,s0,s0
    f s1,.077
    f s2,.014
    fmadd s22,s0,s1,s2
    ld s1,rise
    fmul s22,s1,s22
    vec 0,0,0,0
    mov v0.s[0],v18.s[0]
    mov v0.s[1],v20.s[0]
    mov v0.s[2],v21.s[0]
    vec 1,1,1.29,.84,0
    fmul v1.4s,v1.4s,v22.s[0]
    mov w14,#10
    addr x4,fleck
    addr x10,froth
    tst w19,#1
    csel x4,x4,x10,eq
    tst w19,#7
    b.ne 1f
    addr x4,crestBlue
1:  bl oval
    subs w19,w19,#1
    b.ge Lfroth
LfrothDone:
    done
