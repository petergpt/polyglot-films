mat seaglass,0x73d9b9,0,.24,.23,.1
// Pleated gular skin. Fold amplitudes follow the pressure of the gust.
.macro membrane x,y,h,r,tone
    vec 0,\x,\y,0,\tone
    f s1,\h
    f s2,\r
    bl flute
.endm
flute:
    mov x10,x15
    mov w11,w14
1:  ldr d3,[x10],#8
    and x8,x11,#7
    add x12,x26,#8,lsl #12
    add x12,x12,x8,lsl #3
    ldr s4,[x12]
    // Table pairs are spaced by eight bytes.
    fmov s5,#1.
    f s6,.01
    fmadd s6,s4,s6,s5
    fmul s7,s1,s3
    fmul s7,s7,s6
    f s16,.355
    fmadd s16,s3,s16,s5
    dup s17,v3.s[1]
    fmul s17,s17,s2
    fmul s17,s17,s16
    fmul s17,s17,s6
    movi v18.4s,#0
    mov v18.s[1],v7.s[0]
    mov v18.s[2],v17.s[0]
    f s6,.013
    fmul s6,s6,s4
    mov v18.s[3],v6.s[0]
    fadd v18.4s,v0.4s,v18.4s
    str q18,[x27],#16
    subs w11,w11,#1
    b.ge 1b
    ret

val gaze
val blink
face:
    sav
    push
    move .503,3.722,0
    wave 2.92,.18
    f s1,.051
    fmul s0,s0,s1
    // Look towards the disturbance before the body catches up.
    ld s1,alarm
    f s2,.129
    fmsub s0,s1,s2,s0
    ld s1,yaw
    f s2,.18
    fmsub s0,s1,s2,s0
    bl turny
    // Counter-rotate, then look up into the gust and finish chin high.
    wave 5.65,.18
    f s1,.042
    fmul s0,s0,s1
    ld s1,alarm
    f s2,.104
    fmadd s0,s1,s2,s0
    ld s1,proud
    f s2,.163
    fmadd s0,s1,s2,s0
    f s2,.056
    fsub s0,s0,s2
    bl turnz
    ball ivory,.021,.082,0,.538,.497,.428,64
    ball milk,.032,-.052,0,.476,.362,.42,48
    bl crown
    bl bill
    bl eyes
    pop
    done

crown:
    sav
    push
    move .13,.457,0
    ld s0,flutter
    ld s1,alarm
    f s2,.023
    f s3,.084
    fmadd s2,s1,s3,s2
    fmul s0,s0,s2
    f s2,.302
    fmsub s0,s1,s2,s0
    bl turnz
    feather alabaster,.129,-.058,.012,-.204,.049,.763,.111,.143
    feather ivory,.095,-.012,-.06,-.311,.017,.687,.063,.103
    feather alabaster,.153,-.076,-.011,-.34,.004,.744,.091,.123
    feather ivory,.089,-.017,-.014,-.168,-.065,.813,.098,.158
    feather milk,.101,-.046,.018,-.068,.035,.928,.103,.132
    feather ivory,.062,-.125,.026,.021,.081,.914,.099,.132
    feather alabaster,.038,-.147,.104,.153,.103,.834,.083,.127
    feather milk,-.019,-.196,.123,.245,.111,.759,.077,.106
    pop
    feather ivory,.052,.339,.194,.111,.092,.71,.079,.094
    feather alabaster,.088,.259,.256,.281,.072,.691,.087,.086
    feather milk,-.031,.144,.334,.389,-.01,.562,.085,.068
    feather ivory,-.083,.211,.275,.179,.19,.537,.046,.048
    feather alabaster,-.033,.086,.346,.243,.027,.494,.043,.033
    feather ivory,.003,.115,.355,.479,.012,.514,.073,.049
    feather pearl,.03,.018,.372,.672,-.047,.534,.066,.052
    done

