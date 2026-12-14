# The column feet, floor perspective and reflections share a vanishing point.
use strict;use warnings;our ($t,$theta,$flare,$rise);
sub star_tile {
    my ($x,$y,$r,$c,$f)=@_;my @q;
    for my $i(0..15){my $a=$i*TAU/16;my $s=$r*($i%2?.57:1);push @q,$x+$s*sin($a),$y+$s*cos($a)}
    col($c);poly(@q);col($f);oval($x,$y,.23*$r);
}
sub garden {
    srand(129);
    lin(0,0,0,656,0,0x87b7bd,1,.47,0xd6e7d9,1,.78,0xffefd0,1,1,0xeece99,1);wash();
    glow(708,214,410,0xffedb6,.87);
    for my $i(0..2){
        my @q;
        for my $j(0..52){
            my $x=256+29*$j;my $y=509+32*$i+26*sin(.019*$x+$i*11)+54*sin(.009*$x+2.3*$i)+rand(15);
            push @q,$x,$y;
        }
        col((0x92bcb3,0x799d91,0x48706b)[$i],.69);poly(236,656,@q,1864,656);
    }
    for my $j(0..28){
        my $x=318+rand(1408);my $y=586-rand(91);my $w=rand(49)+19;
        col(rand()>.5?0xe2b981:0xe7cc98,.77);box($x,$y,$w,613-$y);
        col(0xa87953);poly($x-2,$y,$x+$w*.5,$y-15,$x+$w+3,$y);
        col(0x976744);box($x+.22*$w,$y+5,5,10);
    }
    for my $x(213,326,435,533,601,720,779,1233,1263,1317,1493,1685){
        my $h=136+rand(133);
        for my $k(0..139){
            my $v=$k/139;my $u=rand()-.5;my $r=(9+rand(17))*(1-.81*$v*$v);
            my $c=tint(0x1b4840,0x83a65e,rand(.51)+.32-$u*.63);
            col($c);oval($x+1.2*$u*$r,604-$v*$h,$r,2.25*$r);
        }
    }
    col(0xe8b77e);box(0,589,1920,49);
    col(0x785036);box(0,590,1920,6);
    for my $i(0..55){my $x=$i*36;col(0x387c79);box($x,608,34,26);star_tile($x+16,620,12,0xd7e3b9,0x447979)}
    glow(799,417,394,0xffebba,.54);
    snap(11);blur(11,3);paint(11);
}
sub pavement {
    lin(0,622,0,1080,0,0xffe3ab,1,.44,0xdcb58a,1,1,0xbd8b6b,1);box(0,622,1920,458);
    my $last=622;my $n=0;
    for my $y(639,663,694,737,799,886,1018,1211){
        for my $j(-20..19){
            my @p=(960+($last-474)*$j*.463,$last,960+($last-474)*($j+1)*.463,$last,
              960+($y-474)*($j+1)*.463,$y,960+($y-474)*$j*.463,$y);
            col((($j+$n)%2)?0xffeec8:0x9c8167,.27);
            poly(@p);col(0x6a5448,.43);line(1.4,@p,$p[0],$p[1]);
            my $x=($p[0]+$p[6])*.5;my $v=($y+$last)*.5;
            my $r=.114*($y-474);
            col(0x3f7269,.44);poly($x-$r,$v,$x,$v-.23*$r,$x+$r,$v,$x,$v+.23*$r);
        }
        $last=$y;$n++;
    }
    for my $i(0..4){
        my $y=675+$i*91;
        col(0x473542,.13);poly(-80,$y,672,$y+74,1676,$y+14,1255,$y-17,-54,$y-22);
    }
    col(0x132e38,.27);poly(0,644,388,653,924,1080,0,1080);
    col(0xfbe5ad,.31);poly(265,654,716,625,1650,1080,957,1080);
}
sub horse_arc {
    my ($x,$spring,$rx,$ry,$band,$depth)=@_;
    save();xf($x,$spring,0,$rx,$ry);
    my $v=$band/$rx;my $outer=1+$v;my $shade=$depth;
    lin(-1.1,-1.2,1.18,.07,0,tint(0x87412e,0x30252a,$shade),1,.61,tint(0xeab274,0x8c543b,$shade),1,1,tint(0x925230,0x362534,$shade),1);
    path(0,-$outer,-5,1,$outer,-5,1,$outer,.01,1,1,.01,
        2,1,-.586,.537,-1,0,-1,2,-.537,-1,-1,-.586,-1,.01,1,-$outer,.01,3);
    fill();
    my $n=23;
    my $warm=tint(0x9b3522,0x391a25,.4*$shade);
    my $cool=tint(0xffdfa9,0xa97b58,$shade*.56);
    for my $j(0..$n-1){
        my $a=PI*$j/$n;my $b=$a+PI/$n;
        my @q;
        for my $u(0..4){
            my $p=mix($a,$b,$u/4);push @q,-cos($p),-sin($p);
        }
        for my $u(reverse 0..4){
            my $p=mix($a,$b,$u/4);push @q,-$outer*cos($p),-$outer*sin($p);
        }
        my $c=$j%2?$warm:$cool;
        my $f=sin($a*.73);
        lin(-1,-1,1,.3,0,tint($c,0xffe1a0,.13),1,1,tint($c,0x5c231f,.31),1);
        poly(@q);
        col(0x54241c,.64);line(.006,@q,$q[0],$q[1]);
    }
    for my $s(1-.047,1,$outer-.02,$outer,$outer+.053,$outer+.091){
        my @q;for my $j(0..58){my $a=PI*$j/58;push @q,-cos($a)*$s,-sin($a)*$s}
        col($s<1?0x77351f:0x663221);line($s<1?.089:.036,@q);
        col($s==1?0xfffbc6:0xf2b56a,.85);line($s<1?.008:.012,@q);
    }
    for my $i(0..35){
        my $a=PI*($i+.54)/36;my $k=$outer+.071;
        col(0xffdc86,.78);oval(-cos($a)*$k,-sin($a)*$k,.009,.009);
    }
    for my $side(-1,1){
        next if $rx>219;my $k=$outer*.77*$side;
        col(0xffd881,.83);oval($k,-1.04,.13,.13);
        col(0x7b432b);oval($k,-1.04,.11,.11);
        star_tile($k,-1.04,.103,0xe9944e,0xffdaa0);
    }
    restore();
}
sub colonnade {
    my ($x,$y,$h,$r,$light)=@_;
    my $a=$y-$h;
    my $v=tint(0x6e352e,0x2b1822,$light);
    my $u=tint(0xffe6b6,0xb38c6c,$light);
    my $w=tint(0xf0ba87,0x94684a,$light);
    lin($x-$r,0,$x+$r,0,0,$v,1,.10,$w,1,.29,$u,1,.55,$w,1,.88,$v,1,1,0x5b342e,1);
    box($x-$r,$a,2*$r,$h);
    for my $j(-4..4){
        my $xx=$x+.19*$r*$j;
        col(0xffedbe,.26);line(.024*$r,$xx,$a+48,$xx,$y-2.6*$r);
        col(0x814630,.31);line(.021*$r,$xx+2,$a+48,$xx+2,$y-2.6*$r);
    }
    for my $i(0..6){
        my $d=(1.54,1.39,1.33,1.12,1.26,1.11,1.06)[$i]*$r;
        my $yy=$a+$i*$r*.196;
        lin($x-$d,$yy,$x+$d,$yy,0,$v,1,.26,$u,1,1,$v,1);
        box($x-$d,$yy,2*$d,$r*.203);
        col($i%2?0xffd784:0x642f21);line(1.6,$x-$d,$yy,$x+$d,$yy);
        my $base=$y-$i*$r*.205;
        lin($x-$d,$base,$x+$d,$base,0,$v,1,.3,$w,1,1,$v,1);
        box($x-$d,$base-$r*.21,$d*2,$r*.21);
        col($i%2?0x92552f:0x582b24);line(1.86,$x-$d,$base,$x+$d,$base);
    }
    my $k=$y-2.88*$r;
    lin($x-$r,$k,$x+$r,$k,0,0x174854,1,.32,0x348b89,1,.92,0x1b4043,1,1,0x17313b,1);
    box($x-$r,$k,$r*2,1.48*$r);
    for my $i(-2..2){for my $j(0..2){
        star_tile($x+$i*$r*.41,$k+$r*(.29+.45*$j),.212*$r,0xe5bf79,0x6b8e84);
    }}
    for my $i(0,1){col(0xeab675);box($x-$r,$k+$i*$r*1.44,$r*2,.063*$r)}
}
sub lantern {
    my ($x,$y,$s)=@_;save();xf($x,$y,.025*sin(1.8*$t+$x),$s);
    col(0x482823);line(2.4,0,-780,0,-46);
    blob(-24,-18,-13,-38,-5,-41,0,-56,5,-41,14,-37,24,-19);
    lin(-21,0,19,0,0,0xba5b24,1,.53,0xffef9c,1,1,0xa44123,1);
    poly(-22,-20,22,-20,16,26,0,49,-16,26);
    for my $i(-2..2){col(0x4c2824);line(3,$i*11,-20,$i*8,26,0,49)}
    line(4,-23,-21,23,-21);line(3,-17,26,17,26);
    col(0x8e4b27);oval(0,53,5,7);glow(0,0,81,0xffb31e,.28);
    restore();
}
sub vines {
    srand(1215);
    for my $side(-1,1){
        for my $i(0..15){
            my $x=$side<0?rand(403):1920-rand(337);
            my $y=rand(88)-58;my $l=rand(260);my $a=rand(47);
            col(0x24452e);bend(4,$x,$y,$x+$a,$y+$l*.51,$x-8,$y+$l);
            for my $j(1..62){
                my $k=rand();my $v=rand();
                my $dx=$x+$a*sin(PI*$k)+75*$v-34+4*$k*sin(1.83*$t+.023*$x);
                my $dy=$y+$l*$k+rand(42);
                my $r=4+rand(11);
                if(rand()>.52){
                    col(tint(0x0d4130,0xa8b148,rand()**2));oval($dx,$dy,$r,$r*.35,-.66+2*$v)
                }else{
                    col(tint(0x8f0c33,0xf5555a,rand()));oval($dx,$dy,$r*.61,$r*.79,$k);
                    col(0xffab7d,.68);oval($dx-3,$dy-2,$r*.33,$r*.19,-.6);
                }
            }
        }
    }
}
sub court {
    garden();pavement();
    # Open gallery. Side bays diminish towards the central view.
    for my $side(-1,1){
        save();xf(960,0,0,$side,1);
        lin(284,0,988,35,0,0x925137,1,.29,0x643326,1,.78,0x37222a,1,1,0x4a241f,1);
        poly(278,0,991,0,989,743,278,630);
        col(0x0f4b4a);poly(305,520,992,491,990,721,303,631);
        for my $i(0..24){
            my $u=$i/24;my $x=302+682*$u;
            for my $j(0..4){
                my $k=$j/4;my $y=mix(533-35*$u,619+86*$u,$k);
                star_tile($x,$y,7+7*$u,0xaa9b65,0x24656a);
            }
        }
        # The narrow galleries lead into carved cedar doors.
        for my $j(0..2){
            my $x=(365,546,813)[$j];my $r=(53,78,111)[$j];
            my $y=(655,673,718)[$j];my $h=$y-380;
            col(0x2d1b24);oval($x,380,$r,148);
            col(0xb47740);stroke(3.25);
            col(0x261926);box($x-$r,379,2*$r,$h);
            for my $i(0..16){
                my $a=PI*$i/16;
                col(0x825238);line(2.36,$x,380,$x-cos($a)*$r,380-sin($a)*148);
            }
            for my $k(1..5){
                my @q;
                for my $i(0..35){
                    my $a=PI*$i/35;push @q,$x-cos($a)*$r*$k*.183,380-sin($a)*136*$k*.2;
                }
                col($k%2?0xc18a4c:0x864e36);line(2,@q);
            }
            lin($x-$r,0,$x+$r,0,0,0x4a1d20,1,.38,0x984824,1,1,0x401c21,1);
            box($x-$r+5,378,2*$r-10,$h-13);
            for my $panel(-1,1){
                my $xx=$x+.48*$panel*$r;
                my $w=.378*$r;
                for my $k(0..2){
                    my $yy=396+.297*$k*$h;
                    col(0x321620);box($xx-$w,$yy,2*$w,$h*.248);
                    col(0xc08143);stroke(2.3);
                    col(0x7b3825);box($xx-$w+5,$yy+5,2*$w-10,$h*.248-10);
                    col(0xb56e34);stroke(1.44);
                    my $ym=$yy+.125*$h;
                    star_tile($xx,$ym,$w*.78,0x4c2221,0xd9a15a);
                    star_tile($xx,$ym,$w*.45,0xc07f46,0x57251d);
                    for my $i(-1,1){for my $l(-1,1){
                        col(0xf2af5c);oval($xx+$w*.76*$i,$ym+.086*$h*$l,2.06);
                    }}
                }
                my $xh=$x+$panel*.181*$r;
                my $yh=378+.503*$h;
                col(0xf6ad4f);oval($xh,$yh,4.8);
                path(5,$xh,$yh+5,6.3,8,0);col(0xefab5e);stroke(2.5);
            }
            col(0x251621);line(5,$x,382,$x,$y-13);
            for my $k(1..3){col(0x301d25);box($x-$r-3,$y-16+5*$k,2*$r+6,4.6);
                                 col(0xa16b48);box($x-$r-3,$y-17+5*$k,2*$r+6,1.7)}
            lin($x,394,$x,$y,0,0x120f23,.53,.75,0x141120,.25,1,0x140d21,.42);
            box($x-$r,373,2*$r,$h-2);
        }
        restore();
    }
    save();path(4,670,-220,580,650);clip();horse_arc(960,358,279,281,54,.21);restore();
    for my $side(-1,1){
        for my $p([370,355,77,225,28,.61,289,446],[552,293,104,232,44,.49,446,652],[818,214,158,274,65,.31,652,987]){
            my ($left,$right)=@$p[6,7];
            save();path(4,960+($side<0?-$right:$left),-140,$right-$left,588);clip();
            horse_arc(960+$p->[0]*$side,@$p[1..5]);restore();
        }
        colonnade(960+289*$side,637,286,24,.22);
        colonnade(960+446*$side,665,362,34,.38);
        colonnade(960+652*$side,704,478,47,.22);
        colonnade(960+957*$side,758,573,68,.36);
        lantern(960+526*$side,203,.9);
        lantern(960+782*$side,113,1.42);
    }
    glow(757,247,545,0xffdc8a,.25);
    vines();
    # Sunlight through narrow openings and floating motes.
    lin(646,-30,1350,680,0,0xffdf95,.15,1,0xffdf95,0);
    poly(250,0,594,0,1287,728,1059,693);
    col(0xffefb6,.043);poly(637,0,703,0,1554,793,1310,754);
    srand(421);
    for(1..165){
        my $x=1910*rand()+17*sin(1.08*$t+rand(TAU));my $y=642*frac(rand()+$t*(.011+.022*rand()));
        my $r=.43+rand(1.66);col(0xfff5ce,.49*rand()+.11);oval($x,$y,$r);
    }
    snap(9);
    my @uv;my ($m,$n)=(67,54);
    for my $j(0..$n){
        my $y=622+$j*458/$n;
        for my $i(0..$m){
            my $x=1920*$i/$m;my $b=628+126*(abs($x-960)/960)**1.92;
            push @uv,$x,$b-($y-$b)*1.04,.55*ease(0,16,$y-$b);
        }
    }
    grid(9,0,622,1920,458,$m,$n,@uv);
    # Warm side light and two penumbras on the glazed tiles.
    glow(887,691,594,0xffdda1,.33,.31);
    glow(1063,837,324+269*$flare,0x1b1927,.61,.21,-.064);
    glow(962,829,111,0x411d20,.76,.169);
    col(0x241b2a,.19);poly(903,823,1181,783,1475,775,1554,820,1276,861,985,842);
}
1;
