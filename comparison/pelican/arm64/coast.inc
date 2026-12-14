// Sky bands, silver sea and ochre paving.
val solarX
val solarY
val savedSun
val surfZ
val brightness
val rowBase
mat highFog,0xd7af9a,0,0,0,1,1,.012,1
mat ridge,0xb39b98,0,0,0,1,1,.012,1
mat islet,0x788892,0,0,0,1,1,.012,1
mat pine,0x4b6870,0,0,0,1,1,.012,1
mat terrace,0xc89168,0,0,0,1,1,.012,1
mat shell,0xf6d69b,0,0,0,1,1,.012,1
mat chalk,0xffe8bf,0,0,0,1,1,.012,1
mat gull,0x546470,0,0,0,1,1,.01,1
mat cloudA,0xffead5,0,0,0,1,.68,.003,1
mat cloudB,0xffcfad,0,0,0,1,.53,.003,1
mat aqua,0x217d88,0,0,0,1,1,.044,1
mat deep,0x427e8b,0,0,0,1,1,.041,1
mat foam,0x9bd9cb,0,0,0,1,.77,.034,1
mat foamWhite,0xffedc0,0,0,0,1,.88,.018,1
mat sunbeam,0xffc879,0,0,0,1,.59,.017,1
mat champagne,0xfffbe0,0,0,0,1.23,.91,.018,1
mat sand,0xcf9474,0,.12,.11,.03,1,.046,4
mat sand2,0xbb775b,0,.10,.11,.025,1,.043,4
mat pavestone,0xd99f78,0,.11,.11,.03,1,.048,4
mat shadowM,0x965e48,0,.03,.15,.09,1,.035,4
mat wall,0xd29c72,0,.11,.11,.04,1,.041,4
mat wallHi,0xffd295,0,.11,.12,.052,1,.045,4
mat terracotta,0xb66c51,0,.11,.11,.053,1,.04,4
mat tile,0x226871,.11,.16,.21,.051,1,.035,4

coast:
    sav
    band 0,.49,0xe5a77d,0xffc18f
    band .49,.60,0xffc18f,0xffdcad
    band .60,.765,0xffdcad,0xc9d7ca
    band .765,1,0xc9d7ca,0x5cacc3
    ld s1,yaw
    f s2,1.095
    f s3,.839
    fmadd s0,s1,s2,s3
    st s0,solarX
    ld s1,dolly
    f s2,.039
    f s3,.682
    fmsub s0,s1,s2,s3
    st s0,solarY
    sunspot 1.24,1,0xffb347,.40
    sunspot .65,1,0xffd27d,.67
    sunspot .294,1,0xffecb7,.77
    sunspot .113,1,0xfffbcc,.79
    sunspot .058,.095,0xffffea,1
    bl cirrus
    bl headlands
    bl sea
    bl glare
    bl sailboats
    bl lantern
    bl birds
    f s0,.00191
    bl _resolve
    sunspot .45,1,0xffd87a,.27
    sunspot .157,1,0xfff2b6,.30
    bl breaker
    f s0,.00133
    bl _resolve
    ld s1,solarY
    st s1,savedSun
    f s1,.416
    st s1,solarY
    sunspot .263,1,0xffb258,.175
    sunspot .162,1,0xffce79,.17
    ld s1,savedSun
    st s1,solarY
    bl promenade
    done

walk:
    ld s1,travel
    fneg s1,s1
    movi v0.4s,#0
    mov v0.s[0],v1.s[0]
    b slide
cirrus:
    sav
    push
    bl walk
    mov w19,#80
Lcloud:
    random w19,71
    f s1,265
    f s2,-149
    fmadd s16,s0,s1,s2
    random w19,1092
    f s1,11
    f s2,5.4
    fmadd s17,s0,s1,s2
    random w19,227
    f s1,8
    f s2,1.9
    fmadd s18,s0,s1,s2
    random w19,343
    f s1,.46
    f s2,.045
    fmadd s19,s0,s1,s2
    vec 0,0,0,-117
    mov v0.s[0],v16.s[0]
    mov v0.s[1],v17.s[0]
    vec 1,1,1,.4,0
    mov v1.s[0],v18.s[0]
    mov v1.s[1],v19.s[0]
    mov w14,#10
    addr x4,cloudA
    addr x10,cloudB
    tst w19,#1
    csel x4,x4,x10,eq
    bl oval
    subs w19,w19,#1
    b.ge Lcloud
    pop
    done

headlands:
    sav
    push
    bl walk
    move -168,0,-102
    mov w19,#3
Lcrest:
    begin 1
    mov w20,#0