bill:
    sav
    begin 32
    loftX .182,.016,0,.037,.163,.8
    loftX .25,.058,0,.092,.296,.86
    loftX .36,.089,0,.121,.346,.94
    loftX .498,.113,0,.122,.348,1
    loftX .72,.109,0,.098,.311,1
    loftX .949,.1,0,.085,.265,1
    loftX 1.26,.083,0,.072,.219,1.02
    loftX 1.65,.062,0,.058,.181,1.03
    loftX 1.969,.046,0,.053,.138,1.04
    loftX 2.187,.034,0,.051,.104,1.02
    loftX 2.268,.018,0,.054,.08,1
    loftX 2.326,-.011,0,.042,.051,.98
    loftX 2.356,-.038,0,.022,.023,.93
    loftX 2.359,-.05,0,.003,.004,.9
    draw apricot
    // Opaque curved mouth seam and top ridge.
    begin 24
    loftX .146,.003,0,.011,.27
    loftX .225,-.009,0,.023,.37
    loftX .368,-.012,0,.024,.401
    loftX .617,.009,0,.022,.35
    loftX 1.05,.013,0,.019,.27
    loftX 1.56,.002,0,.017,.207
    loftX 2.14,-.012,0,.014,.119
    loftX 2.292,-.032,0,.011,.077
    draw plum
    begin 12
    loftX .441,.219,0,.011,.034
    loftX .578,.226,0,.016,.044
    loftX .88,.188,0,.015,.035
    loftX 1.24,.156,0,.012,.024
    loftX 1.79,.112,0,.011,.021
    loftX 2.177,.083,0,.009,.016
    loftX 2.265,.063,0,.005,.011
    draw gold
    begin 20
    loftX 2.213,.028,0,.052,.09
    loftX 2.263,.017,0,.064,.089
    loftX 2.324,-.014,0,.061,.07
    loftX 2.361,-.058,0,.04,.046
    loftX 2.37,-.105,0,.012,.017
    draw vermilion
    push
    mov w21,#2
Lnostrils:
    push
    move .558,.132,.334
    rz -.115
    ry .212
    rx -.44
    ball marmalade,0,.002,-.008,.104,.032,.011,24
    ball horn,0,.002,0,.071,.018,.008,24
    ball plum,-.004,.004,.006,.052,.012,.004,20
    pop
    scale 1,1,-1
    subs w21,w21,#1
    b.ne Lnostrils
    pop
    // Curved skin at the base of the maxilla.
    push
    mov w21,#2
Lsmile:
    begin 16
    loftX .092,.005,.388,.011,.008
    loftX .151,.006,.386,.036,.021
    loftX .222,.039,.367,.063,.024
    loftX .312,.069,.342,.091,.024
    loftX .423,.077,.321,.079,.017
    loftX .491,.085,.304,.057,.012
    draw marmalade
    begin 12
    loftX .112,.007,.396,.005,.006
    loftX .153,-.009,.401,.012,.009
    loftX .193,-.019,.399,.013,.013
    loftX .24,-.023,.391,.018,.012
    loftX .306,-.025,.385,.009,.014
    draw plum
    scale 1,1,-1
    subs w21,w21,#1
    b.ne Lsmile
    pop
    bl pouch
    done

pouch:
    sav
    push
    move .205,0,0
    ld s0,alarm
    f s1,-.069
    fmul s0,s0,s1
    bl turnz
    move -.205,0,0
    begin 24
    loftX .153,-.039,0,.037,.307
    loftX .265,-.047,0,.041,.384
    loftX .395,-.047,0,.034,.403
    loftX .617,-.03,0,.035,.353
    loftX 1.048,-.023,0,.029,.277
    loftX 1.56,-.026,0,.026,.208
    loftX 2.143,-.037,0,.021,.12
    loftX 2.299,-.05,0,.018,.068
    draw melon
    wave 10.8,1
    f s1,.045
    fmul s0,s0,s1
    ld s1,alarm
    f s2,.337
    fmadd s0,s1,s2,s0
    fmov s1,#1.
    fadd s0,s0,s1
    vec 1,1,1,1
    mov v1.s[1],v0.s[0]
    mov v0.16b,v1.16b
    bl stretch
    begin 96
    membrane .023,-.209,.127,.134,.72
    membrane .109,-.224,.176,.252,.80
    membrane .166,-.247,.201,.282,.86
    membrane .239,-.261,.215,.301,.91
    membrane .326,-.278,.235,.323,.94
    membrane .431,-.295,.256,.335,.97
    membrane .529,-.309,.272,.339,.995
    membrane .635,-.319,.284,.333,1
    membrane .742,-.326,.294,.321,1.011
    membrane .842,-.327,.299,.305,1.015
    membrane .934,-.320,.293,.291,1.025
    membrane 1.031,-.307,.279,.272,1.035
    membrane 1.132,-.285,.256,.255,1.052
    membrane 1.252,-.257,.225,.234,1.065
    membrane 1.382,-.229,.194,.211,1.075
    membrane 1.516,-.198,.164,.187,1.084
    membrane 1.663,-.165,.13,.166,1.097
    membrane 1.814,-.134,.098,.144,1.109
    membrane 1.956,-.109,.071,.121,1.112
    membrane 2.085,-.092,.05,.093,1.110
    membrane 2.173,-.071,.036,.076,1.10
    membrane 2.262,-.062,.018,.058,1.09
    draw persimmon
    pop
    done

