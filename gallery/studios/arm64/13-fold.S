#include "vector.inc"

// A small theatre. The blue sea consists of 49 individually bevelled sheets.
// The folds of each crane are triangles hinged around two longitudinal axes.
plate 13
  .float -2.1,3.7,0,4.74,1.927,-.21,.162,0
  .float 5.2,7.8,0,4.61,1.931,.103,.196,0
  .float .26,3.01,.989,.062,.091,.498,6.8,3.19
  pass sunprint,2,0,0
  sheet islands,inkstone,7,600,517,0,0,0,0,0,0,0,0,0,7
  sheet breakers,gouache,11,592,905,0,0,0,0,0,0,0,0,0,49
  sheet crane,washi,2,2,151,.42,-2.66,-.039,-2.6,.137,0,0,0,0,36
  sheet crane,washi,2,2,152,.36,-3.51,.191,-2.9,.391,0,0,0,0,36
  sheet crane,washi,2,2,153,.39,-1.834,.469,-2.1,.247,0,0,0,0,36
  sheet crane,washi,2,2,154,.56,-1.672,-.17,-1.41,.614,0,0,0,0,36
  sheet crane,washi,2,2,155,1,0,0,.312,0,0,0,0,0,36
  pass leafgold,1,1261,4,39
finish

kernel sunprint
  affine 10,2,.913,.742
  tint 10,1.435,1.048,.649
  affine 10,1,1.77778,-1.16
  mad 10,0,.249
  affine 11,2,1,-.344
  mad 11,0,.096
  sq 12,10
  fma4 12,11,11
  root 12,12
  // Fine gold tooling pressed around the edge.
  sin1 13,12,17,.139
  pos 13,13
  quart 13,13
  quart 13,13
  plus 14,12,-.471
  gauss 14,14,6
  prod 13,13,14
  scale 13,13,.36
  mix3 13,.751,.347,.067
  plus 13,12,-.253
  gauss 13,13,46313
  mix3 13,.776,.377,.094
  // Vermilion disc with irregular paper grain.
  affine 13,12,-741,168.3
  smooth 13,13
  mix3 13,1.66,.063,.014
  affine 14,11,1.44,.36
  prod 14,14,13
  spark 14,.44,.062,.006
  scale 10,1,1513
  scale 11,2,893
  hash2 10,10,11
  affine 10,10,.159,.921
  prod 16,16,10
  prod 17,17,10
  prod 18,18,10
  zero 19
next sunprint,1

kernel islands
  instance 3,4,5
  affine 16,1,13,-6.5
  affine 18,4,3.76,-6.36
  mad 18,2,.164
  affine 17,4,-.738,.522
  affine 10,16,.077,-.121
  mad 10,4,.863
  mad 10,5,.371
  si 11,10
  mad 17,11,.231
  sin1 12,10,4.18,.682
  mad 17,12,.133
  sin1 13,10,8.316
  mad 17,13,.053
  sin1 13,10,19.73,.42
  mad 17,13,.026
  sin1 13,10,52.73
  mad 17,13,.0081
  // Distant hills are hatched and cut with uneven ridges.
  affine 10,16,27,.318
  hash2 10,10,3
  mad 17,10,.021
  sq 12,2
  mad 17,12,-1.352
  copy 19,4
  copy 20,2
  copy 21,5
  copy 22,10
next islands

material inkstone
  opp 10,4
  sq 10,10
  tint 10,.873,.822,.647
  plus 16,16,.152
  plus 17,17,.252
  plus 18,18,.258
  mad 16,11,.015
  mad 17,11,.018
  mad 18,11,.017
  affine 10,9,-.71,1.043
  prod 16,16,10
  prod 17,17,10
  prod 18,18,10
  gauss 10,9,126
  spark 10,.249,.183,.081
coat inkstone

