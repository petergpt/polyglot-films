# Offshore. Sample successive sections through a plunging breaker. The hook
# thickens over a dark back wall, while the front of the break runs downwind.
use strict;use warnings;our $t;
sub wave {
    my $s=shift;
    my $u=ease(-.59,2.02,$s);my $a=max(0,$s-3.75);
    my $z=ease(3.75,6.5,$s);
    my $centre=493+81*$s+93*$a+19*($a>0?1-exp(-$a*3):0);
    my $H=176+104*$u-97*$z;
    my $R=274+87*$u-66*$z;
    my $thick=65+78*$u-69*$z;
    my $angle=1.597+1.06*ease(.41,2.5,$s)+1.128*ease(2.35,4.30,$s)-.33*$z;
    my $y=806-$H+6*sin(2*$s)-58*$z;
    my $bob=8.8*sin(2.46*$s)+5*sin(4.858*$s+.8)+8*exp(-(($s-3.91)/.16)**2);
    return ($centre,$y+$bob,$R,$H,$thick,$angle,$u,$a,$bob)
}
sub curl {
    my ($w,$u,$v)=@_;
    my ($x,$y,$r,$h,$thick,$angle,$rise,$age)=@$w;
    my $hang=max(0,$u-2.23);
    my $run=max(0,$u-2.8);
    my $n=$thick*(1-.53*ease(1.65,3.3,$u));
    my $p=$x-($r+$v*$n)*cos($u)+41*$hang*$hang+127*$run*$run;
    my $q=$y-($h+$v*$n)*sin($u)+204*$run*$run;
    return ($p,$q);
}
sub top {
    my($w,$u)=@_;
    my ($x,$y,$r,$h,$thick,$angle)=@$w;
    return curl($w,$u,1) if $u>=1.5707963267949;
    my $a=1.5707963267949-$u;
    return ($x-738*$a,$y-$h-$thick+66*$a*$a+19*sin(3*$a)**2);
}
sub arch {
    my $w=shift;my($x,$y,$r,$h,$thick,$angle,$rise,$age,$bob)=@$w;
    my @shape;my @ridge;
    my $n=117;
    for my $i(0..$n){my $u=mix(-1.21,$angle,$i/$n);
        my ($a,$b)=top($w,$u);push @ridge,$a,$b;push @shape,$a,$b;
    }
    my @rim=@ridge;
    my $dist=1.1;
    my ($p,$q)=curl($w,$angle,1);my ($g,$h2)=curl($w,$angle,0);
    my ($nx,$ny)=(.5*($p-$g),.5*($q-$h2));my ($mx,$my)=($g+$nx,$h2+$ny);
    for my $i(1..21){
        my $a=PI*$i/21;my $vx=$mx+$nx*cos($a)-$ny*sin($a)*$dist;
        my $vy=$my+$ny*cos($a)+$nx*sin($a)*$dist;
        push @shape,$vx,$vy;push @rim,$vx,$vy;
    }
    my @underside;
    for my $i(1..128){
        my $u=mix($angle,-1.57079632679,$i/128);
        my($p,$q)=curl($w,$u,0);push @shape,$p,$q;
        push @underside,$p,$q if $u>.21;
    }
    col(0x000000);wash();
    col(0xffffff);poly(@shape,$x+1021,873+$bob,2260,1272,-281,1221);
    snap(0);
    col(0x000000);wash();
    for my $j(reverse 1..5){
        col(0xffffff,.23);line(12*$j,@rim);
        col(0xffffff,.073);line(6*$j,@underside);
    }
    snap(1);
}
sub foamfield {
    my $w=shift;my ($x,$y,$r,$h,$thick,$angle,$rise,$age,$bob)=@$w;
    col(0x000000);wash();
    srand(87194);
    # Thin crest and ragged fraying lip. Wind loads older droplets to the left.
    for my $i(0..378){
        my $u=mix(-.93,$angle,rand());my ($px,$py)=top($w,$u);
        my $v=rand();my $k=.45+.55*$rise;
        my $size=$k*(5+39*$v)*(.66+ease(1.91,$angle+.01,$u));
        glow($px+8*sin(3*$t+15*$u),$py-$v*8,$size,0xffffff,.4+rand(.42),.66+.4*$v,max(0,$u-1.57));
    }
    for my $i (1..665){
        my $u=rand();my $v=frac($t*(.85+rand(.69))+rand());my $k=rand();my $s=rand();
        my $theta=mix(-.9,min(2.48,$angle),$u);
        my $a=.76*$v;
        my @past=wave($t-$a);my ($px,$py)=top(\@past,min($past[5],$theta));
        my $wind=($a*155+$a*$a*276)*(.75+1.55*$k);
        $px-=$wind;$py-=$a*((66+284*$s)-288*$a);
        my $c=(1-$v)*(.31+.28*$rise);
        glow($px,$py,14+(39*$s+41*$k)*$v,0xffffff,$c,.44+.37*$k,.45);
    }
    # A bell of churn rises from the migrating impact line.
    srand(73727);
    for my $i(0..278){
        my $u=$i/278;
        my $px=-192+2230*$u;my $delta=$t-hit($px);
        my $level=ease(-.084,.34,$delta);
        my $k=rand();my $v=rand();
        next if $delta<-.084;
        my $z=plume($delta,$px);
        my $py=831+$bob-$z;
        my $rx=(74+159*$v)*$level;
        glow($px+40*sin(.018*$px-3*$t),$py+119+$k*19,$rx,0xffffff,.28*$level,1.9);
        glow($px,$py+52+$k*48,118+137*$v,0xffffff,.34*$level,.7+.6*$v);
        glow($px+72*sin($px),$py-28*$k,69+61*$v,0xffffff,.29*$level,.82);
        glow($px,841+$bob,187+67*$v,0xffffff,.65*$level,1.1);
    }
    # Streamers breaking off the crown, and plumes shed from successive
    # sections along the advancing lip. The field is continuous in time.
    srand(2567);
    for my $i(0..220){
        my $px=rand(1940)-60;my $a=$t-hit($px);my $rate=rand(.53)+.75;my $r=rand();
        my $age=frac($a*$rate+rand());
        next if $a<0;
        my $h=plume($a,$px);
        my $py=817+$bob-$h+119;
        my $vx=$r*517-272;
        my $dx=$vx*$age;my $dy=$age*(1031*$age-887);
        my $f=ease(0,.14,$age)*ease(.92,.51,$age)*ease(0,.21,$a);
        glow($px+$dx,$py+$dy,49+114*$age,0xffffff,.33*$f,.65+.48*$r,1.3);
    }
    # The first broadside. A fan of liquid travels out across the trough.
    srand(6319);
    for my $i(0..198){
        my $a=$t-3.728-rand(.51);
        my $v=rand();my $h=rand();my $z=rand();
        next if $a<0 || $a>1.2;
        my $px=1308+(2*$v-1)*128+$a*(719*$v-117);
        my $py=805+$bob-$a*(379+723*$h-971*$a);
        my $fade=ease(0,.08,$a)*ease(.97,.49,$a)*ease(935,798,$py);
        glow($px,$py,(44+124*$z)*(.5+$a),0xffffff,.48*$fade,.88+.46*$v);
    }
    snap(2);
}
sub plume {
    my ($a,$x)=@_;$a=max(0,$a);
    return 432*(1-exp(-$a*2.9))*(1+.124*sin(.014*$x-3.45*$t)+.092*sin(.029*$x+5.6*$t))+
           315*exp(-(($a-.45)/.38)**2)*ease(0,.29,$a);
}
sub hit {
    my $x=shift;
    return 3.49+.000244*$x+.00579*max(0,$x-1265);
}
sub spindrift {
    my $w=shift;
    my($x,$y,$r,$h,$thick,$angle,$rise,$age,$bob)=@$w;
    srand(13313);
    # Flight times and launch stations stay stable for each thread of spray.
    for my $i(0..1610){
        my $u=rand();my $r=rand();my $k=rand();my $z=rand();
        my $ttl=.49+.45*$z;my $f=frac($t/$ttl+rand());my $a=$ttl*$f;
        my @past=wave($t-$a);
        my ($px,$py)=top(\@past,mix(-.75,min($past[5],2.35),$u));
        my $vx=184+299*$r;my $vy=104+391*$k;
        my $sx=$px-$vx*$a-301*$a*$a;
        my $sy=$py-$vy*$a+419*$a*$a;
        my $alpha=ease(1,.08,$f)*ease(0,.086,$f)*(.38+.62*$r)*(.39+.61*$rise);
        col(0xfffce9,.88*$alpha);
        line(.44+1.74*$z,$sx,$sy,$sx+($vx+602*$a)*.009,$sy+($vy-838*$a)*.009);
    }
    srand(1172);
    for my $i(0..483){
        my $f=frac(rand()+$t*(1.1+.92*rand()));my $a=.54*$f;
        my $theta=$angle-.42*rand();my $side=rand();my $rate=rand();
        my @past=wave($t-$a);
        my ($px,$py)=curl(\@past,$past[5]-.31*$side,.13+.84*$rate);
        my $vx=(277*$side+94);
        my $vy=73+338*($rate-.54);
        my $sx=$px+$a*($vx-311*$a);my $sy=$py+$a*($vy+671*$a);
        my $alpha=ease(.91,.11,$f)*ease(1.97,2.6,$angle)*ease(873,783,$sy)*ease(4.83,4.15,$t);
        col(0xdffff9,.69*$alpha);line(.56+1.3*$rate,$sx,$sy,$sx-3*$side,$sy-12*$a);
    }
    return if $t<3.32;
    srand(841);
    for my $i(0..839){
        my $a=$t-3.72-rand(.27);my $vx=rand(1160)-324;my $vy=rand(1115)+178;
        my $base=746+rand(94);my $u=rand();
        next if $a<0 || $a>1.18;
        my $sx=1305+$vx*$a+87*($u-.5);my $sy=$base+$bob-($vy-1251*$a)*$a;
        next if $sy>870;
        col(0xffffed,.88*ease(0,.063,$a)*ease(.95,.39,$a));
        line(.59+2.62*$u,$sx,$sy,$sx-.006*$vx,$sy+.006*($vy-2501*$a));
    }
    srand(619);
    for my $i(0..3117){
        my $x=rand(1751)-39;
        my $a=$t-hit($x)-rand(.71);my $vx=rand(795)-301;
        my $vy=274+rand(1298);my $size=rand()**2;
        next if $a<0 || $a>.97;
        my $sx=$x+$a*$vx;my $sy=798+$bob-$a*($vy-1318*$a);
        next if $sy>876;
        my $fade=ease(.94,.52,$a)*ease(0,.08,$a);
        col(0xfffce6,.77*$fade);
        line(.74+3.2*$size,$sx,$sy,$sx+.0051*$vx,$sy-.0051*($vy-2636*$a));
    }
}
sub draw {
    my @w=wave($t);
    arch(\@w);foamfield(\@w);
    shade(4,0,0,1920,1080,$t,@w);
    spindrift(\@w);
    rad(956,468,454,967,479,1275,0,0x05232c,0,1,0x041228,.34);wash();
    mode(1);
    glow(1648,439+$w[8],328,0xffa32b,.38*ease(5.5,3.4,$t));
    glow(1648,439+$w[8],88,0xfff4ce,.49*ease(4.21,2.87,$t));
    mode(0);
}
1;
