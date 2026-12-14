# Filament study. The camera advances by the same integrated stride as the feet.
use strict;use warnings;
our $t;
my ($phase,$lift,$pitch,$stride,$extension,$hot,$travel);
my @embers=(0xff5615,0xe44210,0xff8128,0xffb861,0xffda88,0xff902e,0xff4010,0xff6d17);
my $ground=840;
sub course {
    my $sec=shift;my $u=clamp(($sec-2.48)/.8,0,1);
    my $integral=.8*($u**3-.5*$u**4)+max(0,$sec-3.28);
    return .16+1.515*$sec+.144*$integral;
}
sub horsept {
    my ($x,$y)=@_; my($cs,$sn)=(cos($pitch),sin($pitch));
    return (900+($x-900)*$cs-($y-432)*$sn,432+$lift+($x-900)*$sn+($y-432)*$cs)
}
sub ik {
    my ($x,$y,$fx,$fy,$l,$m,$sign)=@_;
    my($dx,$dy)=($fx-$x,$fy-$y);my $d=dist($dx,$dy);
    my $a=clamp(($l*$l-$m*$m+$d*$d)/(2*$d),2,$l);
    my $h=sqrt(max(0,$l*$l-$a*$a))*$sign;
    $a=$d*$l/($m+$l) if $d>$m+$l;
    return ($x+($dx*$a+$dy*$h)/$d,$y+($dy*$a-$dx*$h)/$d)
}
# Continuous periodic Hermite interpolant of the swing. Distances in ground
# support are tied to accumulated world displacement, including the acceleration.
sub swing {
    my ($u,@keys)=@_;
    my $i=1;$i++ while $i<$#keys-1 && $u>$keys[$i+1][0];
    my($p,$q,$r,$s)=@keys[$i-1..$i+2];
    my $dt=$r->[0]-$q->[0];my $v=sat(($u-$q->[0])/$dt);
    my $w=$v*$v*(3-2*$v);
    return map {mix($q->[$_],$r->[$_],$w)+$dt*$v*(1-$v)*
       ((1-$v)*($r->[$_]-$p->[$_])/($r->[0]-$p->[0])-$v*($s->[$_]-$q->[$_])/($s->[0]-$q->[0]))} 1..3;
}
sub hoofpath {
    my ($front,$near,$u)=@_;my $reach=1+.16*$extension;
    my $lead=$near?28:-32;
    my $base=($front?1160:699)+$lead;
    my $speed=1760*$reach;
    my $touch=$front?176:169;
    my ($dx,$h,$a);
    if ($u<=.192){
        $dx=$reach*$touch-$u*$speed; $h=0;
        $a=.41-.24*ease(.151,.192,$u);
    } else {
        my @keys=([.14,$touch-1760*.14,0,.42],[.192,$touch-1760*.192,0,.17],
          ($front?([.26,-267,59,-.82],[.366,-311,167,-1.32],[.483,-211,214,-1.01],
            [.622,-42,202,-1.17],[.74,162,196,-.73],[.84,290,145,.1],[.919,296,58,.59]):
           ([.27,-277,50,-.58],[.39,-355,132,-1.13],[.5,-308,160,-1.37],[.66,-83,155,-1.51],
            [.797,166,124,-.91],[.889,273,80,.12],[.949,247,28,.58])),
          [1,$touch,0,.46],[1.1,$touch-176,0,.46]);
        ($dx,$h,$a)=swing($u,@keys);$dx*=$reach;
    }
    return ($base+$dx,$ground-($near?0:14)-$h,$a,$base)
}
sub legpose {
    my ($front,$near)=@_;
    my $u=frac($phase-($front?.301:0)-($near?.115:0));
    my ($x,$y,$a,$base)=hoofpath($front,$near,$u);
    my ($fx,$fy)=($x-48*sin($a),$y-48*cos($a));
    my $exc=clamp(($x-$base)/325,-1,1);
    my $shift=$near?0:-34;
    my ($hx,$hy,$ex,$ey,$kx,$ky);
    if($front){
        ($hx,$hy)=horsept(1198+$shift+49*$exc,421-22*$exc);
        my $angle=-.38+.73*$exc+.27*sin(TAU*($u-.29));
        ($ex,$ey)=($hx+118*sin($angle),$hy+118*cos($angle));
        ($kx,$ky)=ik($ex,$ey,$fx,$fy,149,151,1);
    }else{
        ($hx,$hy)=horsept(689+$shift,393);
        my $angle=.545+.70*$exc+.24*sin(TAU*($u-.466));
        ($ex,$ey)=($hx+165*sin($angle),$hy+165*cos($angle));
        ($kx,$ky)=ik($ex,$ey,$fx,$fy,154,155,-1);
    }
    return ($u,$hx,$hy,$ex,$ey,$kx,$ky,$fx,$fy,$x,$y,$a)
}
sub tendon {
    my($near,$c1,$c2,$num,@ctrl)=@_;
    my (@s,@w,@h);
    while(@ctrl){push @s,splice(@ctrl,0,2); push @w,shift @ctrl}
    for my $i (0..$#w){
        my($a,$b)=(max(0,$i-1),min($#w,$i+1));
        my($dx,$dy)=($s[2*$b]-$s[2*$a],$s[2*$b+1]-$s[2*$a+1]);
        my $d=dist($dx,$dy)||1;push @h,$dy*$w[$i]/$d,-$dx*$w[$i]/$d;
    }
    my(@l,@r);
    for my $j(0..$#w){
        push @l,$s[2*$j]+$h[2*$j],$s[2*$j+1]+$h[2*$j+1];
        unshift @r,$s[2*$j]-$h[2*$j],$s[2*$j+1]-$h[2*$j+1];
    }
    lin(@s[0,1],@s[-2,-1],0,$c1,.61,.22,$c1,.98,.83,$c2,.99,1,$c2,.58); blob(@l,@r);
    col($near?0xf56719:0xab3412,.30);stroke(1.2);
    mode(1);
    for my $i (0..$num){
        my $z=cos(PI*$i/$num);
        my @b;my $drift=.13*(rand()-.5);
        for my $j(0..$#w){
            my $d=$z+sin(PI*$j/$#w)*($drift+(.5-rand())*.058);
            push @b,$s[2*$j]+$d*$h[2*$j],$s[2*$j+1]+$d*$h[2*$j+1];
        }
        my $c=$embers[int(rand(@embers))];my $a=($near?1:.57)*(.13+rand(.5));
        lin(@s[0,1],@s[-2,-1],0,$c,.18*$a,.22,$c,$a,.83,$c,$a,1,$c,.2*$a);
        bend(.42+rand(1.16),@b);
    }
    mode(0);
}
sub leg {
    my ($front,$near)=@_;
    my ($u,$hx,$hy,$ex,$ey,$kx,$ky,$fx,$fy,$x,$y,$a)=legpose($front,$near);
    my ($c,$d)=($near?0x471805:0x210f0d,$near?0x190c0c:0x100c10);
    col($c,.93);
    oval($kx,$ky,18,18);oval($ex,$ey,35,35);
    tendon($near,$c,$d,17,$kx,$ky,16,mix($kx,$fx,.34),mix($ky,$fy,.34),11,
        mix($kx,$fx,.76),mix($ky,$fy,.76),10,$fx,$fy,16,
        mix($fx,$x,.69),mix($fy,$y,.69),13);
    tendon($near,$c,$d,23,$ex,$ey,$front?35:41,
        mix($ex,$kx,.34)-($front?4:11),mix($ey,$ky,.34),$front?29:37,
        mix($ex,$kx,.77),mix($ey,$ky,.77),17,$kx,$ky,17);
    my $bearing=atan2($ky-$ey,$kx-$ex);
    my $bend=atan2($fy-$ky,$fx-$kx);
    for my $i(0..17){
        my $v=cos(PI*$i/17);
        my $dx=cos($bearing)*38+16*$v*sin($bearing);
        my $dy=sin($bearing)*38-16*$v*cos($bearing);
        my $ax=cos($bend)*51-14*$v*sin($bend);
        my $ay=sin($bend)*51+14*$v*cos($bend);
        my $c=$embers[$i%8];
        col($c,$near?.45:.26);
        path(0,$kx-$dx,$ky-$dy,2,$kx-19*$v*sin($bearing),$ky+19*$v*cos($bearing),
            $kx-19*$v*sin($bend),$ky+19*$v*cos($bend),$kx+$ax,$ky+$ay);
        stroke(1.06);
    }
    save();xf($x,$y,-$a+.4);
    col(0x2b0d0b);blob(-28,-1,-24,-17,-14,-26,3,-25,16,-14,23,-1,9,1);
    col($near?0xff9a4b:0xff511d,.86);stroke(2.5);
    for my $j(0..11){col($embers[($j+3)%8],.55);line(1,-21+2.23*$j,-20,-25+$j*4,-4)}
    col(0xffdb8a);bend(1.8,-26,-1,-3,0,18,-2);
    restore();
    my ($rx,$ry)=horsept($front?1129:658,$front?323:332);
    my ($ux,$uy)=($front?$hx+58:$hx-91,$hy+8);
    my ($vx,$vy)=($front?$hx-85:$hx+82,$hy+9);
    my ($tx,$ty)=(mix($ex,$kx,.20),mix($ey,$ky,.20));
    my ($px,$py)=(-sin($bearing)*34,cos($bearing)*34);
    rad($hx,$hy,18,$hx,$hy,135,0,$c,.94,.66,$c,.65,1,$d,.12);
    blob($rx,$ry,$ux,$uy,$ex-$px,$ey-$py,$tx,$ty,$ex+$px,$ey+$py,$vx,$vy);
    if($front){
        floss(38,$near?.88:.45,1.15,$rx-44,$ry+4,$hx-144,$hy-2,$ex-28,$ey+42,$tx,$ty,
             $rx+21,$ry-13,$hx+147,$hy-29,$ex+4,$ey-9,$tx,$ty);
        floss(14,$near?.78:.41,1.2,$rx-22,$ry+8,$hx-139,$hy-12,$ex-54,$ey+25,$tx,$ty,
             $rx+42,$ry-13,$hx-47,$hy-5,$ex-30,$ey+27,$tx,$ty);
    }else{
        floss(53,$near?.78:.38,1.12,$rx-51,$ry+6,$hx-171,$hy+36,$ex-113,$ey+54,$tx,$ty,
             $rx+48,$ry-15,$hx+133,$hy+7,$ex+49,$ey-55,$tx,$ty);
        floss(29,$near?.76:.39,1.04,$rx-10,$ry-6,$hx-171,$hy+39,$ex-119,$ey+70,$tx,$ty,
             $rx+50,$ry+2,$hx-80,$hy+29,$ex-76,$ey+38,$tx,$ty);
    }
    floss(11,$near?.59:.37,1.3,$hx,$hy,$ex-53,$ey-1,$tx,$ty,$kx,$ky,
           $hx,$hy,$ex+68,$ey,$tx,$ty,$kx,$ky);

}
# Tangent fibres between two cubic boundaries. Slight variation in the control
# points keeps each thread separate without changing its identity between frames.
sub floss {
    my($n,$energy,$width,@p)=@_;
    mode(1);
    for my $j(0..$n){
        my $u=.5-.5*cos(PI*$j/$n);
        my $v=rand(1)-.5;
        my @a=map {mix($p[$_],$p[$_+8],$u)+(($_==2||$_==4)?9:5)*$v+rand(2)-1}0..7;
        my $c=$embers[int rand(@embers)];
        my $alpha=($energy*(.14+.66*rand()**2));
        col($c,$alpha);
        path(0,@a[0,1],2,@a[2..7]);stroke($width*(.48+rand()));
    }
    mode(0)
}
sub streaming {
    my ($tail)=@_;
    my $n=$tail?174:155;my $launch=$tail?3.13:2.84;
    my $q=$t-$launch;
    mode(1);
    for my $h(0..$n){
        my $v=$h/$n;my $z=rand()-.5;
        my ($x,$y,$len,$sag,$w,$f);
        if($tail){
            $x=579+rand(28);$y=342+42*$v;
            $len=393+rand(127)+26*sin(PI*$v);
            $sag=32+155*$v+45*$z;
            $w=31+25*$v;$f=1.2*$v+9*$z;
        }else{
            $x=1426-268*$v+12*$z;
            $y=157+132*ease(0,1,$v)-8*sin(PI*$v)+rand(11);
            $len=234-82*$v+rand(125)+22*sin(11*$v);
            $sag=-10+33*sin(4*$v)+27*$z;
            $w=22+14*$v;$f=3*$v+4*$z;
        }
        my @pts;
        for my $i(0..21){
            my $u=$i/21;my $phase1=TAU*($phase*.99-.80*$u);
            my $a=$x-$len*$u+(8+15*$u)*$u*sin($f+5*$u-3*$t);
            my $b=$y-($tail?36:28)*sin(PI*min(1,1.5*$u))+$sag*$u+
              $w*sin($phase1+1.55*$v)*$u+
              (8+14*$u)*sin(2.4*$phase1+$f)*$u+
              (5+6*$u)*sin(15*$u+7*$v-5*$t)*$u;
            $b-=($tail?44:27)*$u*exp(-(($q-.29*$u)/.32)**2);
            push @pts,$a,$b;
        }
        my $flux=exp(-(($q-.32)/.29)**2);
        my $c=$embers[int(rand(@embers))];my $v0=rand(.6)+.18;
        my $v1=.36+1.16*rand();
        lin($x,$y,$x-$len,$y,0,$c,$v0*.62,.48,$c,$v0*.88,.88,$c,$v0*.43,1,$c,0);
        line($v1,@pts);
        if($q>-.28 && $q<1.04){
           my $r=sat(($q-.02)/.5);
           rad($x-$r*$len,$y,0,$x-$r*$len,$y,184,0,0xffedaf,$flux*($tail?.27:.50),1,0xff7522,0);
           line(1.4*$v1,@pts);
        }
    }
    mode(0);
}
sub anatomy {
    # Barrel, haunch, neck
    rad(967,442,17,995,436,461,0,0x321207,1,.58,0x1f0d07,1,1,0x411407,1);
    path(0,546,371,2,571,315,627,298,712,315,
         2,815,339,852,365,957,351,2,1047,340,1086,298,1156,289,
         2,1236,239,1327,142,1423,158,2,1501,159,1498,237,1452,274,
         2,1373,276,1366,350,1308,411,2,1263,454,1284,516,1194,540,
         2,1092,591,976,591,887,560,2,795,529,778,524,707,543,
         2,605,575,508,461,546,371,3);
    fill();col(0xff9939,.92);stroke(3);
    floss(76,.85,1.12,556,360,678,221,797,411,1002,343,619,473,731,368,874,584,1130,525);
    floss(66,.68,1.16,701,326,904,403,1036,299,1244,249,756,501,917,599,1074,622,1243,491);
    floss(29,.77,1.00,835,542,966,585,1112,617,1230,510,819,516,950,537,1034,586,1194,506);
    floss(89,.67,1.06,995,344,1159,348,1277,121,1438,159,1100,516,1297,517,1322,221,1412,252);
    floss(32,.8,1.1,1127,309,1185,287,1327,116,1430,161,1160,341,1245,281,1337,152,1459,172);
    floss(42,.72,.97,1170,511,1337,451,1339,282,1434,277,1115,454,1298,379,1320,217,1441,249);
    floss(32,.74,.92,1105,335,1029,390,1018,548,1165,541,1162,316,1136,397,1118,476,1221,483);
    floss(28,.73,1.08,558,360,521,438,572,525,652,540,620,333,629,398,660,521,761,532);
}
sub head {
    # Ears, then the face whose nod pivots behind the cheek.
    save();xf(1417,203,.045*sin(TAU*$phase-.3));xf(-1417,-203);
    for my $i(0,1){
        save();xf(1427+44*$i,170-5*$i,-.22+.48*$i+.07*sin(11*$t+2*$i));
        col(0x52190b);blob(-17,9,-19,-27,0,-75,13,-38,11,-15,1,6);
        col(0xffb34b);stroke(2.7);
        floss(13,.78,1.02,-16,1,-26,-34,-8,-55,0,-76,6,-2,22,-35,3,-70,0,-76);
        restore()
    }
    lin(1420,263,1536,189,0,0x27100b,1,.8,0x651e06,1,1,0x310d06,1);
    path(0,1394,206,2,1407,144,1480,134,1516,177,
         2,1547,210,1545,218,1577,251,2,1608,279,1662,299,1665,326,
         2,1671,348,1644,374,1624,377,2,1608,379,1602,372,1601,365,
         2,1536,347,1533,309,1471,301,2,1393,303,1355,243,1394,206,3);
    fill();col(0xff8b24);stroke(2.5);
    floss(38,.85,1,1397,206,1440,127,1503,148,1542,218,1404,246,1432,157,1492,193,1519,225);
    floss(47,.75,.87,1510,172,1551,239,1586,270,1651,312,1457,284,1536,276,1550,355,1629,358);
    floss(21,.9,1,1472,302,1526,307,1566,353,1608,366,1478,274,1542,289,1570,339,1632,350);
    floss(29,.82,.92,1398,198,1340,285,1468,341,1496,264,1450,187,1388,239,1459,301,1506,237);
    floss(8,1.1,.8,1452,153,1521,132,1527,207,1586,213,1418,153,1482,111,1499,183,1576,197);
    col(0x240905);oval(1501,219,18,9,.23);
    col(0xffb64d);bend(2.5,1482,216,1494,209,1508,211,1520,223);
    col(0xfff6b6);oval(1505,217,6.6,4.3,.49);glow(1507,220,24,0xff922c,.58);
    col(0x200e09);oval(1637,328,14,11,.52);col(0xffac4c);bend(3,1622,331,1627,318,1642,318,1648,329);
    col(0xffaf53);bend(2.6,1586,343,1617,354,1646,353,1661,342);
    col(0x180b08);bend(3,1592,347,1622,358,1645,356);
    col(0xffda90);bend(2.5,1605,363,1621,374,1648,367);
    restore();
}
sub landscape {
    lin(0,0,0,848,0,0x02050e,1,.37,0x09182c,1,.66,0x225269,1,.8,0x407278,1,1,0x0d1722,1);wash();
    srand(631);
    for(1..408){
        my ($x,$y,$size)=(1920*frac(rand()-$travel/500000),rand(519),.15+rand()**5*1.6);
        col(0xb3ecff,.12+rand()**3*.63);oval($x,$y,$size);
    }
    for (1..83){
        my($x,$y,$size)=(2900*frac(rand()-$travel/60000)-505,248+rand(369),168+rand(365));
        glow($x,$y,$size,0x3887a7,.02+rand(.032),.03+rand(.13),-.05);
    }
    for my $i(0..3){
        my $offset=$travel*(.017+.042*$i**1.8);
        my @ridge;
        for(my $x=-36;$x<1960;$x+=6){
            my $v=$x+$offset+5502*$i;
            my $h=(85*sin($v*.0046)+39*sin($v*.013)+17*sin($v*.028)+9*sin($v*.065)+4*sin($v*.14)+2*cos($v*.26))*(1-.246*$i);
            push @ridge,$x,520+66*$i+$h;
        }
        my @colors=(0x173349,0x102339,0x081727,0x060e1b);
        lin(0,430+$i*65,0,701+42*$i,0,$colors[$i],1,1,$i<2?0x295063:0x0b1a29,1);
        poly(-50,850,@ridge,1970,850);
    }
    for(1..62){
        my($x,$y,$r)=(2300*frac(rand()-$travel/4230)-200,707+rand(26),.7+rand(2.4));
        my $c=rand()>.43?0x79c5e6:0xf3b76d;
        glow($x,$y,11*$r,$c,.33,.73);col($c,.56);oval($x,$y,1.8*$r,$r);
    }
    lin(0,720,0,1080,0,0x153044,1,.32,0x050e19,1,.45,0x0f2635,1,.86,0x08101e,1,1,0x050b14,1);
    box(0,738,1920,342);
    for(1..1003){
        my $v=rand();my $r=rand();
        my ($x,$y,$l)=(2500*frac(rand()-$travel*(.60+1.45*$v)/2500)-350,738+358*$v,5+205*$r**4);
        col(rand()>.25?0x4992ae:0x00020b,.04+rand(.19));line(.2+rand(2.8)*$v,$x,$y,$x+$l,$y);
    }
}
sub spray {
    mode(1);
    for my $front(0,1){for my $near(0,1){
        my($u,$hx,$hy,$ex,$ey,$kx,$ky,$fx,$fy,$x,$y,$a)=legpose($front,$near);
        my($tx,$ty)=hoofpath($front,$near,0);
        my $px=$tx-$stride*$u;
        my $age=$u/1.6;
        if($u<.235){glow($px,$ty,169,0xff7521,.70*ease(.235,0,$u),.065);glow($px,$ty,41,0xffbe6b,.88*ease(.23,.07,$u),.24)}
        srand(411+31*$front+7*$near);
        for(1..57){
            my $late=rand()>.45?.166:0;
            my $a=($u-$late)/1.6;my $vx=rand(620)-460;my $vy=rand(548);
            my $rx=$px+$vx*$a+rand(40)-20;my $ry=$ty-$a*($vy-1145*$a);
            my $w=.6+rand(1.9);my $c=$embers[int rand(@embers)];
            next if $a<=0 || $ry>$ty || $rx<0;
            col($c,1-.9*sat($a/.4));line($w,$rx,$ry,$rx+11,$ry+($vy-2290*$a)*.015);
            glow($rx,$ry,$w*8,$c,.44);
        }
    }}
    mode(0);
}
sub draw {
    $phase=course($t);$extension=ease(2.48,3.28,$t);
    $stride=1760*(1+.16*$extension);
    my $u=clamp(($t-2.48)/.8,0,1);
    $travel=1760*($phase+.16*(1.515*.8*($u**3-.5*$u**4)+.144*.8*(1.8*$u**5-2*$u**6+4*$u**7/7)+1.659*max(0,$t-3.28)));
    $lift=3+25*cos(TAU*($phase-.368));
    $pitch=.079*sin(TAU*($phase-.318));
    $hot=exp(-(($t-2.94)/.18)**2);
    landscape();snap(0);erase();srand(45);
    leg(0,0);leg(1,0);
    save();xf(900,432+$lift,$pitch);xf(-900,-432);
    streaming(1);anatomy();head();streaming(0);restore();
    leg(0,1);leg(1,1);spray();
    mode(1);glow(1040,431,600,0xff6922,.18*$hot,.55);
    glow(720,391,240,0xff941c,.4*$hot);
    glow(1260,308,291,0xffdb84,.49*$hot);
    mode(0);
    snap(1);snap(2);snap(3);blur(2,5,2);blur(3,22,2);
    erase();paint(0);paint(1);mode(1);paint(2,.45);paint(3,.47);mode(0);
    snap(4);
    my @uv;my $nx=66;my $ny=112;
    for my $j(0..$ny){
        my $v=$j/$ny;
        my $y=$v*241;
        my $d=$y*(1.10+.39*$v);
        my $wave=sin(.73*$y+2.4*$t)+1.3*sin(.22*$y-1.7*$t)+sin(.43*$y+4*$t);
        for my $i(0..$nx){
            my $x=$i*1920/$nx;my $wx=$x+.8*$travel;
            my $w=$wave+1.4*cos(.024*$wx-.58*$y)+sin(.049*$wx+.28*$y);
            my $z=sin(.005*$wx+.42*$y-3*$t);
            push @uv,$x+(3.2+3*$v)*$w,839-$d+(4+7*$v)*$w,(.7-.23*$v)*(.85+.15*$z);
        }
    }
    grid(4,0,839,1920,241,$nx,$ny,@uv);
    srand(726);
    for (1..321){
        my $y=rand();my $x=2400*frac(rand()-$travel*(1+.77*$y)/2400)-312;
        col(rand()<.16?0x517080:0x020815,.13+rand(.49));line(.3+rand(3)*$y,$x,844+246*$y,$x+14+rand(180),844+246*$y);
    }
    rad(960,470,512,960,470,1190,0,0x00020c,0,1,0x000209,.68);wash();
}
1;
