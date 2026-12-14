use v5.32;
use strict;
use warnings;
# A colossal carved head in the monsoon. The stream accelerates under
# gravity, following the face before leaving the chin in a free fall.
my $stone=0x43716a;my $ivy=0x204432;my $deep=0x0b292f;my $gold=0xffdc7c;
sub cracks {
 my ($x,$y,$n,$seed,$alpha)=@_;
 my $u=$x;my $v=$y;
 for my $j (0..$n){
  my $p=$j*21+$seed;
  my $nx=$u+(rr($p)-.46)*46;my $ny=$v+rr($p+7)*28;
  line(a(0x0a1c23,$alpha),.86+rr($p+3)*2,$u,$v,$nx,$ny);
  line(a(0xffebb6,.44*$alpha),.89,$u+2,$v,$nx+2,$ny);
  if($j%3==0 && $n>5){cracks($u,$v,2,$p*3,.59*$alpha)}
  ($u,$v)=($nx,$ny);
 }
}
sub vines {
 my ($x,$y,$s,$n,$o,$seed)=@_;
 for my $i (0..$n-1){
  my $q=$seed+37*$i;my $px=$x+(rr($q)-.5)*$s;my $h=424*rr($q+3)**1.8;
  my $c=blend($deep,0x7e902d,.68*rr($q+5));
  my $l=$y+37*rr($q+2);
  my $v=$l;my $u=$px;
  for my $j(1..int($h/7)){
   my $w=$j*.04+rr($q+12);my $x=$px+.72*$j*sin(6*$w);
   my $b=rr($j*51+$q);
   my $z=$l+$j*7;
   line(a($c,$o),2.1,$u,$v,$x,$z);
   my $h1=13+21*$b;
   my $ang=1.53+.84*($j%2?-1:1);
   blade(a(blend($c,0xb4c849,$b*.43),$o),$x,$z,$ang,$h1,3+4*$b,3);
   line(a(0xcbe875,.34*$o),.74,$x,$z,$x+cos($ang)*$h1*.84,$z+sin($ang)*$h1*.84);
   $v=$z;$u=$x;
  }
 }
}
sub moss {
 my ($x,$y,$w,$h,$n,$seed,$o)=@_;
 for my $j(1..$n){
  my $q=$seed+19*$j;my $u=rr($q)*TAU;my $r=sqrt(rr($q+1));
  my $px=$x+cos($u)*$r*$w;my $py=$y+sin($u)*$r*$h;
  my $s=2.1+19.8*rr($q+2)**1.46;
  my $c=blend(0x082428,0x7e9436,.67*rr($q+5)+.24);
  ov(a($deep,.55*$o),$px-1,$py+5,$s,$s*.91);
  ov(a($c,$o),$px,$py,$s,$s*.75,.39*sin($q));
  for my $k(0..6){
   my $v=rr($q*6+$k);
   ov(a(blend($c,0xe0e77e,.62*$v),$o),$px-4+.9*$s*sin($v*14),$py-$v*$s*.67,.8+rr($k+$q)*$s*.24,.7+$v*3);
  }
 }
}
sub head {
 my $shape='M854 -51 Q741 66 697 172 Q669 225 681 249 Q699 287 684 310 Q644 375 577 432 Q567 449 591 458 L655 470 Q675 478 642 508 L631 524 646 536 Q622 551 653 570 Q683 576 679 598 C678 630 648 662 712 683 Q846 713 1048 604 Q1011 679 1037 780 L1117 914 1640 908 1661 -67Z';
 path(lg(636,318,1294,615,0x96a582,0x71907b,0x264b4c,0x132932,0x173932),$shape);
 cut($shape);
 # Low-relief planes catch the back light.
 path(lg(658,197,929,390,0xdac38c,0x617b6a,0x24514d),'M591 78 L1182 -99 1131 252 884 300 685 321Z');
 path(vgrad(250,415,0x193836,0x062b32,0x4e7461,0x7a8e72),'M640 308 Q801 158 1059 302 Q922 274 773 405 L674 435Z');
 glow(0xe2c378,.63,706,247,348,52,-.24);
 path(lg(582,406,752,446,0xe5be74,0x9aab77,0x6b886c,0x3f685c),'M675 243 Q737 287 732 347 Q717 390 746 414 Q719 463 642 488 L558 477 540 316Z');
 path(0x35544d,'M568 442 Q635 454 678 428 Q742 416 740 449 Q732 479 666 473Z');
 path(0x133734,'M650 455 C707 437 734 439 708 462 Q694 451 650 455');
 draw(a(0xfce3a3,.72),4.2,'M583 435 Q623 445 677 422 M675 433 Q711 418 735 433');
 path(vgrad(456,698,0x42594c,0x7c8669,0x364f49,0x7c8f73,0x294c46),'M588 466 L683 466 Q760 481 779 551 Q825 617 960 649 L798 733 679 726Z');
 path(lg(654,482,673,544,0xbca77a,0x9b6953,0x453434),'M627 523 Q666 479 691 501 Q710 516 785 509 Q722 535 646 537Z');
 path(lg(647,532,771,572,0xb89067,0x755650,0x364337),'M626 539 Q710 536 786 508 Q691 590 644 568Z');
 draw(0x202c2b,4.4,'M638 536 Q704 535 781 510');
 draw(0xd6c58b,3,'M641 547 Q663 557 712 536 M659 504 Q679 492 692 508');
 glow(0x0f292a,.61,703,581,97,21,-.19);
 glow(0xd5d386,.48,722,625,138,59,-.18);
 glow(0xb6ba83,.69,945,429,214,216);
 glow(0xf1d18f,.48,891,392,188,58,-.18);
 path(lg(735,585,995,684,0x214743,0x172930,0x203538),'M667 683 Q918 650 1040 485 L1058 722 696 759Z');
 draw(a(0x17382d,.41),8,'M731 688 Q978 636 1059 495');
 # Inlaid ridges, damaged lines and mineral inclusions.
 for my $j(1..14105){
  my $x=rand(910)+572;my $y=rand(840);
  my $r=.34+rand()**4*5.7;my $c=pick(0x142326,0x1f4442,0xd9d4a4);
  ov(a($c,.08+rand(.26)),$x,$y,$r,$r*(.43+rand(.57)),rand(2)-1);
 }
 for my $i(1..38){cracks(rng(624,1193),rng(1,659),int(rand(14)),19*$i,.25+rand(.42))}
 for my $i(1..61){
  my $x=rand(632)+618;my $y=rand(631);
  glow(pick(0x142332,0xddeeac,0x83992d),.17,$x,$y,rng(18,45),rng(32,191),.071);
 }
 # Crown of pierced sun rays and leaf bosses.
 for my $r(357,368,401,419,437){
  ring($r%2?0x304132:0x988441,$r%2?11:13,911,586,$r,$r*.99,-.3);
  ring(a(0xf1ce73,.83),3,909,582,$r,$r*.99,-.3);
 }
 for my $j(0..22){
  my $q=3.99+$j*.062;
  at(910+386*cos($q),586+382*sin($q),$q+1.57);
  poly(0x83652a,-17,-2,0,-33,17,-2,0,24);
  draw(0xd8c179,2,'M-17 -2 L0 -33 17 -2 0 24Z');
  jewel(0,-3,7,0x5e9d78,0x23392f,$gold);end();
 }
 end();
 draw(a(0xffe7a3,.69),2.7,$shape);
 moss(995,656,47,31,34,51,.92);
 # Giant temple disk at the ear.
 at(1231,403);
 ov(rg(-54,-55,277,0x547165,0x213c3e,0x193031),0,0,212);
 for my $j(0..36){
  at(0,0,TAU*$j/37);
  poly(vgrad(105,215,0x604523,0x837341,0xb6a152,0x665731),-11,112,-13,181,0,242,17,162,13,114);
  draw(0x2b493b,5,'M-14 133 L-14 170 0 238 15 176 12 129Z');
  jewel(0,148,6,0x638252);
  end();
 }
 for(182,169,130,115,88,61){ring(0x755835,13,0,0,$_);ring(0xc59d4a,3.3,-3,-4,$_)}
 for my $k(1..12){blade(0x876737,0,0,TAU*$k/12,109,16,21)}
 jewel(0,0,47,0x076857,0x081f28,0xffd974);
 end();
 # Remnants of vines and flowering lichen.
 moss(1163,101,378,151,622,164,.92);
 moss(1532,466,204,356,1107,41,.94);
 moss(1111,647,124,68,148,811,.86);
 moss(762,114,89,93,156,61,.85);
 moss(687,213,34,26,44,7,.91);
 moss(717,672,51,17,53,12,.85);
 vines(1291,58,502,61,.94,83);vines(1096,618,201,24,.91,21);
 vines(745,118,164,11,.8,51);
 for(1..71){
  my $x=1096+rand(412);my $y=rand(381)+37;
  for my $j(0..4){blade(blend(0x9a1c2c,0xffae3a,$j/5),$x,$y,$j*1.2566,5+rr($_)*14,6.7,3)}
  ov(0xffc658,$x,$y,2.2);
 }
}
sub eye {
 my ($op,$t)=@_;
 at(837,339,-.184);
 glow(0x072728,.77,15,1,161,62);
 my $y=42-107*$op;
 my $lid="M-93 8 C-68 $y 65 ".($y-27)." 120 -8 C49 41 -61 54 -93 8Z";
 if($op>.005){
  path(0x0c272a,$lid);
  cut($lid);
  my $r=53;my $x=-23-11*sin($t*3);
  ov(rg($x,17,63,0xffef8b,0x9ad76d,0x168778,0x0d3c47),$x,4,$r);
  for(0..85){
   my $v=$_*TAU/86;my $b=.2+.47*rr($_);
   line(a(0xcce768,$b),1.1,$x+22*cos($v),4+22*sin($v),$x+51*cos($v),4+51*sin($v));
  }
  ov(0xffffae,$x,5,21);glow(0xffe874,.82,$x,5,54);
  end();
 }
 bez(0x142823,7,-93,8,-68,$y,65,$y-27,120,-8);
 bez(0xa7ad74,3.7,-91,1,-67,$y-8,64,$y-39,115,-14);
 bez(0x194840,5.8,-96,8,-61,54,49,41,120,-8);
 bez(0xb8c87f,3.1,-87,17,-54,63,59,46,120,-4);
 glow(0xe6f879,.58*$op,-43,13,159,85);
 end();
}
sub cascade {
 my ($x,$y,$w,$h,$t,$gain,$seed)=@_;return if $gain<.002;
 for my $i (0..97){
  my $q=$seed+$i*12;my $v=2*rr($q)-1;my $p=$x+$w*$v*.5;
  my $end=$p+$v*15+3*sin($t*9+$q);
  my $drop=$h*(.83+.17*rr($q+5));
  my $c=blend(0x5adecb,0xe2fff2,rr($q+3));
  fibre(a($c,.58*$gain),.35+$w*rr($q+2)*.061,$p,$y,$p+8,$y+$drop*.25,$end,$y+.5*$drop,$end,$y+$drop);
  my $u=frac(rr($q+7)+$t*(2.9+rr($q+8)));
  line(a(0xedfff8,$gain*.86),.52+1.35*rr($q+1),lerp($p,$end,$u),$y+$u*$u*$h,lerp($p,$end,$u),$y+$u*$u*$h+18*$u);
 }
}
sub cliff {
 sky(0x91ba81,0xb0e3ad,0x6ead90,0x446d58,0x103532);
 mountain(vgrad(120,520,0x408774,0x85b68e),353,391,18,.47);
 mountain(vgrad(238,682,0x254e46,0x8cb083),477,366,34,.48);
 glow(0xffffb7,.93,466,93,431,476);
 for my $i(0..38){
  my $x=rr($i+7)*973-128;
  poly(vgrad(0,662,a(0xfffbc3,.096),a(0xfffbc3,.01)),$x,-28,$x+rr($i+1)*90,-28,$x-338,692,$x-409,692);
 }
 poly(vgrad(381,637,0x28594b,0x78a778),273,401,315,387,406,391,427,461,445,472,474,653,191,666,268,506);
 for my $j(0..41){
  my $x=291+rr($j)*106;
  fibre(a(0x113834,.21),3+rr($j+1)*12,$x,392,$x-5,463,$x+13,522,$x+19,612);
 }
 moss(347,396,76,14,56,85,.67);
 for my $j(0..47){
  my $x=rand(680);my $y=580+rand(193);
  moss($x,$y,65,56,29,$j+410,.87);
 }
 mountain(vgrad(635,898,0x203e39,0x143d3f),736,163,19,.47);
 glow(0xacffcb,.46,247,606,511,159);
 head();
 glow(0xbfff86,.24,661,151,399,344);
}
sub lotus {
 my ($x,$y,$s,$z,$p)=@_;
 at($x,$y+2*sin($p),0,$s);
 ov(a(0x0c1b17,.68),0,6,64,13);
 ov(lg(-44,-8,46,6,0xb4c148,0x477939,0x124c3b),-9,0,66,12,.05);
 for(1..14){
  my $a=TAU*$_/14;line(a(0xc4d37a,.5),.7,-8,-2,-8+cos($a)*57,sin($a)*9);
 }
 at(0,-1,0,.25+.75*$z,.39+.61*$z);
 for my $k(0..3){
  for my $j(-4..4){
   my $q=$j/4;my $z1=$z*(1.65-.25*$k);
   my $ang=-1.59+($z1+.12)*$q;
   my $d=42+9*rr(71*$k+$j)-1.9*$k;
   my $x=cos($ang)*$d;my $y=sin($ang)*$d;
   my $c=lg(0,0,$x,$y,0x8b1642,blend(0xd92e55,0xff9b8c,$z),0xfff6a7);
   blade($c,0,-3,$ang,$d,7+6*rr(41*$j),2);
   fibre(a(0xffdb8d,.51),1.37,0,-3,$x*.5,$y*.32,$x*.68,$y*.63,$x,$y-3);
  }
 }
 end();
 glow(0xff9856,.59*$z,0,-19,69);
 shine(0xffb838,.37*$z,0,-23,52);
 ov(a(0xff8485,.35*$z),0,15,31,4);
 end();
}
sub paint {
 my $t=shift;
 unless(_cache(0)){srand(613);cliff();_cache(0,1)}
 my $open=smooth(.1,.41,$t);
 my $gain=smooth(.29,.66,$t);
 my $break=smooth(.49,.62,$t);
 eye($open,$t);
 cascade(327,399,18,243,$t,.57,19);
 cascade(367,422,7,207,$t,.68,37);
 my $drop=clamp(($t-.284)/.281);
 my $y=377+418*$drop*$drop;
 if($drop>0){
  my $r=6+rr(4)*9+8*$gain;
  my $x=784+7*sin($drop*3);
  my $w=8+51*$gain;
  cascade(789,377,$w,$y-377,$t,.86,16);
  for my $i(1..45){
   my $v=rr($i+16)*2-1;my $q=$v*7+8*$t;
   my $r=789+$v*$w*.5;my $d=$y-377;
   fibre(a(0xccffef,.74*$gain),.76+rr($i),$r,373,$r-19*sin($q),377+.34*$d,$r+41*$v,377+.72*$d,$r+52*$v+7*sin($q),$y+8*sin($q));
  }
  glow(0x39ffe6,.62*$gain,789,$y-36,$w*2,$y-350);
  if($drop<1){jewel($x,$y,$r,0x37d9c2,0x05617a,0xfffdb9);glow(0x66ffe1,.91,$x,$y,67)}
 }
 my $b=bump($t,.602,.103);
 glow(0x8df9e1,.69*$break,785,782,214,96);
 for my $j (0..273){
  my $q=71*$j;my $u=frac(rr($q)+$t*(1.7+rr($q+3)));
  my $x=790+$u*(rr($q+2)-.5)*(292+178*$b);
  my $h=783-491*$u*(1-$u)*rr($q+4)*(1+.47*$b);
  ov(a(0xe6ffed,$break*(1-$u)),$x,$h,.9+3*rr($q+7),1.8+3.2*rr($q+4));
 }
 _water(784,.39,21,7.3*$t,0x07313b,.11,.56);
 glints($t,113,811,799,784,120,413,0x96ffd5,.51);
 for my $j (0..8){
  my $u=frac($t*2.18+rr($j+3));
  ring(a(0xd7f9c2,$break*(1-$u)),1.7,791,793,34+271*$u,3+32*$u);
 }
 for my $i (0..11){
  my $x=245+rr($i+155)*1102;my $h=797+8.3*$i;
  my $s=.43+.073*$i;
  my $z=.51+.29*abs($x-789)/621+.063*rr($i);
  lotus($x,$h,$s,smooth($z,$z+.14,$t),$i*7+$t*15);
 }
 # Slanting monsoon and its gradual clearing.
 for my $j (0..901){
  my $q=19*$j;my $k=rr($q)*.84+.18;
  my $x=1700*frac(rr($q+7)-.16*$t*$k)-40;my $y=1120*frac(rr($q+2)+$t*1.74*$k)-140;
  line(a(0xfffed4,.31*$k*(1-.88*$gain)),.64+.6*$k,$x,$y,$x-11*$k,$y+73*$k);
 }
 birdflight(201+296*$t,373-216*$t,11,18,$t,139,0x0b3331);
 shine(0xffdc7b,.57*$open,520,109,478,402);
 vines(148, -163,399,43,.92,72);
 for my $k(-1,1){
  at(800+824*$k,941,0,-$k,1);
  for my $j(0..71){
   my $x=rr($j)*286;my $a=-1.29+.09*sin($t*4+$j)+rr($j*19)*1.84-.96;
   my $c=blend(0x06191e,0x28804b,.86*rr(17*$j));my $h=73+219*rr($j+419);
   blade($c,$x,0,$a,$h,17+rr($j*9)*29,37);
   fibre(a(0xadc34a,.56),2,$x,0,$x+.17*$h*cos($a)+31,.19*$h*sin($a),$x+.58*$h*cos($a)+28,.59*$h*sin($a),$x+cos($a)*$h,$h*sin($a));
  }
  end();
 }
 motes($t,117,234,0xfaff87,2.7,221,-208,.83,1);
 return (.88,1.67,.66,.32,.48);
}
1;