Lridge:
    scvtf s16,w20
    f s1,1.13
    fmul s16,s16,s1
    f s1,.0701
    scvtf s2,w19
    fmadd s0,s16,s1,s2
    bl trig
    f s1,3.8
    f s2,1.9
    fmadd s17,s0,s1,s2
    f s1,.193
    scvtf s2,w19
    fneg s2,s2
    fmadd s0,s16,s1,s2
    bl trig
    f s1,1.7
    fmadd s17,s0,s1,s17
    f s1,.47
    fmul s0,s16,s1
    bl trig
    f s1,.41
    fmadd s17,s0,s1,s17
    random w20,397
    f s1,.41
    fmadd s17,s0,s1,s17
    scvtf s1,w19
    f s2,.978
    fmadd s17,s1,s2,s17
    vec 0,0,0,0,.96
    mov v0.s[0],v16.s[0]
    mov v0.s[1],v17.s[0]
    str q0,[x27],#16
    vec 0,0,-2,0,1.18
    mov v0.s[0],v16.s[0]
    str q0,[x27],#16
    add w20,w20,#1
    cmp w20,#256
    b.le Lridge
    addr x4,highFog
    addr x10,ridge
    cmp w19,#3
    csel x4,x4,x10,eq
    mov w5,#1
    bl submit
    move 6,-1.4,19
    subs w19,w19,#1
    b.gt Lcrest
    pop
    done

// Perspective sea surface. Heights are continuous in world space. Ripples
// tighten with distance. Large facets take a palette of turquoise values.
sea:
    sav
    push
    bl walk
    begin 112
    mov w19,#0
LseaRow:
    scvtf s1,w19
    fmov s2,#.5
    f s3,.0059
    fmadd s2,s1,s3,s2
    f s3,-2.84
    fmsub s16,s2,s1,s3
    st s16,surfZ
    f s2,3.7
    ld s3,timecode
    fmadd s0,s16,s2,s3
    bl trig
    f s2,.113
    f s3,-.337
    fmadd s17,s0,s2,s3
    st s17,rowBase
    f s2,.183
    f s3,.853
    fmadd s17,s1,s2,s3
    st s17,brightness
    mov w20,#0
LseaCol:
    scvtf s16,w20
    f s1,2.25
    f s2,-131
    fmadd s16,s16,s1,s2
    f s1,1.47
    ld s2,timecode
    fmadd s0,s16,s1,s2
    ld s2,surfZ
    f s1,4.7
    fmadd s0,s2,s1,s0
    bl trig
    ld s2,rowBase
    f s3,.065
    fmadd s17,s0,s3,s2
    ld s2,brightness
    f s3,.11
    fmadd s18,s1,s3,s2
    madd w8,w19,w20,w20
    bl noise
    f s1,.146
    fmadd s18,s0,s1,s18
    vec 0,0,0,0
    mov v0.s[0],v16.s[0]
    mov v0.s[1],v17.s[0]
    ld s1,surfZ
    mov v0.s[2],v1.s[0]
    mov v0.s[3],v18.s[0]
    str q0,[x27],#16
    add w20,w20,#1
    cmp w20,#112
    b.le LseaCol
    add w19,w19,#1
    cmp w19,#141
    b.le LseaRow
    draw aqua,1
    pop
    bl ripples
    done

ripples:
    sav
    mov w19,#1840
Lglints:
    random w19,1387
    fmul s0,s0,s0
    f s1,-60
    f s2,-3.68
    fmadd s16,s0,s1,s2
    random w19,903
    f s1,118
    f s2,-44
    fmadd s17,s0,s1,s2
    ld s1,travel
    fsub s17,s17,s1
    f s1,10.
    fsub s18,s1,s16
    // Reject candidates outside the traversed field of view.
    ld s1,yaw
    fmadd s2,s18,s1,s17
    fabs s2,s2
    f s3,.57
    fmul s3,s3,s18
    fcmp s2,s3
    b.gt LskipGlint
    random w19,337
    f s1,.74
    f s2,.047
    fmadd s19,s0,s1,s2
    ld s0,timecode
    f s1,3.7
    scvtf s2,w19
    fmadd s0,s0,s1,s2
    bl trig
    f s2,.074
    f s3,-.214
    fmadd s21,s0,s2,s3
    f s2,.63
    f s3,.86
    fmadd s20,s1,s2,s3
    fmul s19,s19,s20
    vec 0,0,0,0
    mov v0.s[0],v17.s[0]
    mov v0.s[1],v21.s[0]
    mov v0.s[2],v16.s[0]
    vec 1,0,.026,.051,0
    mov v1.s[0],v19.s[0]
    mov w14,#6
    addr x4,foam
    addr x10,deep
    tst w19,#1
    csel x4,x4,x10,eq
    f s2,.319
    fmsub s2,s2,s18,s17
    fabs s2,s2
    f s3,.111
    fmul s3,s3,s18
    fcmp s2,s3
    b.ge 1f
    addr x4,champagne
    addr x10,sunbeam
    tst w19,#1
    csel x4,x4,x10,eq
