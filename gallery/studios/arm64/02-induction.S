#include "vector.inc"

// Two moving poles in a wafer of dark, polished magnetic oil.
plate 2
  .float -17,29,-3,4.55,2.39,-.23,.24,0
  .float 11,32,4,4.22,2.43,.29,.23,-.03
  .float .12,26,.87,.135,.39,1.02,2.3,3.30
  sheet flux,oil,560,716
finish

kernel flux
  affine 10,1,2,-1
  affine 11,2,2,-1
  quart 12,10
  quart 13,11
  prod 12,12,10
  prod 13,13,11
  scale 16,10,2.04
  mad 16,12,3.86
  affine 18,11,1.91,-.21
  mad 18,13,3.6
  // The poles approach, lock and then draw apart.
  cos1 10,0,1
  sin1 11,0,1
  affine 12,10,.61,.5
  scale 13,11,.36
  affine 14,0,-.87,.4
  sum 15,16,14
  diff 17,15,12
  diff 19,18,13
  sq 17,17
  fma4 17,19,19
  sum 14,15,12
  sum 19,18,13
  sq 14,14
  fma4 14,19,19
  scale 19,17,2.56
  fall 19,19
  scale 14,14,2.1
  fall 14,14
  mad 19,14,.79
  // Rosensweig cells. Three ripples meet at sixty degrees.
  copy 12,16
  mad 12,11,.135
  copy 13,18
  mad 13,10,.14
  sin1 14,18,.53
  mad 12,14,.023
  sin1 15,16,.48
  mad 13,15,.026
  cos1 14,12,2.7
  cos1 15,12,1.35
  cos1 11,13,2.3382686
  fma4 14,11,15
  fma4 14,11,15
  affine 14,14,.2222222,.3333333
  // An acute tip above a bulbous root
  sq 13,14
  sq 15,13
  scale 17,14,.28
  mad 17,13,.28
  mad 17,15,.22
  sq 15,15
  mad 17,15,.22
  affine 12,10,.145,.49
  prod 17,17,12
  prod 17,17,19
  mad 17,19,.116
  // Radial waves in the low field
  sq 14,16
  fma4 14,18,18
  root 14,14
  mad 14,0,-1.08
  sin1 15,14,2.43
  mad 17,15,.0032
  copy 20,19
  copy 21,17
  zero 22
next flux

material oil
  reflection
  // The broad gold strip and its bright edges
  scale 24,20,.68
  mad 24,21,.53
  mad 24,22,-.41
  plus 24,24,-.263
  gauss 10,24,76
  gauss 11,24,1030
  affine 12,22,-2.95,.32
  sat 12,12
  prod 10,10,12
  prod 11,11,12
  tint 10,1.76,.62,.127
  spark 11,5.52,3.51,1.375
  // A cool source on the opposite wall
  scale 24,20,.832
  mad 24,21,-.14
  mad 24,22,.441
  plus 24,24,.18
  gauss 10,24,124
  gauss 11,24,1080
  affine 12,22,-1.6,.71
  sat 12,12
  prod 10,10,12
  prod 11,11,12
  spark 10,.089,.37,.896
  spark 11,.75,1.53,2.47
  // Narrow strip lights overhead
  scale 24,21,.9
  mad 24,22,-.14
  plus 24,24,-.728
  gauss 10,24,411
  spark 10,.79,1.03,1.4
  scale 24,20,.95
  mad 24,21,.48
  plus 24,24,-.05
  gauss 10,24,670
  affine 11,21,4,-.28
  sat 11,11
  prod 10,10,11
  spark 10,.61,.561,.491
  // Ground occludes the windows. Deep troughs retain very little reflection.
  affine 10,21,2.4,.531
  mad 10,9,-.415
  mad 10,2,1.17
  smooth 10,10
  affine 10,10,.962,.038
  opp 11,23
  quart 11,11
  affine 11,11,.43,.46
  prod 10,10,11
  prod 16,16,10
  prod 17,17,10
  prod 18,18,10
  // Reflected light grazes the shoulders of the oil.
  affine 10,6,-2.9,2.93
  sat 10,10
  scale 11,20,.9
  mad 11,21,-.16
  plus 11,11,-.54
  gauss 12,11,91
  prod 12,12,10
  gauss 11,11,1180
  prod 11,11,10
  spark 12,.75,.23,.052
  spark 11,2.21,1.15,.42
  scale 11,20,.87
  mad 11,21,.12
  plus 11,11,.72
  gauss 12,11,49
  prod 12,12,10
  gauss 11,11,531
  prod 11,11,10
  spark 12,.04,.17,.595
  spark 11,.52,1.31,2.49
  scale 11,22,1.03
  mad 11,21,.35
  plus 11,11,-.48
  gauss 12,11,520
  prod 12,12,10
  spark 12,.18,.19,.21
  // Charcoal blue oil, mild wrap and specular grazing line
  affine 11,21,.5,.52
  spark 11,.0036,.0076,.014
  gauss 11,23,184
  spark 11,.061,.082,.113
coat oil
