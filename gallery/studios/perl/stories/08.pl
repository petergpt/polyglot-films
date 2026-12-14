use v5.32;
use strict;
use warnings;
# The midnight pollinators. Iridescence tracks the angle of each wing.
my $aqua=0x84fff2;my $rose=0xff7367;my $aubergine=0x221239;
sub fungus {
 my ($x,$y,$r,$tilt,$seed,$t,$g)=@_;
 my $v=rr($seed);
 my $hot=blend(0xe90f77,0xff7133,$v);
 my $stalk=blend(0x593160,0x99296c,$v);
 my $cold=blend(0x96fff3,0xffe899,$v*.73);
 at($x,$y,$tilt,$r*.01);
 my $top='M-107 14 C-99 -48 -36 -74 4 -77 C63 -77 103 -43 111 16 Q44 47 -107 14';
 path(rg(74,-20,193,0xffdea5,$hot,0x70224e,0x270f37),$top);
 cut($top);
 for my $i(0..87){
  my $q=71*$i+$seed;
  my $x=211*rr($q)-104;my $y=-72+83*rr($q+1);
  my $d=.8+6*rr($q+2)**4;
  ov(a(0xffdf9a,.47*rr($q+3)+.19),$x,$y,$d,$d*.65,$x*.009);
  if($d>5){ring(a(0x5c1633,.31),.6,$x,$y+1,$d+.7,$d*.71,$x*.009)}
 }
 end();
 ov(rg(12,16,117,$cold,$hot,0x651c42),2,15,109,28);
 for my $j (0..86){
  my $a=$j*TAU/87;
  my $x=109*cos($a);my $y=14+28*sin($a);
  fibre(a($cold,.74),.72+rr($j)*1.4,4,12,$x*.23,$y,$x*.59,$y,$x,$y);
 }
 ring($cold,2,2,15,109,28);
 path(hgrad(-27,26,0x39173e,$stalk,0xe58188,0x683659,0x230f35),'M-27 11 Q-3 53 -19 123 Q-38 192 -42 275 L26 298 C-3 161 24 88 17 15Z');
 draw(a(0xffb294,.73),2,'M-27 11 Q-3 53 -19 123 Q-38 192 -42 275');
 for my $j(1..14){
  my $x=rr($j)*34-21;
  draw(a(0x411937,.33),.75,"M$x 17 Q".($x+15)." 88 ".($x+1)." 150 Q".($x-17)." 213 ".($x-9)." 271");
 }
 my $b=.68+.12*sin(7*$t+$seed)+.2*$g;
 glow($hot,.91*$b,0,21,157,88);
 glow($cold,.79*$b,0,15,92,46);
 shine($cold,.53*$b,0,12,131,25);
 end();
}
sub spot {
 my ($x,$y,$s,$a,$u)=@_;
 at($x,$y,$a,$s);
 my $c=blend(0xffae3e,0xffeb95,$u);
 ov(0x1d1036,0,0,91,74);
 ring(0xfdfacc,2.6,0,0,85,68);
 ring(0xb74170,12,0,0,73,56);
 ov(rg(-5,-32,88,$c,0xf16a39,0x591345),0,0,67,51);
 for my $i(1..78){
  my $q=$i*TAU/78;
  line(a(0xffefab,.59),1.26,46*cos($q),35*sin($q),65*cos($q),50*sin($q));
 }
 ov(rg(25,-8,69,0x48449f,0x161644,0x140c27),3,0,49,38);
 path(lg(-26,-24,42,19,0xfff29f,0x9fffee,0xfdf7aa),'M-38 11 Q-23 -30 24 -22 Q-18 -7 -9 19 Q-22 29 -38 11');
 ov(0xe1fff3,17,-7,7,5,-.64);
 spark(0xffffb0,.91,22,-12,12+9*$u,.4);
 end();
}
sub wing {
 my ($k,$flutter,$t,$tilt,$glow)=@_;
 my $w=.13+.87*$flutter;
 at(0,0,-$k*(.03+.24*(1-$w))+$tilt,$k*$w,1);
 my $h=.5+.5*sin($t*9+$w*2);
 my $c=blend(0x0f9088,0x63d2c6,$h);
 my $d=blend(0x173c6e,0x71296e,$h);
 my $hi=blend(0x89f8be,0xfcffa5,$glow*.57);
 my $tail='M7 30 C132 -64 309 -13 359 80 Q344 151 259 173 C203 185 199 234 259 329 Q203 363 143 217 C45 212 17 109 7 30';
 path(lg(49,16,290,218,$aubergine,$c,$hi,0x328e93,0x281e59),$tail);
 cut($tail);
 for(0..32){
  my $x=214+146*cos($_*.085);my $y=64+145*sin($_*.085);
  bez(a(0x221234,.34),.96+rr($_),4,19,76,54,139,62,$x,$y);
 }
 for my $j(0..8){
  my $a=$j*.188;my $x=210+116*cos($a+.69);my $y=74+95*sin($a);
  ov($aubergine,$x,$y,12,4.4,$a);
  ov($rose,$x,$y,8.3,2.7,$a);
 }
 spot(176,99,.68,.469,$h);
 for (0..5){bez(a(0xffeb8a,.77),1.6,158+7*$_,163,156+8*$_,216,206+7*$_,312,252,328)}
 end();draw(0x271138,5,$tail);draw(0x90f4b8,1.2,$tail);
 my $top='M0 -49 C106 -149 301 -315 525 -286 C548 -279 544 -237 511 -189 Q487 -129 457 -93 Q422 -27 386 -13 Q365 29 297 43 C162 85 56 66 0 16Z';
 path(lg(121,-226,334,28,$aubergine,0x903e69,0x267a93,$c,$hi,0x65d6b1,$d),$top);
 cut($top);
 # Multiple bars of reflective scales sweep across the membrane.
 for my $j(0..67){
  my $x=41+rr($j+10)*488;my $y=rr($j*47)*368-292;
  my $r=44+rr($j+41)*69;
  glow(blend($hi,0x71deff,$h),.056+.18*rr($j+71),$x,$y,$r,$r*.35,-.46);
 }
 for my $i(0..39){
  my $u=$i/39;my $x=556-259*$u;my $y=-293+361*$u;
  my $w=$i%4==0?3.2:.66;
  bez(a($aubergine,.48),$w,7,-20,73,-85+$u*159,356,-109+$u*148,$x,$y);
  if($w>2){bez(a($hi,.68),1.22,7,-24,73,-89+$u*159,356,-113+$u*148,$x,$y-4)}
 }
 for my $j (0..1079){
  my $p=37*$j;my $x=rr($p)*529;my $y=rr($p+1)*348-284;
  my $c=rr($p+5)<.37?0x39134a:0xe5fbb0;
  my $a=sin($x*.02+$y*.009-$flutter*2)**8;
  ov(a($c,.23+rr($p+4)*.36*$a),$x,$y,2+rr($p+2)*7,.56+.87*rr($p+3),-.42);
 }
 draw(0x4b193e,51,$top);draw(0xbf5a50,39,$top);draw(0x221732,28,$top);
 for my $q(0..21){
  my $u=$q/21;
  my $x=510-220*$u**1.24;my $y=-243+$u*270;
  blade($aubergine,$x,$y,2.9-$u*.82,52+18*rr($q),8.8,-14);
  blade(0xffd686,$x,$y,2.9-$u*.82,34,4.2,-12);
 }
 spot(323,-118,.99,-.36,$h);
 for my $i(0..7){
  my $x=394+19*$i;my $y=-208-7*$i;
  ov(0x321331,$x,$y,12,5,-.98);
  ov(0xeaffa2,$x,$y,7,3.6,-.91);
 }
 my $p=96+437*$h;
 glow(0xe3ffb1,.34,$p,-109,68,304,.44);
 end();draw(0xf0c785,2,$top);
 for my $j(0..37){
  my $x=33+rr(89*$j)*101;my $y=rr($j+13)*31-19;
  fibre(a($hi,.36),1+rr($j)*2,6,0,41,$y,$x*.84,$y+13,$x,$y);
 }
 end();
}
sub emperor {
 my ($x,$y,$s,$t,$lift,$u)=@_;
 my $w=.53+.47*sin(4+19*$t+17*$lift*$lift);
 my $f=.12+.88*$u;
 at($x,$y,-.116+.099*sin($t*7)+.272*$lift,$s);
 my $open=.255+.64*smooth(.05,.4,$t)+.08*sin(16*$t);
 $open=lerp($open,.29+.71*$w,smooth(.52,.68,$t));
 for my $k(-1,1){wing($k,$open*(.96+.03*$k),$t,.062*sin(7*$t),$f)}
 # Silken body and combed feelers.
 for my $k(-1,1){
  at(0,0,0,$k,1);
  my $f=.1*sin(14*$t+$k);
  at(11,-59,$f);
  for my $i(0..48){
   my $v=$i/48;my $x=119*$v*$v;my $y=-109*$v-33*sin($v*PI);
   my $r=19*sin($v*PI);
   line(a(0xffebaf,.89),1.3,$x-$r*.83,$y-$r*.86,$x,$y,$x+$r*.44,$y+$r*.78);
  }
  bez(0xf9d47f,2.7,0,0,8,-113,67,-119,119,-109);
  end();end();
 }
 for my $j (reverse 0..10){
  my $y=24+$j*8;
  ov(vgrad($y-14,$y+17,0x674352,0xf7ba6c,0x5f3552),0,$y,24-1.29*$j,23);
 }
 ov(rg(-7,-33,69,0xfeefac,0xbb7f57,0x63364b),0,-15,39,63);
 for(0..418){
  my $x=rr($_+12)*49-24;my $y=rr(37*$_)*82-56;
  my $c=blend(0x94404c,0xffebab,rr($_));
  blade(a($c,.82),$x,$y,1.6-$x*.048,11+rr($_)*28,1+.8*rr($_+84),2);
 }
 for my $k(-1,1){jewel(19*$k,-64,11,0x42daa8,0x250f28,0xfdffac)}
 end();
}
sub grove {
 sky(0x06152c,0x0b344f,0x1f1b43,0x4b1441);
 for(1..117){
  my $x=rand(1761)-123;my $y=rand(932);my $p=pick(0x23c1c9,0x563aad,0x04a0bc,0xf42592);
  glow($p,rand(.23),$x,$y,31+rand(163),69+rand(172),.42);
 }
 for(1..19){
  my $x=rng(-61,1750);my $w=rng(31,199);
  my $c=blend(0x100826,0x036273,rand()*.29);
  form(a($c,.57),$x,-69,$x-114,419,$x-92,581,$x-58,910,$x+$w,604,$x-108+$w,301,$x+$w,-37);
 }
 for(1..201){
  my $x=rand(1654);my $y=rand(841);
  my $c=pick(0x53e8df,0xffab4e,0xf65293,0x45ffe6,0x4786ff);
  my $r=rng(3,41);
  ov(a($c,.032+rand(.15)),$x,$y,$r);glow($c,.19,$x,$y,$r*2.6);
 }
 glow(0x01bdcd,.44,946,235,627,419,-.53);
 for my $i(0..46){
  my $x=rand 1740;my $y=650+rand(239);
  fungus($x,$y,34+rand(73),rand(.5)-.25,71*$i,.6,0);
 }
}
sub paint {
 my $t=shift;
 unless(_cache(0)){srand(673);grove();_cache(0,1)}
 my $u=smooth(.04,.42,$t);
 my $lift=smooth(.54,.978,$t);
 my $blast=bump($t,.613,.137);
 for my $i(0..9){
  my $x=1580*rr($i);
  my $y=612-170*rr($i+5);
  my $q=rr(77*$i);
  my $phase=$t-rr($i+119)*.38;
  my $f=smooth(.35,.69,$phase);
  my $s=(.68+.56*$q)*$f;
  next if $s<.004;
  at($x+75*sin($t*5+$i),$y-$f*313+46*sin(13*$t+$i),.62*sin($i+6*$t),$s);
  for my $k(-1,1){
   my $b=abs(cos($t*41+$i));
   ov($aqua,$k*14*$b,0,8*$b,16,$k*.9);
   ov(0xf8ffc2,$k*7*$b,6,5*$b,8,.3*$k);
  }
  glow($aqua,.63,0,0,48);end();
 }
 for my $k(-1,1){
  for my $j(0..4){
   my $x=800+$k*(376+121*$j);my $y=701+74*sin($j*17+$k)-54*$j;
   fungus($x,$y,69+103*rr($j+17*$k),.14*sin($j*21),15*$j+$k,$t,$u);
  }
 }
 fungus(780,790,203,-.081,71,$t,$blast);
 glow(0xffeb90,.59*$blast,802,642,609,171);
 my $x=777+91*sin(4.55*$t)+129*$lift;
 my $y=511-58*$u-107*$lift+11*sin(19*$t+7*$lift);
 emperor($x,$y,.92+.116*$u-.435*$lift,$t,$lift,$u);
 for my $j(1..570){
  my $q=17*$j;my $u=($t-.36)*1.38-.51*rr($q+1);next if $u<0||$u>1;
  my $x=746+(rr($q)-.49)*(221+1771*$u);
  my $y=665-1012*$u*rr($q+4)+61*sin(13*$u+9*$t+$q);
  my $c=blend(0xf6ffa3,0x41ffe4,rr($q+2));
  my $a=sin(PI*$u);
  ov(a($c,$a),$x,$y,1.6+3.2*rr($q+9));
  glow($c,.51*$a,$x,$y,6+13*rr($q+8));
 }
 for my $k(-1,1){
  at(800+$k*831,921,0,-$k,1);
  for my $j (0..81){
   my $u=rr($j+39*$k);my $x=431*rr(94*$j+17);my $h=89+281*rr(67*$j)-.45*$x;
   my $c=blend(0x130f2e,0x276173,rr(17*$j+41));
   my $r=-1.61+.89*($u-.5)+.095*sin($t*5+$j*.37);
   blade($c,$x,0,$r,$h,11+24*$u,-21);
   fibre(a(0x92fff0,.48),2.1,$x,0,$x+$h*cos($r)*.17-17,.21*$h*sin($r),$x+$h*cos($r)*.56-21,$h*sin($r)*.58,$x+$h*cos($r),$h*sin($r));
  }
  end();
 }
 fungus(84,851,247,-.17,18,$t,.5);
 fungus(1529,889,273,.23,39,$t,.6);
 motes($t,221,114,0x94f8db,3.3,183,-432,.93,1);
 return (.42,.87,.58,.46,.67);
}
1;
