// Le vélo. Cherries, hand-polished brass and cream enamel.
mat paint,0xe12721,.13,.62,.17,.06
mat paintHi,0xff3821,.10,.56,.16,.04
mat wine,0x9a171b,.15,.47,.13
mat cream,0xffe2a3,.06,.31,.15
mat rubber,0x28232f,.05,.12,.18
mat tread,0x151624,.02,.09,.15
mat rim,0xd2d4d3,.85,.65,.08
mat chrome,0xe4eef0,.94,.96,.12
mat darkmetal,0x3b4148,.66,.46,.10
mat spoke,0xa6b7c1,.82,.62,.08,.05,1,0,4
mat brass,0xe39838,.77,.82,.23
mat gold,0xffc664,.66,.84,.21
mat leather,0x713324,0,.25,.2
mat seam,0xd69654,.08,.20,.24
mat glass,0xfff2b2,.32,.85,.14,.46
mat reflector,0xf86a1e,.17,.42,.17,.2
mat runner,0x714047,.54,.39,.16
val chainShift

bicycle:
    sav
    push
    move -1.14,.715,0
    bl roulage
    pop
    push
    move 1.14,.715,0
    bl roulage
    pop
    bl framebike
    bl driveline
    bl saddle
    bl cockpit
    done

roulage:
    sav
    hoop rubber,.667,.048,.051,128,16
    hoop cream,.648,.022,.052,128,12
    hoop rubber,.631,.008,.048,128,10
    hoop rim,.617,.011,.038,128,10
    hoop paint,.607,.009,.025,128,8
    hoop chrome,.595,.006,.032,128,8
    hoop tread,.708,.008,.026,128,8
    rod chrome,0,0,-.15,0,0,.15,.055,.055,24
    rod darkmetal,0,0,-.166,0,0,.166,.038,.038,16
    // Crossing tangential spokes, paired and spun by the rear cog.
    push
    ld s0,wheel
    bl turnz
    mov w19,#2
LspokeSide:
    rod brass,0,0,.066,0,0,.083,.074,.074,24
    rod chrome,0,0,.083,0,0,.094,.066,.066,24
    mov w20,#8
Lspoke:
    rod spoke,-.049,.021,.071,0,.608,.012,.0043,.0037,6
    rod rim,-.003,.547,.017,0,.605,.012,.007,.007,6
    rz .785398163397
    subs w20,w20,#1
    b.ne Lspoke
    rz .392699081698
    scale -1,1,-1
    subs w19,w19,#1
    b.ne LspokeSide
    pop
    // Rolled mudguard and its gold coachline.
    begin 12
    mov w19,#60
Lgarde:
    scvtf s0,w19
    f s1,.034
    f s2,.54
    fmadd s0,s0,s1,s2
    bl trig
    f s16,.78
    f s17,.019
    movi v3.4s,#0
    mov v3.s[0],v1.s[0]
    mov v3.s[1],v0.s[0]
    fmul v0.4s,v3.4s,v16.s[0]
    fmov s18,#1.
    mov v0.s[3],v18.s[0]
    fmul v1.4s,v3.4s,v17.s[0]
    vec 2,0,0,.075,0
    bl ring
    subs w19,w19,#1
    b.ge Lgarde
    draw paint
    mov w19,#2
Lguard:
    rod rim,0,0,.115,-.638,.434,.061,.009,.009,8
    rod rim,0,0,.115,.606,.489,.061,.009,.009,8
    push
    move 0,0,.070
    begin 6
    mov w20,#42
Lpin:
    scvtf s0,w20
    f s1,.048
    f s2,.55
    fmadd s0,s0,s1,s2
    bl trig
    f s16,.784
    f s17,.005
    movi v3.4s,#0
    mov v3.s[0],v1.s[0]
    mov v3.s[1],v0.s[0]
    fmul v0.4s,v3.4s,v16.s[0]
    fmov s18,#1.
    mov v0.s[3],v18.s[0]
    fmul v1.4s,v3.4s,v17.s[0]
    vec 2,0,0,.005,0
    bl ring
    subs w20,w20,#1
    b.ge Lpin
    draw gold
    pop
    scale 1,1,-1
    subs w19,w19,#1
    b.ne Lguard
    done

