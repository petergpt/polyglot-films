// Parametric station of a curved vane. Tone creates a softer rim at the tip.
.macro pen station,width,thick,tone,bow
    mov v0.16b,v16.16b
    f s3,\station
    f s4,\width
    f s5,\thick
    f s6,\tone
    f s7,\bow
    fmla v0.4s,v17.4s,v3.s[0]
    fmla v0.4s,v21.4s,v7.s[0]
    fmul s7,s7,s19
    fmla v0.4s,v20.4s,v7.s[0]
    mov v0.s[3],v6.s[0]
    fmul v1.4s,v18.4s,v4.s[0]
    fmul v2.4s,v20.4s,v5.s[0]
    bl ring
.endm
// Three pairs of space curves define the carpal edge and trailing silhouette.
// Stations follow the feathers from the axillary coverts out to the longest
// primaries. At full extension the far wing is caught higher by the wind.
.data
.p2align 4
tucked:
.float .31,2.60,.493,1,  -.014,2.16,.526,1
.float .261,2.714,.569,1, -.448,2.046,.606,1
.float .172,2.771,.631,1, -.903,2.021,.543,1
.float .061,2.830,.626,1, -1.277,2.047,.441,1
.float -.117,2.866,.607,1, -1.523,2.118,.358,1
.float -.302,2.89,.585,1, -1.749,2.208,.326,1
.float -.451,2.905,.56,1, -1.92,2.296,.289,1
.float -.584,2.921,.516,1, -2.087,2.39,.256,1
.float -.688,2.924,.476,1, -2.202,2.504,.238,1
.float -.759,2.903,.446,1, -2.255,2.649,.196,1
.float -.85,2.873,.416,1, -2.224,2.782,.171,1
nearFan:
.float .285,2.703,.474,1, -.141,2.083,.756,1
.float .046,2.791,.791,1, -.666,2.031,1.112,1
.float -.202,2.937,1.075,1, -1.156,2.122,1.492,1
.float -.425,3.071,1.383,1, -1.602,2.303,1.733,1
.float -.664,3.168,1.609,1, -2.055,2.403,2.015,1
.float -.923,3.236,1.792,1, -2.419,2.518,2.222,1
.float -1.178,3.344,1.898,1, -2.907,2.695,2.363,1
.float -1.406,3.444,1.96,1, -3.269,3.058,2.458,1
.float -1.548,3.565,1.999,1, -3.488,3.564,2.483,1
.float -1.648,3.687,1.994,1, -3.554,4.058,2.367,1
.float -1.69,3.73,1.98,1, -3.338,4.538,2.258,1
farFan:
.float .276,2.714,.475,1, -.329,2.26,.745,1
.float -.016,3.013,.722,1, -.945,2.41,1.113,1
.float -.314,3.348,.958,1, -1.376,2.754,1.363,1
.float -.698,3.541,1.168,1, -1.919,3.093,1.625,1
.float -.884,3.80,1.428,1, -2.335,3.458,1.862,1
.float -1.001,4.035,1.665,1, -2.596,3.912,2.006,1
.float -1.042,4.261,1.851,1, -2.645,4.468,2.138,1
.float -1.013,4.468,1.990,1, -2.431,5.143,2.274,1
.float -.898,4.632,2.129,1, -1.942,5.671,2.408,1
.float -.741,4.752,2.208,1, -1.146,5.884,2.545,1
.float -.534,4.791,2.265,1, -.325,5.941,2.588,1

.text
.p2align 2
val wingU
val spread
val fWidth
val fStack
val fBulge
loc wingTangent
loc wingBase
loc wingEnd
loc shaft
loc chord
loc lengthwise

wings:
    sav
    push
    mov w19,#2
Lside:
    mov w20,#0
Llayer:
    mov w21,#21
    sub w21,w21,w20,lsl #1
    mov w22,w21
Lindex:
    scvtf s0,w22
    scvtf s1,w21
    fdiv s0,s0,s1
    st s0,wingU
    bl interpolate
    bl blade
    subs w22,w22,#1
    b.ge Lindex
    add w20,w20,#1
    cmp w20,#4
    b.lt Llayer
    bl shoulder
    scale 1,1,-1
    subs w19,w19,#1
    b.ne Lside
    pop
    done