kernel breakers
  instance 3,4,5
  affine 16,1,10.62,-5.31
  affine 18,4,4.935,-2.59
  affine 17,4,-.374,-.139
  // Surface wave moving towards the right. Compress the horizontal spacing
  // where the crest is steepest, like a Gerstner wave.
  affine 10,16,.384,-.386
  mad 10,18,.188
  mad 10,0,-.93
  sin1 11,18,.278,.11
  mad 10,11,.068
  sin1 11,0,.807,.082
  mad 10,11,.087
  co 11,10
  si 12,10
  affine 13,18,1,.014
  gauss 13,13,.41
  affine 14,13,.243,.096
  fma4 17,11,14
  prod 12,12,14
  mad 16,12,-.816
  // Smaller waves cross at an angle.
  affine 10,16,.73,.209
  mad 10,18,-.283
  mad 10,0,.517
  co 11,10
  si 12,10
  mad 17,11,.103
  mad 16,12,-.046
  prod 14,11,11
  mad 17,14,.036
  affine 10,16,1.49,.013
  mad 10,18,.161
  mad 10,0,-.611
  si 11,10
  mad 17,11,.031
  mad 17,5,.0067
  // Bevel, rolled face, then a straight edge down into the frame.
  sq 12,2
  scale 12,12,.927
  mad 12,2,.043
  prod 13,12,12
  mad 12,13,.419
  diff 17,17,12
  sin1 13,2,.477
  mad 18,13,.041
  copy 19,4
  copy 20,12
  copy 21,3
  copy 22,5
  copy 23,1
next breakers

material gouache
  // Pigment gets darker towards the camera. A narrow gilt bevel occasionally
  // catches the light from the side of the stage.
  opp 13,4
  sq 13,13
  affine 14,11,.23,.84
  prod 13,13,14
  tint 13,.096,.326,.386
  plus 16,16,.006
  plus 17,17,.023
  plus 18,18,.084
  affine 14,5,-.531,.88
  mad 14,6,.264
  scale 15,9,16.3
  fall 15,15
  affine 15,15,.756,.271
  prod 14,14,15
  prod 16,16,14
  prod 17,17,14
  prod 18,18,14
  scale 13,10,.25
  fract 13,13
  gauss 13,13,471
  affine 14,1,.217,.044
  mad 14,4,.821
  mad 14,0,-.467
  si 14,14
  affine 14,14,.48,.522
  gauss 15,9,12224
  prod 15,15,14
  prod 13,13,15
  spark 15,.037,.124,.152
  spark 13,1.357,.651,.154
  affine 14,1,.88,.34
  mad 14,4,1.931
  mad 14,0,-2.093
  si 14,14
  pos 14,14
  quart 14,14
  quart 14,14
  prod 14,14,15
  spark 14,.121,.27,.299
coat gouache

// The folded bird is an indexed catalogue of triangles. Each vertex carries
// the three undeformed coordinates and a weight for the wing hinge.
.section __TEXT,__const
.p2align 4
Lbird:
.macro flank s
  .float 0,.149,0,0, .213,0,0,0, 0,0,\s\().091,0
  .float 0,.149,0,0, 0,0,\s\().091,0, -.217,0,0,0
  .float 0,-.112,0,0, 0,0,\s\().091,0, .213,0,0,0
  .float 0,-.112,0,0, -.217,0,0,0, 0,0,\s\().091,0
  .float .164,-.04,0,0, .383,.372,0,0, .126,.037,\s\().036,0
  .float .126,.037,\s\().036,0, .383,.372,0,0, .096,.052,0,0
  .float .364,.328,0,0, .383,.372,0,0, .411,.338,\s\().016,0
  .float .411,.338,\s\().016,0, .383,.372,0,0, .565,.228,0,0
  .float .364,.328,0,0, .411,.338,\s\().016,0, .565,.228,0,0
  .float -.086,.073,0,0, -.637,.316,0,0, -.154,.018,\s\().043,0
  .float -.154,.018,\s\().043,0, -.637,.316,0,0, -.193,-.052,0,0
  .float .15,.027,\s\().023,0, -.119,.025,\s\().036,0, -.026,.075,\s\().264,1
  .float -.119,.025,\s\().036,0, -.164,-.011,\s\().356,1, -.026,.075,\s\().264,1
  .float -.026,.075,\s\().264,1, -.164,-.011,\s\().356,1, -.311,.023,\s\().799,1
  .float .15,.027,\s\().023,0, -.026,.075,\s\().264,1, .031,.017,\s\().369,1
  .float .031,.017,\s\().369,1, -.026,.075,\s\().264,1, -.311,.023,\s\().799,1
  .float .15,.027,\s\().023,0, .031,.017,\s\().369,1, -.311,.023,\s\().799,1
  .float -.119,.025,\s\().036,0, -.164,-.011,\s\().356,1, -.311,.023,\s\().799,1
