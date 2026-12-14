#include "vector.inc"

// The last dance. A polished figure with a supporting foot at the world
// origin. The veils follow the two wrists with progressively longer delays.
plate 15
  .float -6.1,1.8,-.4,4.55,2.018,-.021,.111,0
  .float 4.6,2.9,.42,4.42,2.031,.064,.109,0
  .float 0,4.1,.988,.213,.557,1.43,4.3,3.267
  pass limelight,2,0,0
  pass motes,1,12431,4,197
  pass stage,0,77,433,3
  pass footlights,1,139,4,34
  sheet torso,bodice,71,83,31,0,0,0,0,0,0,0,0,0,2
  sheet mask,bronze,148,117,71,0,0,0,0,0,0,0,0,0,2
  sheet chignon,lacquer,41,36,11,0,0,0,0,0,0,0,0,0,2
  sheet epaulet,brocade,58,31,43,0,0,0,0,0,0,0,0,0,4
  sheet fingers,bronze,15,28,511,0,0,0,0,0,0,0,0,0,20
  sheet portdebras,bronze,37,135,15,0,0,0,0,0,0,0,0,0,4
  sheet pointe,balletshoe,29,97,39,0,0,0,0,0,0,0,0,0,4
  sheet skirt,silk,234,57,43,0,0,0,0,0,0,0,0,0,2
  sheet trainveil,silk,62,251,52,0,0,0,0,0,0,0,0,0,4
  pass gleam,1,2157,4,373,-1
  pass gleam,1,2391,4,384,1
finish

kernel limelight
  affine 10,1,1,-.471
  mad 10,0,-.043
  plus 11,2,-.399
  scale 12,10,1.71
  sq 12,12
  fma4 12,11,11
  scale 12,12,3.97
  fall 12,12
  tint 12,.159,.044,.034
  plus 16,16,.009
  plus 17,17,.005
  plus 18,18,.027
  // A cone of warm light from the gallery, with shafts picked out by dust.
  plus 13,2,.53
  affine 14,10,1,.036
  mad 14,2,-.053
  div4 14,14,13
  gauss 15,14,19.31
  affine 13,2,-.413,.851
  prod 15,15,13
  affine 13,14,13.33,.02
  mad 13,0,-.161
  sin1 11,13,1.063
  sin1 12,13,2.153
  mad 11,12,.337
  sin1 12,13,6.453
  mad 11,12,.221
  sin1 12,13,15.143
  mad 11,12,.116
  affine 11,11,.137,.849
  prod 15,15,11
  spark 15,.571,.303,.142
  plus 11,2,-.618
  scale 12,10,1.42
  sq 12,12
  fma4 12,11,11
  scale 12,12,12
  fall 12,12
  spark 12,1.063,.587,.231
  // A cool beam from stage right
  affine 11,10,.834,-.331
  mad 11,2,.252
  gauss 11,11,81
  spark 11,.036,.041,.122
  // Curtains appear only at the edges of the stage.
  affine 13,1,32,.472
  mad 13,2,.711
  mad 13,0,.119
  si 14,13
  sin1 15,13,1.93
  mad 14,15,.41
  affine 14,14,.143,.217
  ab 15,10
  affine 15,15,7.2,-1.974
  smooth 15,15
  prod 14,14,15
  mix3 14,.006,.002,.007
  spark 14,.033,.003,.011
  affine 11,2,28,-21.07
  smooth 11,11
  mix3 11,.007,.005,.013
  plus 11,2,-.897
  gauss 11,11,193
  gauss 12,10,318
  prod 12,12,11
  spark 12,.114,.048,.016
  gauss 12,10,13
  prod 12,12,11
  spark 12,.039,.027,.018
  zero 19
next limelight,1

