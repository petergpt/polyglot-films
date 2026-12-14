use v5.32;
use strict;
use warnings;
# A changing illustration afloat in a candlelit reading room.
my $rope=0x3e2330; my $gilt=0xe8a94e;my $paper=0xffe8a2;
sub book {
 my $cover='M-7 620 Q89 535 524 576 L687 804 Q432 824 61 779 Q22 803 0 811Z';
 for my $k(-1,1){
  at(800,38,0,$k,1);
  path(0x27131a,$cover);
  draw(0x6a302b,16,$cover);
  draw(0xcb7b32,1.9,$cover);
  end();
 }
 # Fore-edge built up from individual gilded pages.
 for my $i(reverse 0..47){
  for my $k(-1,1){
   my $v=$i/47;my $x=800+$k*(rr($i*11+4)*6);
   my $y=12+49*$v;
   at($x,$y,0,$k,1);
   my $p='M0 533 C125 464 390 523 492 504 L658 744 C536 761 143 690 0 803Z';
   my $c=$i==0?lg(0,611,647,688,0x9b6133,0xffdb8d,0xffedbc,0xeec271,0xcb8d4a):blend(0x905127,0xe7a64b,rr($i)*.9);
   path($c,$p);
   if($i==0){
    draw(0x7b4a28,2,'M26 547 Q140 495 467 518 L620 732 Q176 677 26 774Z');
    # Engraved lines and dotted trade routes. No writing or type.
    for my $j(1..32){
     my $v=$j/32;
     for my $h(1..16){
      next if rr(7*$j+$h)<.1;
      my $u=$h/17;
      my $x=38+$u*(362+138*$v);my $y=556+199*$v-sqrt($u)*(101*$v+42)+$u*$u*63;
      line(a(0x623222,.49),.6+rr($j+4),$x,$y,$x+17+8*rr($h),$y-2+$u*5);
     }
    }
    at(413,654,-.013,1,.49);
    my $i=0;
    for my $q(61,68,71,76,92){ring(a(0x802b23,.72),$i++%2?1.3:2.2,0,0,$q)}
    for my $j (0..15){
     at(0,0,$j*PI/8);
     my $l=$j%2?41:86;
     poly(0x812925,-7,12,0,-$l,8,12);poly(0xdeb565,0,-$l,8,12,0,8);
     line(0x603422,1,0,31,0,97);
     end();
    }
    end();
   }
   end();
  }
 }
 bez(0x7b3224,7,800,542,797,602,799,766,799,810);
 path(vgrad(767,891,0x922038,0xf55231,0x8a2434),'M794 778 L832 765 Q801 814 826 838 Q883 864 871 896 L842 880 829 900 Q845 855 800 851Z');
}
sub lamp {
 my ($x,$y,$s,$t,$q)=@_;
 at($x,$y,0,$s);
 ov(a(0x0b0c13,.7),-10,0,107,21);
 my $brass=hgrad(-58,57,0x381322,0x87622a,0xff9c32,0x6e2c20,0x281529,0xffb04c);
 path($brass,'M-95 0 Q-94 -21 -32 -20 L-35 -31 Q-28 -31 -18 -35 L-17 -99 Q-65 -119 -66 -142 L63 -142 Q57 -112 16 -99 L18 -31 Q44 -25 41 -19 Q77 -18 91 2 Q0 17 -95 0Z');
 for my $k(-19,-31,-98,-121,-141){ ov($brass,0,$k,$k<-116?75:43,8);ring(0xe49433,1,0,$k,$k<-116?75:43,8) }
 box(hgrad(-37,38,0xad5831,0xf7ba67,0xffdf8a,0xa5532a),-36,-311,72,167);
 ov(0xffca62,0,-309,36,10);
 for(-3..3){
  my $x=10*$_;my $y=-293+81*rr($_+$q);
  line(a(0xffdb8a,.79),4.7,$x,-311,$x,$y);
  ov(0xf9c278,$x,$y,3.2,4);
 }
 line($rope,3,0,-307,-4,-332);
 my $w=sin(19*$t+$q)*8+5*cos(38*$t);
 glow(0xff8029,.7,0,-324,198,221);
 glow(0xffaa29,.89,0,-334,82,123);
 form(vgrad(-399,-317,0xe87722,0xfffbab,0xffca47),0,-315,-28,-321,-8,-374,$w,-400,$w+7,-358,26,-323,0,-315);
 glow(0xfff6b1,.98,0,-346,25,60);
 end();
}
sub room {
 sky(0x131121,0x3b1d24,0x542625);
 for my $i (0..3){
  my $y=131+145*$i;
  for my $j (0..66){
   my $x=26*$j-14;my $h=rng(68,139);
   my $c=pick(0x4e2027,0x562629,0x4a3132,0x17232a,0x53453a,0x241b26);
   box(hgrad($x,$x+22,$c,blend($c,$gilt,.08),0x0e0e1a),$x,$y-$h,25,$h);
   for my $m(3,9,$h-15,$h-11){box(a($gilt,.27),$x,$y-$h+$m,21,2.7)}
  }
  box(vgrad($y,$y+25,0x55302a,0x210f17,0x080911),0,$y,1600,25);
 }
 for my $k(0..6){box(hgrad(0,14,0x211221,0x633223,0x241420),241*$k-18,-8,31,645)}
 box(a(0x0d101f,.53),0,0,1600,600);
 my $glass='M465 564 L465 171 C464 -133 1122 -91 1122 170 L1122 564Z';
 path(vgrad(8,566,0x16324b,0x1b7d92,0x64cac2,0xffc483),$glass);
 cut($glass);
 heavens(542,71,0xfffde1,256,.61);
 for my $i (1..19){cloud(455+rand(756),168+rand(314),56+rand(168),21+rand(36),0x1d7890,0x89d8c9,.61,$i)}
 for my $i(0..4){box(0x170e20,463+162*$i,-32,12,629)}
 for(84,265,437){box(0x1c1a28,452,$_,682,9)}
 ring(0x171325,12,793,467,445);
 end();
 draw(0x191125,28,$glass);draw(0xa26632,4,$glass);
 glow(0x2a979e,.43,779,305,713,376);
 box(vgrad(502,963,0x452022,0x9c4226,0x4d2426,0x271121),0,499,1600,420);
 for(1..680){
  my $x=rand(1643);my $y=rand(410)+497;
  ov(a(0x180e14,.03+rand(.24)),$x,$y,rand(191),.25+rand(1.42),.013*sin($_));
 }
 for (551,637,756,893){box(0x210d15,0,$_,1600,2.9)}
 glow(0x100f16,.82,795,767,1212,181);
 book();
}
sub sail {
 my ($x,$y,$w,$h,$t,$q)=@_;
 at($x,$y);
 my $r=sin($t*13+$q)*5;
 my $w1=-$w;my $s=$w*.62;my $d=$h*.8;
 my $p="M$w1 0 Q0 -8 $w 0 C".($w+39+$r)." ".(18+$r)." ".($s+56+$r)." $d ".($w+8)." $h Q4 ".($h-18)." ".($w1-33)." ".($h+3)." Q".($w1+23+$r)." $d $w1 0 Z";
 path(lg(-$w,0,$w,$h,0x9e5131,0xf2b963,0xffeb9a,0xe99f52,0xa24327),$p);
 cut($p);
 for my $i(-7..8){
  my $v=$w*$i/7;
  bez(a(0x924621,.37),1.2,$v,0,$v+44+$r,41,$v+19+$r,$h-21,$v-6,$h+11);
  bez(a(0xfff4c2,.41),1.1,$v+2,0,$v+46+$r,41,$v+21+$r,$h-21,$v-4,$h+11);
 }
 if($q==4){
  at(11,$h*.42,0,.74);
  for(-1,1){at(0,0,0,$_ ,1); path(0xad3226,'M0 43 Q-3 6 16 -11 L50 -26 Q42 2 20 4 Q30 7 42 4 Q31 22 11 14 L6 37Z');end()}
  poly(0x952e22,-4,11,0,-42,5,11,0,44);
  end();
 }
 end();draw(a(0x653220,.83),1.6,$p);
 line($rope,5,-$w-13,0,$w+19,0);line($gilt,1.2,-$w-9,-1,$w+23,-1);
 end();
}
sub ship {
 my ($t,$wind)=@_;
 # Booms, stays and shrouds.
 my @masts=([-143,-319,71],[-15,-434,94],[123,-351,63]);
 line($rope,7,146,-36,327,-151);
 line($rope,1.5,-231,-99,-143,-319,-15,-434,123,-351,327,-151);
 line(0xffbd64,1.6,-230,-84,-143,-264,-15,-359,123,-311,291,-137);
 for my $m(@masts){
  my ($x,$y,$w)=@$m;
  line($rope,9,$x,-61,$x,$y);line(0xcb7e37,2.6,$x+2,-69,$x+2,$y);
  for my $i(-3..3){
   line(a($rope,.84),1.48,$x,$y+57,$x+$i*18,-52);
  }
  for my $i(0..23){
   my $u=$i/23;
   line(a($rope,.76),1,$x-54*$u,lerp($y+53,-51,$u),$x+54*$u,lerp($y+53,-51,$u));
  }
  at($x,$y);
  my $q=14*sin(18*$t+$x);
  form(lg(-94,0,0,11,0x92203a,0xe54324,0x861a26),0,1,-51,$q,-58,-$q,-109,$q,-84,-$q+29,-51,29+$q,0,23);
  line(0xfcbd55,1.5,0,2,-23,4,-74,8);
  jewel(0,-2,4,0xf6a638);end();
 }
 for my $i(0..2){
  my ($x,$y,$w)=@{$masts[$i]};
  my $h=(-$y-106)/3;
  for my $j(0..2){sail($x,$y+42+$h*$j,$w*(.53+.22*$j),$h*.95,$t,3*$i+$j)}
 }
 path(lg(122,-31,307,-228,0xe88638,0xffdc8a,0xb75226),'M147 -311 L309 -148 Q245 -93 197 -78 Q222 -148 147 -311Z');
 draw($rope,2,'M147 -311 L309 -148 193 -67');
 my $hull='M-241 -127 Q-134 -77 -82 -74 Q60 -53 236 -106 L300 -143 Q259 -113 219 -17 Q203 15 164 37 L-145 48 Q-205 13 -241 -127Z';
 path(vgrad(-111,36,0xa05629,0x5f2b20,0x1a151f,0x171729),$hull);
 cut($hull);
 for my $j(0..22){
  my $y=-124+8*$j;
  bez(a(0xffb05c,.39),.87,-247,$y,-114,54+$y,111,52+$y,270,$y-8);
 }
 for my $q (0..15){
  my $x=-197+27*$q;my $y=-34-31*($x/216)**2;
  box(0x130e19,$x-9,$y-6,18,15);box(0xffbb46,$x-6,$y-4,13,11);
  box(0x372029,$x,$y-7,2,18);
  glow(0xff9032,.38,$x,$y,21);
 }
 end();
 draw($gilt,4.7,'M-240 -125 Q-110 -70 -31 -69 Q126 -65 243 -111 L295 -142 M-228 -87 Q-77 -17 239 -84');
 for(0..39){my $x=-223+11.8*$_;my $y=-69-44*($x/220)**2;line($rope,2.6,$x,$y+4,$x,$y-16)}
 bez($rope,2.7,-224,-130,-129,-68,121,-70,251,-133);
 path(0x572027,'M-246 -154 L-174 -128 -165 -92 -237 -108Z');
 for(0..5){box(0xffbe59,-238+11*$_,-143+3*$_,7,19)}
 line(0xffc362,4,-253,-155,-168,-129);
 jewel(239,-99,12,0x1ddfc6);
}
sub wave {
 my ($t,$k,$o,$r)=@_;
 my $w=(305+43*$k)*$o;my $y=591+$k*25;my $mid=650+187*$t;
 $y-=11 if $k==4;
 my @pts;
 for my $j(-100..100){
  my $u=$j/100;my $q=(1-$u*$u)**.69;
  my $x=$mid+$w*$u;
  my $h=$q*(23*sin($x*.018-14*$t+$k*1.6)+7*sin(.068*$x+20*$t+6*$k)-($k<=3?49:$k==4?61:42));
  push @pts,$x,$y+$h;
 }
 my @base;
 for my $j (0..94){
  my $q=$j*PI/94;
  push @base,$mid+$w*cos($q),$y+sin($q)*(50+4*sin(17*$q+7*$t)+2.7*cos(49*$q-13*$t));
 }
 poly(vgrad($y-102,$y+63,0x8af9cf,0x086075,0x0c2b46),@pts,@base);
 line(a(0x519b9f,.67),2,@base);
 line(a(0xacffe3,.83),3,@pts);
 for(0..83){
  my $i=2*int(rr($_+91*$k)*199);
  my ($x,$y)=@pts[$i,$i+1];
  my $v=frac(rr($_)+$t*2.1);
  ov(a(0xfbffee,(1-$v)*.83),$x+rr(28*$_)*17,$y-$v*54*rr(17*$_),2+rr($_+33)*6,1+2*rr($_+4));
 }
}
sub paint {
 my $t=shift;
 unless(_cache(0)){srand(413);room();_cache(0,1)}
 lamp(154,587,.94,$t,7);lamp(1470,613,1.4,$t,14);
 lamp(52,766,.61,$t,23);
 my $o=smooth(.028,.66,$t);
 my $size=.57+.61*$o;
 my $w=.61+.43*$o;
 glow(0x2ac8d9,.58,811,612,578*$w,226);
 for my $k(0..3){wave($t,$k,$w,$o)}
 my $x=602+355*$t;my $y=644+13*sin(14*$t);
 glow(0x1a5679,.57,$x,$y,182*$size,161*$size);
 at($x,$y,.068*sin(14*$t+.39)-.14*bump($t,.37,.13),$size);
 ship($t,$o);end();
 for my $k (4,5){wave($t,$k,$w,$o)}
 for(1..280){
  my $q=$_*11;my $u=frac(rr($q+3)+$t*(1.64+rr($q)));
  my $px=650+187*$t+(rr($q+1)-.5)*945*$w;
  my $py=710+rr($q+2)*38-17*abs($px-790)/495;
  ov(a(0xe5ffdf,.85*(1-$u)),$px+61*$u,$py-43*$u*rr($q+4),3.2+9*rr($q),.5+1.3*rr($q+5));
 }
 for my $k (-1,1){
  my $u=$x+$k*168*$size;
  glow(0xc8fff3,.25,$u,632,114,35);
 }
 for my $i (0..411){
  my $u=frac(rr($i+3)+$t*(.83+rr($i+8)));
  my $p=$x+199*$size;
  my $x1=$p+$u*161*rr(17*$i);
  my $y1=$y+12-389*$u*(1-$u)*rr(55*$i)+42*$u;
  ov(a(0xbaffef,.89*(1-$u)),$x1,$y1,1.1+2.2*rr(77*$i),1.7+4*rr(17*$i),-.62+$u);
 }
 glow(0xffb448,.31,$x-114,$y-179,227,306);
 birdflight(1310-868*$t,219-94*$t,8,24+17*$t,$t,524,0xfff6dc);
 motes($t,314,30,0xffd47b,3,144,-273,.86,1);
 # A brass compass, an inkwell and hand-barbed quill occupy the near plane.
 at(1444,848,-.18,1,.64);
 ov(0x160e17,19,24,137);
 ov(hgrad(-130,129,0x64301f,0xe3a249,0x4a2219,0xffbc55,0x62201f),0,0,127);
 ov(0x251526,0,-9,113);
 for(90,102,108){ring($gilt,2,0,-9,$_)}
 for(0..63){
  at(0,-9,TAU*$_/64);
  line($gilt,$_ % 8 ? 1.4:4,0,100,0,$_ %8?88:67);
  end();
 }
 at(0,-9,$t*.38+.58+.32*sin(18*$t)*(1-$t));
 poly(0xec5539,-12,0,0,-91,12,0);
 poly(0xffe094,-12,0,0,91,12,0);jewel(0,0,11,0xfda245);end();end();
 at(157,815,-.32);
 for(0..129){
  my $u=$_/129;my $v=sin(PI*$u);my $x=-68*$u*$u;my $y=-382*$u;
  my $c=blend(0x6b3131,0xffd77b,rr($_*5)*.76);
  fibre($c,4.7,$x,$y,$x+11*$v,$y-23,$x+61*$v,$y-42,$x+72*$v,$y-45-rr($_)*11);
  fibre($c,4.5,$x,$y,$x-16*$v,$y-17,$x-31*$v,$y-51,$x-41*$v,$y-65+rr($_)*13);
 }
 fibre(0xffc567,6,0,0,0,-71,-12,-256,-70,-416); end();
 ov(a(0x0c0711,.85),132,850,104,21);
 path(hgrad(58,213,0x140f21,0x30203a,0x171428,0x0f0e17,0x583328),'M55 834 L63 768 102 749 99 723 178 723 181 749 213 768 215 833 Q187 862 55 834Z');
 ring($gilt,6,139,723,42,11);
 draw(a($gilt,.77),4,'M55 829 Q146 865 215 829 M103 742 L179 742');
 shine(0xff7b32,.38,102,737,183,147);
 return (.63,1.28,.67,.41,.66);
}
1;