1:  bl oval
LskipGlint:
    subs w19,w19,#1
    b.ge Lglints
    done

sailboats:
    sav
    push
    bl walk
    move -23,-.19,-35
    scale -1.24,.99,1.12
    bl yacht
    pop
    push
    bl walk
    move -2,-.18,-27
    scale .73,.86,.73
    bl yacht
    pop
    push
    bl walk
    move 16,-.19,-49
    scale -1.10,.962,1.10
    bl yacht
    pop
    push
    bl walk
    move 36.2,-.22,-26
    scale .96,.93,1.01
    bl yacht
    pop
    push
    bl walk
    move 42,-.24,-47
    scale -.79,.89,.89
    bl yacht
    pop
    push
    bl walk
    move 61,-.18,-28
    scale -.84,.83,.91
    bl yacht
    pop
    done
yacht:
    sav
    wave 2.35,.12
    f s1,.054
    fmul s0,s0,s1
    bl turnz
    rod pine,0,0,0,0,2.96,0,.035,.023
    ball pine,-.04,.046,0,1.24,.232,.274,16
    ball shell,-.04,.189,0,1.31,.111,.29,16
    ball terrace,-.213,.235,0,.468,.162,.205,16
    ball champagne,1.32,.012,.057,.789,.034,.266,12
    ball foam,-.515,.013,.103,1.51,.062,.361,12
    rod terrace,0,2.88,0,-.341,2.913,0,.058,.012,8
    begin 10
    loftY -.697,.393,0,.652,.101
    loftY -.573,.734,0,.532,.154
    loftY -.324,1.64,0,.263,.114
    loftY -.064,2.919,0,.011,.015
    draw chalk
    begin 10
    loftY .604,.448,0,.491,.081
    loftY .391,1.213,0,.298,.097
    loftY .062,2.52,0,.017,.025
    draw shell
    done

birds:
    sav
    push
    bl walk
    move -11.42,6.3,-22
    mov w19,#8
Lbirds:
    push
    scvtf s1,w19
    f s2,8.33
    fmul s1,s2,s1
    ld s2,timecode
    f s3,-2.4
    fmadd s16,s3,s2,s1
    random w19,2483
    f s1,2.41
    fmul s17,s0,s1
    vec 0,0,0,0
    mov v0.s[0],v16.s[0]
    mov v0.s[1],v17.s[0]
    bl slide
    mov w20,#2
Lgull:
    push
    scvtf s1,w19
    f s2,4.9
    ld s3,timecode
    fmadd s0,s3,s2,s1
    bl trig
    f s1,.56
    fmul s0,s0,s1
    bl turnz
    begin 6
    loftX 0,0,0,.024,.04
    loftX .133,.11,0,.035,.07
    loftX .245,.143,0,.029,.05
    loftX .444,.079,0,.002,.001
    draw gull
    pop
    scale -1,1,1
    subs w20,w20,#1
    b.ne Lgull
    pop
    subs w19,w19,#1
    b.ge Lbirds
    pop
    done

promenade:
    sav
    // Assemble only the visible repeating run of granite blocks.
    push
    ld s0,travel
    f s1,2.36
    fdiv s2,s0,s1
    frintm s2,s2
    fmsub s0,s2,s1,s0
    fneg s0,s0
    f s1,11.8
    fsub s0,s0,s1
    bl slide
    mov w19,#11
Lwalls:
    box wall,0,.16,-2.67,1.18,.235,.278
    box tile,0,.338,-2.39,1.18,.062,.02
    box terracotta,0,.418,-2.672,1.18,.024,.314
    box wallHi,0,.496,-2.671,1.173,.068,.337
    move 2.36,0,0
    subs w19,w19,#1
    b.gt Lwalls
    pop
    // Long seams and tessellated flagstones.
    box shadowM,0,-.111,.12,14,.089,3.12
    push
    ld s0,travel
    f s1,2.83
    fdiv s2,s0,s1
    frintm s2,s2
    fmsub s0,s2,s1,s0
    fneg s0,s0
    f s1,14.15
    fsub s0,s0,s1
    bl slide
    mov w19,#12
Lpaving:
    box sand,0,-.068,-1.874,1.408,.068,.55
    box pavestone,1.415,-.068,-.761,1.408,.068,.556
    box sand,.14,-.068,.406,1.408,.068,.598
    box sand2,1.04,-.068,1.563,1.408,.068,.552
    box pavestone,.04,-.068,2.673,1.408,.068,.55
    move 2.83,0,0
    subs w19,w19,#1
    b.gt Lpaving
    pop
    done

