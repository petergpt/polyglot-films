// A short silk neckerchief. Paired ends take two different travelling waves.
mat cardinal,0xe82324,.015,.31,.22,.056,1,.024
mat cherry,0xc31227,.011,.28,.19,.044,1,.025
mat poppy,0xff3b27,.015,.24,.2,.046,1,.021
mat piping,0xffdfa2,.03,.21,.23,.059,1,.023

kerchief:
    sav
    push
    move .12,3.222,0
    rz -.115
    begin 56
    loftY -.016,-.141,0,.531,.444,.7
    loftY -.018,-.126,0,.559,.463,.84
    loftY -.012,-.101,0,.553,.459,1
    loftY -.007,-.077,0,.527,.431,1
    loftY -.003,-.041,0,.505,.427,.94
    loftY .003,-.019,0,.496,.427,.97
    loftY .009,.011,0,.474,.413,.9
    loftY .013,.042,0,.477,.408,.96
    loftY .021,.076,0,.464,.398,1.02
    loftY .032,.097,0,.433,.375,.974
    loftY .043,.093,0,.38,.31,.9
    draw cardinal
    begin 56
    loftY -.011,-.092,0,.546,.452
    loftY -.01,-.088,0,.545,.451
    loftY -.01,-.077,0,.532,.439
    draw piping
    pop
    push
    move -.307,3.245,.224
    rz -.312
    ball cherry,.0,.0,.0,.173,.141,.127,20
    ball cardinal,-.011,.01,.036,.104,.151,.112,20
    pop
    mov w19,#2
LsilkEnds:
    push
    move -.322,3.255,.233
    cmp w19,#2
    b.eq 1f
    rz .188
    scale .83,.74,1
1:  ld s0,alarm
    f s1,-.471
    fmul s0,s0,s1
    bl turnz
    mov w20,#0
    mov w21,#35
    addr x22,cardinal
    bl streamer
    mov w20,#35
    mov w21,#36
    addr x22,piping
    bl streamer
    mov w20,#36
    mov w21,#38
    addr x22,cardinal
    bl streamer
    mov w20,#38
    mov w21,#40
    addr x22,piping
    bl streamer
    mov w20,#40
    mov w21,#46
    addr x22,cardinal
    bl streamer
    pop
    subs w19,w19,#1
    b.ne LsilkEnds
    done

streamer:
    sav
    begin 10
LsilkCurve:
    scvtf s16,w20
    f s1,.02173913
    fmul s16,s16,s1
    ld s0,timecode
    f s1,-8.83
    scvtf s2,w19
    fmadd s0,s1,s0,s2
    f s1,8.52
    fmadd s0,s1,s16,s0
    bl trig
    fmov s17,s0
    fmov s18,s1
    f s1,-1.334
    fmul s19,s16,s1
    f s1,.145
    f s2,.121
    fmadd s1,s17,s1,s2
    fmul s20,s16,s1
    f s1,.11
    f s2,.131
    fmadd s1,s18,s1,s2
    fmul s21,s16,s1
    f s1,.135
    f s2,.045
    fmadd s2,s18,s2,s1
    fmul s2,s2,s16
    f s1,.048
    fadd s2,s2,s1
    vec 0,0,0,0
    mov v0.s[0],v19.s[0]
    mov v0.s[1],v20.s[0]
    mov v0.s[2],v21.s[0]
    f s3,.068
    fmul s3,s3,s16
    fmul s3,s3,s17
    vec 1,0,0,0,0
    mov v1.s[1],v2.s[0]
    mov v1.s[2],v3.s[0]
    vec 2,0,0,.022,0
    bl ring
    add w20,w20,#1
    cmp w20,w21
    b.le LsilkCurve
    mov x4,x22
    mov w5,#0
    bl submit
    done
