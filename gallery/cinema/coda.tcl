# Air Mail, the single performance. The second wave has the last word.
# Run the same twenty-world score with a fresh, quiet E-flat cadence.
set root [file dirname [file normalize [info script]]]
set argv {20 mix}
source [file join $root .. outward conductor score.tcl]
set world 20
set group score
set id 40000

# The wind melody descends Bb G Eb with the white wing crossing the lantern.
note 5.95 1.94 air 63 -17.1 -.08 -.009 .79
note 6.0  1.73 bass 39 -16.2 0 -.001 .40
note 6.02 1.69 wood 51 -22.3 -.32 0 .63
note 6.06 1.74 glass 70 -24.4 .15 .003 .66
note 6.17 1.77 glass 75 -23.9 -.27 0 .75
sustain halo {51 58 63 67} -23.4 4.76 3.96

# The banking gannet crosses the screen at local frames 99 to 114.
set group action
effect 99.6 16 sweep 428 -21.8 -.25 .84 -1.35 .11
effect 105 11 paper 1650 -25.5 -.18 .73 -.32 .18
effect 111 28 water 310 -23.8 .42 .14 .78 .04
effect 118 21 water 1850 -25.4 .18 .37 .67 .04
effect 122 16 water 118 -22.7 .14 .25 .43 .04

# Two nested bows rotate up to the viewing angle. The instrument swings
# across the picture and locks just off the left edge.
set world 15
set id 41000
effect 8.8  19 glass 932.33 -25.8 .20 .09 .002 .54
effect 22.3 17.4 sweep 720 -21.5 .04 -.84 -1.47 .15
effect 37.8 8 thud 114 -16.9 -.64 -.57 .76 .29
effect 38.5 6 thud 264 -21.5 -.42 -.52 .57 .25
effect 38.9 24 ping 554.37 -22.4 -.54 -.22 -.017 .52