kernel motes
  affine 16,3,7.41,-3.711
  affine 17,4,3.1,-.744
  affine 18,5,-4.61,-.864
  affine 10,0,.661,-.06
  sum 10,10,9
  si 11,10
  co 12,10
  mad 16,11,.128
  mad 17,12,.078
  mad 17,0,.31
  quart 19,6
  affine 19,19,4.031,.472
  affine 11,8,1.53,.161
  mad 11,0,1.611
  si 11,11
  affine 11,11,.443,.561
  quart 12,7
  prod 12,12,11
  rgb 12,.559,.314,.167
next motes

kernel stage
  si 10,1
  co 11,1
  affine 12,3,.067,1.388
  mad 12,4,.001
  prod 16,10,12
  prod 18,11,12
  li 17,-.783
  affine 10,1,6.13,.023
  mad 10,0,-.593
  mad 10,4,.181
  si 10,10
  pos 10,10
  sq 10,10
  quart 11,6
  affine 19,11,.584,.231
  prod 10,10,7
  rgb 10,.316,.112,.036
next stage

// v3 side, v4 reflected, v5 turn, v6 extension, v7 bend, v8 arm rise,
// v9 pitch and v10 lateral lean. Angles are in turns.
.macro paired
  instance 3,4,5
  scale 3,3,.5
  frintm.4s v4,v3
  diff 3,3,4
  affine 3,3,4,-1
.endm
.macro single
  instance 4,3,5
.endm
.macro dance
  affine 5,0,1.411,-.188
  sin1 6,0,1
  mad 5,6,-.132
  affine 6,0,-3.73,1.478
  smooth 6,6
  affine 7,0,3.69,-2.379
  smooth 7,7
  sum 6,6,7
  sin1 7,0,.5
  affine 7,7,-.117,.121
  affine 8,0,4.16,-.621
  smooth 8,8
  affine 9,0,3.41,-2.068
  smooth 9,9
  diff 8,8,9
  sin1 9,0,1,.031
  scale 9,9,.014
  mad 9,6,.051
  sin1 10,0,1,.129
  scale 10,10,.017
  mad 10,6,-.019
  affine 11,0,4.214,-3.142
  smooth 11,11
  mad 5,11,.078
  mad 9,11,-.027
  mad 8,11,.131
.endm
.macro tostage upper=1
  .if \upper == 1
    spin 16,17,10
    spin 17,18,9
  .endif
  spin 16,18,5
  diff 17,17,7
.endm
.macro lookingglass
  affine 11,17,-2,-1.57
  fma4 17,11,4
  affine 11,17,59,.72
  mad 11,0,.64
  si 11,11
  prod 11,11,4
  mad 16,11,.0061
  copy 23,4
.endm
.macro lowerlight
  affine 13,2,3.631,3.87
  sat 13,13
  affine 13,13,.421,-1
  one 14
  fma4 14,13,12
  prod 16,16,14
  prod 17,17,14
  prod 18,18,14
  opp 14,14
  spark 14,.016,.009,.011
.endm

kernel torso
  single
  dance
  affine 17,1,.612,-.063
  plus 11,17,-.016
  gauss 11,11,59
  affine 12,11,.096,.042
  plus 11,17,-.309
  gauss 11,11,49
  mad 12,11,.095
  plus 11,17,-.398
  gauss 11,11,427
  mad 12,11,.061
  plus 11,17,-.173
  gauss 11,11,137
  mad 12,11,.0018
  scale 11,1,11.13
  sat 11,11
  root 11,11
  prod 12,12,11
  co 13,2
  si 14,2
  prod 16,13,12
  prod 18,14,12
  scale 18,18,.621
  plus 11,17,-.438
  gauss 11,11,339
  prod 11,11,14
  mad 18,11,-.013
  plus 11,17,-.312
  gauss 11,11,431
  pos 13,14
  prod 11,11,13
  mad 18,11,.033
  plus 11,17,-.28
  gauss 11,11,66
  mad 18,11,.017
  mad 18,17,-.042
  copy 19,17
  copy 20,2
  zero 21
  zero 22
  tostage
  lookingglass
