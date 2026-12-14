// Courser / Apple AArch64, 48 kHz. One stroke excites a set of flexural
// and torsional modes and a pocket of filtered friction. The same machinery
// can model a shoe's cup or the much smaller cavity of a thrown water bead.
//
// Register contract inside the score
// x19 stereo float bus   w20 strike sample   w21 random state   x22 score
// w23 loop counter       x24 packed output   w25 part
// s8 frequency multiplier   s9 strength   s10 hardness   s11 decay scale
// s12 pan   s13..s15 available to the performer
.zerofill __DATA,__bss,_mix,3072000,4
.zerofill __DATA,__bss,_print,1536000,4

.macro addr r,name
  adrp \r,\name\()@PAGE
  add \r,\r,\name\()@PAGEOFF
.endm
.macro number d,n
  .pushsection __TEXT,__literal4,4byte_literals
  .p2align 2
Lvalue\@:
  .float \n
  .popsection
  adrp x13,Lvalue\@@PAGE
  ldr s\d,[x13,Lvalue\@@PAGEOFF]
.endm
.macro spread r
  dup v\r\().4s,v\r\().s[0]
.endm
.macro vec r,n
  number \r,\n
  spread \r
.endm
.macro random d
  eor w21,w21,w21,lsl #13
  eor w21,w21,w21,lsr #17
  eor w21,w21,w21,lsl #5
  ucvtf s\d,w21,#32
.endm
// Damped sinusoid. Frequency ratio, strength, e-fold and contact times in ms,
// delay in sample frames, initial Hz offset and its decay in ms, pan,
// sensitivity to the mallet and phase in revolutions.
.macro mode ratio,level,life,contact,delay=0,bend=0,glide=17,pan=0,sensitivity=0,phase=0
  .pushsection __TEXT,__const
  .p2align 4
Lmode\@:
  .float \ratio,\level,\life,\contact
  .float \bend,\glide,\pan,\sensitivity
  .long \delay
  .float \phase
  .popsection
  addr x0,Lmode\@
  bl Lring
.endm
// Air or surface excitation. The swept band can drift across the stereo pair.
// Flutter is a slight interruption of the airflow, used for breath and spray.
.macro rub level,hz,endHz,damp,life,contact,delay=0,pan=0,drift=0,flutter=0,depth=0,sensitivity=0
  .pushsection __TEXT,__const
  .p2align 4
Lrub\@:
  .float \level,\hz,\endHz,\damp
  .float \life,\contact,\pan,\drift
  .long \delay
  .float \flutter,\depth,\sensitivity
  .popsection
  addr x0,Lrub\@
  bl Lfriction
.endm

// Four exp(-k) values by separating the exponent from a cubic mantissa.
// Negative input is not used. v26..31 are the temporary lanes.
.macro decay d,x
  vec 31,1.44269504089
  fmul.4s v26,v\x,v31
  vec 31,126
  fmin.4s v26,v26,v31
  frintm.4s v27,v26
  fsub.4s v28,v26,v27
  fcvtzs.4s v26,v27
  movi.4s v27,#127
  sub.4s v26,v27,v26
  shl.4s v26,v26,#23
  vec 31,-.039881
  vec 29,.230744
  fmla.4s v29,v28,v31
  vec 30,-.690863
  fmla.4s v30,v29,v28
  fmov.4s v29,#1.0
  fmla.4s v29,v30,v28
  fmul.4s v\d,v26,v29
.endm
// Reduce turns to [-.25,.25] then evaluate the odd sine series.
.macro tone d,x
  frintn.4s v26,v\x
  fsub.4s v26,v\x,v26
  fabs.4s v27,v26
  fcmlt.4s v26,v26,#0
  fmov.4s v28,#.25
  fsub.4s v27,v27,v28
  fabs.4s v27,v27
  fsub.4s v27,v28,v27
  fmul.4s v28,v27,v27
  vec 30,39.86042
  vec 29,-76.46934
  fmla.4s v29,v28,v30
  vec 30,81.59400
  fmla.4s v30,v29,v28
  vec 29,-41.34152
  fmla.4s v29,v30,v28
  vec 30,6.2831853
  fmla.4s v30,v29,v28
  fmul.4s v30,v30,v27
  fneg.4s v29,v30
  bsl.16b v26,v29,v30
  mov.16b v\d,v26
