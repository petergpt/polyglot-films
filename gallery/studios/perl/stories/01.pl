use v5.32;
use strict;
use warnings;
# The Last Unlit Lantern. A continuous cylindrical scale field swims about a
# travelling spine. The flame between the jaws follows the jaw opening.
sub pagoda {
 my ($x,$y,$s,$n,$base,$c,$lights)=@_;
 at($x,$y,0,$s); my $amber=0xffb250;
 for my $i(0..$n-1){
  my $r=1-$i*.081;
  at(0,-$i*57,0,$r,1);
  box(hgrad(-74,72,$base,$c,$base),-75,-55,150,55);
  for my $j(-5..5){
   my $f=rr($i*32+$j);
   box(blend($base,$amber,$f>.18?$lights*(.4+.6*$f):.12),$j*12-4,-40,8,28);
   line($c,1,$j*12,-40,$j*12,-12);
  }
  for(-39,-27,-18,-11,-6,-2){box($base,-79,$_,158,1.7)}
  for(-86,-66,-36,0,36,66,86){box($base,$_-2,-49,4,49);box(a($amber,.37*$lights),$_,-46,1.1,42)}
  path($base,'M-131 -80 Q-105 -54 -40 -83 L0 -112 40 -83 Q105 -54 131 -80 L112 -57 Q90 -48 0 -46 Q-90 -48 -112 -57Z');
  for my $j(-24..24){
   my $x=$j*5;my $f=abs($j)/24;
   bez(a($c,.88),1.6,$x*.56,-110+40*sqrt($f),$x*.73,-80+20*$f,$x*.89,-53,$x,-51-$f**3*16);
  }
  draw(a($amber,.69*$lights),1.5,'M-131 -80 Q-105 -54 -40 -83 L0 -112 40 -83 Q105 -54 131 -80 M-120 -61 Q0 -42 120 -61');
  for my $k(-1,1){
   line($base,1.3,$k*115,-61,$k*115,-36);
   ov(0xef5041,$k*115,-37,3,4);
   glow($amber,.42*$lights,$k*115,-37,13);
   line($base,1,$k*115,-33,$k*115,-24);
  }
  end();
 }
 my $peak=-$n*57-47; line($base,3,0,$peak,0,$peak-56);
 for(0..4){ov($base,0,$peak-8*$_,9-$_,3)}
 jewel(0,$peak-55,3.2,$amber);
 end();
}
sub lantern {
 my ($x,$y,$s,$q,$brightness)=@_;
 return if $s<.015;
 my $c=0xff8425;
 at($x,$y,.08*sin($q),$s);
 glow($c,.82*$brightness,0,3,91);
 ov(rg(-2,8,39,0xfff5b0,0xffb638,0xf3551f,0x8b1b26),0,0,27,32);
 if ($s>.18) {
  for my $a (-2..2){
   bez(a(0x702029,.48),.9,$a*6,-28,$a*15,-14,$a*15,14,$a*6,28);
  }
  for my $k(-1,1){
   box(0x661e23,-13,$k*27-3,26,7);box(0xffcb65,-13,$k*27,26,1.4);
  }
  bez(0xb43232,2.4,0,30,0,39,-5,44,-5+6*sin($q),52);
  ov(0xffe672,0,34,2.6); line(0xfe6133,1,-3,48,-5+6*sin($q),60);
  draw(a(0xffde84,.88),1.5,'M-10 0 L0 -12 10 0 0 12 Z');
 }
 shine(0xffcc4b,.55*$brightness,0,2,29);
 end();
}
sub eve {
 sky(0x172044,0x5d3974,0xcb5963,0xffad67,0xa53d54);
 heavens(1577,2,0xffebc0,431,.89);
 disc(1185,283,166,0xfff2c1,0xffbb63,0xff7750,1);
 for my $i (1..17) {
  my $y=rng(35,492);my $x=rng(-60,1750);
  cloud($x,$y,rng(99,580),rng(16,89),blend(0x4d3065,0xf05456,$y/530),0xffcf80,.8,$i);
 }
 for(1..320){
  my $x=rng(-50,1600); my $y=rng(74,555);
  my $v=exp(-(($x-1185)/353)**2);
  ov(a(0xffbf80,.07+.2*$v),$x,$y,rng(7,130),rng(.3,2.2),-.04);
 }
 mountain(vgrad(287,620,0x6b3869,0xe57466),506,343,7,.88);
 mountain(vgrad(340,630,0x643260,0xc06060),541,283,18,.49);
 for my $j(1..17){ cloud(rand(1650),rng(436,625),rng(150,430),rng(16,47),0xc05063,0xffce8a,.84,$j+72); }
 mountain(vgrad(413,735,0x403058,0xa44054),591,250,21,.72);
 pagoda(1330,670,.45,3,0x4e2947,0x9b4c55,.7);
 pagoda(317,651,.27,4,0x4d2850,0x844257,.67);
 mountain(vgrad(540,859,0x39204b,0x743752),662,164,4,.83);
 for(0..222){
  my $x=rand(1600); my $y=rng(656,846)+36*sin($x*.014);
  my $s=rng(.16,.56);
  box(0x51203d,$x-27*$s,$y-35*$s,54*$s,48*$s);
  poly(0x321c3d,$x-40*$s,$y-26*$s,$x,$y-59*$s,$x+40*$s,$y-26*$s);
  for(0..2){ box(a(0xffb343,rand()),$x+($_-1)*14*$s-3*$s,$y-22*$s,6*$s,12*$s) }
 }
 pagoda(1502,830,.69,5,0x271735,0x693344,.98);
 pagoda(113,786,.56,3,0x261835,0x592942,.8);
 mountain(vgrad(562,900,0x411538,0x120f29),812,167,7,.98);
 for(0..74){
  my $x=rng(-120,1580); my $y=rng(821,1010);my $s=rng(.44,1.48);
  pagoda($x,$y,$s,1,0x191128,0x512039,.71);
 }
 glow(0xff4214,.32,888,866,770,126);
}
sub spine {
 my ($u,$t)=@_;
 my $z= .66+.27*sin($t*3.61-$u*.0019-.55)+$t*.51;
 my $x=438+836*$t+29*sin($t*3.14)-$u;
 my $y=420-96*cos(5.8*$t-.23-$u*.0058)+65*sin(.008*$u-4.8*$t)-91*sin($u*.0017)-102*$t;
 my $der= .5568*sin(5.8*$t-.23-$u*.0058)-.52*cos(.008*$u-4.8*$t)+.1547*cos($u*.0017);
 my $r=($z+.24)*(57+10*cos(.009*$u+2))*clamp(1.54-$u/1270);
 return ($x,$y,atan2($der,1),$r,$z);
}
sub body {
 my $t=shift;
 my(@top,@bot);
 for(my $u=1596;$u>=0;$u-=12){
  my ($x,$y,$a,$r,$z)=spine($u,$t);
  next if $x < -240;
  my ($n,$m)=(-sin($a),cos($a));
  push @top,$x-$r*$n,$y-$r*$m;
  unshift @bot,$x+$r*$n,$y+$r*$m;
  at($x,$y,$a,$r/60);
  my $b=.71+.19*sin($u*1.3)+.12*sin($u*.031-19*$t);
  my $c=0xfe8f33;
  form(lg(-17,-55,-40,-109,0x811537,$c,0xffea8f),-17,-39,-28,-75,-58,-76,-59,-69-$b*61,-44,-90,10,-77,19,-40);
  fibre(0xffca52,2.9,3,-58,-13,-72,-46,-80,-59,-69-$b*61);
  end();
 }
 poly(0x4c1743,@top,@bot);
 for(my $u=1596;$u>=0;$u-=12){
  my ($x,$y,$a,$r,$z)=spine($u,$t);
  next if $x < -210;
  at($x,$y,$a);
  my $s=$r/60;
  box(vgrad(-$r,$r,0xffcc69,0x35afbb,0x075671,0x142c50,0xffc769),-10,-$r,22,$r*2);
  _transform(0,0,0,1,$s);
  my $gleam=.25+.75*(.5+.5*cos($u*.013+$t*9))**3;
  form(vgrad(24,58,0x70434b,0xf3994b,0xffdb7e),11,29,-1,23,-29,36,-23,40,-17,45,-2,56,12,60);
  bez(0x5a2638,1.5,-17,39,-12,52,-4,50,10,58);
  for my $k(-4..3){
   my $a=$k*.32-.16+.12*sin($u*.0051-$t*4);
   my $v=53*sin($a);my $h=10.2*cos($a)+1.8;
   my $g=.65+.34*rr(36*$u+$k); my $flash=$gleam*($k<1?.42:.22)*$g;
   my $c=blend(0x062540,0x28c4b8,(.86-.22*$k)*$g);
   $c=blend($c,0xf8cf79,$flash);
   my $d=blend(0x0a344a,0xffbc54,.48+.22*cos(.03*$u)+.21*$g);
   my $q=($k%2==0?0:-6);
   at($q,$v,0,1,$h/10);
   path($d,'M15 -8 Q-8 -14 -18 0 Q-8 15 15 8Z');
   path($c,'M16 -7 Q-7 -11 -15 0 Q-7 13 16 7Z');
   draw(a(0xfaf3bc,.32*$g),1,'M-10 -1 Q-4 -6 7 -5');
   end();
  }
  end();
 }
}
sub face {
 my ($t,$fire)=@_; my $q=$t*16;
 my $dark=0x2a1231; my $c=0xe43d22;
 for my $k(0,1){
  at(18-$k*28,-61+.7*$k,.13*$k,.82+$k*.23);
  my $horn='M-4 4 Q-4 -42 -53 -59 C-74 -67 -119 -77 -156 -121 Q-134 -77 -100 -65 Q-134 -61 -164 -78 Q-145 -51 -109 -49 Q-82 -50 -58 -34 Q-82 -34 -112 -52 C-90 -26 -68 -21 -56 -20 Q-14 -11 -25 14Z';
  path($dark,$horn);
  path(lg(-91,-109,-120,-43,0xffdf8e,0xffbc4e,0x994630),$horn);
  draw(0xffe397,2.5,'M-6 -7 Q-25 -50 -59 -57 Q-134 -83 -156 -121 M-101 -65 Q-136 -62 -161 -77');
  for(1..14){my $v=$_/14;my $x=-13-78*$v**1.68;my $y=-7-48*$v;bez(a(0x97402c,.53),1.3,$x-14,$y+3,$x-8,$y-8,$x-4,$y-9,$x+6,$y-13)}
  end();
 }
 # A wind-torn mane built in three overlapping curtains.
 for my $layer(0..2){
  for my $i(0..22){
   my $a=$i/22;my $z=rr($i+512*$layer);my $v=-57+111*$a;
   my $length=109+118*$z-$layer*42;
   my $j=$i*.7+4*$layer;
   my $ey=$v+($a-.48)*148+22*sin($q-$i*.44)+18*sin(2*$q-$i*.19);
   my $x=15-$a*23;my $w=10+16*$z;
   my $r=$x-$length;
   my $d=$v+($ey-$v)*.95+32*sin($q-$a*PI*3);
   my $b=$v+sin($j+2)*34;
   form(lg(-31,$v,$r,$ey,0x3a1030,blend(0xbd132d,0xeb5424,$z),blend(0xff5d24,0xffdc56,$z)),$x,$v-$w,-53,$b-$w,$r+66,$d-12,$r,$ey,$r+51,$d+14,-62,$b+$w,$x,$v+$w);
   fibre(a(0xffdf81,.84),2.7,-11,$v,-55,$b-$w,$r+68,$d-12,$r,$ey);
   for my $f(1..6){ my $v2=rr($f+9*$i); my $cl=blend(0xffdd68,0x931337,$v2); my $dw=2*$v2-1;
    fibre(a($cl,.68),.72+1.8*$v2,$x,$v+$w*$dw,-53,$b+$w*$dw,$r+66,$d+12*$dw,$r,$ey);
   }
  }
 }
 # Ear, cranial plate, gold edge and jaw gap.
 path(lg(-33,-42,-117,-89,0x984529,0xe6a54d,0xffe494),'M8 -45 Q-33 -88 -127 -84 Q-89 -76 -74 -51 Q-40 -13 8 -33Z');
 path(0x8a233a,'M-17 -49 Q-58 -74 -98 -77 Q-68 -70 -57 -52 Q-44 -34 -17 -49');
 path($dark,'M-49 -35 C-33 -77 24 -78 64 -45 L94 -8 Q136 -29 150 -6 L135 22 Q113 73 67 73 L26 55 Q-39 76 -65 6Z');
 my $drop=14+44*$fire+4*sin($q*.55);
 form(0x421128,41,13,71,17,101,8,145,17,114,18+$drop,95,31+$drop*.68,49,51);
 form(lg(70,26,105,51,0x731132,0xcc4241),45,21,70,45,104,29+$drop*.3,144,28+$drop*.4,119,30+$drop*.95,68,43+$drop*.33,45,21);
 at(37,29,.025+$drop*.007);
 form(vgrad(-9,34,0x54142c,0xc05139,0xfaaf5f),-16,8,25,-5,74,-8,111,-8,101,27,64,42,-16,23);
 draw(0xffbf55,4,'M4 27 Q85 45 110 -3');
 form(0x870e2d,4,6,58,12,94,-9,110,-5,88,13,65,19,4,6);
 for(1..8){my $x=18+$_*9;my $y=14-$_;poly(0xffdd8e,$x,$y,$x+7,$y-9-rr($_)*4,$x+8,$y+2)}
 for(1..22){my $u=rr($_+1);my $x=8+$u*72;my $y=32-8*$u;fibre(blend(0xf07f35,0xffcf79,$u),5,$x,$y-4,$x-30,$y+17,$x-39,$y+29*sin($q+$u*3),$x-91,$y+35+21*sin($q+5*$u))}
 end();
 path(lg(-22,-62,10,68,0x76ded5,0x167e90,0x0b3654,0x23173c),'M-56 -28 C-32 -75 25 -71 62 -42 L91 -7 Q128 -33 156 -5 L140 17 Q98 15 70 35 Q31 28 10 54 Q-44 49 -60 7 Q-75 -5 -56 -28');
 path(lg(-5,14,-76,37,0x00a7ad,0xf29f44),'M25 7 Q-13 -15 -102 34 Q-69 29 -39 33 Q-78 41 -92 69 Q-54 45 -19 50 Q3 47 25 7');
 draw(0xffc451,2.6,'M-53 -31 C-30 -74 26 -73 62 -42 L91 -7 Q128 -33 156 -5 L140 17 Q98 15 70 35');
 for(0..8){ my $x=70+8*$_;my $y=27-1.6*$_;poly(0xffe596,$x,$y-3,$x-5,$y+10+11*rr($_),$x+8,$y-3) }
 path(lg(92,-18,110,24,0xf5ca68,0xdf6638,0xa41f1f),'M52 22 Q78 -8 107 -18 Q154 -32 154 2 Q152 22 132 21 Q116 13 71 34Z');
 path(0x421633,'M124 6 C116 -9 137 -16 143 -4 Q129 -10 124 6');
 draw(0xffc35b,3,'M58 30 Q94 6 118 15 Q148 30 157 3');
 for my $j(0..12){ my $x=-41+rr($j)*47;my $y=-30+rr(41+$j)*36;
  bez(a(0xffc15b,.7),1.25,$x,$y,$x-3,$y+4,$x,$y+7,$x+8,$y+10);}
 for my $i(0..19){
  my $q=$i/20;
  fibre(a(0xffc862,.15+.33*rr($i)),1.5,20-17*$q,7+$q*22,-18,$q*9+8,-61,$q*38+9,-95+31*$q,33+29*$q);
 }
 for my $i(0..10){my $f=$i/10;my $x=96+27*$f;ov(a(0xffcd76,rr($i+16)*.42),$x,-7+rr($i+2)*13,1.4,.75,-.31)}
 # Eye and eyebrows.
 path($dark,'M-22 -35 Q25 -38 54 -15 Q21 21 -3 -19Z');
 path(0xffb832,'M-1 -28 Q23 -31 45 -15 Q18 6 -1 -28');
 jewel(26,-18,10.6,0xffac10,0x9a1704,0xfffdd0); ov(0x200f23,29,-18,3.6,10,-.17);ov(0xffffff,31,-23,2.7);
 path(lg(18,-25,-15,-68,0xee7c29,0xfdd474,0xfff3a9),'M47 -14 Q11 -34 -5 -30 Q-49 -31 -68 -71 Q-52 -54 -25 -53 Q-42 -62 -44 -82 Q-25 -60 -1 -56 Q26 -51 47 -14');
 draw(0xffdd6c,2.8,'M-7 -7 Q24 17 50 -10 M-17 18 Q24 2 51 16');
 for(1..11){
  my $v=rr($_+51);
  fibre(a(0xc14e18,.57),.9,45,-15,27,-35-$v*24,-24,-27-$v*41,-51,-64-6*$v);
 }
 shine(0xffc833,.55,23,-16,37);
 # Uninterrupted sinuous whiskers.
 for my $j(-1,1){
  my @xy;
  for(0..90){
   my $u=$_/90;
   push @xy,125-363*$u+49*sin($u*5.34),2+$u*(34*sin($u*10-$q*.79))+126*sin($u*4.1)*$j+26*sin(10*$u+.8*$q)*sqrt($u);
  }
  line(0x8f4028,4.5,@xy);line(0xffdb7b,2.4,@xy);
 }
 glow(0xff661e,.82*$fire,141,29,108,59);
}
sub paint {
 my $t=shift;
 unless(_cache(0)){srand(597);eve();_cache(0,1)}
 my $blow=smooth(.23,.38,$t)*smooth(.72,.53,$t);
 for my $j(1..207){
  my $q=325*$j;
  my $z=rr($q);my $x=1680*rr($q+1)-20-113*$t*$z+26*sin(4*$t+$q);
  my $y=920*frac(rr($q+3)-$t*(.08+.28*$z));
  lantern($x,$y,.037+.19*$z,3*$t+$q,1);
 }
 body($t);
 my ($x,$y,$a,$r,$z)=spine(0,$t);
 my $scale=1.04*$z+.43;
 $a=.53*$a-.04-.16*$blow;
 at($x,$y,$a,$scale); face($t,$blow);end();
 # The exhalation lights one paper lantern, sending it skyward.
 my $fx=$x+$scale*(132*cos($a)-43*sin($a));my $fy=$y+$scale*(132*sin($a)+43*cos($a));
 my $p=smooth(.43,.95,$t);
 my $tx=1434+64*$p+22*sin($t*7);my $ty=601-140*$t-344*$p;
 my $f=smooth(.26,.43,$t);
 if($blow>0){
  for my $j(0..12){
   my (@q,$p);
   for my $k (0..40){
    my $u=$k/40*$f;
    my $w=lerp($fy,$ty,$u)-72*sin($u*PI)+18*sin(10*$u-22*$t+rr($j+2)*5)+16*sin(14*$u+$t*21)*$u;
    push @q,lerp($fx-31,$tx,$u),$w;
   }
   line(a(0xff5713,.44*$blow),14+9*rr($j+2),@q);line(a(0xffca36,.76*$blow),4*rr($j)+2,@q);
   line(a(0xfff1a3,.88*$blow),.8+rr($j+2),@q);
  }
  for(1..205){
   my $q=$_*53;my $u=frac(rr($q)+$t*3.65)*$f;
   my $v=lerp($fx,$tx,$u)+sin(17*$u-$t*19)*12*$u;
   my $w=lerp($fy,$ty,$u)-72*sin($u*PI)+(rr($q+1)-.5)*39+sin(9*$u+$t*21)*14*$u;
   my $r=rr($q+3)*6*$blow+.3;
   glow(0xff6612,.38*$blow,$v,$w,$r*5);
   ov(a(0xffdb57,$blow),$v,$w,$r*1.6,$r*.55,.13);
  }
 }
 my $lit=smooth(.4,.44,$t);
 glow(0xff9929,.94*$lit,$tx,$ty,185);
 lantern($tx,$ty,1.12+.53*$lit,7*$t,.02+.98*$lit);
 if($lit<1){
  my $k=1-$lit;
  at($tx,$ty,.08*sin(7*$t),1.12+.53*$lit);
  ov(hgrad(-27,27,a(0x3a1436,.89*$k),a(0x9a2d2a,.84*$k),a(0x481633,.95*$k)),0,0,27,32);
  for my $i (-2..2){ bez(a(0xe79558,.35*$k),.7,$i*6,-28,$i*15,-14,$i*15,14,$i*6,28) }
  draw(a(0xffc560,.74*$k),1.2,'M-10 0 L0 -12 10 0 0 12 Z');
  end();
 }
 for my $i(1..7){
  my $d=bump($t,.45+.002*$i,.059);my $u=$i*TAU/7;
  my $v=172*rr($i+31)*$d;
  fibre(a(0xffeda9,.85*$d),11*$d,$tx,$ty,$tx+18*cos($u),$ty+18*sin($u),$tx+35*cos($u),$ty+35*sin($u),$tx+$v*cos($u),$ty+$v*sin($u));
 }
 shine(0xffbe49,1.3*$blow*$lit,$tx,$ty,131);
 for(1..112){
  my $q=$_*47;
  my $u=($t-.414)*2.21-rr($q+3)*.21;next if $u<0||$u>=1;
  my $a=rr($q)*TAU;my $r=380*rr($q+1)*sqrt($u);
  my $x=1440+cos($a)*$r;my $y=526+sin($a)*$r-112*$u+$u*$u*125;
  spark(0xffde77,1-$u,$x,$y,rr($q+2)*9,.6*$t);
  glow(0xff6421,.66*(1-$u),$x,$y,16);
 }
 for my $j(1..29){
  my $q=384*$j;my $z=rr($q+2);
  my $x=1760*rr($q)-80-178*$t*$z+12*sin($q+8*$t);
  my $y=665+rr($q+4)*534-$t*338*$z+smooth(850,1060,$x)*184;
  lantern($x,$y,.36+$z**3,6*$t+$q,1);
 }
 motes($t,148,7,0xffdf71,2.6,-340,-120,.89,1);
 return (.62,1.24,.64,.49,.49);
}
1;
