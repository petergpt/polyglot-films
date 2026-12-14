// Equal-link knee construction. Ankles stay locked onto opposing platforms.
loc ankle
loc knee
loc hip
legs:
    sav
    push
    mov w19,#2
Llegs:
    ld s0,crank
    cmp w19,#2
    b.eq 1f
    f s1,3.14159265359
    fadd s0,s0,s1
1:  bl trig
    f s2,.372
    f s3,-.193
    f s4,.863
    fmadd s3,s1,s2,s3
    fmadd s4,s0,s2,s4
    vec 5,0,0,.386
    mov v5.s[0],v3.s[0]
    mov v5.s[1],v4.s[0]
    st q5,ankle
    vec 6,-.417,1.925,.386
    st q6,hip
    fsub v7.4s,v5.4s,v6.4s
    fmul v16.4s,v7.4s,v7.4s
    faddp s16,v16.2s
    f s17,.623
    fdiv s17,s17,s16
    fmov s18,#.25
    fsub s17,s17,s18
    fmov s18,wzr
    fmax s17,s17,s18
    fsqrt s17,s17
    fadd v5.4s,v5.4s,v6.4s
    fmov s18,#.5
    fmul v5.4s,v5.4s,v18.s[0]
    rev64 v7.4s,v7.4s
    fneg s16,s7
    mov v7.s[0],v16.s[0]
    fmla v5.4s,v7.4s,v17.s[0]
    st q5,knee
    // Rounded haunch with overlapping vanes along the leading seam.
    push
    ld q0,hip
    bl slide
    ld q0,hip
    ld q1,knee
    fsub v2.4s,v1.4s,v0.4s
    fmov s1,s2
    dup s0,v2.s[1]
    bl _atan2f
    bl turnz
    begin 28
    loftX -.144,.03,0,.051,.057,.86
    loftX -.078,.031,0,.186,.176,.9
    loftX .058,.021,0,.242,.209,.93
    loftX .23,.018,0,.247,.213,.97
    loftX .391,.01,0,.213,.18,.99
    loftX .542,.005,0,.18,.153,1
    loftX .681,0,0,.147,.136,1
    loftX .773,-.002,0,.126,.117,1
    loftX .824,-.007,0,.109,.102,.99
    loftX .862,-.011,0,.078,.082,.96
    loftX .884,-.012,0,.042,.053,.94
    loftX .891,-.014,0,.008,.014,.9
    draw pearl
    push
    rz 3.14159265
    feather ivory,-.201,-.136,.131,.021,.007,.361,.062,.04
    feather milk,-.215,-.071,.17,-.056,-.036,.411,.071,.041
    feather pearl,-.223,-.008,.186,-.128,-.041,.443,.069,.038
    feather ivory,-.198,.046,.183,-.17,-.038,.408,.072,.042
    feather milk,-.162,.092,.15,-.224,-.011,.382,.077,.05
    pop
    pop
    ld q0,knee
    ld q1,ankle
    f s2,.072
    f s3,.051
    mov w14,#16
    addr x4,melon
    bl cylinder
    // Scaly annuli across the ankle.
    mov w20,#5
LankleBands:
    ld q0,ankle
    ld q1,knee
    fsub v1.4s,v1.4s,v0.4s
    scvtf s2,w20
    f s3,.043
    fmul s2,s2,s3
    fmla v0.4s,v1.4s,v2.s[0]
    f s2,.014
    fmul v1.4s,v1.4s,v2.s[0]
    fadd v1.4s,v1.4s,v0.4s
    f s2,.056
    fmov s3,s2
    mov w14,#14
    addr x4,apricot
    bl cylinder
    subs w20,w20,#1
    b.ne LankleBands
    push
    ld q0,ankle
    bl slide
    ball marmalade,0,-.013,0,.082,.086,.071,16
    // Webbing with scalloped leading edge and four long, fleshy toes.
    begin 22
    loftX -.066,-.056,0,.035,.041
    loftX -.034,-.069,0,.051,.065
    loftX .014,-.076,0,.046,.078
    loftX .1,-.082,0,.035,.111
    loftX .18,-.091,0,.026,.145
    loftX .268,-.104,0,.026,.176
    loftX .315,-.122,0,.023,.164
    loftX .354,-.144,0,.019,.12
    loftX .376,-.158,0,.011,.061
    loftX .38,-.159,0,.004,.025
    draw persimmon
    rod marmalade,0,-.052,.005,.271,-.097,.16,.045,.036,12
    rod marmalade,.267,-.096,.16,.339,-.149,.173,.037,.025,12
    tiny marmalade,.269,-.096,.16,.037,.037,.035
    tiny apricot,.341,-.15,.173,.03,.024,.022
    rod melon,0,-.052,-.019,.29,-.09,-.144,.04,.033,12
    rod melon,.287,-.091,-.144,.362,-.143,-.166,.034,.022,12
    tiny melon,.289,-.092,-.144,.034,.034,.033
    tiny apricot,.362,-.144,-.166,.029,.022,.021
    rod apricot,0,-.049,0,.314,-.094,.057,.036,.032,12
    rod melon,.308,-.09,.057,.406,-.167,.069,.031,.024,12
    tiny apricot,.31,-.093,.057,.032,.032,.032
    tiny marmalade,.407,-.17,.069,.036,.026,.025
    rod melon,.05,-.059,-.016,.291,-.09,-.054,.034,.031,12
    rod marmalade,.287,-.091,-.054,.393,-.15,-.059,.033,.023,12
    tiny marmalade,.288,-.093,-.054,.034,.034,.034
    tiny apricot,.394,-.151,-.059,.035,.023,.023
    pop
    scale 1,1,-1
    subs w19,w19,#1
    b.ne Llegs
    pop
    done
