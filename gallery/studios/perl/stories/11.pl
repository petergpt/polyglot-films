use v5.32;
use strict;
use warnings;
# One bell, one inquisitive fish. The clapper and its moving ring of
# bubbles share a contact cue. The water is built up from broken caustics.
my $pale=0xffedb1;my $reef=0x052935;my $bright=0x89ffdb;
sub copper {
 my ($x,$w)=@_;hgrad($x,$w,0x0d2732,0x665537,0x254c49,0x9a6b38,0xf9bc6a,0x306255,0x171832);
}
sub shell {
 my $p='M-79 -11 C-204 28 -131 289 -252 412 L-258 444 Q-8 490 258 444 L248 407 C137 284 208 28 80 -11Z';
 path(copper(-255,256),$p);
 cut($p);
 for my $i(1..2314){
  my $q=$i*31;my $x=rr($q)*506-263;my $y=rr($q+1)*496-23;
  my $c=rr($q+3)<.5?0x24bb9b:0x9d862b;
  ov(a($c,.26*rr($q+4)),$x,$y,1.05+13*rr($q+2)**4,1+17*rr($q+5)**4);
 }
 for my $i(-16..16){
  my $x=14.7*$i;
  bez(a(0x1d2735,.64),3,.63*$x,30,.63*$x,173,.7*$x,331,$x,420);
  bez(a($pale,.34),1.2,.63*$x+2,30,.63*$x+2,173,.7*$x+2,331,$x+2,420);
 }
 for my $i(-5..5){
  for my $j(1..5){
   my $x=28.1*$i;my $y=86+20*$j+8*cos($i/3);
   jewel($x,$y,7.2,0xc19545,0x183732,0xffcf7a);
  }
 }
 for my $i(-7..7){
  my $x=$i*29;my $y=378+12*cos(.29*$i);
  blade(0x143f3c,$x,$y,-1.6,43,16,0);
  blade(0x8c6738,$x,$y,-1.6,31,11,.8);
  line($pale,1,$x,$y-3,$x-1,$y-20);
 }
 end();
 draw(a(0xeac46a,.83),3.7,$p);
 for my $j(0..11){
  my $h=(18,41,72,81,191,201,305,322,389,411,432,441)[$j];
  my $w=(131,146,157,165,177,179,191,197,224,247,259,264)[$j];
  my $p=copper(-$w,$w);
  bez(0x261827,13,-$w,$h,-$w*.41,$h+16,$w*.44,$h+16,$w,$h);
  bez($p,9.1,-$w,$h-3,-$w*.41,$h+13,$w*.44,$h+13,$w,$h-3);
  bez(a(0xffce77,.64),1.4,-$w,$h-6,-$w*.41,$h+9,$w*.44,$h+9,$w,$h-6);
 }
 at(7,264);
 ov(rg(17,-37,118,0xe7aa52,0x384936,0x203733),0,0,81);
 ring(copper(-83,85),8,0,0,81);
 for my $j(0..11){
  at(0,0,TAU*$j/12);
  form(lg(0,-71,15,-8,0xfee68b,0x8e733f,0x102a29),0,-9,-17,-25,-17,-52,0,-71,14,-51,22,-32,0,-9);
  line(0x6b452d,1.7,0,-60,3,-9);
  end();
 }
 jewel(0,0,27,0xfdbb4a,0x703821,$pale);end();
 ov(vgrad(431,486,0x042732,0x170e1a),0,457,269,23);
 ring(copper(-261,271),9,0,457,269,23);
 # Skin of algae and fragile red sea fans.
 for my $j(1..81){
  my $q=$j*33;my $x=rr($q)*307-155;
  my $y=rr($q+1)*52+19;
  my $d=rr($q+2);
  ov(a(0x083d36,.63),$x,$y,7+18*$d,6+11*$d);
  for(-1..1){blade(blend(0x244939,0x739345,$d),$x,$y,-1.56+.52*$_,14+24*$d,3.4,7)}
 }
}
sub bell {
 my ($t,$r,$amp)=@_;
 at(543,52,$r);
 ring(copper(-50,52),26,0,-37,42,63);
 shell();
 glow($bright,.55*abs($amp),16,422,258,129);
 my $gate=smooth(.31,.42,$t);
 my $s=.22*sin($t*4)-.31*$gate+1.10*$amp+.45*smooth(.45,.91,$t);
 at(0,459,$s);
 line(0x432932,19,0,-7,0,121);
 line(a($pale,.68),3,6,0,6,122);
 for my $j(0..11){line(0x8d7f49,4,-9,10*$j,9,10*$j-9)}
 jewel(0,107,36,0x946634,0x362438,0xefffcb);
 ring(copper(-32,37),7,0,109,38,8);
 end();
 glow(0xffb72a,.36*abs($amp),0,411,196,132);
 end();
}
sub koi {
 my ($x,$y,$s,$ang,$dir,$t,$seed,$color)=@_;
 at($x,$y,$ang,$dir*$s,$s);
 my $p=$t*21+$seed;
 my $dy=19*sin($p);my $d2=31*sin($p-.71);
 my $b=sin($p*.67);
 my $body="M146 -1 C141 -48 51 -72 -49 -42 Q-94 -21 -136 $dy Q-85 ".($dy+9)." -59 27 C22 72 141 42 146 -1Z";
 at(-121,$dy,.16*$b);
 form(lg(-13,0,-139,$d2,0xb04f33,0xf96e31,a(0xffeba8,.78)),3,2,-41,-6,-54,-77+$d2,-127,-68+$d2,-117,-41+$d2,-103,-21+$d2,-62,$d2,-79,24+$d2,-117,28+$d2,-136,63+$d2,-39,55+$d2,-29,16,3,2);
 for my $j(-12..12){
  my $v=$j/12;
  bez(a(0xffe6b3,.64),1.21,-6,1,-44,13*$v,-57,73*$v+$d2,-67-64*abs($v),66*$v+$d2);
 }
 end();
 my $h=-89-12*$b;
 form(lg(-47,-25,4,-95,0xed5128,0xf98e31,a($pale,.81)),-89,-21,-70,$h,-42,$h+38,2,$h,46,-77,41,-35,68,-27);
 for my $j(0..11){my $u=$j/11;bez(a($pale,.63),1.2,25*$u-68,-36,-47,-47,-67+87*$u,-74,-61+71*$u,$h+12)}
 path(rg(66,-61,125,0xf9ecd4,0xfffbce,0xe8dbc6,0x977894),$body);
 cut($body);
 for my $j(0..17){
  my $q=37*$j+$seed;
  my $u=rr($q);my $v=rr($q+1);
  my $x=$u*261-111;my $y=-54+77*$v;
  my $c=$j%5==0?0x211733:$color;
  my $r=8+rr($q+3)*32;
  ov($c,$x,$y,$r,$r*.83);
  for my $m(0..6){
   my $a=$m*TAU/7;
   ov($c,$x+$r*cos($a)*.81,$y+$r*sin($a)*.58,$r*(.18+.29*rr($m+1)),.32*$r);
  }
 }
 for my $i(-6..4){
  for my $j(-14..11){
   my $x=$j*8+3*($i%2);my $y=$i*7.6;
   bez(a(0x552940,.29),.86,$x,$y-5,$x-9,$y-3,$x-8,$y+3,$x,$y+5);
   ov(a(0xffeed7,.32),$x-4,$y-2,1.4,.89);
  }
 }
 box(vgrad(-71,63,a(0xfffc86,.53),a(0xffeded,0),a(0x2c2948,.48)),-161,-88,349,177);end();
 # Gill, eye, mouth and barbels.
 draw(a(0x852c41,.54),3.1,'M72 -42 Q45 8 83 31 M117 8 Q129 10 144 -3');
 jewel(111,-17,11,0xa9743e,0x3d2132,$pale);
 ov(0x140d22,113,-17,6.7);ov(0xfffffe,115,-20,2.5);
 fibre($pale,2.1,135,1,157,-2,183,24+5*$b,167,39+7*$b);
 fibre($color,1.9,129,7,136,13,147,26-4*$b,131,38);
 at(55,13,.19*sin($p));
 path(lg(0,0,-57,77,a($color,.89),a(0xffb44d,.84),a($pale,.88)),'M0 0 C-21 7 -58 60 -79 72 Q-6 91 0 0Z');
 for(0..9){my $v=$_/9;bez(a($pale,.69),1,0,0,-1,32,-36*$v,64,-19-55*$v,62+9*$v)}
 end();end();
}
sub sea {
 sky(0x178487,0x007080,0x0a475a,0x11223f,0x101832);
 glow(0x74ffda,.71,1141,46,844,538);
 for my $j(0..351){
  my $x=1780*rr(14*$j)-89;my $y=117*rr(41*$j);
  ov(a(0x9dfff7,.14*rr(21*$j)),$x,$y,6+101*rr($j),1+4*rr(11*$j),.027*sin($j));
 }
 for my $j (0..32){
  my $x=rr($j)*1752-109;my $s=rr($j+1)*1.36+.57;
  my $c=blend(0x0e2442,0x095560,rr($j+4));
  at($x,691+rr(41*$j)*108,.068*sin($j),$s);
  box(hgrad(-44,41,0x111936,$c,0x238382),-32,-265,64,321);
  box($c,-53,-283,107,22);
  for my $i(-3..3){line(a(0x95c5bc,.17),1.3,$i*8,-259,$i*8,15)}
  for(-302,-291,-258,-255,-41,-29,3,9){box($c,-41,$_,82,6)}
  end();
 }
 glow(0x328e9b,.81,1155,457,711,598);
 mountain(vgrad(526,899,0x0d5860,0x071427),737,151,218,.79);
 for my $i(0..71){
  my $x=rr($i+5)*1640;my $h=124*rr(61*$i)+72;
  my $c=blend(0x10203d,0x195958,rr(37*$i));
  blade($c,$x,823,-1.51+rr(31*$i)-.5,$h,18+18*rr($i+91),29);
 }
 for my $i(0..195){
  my $x=rr($i+1)*1760-97;my $v=rr(31*$i);
  ov(blend(0x09152d,0x225362,$v),$x,783+rr(11*$i)*91,23+42*rr(21*$i),11+29*rr(23*$i));
 }
}
sub paint {
 my $t=shift;
 unless(_cache(0)){srand(123);sea();_cache(0,1)}
 for my $i(1..46){
  my $x=1943*rr($i)-77+33*sin($t*5+$i);my $w=23+115*rr($i*11);
  my $c=blend(0xaffeeb,0x69dcaa,rr($i));
  my $alpha=.01+.081*rr(61*$i);
  poly(vgrad(-10,881,a($c,$alpha),a($c,0)),$x,0,$x+$w,0,$x-211,881,$x-416-$w,881);
 }
 for my $j(0..28){
  my $q=13*$j;my $x=1831*frac(rr($q)+.31*$t)-166;my $y=172+211*rr($q+3)+31*sin($j+5*$t);
  ov(a(0x07535e,.47),$x,$y,16,6,.07);
  poly(a(0x07535e,.47),$x-12,$y,$x-23,$y-8,$x-22,$y+6);
 }
 my $v=max(0,$t-57/143);my $amp=sin(23*$v)*exp(-4.5*$v);
 my $r=.031*cos($t*5)+.103*$amp;
 bell($t,$r,$amp);
 # The initial fish nudge reaches the rope at frame 57.
 my $x=1383-1461*$t;my $y=554+65*sin($t*4.1)-113*smooth(.417,.729,$t);
 my $s=1.16+.33*sin(3*$t);
 koi($x,$y,.99*$s,-.18*sin(5*($t-.397)),-1,$t,73,0xe64c2a);
 koi(51+1321*$t,801-43*cos($t*6),.59+.24*$t,-.099*sin(7*$t),1,$t,114,0xff9727);
 koi(1841-1224*$t,351-148*$t,.43+.18*$t,.18,-1,$t,914,0xd63124);
 my $contact=sin(PI*clamp($v*8));
 shine(0xffb73e,.98*$contact,567,611,335,204);
 for my $j(0..111){
  my $q=73*$j;my $u=($t-.397)*1.53-.21*rr($q);next if $u<0||$u>1;
  my $x=569+(rr($q+1)-.5)*(132+715*$u)+29*sin($t*12+$j);my $y=614-$u*(430+457*rr($q+7));
  my $r=(1.8+rr($q+4)*12)*smooth(0,.04,$u);
  ring(a($bright,.67*(1-$u)),1,$x,$y,$r);
  ov(a(0xe6ffec,.81*(1-$u)),$x+.3*$r,$y-.51*$r,$r*.34,$r*.16,-.45);
  glow($bright,.38*(1-$u),$x,$y,2*$r);
 }
 for my $j(0..14){
  my $p=.38+6.2*$v+.1*$j;
  my $d=sin($j*.38+$v*17);
  my $x=275+37*$j;my $y=566+21*$d;
  glow($bright,.17*abs($amp),$x,$y,111,86);
 }
 for my $j(0..4){
  my $u=($v-.11*$j)*1.82;next if $u<=0||$u>1;
  my $r=38+$u*1161;my $qring=smooth(0,.051,$u)*(1-$u);
  ring(a(0xbaffdd,.75*$qring),3.7*$qring+.61,566,617,$r,.54*$r,-.09);
  ring(a($bright,.33*$qring),1.6,566,617,$r+8,.54*$r+9,-.09);
  for(0..111){
   my $a=rr(57*$_)*TAU;my $x=566+cos($a)*$r;my $y=617+sin($a)*.54*$r-.09*cos($a)*$r;
   my $q=rr(21*$_);
   glow($bright,.44*$qring,$x,$y,5+18*$q);
   ov(a(0xcaffac,.98*$qring),$x,$y,1.7+2.4*$q);
  }
 }
 for my $j(0..239){
  my $q=$j*13;my $u=frac(rr($q)+$t*(.4+rr($q+4)));
  my $x=1618*rr($q+1)+11*sin($t*10+$q);my $y=955-1013*$u;
  my $r=1.4+7*rr($q+3)**3;
  ring(a(0x9cfae8,.56),.7,$x,$y,$r);
  ov(a(0xe6ffec,.67),$x+.3*$r,$y-.51*$r,$r*.34,$r*.16,-.45);
 }
 for my $k(-1,1){
  at(800+806*$k,932,0,-$k,1);
  for my $j(0..54){
   my $x=rr($j*11)*207;my $y=871*rr($j)**2*.34+123;
   my $w=6+14*rr(19*$j);
   my $a=-1.55+.42*sin($t*5+$j*.45);
   blade(blend(0x061226,0x0d4551,rr(31*$j)),$x,0,$a,$y,$w,54);
   for my $m(1..17){
    my $u=$m/17;
    my $px=$x+$y*cos($a)*$u+39*sin(PI*$u);
    my $py=$y*sin($a)*$u;
    my $c=blend(0x092035,0x0c5156,rr(11*$m+$j));
    blade($c,$px,$py,1.4*($m%2)-2.19,$w*(1.4+1.6*(1-$u)),4.6,7);
   }
  }
  end();
 }
 motes($t,306,222,0xfffdcc,2.1,155,-91,.73,1);
 return (.57,1.21,.51,.39,.53);
}
1;