eyes:
    sav
    delta blink,.89,.976,1.0,1.102
    delta gaze,3.102,3.19,3.209,3.348
    ld s0,gaze
    ld s1,blink
    fadd s0,s0,s1
    st s0,blink
    delta gaze,4.465,4.54,4.608,4.735
    ld s0,gaze
    ld s1,blink
    fadd s0,s0,s1
    st s0,blink
    delta gaze,2.144,2.36,3.38,3.71
    push
    mov w21,#2
LeyeSide:
    push
    move .219,.198,.361
    ry .312
    rx -.145
    ball marmalade,.025,-.024,-.014,.205,.19,.039,32
    ball skin,.104,-.081,-.011,.17,.124,.041,24
    ball ivory,-.021,.011,-.028,.187,.191,.054,40
    push
    ld s0,blink
    f s1,.962
    fmov s2,#1.
    fmsub s0,s0,s1,s2
    ld s1,alarm
    f s2,.177
    fmadd s0,s1,s2,s0
    vec 1,1,1,1
    mov v1.s[1],v0.s[0]
    mov v0.16b,v1.16b
    bl stretch
    ball velvet,0,0,.021,.153,.164,.041,48
    ball ivory,-.001,-.006,.03,.143,.146,.048,48
    push
    ld s0,gaze
    f s1,.068
    f s2,.042
    fmsub s0,s1,s0,s2
    movi v1.4s,#0
    mov v1.s[0],v0.s[0]
    ld s0,gaze
    f s2,.029
    f s3,-.015
    fmadd s0,s2,s0,s3
    mov v1.s[1],v0.s[0]
    mov v0.16b,v1.16b
    bl slide
    ball azure,0,0,.069,.103,.118,.027,48
    ball iris,.006,-.004,.077,.094,.103,.025,48
    push
    move .006,-.004,.077
    scale .913,1,1
    mov w22,#25
LirisStripes:
    rod seaglass,0,-.078,.017,0,-.094,.011,.0023,.001,6
    rz .25132741
    subs w22,w22,#1
    b.ne LirisStripes
    pop
    ball velvet,.013,.011,.088,.076,.091,.027,48
    ball glint,.045,.056,.11,.027,.03,.009,16
    tiny glint,-.019,-.028,.115,.011,.011,.005
    pop
    pop
    push
    ld s0,alarm
    f s1,.062
    f s2,.152
    fmadd s0,s0,s1,s2
    movi v1.4s,#0
    mov v1.s[1],v0.s[0]
    mov v0.16b,v1.16b
    bl slide
    ld s0,alarm
    f s1,-.288
    f s2,.041
    fmadd s0,s0,s1,s2
    ld s1,proud
    f s2,-.17
    fmadd s0,s1,s2,s0
    bl turnz
    begin 12
    loftX -.236,.031,-.007,.003,.006
    loftX -.211,.034,.002,.011,.011
    loftX -.172,.04,.009,.022,.018
    loftX -.076,.048,.021,.029,.023
    loftX .011,.041,.026,.033,.021
    loftX .047,.031,.024,.031,.020
    loftX .079,.018,.021,.025,.017
    loftX .102,.003,.018,.018,.012
    loftX .119,-.01,.013,.007,.007
    draw slate
    pop
    pop
    scale 1,1,-1
    subs w21,w21,#1
    b.ne LeyeSide
    pop
    done
