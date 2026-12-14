// ARM64 assembly vocabulary. d8..d15 hold a register expression stack.
// x19 points to named double slots. x20..x27 are free for explicit loops.
// No run-time interpreter. All macros expand to machine instructions.
.text
.altmacro
.set slot,0
.macro fields vs:vararg
.irp v,\vs
.set var_\v,slot
.set slot,slot+8
.endr
.endm
fields time,px,py,width,height,pi,tau
.macro enter
    stp x29,x30,[sp,#-160]!
    mov x29,sp
    stp x19,x20,[sp,16]
    stp x21,x22,[sp,32]
    stp x23,x24,[sp,48]
    stp x25,x26,[sp,64]
    stp x27,x28,[sp,80]
    stp d8,d9,[sp,96]
    stp d10,d11,[sp,112]
    stp d12,d13,[sp,128]
    stp d14,d15,[sp,144]
    mov x19,x0
.endm
.macro leave
    ldp d14,d15,[sp,144]
    ldp d12,d13,[sp,128]
    ldp d10,d11,[sp,112]
    ldp d8,d9,[sp,96]
    ldp x27,x28,[sp,80]
    ldp x25,x26,[sp,64]
    ldp x23,x24,[sp,48]
    ldp x21,x22,[sp,32]
    ldp x19,x20,[sp,16]
    ldp x29,x30,[sp],160
    ret
.endm
.macro beginfun
    stp x29,x30,[sp,#-16]!
    mov x29,sp
.endm
.macro endfun
    ldp x29,x30,[sp],16
    ret
.endm
.macro lit rd,n
    .pushsection __TEXT,__const
    .p2align 3
Lk\@: .double \n
    .popsection
    adrp x9,Lk\@@PAGE
    ldr \rd,[x9,Lk\@@PAGEOFF]
.endm
.macro lowop tok,l,m,h,k
  .ifc \tok,+
    fadd d\l,d\l,d\m
    .set level,level-1
    .exitm
  .endif
  .ifc \tok,-
    fsub d\l,d\l,d\m
    .set level,level-1
    .exitm
  .endif
  .ifc \tok,*
    fmul d\l,d\l,d\m
    .set level,level-1
    .exitm
  .endif
  .ifc \tok,/
    fdiv d\l,d\l,d\m
    .set level,level-1
    .exitm
  .endif
  .ifc \tok,sq
    fmul d\m,d\m,d\m
    .exitm
  .endif
  .ifc \tok,sqrt
    fsqrt d\m,d\m
    .exitm
  .endif
  .ifc \tok,abs
    fabs d\m,d\m
    .exitm
  .endif
  .ifc \tok,neg
    fneg d\m,d\m
    .exitm
  .endif
  .ifc \tok,flr
    frintm d\m,d\m
    .exitm
  .endif
  .ifc \tok,frac
    frintm d7,d\m
    fsub d\m,d\m,d7
    .exitm
  .endif
  .ifc \tok,dup
    fmov d\h,d\m
    .set level,level+1
    .exitm
  .endif
  .ifc \tok,max
    fmax d\l,d\l,d\m
    .set level,level-1
    .exitm
  .endif
  .ifc \tok,min
    fmin d\l,d\l,d\m
    .set level,level-1
    .exitm
  .endif
  .ifc \tok,sat
    fmov d7,#1.0
    fmin d\m,d\m,d7
    fmov d7,xzr
    fmax d\m,d\m,d7
    .exitm
  .endif
  .ifc \tok,ease
    fmov d7,#1.0
    fmin d\m,d\m,d7
    fmov d7,xzr
    fmax d\m,d\m,d7
    fadd d7,d\m,d\m
    fmov d6,#3.0
    fsub d7,d6,d7
    fmul d\m,d\m,d\m
    fmul d\m,d\m,d7
    .exitm
  .endif
  .ifc \tok,mix
    fsub d\l,d\l,d\k
    fmadd d\k,d\l,d\m,d\k
    .set level,level-2
    .exitm
  .endif
  .ifc \tok,sin
    fmov d0,d\m
    bl _sin
    fmov d\m,d0
    .exitm
  .endif
  .ifc \tok,cos
    fmov d0,d\m
    bl _cos
    fmov d\m,d0
    .exitm
  .endif
  .ifc \tok,exp
    fmov d0,d\m
    bl _exp
    fmov d\m,d0
    .exitm
  .endif
  .ifc \tok,rnd
    fmov d0,d\m
    bl _random01
    fmov d\m,d0
    .exitm
  .endif
  .ifc \tok,atan2
    fmov d0,d\l
    fmov d1,d\m
    bl _atan2
    fmov d\l,d0
    .set level,level-1
    .exitm
  .endif
  .ifc \tok,noise
    fmov d0,d\l
    fmov d1,d\m
    bl _noise2
    fmov d\l,d0
    .set level,level-1
    .exitm
  .endif
  .ifc \tok,dub
    fadd d\m,d\m,d\m
    .exitm
  .endif
  .ifc \tok,rev
    fmov d7,#1.0
    fsub d\m,d7,d\m
    .exitm
  .endif
  .ifc \tok,lin
    fmadd d\k,d\k,d\l,d\m
    .set level,level-2
    .exitm
  .endif
  .ifdef var_\tok
    ldr d\h,[x19,#var_\tok]
  .else
    lit d\h,\tok
  .endif
  .set level,level+1
  .if level>16
    .error "More than eight active temporaries"
  .endif
.endm
.macro expr args:vararg
  .set level,8
  .ifnb \args
    .irp tok,\args
      lowop \tok,%(level-2),%(level-1),%level,%(level-3)
    .endr
  .endif
.endm
.macro E var,args:vararg
   expr \args
   .if level!=9
     .error "Unbalanced expression"
   .endif
   str d8,[x19,#var_\var]
.endm
.macro args_d
 .if level>8
    fmov d0,d8
 .endif
 .if level>9
    fmov d1,d9
 .endif
 .if level>10
    fmov d2,d10
 .endif
 .if level>11
    fmov d3,d11
 .endif
 .if level>12
    fmov d4,d12
 .endif
 .if level>13
    fmov d5,d13
 .endif
 .if level>14
    fmov d6,d14
 .endif
 .if level>15
    fmov d7,d15
 .endif
.endm
.macro loadc reg,col
    movz \reg,#(\col % 65536)
    movk \reg,#((\col>>16) % 65536),lsl #16
.endm
.macro V op,args:vararg
    expr \args
    args_d
    bl _v_\op
.endm
.macro P op,col,args:vararg
    expr \args
    args_d
    loadc w0,\col
    bl _v_\op
.endm
.macro G op,c1,c2,args:vararg
    expr \args
    args_d
    loadc w0,\c1
    loadc w1,\c2
    bl _v_\op
.endm
.macro loop var
    str xzr,[x19,#var_\var]
Lloop_\var:
.endm
.macro next var,n
    ldr d0,[x19,#var_\var]
    fmov d1,#1.0
    fadd d0,d0,d1
    str d0,[x19,#var_\var]
    .ifdef var_\n
      ldr d1,[x19,#var_\n]
    .else
      lit d1,\n
    .endif
    fcmp d0,d1
    b.lt Lloop_\var
.endm
.macro cond op,label,args:vararg
    expr \args
    .if level!=10
       .error "Comparison takes two operands"
    .endif
    fcmp d8,d9
    b.\op \label
.endm
.macro shader op,fn,args:vararg
    expr \args
    args_d
    adrp x0,\fn@PAGE
    add x0,x0,\fn@PAGEOFF
    bl _v_\op
.endm
.macro samplebuf n,x,y,r,g,b
   V sample,\n,\x,\y
   str d0,[x19,#var_\r]
   str d1,[x19,#var_\g]
   str d2,[x19,#var_\b]
.endm
.macro emit r,g,b
   ldr d0,[x19,#var_\r]
   ldr d1,[x19,#var_\g]
   ldr d2,[x19,#var_\b]
   leave
.endm
