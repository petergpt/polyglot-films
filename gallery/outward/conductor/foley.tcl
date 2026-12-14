# Motion cues are local frames. Soft tails overlap into the next view.
switch $world {
 3 {
    effect -6 65 motor 94 -24 .22 -.35 -.32 .31
    effect 11 27 rattle 22 -28 -.1 .13 -.5 .33
    effect 27 19 sweep 455 -20 -.41 .31 1.56 .25
    effect 40 11 thud 173 -15.4 .01 0 .17 .27
    effect 45 12 rattle 28 -22 0 .05 -8 .27
    effect 55 7 thud 88 -15 0 -.07 .82 .29
    effect 56 35 sweep 357 -15 .19 -.43 -.75 .09
    effect 62 17 paper 940 -19 -.11 -.42 .7 .21
    effect 78 15 drum 79 -15.9 -.31 0 .76 .17
    effect 80 11 paper 1248 -17 -.24 .34 -.47 .08
    effect 83 7 ping 1493 -25 .25 -.15 -.02 .11
    effect 83 27 sweep 905 -22 -.43 .52 .4 .3
 }
 4 {
    effect -8 81 water 700 -27.3 .12 -.39 .95 .3
    foreach {f v pan} {3 2060 -.68 8 1420 .77 11 2710 -.37 16 1840 .49 21 1140 -.6 26 2170 -.55} {
        effect $f 4 bubble $v -28 $pan $pan .64 .15
    }
    effect 14 23 sweep 1630 -19 -.58 .43 -.94 .03
    effect 34 13 puff 305 -23 .34 .5 -.33 .09
    effect 38 48 motor 54 -25 .14 -.32 .21 .26
    effect 46 30 ping 748 -17.5 -.21 -.41 -.017 .58
    effect 51.8 24 ping 736 -20 -.21 -.41 -.021 .53
    effect 54 10 paper 1640 -17 .39 -.21 .35 .08
    effect 58 30 sweep 1098 -20 -.43 .67 -1.1 .27
    effect 75 15 paper 1841 -24 -.51 .53 .62 .19
 }
 5 {
    foreach t {-7 8 23 38 53 68 83 98} {
        set pan [expr {max(-.76,min(.76,($t-45)*.016))}]
        foreach {x a} {0 -16.8 1.75 -21.6} {
            effect [expr {$t+$x}] 7 thud 123 $a $pan $pan .44 .2
        }
    }
    effect 11 78 motor 57 -22 -.78 .76 .19 .17
    effect 10 47 rattle 14 -28 -.62 .38 .94 .34
    effect 29 31 sweep 376 -16 -.69 .72 -1.2 .21
    effect 42 41 whistle 472 -18 -.35 .28 -.16 .55
    effect 46 34 whistle 370 -23.5 -.43 .39 -.14 .51
    effect 54 22 paper 2050 -21.7 -.54 .39 -.44 .27
    effect 69 43 water 740 -20 .14 .37 .63 .04
    effect 81 27 sweep 849 -17 .31 -.16 1.2 .13
 }
 6 {
    effect -4 128 water 280 -21 -.72 -.38 .6 .14
    effect 6 91 water 1020 -25 .32 .69 .85 .15
    effect 18 24 sweep 1310 -20.6 .57 -.4 -1.95 .14
    effect 30 10 paper 1860 -18 .41 .04 0 .08
    effect 41.9 10 water 1470 -12.4 -.13 .02 .79 .13
    effect 43.2 7 bubble 386 -17 .13 .11 1.87 .34
    effect 47.1 6 bubble 750 -19.7 -.11 -.06 .77 .35
    effect 51 6 bubble 1150 -23.1 -.33 -.41 .46 .27
    effect 65 23 sweep 1126 -19 -.22 .3 .63 .23
    effect 70 11 paper 1730 -19 0 -.38 -.52 .13
    effect 86 18 paper 1721 -26 .16 .02 .52 .13
 }
 7 {
    effect 6 22 water 2350 -29.9 .51 -.53 1.56 .31
    effect 14 24 glass 1282 -26 .37 .02 -.04 .51
    effect 23 27 sweep 1990 -24 -.59 .53 1.51 .31
    effect 37 13 bubble 870 -22 .04 .06 1.72 .48
    foreach {f v pan} {43 780 -.45 47 1070 .46 51 1560 -.57 55 1920 .36 59 2010 .5} {
        effect $f 11 paper $v -25 $pan $pan -.29 .12
    }
    effect 60 33 sweep 880 -21 -.39 .41 1.76 .56
    foreach {f v pan} {66 1865 .26 70 2349 -.52 75 2794 -.43 79 3136 .38 82 3729 -.31 87 4186 .45} {
        effect $f 13 glass $v -32.5 $pan $pan -.002 .8
    }
 }
 8 {
    effect 4 17 paper 875 -22 .07 -.22 .72 .26
    effect 21 31 rattle 16 -29.4 .27 .18 -4.25 .23
    effect 35 9 thud 193 -18 0 -.04 .3 .17
    effect 42 22 paper 1700 -15.7 .8 -.57 -.43 .12
    effect 48 13 sweep 1400 -19 .63 -.74 -1.14 .17
    effect 57 13 thud 161 -17 -.69 -.43 .23 .21
    foreach {t v} {58 1830 63 1569 67 1143 71 2341 77 2646} {
        effect $t 6 paper $v -20.5 -.21 .24 -.37 .18
    }
    effect 69 21 rattle 26 -28 .05 -.17 -4 .19
    effect 76 31 water 726 -25 -.17 .22 .7 .13
 }
 9 {
    effect 5 31 ping 698 -25.6 -.06 .04 -.014 .6
    effect 21 17 bubble 826 -24 -.04 -.21 .51 .43
    effect 28 24 sweep 1330 -25 -.61 .61 -.89 .34
    effect 37 46 water 227 -25 .65 -.21 .4 .17
    effect 46 13 thud 206 -18.8 .28 .2 .06 .31
    effect 49 22 ping 937 -20.2 .26 -.19 -.017 .57
    effect 53 16 rattle 21 -26.8 .18 -.33 1.61 .19
    effect 61 22 sweep 815 -18 .48 -.18 -1.35 .2
    effect 75 25 water 1108 -14.3 -.47 .29 .93 .32
    effect 77.8 14 thud 87 -16.3 -.13 .06 .22 .43
    effect 79 17 bubble 158 -17.7 0 .06 .65 .37
    effect 85 19 bubble 417 -19.8 .35 .48 .79 .25
    effect 91 16 bubble 650 -21 -.47 -.32 .74 .33
 }
 10 {
    effect -2 43 water 569 -26 .08 -.19 .19 .39
    effect 0 71 sweep 151 -17 .52 -.63 -1.77 .53
    foreach {t f} {3 615 9 205 25 484 34 329 37 663 41 914 50 890 57 407} {
        effect $t 9 bubble $f -25 .52 .21 .48 .45
    }
    effect 38 64 sweep 216 -20.2 -.62 .67 .83 .47
    effect 77.6 10 bubble 249 -14 .08 .22 .51 .39
    effect 78 18 ping 585 -21.9 .17 .21 .022 .57
    foreach {t f} {78 380 83 511 87 874 92 1156 93 713 96 1528 102 1241} {
        effect $t 7 bubble $f -24.5 .39 .66 .56 .54
    }
 }
 11 {
    effect 4 27 sweep 1342 -21 .07 .42 2.18 .2
    effect 15 78 water 373 -27 -.55 .45 .52 .17
    effect 31 29 sweep 437 -19.9 -.35 .33 -.85 .17
    effect 54 11 thud 187 -14.6 -.13 .1 .61 .21
    effect 55.7 17 ping 1530 -17 .07 .07 -.041 .33
    effect 57.2 28 ping 1252 -20.3 -.14 -.05 -.032 .42
    effect 55 23 water 1160 -16 -.37 .37 .71 .14
    foreach {t f} {59 562 60.5 1230 63 230 66 760 70 378 77 1356 82 894} {
        effect $t 6 bubble $f -22 .28 .36 .58 .19
    }
    effect 71 21 paper 2160 -25 .44 .68 .17 .11
 }
 12 {
    effect 2 27 rattle 15 -27 -.1 .04 1.62 .21
    effect 11 32 paper 1517 -20.4 .24 -.21 -.48 .26
    effect 37 8 thud 235 -17.3 -.09 .04 .42 .15
    effect 43 16 paper 1900 -18 -.19 .16 .31 .17
    effect 56 9 thud 182 -18.3 0 -.11 .22 .13
    effect 63 13 rattle 17 -26 .28 -.05 -.74 .2
    effect 66 9 thud 395 -17.7 0 0 .43 .13
    effect 66.9 30 ping 923 -21.3 .05 .07 -.02 .63
    effect 71 38 sweep 987 -23 .16 -.37 2.91 .63
 }
 13 {
    effect -12 71 sweep 477 -21 -.68 .66 1.31 .62
    effect 24 33 glass 932 -23 -.31 .23 .009 .57
    effect 41 45 ping 1480 -25.6 .17 -.32 -.01 .59
    for {set f 46} {$f<116} {incr f 5} {
        set pan [expr {.82*cos(.57*$f)}]
        effect $f 9 paper [expr {1480+700*sin(.63*$f)}] [expr {-23.8+3.7*sin(.81*$f)}] $pan [expr {-$pan*.5}] .16 .29
    }
    effect 75 39 sweep 682 -18.3 -.61 .43 -.86 .36
 }
 14 {
    effect 7 37 ping 526 -24 -.33 .14 .062 .53
    effect 24 24 rattle 41 -26 .19 -.37 -6.83 .36
    effect 41.7 9 thud 148 -16.9 .07 .14 .76 .42
    effect 42.1 22 ping 1760 -26 .06 .12 -.014 .65
    effect 38 36 paper 1610 -21 -.58 .31 -.45 .16
    effect 44 41 paper 1106 -20.6 .61 -.53 .83 .26
    effect 52 33 sweep 226 -16.6 -.23 .47 2.9 .43
    foreach {t p} {53 -.69 64 -.08 70 .21 81 .73} {
        effect $t 7 thud 273 -20.2 $p $p .71 .18
        effect $t 9 paper 1370 -19.9 $p $p .46 .25
    }
    effect 64 24 drum 56 -14.5 0 .04 .86 .5
    effect 72 47 sweep 1051 -24 .52 -.41 2.01 .53
 }
 15 {
    effect -7 44 motor 42 -24 .35 .17 -.27 .38
    effect 12 29 rattle 18 -24.3 -.34 .37 2.86 .42
    effect 32 9 thud 132 -16 -.13 .03 .65 .37
    effect 40 8 thud 270 -17.6 0 0 .5 .34
    effect 42 26 ping 510 -20 -.03 .03 -.025 .49
    foreach {t p} {53 -.42 60 .41} {
        effect $t 19 sweep 538 -19.8 $p $p .83 .12
        effect [expr {$t+5.5}] 9 thud 171 -18.4 $p $p .69 .26
    }
    effect 66 48 motor 64 -18.1 -.46 .6 -.43 .39
    effect 67 35 sweep 460 -17.8 -.66 .71 2.81 .53
    effect 73 32 drum 46 -15.3 .04 .17 .75 .33
 }
 16 {
    effect -5 63 sweep 137 -19 .13 -.27 -2.92 .67
    effect 17 25 ping 740 -28 .41 -.33 .04 .71
    effect 48 30 sweep 374 -26.6 -.41 .32 1.15 .64
    effect 74.1 9 thud 163 -13.4 .12 .06 .37 .16
    effect 74.3 21 ping 932 -22.8 -.05 -.17 -.024 .49
    effect 74.3 8 paper 2195 -20 .14 .3 -.27 .08
    effect 78 36 sweep 227 -24.5 .16 -.22 -.79 .06
 }
 17 {
    effect 3 46 motor 128 -27 -.41 .17 .31 .32
    effect 22 16 rattle 24 -26 -.34 .36 -6.53 .11
    effect 37 11 thud 171 -18.5 .13 .03 1.1 .17
    effect 43 17 rattle 23 -25.4 -.12 .34 1 .24
    effect 51 7 thud 229 -16.4 -.39 -.32 .48 .29
    effect 56 15 ping 831 -25.5 -.44 -.39 -.04 .34
    foreach t {55 59 62 67 71} {
        effect $t 7 paper [expr {1500+($t%5)*330}] -21.8 -.13 .31 -.16 .21
    }
    effect 70 17 sweep 900 -20.7 .11 .44 1.47 .27
    effect 78 22 ping 1245 -25.6 .05 .19 -.04 .71
 }
 18 {
    effect -6 36 sweep 831 -25.8 .51 -.37 -1.35 .44
    effect 24 34 glass 932 -25 .06 .25 .007 .71
    effect 31 87 water 720 -31.3 -.67 .37 .77 .34
    foreach t {32 42 51 60 70 80 91 103 115} {
        set p [expr {.43*sin($t*.086)}]
        effect $t 7 paper 1120 -23.7 $p [expr {$p*.48}] -.41 .17
        effect [expr {$t+.68}] 9 sweep 324 -23.1 $p [expr {-$p*.62}] -.27 .24
    }
    effect 54 47 ping 558 -24 .46 .51 -.017 .64
    effect 74 38 ping 705 -24.4 -.52 -.62 -.012 .57
 }
 19 {
    effect -5 38 sweep 651 -26 -.36 .57 -.41 .33
    effect 15 29 paper 1750 -20.5 .18 -.46 .49 .16
    effect 24 39 sweep 363 -20.7 .39 -.43 -1.38 .14
    effect 48.9 7 thud 152 -17.5 .01 -.04 .83 .13
    effect 49.5 11 paper 1620 -19.6 .24 -.24 .37 .12
    effect 54.9 6 thud 212 -24.6 -.09 -.06 .38 .14
    effect 60.5 8 thud 228 -18.6 -.04 .04 .24 .08
    effect 60.6 4 paper 1113 -22.5 -.03 .13 .21 .08
    foreach t {64 69 73 77 81} {
        effect $t 8 paper [expr {2011-13*$t}] -19.2 -.11 .18 .33 .23
    }
    effect 82 12 thud 298 -25 -.17 -.13 .14 .33
    effect 86 29 glass 1245 -26 .34 .02 .002 .59
    effect 92 38 ping 2093 -28.7 -.14 -.38 -.009 .65
 }
}