framebike:
    sav
    // Curved steel forks, stays and hand-brazed dropouts.
    push
    mov w19,#2
Lfork:
    begin 16
    loftY 1.14,.708,.129,.035,.029
    loftY 1.132,.745,.128,.035,.029
    loftY 1.072,.821,.129,.028,.023
    loftY 1.014,.912,.129,.032,.024
    loftY .975,1.023,.125,.034,.025
    loftY .852,1.355,.095,.040,.033
    loftY .796,1.473,.070,.049,.040
    loftY .767,1.518,.032,.045,.052
    draw paint
    rod brass,.858,1.337,.096,.84,1.39,.086,.043,.045,16
    rod chrome,.839,1.39,.086,.789,1.502,.050,.045,.057,16
    rod paint,-1.14,.715,.127,-.07,.715,.104,.027,.039,12
    rod paint,-1.14,.715,.129,-.477,1.554,.048,.026,.034,12
    rod brass,-1.141,.715,.129,-1.062,.817,.119,.035,.031,12
    rod chrome,1.14,.715,.118,1.14,.715,.157,.054,.054,12
    rod brass,1.14,.715,.157,1.14,.715,.183,.037,.037,6
    tiny chrome,1.14,.715,.18,.027,.027,.017
    scale 1,1,-1
    subs w19,w19,#1
    b.ne Lfork
    pop
    rod paint,-.07,.715,0,-.470,1.551,0,.054,.047,20
    rod paint,-.07,.715,0,.772,1.496,0,.059,.058,20
    rod paintHi,-.448,1.503,0,.716,1.648,0,.044,.045,20
    rod cream,.004,.78,0,.086,.855,0,.062,.064,20
    rod gold,.083,.851,0,.111,.879,0,.064,.062,20
    rod cream,.6,1.336,0,.68,1.410,0,.061,.061,20
    rod brass,.661,1.39,0,.776,1.496,0,.063,.068,20
    rod brass,-.427,1.462,0,-.475,1.557,0,.058,.057,16
    rod paint,.781,1.466,0,.684,1.745,0,.066,.064,24
    rod gold,.786,1.453,0,.765,1.519,0,.073,.071,20
    rod cream,.753,1.548,0,.724,1.633,0,.067,.067,20
    rod brass,.692,1.723,0,.680,1.759,0,.074,.074,20
    rod darkmetal,-.07,.715,-.17,-.07,.715,.17,.084,.084,24
    done

saddle:
    sav
    rod chrome,-.446,1.513,0,-.514,1.655,0,.041,.039,16
    rod brass,-.486,1.611,-.105,-.486,1.611,.105,.046,.046,16
    rod darkmetal,-.68,1.633,.066,-.277,1.648,.066,.013,.013
    ball leather,-.537,1.691,0,.331,.077,.23
    ball seam,-.541,1.699,0,.336,.056,.232
    ball leather,-.529,1.72,0,.333,.061,.235
    done

cockpit:
    sav
    rod chrome,.68,1.743,0,.61,1.935,0,.038,.037,20
    rod chrome,.61,1.935,0,.874,1.979,0,.038,.041,20
    ball brass,.875,1.979,0,.061,.061,.074
    push
    mov w19,#2