.endm
.macro setup_range
  ldr w1,[x0,#32]
  add w1,w1,w20
  mov w2,#0xdc00
  movk w2,#5,lsl #16
  subs w2,w2,w1
  b.le Lsilent
  add x1,x19,x1,lsl #3
.endm
.macro length decayReg
  number 31,576
  fmul s31,s31,s\decayReg
  fcvtpu w3,s31
  cmp w2,w3
  csel w2,w2,w3,lt
.endm
.macro intensity dst,sens
  fmov s31,#1.0
  fsub s30,s10,s31
  fmadd s31,s30,s\sens,s31
  fmul s\dst,s\dst,s9
  fmul s\dst,s\dst,s31
.endm

.section __TEXT,__const
.p2align 4
Ltimes:
  .float 0,1,2,3
.text
.p2align 4
Lring:
  setup_range
  ldp s1,s4,[x0]
  ldp s2,s3,[x0,#8]
  ldp s6,s7,[x0,#16]
  ldp s5,s16,[x0,#24]
  ldr s17,[x0,#36]
  fmul s2,s2,s11
  length 2
  intensity 4,16
  fadd s5,s5,s12
  // Exponential pitch relaxation integrated once to get phase.
  fmul s6,s6,s7
  number 31,.001
  fmul s6,s6,s31
  number 31,.000020833333333333
  fmul s1,s1,s8
  fmul s1,s1,s31
  number 31,.0208333333333333
  fdiv s2,s31,s2
  fdiv s3,s31,s3
  fdiv s7,s31,s7
  fmul s5,s4,s5
  fsub s18,s4,s5
  fadd s19,s4,s5
  spread 1
  spread 2
  spread 3
  spread 6
  spread 7
  spread 17
  spread 18
  spread 19
  fmov.4s v16,#4.0
  addr x3,Ltimes
  ldr q0,[x3]
  // Last partial vector is below -100 dB. Never step out of the bus.
  lsr w2,w2,#2
  cbz w2,Lsilent
LmodeLoop:
  fmul.4s v20,v0,v2
  decay 20,20
  fmul.4s v21,v0,v3
  decay 21,21
  fmov.4s v22,#1
  fsub.4s v21,v22,v21
  fmul.4s v21,v21,v21
  fmul.4s v20,v20,v21
  fmul.4s v21,v0,v7
  decay 21,21
  fsub.4s v21,v22,v21
  mov.16b v22,v17
  fmla.4s v22,v21,v6
  fmla.4s v22,v0,v1
  tone 22,22
  fmul.4s v20,v20,v22
  ld2.4s {v23,v24},[x1]
  fmla.4s v23,v18,v20
  fmla.4s v24,v19,v20
  st2.4s {v23,v24},[x1],#32
  fadd.4s v0,v0,v16
  subs w2,w2,#1
  b.ne LmodeLoop
Lsilent:
  ret

// Friction uses a two-integrator resonator driven by private xorshift noise.
// A changing centre frequency follows the pressure of a stroke or splash.
.p2align 4
Lfriction:
  setup_range
  ldp s0,s1,[x0]
  ldp s2,s3,[x0,#8]
  ldp s4,s5,[x0,#16]
  ldp s6,s7,[x0,#24]
  ldp s16,s17,[x0,#36]
  ldr s18,[x0,#44]
  fmul s4,s4,s11
  length 4
  intensity 0,18
  fadd s6,s6,s12
  number 31,.00013089969390
  fmul s1,s1,s31
  fmul s2,s2,s31
  fmul s16,s16,s31
  fmul s16,s16,s10
  fsub s1,s1,s2
  number 31,.0208333333333333
  fdiv s4,s31,s4
  fdiv s5,s31,s5
  // For a small step x the reciprocal trapezoidal approximation to exp(-x)
  // has a relative error of order x cubed and stays stable on very short taps.
  fmov s18,#1.0
  fmov s31,#.5
  fmul s4,s4,s31
  fsub s19,s18,s4
  fadd s4,s18,s4
  fdiv s4,s19,s4
  fmul s5,s5,s31
  fsub s19,s18,s5
  fadd s5,s18,s5
  fdiv s5,s19,s5
  fmov s19,s18
  fmov s20,s18
  fmov s21,wzr
  fmov s22,s18
  fmov s23,wzr
  fmov s24,wzr
LairLoop:
  eor w21,w21,w21,lsl #13
  eor w21,w21,w21,lsr #17
  eor w21,w21,w21,lsl #5
  scvtf s25,w21,#31
  fmadd s26,s19,s1,s2
  fmadd s23,s26,s24,s23
  fsub s25,s25,s23
  fmsub s25,s3,s24,s25
  fmadd s24,s26,s25,s24
  fsub s27,s18,s20
  fmul s27,s27,s27
  fmul s27,s27,s19
  fmadd s21,s16,s22,s21
  fmsub s22,s16,s21,s22
  fmadd s28,s17,s21,s18
  fmul s27,s27,s28
  fmul s27,s27,s0
  fmul s27,s27,s24
  fsub s26,s18,s19
  fmadd s26,s26,s7,s6
  fmul s26,s26,s27
  fsub s28,s27,s26
  fadd s29,s27,s26
  ldp s30,s31,[x1]
  fadd s30,s30,s28
  fadd s31,s31,s29
  stp s30,s31,[x1],#8
  fmul s19,s19,s4
  fmul s20,s20,s5
  subs w2,w2,#1
  b.ne LairLoop
  ret

// Each score entry occupies 32 bytes. The performance parameter at offset
// 12 describes the velocity of the mallet core through the wool wrapping.
.macro key index,hz,power,core,length,pan
  .long \index
  .float \hz,\power,\core,\length,\pan,0,0
.endm
.macro read_event
  ldr w20,[x22]
  ldp s8,s9,[x22,#4]
  ldp s10,s11,[x22,#12]
  ldp s12,s13,[x22,#20]
  ldr s14,[x22,#28]
  add x22,x22,#32
.endm
.section __TEXT,__const
.p2align 4
Lsolo:
  key 960,293.664768,.914,.97,1.008,-.034
  .long -1
Lphrase:
  // Bbmaj9                       0       1 1/2     2     3 1/2
  key  36000,233.081881,.812,.826,1.11,-.166
  key  90000,349.228231,.617,.881,.903,-.037
  key 108000,523.251131,.857,1.038,.896,.147
  key 144000,523.251131,.267,.653,.574,.193
  key 162000,587.329536,.723,1.103,.784,.201
  // Gm9                          4       5         6     7
  key 180000,440,.873,1.049,1.001,.079
  key 216000,466.163762,.914,1.141,.867,.107
  key 252000,391.995436,.839,1.033,.967,.031
  key 276000,391.995436,.213,.693,.551,-.047
  key 288000,293.664768,.767,.893,1.137,-.092
  .long -1
.text
.p2align 4
Lkeys:
  ldr w20,[x22]
  tbnz w20,#31,Lprint
  read_event
  // The deep straight mode and the column of air that blooms below it.
  mode 1,.703,278,1.33,0,1.19,17,0,0,.006
  mode .99979,.261,367,7.41,43,-.813,22,-.023,.02,-.028
  // Two weak reflections from the lips of the wooden cavity.
  mode .9993,.042,147,3.37,177,0,1,-.541,.2,.034
  mode 1.0011,.036,131,2.86,281,0,1,.572,.2,.228
  mode 1.0043,.052,113,2.713,13,1.22,32,.133,.241,.124
  // The undercut wood brings the first two overtones close to 4 and 10.
  // Their paired modes have different nodal lines and slightly different decay.
  mode 4.0017,.165,91,.676,1,1.8,18,.057,.853,.161
  mode 3.9941,.096,74,.499,0,-1.3,14,-.091,1.283,-.082
  mode 9.987,.057,34,.446,2,9,7,.091,1.47,.347
  mode 10.062,.026,32,.451,9,-6,11,-.094,1.63,.014
  mode 17.318,.013,17,.413,0,-13,6,.021,1.78,.634
  // Cross-grain and torsional modes between the strong bending resonances.
  mode 2.026,.051,36,1.063,11,-4.13,12,-.119,.671,.141
  mode 2.691,.068,28,.691,2,5.31,14,.038,.914,.218
  mode 5.741,.032,19,.813,7,8.71,11,.123,1.41,.017
  mode 6.923,.012,27,.471,1,-7,11,-.196,1.43,.216
  mode 1.861,.072,23,.92,17,-5.73,16,-.021,.377,.107
  mode 3.064,.063,16,.489,6,9.14,8,.076,.618,.317
  mode 8.132,.021,9,.271,1,14,6,-.061,1.071,.031
  // Off-centre felt contact, then a soft catch as the fibres lift.
  rub .406,741,298,.392,13.3,.94,1,-.041,0,0,0,.73
  rub .106,2326,1311,.443,6.3,.647,4,.089,0,0,0,1.19
  rub .033,3782,2149,.731,6.83,1.126,201,-.089,.031,0,0,1.32
  // A trace of the wooden frame, common to every bar on the rack.
  fmov s8,#1
  mode 167,.064,22,.996,4,36,7,-.029,.661,.116
  mode 687,.041,14,1.46,11,-72,4,.094,.493,.066
  b Lkeys

// Timing is inherited from the horse's stride clock. At video frame n,
// P = 0.783 + 3.315 n / 143. Four foot plants occur at the fractional
// phases 0, .119, .423 and .539. Each row below is an exact contact sample,
// cavity scale, velocity, edge hardness, damping time, pan, wetness and the
// interval between the shoe rim and the flat of the foot, in samples.
.macro hoof t,hz,amp,edge,life,pan,wet,heel
  .long \t
  .float \hz,\amp,\edge,\life,\pan,\wet,\heel
.endm
.section __TEXT,__const
.p2align 4
Lplants:
  hoof  54722,.942,.604,.81,1.14,-.112,.89,751
  hoof  64988,.978,.764,.97,1.02,-.046,1.07,636
  hoof  91216,1.138,.631,.91,.937,.312,.843,538
  hoof 101224,1.076,.822,1.036,.984,.274,1.01,687
  hoof 140996,.967,.674,.94,1.041,-.122,.971,692
  hoof 151263,.921,.831,1.079,1.132,-.072,1.154,562
  hoof 177490,1.112,.753,1.148,.924,.296,.917,609
  hoof 187498,1.064,.914,1.116,1.017,.243,1.087,531
  hoof 227271,.936,.741,1.036,1.148,-.157,1.06,626
  hoof 237537,.984,.886,1.119,1.073,-.103,1.011,543
  hoof 263765,1.166,.837,1.102,.916,.265,1.047,576
  hoof 273773,1.092,.983,1.219,.987,.214,1.142,497
  hoof 313545,.941,.861,1.103,1.126,-.161,1.071,633
  hoof 323812,.967,.967,1.147,1.043,-.117,.946,528
  .long -1
Lnostrils:
  key 103420,1,.721,.87,1.183,.366
  key 190520,1,.874,1,.934,.384
  key 275214,1,.931,1.136,.974,.311
  .long -1
Lrushes:
  key  29796,1,.473,.773,.836,-.224
  key 109486,1,.611,.983,1.125,-.267
  key 198982,1,.819,1,1.11,-.164
  key 285294,1,.893,1.103,1.171,-.192
  .long -1
Lraces:
  // Light passes the muzzle and the tail in staggered waves. The filtered
  // tremor rises and pans toward the head, then breaks into fine sparks.
  key  29501,1,.254,1,.852,.182
  key  46621,1,.297,1,1.036,-.464
  key  84274,1,.31,1,.972,-.653
  key 135311,1,.436,1,1.181,-.133
  key 152187,1,.277,1,.819,.321
  key 189281,1,.362,1,.954,-.319
  key 210871,1,.391,1,1.142,.136
  key 237319,1,.442,1,1.086,-.452
  key 273313,1,.374,1,.976,-.642
  key 293116,1,.413,1,.829,.017
  .long -1
Lresidue:
  key 34801,1,.252,.793,1.16,.11
.text
.p2align 4
Lworld:
  addr x22,Lresidue
  read_event
  // The opening spray is already falling from the previous stride.
  rub .114,3846,1161,.461,126,36,0,-.166,-.184,13,.416
  rub .167,532,291,.523,83,23,37,.116,-.21,7,.317
  addr x22,Lplants
Lfoot:
  ldr w20,[x22]
  tbnz w20,#31,LbreathStart
  read_event
  // Small pressure pulse from an approaching foot.
  sub w20,w20,#1,lsl #12
  rub .216,271,174,.411,39,21,0,-.072,.096,0,0,.33
  add w20,w20,#1,lsl #12
  // Short low load, the hollow hoof cup, the sharper horn edge. The lowest
  // modes drop in pitch as the contact patch widens across wet ground.
  mode 73,.184,46,1.927,12,28,17,.012,.127,.073
  mode 122,.156,29,.861,7,27,12,-.04,.218,-.162
  mode 204,.188,27,.674,0,18,21,.021,.426,.118
  mode 371,.229,21,.39,2,-19,9,.068,.674,.31
  mode 594,.201,14,.37,8,17,7,-.031,.849,.12
  mode 893,.113,9,.23,9,71,4,.047,1.286,.381
  mode 692,.137,21,.516,181,-22,9,.048,.743,.174
  mode 1046,.074,16,.394,164,-28,7,-.036,.693,.076
  mode 1283,.052,13,.336,157,39,9,.091,1.16,.124
  mode 1534,.063,6,.197,1,36,5,-.042,1.307,.113
  rub .476,473,241,.47,24,.476,11,.012,0,0,0,.71
  rub .412,1363,743,.391,12,.346,1,-.042,0,0,0,.961
  rub .117,3464,2316,.609,6,.239,7,.054,0,0,0,1.39
  // The second half of each contact follows the speed of the leg.
  number 31,1.541
  fmul s14,s14,s31
  fcvtzu w3,s14
  add w20,w20,w3
  mode 102,.126,33,1.23,0,29,19,-.018,.1,.216
  mode 263,.209,19,.46,3,21,16,.038,.43,.111
  mode 464,.169,14,.263,0,27,11,-.032,.681,.229
  mode 53,.104,69,3.111,116,28,18,.016,.107,.293
  mode 784,.137,12,.311,0,-68,6,.049,.913,.036
  mode 1413,.062,6,.196,6,62,2,-.022,1.013,.172
  rub .291,774,438,.324,14,.351,5,.051,-.018,0,0,.687
  rub .139,2936,1473,.434,9,.271,0,-.041,0,0,0,.781
  fcvtzu w3,s14
  sub w20,w20,w3
  // Water ejected sideways, then the less emphatic scrape as the toe lifts.
  fmul s9,s9,s13
  rub .206,1268,446,.326,58,6,279,.056,-.143,23,.336
  rub .116,4913,1862,.527,76,9.34,467,-.098,-.197,17,.259,.381
  rub .047,6931,3910,.673,97,19.81,706,.093,-.124,41,.321,.479
  rub .169,687,379,.375,48,11.9,21290,-.241,-.07,15,.399
  rub .043,2943,2423,.591,62,17.41,22367,-.221,-.103,27,.473
  // Independent, chirping resonances of the water beads. Their impact times
  // grow more scattered as the spray flies back past the listener.
  mov w23,#39
Lbeads:
  random 0
  random 1
  random 2
  random 3
  random 4
  random 5
  random 6
  fmul s0,s0,s0
  number 30,14527
  number 31,1037
  fmadd s30,s0,s30,s31
  fcvtzu w4,s30
  fmul s1,s1,s1
  number 30,4134
  number 31,869
  fmadd s1,s1,s30,s31
  fmul s2,s2,s2
  fmul s2,s2,s2
  number 30,.0419
  number 31,.0081
  fmadd s2,s2,s30,s31
  number 30,.617
  fmov s31,#1.0
  fmsub s30,s0,s30,s31
  fmul s2,s2,s30
  number 30,9.16
  number 31,3.113
  fmadd s3,s3,s30,s31
  number 30,.627
  number 31,.176
  fmadd s4,s4,s30,s31
  add x0,sp,#160
  stp s1,s2,[x0]
  stp s3,s4,[x0,#8]
  number 30,-.183
  fmul s7,s1,s30
  stp s7,s3,[x0,#16]
  number 30,.47
  number 31,-.218
  fmadd s5,s5,s30,s31
  number 30,.287
  fmsub s5,s0,s30,s5
  str s5,[x0,#24]
  str wzr,[x0,#28]
  str w4,[x0,#32]
  str s6,[x0,#36]
  bl Lring
  subs w23,w23,#1
  b.ne Lbeads
  b Lfoot

LbreathStart:
  addr x22,Lnostrils
Lbreath:
  ldr w20,[x22]
  tbnz w20,#31,LrushStart
  read_event
  // A short aspirated double exhale, fluttering at the nose on the right.
  rub .395,277,164,.18,144,31,0,-.053,.06,23.41,.493
  rub .204,623,471,.253,167,41,114,.071,.01,23.83,.531,.577
  rub .113,1194,706,.387,113,32,918,.036,-.036,24.41,.661,.814
  rub .076,2351,1138,.66,71,18,1356,-.037,-.043,23.17,.528,.791
  rub .117,526,284,.216,92,28,8566,.061,-.03,18.2,.44,.811
  rub .237,177,101,.139,109,37,4614,.021,-.092,19.37,.752,1.34
  rub .156,474,293,.131,87,11,6289,.036,-.031,19.82,.893,1.27
  rub .091,1631,921,.241,79,16,6535,.091,-.057,20.14,.831,1.19
  b Lbreath

LrushStart:
  addr x22,Lrushes
Lrush:
  ldr w20,[x22]
  tbnz w20,#31,LlightStart
  read_event
  // Air and the hiss of hair sweeping back at the top of each leap.
  rub .312,181,97,.231,153,49,0,.174,-.326,5.69,.284
  rub .121,462,301,.374,179,81,431,.066,-.227,7.43,.226
  rub .051,1217,2166,.483,119,31,816,-.054,-.171,16.3,.411
  rub .043,5531,2511,.482,91,42,3173,-.061,-.224,29.6,.341
  rub .197,121,63,.181,231,103,1926,.148,-.237,4.1,.337
  b Lrush

LlightStart:
  addr x22,Lraces
Llight:
  ldr w20,[x22]
  tbnz w20,#31,Lprint
  read_event
  // Two narrow, ascending bands and a faster, finer scintillation.
  rub .041,1068,1732,.044,281,108,0,-.071,.283,6.4,.348
  rub .024,1671,2327,.031,331,124,2131,.097,.224,7.6,.419
  rub .017,4264,5431,.041,177,61,3247,-.064,.211,24,.326
  b Llight


// The stereo bus is DC-blocked, gently rounded and packed to native little
// endian PCM. The last 0.17 seconds fold smoothly into silence.
Lprint:
  number 0,.819
  cmp w25,#119
  b.ne Llevel
  number 0,.85
Llevel:
  spread 0
  vec 1,.001316
  vec 2,.345
  fmov.2s v3,#1.0
  vec 4,32767
  movi.2s v5,#0
  movi.2s v18,#0
  vec 19,.000261764
  movi.8b v29,#255
  mov w0,#0xdc00
  movk w0,#5,lsl #16
  mov x1,x19
  mov x2,x24
  number 20,.0001220703125
  fmov s21,#1.0
  fmov s22,#2.0
  fmov s23,#3.0
Lpcm:
  ldr d6,[x1],#8
  fsub.2s v6,v6,v5
  fmla.2s v5,v6,v1
  fmul.2s v6,v6,v0
  fmul.2s v7,v6,v6
  fmul.2s v7,v7,v2
  fadd.2s v7,v7,v3
  fsqrt.2s v7,v7
  fdiv.2s v6,v6,v7
  // Remove the small asymmetry produced by the soft shoulder.
  fsub.2s v6,v6,v18
  fmla.2s v18,v6,v19
  sub w3,w0,#1
  ucvtf s16,w3
  fmul s16,s16,s20
  fmin s16,s16,s21
  fmsub s17,s22,s16,s23
  fmul s16,s16,s16
  fmul s16,s16,s17
  spread 16
  fmul.2s v6,v6,v16
  // A failed magnitude test, including NaN, rejects the take before write.
  fabs.2s v28,v6
  fcmgt.2s v28,v3,v28
  and.8b v29,v29,v28
  fmul.2s v6,v6,v4
  fcvtns.2s v6,v6
  sqxtn.4h v6,v6
  str s6,[x2],#4
  subs w0,w0,#1
  b.ne Lpcm
  fmov x5,d29
  cmn x5,#1
  b.ne Lerror
  mov w23,#0x7000
  movk w23,#23,lsl #16
Lwrite:
  mov w0,#1
  mov x1,x24
  mov w2,w23
  bl _write
  cmp x0,#0
  b.le Lerror
  add x24,x24,x0
  subs w23,w23,w0
  b.ne Lwrite
  mov w0,#0
  b Lreturn
Lerror:
  mov w0,#1
Lreturn:
  ldp x19,x20,[sp,#16]
  ldp x21,x22,[sp,#32]
  ldp x23,x24,[sp,#48]
  ldp x25,x26,[sp,#64]
  ldp d8,d9,[sp,#80]
  ldp d10,d11,[sp,#96]
  ldp d12,d13,[sp,#112]
  ldp d14,d15,[sp,#128]
  ldp x29,x30,[sp],#224
  ret

.globl _main
.p2align 4
_main:
  stp x29,x30,[sp,#-224]!
  mov x29,sp
  stp x19,x20,[sp,#16]
  stp x21,x22,[sp,#32]
  stp x23,x24,[sp,#48]
  stp x25,x26,[sp,#64]
  stp d8,d9,[sp,#80]
  stp d10,d11,[sp,#96]
  stp d12,d13,[sp,#112]
  stp d14,d15,[sp,#128]
  ldr x1,[x1,#8]
  ldrb w25,[x1]
  mov w21,#0xd5ac
  movk w21,#0x3d9f,lsl #16
  addr x19,_mix
  addr x24,_print
  cmp w25,#119
  b.eq Lworld
  addr x22,Lphrase
  cmp w25,#110
  b.ne Lkeys
  addr x22,Lsolo
  b Lkeys
