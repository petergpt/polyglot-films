use v5.32;
use warnings;
use strict;

# The ember in the basin turns into a heron-necked firebird.
my $coals=0x721530;
my $ash=0x250e29;
my $red=0xe62c29;
my $gold=0xf2a13c;
my $fire=0xffdb68;
my $white=0xfff4be;

sub filigree {
 my ($x,$y,$th,$sc,$c,$w)=@_;
 at($x,$y,$th,$sc);
 for my $k(-1,1) {
  at(0,0,0,$k,1);
  draw($c,$w,'M0 0 C-11 -47 38 -76 43 -43 C45 -26 26 -27 29 -39 C30 -45 38 -44 37 -38 M3 -32 Q16 -78 0 -113');
  blade($c,0,-51,-1.16,49,4,6);
  ov($c,0,-40,3,7);
  end();
 }
 ov($c,0,-124,3.2);
 end();
}
sub room {
 sky(0x100e27,0x27102c,0x3e122d,0x16091a);
 ov(rg(800,411,626,0x502446,0x351633,0x100d25),800,411,633);
 # A broad inlaid roundel and rows of enamel tiles.
 for my $ring(0..2){
  my $r=257+113*$ring;
  ring(0x140d23,14,800,411,$r);
  ring(0x693036,1.4,800,411,$r-7);
  ring(0x50223d,2,800,411,$r+8);
  my $n=24+12*$ring;
  for my $j(0..$n-1) {
   my $a=TAU*($j+.5*($ring%2))/$n;
   at(800,411,$a);at(0,-$r);
   poly(a(blend(0x4f1e39,0x934048,rr($j*83)),.38),0,-96,29,-54,0,-9,-29,-54);
   draw(0x2b1329,2,'M0 -9 Q38 -40 0 -96 Q-38 -40 0 -9');
   filigree(0,-7,0,.65,0x692941,2);
   ov(0x956043,0,0,3);
   end();end();
  }
 }
 for my $j(0..53){
  my $th=TAU*$j/54;
  at(800,411,$th);
  poly(0x211026,0,-576,18,-618,0,-694,-18,-618);
  line(0x702638,2,0,-577,18,-618,0,-694,-18,-618,0,-577);
  blade(0x531832,0,-576,-PI/2,98,6.5);
  end();
 }
 for my $k(-1,1){
  at(800,0,0,$k,1);
  for my $n(0..8){
   my $x=381+$n*41;
   my $h=$x+186;
   my $col=blend(0x510c2a,0x8f1529,.5+.5*cos(2.53*$n));
   my $cloth="M$x -21 C$x 302 $h 434 $h 639 Q$h 819 $x 936 L1000 945 960 -53Z";
   path(lg($x,24,$h+60,51,$col,0x3e0826,$col,0x240923),$cloth);
   my $o=$n==0?1:.4;
   bez(a(0xf7a355,$o),$n==0?8:1.8,$x,-21,$x,302,$h,434,$h,639);
   bez(a(0xff7631,$o*.64),3,$x+7,-21,$x+7,302,$h+15,434,$h+15,639);
   for(0..22){
    my $d=rr($_+21*$n)*56;
    bez(a($n%2?0x210824:0xff8352,.11),.6+1.2*rr($_*31),$x+$d,-21,$x+$d,302,$h+$d,434,$h+$d,639);
   }
  }
  for my $x(615,674,737){
   my $y=139+273*rr($x+7);
   line(0xb14c30,2.5,$x,0,$x,$y);
   for(my $v=0;$v<$y;$v+=16){ov(0x6e1732,$x,$v,4.1,6);ov(0xe08141,$x-1,$v-2,2.5,3)}
   at($x,$y);
   filigree(0,51,0,.76,0x9d4535,2.1);
   for my $j(0..16){blade(a(blend(0x68152c,0xb04624,rr($x+$j)),.89),0,37,1.4+.34*rr(7*$j),68+32*rr(13*$j),2.9,0)}
   jewel(0,27,12,0xdb6430);end();
  }
  path(vgrad(530,888,0x230e22,0x602039,0x190d1d),'M515 615 C727 551 771 583 848 520 L842 967 324 956 C606 809 571 670 515 615Z');
  for my $n(0..11){bez(a(0xc15430,.52),1.7,532,613,675,556+$n*5,719,592+$n*3,855,507+$n*6)}
  end();
 }
 glow(0xf25f26,.34,800,735,901,448);
 box(vgrad(798,906,0x692029,0x330f24,0x130c19),0,797,1600,120);
 box(0xdb7438,0,799,1600,3);
 for my $j(0..1902){
  my $x=rand 1600;my $y=802+rand 97;
  ov(a(pick(0xe97934,0x23091b),.37*rand()),$x,$y,4+rand(65),.4+rand(1.5));
 }
}
sub firepool {
 my ($t,$p)=@_;
 at(800,675);
 my $brass=hgrad(-206,206,0x190c23,0x9b3b22,0xffc852,0x943924,0x350e1e,0xc06830,0xf89a3c,0x2b1123);
 glow(0x0b081a,.97,0,184,467,55);
 ov(0x110917,0,191,221,21);
 path($brass,'M-186 183 C-114 166 -70 159 -85 88 L85 88 C70 159 114 166 186 183Z');
 ov($brass,0,184,195,17);
 ring(0xf9913c,2.8,0,182,193,16);
 ov(0x360d26,0,157,112,10);
 ring(0xb55525,6,0,154,103,9);
 for my $k(-1,1){
  at(0,0,0,$k,1);
  my $spiral='M152 87 C261 91 347 -57 279 -51 C233 -48 255 12 276 -12 Q284 -24 274 -25';
  draw(0x301024,24,$spiral);
  draw(0xca5428,15,$spiral);
  draw(0xf89634,4,$spiral);
  filigree(248,49,.42,.78,0xff9e33,2.6);
  end();
 }
 path($brass,'M-230 -2 Q-197 111 -83 134 Q0 150 83 134 Q197 111 230 -2Z');
 path(vgrad(14,147,0x6e1328,0x411028,0x150d21),'M-220 19 Q-186 98 -65 127 Q0 137 65 127 Q186 98 220 19 Q0 76 -220 19');
 for my $j(-9..9){
  my $a=$j*.145;my $x=189*sin($a);
  my $y=101-65*sin($a)**2;
  at($x,$y,-.61*$a,cos($a)*.94,1);
  poly(0xb1502b,-15,-19,0,-36,15,-19,0,3);
  poly(0x211231,-12,-19,0,-32,12,-19,0,1);
  jewel(0,-18,6.7,0x128a9b,0x11203c,0x8de3cd);
  ov(0xeb9639,0,8,2.3);
  end();
 }
 ov($brass,0,0,238,42);
 ov(vgrad(-34,38,0x461727,0xf87322,0xffc744),0,-4,220,33);
 ring(0xffaf44,5,0,1,236,42);
 ring(0x8f3824,4,0,5,234,42);
 glow(0xfa3f1b,.75+.18*$p,0,0,447,109);
 glow(0xffdb33,.9,0,-10,274,51);
 for my $j(0..127){
  my $q=$j*7;my $x=164*(2*rr($q+2)-1);my $y=-5+28*(rr($q)-.5);
  ov(a(0xfff1a5,.67+.25*sin($j+$t*21)),$x,$y,4+rr($q+5)*11,rr($q+6)*2);
 }
 end();
}
sub flames {
 my ($t,$p,$front)=@_;
 my $n=$front?46:136;
 for my $j(0..$n){
  my $q=$j*71+$front*3522;
  my $u=2*rr($q+2)-1;my $x=800+$u*166;
  my $y=663+($front?19:-3)+11*rr($q+8)-6*$u*$u;
  my $v=$t*(18+rr($q)*16)+37*$j;
  my $h=(1-$u*$u)**.6*(92+$p*221)*(.4+.81*rr($q+5))*(1+.26*sin($v))*($front?.34:1);
  my $w=(5+32*rr($q+4))*(.81+.2*sin($v+.2))*(.56+$p*.5);
  my $dx=-$u*$h*.48+24*sin($v*.56);
  my $a=$x+$dx;
  my $b=$y-$h;
  my $zig=sin($v*.79)*26;
  my $c=blend(0xff4a18,0xffab1b,rr($q+7));
  glow($c,.16,$a,$b,$w*2.5,$w*3);
  form(vgrad($y,$b,a(0xfffde9,.9),a(0xffdf3f,.76),a($c,.66),a(0xe82614,.08)),
    $x-$w,$y,$x-$w-$zig,$y-$h*.43,$a+$zig-$w*.62,$b+$h*.72,$a,$b,
    $a+$zig+$w*.7,$b+$h*.72,$x+$w-$zig,$y-$h*.43,$x+$w,$y);
 }
}
# The vane and its glint share a bowed shaft. Both the curvature and
# individual feather lengths change as the wing flexes at the wrist.
sub plume {
 my ($x,$y,$u,$v,$w,$d,$seed,$row,$heat)=@_;
 my $r=sqrt(($u-$x)**2+($v-$y)**2);
 return if $r<1;
 at($x,$y,atan2($v-$y,$u-$x));
 my $j=rr($seed);
 my $m=blend(0x641033,0xed3922,.22+.6*$j);
 my $l=blend(0xff7620,0xffdf4b,clamp($heat*.8+.37*rr($seed+7)));
 my $a=.24*$r;my $b=.77*$r;my $e=.6*$d;
 my $mid=blend(0xf43a1e,0x971339,clamp(.46*$j+.16*$row));
 my $edge=hgrad(0,$r,0x491027,$m,$mid,$l);
 form($edge,0,0,$a,$d-$w,$b,$e-$w*.85,$r,0,$b,$e+$w*1.05,$a,$d+$w,0,0);
 form(hgrad(0,$r,a(0x41112d,.83),a(0x8d1431,.64),a(0xfb651e,.44)),
    0,0,$a,$d,$b,$e,$r,0,$b,$e+$w,$a,$d+$w,0,0);
 fibre(hgrad(.21*$r,$r,a(0xff8b29,.1),a(0xffe968,.82),a(0xffef99,.91)),2.2,.05*$r,2,$a,$d,$b,$e,$r,0);
 fibre(a($fire,.58),1.8,0,0,$a,$d-$w,$b,$e-$w*.85,$r,0);
 # Filaments diverge from the shaft. Offset the barbs on each side.
 my $ct=$row==0?32:14;
 for my $k(0..$ct){
  my $s=.31+.58*($k+rr($seed+17*$k))/$ct;
  my $o=1-$s;
  my $px=$s*(3*$o*$o*$a+3*$o*$s*$b+$s*$s*$r);
  my $py=3*$o*$s*($o*$d+$s*$e);
  my $side=$k%2==0?1:-1;
  my $ey=($w*$side)*2.44*$o*$s;
  my $sweep=($r-$px)*(.09+rr($k*73+$seed)*.19);
  my $taper=$py*(1-$sweep/($r-$px));
  line(a($k%5?$fire:0x731331,.17+.35*rr($seed+41*$k)),.72+.58*rr($seed+13*$k),$px,$py,$px+$sweep,$taper+$ey);
 }
 if($row<2){
  my $x=$r*.742;my $y=.41*$d;
  at($x,$y,-atan2($d,$r)*1.35);
  blade(a(0x8d162a,.91),-$r*.11,0,0,$r*.21,$w*.24);
  blade(a($fire,.92),-$r*.08,0,0,$r*.15,$w*.148);
  ov(a($white,.91),$r*.093,0,1.6);
  end();
  fibre(a(0xffdc52,.91),2.1,$b,$e*.82,$r*.92,-$w*.02,$r+$w*.55,-.33*$d,$r+$w*.82,-.55*$d);
 }
 end();
}
sub cubic14 {
 my ($p,$a,$b,$c,$d)=@_;my $q=1-$p;
 $q*$q*$q*$a+3*$q*$p*($q*$b+$p*$c)+$p*$p*$p*$d;
}
sub fanpoint {
 my ($p,$s,$beat,$side)=@_;
 my $u=1-$p;
 my $ax=cubic14($p,319,218,82,13);
 my $ay=cubic14($p,-120-72*$beat,-105-68*$beat,-41-51*$beat,34);
 my $bx=cubic14($p,644,646,366,57);
 my $by=cubic14($p,-177-142*$beat,133-178*$beat,306-137*$beat,203-78*$beat);
 return ($ax,$ay,lerp($ax,$bx,$s),lerp($ay,$by,$s));
}
sub wing14 {
 my ($dir,$t,$spread,$a)=@_;
 my $beat=sin($a);
 my $tilt=.92*(1-$spread)-.044*$beat+.093*(.5+.5*$beat)+.029*$dir;
 my $scale=.46+.54*$spread;
 at(15*$dir,-5,$dir*$tilt,$dir*$scale*(.985-.055*$beat*$beat),.71+.29*$spread);
 my @base;
 for my $n(0..22){
  my ($x,$y,$u,$v)=fanpoint(1-$n/22,.63,$beat,$dir);
  push @base,$u,$v;
 }
 poly(lg(123,13,414,147,0x70112f,0xe33025,0xff7f19),0,31,@base,320,-136-72*$beat,180,-120-77*$beat,6,-17);
 for my $row(0..3){
  my $n=(17,15,14,13)[$row];
  my $l=(1,.668,.408,.218)[$row];
  my $w=(46,37,31,27)[$row];
  for my $j(0..$n){
   my $q=$dir+217*$row+17*$j;
   my $p=clamp(($j+.44*rr(53*$q)-.22)/$n);
   my $drag=sin($a-.41*(1-$p)*$l+.07*$dir);
   my $flap=.39*$beat+.61*$drag;
   my ($x,$y,$u,$v)=fanpoint($p,($l+.123*rr($q)-.061)*(.63+.37*$spread),$flap,$dir);
   my $k=$p*$p;
   my $d=69*(.81-.43*$p)*$l-2+25*$l*sin(11*$t-.39*$j+$dir);
   $u+=19*$l*sin($t*8+$j*.66+$dir);
   $v+=11*$l*cos($t*10-$j*.48);
   plume($x-30,$y-23,$u,$v,$w*(1-.21*$p),$d,$q,$row,.69-$row*.22+.23*cos(3*$p+$t*6));
  }
 }
 # The high, curved leading edge runs over the roots.
 my $h=-115-72*$beat;
 for my $j(0..7){
  my $n=$j/7;
  my $x=163+130*$n;
  my $y=$h+24*(1-$n);
  plume($x-42,$y,342+104*$n,$h-8-63*$n-33*$beat,32,18+8*$n,88+$j,2,.5);
 }
 form(lg(3,0,287,$h,0xfc8e25,0xe22d1c,0xae1422),0,26,100,-6,188,$h+16,334,$h-4,228,$h-61,72,-82,0,-35);
 for my $j(0..11){
  my $p=$j/11;
  my $x=276*$p;
  my $y=cubic14($p,-25,-77,$h-40,$h-26);
  plume($x-12,$y,$x+84+53*$p,$y+13-24*$p,23+7*$p,-15,7*$j,3,.29);
 }
 form(lg(64,-84,243,$h,0x7c1432,0xe44826,0xee6421),4,-35,114,-96,206,$h-53,308,$h-35,216,$h-31,121,-64,4,-13);
 fibre(0xffc044,7.6,4,-35,114,-96,206,$h-53,308,$h-35);
 fibre(a($white,.86),2.3,4,-38,114,-98,206,$h-57,317,$h-38);
 end();
}
sub tail14 {
 my ($t,$n,$dir)=@_;
 my $phase=$t*9+$dir*.71+1.58*$n;
 my $x=12*$dir;
 my $y=61;
 my $w=(1-$n*.59)*46;
 my $u=$dir*(30+121*$n+67*sin($phase));
 my $v=149-57*$n;
 my $a=$dir*(38+190*$n+66*sin($phase-1));
 my $b=289+79*$n;
 my $p=$dir*(47+361*$n+63*sin($phase-2.3));
 my $q=358-254*$n+41*sin($phase-.6);
 my $col=lg(0,72,$p,$q,0x681132,0xbc1827,0xfd4123,0xff931e,0xffdf69);
 form($col,$x+$w,$y,$u+$w,$v,$a+$w,$b,$p,$q,$a-$w,$b,$u-$w,$v,$x-$w,$y);
 fibre(a(0x771333,.57),$w*.73,$x-$w*.33,$y,$u-$w*.46,$v,$a-$w*.38,$b,$p,$q);
 fibre(0xffcb29,3.6,$x,$y,$u,$v,$a,$b,$p,$q);
 fibre(a(0xffd963,.83),2.7,$x+$w,$y,$u+$w*1.3,$v,$a+$w*1.4,$b,$p,$q);
 my $th=atan2($q-$b,$p-$a);
 if($n>.18){
  at($p,$q,$th);
  blade(0xff9f21,-27,0,0,85,12,8);
  blade(0xffde56,-18,0,0,58,6,7);
  blade(0xa9222c,-7,3,0,35,3.5,5);
  glow(0xff731b,.53,27,3,55);
  end();
 }
}
sub face14 {
 my ($t,$lift,$a)=@_;
 my $nod=.55*(1-$lift)+.11*cos(8*$t)-.14*sin($a*.52)-.07;
 my $reach=14*cos($t*9);
 # A flexible neck with an inner column of pale feathers.
 my $x=41+$reach;
 my $y=-145-21*$lift+19*cos($a*.58);
 my $neck="M-44 46 C-133 -51 -55 $y $x $y L$x ".($y+37)." C-3 -95 17 -65 48 -33 C91 26 40 99 -10 128 Q-33 109 -44 46";
 path(lg(-66,-98,60,54,0x99152c,0xfb5820,0xed281e,0xb3132e),$neck);
 draw(0xffae2d,3.8,$neck);
 form(vgrad($y,102,0xffd152,0xfff288,0xf77921),$x,$y+16,-86,-101,59,-26,17,101,81,24,16,-35,7,-65,-2,-88,5,-103,$x,$y+32);
 for my $j(0..17){
  my $p=$j/17;
  my $u=cubic14($p,$x,-39,-117,-44);
  my $v=cubic14($p,$y,$y,-37,46);
  my $d=$j*19;
  my $z=18*sin($t*10-.56*$j);
  plume($u+19,$v+7,$u-28-35*rr($d),$v+18+54*$p+$z,15+10*rr(11*$j),12,19*$j,2,.55);
 }
 for my $j(0..19){
  my $p=$j/19;my $r=1.19+.69*$p+.17*sin(9*$t+$p*6);
  blade(a(blend(0xf04b22,0xfdb624,rr(13*$j)),.92),-54+76*$p,-58+13*sin(4*$p),$r,61+29*rr($j+13),6.5,-8);
  blade(a(0xffcf33,.52),-54+76*$p,-56+13*sin(4*$p),$r,52+22*rr($j+13),2,-8);
 }
 for my $j(0..4){
  my $n=8-$j;my $w=1-.105*$j;
  for my $i(-$n..$n){
   my $u=$i/$n;
   my $x=-13+54*$w*$u;my $y=3+$j*18-27*$u*$u;
   my $r=1.73-.39*$u;
   my $c=blend(0xf0341f,0xffbb23,.57-.29*$u+.26*cos(8*$u+$j));
   blade($c,$x,$y,$r,37-8*abs($u),8.5);
   blade(a(0xffdf5b,.62),$x,$y+1,$r,33,2);
  }
 }
 at($x,$y+9,$nod);
 for my $i(0..7){
  my $p=$i/7;
  my $q=$t*9+.49*$i;
  my $x=-124-109*$p+19*sin($q);
  my $y=-102+96*$p+39*sin($q-.6);
  my $v=-69-66*$p;
  my $a=$x+101;
  my $c=blend(0xf85c1a,0xffcf4a,$p);
  fibre(0xa01925,24,-12,-15,-71,$v,$a,$y+42,$x,$y);
  fibre($c,14,-12,-17,-71,$v-6,$a,$y+37,$x,$y);
  fibre($white,2,-12,-20,-71,$v-9,$a,$y+32,$x,$y);
  blade(0xff8b20,$x+28,$y+11,3.43,54,8,4);
  ov($white,$x-2,$y-2,5,2.5,.49);
 }
 my $face='M-53 -3 C-48 -29 -14 -40 10 -35 Q41 -32 53 -9 L44 13 Q13 21 9 33 L-21 42 -15 31 -52 41 -40 23 -73 18Z';
 path(lg(-13,-39,36,26,0xffd64f,0xfd5922,0x970f28,0xfa6521),$face);
 draw(0xff9933,2.2,$face);
 path(lg(37,-15,48,43,0xfffebe,0xffaf32,0x992126),'M34 -9 Q75 -12 85 37 C75 22 57 24 34 13 Q42 7 34 -9');
 path(0x46142b,'M35 4 Q68 10 80 28 Q55 17 34 9Z');
 path(0xf79821,'M37 9 Q59 18 71 25 L35 16Z');
 ov(0x852226,47,-1,4,1.6,.3);
 path(0x5f1525,'M-43 -17 Q-2 2 35 -19 C24 9 1 28 -43 -17');
 path(0xfee673,'M-68 -39 Q-25 -11 33 -19 Q7 1 -30 -16Z');
 path(0xffcc4a,'M-59 17 Q-12 31 32 0 Q7 28 -59 17');
 my $blink=1-.98*bump($t,.683,.023);
 at(11,-4,0,1,$blink);
 ov(0x1b1224,0,0,13,10,-.24);
 ov(0x4be1cf,2,0,7,7);
 ov(0x051127,3,-1,4.8,6);
 ov(0xffffff,0,-4,3,2.5);
 ov(0x8bfde8,7,3,1.1);
 end();
 for my $j(0..13){
  my $x=-59+43*rr($j);
  my $y=18*rr($j+27)+8;
  blade(a(0xffda4c,.68),$x,$y,2.96,9+26*rr($j+19),1.7);
 }
 end();
}
sub paint {
 my $t=shift;
 unless(_cache(0)){srand(424);room();_cache(0,1)}
 my $rise=smooth(.047,.552,$t);
 my $spread=smooth(.18,.48,$t);
 my $lift=smooth(.22,.71,$t);
 my $fly=($t-.44)*13.8+1.5;
 my $x=792+26*sin($t*8)*$rise;
 my $y=704-292*$rise-74*$t+26*sin($fly-.96)*$spread;
 my $sc=.085+.885*$rise;
 my $power=.31+.72*bump($t,.19,.12)+.15*sin($t*36);
 my $hot=.36+.36*$power+.35*$rise+.1*sin($t*11);
 glow(0xff2f0c,.39*$hot,$x,$y,1054,672);
 shine(0xff4511,.42*$hot,$x,$y,533,557);
 shine(0xff9712,.65*$hot,800,593,415,481);
 motes($t,321,177,0xffb849,2.7,8,-477,.86,1);
 for my $j(0..59){
  my $q=21*$j;
  my $v=rr($q+1);
  my $x=20+1560*$v+58*sin($t*8+21*$j);
  my $y=331*rr($q+5)-81;
  my $w=3+43*rr($q+2);
  my $e=bump($t,.285+.14*$v,.15);
  poly(vgrad($y,656,a(0xf9a839,0),a(0xfba53a,.13*$e),a(0xffcc52,.29*$e)),800,661,$x-$w,$y,$x+$w,$y);
 }
 firepool($t,$power);
 flames($t,$power,0);
 if($t>.04){
  cut('M0 0 L1600 0 1600 668 1026 668 Q800 731 574 668 L0 668Z');
  at($x,$y,.045+.096*sin(7*$t),$sc);
  for my $dir(-1,1){
   for my $i(reverse 0..9){tail14($t,$i/9,$dir)}
  }
  end();end();
  at($x,$y,.045+.096*sin(7*$t),$sc);
  for my $dir(-1,1){
   wing14($dir,$t,$spread,$fly+.171*$dir);
  }
  face14($t,$lift,$fly);
  end();
 }
 flames($t,$power,1);
 glow(0xffa822,.73,800,681,231,34);
 glow(0xffef79,.79,800,677,181,16);
 for my $i(0..100){
  my $u=frac(2.7*$t+rr($i*9));
  my $x=800+(-163+326*rr($i*7))*(1-$u*.22);
  my $y=685-$u*37;
  ov(a(0xfffadd,(1-$u)*.71),$x,$y,1+rr(41*$i)*14,3+rr(11*$i)*3.7);
 }

 # Falling barbs shed from the two pinions.
 for my $j(0..387){
  my $q=17*$j;
  my $dir=$j%2?-1:1;
  my $v=frac($t*(.73+rr($q+7))+$j*.438);
  my $p=rr($q+1);
  my $w=sin($q+$t*14);
  my $u=$x+$dir*(91+$p*506+$v*166)*$sc+25*$w;
  my $h=$y+($v*$v*471-$p*224+26*cos($q+$t*7))*$sc;
  my $o=sin(PI*$v)*$rise;
  my $r=.7+3.8*rr($q+8)**2;
  my $c=blend(0xff4114,0xffdf40,$p);
  glow($c,.64*$o,$u,$h,$r*6);
  blade(a($fire,.91*$o),$u,$h,.7+$w,$r*4,$r*.7);
  if($j%11==0){spark($white,.93*$o,$u,$h,$r*4.4,.24)}
 }
 shine(0xff4512,.59,800,674,347,149);
 shine(0xff9a1c,.51+$power*.18,800,639,237,160);
 return (.58,1.06,.58,.54,.56);
}
1;