Lgrip:
    begin 16
    loftZ .875,1.979,0,.028,.028
    loftZ .879,1.981,.171,.028,.028
    loftZ .867,1.995,.251,.029,.029
    loftZ .838,2.023,.309,.034,.029
    loftZ .796,2.040,.341,.043,.031
    loftZ .716,2.052,.366,.054,.033
    draw chrome
    rod gold,.754,2.047,.352,.713,2.054,.368,.044,.044,16
    rod leather,.713,2.054,.368,.542,2.048,.429,.041,.049,20
    rod brass,.554,2.049,.425,.531,2.048,.432,.049,.049,16
    tiny leather,.532,2.048,.432,.025,.045,.043
    scale 1,1,-1
    subs w19,w19,#1
    b.ne Lgrip
    pop
    // Bell with striker and nickel acetylene lamp.
    rod darkmetal,.868,1.978,.247,.898,2.068,.246,.015,.019
    ball darkmetal,.899,2.049,.246,.088,.017,.087
    ball gold,.899,2.058,.246,.084,.065,.082
    tiny brass,.899,2.122,.246,.018,.009,.018
    rod darkmetal,.91,2.05,.302,.972,2.10,.324,.009,.009
    tiny rubber,.975,2.105,.323,.021,.024,.012
    rod darkmetal,.735,1.589,0,1.012,1.656,0,.022,.021
    ball paint,1.005,1.696,0,.164,.109,.115
    rod gold,1.073,1.696,0,1.129,1.696,0,.106,.108,32
    ball glass,1.128,1.696,0,.047,.095,.096
    done

driveline:
    sav
    push
    move -1.14,.715,.183
    ld s0,wheel
    bl turnz
    hoop darkmetal,.112,.012,.012,48,8
    hoop brass,.089,.019,.009,40,8
    rod darkmetal,0,0,-.019,0,0,.022,.087,.087,20
    rod rim,0,0,.022,0,0,.042,.042,.042,6
    pop
    push
    move -.07,.715,.183
    ld s0,crank
    bl turnz
    hoop darkmetal,.234,.012,.012,72,8
    hoop chrome,.21,.019,.010,72,8
    hoop brass,.193,.007,.011,72,6
    mov w19,#5
Lgear:
    rod brass,.043,0,0,.198,0,0,.028,.017,10
    tiny chrome,.17,0,.013,.012,.012,.006
    rz 1.256637061
    subs w19,w19,#1
    b.ne Lgear
    pop
    ld s0,crank
    f s1,-5.72957795
    fmul s0,s0,s1
    frintm s1,s0
    fsub s0,s0,s1
    st s0,chainShift
    push
    move -1.153,.831,.183
    rz .1096
    bl chain
    pop
    push
    move -.0955,.482,.183
    rz 3.032
    bl chain
    pop
    push
    mov w19,#2
Lped:
    move -.07,.715,0
    ld s0,crank
    cmp w19,#2
    b.eq 1f
    f s1,3.14159265
    fadd s0,s0,s1
1:  bl turnz
    rod rim,0,0,.17,0,0,.245,.06,.06,20
    rod chrome,0,0,.224,.372,0,.258,.036,.024,14
    rod brass,0,0,.239,0,0,.262,.042,.042,16
    tiny darkmetal,0,0,.263,.021,.021,.007
    move .372,0,0
    ld s0,crank
    fneg s0,s0
    cmp w19,#2
    b.eq 2f
    f s1,3.14159265
    fsub s0,s0,s1
2:  bl turnz
    rod darkmetal,0,0,.238,0,0,.476,.03,.03,10
    rod darkmetal,-.114,0,.477,.114,0,.477,.03,.03,8
    rod chrome,-.105,0,.25,-.105,0,.479,.027,.027,10
    rod chrome,.105,0,.25,.105,0,.479,.027,.027,10
    rod reflector,-.077,0,.504,.077,0,.504,.014,.014,8
    pop
    push
    scale 1,1,-1
    subs w19,w19,#1
    b.ne Lped
    pop
    done

chain:
    sav
    rod darkmetal,0,0,0,1.064,0,0,.013,.013,8
    mov w19,#25
Lroller:
    ld s1,chainShift
    scvtf s2,w19
    fadd s1,s1,s2
    f s2,.04091
    fmul s1,s1,s2
    vec 0,0,0,.009
    mov v0.s[0],v1.s[0]
    vec 1,.017,.011,.006,0
    mov w14,#8
    addr x4,brass
    bl oval
    subs w19,w19,#1
    b.ge Lroller
    done