next torso

kernel mask
  single
  dance
  sin1 11,1,.5
  cos1 17,1,.5
  scale 17,17,.119
  co 12,2
  si 13,2
  affine 14,1,-.047,.104
  prod 16,11,12
  prod 16,16,14
  prod 18,11,13
  scale 18,18,.104
  // Chin, temple, brow and the tiny bridge of the nose in profile.
  plus 14,1,-.819
  gauss 14,14,31
  mad 18,14,.034
  plus 14,2,-.25
  gauss 14,14,2781
  plus 15,1,-.576
  gauss 15,15,121
  prod 15,15,14
  mad 18,15,.023
  plus 14,2,-.25
  gauss 14,14,134
  plus 15,1,-.479
  gauss 15,15,411
  prod 15,15,14
  mad 18,15,-.0067
  plus 14,1,-.669
  gauss 14,14,501
  mad 18,14,.0045
  plus 14,2,-.25
  ab 14,14
  plus 14,14,-.056
  gauss 14,14,1191
  plus 15,1,-.481
  gauss 15,15,541
  prod 14,14,15
  mad 18,14,-.0061
  copy 19,1
  copy 20,2
  one 21
  zero 22
  sin1 11,0,.811,.224
  affine 11,11,.019,-.059
  spin 17,18,11
  plus 17,17,.603
  plus 18,18,-.009
  tostage
  lookingglass
next mask

kernel chignon
  single
  dance
  sin1 11,1,.5
  cos1 17,1,.5
  co 12,2
  si 13,2
  prod 16,11,12
  scale 16,16,.057
  prod 18,11,13
  affine 18,18,.054,-.091
  affine 17,17,.051,.646
  copy 19,1
  copy 20,2
  zero 21
  zero 22
  tostage
  lookingglass
next chignon

// A smooth swept limb passes four joint positions. The local transverse frame
// comes from the derivative through the blend regions, never the view vector.
.macro joint n
  storev \n,16
  storev (\n+1),17
  storev (\n+2),18
.endm
.macro bone a,b,k
  loadv 20,\a
  loadv 21,(\a+1)
  loadv 22,(\a+2)
  loadv 13,\b
  loadv 14,(\b+1)
  loadv 15,(\b+2)
  diff 20,13,20
  diff 21,14,21
  diff 22,15,22
  plus 13,19,\k
  sq 14,13
  plus 14,14,.0094
  root 14,14
  sum 14,14,13
  scale 14,14,.5
  plus 13,13,-1
  sq 15,13
  plus 15,15,.0094
  root 15,15
  sum 15,15,13
  scale 15,15,.5
  diff 14,14,15
  fma4 16,20,14
  fma4 17,21,14
  fma4 18,22,14
  plus 13,13,.5
  gauss 13,13,3.91
  fma4 11,20,13
  fma4 12,21,13
  fma4 23,22,13
