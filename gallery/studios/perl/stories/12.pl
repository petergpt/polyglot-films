use v5.32;
use strict;
use warnings;
# The village recoils with its carrier when an acorn lands on the bough.
my $cream=0xffebac;my $red=0xb83720;my $wood=0x612543;
sub maple {
 my ($x,$y,$s,$c,$theta)=@_;
 at($x,$y,$theta,$s);
 path(lg(-24,-26,43,41,blend($c,0xffdc73,.53),$c,0x90223a),
 'M0 42 L-26 45 -21 34 -57 14 -42 11 -47 -17 -24 -8 -27 -34 -11 -26 0 -58 12 -28 24 -36 22 -10 48 -17 41 6 57 15 22 30 26 42Z');
 draw(a(0x88321e,.8),1.4,'M0 71 L0 -41 M0 31 L-41 -9 M0 29 L36 -9 M0 18 L20 -25 M0 7 L-15 -25');
 end();
}
sub grove {
 sky(0x57733c,0xacc95a,0xf8c25f,0xf0822c,0x694027);
 for my $j(1..44){
  my $x=rr(17*$j)*1800-70;my $r=29+128*rr(41*$j);
  my $c=blend(0x381923,0x7f5f37,rr(71*$j));
  bez(a($c,.16*rr($j)+.12),$r,$x-123,-93,$x-67,232,$x+54,461,$x+11,923);
 }
 for my $j(0..823){
  my $x=rng(-129,1722);my $y=rng(-33,740);
  my $c=pick(0xffe064,0xfff395,0xff8b29,0xb19f1c,0xff9c24,0x627725);
  my $r=rand(73)+9;
  ov(a($c,.043+rand(.19)),$x,$y,$r);
  glow($c,.21,$x,$y,$r*1.59);
 }
 glow(0xffefb4,.84,1119,82,461,491);
 glow(0x70491a,.49,1141,541,539,377,-.12);
 for(0..25){
  my $x=1121+rr($_+7)*419;
  poly(vgrad(0,810,a(0xfffbb5,.13),a(0xffe28b,0)),$x,0,$x+92,0,$x-431,832,$x-653,832);
 }
 for my $k(-1,1){
  at(800+$k*806,-14,0,-$k,1);
  my @tips;my $cb=sub{push @tips,[@_]};
  branch(0x573421,-43,37,151,.17,22,4,15+$k,$cb);
  for my $a(@tips){
   for(0..7){maple($a->[0]+rng(-71,69),$a->[1]+rng(-45,53),rng(.31,.96),pick(0xf19819,0xd83924,0x948720,0xc35721),rng(1.56,5))}
  }
  end();
 }
}
sub bark {
 my ($t)=@_;
 box(vgrad(716,924,0xa3833b,0x834528,0x41212b),0,721,1600,273);
 for my $j(1..532){
  my $x=rr(11*$j)*2043-241;my $y=754+rr(31*$j)*148;
  my $c=blend(0x311425,0xb8703c,rr($j));
  my $w=43+rr($j+5)*256;
  fibre(a($c,.68),2+11*rr(21*$j),$x,$y,$x+$w*.36,$y+16,$x+$w*.68,$y-9,$x+$w,$y);
 }
 for my $j(0..2011){
  my $x=1670*rr($j*41)-35;my $y=726+22*sin($x*.014)+39*rr($j+7);
  my $w=8+18*rr($j);
  my $c=blend(0x234122,0x83972f,rr(27*$j));
  ov($c,$x,$y,$w,5+11*rr($j+1));ov(a($cream,.52),$x-4,$y-6,1+$w*.21,2.4);
 }
}
sub home {
 my ($x,$y,$s,$r,$t,$q)=@_;
 at($x,$y,$r,$s);
 box(hgrad(-47,47,0x904122,0xffcd80,0xffecaa,0xa14d27),-47,-86,94,96);
 for my $k(-2..2){box(0x663121,19*$k,-92,4,102)}
 for(-77,-42,-8){box(0x693021,-48,$_,96,5)}
 box(0x7a2f1f,24,-143,14,59);
 box(0x8c3e22,21,-143,20,6);
 for my $j(0..10){
  my $u=frac(rr($q+52*$j)+$t*1.41);
  glow(0xfffcda,.56*(1-$u),28-54*$u+19*$u*sin(8*$t+$j),-144-91*$u,11+32*$u,29);
 }
 my $roof='M-69 -69 L0 -157 69 -75 Q0 -52 -69 -69';
 path(lg(-52,-143,65,-47,0x8c2332,0xcf4120,0xff922a,0x9b271e),$roof);
 cut($roof);
 for my $i(0..7){
  my $y=-151+$i*12;
  for my $j(-4..4){
   my $x=$j*18-9*($i%2);
   bez(a(0x651f23,.72),1.2,$x,$y,$x,$y+9,$x+17,$y+9,$x+17,$y);
   line(a(0xffcd65,.76),1.3,$x+5,$y+7,$x+11,$y+7);
  }
 }
 end();draw(0x672524,3.5,$roof);
 for(-28,28){
  at($_,-34);path(0x472238,'M-12 18 L-12 -12 Q0 -25 12 -11 L12 18Z');
  box(0xffcd50,-9,-11,18,26);box(0x4c2723,-1,-14,3,29);box(0x4c2723,-10,1,21,3);end();
 }
 ring(0x733226,4,0,-99,14);ov(0xe8bb55,0,-99,11);line($wood,2,0,-110,0,-88);line($wood,2,-10,-99,10,-99);
 end();
}
sub town {
 my ($t,$hit)=@_;
 my @h=([-209,-111,.66,-.15],[-149,-151,.83,-.12],[-25,-167,1.02,.04],[123,-173,.83,.12],[192,-138,.56,.21]);
 for my $i(0..$#h){home(@{$h[$i]},$t,$i*31)}
 at(66,-204,.04,.91);
 path(hgrad(-47,46,0xb04d29,0xfad796,0xffce7c,0x992e21),'M-49 11 L-28 -118 27 -118 46 11Z');
 path(0x9f2735,'M-48 -117 Q0 -221 48 -117Z');
 box($wood,-48,-118,96,6);
 for(-1,1){box(0x492829,$_ *14-7,-62,14,23)}
 at(0,-104,$t*8.42+.17);
 for my $i(0..3){
  at(0,0,$i*PI/2);
  line(0x442433,4.2,0,0,0,-112);
  path(lg(0,-101,19,-36,0xffebad,0xffca58,0xc4432d),'M0 -107 L29 -107 17 -33 0 -33Z');
  draw(0x74321f,1.7,'M0 -107 L29 -107 17 -33 0 -33Z');
  for(1..6){my $y=-117+$_*12;line(0x99382b,1,1,$y,29-$_*1.84,$y)}
  end();
 }
 jewel(0,0,13,0xfb9231);end();end();
 for my $j(0..21){
  my $x=$j*23-262;my $v=abs($x)/267;
  my $y=-168+$v*$v*89;
  box(0x51372b,$x,$y-36,3.1,66);
  line(0x4e2724,3,$x,$y-33,$x+23,-201+(($x+23)/267)**2*89);
  if($j%3==0){ov(0xffdb52,$x,$y-38,3.1)}
 }
}
sub shell {
 my ($t)=@_;
 my $s='M239 168 C154 274 -39 250 -181 198 C-311 145 -337 -21 -252 -132 C-157 -255 98 -273 214 -142 Q328 -13 239 168Z';
 path(rg(104,-89,416,0xe8702b,0x9f391c,0x592134,0x261832),$s);
 cut($s);
 my @xy;
 for my $j (reverse 0..402){
  my $q=$j/402;my $a=$q*TAU*2.44+.64;
  my $r=24+321*$q**2.47;
  my $x=-23+$r*cos($a);my $y=15+$r*sin($a)*.84;
  my $w=.24+$q*.91;
  push @xy,$x,$y;
  my $h=$r+113*$w;
  my $c=blend(0xdf5527,0xffbf41,.51+.48*sin($a-2));
  line(a($c,.41),4*$w,$x,$y,-23+$h*cos($a+.14),15+$h*.84*sin($a+.14));
  if($j%2==0){line(a(0x45152b,.46),1.7,$x,$y,-23+$h*cos($a+.16),15+$h*.84*sin($a+.16))}
 }
 line(0x2b192b,17,@xy);line(0xeba94c,8,@xy);line(0x873b21,3,@xy);
 for my $i(0..33){
  my $q=$i/33;
  my $a=$q*TAU*1.41-.09;my $r=71+151*$q;
  my $x=-21+$r*cos($a);my $y=14+$r*sin($a)*.82;
  my $v=8+13*$q;
  ov(0x371931,$x,$y,$v+1);
  ring(0xffb63a,3,$x,$y,$v-1);
  ov(0xffdf74,$x,$y,$v*.66);
  line($wood,2.2,$x,$y-$v*.68,$x,$y+$v*.68);
  line($wood,2.2,$x-$v*.7,$y,$x+$v*.7,$y);
  glow(0xffb637,.42+.52*smooth(.59+.22*$q,.78+.21*$q,$t),$x,$y,$v*2.9);
 }
 for my $j(0..361){
  my $x=623*rr(71*$j)-347;my $y=480*rr(53*$j)-245;
  ov(a($cream,.42*rr($j+6)),$x,$y,1+3*rr(11*$j)**2,1.31);
 }
 glow(0xffcc6c,.47,161,-131,178,131);
 end();
 draw(0x9d4229,4.2,$s);
 # Curving stone and timber terrace.
 draw(0x3b2425,28,'M-262 -87 Q-22 -226 223 -107');
 draw(0xf6bb6a,5,'M-262 -94 Q-22 -233 223 -114');
 for my $i(0..43){
  my $u=$i/43;my $x=-267+$u*490;my $y=-87-251*$u*(1-$u)-21*$u;
  blade(0x525d21,$x,$y,-1.32+.51*sin($i),6+24*rr($i),8,4);
 }
}
sub snail {
 my ($t,$dip)=@_;
 my $q=sin(12*$t);
 my $x=493+221*$t-67*smooth(.41,.91,$t);
 my $y=469+4*$q+14*$dip;
 ov(a(0x38141e,.6),$x-45,753,542,16);
 at($x,$y,0);
 my $shape='M-524 269 C-458 232 -258 182 -141 188 Q126 163 247 164 Q347 183 365 89 Q401 21 462 71 C518 129 447 192 404 243 Q357 301 -524 269Z';
 path(vgrad(52,281,0xac4c22,0xf2a93e,0xee862e,0xb34628,0x642526),$shape);
 draw(0x84371e,2.4,$shape);
 cut($shape);
 for my $i (0..9){
  for my $j (0..71){
   my $u=$j/71;my $x=-464+932*$u;my $y=111+18*$i+21*sin(11*$u+12*$t);
   my $c=blend(0xcd5932,0xffbd4f,rr(81*$j+$i*73));
   ov(a($c,.41),$x+3*sin($t*9+$j),$y,5+3*rr(81*$i+$j),3.6+rr(13*$i+55*$j)*3.3);
  }
 }
 end();
 my @foot;
 for my $i(0..103){
  my $u=$i/103;my $x=-482+873*$u;my $y=263+5*sin(31*$u-14*$t)-4*$q;
  push @foot,$x,$y;
 }
 line(0x6d2d28,18,@foot);line(0xef9539,7,@foot);
 fibre(0x622330,16,-482,264,-498,265,-516,269,-533,271);
 fibre(0xf6a249,5,-482,264,-498,265,-516,269,-533,271);
 for my $k(-1,1){
  my $u=425+$k*24;my $v=81;
  my $x=473+$k*76+27*sin($t*5+1.4*$k)-83*$dip;
  my $y=-105+55*$k-11*sin(8*$t+$k)+77*$dip;
  my @p=($u,$v,$u+17*$k,21,lerp($u,$x,.73),$y+51,$x,$y);
  fibre(0xb65029,46,@p);fibre(0xf2a136,38,@p);
  bez(0x943823,17,@p);bez(0xe99a2d,14,@p);bez(0xffcd6e,3,@p);
  ov(0xed992f,$u,$v,21,15);
  ov(0xb34a24,$x,$y,27);ov(0xffcc62,$x+2,$y-2,23);
  ov(0x39132b,$x+6,$y+2+9*smooth(.22,.43,$t),14);
  ov(0xffeff4,$x+11,$y-5+9*smooth(.22,.43,$t),5.1);
  ov(0xffdf98,$x+4,$y+8+9*smooth(.22,.43,$t),2.1);
 }
 bez(0x762623,4.8,409,142,437,172-46*$dip,459,149,471,122);
 glow(0xf44d2c,.73,399,129,27,21);
 ov(a(0xff633e,.56),406,132,17,8,-.24);
 glow(0x582636,.57,-23,201,388,83);
 at(-14,1,.021*sin(9*$t)+.051*$dip);
 shell($t);town($t,$dip);
 draw(0x673329,17,'M-251 -93 Q-13 -223 222 -103');
 draw(0xfac563,3,'M-251 -99 Q-13 -228 222 -109');
 for my $j(0..251){
  my $q=31*$j;my $u=rr($q);my $x=-248+471*$u;my $y=-99-252*$u*(1-$u)-10*$u;
  ov(blend(0x184325,0x7f8c24,rr($q+1)),$x,$y-8*rr($q+2),4+6*rr($q+3),4+6*rr($q+4));
  if($j%3==0){ov(blend(0xff7429,0xffee96,rr($q+5)),$x,$y-9,3.2,2.8)}
 }end();end();
}
sub acorn {
 my ($x,$y,$s,$r)=@_;
 at($x,$y,$r,$s);
 my $body='M-58 -31 Q-83 52 -8 81 L0 92 6 81 Q81 51 59 -31Z';
 path(lg(-68,-10,61,44,0x51222a,0xe99332,0xffcf68,0xaf481d,0x662322),$body);
 cut($body);
 for(-9..9){bez(a(0xe28331,.57),1.6,$_ *8,-45,$_ *9,0,$_ *5.1,56,0,86)}
 end();
 path(vgrad(-87,-3,0xb28040,0x6d352a,0x30182a),'M-70 -10 Q-75 -86 0 -83 Q82 -76 70 -11 Q0 2 -70 -10');
 for my $i(0..4){
  for my $j(-6..6){
   my $x=$j*11;my $y=-21-13*$i+.0024*$x*$x;
   next if abs($x)>64-1.87*$i*$i;
   ov(0x482125,$x,$y,7,9);
   ov(blend(0x6e3627,0xbc7932,rr($j+17*$i)),$x,$y-2,6,7);
  }
 }
 bez(0x583228,9,-4,-76,-6,-97,11,-102,26,-111);
 glow(0xffbb44,.47,18,31,59);
 end();
}
sub paint {
 my $t=shift;
 unless(_cache(0)){srand(738);grove();bark($t);_cache(0,1)}
 for my $j(0..31){
  my $q=73*$j;
  my $x=rr($q)*2024-424+$t*415+71*sin($t*7+$j);
  my $y=944*frac(rr($q+4)+$t*.84)-79;
  maple($x,$y,.13+.46*rr($q+1),blend(0xae3325,0xffb339,rr($q+2)),7*$t+$j);
 }
 my $v=max(0,$t-.421);
 my $hit=bump($t,.48,.062);
 my $recoil=$hit+.38*bump($t,.64,.072);
 snail($t,$recoil);
 my $x=1332-124*$v;my $y=653-794*(1-clamp($t/.421)**2);
 my $a=1.46*sin(8*$t);
 if($v>0){$y=653-238*abs(sin(16*$v))*exp(-7*$v);$a=-.33-1.12*smooth(0,.47,$v)}
 ov(a(0x351523,.51),$x,755,97,13);
 acorn($x,$y,1.04,$a);
 for my $j(0..123){
  my $q=$j*31;my $u=$v*2.81;next if $u>=1||$u<=0;
  my $x=1332+$u*721*(rr($q)-.5);my $y=734-624*$u*(1-$u)*rr($q+2);
  ov(a(0xffda65,1-$u),$x,$y,2.8+rr($q+3)*2.7,2.7);
 }
 for my $k(-1,1){
  at(800+824*$k,941,0,-$k,1);
  for my $j(1..74){
   my $x=rr($j+1)*445;my $h=77+rr(11*$j)*(202-$x*.42);
   my $r=-1.61+.51*sin($j)+.11*sin(7*$t+.31*$j);
   my $c=blend(0x132526,0x526527,rr(17*$j));
   blade($c,$x,0,$r,$h,7+18*rr($j),.71*$k);
   if($j%12==0){my $px=$x+$h*cos($r);my $py=$h*sin($r);
    for(0..6){blade(0xffb333,$px,$py,$_ *TAU/7,32,7.1,2)}jewel($px,$py,9,0x803914)}
  }
  end();
 }
 motes($t,171,61,0xffffb4,2.66,308,-118,.81,1);
 return (.66,1.07,.59,.35,.49);
}
1;
