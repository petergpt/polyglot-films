// APPLE AARCH64 / ARMv8.5 NEON
// 4 simultaneous points on a curve, 4 independent grains or 4 pixels.
// v0    playhead. v1,v2   u,v. v3..v9   seeds. v10..v15 + v24,v25 local.
// v16..19 xyzw (w diameter at 1080p), v20..23 RGBE (linear RGB, auxiliary).
// v26..v31 temporary. One turn is 1.0 throughout. Save all callee-saved Ds.

.macro kernel name
  .text
  .p2align 4
  .globl _\name
_\name:
  sub sp,sp,#384
  stp d8,d9,[sp,#320]
  stp d10,d11,[sp,#336]
  stp d12,d13,[sp,#352]
  stp d14,d15,[sp,#368]
  ldr q1,[x0,#16]
Lloop\name:
  ldr q0,[x0]
  ldp q2,q3,[x0,#32]
  ldp q4,q5,[x0,#64]
  ldp q6,q7,[x0,#96]
  ldp q8,q9,[x0,#128]
  movi.4s v23,#0
.endm
.macro next name, field=0
  st4.4s {v16,v17,v18,v19},[x1],#64
  .if \field == 0
    st4.4s {v20,v21,v22,v23},[x2],#64
  .endif
  ldr q31,[x0,#160]
  fadd.4s v1,v1,v31
  subs w3,w3,#1
  b.ne Lloop\name
  ldp d8,d9,[sp,#320]
  ldp d10,d11,[sp,#336]
  ldp d12,d13,[sp,#352]
  ldp d14,d15,[sp,#368]
  add sp,sp,#384
  ret
.endm
.macro param d,i
  ldr q\d,[x0,#176+16*\i]
.endm
.macro storev i,r
  str q\r,[sp,#16*\i]
.endm
.macro loadv r,i
  ldr q\r,[sp,#16*\i]
.endm
// Non-encodable floats live in the image's deduplicated literal pool.
.macro li d,n
  .pushsection __TEXT,__literal4,4byte_literals
  .p2align 2
Lflt\@:
  .float \n
  .popsection
  adrp x13,Lflt\@@PAGE
  ldr s\d,[x13,Lflt\@@PAGEOFF]
  dup v\d\().4s,v\d\().s[0]
.endm
.macro zero d
  movi.4s v\d,#0
.endm
.macro one d
  fmov.4s v\d,#1.0
.endm
.macro copy d,a
  mov.16b v\d,v\a
.endm
.macro ab d,a
  fabs.4s v\d,v\a
.endm
.macro neg d,a
  fneg.4s v\d,v\a
.endm
.macro sum d,a,b
  fadd.4s v\d,v\a,v\b
.endm
.macro diff d,a,b
  fsub.4s v\d,v\a,v\b
.endm
.macro prod d,a,b
  fmul.4s v\d,v\a,v\b
.endm
.macro fma4 d,a,b
  fmla.4s v\d,v\a,v\b
.endm
.macro sq d,a
  fmul.4s v\d,v\a,v\a
.endm
.macro quart d,a
  sq \d,\a
  sq \d,\d
.endm
.macro scale d,a,n
  li 31,\n
  prod \d,\a,31
.endm
.macro plus d,a,n
  li 31,\n
  sum \d,\a,31
.endm
.macro mad d,a,n
  li 31,\n
  fma4 \d,\a,31
.endm
.macro affine d,a,m,b
  li 31,\b
  li 30,\m
  fma4 31,\a,30
  copy \d,31
.endm
.macro opp d,a
  one 31
  diff \d,31,\a
.endm
.macro root d,a
  fsqrt.4s v\d,v\a
.endm
.macro div4 d,a,b
  fdiv.4s v\d,v\a,v\b
.endm
.macro pos d,a
  zero 31
  fmax.4s v\d,v\a,v31
.endm
.macro sat d,a
  pos \d,\a
  one 31
  fmin.4s v\d,v\d,v31
.endm
.macro smooth d,a
  sat \d,\a
  sq 28,\d
  affine 29,\d,-2.0,3.0
  prod \d,28,29
.endm
.macro fract d,a
  frintm.4s v31,v\a
  diff \d,\a,31
.endm
// Fold the signed phase into a quarter turn. Odd minimax-style polynomial,
// with FMAs for the last bit where many filaments meet. v26..31 scratch.
.macro si d,a
  frintn.4s v26,v\a
  diff 26,\a,26
  ab 27,26
  fcmlt.4s v26,v26,#0
  fmov.4s v28,#0.25
  diff 27,27,28
  ab 27,27
  diff 27,28,27
  sq 28,27
  affine 29,28,39.86042,-76.46934
  li 30,81.59400
  fma4 30,29,28
  li 29,-41.34152
  fma4 29,30,28
  li 30,6.2831853
  fma4 30,29,28
  prod 30,30,27
  neg 29,30
  bsl.16b v26,v29,v30
  copy \d,26
.endm
.macro co d,a
  fmov.4s v30,#0.25
  sum 29,\a,30
  si \d,29
.endm
.macro sin1 d,a,m,b=0
  affine 29,\a,\m,\b
  si \d,29
.endm
.macro cos1 d,a,m,b=0
  affine 29,\a,\m,\b
  co \d,29
.endm
// e^(-0.693*x) for x in [0,126], using an integer exponent & cubic mantissa.
.macro fall d,a
  li 31,126.0
  fmin.4s v26,v\a,v31
  frintm.4s v27,v26
  diff 28,26,27
  fcvtzs.4s v26,v27
  movi.4s v27,#127
  sub.4s v26,v27,v26
  shl.4s v26,v26,#23
  affine 29,28,-0.039881,0.230744
  li 30,-0.690863
  fma4 30,29,28
  one 29
  fma4 29,30,28
  prod \d,26,29
.endm
.macro gauss d,a,k
  sq 29,\a
  scale 29,29,\k
  fall \d,29
.endm
.macro rgb a,r,g,b
  scale 20,\a,\r
  scale 21,\a,\g
  scale 22,\a,\b
.endm
.macro light a,r,g,b
  mad 20,\a,\r
  mad 21,\a,\g
  mad 22,\a,\b
.endm
.macro dim a
  prod 20,20,\a
  prod 21,21,\a
  prod 22,22,\a
.endm
.macro rot a,b,c,s
  prod 30,\a,\c
  fmls.4s v30,v\b,v\s
  prod \b,\b,\c
  fma4 \b,\a,\s
  copy \a,30
.endm
.macro spin a,b,phase
  si 24,\phase
  co 25,\phase
  rot \a,\b,25,24
.endm
// A plate has two camera keyframes, optical constants and an arbitrary
// sequence of independent geometry passes. kind 0 is thread, 1 grain, 2 sky.
.macro plate id
  .section __DATA_CONST,__const
  .p2align 3
  .globl _plate\id
_plate\id:
.endm
.macro pass fn,kind,rows,n,seed=0,a=0,b=0,c=0,d=0,e=0,f=0,g=0,h=0
  .quad _\fn
  .long \kind,\rows,\n,\seed
  .float \a,\b,\c,\d,\e,\f,\g,\h
  .quad 0
.endm
.macro finish
  .quad 0
  .space 56
  .text
.endm

// Surface pipeline. The grid topology and all material programs live in the
// plates. The lens passes xyz, tangents' cross product and pigment by row.
// v0 time. v1..4 position + metadata. v5..7 normals. v9..12 surface data.
// v13..15 unit vector towards camera, v16..18 output RGB, v19 alpha/aux.
.macro sheet fn,shader,rows,n,seed=0,a=0,b=0,c=0,d=0,e=0,f=0,g=0,h=0,deferred=1,instances=1,ao=0
  .quad _\fn
  .long 3+\deferred+256*(\instances-1)+16*\ao,\rows,\n,\seed
  .float \a,\b,\c,\d,\e,\f,\g,\h
  .quad _\shader
.endm
.macro dot3 d,x,y,z,a,b,c
  prod \d,\x,\a
  fma4 \d,\y,\b
  fma4 \d,\z,\c
.endm
.macro unit3 a,b,c
  dot3 26,\a,\b,\c,\a,\b,\c
  li 31,1.0e-30
  fmax.4s v26,v26,v31
  frsqrte.4s v27,v26
  prod 28,27,26
  frsqrts.4s v28,v28,v27
  prod 27,27,28
  prod 28,27,26
  frsqrts.4s v28,v28,v27
  prod 27,27,28
  prod \a,\a,27
  prod \b,\b,27
  prod \c,\c,27
.endm
.macro material name
  .text
  .p2align 4
  .globl _\name
_\name:
  sub sp,sp,#384
  stp d8,d9,[sp,#320]
  stp d10,d11,[sp,#336]
  stp d12,d13,[sp,#352]
  stp d14,d15,[sp,#368]
Lloop\name:
  ldr q0,[x0]
  ld4.4s {v1,v2,v3,v4},[x1],#64
  ld4.4s {v5,v6,v7,v8},[x2],#64
  ld4.4s {v9,v10,v11,v12},[x3]
  ldp q13,q14,[x0,#304]
  ldr q15,[x0,#336]
  diff 13,13,1
  diff 14,14,2
  diff 15,15,3
  unit3 13,14,15
  unit3 5,6,7
  dot3 29,5,6,7,13,14,15
  ushr.4s v29,v29,#31
  shl.4s v29,v29,#31
  eor.16b v5,v5,v29
  eor.16b v6,v6,v29
  eor.16b v7,v7,v29
  zero 19
.endm
.macro coat name
  st4.4s {v16,v17,v18,v19},[x3],#64
  subs w4,w4,#1
  b.ne Lloop\name
  ldp d8,d9,[sp,#320]
  ldp d10,d11,[sp,#336]
  ldp d12,d13,[sp,#352]
  ldp d14,d15,[sp,#368]
  add sp,sp,#384
  ret
.endm
.macro reflection
  dot3 23,5,6,7,13,14,15
  sum 29,23,23
  prod 20,5,29
  prod 21,6,29
  prod 22,7,29
  diff 20,20,13
  diff 21,21,14
  diff 22,22,15
.endm
.macro tint a,r,g,b
  scale 16,\a,\r
  scale 17,\a,\g
  scale 18,\a,\b
.endm
.macro spark a,r,g,b
  mad 16,\a,\r
  mad 17,\a,\g
  mad 18,\a,\b
.endm

// For a family of independently tessellated surfaces, index is zero based,
// centre is the cell centre in [0,1], random is stable across time.
.macro instance index,centre,random
  ldp q\index,q\centre,[x0,#352]
  ldr q\random,[x0,#384]
.endm
.macro mix3 mixval,r,g,b
  li 27,\r
  li 28,\g
  li 29,\b
  diff 27,27,16
  diff 28,28,17
  diff 29,29,18
  fma4 16,27,\mixval
  fma4 17,28,\mixval
  fma4 18,29,\mixval
.endm
// Integer hash of two signed cell coordinates. Positive, uniformly scaled
// to a mantissa and repeatable on every render, with no texture memory.
.macro hash2 d,a,b
  fcvtms.4s v26,v\a
  fcvtms.4s v27,v\b
  movz w12,#0x79b9
  movk w12,#0x9e37,lsl #16
  dup.4s v28,w12
  mul.4s v26,v26,v28
  movz w12,#0xca6b
  movk w12,#0x85eb,lsl #16
  dup.4s v28,w12
  mla.4s v26,v27,v28
  ushr.4s v27,v26,#16
  eor.16b v26,v26,v27
  movz w12,#0x352d
  movk w12,#0x7feb,lsl #16
  dup.4s v28,w12
  mul.4s v26,v26,v28
  ushr.4s v27,v26,#15
  eor.16b v26,v26,v27
  movz w12,#0xa68b
  movk w12,#0x846c,lsl #16
  dup.4s v28,w12
  mul.4s v26,v26,v28
  ushr.4s v27,v26,#16
  eor.16b v26,v26,v27
  ucvtf.4s v\d,v26,#32
.endm

.macro shadow x,y,r,red,green,blue
  .quad 1
  .long 6,0,0,0
  .float \x,\y,\r,\red,\green,\blue,0,0
  .quad 0
.endm
