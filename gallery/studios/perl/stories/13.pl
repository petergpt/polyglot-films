use v5.32;
use strict;
use warnings;
# The last train through the polar night. A finite point on the track
# projects to the same line for bridge stones, wheel centres and smoke.
my $ice=0x6affa9;
my $lamp=0xffbf52;
my $ink=0x0a1029;
my $angle=.164;
sub sx { -629+1376/(1-$_[0]/2720) }
sub sy { 434+$_[0]*.1655 }
sub screen {
 my $d=shift;my $x=sx($d);return ($x,sy($x),($x+629)/1376);
}
sub range {
 my ($x,$y,$w,$h,$s,$a,$b,$c,$snow)=@_;
 my $u=$w/500;
 at($x,$y,0,$u,$h/400);
 my $outline='M-603 432 L-442 365 -382 288 -346 276 -290 175 -210 216 -174 139 -120 141 -72 81 -48 88 0 0 34 31 60 26 141 129 167 116 231 236 287 202 356 263 471 304 611 427Z';
 path(lg(-273,86,311,474,$a,$b,$c),$outline);
 cut($outline);
 for my $j(0..73){
  my $q=$s+$j*47;
  my $x=rr($q)*966-472;
  my $z=rr($q+1);my $y=326*rr($q+3);
  poly(a(blend($b,$c,$z),.72),$x,$y,$x-31-$z*81,$y+143,$x-136,$y+211,$x-67,$y+221,$x+4,$y+88);
 }
 for my $j(0..52){
  my $q=11*$j+$s;my $v=rr($q);
  my $x=rr($q+1)*871-464;
  my $y=31+abs($x)*.79;
  poly(lg($x,$y-33,$x-91,$y+127,a($snow,.82*$v),a($snow,.09)),$x+22,$y-41,$x-63,$y-54,$x-112,$y+86,$x-89,$y+73,$x-107,$y+142,$x-62,$y+56,$x-58,$y+79);
 }
 path(a($snow,.52),'M-205 -8 L88 -81 0 0 -31 107 -36 78 -68 157 -103 156 -151 242 -111 115 -141 140Z');
 path(a($snow,.53),'M55 19 L203 82 144 151 136 129 110 144 73 69 81 99 45 75Z');
 for my $j(0..52){
  my $q=61*$j+$s;my $x=rr($q)*841-428;
  my $y=28+abs($x)*.69-rr($q+1)*52;
  my $r=14+87*rr($q+7);
  poly(a($c,.26*rr($q+3)),$x,$y,$x+14,$y+41,$x+81,$y+$r,$x-5,$y+$r*.82);
  poly(a($snow,.34*rr($q+5)),$x,$y,$x-11,$y+31,$x-38,$y+$r*.43,$x-26,$y+$r*.46,$x-79,$y+$r,$x+9,$y+36);
 }
 for my $i(0..526){
  my $q=$s+$i*19;my $x=814*rr($q)-449;my $y=408*rr($q+1);
  my $d=5+44*rr($q+2);
  line(a($snow,.31*rr($q+4)),.62+rr($q+5),$x,$y,$x-$d*.47,$y+$d);
 }
 end();end();
}
sub pole {
 sky(0x091232,0x142e56,0x396a8b,0xd58e99,0x254262);
 heavens(3244,18,0xd5f8ff,471,.91);
 disc(1206,178,101,0xffffd0,0xffe79d,0xffcd90,1);
 for my $i(0..38){
  cloud(1750*rr(53*$i)-88,181+217*rr(31*$i),81+205*rr(11*$i),17+23*rr(47*$i),0x436689,0xfeabc5,.43,$i);
 }
 for my $j(0..9){
  my $x=$j*231-291;my $y=237+166*rr($j);
  range($x,$y,288+218*rr(11*$j),482-$y*.31,91*$j,0x9eaed7,0x375783,0x203d64,0xc4dbe3);
 }
 range(668,187,472,488,127,0x394f81,0x264569,0x091d40,0xc7e5e4);
 range(1297,319,507,487,347,0x223f60,0x1e3562,0x0c1430,0x93baca);
 range(309,295,366,523,917,0x1d485d,0x102443,0x0e132b,0x5ba09f);
 glow(0x5baac1,.7,919,622,1702,305);
 mountain(vgrad(546,878,0x133354,0x071027),679,269,37,.85);
 for my $j(0..219){
  my $x=rr(14*$j)*1600;
  my $y=838+47*sin($x*.009)+71*rr(71*$j);
  my $r=rr(11*$j);
  ov(a($lamp,.94*$r),$x,$y,1+2*$r);
  glow(0xff804a,.47*$r,$x,$y,16);
 }
}
sub aurora {
 my $t=shift;
 for my $k(0..1){
  my @pts;
  for my $j (0..441){
   my $x=4*$j-67;
   my $q=$x*.005+2.61*$t+$k*.43;
   my $y=114+104*sin($q)-58*sin(1.64*$q)+13*cos($q*4.1+$t*.8)-51*$k;
   my $s=.4+.54*(.5+.5*sin($q+.67));
   my $p=blend(0x27ffc3,0x8477ff,.16+.76*(.5+.5*sin(1.6*$q)));
   my $h=144+111*rr(19*$j+$k)+77*$k;
   my $a=.021+.46*rr(41*$j+$k);
   my $g=linear($x,$y,$x+71,$y-$h,0,$p,0,.14,$p,$a*$s,.76,0x6434b1,.27*$a*$s,1,$p,0);
   poly($g,$x-2,$y,$x+6,$y+7,$x+129,$y-$h,$x+104,$y-$h);
   push @pts,$x,$y-9;
  }
  line(a(0x94f5d2,.24),1.3,@pts);
 }
}
sub pier {
 my ($d,$t,$front)=@_;
 my ($x,$y,$s)=screen($d);
 my ($v,$w,$r)=screen($d+342);
 my $u=smooth(-738,-136,$front-$d);
 return if $u<.001;
 my $forming=1-$u;
 my $c=blend(0x1c3f5e,0x7cffed,$forming);
 my $bright=blend(0x91bddd,0x92fff2,$forming);
 my $width=$v-$x;
 my $scale=$width/170;
 at($x,$y+494*$forming,$angle,$scale,$s);
 my $b='M0 19 L172 19 172 740 148 740 145 163 C134 21 41 32 27 163 L24 740 0 740Z';
 path(vgrad(13,508,$c,0x163553,0x061627),$b);
 cut($b);
 for my $j(0..42){
  my $y=$j*15;
  line(a($ink,.53),1.7,0,$y,189,$y);
  for my $k(0..7){my $x=$k*28+($j%2?14:0);line(a($ink,.41),1,$x,$y,$x,$y+14)}
 }
 end();
 draw(blend(0x11223e,0x7fd5dd,$forming),9,'M26 615 L28 159 C41 32 134 28 145 163 L148 565');
 draw($bright,2.1,'M19 615 L21 159 C39 23 138 15 151 163 L158 565');
 draw(a($bright,.51),2,'M6 551 L9 158 0 79 M160 142 L167 516');
 for my $j(0..12){
  my $a=PI*$j/12;my $x=83-65*cos($a);my $y=157-98*sin($a);
  line($bright,2.3,$x,$y,$x-21*cos($a),$y-23*sin($a));
 }
 box(vgrad(8,39,0x93fcdf,$c,0x092542),-5,7,183,37);
 box(0x0e1729,-4,-1,181,11);
 for(0..21){line(0x42778d,2.6,$_ *8,9,$_ *8,17)}
 line($bright,3,-4,0,177,0);
 for my $i(0..17){
  my $u=$i/18;
  box($ink,$u*170,-26,1.6,26);
 }
 line($ink,1.9,0,-24,170,-24);
 if($u>.03){
  for my $j(0..9){
   my $x=17.3*$j;
   fibre(a($bright,.91),5,$x,45,$x+2,61,$x,59,$x+1,53+47*rr($d+21*$j));
  }
 }
 if($forming>.001){
  glow(0x75ffde,.91*sqrt($forming),81,14,177,161);
  shine(0xbbfff5,.91*$forming,81,37,146,61);
 }
 end();
}
sub wheel {
 my ($x,$y,$r,$phi)=@_;
 at($x,$y,$phi,$r*.01);
 ov(0x0c0f1c,0,0,104);
 ring(0xd89154,11,0,0,92);
 for(0..11){at(0,0,TAU*$_/12);line(0xa3322a,11,0,0,0,87);end()}
 jewel(0,0,22,0xb85b31);
 end();
}
sub cab {
 my ($d,$l,$t,$engine)=@_;
 my ($x,$y,$s)=screen($d);my ($u,$v,$r)=screen($d-$l);my $g=($s+$r)*.5;
 return if $x< -97;
 my $w=$engine?423:316;
 my $sx=($x-$u)/$w*1.01358;
 my $sy=$g*.886;
 at($u,$v,$angle,$sx,$sy);
 my $q=$d/68;
 box(0x140f1c,-27,-55,$w+35,8);
 box(0x81573a,-27,-55,$w+35,3);
 if($engine){
  # Animated coupling rods follow the crank pins.
  my $r=43;
  my @xy;
  for my $j(0..2){
   my $x=95+98*$j;
   wheel($x,-$r,$r,$q);push @xy,$x+19*cos($q),-$r+19*sin($q);
  }
  wheel(364,-22,22,$q*1.94);
  line(0x773128,12,@xy);line(0xf9b568,5,@xy);
  for(0..2){jewel($xy[2*$_],$xy[2*$_+1],5,0xffd684)}
  box(vgrad(-181,-59,0x650e26,0xe02b23,0x8f101d,0x290d22),63,-169,311,99);
  for(0..7){
   my $x=97+38*$_;
   box(hgrad($x,$x+14,0x562226,0xffcb72,0xb96127,0x271423),$x,-168,14,98);
  }
  box(0x211226,3,-81,381,15);
  box(0xf89046,0,-78,383,4);
  box(0x891729,8,-231,126,153);
  box(0x321331,1,-243,140,17);
  box(0xf9772e,1,-236,141,5);
  for my $j(0..2){
   my $x=33+$j*34;
   box($ink,$x-12,-208,28,66);
   box(vgrad(-196,-154,0xff9040,0xffec87),$x-9,-204,22,57);
   glow(0xff7b24,.69,$x,-168,37,46);
  }
  for my $j(0..7){box(0xf08537,13+$j*16,-113,9,13)}
  for my $j(0..2){
   my $x=21+$j*34;
   line(0x56192a,1.4,$x,-189,$x+25,-189);
   line(0x56192a,1.4,$x+12,-183,$x+12,-146);
  }
  ov(0x301527,62,-164,7,8);box(0x241427,53,-160,19,15);box(0x241427,52,-172,21,4);
  line(0xf2ab57,2.1,19,-91,116,-91);
  for my $i(0..15){
   my $x=12+7*$i;
   ov(0xffca69,$x,-135,1.46);
   ov(0x502536,$x,-100,1.5);
  }
  for my $x(191,253){
   ov(0x822125,$x,-173,24,32);
   box(lg($x-26,-131,$x+33,-131,0x751423,0xf59640,0x7a1d21),$x-25,-189,50,32);
   box(0xecc372,$x-28,-163,56,4);
  }
  my $c=hgrad(279,357,0x101126,0x8e443a,0x2f1e2f,0x120e1f);
  path($c,'M301 -148 L294 -221 277 -238 277 -261 361 -261 361 -238 343 -221 337 -148Z');
  for(-261,-252,-239,-211,-177){my $v=$_< -216?46:26;box(0xb74f29,318-$v,$_,2*$v,5);box(0xfbc476,318-$v,$_+1,2*$v,1)}
  line(0x8c3f21,9,126,-138,367,-138);
  line(0xffc359,3,126,-139,367,-139);
  for my $i (0..8){
   my $x=136+27*$i;
   line(0x553026,2.2,$x,-149,$x,-125);
   jewel($x,-139,3.6,0xffc87b);
  }
  for my $i (0..24){ov(0xffc969,132+10*$i,-88,1.7)}
  ov(0x160f23,375,-119,26,56);ring(0xde8039,6,375,-119,24,55);
  jewel(389,-139,18,0xffd951,0xa84f23,0xfefee3);
  poly(0x9a1424,364,-49,397,-54,448,-3,404,-3);
  for(0..5){line(0xde7836,4,366+6*$_,-48,406+8*$_,-6)}
  poly(linear(391,-126,1062,-140,0,0xffce7a,.72,1,0xffd884,0),389,-149,1217,-247,1195,12,389,-127);
  glow(0xffbe4b,.92,397,-139,143,113);
 }else{
  wheel(49,-29,28,$q*1.53);wheel(258,-29,28,$q*1.53);
  box(vgrad(-196,-54,0x671126,0xc32b26,0x842124,0x4c1728),5,-199,306,159);
  box($ink,0,-211,317,19);
  box(0x567890,1,-211,312,6);
  box($ink,0,-46,319,11);
  box(0xe99040,6,-91,302,6);
  box(0xffc369,6,-66,302,2);
  for my $i(0..6){
   my $x=22+$i*42;
   box(0x642032,$x,-82,32,14);
   ov(0xe19140,$x+16,-75,6,4);
   box(0xe19350,$x-4,-185,1.6,126);
  }
  for(0..6){
   my $x=27+42*$_;
   box(0x391523,$x-12,-181,36,71);
   box(vgrad(-173,-123,0xec6b2c,0xffcb53,0xfff5b2),$x-9,-177,29,63);
   line(0x653629,2,$x-9,-156,$x+21,-156);
   if($_%3){
    ov(0x552328,$x+3,-129,6,9);
    ov(0x552328,$x+2,-115,11,9);
   }
   glow(0xff8e2a,.46,$x,-143,36,52);
  }
 }
 end();
}
sub cloudpuffs {
 my ($d,$t)=@_;
 for my $j(reverse 0..176){
  my $q=17*$j;
  my $a=frac($j/177+$t*1.21);
  my $s=$d-1480*$a;
  my ($xf,$yf,$sf)=screen($s);
  my ($xr,$yr,$sr)=screen($s-670);
  my $sx=($xf-$xr)/423*1.01358;
  my $sy=.443*($sr+$sf);
  my $x=$xr+318*$sx*cos($angle)+261*$sy*sin($angle);
  my $y=$yr+318*$sx*sin($angle)-261*$sy*cos($angle);
  my $v=$t*11-$a*16;
  my $r=(18+$a*103)*$sf*(.51+.61*rr($q));
  my $px=$x-168*$a+(sin($v)*27+62*(rr($q+11)-.5))*$a;
  my $py=$y-367*$a**.73+26*$a*sin($v*.81)+$r*(rr($q+8)-.5);
  my $c=blend(0x6390b1,0xe2f5f8,rr($q+14));
  my $m=(1-$a)**1.05;
  glow($c,.31*$m,$px,$py,2.17*$r,1.7*$r);
  ov(a($c,.16*$m),$px,$py,$r,$r*.82);
 }
}
sub paint {
 my $t=shift;
 unless(_cache(0)){srand(92);pole();_cache(0,1)}
 aurora($t);
 my $d=-1219+2184*$t;
 my ($x,$y,$z)=screen($d);
 for my $j(-14..6){pier(342*$j,$t,$d)}
 # Sparks from the moving front of the bridge.
 for my $j(0..333){
  my $q=51*$j;
  my $u=frac(rr($q)+$t*2.61);my $p=$d+137+553*rr($q+3);
  my ($x,$y,$s)=screen(min($p,1600));
  my $v=$y+474*$u*$u-196*$u*rr($q+2);
  my $o=(1-$u)*.81;
  ov(a($ice,$o),$x,$v,1+rr($q+7)*2.1);
  glow(0x47ffda,.48*$o,$x,$v,16);
 }
 for my $j(reverse 1..8){cab($d-672-516*($j-1),515,$t,0)}
 cab($d,670,$t,1);
 cloudpuffs($d,$t);
 for my $k(-1,1){
  at(822+$k*876-71*$t,939,0,-$k,1);
  for my $i(1..24){
   my $u=rr(13*$i);my $h=82+(1-$u)*rr(41*$i)*482;
   pine(324*$u,36,$h,0x06162b,$k+41*$i,a(0x98dbdb,.29),.04*sin($i));
  }
  end();
 }
 motes($t,736,23,0xeefff9,2.7,-355,428,.79,1);
 return (.56,1.04,.52,.44,.51);
}
1;
