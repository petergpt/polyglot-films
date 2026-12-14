use v5.32;
use strict;
use warnings;
# The island's centre descends into its own reflection. Its upper terrace
# and the vertices of all the waterfalls use one vertical displacement.
sub fall {
 my ($x,$top,$bottom,$w,$t,$light,$o,$seed)=@_;return if $bottom<=$top;
 my $d=$bottom-$top;
 for my $k(0..29){
  my $p=$seed+$k*11;
  my $v=rr($p)*2-1;my $u=$x+$v*$w*.5;
  my $len=$d*(.72+.29*rr($p+1));
  my $x2=$u+$v*$w*.25+9*sin(10*$v+3*$t);
  my $p1=lerp($u,$x2,.4);
  fibre(a($light,$o*(.25+rr($p+3)*.58)),.54+$w*.12*rr($p+4),$u,$top,$u+4*sin($v),$top+$d*.13,$p1,$top+$len*.65,$x2,$top+$len);
  my $z=frac($t*(2.5+rr($p+6)*1.61)+rr($p+5));
  my $y=$top+$d*$z*$z;
  line(a(0xf9ffec,$o*.86),.8+1.4*rr($p+7),lerp($u,$x2,$z**2),$y,lerp($u,$x2,$z**2),$y+min(9+$z*18,$bottom-$y+1));
 }
 glow($light,.51*$o,$x,$bottom,$w*3+29,14+.54*$w);
}
sub foundation {
 my ($x,$y,$r,$d,$c,$lit,$moss,$seed)=@_;
 at($x,$y,0,$r/310,$d/198);
 my @edge;
 for my $k(-53..53){
  my $u=$k/53;
  push @edge,310*$u,-6+198*(1-abs($u)**1.6)**1.4*(.92+.28*rr($seed+$k));
 }
 poly(vgrad(-30,181,$c,blend($c,0x221d3a,.39)),@edge);
 for my $k(-51..51){
  my $q=$k*97+$seed;my $u=$k/52;
  my $l=198*(1-abs($u)**1.6)**1.4;
  my $h=$l*(.52+.68*rr($q));my $x=$u*304;my $dx=-$u*$h*.52;
  my $w=$l/17+rr($q+1)*13;my $y=rr($q+2)*14-20;
  my $hi=blend($c,$lit,(.15+.68*rr($q+6))*(.74+.26*$u));
  my $lo=blend($c,0x190f26,rr($q+3)*.46);
  poly(vgrad($y,$h,$c,$lo,$hi),$x-$w,$y,$x+$w,$y,$x+$dx+$w*.36,$h*.93,$x+$dx,$h,$x+$dx-$w*.81,$h*.84);
  poly(a($hi,.85),$x+$w*.26,$y+3,$x+$w,$y-2,$x+$dx+$w*.36,$h*.93,$x+$dx,$h,$x+$dx*.52,$h*.35);
  for my $j(0..2){my $b=rr($q+18+$j);
   line(a($lit,.29),.8,$x+$w*$b,$y,$x+$w*$b+$dx*.75,($h-$y)*.71);
  }
  if(rr($q+11)>.59){
   my $len=($l+161)*rr($q+12)+11;
   fibre($moss,1.8,$x,$y,$x+3,$y+$len*.3,$x-8,$y+$len*.76,$x+7,$len);
   for(0..7){my $v=$len*rr($q+11*$_); blade(a($moss,.94),$x,$v,1.1+rr($_+$q),10,3,2)}
  }
 }
 ov(vgrad(-52,17,blend($moss,0xcadd80,.5),$moss,$c),0,-15,310,31);
 for(1..470){
  my $u=rr($_*5+$seed)*2-1;my $z=(1-$u**2)**.5;
  my $v=-12+($z*71)*(rr($_*5+$seed+2)-.5);
  my $shade=blend($moss,0xe6e088,clamp((-$v-4)/56)*(.32+rr($_*5+41)));
  ov($shade,$u*302,$v,$z*(3+14*rr($_*5+5)),2+8*rr($_*5+6));
 }
 end();
}
sub sakura {
 my ($x,$y,$s,$t,$light,$seed)=@_;
 at($x,$y,0,$s*.01);
 my @ends;
 my $cb=sub{push @ends,[@_] if $_[1]<-93 || rr($_[3]+2)>.49};
 my $dark=0x3d273a;
 for my $j(0..10){
  my $a=-.34-2.49*$j/10+.22*rr($seed+$j);
  my $len=69+47*rr(3*$seed+$j);
  my $s=13+$j*31+$seed;
  my $z=.013*sin(1+$j);
  branch($dark,9,-81,$len,$a+$z,15,4,$s,$cb);
 }
 my $trunk='M-117 4 Q-49 -3 -21 -45 C8 -84 -45 -119 -60 -137 Q-27 -131 -6 -104 Q-2 -154 -36 -192 Q12 -164 21 -113 Q54 -156 112 -154 Q77 -139 53 -101 C32 -68 -17 -30 84 0 Q35 -4 15 3Z';
 path(lg(-37,-55,44,-48,0x413348,0x322339,0x7c4351,0xe48871),$trunk);
 cut($trunk);
 for my $j(1..38){
  my $x=-70+rr($j)*170;my $u=$x*.31;
  bez(a(blend(0x221b2c,0xffbd8c,rr(7*$j)),.43),.66+rr(41*$j)*2,$x,3,$u,-31,$u+34,-60,$x,-151);
 }
 end();
 for my $k(-3..5){
  fibre(blend($dark,0xa15b57,.15+.41*rr($k)),8+11*rr($k+24),4,-19,$k*20,-3,$k*19,-2+rr($k)*17,$k*32,-11+rr($k+3)*22)
 }
 for my $e (sort{$a->[1]<=>$b->[1]}@ends){
  my ($x,$y,$a,$q)=@$e;next if $y>-85+rr($q+56)*17;
  my $radius=27+rr($q)*48;
  $x+=2.7*sin($t*5+.004*$x);$y+=1.8*cos($t*7+.001*$q);
  my $l=clamp(.17+.34*($x/320)-.31*$y/230+rr($q+12)*.36);
  my $hi=blend(0xd93162,0xfff3b7,$l);
  my $bot=blend(0x732049,0xfa6a84,$l);
  ov(vgrad($y-$radius*.65,$y+$radius*.64,$hi,blend($hi,$bot,.34),$bot),$x,$y,$radius,$radius*.58,-.11);
  for my $j(0..19){
   my $p=$q+83*$j;my $u=rr($p+38)*2-1;my $v=(rr($p+37)-.56)*1.32*sqrt(1-$u*$u);
   my $c=blend($bot,$light,.44-.45*$v+.34*$u+.31*(rr($p+35)-.6));
   my $w=$radius*(.03+rr($p+33)**2*.28);
   ov($c,$x+$u*$radius*1.14,$y+$radius*$v,$w,$w*(.43+.38*rr($p+39)),$a*.28);
  }
  for my $j (0..21){
   my $p=$q+89*$j;my $u=rr($p+46)*2-1;my $v=(rr($p+45)-.68)*1.4*sqrt(1-$u*$u);
   my $px=$x+$u*$radius*1.22;my $py=$y+$radius*$v;
   ov(a($light,.47+.52*rr($p+17)),$px,$py,1.6+rr($p+43)*4,1+rr($p+44)*1.9,$a);
  }
 }
 end();
}
sub far {
 sky(0x286da0,0x53beca,0xe3eecc,0x9fd6c1,0x549aa5);
 disc(1297,179,74,0xfffce6,0xffffac,0xffdfa1,1);
 for my $j(1..36){
  my $x=rng(-110,1720);my $y=rng(29,586);
  cloud($x,$y,rng(69,461),rng(39,152),0x71b7c5,0xfffeed,.87,$j*19);
 }
 for my $j(1..32){
  my $x=rr($j+1)*2200-360; my $u=1330+rr($j+72)*60;
  poly(a(0xffffcf,.02+rr($j+78)*.046),$u-3,136,$u+4,196,$x+rr($j)*170,700,$x,700);
 }
 shine(0xffebb4,.71,1260,176,550,361);
 mountain(vgrad(317,638,0x76b7ac,0xdfedc6),517,366,31,.73);
 mountain(vgrad(460,707,0x367c8a,0xb1dcb4),595,224,24,.42);
 for my $j(0..8){
  my $x=rr(16*$j+1)*1800-106; my $y=346+rr(15*$j+2)*193;
  my $s=23+rr($j+7)*68;next if abs($x-800)<390;
  foundation($x,$y,$s,$s*.87,0x48899a,0xa2d6bb,0x68ac82,$j+41);
  my $c=blend(0x5a8490,0xb3ced2,rr($j));
  for(0..12){pine($x+$s*rr($_)-$s*.5,$y-3,$s*(.37+.43*rr($_+41)),$c,$_+1)}
 }
 for my $i(1..14){cloud(rr($i+15)*1800-100,499+rr($i)*152,207+165*rr($i+41),32+89*rr($i+44),0x7bc5c9,0xfffde2,.89,$i)}
 mountain(vgrad(594,701,0x356981,0x55afab),676,76,24,.7);
 foundation(177,319,151,85,0x255166,0xa0b098,0x248775,33);
 foundation(1430,431,121,192,0x295067,0xa8a78c,0x1a795b,65);
 for(0..16){pine(1372+116*rr($_+703),411,60+67*rr($_+112),0x16535b,$_+16)}
 for(0..10){pine(76+167*rr($_+4),307,37+125*rr($_+11),0x29615e,$_+16)}
 glow(0xffffbf,.42,489,633,717,99);
}
sub paint {
 my $t=shift;
 unless(_cache(0)){srand(717);far();_cache(0,1)}
 fall(216,316,606,6.2,$t,0xc8fff8,.61,86);
 fall(1373,420,651,11,$t,0xdbffef,.58,179);
 fall(1472,423,664,5,$t,0xe1ffef,.62,39);
 my $rise=smooth(.087,.845,$t);my $x=766+29*$t;my $y=719-301*$rise+5*cos($t*10);
 my $bell=bump($t,.5,.201);
 foundation($x,$y,349,204,0x1d334b,0x8f6d63,0x195646,27);
 for my $k(-1,1){
  fall($x+231*$k,$y+3,709,39+4*$k+10*$bell,$t,0xd9ffff,.85,56+$k);
  fall($x+175*$k,$y+5,709,7+4*$k,$t,0xfffeed,.67,71+$k);
 }
 # Shinto walkway among the grasses, the foot of the tree and the campanile.
 for my $j (0..10){
  my $u=$x+105+$j*15;my $v=$y-24+3*sin($j*.26);
  box(0x713847,$u,$v-12,3,18);line(0x291935,1.5,$u,$v-9,$u+15,$v-9);
 }
 sakura($x-26,$y-37,83,1.17*$t,0xffedc4,102);
 at(61,-1);
 for my $k (-1,1){
  my $u=$x+186+17*$k;
  box(0xaa3234,$u-3,$y-103,6,84);box(0x4c2530,$u-4,$y-37,8,18);
 }
 bez(0x2f2234,8,$x+145,$y-109,$x+160,$y-102,$x+205,$y-102,$x+227,$y-109);
 box(0xca3b29,$x+154,$y-92,64,4);box(0x6a342d,$x+183,$y-101,6,15);
 end();
 for my $i(1..190){
  my $p=$i*17;my $u=2*rr($p+3)-1;
  my $v=$y-17-28*sqrt(1-$u*$u)*rr($p+1);my $z=$x+$u*311;
  line(0x9ba04a,.92,$z,$v,$z+2,$v-8);
  ov(blend(0xef4a6a,0xfff6c7,rr($p+6)),$z+2,$v-8,1.3+1.7*rr($p+2),1.5);
 }
 for(1..304){
  my $q=13*$_;my $u=frac($t*(.59+.36*rr($q+4))+rr($q+3));
  my $r=rr($q+2)*2.2+.8;
  my $v=$q+$t*8;
  my $px=$x+(rr($q)-.67)*474+$u*479+20*cos($v);
  my $py=$y-256+rr($q+1)*130+202*$u+28*sin($v);
  ov(a(blend(0xf45d81,0xfff6db,rr($q+9)),smooth(1,.72,$u)),$px,$py,$r*1.6,$r*(.1+abs(sin($v))),$v);
 }
 shine(0xff9a65,.41,$x+183,$y-235,346,240);
 birdflight(1438-$t*407,117+117*$t,13,18,$t,26,0x1d4853);
 birdflight(70+223*$t,313+140*$t,6,21,$t,531,0x19334d);
 _water(710,.52,17,10*$t,0x032e42,.21,.69);
 glints($t,112,901,790,715,188,502,0xa2fbf7,.6);
 for my $j (0..15){
  my $u=frac($t*1.8+rr($j+41));my $r=120+$u*371;
  ring(a(0xd4fff0,.42*(1-$u)*(.28+$bell)),1+$bell,$x,716,$r,$r*.077);
 }
 for my $k(-1,1){
  for(0..214){
   my $q=$_*13+23*$k;my $r=rr($q+3);
   my $u=frac(rr($q)+$t*3.4);my $px=$x+231*$k+rr($q+1)*69-33+($u*169)*(rr($q+2)-.5);
   my $py=719-186*$u*(1-$u)*$r*(.39+.77*$bell)+7*sin($q);
   ov(a(0xffffec,(1-$u)*$rise),$px,$py,1.05+2*$r,1.6+5*$r);
  }
 }
 for my $k(-1,1){
  for my $i(0..106){
   my $q=$i*71+5*$k;my $u=rr($q);
   my $p=800+$k*(550+274*$u+28*$t);
   my $y=944+144*rr($q+4)-130*$u;
   my $c=blend(0x051d2b,0x25735e,rr($q+3));
   blade($c,$p,$y,-1.51+.23*sin($t*7+$q*.1)+.79*(rr($q+1)-.5),114+149*$u*rr($q+2),5+12*rr($q+9),19);
   if($i%7==0){for my $m(0..12){ blade(blend(0xca4266,0xffb69f,rr($m+$q)),$p,$y-85,$m*TAU/13,26,6,1) }ov(0xffbd48,$p,$y-85,7)}
  }
 }
 motes($t,89,38,0xfffad9,3,249,19,.93,1);
 return (.84,1.17,.59,.27,.36);
}
1;
