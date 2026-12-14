// ARM64 geometry atelier. Coordinates are X forward, Y up, Z camera side.
// x28 points to the active local basis and x27 appends vertices to the grid.
// x19..x25 are scene iteration registers. x26 points to the circle tables.
.macro addr dst, symbol
    adrp \dst, \symbol@PAGE
    add \dst, \dst, \symbol@PAGEOFF
.endm
.macro ld dst, symbol
    adrp x9, \symbol@PAGE
    ldr \dst, [x9, \symbol@PAGEOFF]
.endm
.macro st src, symbol
    adrp x9, \symbol@PAGE
    str \src, [x9, \symbol@PAGEOFF]
.endm
.macro f dst, val
    .pushsection __TEXT,__const
    .p2align 2
    987: .float \val
    .popsection
    adrp x9, 987b@PAGE
    ldr \dst, [x9, 987b@PAGEOFF]
.endm
.macro vec n, a, b, c, d=1
    .pushsection __TEXT,__const
    .p2align 4
    987: .float \a,\b,\c,\d
    .popsection
    adrp x9, 987b@PAGE
    ldr q\n, [x9, 987b@PAGEOFF]
.endm
.macro sav
    stp x29,x30,[sp,#-16]!
    mov x29,sp
.endm
.macro done
    ldp x29,x30,[sp],#16
    ret
.endm
.macro push
    ldp q24,q25,[x28]
    ldp q26,q27,[x28,#32]
    add x28,x28,#64
    stp q24,q25,[x28]
    stp q26,q27,[x28,#32]
.endm
.macro pop
    sub x28,x28,#64
.endm
.macro move x,y,z
    vec 0,\x,\y,\z
    bl slide
.endm
.macro scale x,y,z
    vec 0,\x,\y,\z
    bl stretch
.endm
.macro rx v
    f s0,\v
    bl turnx
.endm
.macro ry v
    f s0,\v
    bl turny
.endm
.macro rz v
    f s0,\v
    bl turnz
.endm
.macro mat name,c,m=0,g=0.1,w=0.16,e=0,a=1,r=0.014,b=12
    .pushsection __DATA,__data
    .p2align 4
    \name:
    .long \c
    .float \m,\g,\w,\e,\a,\r
    .long \b
    .popsection
.endm
.macro begin n
    mov w14,#\n
    bl gridStart
.endm
.macro draw material,open=0
    addr x4,\material
    mov w5,#\open
    bl submit
.endm
.macro loftX x,y,z,yr,zr,tone=1
    vec 0,\x,\y,\z,\tone
    vec 1,0,\yr,0,0
    vec 2,0,0,\zr,0
    bl ring
.endm
.macro loftY x,y,z,xr,zr,tone=1
    vec 0,\x,\y,\z,\tone
    vec 1,\xr,0,0,0
    vec 2,0,0,\zr,0
    bl ring
.endm
.macro loftZ x,y,z,xr,yr,tone=1
    vec 0,\x,\y,\z,\tone
    vec 1,\xr,0,0,0
    vec 2,0,\yr,0,0
    bl ring
.endm
.macro ball material,x,y,z,a,b,c,n=24
    vec 0,\x,\y,\z
    vec 1,\a,\b,\c,0
    mov w14,#\n
    addr x4,\material
    bl oval
.endm
.macro tiny material,x,y,z,a,b,c
    ball \material,\x,\y,\z,\a,\b,\c,12
.endm
.macro rod material,x,y,z,u,v,w,r,s,n=10
    vec 0,\x,\y,\z
    vec 1,\u,\v,\w
    f s2,\r
    f s3,\s
    mov w14,#\n
    addr x4,\material
    bl cylinder
.endm
.macro hoop material,r,t,d,n=96,k=12
    f s0,\r
    f s1,\t
    f s2,\d
    mov w14,#\k
    mov w13,#\n
    addr x4,\material
    bl torus
.endm
.macro val name,init=0
    .pushsection __DATA,__data
    .p2align 2
    \name: .float \init
    .popsection
.endm
.macro loc name
    .pushsection __DATA,__data
    .p2align 4
    \name: .space 16
    .popsection
.endm

.zerofill __DATA,__bss,frames,4096,4
.zerofill __DATA,__bss,grid,2097152,4
.zerofill __DATA,__bss,circles,528384,4

.text
.p2align 2
// sincos (radians), returns s0=sin, s1=cos. Reduce about nearest pi.
trig:
    f s24,0.3183098861837907
    f s25,3.14159265358979
    fmul s24,s0,s24
    frintn s24,s24
    fcvtzs w12,s24
    fmsub s0,s25,s24,s0
    fmul s24,s0,s0
    f s25,0.0000027525562
    f s26,-0.00019840874
    f s27,0.008333331
    f s28,-0.16666667
    fmov s29,#1.0
    fmadd s25,s25,s24,s26
    fmadd s25,s25,s24,s27
    fmadd s25,s25,s24,s28
    fmadd s25,s25,s24,s29
    fmul s0,s25,s0
    f s25,-0.000000260514
    f s26,0.0000247609
    f s27,-0.0013888378
    f s28,0.041666638
    fmadd s25,s25,s24,s26
    fmadd s25,s25,s24,s27
    fmadd s25,s25,s24,s28
    fmov s26,#-0.5
    fmadd s25,s25,s24,s26
    fmadd s1,s25,s24,s29
    tbz w12,#0,1f
    fneg s0,s0
    fneg s1,s1
1:  ret

initAtelier:
    sav
    addr x28,frames
    vec 0,1,0,0,0
    vec 1,0,1,0,0
    vec 2,0,0,1,0
    vec 3,0,0,0
    stp q0,q1,[x28]
    stp q2,q3,[x28,#32]
    addr x26,circles
    ldr w9,[x26]
    cbnz w9,3f
    mov w9,#1
    str w9,[x26]
    mov x10,#2
1:  add x11,x26,x10,lsl #12
    scvtf s16,w10
    f s17,6.28318530718
    fdiv s16,s17,s16
    mov w13,#0
2:  scvtf s0,w13
    fmul s0,s0,s16
    bl trig
    stp s1,s0,[x11],#8
    add w13,w13,#1
    cmp w13,w10
    b.lt 2b
    fmov s1,#1.0
    fmov s0,wzr
    stp s1,s0,[x11]
    add x10,x10,#1
    cmp x10,#128
    b.le 1b
3:  done

slide:
    ldp q24,q25,[x28]
    ldp q26,q27,[x28,#32]
    fmla v27.4s,v24.4s,v0.s[0]
    fmla v27.4s,v25.4s,v0.s[1]
    fmla v27.4s,v26.4s,v0.s[2]
    str q27,[x28,#48]
    ret
stretch:
    ldp q24,q25,[x28]
    ldr q26,[x28,#32]
    fmul v24.4s,v24.4s,v0.s[0]
    fmul v25.4s,v25.4s,v0.s[1]
    fmul v26.4s,v26.4s,v0.s[2]
    stp q24,q25,[x28]
    str q26,[x28,#32]
    ret
.macro rotlabel method,a,b
\method:
    sav
    bl trig
    ldr q24,[x28,#\a]
    ldr q25,[x28,#\b]
    fmul v26.4s,v24.4s,v1.s[0]
    fmla v26.4s,v25.4s,v0.s[0]
    fmul v27.4s,v25.4s,v1.s[0]
    fmls v27.4s,v24.4s,v0.s[0]
    str q26,[x28,#\a]
    str q27,[x28,#\b]
    done
.endm
rotlabel turnx,0x10,0x20
rotlabel turny,0x20,0x0
rotlabel turnz,0x0,0x10

gridStart:
    addr x27,grid
    add x15,x26,x14,lsl #12
    ret

// Append ellipse centered on q0, with axes q1 and q2.
ring:
    mov x10,x15
    mov w11,w14
1:  ldr d30,[x10],#8
    mov v31.16b,v0.16b
    fmla v31.4s,v1.4s,v30.s[0]
    fmla v31.4s,v2.4s,v30.s[1]
    str q31,[x27],#16
    subs w11,w11,#1
    b.ge 1b
    ret
submit:
    mov x0,x28
    addr x1,grid
    sub x2,x27,x1
    lsr x2,x2,#4
    add w3,w14,#1
    udiv w2,w2,w3
    sub w2,w2,#1
    mov w3,w14
    b _mesh

oval:
    sav
    bl gridStart
    mov v16.16b,v0.16b
    mov v17.16b,v1.16b
    lsr w13,w14,#1
    mov w12,w13
    mov x8,x15
1:  ldr d18,[x8],#8
    mov v0.16b,v16.16b
    dup v19.4s,v17.s[1]
    fmul v19.4s,v19.4s,v18.s[0]
    movi v20.4s,#0
    mov v20.s[1],v19.s[0]
    fsub v0.4s,v0.4s,v20.4s
    fmul v19.4s,v17.4s,v18.s[1]
    movi v1.4s,#0
    movi v2.4s,#0
    mov v1.s[0],v19.s[0]
    mov v2.s[2],v19.s[2]
    bl ring
    subs w12,w12,#1
    b.ge 1b
    mov w5,#0
    bl submit
    done

// Unit vector q16, preserves w.
normalize:
    fmul v20.4s,v16.4s,v16.4s
    faddp v20.4s,v20.4s,v20.4s
    faddp s20,v20.2s
    fsqrt s20,s20
    fmov s21,#1.
    fdiv s20,s21,s20
    fmul v16.4s,v16.4s,v20.s[0]
    ret
// q16 x q17 in q16
crossprod:
    ext v21.16b,v16.16b,v16.16b,#4
    ext v22.16b,v17.16b,v17.16b,#4
    mov v21.s[2],v16.s[0]
    mov v22.s[2],v17.s[0]
    fmul v23.4s,v16.4s,v22.4s
    fmls v23.4s,v17.4s,v21.4s
    ext v16.16b,v23.16b,v23.16b,#4
    mov v16.s[2],v23.s[0]
    mov v16.s[3],wzr
    ret
cylinder:
    sav
    bl gridStart
    mov v4.16b,v1.16b
    fsub v16.4s,v1.4s,v0.4s
    bl normalize
    mov v18.16b,v16.16b
    vec 17,0,0,1,0
    dup s19,v16.s[2]
    fabs s19,s19
    fmov s20,#0.75
    fcmp s19,s20
    b.lo 1f
    vec 17,1,0,0,0
1:  bl crossprod
    bl normalize
    mov v17.16b,v16.16b
    mov v16.16b,v18.16b
    bl crossprod
    fmov s5,s2
    movi v1.4s,#0
    movi v2.4s,#0
    bl ring
    fmul v1.4s,v16.4s,v5.s[0]
    fmul v2.4s,v17.4s,v5.s[0]
    bl ring
    bl ring
    mov v0.16b,v4.16b
    fmul v1.4s,v16.4s,v3.s[0]
    fmul v2.4s,v17.4s,v3.s[0]
    bl ring
    bl ring
    movi v1.4s,#0
    movi v2.4s,#0
    bl ring
    mov w5,#0
    bl submit
    done

// Ring sweeps round Z with independently specified radial and axial sections.
torus:
    sav
    bl gridStart
    add x8,x26,x13,lsl #12
    fmov s16,s0
    fmov s17,s1
    fmov s18,s2
1:  ldr d19,[x8],#8
    fmul v0.4s,v19.4s,v16.s[0]
    fmov s20,#1.
    mov v0.s[3],v20.s[0]
    fmul v1.4s,v19.4s,v17.s[0]
    movi v2.4s,#0
    mov v2.s[2],v18.s[0]
    bl ring
    subs w13,w13,#1
    b.ge 1b
    mov w5,#0
    bl submit
    done

// seed from an integer station, never from the frame clock
noise:
    mov w10,#0x352d
    movk w10,#0x7feb,lsl #16
    mov w11,#0xa68b
    movk w11,#0x846c,lsl #16
    eor w8,w8,w8,lsr #16
    mul w8,w8,w10
    eor w8,w8,w8,lsr #15
    mul w8,w8,w11
    eor w8,w8,w8,lsr #16
    ucvtf s0,w8,#32
    ret
.macro random reg,seed
    add w8,\reg,#\seed
    bl noise
.endm
.macro hex reg,c
    mov \reg,#((\c) & 65535)
    movk \reg,#((\c) >> 16),lsl #16
.endm
.macro band lo,hi,a,b
    f s0,\lo
    f s1,\hi
    hex w0,\a
    hex w1,\b
    bl _gradient
.endm
.macro sunspot radius,hard,color,opacity
    ld s0,solarX
    ld s1,solarY
    f s2,\radius
    f s3,\hard
    hex w0,\color
    f s4,\opacity
    bl _lightspot
.endm
// Flat rectangular prism. Circular profile mapped to corner stations.
.macro box material,x,y,z,dx,dy,dz
    push
    move \x,\y,\z
    scale \dx,\dy,\dz
    addr x4,\material
    bl block
    pop
.endm
block:
    sav
    begin 4
    vec 0,-1,0,0
    vec 1,0,0,0,0
    vec 2,0,0,0,0
    bl ring
    vec 1,0,1,1,0
    vec 2,0,-1,1,0
    bl ring
    vec 0,1,0,0
    bl ring
    vec 1,0,0,0,0
    vec 2,0,0,0,0
    bl ring
    mov w5,#2
    bl submit
    done