.endm
flank -
flank

.macro component r,j
  dup v\r\().4s,v10.s[\j]
  dup v27.4s,v11.s[\j]
  dup v28.4s,v12.s[\j]
  diff 27,27,\r
  diff 28,28,\r
  fma4 \r,27,6
  fma4 \r,28,7
.endm

kernel crane
  instance 3,4,5
  fcvtzu w10,s3
  add x10,x10,x10,lsl #1
  adrp x11,Lbird@PAGE
  add x11,x11,Lbird@PAGEOFF
  add x11,x11,x10,lsl #4
  ldp q10,q11,[x11]
  ldr q12,[x11,#32]
  prod 6,1,2
  scale 6,6,-.5
  sum 7,2,6
  sum 6,1,6
  component 16,0
  component 17,1
  component 18,2
  component 19,3
  param 6,4
  mad 6,0,2.327
  si 7,6
  affine 7,7,.106,.036
  prod 7,7,19
  fcmlt.4s v8,v18,#0.0
  neg 9,7
  bsl.16b v8,v7,v9
  spin 17,18,8
  sin1 7,0,.736,.079
  scale 7,7,.083
  spin 17,18,7
  sin1 7,0,1.25,.641
  scale 7,7,.031
  spin 16,17,7
  sin1 7,0,.623,.189
  scale 7,7,.064
  spin 16,18,7
  param 7,0
  prod 16,16,7
  prod 17,17,7
  prod 18,18,7
  param 8,1
  param 9,2
  param 10,3
  sum 16,16,8
  sum 17,17,9
  sum 18,18,10
  affine 8,0,2.511,-1.311
  sum 16,16,8
  sin1 8,0,.527,.014
  affine 8,8,.183,.398
  sum 17,17,8
  sin1 8,6,1,.152
  mad 17,8,-.061
  sin1 8,0,.656,-.101
  mad 18,8,.368
  scale 19,3,.055555556
  fract 19,19
  scale 19,19,18
  frintn.4s v19,v19
  copy 20,5
  copy 21,7
  zero 22
next crane

material washi
  scale 12,6,.52
  mad 12,5,-.391
  mad 12,7,.46
  affine 12,12,.776,.431
  affine 11,9,.268,.834
  prod 12,12,11
  pos 12,12
  tint 12,.022,.088,.107
  plus 16,16,.0013
  plus 17,17,.003
  plus 18,18,.013
  plus 11,4,-7.5
  ab 11,11
  affine 11,11,-4,4
  sat 11,11
  plus 13,4,-15.9
  sat 13,13
  sum 11,11,13
  sat 11,11
  mix3 11,1.18,.412,.028
  plus 11,4,-16
  gauss 11,11,12
  mix3 11,1.44,.187,.014
  plus 11,4,-11
  gauss 11,11,12
  mix3 11,.877,.556,.157
  plus 11,4,-5
  gauss 11,11,22
  mix3 11,1.02,.471,.057
  plus 11,4,-7.5
  ab 11,11
  affine 11,11,-4,4
  sat 11,11
  mix3 11,.004,.008,.016
  affine 11,10,-1.24,1.23
  sat 11,11
  mix3 11,.049,.072,.079
coat washi

kernel leafgold
  affine 16,3,5.617,-2.85
  mad 16,0,.184
  affine 17,4,1.43,-.773
  mad 17,0,.203
  affine 18,5,4.71,-2.43
  quart 19,6
  affine 19,19,2.53,.461
  affine 10,7,1.56,-.33
  mad 10,0,1.5
  si 10,10
  pos 10,10
  sq 10,10
  rgb 10,1.441,.831,.243
next leafgold