.endm
.macro sweep arm
  loadv 16,0
  loadv 17,1
  loadv 18,2
  zero 11
  zero 12
  zero 23
  scale 19,1,3
  bone 0,3,0
  bone 3,6,-1
  bone 6,9,-2
  unit3 11,12,23
  neg 13,12
  copy 14,11
  zero 15
  unit3 13,14,15
  prod 20,23,14
  neg 20,20
  prod 21,23,13
  prod 22,11,14
  fmls.4s v22,v12,v13
  .if \arm == 1
    affine 15,19,-.0074,.0377
    plus 24,19,-.208
    gauss 24,24,7.1
    mad 15,24,.0131
    plus 24,19,-.97
    gauss 24,24,11.1
    mad 15,24,-.0031
    plus 24,19,-1.29
    gauss 24,24,17.1
    mad 15,24,.0047
    plus 24,19,-1.97
    gauss 24,24,19
    mad 15,24,-.0067
    plus 24,19,-2.37
    gauss 24,24,18
    mad 15,24,.0047
    affine 24,19,-9.47,25.44
    smooth 24,24
    prod 15,15,24
    affine 24,19,9.31,.43
    smooth 24,24
    prod 15,15,24
  .else
    affine 15,19,-.0191,.069
    plus 24,19,-.201
    gauss 24,24,6.7
    mad 15,24,.011
    plus 24,19,-.93
    gauss 24,24,7.7
    mad 15,24,-.012
    plus 24,19,-1.34
    gauss 24,24,11.9
    mad 15,24,.0047
    plus 24,19,-1.877
    gauss 24,24,9.17
    mad 15,24,-.0117
    plus 24,19,-2.527
    gauss 24,24,8.63
    mad 15,24,.0093
  .endif
  affine 24,19,-2.17,6.513
  sat 24,24
  root 24,24
  prod 15,15,24
  co 24,2
  si 25,2
  prod 24,24,15
  prod 25,25,15
  fma4 16,13,24
  fma4 17,14,24
  fma4 16,20,25
  fma4 17,21,25
  fma4 18,22,25
  copy 20,2
  zero 21
  copy 22,3
.endm

.macro developpe
  // Upper arms open into a rounded fifth position.
  scale 16,3,.127
  li 17,.393
  zero 18
  joint 0
  cos1 14,0,.5
  prod 14,14,3
  affine 15,8,-.74,1
  prod 14,14,15
  affine 11,8,-.247,.872
  prod 11,11,3
  affine 12,8,.584,.112
  mad 12,14,.371
  prod 13,15,3
  affine 13,13,.411,.121
  affine 20,0,4.214,-3.142
  smooth 20,20
  affine 21,3,-.5,.5
  prod 20,20,21
  mad 13,20,-.467
  unit3 11,12,13
  mad 16,11,.261
  mad 17,12,.261
  mad 18,13,.261
  joint 3
  affine 11,8,-1.452,.836
  prod 11,11,3
  affine 12,8,.61,.18
  mad 12,14,.536
  prod 13,15,3
  affine 13,13,.491,.141
  mad 13,20,-.391
  unit3 11,12,13
  mad 16,11,.239
  mad 17,12,.239
  mad 18,13,.239
  joint 6
  affine 11,8,-1.728,.881
  prod 11,11,3
  affine 12,8,.191,-.103
  mad 12,14,.47
  affine 13,15,.314,-.066
  prod 13,13,3
  unit3 11,12,13
  mad 16,11,.117
  mad 17,12,.117
  mad 18,13,.117
  joint 9
.endm

kernel portdebras
  paired
  dance
  developpe
  sweep 1
  tostage
  lookingglass
next portdebras

kernel pointe
  paired
  dance
  fcmp s3,#0.0
  b.lt Lfreeleg
  li 16,.022
  zero 17
  zero 18
  joint 0
  root 11,7
  affine 16,11,.211,.007
  affine 17,7,.584,-.322
  affine 18,11,.338,-.014
  joint 3
  li 16,.002
  affine 17,7,.814,-.649
  li 18,-.033
  joint 6
  zero 16
  plus 17,7,-.793
  li 18,.0016
  joint 9
  b Llegready
Lfreeleg:
  li 16,-.103
  zero 17
  zero 18
  joint 0
  affine 11,6,.121,-.338
  affine 12,6,-.036,-.089
  affine 13,6,-.337,.073
  unit3 11,12,13
  mad 16,11,.343
  mad 17,12,.343
  mad 18,13,.343
  joint 3
  affine 11,6,-1.532,.898
  affine 12,6,.176,-.456
  affine 13,6,-.886,.113
  unit3 11,12,13
  mad 16,11,.317
  mad 17,12,.317
  mad 18,13,.317
  joint 6
  affine 11,6,-1.316,.724
  affine 12,6,.439,-.721
  affine 13,6,-.984,.153
  unit3 11,12,13
  mad 16,11,.141
  mad 17,12,.141
  mad 18,13,.141
  joint 9
