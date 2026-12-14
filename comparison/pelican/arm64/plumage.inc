// Warm ivory, slate blue and sunlit silk.
mat ivory,0xfff6e5,0,.09,.30,.045,1,.026
mat milk,0xf9f0e2,0,.09,.25,.025,1,.022
mat pearl,0xedeaed,0,.10,.26,.03,1,.022
mat alabaster,0xfff2d6,0,.15,.31,.045,1,.018
mat dune,0xe9d9bc,0,.14,.25,.025,1,.019
mat ash,0xcfd2d5,0,.15,.21,.03,1,.024
mat slate,0x414357,.05,.22,.23,.03,1,.027
mat ink,0x222437,.04,.18,.23,.025,1,.027
mat midnight,0x12172b,.04,.17,.23,.02,1,.02
mat sienna,0xdd5a2d,.03,.13,.20,.06,1,.018
mat marmalade,0xff8b25,.04,.19,.18,.07,1,.021
mat apricot,0xffb13f,.03,.18,.20,.05
mat melon,0xff8123,0,.19,.28,.06,1,.018
mat persimmon,0xff7937,0,.13,.23,.06,1,.023
mat vermilion,0xfa4e26,.04,.2,.17,.04
mat plum,0x5d252a,.03,.15,.13,.02
mat horn,0x993525,0,.19,.16,.03
mat skin,0xf89120,0,.1,.21,.05
mat iris,0x26afb0,.09,.4,.23,.12
mat azure,0x124863,.06,.32,.12,.02
mat velvet,0x0c1926,.01,.1,.13
mat glint,0xffffff,.0,.0,.0,1.18,1,0,1

// Asymmetric arched quill. Local origin at shaft, distal tip at x = -1.
quill:
    sav
    begin 10
    loftX .02,0,0,.08,.18,.78
    loftX -.11,.015,0,.43,.64,.81
    loftX -.31,.042,0,.90,.96,.92
    loftX -.48,.048,0,1,1,.95
    loftX -.64,.039,.002,.96,.91,1
    loftX -.78,.03,.006,.75,.73,1.025
    loftX -.89,.011,.016,.52,.57,1.045
    loftX -.956,-.02,.033,.28,.38,1.05
    loftX -.993,-.042,.040,.089,.15,1.04
    loftX -1,-.050,.04,.001,.001,1
    mov w5,#0
    bl submit
    done
.macro feather material,x,y,z,bend,dip,len,w,d
    push
    move \x,\y,\z
    rz \bend
    ry \dip
    scale \len,\w,\d
    addr x4,\material
    bl quill
    pop
.endm

// The breast, back and S-neck are a single graduated surface.
pelican:
    sav
    bl legs
    push
    ld s1,bounceY
    vec 0,0,0,0
    mov v0.s[1],v1.s[0]
    bl slide
    move -.48,1.727,0
    ld s0,lean
    bl turnx
    wave 5.65,.33
    f s1,.025
    fmul s0,s0,s1
    ld s2,gust
    f s3,.083
    fmadd s0,s2,s3,s0
    bl turnz
    move .48,-1.727,0
    begin 48
    loftY -.467,1.709,0,.174,.127,.65
    loftY -.45,1.732,0,.33,.246,.70
    loftY -.451,1.807,0,.57,.392,.83
    loftY -.47,1.916,0,.775,.516,.92
    loftY -.482,2.067,0,.929,.633,.96
    loftY -.508,2.241,0,1.08,.69,1
    loftY -.525,2.421,0,1.185,.701,1
    loftY -.486,2.617,0,1.216,.665,1
    loftY -.408,2.766,0,1.14,.608,1
    loftY -.28,2.906,0,1.003,.544,1
    loftY -.086,3.003,0,.764,.503,.977
    loftY .068,3.093,0,.566,.451,.955
    loftY .128,3.184,0,.453,.395,.936
    loftY .153,3.271,0,.383,.358,.94
    loftY .164,3.361,0,.354,.343,.96
    loftY .192,3.482,0,.335,.341,.993
    loftY .245,3.589,0,.342,.342,1
    loftY .309,3.707,0,.36,.351,1
    loftY .388,3.829,0,.341,.333,1
    loftY .469,3.965,0,.262,.261,1
    loftY .503,4.038,0,.139,.146,1
    draw milk
    bl tail
    bl bib
    bl kerchief
    bl face
    bl wings
    pop
    done

tail:
    sav
    push
    move -1.12,2.504,0
    ld s0,flutter
    ld s1,gust
    f s2,.029
    f s3,.051
    fmadd s2,s1,s3,s2
    fmul s0,s0,s2
    f s2,.19
    fmsub s0,s1,s2,s0
    bl turnz
    feather slate,-.07,-.017,-.02,-.072,-.18,1.128,.114,.101
    feather pearl,-.03,.019,.035,-.145,-.11,1.128,.096,.098
    feather ivory,-.01,.08,.054,-.223,-.13,1.053,.084,.088
    feather ash,-.04,-.032,.079,.037,.127,1.08,.113,.087
    feather ivory,-.03,.007,.1,-.05,.145,1.023,.096,.082
    feather alabaster,-.03,.064,.119,-.127,.157,.995,.085,.078
    feather ivory,-.03,.085,.112,-.21,.19,.915,.093,.083
    feather pearl,.11,.104,.16,-.221,.24,.837,.112,.092
    pop
    done

bib:
    sav
    push
    mov w21,#2
LbibSide:
    feather pearl,.386,2.319,.411,.851,.194,.442,.091,.042
    feather milk,.472,2.412,.359,.992,.311,.406,.088,.049
    feather alabaster,.514,2.526,.341,.966,.3,.355,.081,.041
    feather milk,.592,2.644,.248,.995,.254,.311,.075,.047
    feather ivory,.197,3.762,.268,.838,.084,.419,.082,.056
    feather milk,.165,3.688,.264,.997,.105,.424,.076,.047
    feather alabaster,.209,3.652,.28,1.148,.079,.448,.063,.043
    feather pearl,.245,3.599,.321,1.292,.06,.364,.068,.041
    scale 1,1,-1
    subs w21,w21,#1
    b.ne LbibSide
    pop
    done
#include "wings.inc"