mat copperWater,0xffaf68,0,0,0,1,.29,.01,1
mat whiteWater,0xfffdcf,0,0,0,1,.85,.004,1
mat amberWater,0xffd786,0,0,0,1,.61,.008,1

// A broken column of sunlight under the horizon.
glare:
    sav
    ld s0,yaw
    f s1,.393
    fcmp s0,s1
    b.gt LnoGlare
    mov w19,#465
Lglare:
    random w19,2489
    fmul s0,s0,s0
    f s1,-58
    f s2,-4.51
    fmadd s16,s0,s1,s2
    random w19,1894
    fmov s1,#2.
    fmov s2,#-1.
    fmadd s17,s0,s1,s2
    fmul s1,s17,s17
    fmul s1,s1,s17
    f s2,.141
    f s3,.313
    fmadd s1,s1,s2,s3
    f s2,10
    fsub s2,s2,s16
    fmul s18,s2,s1
    ld s0,timecode
    scvtf s1,w19
    f s2,4.33
    fmadd s0,s0,s2,s1
    bl trig
    f s2,.345
    fmadd s18,s1,s2,s18
    f s2,.073
    f s3,-.092
    fmadd s19,s0,s2,s3
    f s2,.42
    f s3,.711
    fmadd s20,s1,s2,s3
    random w19,337
    fmul s20,s20,s0
    vec 0,0,0,0
    mov v0.s[0],v18.s[0]
    mov v0.s[1],v19.s[0]
    mov v0.s[2],v16.s[0]
    vec 1,0,.028,.069,0
    mov v1.s[0],v20.s[0]
    mov w14,#8
    addr x4,copperWater
    fabs s17,s17
    f s3,.747
    fcmp s17,s3
    b.gt 1f
    addr x4,amberWater
    f s3,.434
    fcmp s17,s3
    b.gt 1f
    addr x4,whiteWater
1:  bl oval
    subs w19,w19,#1
    b.ge Lglare
LnoGlare:
    done

// Old harbour mark, just west of the camera crossing.
mat granite,0x706e79,0,0,0,1,1,.03,1
mat reef,0x475764,0,0,0,1,1,.02,1
mat clay,0xb7493d,0,0,0,1,1,.017,1
mat coralWall,0xefad7c,0,0,0,1,1,.011,1
mat towerWhite,0xffdaa2,0,.02,.17,.267,1,.021,2
mat towerRed,0xb52929,0,.03,.21,.247,1,.019,2
lantern:
    sav
    push
    bl walk
    move 3,-.327,-22
    scale .903,.891,.903
    ball granite,.29,.046,0,4.11,.566,1.68,24
    ball reef,-.641,.228,.567,2.484,.639,1.711,24
    ball islet,1.91,.212,1.393,1.471,.388,.713,16
    ball pine,-.612,.66,.218,2.788,.397,1.183,16
    ball reef,-2.628,.394,.393,1.215,.412,.817,16
    ball granite,-3.914,.124,.914,.881,.254,.717,16
    ball foamWhite,-3.18,.065,1.29,1.891,.095,.478,16
    ball foam,1.181,.07,1.42,2.381,.181,.969,16
    box coralWall,-.91,1.25,0,.861,.405,.475
    rod clay,-1.831,1.598,0,-.201,1.598,0,.431,.431,4
    box reef,-1.287,1.226,.481,.108,.266,.037
    box shell,-1.004,1.343,.481,.089,.137,.023
    box pine,-.607,1.343,.481,.089,.137,.019
    rod towerWhite,.284,.597,0,.284,2.247,0,.633,.473,20
    rod towerRed,.284,2.236,0,.284,2.776,0,.476,.421,20
    rod towerWhite,.284,2.771,0,.284,3.474,0,.423,.342,20
    rod reef,.284,3.421,0,.284,3.536,0,.559,.524,20
    rod shell,.284,3.537,0,.284,3.887,0,.294,.293,16
    rod clay,.284,3.882,0,.284,4.161,0,.422,.018,18
    rod reef,.284,4.132,0,.284,4.428,0,.039,.017,8
    rod reef,.014,3.469,.067,.014,3.916,.067,.037,.038,8
    rod reef,.557,3.469,.067,.557,3.916,.067,.037,.038,8
    box reef,.245,1.292,.565,.113,.233,.033
    box reef,.245,2.946,.407,.076,.112,.022
    ball glint,.367,3.717,.239,.18,.148,.11,12
    ball pine,-2.21,1.387,0,.194,1.092,.234,12
    ball pine,-2.56,1.142,0,.21,.757,.221,12
    ball pine,-2.92,.885,0,.208,.537,.193,12
    ball pine,1.323,1.102,0,.191,.684,.191,12
    pop
    done
