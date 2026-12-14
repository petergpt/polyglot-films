#include "vector.inc"

plate 1
  .float -8,-3,-4,4.18,1.98,0,-.053,0
  .float 8,-16,2,4.035,2,0,.162,0
  .float .06,11,1,.57,.62,1.62,2.6,3.24
  pass tide,2,0,0
  pass marine_snow,1,1800,4,840
  // Siblings beyond the focal plane
  pass bell,0,560,68,6,-1.68,-.22,-1.36,.47,.55,.26
  pass veil,0,100,100,83,-1.68,-.22,-1.36,.47,.55,.26
  pass lace,0,222,88,723,-1.68,-.22,-1.36,.47,.55,.26
  pass bell,0,540,72,945,2.35,-.05,-2.05,.53,.78,.20
  pass veil,0,120,112,95,2.35,-.05,-2.05,.53,.78,.20
  pass lace,0,200,96,109,2.35,-.05,-2.05,.53,.78,.20
  // x,y,z offsets, magnification, local phase and intensity
  pass bell,0,1560,132,23,0,.16,0,1,0,1
  pass seam,0,23,684,74,0,.16,0,1,0,1
  pass lacework,0,330,128,14,0,.16,0,1,0,1
  pass veil,0,288,192,44,0,.16,0,1,0,1
  pass lace,0,840,180,98,0,.16,0,1,0,1
  pass blossom,0,428,96,11,0,.16,0,1,0,1
finish

kernel tide
  scale 10,2,.24
  mad 10,1,.8
  mad 10,0,-.08
  sin1 11,10,2.1
  sin1 12,10,5.73
  sin1 13,10,22.011
  mad 11,12,.55
  mad 11,13,.15
  sin1 15,10,46.532
  mad 11,15,.111
  affine 11,11,.329,.50
  opp 12,2
  sq 12,12
  prod 11,11,12
  plus 13,10,-.64
  gauss 13,13,19
  prod 11,11,13
  // underwater light
  affine 16,12,.001,.002
  affine 17,12,.008,.002
  affine 18,12,.033,.019
  mad 16,11,.005
  mad 17,11,.092
  mad 18,11,.209
  zero 19
next tide,1

kernel marine_snow
  affine 16,3,5.4,-2.7
  affine 17,4,3.8,-1.7
  affine 18,5,5.4,-3.2
  affine 10,6,.17,.05
  fmls.4s v17,v10,v0
  mad 16,0,-.16
  sum 10,0,5
  si 11,10
  mad 16,11,.028
  quart 10,7
  affine 19,10,2.35,.25
  affine 12,11,.32,.84
  prod 12,12,8
  rgb 12,.13,.77,1.31
next marine_snow

// All parts share a pulse but the waist and distal veil lag the crown.
// v10 = angular coordinate, v11 = pulse phase, v12 = contraction
.macro beat
  param 11,4
  mad 11,0,2.25
  plus 11,11,.06
  si 12,11
  affine 12,12,.49,.5
.endm
.macro transplant
  // Roll the whole swimmer into the direction of travel.
  sin1 10,0,.75,.05
  affine 10,10,-.021,-.057
  spin 16,17,10
  param 13,3
  prod 16,16,13
  prod 17,17,13
  prod 18,18,13
  prod 19,19,13
  param 10,0
  param 11,1
  param 12,2
  affine 14,0,.91,-.35
  fma4 10,14,13
  affine 14,0,.36,-.17
  param 15,4
  mad 15,0,2.25
  co 15,15
  mad 14,15,-.051
  fma4 11,14,13
  sum 16,16,10
  sum 17,17,11
  sum 18,18,12
  param 13,5
  dim 13
.endm

kernel bell
  beat
  // Curved glass umbrella with wavelets travelling around the skirt.
  plus 10,2,.02
  mad 10,0,.08
  diff 13,11,1
  scale 13,13,.075
  mad 13,10,8
  si 14,13
  scale 15,13,4
  si 15,15
  scale 13,14,.026
  mad 13,15,.007
  mad 13,3,.012
  quart 15,1
  prod 13,13,15
  affine 16,12,.063,.252
  prod 16,16,1
  si 17,16
  co 16,16
  affine 18,12,-.12,.685
  sum 18,18,13
  prod 18,18,17
  affine 17,12,.068,.45
  prod 17,17,16
  mad 17,13,-1
  mad 17,12,.06
  // Bright radial veins and scalloped rim, modulated by curvature.
  sin1 16,10,8
  quart 16,16
  quart 16,16
  prod 16,16,16
  affine 19,16,.31,.28
  plus 24,1,-.97
  gauss 24,24,1850
  mad 19,24,.5
  prod 25,1,3
  scale 25,25,.54
  prod 25,25,25
  mad 25,16,.21
  scale 15,1,.052
  sum 25,25,15
  rgb 25,.11,.68,1.03
  light 24,.8,.24,.46
  // Travelling flush 
  scale 13,1,.63
  mad 13,11,-1
  mad 13,14,.02
  co 13,13
  pos 13,13
  quart 13,13
  quart 13,13
  prod 13,13,25
  light 13,.77,.87,.38
  // Point of view weighting reduces internal reflections.
  si 16,10
  affine 13,16,.29,.57
  dim 13
  prod 16,16,18
  co 13,10
  prod 18,18,13
  transplant
next bell

