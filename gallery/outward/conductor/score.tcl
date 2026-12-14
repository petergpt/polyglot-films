# Air Mail. Six beats per world. A quarter note lasts 16 frames.
set n [lindex $argv 0]
set layer [lindex $argv 1]
if {![string is integer -strict $n] || $n < 1 || $n > 20} {error "Choose 1 to 20 worlds"}
if {$layer ni {mix score action}} {error "Choose mix, score or action"}
set here [file dirname [file normalize [info script]]]
set world 0
set id 0
set group score
proc pitch {m} {expr {440.*pow(2.,($m-69)/12.)}}
proc send {t dur voice hz level az endPan mod room} {
    global id group layer
    incr id
    if {$layer eq "mix" || $group eq $layer} {
        puts [format "%d %.9f %.8f %s %.8f %.3f %.4f %.4f %.6g %.4f" $id $t $dur $voice $hz $level $az $endPan $mod $room]
    }
}
proc note {beat length voice key level {az 0} {shape 0} {space .43} {late 0}} {
    global world
    set t [expr {$world*4+$beat*2./3.+$late}]
    send $t [expr {$length*2./3.}] $voice [pitch $key] $level $az $az $shape $space
}
proc melody {voice level notes {az -.08}} {
    foreach {beat m span} $notes {
        set gain [expr {$level+($beat==0 || $beat==3 ? .45 : -.48)+.56*sin(4*$beat)}]
        note $beat $span $voice $m $gain $az 0 .51 [expr {.007*sin(.31+3.5*$beat)}]
    }
}
proc weave {bass keys a {style 0}} {
    # Three small lifts in the upper voices, with staggered dampers.
    global world
    set cut [expr {$style==1}]
    foreach bar {0 3} root $bass chord $keys {
        if {$root>0} {
            note $bar 2.56 bass $root [expr {$a-13.7}] 0 -.005 .16
            note $bar 1.18 wood [expr {$root+12}] [expr {$a-21.8}] -.12 0 .25 .013
        }
        if {$style==2} {continue}
        foreach i {0 1 2} m $chord {
            set side [expr {-.51+.47*$i}]
            if {!$cut} {
                note [expr {$bar+1.02+.016*$i}] .86 wood $m [expr {$a-22.2+.68*$i}] $side -.001 .43
                note [expr {$bar+2.005+.012*$i}] .73 wood $m [expr {$a-24.6+.65*$i}] $side .001 .42
            } else {
                note [expr {$bar+.54+.45*$i}] 1.36 glass $m [expr {$a-24.6+.45*$i}] $side 0 .66
            }
        }
        if {!$cut} {
            note [expr {$bar+1.01}] .24 brush 99 [expr {$a-29.5}] -.33 0 .14
            note [expr {$bar+2.50}] .24 brush 101 [expr {$a-29.7}] .28 -.14 .15
        }
    }
}
proc sustain {voice keys level {from -.38} {len 6.95}} {
    set i 0
    foreach m $keys {
        set pan [lindex {-.56 .27 .58 -.23 .12} [expr {$i%5}]]
        note [expr {$from+.031*$i}] $len $voice $m [expr {$level-1.15*$i}] $pan 0 .57
        incr i
    }
}
proc effect {frame frames timbre hz db {pan 0} {end 0} {shape 0} {room .18}} {
    global world
    send [expr {$world*4+$frame/24.}] [expr {$frames/24.}] $timbre $hz $db $pan $end $shape $room
}
proc stamp {t size} {
    effect $t 10 thud 108 [expr {-8.3+$size}] .15 .14 .82 .43
    effect [expr {$t+.28}] 5 paper 2940 [expr {-14.5+$size}] .13 .17 -.42 .21
    effect [expr {$t+.013}] 15 ping 615 [expr {-24.1+$size}] .14 .16 -.03 .26
    effect [expr {$t+1.25}] 4 thud 209 [expr {-19.9+$size}] .13 .14 .71 .2
}
for {set world 0} {$world<$n} {incr world} {
    set group score
    # Stable event numbers keep the timbres in each scene independent.
    set id [expr {2000*$world}]
    switch $world {
        0 {
            sustain bow {51 58 62 67} -21
            weave {39 34} {{55 62 70} {55 63 67}} -1 1
            melody air -14.8 {-.19 70 1.52 1.30 72 .58 1.81 74 .45 2.2 75 1.58 3.82 70 1 4.74 67 1.47}
            note .875 2.7 glass 82 -24 .42 0 .74
            note 2.78 2.9 ping 75 -21.8 -.41 0 .76
        }
        1 {
            sustain bow {48 55 63} -23
            weave {36 32} {{55 60 63} {55 60 65}} -.55
            melody reed -15.6 {.28 63 .7 1 67 .55 1.5 70 1.27 2.76 67 .47 3.16 65 .79 4.03 63 1.1}
            note .89 1.8 glass 79 -25 .41
            note 3.48 1.96 wood 72 -19.2 .44
        }
        2 {
            weave {29 34} {{56 60 63} {56 62 65}} .15
            melody reed -16.4 {-.27 65 .35 0 68 .60 .59 67 .64 1.19 65 .66 3.16 62 .58 3.67 65 .58 4.21 68 .6 4.83 70 .78 5.55 74 .48}
            melody wood -18.9 {0 72 .75 .5 75 .62 1 77 .55 3.18 70 1.25 4.55 74 1.11 5.06 77 1.17} .3
            sustain bow {50 56 65} -22.7 2.02 4.22
        }
        default {source $here/flight.tcl}
    }
    set group action
    set id [expr {2000*$world+900}]
    switch $world {
        0 {
            effect -12 93 water 345 -22.0 -.09 -.04 .64 .04
            effect 14 31 ping 1174 -22.8 .23 .06 -.024 .6
            effect 28 38 sweep 485 -23 -.55 .55 1.2 .24
            effect 41 28 glass 698 -22 -.16 -.26 -.01 .42
            effect 50 67 water 148 -19.6 -.76 .27 .27 .02
            effect 58 64 water 790 -20.1 .6 .43 .66 .12
            effect 64 39 water 137 -15.8 .03 -.31 .58 .06
            effect 66 22 drum 59 -17 .14 .05 .57 .12
            effect 77 62 water 1940 -21.6 .2 -.25 1.2 .17
            effect 88 23 sweep 960 -19 .68 -.84 -1.33 .12
        }
        1 {
            effect 0 53 sweep 585 -25 .27 -.16 -2 .39
            effect 12 35 ping 1047 -26.5 -.13 .09 .018 .62
            effect 35 7 paper 2950 -22 -.06 .15 -.51 .14
            effect 39 5 sweep 880 -18 -.09 .03 -2 .13
            effect 42 3.9 thud 413 -23.6 0 0 .17 .07
            effect 45 53 water 470 -24 -.14 .59 .6 .1
            effect 53 37 sweep 1059 -23 -.8 .83 -1.1 .25
            effect 77.2 11.4 puff 176 -17.4 .028 .1 .39 .22
            effect 85 9.5 puff 221 -18.4 .12 .1 -.39 .24
            effect 89 28 water 770 -22 .39 -.5 .86 .1
        }
        2 {
            effect -1 22 paper 2680 -21 -.21 .43 -.62 .26
            effect 12 6 paper 2203 -26 .26 -.29 .56 .24
            effect 30 13 sweep 523 -16.4 .7 .11 -1.76 .11
            stamp 41 0
            effect 46 6 paper 1078 -19 .17 .29 .71 .26
            effect 46.2 9 thud 240 -22 .33 .12 -.22 .31
            effect 52 26 rattle 21 -25.3 -.41 .25 -3.8 .17
            effect 53 22 sweep 1200 -21 .33 -.4 -1 .32
            effect 65 15 paper 1800 -19 -.15 -.43 .48 .11
            effect 68 57 motor 77 -18 .55 -.62 .46 .19
            effect 75 21 paper 1997 -21 -.74 .44 .81 .07
            effect 86 19 sweep 670 -19 .83 -.67 -1.8 .11
        }
        default {source $here/foley.tcl}
    }
}
