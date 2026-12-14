# Between the last market stalls and a Streamline Moderne picture house.
use strict;use warnings;
our $t;
my ($cx,$cy,$scale,$turn,$roll,$spin,$impact_x,$impact_y);
sub pavement {582+.065*abs($_[0]-795)}
sub bulb {
    my ($x,$y,$size,$a)=@_;my $c=tint(0xd76118,0xffea8b,$a);
    glow($x,$y,7.4*$size,0xff660c,$a*.68);
    col($c);oval($x,$y,$size);
    col(0xffffd7,$a);oval($x,$y-.08*$size,$size*.81);
}
sub palm {
    my($x,$y,$k,$ang)=@_;save();xf($x,$y,$ang,$k);
    col(0x0d3046);path(0,-13,0,2,9,-117,-24,-282,-81,-398,1,-74,-396,2,-9,-268,20,-92,16,0,3);fill();
    for my $i(0..15){
        save();xf(-76,-394,($i%8)*.366-.92+rand(.25)+.031*sin(3.2*$t+1.8*$i),$i%2?1:-1,.88+rand(.32));
        my $len=104+rand(84);
        col(0x0b2b40,.9);bend(3.4,0,0,$len*.26,-25,$len*.67,-34,$len,-9);
        for my $j(0..29){
            my $u=$j/30;my $v=sin(PI*$u);my $dx=$u*$len;my $dy=-27*$v-9*$u;
            my $l=(16+rand(31))*($v*.65+.35);my $dir=$j%2?1:-.5;
            poly($dx,$dy,$dx+9,$dy-2,$dx+32+.26*$l,$dy+($l+13*$u)*$dir);
        }
        restore();
    }
    restore()
}
sub skyline {
    lin(0,-50,0,620,0,0x091e40,1,.59,0x235485,1,.91,0x52a3bd,1,1,0x8cb6c3,1);wash();
    srand(41);
    for(1..65){glow(rand(2200)-100+7*$t,rand(456),rand(523)+121,rand()>.37?0x0b284b:0x89d1fb,rand(.098)+.022,.14+rand(.19),-.07)}
    for my $j(0..2){
        my $x=166;
        for(1..32){
            my $w=16+rand(61);my $y=328+rand(153)+39*$j;
            my $h=tint(0x16314b,0x4785a3,.62-.21*$j);
            col($h,.8);box($x,$y,$w,627-$y);box($x-2,$y,4+$w,4);
            box($x+4,$y-12,$w*.34,12);
            if(rand()>.5){line(1,$x+$w*.6,$y-49,$x+$w*.6,$y)}
            for(my $v=$y+11;$v<573;$v+=13){
                for(my $u=$x+3;$u<$x+$w-3;$u+=10){
                    my $is=rand();col($is>.93?0xffc276:0x132f4b,$is>.93?.48:.36);box($u,$v,4.2,6);
                }
            }
            $x+=$w+2;
        }
    }
    # A hazy cupola and spires behind the trading street.
    save();xf(843,519,.013,.76);col(0x173c59);
    box(-54,-141,108,178);box(-68,-156,136,21);
    path(0,-54,-155,2,-61,-210,-14,-211,0,-252,2,18,-210,58,-210,54,-155,3);fill();line(2,0,-238,0,-273);oval(0,-252,4);
    for my $i(-1,1){box(45*$i-7,-217,14,125);oval(45*$i,-222,10,15);line(2,45*$i,-219,45*$i,-254)}
    for my $i(-2..2){col(0x264e68);oval($i*18,-115,6.3,18);col(0xd39e64,.53);box($i*18-6,-122,12,22)}
    restore();
    glow(830,515,447,0x76c7d4,.49,.76);
    palm(1022,585,.61,.07);palm(658,567,.82,-.11);palm(385,617,1.32,.43);
    for my $i(0..3){
        my $x=-30+$i*177;my $y=-10+$i*87;
        lin($x,$y,$x+259,$y+488,0,0x141d31,1,1,0x20455c,1);
        poly($x,$y,$x+182,$y+72,$x+182,647,$x,647);
        for my $j(0..3){
            my $yy=$y+42+81*$j;
            for my $k(0..3){
                my $xx=$x+19+$k*41;my $s=$yy+$k*11;
                col(rand()>.77?0xd77946:0x07182a,.72);
                poly($xx,$s,$xx+25,$s+5,$xx+25,$s+44,$xx,$s+39);
                col(0x102938);line(2,$xx+12,$s,$xx+12,$s+42);
                for(1..4){line(1.1,$xx,$s+24+4*$_,$xx+24,$s+27+4*$_)}
            }
            col(0x0a1e32);line(7,$x,$yy+50,$x+183,$yy+96);
            col(0x387090,.64);line(2,$x,$yy+47,$x+183,$yy+93);
        }
    }
    # Looped power lines, insulators and a wet streetlight.
    col(0x091d30);line(9,594,601,556,200);line(7,498,231,608,222);
    for my $i(0..4){
        my $x=509+22*$i;my $y=222-2*$i;line(5,$x,$y-10,$x,$y+6);
        path(0,-195,-118+$i*26,2,44,111+$i*51,259,226+$i*10,$x,$y,
             2,790+$i*22,151-$i*34,1068,125+45*$i,1364,-111+33*$i);
        stroke($i==1?4:1.78);
    }
    col(0x0b263a);bend(7,685,551,670,321,679,296,746,287);
    col(0x0a2132);blob(720,290,750,280,771,289,767,297,718,300);
    bulb(746,296,7,.9);glow(746,296,111,0xffac4b,.39);
    for my $i (0..31){
        my ($x,$y)=(658+rand(408),527+rand(54));my $r=rand(5)+1.4;
        my $c=rand()>.5?0xff7539:0xa7eafa;
        glow($x,$y,$r*6,$c,.34);col($c,.79);oval($x,$y,$r);
    }
}
sub market {
    srand(52);
    for my $i(reverse(0..4)){
        my $s=1/(1+.37*$i);my $x=762-841*$s;my $base=pavement($x);
        save();xf($x,$base,0,$s);
        my $w=289;my $c=(0xad3734,0x08676a,0xac482f,0x115755,0x972239)[$i];
        col(0x101c2c);box(-34,-303,$w+58,303);
        lin(0,-253,0,0,0,0xff8d35,.49,.52,0x99411c,.17,1,0x090e1a,.68);box(0,-249,$w,248);
        for my $j(0..8){
            my $xx=$j*35;my $yy=-231+rand(51);my $k=rand(21);
            col(0x150e1a);line(2,$xx,-288,$xx,$yy);
            for my $l(0..13){
                my $h=$yy+$l*3;col(rand()>.31?0xff9a1c:0xffcc4e,.74);oval($xx+3*sin(1.9*$l),$h,3+rand(5),3+rand(3));
            }
            if($j%3==0){bulb($xx+8,$yy+12,6,.93);glow($xx,$yy,78,0xff6f19,.47)}
        }
        for my $j(0..3){
            my $xx=8+71*$j;my $yy=-72+rand(27);
            col(0x201628);box($xx-1,$yy,68,-$yy);
            col(0x7b4131);for(1..4){box($xx,$yy+11*$_,63,5)}
            col(0xa95f31);box($xx-3,$yy,71,6);
            for(1..49){
                my $r=rand(4)+2;my $u=rand(63);my $v=rand(24)*sin(PI*$u/63);
                col(tint($j%2?0x35843b:0xeb4818,0xffcb33,rand(.71)));oval($xx+$u,$yy-$v,$r);
                col(0xffe78b,.52);oval($xx+$u-1,$yy-$v-2,1.5);
            }
        }
        col(0x0c1d27);line(8,24,-250,25,4);line(5,$w,-215,$w,4);
        for my $j (0..12){
            my $x0=$j*29-45;my $y0=-256+$j*5.5+sin($j*.8)*6;
            my $x1=$j*25-84;my $y1=-389+$j*6;
            my $f=$j%2?tint($c,0xffda90,.53):$c;
            lin($x1,$y1,$x0,$y0,0,tint($f,0x102045,.64),1,.74,$f,1,.92,tint($f,0xb1f1ef,.31),1,1,$f,1);
            poly($x1,$y1,$x1+27,$y1+5,$x0+31,$y0+7,$x0,$y0+3);
            col(tint($f,0x081a29,.36));
            path(0,$x0,$y0,1,$x0+30,$y0+5,1,$x0+30,$y0+28,2,$x0+23,$y0+40,$x0+4,$y0+36,$x0,$y0+21,3);fill();
            col(0x88bfd1,.33);stroke(1.25);
            if($j%3==0){
                col(0xc0e7f1,.31);line(1.4,$x0+28,$y0+26,$x0+25,$y0+99);
                for(0..4){oval($x0+25,$y0+35+214*frac(.187*$_+2.57*$t+$j),1.3,4.4)}
            }
        }
        restore();
    }
}
sub umbrellas {
    for my $p ([481,605,.76,0x8b1d32],[314,627,1.12,0x092438],[627,596,.45,0xb56f20],[1135,612,.62,0xb32728],[1827,643,.89,0x0b5464]){
        my ($x,$y,$k,$c)=@$p;my $s=.015*sin(4*$t+$x);
        save();xf($x,$y,$s,$k);
        col(0x091629);line(11,-9,-77,-17,-1);line(12,8,-78,15,-2);oval(-18,-3,14,5);oval(17,-3,14,5);
        col(tint($c,0x0c1929,.79));blob(-10,-159,-26,-132,-22,-91,-35,-37,13,-32,28,-42,20,-119,14,-151);
        col(0x0e1824);oval(2,-162,17,23);line(4,23,-194,23,-97);
        col(0x11212a);line(11,-19,-132,4,-105,22,-117);
        save();xf(12,-210+$s*142,-.115);
        for my $j(0..7){
            my($x0,$x1)=(-93+23.25*$j,-93+23.25*($j+1));
            my ($y0,$y1)=(15+28*($x0/93)**2,15+28*($x1/93)**2);
            lin(0,-12,$x0,47,0,tint($c,0x74aac6,.41),1,1,tint($c,0x030919,.68),1);
            path(0,0,-13,2,$x0*.63,-11,$x0,$y0-23,$x0,$y0,2,$x0+6,$y0-9,$x1-6,$y1-9,$x1,$y1,2,$x1,$y1-23,$x1*.63,-11,0,-13,3);
            fill();col(0xa0decf,.32);stroke(.97);
        }
        col(0xb2f3ef,.8);line(3,0,-13,0,-18);restore();restore();
    }
}
sub deco {
    my ($x,$y,$r)=@_;save();xf($x,$y,-.135,$r/50);
    for my $i(-1,1){
        save();xf(0,0,0,$i,1);
        for my $k(0..3){
            my $w=129-19*$k;my $v=-30+13*$k;
            col(0xd68430);poly(20,$v,$w,$v,$w-10,$v+8,20,$v+8);
            col(0xffec95);line(2,38,$v+1,$w,$v+1);
        }
        restore();
    }
    col(0x723224);oval(0,0,57);col(0xffc452);stroke(4);col(0xfff2ae);stroke(1.6);
    col(0x3b1c24);oval(0,0,49);col(0xffb63f);stroke(3);
    col(0xffcd5d);oval(0,0,43);
    for my $i(0..5){
        my $a=TAU*$i/6;col(0x7c2812);oval(28*sin($a),28*cos($a),10.36);
        col(0xffef9f);stroke(1.7);
    }
    col(0x2f1920);oval(0,0,7);col(0xfff399);oval(0,0,3.6);restore();
}
sub cinema {
    my $bx=1041;
    lin(977,0,1941,271,0,0x183146,1,.34,0x704744,1,.67,0x834533,1,1,0x361c29,1);
    poly($bx,619,$bx,160,1158,78,1158,34,1398,-104,1970,-125,1967,672);
    for my $j(0..14){
        my $u=$j/14;my $x=1063+944*$u;my $y=187-429*$u;my $w=26+24*$u;
        lin($x,0,$x+$w,0,0,0x331d2a,1,.27,0xda8d51,1,.57,0x9f5843,1,1,0x311627,1);
        box($x,$y,$w,364-$y);col(0x1c2033);box($x+$w*.30,$y+23,$w*.56,367-$y);
        col(0xff6715);line(4,$x+$w*.54,$y+33,$x+$w*.54,361);
        col(0xffdb63);line(1.35,$x+$w*.54,$y+33,$x+$w*.54,361);
        glow($x+$w*.56,141,221,0xff6015,.35,.14,PI/2);
    }
    # Stepped crown with a radial light fan above the canopy.
    save();xf(1533,165,-.14,1.13,1);
    col(0x341722);oval(0,0,215);
    for my $i(0..28){
        my $a=PI*($i-14)/28;my $r=194-32*abs(sin($a));
        col($i%2?0x923518:0xff9a22);line(13,42*sin($a),-42*cos($a),$r*sin($a),-$r*cos($a));
        col(0xffe479,.87);line(2.32,42*sin($a),-42*cos($a),$r*sin($a),-$r*cos($a));
        bulb($r*sin($a),-$r*cos($a),3.62,.68+.31*sin(5*$t+.95*$i));
    }
    for my $r(61,94,116,218){path(5,0,0,$r,$r,0);col(0xff6132);stroke(7);col(0xffce69);stroke(2.28)}
    restore();
    col(0x261220);poly(1043,328,1994,277,1961,655,1043,602);
    for my $j (0..10){
        my $u=$j/10;my $x=1046+951*$u**1.29;my $r=1.08+.63*$u;
        my $y=pavement($x);
        save();xf($x,$y,0,$r);
        lin(0,-182,0,0,0,0xed7c1d,1,.63,0xffc865,1,1,0xb43818,1);
        box(0,-174,68,174);
        col(0x462028);box(2,-160,58,149);
        lin(0,-150,51,0,0,0x9a3c1b,1,.5,0xffb244,1,1,0x5a1c17,1);box(7,-148,48,109);
        col(0x842424,.8);poly(7,-148,29,-148,13,-102,8,-40);poly(53,-148,44,-148,45,-96,53,-43);
        col(0x421824);box(28,-151,4,126);box(1,-135,59,5);
        col(0xffd287);line(2,24,-81,24,-61);line(2,36,-81,36,-61);
        for my $u(0..3){col(0xff9f35);box(3,-12+$u*3,57,1.31)}
        lin(-9,0,8,0,0,0x54232b,1,.34,0xde7431,1,.54,0xffbd73,1,1,0x52212a,1);
        box(-9,-173,17,174);col(0xffdc83);line(2,-5,-175,-5,-21);
        restore();
    }
    # Portrait poster and illuminated ticket case.
    save();xf(1666,548,-.016,1.1);
    col(0x361821);box(-56,-90,112,171);col(0xff8431);stroke(4);
    lin(0,-75,0,78,0,0x074458,1,.5,0x3aa7a1,1,1,0xe45725,1);
    box(-47,-80,94,150);col(0xfee898);stroke(2);
    col(0xffc744);oval(0,-21,43);
    col(0x261927);blob(-45,37,-26,3,-30,-31,-15,-52,1,-50,15,-37,9,-12,-7,5,12,24,31,55,-42,57);
    col(0xe97442);blob(2,-45,12,-28,18,-21,12,-17,7,-10,-9,-10,-14,-25);
    col(0x241526);blob(19,-19,35,-18,41,4,34,32,44,66,7,67,-3,44,15,22,10,10);
    col(0xffae55);blob(27,-10,17,-9,7,1,11,7,16,11,24,9);
    col(0xc5261d);poly(45,66,-44,66,-45,30,6,40,32,14);restore();
    # The soffit is seen from below.
    lin(0,318,0,474,0,0x37131f,1,.61,0x8a3719,1,1,0xef8427,1);
    poly(949,402,1034,473,1927,405,1981,313);
    for my $j(0..5){
        my $v=$j/5;my $x0=975+82*$v;
        for my $i (0..36){
            my $u=$i/34;my $x=$x0+989*$u;my $y=398+65*$v-73*$u;
            bulb($x,$y,2.05+2.04*$u,.57+.29*sin(2.3*$t+$u*8));
        }
    }
    # Curved horizontal marquee recedes to the left.
    my @rows;my @lip;
    for my $j(0..7){
        my $v=(0,.056,.13,.206,.754,.843,.923,1)[$j];
        my @q;
        for my $i(0..69){
            my $u=$i/69;my $x=945+1061*$u-19*sin(PI*$v)*exp(-10*$u);
            my $y=mix(303-184*$u**.69,403-82*$u**1.13,$v);
            push @q,$x,$y;
        }
        push @rows,\@q;
    }
    my @palette=(0x45252b,0xb7361d,0xff9d37,0x7a1820,0xd23b14,0xffae36,0x42192b);
    for my $j(0..6){
        my @q=@{$rows[$j]};
        push @q,@{$rows[$j+1]}[2*$_,2*$_+1] for reverse(0..69);
        my $c=$palette[$j];
        lin(925,251,1970,278,0,tint($c,0x371629,.53),1,.43,$c,1,.87,tint($c,0x300e20,.25),1,1,$c,1);
        poly(@q);col(0xffcc62,.83);line($j==3?4:2,@{$rows[$j]});
    }
    for my $j (0,1){
        my $row=$rows[$j?5:2];
        for my $i (0..69){
            my $u=$i/69;my ($x,$y)=@$row[$i*2,$i*2+1];
            my $a=.28+.72*(.5+.5*cos(1.22*$i-12.5*$t+$j*2))**2;
            bulb($x,$y+($j?-3:0),3.4+1.7*$u,$a);
        }
    }
    for my $i(0..20){
        my $u=$i/20;my $x=968+985*$u;my $y=349-122*$u**.86;
        next if abs($x-1487)<129;
        my $r=13+22*$u;
        col(0xffb54d);line(2,$x-$r*.53,$y+2,$x,$y-$r,$x+$r*.53,$y-2,$x,$y+$r,$x-$r*.53,$y+2);
        bulb($x,$y,4,.72+.25*cos(8*$t+$i*.82));
    }
    deco(1487,284,55);
    glow(1283,367,441,0xff7508,.21,.36,-.14);
    glow(1801,216,426,0xff8a31,.18,.38,-.16);
}
sub auto_pos {
    my $v=shift;
    my @key=([-.6,837,.14],[0,815,.18],[1.1,799,.222],[2.31,820,.323],[3.22,798,.52],[3.71,757,.766],
        [4,697,.953],[4.34,520,1.206],[4.67,175,1.59],[5.03,-463,2.055],[5.52,-1640,2.59],[6,-3110,3.07],[6.5,-4620,3.5]);
    my $i=1;$i++ while $i<$#key-1 && $v>$key[$i+1][0];my($p,$q,$r,$s)=@key[$i-1..$i+2];
    my $dt=$r->[0]-$q->[0];my $z=clamp(($v-$q->[0])/$dt,0,1);
    my ($x,$k)=map {mix($q->[$_],$r->[$_],$z*$z*(3-2*$z))+$dt*$z*(1-$z)*
        ((1-$z)*($r->[$_]-$p->[$_])/($r->[0]-$p->[0])-$z*($s->[$_]-$q->[$_])/($s->[0]-$q->[0]))} 1,2;
    return ($x,582+193*$k,$k)
}
sub tyre {
    my($x,$y,$ratio,$size)=@_;save();xf($x,$y-68*$size,0,$size);
    my $w=27+$ratio*28;
    lin(-$w,0,$w,0,0,0x0b1620,1,.32,0x28313b,1,.55,0x141c26,1,1,0x020813,1);
    oval(0,0,$w,68);
    for my $i(0..19){
        my $u=frac(($i/20)+$spin);my $y=130*$u-65;
        my $r=$w*sqrt(1-($y/68)**2);
        col(0x768293,.31);line(1.2,-$r*.89,$y,-$r*.27,$y+6,$r*.30,$y);
    }
    save();xf(16*(1-$ratio*.48),0,0,.13+$ratio*.59,1);
    col(0x111925);oval(0,0,53,62);col(0x52575c);stroke(1.6);
    col(0x536877);oval(0,0,35,37);col(0x090c17);oval(0,0,28);
    for(0..6){my $a=TAU*($_/7+$spin);col(0x8ea3a8);line(5,0,0,26*sin($a),27*cos($a))}
    col(0x1d2833);oval(0,0,15);col(0xd2dddd);stroke(2.4);restore();restore();
}
sub autorickshaw {
    return if $cx < -$scale*630;
    save();
    my $span=90+284*$turn;my $w=1-.235*$turn;
    tyre($span-157,-32,.17+.29*$turn,.915);
    tyre($span+116,-31,.44+.55*$turn,.95);
    tyre(0,0,.065+.83*$turn,1);
    my $b=.9*sin($t*33)+1.4*cos($t*24)+8*exp(-(($t-4.075)/.079)**2);
    xf(0,$b,$roll);
    # Open passenger bay and the raked rear canopy.
    save();xf($span,0);
    lin(0,-591,0,-51,0,0x070e19,1,.58,0x172132,1,.93,0x060c13,1,1,0x243141,1);
    blob(-189,-109,-199,-348,-179,-558,-127,-599,108,-587,157,-501,186,-133,149,-103,-6,-74);
    col(0x657578);stroke(4);
    col(0x060d1b);box(-137,-470,236,313);
    lin(-130,-184,141,-181,0,0x080d18,1,.65,0x581a1b,1,1,0xa64720,1);
    blob(-93,-303,88,-302,107,-280,113,-200,118,-161,-75,-154,-107,-185);
    col(0x9b5132);line(3,-62,-202,108,-201);
    for my $j(0..5){col(0x090814,.54);line(2,-77+29*$j,-277,-70+29*$j,-217)}
    col(0x161e24);blob(89,-501,132,-435,189,-164,158,-132,113,-183,84,-364);
    col(0xf3a510);line(7,144,-391,181,-182);
    restore();
    lin(0,-164,0,-73,0,0x182a33,1,.5,0x081019,1,1,0x344654,1);
    poly(-174,-183,$span+165,-184,$span+154,-129,$span+68,-80,-80,-90);
    col(0x99a3a5);line(4,114,-108,$span+34,-114,$span+68,-159);
    col(0x080d18);line(8,130,-119,$span+62,-123);
    col(0xffad16);line(7,113,-172,$span+145,-183);
    # Soft roof and yellow vinyl: its side foreshortens as the auto approaches.
    lin(65,-578,$span+203,-312,0,0xf7b414,1,.58,0xc57508,1,1,0x794013,1);
    path(0,-181,-508,2,-185,-627,-73,-643,83,-638,1,$span+87,-613,
         2,$span+156,-605,$span+168,-529,$span+194,-357,
         1,$span+128,-348,2,$span+99,-459,$span+128,-504,$span+29,-516,1,95,-525,3);fill();
    col(0x090c15);stroke(6);col(0xffd951);stroke(1.8);
    for my $i(0..3){
        col(0x8a470c,.52);bend(1.8,81,-626+$i*8,$span+67,-610+$i*8,$span+132,-590+$i*9,$span+162,-522+$i*12);
    }
    col(0x0c1721);line(12,$span+94,-513,$span+128,-189);col(0xf9c36d);line(2,$span+91,-499,$span+126,-201);
    col(0x081827,.68);poly(-163,-510,119,-530,137,-260,-134,-271);
    # Driver, canvas seat and handlebars.
    save();xf(29+69*$turn,-329,.05*sin(12*$t)+.035*$turn);
    col(0x8d6b3f);blob(-32,-61,7,-83,47,-57,63,71,16,113,-57,73);
    col(0x3d2b22);blob(-23,-36,-21,-91,12,-111,16,-67,6,-44,-5,-29);
    col(0x100e17);blob(-38,-92,-41,-114,-30,-131,-19,-129,-10,-137,19,-128,32,-104,23,-77,7,-108,-22,-105);
    lin(-39,-95,17,-81,0,0xd08b53,1,.65,0x8b482f,1,1,0x41211c,1);
    blob(-31,-101,-17,-110,10,-104,14,-76,-4,-55,-24,-61,-29,-77,-34,-83);
    col(0xc68655);oval(12,-84,5,9);
    col(0x19101a);bend(3,-32,-93,-27,-95,-21,-94);bend(3,-14,-94,-9,-96,1,-93);
    for my $j (-26,-7){col(0xf0bb80);oval($j,-90,4.3,2);col(0x1a1422);oval($j-1,-90,2.4)}
    col(0xd18955);poly(-19,-92,-25,-79,-18,-78);
    col(0x170e13);blob(-29,-72,-22,-77,-17,-76,-12,-77,-2,-70,-15,-72);
    col(0xa76246);bend(1.5,-24,-68,-18,-67,-9,-69);
    col(0x43271a);poly(-21,-43,-17,-25,-8,-36,5,-29,15,-47,-8,-40);
    col(0x8e5936);line(15,-19,-24,-69,29,-105,28);
    col(0xd2945c);oval(-107,29,10,7);
    col(0xd5ae61);line(7,20,-45,43,-28,63,38);
    col(0xa07443);line(19,41,-11,20,50,-54,30);
    col(0xf7bc71);line(3,50,-9,24,54,-32,38);restore();
    col(0x586879);line(6,-104,-284,102,-282);col(0x12121e);line(10,88,-282,140,-284);
    save();xf(0,0,0,$w,1);
    lin(-133,-501,129,-284,0,0x116078,.74,.42,0x203948,.55,.68,0x131f2b,.45,1,0x122c3f,.78);
    path(0,-170,-277,2,-175,-350,-148,-493,-131,-523,2,-88,-558,101,-558,133,-520,
         2,156,-474,171,-328,168,-274,1,0,-238,3);
    fill();col(0x060c16);stroke(20);col(0x5f7684);stroke(6);col(0xbddeed);stroke(1.6);
    save();clip();col(0xb2f4fa,.126);poly(-240,-509,-122,-585,55,-281,-17,-245);
    col(0xd4eefd,.09);poly(-35,-530,-2,-541,156,-341,149,-291);
    srand(428);
    for(1..140){my $x=rand(340)-170;my $y=-503+243*frac(rand()+.52*$t);my $w=rand(1.38);
        col(0xc9f8ff,rand(.5));line($w,$x,$y,$x-1,$y+rand(11))}
    my $a=.43+.74*sin($t*6.2);
    col(0x020712);line(3,-57,-276,-57-114*sin($a),-276-114*cos($a));
    line(6,-57-78*sin($a),-276-78*cos($a),-57-193*sin($a),-276-193*cos($a));
    restore();
    # Fascia with a gold arch, two amber flashers and wheel fender.
    rad(-75,-193,11,0,-173,234,0,0x364351,1,.64,0x0e1823,1,.92,0x070c14,1,1,0x091322,1);
    blob(-177,-274,-128,-270,12,-257,172,-271,194,-166,157,-112,60,-108,0,-168,-68,-97,-158,-119,-198,-183);
    col(0x75848c);stroke(3.21);
    col(0xf9ad12);bend(17,-177,-265,-72,-251,64,-250,175,-263);
    col(0xffea82);bend(2,-176,-269,-70,-256,57,-255,175,-269);
    for my $i(-1,1){
        col(0x06101b);oval(136*$i,-204,28,24);col(0x778b8c);stroke(3);
        col(0xf0730d);oval(136*$i,-203,20,17);col(0xffdc54);oval(133*$i,-207,13,9);
        glow(136*$i,-204,52,0xf55c0c,.52);
        col(0x242d37);bend(6,145*$i,-357,207*$i,-390,214*$i,-430);
        col(0x141c25);oval(214*$i,-432,21,26,.31*$i);col(0xc3dee8);stroke(2.26);
        col(0xada889);bend(8,54*$i,-184,40*$i,-130,29*$i,-66);
    }
    lin(-218,-535,214,-558,0,0xac5906,1,.29,0xffcb1c,1,.64,0xfbb00d,1,1,0xb06106,1);
    path(0,-194,-476,2,-194,-608,-151,-650,-14,-644,
         2,122,-649,190,-622,192,-479,1,138,-514,2,120,-546,-97,-555,-136,-517,3);fill();
    col(0x070e19);stroke(7);col(0xeabd53);stroke(2.66);
    col(0x111922);bend(14,-178,-568,-128,-602,8,-609,137,-594,183,-558);
    col(0x374353);bend(3,-177,-568,-123,-605,0,-608,133,-597,185,-553);
    col(0x100f15);blob(-45,-596,-36,-620,39,-618,49,-587,2,-580);
    col(0xffdb74);box(-30,-611,65,14);
    lin(-48,-138,66,-133,0,0x06101c,1,.39,0x657b88,1,.48,0x263644,1,1,0x080e18,1);
    blob(-54,-77,-49,-146,-33,-163,31,-163,53,-128,58,-74,42,-95,-39,-97);
    col(0xa1bbc6);stroke(3);
    col(0x0b131e);oval(0,-198,54,53);col(0xa3b2b0);stroke(7);col(0x3a4653);stroke(3);
    col(0xfde299);oval(0,-198,40,39);
    col(0xfffcee);oval(0,-198,35,34);
    mode(1);glow(0,-198,214,0xffbb44,.43);glow(0,-198,109,0xffedac,.76);
    glow(0,-198,318,0xffb259,.57,.028);mode(0);
    restore();restore();
}
sub rain {
    my ($front)=@_;srand(713+$front);
    my $n=$front?1047:2061;
    for my $i(1..$n){
        my $s=rand();my $v=($front?1.4:.87)+$s*.62;
        my $x=rand(2138)-95;
        my $y=1340*frac(rand()+$t*$v*1.36)-162;
        $x-=.093*$y+22*sin($t*.83+$x);
        my $l=($front?43:17)*$v*(.56+.82*$s);
        col($x>1050?0xfff5d1:0xb7ecff,($front?.115:.082)*(.48+2.1*rand()));
        line(($front?1.35:.66)*$s+.37,$x,$y,$x-$l*.153,$y+$l);
    }
}
sub surface {
    srand(7124);
    for(1..1249){
        my $x=rand(1920);my $d=rand();my $y=pavement($x)+467*$d;
        my $u=frac(rand()+$t*(1.61+.72*rand()));my $r=(.21+$d)*(9+rand(35))*sqrt($u);
        my $c=$x>1080?0xffce8b:0xa3e7fa;
        path(5,$x,$y,$r,max(.18,$r*(.04+.108*$d)),0);
        col(0x010713,.44*(1-$u));stroke(2.4);
        col($c,.38*(1-$u));stroke(.36+$d);
        if($u<.18){
            col($c,.59*(1-$u/.18));line(1.32,$x-$r*.21,$y-3,$x,$y-1,$x+$r*.61,$y-$r*.55);
            oval($x+.28*$r,$y-$r,1.04,1.54);
        }
    }
}
sub curtain {
    my $age=$t-4;return if $age<=0 || $age>1.71;
    snap(5);erase();col(0x000000);wash();
    for my $side(-1,1){
        my $k=$side>0?1:.82;
        for my $j(0..8){
            my $u=$j/8;
            my $a=$age-$u*.37;
            next if $a<=0 || $a>.92;
            my ($root,$base)=auto_pos(4+$u*.37);
            my (@ridge,@lower);my $f=ease(0,.086,$a)*ease(.83,.45,$a);
            for my $i(0..62){
                my $v=$i/62;my $z=sin($v*17+3*$j)+.53*sin(39*$v+$j*2)+.61*sin(79*$v+2*$j);
                my $vx=$side*(110+1288*$v+.78*$z);
                my $vy=(279+1156*sin(PI*$v)**.78+99*$z)*(1-.28*$u);
                my $x=$root+$a*$vx+$side*25;my $y=$base-$a*max(0,$vy*$k-1632*$a);
                push @ridge,$x,$y;
                unshift @lower,$x,mix($base+13,$y,.51+.24*sin(21*$v+3*$j));
            }
            lin(0,$base-222,0,$base+41,0,0xffffff,.55*$f,.63,0xffffff,.73*$f,1,0xffffff,.31*$f);
            poly(@ridge,@lower);col(0xffffff,.42*$f);bend(5.55,@ridge);
        }
    }
    snap(4);shade(7,0,0,1920,1080,$age,$impact_x,$impact_y);
    for my $side(-1,1){
        my $k=$side>0?1:.83;
        srand(85962+$side);
        for my $i(0..2176){
            my $born=rand(.45);my $a=$age-$born;my $v=rand();my $w=rand()**3;
            my $vx=$side*(61+1370*$v)+rand(88)-172;
            my $vy=(271+1195*sin(PI*$v)**.64+rand(596)-251)*$k;
            my $c=rand()>.46 && $side>0?0xffedc1:0xc0efff;
            next if $a<=0 || $a>1.12;
            my ($x,$y)=auto_pos(4+$born);
            my $h=$a*($vy-1649*$a);next if $h<0;
            my $xx=$x+$a*$vx+$side*22;my $yy=$y-$h;
            my $vel=($vy-3298*$a);
            my $aa=.18+.52*$w;
            col($c,$aa*ease(0,.07,$a));line(.68+2.86*$w,$xx,$yy,$xx+.0046*$vx,$yy-.0046*$vel);
            if($w>.88){col(0xfaf9e8,.61*$w);oval($xx-2,$yy-1,1.8,1.5)}
        }
    }
}
sub draw {
    ($cx,$cy,$scale)=auto_pos($t);
    ($impact_x,$impact_y)=auto_pos(4);
    $turn=.074+.11*ease(1.3,3.5,$t)+.79*ease(3.52,5.23,$t);
    $roll=.009*sin(8*$t)+.029*sin(3.51*$t)-.088*ease(3.83,4.9,$t);
    $spin=frac(3.05*$t+.24*$t*$t);
    skyline();snap(8);blur(8,2);paint(8,.71);
    market();cinema();umbrellas();rain(0);
    snap(0);
    my @uv;
    for my $j(0..23){
        my $y=574+$j*506/23;
        for my $i(0..72){
            my $x=1920*$i/72;my $b=pavement($x);
            push @uv,$x,$b-1.09*($y-$b),1;
        }
    }
    grid(0,0,574,1920,506,72,23,@uv);
    save();xf($cx,$cy,0,$scale,-.91*$scale);autorickshaw();restore();
    snap(1);shade(2,0,570,1920,1080,$t,$cx,$cy,$scale,$t-4,$impact_x,$impact_y);
    surface();
    if($cx>-$scale*660){
        my $span=(90+284*$turn)*$scale;
        glow($cx+$span*.5,$cy-13*$scale,($span+309*$scale),0x000511,.82,.112);
        for my $x1($span-157*$scale,$span+116*$scale,0){
            my $y1=$cy-($x1?31*$scale:0);
            glow($cx+$x1,$y1,99*$scale,0x010510,.91,.16);
            col(0x1b3243,.74);oval($cx+$x1,$y1+5*$scale,42*$scale,6*$scale);
            path(5,$cx+$x1,$y1+6*$scale,67*$scale,10*$scale,0);col(0xc1e3ee,.28);stroke(1.11*$scale);
        }
        save();xf($cx,$cy,0,$scale);autorickshaw();restore();
        mode(1);glow($cx,$cy-198*$scale,121+80*$scale,0xffb849,.23);mode(0);
        srand(110);
        for(1..177){
            my $v=frac($t*3.9+rand());my $s=rand()-.5;
            my $x=$cx+$s*(57+234*$v)*$scale;
            my $h=$v*(1-$v)*(59+rand(180))*$scale;
            col(0x9cd0df,.61*(1-$v));line(.73+rand(2.48)*$scale,$x,$cy-$h,$x+$s*14*$scale,$cy-$h-6*$scale*(1-$v*2));
        }
    }
    if($cx>-$scale*660){
        srand(956);
        my $rear=$cx+(206+284*$turn)*$scale;
        for(1..110){
            my $a=frac(rand()+5*$t);
            my $x=$rear+(rand()-.43)*180*$scale*$a;
            my $y=$cy-31*$scale-$a*(1-$a)*rand(169)*$scale;
            col(rand()>.5?0xbbe7f7:0xffda99,.31*(1-$a));oval($x,$y,2.7*$scale,1.63*$scale);
        }
    }
    # Breaking arcs of the wake. Later rings are shed along the exit path.
    for my $i(0..11){
        my $start=$i*.066;
        my ($x,$y)=auto_pos(4+$start*.76);
        my $age=$t-4-$start;
        next if $age<0;
        my $r=550*$age**.84;
        my $fade=ease(.02,.35,$age)*ease(2.65,.36,$age);
        for my $j(0..6){
            my @q;
            for my $k(0..24){
                my $a=(($j+.036*$k)*PI/7)+.091*sin(32*$j+.69*$age+$i);
                my $b=$r+sin(19*$a+4*$age)*12+6*sin(36*$a+$age);
                push @q,$x+$b*cos($a),$y+.23*$b*sin($a)+.76*cos(137*$a+8*$age)+2.32*sin(37*$a+.87*$i);
            }
            col(0x020618,.41*$fade);line(4.25,@q);
            col(($j<3?0xffc07b:0x8ce8ea),.49*$fade);line(1.46,@q);
        }
    }
    curtain();rain(1);
    snap(3);blur(3,7);mode(2);paint(3,.136);mode(0);
    rad(932,483,388,933,465,1173,0,0x010617,0,1,0x020515,.60);wash();
}
1;
