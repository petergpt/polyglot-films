use v5.32;
use strict;
use warnings;
# The Gate of Salt. All arches share a vanishing point. Their scale,
# apparent spacing, projected waterline and wake are camera-space quantities.
my $azure=0x33edd4;
my $dark=0x080b22;
my $sun=0xffbd58;
sub prism {
 my ($x,$y,$w,$h,$a,$c,$lit,$seed)=@_;
 at($x,$y,$a,$w*.02,$h*.01);
 my $b=blend(0x1f224d,$c,.22+.31*$lit);
 my $cap=blend(0x7782a9,$c,$lit*.9);
 poly(vgrad(-91,2,$b,blend($b,$dark,.78)),-25,4,-25,-72,-2,-101,22,-79,24,3);
 poly(vgrad(-82,-1,a($cap,.83),a($c,.44),a($dark,.9)),-7,-67,22,-79,24,1,-9,3);
 poly(lg(-27,-89,0,-69,$c,0x264688,$b),-25,-71,-2,-101,-7,-67);
 poly(blend($b,$cap,.71),-2,-101,22,-79,-7,-67);
 draw(a($c,.29+.69*$lit),1.5,'M-24 -72 L-2 -101 22 -79 24 1 M-25 -72 L-7 -67 22 -79 M-7 -67 L-9 0');
 for my $j(0..7){
  my $u=rr($seed+11*$j);
  line(a(0xe6ffdd,.11+.33*$u),.47,-7+28*$u,-67-11*$u,-7+26*$u,-60+rr($seed+56*$j)*65);
 }
 glow($c,.39*$lit,0,-81,48,33);end();
}
sub rib {
 my ($x,$y,$s,$k,$seed,$phase)=@_;
 my $lit=.14+.84*(.5+.5*sin($phase-$seed*1.1));
 my $col=blend(0x7c88a7,$azure,$lit);
 my $c=blend(0x0d1632,0x352253,rr(7*$seed));
 my $b=blend($c,0x6280a7,.26);
 at($x,$y,0,$s*$k,$s);
 # Long rib and its small, eroded fronds.
 my $bone='M685 96 C546 -69 507 -271 33 -406 Q-15 -433 19 -448 C376 -401 535 -323 631 -235 Q728 -165 799 78Z';
 path(lg(346,-308,537,-449,$dark,$b,$c,0x090d1b),$bone);
 cut($bone);
 for my $j (0..77){
  my $q=$j*11+$seed;
  my $r=rr($q);
  my $px=81+623*$r;my $py=-449+114*$r;
  my $d=15+139*rr($q+1);my $g=58+125*rr($q+6);
  poly(a(blend($c,0x101530,$r),.46),$px,$py,$px+$g,$py+26,$px+$g*.47,$py+$d);
  line(a($col,.27*rr($q+4)),1.25,$px,$py,$px+$g*.47,$py+$d);
 }
 for my $j(0..16){
  my $w=rr($j*12+$seed);
  bez(a($col,.11*rr($j+4)),1+$w*4,48,-448+56*$w,486,-298+72*$w,536+117*$w,-159,609+121*$w,72);
 }
 end();
 draw(a($col,.63),3.8,'M685 96 C546 -69 507 -271 33 -406');
 draw(a(0xb6f5e9,.49),1.2,'M669 71 C538 -96 504 -267 47 -404');
 for my $j (0..21){
  my $q=$seed*63+$j*12;my $u=($j+.55)/22;
  my $x=75+473*$u;my $y=-389+150*$u+121*$u**2;
  my $len=74*rr($q+3)+13+31*$u;
  my $a=8+rr($q)*23;
  poly(vgrad($y-32,$y+$len,$c,$b,blend($b,$col,.49)),$x-$a,$y-54,$x+$a,$y-46,$x+4,$y+$len*.29,$x-11,$y+$len,$x-15,$y+21);
  line(a($col,.58),1.3,$x+$a*.64,$y-23,$x+4,$y+$len*.29,$x-11,$y+$len);
  ov(a($col,.41),$x-12,$y+$len,1.7,3);
  line(a($col,.41*$lit),1.36,$x-$a,$y-54,$x-11,$y+$len);
  for my $j(0..8){
   my $u=rr($q+7*$j);my $y1=$y+($len+41)*$u-41;
   line(a($col,rr($q+5*$j)*.19),.7,$x-12-$a*(1-$u)*.29,$y1,$x-11+$a*(1-$u)*.63,$y1+4);
  }
 }
 for my $i(0..26){
  my $q=$seed+$i*51;my $u=rr($q+2);
  my $x=431+157*$u+89*rr($q);
  my $c=blend(0x776bff,0x32ffe5,.13+.74*rr($q+7));
  my $h=51+201*rr($q+1)**1.62;
  prism($x,58,23+41*$u,$h,-.62+.72*rr($q+8),$c,$lit,$q);
 }
 glow($col,.57*$lit,489,-35,233,169);
 # Ground dissolves into water, lit from beneath.
 for(0..58){
  my $q=$seed*11+$_*11;my $x=371+376*rr($q);my $d=rr($q+1);
  my $h=6+46*$d;my $y=74-$h*.51;
  poly(blend(0x080f28,0x264067,rr($q+5)),$x-34,76,$x-21,$y,$x+6,$y-16,$x+42,$y+8,$x+76,76);
  line(a($col,.27+.37*$lit),1.6,$x-22,$y,$x+7,$y-16,$x+27,$y-6);
 }
 end();
}
sub citadel {
 my ($t,$unseal)=@_;
 glow(0xffdd8f,.81,800,539,503,362);
 disc(836,404,102,0xfff8bf,0xffca71,0xff713f,.94);
 for my $i(0..51){
  my $x=655+rr(73*$i)*298;
  my $w=6+14*rr($i+41);
  my $h=41+(168-abs($x-802))*rr($i+7);
  my $y=597-$h;
  my $c=blend(0x3c1b46,0x9b3c47,rr($i*71));
  box($c,$x-$w*.5,$y,$w,$h);
  poly($c,$x-$w*.72,$y,$x,$y-43*rr(91*$i),$x+$w*.78,$y);
  line(0xffcd7c,1,$x-$w*.48,$y,$x-$w*.48,613);
  for my $j(1..11){ov(a(0xffd470,rr($j*47+$i)),$x,$y+$j*11,1.6,3.4)}
 }
 mountain(vgrad(550,652,0x83334c,0x331d46),595,51,147,.68);
 for my $i(0..15){
  my $x=535+35*$i;my $h=581+4*sin(2.5*$i);
  at($x,$h);
  path(vgrad(-13,58,0xa65042,0x592349,0x371b36),'M-1 -15 L36 -15 36 70 31 70 31 8 Q19 -15 4 8 L4 70 -1 70Z');
  line(0xffc67b,1.6,-1,-14,36,-14);
  for(0..4){line(0x6a2438,.8,$_ *7,-14,$_ *7,-20)}
  line(0x783842,1.5,-1,-20,36,-20);end();
 }
 birdflight(806+95*sin(7*$t),367-19*$t,13,16,$t,31,0x361945);
}
sub gate {
 my ($s,$t,$u)=@_;
 my $angle=.55*sin($t*3.34)+1.75*$u;
 my $o=1-$u;
 my $v=1.12+.1*sin($t*8);
 my $radius=207*$s;
 my ($x,$y)=(800,467+15*$s);
 # Beyond the slowly widening aperture stands a sunlit harbour.
 at($x,$y,0,$s);
 ov(0x10152f,0,0,416);
 ring(0x294066,84,0,0,329);
 for my $i(0..87){
  at(0,0,$i*TAU/88);
  my $w=rr($i);
  poly(lg(-14,223,18,359,0x1c555e,0x17203b,0x0f1226),-13,231,13,236,14,413,-14,411);
  line(a($azure,.34*$w),1.5,-13,238,-12,391);
  jewel(0,331,3+3*$w,0x55978c);
  end();
 }
 ov(0x2a234c,0,0,273);
 my $hole=18+239*$u;
 _save();
 my @circle;
 for(0..150){push @circle,cos($_*TAU/150)*$hole,sin($_*TAU/150)*$hole}
 _line(-1,@circle);
 _transform(-800,-533);
 box(vgrad(207,629,0x5b2c6c,0xff9e6e,0xffca79,0x702b51),270,155,1156,746);
 citadel($t,$u);
 end();
 at(0,0,$angle);
 for my $j(0..19){
  at(0,0,TAU*$j/20);
  my $b=$hole*.151;
  poly(lg(-29,$hole,25,284,0x115468,0x122844,0x2c2461,0x2f866f),-$b,$hole,$b,$hole,45,273,-45,273);
  my $tri=lerp($hole,273,.71);
  poly(blend(0x0c132e,0x6eeed2,$u),0,$hole+3,21,$tri,0,271,-21,$tri);
  poly(blend(0x133849,0xffca68,$u),0,$hole+3,-19,$tri,0,271);
  line(a(0x7cead5,.63),1.4,-$b,$hole,-45,269);
  jewel(0,271,5,0x1fcab3);
  end();
 }
 end();
 for my $r(286,304,310,336){
  ring($r==304?$sun:0x1f7c81,3,0,0,$r);
 }
 for my $j (0..95){
  at(0,0,$j*TAU/96-.48*$angle);
  my $k=$j%8;
  line($k==0?$sun:$azure,$k==0?3:1,0,306,0,293+5*sin($j));
  if($k==0){
   poly(0xe78943,-9,307,0,322,9,307,0,286);
   jewel(0,306,5,0xfedd85);
  }
  end();
 }
 ring(0xffd979,3,0,0,$hole);
 glow(0xffb653,.21*$u,0,0,$hole*1.41,$hole*1.37);
 end();
}
sub boat {
 my ($t,$d)=@_;
 my $q=.03*sin(13*$t);
 at(800+29*sin($t*10),966+12*sin($t*12),$q,1.08);
 # Perspective planks lead the eye from the viewer into the cave.
 poly(vgrad(-195,43,0x3b1623,0x311426,0x150f21),-522,99,-19,-183,19,-183,522,99);
 for my $i(-8..8){
  line(a(0xf57941,.46),1.9,61*$i,104,2*$i,-182);
 }
 for my $k(-1,1){
  at(0,0,0,$k,1);
  path(vgrad(-205,14,0x852830,0x4b1833,0x160e27),'M0 -191 L42 -222 C138 -141 433 -96 587 43 L586 125 Q362 -35 0 -156Z');
  draw(0xdd7735,4.4,'M40 -222 C138 -141 433 -96 587 43 M0 -196 Q343 -94 513 18');
  for(0..19){
   my $v=$_/19;my $x=52+417*$v**1.27;my $y=-192+$x*.362;
   jewel($x,$y,3+7*$v,0xfeb650);
  }
  end();
 }
 # Curled bronze inlay on either side of the lamp.
 for my $k(-1,1){
  at(0,0,0,$k,1);
  draw(0x9a412a,13,'M29 -202 C112 -268 153 -190 92 -192 Q48 -196 162 -135');
  draw(0xf3b756,3,'M27 -204 C112 -270 153 -192 92 -194 Q48 -198 162 -137');
  jewel(99,-204,8,0x01868c);
  end();
 }
 # The bow lantern counter-swings as the boat rolls.
 at(0,-182,.073*sin($t*8),.84);
 path(lg(-68,-158,51,-8,0x68252a,0x29152b,0x160f25),'M-57 -102 Q-61 -161 1 -179 Q62 -161 58 -103 L39 8 -34 8Z');
 path(rg(0,-69,64,0xffffbc,0xffb532,0xcf3327),'M-39 -108 L39 -108 28 -18 -28 -18Z');
 for my $k(-1,1){
  draw(0x782122,3.8,"M".(23*$k)." -108 L".(11*$k)." -17");
  at(0,0,0,$k,1);
  path(0xfaae42,'M-3 -172 Q14 -139 65 -117 Q24 -118 -3 -121Z');
  draw($sun,3,'M58 -113 L36 1 -1 1');
  end();
 }
 jewel(0,-175,9,0xffd74a);
 glow(0xff7620,.97,0,-61,168,159);
 shine(0xffb238,.73+.08*sin($t*47),0,-69,91);
 end();end();
}
sub paint {
 my $t=shift;
 sky(0x07091e,0x0d0e2c,0x1e284c,0x090c21);
 my $u=smooth(.28,.916,$t);my $c=.11+$t*1.90;
 my $s=1.74/(3.52-$c);
 gate($s,$t,$u);
 my $l=blend(0x26b6dc,0xffad57,$u);
 for my $j(reverse 0..5){
  my $d=.77+$j*.518-$c;
  next if $d<.237;
  my $b=1.32/$d;
  for my $k(-1,1){rib(800+9*sin(7*$t),532+$b*11,$b,$k,$j*23+$k,8*$t)}
  glow($l,.031*smooth(.24,.54,$d),800,508,460*$b,452*$b);
 }
 glow($l,.19+.1*$u,800,490,614,438);
 for my $j(1..587){
  my $q=$j*73;my $z=frac(rr($q+2)+$t*.41);my $x=800+(rr($q)-.5)*(1300+700*$z);
  my $y=rr($q+1)*201-$z*177;
  my $o=sin(PI*$z)*smooth(281,37,$y);
  glow(0x9d68d3,.18*$o,$x,$y,38+54*rr($q+24),12+19*rr($q+6));
 }
 for my $i(1..263){
  my $q=39*$i;my $z=frac(rr($q)+$t*.67);
  my $r=178+520*$z*$z;my $a=rr($q+4)*3.68-.28;
  my $x=800+cos($a)*$r;my $y=535-sin($a)*$r;
  my $c=blend(0x48ffdc,0xffb85c,rr($q+7)*$u);
  my $o=sin(PI*$z);
  ov(a($c,$o),$x,$y,1.2+$z);
  glow($c,.64*$o,$x,$y,14*$z+.5);
 }
 _water(592,.73,13,9.5*$t,0x001027,.15,.66);
 glints($t,18,805,184,593,300,253,blend(0x69f6fc,0xffc675,$u),.82);
 glints($t,73,810,735,598,304,368,0x6594e1,.42);
 for my $j(0..30){
  my $v=frac($t*1.63+rr($j));my $y=617+311*$v*$v;
  for my $k(-1,1){ov(a(0x74fedd,.4*$v),800+$k*(73+530*$v),$y,94*$v,.8+$v,$k*.45)}
 }
 boat($t,$u);
 return (.47,.98,.43,.46,.57);
}
1;