Llegready:
  sweep 0
  tostage 0
  lookingglass
next pointe

kernel skirt
  single
  dance
  affine 11,2,1,.077
  mad 11,1,-.077
  sin1 12,11,11,.13
  sin1 13,11,5,.46
  mad 12,13,.391
  affine 14,8,.133,.228
  mad 14,12,.023
  prod 14,14,1
  plus 14,14,.109
  co 15,11
  si 13,11
  prod 16,15,14
  prod 18,13,14
  affine 17,8,.069,-.252
  mad 17,12,.033
  mad 17,13,.011
  mad 17,15,-.037
  prod 17,17,1
  plus 17,17,.143
  copy 19,1
  copy 20,2
  zero 21
  zero 22
  tostage
  lookingglass
next skirt

.macro drape
  // A residual motion rather than a rotation of the finished fabric.
  mad 0,1,-.327
  dance
  developpe
  loadv 16,6
  loadv 17,7
  loadv 18,8
  tostage
  plus 11,5,-.143
  mad 11,1,-.164
  si 12,11
  co 13,11
  sin1 14,1,.5
  affine 15,1,1.219,0
  mad 15,14,.351
  prod 15,15,3
  fma4 16,15,13
  fma4 18,15,12
  affine 11,5,1.43,.13
  mad 11,1,1.488
  mad 11,3,.124
  si 12,11
  affine 12,12,.227,-.277
  diff 12,12,17
  smooth 13,1
  fma4 17,13,12
  sin1 12,11,2.72
  prod 12,12,14
  mad 17,12,.084
  // The upstage veil lifts as the free leg unfolds in the last arabesque.
  affine 12,0,5.763,-4.759
  mad 12,1,1.8845
  smooth 12,12
  affine 13,3,.5,.5
  prod 12,12,13
  plus 13,16,-.682
  gauss 13,13,5.71
  prod 12,12,13
  scale 13,1,4.8
  smooth 13,13
  prod 12,12,13
  mad 17,12,.553
  // Lift the silk behind the crown, leaving the face clear during the turn.
  ab 12,16
  affine 12,12,-6.74,2.351
  smooth 12,12
  affine 13,17,6.631,-1.604
  smooth 13,13
  prod 12,12,13
  scale 13,1,11.33
  smooth 13,13
  prod 12,12,13
  plus 13,18,.196
  pos 13,13
  fmls.4s v18,v13,v12
.endm

kernel trainveil
  paired
  drape
  // Pleats roll through the width as the silk unwinds in the wake.
  affine 11,2,1,-.5
  affine 12,1,-.671,.21
  mad 12,3,.777
  mad 12,0,.534
  mad 12,2,.133
  si 13,12
  co 15,12
  affine 20,14,.186,.026
  mad 20,1,.047
  affine 12,1,-11.61,11.61
  smooth 12,12
  prod 20,20,12
  prod 20,20,11
  prod 21,13,20
  prod 22,15,20
  sin1 11,2,2.81
  prod 11,11,14
  mad 22,11,.016
  co 12,5
  si 13,5
  fma4 16,21,12
  fma4 18,21,13
  sum 17,17,22
  copy 19,1
  copy 20,2
  one 21
  copy 22,3
  lookingglass
next trainveil

.macro glaze
  reflection
  opp 13,23
  sq 13,13
  affine 14,5,-.627,.371
  mad 14,6,.24
  pos 14,14
  prod 15,14,13
  spark 13,.123,.053,.039
  spark 15,1.027,.513,.131
  plus 13,20,.742
  gauss 13,13,81
  plus 14,21,-.403
  gauss 14,14,16
  prod 13,13,14
  spark 13,.383,.221,.072
  plus 13,20,-.834
  gauss 13,13,113
  plus 14,21,-.147
  gauss 14,14,9
  prod 13,13,14
  spark 13,.068,.082,.167
.endm

