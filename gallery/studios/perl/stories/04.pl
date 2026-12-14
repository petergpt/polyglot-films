use v5.32;
use strict;
use warnings;
# Fox and lantern moth. The landing point is the nose transformed through
# the animated skull, so even the sleeping breaths carry the moth.
my $ink=0x132442;
my $frost=0xfff8e1;
my $cold=0x426193;
sub ear {
 my ($k,$q)=@_;
 at(129,-97,.16+.09*$q);
 my $rim='M-78 -9 C-83 -68 -18 -183 38 -221 Q65 -232 70 -185 C82 -105 92 -26 40 63Z';
 path(lg(-61,-170,69,-91,0xffedde,0xeeeae2,0x90b2ca,0x475383),$rim);
 path(lg(44,-187,21,12,0x341d46,0xbb536c,0xe99883,0x8a748b),
      'M-51 -23 Q-23 -126 46 -198 Q80 -68 32 35Z');
 for my $i(1..188){
  my $u=rr($i+163);my $n=$i%2;
  my $x=$n?62-71*$u**3:-54+93*$u;
  my $y=-3-187*$u;
  $x=$n?53+13*sin(PI*$u):$x;
  my $l=(8+44*rr($i+7))*(1-.46*$u);my $d=$n?-1:1;
  my $c=blend(0xa4a4bd,$frost,rr($i*23));
  fibre(a($c,.62),.85+3*rr($i*7),$x,$y,$x+$l*.2*$d,$y+2,$x+$l*.47*$d,$y+11,$x+$d*$l*.85,$y+14+rr($i*5)*28);
 }
 for(1..94){
  my $v=rr(51*$_);my $y=22-236*$v;my $x=58+24*sin(PI*$v)-11*$v;
  blade(a(0xd6e6e6,.51),$x,$y,-1.17-.61*$v,7+28*rr($_),1+2*rr($_+43),1.4);
 }
 end();
}
sub eye {
 my ($op,$gaze,$up,$k,$light)=@_;
 at(81,21,.1);
 glow(0x424c7c,.4,-4,-1,85,39,-.27);
 my $y=13-45*$op;my $b=14+18*$op;
 my $upper="M-36 11 Q-7 $y 25 ".(-2-18*$op)." L48 -17";
 form($ink,-42,18,-24,6-9*$op,7,$y-10,44,-16,21,-1+$op*13,2,$b,-42,18);
 my $lid="M-32 10 C-18 ".(3-17*$op)." 20 ".($y-3)." 37 -12 Q-1 $b -32 10 Z";
 if($op>.02){
  cut($lid);
  ov(0x1b1929,0,0,66);
  my $px=3+$gaze*$k;my $py=2+$up;
  ov(rg($px,-5,29,0x120f25,0x573034,0xff9b22,0xffda61),$px,$py,25);
  for(0..51){
   my $a=TAU*$_/52;my $r=rr($_+5);
   line(a(0xffd66b,.25+.37*$r),.81,$px+cos($a)*13,$py+sin($a)*14,$px+cos($a)*22,$py+sin($a)*21);
  }
  ov(0x100f26,$px,$py,9+3*$light,21);
  ov(a(0xfefff2,.94),$px+7*$k,$py-9,5.5,4.4);
  ov(0xffebac,$px-8*$k,$py+7,1.8);
  end();
 }
 bez($ink,3.8,-42,18,-27,1-17*$op,11,$y-6,47,-17);
 for(0..11){my $q=rr($_);fibre($ink,1.8,31,-11,39,-12-7*$op,42,-14,45+16*$q,-20-9*rr($_+7))}
 bez(a($frost,.83),2.4,-52,-13,-32,-33,12,-55,42,-32);
 form(lg(-40,-25,49,-52,0xb32d44,0xff8964,0x7b2157),-21,-34,-4,-63,23,-65,40,-54,19,-57,3,-35,-21,-34);
 end();
}
sub head {
 my ($t,$wake,$gaze,$up,$near)=@_;
 my $blink=1-bump($t,.755,.019);
 for my $k(-1,1){
  at(0,0,0,$k,1);
  ear($k,.77*sin($t*8+$k*.5)-1.6*$wake+2.5*bump($t,.31+.019*$k,.048));
  end();
 }
 my $skull='M0 -187 C-64 -187 -145 -156 -166 -87 C-180 -43 -172 -26 -220 32 C-176 41 -112 103 -61 131 Q-32 180 0 178 Q32 180 61 131 C112 103 176 41 220 32 C172 -26 180 -43 166 -87 C145 -156 64 -187 0 -187Z';
 path(rg(1,-116,274,0xfffee7,0xe0edef,0xabc9d7,0x5e719a),$skull);
 for my $k(-1,1){
  at(0,0,0,$k,1);
  for my $j(1..340){
   my $a=rr(21*$j)*1.75;
   my $x=152*sin($a);my $y=-166*cos($a);
   my $q=rr(53*$j);
   my $c=blend(0xc2dbdf,0xfffbe1,rr($j*43)) ;
   my $v=37+28*$q;
   fibre(a($c,.83),1+rr($j)*4,$x*.81,$y*.87,$x,$y-9,$x+12*sin($a),$y-11,$x+sin($a)*$v,$y-13+21*sin($a*1.2));
  }
  my $patch='M32 73 C61 49 123 18 160 -11 Q202 20 239 25 L178 41 Q203 52 223 52 L154 72 Q185 79 201 74 Q148 113 73 115Z';
  path(vgrad(10,114,0xfffbea,0xe7f3eb,0x93b2ce),$patch);
  # Tufts radiate down and outward to form the cheeks.
  for my $j(1..353){
   my $q=rr(27*$j);my $f=rr(91*$j);
   my $x=50+122*$q;my $y=43-48*$q+$f*(82-19*$q);
   my $r=18+48*rr(61*$j);my $d=14*rr(39*$j);
   my $col=blend(0x718bb3,0xffffee,clamp(.99-.55*$f+.54*(rr(37*$j)-.5)));
   fibre(a($col,.64),.51+3.71*rr(41*$j),$x,$y,$x+$r*.2,$y+$d,$x+$r*.55,$y+$d,$x+$r+18*sin($f*PI),$y+$d+4*sin($j));
  }
  for my $j(1..590){
   my $a=rr(33*$j)*1.55;my $d=sqrt(rr($j));my $x=148*sin($a)*$d;my $y=-167*cos($a)*$d;
   my $r=9+34*rr(67*$j);
   my $c=rr($j+78)<.7?0xfffaeb:0x6889a7;
   blade(a($c,.23*rr($j+77)),$x,$y,-1.44+$a*.79,$r,.7+rr(45*$j)*1.6,2);
  }
  # The brows are red lacquer markings over the white winter coat.
  for my $j(0..2){
   at(0,9*$j,.025*$j);
   fibre(blend(0xaf2640,0xef5a36,$j*.47),12-2*$j,111+7*$j,22,127,15,150,9+5*$j,178+$j*2,-8+6*$j);
   end();
  }
  eye(smooth(.16,.94,$wake)*$blink,$gaze,$up,$k,$near);
  end();
 }
 # Nose, muzzle and the forehead's flame pattern.
 glow(0xfef7e6,.94,0,-18,67,152);
 path(lg(13,-148,-6,-35,0xffc160,0xf55230,0xb12e40),'M0 -157 C-4 -108 -48 -101 0 -59 C43 -101 10 -111 0 -157');
 path(0xffe9ae,'M0 -116 Q-16 -96 0 -78 Q16 -95 0 -116Z');
 for my $k(-1,1){
  at(0,0,0,$k,1);
  fibre(0xd74238,8,17,-65,23,-74,41,-88,37,-115);
  ov(0xb93036,33,-62,3.7);
  end();
 }
 path(vgrad(23,160,0xedeee8,0xfff6e4,0xffe7d8),'M0 1 C-13 2 -21 35 -44 55 Q-103 95 -39 145 Q-9 160 0 146 Q9 160 39 145 Q103 95 44 55 C21 35 13 2 0 1');
 for my $k(-1,1){
  at(0,0,0,$k,1);
  glow(0x6d7d9b,.21,40,63,56,17,.71);
  for my $j(0..156){
   my $q=rr($j);my $x=9+43*rr(9*$j);my $y=57+74*$q;
   blade(a(0x6f6975,.16),$x,$y,.79-$q,10+13*rr($j+17),.53,.36);
  }
  bez(0x774e58,2.4,0,137,13,149,38,147,57,136);
  for my $j(0..12){my $x=31+rr($j)*27;my $y=101+rr(55*$j)*27;
   ov(0x93828c,$x,$y,1.3);
   my $p=rr(7*$j);
   fibre(a(0xfff9da,.93),1.45,$x,$y,83,94-14*$p,152,94,187+68*$p,124+38*$p+4*sin(8*$t+$j));
  }
  end();
 }
 path(rg(-12,111,37,0x4d3a4c,0x251d36,0x151026),'M-30 114 C-36 100 33 100 30 114 Q22 132 0 137 Q-20 131 -30 114Z');
 ov(a(0xc2d6db,.7),-6,109,11,2.8,-.11);
 ov(0x100d20,-16,120,5,2.9,.7);ov(0x100d20,16,120,5,2.9,-.7);
 glow(0xff9e53,.51*$near,0,100,161,133);
}
sub tail {
 my ($t,$s,$c1,$c2,$c3)=@_;
 my $w=.66*sin(5.4*$t+$s*.65);
 my $p=42*$w;
 my $q=-208+49*$w;
 my $x=528+29*sin($s*17+.31);
 form(rg(314,-136,420,$c1,$c2,$c3),0,32,122,-145,360,99,$x,$q+$p,560,146,103,319,0,131);
 for(1..142){
  my $u=rr(7*$_+$s);my $v=rr(43*$_+$s);
  my $r=21*rr($_*5+$s);
  my $col=blend($c1,$c3,$v**1.4*.73);
  my $d=$x-61*$v+15;my $y=$q+$p+118*$v+32*rr(9*$_);
  fibre(a($col,.46),.91+6*rr(19*$_+$s),11+32*$u,41+89*$v,125+51*$u,-145+397*$v,369+$v*147,80+48*$v+$p*.13,$d,$y);
 }
 for my $j (0..111){
  my $u=rr(17*$j);my $r=rr($j);
  my $c=blend($c2,$c1,$r*.92);
  my $i=$x-97*$u;my $b=$q+$p+182*$u;
  fibre(a($c,.45),3.2+$r*4,$i-31,$b+52,$i,$b+31,$i+$r*28,$b,$i+12*$r,$b-19-31*$r);
 }
 for(1..28){
  my $u=rr($_+$s*23);
  bez(a($c1,.84),.72,139,5+69*$u,346,46+97*$u,491,-19+33*$u,529+24*$u,$q+$p-26+71*$u);
 }
}
sub forest {
 sky(0x031831,0x246079,0x879db4,0xdabfc7,0x58638e);
 for(1..91){
  my $x=rand 1714;my $y=rand 600;
  glow(0xa4efff,rand()*.37,$x,$y,99+rand(181),219+rand(140),.42);
 }
 for my $k(0..2){
  for(1..51){
   my $x=rand(1798)-99;
   my $h=rng(476,1299);my $y=456+$k*72+rand(94);
   my $c=blend(0x061833,0x6493a6,.88-$k*.34);
   pine($x,$y,$h,$c,$_,a(0xdcffff,.027),rng(-.11,.1));
  }
  glow(0x8cd4d9,.86,917,553,1471,527);
 }
 for(1..208){
  my $x=rand 1600;my $y=rand 689;
  ov(a(0xbafff0,rand()**4*.38),$x,$y,1+rand(19));
 }
 mountain(vgrad(560,889,0xabd6e4,0x5b7db1),657,132,27,1.78);
 for my $k(0..5){glow(0xb9e3eb,.38,rand(1600),722+rand(120),481,95)}
}
sub moth {
 my ($x,$y,$t,$land)=@_;
 my $w=.12+.88*abs(cos(67*$t-2.4*$land));
 $w=lerp($w,.38+.25*cos(12*$t),$land);
 glow(0xff913b,.67,$x,$y-13,181,147);
 shine(0xffba51,.81,$x,$y-12,95,86);
 at($x,$y,-.23+.17*sin(8*$t),.87+.16*$land);
 for my $k(-1,1){
  at(0,0,0,$k*$w,1);
  my $p='M0 -4 C-1 -30 35 -67 56 -60 Q65 -59 58 -42 C55 -27 48 -21 34 -21 C61 -9 29 8 0 -4';
  path(lg(19,0,45,-71,0xff9a0b,0xffc01e,0xfff5a3),$p);
  draw(0xffffbd,1.4,$p);
  for my $i (1..7){
   fibre(0xff7421,.95,0,-5,11,-21,28,-20,46+12*rr($i),-22-5*$i);
  }
  ov(0xfff8bb,36,-33,6,4,-.59);
  bez(0xffc14a,1.2,0,-12,0,-28,4,-24,12,-32);
  end();
 }
 ov(0xfff8a9,0,-6,3.6,11);
 end();
}
sub paint {
 my $t=shift;
 unless(_cache(0)){srand(78);forest();_cache(0,1)}
 my $wake=smooth(.36,.525,$t);
 my $depart=smooth(.609,.998,$t);
 my $land=smooth(.03,.37,$t)*(1-$depart);
 my $rise=49*$wake+14*$depart+8*sin($t*10);
 my $x=798+44*$depart;my $y=545-$rise;my $ang=.12-.15*$wake-.215*$depart+.021*sin($t*4);
 my $s=1.22+.038*$wake;
 my $nx=$x-$s*sin($ang)*105;my $ny=$y+$s*cos($ang)*105;
 my $bx=$nx-(1-$land-$depart)*(622-52*sin($t*14))+$depart*442;
 my $by=$ny-(1-$land-$depart)*(374+74*sin($t*21))-$depart*(399+83*sin($t*15));
 for my $z(1..3){
  for my $k(-1,1){
   at(791+31*$k,604+$z*33,-$k*(1.08-.415*$z+.062*sin($t*4.8+$z)),(1.12+.028*$z)*$k,1.22);
   tail($t,$z*3+$k,0xe5efea,0x97bdd3,0x364a80);end();
  }
 }
 my $ruff='M471 707 Q475 555 645 428 Q815 360 981 472 Q1130 540 1122 755 Q977 884 761 837 Q577 828 471 707';
 path(rg(782,617,355,0x45628b,0x90b9d4,0xe0e5dd,0x8bb5cc),$ruff);
 for my $k(-1,1){
  for my $j(0..450){
   my $u=rr($j*211+41);my $v=rr($j*91+841);
   my $px=800+$k*(112+147*$u+39*$v);my $py=523+179*$v+63*$u+13*sin(5*$t)*$v;
   my $dx=$k*(24+54*rr($j+4));my $dy=31+28*rr($j+7);
   my $c=blend(0x6f8eb6,0xfef7e2,.3+.63*$u*rr($j+1));
   fibre(a($c,.66),3+4*rr(31*$j),$px,$py,$px+$dx*.3,$py+$dy*.6,$px+1.2*$dx,$py+$dy*.95,$px+$dx,$py+$dy);
  }
 }
 glow(0x274272,.97,$x,$y+129,361,195);
 at($x,$y,$ang,$s);
 head($t,$wake,7.9*$depart-2,-5*$depart,$land);end();
 for my $k(-1,1){
  at(795+68*$k,716,.18*$k,$k*1.28,1.1);
  tail($t,3+$k,0xe8f1ea,0xbdd7e3,0x425985);end();
 }
 # Forelegs fold over the lower fan of brushes. The darker short tufts
 # articulate the pads and the divisions of the toes without hard outlines.
 for my $k(-1,1){
  at(800+124*$k,797+7*$k,-.06*$k,$k,1);
  path(lg(-47,-27,77,-91,0x6287aa,0xbdd9e1,0xe7ebdf),'M-89 -22 C-58 -96 84 -128 162 -56 C178 -25 113 10 72 49 L-80 43');
  for my $j(0..135){
   my $x=rr($j)*174-49;my $y=-65+69*rr($j*11);
   fibre(a(0xfffce8,.41),2.8,$x,$y,$x+23,$y-5,$x+27,$y-12,$x+31,$y-31);
  }
  for my $j(2,1,0,-1){
   my $x=$j*34-14;my $y=12-2*$j*$j;
   my $c=blend(0xd0e6e5,0xfff9df,rr($j));
   ov(rg($x-8,$y-39,84,$c,0xdbebea,0xb5d3e2,0x5b7aa2),$x,$y,35-2*$j,42-3*$j,.17);
   for(0..21){
    my $d=rr(41*$_);my $v=rr($_+39);
    blade(a(0xffffef,.36),$x+21-$d*51,$y-15+$v*35,-1.15,21+12*$v,1,-2);
   }
  }
  end();
 }
 mountain(vgrad(813,909,0xaecddd,0x486896),832,31,31,1.89);
 glow(0x6e85a9,.39,745,860,627,56);
 for my $k(-1,1){
  at(803+$k*818,902,0,-$k,1);
  for my $i(0..11){
   my $q=rr(15*$i+3*$k);my $r=216*rr($i);
   my $v=161*$q+31;my $end=32+32*$q+6*sin(6*$t+$q);
   bez(0x102141,2.3,$r,0,$r+12,-18,$r+$end,-$v*.83,$r+$end,-$v);
   for my $j (0..18){
    my $u=$j/19;my $d=$j%2?1:-1;my $x=$r+$end*sin($u*1.57);my $y=-$v*$u;
    blade(blend(0x164263,0x0f2445,$u),$x,$y,-1.39+1.19*$d*(1-.48*$u),41-24*$u,4.2,7*$d);
   }
   for my $j (0..4){
    my $x=$r+$end+29*(rr($j+23*$i)-.5);my $y=-$v+21*rr($j+17*$i);
    jewel($x,$y,7.4,0xd03933,0x6b203c,0xff8e6b);
    ov(0xd1e5e9,$x-2,$y-5,5.1,2.8);
   }
  }
  end();
 }
 motes($t,651,71,0xf6ffff,3.8,-55,528,.87,0);
 for my $i(1..61){
  my $q=rr(7*$i);
  my $v=1-$land*.74;
  glow(0xffbd32,.53*(1-$q),$bx+(79*sin($i)-249)*$q*$v,$by+(72*cos($i)+71*sin($t*19))*$q*$v,1+9*rr($i));
 }
 moth($bx,$by,$t,$land);
 motes($t,79,112,0xffffff,8.5,-154,713,.73,1);
 return (.45,.74,.39,.32,.41);
}
1;
