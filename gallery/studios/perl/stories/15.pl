use v5.32;
use warnings;
use strict;

# A river lantern sends a single ember up to plant a garden in the air.
my $indigo=0x0e1032;
my $mint=0x77fff0;
my $cream=0xfff4bb;
my $sun=0xffb857;
my $copper=0xef6730;
my $shore=617;

sub night {
 sky(0x060925,0x101b53,0x373067,0xc56886,0x1b3761);
 heavens(2856,27,0x8de4ff,525,.74);
 glow(0x8d307d,.39,816,423,974,358);
 glow(0x317992,.44,1500,437,899,332);
 for my $i(0..74){
  my $x=1820*rr($i+26)-140;
  my $y=467-194*rr(61*$i)-128*bump($x,1401,219);
  cloud($x,$y,33+178*rr($i+7),7+33*rr($i*71),0x182657,0x835a9a,.38,$i);
 }
 for my $i(0..167){
  my $x=rand(1660);my $y=171+51*sin($x*.009)+rand(107);
  my $r=45+93*rand();
  glow(pick(0x0a667c,0x265e80,0x713285),.057,$x,$y,$r*1.4,$r*.45,-.26);
 }
 # A sliver of moon to anchor the first small bloom.
 glow(0x457eb8,.71,198,111,191);
 glow(0xa6d9e3,.44,198,111,92);
 path(vgrad(66,154,0xfffbd3,0xffd398),'M214 62 C156 59 147 137 210 151 C128 159 128 50 214 62Z');
 for my $j(0..14){spark(0xa0f5ff,.75,1600*rr($j+9),301*rr(53*$j),3+7*rr(11*$j),.18)}
 mountain(vgrad(366,598,0x253971,0x342654),444,174,477,.85);
 glow(0x9b7bb8,.38,847,505,1544,154);
 mountain(vgrad(402,618,0x181f52,0x141332),479,162,62,.64);
 for my $j(0..352){
  my $x=rand(1660)-30;
  my $y=479+84*rand()+44*bump($x,831,315);
  my $w=4+34*rr(29*$j);
  my $p=blend(0x27234f,0x15112d,rr($j+18));
  my $u=rr(11*$j);
  box($p,$x,$y,$w,620-$y);
  poly($p,$x-5,$y+1,$x+$w*.5,$y-18*$u,$x+$w+5,$y+1);
  for my $i(0..12) {
   my $q=71*$i+111*$j;
   my $v=$y+4+rand(48);
   my $x1=$x+rand($w);
   ov(a(pick(0xffd896,0xe19875,0xfa6577),rand(.96)),$x1,$v,.67+rand(1.7),1.3+rand(1.4));
  }
 }
 for my $j(0..254){
  my $x=1600*rr($j+13);my $y=520+86*rr($j*93);
  my $z=rr(73*$j);
  glow($sun,.42*$z,$x,$y,23*$z);
  ov(a($cream,.86*$z),$x,$y,3*$z);
 }
 glow(0xf06861,.34,800,607,1241,110);
}
sub lan15 {
 my ($x,$y,$r,$c,$a)=@_;
 $a//=.91;
 glow($c,.71*$a,$x,$y,$r*4);
 ov(vgrad($y-$r,$y+$r,a($c,$a),a(0xffef9b,$a),a($c,$a)),$x,$y,$r*.77,$r);
 if($r>3.8) {
  line(a(0x791f3d,.9),1,$x-$r*.4,$y-$r,$x+$r*.4,$y-$r);
  line(a(0x7d1539,.9),1,$x-$r*.4,$y+$r,$x+$r*.4,$y+$r);
  line(a($sun,.89),.78,$x,$y+$r,$x,$y+$r*1.71);
 }
}
sub tier15 {
 my ($x,$y,$w,$k,$seed,$t)=@_;
 at($x,$y,0,$w/180);
 my $cloth=blend(0x6a2544,0x2c142b,rr($seed));
 box(hgrad(-62,62,0x281330,$cloth,0x963534,0x491631,0x14102d),-62,-11,124,53);
 for my $j(-4..4){
  my $u=$j*13;
  my $col=blend(0xef5240,0xffd35d,.13+.79*rr($seed+36*$j));
  box(vgrad(-7,32,0x551739,$col,$cream),$u-5,-6,10,32);
  line(a(0x4c1931,.87),1.5,$u,-10,$u,30);
  line(a(0x4c1931,.78),1.3,$u-6,10,$u+6,10);
 }
 for my $i(-2..2){
  box(0x301130,28*$i-2,-14,5,47);
  ov(0x711a2f,28*$i,6,4.2,4.7);
 }
 box(0x15112d,-73,29,146,9);
 line(0xcf5c47,2.4,-73,28,73,28);
 for my $j(-10..10){line(0x231432,1.6,7*$j,30,7*$j,18)}
 line(0xff9850,1.9,-73,19,73,19);
 my $roof='M-96 -27 C-56 -10 -29 -39 0 -67 Q39 -15 96 -27 Q84 -4 62 -4 L-62 -4 Q-88 -7 -96 -27Z';
 path(lg(-18,-62,0,-4,0x1a6882,0x11345c,0x121133,0x120d2d),$roof);
 for my $j(-16..16){
  my $u=$j/16;
  my $r=abs($u);
  bez(a(0x5fa7ac,.41),.94,$u*13,-54+13*$r,$u*21,-37,$u*41,-10-9*$r,$u*87,-6-10*$r**3);
 }
 draw(0x12102e,7.5,'M-96 -28 Q-83 -6 -57 -6 L57 -6 Q79 -6 96 -28');
 draw(0xea7747,2.8,'M-96 -30 Q-83 -9 -57 -9 L57 -9 Q79 -9 96 -30');
 for my $j(-1,1){
  at(0,0,0,$j,1);
  bez(0x973452,3.7,-4,-62,42,-22,70,-11,96,-32);
  bez(0xffbb54,1.1,-4,-65,42,-25,70,-14,96,-35);
  blade(0x0e1130,85,-23,-.9,29,4.4,3.6);
  ov($sun,96,-39,2);
  line(0xe28445,1.2,77,-10,77,1);
  lan15(77+1.7*sin($seed+10*$t),5,5.3,0xfe3534);
  end();
 }
 if(!$k){
  poly(0x171333,-8,-56,0,-136,8,-56);
  line(0xf7b452,1.4,0,-127,0,-67);
  for(0..4){ov(0x2f1b32,0,-67-10*$_,14-2*$_,4);ov(0xe49b4e,0,-70-10*$_,11-2*$_,1.5)}
  jewel(0,-126,3.6,$sun);
  glow($sun,.48,0,-126,18);
 }
 end();
}
sub palace15 {
 my ($x,$y,$w,$n,$seed,$t)=@_;
 box(vgrad($y-88,$y,0x241436,0x130f25),$x-$w*.38,$y-71,$w*.76,74);
 my $d=$y-36;
 my @floors;
 for my $i(0..$n-1){
  my $s=$w*(1-$i*.098);
  push @floors,[$x,$d,$s,$n-$i-1,$seed+46*$i,$t];
  $d-=$s*.34;
 }
 tier15(@$_) for @floors;
}
sub citadel {
 my $t=shift;
 for my $s([110,614,157,3],[566,601,143,2],[977,609,137,2],[1526,614,205,3],
  [285,610,191,4],[439,609,129,2],[1141,607,146,4],[1338,593,239,5],
  [1592,626,157,2],[7,625,169,2],[1231,627,139,2],[1442,619,108,2]){
  palace15(@$s,$s->[0]*14,$t);
 }
 for my $i(0..37){
  my $x=51*$i-116;my $y=600+13*rr($i+71);
  next if $x>590&&$x<941;
  tier15($x,$y-19,61+54*rr($i),1,$i*31,$t);
 }
 for my $s(0,1){
  at($s?959:-8,606,0,$s?1.08:1);
  box(0x0d1025,0,-2,656,19);
  line(0x964243,2.2,0,-1,656,-1);
  for my $j(0..49){
   my $x=13*$j;
   box(0x090c21,$x,-13,2.8,14);
   if($j%2){lan15($x,-13,2.8,0xff772f)}
  }
  end();
 }
 my $arc='M451 576 Q796 473 1122 576 L1122 619 1017 619 Q988 558 963 619 L939 619 C908 517 666 517 625 619 L598 619 Q562 558 525 619 L451 619Z';
 path(vgrad(519,614,0x72223f,0x2c1436,0x130f28),$arc);
 draw(0x974141,2,$arc);
 draw(a($sun,.87),2.6,'M452 581 Q796 478 1122 581');
 for my $i(0..55){
  my $u=$i/55;
  my $x=451+$u*669;
  my $y=574-203*$u*(1-$u);
  line(0x190f2d,1.9,$x,$y,$x,$y-13);
  line(0xf08039,.8,$x-1,$y,$x-1,$y-13);
  if($i%2==0){lan15($x,$y-14,3.2,0xfd4328)}
 }
 for my $j(0..46){
  my $u=.81*frac(rr($j+7)+($j%4?.117:-.137)*$t)+.09;
  my $x=451+$u*669;
  my $y=575-203*$u*(1-$u);
  my $h=7+rr($j*17)*7;
  poly(0x150c25,$x-3,$y,$x-1,$y-$h,$x+1,$y-$h,$x+4,$y);
  ov(0x150c25,$x,$y-$h,1.8);
  if($j%6==0){
   line(0x130c26,1,$x+4,$y,$x+4,$y-20);
   lan15($x+5+sin($j+$t*16),$y-23,3.7,0xff392c);
  }
 }
 for my $x(450,1120){
  box(0x1d0e28,$x-13,532,26,86);
  box(0x6a2436,$x-10,533,20,62);
  line(0xf59956,1.6,$x-6,535,$x-6,584);
  box(0x180e24,$x-17,539,34,8);
  lan15($x,523,12,0xe53729);
  poly(0x180b29,$x-22,516,$x,501,$x+22,516);
  ov(0xffb843,$x,501,2.6);
 }
 glow(0xf37056,.27,787,548,460,66);
}
# Analytic flight keeps the tiny trails aligned with their parent sparks,
# even when the whole movie is rendered in a different number of frames.
sub shell15 {
 my ($s,$x,$y,$r,$col,$seed,$kind,$n,$dur)=@_;
 my $w=26*sin($seed*.31);
 my $age=$s;
 return if $age<0||$age>$dur+.17;
 my $g=9+rr(9*$seed)*6;
 my $size=1-exp(-2.3*$age);
 my $flash=exp(-5*$age);
 my $fade=1-smooth(.21*$dur,$dur,$age);
 my $c=blend($col,0xfff5b6,.3);
 shine($col,.59*$fade,$x+$w*$age*.3,$y+$g*$age*$age,$r*(.85+.74*$size));
 shine($c,.83*$flash,$x,$y,$r*.86);
 glow(0xfff4c2,.86*$flash,$x,$y,$r*.36);
 spark(0xfff9db,.93*$flash,$x,$y,$r*.8,0,.39);
 _mode(2);
 for my $i(0..$n-1){
  my $q=149*$seed+107*$i;
  my $v=rr($q);
  my $e=$age-.137*rr($q+5);
  next if $e<=0;
  my $lifetime=$dur*(.68+.32*rr($q+9));
  next if $e>$lifetime;
  my $a=$e/$lifetime;
  my $alpha=clamp((1-$a)*2.2);
  my ($vx,$vy,$tone);
  if($kind>0){
   # Each colour shell draws a whorl of individual pointed petals.
   my $j=$i%$kind;
   my $angle=TAU*$j/$kind+.34*$seed;
   my $p=2*$v-1;
   my $u=1-.78*abs($p)**1.69+.041*(rr($q+1)-.5);
   my $d=PI/$kind*(.52*sin($p*PI)+.09*rr($q+2)-.045);
   $vx=($u*cos($angle)-$d*sin($angle))*$r;
   $vy=($u*sin($angle)+$d*cos($angle))*$r;
   $tone=blend($col,0xffebb2,(1-$u)*.65+rr($q+4)*.23);
  }else {
   # A round shell contains stars moving in depth and a bright far rim.
   my $angle=TAU*($i+.83*rr($q+1))/$n;
   my $h=sqrt(1-$v*$v)*(.85+.29*rr($q+2));
   $vx=$r*$h*cos($angle);$vy=$r*$h*sin($angle);
   $tone=blend($col,0xffeaa9,.46*rr($q+4));
  }
  my $u=1-exp(-2.35*$e);
  my $gx=$w*(.39+.11*rr($q+8));
  my $gy=$g*(.82+.31*rr($q+18));
  my $px=$x+$gx*$e+$u*$vx;
  my $py=$y+$gy*$e*$e+$u*$vy;
  my $h=max($e-.187-.42*rr($q+3)-.18*max(0,$e-.85),0);
  my $h1=$h+.49*($e-$h);
  my $d=1-exp(-2.35*$h);my $d1=1-exp(-2.35*$h1);
  my $tx=$x+$gx*$h+$vx*$d;
  my $ty=$y+$gy*$h*$h+$vy*$d;
  my $ux=$x+$gx*$h1+$vx*$d1;
  my $uy=$y+$gy*$h1*$h1+$vy*$d1;
  my $thick=.43+rr($q+6)**2*1.43;
  my $glitter=.64+.36*sin($q+$e*(9+11*rr($q+16)));
  my $f=$alpha*$glitter*(1-.53*exp(-4.1*$e));
  my $head=blend($tone,0xfff8bd,.57);
  line(a($col,.17*$f),$thick*2.3,$px,$py,$ux,$uy,$tx,$ty);
  line(a($tone,.83*$f),$thick,$px,$py,$ux,$uy);
  line(a($tone,.36*$f),$thick*.81,$ux,$uy,$tx,$ty);
  if($i%3==0){
   my $z=rr($q+12);
   my $dx=lerp($px,$tx,$z)+($v-.5)*4;
   my $dy=lerp($py,$ty,$z)+$z*$e*7;
   ov(a($head,.82*$f),$dx,$dy,$thick*.89);
  }
  if($i%5==0){spark($head,$f,$px,$py,$thick*(3+4*rr($q+14)),.19)}
  glow($col,.78*$f,$px,$py,$thick*(6+3*$u));
  ov(a($head,$f),$px,$py,$thick*(.71+.61*$u));
 }
 _mode(0);
}
sub launch15 {
 my ($s,$x,$y,$r,$col,$seed)=@_;
 my $d=.85+.36*rr($seed+4);
 return if $s<-$d||$s>.5;
 for my $i(0..124){
  my $p=$i/125;
  my $u=1+($s-.59*$p)/$d;
  next if $u<0||$u>1;
  my $q=71*$i+$seed;
  my $h=1-$p;
  my $px=$x+$r*.53*(1-$u)*sin($seed)+sin(8*$u)*9*(1-$u)+14*$p*(rr($q+6)-.5);
  my $py=lerp($shore-96,$y,1-(1-$u)**1.71)+14*$p*rr($q+4);
  my $w=.45+rr($q+1)*1.5;
  ov(a($cream,.89*$h),$px,$py,$w);
  glow($col,.42*$h,$px,$py,8*$w);
  if($i==0){glow($cream,.95,$px,$py,13);spark($cream,1,$px,$py,22)}
 }
}
sub embPos {
 my $q=clamp($_[0]);
 my $v=1-$q;
 return (504+276*$q-154*sin($q*TAU),229+499*$v*$v+28*sin(PI*$q));
}
sub skyseed {
 my ($s,$burst)=@_;
 my $u=($s-.36)/($burst-.36);
 return if $u<0||$u>1.28;
 
 for my $i(0..432){
  my $q=$i/433;
  my $l=$u-.46*$q;
  next if $l<0||$l>1;
  my ($x,$y)=embPos($l);
  my $d=17*$i;
  my $z=rr($d);
  my $px=$x+41*$q*($z-.5);
  my $py=$y+71*$q**1.53*rr($d+9);
  my $r=.4+2.4*rr($d+8);
  my $o=.84*(1-$q)*(.59+.41*sin($s*17+$d));
  my $c=blend($sun,0xff6382,rr($d+6));
  glow($c,$o,$px,$py,7*$r);
  ov(a($cream,$o),$px,$py,$r);
  if($i%21==0){spark($cream,.91*(1-$q),$px,$py,9*$r,.19)}
 }
 if($u<=1){
  my ($x,$y)=embPos($u);
  shine(0xff8f4c,.92,$x,$y,96);
  glow(0xffed9b,.87,$x,$y,52);
  spark($cream,.98,$x,$y,44,sin(13*$u),1.35);
  ov(0xffffdf,$x,$y,7);
  for my $d(-1,1){blade(0xffe392,$x,$y,.79*$d+1.57,27,7,3)}
 }
}
sub lily {
 my ($x,$y,$r,$s,$seed,$hero)=@_;
 my $u=$hero?smooth(.03,1.65,$s):.44+.49*rr($seed);
 my $shade=$hero?0xfa3d68:blend(0xb21550,0xff7b1a,rr($seed)**.61);
 my $v=$s*1.93+$seed;

 my $heat=1+.16*sin($v)+.18*sin($v*3.5);
 # Soft light and wavelets under the paper folds.
 glow($shade,.67,$x,$y+5,$r*1.64,$r*.49);
 glow(0xffac51,.79,$x,$y+$r*.16,$r*.79,$r*.33);
 for my $i(0..($hero?155:16)){
  my $q=$seed+19*$i;
  my $yy=rr($q)*.75;
  my $z=rr($q+5);
  my $ux=$x+$r*(1.6*$z-.8)*(.63+.52*$yy);
  my $uy=$y+$yy*$r+7;
  my $p=sin(4*$s+$q)*.5+.5;
  ov(a(blend($shade,$cream,$z),.84*$p*(1-$yy)),$ux+sin($s*4+$q)*$r*.07,$uy,$r*(.021+.21*rr($q+1)),.62+$r*.009);
 }
 at($x,$y,.027*sin($v),$r/126);
 ov(0x1b1134,0,-4,104,11);
 ring(0xee6232,3,0,-5,97,9);
 for my $row (0..2){
  my $n=(5,4,3)[$row];

  if($row==1) {
   glow(0xffbc4a,.93,0,-62,144*$heat);
   glow(0xffeb65,.95,0,-49,81*$heat);
   blade(0xffffdb,0,-20,-1.52,80+17*sin($s*8+$seed),15,8*cos($v));
  }
  for my $i(-$n..$n){
   my $k=$i/$n;
   my $a=$k*(.43+.91*$u)+.059*sin($v+17*$i)+.057*sin(23*$seed);
   my $l=(138-36*$row)*(1.11-.39*abs($k)+.26*$u*abs($k))*(.84+.21*rr($seed+7*$i));
   my $w=.76+.15*$row;
   at(28*$k*(.81+$u),-5+9*$row*(1-$k*$k),$a,$w,$l/130);
   my $p='M0 0 C-60 -37 -10 -104 0 -132 C25 -81 59 -34 0 0Z';
   my $c=blend($shade,0xffb64d,(1-$row*.31)*(.49+.25*cos($k*4)));
   path(vgrad(0,-129,0x821341,$c,blend($shade,0xffc78c,.61),0xfff4b5),$p);
   path(lg(0,-69,34,-64,a(0xf54865,.1),a(0x970e39,.58)),'M0 0 Q8 -74 0 -132 C25 -81 59 -34 0 0');
   draw(a(0xffcd8b,.87),1.9,$p);
   fibre(a(0xfff6a7,.68),1.8,-5,-6,-4,-40,9,-91,0,-128);
   if($hero){
    for my $j(-4..4){
     my $d=$j*7;
     bez(a($cream,.51),.76,0,0,$d*1.2,-33,$d*.74,-61,0,-129);
    }
   }
   end();
  }
 }
 for my $i(-4..4){
  my $k=$i*.25;
  my $off=1.03*$k;
  at(11*$k,8-3*$k*$k,$off+.036*cos($v+11*$i),.73,.46+.11*abs($k));
  my $p='M0 0 C-59 -37 -28 -66 0 -113 C36 -74 62 -36 0 0Z';
  path(vgrad(0,-119,0x731038,$shade,0xff8973,0xffdb87),$p);
  draw(a(0xffc38d,.79),1.73,$p);
  for my $j(-2..2){
   my $d=$j*15;
   bez(a($cream,.56),1,0,0,$d*.86,-38,$d*.72,-69,0,-110);
  }
  end();
 }
 glow(0x47102f,.57,0,9,95,13);
 glow(0xff983f,.57*$heat,0,-38,119,69);
 glow(0xffe18a,.62*$heat,0,-56,66,53);
 end();
}
sub paint {
 my $t=shift;
 my $s=6*$t;
 unless(_cache(0)){srand(839);night();_cache(0,1)}
 motes($t,163,13,0xe6ffff,1.6,7,-14,.63,1);
 my $peak=2.32;
 # Timing, centre, extent, base pigment, seed, petal count, stars, lifetime.
 my @score=(
  [-.53,461,201,156,0x39ebeb,7,0,158,2.29],
  [-.28,461,204,99,0xff8a6e,21,0,80,1.8],
  [.16,1195,154,135,0xff8c52,109,0,144,2.15],
  [.75,1019,289,89,0x9b64ff,10,0,114,2.17],
  [1.24,179,325,76,0xff647d,81,0,104,2.19],
  [$peak,780,229,228,0xff3976,71,10,492,3.29],
  [$peak+.27,780,229,152,0xff9f67,11,8,196,2.86],
  [$peak+.48,780,229,58,0xffd554,6,0,77,2.1],
  [3.16,371,214,183,0x35faff,513,10,252,2.94],
  [3.43,371,214,85,0xffdb76,16,0,93,2.28],
  [3.59,1194,174,162,0x9179ff,23,11,286,2.58],
  [3.87,1194,174,93,0x39ffe1,67,0,135,2.62],
  [4.26,236,376,57,0xf5973c,15,0,87,1.83],
  [4.55,827,226,203,0x40ffe3,445,0,250,2.48],
  [4.76,827,226,155,0xffba4d,325,10,223,2.39],
  [5.08,581,272,112,0xff8c61,80,0,127,2.26],
  [5.34,1052,238,146,0xff438f,61,0,141,2.42]
 );
 for my $i(0..$#score){
  my ($start,@p)=@{$score[$i]};
  if($i==2||$i==3||$i==4||$i==8||$i==10||$i==12||$i==13||$i==15||$i==16){
   launch15($s-$start,@p);
  }
  shell15($s-$start,@p);
 }
 citadel($t);
 for my $k(0,2,4,5,8,10,13,15,16){
  my ($b,$x,$y,$r,$c)=@{$score[$k]};
  my $u=$s-$b;
  next if $u<0||$u>2.2;
  shine($c,.32*exp(-1.2*$u),$x,468,2.4*$r,288);
 }
 _water($shore,.487,17.8,13*$t,0x0a1c41,.36,.58);
 for my $k(0,2,4,5,8,10,13,15,16){
  my ($b,$x,$y,$r,$c)=@{$score[$k]};
  my $u=$s-$b;
  next if $u<0||$u>2.7;
  my $mag=.34*exp(-1.28*$u);
  shine($c,$mag,$x,789,$r*1.63,156);
  glints($t,511+$k,$x,$r*.92,631,264,90,$c,$mag*1.7);
 }
 glints($t,611,789,830,617,281,493,0xebb16a,.57);
 glints($t,791,755,933,623,251,283,0x90baff,.41);
 for my $i(0..38) {
  my $q=$i*319;
  my $p=($i/38)**2;
  my $x=-121+1795*rr($q+17)+$s*(8+28*$p);
  my $y=630+277*$p+3*sin(2.9*$s+$i);
  my $center=-121+1795*rr($q+17)+3*(8+28*$p);
  next if $p>.134&&$center>251&&$center<851;
  next if $p>.52&&$i%2;
  lily($x,$y,6+43*$p*(.49+.57*rr($q+21)),$s,$q,0);
 }
 skyseed($s,$peak);
 lily(493+29*$s,798+6*cos($s*2.6),122,$s,11,1);
 # A fringe of willow leaves on each side of the boat.
 for my $d(-1,1){
  at(800+$d*836,900,0,-$d,1);
  for my $i(0..35){
   my $q=27*$i+4*$d;
   my $x=223*rr($q+2)-78;
   my $a=-1.68+.94*rr($q+7)+.086*sin($i+$s*2.73);
   my $r=36+243*rr($q+8)*(1-$x/251);
   blade(blend(0x05132b,0x152448,rr($q+6)), $x,31,$a,$r,4+14*rr($q+1),8+$r*.19);
   blade(a(0x285377,.38),$x+1,29,$a,$r,2,8+$r*.19);
  }
  end();
 }
 motes($t,144,15,0xffe487,2.2,104,-134,.82,1);
 return (.43,.91,.42,.61,.41);
}
1;