// Evaluate both rails. Outer feathers open slightly later and flutter more.
interpolate:
    sav
    fmov s1,#10.
    fmul s1,s0,s1
    fcvtms w10,s1
    mov w11,#9
    cmp w10,#9
    csel w10,w10,w11,lo
    scvtf s2,w10
    fsub s1,s1,s2
    ld s2,unfurl
    ld s3,extension
    fsub s3,s3,s2
    fmadd s2,s3,s0,s2
    st s2,spread
    addr x11,tucked
    addr x12,nearFan
    addr x13,farFan
    cmp w19,#2
    csel x12,x12,x13,eq
    add x11,x11,x10,lsl #5
    add x12,x12,x10,lsl #5
    ldp q3,q4,[x11]
    ldp q5,q6,[x11,#32]
    fsub v5.4s,v5.4s,v3.4s
    fsub v6.4s,v6.4s,v4.4s
    fmla v3.4s,v5.4s,v1.s[0]
    fmla v4.4s,v6.4s,v1.s[0]
    ldp q16,q17,[x12]
    ldp q18,q19,[x12,#32]
    fsub v18.4s,v18.4s,v16.4s
    fsub v19.4s,v19.4s,v17.4s
    fsub v20.4s,v18.4s,v5.4s
    fmla v5.4s,v20.4s,v2.s[0]
    st q5,wingTangent
    fmla v16.4s,v18.4s,v1.s[0]
    fmla v17.4s,v19.4s,v1.s[0]
    fsub v16.4s,v16.4s,v3.4s
    fsub v17.4s,v17.4s,v4.4s
    fmla v3.4s,v16.4s,v2.s[0]
    fmla v4.4s,v17.4s,v2.s[0]
    ld s5,timecode
    f s6,9.62
    f s7,-4.73
    fmul s5,s5,s6
    fmadd s0,s0,s7,s5
    cmp w19,#2
    b.eq 1f
    fmov s1,#2.5
    fadd s0,s0,s1
1:  bl trig
    ld s1,wingU
    ld s5,spread
    ld s6,gust
    f s7,.012
    f s16,.162
    f s17,.051
    fmadd s7,s5,s16,s7
    fmadd s7,s6,s17,s7
    fmul s7,s7,s1
    fmul s7,s7,s0
    vec 16,0,1,-.25,0
    fmla v4.4s,v16.4s,v7.s[0]
    vec 16,0,.57,-.14,0
    fmla v3.4s,v16.4s,v7.s[0]
    st q3,wingBase
    st q4,wingEnd
    done

// Each row of coverts is shorter and sits clear of the one beneath.
.data
.p2align 4
course:
.float 1,.104,.041,.122
.float .717,.109,.103,.122
.float .492,.102,.154,.101
.float .285,.093,.194,.069
.text
.p2align 2
blade:
    sav
    addr x10,course
    add x10,x10,x20,lsl #4
    ldp s0,s1,[x10]
    ldp s2,s3,[x10,#8]
    ld s4,spread
    f s5,.075
    fmadd s1,s5,s4,s1
    f s5,.16
    fmsub s2,s5,s4,s2
    // Reduce stack compression on inner rows.
    scvtf s6,w20
    f s7,.031
    fmul s7,s7,s6
    fmadd s2,s7,s4,s2
    f s7,.058
    fmsub s3,s7,s4,s3
    cbnz w20,2f
    cmp w22,#11
    b.lt 2f
    f s7,.132
    fmul s7,s7,s4
    fmsub s1,s7,s1,s1
2:  st s1,fWidth
    st s2,fStack
    st s3,fBulge
    fmov s4,s0
    scvtf s0,w22
    f s1,2.69
    fmadd s0,s0,s1,s6
    bl trig
    f s1,.018
    fmadd s4,s0,s1,s4
    ld q16,wingBase
    ld q17,wingEnd
    fsub v17.4s,v17.4s,v16.4s
    fmul v17.4s,v17.4s,v4.s[0]
    st q17,lengthwise
    ld s2,fStack
    vec 3,0,0,1,0
    fmla v16.4s,v3.4s,v2.s[0]
    st q16,shaft
    // Width and twist of the rachis in the fan.
    rev64 v16.4s,v17.4s
    dup s18,v16.s[1]
    fneg s18,s18
    mov v16.s[1],v18.s[0]
    f s18,.254
    mov v16.s[2],v18.s[0]
    mov v16.s[3],wzr
    bl normalize
    ld s18,fWidth
    fmul v16.4s,v16.4s,v18.s[0]
    st q16,chord
    begin 12
    ld q16,shaft
    ld q17,lengthwise
    ld q18,chord
    ld s19,fBulge
    vec 20,0,0,1,0
    vec 21,0,.031,0,0
    cbnz w20,Lshort
    cmp w22,#10
    b.lt Lshort
    pen .00,.21,.011,.71,0
    pen .09,.56,.018,.84,.34
    pen .20,.76,.022,.855,.64
    pen .33,.89,.026,.91,.881
    pen .48,1,.027,.94,1
    pen .62,.99,.025,.99,.94
    pen .74,.847,.023,1.045,.79
    pen .855,.598,.019,1.065,.52
    pen .947,.305,.012,1.11,.241
    pen .993,.104,.007,1.15,.035
    pen 1,.002,.001,1.17,0
    addr x4,ink
    addr x10,midnight
    tst w22,#1
    csel x4,x4,x10,eq
    cmp w22,#13
    b.ge LfeatherDraw
    addr x4,slate
    b LfeatherDraw
Lshort:
    pen .00,.27,.013,.66,0
    pen .095,.59,.029,.791,.34
    pen .211,.851,.039,.845,.647
    pen .341,.982,.043,.9,.895
    pen .509,1,.047,.93,1
    pen .663,.97,.046,.977,.896
    pen .804,.885,.038,1,.63
    pen .895,.692,.03,1.02,.375
    pen .965,.411,.019,1.04,.135
    pen .992,.224,.012,1.05,.041
    pen 1,.009,.003,1.03,0
    addr x4,pearl
    cmp w20,#0
    b.ne LnotLower
    addr x4,ash
    b LfeatherDraw
LnotLower:
    cmp w20,#2
    b.lt LfeatherDraw
    addr x4,milk
    addr x10,ivory
    tst w22,#1
    csel x4,x4,x10,eq
LfeatherDraw:
    mov w5,#0
    bl submit
    cbnz w20,1f
    cmp w22,#10
    b.lt 1f
    bl rachis
1:  done

mat shaftDark,0x3e4056,.03,.12,.25,.01,1,.018
.macro spine t,w,h,b
    f s3,\t
    f s4,\w
    f s5,\h
    f s6,\b
    mov v0.16b,v16.16b
    fmla v0.4s,v17.4s,v3.s[0]
    fmla v0.4s,v21.4s,v6.s[0]
    fmadd s5,s6,s19,s5
    fmla v0.4s,v20.4s,v5.s[0]
    fmul v1.4s,v18.4s,v4.s[0]
    fmul v2.4s,v20.4s,v4.s[0]
    f s7,.065
    fmul v2.4s,v2.4s,v7.s[0]
    bl ring
.endm
rachis:
    sav
    begin 6
    ld q16,shaft
    ld q17,lengthwise
    ld q18,chord
    ld s19,fBulge
    vec 20,0,0,1,0
    vec 21,0,.031,0,0
    spine .33,.046,.026,.881
    spine .48,.039,.027,1
    spine .62,.036,.025,.94
    spine .74,.031,.023,.79
    spine .855,.024,.019,.52
    spine .947,.019,.012,.241
    spine .993,.003,.007,.035
    draw shaftDark
    done

shoulder:
    sav
    // Rounded muscle above the shoulder and articulated leading edge.
    ball ivory,.075,2.617,.562,.301,.243,.158,36
    begin 16
    mov w22,#0
Lspar:
    scvtf s0,w22
    fmov s1,#20.
    fdiv s0,s0,s1
    st s0,wingU
    bl interpolate
    ld q17,wingTangent
    rev64 v16.4s,v17.4s
    fneg s18,s17
    mov v16.s[1],v18.s[0]
    mov v16.s[2],wzr
    mov v16.s[3],wzr
    bl normalize
    ld q0,wingBase
    ld s3,wingU
    ld s4,spread
    f s5,.152
    f s6,.074
    fmsub s5,s3,s6,s5
    f s6,.091
    fmsub s6,s4,s6,s6
    vec 7,0,.035,.144,0
    f s16,.69
    fmov s17,#1.
    fmsub s17,s4,s16,s17
    fmla v0.4s,v7.4s,v17.s[0]
    cmp w19,#2
    b.eq 1f
    vec 7,0,0,-.132,0
    fmla v0.4s,v7.4s,v4.s[0]
1:  mov v1.16b,v16.16b
    vec 2,0,0,1,0
    fmul v1.4s,v1.4s,v5.s[0]
    fadd s5,s5,s6
    f s6,.103
    fmadd s5,s6,s4,s5
    fmul v2.4s,v2.4s,v5.s[0]
    bl ring
    add w22,w22,#1
    cmp w22,#20
    b.le Lspar
    draw ivory
    // Proximal coverts wrap the leading edge.
    feather milk,.31,2.617,.604,.731,.31,.354,.082,.072
    feather ivory,.326,2.714,.615,.806,.29,.331,.089,.071
    feather ivory,.258,2.812,.654,.866,.29,.316,.088,.069
    feather milk,.16,2.858,.685,.856,.28,.288,.087,.064
    done