// Evaluate the terminal latitude of the canopy for the stays,
// matching the asymmetric waves at each root.
.macro latch
  plus 13,11,-1
  scale 13,13,.075
  mad 13,10,8
  si 14,13
  sin1 15,13,4
  affine 13,14,.026,.005
  mad 13,15,.007
  affine 16,12,.063,.252
  si 17,16
  co 16,16
  affine 18,12,-.12,.685
  sum 18,18,13
  prod 18,18,17
  affine 17,12,.068,.45
  prod 17,17,16
  diff 17,17,13
  mad 17,12,.06
  si 16,10
  prod 16,16,18
  co 14,10
  prod 18,18,14
.endm

kernel seam
  beat
  copy 10,1
  latch
  affine 13,3,.035,-.008
  sum 17,17,13
  affine 13,4,.024,.988
  prod 16,16,13
  prod 18,18,13
  affine 19,3,.48,.27
  sin1 13,1,72
  quart 13,13
  affine 13,13,.14,.068
  rgb 13,.85,.43,.53
  affine 14,1,3,.51
  mad 14,0,-2.1
  co 14,14
  pos 14,14
  quart 14,14
  quart 14,14
  light 14,.066,.4,.35
  transplant
next seam

kernel lacework
  beat
  scale 10,3,16
  frintm.4s v10,v10
  scale 10,10,.0625
  mad 10,0,.08
  plus 10,10,.05125
  // Fine veinlets fan out from the central canals
  affine 13,4,.054,-.027
  sin1 14,1,.25
  prod 14,14,13
  sum 10,10,14
  sin1 15,1,2
  mad 10,15,.0015
  affine 16,12,.063,.252
  affine 15,5,-.22,1
  prod 15,15,1
  prod 16,16,15
  si 17,16
  co 16,16
  affine 18,12,-.12,.683
  prod 18,18,17
  affine 17,12,.068,.452
  prod 17,17,16
  mad 17,12,.06
  si 16,10
  prod 16,16,18
  co 13,10
  prod 18,18,13
  affine 19,8,.34,.12
  affine 13,1,23,.32
  mad 13,5,2.2
  mad 13,0,-2.18
  si 13,13
  pos 13,13
  quart 13,13
  affine 13,13,.38,.035
  prod 13,13,1
  rgb 13,.47,.89,1.1
  transplant
next lacework

kernel veil
  beat
  plus 10,3,.02
  mad 10,0,.08
  latch
  affine 14,4,-1.67,-.89
  fma4 17,1,14
  prod 14,1,6
  sum 15,11,3
  mad 15,14,-1.38
  mad 15,1,-1.05
  si 13,15
  prod 13,13,1
  mad 16,13,.158
  mad 16,1,-.45
  co 15,15
  prod 15,15,1
  mad 18,15,.23
  // Iridescent, moving beads along supporting hairs
  affine 19,6,.62,.24
  affine 13,1,-.5,1
  prod 19,19,13
  affine 13,7,.64,.05
  quart 14,7
  rgb 13,.09,.31,.49
  light 14,.99,.071,.13
  affine 15,8,16,6
  prod 15,15,1
  mad 15,0,-2
  sum 15,15,5
  co 15,15
  pos 15,15
  quart 15,15
  sq 15,15
  mad 19,15,.47
  light 15,.42,.37,.33
  opp 15,1
  root 15,15
  dim 15
  transplant
next veil

kernel lace
  beat
  // Six heavy arms form branching streamers of curly tissue.
  scale 10,2,6
  frintm.4s v10,v10
  scale 10,10,.1666666667
  mad 10,0,.27
  mad 10,1,.31
  affine 13,10,2,.5
  mad 13,0,-.64
  co 13,13
  affine 13,13,-.31,-1.15
  affine 14,4,.3,-.13
  sum 13,13,14
  prod 17,13,1
  mad 17,12,.053
  // Twisted filaments become ruffled fins.
  affine 14,1,5.0,.12
  mad 14,10,1.4
  mad 14,0,-2
  mad 14,3,.34
  mad 14,5,.041
  affine 13,4,.116,.034
  si 15,14
  prod 15,15,13
  co 14,14
  prod 14,14,13
  mad 17,14,.66
  affine 13,12,-.08,.228
  mad 13,1,.128
  sum 13,13,15
  si 16,10
  co 18,10
  prod 16,16,13
  prod 18,18,13
  mad 16,14,-.43
  mad 18,14,.72
  mad 16,1,-.22
  // Interleaved gold and rose sewing
  affine 19,9,.38,.19
  affine 13,1,-.48,.645
  quart 14,7
  prod 13,13,14
  rgb 13,.92,.192,.049
  affine 14,4,.039,.008
  light 14,.35,.35,1.48
  scale 15,1,1.7
  mad 15,11,-1.1
  mad 15,3,.16
  si 15,15
  pos 15,15
  quart 15,15
  prod 15,15,13
  light 15,.21,1.26,1.58
  transplant
next lace

kernel blossom
  beat
  // Four open loops suspended just inside the crown
  scale 10,2,4
  frintm.4s v10,v10
  scale 10,10,.25
  mad 10,0,.09
  mad 10,12,.014
  affine 13,1,.82,-.41
  affine 14,3,.03,.108
  co 16,13
  prod 16,16,14
  plus 16,16,.181
  si 18,13
  prod 18,18,14
  spin 16,18,10
  sq 13,16
  fma4 13,18,18
  affine 17,13,-.71,.235
  sin1 14,1,4
  prod 14,14,3
  mad 17,14,.018
  mad 17,4,.034
  mad 17,12,.105
  affine 19,5,.35,.25
  scale 13,6,.07
  rgb 13,1.15,.56,.36
  transplant
next blossom
