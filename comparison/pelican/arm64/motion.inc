val crank
val wheel
val travel
val cadence
val gust
val unfurl
val proud
val lean
val bounceY
val yaw
val dolly
val flutter
val alarm
val extension
.macro ease a,b
    ld s0,timecode
    f s1,\a
    f s2,\b
    bl smooth
.endm
.macro wave f1,f2
    ld s0,timecode
    f s1,\f1
    f s2,\f2
    fmadd s0,s0,s1,s2
    bl trig
.endm
.macro delta name,a,b,c,d
    ease \a,\b
    fmov s16,s0
    ease \c,\d
    fsub s16,s16,s0
    st s16,\name
.endm
smooth:
    fsub s0,s0,s1
    fsub s2,s2,s1
    fdiv s0,s0,s2
    fmov s1,#1.
    fmov s2,#3.
    fmov s3,wzr
    fmax s0,s0,s3
    fmin s0,s0,s1
    fsub s2,s2,s0
    fsub s2,s2,s0
    fmul s0,s0,s0
    fmul s0,s0,s2
    ret

timing:
    sav
    delta gust,2.92,3.27,3.42,4.0
    delta alarm,2.95,3.20,3.39,4.45
    delta unfurl,3.0,3.54,4.24,5.06
    delta extension,3.15,3.70,4.36,5.18
    delta dolly,2.53,3.66,4.31,5.51
    ease 4.59,5.38
    st s0,proud
    wave 10.9,-.7
    ld s16,timecode
    f s17,-5.65
    f s18,-.42
    fmadd s16,s16,s17,s18
    f s17,.047
    fmadd s16,s0,s17,s16
    st s16,crank
    fadd s17,s16,s16
    st s17,wheel
    f s18,-.715
    fmul s18,s17,s18
    st s18,travel
    fmov s0,s16
    bl trig
    st s0,cadence
    f s17,.022
    fmul s17,s17,s0
    st s17,lean
    fadd s0,s16,s16
    bl trig
    f s17,.021
    fmul s17,s17,s1
    ld s18,gust
    f s19,.058
    fmsub s17,s18,s19,s17
    st s17,bounceY
    wave 16.1,1.22
    st s0,flutter
    // Truck from a front three-quarter view to a profile.
    ease -.58,3.78
    f s16,.45
    f s17,.475
    fmsub s0,s0,s16,s17
    ld s18,unfurl
    f s19,.056
    fmadd s0,s18,s19,s0
    st s0,yaw
    bl trig
    f s2,9.95
    ld s3,dolly
    f s4,1.3
    fmadd s2,s3,s4,s2
    fmul s0,s0,s2
    fmul s1,s1,s2
    f s4,.215
    f s5,.42
    fmsub s4,s5,s3,s4
    f s5,2.264
    f s6,.418
    fmadd s5,s6,s3,s5
    movi v7.4s,#0
    mov v7.s[0],v4.s[0]
    mov v7.s[1],v5.s[0]
    st q7,focus
    fadd s0,s0,s4
    f s6,2.42
    f s7,.145
    fmadd s6,s7,s3,s6
    mov v0.s[1],v6.s[0]
    mov v0.s[2],v1.s[0]
    st q0,eye
    f s4,5.11
    f s5,.94
    fmadd s4,s3,s5,s4
    st s4,lens
    done
