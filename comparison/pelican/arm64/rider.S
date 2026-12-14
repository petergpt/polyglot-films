#include "atelier.inc"

.data
.p2align 4
camera:
eye:    .float 3.5,2.49,9,0
focus:  .float .18,2.29,0,0
key:    .float .76,.53,-.349,0
sun:    .float .71,.52,.31,0
sky:    .float .909,.967,1.08,0
bounce: .float .294,.211,.251,0
fog:    .float 247,195,152,0
lens:   .float 5,9,13,0
grade:  .float .72,.18,.182,0

.text
.p2align 2
val timecode
.globl _shot
_shot:
    sav
    stp x19,x20,[sp,#-16]!
    stp x21,x22,[sp,#-16]!
    stp x23,x24,[sp,#-16]!
    stp x25,x26,[sp,#-16]!
    stp x27,x28,[sp,#-16]!
    st s0,timecode
    bl initAtelier
    bl timing
    addr x0,camera
    bl _setup
    bl coast
    bl scene
    ldp x27,x28,[sp],#16
    ldp x25,x26,[sp],#16
    ldp x23,x24,[sp],#16
    ldp x21,x22,[sp],#16
    ldp x19,x20,[sp],#16
    done

#include "motion.inc"
#include "coast.inc"
#include "breaker.inc"
#include "bicycle.inc"
#include "plumage.inc"
#include "legs.inc"
#include "silk.inc"
#include "face.inc"

// Roll both wheels about their line of contact. The first shove is toward
// the lens. Counterbalance arrives a fraction later as the feathers spread.
val counter
scene:
    sav
    push
    delta counter,3.26,3.63,3.78,4.46
    ld s0,cadence
    f s1,.012
    fmul s0,s0,s1
    ld s1,gust
    f s2,.062
    fmadd s0,s1,s2,s0
    ld s1,counter
    f s2,.048
    fmsub s0,s1,s2,s0
    bl turnx
    bl bicycle
    bl pelican
    pop
    done
