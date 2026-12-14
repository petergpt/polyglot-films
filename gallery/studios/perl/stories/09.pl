use v5.32;
use strict;
use warnings;
# The tea merchant of the air.
my $cobalt=0x073d78;my $gold=0xffca5b;my $cream=0xfff5bd;
sub metal {
 my ($x,$w)=@_;hgrad($x,$w,0x8f4026,0xeeb044,0xfffbba,0xb56422,0xffd867);
}
sub house {
 my ($x,$y,$s,$seed)=@_;
 my $c=blend(0xf7b768,0xffedbc,rr($seed));
 my $g=blend(0xb34936,0xe57236,rr($seed+1));
 my $d=blend(0x202f68,0x37a1a0,rr($seed+2));
 at($x,$y,0,$s);
 box(vgrad(0,184,$c,blend($c,0xef9b66,.51)),-63,-39,126,258);
 poly(0xbe6b56,63,-39,99,-19,99,204,61,196);
 if(rr($seed+3)<.49){
  path(rg(-27,-79,94,0x5ad7cc,$d,0x164476),'M-65 -33 Q-51 -111 7 -106 Q68 -106 68 -33Z');
  for my $i(-3..3){bez(a($cream,.51),1.2,5,-105,$i*15,-91,$i*21,-71,$i*21,-32)}
  jewel(4,-107,5.1,$gold);
 }else{
  poly($g,-73,-33,0,-102,105,-14,65,-26);
  poly(0xfad191,-56,-32,0,-85,55,-32);
  poly(0x8d3b34,0,-102,43,-96,105,-13);
  ring($d,6,0,-49,13.5);
 }
 box($d,-71,-36,141,6);box(0xfff09b,-71,-32,141,2);
 for my $i(-1..1){
  for my $j(0..2){
   my $x=39*$i;my $y=5+$j*65;
   at($x,$y);path(0x352741,'M-11 23 L-11 -8 Q0 -23 11 -8 L11 23Z');
   draw($d,3,'M-11 23 L-11 -8 Q0 -23 11 -8 L11 23Z');
   line(0xd6b678,1,0,-14,0,21);line(0xd6b678,1,-11,1,11,1);
   box($g,-15,19,30,6);
   for my $k (-2..2){ov(blend(0xc92347,0xff982e,rr($k+$j*11)),$k*5,19+4*sin($k),3.9)}
   end();
  }
 }
 end();
}
sub port {
 sky(0x219dbe,0x7fd8db,0xf0dfa9,0xffc57d);
 for my $j(1..21){
  cloud(1881*rr($j+42)-81,401*rr($j+14),98+rr($j)*196,21+rr($j+93)*54,0x7cbeca,0xfff5d7,.86,$j);
 }
 mountain(vgrad(192,549,0x709b96,0xc8d5aa),446,252,913,.74);
 for my $k(0..4){
  for my $j(-1..34){
   my $x=$j*53+rand(47);my $s=.28+rand(.31)+.074*$k;
   my $y=401+44*$k+rand(118)-.000275*($x-868)**2;
   house($x,$y,$s,$j+581*$k);
  }
 }
 glow(0xffeebd,.41,733,442,1043,309);
 box(vgrad(579,860,0x53b8ba,0x167985,0x176787),0,579,1600,370);
 for my $i(0..10){
  at($i*181-66,606);
  path(vgrad(-43,157,0xffd597,0x963636,0x4a283b),'M0 -54 L184 -54 184 169 154 169 154 62 C136 -34 29 -21 23 68 L23 166 -2 166Z');
  for(-63,-53,-42){box(0xba6147,-2,$_,184,8);box(0xffdf9e,-2,$_,184,3)}
  draw(0xf4af6b,6.7,'M15 142 L15 49 C34 -32 142 -42 163 56 L163 152');
  for(-1,1){box(0x246986,$_ *81+78,-96,8,33)}
  box(0x1f4c5f,-2,-86,183,4);
  end();
 }
 for my $i(1..70){
  my $x=rand 1600;my $y=575+rand(8);my $s=rand(.53)+.68;
  at($x,$y,0,$s);
  my $c=pick(0x482840,0x93383e,0x153f56);
  ov($c,0,-37,3.9);
  form($c,0,-33,-9,-29,-6,-10,-8,-3,5,0,11,-12,0,-33);
  line($c,2,-3,-9,-4,0);line($c,2,1,-8,4,0);
  end();
 }
 for(0..533){
  my $x=rand 1600;my $y=677+rand(165);
  ov(a(0xfde79e,.57*rr($_)),$x,$y,1.7+rr(73*$_)*21,.4+rr(8*$_)*1.6);
 }
 # Flags frame the upper corners without hiding the wings.
 for my $k(-1,1){
  at(800+837*$k,68,0,-$k,1);
  my @line;for(0..110){my $u=$_*5;push @line,$u,32*sin($u*.0091)-.069*$u}line(0x804138,2,@line);
  for my $i (1..14){
   my $x=$i*36;my $y=32*sin($x*.0091)-.069*$x;
   my $c=pick(0xee4237,0xffba27,0x206092,0xf5ffde);
   poly($c,$x-13,$y,$x+13,$y-2,$x+2,$y+51);
   line($cream,1,$x-11,$y+6,$x+11,$y+4);
  }
  end();
 }
}
sub roses {
 my ($x,$y,$r,$v,$c)=@_;
 at($x,$y,$v,$r*.01);
 for my $j(0..7){
  at(0,0,TAU*$j/8);
  path(vgrad(-92,2,$c,blend($c,$gold,.28),$gold),'M0 4 C-13 -22 -52 -91 0 -97 Q41 -95 0 4');
  draw(a(0x863738,.48),1.7,'M0 -5 Q-11 -69 0 -77');
  end();
 }
 jewel(0,0,16,0xffbd45,0xb1442d,$cream);
 end();
}
sub teapot {
 my $t=shift;
 # Folded brass wings catch sunlight above the handle.
 for my $k(0..2){
  my $f=.71+.35*sin($t*44+$k*.47);
  at(-141,-61,.193+$k*.265+.22*sin(43*$t),.71+.031*$k,.79*$f);
  my $h='M-20 14 Q-104 -78 -301 -43 C-377 -28 -352 21 -285 32 Q-135 49 0 22Z';
  path(lg(-166,-51,-187,23,a(0xfff9c2,.93),a(0xffe6bb,.74),a(0xce9d4e,.54)),$h);
  draw(0xae5e29,4.5,$h);
  for my $j (0..13){
   my $u=$j/13;my $x=-284+193*$u;
   bez(0xb7692e,1.2,$x-12,-43+33*$u,$x+26,2,$x+38,11,$x+50,31-4*$u);
  }
  draw(0xf5bc4c,4,'M-5 2 Q-162 16 -339 -16');
  end();
 }
 for my $j(0..3){
  my $u=$j/3;
  bez((0x713026,0xf9bd51,0x974823,0xffe499)[$j],39-$j*9,-159,-78,-377,-247,-375,6,-188,61);
 }
 my $spout='M121 12 Q257 -30 315 -118 C354 -172 373 -142 420 -152 Q412 -119 379 -108 C332 -108 321 65 193 102Z';
 path(lg(225,-93,334,48,0x416888,0xfaf1c1,0xffefbd,0xc6965d,0x735333),$spout);
 draw($gold,3.8,$spout);
 draw($cobalt,7,'M187 26 Q264 -1 320 -94 Q338 -128 384 -126 M206 58 Q290 25 345 -99');
 ov(0x522334,390,-143,31,8,-.31);ring($gold,5.7,390,-145,33,8,-.31);
 for my $j (1..13){
  ov($gold,256+6*$j,-1-$j*6.7,3.2,6.7,-.49);
 }
 my $body='M-137 -118 C-219 -83 -257 -21 -231 54 Q-212 141 -121 165 Q-3 197 139 164 C236 128 265 36 215 -51 Q181 -106 137 -118Z';
 path(rg(91,-69,333,0x56bdd1,0x1d7faf,0x164688,0x0a2051,0x19233b),$body);
 cut($body);
 for my $j(0..7){
  my $y=-109+$j*36;
  bez(a($cream,.34),1.1,-245,$y, -167,$y+34,151,$y+41,243,$y);
 }
 for my $k(-1,1){
  at(0,0,0,$k,1);
  draw($gold,3.8,'M0 115 C68 99 57 19 110 32 C185 46 176 -31 131 -31 Q111 -31 107 -9 M135 66 Q222 46 219 -65 M72 103 Q136 151 235 46');
  for my $j(0..16){
   my $u=$j/16;
   my $x=64+137*$u;my $y=118-40*$u*$u;
   blade($cream,$x,$y,-1.41+sin(17*$u),11+28*rr($j),6,4);
  }
  roses(181,33,39,.27,$cream);
  roses(100,-7,26,-.45,0xff9a45);
  roses(94,76,17,.4,$cream);
  end();
 }
 for my $j(0..71){my $p=TAU*$j/72;my $r=73+3.9*sin(14*$p);ov($gold,cos($p)*$r,42+sin($p)*$r,2.4)}
 ring(0xedac41,5,0,42,65);ring($cream,1.4,0,42,56);roses(0,42,51,.7,0xffeb9d);
 glow(0xffe694,.38,111,-51,113,67,-.14);
 ov(a(0xfffced,.46),138,-64,53,13,.28);
 for my $y(-94,-83,108,123,131){
  bez($gold,4.2,-238,$y-16,-159,$y+23,151,$y+23,240,$y-16);
 }
 end();
 draw(0x915026,2.7,$body);
 for my $j(-1,1){
  my $y=167*$j;
  ov(metal(-149,158),0,$j<0?-119:169,154,16);
  ring(0xfde996,2,0,$j<0?-122:169,152,11);
 }
 path(lg(-63,-188,38,-115,0x236d8c,0x769da7,0x143c76,0x152558),'M-149 -129 Q-118 -179 -3 -177 Q135 -176 149 -129Z');
 draw($gold,4,'M-149 -129 Q-118 -179 -3 -177 Q135 -176 149 -129 M-121 -141 Q0 -103 121 -141');
 for(-8..8){jewel($_*14,-151+5*cos($_*.32),3.8,$gold)}
 jewel(0,-188,21,0xe7a749,0x73302c,$cream);
 jewel(-185,-64,31,0xf1be51);
}
sub cup {
 my $t=shift;
 ov(a(0x5d2038,.79),1174,818,261,59);
 ov(lg(1013,778,1241,841,0xfff1c9,0xe5b375,0xffdf95),1144,792,323,57);
 ring($gold,9,1144,792,319,57);ring($cobalt,4,1144,794,296,44);
 bez(0x9b582b,34,1280,642,1527,519,1491,735,1330,733);
 bez(0xffd68e,25,1280,641,1527,523,1491,735,1331,733);
 path(lg(948,630,1334,602,0xb06a47,0xedd5a2,0xfff7d4,0xf7c98c,0x985539),'M918 594 Q951 805 1142 801 Q1326 808 1356 594Z');
 for my $y(618,634,726,741){
  my $w=$y<688?214:158;
  bez($y%2?$gold:$cobalt,6,1137-$w,$y,1113-$w*.36,$y+34,1178+$w*.36,$y+36,1137+$w,$y);
 }
 for(-3..3){
  roses(1139+$_*53,699-2.4*$_**2,25-1.6*abs($_),.6*$_,0x114880);
 }
 ov(vgrad(543,641,0xb75022,0xffc66c,0xfff2cc),1137,594,220,40);
 ov(rg(1195,597,189,0xf6a832,0xc35d21,0x7b2b1e),1137,599,202,28);
 ring(metal(934,1353),6.1,1137,594,220,40);
}
sub paint {
 my $t=shift;
 unless(_cache(0)){srand(489);port();_cache(0,1)}
 for my $i(0..41){
  my $u=rr(57*$i);my $q=rr(73*$i);
  my $x=1606*frac(rr(41*$i)+.088*sign($q-.5)*$t)-3;
  my $y=583+sin($t*29+$i)*.7;
  my $p=blend(0x2f1d32,0xa52e24,$u);
  ov($p,$x,$y-28,3.2);ov($p,$x,$y-15,4,10);
  line($p,1.9,$x,$y-8,$x+3.8*sin(27*$t+$i),$y-1);
  line($p,1.9,$x,$y-8,$x-3.8*sin(27*$t+$i),$y-1);
  if($i%4==0){line($p,.8,$x+4,$y-18,$x+5,$y-34);ov(blend(0xb8372e,0xffca54,$u),$x+5,$y-35,12,5)}
 }
 my $tilt=smooth(.066,.34,$t)*smooth(.9,.69,$t);
 my $pour=smooth(.359,.44,$t)*smooth(.744,.66,$t);
 my $x=552+57*sin(3*$t);my $y=347+19*sin(10*$t)+41*$tilt;
 my $rot=.031+.374*$tilt+.021*sin(12*$t);
 my $s=1.12;
 my $px=$x+$s*(413*cos($rot)+141*sin($rot));my $py=$y+$s*(413*sin($rot)-141*cos($rot));
 box(vgrad(733,932,0xc7673f,0x783135),0,742,1600,180);
 for(0..21){line(0x813121,3.4,71*$_+65,742,88*$_-69,911)}
 for my $j(0..371){
  my $x=1623*rr($j*47);my $y=742+161*rr($j*19);
  ov(a(0x5f1d1b,.24*rr($j)),$x,$y,1.3+63*rr(61*$j),.9);
 }
 glow(0x4f1c26,.67,$x+72,805,482,62);
 glow(0x712024,.83,1164,834,499,71);
 # Almond biscuits and loose mint make the neighbouring scale tangible.
 for my $i (0..4){
  my $x=78+67*$i;my $y=799+65*rr($i+5);my $q=-.16+.46*rr($i);
  at($x,$y,$q);
  ov(a(0x62191e,.64),4,14,93,33);
  ov(vgrad(-22,41,0xb3461d,0xf9b446,0xc65f25),0,2,91,36);
  ov(rg(-24,-25,118,0xffeb9e,0xe88f36,0xb54923),0,-14,89,34);
  ring(a(0xffde69,.78),1.4,0,-14,79,28);
  for my $j(0..60){
   my $a=$j*TAU/60;my $u=rr($j+71*$i);
   ov(a(0x793318,.62),77*cos($a)*$u,-13+25*sin($a)*$u,1.4+$u*2.2,.7+$u);
  }
  for my $j (0..2){
   blade(0xffefad,-9,-13,$j*TAU/3,29,5.6,1.9);
  }
  end();
 }
 for my $i (0..6){
  my $r=3.59+3.35*rr($i);
  blade(lg(438,856,536,783,0x275134,0x83b648),477,848,$r,121,32,10);
  line(0xbac557,1.8,477,848,477+108*cos($r),848+108*sin($r));
 }

 at($x,$y,$rot,$s);teapot($t);end();
 cup($t);
 for my $i (1..58){
  my $q=41*$i;my $v=rr($q)-.5;my $u=frac($t*(2.73+rr($q+2))+.27*rr($q+1));
  my $a=($t-.288)*9.09;
  my $j=($t-.701)*9.09;next if $u>$a || $u<$j;
  my $te=$t-.11*$u;
  my $ang=.031+.374*smooth(.066,.34,$te)*smooth(.90,.69,$te)+.021*sin(12*$te);
  my $x0=552+57*sin(3*$te)+$s*(413*cos($ang)+141*sin($ang));
  my $y0=347+19*sin(10*$te)+41*smooth(.066,.34,$te)*smooth(.9,.69,$te)+$s*(413*sin($ang)-141*cos($ang));
  my $x=$x0+93*$u+29*$v;my $y=lerp($y0,597,$u*$u);
  my $c=blend(0xb4430d,0xffdf57,rr($q+9));
  line(a($c,.81),3.2,$x,$y,$x+9,$y+min(44*$u,602-$y));
 }
 if($pour>.006){
  for my $i(0..13){
   my $q=19*$i;my $v=rr($q);
   my $x=$px+31*($v-.5);my $d=$px+87+34*($v-.5);
   bez(a(blend(0xbc4a1a,0xffd931,.78*$v),$pour),5.1,$x,$py,$x+52,$py+26,$d-8,502,$d,598);
  }
 }
 for my $i(0..88){
  my $q=37*$i;my $u=frac($t*4+rr($q+1));
  my $x=$px+97+(rr($q)-.5)*213*$u;my $y=597-221*$u*(1-$u)*rr($q+4);
  ov(a(0xffde69,$pour*(1-$u)),$x,$y,1.3+2.8*rr($q+3));
 }
 shine(0xffd765,.57*$pour,$px+96,569,131,169);
 # Blooming tea.
 for my $i(0..14){
  my $q=$i*47;my $u=smooth(.48+.24*rr($q),.91+.08*rr($q+8),$t);next if $u<.002;
  my $x=1169+239*(rr($q+1)-.5);
  my $v=sin(9*$t+$i);my $dx=(112*rr($q+2)-51+23*$v)*$u;
  my $h=$u*(126+193*rr($q+3));
  bez(0x256551,4,$x,598,$x,537,$x+$dx,601-$h*.71,$x+$dx,597-$h);
  blade(0x3a9c67,$x+$dx*.69,588-$h*.47,-.47-1.94*($i%2),86*$u,19*$u,12);
  roses($x+$dx,597-$h,58*$u*rr($q+2)+22*$u,.61*$i+.2*$v,blend(0xff9a13,0xd90b3b,rr($q+9)));
 }
 for my $i (1..69){
  my $u=frac(rr($i)+$t*.8);
  my $x=1137+105*sin(67*$i)+72*sin(3*$u+11*$t);
  glow(0xffe9a6,.13*sin($u*PI),$x,587-226*$u,21+41*$u,67);
 }
 birdflight(83+423*$t,187-88*$t,9,20,$t,367,0xfff4cb);
 motes($t,91,818,0xffdf65,2.7,223,-291,.88,0);
 return (.61,.94,.52,.31,.38);
}
1;