material bodice
  affine 11,6,.013,.018
  tint 11,.717,.147,.297
  sin1 11,9,31
  pos 11,11
  quart 11,11
  spark 11,.014,.003,.004
  plus 11,4,-.163
  gauss 11,11,4931
  spark 11,.283,.106,.017
  sin1 11,9,7,.21
  affine 11,11,.037,.283
  diff 11,11,4
  gauss 11,11,2319
  spark 11,.089,.031,.007
  plus 11,4,-.477
  gauss 11,11,5329
  spark 11,.416,.157,.033
  sin1 11,9,2,.25
  affine 11,11,.037,.356
  diff 11,11,4
  gauss 11,11,8294
  spark 11,.202,.061,.021
  glaze
  lowerlight
coat bodice

material bronze
  storev 0,13
  storev 1,14
  storev 2,15
  affine 11,6,.019,.022
  tint 11,.768,.437,.369
  plus 11,4,-1.946
  gauss 11,11,397
  spark 11,.267,.097,.016
  // Incised hairline, ending in a fine band of gold.
  si 11,9
  affine 11,11,-.157,.483
  diff 11,11,4
  gauss 13,11,8426
  prod 13,13,10
  affine 11,11,49,.182
  sat 11,11
  prod 11,11,10
  mix3 11,.003,.002,.007
  spark 13,.16,.064,.011
  // An obsidian visor with chased gold filigree.
  plus 11,9,-.25
  ab 11,11
  affine 14,11,-26,6.17
  sat 14,14
  prod 14,14,10
  sin1 13,11,3,.07
  affine 13,13,.037,.504
  diff 13,4,13
  ab 13,13
  affine 15,13,-91,5.47
  sat 15,15
  prod 15,15,14
  mix3 15,.001,.002,.006
  plus 13,13,-.059
  gauss 13,13,16921
  prod 13,13,14
  spark 13,.471,.189,.031
  sin1 13,11,31
  pos 13,13
  quart 13,13
  prod 13,13,15
  spark 13,.077,.028,.006
  loadv 13,0
  loadv 14,1
  loadv 15,2
  glaze
  lowerlight
coat bronze

material lacquer
  sin1 11,9,15,.33
  affine 11,11,.006,.013
  tint 11,.734,.217,.089
  glaze
  lowerlight
coat lacquer

material balletshoe
  affine 11,6,.013,.016
  tint 11,.567,.312,.461
  affine 11,4,9,-18.361
  sat 11,11
  mix3 11,.113,.014,.012
  plus 11,4,-2.146
  gauss 11,11,68
  spark 11,.184,.061,.023
  glaze
  lowerlight
coat balletshoe

material silk
  // Ruby satin. A directional highlight follows the moving pleats.
  reflection
  affine 13,5,-.41,.387
  mad 13,6,.466
  pos 13,13
  sq 13,13
  tint 13,.443,.026,.019
  plus 16,16,.124
  plus 17,17,.002
  plus 18,18,.009
  plus 13,21,-.486
  gauss 13,13,48
  spark 13,.691,.093,.018
  plus 13,20,.741
  gauss 13,13,47
  spark 13,.551,.102,.054
  opp 13,23
  quart 13,13
  spark 13,.497,.063,.067
  plus 13,9,-.5
  ab 13,13
  plus 13,13,-.469
  gauss 13,13,1631
  prod 13,13,10
  plus 14,4,-.963
  gauss 14,14,4337
  opp 15,10
  prod 14,14,15
  sum 13,13,14
  spark 13,.773,.286,.058
  sin1 13,9,17,.217
  affine 13,13,.034,.833
  diff 13,13,4
  gauss 13,13,3093
  prod 13,13,15
  spark 13,.266,.132,.029
  lowerlight
coat silk

