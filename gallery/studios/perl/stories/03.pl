use v5.32;
use strict;
use warnings;
# Star tackle. Gear line, main yoke, gimballing net and the recovered star
# all use the same pivot; the impact produces a damped recoil.
my $gold=0xffc772;
my $night=0x111631;
sub brass {
 my ($u,$v)=@_;return hgrad($u,$v,0x5e2933,0xd78042,0xffdc83,0x9d5337,0x4a2a33);
}
sub wheel {
 my ($x,$y,$r,$n,$a,$c,$o)=@_;
 at($x,$y,$a,$r*.01);
 for(0..$n-1){
  _transform(0,0,TAU/$n);
  my $w=159/$n;
  poly($c,-$w*1.17,89,$w*1.17,89,$w,105,-$w,105);
  line($o,1.5,-$w,103,$w,103);
 }
 ring($c,12,0,0,88); ring($o,1.9,0,0,94);ring($o,1.4,0,0,83);
 ring($c,4,0,0,63);
 for(0..7){
  at(0,0,$_ *PI/4);
  poly($c,-9,0,-3,88,3,88,9,0);
  line($o,1.5,9,0,3,88);
  jewel(0,62,4,0xe17f42);
  end();
 }
 jewel(0,0,14,0xe6ab60);
 end();
}
sub cupola {
 my ($x,$y,$w,$c,$lit,$seed)=@_;
 at($x,$y,0,$w*.01);
 my $shadow=blend($night,$c,.28);
 box(hgrad(-74,71,$shadow,$c,$c,$shadow),-74,-32,148,240);
 for my $j(-2..2){
  my $f=rr($j+$seed);
  my $p=blend($c,$lit,$f*.77);
  my $xx=28*$j;
  at($xx,11);
  path($p,'M-9 42 L-9 6 Q-8 -7 0 -12 Q8 -7 9 6 L9 42Z');
  line($shadow,2,0,-12,0,42);line($shadow,2,-9,15,9,15);
  end();
 }
 for(-34,-25,-19,62,66,72){
  box($shadow,-88,$_,176,6);box(a($lit,.31),-89,$_,175,1);
 }
 path(hgrad(-98,96,$shadow,blend($c,0x279da2,.42),$shadow),'M-92 -31 Q-112 -87 -51 -123 Q-6 -145 0 -200 Q11 -150 52 -126 Q108 -88 92 -31Z');
 for(-6..6){
  my $d=$_/6;
  bez(a($lit,.51),1.6,0,-191,$d*24,-111,$d*116,-116,$d*90,-31);
 }
 line($c,3,0,-191,0,-228);
 ov($lit,0,-208,5);
 end();
}
sub firmament {
 sky(0x080c2a,0x141b4d,0x1b4e78,0x428496,0x29436a);
 glow(0x3d1790,.59,1411,208,721,378,.25);
 for my $j(0..455){
  my $x=rr($j*52)*1703;my $y=549-.42*$x+148*sin($x*.004)+122*(rr($j*52+1)-.5);
  my $c=blend(0x00f6cb,0xa36cff,$x/1533);
  glow($c,.01+rr($j+84)*.05,$x,$y,11+108*rr($j+22),19+47*rr($j+13),-.3);
 }
 heavens(3896,422,0xc7f9ff,720,1);
 for my $j (1..68){
  my $y=509+rr($j+11)*137;
  cloud(rr($j+113)*1670,$y,59+252*rr($j),13+43*rr($j+94),0x0e204a,0x34889b,.31,$j+4);
 }
 mountain(vgrad(459,791,0x183456,0x438296),682,312,13,.69);
 for my $i (0..96){
  my $x=rand(1740)-80;my $w=8+rand(16);
  my $y=712+rand(58)+13*sin($x*.008);
  box(0x132039,$x-$w*.5,$y,$w,$w*9);
  cupola($x,$y,$w*.79,0x2a445d,0xe99865,$i) if $i%3==0;
 }
 mountain(vgrad(682,864,0x0f1c3e,0x215978),785,102,6,.62);
 for my $j(0..56){
  my $x=rand(1710)-90;my $y=rand(55)+787;
  my $w=rand(51)+16;
  cupola($x,$y,$w,0x233254,0xffaa55,$j+3);
  glow(0xff983e,.35,$x,$y,$w*1.16);
 }
 for my $j(0..11){
  next if $j==5 || $j==10;
  my $x=$j*167-126;my $w=52+rand(78);my $y=846+rand(82);
  cupola($x,$y,$w,0x0c1631,0xffac54,$j+73);
  glow(0xff8233,.29,$x,$y+19,$w*1.55);
 }
 for my $j(0..22){
  my $x=64*$j+rand(41)+162;my $w=31+rand(48);my $y=798+rand(138);
  my $c=blend(0x0a0c21,0x162646,rand());
  box($c,$x-$w,$y,2*$w,215);
  poly(0x100d25,$x-$w*1.2,$y+1,$x-$w*.62,$y-$w*.54,$x+$w*.62,$y-$w*.58,$x+$w*1.2,$y+1);
  for my $i(0..8){line(a(0xffba62,.45),1.4,$x-$w*.61+$w*.15*$i,$y-$w*.54,$x-$w*1.14+$w*.28*$i,$y)}
  box(0x100e21,$x-$w*.53,$y-$w*.92,11,$w*.9);
  for my $u(-2..2){
   for my $v(0..3){
    my $p=$x+$u*$w*.34;my $q=$y+19+$v*27;
    my $f=rand();
    box(a(0xff9c38,$f**2),$p-4,$q-6,8,14);
    line($c,1.2,$p,$q-6,$p,$q+9);
    glow(0xff8e3e,.47*$f**3,$p,$q,29,26);
   }
  }
 }
 for my $i (-1..5){
  my $x=493+272*$i;my $y=778+40*sin($i);
  bez(0x080d21,2,$x,$y,$x+80,$y+92,$x+151,$y+83,$x+272,778+40*sin($i+1));
  line(0x080d21,4,$x,$y-33,$x,945);
  jewel($x,$y-33,4,0xff9647);
 }
}
sub spire {
 # An observatory assembled asymmetrically from masonry, gear wheels and domes.
 my ($t,$pulse,$lift)=@_;
 cupola(96,667,104,0x191930,0xf9ce7d,187);
 cupola(533,799,133,0x1b2845,0xffba72,981);
 my $base='M89 957 Q214 731 187 326 L411 313 Q359 748 540 961Z';
 path(hgrad(142,454,0x0e112a,0x242241,0x68434b,0x0c1126,0x2a2440),$base);
 cut($base);
 for my $i(0..33){
  my $y=$i*18+337;
  line(a(0x130f25,.52),1.5,103,$y,524,$y);
  for my $j (0..13){
   my $x=$j*34+114+rr($i+1)*17;
   box(a(0xb76c48,.13*rr($j+$i*14)),$x,$y+1,31,16);
  }
 }
 end();
 at(298,288);
 box(0x0a1326,-144,-20,288,156);
 for my $j (-6..6){
  my $x=$j*21;
  box(vgrad(-28,82,0xff821b,0xffda73,0xde551a),$x-8,-19,16,107);
  for(-15,0,24,34,50,78){box(0x802921,$x-8,$_,16,3.5)}
  line(0x261a2a,1.7,$x-1,-20,$x-1,88);
 }
 for(-32,-21,77,94,110,129){
  box(brass(-164,164),-164,$_,328,7);box(0x381f2b,-164,$_+6,328,3);
 }
 path(hgrad(-175,171,0x12122a,0x25718b,0x16293e,0x111423,0x612f32),
       'M-170 -28 C-173 -162 -92 -155 -25 -202 L0 -249 25 -201 C94 -154 176 -152 170 -28Z');
 for my $j (-9..9){
  my $x=$j/9;
  bez(0xa05833,3,$x*17,-206,$x*68,-163,$x*173,-162,$x*170,-30);
  bez(0xffbf64,1,$x*17,-206,$x*68-1,-163,$x*173-1,-162,$x*170-1,-30);
  my $y=-66-16*cos($j*.7);
  ov(0x2b2030,$x*155,$y,7.2,11);
  ring(0xe2a452,2,$x*155,$y,7.2,11);
  ov(a(0xffbe42,.69+.24*sin($j+5*$t)),$x*155,$y,4.6,8);
 }
 for my $j(-6..6){
  at(24*$j,-27); box(0x17132b,-1.5,-13,3,147);
  for(0..5){box(0xeba452,-2.5,$_ * 23,5,3)}
  end();
 }
 box(brass(-5,5),-5,-265,10,71);
 for(-201,-213,-230,-239,-253){jewel(0,$_,5,0xfaba4c)}
 spark(0xfceaa3,1,0,-251,29,$t*1.4);
 glow(0xffac42,.51,0,-262,59);
 end();
 # The dial's two time scales respond differently to the falling star.
 my $arm=$t*2.7+2.21*$lift;
 wheel(147,578,92,29,$arm,0x8d4324,0xe8a355);
 wheel(141,731,72,24,-$arm*1.28,0x813e2f,$gold);
 wheel(425,847,145,47,-$arm*.64,0x9f4c29,$gold);
 wheel(213,899,134,41,$arm*.78,0x593630,$gold);
 at(318,630);
 ov(rg(-40,-45,218,0x1b3552,0x0a112b,0x1a0d22),0,0,165);
 for(137,142,160,166){ring(brass(-168,172),5,0,0,$_)}
 glow(0xff5d20,.38+.31*$pulse,6,3,173);
 for my $j(0..59){
  at(0,0,TAU*$j/60);
  my $d=$j%5==0;
  line($gold,$d?4:1,0,150,0,$d?131:144);
  if($d){
   jewel(0,121,4.5,0xf59232);
   poly(0xebb765,-3,103,0,93,3,103,0,116);
  }
  end();
 }
 wheel(0,0,75,31,$arm,0x945036,$gold);
 for my $j(1,2){
  at(0,0,.51+($j==1?$arm*1.7:$arm*.54));
  poly(0xffd575,-8,24,-3,-65,0,-138+12*$j,5,-72,7,21,0,44);
  end();
 }
 jewel(0,0,14,0xffdd7b);end();
 glow(0xff942a,.58,297,314,216,122);
}
sub catcher {
 my ($angle,$t,$hit,$wobble)=@_;
 at(409,472,$angle);
 for(0..2){
  my $y=($_-1)*18;
  line(0x2a1629,12,-93,$y,417,$y*.42);line(0xb07542,6,-93,$y,417,$y*.42);
  line(0xffdd83,1.9,-93,$y-3,417,$y*.42-3);
 }
 for my $i(-3..15){
  my $x=26*$i;my $y=17-.022*$x;
  line(0xa05634,3,$x,$y,$x+15,-$y,$x+26,$y);
  jewel($x,$y,3,0xffae44);
 }
 wheel(0,0,77,27,2*$t,0xc27a38,0xffcb70);
 wheel(104,0,37,16,-$t*4,0xa55225,0xffe28a);
 jewel(0,0,34,0x18d3ce,0x11435a,0xe9ffd7);
 at(422,0,-$angle+$wobble);
 ring(0x804032,5,0,0,36);
 ring(0xfbc867,2,0,0,40);
 wheel(0,0,33,13,$t*5,0x90432e,0xffdb7a);
 jewel(0,0,12,0xffd16d);
 my $h=blend(0xc8e4cd,0xffef94,$hit);
 for my $k (0..18) {
  my $b=($k-9)/9;
  bez(a($h,.47),1.3,0,83,90*$b,52,99*$b,3,112*$b,-58+21*(1-$b*$b));
  jewel(112*$b,-58+21*(1-$b*$b),2.4,0xffcc66);
 }
 for my $j (0..5){
  my $q=$j/5;
  my $x=20+90*$q;my $y=73-130*$q;
  bez(a($h,.53),1,-$x,$y,-$x*.33,$y+17,$x*.33,$y+17,$x,$y);
 }
 ring(0x904025,6,0,-56,113,15);ring(0xffd574,2,0,-58,114,15);
 for my $k(-1,1){
  at(0,0,0,$k,1);
  path(brass(0,121),'M-5 84 Q79 62 111 -69 Q103 61 0 93Z');
  draw(0xffe896,2.5,'M-5 84 Q79 62 111 -69');
  jewel(111,-62,8,0x23ecdd);
  end();
 }
 end();end();
}
sub stag {
 my ($t,$gain)=@_;
 # Celestial animal revealed as the force of impact propagates to the east.
 my @p=([0,0],[56,-60],[145,-61],[247,-44],[318,-14],[338,39],[365,115],[442,164],[344,127],[271,85],[238,44],[125,42],[95,106],[98,184],[63,104],[11,38],[0,0],[4,-118],[-37,-182],[-100,-186],[-141,-150],[-80,-126],[-50,-61],[0,0]);
 my @segments=([@p[0..23]],[[-39,-182],[-19,-239],[44,-260],[71,-303],[65,-363]],[[-20,-239],[-73,-290],[-70,-326]],[[44,-260],[18,-323]],[[44,-260],[117,-261],[157,-310]],[[-98,-184],[-131,-229],[-174,-235],[-212,-277]],[[-132,-229],[-119,-279],[-151,-322]],[[-70,-122],[-17,-144],[2,-114]],[[6,41],[-39,111],[-117,146]],[[276,85],[262,135],[294,192]],[[318,-14],[364,-60],[378,-100]],[[63,-59],[125,42],[246,-44],[238,44],[318,-14]]);
 at(1073,395-24*$t,-.15,.87);
 for my $seg(@segments){
  my $last;
  for my $p(@$seg){
   my ($x,$y)=@$p;
   my $s=smooth(.42+($x+200)/1836,.53+($x+200)/1836,$t);
   if($last){
    my $o=min($s,$last->[2]);
    line(a(0x70ffc7,.41*$o),3,$last->[0],$last->[1],$x,$y);
    line(a(0xf1f6c1,.95*$o),1.1,$last->[0],$last->[1],$x,$y);
   }
   my $r=3+rr(11*$x+$y)*4;
   glow(0x36ffc9,.84*$s,$x,$y,35);
   ov(a(0xe9fff4,.51+.49*$s),$x,$y,1.2+$r*$s*.59);
   spark(0xffe794,.97*$s,$x,$y,$r*2,.21);
   $last=[$x,$y,$s];
  }
 }
 end();
}
sub paint {
 my $t=shift;
 unless(_cache(0)){srand(721);firmament();_cache(0,1)}
 my $p=max(0,$t-.36);my $pulse=bump($t,.36,.053);
 my $lift=smooth(.32,.94,$t);my $hit=smooth(.32,.4,$t);
 my $j=sin(32*$p)*exp(-6*$p);
 my $a=-.16-.23*smooth(.02,.31,$t)+.33*$j+.39*$lift;
 my $cx=409+422*cos($a);my $cy=472+422*sin($a);
 for my $k(0..187){
  my $x=$k*9;
  my $u=sin($x*.006-2*$t);
  my $y=322+73*$u+23*sin(11*$t+$x*.018)-.091*$x;
  my $c=blend(0x36ffcb,0x5072ff,.5+.5*sin(.004*$x));
  poly(linear($x,$y,$x-66,$y-285,0,$c,0,.12,$c,.04+.042*$u,.45,$c,.017,1,$c,0),$x,$y,$x+19,$y+9,$x-49,$y-348,$x-91,$y-282);
 }
 if($lift>.01){
  my $m=smooth(.34,.94,$t);
  for my $i (0..86){
   my $x=824+9*$i;
   my $v=rr($i+47);my $y=750+81*rr($i+53);
   my $a=bump($m,($x-823)/711,.16);
   glow(0x6bfff4,.25*$a,$x,$y,57,109);
  }
 }
 stag($t,$lift);
 spire($t,$pulse,$lift);
 catcher($a,$t,$hit,-.28*$j+.093*sin(7*$t));
 my $u=clamp($t/.36);my $x=$cx+723*(1-$u)**1.4;my $y=$cy+16-249*(1-$u)-181*sin($u*PI)*.58;
 for my $i(0..125){
  my $b=$i/125;my $v=$t-$b*.27;next if $v>.36;
  my $s=$v/.36;
  my $px=799+723*(1-$s)**1.4;my $py=328-249*(1-$s)-181*sin($s*PI)*.58;
  my $m=1-$b;my $r=11*$m+.5;
  my $col=blend(0xffce5e,0x4fffb8,$b);
  
  $px+=lerp(0,$x-799-723*(1-$u)**1.4,$m);
  $py+=lerp(0,$y-328+249*(1-$u)+181*sin($u*PI)*.58,$m);
  glow($col,.34*$m,$px,$py,$r*3.9);
  ov(a($col,.82*$m),$px,$py,$r*2,$r,-.41);
  ov(a($col,$m),$px+($b*rr($i+30)-.5)*51,$py+$b*57*sin($i),$r*.32);
 }
 glow(0xffb240,.91,$x,$y,173+385*$pulse);
 shine(0xffdf61,.96,$x,$y,118+146*$pulse);
 spark(0xffd775,1,$x,$y,76+36*$pulse,2*$t-.44);
 spark(0xffffed,.94,$x,$y,57+136*$pulse,2*$t+.34);
 ov(0xfffdcc,$x,$y,17+6*sin(17*$t));
 if ($p>0){
  for(1..244){
   my $q=17*$_;my $a=rr($q)*TAU;my $r=(23+384*rr($q+7))*(1-exp(-6*$p));
   my $x=799+$r*cos($a); my $y=328+$r*sin($a)*.84+798*$p*$p;
   my $o=smooth(.55,.01,$p);
   line(a(0xffdf8a,$o),1+2*rr($q+4),$x,$y,$x+cos($a)*15*$o,$y+sin($a)*15*$o);
   glow(0xffb943,$o*.81,$x,$y,11);
  }
 }
 motes($t,242,89,0xffcd64,2.4,131,-161,.83,1);
 return (.48,1.12,.51,.39,.45);
}
1;