kernel footlights
  affine 10,2,1,-.5
  scale 16,10,8.617
  quart 11,6
  affine 17,11,.036,-.784
  sq 11,10
  affine 18,11,4.27,-1.623
  quart 19,3
  affine 19,19,5.74,1.03
  quart 10,4
  sin1 11,0,.537,.214
  affine 11,11,.317,.579
  prod 10,10,11
  rgb 10,1.789,.893,.297
next footlights

kernel fingers
  instance 3,4,5
  affine 6,3,.2,.0004
  frintm.4s v6,v6
  mad 3,6,-5
  storev 12,3
  scale 3,6,.5
  frintm.4s v4,v3
  diff 3,3,4
  affine 3,3,4,-1
  dance
  developpe
  loadv 11,6
  loadv 12,7
  loadv 13,8
  diff 16,16,11
  diff 17,17,12
  diff 18,18,13
  neg 14,17
  copy 15,16
  zero 19
  unit3 14,15,19
  neg 20,18
  prod 20,20,15
  prod 21,18,14
  prod 22,16,15
  fmls.4s v22,v17,v14
  unit3 20,21,22
  loadv 19,12
  plus 23,19,-1.526
  ab 23,23
  affine 23,23,-.066,.634
  affine 24,19,1,-3
  sat 24,24
  mad 23,24,-.134
  prod 23,23,1
  plus 23,23,.431
  mad 23,24,-.131
  fma4 11,23,16
  fma4 12,23,17
  fma4 13,23,18
  affine 23,19,.0091,-.0135
  affine 25,1,.357,.811
  prod 23,23,25
  sin1 16,1,.5
  pos 16,16
  root 16,16
  affine 24,24,.0012,.0058
  prod 16,16,24
  co 17,2
  si 18,2
  fma4 23,17,16
  prod 18,18,16
  fma4 11,23,14
  fma4 12,23,15
  fma4 11,18,20
  fma4 12,18,21
  fma4 13,18,22
  copy 16,11
  copy 17,12
  copy 18,13
  copy 19,1
  copy 20,2
  zero 21
  zero 22
  tostage
  lookingglass
next fingers

kernel epaulet
  paired
  dance
  developpe
  loadv 16,0
  loadv 17,1
  loadv 18,2
  loadv 11,3
  loadv 12,4
  loadv 13,5
  diff 11,11,16
  diff 12,12,17
  diff 13,13,18
  mad 16,11,.073
  mad 17,12,.073
  mad 18,13,.073
  sin1 11,1,.5
  cos1 12,1,.5
  si 13,2
  co 14,2
  prod 13,13,11
  prod 14,14,11
  mad 16,14,.061
  mad 17,12,.053
  mad 18,13,.057
  copy 19,1
  copy 20,2
  zero 21
  zero 22
  tostage
  lookingglass
next epaulet

material brocade
  affine 11,6,.058,.127
  tint 11,1.131,.044,.018
  sin1 11,9,11,.113
  affine 11,11,.094,.481
  diff 11,11,4
  gauss 11,11,126
  spark 11,.443,.197,.017
  glaze
  lowerlight
coat brocade

kernel gleam
  storev 13,1
  storev 14,5
  storev 15,6
  storev 16,7
  storev 17,8
  storev 18,9
  scale 15,3,.303
  storev 19,15
  diff 0,0,15
  affine 1,4,-.358,.984
  param 3,0
  drape
  loadv 1,13
  loadv 11,14
  loadv 12,15
  loadv 13,16
  loadv 14,17
  loadv 6,18
  loadv 15,19
  affine 11,11,2.63,-1.29
  affine 12,12,1.91,-.631
  affine 13,13,2.36,-1.183
  fma4 16,11,15
  fma4 17,12,15
  fma4 18,13,15
  sq 11,15
  mad 17,11,-3.77
  affine 12,17,39,30.41
  sat 12,12
  affine 11,15,-3.3,1
  prod 11,11,12
  quart 19,14
  affine 19,19,2.01,.614
  prod 19,19,11
  prod 11,11,6
  rgb 11,1.743,.598,.117
next gleam
